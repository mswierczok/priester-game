extends RefCounted

const REFUGES = [Vector3(-75,0,-61),Vector3(-68,0,-42),Vector3(-60,0,-22),Vector3(-51,0,2)]
var banks := []
var last_bank := Vector3(36,0,7)
var escort := false
var checkpoint := 0
var shade := Node3D.new()
var zones := []
var in_shadow := false

func build(k):
	k.parent.add_child(shade)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/shadow.gdshader")
	for i in 3:
		var center = REFUGES[i].lerp(REFUGES[i+1],.5)
		zones.append(center)
		for j in 3:
			k.piece("rock",center + Vector3(0,j*.36,0),Vector3(17-j,2.4-j*.4,17-j),m,Vector3.ZERO,shade)
	for point in REFUGES:
		k.piece("tube",point+Vector3.UP*.04,Vector3(4,.07,4),k.mat("dbb76b"))
		k.lamp(point+Vector3.UP*1.3,"ffca5e",3,6)

func check(player, gifts, cleared, child):
	var p = player.position
	player.balancing = absf(p.z-65)<.69 and p.x>40 and p.x<54 and p.y>=0
	if player.is_on_floor() and (p.x < 39 or p.x > 55) and p.y>=0 and p.y<.5:
		last_bank = p
	if p.y < -2.1 and absf(p.x-47)<8:
		player.warp(last_bank+Vector3.UP*.18)
		return "Der Fluss trägt dich ans Ufer."
	shade.visible = not cleared
	in_shadow = false
	if cleared:
		return ""
	for zone in zones:
		if p.distance_to(zone)<8.6:
			in_shadow = true
			if not gifts.active("Aegis"):
				player.warp(REFUGES[checkpoint]+Vector3.UP*.2 if escort else Vector3(-48,.2,6))
				if escort:
					child.position = player.position
				return "Der Schatten weicht nur vor Aegis. Warte im goldenen Kreis."
	if escort:
		if p.distance_to(REFUGES[checkpoint+1]) < 2.5:
			checkpoint += 1
			if checkpoint == 3:
				escort = false
				return "safe"
			return "Sicherer Kreis erreicht. Lass Aegis zurückkehren."
		var ab = REFUGES[checkpoint+1]-REFUGES[checkpoint]
		var along = clampf((p-REFUGES[checkpoint]).dot(ab)/ab.length_squared(),0,1)
		if p.distance_to(REFUGES[checkpoint]+along*ab)>6:
			player.warp(REFUGES[checkpoint]+Vector3.UP*.2)
			child.position = player.position
			return "Jona braucht dich auf dem Pfad zwischen den goldenen Kreisen."
	return ""
