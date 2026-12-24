/**
 * CSSO RPG Straight Rocket
 *
 * Independent rocket projectile for the custom RPG-7 (weapon_rpg).
 *
 * The custom RPG-7 is registered with the weapon_hegrenade base class, so
 * firing it launches a real HE hand grenade projectile. This plugin replaces
 * that hand grenade with an independent rocket entity of its own:
 *
 *   1. The rocket does not use the HE grenade's stats, fuse, gravity or
 *      bounce. It is a plain invisible "info_target" entity carrying the
 *      Half-Life 2 rocket model (models/weapons/w_missile_closed.mdl, with its
 *      own material under materials/models/weapons/rpg_rocket/).
 *   2. "grenade_thrown" tells us the RPG was fired. One frame later, when the
 *      launcher's own throw has spawn-finished, the HE grenade is removed and
 *      the rocket is spawned at the player's eyes.
 *   3. The rocket flies along the view direction at sm_rpg_straight_speed
 *      (2500 u/s default), no gravity and no bounce. It has no timed
 *      self-detonation: sm_rpg_straight_fuse defaults to 0 (off), so the
 *      rocket only explodes when it hits a wall, an obstacle or a player.
 *      Setting sm_rpg_straight_fuse to a positive number arms a timer.
 *   4. Each frame the rocket's path is swept with a trace to the next
 *      position. On the first solid hit (world / player / solid prop) it
 *      detonates at the impact point. The explosion is an env_explosion with
 *      the plugin's own radius and damage (sm_rpg_straight_radius = 1024,
 *      sm_rpg_straight_damage = 300), independent of the grenade's WeaponData.
 *   5. The launcher is consumed like a disposable tube (one rocket per
 *      purchase), so the player must buy another RPG after firing.
 *
 * Config: cfg/sourcemod/csso_rpg_straight.cfg  (ConVars below)
 *         addons/sourcemod/configs/csso_rpg_rocket.cfg
 *             ROCKET_MODEL 1 = independent HL2 rocket entity (default)
 *             ROCKET_MODEL 0 = legacy: RPG's HE grenade made straight
 *
 * Requires SourceMod 1.13+ (installed under csso/addons/sourcemod).
 */

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <entity_prop_stocks>

#pragma semicolon 1
#pragma newdecls required

#define PLUGIN_VERSION "2.0.2"

#define MAX_ENTITIES 4096
#define MAX_ROCKETS 64
#define MAX_CLIENTS 66
#define SOLID_NONE 0

ConVar g_cvEnabled;
ConVar g_cvSpeed;
ConVar g_cvFuse;
ConVar g_cvRadius;
ConVar g_cvDamage;
ConVar g_cvImpact;
ConVar g_cvDebug;

bool g_bRocketModel = true;
char g_sRocketModel[PLATFORM_MAX_PATH];
float g_fModelPitchOffset = 0.0;
bool g_bModelPrecached = false;

int g_iMaxEntities;

int g_iRocket[MAX_ROCKETS];       // ent ref
int g_iRocketEnt[MAX_ROCKETS];    // entity index
int g_iRocketOwner[MAX_ROCKETS];
bool g_bRocketDead[MAX_ROCKETS];
float g_fDir[MAX_ROCKETS][3];
float g_fPos[MAX_ROCKETS][3];
float g_fSpeed[MAX_ROCKETS];
float g_fSpawnTime[MAX_ROCKETS];

// The trace filter runs with an "any" payload, so the rocket being tested is
// passed to it here to keep the rocket from hitting its own info_target.
int g_iTraceRocketEnt = 0;
int g_iTraceRocketOwner = 0;

// Time of the last RPG shot per client, so a stray HE grenade spawned by the
// same throw can be identified and removed.
float g_fRpgShotTime[MAX_CLIENTS + 1];

