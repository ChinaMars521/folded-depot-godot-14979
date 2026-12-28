extends "res://scripts/stage.gd"

const CYAN := Color("34cdeb")
const VIOLET := Color("9657ff")
const ORANGE := Color("ff7130")
const STEEL := Color("41566e")
const DARK := Color("111c2b")
const HAZARD := Color("fcc14d")
const RED := Color("fc3346")
const GRID := 1.78
var active: Node3D
var bot: Node3D
var drones := []
var gates := {}
var portal_lights := {}
var crate: Node3D
var shot: Node3D
var sights := []

func cell(p: Vector2i, h := 0.0) -> Vector3:
	return Vector3((p.x-4.5)*GRID,h,(p.y-2.5)*GRID)

func _ready() -> void:
	build(23.0,55,Color("99b8db"),Color("c9e6ff"),Color("142032"))
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.position = Vector3(3.5,28.7,25.6)
	camera.fov = 35.0
	camera.look_at(Vector3(0,0,0.55))
	sun.light_energy = 0.78
	sun.rotation_degrees = Vector3(-39,-42,0)
	_floor()
	_infrastructure()

func _floor() -> void:
	box(Vector3(0,-0.68,0),Vector3(30,1,23),DARK)
	for x in 10:
		for y in 6:
			var p := cell(Vector2i(x,y))
			var col := Color("264655") if x<2 else (Color("35455b") if (x+y)%2 else Color("304056"))
			box(p-Vector3.UP*0.115,Vector3(GRID-0.03,0.22,GRID-0.03),col,self,0,0.26)
			for s in [-1,1]:
				box(p+Vector3(0.68*s,0.004,0.68*s),Vector3(0.17,0.012,0.035),Color("758696"))
				box(p+Vector3(0.75*s,0.004,0.60*s),Vector3(0.034,0.013,0.17),Color("758696"))
			if x in [4,7,9] and y%3==0:
				for k in range(5):
					box(p+Vector3(0.1*k-0.2,0.009,0.47),Vector3(0.048,0.015,0.14),Color("648097"))
			if x == 1:
				for j in range(4):
					box(p+Vector3(0.85,0.013,-0.6+j*0.41),Vector3(0.035,0.02,0.26),CYAN,self,0.6)
	for side in [-1,1]:
		for x in 10:
			var p := Vector3((x-4.5)*GRID,0.03,side*5.55)
			box(p,Vector3(1.74,0.25,0.36),STEEL,self,0,0.65)
			if x%3 != 1:
				box(p+Vector3(0,0.13,0),Vector3(1.04,0.025,0.074),ORANGE,self,1.5)
			else:
				for j in 6:
					box(p+Vector3(-0.57+j*0.228,0.13,0),Vector3(0.115,0.02,0.34),HAZARD).rotation.y = -0.47
		for z in 6:
			box(Vector3(side*9.12,0.05,(z-2.5)*GRID),Vector3(0.37,0.38,1.76),STEEL)
			box(Vector3(side*9.12,0.25,(z-2.5)*GRID),Vector3(0.08,0.03,1.12),CYAN,self,0.7)

func _infrastructure() -> void:
	for side in [-1,1]:
		for x in range(-4,5):
			var at := Vector3(2.54*x,-0.18,side*7.56)
			model("shipping-container-a" if (x+side)%3==0 else "shipping-container-b",at,2.5,PI/2,self,Color("a1adc5"))
			if side == -1 and abs(x)>1 and x%2:
				model("shipping-container-a",at+Vector3.UP*1.04,2.48,PI/2)
			model("metalFence",Vector3(2.54*x,0.12,side*5.91),2.51,0,self,Color("586684"))
		for z in range(-4,5):
			var at := Vector3(side*10.9,-0.1,z*2.18)
			model("shipping-container-a" if z%3==0 else "shipping-container-b",at,2.1,0,self,Color("c5cddd"))
			if z%2==0:
				model("detail-tank",at+Vector3(0,0.88,0),1.58)
			model("pipeStraight",Vector3(side*9.77,0.25,z*2.18),2.18)
		for z in [-4.5,0,4.5]:
			var p := Vector3(9.64*side,0.08,z)
			model("metalStructure",p,0.95,0,self,Color("697d99"))
			model("metalStructure",p+Vector3.UP*0.95,0.95,0,self,Color("697d99"))
			box(p+Vector3.UP*1.91,Vector3(1.11,0.19,0.93),STEEL)
			box(p+Vector3(-side*0.34,2.04,0),Vector3(0.39,0.12,0.85),ORANGE,self,2.8)
		model("chimney-small",Vector3(side*8.8,0.1,-6.9),1.13)
		model("pipeCorner",Vector3(side*9.5,0.1,-6.4),1.24)
		for x in range(3):
			model("barrelLarge",Vector3(7.16*side+x*0.66,0,6.47),0.61)
		for x in range(3):
			model("consoleScreen",Vector3(side*(3+x),0.09,-6.46),0.83,0.12*side)
		lamp(Vector3(8.66*side,1.9,-3.5),ORANGE,2.8,5.7)
		lamp(Vector3(7.1*side,2.0,5.6),CYAN,1.9,5.7)
		for j in range(-1,2):
			var stack := Vector3(11.44*side,0.06,3.6*j)
			model("shipping-container-a",stack,3.38,0,self,Color("fa9d7d"))
			model("shipping-container-b" if j==0 else "shipping-container-a",stack+Vector3.UP*1.42,3.38,0.02*side,self,Color("afced9"))
		for z in [-2.35,2.35]:
			for j in range(3):
				box(Vector3((9.56+j*0.24)*side,1.46,z),Vector3(0.17,0.19,3.61),Color("49617b"),self,0,0.43)
			for j in [-1,1]:
				box(Vector3(9.79*side,1.49,z+j*1.22),Vector3(0.88,0.31,0.17),HAZARD)
	for x in [-5.0,0.0,5.0]:
		box(Vector3(x,0.4,-6.28),Vector3(3.95,0.37,0.45),DARK)
		box(Vector3(x,0.67,-6.28),Vector3(3.60,0.16,0.12),CYAN,self,2.4)

