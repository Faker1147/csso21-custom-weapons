# CSSO 2.1 M14 — 数据来源与字段对照

## 泄露数据来源

V社在 2026-09-23 的 CS2 更新中把实验性 `weapon_m14` / `weapon_m14_prefab` 写进了
`game/csgo/pak01_dir/scripts/weapons.vdata`，它是仅有配置、没有模型与动画的数据。
本扩展使用 SteamTracking 镜像的该次文件快照：

- 仓库：`SteamTracking/GameTracking-CS2`
- Commit：`10f3693c381475016b128c549928d14eb3adfcf2`
- 路径：`game/csgo/pak01_dir/scripts/weapons.vdata`
- 原始链接：<https://raw.githubusercontent.com/SteamTracking/GameTracking-CS2/10f3693c381475016b128c549928d14eb3adfcf2/game/csgo/pak01_dir/scripts/weapons.vdata>
- M14 块：`weapon_m14_prefab`、编号条目与 `weapon_m14`

> 原始文件中 M14 的两个数据块（预置块与正式条目）已原样摘录为随包文件
> `VALVE_weapon_m14_snapshot.txt`，可直接复核以下所有数值。

## 核心玩法字段对照

| Valve `weapons.vdata` 字段 | 值 | CSSO `scripts/weapon_m14.txt` 字段 | 值 |
| --- | --- | --- | --- |
| `m_nDamage` | 115 | `Damage` | 115 |
| `m_flHeadshotMultiplier` | 4.0 | `HeadshotMultiplier` | 4.0 |
| `m_flArmorRatio` | 1.95 | `WeaponArmorRatio` | 1.95 |
| `m_flPenetration` | 2.5 | `Penetration` | 2.5 |
| `m_flRange` | 8192.0 | `Range` | 8192.0 |
| `m_flRangeModifier` | 0.945 | `RangeModifier` | 0.945 |
| `m_nNumBullets` | 1 | `Bullets` | 1 |
| `m_bIsFullAuto` | false | `FullAuto` | 0 |
| `m_flCycleTime` | 1.85 | `CycleTime` | 1.85 |
| `m_iMaxClip1` | 5 | `clip_size` | 5 |
| `m_nPrimaryReserveAmmoMax` | 5（`m_bReserveAmmoAsClips=false`） | `ReserveAmmoMax` | 5（按发数；不写 `MagazinesMax`，与 CSSO 霰弹枪脚本一致） |
| `m_bReloadsSingleShells` | true | `ReloadsSingly` | 1 |
| `m_nPrimaryAmmoType` | `BULLET_PLAYER_338MAG` | `primary_ammo` | `BULLET_PLAYER_338MAG` |
| `m_nPrice` | 4100 | `WeaponPrice` | 4100 |
| `m_nKillAward` | 100 | `KillAward` | 100 |
| `m_GearSlot` / `m_WeaponType` | `GEAR_SLOT_RIFLE` / `WEAPONTYPE_RIFLE` | `WeaponType` + `bucket` | `Rifle` + `0`（主武器槽） |
| `m_iWeight` | 30 | `weight` | 30 |
| `m_flMaxSpeed` | `[200.0, 130.0]` | `MaxPlayerSpeed` / `MaxPlayerSpeedAlt` | 200 / 130 |
| `m_flAttackMovespeedFactor` | 1.0 | `AttackMoveSpeedFactor` | 1.0 |
| `m_flFlinchVelocityModifierLarge` | 0.35 | `FlinchVelocityModifierLarge` | 0.35 |
| `m_flFlinchVelocityModifierSmall` | 0.4 | `FlinchVelocityModifierSmall` | 0.4 |
| `m_flRecoveryTimeCrouch` | 0.24671 | `RecoveryTimeCrouch` | 0.246710 |
| `m_flRecoveryTimeStand` | 0.34539 | `RecoveryTimeStand` | 0.345390 |
| `m_nRecoveryTransitionStartBullet` / `EndBullet` | 2 / 5 | 同名 CSSO 字段 | 2 / 5 |
| `m_nRecoilSeed` | 4100 | `RecoilSeed` | 4100 |
| `m_nTracerFrequency` | 1 | `TracerFrequency` | 1 |
| `m_szTracerParticle` | `weapon_tracers_rifle.vpcf` | `TracerEffect` | `weapon_tracers_rifle` |
| `m_bShowCrosshair` | false | `ShowCrosshair` | 0 |
| `m_bUnzoomsAfterShot` | true | `UnzoomAfterShot` | 1 |
| `m_bHideViewModelWhenZoomed` | false | `HideViewModelWhenZoomed` | 0 |
| `m_flIronSightPullUpSpeed` | 7.0 | `IronSightSpeedUp` | 7.0 |
| `m_flIronSightPutDownSpeed` | 7.0 | `IronSightSpeedDown` | 7.0 |
| `m_flIronSightFOV` | 75.0 | `IronSightFOV` | 75.0 |
| `m_flIronSightPivotForward` | 8.0 | `IronSightPivotForward` | 8.0 |
| `m_flIronSightLooseness` | 0.03 | `IronSightLooseness` | 0.03 |
| `taxonomy.aimsight=true, noscope=true` | — | `IronsightCapable` | 1 |
| `m_aShootSounds.SINGLE` | `Weapon_AWP.Single` | `SoundData.single_shot` | `Weapon_AWP.Single` |

