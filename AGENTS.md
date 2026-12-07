# AGENTS.md — 交接说明（给接手的 AI / 开发者）

> 一页读完就能继续开发。**先按 §2 跑通，再动代码。**
> 这里写的「契约」和「坑」都是实测踩出来的，违反其中任何一条，构建或测试就会红。

---

## 1. 项目是什么

HarmonyOS NEXT 单机推理叙事游戏《钟楼七点》：校园失窃案，玩家探索 4 个场景、收集 6 条线索、在线索板连线成结论、过两关验证、做最终判断，进入 2 个互斥结局之一。
纯离线、无权限、无网络、无账号；剧情全部来自 `shared/case/campus_001.json`。

当前状态（2026-12）：

| 指标 | 数值 |
| --- | --- |
| 编译 | main + ohosTest 均 BUILD SUCCESSFUL |
| Hypium 单元测试 | 22 个 `it`（正常 6 / 边界 8 / 异常 8） |
| UI 演示流水线 | `e2e.ps1 -Scenario all` 25 项断言 |
| 内容校验 | `validate.py` 42/42 |
| 安装包 | 约 5.4 MB（含 6 张插画 4.5 MB） |
| 界面 | 全屏插画 + 图钉热点 + VN 对话框 + 深/浅色 + 1.5 倍字号 |

---

## 2. 先跑通（第一次接手必做）

```powershell
# 0) 前置：DevEco Studio 5.0.5（含 SDK 5.0.5(17)、hvigor、node、ohpm）、Python 3.10+、Node 无所谓
#    仓库必须放在纯 ASCII 路径（如 E:\campus-case），hvigor 拒绝中文路径

powershell -File tools/sync-case.ps1          # 内容副本（clone 下来 rawfile 是空的）
python tools/preflight.py                     # 期望 PASS 8 / FAIL 0
python tools/validate.py                      # 期望 42/42
powershell -File tools/build-harmony.ps1      # 期望 RESULT: PASS
```

单元测试两条路：

```powershell
# A. IDE：DevEco 打开 harmony/ → 右键 entry/src/ohosTest/ets/test → Run 'All Tests in 'test''
# B. 命令行：
$hdc = 'D:\huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe'
& $hdc install -r harmony\entry\build\default\outputs\ohosTest\entry-ohosTest-unsigned.hap
& $hdc shell "aa test -b com.nacl1yan.campuscase -m entry_test -s unittest OpenHarmonyTestRunner -s timeout 60000 -w 120"
# 期望：Tests run: 22, Failure: 0, Error: 0, Pass: 22
```

UI 流水线（需模拟器在线，约 6 分钟）：

```powershell
powershell -File tools/e2e.ps1 -Scenario all   # 期望 25/25
```

---

## 3. 仓库地图

```
harmony/entry/src/main/ets/
├─ domain/     Engine（门控/效果/连线/验证/结局/进度/回放）、CaseLoader（解析+校验）、Types
├─ store/      GameController（状态+落盘时序+恢复）、Prefs、CaseDb（RDB 五表）、Snapshot、ThemeState
├─ view/       13 个视图：HudBar / Brief / Hub / SceneView(VN) / ClueBoard / ChainGraph / Deduce /
│              Judge / Ending / Gallery / Slots / Settings / VnBackdrop
└─ pages/      Index.ets（单页路由 + 状态镜像 + 主题 + toast 队列 + 底部导航）
shared/        case/（唯一内容源）+ fixtures/（42 条判定用例，生成 ArkTS 常量）
tools/         sync-case / preflight / validate / gen_fixtures_ets / build-harmony / e2e / ui-tap /
               device-capture / make-demo-gif / make-icons
docs/          01 需求 / 02 内容 / 03 编译与单测 / 04 演示验收 / 05 美术素材 / TestReport / PROGRESS
```

分层规则（硬性）：**视图不直接调 `Engine`**，只经 `GameController`；领域层不 import 视图或存储；任何一层都不出现具体剧情字符串。

---

## 4. 不能破坏的契约

### 4.1 文案契约（e2e 与文档都按这些字符串点击/断言）

| 位置 | 必须存在的文案 |
| --- | --- |
| HUD | `存档`、`⋯ 菜单`、`线索 x / 6`、`行动 x/3`、`动机 x/3`、`可推理` |
| 系统菜单（底部面板） | `案件简报`、`档案读写`、`结局鉴赏室`、`环境设置`、`重开本局` |
| 简报页 | `接下委托` |
| 地图 | 场景名（如 `图书馆 · 旧报刊区`） |
| 场景 | `‹ 返回`、`☰ 热点一览` / `✦ 实景定位`、`记录`、`隐藏`、热点标题（节点名） |
| 线索板 | `✦ 连线验证`（选满 2 条时）、`进入推理`、`✦ 已成立结论` |
| 推理工坊 | `展开推演面板`、`✦ 呈递证物`、`提示`、`收起` |
| 判断 | `✦ 去判断`、选项文案、`确定`、`证据链不完整` |
| 存档 | `自动存档`、`存档`、`覆盖`、`读取` |
| 设置 | `动画减弱`、`标准`、`深色`、`浅色` |

改这些文案 = 必须同步改 `tools/e2e.ps1` 与 `docs/01 §8`，否则流水线直接红。

### 4.2 内容单源

剧情只能改 `shared/case/campus_001.json`；改完必须：

```powershell
powershell -File tools/sync-case.ps1      # 同步进 rawfile
python tools/gen_fixtures_ets.py          # 若动了 fixtures，重新生成 ArkTS 常量
python tools/validate.py                  # 42/42
```

