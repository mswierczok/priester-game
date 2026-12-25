extends SceneTree

var game
func _initialize():
	run.call_deferred()

func key(code):
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.save.path="user://play-test.json"
	assert(paused and game.ui.screen=="main" and game.title_camera.current)
	game.begin()
	assert(game.player.rig.view.current)
	await physics_frame
	for i in [KEY_M,KEY_J,KEY_I,KEY_K,KEY_ESCAPE]:
		await key(i)
		assert(paused)
		await key(KEY_ESCAPE)
		assert(not paused)
	game.ui.settings()
	assert(paused)
	game.ui.back()
	for step in game.story.steps:
		assert(game.story.current().site==step.site)
		if step.site=="home":
			for i in 3:
				game.gifts.reset()
				await key(KEY_2)
				game.player.warp(game.hazards.zones[i]+Vector3.UP*.1)
				await physics_frame
				await physics_frame
				assert(game.hazards.in_shadow)
				game.player.warp(game.hazards.REFUGES[i+1]+Vector3.UP*.1)
				await physics_frame
				await physics_frame
		else:
			if step.site=="seal":
				for id in game.story.ORDER:
					await interact(id,["Lumen"])
					await key(KEY_ENTER)
			await interact(step.site,step.get("need",[]))
		assert(game.ui.screen=="dialog")
		await key(KEY_ENTER)
		assert(not paused)
	assert(game.story.index==game.story.steps.size())
	game.title()
	assert(not game.audio.wind.playing and game.title_camera.current)
	game.resume_save()
	await physics_frame
	assert(not paused and game.story.restored() and game.region.buildings.bridge.visible)
	assert(game.sites.objects.pilgrim.visible and not game.sites.opened.visible)
	game.begin()
	assert(game.story.index==0 and game.gifts.unlocked.size()==0 and not game.region.buildings.bridge.visible)
	DirAccess.remove_absolute(game.save.path)
	game.queue_free()
	await process_frame
	await process_frame
	# The dummy mixer uses real time even when physics runs at fixed FPS.
	OS.delay_msec(720)
	print("PASS main scene, input, menus, story and reload")
	quit()

func interact(id,needs):
	game.player.warp(game.story.sites[id].point+Vector3.UP*.12)
	game.gifts.reset()
	for ability in needs:
		await key(game.options.keys[ability])
		assert(game.gifts.active(ability))
	await physics_frame
	await key(KEY_E)
	if id=="bell":
		assert(game.rope.active)
		for i in 3:
			for frame in 220:
				if game.rope.ready():
					break
				await physics_frame
			await key(KEY_E)
		assert(game.story.restored())
	assert(game.ui.screen=="dialog")
