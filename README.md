# CSSO 2.1 自定义武器扩展包（M14 · 双发短喷 · MINIGUN · RPG-7）

给 **Counter-Strike: Source Offensive (CSSO) 2.1** 添加的四把自定义武器。整个扩展以标准 `csso/custom/<addon>/` 覆盖方式挂载，不修改游戏本体 VPK，复制文件夹即可安装。

> Custom weapon addon for CSSO 2.1 — **M14**, **Shorty (双发短喷)**, **MINIGUN** and **RPG-7**. Drop `csso/custom/csso_m14/` into your game's `csso/custom/` folder. Scripts, localization and docs are in Chinese (with English source comments in the weapon scripts).

## 包含的武器

| 武器 | 槽位 / 购买分类 | 价格 | 核心数据 | 数据来源 | 占位模型 / 音效 |
| --- | --- | --- | --- | --- | --- |
| **M14** | 主武器 / Rifles | $4100 | 半自动，115 伤害，4.0× 爆头，5 发弹匣 + 5 发备弹，逐发装填，可机瞄 | Valve CS2 `weapons.vdata` 泄露配置（commit `10f3693c`） | SG553 |
| **双发短喷 / Shorty** | 副武器 / Pistols | $300 | 半自动，2 发弹匣 + 6 发备弹，15 颗弹丸/发，3 发/秒，逐发装填 | VALORANT Shorty（valorant-api.com） | SAWED-OFF |
| **MINIGUN** | 主武器 / Heavy | $6000 | 全自动，CycleTime 0.05（约 1200 发/分），37 伤害，4.0× 爆头，护甲系数 1.45，200 发弹链 + 200 发备弹，圆形散布、极低后坐，移速 140 | 参考 CSOL 终结者 M134，其余按 CSSO 现役重机枪（M249 / Negev）基线补齐 | M249 |
| **RPG-7** | 主武器 / Heavy | $3000 | 手雷类武器（基类 `weapon_hegrenade`）：发射真实的 **HE 手榴弹实体**，飞行 / 弹跳 / 引信到期爆炸并造成范围伤害；爆炸伤害 300、半径 1024（约 26 m）、投掷初速 2200、移速 190；每次购买 1 枚，投出后武器消耗 | 设计数据来自 COD MWII 2022 的 RPG-7（单发、1 发弹匣、解锁 32 级）；爆炸模型取 CSSO 原版 HE 手榴弹 | 第一人称 AWP；弹丸 / 第三人为 HE 手榴弹（`w_eq_hegrenade.mdl`）；手雷投掷动作与音效 |

四把武器共用同一份 `weapon_manifest.txt`、`playerloadout.txt` 和三语本地化，已合并在一起，不会互相覆盖。

## 安装

1. 关闭游戏。
2. 把本仓库里的 `csso/custom/csso_m14/` 整个文件夹复制到游戏目录的 `csso/custom/` 下（已有旧版则合并覆盖）。
3. 启动游戏，进入 **LOADOUT** 把新武器选进对应分类（各分类需要保持固定数量，例如 Heavy 为 5 项），T / CT 各设置一次。
4. 对局内按 **B** 打开购买菜单即可看到并购买；M14 在 Rifles，双发短喷在 Pistols，MINIGUN 与 RPG-7 在 Heavy。

> 仓库不包含 `csso/cfg/loadout.txt`（属于个人配置）。想直接生效就在 LOADOUT 界面里调整，或者手动把对应分类里的某一项替换成 `"m14"` / `"shorty"` / `"minigun"` / `"rpg"`。
>
> 文件夹名 `csso_m14` 是历史名字（最初只含 M14）。四把武器**必须放在同一个 addon 文件夹里**，不要拆成多个文件夹或改名复制多份——它们都覆盖同名的 manifest / loadout / resource 文件，拆开会导致后加载的覆盖先加载的。

## 仓库结构