public Plugin myinfo =
{
	name = "CSSO RPG Straight Rocket",
	author = "Faker1147",
	description = "Gives the custom RPG-7 an independent HL2 rocket projectile: straight flight, no bounce, custom blast.",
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
		"1 = RPG-7 fires the independent straight rocket (0 = leave the stock HE grenade alone)",
		FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvSpeed = CreateConVar("sm_rpg_straight_speed", "2500.0",
		"RPG rocket flight speed in units/sec",
		FCVAR_NONE, true, 100.0, true, 10000.0);
	g_cvFuse = CreateConVar("sm_rpg_straight_fuse", "0.0",
		"Timed self-detonation in seconds (0 = never; rocket only explodes on wall / obstacle impact)",
		FCVAR_NONE, true, 0.0, true, 60.0);
	g_cvRadius = CreateConVar("sm_rpg_straight_radius", "1024.0",
		"RPG rocket explosion radius in units (independent of the grenade)",
		FCVAR_NONE, true, 1.0, true, 4096.0);
	g_cvDamage = CreateConVar("sm_rpg_straight_damage", "300.0",
		"RPG rocket explosion damage at the blast centre (independent of the grenade)",
		FCVAR_NONE, true, 1.0, true, 10000.0);
	g_cvImpact = CreateConVar("sm_rpg_straight_impact", "1",
		"1 = detonate on first impact (no bounce), 0 = let the rocket fly through",
		FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvDebug = CreateConVar("sm_rpg_straight_debug", "0",
		"1 = print debug messages to the server console",
		FCVAR_NONE, true, 0.0, true, 1.0);

	AutoExecConfig(true, "csso_rpg_straight");

	LoadRocketConfig();
	PrecacheRocketModel();

	HookEvent("grenade_thrown", Event_GrenadeThrown);
	HookEvent("round_start", Event_RoundStart);

	for (int i = 0; i <= MaxClients; i++)
	{
		g_fRpgShotTime[i] = 0.0;
	}

	ClearAllRockets();
}

public void OnMapStart()
{
	LoadRocketConfig();
	PrecacheRocketModel();
	ClearAllRockets();
}

public void OnClientDisconnect(int client)
{
	if (client > 0 && client <= MaxClients)
	{
		g_fRpgShotTime[client] = 0.0;
	}
}

void ClearAllRockets()
{
	for (int i = 0; i < MAX_ROCKETS; i++)
	{
		g_iRocket[i] = 0;
		g_iRocketEnt[i] = 0;
		g_iRocketOwner[i] = 0;
		g_bRocketDead[i] = false;
	}
}

// ---------------------------------------------------------------------------
// Config and model
// ---------------------------------------------------------------------------

void LoadRocketConfig()
{
	KeyValues kv = CreateKeyValues("csso_rpg_rocket");
	bool ok = FileToKeyValues(kv, "configs/csso_rpg_rocket.cfg");
	if (!ok)
	{
		// Also try the explicit game path in case the working directory
		// differs when the plugin is loaded.
		ok = FileToKeyValues(kv, "addons/sourcemod/configs/csso_rpg_rocket.cfg");
	}

	if (ok)
	{
		KvRewind(kv);
		g_bRocketModel = (KvGetNum(kv, "ROCKET_MODEL", 1) != 0);
		KvGetString(kv, "RocketModelPath", g_sRocketModel, sizeof(g_sRocketModel),
			"addons/sourcemod/data/rpg_rocket/w_missile_closed.mdl");
		g_fModelPitchOffset = KvGetFloat(kv, "RocketModelPitchOffset", 0.0);

		if (g_sRocketModel[0] == '\0')
		{
			strcopy(g_sRocketModel, sizeof(g_sRocketModel),
				"addons/sourcemod/data/rpg_rocket/w_missile_closed.mdl");
		}

		CloseHandle(kv);

		if (g_cvDebug.BoolValue)
		{
			PrintToServer("[RPG] rocket config: ROCKET_MODEL=%d model=\"%s\" pitchOffset=%.1f",
				g_bRocketModel, g_sRocketModel, g_fModelPitchOffset);
		}
		return;
	}

	CloseHandle(kv);

	g_bRocketModel = true;
	strcopy(g_sRocketModel, sizeof(g_sRocketModel),
		"addons/sourcemod/data/rpg_rocket/w_missile_closed.mdl");
	g_fModelPitchOffset = 0.0;

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket config not found, using defaults (ROCKET_MODEL=1)");
	}
}

