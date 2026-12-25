extends CanvasLayer

const GOLD := Color("edc789")
const IVORY := Color("fff3dc")
const INK := Color("101920ef")
const CONTROLS = preload("res://scripts/controls.gd")
var game
var screen := "main"
var root := Control.new()
var hud := Control.new()
var panel := Control.new()
var heading
var goal
var prompt
var slots := []
var meter
var bearing
var toast
var toast_time := 0.0
var waiting := ""
var serif := SystemFont.new()
var dialog := ""
var settings_parent := "main"
var previous := "pause"

func initialize(manager):
	game = manager
	process_mode = Node.PROCESS_MODE_ALWAYS
	serif.font_names = PackedStringArray(["Georgia","Liberation Serif","DejaVu Serif","Times New Roman"])
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c in [hud,panel]:
		root.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.resized.connect(layout)
	layout()
	open("main")

func label(parent,words,sz,color=IVORY,classic=false):
	var l := Label.new()
	l.text = words
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",color)
	l.add_theme_color_override("font_shadow_color",Color("000000cc"))
	l.add_theme_constant_override("shadow_offset_y",2)
	l.add_theme_constant_override("shadow_outline_size",4)
	if classic:
		l.add_theme_font_override("font",serif)
	parent.add_child(l)
	return l

func place(node,x,y,w,h,center=false):
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)
	if center:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node

func rect(parent,pos,extent,color):
	var block := ColorRect.new()
	block.position = pos
	block.size = extent
	block.color = color
	parent.add_child(block)
	return block

func clear(container):
	for c in container.get_children():
		container.remove_child(c)
		c.queue_free()

func layout():
	if game == null:
		return
	clear(hud)
	var w = root.size.x
	var h = root.size.y
	heading = place(label(hud,"",23,GOLD,true),32,24,454,33)
	goal = place(label(hud,"",16),33,60,388,68)
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bearing = place(label(hud,"",18,GOLD),w*.5-140,29,280,30,true)
	toast = place(label(hud,"",18),w*.5-440,h-185,880,32,true)
	prompt = place(label(hud,"",20,GOLD),w*.5-360,h-137,720,40,true)
	meter = preload("rope.gd").new()
	meter.bell = game.rope
	hud.add_child(meter)
	place(meter,w*.5-190,h-104,380,29)
	meter.visible = false
	slots.clear()
	for i in 3:
		slots.append(place(label(hud,"",18,IVORY),w*.5-300+200*i,h-68,200,40,true))
	place(label(hud,"M  Karte   ·   J  Journal   ·   P  Pause" if OS.has_feature("web") else "Karte   ·   Journal   ·   Esc",14),w-270,h-43,245,30,true)
	if screen!="":
		draw_screen()

func style(bg,border):
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.border_width_left = 2
	box.content_margin_left = 17
	box.content_margin_right = 15
	box.content_margin_top = 9
	box.content_margin_bottom = 9
	return box

func button(parent,text,callback,enabled=true):
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not enabled
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",IVORY)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_stylebox_override("normal",style(Color("dab68110"),Color("c7a6686a")))
	b.add_theme_stylebox_override("hover",style(Color("dab68126"),GOLD))
	b.add_theme_stylebox_override("focus",style(Color("dab68117"),GOLD))
	b.add_theme_stylebox_override("pressed",style(Color("dab68153"),IVORY))
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func open(id):
	screen = id
	waiting = ""
	hud.visible = id==""
	panel.visible = not hud.visible
	get_tree().paused = not hud.visible
	if DisplayServer.get_name()!="headless":
		# Browsers require a fresh click on the canvas for pointer lock.
		var capture = hud.visible and not OS.has_feature("web")
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capture else Input.MOUSE_MODE_VISIBLE
	draw_screen()

func page(id):
	previous = screen
	open(id)

func back():
	if screen=="main":
		return
	if screen=="settings":
		open(settings_parent)
	elif screen=="confirm":
		open("main")
	elif screen in ["pause","dialog"]:
		open("")
	elif screen=="":
		open("pause")
	else:
		open("pause" if previous=="pause" else "")

