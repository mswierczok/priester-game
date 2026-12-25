extends Node3D

const RELICS = {"Botenring":"Schnellere Schritte","Pilgermedaille":"Kürzere Erholung","Bernsteinperle":"Größerer Lichtkreis"}
const STORY = preload("story.gd")
var player := preload("player.gd").new()
var interaction := preload("interaction.gd").new()
var region := preload("res://world/region.gd").new()
var sites := preload("res://world/sites.gd").new()
var gifts := preload("gifts.gd").new()
var hazards := preload("hazards.gd").new()
var story := STORY.new(gifts,hazards)
var save := preload("save.gd").new()
var options := preload("settings.gd").new()
var ui := preload("res://ui/interface.gd").new()
var high := true
var volume := .64
var rope := preload("bell.gd").new()
var toll := 0.0
var autosave := 0.0
var near := ""
var boot := true
var title_camera := Camera3D.new()
var audio := preload("audio.gd").new()

func _ready():
	options.load_config()
	player.rig.sensitivity = options.look
	volume = options.master
	AudioServer.set_bus_volume_db(0,linear_to_db(volume))
	add_child(player)
	add_child(region)
	region.build(player)
	gifts.build(region.kit,player)
	hazards.build(region.kit)
	sites.build(region.kit,story,interaction)
	region.kit.flush()
	high = options.high
	quality()
	player.warp(Vector3(0,.1,27))
	add_child(audio)
	player.stepped.connect(func(): audio.foot(player.position))
	add_child(title_camera)
	title_camera.position = Vector3(1.7,3.3,15)
	title_camera.look_at(Vector3(-16,6.1,-13))
	title_camera.fov = 57
	title_camera.current = true
	add_child(ui)
	ui.initialize(self)
	sync_world()
	boot = false

func reset():
	story = STORY.new(gifts,hazards)
	sites.story = story
	sites.child.position = story.sites.jona.point
	hazards.checkpoint = 0
	hazards.escort = false
	hazards.in_shadow = false
	hazards.last_bank = Vector3(0,0,27)
	rope.active = false
	toll = 0
	audio.stop_all()
	region.buildings.bell.rotation.z = 0
	gifts.unlocked.clear()
	gifts.talents = []
	gifts.reset()
	player.warp(Vector3(0,.1,27))
	player.rig.rotation.y = 0
	player.rig.arm.rotation.x = -.104
	player.rig.distance = 4.6
	ui.toast_time = 0

func begin():
	reset()
	player.rig.view.current = true
	sync_world()
	ui.open("")
	persist()
	ui.notify("W A S D   ·   E zum Sprechen   ·   P für Pause   ·   Klick zum Umsehen" if OS.has_feature("web") else "W A S D   ·   Maus zum Umsehen   ·   Esc für die Steuerung")

func resume_save():
	reset()
	if not save.restore(story,player):
		ui.dialog = "Der Spielstand ist beschädigt."
		var warning = ui.label(ui.panel,ui.dialog,17)
		warning.position = Vector2(74,ui.root.size.y-74)
		return
	player.rig.view.current = true
	if hazards.escort:
		sites.child.position = player.position
	sync_world()
	ui.open("")

func title():
	if persist():
		audio.stop_all()
		title_camera.current = true
		ui.open("main")
	else:
		ui.say("Speichern fehlgeschlagen. Prüfe den freien Speicherplatz.")

func persist():
	autosave = 20
	var ok = save.store(story,player)
	if not ok:
		ui.notify("Speichern fehlgeschlagen.")
	return ok

func sync_world():
	var done = story.restored()
	region.rebuild(done)
	region.lighting.sun.light_energy = 2.12 if done else 1.65
	region.lighting.environment.fog_density = .002 if done else .004
	hazards.shade.visible = not story.completed("home")
	sites.refresh(interaction)
	player.speed_bonus = .7 if story.relic=="Botenring" else 0
	gifts.lights.Lumen.omni_range = 19 if story.relic=="Bernsteinperle" else 13
	region.kit.mat("26314a","cloth").albedo_color = Color("45614b" if story.cloak else "26314a")

