extends Node2D

const CELL := 72
const OFFSET := Vector2(120, 80)

var sim := FoldedDepotSim.new()
var player_cell := Vector2i(0, 1)
var last_result: String = "Ready - WASD Move | Click/Space Fire | E Switch Portal | Q Group | R Restart"
var walls: Array = [Vector2i(3, 1)]
var tick_accum: float = 0.0

func _process(delta: float) -> void:
	tick_accum += delta
	if tick_accum >= 0.75:
		tick_accum = 0.0
		if not sim.game_over and not sim.stage_cleared:
			sim.advance_world_tick()
			queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_W: player_cell.y = maxi(0, player_cell.y - 1)
			KEY_S: player_cell.y = mini(5, player_cell.y + 1)
			KEY_A: player_cell.x = maxi(0, player_cell.x - 1)
			KEY_D: player_cell.x = mini(1, player_cell.x + 1)
			KEY_E:
				var st := sim.toggle_channel()
				last_result = "Group %s switched to channel %d" % [sim.active_group, int(st)]
			KEY_Q:
				if sim.stage == 3:
					sim.select_group("B" if sim.active_group == "A" else "A")
					last_result = "Active group: %s" % sim.active_group
			KEY_R:
				sim.restart_stage()
				last_result = "Stage %d restarted" % sim.stage
			KEY_SPACE:
				_fire_pulse()
			KEY_N:
				if sim.stage_cleared and sim.stage < 3:
					sim.load_stage(sim.stage + 1)
					last_result = "Loaded Stage %d" % sim.stage
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_fire_pulse()
		queue_redraw()

func _fire_pulse() -> void:
	if sim.game_over:
		return
	var res := sim.fire_dual_group_shot(player_cell, Vector2i.RIGHT, 8, walls)
	last_result = "Shot result: %s" % [str(res)]
	if sim.stage_cleared:
		last_result += " | STAGE %d CLEARED! Press N for next" % sim.stage

func _cell_rect(c: Vector2i) -> Rect2:
	return Rect2(OFFSET + Vector2(c.x * CELL, c.y * CELL), Vector2(CELL - 4, CELL - 4))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(960, 600)), Color(0.08, 0.10, 0.14))
	for x in range(10):
		for y in range(6):
			draw_rect(_cell_rect(Vector2i(x, y)), Color(0.14, 0.17, 0.22), true)
	for w in walls:
		draw_rect(_cell_rect(w), Color(0.45, 0.48, 0.54), true)
	# Portal A entry & exits
	draw_rect(_cell_rect(Vector2i(2, 1)), Color(0.15, 0.65, 0.95), true)
	draw_rect(_cell_rect(Vector2i(5, 0)), Color(0.2, 0.85, 0.5) if not sim.group_channels["A"] else Color(0.2, 0.35, 0.3), true)
	draw_rect(_cell_rect(Vector2i(3, 4)), Color(0.95, 0.6, 0.15) if sim.group_channels["A"] else Color(0.35, 0.25, 0.15), true)
	if sim.stage == 3:
		draw_rect(_cell_rect(Vector2i(2, 3)), Color(0.75, 0.35, 0.95), true)
		draw_rect(_cell_rect(Vector2i(6, 1)), Color(0.85, 0.45, 0.95) if not sim.group_channels["B"] else Color(0.3, 0.2, 0.35), true)
		draw_rect(_cell_rect(Vector2i(4, 5)), Color(0.95, 0.85, 0.2) if sim.group_channels["B"] else Color(0.35, 0.3, 0.15), true)
	# Cargo truck at (0,4)
	draw_rect(_cell_rect(Vector2i(0, 4)), Color(0.2, 0.75, 0.35) if sim.cargo_hp > 0 else Color(0.6, 0.15, 0.15), true)
	# Enemies
	for e in sim.enemies:
		if e["alive"]:
			draw_rect(_cell_rect(e["pos"]), Color(0.92, 0.24, 0.28), true)
	# Player & aim line
	var p_center := OFFSET + Vector2(player_cell.x * CELL + CELL * 0.5, player_cell.y * CELL + CELL * 0.5)
	draw_circle(p_center, 22.0, Color(0.95, 0.95, 0.98))
	draw_line(p_center, p_center + Vector2(CELL * 1.8, 0), Color(0.4, 0.9, 1.0), 3.0)
	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, Vector2(24, 34), "FOLDED DEPOT | Stage %d/3 | Cargo HP: %d/%d | Group %s (A=%d B=%d)" % [
			sim.stage, sim.cargo_hp, sim.max_cargo_hp, sim.active_group, int(sim.group_channels["A"]), int(sim.group_channels["B"])
		], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		draw_string(font, Vector2(24, 570), last_result, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.85, 0.92, 1.0))
