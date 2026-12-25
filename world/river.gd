extends Node3D

var mirror := SubViewport.new()
var reflected := Camera3D.new()
var water := ShaderMaterial.new()
var source: Camera3D
const LEVEL := -0.58
var high := true

func build(k, camera):
	source = camera
	var bed := ShaderMaterial.new()
	bed.shader = preload("res://shaders/bed.gdshader")
	# Exclude the riverbed and water surface from the reflected view.
	var bottom = k.piece("box",Vector3(47,-1.7,0),Vector3(14,.2,320),bed,Vector3.ZERO,self)
	bottom.layers = 2
	water.shader = preload("res://shaders/water.gdshader")
	var plane := MeshInstance3D.new()
	plane.mesh = PlaneMesh.new()
	plane.mesh.size = Vector2(14,320)
	plane.layers = 2
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.position = Vector3(47,LEVEL,0)
	plane.material_override = water
	add_child(plane)
	mirror.size = Vector2i(640,360)
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(mirror)
	mirror.add_child(reflected)
	reflected.cull_mask = 1
	reflected.current = true
	water.set_shader_parameter("reflection",mirror.get_texture())

func _process(_dt):
	var enabled := high and absf(source.global_position.x - 47) < 38
	water.set_shader_parameter("mirror",enabled)
	mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS if enabled else SubViewport.UPDATE_DISABLED
	if enabled:
		var t := source.global_transform
		t.origin.y = 2*LEVEL - t.origin.y
		var b := t.basis
		t.basis = Basis(b.x.bounce(Vector3.UP),-b.y.bounce(Vector3.UP),b.z.bounce(Vector3.UP))
		reflected.global_transform = t
		reflected.fov = source.fov
		var aspect := get_viewport().get_visible_rect().size.aspect()
		mirror.size = Vector2i(640,roundi(640/aspect))
