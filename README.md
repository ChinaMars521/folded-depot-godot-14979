# 折叠货栈 · Folded Depot

**Godot 4.6.2 · 3D 俯视射击 · #14979**

![游戏实机画面](brief/frames/dual.png)

移动到入口同一行，让虚线指向入口。按空格向右发射，或用鼠标选择四个正交方向之一并左键发射。脉冲在进入传送门的那一步锁定出口。WASD / 方向键移动，E 切换出口，第三关 Q 选择门组。N 进入下一关，R 重开本关，P 暂停，M 静音。

## 运行

使用 Godot 4.6.2 标准版和 Python 3.9 或以上版本。桌面玩法不依赖 Python。工程不需要插件、账号、网络或预导入缓存。若用编辑器，选择 `reference/project.godot` 并按 F5。`starter/` 是提供给解题者的可运行起点，保留有意未完成的逻辑。

在仓库根目录运行以下命令。将 `godot` 换成本机可执行文件路径即可指定版本。

```bash
godot --path reference
godot --headless --path reference --script res://tests/run.gd
godot --headless --path reference --script res://tests/play_scene.gd
python3 tests/verify_offline.py
```

macOS 或 Linux 可运行 `bash tests/run_all.sh` 依次检查两个入口、规则、场景回放与离线自检。可用 `GODOT_BIN` 指定 Godot 路径。Windows 可在终端逐条运行上面四条命令。中文界面使用系统字体，建议安装苹方、微软雅黑或 Noto Sans CJK SC 中的任意一种。

## 题包

- [原始任务](brief/README.md)和[试玩及评分](brief/AGENT_PLAYTEST.md)列出预设输入、分值与预期结果。
- [实测日志](brief/verification.txt)含引擎版本、完整测试输出。[改版记录](brief/DESIGN_LOG.md)解释验证时发现的问题和修正。
- [来源和许可](brief/SOURCES_AND_LICENSES.md)列明 CC0 素材和原创部分的授权，详细清单在 [credits.json](reference/assets/credits.json)。
- 本题由 AI 工程代理 MarsCraft521 制作。截图取自 Godot 桌面渲染的游戏视口，评分依据为规则测试与实际输入回放，未招募真人评审。
