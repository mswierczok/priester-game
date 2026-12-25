extends Control

var game
const NAMES = {
	"Markt":Vector2(0,7),"Hof":Vector2(-47,14),"Wald":Vector2(-75,-61),
	"Kirche":Vector2(-4,-21),"St. Iven":Vector2(94,-60),"Ausguck":Vector2(-95,65),
	"Balken":Vector2(47,65),"Pass":Vector2(124,68),"Friedhof":Vector2(21,-26)
}

func chart(p):
	return Vector2(size.x*.5, size.y*.55)+p*1.93

func _draw():
	var gold := Color("f6ce86")
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO,size),Color("142831"))
	for i in range(-120,121,20):
		draw_line(chart(Vector2(i,-109)),chart(Vector2(i,92)),Color("203741"))
		draw_line(chart(Vector2(-145,i)),chart(Vector2(145,i)),Color("203741"))
	draw_line(chart(Vector2(47,-109)),chart(Vector2(47,92)),Color("366880"),24)
	for track in preload("res://world/land.gd").TRACKS:
		draw_line(chart(track[0]),chart(track[1]),Color("907f60"),3,true)
	if game.story.restored():
		draw_line(chart(Vector2(40,7)),chart(Vector2(54,7)),gold,5)
	for key in NAMES:
		var at = chart(NAMES[key])
		draw_circle(at,4,gold)
		draw_string(font,at+Vector2(-60,-11),key,HORIZONTAL_ALIGNMENT_CENTER,120,15,Color("f7efdb"))
	var pos = game.player.position
	var player = chart(Vector2(pos.x,pos.z))
	var dir = Vector2.UP.rotated(-game.player.rig.rotation.y)
	draw_circle(player,7,Color("77def0"))
	draw_line(player,player+dir*16,Color("77def0"),3)
	var target = game.target_point()
	if target != null:
		draw_arc(chart(Vector2(target.x,target.z)),12,0,TAU,32,gold,3,true)
	draw_string(font,Vector2(22,29),"N  ↑       ●  Silas       ◯  Ziel",HORIZONTAL_ALIGNMENT_LEFT,-1,16,gold)
