extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var player = preload("res://scripts/player.gd").new()
	var region = preload("res://world/region.gd").new()
	preload("res://scripts/controls.gd").configure({})
	root.add_child(player)
	root.add_child(region)
	region.build(player)
	player.warp(Vector3(-11,0,-9.6))
	Input.action_press("Vor")
	for i in 224:
		await physics_frame
	Input.action_release("Vor")
	assert(player.position.y > 10.9)
	player.warp(Vector3(47,.2,7))
	for i in 36:
		await physics_frame
	assert(player.position.y < -1)
	region.rebuild(true)
	player.warp(Vector3(47,.2,7))
	for i in 36:
		await physics_frame
	assert(player.is_on_floor() and player.position.y > 0)
	player.warp(Vector3(94,-14,-60))
	for i in 36:
		await physics_frame
	assert(player.is_on_floor() and abs(player.position.y+15)<0.1)
	Input.action_press("Vor")
	for i in 100:
		await physics_frame
	assert(player.position.z > -66)
	Input.action_press("Ducken")
	for i in 120:
		await physics_frame
	assert(player.position.z < -67)
	print("PASS region")
	quit()
