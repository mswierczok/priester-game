extends SceneTree

func _initialize():
	preload("res://scripts/controls.gd").configure({})
	var scene = Node3D.new()
	root.add_child(scene)
	var kit = preload("res://world/kit.gd").new(scene)
	var p = preload("res://scripts/player.gd").new()
	scene.add_child(p)
	var a = preload("res://scripts/gifts.gd").new()
	a.build(kit,p)
	assert(not a.cast("Lumen"))
	a.unlocked = a.definitions.keys()
	a.talents = ["Langer Schein","Wacht"]
	assert(a.cast("Lumen") and not a.cast("Lumen"))
	assert(a.cast("Echo") and a.lights.Echo.visible)
	a.tick(14.1)
	assert(a.active("Lumen") and not a.active("Echo"))
	var h = preload("res://scripts/hazards.gd").new()
	h.build(kit)
	h.escort = true
	var npc = Node3D.new()
	scene.add_child(npc)
	p.position = h.zones[0]
	assert(h.check(p,a,false,npc)!="" and p.position.z==-61)
	assert(a.cast("Aegis") and a.cooldown.Aegis < 9)
	for i in 3:
		p.position = h.zones[i]
		assert(h.check(p,a,false,npc)=="")
		p.position = h.REFUGES[i+1]
		h.check(p,a,false,npc)
	assert(h.checkpoint==3 and not h.escort)
	print("PASS gifts and escort")
	quit()