### 精度 / 后坐力数组

CS2 的数组 `[a, b]` 按 CSSO 既有约定拆为普通字段 `a` 与 `Alt` 字段 `b`
（已用 CSSO 的 AUG、SG 553、AWP 脚本与同一份 `weapons.vdata` 相同字段逐项核对）。

| CS2 字段 | `[a, b]` | CSSO 字段 | 普通 / Alt |
| --- | --- | --- | --- |
| `m_flSpread` | `[0.002, 0.002]` | `Spread` / `SpreadAlt` | 0.002000 / 0.002000 |
| `m_flInaccuracyCrouch` | `[0.0506, 0.0025]` | `InaccuracyCrouch` / `InaccuracyCrouchAlt` | 0.050600 / 0.002500 |
| `m_flInaccuracyStand` | `[0.0708, 0.0045]` | `InaccuracyStand` / `InaccuracyStandAlt` | 0.070800 / 0.004500 |
| `m_flInaccuracyJump` | `[0.13383, 0.13383]` | `InaccuracyJump` / `InaccuracyJumpAlt` | 0.133830 / 0.133830 |
| `m_flInaccuracyLand` | `[0.000307, 0.0001]` | `InaccuracyLand` / `InaccuracyLandAlt` | 0.000307 / 0.000100 |
| `m_flInaccuracyLadder` | `[0.1365, 0.1365]` | `InaccuracyLadder` / `InaccuracyLadderAlt` | 0.136500 / 0.136500 |
| `m_flInaccuracyFire` | `[0.05385, 0.05385]` | `InaccuracyFire` / `InaccuracyFireAlt` | 0.053850 / 0.053850 |
| `m_flInaccuracyMove` | `[0.17648, 0.15]` | `InaccuracyMove` / `InaccuracyMoveAlt` | 0.176480 / 0.150000 |
| `m_flRecoilAngle` | `[0.0, 0.0]` | `RecoilAngle` / `RecoilAngleAlt` | 0.0 / 0.0 |
| `m_flRecoilAngleVariance` | `[20.0, 20.0]` | `RecoilAngleVariance` / `RecoilAngleVarianceAlt` | 20 / 20 |
| `m_flRecoilMagnitude` | `[78.0, 25.0]` | `RecoilMagnitude` / `RecoilMagnitudeAlt` | 78 / 25 |
| `m_flRecoilMagnitudeVariance` | `[15.0, 2.0]` | `RecoilMagnitudeVariance` / `RecoilMagnitudeVarianceAlt` | 15 / 2 |

标量字段：`m_flInaccuracyJumpInitial=0.17286`、`m_flInaccuracyJumpApex=0.0`。

## 与模型/动画有关的转换说明

Valve 的 M14 条目为数据占位：`m_szWorldModel=""`、`m_szAnimSkeleton=""`、
`m_szAnimClass="weapon_temp"`，没有可用的模型、贴图或独立音效。CSSO 作为
Source 引擎模组必须有可加载的 `.mdl` 与动画扩展，因此占位方案是：

- `viewmodel` / `playermodel` / `MagazineModel`：CSSO 自带 SG 553 模型；
- `PlayerAnimationExtension "sg552"`：与 SG 553 模型匹配的动画；
- `IronSightEyePos`、`IronSightPivotAngle`、`IronSightDot`：SG 553 瞄具相机占位参数；
- 枪口火焰、抛壳、热痕、`PaintableMaterials`：SG 553 的现成配置；
- 开火声：采用泄露数据指定的 `Weapon_AWP.Single`；
- HUD 图标：新增 `materials/vgui/hud/svg/m14.svg`，为本扩展绘制的 M14 白色轮廓；
- 本地化：简中 / 英文 / 俄文添加 `CStrike_WPNHUD_M14` 与购买菜单描述。

