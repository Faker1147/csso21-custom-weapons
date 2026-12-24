# RPG-7 — 数据来源与字段对照

## 定位与设计来源

- 武器：**RPG-7**（单发肩射火箭筒），设计数据来自 **Call of Duty: Modern Warfare II（2022）**
  的发射器 **RPG-7**（内部代号 `la_rpapa7`，Launcher 分类，解锁等级 32，单发，管内 1 发火箭弹）。
- MWII（2022）官方只公开了「发射器 / 单发 / 1 发弹匣 / 解锁等级」这几项，**没有公布**
  伤害、爆炸半径、换弹时间、弹速、移速、备弹等数值；其余字段按 CSSO 2.1 现役 HE 手榴弹的
  爆炸模型与重武器基线补齐，并在下文逐项标注为占位。
- **弹丸 = 真实手榴弹（HE 手榴弹实体）**：CSSO 2.1 的普通枪械（`weapon_cs_base`）没有「生成弹丸」
  字段，只有手雷类武器（`weapon_hegrenade` 基类）会生成真正的投掷物实体。因此本扩展把
  `weapon_rpg` 在 `weapon_manifest.txt` 里的基类从 `weapon_cs_base` 改为 **`weapon_hegrenade`**，
  开火时按手雷机制**发射一枚真实的 HE 手榴弹**（`CWeaponHEGrenadeProjectile`）：手榴弹飞出、
  落地弹跳、引信到期爆炸并造成真正的范围伤害——不再是以前那种即时命中的假「子弹」。

## 核心数据对照

| 设计项 | 取值 | `weapon_rpg.txt` 字段 | 来源 / 说明 |
| --- | --- | --- | --- |
| 武器基类 | HE 手榴弹 | `weapon_manifest.txt`：`"weapon_hegrenade" "weapon_rpg"` | 决定弹丸为真实 HE 手榴弹实体（原为 `weapon_cs_base` 直射） |
| 分类 | 手雷类 → Heavy | `WeaponType` `"Grenade"`、`bucket` `0` | 仍是主武器槽、Heavy 购买分类 |
| 射击模式 | 单发（按住拔栓、松开投出） | 手雷基类机制 | MWII 2022：Single-shot |
| 弹丸 / 弹匣 | 1 枚 HE 手榴弹 | `clip_size` `-1`、`default_clip` `1`、`primary_ammo` `"AMMO_TYPE_HEGRENADE"` | 走手雷弹药池，与手雷脚本一致 |
| 备弹 / 消耗 | 每次购买 1 枚，投出后武器消耗 | `ITEM_FLAG_EXHAUSTIBLE` `1` | HE 手雷弹药池上限为 1（`ammo_grenade_limit_default`），无法像枪械那样带备弹 |
| 爆炸伤害 | 300 | `Damage` `300` | 加强后的 RPG 爆炸伤害：满血带甲中心伤害 300 × 1.475 × 0.5 = 221，中心必杀且边缘伤害更高 |
| 爆炸半径 | 1024 单位（约 26 m） | `Range` `1024.0` | 加强后的 RPG 爆炸半径，约为原版 HE 手榴弹（350 单位 / 8.9 m）的 3 倍 |
| 护甲系数 | 1.475 | `WeaponArmorRatio` `1.475` | 同原版 HE 手榴弹 |
| 穿透 | 1 | `Penetration` `1` | 同原版 HE 手榴弹 |
| 投掷速度 | 2200 单位/秒 | `ThrowVelocity` `2200.0` | 占位：原版手雷为 750 的抛物线；2200 让手榴弹近似火箭般平直高速飞出（仍有重力下坠） |
| 移动速度 | 190 | `MaxPlayerSpeed` `190` | 占位：比 AWP（200）略慢，体现重型发射器 |
| 价格 | $3000 | `WeaponPrice` `3000` | 占位：改为单发消耗后从 $5000 下调 |
| 击杀奖励 | $100 | `KillAward` `100` | 同 AWP 的高价值单发武器奖励 |
| 负重 | 40 | `weight` `40` | 占位：比 AWP（30）、MINIGUN（35）更重 |
| 死亡掉落 | 掉落即活 | `DropLiveWhenOwnerDies` `1` | 同原版 HE 手榴弹 |
| 无线电喊话 | Fire in the hole | `RadioUseSound` `Radio.FireInTheHole`、`RadioUseSubtitle` `#CStrike_TitlesTXT_Fire_in_the_hole` | 同原版 HE 手榴弹 |
| HUD 名称 | `#CStrike_WPNHUD_RPG` | `printname` | 三语均为 `RPG-7` |

### 已删除的旧直射字段

改用手雷基类后，原 `weapon_cs_base` 的直射相关字段（`FullAuto`、`CycleTime`、`Spread` /
`Inaccuracy*` / `Recoil*`、`RangeModifier`、`HeadshotMultiplier`、`ReserveAmmoMax`、`TracerEffect`、
`MuzzleFlashEffect*`、`EjectBrassEffect`、`HeatEffect`、`AddonLocation` 等）已全部移除：
命中与伤害完全由 HE 手榴弹爆炸结算，不再有直射判定、弹道散布与后坐力。