```
csso/custom/csso_m14/
├── scripts/
│   ├── weapon_manifest.txt      # 武器注册表（在官方基础上追加 m14 / shorty / minigun / rpg）
│   ├── playerloadout.txt        # 购买菜单与 LOADOUT 条目
│   ├── weapon_m14.txt           # M14 武器脚本
│   ├── weapon_shorty.txt        # 双发短喷武器脚本
│   ├── weapon_minigun.txt       # MINIGUN 武器脚本
│   └── weapon_rpg.txt           # RPG-7 武器脚本
├── resource/
│   ├── csso_english.txt         # 本地化（UTF-16 LE + BOM + CRLF，原文件基础上追加令牌）
│   ├── csso_schinese.txt
│   └── csso_russian.txt
├── materials/vgui/hud/svg/      # HUD / 购买菜单图标（自绘白色剪影）
│   ├── m14.svg
│   ├── shorty.svg
│   ├── minigun.svg
│   └── rpg.svg
├── materials/models/weapons/rpg_rocket/   # RPG 独立火箭弹模型的材质（来自 HL2）
│   ├── missile side.vmt
│   └── missile side.vtf
├── README.txt                   # 包内速查说明
├── README_Shorty.txt            # 双发短喷安装说明
├── VALVE_weapon_m14_snapshot.txt   # CS2 weapons.vdata 中 M14 原始块摘录
├── VALORANT_shorty_stats.json      # VALORANT 接口原始字段摘录
├── 数据来源与字段对照.md            # M14 字段逐项对照
├── 数据来源与字段对照_双发短喷.md    # Shorty 字段逐项对照
├── 数据来源与字段对照_MINIGUN.md     # MINIGUN 设计依据与字段对照
└── 数据来源与字段对照_RPG.md         # RPG-7 设计依据与字段对照

sourcemod/                            # 可选：SourceMod 插件（RPG 独立火箭弹）
├── csso_rpg_straight.sp              # SourcePawn 源码
├── csso_rpg_straight.smx             # 编译产物（SourceMod 1.13）
├── csso_rpg_straight.cfg             # 默认配置（放到 csso/cfg/sourcemod/）
├── configs/csso_rpg_rocket.cfg       # ROCKET_MODEL 开关与模型路径
└── data/rpg_rocket/                  # HL2 火箭弹模型（w_missile_closed.*）
```

## SourceMod 插件：RPG 独立火箭弹（可选）

脚本层改不了手榴弹的物理（重力、弹跳、引信），所以另配了一个 SourceMod 插件 `csso_rpg_straight`。从 2.0.0 起，RPG-7 发射的不再是 HE 手榴弹，而是一枚**独立的火箭弹实体**：

- 用 `info_target` 实体承载 **半条命 2 的火箭弹模型** `models/weapons/w_missile_closed.mdl`（随包带 `w_missile_closed.vvd / .dx90.vtx / .phy` 与材质 `materials/models/weapons/rpg_rocket/`），模型长轴沿 +Y、弹头朝 +Y，由插件按飞行方向自动对准。
- 监听 `grenade_thrown`：识别到 `weapon_rpg` 开火后，**移除原版抛出的 HE 手榴弹**，在玩家眼前生成火箭弹，并消耗掉发射筒（一次性发射器，打一发后需要重新购买）。
- 每帧沿视线方向以 `sm_rpg_straight_speed`（默认 2500 单位/秒）直线步进，**无重力、无反弹**，也不会定时自爆；只有撞到墙 / 障碍 / 玩家才爆炸（`sm_rpg_straight_fuse` 默认为 0 = 关闭计时自爆，只有手动设成正数才启用）。
- 每帧用射线扫描本帧的飞行线段，命中世界 / 玩家 / 实体即在该点引爆；爆炸是独立的 `env_explosion`，半径 `sm_rpg_straight_radius`（默认 1024）、伤害 `sm_rpg_straight_damage`（默认 300），**与手雷的 WeaponData 无关**。
- `addons/sourcemod/configs/csso_rpg_rocket.cfg` 里 `ROCKET_MODEL 1` 为默认的独立火箭弹；改成 `0` 则退回旧行为：不生成模型、使用手雷实体并把它改成直线弹道。

安装（需要游戏目录已装好 SourceMod，即 `csso/addons/` 下有 `metamod` 与 `sourcemod`）：

