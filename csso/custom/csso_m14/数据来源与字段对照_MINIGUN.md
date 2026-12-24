# MINIGUN — 数据来源与字段对照

## 定位与设计来源

- 武器：**MINIGUN**（六管转轮重机枪），对应《反恐精英 Online》（CSOL）的
  **终结者 M134**（Terminator，以现实 M134 Minigun 为原型）。
- CSOL 并未公开 Source 引擎口径的数值（护甲系数、指数距离衰减、后坐力种子等），
  因此本扩展采用「CSOL 公开/公认的体感数值 + CSSO 2.1 现役重机枪（M249 / Negev）基准」
  的组合：凡是 CSOL 有明确说法的字段按 CSOL 写入，其余全部按 CSSO 重机枪基线并标注为占位。
- 参考依据：
  - 百度百科「终结者 M134（机枪）」：装弹量 200 发；开火前约 1.1 秒预热；射速高；
    重型枪身导致机动性受限。
  - 百度知道「终结者 M134 的属性详解」：伤害 33%（机枪第一）；无甲头 148 / 胸 37 /
    腹 46 / 腿 27；满甲头 111 / 胸 27；弹道呈圆形散布、范围较大；后坐力极小。
  - 百家号《CSOL：男人的机枪浪漫！终结者 M134，预热和地速成发展阻碍》：
    200 发弹容、射速快、伤害高、预热与低地速是主要短板。

## 核心数据对照

| 设计项 | 取值 | `weapon_minigun.txt` 字段 | 说明 |
| --- | --- | --- | --- |
| 分类 | 重机枪（Heavy） | `WeaponType` `"Machine Gun"`、`bucket` `0` | 主武器槽，进入 Heavy 购买分类 |
| 全自动 | 是 | `FullAuto` `1` | |
| 射速 | ~1200 发/分 = 20 发/秒 | `CycleTime` `0.05` | CSOL 加特林级射速；Source 每发间隔 0.05 s |
| 弹链容量 | 200 发 | `clip_size` `200` | CSOL 装弹量 200 发 |
| 备弹 | 200 发 | `ReserveAmmoMax` `200` | 按发数计，不写 `MagazinesMax`（同 M14 / 霰弹枪脚本约定） |
| 基础伤害 | 37 | `Damage` `37` | CSOL 无甲胸部 37 |
| 爆头倍率 | 4.0× | `HeadshotMultiplier` `4.0` | 148 ÷ 37 = 4.0 |
| 护甲系数 | 1.45 | `WeaponArmorRatio` `1.45` | CSOL 满甲胸 27（保留约 73%）→ Source 约 1.45，接近 Negev 1.42 |
| 穿透 | 2.0 | `Penetration` `2.0` | 重机枪基线（M249 / Negev） |
| 射程 / 衰减 | 8192 / 0.97 | `Range` `8192.0`、`RangeModifier` `0.97` | 重机枪基线 |
| 移动速度 | 140 | `MaxPlayerSpeed` `140` | 比 M249（195）、Negev（150）更慢，体现「地速低」 |
| 开火移速系数 | 0.5 | `AttackMoveSpeedFactor` `0.5` | Negev 同款基线 |
| 价格 | $6000 | `WeaponPrice` `6000` | 高于 M249（$5200），定位顶级重武器 |
| 击杀奖励 | $300 | `KillAward` `300` | CSSO 机枪击杀奖励 |
| 军备竞赛随机 | 关闭 | `AvailableInGunGameRandom` `0` | 与 M14 一样不污染随机武器池 |
| 负重 | 35 | `weight` `35` | 比 M249 / Negev（25）、AWP / M14（30）更重 |
| 弹药类型 | 5.56 弹链 | `primary_ammo` `"BULLET_PLAYER_556MM_BOX"` | 与 M249 / Negev 相同 |
| HUD 名称 | `#CStrike_WPNHUD_Minigun` | `printname` | 三语均已补齐 `MINIGUN` |

### 散布与后坐力（近似「圆形弹道 + 极小后坐」）

CSSO 2.1 的 `WeaponData` 没有「弹道形状」字段，只能用「角度方差 + 幅度 + 连射膨胀」近似：

