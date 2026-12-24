/**
 * CSSO RPG Straight Rocket
 *
 * The custom RPG-7 (weapon_rpg) is registered with the weapon_hegrenade base
 * class, so firing it launches a real HE grenade projectile
 * (hegrenade_projectile). By default that grenade is thrown in an arc, bounces
 * off walls and explodes on its ~1.5 s fuse.
 *
 * This plugin turns it into a rocket-like round:
 *   1. When a grenade is thrown by weapon_rpg ("grenade_thrown" event), the
 *      projectile is re-launched from the player's eyes along the view
 *      direction at sm_rpg_straight_speed (straight line).
 *   2. Gravity is removed and the velocity is re-applied every 50 ms, so the
 *      round keeps flying in a perfectly straight line at constant speed.
 *   3. The fuse is extended (sm_rpg_straight_fuse) so it does not explode
 *      mid-air before reaching the target.
 *   4. On the first real impact (world / player / solid entity) the projectile
 *      is frozen at the impact point and detonated immediately - no bouncing.
 *      The explosion itself still uses the weapon's real WeaponData
 *      (Damage 300, Range 1024), so real radius damage is dealt.
 *
 * ConVars (cfg/sourcemod/csso_rpg_straight.cfg):
 *   sm_rpg_straight_enabled 1     master switch
 *   sm_rpg_straight_speed   2500  launch speed, units/sec
 *   sm_rpg_straight_fuse    8.0   self-detonate after N seconds (0 = stock fuse)
 *   sm_rpg_straight_impact  1     detonate on first impact (0 = let it bounce)
 *   sm_rpg_straight_debug   0     print debug messages to server console
 *
 * Requires SourceMod 1.13+ (installed under csso/addons/sourcemod).
 */

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <entity_prop_stocks>

#pragma semicolon 1
#pragma newdecls required

#define PLUGIN_VERSION "1.0.0"

// Enough for CS:GO/CSSO's 2048 edicts with headroom.
#define MAX_ENTITIES 4096
#define SOLID_NONE 0

ConVar g_cvEnabled;
ConVar g_cvSpeed;
ConVar g_cvFuse;
ConVar g_cvImpact;
ConVar g_cvDebug;

int g_iMaxEntities;

// Per-entity rocket state, indexed by entity index.
// g_iRocketRef[ent] holds the entity reference (0 = not an RPG rocket).
int g_iRocketRef[MAX_ENTITIES];
int g_iOwner[MAX_ENTITIES];
float g_fDir[MAX_ENTITIES][3];
float g_fSpeed[MAX_ENTITIES];

public Plugin myinfo =
{
	name = "CSSO RPG Straight Rocket",
	author = "Faker1147",
	description = "Makes the custom RPG-7 launch a straight, non-bouncing HE grenade projectile.",
	version = PLUGIN_VERSION,
	url = "https://github.com/Faker1147/csso21-custom-weapons"
};

