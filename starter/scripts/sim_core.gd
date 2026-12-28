class_name FoldedDepotSim
extends RefCounted

# Starter template for Folded Depot (#14979).
# TODO: Implement fixed-step portal switching, exit locking, range budget,
# dual-group isolation, and 3-stage progression per brief/README.md.

var stage: int = 1
var cargo_hp: int = 3
var max_cargo_hp: int = 3
var game_over: bool = false
var stage_cleared: bool = false
var active_group: String = "A"
var group_channels: Dictionary = {"A": false, "B": false}
var enemies: Array = [{"id": "north", "pos": Vector2i(5, 2), "alive": true, "patrol": []}]

func toggle_channel(group_name: String = "") -> bool:
	var g := active_group if group_name == "" else group_name
	group_channels[g] = not bool(group_channels.get(g, false))
	return bool(group_channels[g])

static func shoot(_switch_tick: int, budget: int, _walls: Array, _aim: Vector2i = Vector2i.RIGHT) -> Array:
	return ["expired", budget, -1]
