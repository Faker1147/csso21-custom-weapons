# RPG-7 — 数据来源与字段对照

## 定位与设计来源

- 武器：**RPG-7**（单发肩射火箭筒），设计数据来自 **Call of Duty: Modern Warfare II（2022）**
  的发射器 **RPG-7**（内部代号 `la_rpapa7`，Launcher 分类，解锁等级 32，单发，管内 1 发火箭弹）。
- MWII（2022）官方只公开了「发射器 / 单发 / 1 发弹匣 / 解锁等级」这几项，**没有公布**
  伤害、爆炸半径、换弹时间、弹速、移速、备弹等数值。因此其余字段按以下两级来源补齐，
  并在下文逐项标注：
  1. 同系列《现代战争》作品公开的 RPG-7 数值（MW3 2011 / CoD4 换弹 3.29 s、MW 2019 直击 275、1+1 备弹）；
  2. CSSO 2.1 现役单发重武器基线（AWP）。
- **纯脚本近似**：已核对 `csso/bin/win32/server.dll` 的全部 `WeaponData` 键，CSSO 2.1 **没有**
  火箭弹实体、弹丸速度、爆炸半径、范围伤害、后坐喷焰等字段。因此本扩展把 RPG 做成
  「单发、直击超高伤害、长循环、巨大后坐、枪口烟雾」的大号单发步枪——**没有真正的爆炸与范围伤害**。

## 核心数据对照

| 设计项 | 取值 | `weapon_rpg.txt` 字段 | 来源 / 说明 |
| --- | --- | --- | --- |
| 分类 | 发射器 → Heavy | `WeaponType` `"Rifle"`、`bucket` `0` | CSSO 没有 Launcher 类型，`"Rifle"` 是最接近的主武器类型；购买分类由 `playerloadout.txt` 的 Heavy 决定 |
| 射击模式 | 单发 | `FullAuto` `0` | MWII 2022：Single-shot |
| 弹匣容量 | 1 发 | `clip_size` `1` | MWII 2022：1 rocket |
| 备弹 | 3 发（1 + 3 = 共 4 发） | `ReserveAmmoMax` `3` | MWII 未公开；按发数计，不写 `MagazinesMax`（同 M14 / 短喷 / MINIGUN 约定） |
| 基础伤害 | 300 | `Damage` `300` | 占位：MW 2019 直击 275、MW3 2011 直击 1000；取 300 保证直击必杀 |
| 爆头倍率 | 1.0×（无加成） | `HeadshotMultiplier` `1.0` | 火箭直击不区分部位 |
| 护甲系数 | 2.0 | `WeaponArmorRatio` `2.0` | 占位：直击无视护甲，满甲 / 四肢也一枪击杀 |
| 穿透 | 0.0 | `Penetration` `0.0` | 火箭不穿墙（同雪球 / 烟雾弹的 0 值写法） |
| 射程 / 衰减 | 8192 / 0.99 | `Range` `8192.0`、`RangeModifier` `0.99` | Source 为指数衰减，0.99 是最平的本体现役值，保证远距离直击仍必杀 |
| 循环 / 装填节奏 | 3.29 s | `CycleTime` `3.29` | 占位：CoD RPG-7 公开换弹时间 3.292 s（MW3 2011 / CoD4 / BO1） |
| 移动速度 | 190 | `MaxPlayerSpeed` `190` | 占位：比 AWP（200）略慢，体现重型发射器 |
| 开火移速系数 | 0.5 | `AttackMoveSpeedFactor` `0.5` | Negev 同款基线 |
| 价格 | $5000 | `WeaponPrice` `5000` | 占位：介于 AWP（$4750）与 MINIGUN（$6000）之间 |
| 击杀奖励 | $100 | `KillAward` `100` | 同 AWP 的高价值单发武器奖励 |
| 军备竞赛随机 | 关闭 | `AvailableInGunGameRandom` `0` | 不进入随机武器池 |
| 负重 | 40 | `weight` `40` | 占位：比 AWP（30）、MINIGUN（35）更重 |
| 弹药类型 | .338 占位 | `primary_ammo` `"BULLET_PLAYER_338MAG"` | 跟随 AWP 占位资源 |
| HUD 名称 | `#CStrike_WPNHUD_RPG` | `printname` | 三语均为 `RPG-7` |

### 散布与后坐力（占位，按 AWP / 霰弹枪基线放宽）