public void OnPluginStart()
{
	g_iMaxEntities = GetMaxEntities();
	if (g_iMaxEntities <= 0 || g_iMaxEntities > MAX_ENTITIES)
	{
		g_iMaxEntities = MAX_ENTITIES;
	}

	g_cvEnabled = CreateConVar("sm_rpg_straight_enabled", "1",
		"1 = RPG-7 launches a straight, non-bouncing HE grenade projectile",
		FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvSpeed = CreateConVar("sm_rpg_straight_speed", "2500.0",
		"RPG-7 projectile launch speed in units/sec",
		FCVAR_NONE, true, 100.0, true, 10000.0);
	g_cvFuse = CreateConVar("sm_rpg_straight_fuse", "8.0",
		"Seconds before the flying RPG projectile self-detonates (0 = keep the stock fuse)",
		FCVAR_NONE, true, 0.0, true, 60.0);
	g_cvImpact = CreateConVar("sm_rpg_straight_impact", "1",
		"1 = detonate on first impact instead of bouncing, 0 = keep bouncing",
		FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvDebug = CreateConVar("sm_rpg_straight_debug", "0",
		"1 = print debug messages to the server console",
		FCVAR_NONE, true, 0.0, true, 1.0);

	AutoExecConfig(true, "csso_rpg_straight");

	HookEvent("grenade_thrown", Event_GrenadeThrown);

	for (int i = 0; i < g_iMaxEntities; i++)
	{
		g_iRocketRef[i] = 0;
		g_iOwner[i] = 0;
	}
}

public void OnMapStart()
{
	for (int i = 0; i < g_iMaxEntities; i++)
	{
		g_iRocketRef[i] = 0;
		g_iOwner[i] = 0;
	}
}

public void Event_GrenadeThrown(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_cvEnabled.BoolValue)
	{
		return;
	}

	int client = GetClientOfUserId(event.GetInt("userid"));
	char weapon[64];
	event.GetString("weapon", weapon, sizeof(weapon));

	// Identify the custom RPG-7. The event normally carries the weapon
	// classname ("weapon_rpg"); also accept anything containing "rpg" and fall
	// back to the thrower's active weapon in case the event uses a generic name.
	bool isRpg = (StrContains(weapon, "rpg", false) != -1);
	if (!isRpg && client > 0 && client <= MaxClients && IsClientInGame(client))
	{
		char active[64];
		GetClientWeapon(client, active, sizeof(active));
		if (StrContains(active, "rpg", false) != -1)
		{
			isRpg = true;
		}
	}

	if (!isRpg)
	{
		return;
	}

	int ent = event.GetInt("entityid");
	if (!IsValidEntity(ent) || !IsGrenadeProjectile(ent))
	{
		ent = FindOwnerProjectile(client);
	}

	if (ent <= 0 || ent >= g_iMaxEntities)
	{
		LogError("[RPG] Could not resolve the projectile entity (client %d, weapon \"%s\")", client, weapon);
		return;
	}

	g_iRocketRef[ent] = EntIndexToEntRef(ent);
	g_iOwner[ent] = client;

	// Configure on the next frame so the projectile's own spawn code has
	// finished setting its velocity, fuse and owner.
	CreateTimer(0.0, Timer_ConfigureRocket, ent, TIMER_FLAG_NO_MAPCHANGE);

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] grenade_thrown by client %d (weapon \"%s\"), projectile ent %d", client, weapon, ent);
	}
}

public Action Timer_ConfigureRocket(Handle timer, any data)
{
	int ent = data;
	if (!IsRocket(ent))
	{
		return Plugin_Stop;
	}

	int client = g_iOwner[ent];
	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
	{
		return Plugin_Stop;
	}

	float eye[3], ang[3], dir[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);
	GetAngleVectors(ang, dir, NULL_VECTOR, NULL_VECTOR);
	NormalizeVector(dir, dir);

	float speed = g_cvSpeed.FloatValue;

	// Launch from just in front of the eyes along the view direction.
	float pos[3], vel[3];
	pos[0] = eye[0] + dir[0] * 20.0;
	pos[1] = eye[1] + dir[1] * 20.0;
	pos[2] = eye[2] + dir[2] * 20.0;
	vel[0] = dir[0] * speed;
	vel[1] = dir[1] * speed;
	vel[2] = dir[2] * speed;

	g_fDir[ent][0] = dir[0];
	g_fDir[ent][1] = dir[1];
	g_fDir[ent][2] = dir[2];
	g_fSpeed[ent] = speed;

	TeleportEntity(ent, pos, ang, vel);
	SetEntityGravity(ent, 0.0);

	float fuse = g_cvFuse.FloatValue;
	if (fuse > 0.0)
	{
		SetDetonateTime(ent, GetGameTime() + fuse);
	}

	SDKHook(ent, SDKHook_StartTouch, Hook_RocketTouch);

	// Keep re-applying the launch velocity so gravity / drag can never bend
	// the flight path.
	CreateTimer(0.05, Timer_KeepStraight, ent, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] launched ent %d from client %d: speed %.0f dir %.3f %.3f %.3f fuse %.1f",
			ent, client, speed, dir[0], dir[1], dir[2], fuse);
	}

	return Plugin_Stop;
}

