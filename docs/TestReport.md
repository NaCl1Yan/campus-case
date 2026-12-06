# 测试与验证报告
## 《钟楼七点》鸿蒙版 —— 2026-11-16 起，2026-11-17 复测

| 项 | 内容 |
| --- | --- |
| 设备 | DevEco 模拟器 `127.0.0.1:5555`，model=emulator，API 17 |
| 工具链 | DevEco Studio 5.0.5 / hvigor 5.17.5 / SDK 5.0.5(17) / node v18.20.1 / JDK 17 / Python 3.12 |
| 安装方式 | 未签名 HAP 直接 `hdc install -r`（模拟器不校验签名） |
| 构建 | `tools/build-harmony.ps1`（仓库已迁到 `E:\campus-case`，**原地构建**；HAP 在 `harmony/entry/build/default/outputs/default/`） |

---

## 1. 自动化检查（可复跑）

| # | 命令 | 覆盖内容 | 结果 |
| --- | --- | --- | --- |
| 1 | `python tools/preflight.py` | 配置语法、鸿蒙必填字段与 srcEntry、资源引用、页面清单、ArkTS 符号、ArkTS 导入、fixtures 生成物、Python 工具 | ✅ PASS 8 / WARN 0 / FAIL 0 |
| 2 | `python tools/validate.py` | 内容引用完整性、规模下限、可达性 BFS（两个结局均可达成）、分支互斥、42 条判定用例 | ✅ 44 项通过（内容 + 42 用例） |
| 3 | `powershell -File tools/build-harmony.ps1` | 主模块 `CompileArkTS` + 测试模块 `OhosTestCompileArkTS` | ✅ 双模块 BUILD SUCCESSFUL，`RESULT: PASS`（接入美术后 HAP 5.4 MB） |
| 4 | `tools/sync-case.ps1 -Check` | 两处内容副本（main rawfile / ohosTest rawfile）与 `shared/case` 哈希一致 | ✅ ACK |
| 5 | `tools/e2e.ps1 -Scenario all` | 三条演示链路 25 项断言（需模拟器在线） | ✅ 25/25 |
| 6 | 迁移回归（2026-11-17）：`E:\campus-case` 原地构建 + 重装 + `e2e -Scenario all` | 路径迁移后工程与玩法链路未被破坏 | ✅ 双模块 PASS + 24/24 |
| 7 | `aa test -m entry_test -s unittest OpenHarmonyTestRunner`（2026-11-17） | Hypium 22 个 `it`（Engine 14 + Fixtures 8，覆盖 42 条 fixture） | ✅ Tests run: 22, Failure: 0, Error: 0, Pass: 22（`docs/evidence/hypium-aa-test.log`） |
| 8 | DevEco **Run 'All Tests in 'test''**（2026-11-17 20:17） | 同一套 Hypium 用例，走 IDE 链路（含 TestAbility 宿主） | ✅ 测试已通过：22 / 22，耗时 154 ms（截图 `docs/screenshots/hypium-run-22.png`） |


### 1.1 自动化测试清单（按 正常 / 边界 / 异常 分类）

作业要求「至少 6 条有效自动化测试，覆盖正常、边界和异常」。仓库里实际有 **22 条 Hypium 用例 + 24 条 UI 流水线断言**，分类如下（每条都能单跑，命令见 `docs/03` §2）：

