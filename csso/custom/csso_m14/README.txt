CSSO 2.1 — 自定义武器扩展（M14 + 双发短喷 + MINIGUN）

内容：
  - M14：主武器（Rifles，$4100），数据来自 Valve CS2 泄露配置。
  - 双发短喷 / Shorty：副武器（Pistols，$300），数据来自 VALORANT Shorty。
    2 发弹匣、6 发备弹、15 颗弹丸/发、3 发/秒、半自动、逐发装填。
  - MINIGUN：重机枪（Heavy，$6000），设计参考 CSOL 终结者 M134。
    200 发弹链、200 发备弹、全自动约 1200 发/分、37 伤害 / 4.0× 爆头、护甲系数 1.45、
    圆形散布、极低后坐、移速 140；模型 / 动画 / 音效以 CSSO 自带 M249 占位，
    HUD 图标为本扩展新绘的 minigun.svg。

选择 M14：主菜单 LOADOUT → Rifles → 把一把武器移出、把 M14 移入 Selected（共 6 把），Apply；T/CT 各设置一次。
随后对局内按 B → Rifles，$4100 购买。

选择双发短喷：主菜单 LOADOUT → Pistols → 把一把默认手枪移到 Available，
再把 Shorty（双发短喷）移到 Selected（共 5 把），Apply；T/CT 各设置一次。
随后对局内按 B → Pistols，$300 购买。

选择 MINIGUN：主菜单 LOADOUT → Heavy → 把一项移出、把 MINIGUN 移入 Selected（共 5 项），Apply；
T/CT 各设置一次。本机 cfg\loadout.txt 已把双方 Heavy 的 negev 换成 minigun，
可直接进对局按 B → Heavy，$6000 购买（占主武器槽）。

M14 的数据来源、字段对照与占位说明见 数据来源与字段对照.md。
双发短喷的数据来源、字段对照与占位说明见 数据来源与字段对照_双发短喷.md。
MINIGUN 的数据来源、字段对照与占位说明见 数据来源与字段对照_MINIGUN.md。