### 4.3 颜色

一律用 `resources/base|dark/element/color.json` 的语义色（页面/卡片/边框/文本/品牌/危险/成功/氛围色）。
Canvas（`ChainGraph`、`VnBackdrop`）用 `resourceManager.getColorSync()` 解析同一份资源，**不要写死 hex**。

### 4.4 提交规范

`<type>(<scope>): <中文摘要>`，一次提交一件事，改完即 commit + push，工作区保持干净。
详见 `docs/01 §13`。

---

## 5. 常见改动落在哪

| 想做什么 | 改哪里 |
| --- | --- |
| 加场景 / 线索 / 节点 / 结局 | `shared/case/campus_001.json`（先看 `docs/02` 的 schema 与规模约束）→ `sync-case` → `validate`；逐节点写厚按 `docs/06-剧情细化框架.md` 的 12 张写作卡 + `docs/templates/node-rewrite.slots.json` 填 |
| 加一条判定用例 | `shared/fixtures/*.json` → `gen_fixtures_ets.py` → `validate` |
| 改判定规则 | `domain/Engine.ets` + `shared/fixtures` + `docs/01` 对应 FR |
| 加页面 | `view/XxxView.ets` + `pages/Index.ets` 的路由分支与 `nav()` 白名单 |
| 换插画 | 覆盖 `resources/base/media/` 同名 jpg（见 `docs/05`） |
| 加 HUD 动作 | `view/HudBar.ets`（低频入口放「⋯ 更多」面板，不要塞进底部导航） |
| 改深浅色 | `resources/base` 与 `resources/dark` 两份 color.json 同步加 token |

---

## 6. 完成标准（DoD）

改任何东西，提交前这五条全绿：

1. `python tools/preflight.py` → PASS 8 / FAIL 0
2. `python tools/validate.py` → 42/42
3. `tools/build-harmony.ps1` → RESULT: PASS
4. Hypium → 22/22（IDE 或 `aa test`）
5. `tools/e2e.ps1 -Scenario all` → 25/25（模拟器在线）

涉及界面改动，再加一条：浅色 + 深色 + 1.5 字号各截一张图，确认没有溢出/截断。

---

## 7. 已知的坑（都踩过，别再踩）

| 症状 | 原因 | 修法 |
| --- | --- | --- |
| `hvigor ERROR: Invalid project path` / DevEco 打不开 | 路径含中文 | 仓库放纯 ASCII 路径；`build-harmony.ps1` 会自动镜像 |
| 冷启动黑屏、被系统杀，日志 `LIFECYCLE_TIMEOUT` | `bootstrap` 里调 `setColorMode` 触发 Ability 重建 | 首帧后 1.5s 再应用主题；「跟随系统」完全不调 |
| Run 一直转圈、`aa test` 超时 | Hypium 报告链路需要已启动的 UIAbility 作宿主 | 保留 `ets/testability/TestAbility.ets` 与 runner 的 `startAbility` |
| `Cannot read property startAbility of null` | runner 在模块顶层取 delegator | 在 `onRun()` 里取 |
| `'xxx' is an invalid describe value` | Hypium describe 名只允许字母/数字/下划线/点 | 套件名用 `Fixtures.AC18` 这种 |
| 列表状态不刷新 | `ForEach` 同 key 复用组件 | key 并入状态字段 |
| 计数胶囊不更新 | 用 `@Builder` 接收动态值 | 直接内联 `Text`（HUD 里就是这么改的） |
| 大字号下 HUD 溢出、图钉标题被截 | 字号无上限 | HUD 上限 1.15、图钉 1.2 且两行、宽度随字号增长 |
| 提示互相覆盖 / 读不完 | 单条 toast + 固定 2.2s | 队列 + 按字数计时 + 点击关闭（`Index.showToast`） |
| 编辑 `.ps1` 后中文乱码 | PowerShell 5.1 按 GBK 解析 | 存 UTF-8 **带 BOM** |
| 图钉点不中（自动化） | 绝对定位小热区 | 用「☰ 热点一览」列表模式点击 |

---

## 8. 还可以继续做的（按价值排序）

1. **插画构图**：现为 768×1376，20:9 真机会裁掉上下约 8%，可出 9:20 或补安全区；
2. **图钉坐标**：目前按归一化比例摆放，旧钟楼只有 1 个点时偏中间，可在内容 JSON 里补 `px/py` 微调；
3. **包体**：4.5 MB 插画可换 WebP 或分档；
4. **真机验证**：目前只跑过模拟器 API 17；
5. **视觉回归**：e2e 只做文本断言，可加截图对比；
6. **音效**：设置项已预留开关，未接音频文件。

---

## 9. 美术素材

6 张插画均为 **AI 生成**，仅用于课程演示；清单、生成方式、授权范围与替换方法见 `docs/05-美术素材说明.md`。
接手后如果要公开发布，请先确认生成平台条款或替换素材。

---

## 10. 交接自检（对方拿到仓库先做这 6 件事）

1. 克隆到 ASCII 路径，`git status` 干净、`git log -1` 与远端一致；
2. 跑 §2 的五行命令，确认 preflight / validate / build 全绿；
3. 模拟器在线，跑一次 `e2e.ps1 -Scenario all`，确认 25/25；
4. 打开一遍浅色 / 深色 / 1.5 字号，确认没有溢出；
5. 读 `docs/01 §3（规则）`、`§8（交互规范）` 与 `docs/02`（内容 schema）；
6. 再动代码，且遵守 §4 的契约与提交规范。
