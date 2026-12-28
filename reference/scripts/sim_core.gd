class_name FoldedDepotSim
extends RefCounted

# Fixed-step deterministic simulation core for Folded Depot (#14979).
# Tick order: 1) switch portal -> 2) advance projectile -> 3) wall check
# -> 4) portal entry & lock -> 5) blocked exit check -> 6) target hit check.

var stage: int = 1
var cargo_hp: int = 3
var max_cargo_hp: int = 3
var game_over: bool = false
var stage_cleared: bool = false
var active_group: String = "A"
var group_channels: Dictionary = {"A": false, "B": false}
var tick_counter: int = 0
var enemies: Array = []

func _init() -> void:
	load_stage(1)

func load_stage(s: int) -> void:
	stage = clampi(s, 1, 3)
	cargo_hp = max_cargo_hp
	game_over = false
	stage_cleared = false
	active_group = "A"
	group_channels = {"A": false, "B": false}
	tick_counter = 0
	if stage == 1:
		enemies = [
			{"id": "north", "pos": Vector2i(5, 2), "alive": true, "patrol": []},
			{"id": "south", "pos": Vector2i(7, 4), "alive": true, "patrol": []},
		]
	elif stage == 2:
		enemies = [
			{"id": "sentry", "pos": Vector2i(6, 2), "alive": true, "patrol": [Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(7, 2)]},
			{"id": "south", "pos": Vector2i(7, 4), "alive": true, "patrol": []},
		]
	else:
		enemies = [
			{"id": "north", "pos": Vector2i(5, 2), "alive": true, "patrol": []},
			{"id": "south", "pos": Vector2i(7, 4), "alive": true, "patrol": []},
			{"id": "east", "pos": Vector2i(8, 5), "alive": true, "patrol": []},
		]

func restart_stage() -> void:
	load_stage(stage)

func toggle_channel(group_name: String = "") -> bool:
	var g := active_group if group_name == "" else group_name
	group_channels[g] = not bool(group_channels.get(g, false))
	return bool(group_channels[g])

func select_group(group_name: String) -> void:
	if group_name in ["A", "B"]:
		active_group = group_name

func damage_cargo(amount: int = 1) -> void:
	cargo_hp = maxi(0, cargo_hp - amount)
	if cargo_hp == 0:
		game_over = true

func advance_world_tick() -> void:
	tick_counter += 1
	for e in enemies:
		if e["alive"] and e["patrol"].size() > 0:
			var p: Array = e["patrol"]
			e["pos"] = p[tick_counter % p.size()]

func is_stage2_exit_sealed(world_tick: int) -> bool:
	# Sealed on ticks 3 and 4 of every 6-tick cycle
	var m := world_tick % 6
	return stage == 2 and (m == 3 or m == 4)

static func shoot(switch_tick: int, budget: int, walls: Array, aim: Vector2i = Vector2i.RIGHT) -> Array:
	var pos := Vector2i(0, 1)
	var direction := aim
	var channel_b := false
	var portal := -1
	for tick in range(1, budget + 1):
		if tick == switch_tick:
			channel_b = true
		pos += direction
		if pos in walls:
			return ["wall", tick, portal]
		if pos == Vector2i(2, 1):
			portal = int(channel_b)
			if channel_b:
				pos = Vector2i(3, 4)
				direction = Vector2i.RIGHT
			else:
				pos = Vector2i(5, 0)
				direction = Vector2i.DOWN
			if pos in walls:
				return ["blocked_exit", tick, portal]
		if pos == Vector2i(5, 2):
			return ["north", tick, portal]
		if pos == Vector2i(7, 4):
			return ["south", tick, portal]
	return ["expired", budget, portal]

func fire_dual_group_shot(origin: Vector2i, aim: Vector2i, budget: int, walls: Array, switch_group: String = "", switch_tick: int = -1) -> Array:
	var pos := origin
	var direction := aim
	var local_channels := group_channels.duplicate()
	var used_portal := ""
	for tick in range(1, budget + 1):
		if tick == switch_tick and switch_group in local_channels:
			local_channels[switch_group] = not bool(local_channels[switch_group])
		pos += direction
		if pos in walls:
			return ["wall", tick, used_portal]
		# Group A portal at (2,1)
		if pos == Vector2i(2, 1):
			var ch_a := bool(local_channels["A"])
			used_portal = "A1" if ch_a else "A0"
			if ch_a:
				pos = Vector2i(3, 4)
				direction = Vector2i.RIGHT
			else:
				pos = Vector2i(5, 0)
				direction = Vector2i.DOWN
			if pos in walls or (stage == 2 and ch_a and is_stage2_exit_sealed(tick_counter)):
				return ["blocked_exit", tick, used_portal]
		# Group B portal at (2,3) - completely independent from Group A
		elif pos == Vector2i(2, 3):
			var ch_b := bool(local_channels["B"])
			used_portal = "B1" if ch_b else "B0"
			if ch_b:
				pos = Vector2i(4, 5)
				direction = Vector2i.RIGHT
			else:
				pos = Vector2i(6, 1)
				direction = Vector2i.DOWN
			if pos in walls:
				return ["blocked_exit", tick, used_portal]
		for e in enemies:
			if e["alive"] and e["pos"] == pos:
				e["alive"] = false
				if _all_enemies_cleared():
					stage_cleared = true
				return [e["id"], tick, used_portal]
	return ["expired", budget, used_portal]

func _all_enemies_cleared() -> bool:
	for e in enemies:
		if e["alive"]:
			return false
	return true
