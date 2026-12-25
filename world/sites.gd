extends RefCounted

var objects := {}
var marks := {}
var visions := {}
var opened := StaticBody3D.new()
var glow
var cast = preload("people.gd")
var story
var kit
var child
var flowers := Node3D.new()

func build(k,s,query):
	story = s
	kit = k
	glow = k.mat("ffc25a","light")
	k.parent.add_child(opened)
	k.parent.add_child(flowers)
	preload("landmarks.gd").build(k,s.sites,opened)
	for i in 190:
		var p = Vector3(k.random.randf_range(-18,18),.2,k.random.randf_range(-13,26))
		if absf(p.x)>3 and absf(p.z-7)>3:
			k.piece("rock",p,Vector3(.34,.32,.34),k.mat("fff1bd" if i%2 else "c466a2"),Vector3.ZERO,flowers)
	for id in s.sites:
		var site = s.sites[id]
		var obj := Node3D.new()
		obj.position = site.point
		k.parent.add_child(obj)
		objects[id] = obj
		if site.npc:
			cast.dress(k,obj,site.npc)
			if id in ["jona","home"]:
				obj.scale = Vector3.ONE*.69
		elif id=="reed":
			k.piece("tube",Vector3.UP*.2,Vector3(.2,.4,.2),k.mat("389c8a"),Vector3.ZERO,obj)
			k.piece("tube",Vector3.UP*.44,Vector3(.1,.18,.1),k.mat("4f775f"),Vector3.ZERO,obj)
		elif id=="oak":
			k.piece("rock",Vector3.UP*.29,Vector3.ONE*.28,glow,Vector3.ZERO,obj)
		elif id=="cove":
			k.box(Vector3.UP*.36,Vector3(1.1,.72,.8),k.mat("73472a","wood"),false,Vector3.ZERO,obj)
			for side in [-1,1]:
				k.box(Vector3(side*.31,.37,0),Vector3(.09,.76,.82),k.mat("343438"),false,Vector3.ZERO,obj)
		elif id=="well":
			for i in 12:
				var a = TAU*i/12
				k.box(Vector3(sin(a),.52,cos(a)),Vector3(.52,1.04,.36),k.mat("8f8171","stone"),false,Vector3(0,a,0),obj)
		elif id not in ["bell","altar","grave","seal","exit"]:
			k.piece("taper",Vector3.UP*.43,Vector3(.85,.86,.85),k.mat("a89179","stone"),Vector3.ZERO,obj)
			k.box(Vector3.UP*.91,Vector3(.59,.12,.43),k.mat("903922","cloth"),false,Vector3.ZERO,obj)
		var marker := Node3D.new()
		obj.add_child(marker)
		marker.position.y = 2.56 if site.npc else 1.53
		marks[id] = marker
		for i in 2:
			k.piece("spire",Vector3.UP*(.108-i*.216),Vector3(.28,.22,.28),glow,Vector3(PI*i,0,0),marker)
		if id in ["well","grave","abbey","folio","wall"] or id in s.ORDER:
			var vision := Node3D.new()
			obj.add_child(vision)
			visions[id] = vision
			var label := Label3D.new()
			label.text = site.title if id in s.ORDER else "✧"
			label.position.y = 2.04
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.modulate = Color("ffe198") if id in s.ORDER else Color("daaeff")
			label.font_size = 82
			vision.add_child(label)
			if id not in s.ORDER:
				var memory = k.mat("b891ff","light")
				k.piece("taper",Vector3(.9,.71,0),Vector3(.58,1.42,.51),memory,Vector3.ZERO,vision)
				k.piece("rock",Vector3(.9,1.62,0),Vector3(.35,.39,.35),memory,Vector3.ZERO,vision)
	child = objects.jona
	refresh(query)

func refresh(query):
	var done = story.restored()
	opened.visible = not done
	opened.collision_layer = 0 if done else 1
	flowers.visible = done
	objects.pilgrim.visible = done
	objects.mara.visible = not story.completed("map")
	objects.smith.visible = story.completed("map")
	objects.home.visible = story.completed("home")
	child.visible = not objects.home.visible
	objects.east.visible = done
	query.sites.clear()
	for id in objects:
		if (objects[id].visible or id=="print") and not (id=="jona" and story.hazards.escort):
			query.sites[id] = story.sites[id].point

func tick(dt,player):
	var target = story.current().site
	var escort = story.hazards.escort
	if escort:
		var away = child.position-player.position
		child.position = player.position + away.limit_length(1.05)
	for id in objects:
		var o = objects[id]
		var delta = player.position-o.position
		if story.sites[id].npc and delta.length()<8:
			o.rotation.y = lerp_angle(o.rotation.y,atan2(delta.x,delta.z)+PI,minf(5*dt,1))
		marks[id].rotate_y(dt*1.8)
		marks[id].visible = (target==id and not escort) or (id in story.FINDS and not story.inventory.has(story.FINDS[id][0]))
		if id=="print":
			o.visible = story.gifts.active("Lumen")
		if id in visions:
			visions[id].position.y = sin(story.gifts.remaining.Echo*2.8)*.1
			visions[id].visible = story.gifts.active("Echo")
		if id in story.ORDER:
			var activated = story.ORDER.find(id)<story.seals
			visions[id].visible = activated or story.gifts.active("Lumen")
			marks[id].visible = activated