func draw_screen():
	clear(panel)
	if screen=="":
		return
	var w = root.size.x
	var h = root.size.y
	if screen=="dialog":
		var x = (w-866)*.5
		rect(panel,Vector2(x,h-284),Vector2(866,248),INK)
		rect(panel,Vector2(x,h-284),Vector2(866,2),GOLD)
		var message = place(label(panel,dialog,21,IVORY,true),x+34,h-259,798,161)
		message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		place(button(panel,"Weiter     ↵",back),x+653,h-95,176,44)
		return
	if screen in ["main","pause","confirm"]:
		var shade := TextureRect.new()
		var fade := GradientTexture2D.new()
		fade.gradient = Gradient.new()
		fade.gradient.colors = PackedColorArray([Color("08131bfc"),Color("0a141bee"),Color("0a151d00")])
		fade.gradient.offsets = PackedFloat32Array([0,.51,1])
		shade.texture = fade
		shade.size = Vector2(719,h)
		panel.add_child(shade)
		var y = h*.5-277
		place(label(panel,"✦     W E I D E N A U     /     I",15,GOLD),72,y,435,35)
		place(label(panel,"PRIESTER" if screen!="pause" else "Rast",68,IVORY,true),68,y+36,485,85)
		place(label(panel,"D I E   L E T Z T E   F L A M M E",17,GOLD),74,y+124,480,38)
		rect(panel,Vector2(74,y+175),Vector2(306,1),Color("d4b37799"))
		var list := VBoxContainer.new()
		panel.add_child(list)
		list.position = Vector2(74,y+206)
		list.size.x = 309
		list.add_theme_constant_override("separation",7)
		if screen=="main":
			if FileAccess.file_exists(game.save.path):
				button(list,"Fortsetzen",game.resume_save)
			button(list,"Neues Spiel",new_game)
		elif screen=="confirm":
			label(list,"Spielstand überschreiben?",19)
			button(list,"Neu beginnen",game.begin)
			button(list,"Zurück",back)
			return
		else:
			button(list,"Weiter",back)
			for id in ["Karte","Journal","Reise","Gaben"]:
				button(list,id,page.bind(id))
		button(list,"Einstellungen",settings)
		if screen=="pause":
			button(list,"Speichern und zum Titel",game.title)
		elif not OS.has_feature("web"):
			button(list,"Beenden",get_tree().quit)
		return
	rect(panel,Vector2.ZERO,root.size,Color("070e14b0"))
	var x = (w-842)*.5
	rect(panel,Vector2(x,40),Vector2(842,h-80),INK)
	rect(panel,Vector2(x,40),Vector2(842,2),GOLD)
	place(label(panel,"Einstellungen" if screen=="settings" else screen,37,GOLD,true),x+40,64,600,57)
	place(button(panel,"Zurück   Esc",back),x+634,70,164,45)
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	scroll.position = Vector2(x+42,143)
	scroll.size = Vector2(765,h-211)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	scroll.add_child(list)
	list.custom_minimum_size.x = 739
	list.add_theme_constant_override("separation",12)
	var s = game.story
	match screen:
		"Karte":
			var chart = preload("map.gd").new()
			chart.custom_minimum_size = Vector2(738,427)
			chart.game = game
			list.add_child(chart)
			paragraph(list,s.current().goal)
		"Journal":
			label(list,s.current().quest,25,GOLD,true)
			paragraph(list,s.current().goal)
			label(list,"Verborgene Orte   ·   %d / 3" % s.found(),24,GOLD,true)
			for clue in [["ruin","Im Nordwesten, jenseits des Steinkreises, steht ein Kreuz zwischen gebrochenen Säulen."],["oak","Westlich der Felder wächst ein hohler Baum nördlich des Ausgucks."],["reed","Wo der Balken am Westufer endet, verfängt sich Glas im Schilf."]]:
				var item = s.FINDS[clue[0]][0]
				paragraph(list,"✓   "+item if item in s.inventory else clue[1])
			label(list,"Reiseverlauf",24,GOLD,true)
			for i in range(s.index-1,-1,-1):
				paragraph(list,"✓   "+s.steps[i].goal)
		"Reise":
			label(list,"Silas    ·    Stufe %d    ·    %d EP" % [s.level(),s.xp],24,GOLD,true)
			paragraph(list,"Geweihter Priester aus dem Haus der Pilger.  ·  Weidenau")
			button(list,"Gewand wechseln   /   "+("Mantel der Küsterin" if s.cloak else "Reisegewand"),game.change_cloak,"Reisemantel der Küsterin" in s.inventory)
			paragraph(list,"Relikt   ·   "+(s.relic if s.relic else "keines"))
			for id in ["Pilgermedaille","Botenring","Bernsteinperle"]:
				if id in s.inventory:
					button(list,id+"   /   "+game.RELICS[id],game.equip.bind(id))
			label(list,"Inventar & Codex",25,GOLD,true)
			if not s.inventory:
				paragraph(list,"Noch keine Funde.")
			for id in s.inventory:
				label(list,id,19,GOLD)
				paragraph(list,s.notes[id])
		"Gaben":
			paragraph(list,"Freie Punkte   ·   %d     /     Jede Stufe gewährt einen Punkt." % (s.level()-1-s.talents.size()))
			for id in game.gifts.definitions:
				var d = game.gifts.definitions[id]
				var unlocked = id in game.gifts.unlocked
				label(list,id if unlocked else "Unbekannt",25,GOLD,true)
				if unlocked:
					paragraph(list,d.effect)
					for i in 2:
						var path = d.paths[i]
						var effect = "30 % längere Dauer" if i==0 else "20 % kürzere Abklingzeit"
						button(list,("✓   " if path in s.talents else "")+path+"   ·   "+effect,game.upgrade.bind(id,i),path not in s.talents and s.level()-1>s.talents.size())
		"settings":
			button(list,"Grafik   ·   "+("Hoch" if game.high else "Sparsam"),game.toggle_quality)
			slider(list,"Lautstärke",game.volume,0,1,game.set_volume)
			slider(list,"Mausempfindlichkeit",game.player.rig.sensitivity,.0005,.008,game.set_sensitivity)
			label(list,"Tastenbelegung",23,GOLD,true)
			for action in CONTROLS.DEFAULTS:
				button(list,action+"      /      "+("Taste drücken …" if waiting==action else game.key_name(action)),listen.bind(action))

