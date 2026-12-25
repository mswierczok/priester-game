extends SceneTree

func _initialize():
	var options = preload("res://scripts/settings.gd").new()
	options.path = "user://test-options.cfg"
	options.high = false
	options.look = 0.005
	options.master = 0.42
	options.bind("Vor", KEY_S)
	options.bind("Benutzen",KEY_ESCAPE)
	var replacement = preload("res://scripts/settings.gd").new()
	replacement.path = options.path
	replacement.load_config()
	assert(replacement.keys["Vor"] == KEY_S and replacement.keys["Zurück"] == KEY_W)
	assert(replacement.keys["Benutzen"] == KEY_E)
	assert(not replacement.high and is_equal_approx(replacement.master,.42))
	assert(is_equal_approx(replacement.look,.005))
	DirAccess.remove_absolute(options.path)
	print("PASS settings")
	quit()
