extends Node2D

const Simulation = preload("res://scripts/sim_core.gd")
const Hangar = preload("res://scripts/hangar.gd")
const DT := 0.14
const ICE := Color("5cdeff")
const LILAC := Color("d3acff")
const AMBER := Color("ffae60")
const NIGHT := Color("0a1322")
const WHITE := Color("edfbff")
const ALERT := Color("ff6272")
var hangar := Hangar.new()
var sim := Simulation.new()
var player := Vector2i(0,1)
var direction := Vector2i.RIGHT
var pulse := {}
var last_result := ""
var start := Vector3.ZERO
var finish := Vector3.ZERO
var timer := 0.0
var phase := 0
var elapsed := 0.0
var damage_flash := 0.0
var message := ""
var paused := false
var regular := SystemFont.new()
var bold := SystemFont.new()
var shade := GradientTexture2D.new()

func _ready() -> void:
	add_child(hangar)
	regular.font_names = PackedStringArray(["PingFang SC","Microsoft YaHei","Noto Sans CJK SC","Arial"])
	bold.font_names = regular.font_names
	bold.font_weight = 750
	shade.fill_from = Vector2(0,0)
	shade.fill_to = Vector2(0,1)
	shade.gradient = Gradient.new()
	shade.gradient.offsets = PackedFloat32Array([0,0.16,0.75,0.93,1.0])
	shade.gradient.colors = PackedColorArray([Color("050c19fd"),Color("06132714"),Color("07122119"),Color("050e1df0"),Color("050d19ff")])
	load_level(1)

func load_level(s: int) -> void:
	sim.load_stage(s)
	hangar.reset(sim)
	player = Vector2i(0,1)
	direction = Vector2i.RIGHT
	pulse = {}
	last_result = ""
	paused = false
	phase = 0
	timer = 0
	damage_flash = 0
	message = [
		"空格击破北机，再按 E 切换出口，射击南机。",
		"移到第 3 行直击哨机，回到第 2 行走 A1。红色封锁期间无法穿越。",
		"先清理 A 组守卫，向下移两格，按 Q 和 E 点亮 B1。"
	][sim.stage-1]
	hangar.aim_path(sim,player,direction)
	hangar.animate(sim,player,direction,0,1.0)

func _process(delta: float) -> void:
	if not paused:
		elapsed += delta
		timer += minf(delta,0.35)
		damage_flash = maxf(0.0,damage_flash-delta)
		while timer >= DT:
			timer -= DT
			advance()
		if not pulse.is_empty():
			hangar.shot.position = start.lerp(finish,timer/DT)
		hangar.animate(sim,player,direction,elapsed,delta)
	queue_redraw()

func _target_cursor(pos: Vector2) -> Vector2i:
	var center := hangar.camera.unproject_position(hangar.cell(player,0.4))
	var offset := pos-center
	if absf(offset.x) >= absf(offset.y): return Vector2i.RIGHT if offset.x>=0 else Vector2i.LEFT
	return Vector2i.DOWN if offset.y>0 else Vector2i.UP

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			load_level(sim.stage)
			return
		if event.keycode == KEY_N and sim.stage_cleared:
			load_level(sim.stage%3 + 1)
			return
		if event.keycode == KEY_M:
			hangar.quiet = not hangar.quiet
		if event.keycode == KEY_P:
			paused = not paused
		if paused or sim.game_over or sim.stage_cleared: return
		match event.keycode:
			KEY_W, KEY_UP: player.y = maxi(0,player.y-1)
			KEY_S, KEY_DOWN: player.y = mini(5,player.y+1)
			KEY_A, KEY_LEFT: player.x = maxi(0,player.x-1)
			KEY_D, KEY_RIGHT: player.x = mini(1,player.x+1)
			KEY_Q:
				if sim.stage==3:
					sim.select_group("B" if sim.active_group=="A" else "A")
					hangar.sound("computerNoise_002",1.15,-18)
					message = "正在控制 %s 组。按 E 切换它的出口。" % sim.active_group
			KEY_E:
				var channel := sim.toggle_channel()
				message = "已切换至 %s%d。已出门的脉冲继续原路线。" % [sim.active_group,int(channel)]
				hangar.sound("doorOpen_001",1.55,-17)
			KEY_SPACE:
				direction = Vector2i.RIGHT
				fire()
		if player == Vector2i(0,4):
			player.x = 1
		hangar.aim_path(sim,player,direction)
	elif event is InputEventMouseMotion and not paused and not sim.game_over and not sim.stage_cleared:
		var next := _target_cursor(event.position)
		if next != direction:
			direction = next
			hangar.aim_path(sim,player,direction)
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if paused: return
		if sim.stage_cleared:
			load_level(sim.stage%3 + 1)
		elif sim.game_over:
			load_level(sim.stage)
		elif not paused:
			direction = _target_cursor(event.position)
			hangar.aim_path(sim,player,direction)
			fire()