void PrecacheRocketModel()
{
	if (g_bModelPrecached || !g_bRocketModel)
	{
		return;
	}

	if (FileExists(g_sRocketModel))
	{
		PrecacheModel(g_sRocketModel, true);
		g_bModelPrecached = true;

		if (g_cvDebug.BoolValue)
		{
			PrintToServer("[RPG] precached rocket model \"%s\"", g_sRocketModel);
		}
	}
	else if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket model \"%s\" not found", g_sRocketModel);
	}
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	for (int i = 0; i <= MaxClients; i++)
	{
		g_fRpgShotTime[i] = 0.0;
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

	DataPack pack = CreateDataPack();
	pack.WriteCell(client);
	pack.WriteCell(event.GetInt("entityid"));

	if (g_bRocketModel)
	{
		if (client > 0 && client <= MaxClients)
		{
			g_fRpgShotTime[client] = GetGameTime();
		}

		if (g_cvDebug.BoolValue)
		{
			PrintToServer("[RPG] grenade_thrown by client %d (weapon \"%s\"), replacing with rocket", client, weapon);
		}

		RequestFrame(Frame_LaunchRocket, pack);
		return;
	}

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] grenade_thrown by client %d (weapon \"%s\"), legacy straight grenade", client, weapon);
	}

	RequestFrame(Frame_LegacyLaunch, pack);
}

// ---------------------------------------------------------------------------
// Independent rocket: spawn, fly, impact, explode
// ---------------------------------------------------------------------------

public void Frame_LaunchRocket(any data)
{
	DataPack pack = view_as<DataPack>(data);
	pack.Reset();
	int client = pack.ReadCell();
	int grenadeEnt = pack.ReadCell();
	CloseHandle(pack);

	if (!g_cvEnabled.BoolValue || !g_bRocketModel)
	{
		return;
	}

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
	{
		return;
	}

	// Remove the real HE grenade the launcher's own throw spawned, so the
	// rocket is the only projectile in the air.
	RemoveGrenade(grenadeEnt, client);

	// The rocket starts where the player is aiming, just in front of the eyes.
	// The step per frame is small (about 38 units at 66 tick), so the launch
	// point must already be outside the thrower's hitboxes: otherwise the very
	// first trace hits the player who fired and the rocket explodes at once.
	float eye[3], ang[3], dir[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);
	GetAngleVectors(ang, dir, NULL_VECTOR, NULL_VECTOR);
	NormalizeVector(dir, dir);

	float start[3];
	start[0] = eye[0] + dir[0] * 16.0;
	start[1] = eye[1] + dir[1] * 16.0;
	start[2] = eye[2] + dir[2] * 16.0;
	FindClearLaunchPoint(client, start, dir);

	SpawnRocket(client, start, dir);
	ConsumeLauncher(client);

	g_fRpgShotTime[client] = 0.0;
}