func target_point():
	var id = story.current().site
	if hazards.escort:
		return hazards.REFUGES[hazards.checkpoint+1]
	if id=="smith" and player.position.y < -8:
		id = "exit"
	if id in ["map","folio","wall"] and player.position.y > -8:
		id = "seal"
	if id:
		return story.sites[id].point
	return null

func _unhandled_input(event):
	if not event is InputEventKey or not event.pressed or event.echo or ui.screen!="":
		return
	for id in gifts.definitions:
		if event.is_action_pressed(id):
			if gifts.cast(id):
				audio.effect(id)
				ui.notify(id+"   ·   "+gifts.definitions[id].effect)
			return
	if event.is_action_pressed("Benutzen"):
		near = interaction.nearest(player.position)
		if near:
			use(near)

func use(id):
	var old = story.index
	var words
	if id=="bell" and story.current().site=="bell" and (rope.active or gifts.active("Lumen")):
		if not rope.active:
			rope.start()
			ui.notify("Ziehe dreimal, wenn der Punkt im goldenen Bereich liegt.")
			return
		match rope.pull():
			"miss":
				ui.notify("Warte, bis der Punkt im goldenen Bereich liegt.")
				return
			"wait":
				return
			"hit":
				audio.effect("wood",-4)
				ui.notify("Der Schwung nimmt zu.")
				return
			"ring":
				words = story.advance()
				ui.toast_time = 0
	else:
		words = story.act(id)
	if words=="up":
		player.warp(Vector3(94,.15,-56))
		player.rig.rotation.y = PI
	elif words=="down" or (id=="seal" and old!=story.index):
		player.warp(Vector3(94,-14.9,-48))
		player.rig.rotation.y = 0
	if old!=story.index and id=="bell":
		toll = 12
	sync_world()
	persist()
	if words not in ["up","down",""]:
		ui.say(words)

func _physics_process(dt):
	if boot:
		return
	gifts.tick(dt,1.12 if story.relic=="Pilgermedaille" else 1.0)
	sites.tick(dt,player)
	var result = hazards.check(player,gifts,story.completed("home"),sites.child)
	if result=="safe":
		ui.say(story.advance())
		sync_world()
		persist()
	elif result:
		ui.notify(result)
		if hazards.escort:
			persist()
	audio.tick(dt,player.position,hazards.in_shadow,story.restored())
	if rope.active:
		if player.position.distance_to(story.sites.bell.point)>2.5:
			rope.active = false
			region.buildings.bell.rotation.z = 0
		else:
			rope.tick(dt)
			region.buildings.bell.rotation.z = sin(rope.phase*TAU) * (.17+.17*rope.pulls)
	if toll>0:
		if toll==12 or (toll>8 and toll-dt<=8) or (toll>4 and toll-dt<=4):
			audio.ring.play()
		toll = maxf(0,toll-dt)
		region.buildings.bell.rotation.z = sin(toll*3.1)*minf(.86,toll*.38)
	near = interaction.nearest(player.position)
	ui.update_hud(dt,near)
	autosave -= dt
	if autosave<=0 and player.is_on_floor():
		persist()

func key_name(action):
	if OS.has_feature("web") or DisplayServer.get_name()=="headless":
		return OS.get_keycode_string(options.keys[action])
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(options.keys[action]))

func remap(action,key):
	options.bind(action,key)

func quality():
	region.river.high = high
	region.lighting.quality(high)
	get_viewport().msaa_3d = Viewport.MSAA_2X if high else Viewport.MSAA_DISABLED

func toggle_quality():
	high = not high
	options.high = high
	options.persist()
	quality()
	ui.draw_screen()

func set_volume(v):
	volume = v
	options.master = v
	AudioServer.set_bus_volume_db(0,linear_to_db(v))
	options.persist()

func set_sensitivity(v):
	player.rig.sensitivity = v
	options.look = v
	options.persist()

func change_cloak():
	story.cloak = not story.cloak
	refresh_inventory()

func equip(id):
	story.relic = id if story.relic!=id else ""
	refresh_inventory()

func upgrade(id,branch):
	story.learn(id,branch)
	refresh_inventory()

func refresh_inventory():
	sync_world()
	persist()
	ui.draw_screen()