func fire() -> void:
	if not pulse.is_empty() or sim.stage_cleared or sim.game_over: return
	if sim.stage == 3 and not sim.under_attack:
		sim.under_attack = true
		sim.tick_counter = 0
		phase = 0
	# A new shot always gets one full step before the first grid boundary.
	timer = 0.0
	pulse = sim.projectile(player,direction,8)
	start = hangar.cell(player,0.62)
	finish = hangar.cell(player+direction,0.62)
	hangar.shot.position = start
	hangar.shot.visible = true
	hangar.sound("laserSmall_001",1.12,-11)

func advance() -> void:
	if sim.stage_cleared or sim.game_over or paused: return
	phase = (phase+1)%6
	if phase == 0:
		var prev := sim.cargo_hp
		sim.advance_world_tick()
		hangar.aim_path(sim,player,direction)
		if prev != sim.cargo_hp:
			for drone in hangar.drones:
				if drone.visible:
					hangar.raid(drone.position)
					break
			hangar.burst(hangar.crate.position+Vector3.UP,Hangar.ORANGE,18)
			hangar.sound("explosionCrunch_001",0.75)
			damage_flash = 0.34
			message = "货车遭到袭击！剩余耐久 %d / 3" % sim.cargo_hp
			if sim.game_over:
				hangar.shot.visible = false
				pulse.clear()
				return
	if pulse.is_empty(): return
	var result := sim.advance_shot(pulse,sim.walls_for_stage(),sim.group_channels)
	start = hangar.cell(pulse.pos,0.62)
	finish = hangar.cell(pulse.pos+pulse.direction,0.62)
	if pulse.jump:
		hangar.burst(start,Hangar.CYAN,7)
		hangar.sound("forceField_002",1.5,-18)
	if result == "": return
	last_result = result
	hangar.shot.visible = false
	match result:
		"wall","blocked_exit":
			message = "出口封锁，等红灯熄灭再试。" if result=="blocked_exit" else "脉冲被隔墙挡下。沿虚线寻找入射路线。"
			hangar.burst(start,Hangar.ORANGE,9)
		"expired": message = "射程耗尽。调整位置或等哨机进入射线。"
		_:
			hangar.burst(start,Hangar.ORANGE,22)
			hangar.sound("explosionCrunch_001",1.1)
			message = "击中目标  ·  %d 格  ·  %s" % [pulse.steps,"直射" if pulse.portal=="" else pulse.portal]
			if sim.stage==2 and result=="south": message += "    向下移到第 3 行直射哨机。"
			if sim.stage==3 and result=="south": message += "    第 4 行控制 B1。"
	pulse.clear()
	hangar.aim_path(sim,player,direction)

