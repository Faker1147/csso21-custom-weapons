# CSSO 2.1 自定义武器扩展包（M14 · 双发短喷 · MINIGUN · RPG-7）

给 **Counter-Strike: Source Offensive (CSSO) 2.1** 添加的四把自定义武器。整个扩展以标准 `csso/custom/<addon>/` 覆盖方式挂载，不修改游戏本体 VPK，复制文件夹即可安装。

> Custom weapon addon for CSSO 2.1 — **M14**, **Shorty (双发短喷)**, **MINIGUN** and **RPG-7**. Drop `csso/custom/csso_m14/` into your game's `csso/custom/` folder. Scripts, localization and docs are in Chinese (with English source comments in the weapon scripts).

## 包含的武器

| 武器 | 槽位 / 购买分类 | 价格 | 核心数据 | 数据来源 | 占位模型 / 音效 |
| --- | --- | --- | --- | --- | --- |
| **M14** | 主武器 / Rifles | $4100 | 半自动，115 伤害，4.0× 爆头，5 发弹匣 + 5 发备弹，逐发装填，可机瞄 | Valve CS2 `weapons.vdata` 泄露配置（commit `10f3693c`） | SG553 |
| **双发短喷 / Shorty** | 副武器 / Pistols | $300 | 半自动，2 发弹匣 + 6 发备弹，15 颗弹丸/发，3 发/秒，逐发装填 | VALORANT Shorty（valorant-api.com） | SAWED-OFF |
| **MINIGUN** | 主武器 / Heavy | $6000 | 全自动，CycleTime 0.05（约 1200 发/分），37 伤害，4.0× 爆头，护甲系数 1.45，200 发弹链 + 200 发备弹，圆形散布、极低后坐，移速 140 | 参考 CSOL 终结者 M134，其余按 CSSO 现役重机枪（M249 / Negev）基线补齐 | M249 |
| **RPG-7** | 主武器 / Heavy | $5000 | 单发，1 发弹匣 + 3 发备弹，300 直击伤害（无爆头加成），护甲系数 2.0，不穿墙，CycleTime 3.29 s，移速 190，巨大后坐；**纯脚本近似，无爆炸 / 范围伤害** | 设计数据来自 COD MWII 2022 的 RPG-7（单发、1 发弹匣、解锁 32 级），其余按同系列作品与 CSSO AWP 基线占位补齐 | AWP |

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
├── README.txt                   # 包内速查说明
├── README_Shorty.txt            # 双发短喷安装说明
├── VALVE_weapon_m14_snapshot.txt   # CS2 weapons.vdata 中 M14 原始块摘录
├── VALORANT_shorty_stats.json      # VALORANT 接口原始字段摘录
├── 数据来源与字段对照.md            # M14 字段逐项对照
├── 数据来源与字段对照_双发短喷.md    # Shorty 字段逐项对照
├── 数据来源与字段对照_MINIGUN.md     # MINIGUN 设计依据与字段对照
└── 数据来源与字段对照_RPG.md         # RPG-7 设计依据与字段对照
```

## 文档

- [M14 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照.md)
- [双发短喷数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_双发短喷.md)
- [MINIGUN 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_MINIGUN.md)
- [RPG-7 数据来源与字段对照](csso/custom/csso_m14/数据来源与字段对照_RPG.md)

## 已知限制

- **模型与音效均为占位**：CSSO 2.1 本体没有这四把武器的专用资源，分别复用 SG553、SAWED-OFF、M249、AWP 的模型 / 动作 / 枪声 / 特效；替换成真实模型时只需改对应 `weapon_*.txt` 里的 `viewmodel` / `playermodel` / `PaintableMaterials` 等字段。
- **MINIGUN 的转管预热无法复现**：CSSO 2.1 的 `WeaponData` 没有预热 / 起转字段和对应动画状态，目前只能用「首发散布比 Negev 更松 + 连射膨胀更大」做近似。
- **RPG-7 没有爆炸与范围伤害**：CSSO 2.1 的 `WeaponData` 没有火箭弹实体、弹丸速度、爆炸半径、溅射伤害和背喷字段（已核对 `server.dll` 全部键），RPG 目前是「单发直击超高伤害 + 长循环 + 巨大后坐 + 枪口烟雾」的纯脚本近似，本质是大号单发步枪。
- 自定义武器依赖 CSSO 2.1 的 `custom/` 挂载机制与自定义 manifest 支持，原版 CS:S 不适用。
- 本地化覆盖了 `csso_english / schinese / russian` 三个文件，升级 CSSO 本体后如果官方改了这些文件，需要重新合并令牌。

## 数据来源与声明

- M14：[SteamTracking/GameTracking-CS2](https://github.com/SteamTracking/GameTracking-CS2) `game/csgo/pak01_dir/scripts/weapons.vdata`（commit `10f3693c`，2026-09-23 快照）。
- Shorty：[valorant-api.com/v1/weapons](https://valorant-api.com/v1/weapons)（2026-12-24 获取）及 VALORANT Wiki 储备弹药数据。
- MINIGUN：CSOL「终结者 M134」公开资料（200 发、约 1.1 秒预热、无甲头 148 / 胸 37、满甲胸 27、圆形散布、后坐极小、机动性差），其余按 CSSO 2.1 重机枪基线。
- RPG-7：Call of Duty Wiki「RPG-7」页 MWII（2022）条目（Launcher、单发、1 发火箭弹、解锁等级 32、代号 `la_rpapa7`）；MWII 未公开的伤害 / 换弹 / 移速 / 备弹参考同页 MW3 2011、MW 2019、CoD4、BO1 的公开数值与 CSSO 2.1 AWP 基线，逐项标注占位。

本仓库只包含武器脚本、本地化文本、自绘 SVG 图标与文档；Counter-Strike、CSSO、VALORANT、CSOL 等名称与游戏素材版权归各自权利人所有，仅供学习与个人联机使用。

## 更新记录

- 2026-12-24：新增第四把武器 **RPG-7**（Heavy，$5000）。设计数据来自 COD MWII 2022 的 RPG-7，纯脚本近似实现单发直击高伤害火箭筒；新增 `weapon_rpg.txt`、`rpg.svg`、三语令牌 `CStrike_WPNHUD_RPG` / `CStrike_BuyMenu_Description_RPG`，注册进 manifest / playerloadout，本机 `cfg/loadout.txt` 把双方 Heavy 的 `m249` 换成 `rpg`；数据来源与占位说明见 `数据来源与字段对照_RPG.md`。
- 2026-12-24：重画 M14 与双发短喷的 HUD 图标（`m14.svg`、`shorty.svg`），改为更接近原枪的实心剪影：M14 补齐枪托底板、前倾弹匣、护圈 + 扳机、导气管、可调照门、带耳准星、开槽消焰器与前后背带环；双发短喷重画为上下双管 + 顶部瞄准肋条 + 准星珠 + 枪管箍 + 木制前护木 + 后倾握把 + 外露击锤。MINIGUN 图标未改动。
