extends Node2D

const Simulation = preload("res://scripts/sim_core.gd")
var sim := Simulation.new()
var player := Vector2i(0,1)
var turret := MeshInstance3D.new()
var camera := Camera3D.new()
var aim := Vector2i.RIGHT
var status := "Move and aim. Implement projectile routing in sim_core.gd."

func xyz(c: Vector2i) -> Vector3:
	return Vector3(c.x-4.5,0,c.y-2.5)

func block(at: Vector3, size: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.scale = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	add_child(mesh)
	mesh.position = at

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.8
	camera.position = Vector3(1,12,7)
	camera.look_at(Vector3.ZERO)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-49,32,0)
	add_child(sun)
	for x in 10:
		for y in 6:
			block(xyz(Vector2i(x,y)),Vector3(0.97,0.10,0.97),Color("32536b"))
	for p in [Vector2i(2,1),Vector2i(5,0),Vector2i(3,4)]:
		block(xyz(p)+Vector3.UP*0.11,Vector3(0.82,0.12,0.82),Color("3ee1ff"))
	block(xyz(Vector2i(3,1))+Vector3.UP*0.34,Vector3(0.95,0.68,0.95),Color("667481"))
	turret.mesh = SphereMesh.new()
	turret.scale = Vector3.ONE*0.6
	add_child(turret)
	turret.position = xyz(player)+Vector3.UP*0.36

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_W: player.y = maxi(0,player.y-1)
			KEY_S: player.y = mini(5,player.y+1)
			KEY_A: player.x = 0
			KEY_D: player.x = 1
			KEY_R:
				sim = Simulation.new()
				player = Vector2i(0,1)
				aim = Vector2i.RIGHT
			KEY_SPACE: status = str(Simulation.shoot(-1,8,[Vector2i(3,1)],aim))
	if e is InputEventMouseMotion:
		var d: Vector2 = e.position-camera.unproject_position(turret.position)
		aim = Vector2i(signi(int(d.x)),0) if absf(d.x)>=absf(d.y) else Vector2i(0,signi(int(d.y)))
	turret.position = xyz(player)+Vector3.UP*0.36
	queue_redraw()

func _draw() -> void:
	draw_line(camera.unproject_position(turret.position),camera.unproject_position(turret.position+Vector3(aim.x,0,aim.y)*1.8),Color.CYAN,3.0,true)
	draw_string(ThemeDB.fallback_font,Vector2(50,60),"FOLDED DEPOT   /   STARTER      WASD • Aim • Space • R",HORIZONTAL_ALIGNMENT_LEFT,-1,22)
	draw_string(ThemeDB.fallback_font,Vector2(50,746),status,HORIZONTAL_ALIGNMENT_LEFT,-1,19)
