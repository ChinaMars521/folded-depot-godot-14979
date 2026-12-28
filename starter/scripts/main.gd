extends Node2D
const CELL := 72
const OFFSET := Vector2(120, 80)
var player_cell := Vector2i(0, 1)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(960, 600)), Color(0.08, 0.10, 0.14))
	var p_center := OFFSET + Vector2(player_cell.x * CELL + CELL * 0.5, player_cell.y * CELL + CELL * 0.5)
	draw_circle(p_center, 22.0, Color(0.95, 0.95, 0.98))
	draw_line(p_center, p_center + Vector2(CELL * 1.8, 0), Color(0.4, 0.9, 1.0), 3.0)
