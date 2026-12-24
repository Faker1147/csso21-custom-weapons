CSSO 2.1 — 自定义武器扩展（M14 + 双发短喷 + MINIGUN + RPG-7）

内容：
  - M14：主武器（Rifles，$4100），数据来自 Valve CS2 泄露配置。
  - 双发短喷 / Shorty：副武器（Pistols，$300），数据来自 VALORANT Shorty。
    2 发弹匣、6 发备弹、15 颗弹丸/发、3 发/秒、半自动、逐发装填。
  - MINIGUN：重机枪（Heavy，$6000），设计参考 CSOL 终结者 M134。
    200 发弹链、200 发备弹、全自动约 1200 发/分、37 伤害 / 4.0× 爆头、护甲系数 1.45、
    圆形散布、极低后坐、移速 140；模型 / 动画 / 音效以 CSSO 自带 M249 占位，
    HUD 图标为本扩展新绘的 minigun.svg。
  - RPG-7：手雷类火箭筒（Heavy，$3000），设计数据来自 COD MWII 2022 的 RPG-7（单发、1 发弹匣）。
    武器基类改为 weapon_hegrenade：开火发射一枚真实的 HE 手榴弹实体，飞行 / 弹跳 / 引信到期爆炸，
    造成真正的范围伤害（伤害 300、半径 1024 单位、投掷初速 2200、移速 190）。
    每次购买 1 枚手榴弹，投出后武器消耗；第一人称仍用 AWP 占位模型，弹丸 / 第三人为原版 HE 手榴弹模型，
    音效为原版手榴弹投掷 / 弹跳 / 爆炸；HUD 图标为本扩展新绘的 rpg.svg。

选择双发短喷：主菜单 LOADOUT → Pistols → 把一把默认手枪移到 Available，
再把 Shorty（双发短喷）移到 Selected（共 5 把），Apply；T/CT 各设置一次。
随后对局内按 B → Pistols，$300 购买。

选择 MINIGUN：主菜单 LOADOUT → Heavy → 把一项移出、把 MINIGUN 移入 Selected（共 5 项），Apply；
T/CT 各设置一次。本机 cfg\loadout.txt 已把双方 Heavy 的 negev 换成 minigun，
可直接进对局按 B → Heavy，$6000 购买（占主武器槽）。

选择 RPG-7：主菜单 LOADOUT → Heavy → 把一项移出、把 RPG-7 移入 Selected（共 5 项），Apply；
T/CT 各设置一次。本机 cfg\loadout.txt 已把双方 Heavy 的 m249 换成 rpg，
可直接进对局按 B → Heavy，$3000 购买（占主武器槽；按住左键拔栓、松开投出。装了插件时发射的是独立火箭弹，未装插件时是真实 HE 手榴弹）。

MINIGUN 的数据来源、字段对照与占位说明见 数据来源与字段对照_MINIGUN.md。
RPG-7 的数据来源、字段对照与占位说明见 数据来源与字段对照_RPG.md。

RPG-7 独立火箭弹（SourceMod 插件 csso_rpg_straight 2.0.2）：
  插件 csso_rpg_straight.smx 已装在 csso/addons/sourcemod/plugins/，配置在
  csso/cfg/sourcemod/csso_rpg_straight.cfg，火箭弹开关/模型在
  csso/addons/sourcemod/configs/csso_rpg_rocket.cfg（ROCKET_MODEL 1）。
  加载后 RPG 开火不再发射 HE 手榴弹：原版抛出的手榴弹会被移除，改由插件生成一枚独立的
  info_target 火箭弹实体，使用半条命2模型 models/weapons/w_missile_closed.mdl
  （数据在 addons/sourcemod/data/rpg_rocket/，材质在
  custom/csso_m14/materials/models/weapons/rpg_rocket/）。
  火箭弹沿视线以 2500 单位/秒直线飞行，无重力、无反弹，首次碰到墙/玩家立即爆炸，
  爆炸用独立的 env_explosion（伤害 300、半径 1024，不读手雷数据）；开火后发射筒消耗。
  2.0.1 修复开火后瞬间原地爆炸：弹道检测改为排除投掷者本人与火箭弹自身实体，
  且发射点会自动前移到玩家碰撞盒之外。
  2.0.2 取消定时自爆：sm_rpg_straight_fuse 默认 0（关闭），火箭弹只在撞到墙 / 障碍 /
  玩家时爆炸，不会在发射后几秒内凭空自爆；设为正数才会启用计时自爆。
  常用指令：sm_rpg_straight_speed <速度>、sm_rpg_straight_radius <半径>、sm_rpg_straight_damage <伤害>、
  sm_rpg_straight_fuse <秒>、sm_rpg_straight_impact 0/1、sm_rpg_straight_enabled 0/1；
  进游戏用 sm plugins list 确认 CSSO RPG Straight Rocket 已加载。