| 类别 | # | 用例 | 断言的是什么 |
| --- | --- | --- | --- |
| **正常** | 1 | `TC-26 内容可解析且通过校验` | 内容 JSON 能解析、规模达标、`CaseLoader.validate` 返回空数组 |
| | 2 | `TC-01/02 门控顺序` | 已接案时 N02 可调查、未解锁场景的 N03 不可调查 |
| | 3 | `TC-08 允许的回退边` | 合法回退（场景 ↔ 地图）状态不变、阶段正确 |
| | 4 | `TC-09/10/11 连线规则与顺序无关` | C1+C2 与 C2+C1 结果一致，产出的结论与链标记正确 |
| | 5 | `AC-11 完整链路` | 接案 → 拿 6 条线索 → 连线 → 两关验证 → 判断 → 结局 A |
| | 6 | `Fixtures gate / sceneGate` | 5 + 4 条正常可见性用例与期望一致 |
| **边界** | 7 | `TC-06 重复应用幂等` | 同一节点二次应用返回 `noop`，`seq` 不重复增长 |
| | 8 | `TC-19/20 进度单调与钳制` | 进度不超 100、不回退、阶段基值正确 |
| | 9 | `TC-24/25 回放幂等` | 同一 `seq` 只生效一次；回放结果与在线结果一致 |
| | 10 | `不变量：撬锁路径拿不到 C4` | 分支互斥造成的不变量（无论怎么点都拿不到） |
| | 11 | `Fixtures 用例规模` | 生成物总数 = 42 且 ≥ 下限 |
| | 12 | `Fixtures progress` | 9 条阶段基值/钳制用例 |
| | 13 | `Fixtures replay` | 3 条回放用例（含重复 seq） |
| | 14 | `Fixtures apply 事务语义` | 7 条 apply 用例（成功 / noop / 状态期望） |
| **异常** | 15 | `TC-03/05 撬锁关闭 N05 且不可复活` | 互斥关闭后 `NodeState.CLOSED`，再点也进不去 |
| | 16 | `TC-07 非法阶段跳转被拒` | `PROLOGUE → EXPLORE` 抛 `E_STAGE_ILLEGAL`，状态不变 |
| | 17 | `TC-13/14 单链成立时另一选项不可用` | 只成立一条链时，另一条链的选项灰显 |
| | 18 | `TC-15/16 两链都不成立不可进判断` | 进判断页被拒并给出原因 |
| | 19 | `TC-17/18 缺 tapeFound / 伪造选择被拦截` | 伪造 `finalChoice` 返回 `E_FINAL_MISMATCH` |
| | 20 | `Fixtures combine 错误组合` | 连错不产结论、不当机（错误输入） |
| | 21 | `Fixtures ending 伪造拦截` | 8 条结局用例里 `canPublic/canPrivate` 与伪造场景 |
| | 22 | `Fixtures apply 互斥关闭` | 关闭节点后再应用被拒 |

**UI 级自动化**：`tools/e2e.ps1` 三条链路（主线 12 / 撬锁分支 7 / 存档 5）共 24 条断言，覆盖「正常主线」「分支互斥」「杀进程恢复」三类真实交互。


---

## 2. 真机功能验证（模拟器，按文本定位点击自动驱动）

### 2.1 主链路

| 步骤 | 操作 | 实测结果 |
| --- | --- | --- |
| 1 | 启动 | 第1阶段·简报，进度 5，线索 0/6，显示委托与时间线 |
| 2 | 接下这桩案子 | 阶段→勘探，进度 10，目标「补全行动线：还差 3 条线索」 |
| 3 | 图书馆→值班表上的涂改 | 线索 1/6，行动线 1/3，实验楼解锁，正文打字机播放 |
| 4 | 实验楼→器材室的取用登记 | 线索 2/6，广播站解锁 |
| 5 | 广播站→群消息/录音/节目单 | 线索 5/6，旧钟楼解锁 |
| 6 | 广播站→把线索摊开 | 阶段→验证，进度 55 |
| 7 | 图书馆→道歉信；旧钟楼→母带 | 线索 6/6，行动线 3/3、动机线 3/3 |
| 8 | 线索板三组连线 | 三张卡标记「已连」，结论区出现三条结论文案 |
| 9 | 推理工坊两关提交 | 进度 70→85，「可推理」角标出现 |
| 10 | 去判断→私下对质→确定 | 结局《七点钟声》，进度 100，底部操作栏自动隐藏 |

### 2.2 存档、重开与恢复

| 场景 | 操作 | 实测结果 |
| --- | --- | --- |
| 手动存档 | 存档→槽 1 存档 | 槽 1 显示 `FINISHED · 线索 6 · seq 16` |
| 重开 | 重开本局→确认 | 回到第1阶段·简报，进度 5；存档槽保留 |
| 读档 | 存档→槽 1 读取 | 回到「已完结 100%」，线索 6/6 |
| 杀进程恢复 | `aa force-stop` 后重启 | 仍停在「已完结 100%」，来源显示「自动存档槽」 |

### 2.3 演示流水线（`tools/e2e.ps1`，一条命令跑完并自动断言）

| 场景 | 命令 | 断言数 | 结果 |
| --- | --- | --- | --- |
| 主线 → E-A《七点钟声》 | `-Scenario happy` | 12 | ✅ 12/12 |
| 撬锁分支 → E-B《留白》 | `-Scenario breach` | 7 | ✅ 7/7 |
| 存档 / 读档 / 重开 | `-Scenario slots` | 5 | ✅ 5/5 |

> 布局改造后回归重跑：三场景 24 项断言再次全绿（e2e 每场景开头会把字号固定回 1.0）。

撬锁分支的关键断言（截图见 `docs/screenshots/e2e-breach-*.jpeg`）：

1. 广播站「内部群里的删除消息」显示「已封锁」——节点被永久关闭而不是消失；
2. 图书馆「未寄出的道歉信」显示「未解锁」，旧钟楼卡片「未解锁」——动机线物理上不可达；
3. 判断页「先私下对质」灰显，并写明「证据链不完整：动机线 1/3」，HUD 同步显示线索 4/6、行动线 3/3、动机线 1/3；
4. 只能选「把证据交给纪律组」→ 结局《留白》。

