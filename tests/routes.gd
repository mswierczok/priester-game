extends SceneTree

var game
var p
func _initialize():
	run.call_deferred()

func walk(target: Vector3, limit=400):
	Input.action_press("Vor")
	for i in limit:
		var offset = target-p.position
		if Vector2(offset.x,offset.z).length() < .28:
			break
		p.rig.rotation.y = atan2(-offset.x,-offset.z)
		await physics_frame
		if paused: game.ui.back()
	Input.action_release("Vor")
	for i in 12:
		await physics_frame
		if paused: game.ui.back()
	print(target," -> ",p.position)
	assert(p.position.distance_to(target)<.86)

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.save.path = "user://route-test.json"
	game.begin()
	p = game.player
	await walk(Vector3(0,0,6))
	await walk(Vector3(-3,0,-12))
	await walk(Vector3(-3,0,-24))
	p.warp(Vector3(39,.1,65))
	await walk(Vector3(55,0,65),700)
	p.warp(Vector3(-95,0,70))
	await walk(Vector3(-95,7,66.4))
	for i in 5:
		game.story.advance()
	game.sync_world()
	p.warp(game.hazards.REFUGES[0])
	for i in 3:
		game.gifts.reset()
		game.gifts.cast("Aegis")
		await walk(game.hazards.REFUGES[i+1])
		assert(game.hazards.checkpoint==i+1)
	assert(game.story.current().site=="mara")
	DirAccess.remove_absolute(game.save.path)
	game.queue_free()
	await process_frame
	await process_frame
	# The dummy mixer uses real time even when physics runs at fixed FPS.
	OS.delay_msec(720)
	print("PASS walking routes")
	quit()
