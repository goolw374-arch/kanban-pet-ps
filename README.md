<!-- study-only-notice -->
> [!IMPORTANT]
> **学习用途声明 / Study-Only Notice**
>
> 本仓库仅用于个人学习与记录，内容均为个人学习笔记，不构成正式文档或教学材料。如需使用、引用或转载，请先通过邮箱 **3201344892@qq.com** 联系我取得授权；**禁止将本仓库内容用于任何比赛、竞赛或类似活动**。详见 [NOTICE.md](NOTICE.md) 与 [LICENSE](LICENSE)。
>
> This repository is for personal study and note-taking only. All content is personal study notes, not official documentation or teaching material. Please contact **3201344892@qq.com** before using, quoting, or reposting any content. **Use in any competition, contest, or similar event is strictly prohibited.** See [NOTICE.md](NOTICE.md) and [LICENSE](LICENSE).

---

# 看山桌宠 · Shilv Kanban Pet

一个用 **Windows PowerShell 5.1 + WPF** 写的桌面宠物：无边框、透明、置顶、不在任务栏占位，常驻桌面右下角，陪你在电脑前养花。

![看山桌宠截图](_shot_clean.png)

> 零安装：不需要 Python / Node / 任何依赖包，Windows 10/11 自带的 PowerShell 就能跑。

---

## 它能做什么

- **六按钮交互**：🎵 听花 · 💧 浇水 · 🌱 施肥 · ↻ 换花 · 🏡 院子 · × 退出
- **四株花**：海棠 / 菊 / 莲 / 兰，各自有诗句、四音旋律与花形
- **每日养成**：浇水 5 次只润泽，施肥 +2（每天 1 次），听花 +1；成长满 6 分开 6 瓣花
- **四层骨骼 + 两段 IK 浇水**：上臂 / 前臂 / 水壶独立运动，壶嘴抛物线落水，配水珠、水花、波纹
- **待机与走动**：呼吸 + 眨眼；右键「自由走动」后按 6 帧走路循环沿任务栏、窗口上沿行走并自动翻转
- **状态存档**：`%APPDATA%\ShilvKanban\pet-garden.json`，退出再开继续养；窗口位置单独记忆
- **自检**：`-SelfTest` 17 项、`ui-selftest.ps1` 渲染截图自检

## 怎么运行

```bat
:: 推荐：双击，无黑框
启动看山.vbs

:: VBS 被安全软件禁用时
start-kanban.cmd

:: 等价命令行（必须 -STA）
powershell -NoProfile -STA -ExecutionPolicy Bypass -File kanban-pet.ps1
```

- 环境：Windows 10 / 11，系统自带 Windows PowerShell 5.1（.NET / WPF），无需管理员权限。
- 拖**草帽**移动窗口，位置会记住。
- 首次运行若被 Windows 拦下：右键文件 → 属性 → 勾选「解除锁定」。脚本未签名，安全软件提示属正常现象。
- 单实例：互斥量 `Local\ShilvKanbanPet`，重复启动会直接退出（设计如此）。

## 玩法和规则

| 操作 | 效果 |
|---|---|
| 💧 浇水（每天 5 次） | 只润泽，不涨成长 |
| 🌱 施肥（每天 1 次） | 成长 +2 |
| 🎵 听花（不限次） | 成长 +1 |

成长分 = 施肥次数 × 2 + 听花次数，满 **6** 分开花（6 瓣）。阶段依次为 种子 → 萌芽 → 抽枝 → 开花。第二天次数自动恢复，成长与开花状态保留。

## 自检

```powershell
# 先退出桌宠（单实例互斥会让自检静默退出）
powershell -NoProfile -STA -ExecutionPolicy Bypass -File kanban-pet.ps1 -SelfTest   # 期望 17/17
powershell -NoProfile -STA -ExecutionPolicy Bypass -File ui-selftest.ps1            # 期望 UI TEST OK，两张图 >20KB
powershell -NoProfile -ExecutionPolicy Bypass -File _parse.ps1                      # 期望 PARSE OK
```

## 目录结构

| 路径 | 内容 |
|---|---|
| `kanban-pet.ps1` | 主入口：XAML、窗口、dot-source、`-SelfTest / -RigDebug / -UiTest`、定时器 |
| `lib/state.ps1` | care/garden 数据、存档、花朵绘制 |
| `lib/rig.ps1` | 四层骨架、两段 IK、浇水动画 |
| `lib/fx.ps1` | 特效：音符、水花、开花、花瓣、脉冲等 |
| `lib/ui.ps1` | 气泡、花卡、按钮、走动等 UI 逻辑 |
| `kanban.png` | 窗口主贴图（必需，勿改名） |
| `route2/layers/` | 拆层后的身体 / 上臂 / 前臂 / 水壶 |
| `walk-frames/` | 6 帧走路循环 |
| `frames-water/` | 30 帧 AI 浇水帧，仅兜底，正常不调用 |
| `ui-selftest.ps1` | UI 截图自检 |
| `_parse.ps1` `/` `_find_pet.ps1` `/` `_shot_pet.ps1` 等 | 测试与调试辅助脚本 |

## 实现要点

- 窗口 130×170 DIP，设计层 260×340 经 `Viewbox Scale 0.5` 缩放；透明、`ShowInTaskbar=False`。
- 浇水走四层 rig：`Kanban` 隐藏、`RigHost` 显示，两段 IK 用肩(110,170) / 肘(105,205) / 腕(90,230)，L1 = L2 = 38。
- 层序：`CharacterHost` → `ComposeCard` → `BlinkLayer` → `FxLayer` → `Tools`；前三个保持 `IsHitTestVisible=False`。
- 所有 `.ps1` 必须为 **UTF-8 BOM**；改完跑 `_parse.ps1`。

## 已知问题

- **P0**：真实鼠标点 💧 偶尔无反应（UIA `InvokePattern` 可触发），怀疑透明窗口命中测试或忙时保护吞点击。
- **P2**：`ui-selftest.ps1` 目前只校验截图文件大小，还没有卡片 / 宠物 / 按钮区域的像素断言。
- `frames-water/` 的 AI 帧与原图有轻微换脸，已由路线二 rig 接管，仅作兜底。

## 说明

本仓库只包含 PowerShell 桌面版；网页版「看山」在 [goolw374-arch/kanban-pet](https://github.com/goolw374-arch/kanban-pet)。
