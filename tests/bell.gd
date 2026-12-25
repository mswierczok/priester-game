extends SceneTree

func _initialize():
	var b = preload("res://scripts/bell.gd").new()
	b.start()
	assert(b.pull()=="miss" and b.pulls==0)
	b.tick(1.4)
	assert(b.pull()=="hit" and b.pull()=="wait")
	b.tick(2.45)
	assert(b.pull()=="hit")
	b.tick(2.1)
	assert(b.pull()=="ring" and not b.active)
	print("PASS bell")
	quit()
