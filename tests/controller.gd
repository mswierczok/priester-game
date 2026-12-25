extends SceneTree

func _initialize():
	run.call_deferred()

func box(at, size):
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = at
	root.add_child(body)

func run():
	preload("res://scripts/controls.gd").configure({})
	var p := preload("res://scripts/player.gd").new()
	box(Vector3.DOWN, Vector3(40,2,40))
	box(Vector3(0,2,2), Vector3(4,4,0.2))
	root.add_child(p)
	for i in 12:
		await physics_frame
	assert(p.is_on_floor())
	assert(p.rig.arm.get_hit_length() < 2.2)
	Input.action_press("Vor")
	for i in 35:
		await physics_frame
	assert(p.position.z < -2)
	Input.action_press("Springen")
	for i in 18:
		await physics_frame
	assert(p.position.y > 1)
	Input.action_release("Vor")
	Input.action_release("Springen")
	for i in 45:
		await physics_frame
	assert(p.is_on_floor())
	Input.action_press("Ducken")
	await physics_frame
	await physics_frame
	assert(p.shape.height < 1.2)
	var query := preload("res://scripts/interaction.gd").new()
	query.sites["test"] = p.position
	assert(query.nearest(p.position) == "test" and query.nearest(Vector3.ZERO) == "")
	print("PASS controller")
	quit()