func _portal(id: String, pos: Vector2i) -> void:
	var pad := group(cell(pos,0.04),active)
	var color := CYAN if id.begins_with("A") else VIOLET
	drum(Vector3(0,0.055,0),0.82,0.79,0.12,DARK,pad,12)
	drum(Vector3(0,0.13,0),0.59,0.63,0.05,Color("172138"),pad,32)
	var band := ring(Vector3.UP*0.165,0.68,0.047,color,pad,1.3)
	var inner := ring(Vector3.UP*0.17,0.48,0.032,color,pad,0.91)
	var dial := group(Vector3(0,0.21,0),pad)
	for j in range(4):
		var a := j*PI*0.5
		box(Vector3(cos(a)*0.7,0,sin(a)*0.7),Vector3(0.23,0.16,0.29),STEEL,dial).rotation.y = -a
		box(Vector3(cos(a)*0.7,0.095,sin(a)*0.7),Vector3(0.06,0.05,0.18),color,dial,1.2).rotation.y = -a
	var field := drum(Vector3.UP*0.28,0.52,0.39,0.21,Color(color,0.22),pad,32)
	gates[id] = {"base":pad,"dial":dial,"band":band,"inner":inner,"field":field,"color":color}
	portal_lights[id] = lamp(Vector3(0,0.83,0),color,1.8,2.6,pad)

func _barricade(c: Vector2i) -> void:
	var v := group(cell(c),active)
	box(Vector3(0,0.49,0),Vector3(1.66,0.97,1.63),Color("151e2c"),v,0,0.58)
	box(Vector3(0,1.0,0),Vector3(1.63,0.12,1.56),Color("617087"),v,0,0.44)
	box(Vector3(0,1.08,0),Vector3(1.18,0.06,0.94),Color("273445"),v)
	for i in range(5):
		box(Vector3(-0.4+i*0.2,1.125,0),Vector3(0.083,0.03,0.71),Color("526177"),v)
		box(Vector3(-0.54+i*0.27,0.66,0.826),Vector3(0.135,0.38,0.035),HAZARD,v).rotation.z = -0.5

