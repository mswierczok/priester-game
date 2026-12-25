extends Control

var bell
func _draw():
	if not bell.active:
		return
	var mid = size*.5
	var span = size.x-36
	var width = span*bell.window()
	draw_rect(Rect2(Vector2.ZERO,size),Color("0d1922de"))
	draw_line(Vector2(18,mid.y),Vector2(size.x-18,mid.y),Color("af9b77"),2)
	draw_rect(Rect2(mid.x-width,mid.y-7,width*2,14),Color("d9a353"))
	var pos = Vector2(18+bell.phase*span,mid.y)
	draw_circle(pos,9,Color("221a15"))
	draw_circle(pos,6,Color("ffefb5" if bell.ready() else "c3d1db"))
