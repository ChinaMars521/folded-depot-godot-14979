# Agent 试玩方案与评分 Rubric

## 操作说明
- `WASD` / 方向键：在安全区移动玩家位置
- 鼠标左键 / `Space`：朝瞄准方向发射脉冲
- `E`：切换当前选中门组的出口通道（A0/A1 或 B0/B1）
- `Q`：在 Stage 3 切换当前控制的门组（Group A / Group B）
- `R`：重置当前关卡（恢复货车 HP、巡逻机位置与门组默认状态）

## 自动化试玩脚本与预期读数
1. **REQ-01（30 分）**：运行 `shoot(2, 6, base)` -> `["south", 6, 1]`；`shoot(3, 6, base)` -> `["north", 4, 0]`；穷举 `switch_tick in 1..12, budget in 1..12` 共 144 组全部一致。
2. **REQ-02（25 分）**：`shoot(2, 5, base)` -> `["expired", 5, 1]`；`shoot(2, 6, base + [(1,1)])` -> `["wall", 1, -1]`；`shoot(1, 6, base + [(3,4)])` -> `["blocked_exit", 2, 1]`；`shoot(3, 6, base + [(5,1)])` -> `["wall", 3, 0]`。
3. **REQ-03（20 分）**：在 Stage 3 仅切换门组 B（保持门组 A 为通道 0），验证门组 A 脉冲仍命中北机、门组 B 脉冲命中东侧目标，切换门组 A 不影响门组 B。
4. **REQ-04（25 分）**：依次通关 Stage 1 -> Stage 2（避开封门窗口击中移动哨机）-> Stage 3（清场胜利）；另模拟货车受击归零触发 `cargo_destroyed`，执行 `restart_stage()` 后验证 HP、状态、实体全部恢复初始值。
