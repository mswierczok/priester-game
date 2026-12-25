extends Node

# Original, procedurally synthesised mono samples. No downloaded recordings.
const RATE := 16000
var sounds := {}
var wind := AudioStreamPlayer.new()
var water := AudioStreamPlayer.new()
var danger := AudioStreamPlayer.new()
var music := AudioStreamPlayer.new()
var ring := AudioStreamPlayer.new()
var note_time := 0.0
var beat := 0
var wet := false
var rng := RandomNumberGenerator.new()
var reverb_index := -1

func _ready():
	rng.seed = 1817
	for spec in [["earth",.16],["wood",.16],["stone",.17],["wind",3],["water",2],["danger",3],["bell",5],["note",3.3],["Lumen",1.3],["Echo",1.7],["Aegis",1.1]]:
		sounds[spec[0]] = synth(spec[0],spec[1])
	reverb_index = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(reverb_index,"Gewölbe")
	var hall := AudioEffectReverb.new()
	hall.room_size = .85
	hall.wet = .35
	AudioServer.add_bus_effect(reverb_index,hall)
	for p in [wind,water,danger,music,ring]:
		add_child(p)
	for pair in [[wind,"wind"],[water,"water"],[danger,"danger"]]:
		pair[0].stream = sounds[pair[1]]
		pair[0].volume_db = -60
	ring.stream = sounds.bell
	ring.bus = "Gewölbe"
	music.stream = sounds.note

func _exit_tree():
	if reverb_index>0 and AudioServer.get_bus_index("Gewölbe")==reverb_index:
		AudioServer.remove_bus(reverb_index)

func synth(id,seconds):
	var data := PackedByteArray()
	var n := int(RATE*seconds)
	data.resize(n*2)
	var filtered := 0.0
	for i in n:
		var t := float(i)/RATE
		var a := t*TAU
		var white := rng.randf_range(-1,1)
		filtered = lerpf(filtered,white,.038 if id=="wind" else .28)
		var sample := 0.0
		match id:
			"bell":
				sample = (.33*sin(a*196)+.21*sin(a*392.6)+.15*sin(a*470.9)+.09*sin(a*585))*exp(-t*.92)+.14*sin(a*798)*exp(-t*3)
			"note":
				sample = (.4*sin(a*220)+.16*sin(a*441)+.1*sin(a*658.5))*exp(-t*.85)*minf(t*6,1)
			"wind": sample = filtered*.56*(.72+.25*sin(a*.33))
			"water": sample = filtered*.46 + .036*sin(a*440+sin(a*14)*18)*pow(maxf(0,sin(a*3)),6)
			"danger": sample = .19*sin(a*55)+.16*sin(a*56)+.07*sin(a*82)+filtered*.16
			"wood": sample = (.39*sin(a*118)+filtered*.5)*exp(-t*27)
			"earth": sample = (.27*sin(a*78)+filtered*.73)*exp(-t*21)
			"stone": sample = (.22*sin(a*287)+.24*sin(a*120)+white*.24)*exp(-t*29)
			"Lumen": sample = (.33*sin(a*523)+.23*sin(a*785)+.11*sin(a*1046))*exp(-t*2.7)
			"Aegis": sample = (sin(a*(138+t*82))*.3+.21*sin(a*277))*exp(-t*2.3)
			"Echo":
				for delay in [0,.28,.56]:
					if t>=delay:
						sample += sin((t-delay)*TAU*659)*.28*exp(-3*t+delay)
		sample *= minf(1,minf(i*.008,(n-i)*.002))
		data.encode_s16(i*2,int(clampf(sample,-1,1)*32767))
	var stream := AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.data = data
	if id in ["wind","water","danger"]:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = n
	return stream

func effect(id,db=-11):
	var sound := AudioStreamPlayer.new()
	sound.stream = sounds[id]
	sound.volume_db = db
	if wet:
		sound.bus = "Gewölbe"
	sound.pitch_scale = rng.randf_range(.94,1.05)
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()

func foot(p):
	var wood = p.y>4 or (absf(p.x-47)<8 and p.y>=0)
	effect("wood" if wood else ("stone" if wet else "earth"),-15)

func stop_all():
	for player in get_children():
		player.stop()
		if player not in [wind,water,danger,music,ring]:
			player.queue_free()
	note_time = 0
	beat = 0

func tick(dt,p,shadow,done):
	if not wind.playing:
		for loop in [wind,water,danger]:
			loop.volume_db = -60
			loop.play()
	wet = p.y < -8 or (absf(p.x+3)<5 and absf(p.z+21)<8)
	var blend = minf(dt*3,1)
	wind.volume_db = lerpf(wind.volume_db,-42 if wet else -14,blend)
	water.volume_db = lerpf(water.volume_db,-12-clampf(absf(p.x-47)-7,0,24)*1.9,blend)
	danger.volume_db = lerpf(danger.volume_db,-8 if shadow else -65,blend)
	note_time -= dt
	if note_time<0:
		var motif = [0,7,10,3,2,7,0,-5]
		if done:
			motif = [0,4,7,11,12,7,9,4]
		elif p.x>54 or wet:
			motif = [-5,0,2,3,-2,-5,2,0]
		music.pitch_scale = pow(2,motif[beat]/12.0)
		music.volume_db = -28 if shadow else -18
		music.play()
		beat = (beat+1)%motif.size()
		note_time = 2.8 if beat else 6.4