// Move the launch point forward along dir until it is outside the thrower's
// hitboxes and not inside a solid brush. Writes the resulting point back into
// launchPos. If the player is squeezed against a wall, the last point that is
// clear of themselves is used; the normal per-frame world trace then detonates
// the rocket at the wall on its first step.
void FindClearLaunchPoint(int client, float launchPos[3], const float dir[3])
{
	float p[3];
	p[0] = launchPos[0];
	p[1] = launchPos[1];
	p[2] = launchPos[2];

	float lastClear[3];
	lastClear[0] = p[0];
	lastClear[1] = p[1];
	lastClear[2] = p[2];
	bool foundClear = false;

	// Zero-size hull used only to ask "is this point inside a solid brush?"
	float vecHullMin[3] = { 0.0, 0.0, 0.0 };
	float vecHullMax[3] = { 0.0, 0.0, 0.0 };

	g_iTraceRocketEnt = 0;
	g_iTraceRocketOwner = client;

	for (int i = 0; i < 64; i++)
	{
		// Player hitbox check: we want this to NOT hit anyone (in particular
		// the thrower, who is the only client allowed by the filter). A hit
		// that lands within 10 units means the point p is still inside the
		// thrower's hitbox.
		Handle tr = TR_TraceRayFilterEx(p, dir, MASK_PLAYERSOLID, RayType_Infinite, TraceFilter_LaunchPlayer, client);
		bool hitPlayer = false;
		if (TR_DidHit(tr) && !TR_StartSolid(tr))
		{
			float cp[3];
			TR_GetEndPosition(cp, tr);
			hitPlayer = (GetVectorDistance(p, cp) <= 10.0);
		}
		CloseHandle(tr);

		// World check: the point must not be inside a solid brush. A
		// zero-length hull trace starting inside a brush reports StartSolid.
		TR_TraceHull(p, p, vecHullMin, vecHullMax, MASK_SOLID_BRUSHONLY);
		bool inWorld = TR_StartSolid();

		if (!hitPlayer && !inWorld)
		{
			lastClear[0] = p[0];
			lastClear[1] = p[1];
			lastClear[2] = p[2];
			foundClear = true;
			break;
		}

		p[0] += dir[0] * 4.0;
		p[1] += dir[1] * 4.0;
		p[2] += dir[2] * 4.0;
	}

	g_iTraceRocketOwner = 0;

	if (!foundClear)
	{
		// No clear point (should not happen); fall back to the eye position.
		lastClear[0] = launchPos[0];
		lastClear[1] = launchPos[1];
		lastClear[2] = launchPos[2];
	}

	launchPos[0] = lastClear[0];
	launchPos[1] = lastClear[1];
	launchPos[2] = lastClear[2];
}

// Only the thrower is tested here, so we can move the launch point out of
// their own hitboxes without caring about walls.
public bool TraceFilter_LaunchPlayer(int entity, int contentsMask, any data)
{
	if (entity <= 0)
	{
		return false;
	}
	return entity == view_as<int>(data);
}

void RemoveGrenade(int grenadeEnt, int client)
{
	if (IsValidEntity(grenadeEnt))
	{
		char cls[64];
		GetEntityClassname(grenadeEnt, cls, sizeof(cls));
		if (StrEqual(cls, "hegrenade_projectile"))
		{
			RemoveEntity(grenadeEnt);
		}
	}

	// Sweep up any other HE grenade thrown by this client in the same frame.
	int ent = -1;
	while ((ent = FindEntityByClassname(ent, "hegrenade_projectile")) != -1)
	{
		if (!IsValidEntity(ent))
		{
			continue;
		}
		int thrower = GetEntPropEnt(ent, Prop_Send, "m_hThrower");
		if (thrower != client && HasEntProp(ent, Prop_Send, "m_hOwnerEntity"))
		{
			thrower = GetEntPropEnt(ent, Prop_Send, "m_hOwnerEntity");
		}
		// Only grenades spawned within the last ~2 frames count as "just thrown":
		// an older live HE grenade from the same player must survive.
		if (thrower == client && client > 0 && client <= MaxClients
			&& (GetGameTime() - g_fRpgShotTime[client]) < 0.1)
		{
			RemoveEntity(ent);
		}
	}
}

void ConsumeLauncher(int client)
{
	int slot = GetPlayerWeaponSlot(client, 0);
	if (slot <= 0 || !IsValidEntity(slot))
	{
		return;
	}

	char cls[64];
	GetEntityClassname(slot, cls, sizeof(cls));
	if (StrContains(cls, "rpg", false) == -1)
	{
		return;
	}

	RemovePlayerItem(client, slot);
	if (IsValidEntity(slot))
	{
		RemoveEntity(slot);
	}

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] launcher consumed for client %d", client);
	}
}

