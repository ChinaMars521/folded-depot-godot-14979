extends SceneTree

# Drives the actual project scene. Caller controls the clock, not the results.
func _initialize() -> void:
	call_deferred("_play")

func _key(code: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		root.push_input(e,true)

func _click(pos: Vector2) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.pressed = down
		root.push_input(e,true)

func _step(n: int) -> void:
	for i in n:
		current_scene.advance()

func _fail(why: String) -> void:
	printerr("SCENE FAILED: ",why)
	quit(1)

func _play() -> void:
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		_fail("Could not load main scene")
		return
	await scene_changed
	var g = current_scene
	if g == null or g.get("sim") == null:
		_fail("No live simulation")
		return
	g.set_process(false)
	_key(KEY_SPACE)
	_step(1)
	_key(KEY_E)
	_step(5)
	if g.last_result != "south" or g.sim.stage_cleared:
		_fail("Switch before crossing must hit south")
		return
	_key(KEY_R)
	_click(g.hangar.camera.unproject_position(g.hangar.cell(Vector2i(2,1),0.4)))
	_step(2)
	_key(KEY_E)
	_step(2)
	if g.last_result != "north":
		_fail("Post-entry switching redirected the shot")
		return
	_key(KEY_SPACE)
	_step(6)
	if not g.sim.stage_cleared:
		_fail("Stage 1")
		return
	_key(KEY_N)
	_key(KEY_E)
	_step(18)
	_key(KEY_SPACE)
	_step(2)
	if g.sim.stage != 2 or g.last_result != "blocked_exit":
		_fail("Closed gate must consume the pulse")
		return
	_step(10)
	_key(KEY_SPACE)
	_step(6)
	if g.last_result != "south":
		_fail("Reopened A1 did not let the shot through")
		return
	_key(KEY_S)
	_key(KEY_D)
	_key(KEY_P)
	_step(6)
	if g.sim.tick_counter != 6:
		_fail("Pause did not freeze the sentry")
		return
	_key(KEY_P)
	_key(KEY_SPACE)
	_step(8)
	if not g.sim.stage_cleared or g.last_result != "sentry":
		_fail("Moving sentry not hit on row 3")
		return
	_key(KEY_N)
	_key(KEY_SPACE)
	_step(216)
	if g.sim.stage != 3 or not g.sim.game_over or g.sim.cargo_hp != 0:
		_fail("Unprotected truck did not fail after three raids")
		return
	_key(KEY_R)
	if g.sim.cargo_hp != 3 or g.sim.tick_counter or g.sim.game_over or g.sim.under_attack or g.player != Vector2i(0,1) or not g.pulse.is_empty():
		_fail("Restart did not reset stage and flight state")
		return
	_key(KEY_SPACE)
	_step(4)
	_key(KEY_E)
	_key(KEY_SPACE)
	_step(6)
	_key(KEY_S)
	_key(KEY_S)
	_key(KEY_Q)
	_key(KEY_E)
	_key(KEY_SPACE)
	_step(6)
	if not g.sim.stage_cleared or g.last_result != "east" or not g.sim.group_channels.A or not g.sim.group_channels.B:
		_fail("Group B exit or final stage failed")
		return
	_key(KEY_N)
	if g.sim.stage != 1 or g.sim.stage_cleared:
		_fail("New run failed")
		return
	print("SCENE PASSED: mouse, in-flight switch + lock, seal + moving sentry, pause, cargo loss + restart, 3 stages")
	quit(0)