| 字段 | 写入值 | 说明 |
| --- | --- | --- |
| `Spread` | 0.002000 | 通用基础散布上限 |
| `InaccuracyCrouch` / `InaccuracyStand` | 0.010 / 0.013 | 腰射锥比 AWP 更松，体现无依托肩射 |
| `InaccuracyFire` | 0.060 | 单发后大幅膨胀 |
| `InaccuracyMove` / `Jump` / `JumpInitial` / `Land` / `Ladder` | 0.18 / 0.25 / 0.15 / 0.0004 / 0.14 | 占位基线 |
| `RecoilAngle` / `RecoilAngleVariance` | 0 / 20 | 单发大后坐，水平随机 |
| `RecoilMagnitude` / `Variance` | 300 / 40 | 远高于 AWP（78）与霰弹枪（143） |
| `RecoilSeed` | 7 | 取自型号 RPG-**7** |
| `RecoveryTimeCrouch` / `Stand` | 0.45 / 0.60 | 比 AWP（0.25 / 0.35）更慢 |
| `RecoveryTransitionStartBullet` / `EndBullet` | 2 / 5 | 基线 |
| `FlinchVelocityModifierLarge` / `Small` | 0.4 / 0.5 | 基线 |
| `CrosshairMinDistance` / `DeltaDistance` | 6 / 3 | 基线 |
| `TimeToIdle` / `IdleInterval` | 2.0 / 60.0 | 同 AWP |

### 无法复现的机制

- **火箭弹与爆炸**：CSSO 2.1 的武器系统只有即时命中（hitscan）子弹，没有独立弹丸实体、
  飞行速度、重力下坠、爆炸半径与范围伤害字段，也没有爆炸伤害衰减。当前 RPG 的「火箭」
  是一发即时命中的高伤害直射，命中即结算，没有爆炸特效与溅射。
- **背喷 / 尾焰**：RPG-7 发射时后方有尾焰喷流，脚本层没有对应机制与特效挂点。
- **镜 / 机瞄**：AWP 占位模型自带瞄准镜，但未写 `ZoomLevels`，按不开镜的腰射武器处理。

## 占位资源（模型 / 音效 / 动画）

CSSO 2.1 内没有火箭筒 / RPG 的模型、动作或音效（已检索 `csso_pak_dir.vpk`、`csso_hd_pak_dir.vpk`
与全部 `scripts/weapon_*.txt`，无 `rpg` / `rocket` / `launcher` 可用条目；`weapon_rpg`、`rpg_round`
只是引擎残留的 HL2 实体名字符串，没有可用脚本与资源）。因此：

| 项目 | 占位来源 | 字段 / 文件 |
| --- | --- | --- |
| 第一人称 / 世界模型 / 弹匣模型 | CSSO AWP（同为长身管单发武器，轮廓相对接近） | `models/weapons/v_snip_awp.mdl`、`w_snip_awp.mdl`、`w_snip_awp_mag.mdl` |
| 玩家动作 | `awp` | `PlayerAnimationExtension` |
| 枪口焰 / 曳光 / 烟雾 | AWP 同款（无抛壳，火箭不抛壳） | `weapon_muzzle_flash_awp`、`weapon_tracers_rifle`、`weapon_muzzle_smoke`（`HeatPerShot` 3.0） |
| 枪声 | AWP 单发事件 | `SoundData.single_shot` = `Weapon_AWP.Single` |
| 皮肤涂装材质 | AWP | `PaintableMaterials.material0` |
| 持枪挂点 | 狙击枪挂点 | `AddonLocation` `"primary_sniper"`、`AddonScale` `0.9` |
| HUD / 购买菜单图标 | 本扩展新绘 | `materials/vgui/hud/svg/rpg.svg`（后部喇叭形喷口 + 发射管 + 木质隔热套 + 瞄具 + 前后照门 + 后倾握把 + 护圈扳机 + 背带环 + 枪口环 + 外露大弹头，白色剪影 110×32） |

## 本地化

三个语言文件（UTF-16 LE + BOM + CRLF，保持原编码）各新增 2 个令牌：

| 令牌 | English | 简体中文 | Русский |
| --- | --- | --- | --- |
| `CStrike_WPNHUD_RPG` | RPG-7 | RPG-7 | RPG-7 |
| `CStrike_BuyMenu_Description_RPG` | Single-shot rocket launcher: one rocket in the tube, devastating direct hits and heavy recoil, but slow to carry and reload. | 单发火箭筒：发射管内装填 1 发火箭弹，直击威力极高、后坐力巨大，但携行与装填缓慢。 | Однозарядный реактивный гранатомёт: одна ракета в трубе, сокрушительный урон при прямом попадании и мощная отдача, но оружие тяжёлое и перезаряжается медленно. |

## 注册位置

- `scripts/weapon_manifest.txt`：在 `weapon_revolver` 之后新增 `"weapon_cs_base"  "weapon_rpg"`（保持字母序）。
- `scripts/playerloadout.txt`：`Heavy` 分类在 `minigun` 之后新增 `rpg` 条目（名称 / 描述指向上述令牌）。
- `cfg/loadout.txt`：本机双方 `Heavy` 配置的 `m249` 已替换为 `rpg`（保持 `numitemsrequired = 5`）；
  原文件备份在 `backup_pre_rpg/cfg/loadout.txt`（工作区），也可在游戏内 LOADOUT 界面自行调整。
  想换回 M249 或保留其它组合，直接改 `cfg/loadout.txt` 对应分类的 5 个键即可。
