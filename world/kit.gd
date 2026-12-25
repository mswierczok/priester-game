extends RefCounted

# Static pieces sharing geometry and surface become one MultiMesh per batch.
var parent: Node3D
var solids := StaticBody3D.new()
var materials := {}
var meshes := {}
var batches := {}
var textures := {}
var random := RandomNumberGenerator.new()

func _init(node: Node3D):
	parent = node
	node.add_child(solids)
	random.seed = 713
	for style in ["stone","wood","soil","cloth"]:
		textures[style] = surface(style)

func surface(style):
	var noise := FastNoiseLite.new()
	noise.frequency = 0.083
	noise.fractal_octaves = 4
	var color := Image.create_empty(256,256,false,Image.FORMAT_RGB8)
	var rough := Image.create_empty(256,256,false,Image.FORMAT_L8)
	for y in 256:
		for x in 256:
			var n := noise.get_noise_2d(x,y)
			var h := 0.8 + n * 0.23
			match style:
				"stone":
					var dx := (x + (y / 32 % 2) * 32) % 64
					var edge := mini(mini(dx,64-dx),mini(y%32,32-y%32))
					h += random_value(x/64,y/32) * 0.14 - 0.34 * (1.0 - smoothstep(0,3,edge+n))
				"wood": h += sin(x*1.6 + noise.get_noise_2d(x,y*0.12)*8)*0.084
				"cloth": h += (0.07 if (y+x)%2==0 else -0.07)
			color.set_pixel(x,y,Color(h,h,h))
			rough.set_pixel(x,y,Color(clampf(1.48 - h,0.35,1),0,0))
	var normal := color.duplicate()
	normal.bump_map_to_normal_map(1.7)
	for img in [color,rough,normal]:
		img.generate_mipmaps()
	return [ImageTexture.create_from_image(color),ImageTexture.create_from_image(normal),ImageTexture.create_from_image(rough)]

func random_value(x,y):
	return sin(x * 58.73 + y * 42.24)

func mat(tint: String, style := "") -> StandardMaterial3D:
	var key := tint + style
	if materials.has(key):
		return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.roughness = 0.94
	if textures.has(style):
		var maps = textures[style]
		m.albedo_texture = maps[0]
		m.normal_enabled = true
		m.normal_texture = maps[1]
		m.roughness_texture = maps[2]
		m.uv1_triplanar = true
		m.uv1_world_triplanar = style != "cloth"
		m.uv1_scale = Vector3.ONE * (0.36 if style=="stone" else 0.74)
	if style == "leaf" and RenderingServer.get_current_rendering_method() == "forward_plus":
		m.subsurf_scatter_enabled = true
		m.subsurf_scatter_strength = 0.29
	if style == "light":
		m.emission_enabled = true
		m.emission = Color(tint)
		m.emission_energy_multiplier = 2.15
	materials[key] = m
	return m

func geometry(kind: String) -> Mesh:
	if meshes.has(kind):
		return meshes[kind]
	var mesh: Mesh
	if kind == "blade":
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [Vector3(-.5,-.5,0),Vector3(.1,.5,0),Vector3(.5,-.5,0)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		mesh = st.commit()
	elif kind == "box":
		mesh = BoxMesh.new()
	elif kind == "rock":
		mesh = SphereMesh.new()
		mesh.radial_segments = 8
		mesh.rings = 4
	else:
		mesh = CylinderMesh.new()
		mesh.radial_segments = 8 if kind != "roof" else 4
		mesh.height = 1
		mesh.bottom_radius = 0.5
		mesh.top_radius = {"spire":0.0,"roof":0.0,"tube":0.5,"taper":0.34}.get(kind,0.15)
	meshes[kind] = mesh
	return mesh

func piece(kind, p, size, material, rot := Vector3.ZERO, node = null):
	var t := Transform3D(Basis.from_euler(rot).scaled_local(size),p)
	var mesh := geometry(kind)
	if node != null:
		var obj := MeshInstance3D.new()
		obj.mesh = mesh
		obj.material_override = material
		obj.transform = t
		node.add_child(obj)
		return obj
	if not batches.has(material):
		batches[material] = {}
	if not batches[material].has(mesh):
		batches[material][mesh] = []
	batches[material][mesh].append(t)

func flush():
	for material in batches:
		for mesh in batches[material]:
			var chunks := {}
			for t in batches[material][mesh]:
				var key = (t.origin / 48.0).floor() if batches[material][mesh].size() > 400 else Vector3.ZERO
				if not chunks.has(key):
					chunks[key] = []
				chunks[key].append(t)
			for transforms in chunks.values():
				submit(material,mesh,transforms)
	batches.clear()

func submit(material,mesh,transforms):
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in transforms.size():
		batch.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.material_override = material
	parent.add_child(instance)
	if mesh == meshes.get("blade"):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.visibility_range_end = 64


func solid(p, size, rot := Vector3.ZERO, body = null):
	var s := CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	s.shape.size = size
	s.position = p
	s.rotation = rot
	if body == null:
		body = solids
	body.add_child(s)

func box(p, size, material, collide := false, rot := Vector3.ZERO, node = null):
	piece("box",p,size,material,rot,node)
	if collide:
		solid(p,size,rot,node)

func lamp(p, tint, energy, radius, node = null):
	var light := OmniLight3D.new()
	light.light_color = Color(tint)
	light.position = p
	light.light_energy = energy
	light.omni_range = radius
	if node == null:
		node = parent
	node.add_child(light)
	return light