func paragraph(list,copy):
	var l = label(list,copy,17)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 716

func slider(list,caption,value,minimum,maximum,callback):
	label(list,caption,18)
	var bar := HSlider.new()
	bar.min_value = minimum
	bar.max_value = maximum
	bar.step = (maximum-minimum)/100
	bar.value = value
	bar.value_changed.connect(callback)
	list.add_child(bar)

func listen(action):
	waiting = action
	var scroll = panel.get_child(-1)
	var old = scroll.scroll_vertical
	draw_screen()
	panel.get_child(-1).set_deferred("scroll_vertical",old)

func settings():
	settings_parent = screen
	open("settings")

func new_game():
	if FileAccess.file_exists(game.save.path):
		open("confirm")
	else:
		game.begin()

func say(words):
	dialog = words
	open("dialog")

func notify(words):
	toast.text = words
	toast_time = 4

func _input(event):
	if OS.has_feature("web") and screen=="" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if waiting:
		if event.keycode!=KEY_ESCAPE:
			game.remap(waiting,event.physical_keycode)
		listen("")
	elif event.keycode==KEY_ESCAPE or (OS.has_feature("web") and event.keycode==KEY_P):
		back()
	elif screen=="dialog" and (event.keycode in [KEY_ENTER,KEY_SPACE] or event.is_action_pressed("Benutzen")):
		back()
	elif screen in ["","Karte","Journal","Reise","Gaben"]:
		for action in ["Karte","Journal","Reise","Gaben"]:
			if event.is_action_pressed(action):
				if screen==action:
					back()
				else:
					page(action)
				get_viewport().set_input_as_handled()
				return
		return
	else:
		return
	get_viewport().set_input_as_handled()

func update_hud(dt,near):
	var s = game.story
	heading.text = s.current().quest
	goal.text = s.current().goal
	toast_time -= dt
	toast.visible = toast_time>0
	prompt.text = "[ %s ]    %s" % [game.key_name("Benutzen"),s.sites[near].title] if near else ""
	meter.visible = game.rope.active
	if meter.visible:
		meter.queue_redraw()
		prompt.text = "[ %s ]   Seil ziehen     %d / 3" % [game.key_name("Benutzen"),game.rope.pulls]
	elif absf(game.player.position.z+66.0)<3.0 and game.player.position.y < -8:
		prompt.text = "[ %s ]    Unter dem Balken ducken" % game.key_name("Ducken")
	elif OS.has_feature("web") and not near and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		prompt.text = "Zum Umsehen ins Spiel klicken"
	elif not near:
		for top in game.player.ladders:
			if game.player.position.y<top.y and Vector2(game.player.position.x-top.x,game.player.position.z-top.z).length()<3.2:
				prompt.text = "Zum Klettern auf die Leiter zulaufen"
	var target = game.target_point()
	bearing.text = ""
	if target!=null:
		var offset = target-game.player.position
		var local = game.player.rig.basis.inverse()*offset
		var dir = atan2(local.x,-local.z)
		var arrow = ["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(dir/(PI/4)),8)]
		bearing.text = "%s    %d m" % [arrow,roundi(offset.length())]
	for i in 3:
		var id = game.gifts.definitions.keys()[i]
		var l = slots[i]
		var active = game.gifts.active(id)
		var time = game.gifts.remaining[id] if active else game.gifts.cooldown[id]
		l.visible = id in game.gifts.unlocked
		l.modulate = Color(game.gifts.definitions[id].color) if active else (Color("c0c0c0") if time>0 else IVORY)
		l.text = "[%s]  %s  %s" % [game.key_name(id),id,("%ds" % ceili(time)) if time>0 else "✦"]
