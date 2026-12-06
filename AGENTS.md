# AGENTS.md · 看山桌宠（给 Gemini 的交接版）

更新：2026-12-06  
这是一份**交接用**项目约束，详细功能/文件说明见同目录 `交接说明.md`。

## 运行

```bat
启动看山.vbs
start-kanban.cmd
powershell -NoProfile -STA -ExecutionPolicy Bypass -File kanban-pet.ps1
```

- Windows PowerShell 5.1 + .NET/WPF；不需要 Python/Node。
- 必须 `-STA`；单实例 `Local\ShilvKanbanPet`，第二次启动直接退出是设计。
- 所有 `.ps1` 必须 **UTF-8 BOM**；改完跑 `_parse.ps1`。
- 测试/演示前先跑 `_reset_save.ps1`（关旧实例 + 删 `%APPDATA%\ShilvKanban` 存档 + 重启）；存档里是四株花的水/肥/听花记录，留着会让“刚启动就开花”之类的旧数据混进判断。

## 自检

```powershell
powershell -NoProfile -STA -ExecutionPolicy Bypass -File kanban-pet.ps1 -SelfTest   # 期望 17/17；先退出桌宠
powershell -NoProfile -STA -ExecutionPolicy Bypass -File ui-selftest.ps1            # 期望 UI TEST OK，两张图 >20KB
```

## 目录

| 路径 | 内容 |
|---|---|
| `kanban-pet.ps1` | 主入口：XAML、dot-source、`-SelfTest/-RigDebug/-UiTest`、定时器、ShowDialog |
| `lib/state.ps1` | care/garden、存档、花朵绘制、SelfTest |
| `lib/rig.ps1` | 四层 rig、两段 IK、浇水 |
| `lib/fx.ps1` | 特效：Warp/Hop/Notes/Water/Bloom/Fertilize/Pulse/Petal/Lean |
| `lib/ui.ps1` | UI：Bubble/Compose/Draw/Show/Water/Fertilize/Listen/Next/Walk/Status |
| `kanban.png` | 窗口贴图，必需 |
| `route2/layers/` | body/upperarm/forearm_hand/can |
| `walk-frames/` | 6 帧走路循环 |
| `frames-water/` | AI 浇水帧，仅兜底，正常不调用 |
| `ui-selftest.ps1` | UI 截图自检 |
| `_parse.ps1` `_find_pet.ps1` `_shot_pet.ps1` `_click_pet.ps1` `_uia_click.ps1` | 测试辅助 |
| `_reset_save.ps1` | 清存档重启：关旧实例 + 删 `%APPDATA%\ShilvKanban` 的花园/旧状态文件（保留 `position.txt`）+ 重新启动 |

## 当前行为

- 130×170 DIP（设计层 260×340 + Viewbox 0.5）；拖草帽移动，位置记忆。
- 六按钮：🎵 听花、💧 浇水、🌱 施肥、↻ 换花、🏡 院子、× 退出。
- 每日：水 5 次只润泽、肥 1 次 +2、听花 +1；满 6 分开花 6 瓣。
- 浇水走四层 rig + 两段 IK；AI 帧不调用；施肥/换花不跳；听花有音符+跳。
- 待机呼吸+眨眼；自由走动 6 帧循环、按方向翻转。

## 已知问题（优先）

1. **真实鼠标点 💧 有时没反应**；UIA `InvokePattern` 能触发。`RigHost`/`BlinkLayer`/`FxLayer` 已 `IsHitTestVisible=False`，`Tools` 层序正常；怀疑透明窗口命中或忙时保护。建议加窗口级 `PreviewMouseLeftButtonDown` 按坐标派发并写点击日志。
2. 拆分后 `-SelfTest` 曾无输出；先退出桌宠，检查 `lib/state.ps1` dot-source 与 `$SelfTest` 分支。
3. UI 自检目前只查文件大小，建议补卡片/宠物/按钮区域像素断言。
4. `frames-water` AI 帧与原图有轻微换脸，仅兜底；3D 原型 `3d/` 已放弃，网页版 `web/` 不在本包。

## 不要碰

- 7.5MB `拾律-v7.6-桌面花灯演示.html`（含 AI Key）不要带进来。
- `kanban.png` 不要改名/删除。
- `FxLayer` 必须在 `CharacterHost`/`ComposeCard` 之后、`Tools` 之前。
- `RigHost`/`BlinkLayer`/`FxLayer` 保持 `IsHitTestVisible=False`。
- 不要打包 `%APPDATA%\ShilvKanban` 运行状态。

## 验收

1. 双击 `启动看山.vbs`：130×170 窗口，无任务栏图标。
2. 真实鼠标点 💧：水壶单独动、水落左下花盆、约 2s 恢复。
3. 🌱 不跳、↻ 花瓣落地不转盆、🎵 音符+跳。
4. `-SelfTest` 17/17；`ui-selftest.ps1` 两张图 >20KB。
5. 退出后无残留；重复启动只留一个窗口。
