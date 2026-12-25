extends RefCounted

var definitions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/gifts.json"))
var remaining := {}
var cooldown := {}
var spheres := {}
var lights := {}
var unlocked := []
var talents := []

func build(k, player):
	for id in definitions:
		remaining[id] = 0.0
		cooldown[id] = 0.0
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/aura.gdshader")
		m.set_shader_parameter("tint",Color(definitions[id].color))
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		ball.position.y = 1.03
		ball.material_override = m
		player.add_child(ball)
		spheres[id] = ball
		lights[id] = k.lamp(Vector3(.5,1.58,-.38), definitions[id].color, 6 if id=="Lumen" else 2, 13 if id=="Lumen" else 5,player)
	tick(0)

func cast(id):
	if not unlocked.has(id) or cooldown[id] > 0:
		return false
	var d = definitions[id]
	remaining[id] = d.duration * (1.3 if talents.has(d.paths[0]) else 1.0)
	cooldown[id] = maxf(remaining[id],d.cooldown * (0.8 if talents.has(d.paths[1]) else 1.0))
	tick(0)
	return true

func active(id):
	return remaining.get(id,0) > 0

func tick(dt,recovery=1.0):
	for id in definitions:
		remaining[id] = maxf(remaining[id]-dt,0)
		cooldown[id] = maxf(cooldown[id]-dt*recovery,remaining[id])
		spheres[id].visible = active(id)
		lights[id].visible = active(id)
		var size := 3.8 if id=="Aegis" else 2.45
		spheres[id].scale = Vector3.ONE * (size+.08*sin(remaining[id]*4))

func reset():
	for id in definitions:
		remaining[id] = 0
		cooldown[id] = 0
	tick(0)