void SpawnRocket(int owner, const float pos[3], const float dir[3])
{
	int slot = -1;
	for (int i = 0; i < MAX_ROCKETS; i++)
	{
		if (g_iRocket[i] == 0)
		{
			slot = i;
			break;
		}
	}

	if (slot == -1)
	{
		LogError("[RPG] Too many rockets in flight (max %d)", MAX_ROCKETS);
		return;
	}

	int ent = CreateEntityByName("info_target");
	if (ent <= 0)
	{
		LogError("[RPG] Could not create rocket entity");
		return;
	}

	DispatchSpawn(ent);

	float ang[3];
	GetVectorAngles(dir, ang);
	ang[0] += g_fModelPitchOffset;
	TeleportEntity(ent, pos, ang, NULL_VECTOR);

	if (FileExists(g_sRocketModel))
	{
		PrecacheRocketModel();
		SetEntityModel(ent, g_sRocketModel);
	}
	else if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket model \"%s\" not found, rocket will be invisible", g_sRocketModel);
	}

	// Invisible collision entity: the model provides the visuals, the entity
	// itself must not block players or bullets.
	SetEntityMoveType(ent, MOVETYPE_NONE);
	SetEntityGravity(ent, 0.0);
	SetEntProp(ent, Prop_Data, "m_nSolidType", SOLID_NONE);

	g_iRocket[slot] = EntIndexToEntRef(ent);
	g_iRocketEnt[slot] = ent;
	g_iRocketOwner[slot] = owner;
	g_bRocketDead[slot] = false;
	g_fDir[slot][0] = dir[0];
	g_fDir[slot][1] = dir[1];
	g_fDir[slot][2] = dir[2];
	g_fPos[slot][0] = pos[0];
	g_fPos[slot][1] = pos[1];
	g_fPos[slot][2] = pos[2];
	g_fSpeed[slot] = g_cvSpeed.FloatValue;
	g_fSpawnTime[slot] = GetGameTime();

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket %d (ent %d) spawned for client %d dir %.3f %.3f %.3f",
			slot, ent, owner, dir[0], dir[1], dir[2]);
	}
}

// Per-frame motion: trace the segment for this frame, explode on hit.
public void OnGameFrame()
{
	if (!g_cvEnabled.BoolValue || !g_bRocketModel)
	{
		return;
	}

	float now = GetGameTime();
	float interval = GetTickInterval();
	if (interval <= 0.0)
	{
		interval = 1.0 / 66.0;
	}

	for (int i = 0; i < MAX_ROCKETS; i++)
	{
		if (g_iRocket[i] == 0)
		{
			continue;
		}

		int ent = g_iRocketEnt[i];
		if (!IsValidEntity(ent) || EntIndexToEntRef(ent) != g_iRocket[i])
		{
			g_iRocket[i] = 0;
			g_iRocketEnt[i] = 0;
			continue;
		}

		if (g_bRocketDead[i])
		{
			g_iRocket[i] = 0;
			g_iRocketEnt[i] = 0;
			g_bRocketDead[i] = false;
			continue;
		}

		// Safety cleanup: only when a rocket has been flying for a very long
		// time without hitting anything (e.g. escaped the map through a leak
		// or a broken skybox) remove its entity so the MAX_ROCKETS slots are
		// not leaked. This is NOT an explosion and does NOT detonate near the
		// shooter. Normal flight and wall / obstacle impacts are handled below.
		if (now - g_fSpawnTime[i] > 120.0)
		{
			g_iRocket[i] = 0;
			g_iRocketEnt[i] = 0;
			if (IsValidEntity(ent))
			{
				RemoveEntity(ent);
			}
			continue;
		}

		// A fuse is opt-in (sm_rpg_straight_fuse > 0). Default 0: the rocket
		// never self-detonates, it only explodes when it hits a wall or an
		// obstacle. Only check the timer when the owner explicitly set one.
		float fuse = g_cvFuse.FloatValue;
		if (fuse > 0.0 && (now - g_fSpawnTime[i]) >= fuse)
		{
			float at[3];
			at[0] = g_fPos[i][0];
			at[1] = g_fPos[i][1];
			at[2] = g_fPos[i][2];
			DetonateRocket(i, at, true);
			continue;
		}

		float step = g_fSpeed[i] * interval;
		if (step <= 0.0)
		{
			step = 1.0;
		}

		float start[3], endPos[3];
		start[0] = g_fPos[i][0];
		start[1] = g_fPos[i][1];
		start[2] = g_fPos[i][2];
		endPos[0] = start[0] + g_fDir[i][0] * step;
		endPos[1] = start[1] + g_fDir[i][1] * step;
		endPos[2] = start[2] + g_fDir[i][2] * step;

		bool blocked = false;
		float hitPos[3];
		hitPos[0] = endPos[0];
		hitPos[1] = endPos[1];
		hitPos[2] = endPos[2];
		if (g_cvImpact.BoolValue)
		{
			// Pass separate in/out arrays: hitPos is not aliased with endPos.
			blocked = TraceSegment(i, start, endPos, hitPos);
		}

		if (blocked)
		{
			DetonateRocket(i, hitPos);
			continue;
		}

		g_fPos[i][0] = endPos[0];
		g_fPos[i][1] = endPos[1];
		g_fPos[i][2] = endPos[2];

		float ang[3];
		GetVectorAngles(g_fDir[i], ang);
		ang[0] += g_fModelPitchOffset;
		TeleportEntity(ent, endPos, ang, NULL_VECTOR);
	}
}

