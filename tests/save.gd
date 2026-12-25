extends SceneTree

func _initialize():
	preload("res://scripts/controls.gd").configure({})
	var p = preload("res://scripts/player.gd").new()
	root.add_child(p)
	var a = preload("res://scripts/gifts.gd").new()
	var h = preload("res://scripts/hazards.gd").new()
	var story = preload("res://scripts/story.gd").new(a,h)
	var save = preload("res://scripts/save.gd").new()
	save.path = "user://test.json"
	for i in 5:
		story.advance()
	h.checkpoint=1
	assert(save.store(story,p))
	story.index = 0
	h.escort = false
	assert(save.restore(story,p))
	assert(h.escort and h.checkpoint==1 and p.position.z==-42 and a.unlocked.size()==2)
	h.escort=false
	while not story.restored():
		story.advance()
	story.learn("Aegis",1)
	assert(save.store(story,p))
	story.index = 0
	assert(save.restore(story,p))
	assert(story.restored() and "Wacht" in a.talents and "Karte der sieben Klöster" in story.inventory)
	var f = FileAccess.open(save.path,FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	assert(not save.restore(story,p))
	DirAccess.remove_absolute(save.path)
	h.shade.free()
	print("PASS save")
	quit()