public Action Timer_KeepStraight(Handle timer, any data)
{
	int ent = data;
	if (!IsRocket(ent))
	{
		ClearRocket(ent);
		return Plugin_Stop;
	}

	// Frozen at an impact point waiting to detonate: leave it alone.
	if (GetEntityMoveType(ent) == MOVETYPE_NONE)
	{
		return Plugin_Continue;
	}

	float vel[3];
	vel[0] = g_fDir[ent][0] * g_fSpeed[ent];
	vel[1] = g_fDir[ent][1] * g_fSpeed[ent];
	vel[2] = g_fDir[ent][2] * g_fSpeed[ent];
	TeleportEntity(ent, NULL_VECTOR, NULL_VECTOR, vel);

	return Plugin_Continue;
}

public Action Hook_RocketTouch(int ent, int other)
{
	if (!IsRocket(ent))
	{
		return Plugin_Continue;
	}

	if (!g_cvImpact.BoolValue)
	{
		return Plugin_Continue;
	}

	// Ignore the thrower and the projectile itself.
	if (other == ent || other == g_iOwner[ent])
	{
		return Plugin_Continue;
	}

	// Ignore non-solid entities such as triggers (buy zones, map triggers).
	if (other > 0)
	{
		if (!IsValidEntity(other))
		{
			return Plugin_Continue;
		}
		int solid = GetEntProp(other, Prop_Data, "m_nSolidType");
		if (solid == SOLID_NONE)
		{
			return Plugin_Continue;
		}
	}

	// Freeze at the impact point and detonate on the next think: no bounce.
	float zero[3] = {0.0, 0.0, 0.0};
	TeleportEntity(ent, NULL_VECTOR, NULL_VECTOR, zero);
	SetEntityMoveType(ent, MOVETYPE_NONE);
	SetDetonateTime(ent, GetGameTime() - 1.0);

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] ent %d hit entity %d -> detonating at impact", ent, other);
	}

	return Plugin_Handled;
}

void SetDetonateTime(int ent, float time)
{
	if (HasEntProp(ent, Prop_Send, "m_flDetonateTime"))
	{
		SetEntPropFloat(ent, Prop_Send, "m_flDetonateTime", time);
	}
	else if (HasEntProp(ent, Prop_Data, "m_flDetonateTime"))
	{
		SetEntPropFloat(ent, Prop_Data, "m_flDetonateTime", time);
	}
	else if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] m_flDetonateTime not found on entity %d", ent);
	}
}

bool IsGrenadeProjectile(int ent)
{
	if (ent <= 0 || ent >= g_iMaxEntities || !IsValidEntity(ent))
	{
		return false;
	}
	char cls[64];
	GetEntityClassname(ent, cls, sizeof(cls));
	return StrEqual(cls, "hegrenade_projectile");
}

bool IsRocket(int ent)
{
	if (ent <= 0 || ent >= g_iMaxEntities)
	{
		return false;
	}
	if (g_iRocketRef[ent] == 0)
	{
		return false;
	}
	if (EntRefToEntIndex(g_iRocketRef[ent]) != ent)
	{
		ClearRocket(ent);
		return false;
	}
	if (!IsGrenadeProjectile(ent))
	{
		ClearRocket(ent);
		return false;
	}
	return true;
}

void ClearRocket(int ent)
{
	if (ent > 0 && ent < g_iMaxEntities)
	{
		g_iRocketRef[ent] = 0;
		g_iOwner[ent] = 0;
	}
}

int FindOwnerProjectile(int client)
{
	if (client <= 0)
	{
		return -1;
	}

	int ent = -1;
	while ((ent = FindEntityByClassname(ent, "hegrenade_projectile")) != -1)
	{
		if (ent <= 0 || ent >= g_iMaxEntities)
		{
			continue;
		}
		if (g_iRocketRef[ent] != 0)
		{
			continue;
		}
		int thrower = -1;
		if (HasEntProp(ent, Prop_Send, "m_hThrower"))
		{
			thrower = GetEntPropEnt(ent, Prop_Send, "m_hThrower");
		}
		if (thrower == -1 && HasEntProp(ent, Prop_Send, "m_hOwnerEntity"))
		{
			thrower = GetEntPropEnt(ent, Prop_Send, "m_hOwnerEntity");
		}
		if (thrower == client)
		{
			return ent;
		}
	}
	return -1;
}