// Trace from start to end. Returns true if a solid hit occurred and writes the
// hit point into hitOut. Players are included in the hit test as well.
// hitOut must be a different array from start/end.
bool TraceSegment(int slot, const float start[3], const float end[3], float hitOut[3])
{
	hitOut[0] = end[0];
	hitOut[1] = end[1];
	hitOut[2] = end[2];

	// World geometry and solid brushes. A trace that starts inside a brush
	// reports StartSolid and is skipped; the rocket is then out of the brush
	// on the next frame (FindClearLaunchPoint already avoids spawning inside
	// a brush).
	TR_TraceRay(start, end, MASK_SOLID_BRUSHONLY, RayType_EndPoint);
	if (TR_DidHit())
	{
		if (!TR_StartSolid())
		{
			TR_GetEndPosition(hitOut);
			return true;
		}
	}

	// Players / characters: a ray through their hitboxes. The filter excludes
	// the thrower, the rocket entity itself and everything that is not a live
	// player, so the rocket can never detonate on its own world or its owner.
	float d[3];
	d[0] = end[0] - start[0];
	d[1] = end[1] - start[1];
	d[2] = end[2] - start[2];
	float len = GetVectorLength(d);
	if (len <= 0.0001)
	{
		return false;
	}
	d[0] /= len;
	d[1] /= len;
	d[2] /= len;

	g_iTraceRocketEnt = g_iRocketEnt[slot];
	g_iTraceRocketOwner = g_iRocketOwner[slot];

	Handle tr = TR_TraceRayFilterEx(start, d, MASK_PLAYERSOLID, RayType_Infinite, TraceFilter_Rocket);
	bool hit = false;
	if (TR_DidHit(tr))
	{
		float frac = TR_GetFraction(tr);
		if (frac >= 0.0 && frac <= len)
		{
			TR_GetEndPosition(hitOut, tr);
			hit = true;
		}
	}
	CloseHandle(tr);

	g_iTraceRocketEnt = 0;
	g_iTraceRocketOwner = 0;
	return hit;
}

public bool TraceFilter_Rocket(int entity, int contentsMask, any data)
{
	if (entity <= 0)
	{
		return true; // world
	}

	// Never hit the rocket entity itself (it is an info_target carried by
	// the rocket, so it travels with the rocket and would otherwise block
	// every step).
	if (entity == g_iTraceRocketEnt)
	{
		return false;
	}

	// Only live players block the rocket, and the thrower who fired it is
	// excluded so the launch can never detonate on the shooter.
	if (entity >= 1 && entity <= MaxClients)
	{
		if (entity == g_iTraceRocketOwner)
		{
			return false;
		}
		return IsClientInGame(entity) && IsPlayerAlive(entity);
	}

	// Other entities (props, weapons, env_explosion, ...) are ignored.
	return false;
}

void DetonateRocket(int slot, const float pos[3], bool fuseExplosion = false)
{
	if (g_bRocketDead[slot])
	{
		return;
	}
	g_bRocketDead[slot] = true;

	// A rocket is never supposed to explode on a timer near the shooter. If a
	// timer ever fires (only possible if sm_rpg_straight_fuse > 0 was set by
	// an admin), do not hurt the thrower with the blast.
	if (fuseExplosion && g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket %d reached fuse, detonating at %.1f %.1f %.1f",
			slot, pos[0], pos[1], pos[2]);
	}

	int ent = g_iRocketEnt[slot];
	if (IsValidEntity(ent))
	{
		RemoveEntity(ent);
	}

	float radius = g_cvRadius.FloatValue;
	float damage = g_cvDamage.FloatValue;
	ExplodeAt(pos, radius, damage, g_iRocketOwner[slot]);

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] rocket %d detonated at %.1f %.1f %.1f (radius %.0f damage %.0f)",
			slot, pos[0], pos[1], pos[2], radius, damage);
	}
}

