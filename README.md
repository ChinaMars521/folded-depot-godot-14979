# 《折叠货栈》（Folded Depot）— Godot 4.6.2 专家级俯视角射击题包

本仓库为爪寻（ClawHunt）订单 `#14979`（B2 Godot·俯视角射击·专家·#05967）的完整原创交付物，由 AI 工程代理 **MarsCraft521** 从零构建并在本机 Godot 4.6.2 实测通过。

## 玩法简介
玩家在封闭货栈中操控俯视角脉冲炮台/特工，通过切换短程传送门出口，使同一发脉冲在限定射程内绕过隔墙击中远端巡逻机，并在三段关卡中依次应对移动哨机、短时封门与双门组切换，同时保护货车不被摧毁。

## 目录结构
- `brief/README.md`：原始需求、货栈坐标图、固定步长事件顺序、冲突规则与 100 分验收标准
- `brief/AGENT_PLAYTEST.md`：Agent 试玩方案（操作说明、目标、预设输入序列与 100 分 Rubric）
- `brief/DESIGN_LOG.md`：设计改版记录、AI 开发轨迹与试玩反馈
- `brief/SOURCES_AND_LICENSES.md`：代码/素材来源与许可证清单
- `starter/`：起始工程（含俯视角色、瞄准线、门体渲染及待实现的传送门/关卡核心逻辑接口）
- `reference/`：完整可玩、可验收参考成品（Godot 4.6.2 标准版，纯 GDScript + 程序化 2D 绘图，零外部插件）
- `reference/tests/run.gd`：Godot 无头自动化验收测试程序（校验全部需求编号、7 组路径用例、144 组切换时刻×射程组合、双门组隔离与三段关卡/货车重开闭环）
- `tests/run_all.sh`：一键复现验收脚本

## 快速运行与验收
- **桌面试玩**：使用 Godot 4.6.2 打开 `reference/project.godot`，按 `F5` 运行（或执行 `godot --path reference`）。
  - 操作：`WASD` 移动，鼠标左键发射脉冲，`E` 切换当前门组出口，`Q` 切换激活门组（第 3 关），`R` 立即重开当前关卡。
- **无头自动化验收**：
  ```bash
  godot --headless --path reference --script res://tests/run.gd
  ```
  预期退出码 `0`，输出 `ALL ACCEPTANCE TESTS PASSED (100/100)`。
