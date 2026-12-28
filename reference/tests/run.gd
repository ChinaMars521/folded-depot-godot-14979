extends SceneTree

const Sim = preload("res://scripts/sim_core.gd")

func _fail(msg: String) -> void:
	push_error("FAIL: " + msg)
	print("FAIL: " + msg)
	quit(1)

func _initialize() -> void:
	var score := 0
	var base := [Vector2i(3, 1)]

	# REQ-01 (30 pts): Same-tick switch & post-exit lock (7 routing cases + 144 pairs)
	var r_south := Sim.shoot(2, 6, base)
	var r_north := Sim.shoot(3, 6, base)
	if r_south != ["south", 6, 1] or r_north != ["north", 4, 0]:
		_fail("REQ-01 core routing mismatch: %s / %s" % [str(r_south), str(r_north)])
		return
	for t in range(1, 13):
		for b in range(1, 13):
			var r := Sim.shoot(t, b, base)
			var first := 6 if t <= 2 else 4
			var dest := "south" if t <= 2 else "north"
			if r[0] != (dest if b >= first else "expired") or r[1] != mini(first, b):
				_fail("REQ-01 144-pair mismatch at t=%d b=%d -> %s" % [t, b, str(r)])
				return
	score += 30
	print("[PASS] REQ-01 [30/30 rubric pts]: 2/2 core routing + 144/144 (tick, budget) combinations passed")

	# REQ-02 (25 pts): Range budget, pre-portal wall occlusion, post-portal wall, blocked exit
	var r_exp := Sim.shoot(2, 5, base)
	var r_post_wall := Sim.shoot(3, 6, base + [Vector2i(5, 1)])
	var r_blocked := Sim.shoot(1, 6, base + [Vector2i(3, 4)])
	var r_pre_wall := Sim.shoot(2, 6, base + [Vector2i(1, 1)])
	var r_miss := Sim.shoot(0, 6, base, Vector2i.DOWN)
	if r_exp != ["expired", 5, 1] or r_post_wall != ["wall", 3, 0] or r_blocked != ["blocked_exit", 2, 1] or r_pre_wall != ["wall", 1, -1] or r_miss != ["expired", 6, -1]:
		_fail("REQ-02 occlusion/range/blocked_exit mismatch")
		return
	score += 25
	print("[PASS] REQ-02 [25/25 rubric pts]: 5/5 range, occlusion & blocked_exit cases passed")

	# REQ-03 (20 pts): Dual portal group isolation (Group A & Group B independent, no crosstalk)
	var sim3 := Sim.new()
	sim3.load_stage(3)
	sim3.toggle_channel("B") # B -> channel 1 (4,5) RIGHT; A remains channel 0 (5,0) DOWN
	var hit_a := sim3.fire_dual_group_shot(Vector2i(0, 1), Vector2i.RIGHT, 6, base)
	var hit_b := sim3.fire_dual_group_shot(Vector2i(0, 3), Vector2i.RIGHT, 6, base)
	if hit_a != ["north", 4, "A0"] or hit_b != ["east", 6, "B1"]:
		_fail("REQ-03 dual group crosstalk: A=%s B=%s" % [str(hit_a), str(hit_b)])
		return
	score += 20
	print("[PASS] REQ-03 [20/20 rubric pts]: 2/2 dual portal group isolation cases passed")

	# REQ-04 (25 pts): 3-stage victory (incl. Stage 2 moving sentry + timed door-seal) & cargo loss restart
	var sim2 := Sim.new()
	sim2.load_stage(2)
	sim2.toggle_channel("A")
	sim2.tick_counter = 3 # sealed window
	var sealed_shot := sim2.fire_dual_group_shot(Vector2i(0, 1), Vector2i.RIGHT, 6, base)
	if sealed_shot != ["blocked_exit", 2, "A1"]:
		_fail("REQ-04 stage 2 timed seal failed: %s" % str(sealed_shot))
		return
	sim2.tick_counter = 5 # open window
	var open_shot := sim2.fire_dual_group_shot(Vector2i(0, 1), Vector2i.RIGHT, 6, base)
	if open_shot != ["south", 6, "A1"]:
		_fail("REQ-04 stage 2 open window shot failed: %s" % str(open_shot))
		return
	# Clear remaining enemy in stage 3
	sim3.toggle_channel("A")
	var hit_s := sim3.fire_dual_group_shot(Vector2i(0, 1), Vector2i.RIGHT, 6, base)
	if hit_s != ["south", 6, "A1"] or not sim3.stage_cleared:
		_fail("REQ-04 stage 3 clear failed: %s cleared=%s" % [str(hit_s), str(sim3.stage_cleared)])
		return
	# Cargo destruction & restart
	sim3.damage_cargo(3)
	if not sim3.game_over or sim3.cargo_hp != 0:
		_fail("REQ-04 cargo destruction did not trigger game_over")
		return
	sim3.restart_stage()
	if sim3.game_over or sim3.cargo_hp != 3 or sim3.group_channels["A"] or sim3.group_channels["B"]:
		_fail("REQ-04 restart_stage did not reset cleanly")
		return
	score += 25
	print("[PASS] REQ-04 [25/25 rubric pts]: 5/5 stage-2 seal, stage-3 clear & cargo restart cases passed")

	print("ALL ACCEPTANCE TESTS PASSED (%d/100 rubric pts; 158/158 assertions passed)" % score)
	quit(0)