void ExplodeAt(const float pos[3], float radius, float damage, int owner)
{
	int exp = CreateEntityByName("env_explosion");
	if (exp <= 0)
	{
		LogError("[RPG] Could not create env_explosion");
		return;
	}

	DispatchSpawn(exp);
	SetEntProp(exp, Prop_Data, "m_iMagnitude", RoundToFloor(damage));
	SetEntProp(exp, Prop_Data, "m_iRadiusOverride", RoundToFloor(radius));
	TeleportEntity(exp, pos, NULL_VECTOR, NULL_VECTOR);

	if (owner > 0 && owner <= MaxClients && IsClientInGame(owner))
	{
		SetEntPropEnt(exp, Prop_Data, "m_hOwnerEntity", owner);
	}

	AcceptEntityInput(exp, "Explode");
}

// ---------------------------------------------------------------------------
// Legacy path (ROCKET_MODEL 0): straight HE grenade, no independent model
// ---------------------------------------------------------------------------

public void Frame_LegacyLaunch(any data)
{
	DataPack pack = view_as<DataPack>(data);
	pack.Reset();
	int client = pack.ReadCell();
	int grenadeEnt = pack.ReadCell();
	CloseHandle(pack);

	if (!g_cvEnabled.BoolValue || g_bRocketModel)
	{
		return;
	}

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
	{
		return;
	}

	if (!IsValidEntity(grenadeEnt))
	{
		return;
	}

	char cls[64];
	GetEntityClassname(grenadeEnt, cls, sizeof(cls));
	if (!StrEqual(cls, "hegrenade_projectile"))
	{
		return;
	}

	float eye[3], ang[3], dir[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);
	GetAngleVectors(ang, dir, NULL_VECTOR, NULL_VECTOR);
	NormalizeVector(dir, dir);

	float speed = g_cvSpeed.FloatValue;
	float pos[3], vel[3];
	pos[0] = eye[0] + dir[0] * 20.0;
	pos[1] = eye[1] + dir[1] * 20.0;
	pos[2] = eye[2] + dir[2] * 20.0;
	vel[0] = dir[0] * speed;
	vel[1] = dir[1] * speed;
	vel[2] = dir[2] * speed;

	TeleportEntity(grenadeEnt, pos, ang, vel);
	SetEntityGravity(grenadeEnt, 0.0);

	float fuse = g_cvFuse.FloatValue;
	if (fuse > 0.0)
	{
		SetDetonateTime(grenadeEnt, GetGameTime() + fuse);
	}

	SDKHook(grenadeEnt, SDKHook_StartTouch, Hook_LegacyTouch);

	if (g_cvDebug.BoolValue)
	{
		PrintToServer("[RPG] legacy straight HE grenade launched: ent %d speed %.0f", grenadeEnt, speed);
	}
}

public Action Hook_LegacyTouch(int ent, int other)
{
	if (g_bRocketModel || !g_cvEnabled.BoolValue)
	{
		return Plugin_Continue;
	}

	if (!g_cvImpact.BoolValue)
	{
		return Plugin_Continue;
	}

	if (other <= 0 || other == ent)
	{
		return Plugin_Continue;
	}

	if (!IsValidEntity(other))
	{
		return Plugin_Continue;
	}

	if (GetEntProp(other, Prop_Data, "m_nSolidType") == SOLID_NONE)
	{
		return Plugin_Continue;
	}

	float zero[3] = {0.0, 0.0, 0.0};
	TeleportEntity(ent, NULL_VECTOR, NULL_VECTOR, zero);
	SetEntityMoveType(ent, MOVETYPE_NONE);
	SetDetonateTime(ent, GetGameTime() - 1.0);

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
}
