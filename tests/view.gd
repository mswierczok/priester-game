extends SceneTree

# Optional render smoke test. Pass an output directory after --.
func _initialize():
	capture.call_deferred()

func capture():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	var args = OS.get_cmdline_user_args()
	var dir = args[0] if args.size() else "user://"
	scene.save.path = "user://render-test.json"
	if args.has("low"):
		scene.high = false
		scene.quality()
	if not args.has("river"):
		await snapshot(dir,"title")
	scene.begin()
	scene.ui.toast_time = 0
	if not args.has("river"):
		await snapshot(dir,"village")
	scene.player.warp(Vector3(38,.1,7))
	scene.player.rig.rotation.y = -PI/2
	scene.player.rig.arm.rotation.x = -.35
	scene.gifts.unlocked.append("Aegis")
	scene.gifts.cast("Aegis")
	await snapshot(dir,"river")
	if scene.high:
		var mirror = scene.region.river.mirror
		assert(mirror.render_target_update_mode==SubViewport.UPDATE_ALWAYS)
		mirror.get_texture().get_image().save_png(dir.path_join("mirror.png"))
	DirAccess.remove_absolute(scene.save.path)
	scene.queue_free()
	await process_frame
	await create_timer(1.0).timeout
	quit()

func snapshot(dir,file):
	for i in 2:
		await RenderingServer.frame_post_draw
		await process_frame
	var result = root.get_texture().get_image().save_png(dir.path_join(file+".png"))
	print(file, " ",error_string(result))
