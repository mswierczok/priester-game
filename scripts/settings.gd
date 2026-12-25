extends RefCounted

const ACTIONS = preload("controls.gd")
var path := "user://options.cfg"
var keys := ACTIONS.DEFAULTS.duplicate()
var master := 0.64
var look := 0.003
var high := not OS.has_feature("web")

func load_config():
	var file := ConfigFile.new()
	if file.load(path)==OK:
		master = file.get_value("game","volume",master)
		look = file.get_value("game","mouse",look)
		high = file.get_value("game","quality",high)
		keys.merge(file.get_value("game","keys",{}),true)
	ACTIONS.configure(keys)

func persist():
	var file := ConfigFile.new()
	file.set_value("game","volume",master)
	file.set_value("game","mouse",look)
	file.set_value("game","quality",high)
	file.set_value("game","keys",keys)
	return file.save(path)==OK

func bind(action,key):
	if key in [0,KEY_ESCAPE] or (OS.has_feature("web") and key == KEY_P):
		return
	var conflict = keys.find_key(key)
	if conflict!=null:
		keys[conflict] = keys[action]
	keys[action] = key
	ACTIONS.configure(keys)
	persist()