func label(at: Vector2, s: String, size: int, color: Color, heavy := false, centered := false) -> void:
	var f := bold if heavy else regular
	if centered: at.x -= f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5
	draw_string_outline(f,at+Vector2(0,1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color("060c17ce"))
	draw_string(f,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func panel(rect: Rect2, border: Color, fill := Color("0a1828ed")) -> void:
	var r := rect.position
	var s := rect.size
	var points := PackedVector2Array([r+Vector2(7,0),r+Vector2(s.x,0),r+s-Vector2(0,7),r+s-Vector2(7,0),r+Vector2(0,s.y),r+Vector2(0,7),r+Vector2(7,0)])
	draw_colored_polygon(points,fill)
	draw_polyline(points,border,1.45,true)

func _draw() -> void:
	if not shade.gradient: return
	draw_texture_rect(shade,Rect2(0,0,1280,800),false)
	if damage_flash>0:
		draw_rect(Rect2(0,0,1280,800),Color(1,0.12,0.05,damage_flash))
	for j in 3:
		var x := j*13+35
		draw_colored_polygon(PackedVector2Array([Vector2(x,68),Vector2(x+13,30),Vector2(x+22,30),Vector2(x+9,68)]),ICE if j<2 else AMBER)
	label(Vector2(105,52),"折叠货栈",31,WHITE,true)
	label(Vector2(107,78),"F O L D E D    D E P O T",13,ICE,true)
	label(Vector2(640,44),"0%d   /   03     %s" % [sim.stage,["折返航道","脉冲封锁","双门护送"][sim.stage-1]],21,WHITE,true,true)
	for i in 3:
		draw_rect(Rect2(523+i*81,63,72,4),ICE if i<sim.stage else Color("40536e"))
	label(Vector2(1055,44),"货车耐久",17,WHITE,true)
	for i in 3:
		draw_rect(Rect2(1143+i*32,29,26,16),AMBER if i<sim.cargo_hp else Color("573336"))
	var detail := "巡逻机剩余  %02d" % sim.enemies.filter(func(e): return e.alive).size()
	if sim.under_attack and not sim.stage_cleared: detail="下次袭击    %.1f s" % maxf(0.0,((sim.RAID_PERIOD-sim.tick_counter%sim.RAID_PERIOD)*6-phase)*DT-timer)
	label(Vector2(1144,77),detail,16,AMBER,true,true)
	for id in hangar.gates:
		var gate: Dictionary = hangar.gates[id]
		var pt := hangar.camera.unproject_position(gate.base.position+Vector3.UP*0.26)
		var open: bool = id.length()==1 or id.right(1)==str(int(sim.group_channels[id.left(1)]))
		var locked: bool = id=="A1" and sim.is_stage2_exit_sealed(sim.tick_counter)
		var c := ICE if id.begins_with("A") else LILAC
		label(pt+Vector2(0,6),"封锁" if locked else id,17,ALERT if locked else c if open else Color("8393ae"),true,true)
	for i in sim.enemies.size():
		if not sim.enemies[i].alive: continue
		var dp := hangar.camera.unproject_position(hangar.drones[i].position+Vector3.UP*1.12)
		for off in [-1,1]:
			draw_polyline(PackedVector2Array([dp+Vector2(off*24,0),dp+Vector2(off*31,0),dp+Vector2(off*31,9)]),ALERT,2.5,true)
		draw_rect(Rect2(dp.x-13,dp.y,26,4),ALERT)
	if sim.stage_cleared or sim.game_over or paused:
		panel(Rect2(410,317,460,146),AMBER if sim.game_over else ICE)
		var title := "货车损毁" if sim.game_over else ("货栈安全" if sim.stage==3 else "区域肃清")
		label(Vector2(640,381),"已暂停" if paused else title,34,WHITE,true,true)
		var prompt := "R    重试本关" if sim.game_over else ("N    再玩一轮" if sim.stage==3 else "N    前往下一关")
		label(Vector2(640,426),"P    继续" if paused else prompt,19,ICE,true,true)
	panel(Rect2(47,666,225,68),ICE if sim.active_group=="A" else LILAC)
	label(Vector2(71,691),"出口控制    /    E",14,ICE if sim.active_group=="A" else LILAC,true)
	label(Vector2(70,720),"A%d      %s" % [int(sim.group_channels.A),("B%d" % int(sim.group_channels.B)) if sim.stage==3 else "单门组"],21,WHITE,true)
	panel(Rect2(1008,666,225,68),Color("476782"))
	label(Vector2(1027,691),"脉冲射程",15,WHITE,true)
	var cells := 8 if pulse.is_empty() else 8-int(pulse.steps)
	for i in 8:
		draw_rect(Rect2(1027+i*24,706,19,10),ICE if i<cells else STEEL_DIM)
	label(Vector2(640,702),message,18,WHITE,true,true)
	label(Vector2(640,770),"WASD   移动      鼠标   瞄准射击      空格   向右发射      E   切出口      Q   切门组      R   重开      P   暂停      M   声音",16,Color("ccdae6"),false,true)
const STEEL_DIM := Color("44566c")