## 未直接写入 CSSO 的字段

这些 CS2 字段/状态在 CSSO 2.1 的 WeaponData 解析器中没有对应键，或只属于 Source 2 动画实现：

- `m_flDeployDuration = 1.85`、`m_flDisallowAttackAfterReloadStartDuration = 0.466667`：
  武器脚本解析器不支持 `DeployDuration` 等键，切枪速度由模型动画决定；
- `m_flRecoveryTimeCrouchFinal = -1.0`、`m_flRecoveryTimeStandFinal = -1.0`：
  表示禁用，按 CSSO AWP 脚本习惯省略两个可选 Final 键；
- `m_nZoomLevels = 1`、`m_nZoomFOV1 = 90`、`m_flZoomTime0/1/2 = 0.06/0.1/0`：
  泄露数据的 taxonomy 为 `aimsight=true, noscope=true`，CSSO 对 AUG/SG 553 的
  相同 aimsight 配置使用 `IronsightCapable` + `IronSight*` 机械瞄具系统，
  而不是狙击镜 `ZoomLevels`；机械瞄具的 `IronSightFOV=75` 等已写入；
- `m_szWorldModel=""`、`m_szAnimSkeleton=""`：Valve 尚未提供模型，使用上述占位；
- `_not_pickable = 1`：实验数据默认不可购买；本扩展按需求将其开放为双方可购买的主武器。

## 主武器槽与购买菜单接入

- `weapon_m14.txt`：`WeaponType "Rifle"`、`bucket "0"`（主武器槽）、`AddonLocation "primary_rifle"`。
- `scripts/weapon_manifest.txt`（扩展内副本）：增加 `"weapon_cs_base" "weapon_m14"`。
- `scripts/playerloadout.txt`（扩展内副本）：在 `Rifles` 类别下增加 `m14` 条目，不限制阵营。
- 主武器购买轮盘的选择由游戏内 `LOADOUT → Rifles` 界面应用后写入 `csso/cfg/loadout.txt`。
  CSSO 2.1 的散装 `cfg/loadout_default.txt` 会被 VPK 中的默认配置遮蔽，直接改该文件
  实测不会更新轮盘；安装包因此不覆盖原始 cfg，安装后按说明在 LOADOUT 界面把 M14
  与一把默认步枪互换并点 Apply 即可（T/CT 各设置一次，保持 Selected Items 为 6 把）。

## 验证记录

- 安装到 `D:\Counter-Strike Source\csso\custom\csso_m14` 后，WIN32 客户端启动 v2.1。
- 主菜单 LOADOUT → Rifles：T 方与 CT 方均出现可选 `M14`（主武器列表）。
- 在 LOADOUT 界面用 M14 替换一把默认主武器并 Apply 后，`csso/cfg/loadout.txt` 已实际保存
  双方各 6 把、包含 `"m14" "1"` 的主武器选择。
- WIN32 本地 `de_dust2_go` 对局：`give weapon_m14` 成功，玩家第一人称持枪、HUD 右侧主武器槽
  显示手绘 M14 图标与 `M14` 名称。
- 实机对局日志中有 3 次 `+$50 for neutralizing an enemy with the M14`，说明武器可正常开火、
  命中、击杀并结算击杀奖励。实机截图保存在工作区 `artifacts/M14-live-preview.png`。
- 该次实机验证使用的旧版脚本曾写入 `MagazinesMax=1`，HUD 显示 `5 /1`；已核对 CSSO
  对同属“按发数备弹、逐发装填”的霰弹枪脚本均不设置 `MagazinesMax`，故最终版已移除该行。
- 最终版 `weapon_m14.txt` 已通过静态校验（102 个字段、括号/键名/数值、清单、
  三语本地化、SVG 与 ZIP 完整性）。修正 `MagazinesMax` 后的 `5 /5` HUD 显示与通过
  LOADOUT 轮盘直接购买，因测试时用户主动接管了运行中的 WIN32 对局，未再强行重启复核，
  按实际对局反馈为准。
- WIN64 客户端在本机因缺少 Steam 安全连接会提示 insecure mode；用户指定使用 WIN32 验证对局。
