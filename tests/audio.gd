extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var audio = preload("res://scripts/audio.gd").new()
	root.add_child(audio)
	for id in audio.sounds:
		var clip = audio.sounds[id]
		assert(clip.get_length() > .1)
		var pcm = clip.data
		var peak = 0
		for i in range(0,pcm.size(),32):
			peak = maxi(peak,absi(pcm.decode_s16(i)))
		assert(peak>50 and peak<32767)
	audio.tick(.1,Vector3(94,-15,-54),true,false)
	assert(audio.wet and audio.music.playing)
	audio.ring.play()
	assert(audio.ring.playing)
	audio.queue_free()
	await process_frame
	await create_timer(1.0).timeout
	print("PASS audio streams")
	quit()
