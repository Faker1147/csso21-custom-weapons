CSSO 2.1 — 双发短喷（VALORANT Shorty）副武器扩展
================================================

本包是已安装 M14 扩展的升级版合并包：
  csso\custom\csso_m14\ 同时包含 M14（主武器）与 双发短喷 / Shorty（副武器）。
共享的 weapon_manifest.txt、playerloadout.txt、三语本地化已合并，不会互相覆盖。

安装
1. 关闭游戏。
2. 把本目录里的 csso 文件夹合并到 CSSO 2.1 根目录（包含原 csso 文件夹的那一层）。
3. 启动 CSSO 2.1（推荐 WIN32 客户端；本机 WIN64 客户端会报 insecure mode）。
4. 若你的 cfg\loadout.txt 尚未选择 Shorty：
   主菜单 LOADOUT → 选择 Terrorist 或 Counter-Terrorist → Pistols：
   - Available Items 中会看到“双发短喷”；
   - 把一把默认手枪移到 Available，再把“双发短喷”移到 Selected（保持 5 把），Apply；
   - 两个阵营各设置一次。
5. 对局内按 B → 手枪（Pistols），购买轮盘中会出现 双发短喷，$300。购买后占副武器槽（slot 2）。

当前这台机器的 cfg\loadout.txt 已经设置好且验证过：
  T  Pistols: Glock-18, P250, Tec-9, Desert Eagle, 双发短喷
  CT Pistols: P2000, P250, 双发短喷, Desert Eagle, Five-SeveN
  （M14 的双方主武器配置保持不变）

核心数据（VALORANT 当前 Shorty，valorant-api.com/v1/weapons，2026-12-24）
- 类型：Sidearm（副武器）；价格 300；半自动；射速 3 发/秒（CycleTime 0.333333）
- 弹匣 2 发；备弹 6 发（3 个弹匣）；每发 15 颗弹丸
- 近距离单颗弹丸：身体 11、头 22（2.0×）、腿 9.35（0.85×）；逐发装填
- 距离衰减：0–7m 身体11；7–15m 身体6；15–50m 身体3
  -> CSSO：Damage 11、RangeModifier 0.333333、Range 1968.5，头倍率 2.0
- 移速倍率 0.8×（5.4 m/s）-> MaxPlayerSpeed 200
- 首发偏移 4° -> Spread 0.069813；穿透 Low -> Penetration 1.0

占位说明
VALORANT 的模型/动画不能直接用于 Source，且其接口只有 2D 图标。
本扩展复用 CSSO 2.1 自带的 SAWED-OFF 短管霰弹枪模型、动画、音效与材质作为占位；
HUD 图标为本扩展新绘的 shorty.svg（短枪管轮廓），简中名称为“双发短喷”。

详细字段对照与验证记录见 数据来源与字段对照_双发短喷.md 与 VALORANT_shorty_stats.json。