1. `sourcemod/csso_rpg_straight.smx` → `csso/addons/sourcemod/plugins/`
2. `sourcemod/csso_rpg_straight.sp` → `csso/addons/sourcemod/scripting/`（想自己改代码时用）
3. `sourcemod/csso_rpg_straight.cfg` → `csso/cfg/sourcemod/`（不复制也行，首次加载会自动生成默认配置）
4. `sourcemod/configs/csso_rpg_rocket.cfg` → `csso/addons/sourcemod/configs/`
5. `sourcemod/data/rpg_rocket/` → `csso/addons/sourcemod/data/rpg_rocket/`
6. 材质目录 `csso/custom/csso_m14/materials/models/weapons/rpg_rocket/` 随扩展包一起安装即可（模型通过 `csso/custom/csso_m14/` 的搜索路径读取）
7. 进游戏后在控制台 `sm plugins list` 应能看到 `CSSO RPG Straight Rocket`。

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_rpg_straight_enabled` | `1` | 总开关，0 = 完全恢复原版 HE 手榴弹 / 抛物线 |
| `sm_rpg_straight_speed` | `2500.0` | 火箭弹直线飞行速度（单位/秒） |
| `sm_rpg_straight_fuse` | `0.0` | 计时自爆秒数，**0 = 关闭**（火箭弹只在撞到墙 / 障碍时爆炸）；设为正数才会超时自爆 |
| `sm_rpg_straight_radius` | `1024.0` | 火箭弹爆炸半径（独立于手雷，约 26 m） |
| `sm_rpg_straight_damage` | `300.0` | 火箭弹爆炸中心伤害（独立于手雷） |
| `sm_rpg_straight_impact` | `1` | 1 = 首次碰撞即引爆（不反弹），0 = 直接穿过障碍 |
| `sm_rpg_straight_debug` | `0` | 1 = 服务器控制台打印发射 / 命中 / 爆炸日志 |

## 文档

- [M14 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照.md)
- [双发短喷数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_双发短喷.md)
- [MINIGUN 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_MINIGUN.md)
- [RPG-7 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_RPG.md)

## 已知限制

- **模型与音效均为占位**：CSSO 2.1 本体没有这四把武器的专用资源，分别复用 SG553、SAWED-OFF、M249、AWP 的模型 / 动作 / 枪声 / 特效；替换成真实模型时只需改对应 `weapon_*.txt` 里的 `viewmodel` / `playermodel` / `PaintableMaterials` 等字段。
- **MINIGUN 的转管预热无法复现**：CSSO 2.1 的 `WeaponData` 没有预热 / 起转字段和对应动画状态，目前只能用「首发散布比 Negev 更松 + 连射膨胀更大」做近似。
- **RPG-7 的发射机制**：脚本层仍是 `weapon_hegrenade` 基类（不装插件时开火 = 原版 HE 手榴弹）；装了 `csso_rpg_straight` 插件后，开火改为发射独立火箭弹实体（HL2 模型）、直线无反弹、命中即爆，爆炸半径 1024、伤害 300，且每次开火消耗发射筒（每次购买打 1 发）。第一人称 AWP 占位模型没有拔栓 / 投掷动作，持枪时动作会静止。
- 自定义武器依赖 CSSO 2.1 的 `custom/` 挂载机制与自定义 manifest 支持，原版 CS:S 不适用。
- 本地化覆盖了 `csso_english / schinese / russian` 三个文件，升级 CSSO 本体后如果官方改了这些文件，需要重新合并令牌。

## 数据来源与声明

- M14：[SteamTracking/GameTracking-CS2](https://github.com/SteamTracking/GameTracking-CS2) `game/csgo/pak01_dir/scripts/weapons.vdata`（commit `10f3693c`，2026-09-23 快照）。
- Shorty：[valorant-api.com/v1/weapons](https://valorant-api.com/v1/weapons)（2026-12-24 获取）及 VALORANT Wiki 储备弹药数据。
- MINIGUN：CSOL「终结者 M134」公开资料（200 发、约 1.1 秒预热、无甲头 148 / 胸 37、满甲胸 27、圆形散布、后坐极小、机动性差），其余按 CSSO 2.1 重机枪基线。
- RPG-7：Call of Duty Wiki「RPG-7」页 MWII（2022）条目（Launcher、单发、1 发火箭弹、解锁等级 32、代号 `la_rpapa7`）；爆炸伤害 / 半径 / 护甲系数与独立火箭弹模型取自 Half-Life 2（`models/weapons/w_missile_closed.mdl` 及 `materials/models/weapons/stinger_missile/missile side.vtf`），投掷初速 / 移速 / 价格等标注为占位。

本仓库只包含武器脚本、本地化文本、自绘 SVG 图标与文档；Counter-Strike、CSSO、VALORANT、CSOL 等名称与游戏素材版权归各自权利人所有，仅供学习与个人联机使用。

## 更新记录

- 2026-12-24：`csso_rpg_straight` 升级到 2.0.2——RPG 火箭弹**取消 3 秒定时爆炸**：`sm_rpg_straight_fuse` 默认改为 `0.0`（0 = 关闭计时自爆），只有撞到墙 / 障碍 / 玩家才引爆；实心命中检测仍保留，新增 120 秒无命中安全清理（仅移除实体、不爆炸不伤害）。同步更新 `cfg/sourcemod/csso_rpg_straight.cfg`。
- 2026-12-24：`csso_rpg_straight` 升级到 2.0.1，修复 RPG-7「开火后瞬间原地爆炸」——`TraceFilter_Rocket` 现在排除投掷者本人与火箭弹 `info_target` 自身（原先玩家会被自身碰撞盒挡住，第一帧就命中自己）；`TraceSegment` 改传独立的命中输出数组 `hitPos`（原先 `endPos` 同时作输入与输出被互相覆盖）；新增 `FindClearLaunchPoint`，发射点自动前移到投掷者碰撞盒之外且不在固体笔刷内。
- 2026-12-24：`csso_rpg_straight` 升级到 2.0.0——RPG-7 改为发射**独立的 HL2 火箭弹实体**（`info_target` + `models/weapons/w_missile_closed.mdl`，材质 `materials/models/weapons/rpg_rocket/`），不再依赖 HE 手榴弹的飞行 / 引信 / 弹跳 / 爆炸数据；爆炸改用独立的 `env_explosion`（半径 1024、伤害 300），移除原版抛出的 HE 手榴弹并消耗发射筒；新增 `sm_rpg_straight_radius` / `sm_rpg_straight_damage` 与 `configs/csso_rpg_rocket.cfg`（`ROCKET_MODEL` 开关）。
- 2026-12-24：新增 SourceMod 插件 `csso_rpg_straight`（`sourcemod/`）：RPG-7 发射的 HE 手榴弹改为无重力、无反弹的直线弹道，首次碰撞即引爆，速度 / 引信 / 开关均可通过 ConVar 调整。
- 2026-12-24：加强 RPG-7 爆炸：`Damage` 160 → 300、`Range`（爆炸半径）350 → 1024 单位（约 26 m，原版 HE 手榴弹的约 3 倍）；同步更新 `weapon_rpg.txt` 注释、`README.txt`、仓库 README 与 `数据来源与字段对照_RPG.md`。
- 2026-12-24：RPG-7 改为发射**真实 HE 手榴弹**：`weapon_manifest.txt` 中 `weapon_rpg` 的基类由 `weapon_cs_base` 改为 `weapon_hegrenade`，`weapon_rpg.txt` 重写为手雷类脚本（`WeaponType "Grenade"`、`AMMO_TYPE_HEGRENADE`、`ThrowVelocity 2200`、`Damage 160`、`Range 350`、`ITEM_FLAG_EXHAUSTIBLE`，`playermodel` 改用 `w_eq_hegrenade.mdl`，音效改用原版手榴弹投掷 / 弹跳 / 爆炸），价格下调为 $3000；三语购买描述与 `数据来源与字段对照_RPG.md`、README 同步更新。现为单发消耗：每次购买 1 枚手榴弹。
- 2026-12-24：新增第四把武器 **RPG-7**（Heavy，$5000）。设计数据来自 COD MWII 2022 的 RPG-7，纯脚本近似实现单发直击高伤害火箭筒；新增 `weapon_rpg.txt`、`rpg.svg`、三语令牌 `CStrike_WPNHUD_RPG` / `CStrike_BuyMenu_Description_RPG`，注册进 manifest / playerloadout，本机 `cfg/loadout.txt` 把双方 Heavy 的 `m249` 换成 `rpg`；数据来源与占位说明见 `数据来源与字段对照_RPG.md`。
- 2026-12-24：重画 M14 与双发短喷的 HUD 图标（`m14.svg`、`shorty.svg`），改为更接近原枪的实心剪影：M14 补齐枪托底板、前倾弹匣、护圈 + 扳机、导气管、可调照门、带耳准星、开槽消焰器与前后背带环；双发短喷重画为上下双管 + 顶部瞄准肋条 + 准星珠 + 枪管箍 + 木制前护木 + 后倾握把 + 外露击锤。MINIGUN 图标未改动。