| 字段 | 写入值 | 说明 |
| --- | --- | --- |
| `Spread` | 0.002000 | 基础散布，全部武器通用基线 |
| `InaccuracyCrouch` / `InaccuracyStand` | 0.011 / 0.015 | 比 Negev（0.00763 / 0.01017）更松，体现圆形大散布 |
| `InaccuracyFire` | 0.020 | 每发膨胀较大，长连射迅速张成宽锥 |
| `InaccuracyMove` / `Jump` / `JumpInitial` / `Land` / `Ladder` | 0.16 / 0.29223 / 0.12 / 0.000409 / 0.14 | 重机枪基线 |
| `RecoilAngle` / `RecoilAngleVariance` | 0 / 180 | 180° 角度方差 → 后坐方向随机，近似「圆形」弹道 |
| `RecoilMagnitude` / `Variance` | 10 / 4 | 明显低于 M249（25）与 Negev（20），对应「后坐力极小」 |
| `RecoilSeed` | 134 | 取自现实型号 M134 |
| `RecoveryTimeCrouch` / `Stand` | 0.40 / 0.55 | 长连射后收束较慢（基线 0.25 / 0.30，略拉长） |
| `RecoveryTransitionStartBullet` / `EndBullet` | 8 / 14 | 连射 8 发起进入恢复过渡，14 发到最差 |
| `FlinchVelocityModifierLarge` / `Small` | 0.4 / 0.55 | 重机枪基线 |
| `CrosshairMinDistance` / `DeltaDistance` | 6 / 3 | 重机枪基线 |
| `TimeToIdle` / `IdleInterval` | 2.0 / 20.0 | 重机枪基线 |

### 无法复现的机制

- **预热（spin-up）**：CSOL 终结者 M134 开火前需约 1.1 秒转管预热（EX 版才支持待机预热）。
  CSSO 2.1 的武器脚本没有「预热时间 / 起转」字段，也没有对应的动画与音效状态，
  本扩展无法在不改客户端 DLL 的前提下实现；当前只能以「基础散布比 Negev 更松、
  连射时每发膨胀更大」的模型做有限近似（即首发就偏散、连射迅速张成宽锥）。
  若后续 CSSO 版本加入预热字段，可在 `weapon_minigun.txt` 中直接补写。

## 占位资源（模型 / 音效 / 动画）

CSSO 2.1 内没有任何加特林 / M134 模型或音效（已检索 `csso_pak_dir.vpk`、`csso_hd_pak_dir.vpk`
与全部 `scripts/weapon_*.txt`，无 `minigun` / `m134` / `gatling` 条目）。因此：

| 项目 | 占位来源 | 字段 / 文件 |
| --- | --- | --- |
| 第一人称 / 世界模型 / 弹链盒 | CSSO M249（同为弹链供弹重机枪，轮廓最接近） | `models/weapons/v_mach_m249.mdl`、`w_mach_m249.mdl`、`w_mach_m249_mag.mdl` |
| 玩家动作 | `m249` | `PlayerAnimationExtension` |
| 枪口焰 / 曳光 / 抛壳 / 烟雾 | M249 同款 | `weapon_muzzle_flash_para_FP`、`weapon_muzzle_flash_para`、`weapon_tracers_mach`、`weapon_shell_casing_rifle`、`weapon_muzzle_smoke` |
| 枪声 | M249 单发事件 | `SoundData.single_shot` = `Weapon_M249.Single` |
| 皮肤涂装材质 | M249 | `PaintableMaterials.material0` |
| 持枪挂点 | 重机枪挂点 | `AddonLocation` `"primary_mg"`、`AddonScale` `0.9` |
| HUD / 购买菜单图标 | 本扩展新绘 | `materials/vgui/hud/svg/minigun.svg`（后部双握把 + 电机机匣 + 弹箱 + 三排可见枪管 + 双管箍 + 枪口毂的白色剪影） |

## 本地化

三个语言文件（UTF-16 LE + BOM + CRLF，保持原编码）各新增 2 个令牌：

| 令牌 | English | 简体中文 | Русский |
| --- | --- | --- | --- |
| `CStrike_WPNHUD_Minigun` | MINIGUN | MINIGUN | MINIGUN |
| `CStrike_BuyMenu_Description_Minigun` | Six-barrel rotary machine gun: 200-round belt, blistering 1200 RPM fire rate and a wide circular spray. Low recoil, but very heavy and slow to carry. | 六管转轮重机枪：200 发弹链、约 1200 发/分的狂暴射速，弹道呈宽大的圆形散布；后坐力极低，但枪身沉重、机动性差。 | Шестиствольный роторный пулемёт: лента на 200 патронов, скорострельность около 1200 выстр./мин и широкий круговой разброс. Отдача мала, но пулемёт очень тяжёлый и сковывает движение. |

## 注册位置

- `scripts/weapon_manifest.txt`：在 `weapon_mag7` 之后新增 `"weapon_cs_base"  "weapon_minigun"`（保持字母序）。
- `scripts/playerloadout.txt`：`Heavy` 分类在 `negev` 之后新增 `minigun` 条目（名称 / 描述指向上述令牌）。
- `cfg/loadout.txt`：本机双方 `Heavy` 配置的 `negev` 已替换为 `minigun`（保持 `numitemsrequired = 5`）；
  原文件备份在 `backup_pre_minigun/cfg/loadout.txt`（工作区），也可在游戏内 LOADOUT 界面自行调整。