### 机制说明与限制

- **真实爆炸与范围伤害**：命中/落地后按原版 HE 手榴弹的爆炸逻辑结算（引信到期爆炸，范围伤害 + 护甲结算）；当前为加强版数值：伤害 300、半径 1024 单位（约 26 m）。
- **引信时间不可调**：`WeaponData` 没有引信 / 爆炸延迟字段，手榴弹使用原版 HE 的固定引信（约 1.5 秒）；
  因此它可能在飞行途中或落地弹跳后爆炸，而不是「碰触即炸」。
- **仍有重力**：手榴弹受 `sv_gravity` 影响，远距离会有可见下坠；2200 的初速只把弧线拉平、拉长。
- **单发消耗**：HE 手雷弹药池上限为 1，投出一枚后弹药归零，武器按 `ITEM_FLAG_EXHAUSTIBLE` 自动消耗；
  需要再次购买（$3000）。想连发只能改服务器手雷上限或另做弹药池（脚本层做不到自定义弹药类型）。
- **第一人称模型 / 动作**：`viewmodel` 仍是 AWP 占位（保留 RPG 长发射筒的观感），但 AWP 模型没有
  「拔栓 / 投掷」动作，第一人称持枪时动作会保持静止；`playermodel` 改为 HE 手榴弹世界模型，
  这样飞出去的弹丸与第三人称手里拿的都是真实手榴弹（`w_eq_hegrenade.mdl`）。
- **无尾焰背喷 / 无火箭拖尾**：脚本层没有对应挂点与特效字段。

## 占位资源（模型 / 音效 / 动画）

CSSO 2.1 内没有火箭筒 / RPG 的模型、动作或音效（已检索 `csso_pak_dir.vpk`、`csso_hd_pak_dir.vpk`
与全部 `scripts/weapon_*.txt`，无 `rpg` / `rocket` / `launcher` 可用条目；`weapon_rpg`、`rpg_round`
只是引擎残留的 HL2 实体名字符串，没有可用脚本与资源）。因此：

| 项目 | 占位来源 | 字段 / 文件 |
| --- | --- | --- |
| 第一人称模型 | CSSO AWP（长身管武器，轮廓相对接近） | `viewmodel` = `models/weapons/v_snip_awp.mdl` |
| 弹丸 / 第三人称模型 | 原版 HE 手榴弹（**即发射出去的手榴弹**） | `playermodel` = `models/weapons/w_eq_hegrenade.mdl` |
| 玩家动作 | 手雷投掷动作 | `PlayerAnimationExtension` `"gren"` |
| 音效 | 原版 HE 手榴弹：投掷 / 弹跳 / 爆炸 | `SoundData`：`Weapon_HEGrenade.Throw`、`Weapon_HEGrenade.Bounce`、`BaseGrenade.Explode` |
| HUD / 购买菜单图标 | 本扩展新绘 | `materials/vgui/hud/svg/rpg.svg`（后部喇叭形喷口 + 发射管 + 木质隔热套 + 瞄具 + 前后照门 + 后倾握把 + 护圈扳机 + 背带环 + 枪口环 + 外露大弹头，白色剪影 110×32） |

## 本地化

三个语言文件（UTF-16 LE + BOM + CRLF，保持原编码）各新增 2 个令牌：

| 令牌 | English | 简体中文 | Русский |
| --- | --- | --- | --- |
| `CStrike_WPNHUD_RPG` | RPG-7 | RPG-7 | RPG-7 |
| `CStrike_BuyMenu_Description_RPG` | Single-shot launcher that fires a live HE hand grenade: fast flat flight, real explosion with splash damage, heavy handling, one grenade per purchase. | 单发火箭筒：发射一枚真正的 HE 手榴弹，弹道平直、爆炸带范围伤害；每次购买仅 1 发，携行笨重。 | Однозарядный гранатомёт, стреляющий боевой осколочной гранатой: быстрый полёт, настоящий взрыв с уроном по площади, но одна граната за покупку и тяжёлое обращение. |

## 注册位置

- `scripts/weapon_manifest.txt`：在 `weapon_revolver` 之后注册 `"weapon_hegrenade"  "weapon_rpg"`（基类为手雷类，保持字母序）。
- `scripts/playerloadout.txt`：`Heavy` 分类在 `minigun` 之后有 `rpg` 条目（名称 / 描述指向上述令牌）。
- `cfg/loadout.txt`：本机双方 `Heavy` 配置的 `m249` 已替换为 `rpg`（保持 `numitemsrequired = 5`）；
  原文件备份在 `backup_pre_rpg/cfg/loadout.txt`（工作区），也可在游戏内 LOADOUT 界面自行调整。
  想换回 M249 或保留其它组合，直接改 `cfg/loadout.txt` 对应分类的 5 个键即可。