func reset(sim) -> void:
	if is_instance_valid(active):
		active.free()
	active = group(Vector3.ZERO)
	drones.clear()
	gates.clear()
	portal_lights.clear()
	sights.clear()
	for w in sim.walls_for_stage():
		_barricade(w)
	_portal("A",Vector2i(2,1))
	if sim.stage==3:
		_portal("B",Vector2i(2,3))
	for id in sim.EXITS:
		if id.begins_with("A") or sim.stage==3:
			_portal(id,sim.EXITS[id])
	bot = group(cell(Vector2i(0,1)),active)
	model("robot",Vector3(0,0.08,0),1.33,PI/2,bot)
	model("weapon-turret",Vector3(0,0.5,0),0.87,PI/2,bot,Color("a7e7ff"))
	box(Vector3(0.52,0.84,0),Vector3(0.99,0.17,0.19),DARK,bot)
	box(Vector3(0.95,0.84,0),Vector3(0.13,0.21,0.23),CYAN,bot,1.8)
	ring(Vector3.UP*0.065,0.76,0.045,CYAN,bot)
	lamp(Vector3(0.12,0.66,0.25),CYAN,1.25,2.1,bot)
	crate = group(cell(Vector2i(0,4)),active)
	model("truck",Vector3(0,0.06,0),2.08,0,crate)
	for side in [-1,1]:
		for z in [-0.63,0.61]:
			model("wheel-truck",Vector3(0.45*side,0.02,z),0.39,0,crate)
	box(Vector3(0,1.03,0.46),Vector3(0.75,0.085,0.135),HAZARD,crate,1.42)
	for e in sim.enemies:
		var g := group(cell(e.pos),active)
		model("enemy-ufo-c" if e.id=="sentry" else "enemy-ufo-a",Vector3.ZERO,1.4,0,g,Color("a57391") if e.id=="sentry" else Color("d35453"))
		for s in [-1,1]:
			box(Vector3(0.60*s,0.45,0.13),Vector3(0.19,0.21,0.79),DARK,g)
			box(Vector3(0.60*s,0.56,0.19),Vector3(0.12,0.035,0.47),RED,g,2.1)
		orb(Vector3(0,0.87,0.14),Vector3(0.51,0.21,0.51),Color("331326"),g)
		orb(Vector3(0,0.97,0.15),Vector3(0.32,0.12,0.25),RED,g,1.6)
		ring(Vector3(0,0.19,0),0.62,0.038,RED,g,1.85)
		orb(Vector3(0,0.47,0.49),Vector3(0.34,0.17,0.22),RED,g,1.9)
		lamp(Vector3(0,0.24,0),RED,1.6,2.8,g)
		drones.append(g)
	shot = group(Vector3.ZERO,active)
	orb(Vector3.ZERO,Vector3.ONE*0.33,Color("fcf4c3"),shot,3.5)
	ring(Vector3.ZERO,0.21,0.042,HAZARD,shot)
	lamp(Vector3.ZERO,HAZARD,2,2.4,shot)
	shot.visible = false
	for i in range(8):
		var marker := box(Vector3.ZERO,Vector3.ONE,CYAN,active,1.5)
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marker.visible = false
		sights.append(marker)

func aim_path(sim, origin: Vector2i, direction: Vector2i) -> void:
	var pulse: Dictionary = sim.projectile(origin,direction,8)
	var walls: Array = sim.walls_for_stage()
	for marker in sights:
		marker.visible = false
	for marker in sights:
		var start := cell(pulse.pos,0.42)
		var end := cell(pulse.pos+pulse.direction,0.42)
		var result: String = sim.advance_shot(pulse,walls,sim.group_channels,false)
		marker.position = (start+end)*0.5
		marker.scale = Vector3(0.029,0.029,GRID*0.74)
		marker.look_at(end)
		marker.visible = true
		marker.material_override = paint(ORANGE if result in ["wall","blocked_exit"] else CYAN,1.6)
		if result!="" or absf(end.x)>9.5 or absf(end.z)>5.6:
			break

func animate(sim, player: Vector2i, aim: Vector2i, clock: float, delta: float) -> void:
	bot.position = bot.position.lerp(cell(player),minf(delta*18,1.0))
	bot.rotation.y = -atan2(aim.y,aim.x)
	for i in drones.size():
		var d: Node3D = drones[i]
		d.visible = sim.enemies[i].alive
		d.position = d.position.lerp(cell(sim.enemies[i].pos,0.39+0.11*sin(clock*2.7+i)),minf(1,delta*12))
		d.rotation.y = 0.38*sin(clock*2.4+i)
		d.rotation.z = 0.1*sin(clock*2)
	for id in gates:
		var g: Dictionary = gates[id]
		var sealed: bool = id=="A1" and sim.is_stage2_exit_sealed(sim.tick_counter)
		var live: bool = id.length()==1 or id.right(1)==str(int(sim.group_channels[id.left(1)]))
		g.dial.rotation.y = clock*(1.43 if live else 0.15)
		g.inner.position.y = 0.26 + 0.075*sin(4*clock)
		g.field.visible = live and not sealed
		g.band.material_override = paint(RED if sealed else (g.color if live else STEEL),1.34 if live else 0.05)
		g.inner.visible = live
		portal_lights[id].visible = live

func raid(origin: Vector3) -> void:
	var at := crate.position + Vector3.UP*0.87
	var beam := box((origin+at)*0.5,Vector3(0.08,0.08,origin.distance_to(at)),RED,active,2.0)
	beam.look_at(at)
	var tween := beam.create_tween()
	tween.tween_property(beam,"scale:x",0.002,0.28)
	tween.tween_callback(beam.queue_free)