### 2.4 新增功能

| 功能 | 实测结果 |
| --- | --- |
| 结局收集册 | 通关后进入，E-A《七点钟声》显示「已解锁 · 解锁于 11/16 23:31」，E-B 显示 `???` + 所需证据链 |
| 设置页 | 动画减弱开关可切换；杀进程重启后仍为开启（Preferences 持久化）；关于区显示内容版本与「本次进度来源：自动存档槽」 |
| 返回键 | 收集册/设置/存档页按返回回到主页，不直接退出应用 |
| 线索板结论区 | 三条规则结论按「1./2./3.」列出，可读性优于仅标记「已连」 |
| 证据链图（Canvas） | 连线 C1+C2 后 R1 立即变绿、两卡标「已连」；未连线时全部灰线 |
| 字号缩放 | 切「特大」后设置页与地图卡文字明显放大；杀进程重启仍为特大 |
| 大字号可达性 | 1.5 下简报页文本可滚动、主按钮固定底部；线索板整体可滚动，两行线索卡与底部按钮均可达（截图 10/11） |
| 深色模式 | 设置 → 外观 → 深色，全界面（HUD/卡片/线索板/证据链图/设置）即时切换；Canvas 证据链图重绘后线条与节点颜色正确；杀进程重启仍是深色（截图 13/16） |
| 界面重设计 | HUD 四行分区、卡片 16px 圆角、底部操作栏 pill 按钮；浅色/深色两套截图 12/14/15/13/16 |
| 美术 UI（2026-12 接入） | 4 场景插画 + 2 结局 CG 全屏铺满，图钉/列表两种热点，VN 对话框与记录/隐藏快捷条；浅色与深色、1.5 字号三组实拍（截图 30–36） |
| 大字号回归 | 1.5 档下 HUD 胶囊不再溢出、图钉标题完整显示（上限 1.15/1.2） |

---

## 3. 未执行项（如实说明）

| 项 | 原因 | 补救 |
| --- | --- | --- |
| 美术资源 / 音效 | 作业范围内未接入 | 场景为纯色 + 文字；设置项已预留开关 |

---

## 4. 本轮修复的缺陷（由实测发现）

| 缺陷 | 现象 | 根因 | 修复 |
| --- | --- | --- | --- |
| describe 名非法 | Run 立刻失败：`'Fixtures(AC-18)' is an invalid describe value`，通过数 0 | Hypium 的 describe 值只允许字母/数字/下划线/点，且首字符必须是字母 | 改名 `Fixtures.AC18` |
| 用例执行卡死 | Run 窗口永远停在「正在运行测试…」，设备端停在 `OHOS_REPORT_STATUS: class=…`；`aa test` 只报 Timeout | Hypium 报告链路 `OhReport → SysTestKit.print → delegator.print()` 需要一个已启动的 UIAbility 作宿主，没有时该 Promise 永不 resolve | 新增 `ets/testability/TestAbility.ets`（`onCreate` 跑 Hypium）+ `module.json5` 声明该 Ability；runner 改为 `startAbility(TestAbility)` |
| runner 取 delegator 时机 | 崩溃：`Cannot read property startAbility of null`（TypeError） | 模块顶层 `getAbilityDelegator()` 早于 delegator 初始化 | 移到 `onRun()` 内取，并对 null 做防御 |
| 列表状态不刷新 | 热点点完仍显示「可调查」 | ArkUI `ForEach` 同 key 复用组件 | key 并入状态字段 |
| API 不匹配 | 编译报 `Property 'animateTo' does not exist` | API 12 需走 `UIContext` | 改 `this.getUIContext().animateTo/showAlertDialog` |
| 恢复丢阶段 | 冷启动退回「验证 55%」 | 流水回放无法还原 `prove:`/`enterJudge`/`finish` 这类非节点事件 | 恢复顺序改为 自动槽 → 快照 → 回放 |
| 候选池等于答案 | 推理关卡只能二选一，等于送分 | 数据组装时误用 `answer` 当池 | 改为「已获线索池」 |
| 完结后仍可判断 | 结局页底部「去判断」仍可点 | 未按 stage 禁用 | 完结状态禁用并置灰 |

---

## 5. 结论

- 内容、判定、持久化、恢复、界面链路均已在真实设备环境跑通，**不是纸面推演**。
- Hypium 22 个 `it` 已在模拟器上真执行：`Tests run: 22, Failure: 0, Error: 0, Pass: 22`（IDE Run 与 `aa test` 两条路径同源）。
- 真实录屏已入库（`docs/demo/demo.gif`，82 帧 / 24 秒），录制方法与环境见 `PROGRESS` §3.9。
