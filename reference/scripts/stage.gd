extends Node3D

var camera := Camera3D.new()
var library: Dictionary
var meshes := {}
var paints := {}
var clips := {}
var quiet := false
var sun := DirectionalLight3D.new()
var rng := RandomNumberGenerator.new()

func build(span: float, angle: float, ambient: Color, sunlight: Color, sky: Color) -> void:
	rng.seed = 412
	library = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models.json"))
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = span
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.position = Vector3(0, sin(deg_to_rad(angle)), cos(deg_to_rad(angle))) * 36
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.87
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun.rotation_degrees = Vector3(-47, -37, 0)
	sun.light_color = sunlight
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 62
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 0.7
	sun.shadow_blur = 1.6
	add_child(sun)

func group(at: Vector3, parent: Node = self) -> Node3D:
	var g := Node3D.new()
	parent.add_child(g)
	g.position = at
	return g

func paint(color: Color, glow := 0.0, metal := 0.0) -> StandardMaterial3D:
	var key := str([color,glow,metal])
	if paints.has(key):
		return paints[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.74 if metal == 0.0 else 0.38
	mat.metallic = metal
	if glow > 0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = glow
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paints[key] = mat
	return mat

func add_shape(geo: Mesh, at: Vector3, mat: Material, parent: Node = self) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	v.mesh = geo
	v.material_override = mat
	parent.add_child(v)
	v.position = at
	if mat is StandardMaterial3D and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return v

func box(at: Vector3, dims: Vector3, color: Color, parent: Node = self, glow := 0.0, metal := 0.0) -> MeshInstance3D:
	if not meshes.has("_cube"):
		meshes["_cube"] = BoxMesh.new()
	var obj := add_shape(meshes["_cube"], at, paint(color,glow,metal), parent)
	obj.scale = dims
	return obj

func drum(at: Vector3, bottom: float, top: float, height: float, color: Color, parent: Node = self, sides := 16, glow := 0.0) -> MeshInstance3D:
	var key := str([bottom,top,height,sides])
	if not meshes.has(key):
		var shape := CylinderMesh.new()
		shape.top_radius = top
		shape.bottom_radius = bottom
		shape.height = height
		shape.radial_segments = sides
		shape.rings = 0
		meshes[key] = shape
	return add_shape(meshes[key], at, paint(color,glow), parent)

func ring(at: Vector3, radius: float, thickness: float, color: Color, parent: Node = self, glow := 1.2) -> MeshInstance3D:
	var key := str([radius,thickness])
	if not meshes.has(key):
		var shape := TorusMesh.new()
		shape.inner_radius = radius - thickness
		shape.outer_radius = radius + thickness
		shape.rings = 48
		shape.ring_segments = 6
		meshes[key] = shape
	var v := add_shape(meshes[key],at,paint(color,glow),parent)
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return v

func orb(at: Vector3, size: Vector3, color: Color, parent: Node = self, glow := 0.0) -> MeshInstance3D:
	if not meshes.has("_orb"):
		var sphere := SphereMesh.new()
		sphere.radial_segments = 12
		sphere.rings = 6
		meshes["_orb"] = sphere
	var o := add_shape(meshes["_orb"],at,paint(color,glow),parent)
	o.scale = size
	return o

func lamp(at: Vector3, color: Color, power: float, reach: float, parent: Node = self) -> OmniLight3D:
	var light := OmniLight3D.new()
	parent.add_child(light)
	light.position = at
	light.light_color = color
	light.light_energy = power
	light.omni_range = reach
	light.omni_attenuation = 1.5
	return light

# Each asset is a compact indexed triangle list with a palette and a bottom-centre pivot.
func geometry(key: String) -> ArrayMesh:
	if meshes.has(key):
		return meshes[key]
	var data: Dictionary = library[key]
	var coords: Array = data.p
	var faces: Array = data.f
	var points := PackedVector3Array()
	var palette := PackedColorArray()
	for i in range(0,coords.size(),3):
		points.append(Vector3(coords[i],coords[i+1],coords[i+2]))
	for color in data.c:
		palette.append(Color(color))
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for i in range(0,faces.size(),4):
		var a := points[int(faces[i])]
		var b := points[int(faces[i+1])]
		var c := points[int(faces[i+2])]
		var n := (b-a).cross(c-a).normalized()
		for p in [a,c,b]:
			positions.append(p)
			normals.append(n)
			colors.append(palette[int(faces[i+3])])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = positions
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	meshes[key] = mesh
	return mesh

func model(key: String, at: Vector3, width: float, yaw := 0.0, parent: Node = self, tint := Color.WHITE) -> MeshInstance3D:
	var k := "model" + str(tint)
	if not paints.has(k):
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.albedo_color = tint
		mat.roughness = 0.72
		paints[k] = mat
	var m := add_shape(geometry(key),at,paints[k],parent)
	m.scale = Vector3.ONE * width
	m.rotation.y = yaw
	return m

func sound(key: String, pitch := 1.0, volume := -10.0) -> void:
	if quiet or DisplayServer.get_name() == "headless":
		return
	if not clips.has(key):
		clips[key] = AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://assets/" + key + ".ogg"))
	# Buttons can repeat faster than their clips. Bound the number of active voices.
	var voices := 0
	for child in get_children():
		if child is AudioStreamPlayer:
			voices += 1
			if child.stream == clips[key] or voices >= 8:
				child.stop()
				child.queue_free()
	var a := AudioStreamPlayer.new()
	add_child(a)
	a.stream = clips[key]
	a.volume_db = volume
	a.pitch_scale = pitch
	a.finished.connect(a.queue_free)
	a.play()

func burst(at: Vector3, color: Color, count := 10) -> void:
	for i in count:
		var d := Vector3(rng.randf_range(-1,1),rng.randf_range(0.1,1.5),rng.randf_range(-1,1))
		var bit := box(at, Vector3(0.065,0.13,0.065),color,self,2.0)
		bit.rotation = d
		var t := bit.create_tween().set_parallel()
		t.tween_property(bit,"position",at+d,0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(bit,"scale",Vector3.ZERO,0.4)
		t.chain().tween_callback(bit.queue_free)
