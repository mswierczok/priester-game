extends RefCounted

# Small destinations built around the interaction anchors in sites.json.
static func build(k,sites,gate):
	var stone = k.mat("908575","stone")
	var wood = k.mat("715139","wood")
	var gold = k.mat("e9ab58","light")
	var pass_point = sites.east.point
	# A walled pass opens on its north side when the bell rings.
	k.box(pass_point+Vector3(0,2,-5),Vector3(4,4,.65),wood,true,Vector3.ZERO,gate)
	for side in [-1,1]:
		k.box(pass_point+Vector3(5*side,2,-5),Vector3(6,5.6,1.4),stone,true)
		k.box(pass_point+Vector3(8*side,2,1),Vector3(1.4,5.6,13),stone,true)
		k.box(pass_point+Vector3(2.35*side,3,-5),Vector3(.94,6,1.8),stone,true)
		k.box(pass_point+Vector3(2.35*side,4,-5.95),Vector3(.44,1,.28),gold)
	k.box(pass_point+Vector3(0,2,7),Vector3(16,6,2),stone,true)
	k.box(pass_point+Vector3(0,5,-5),Vector3(5,2,1.4),stone,true)
	var ruin = sites.ruin.point
	for s in [-1,1]:
		for i in 4:
			var h = 2.2+sin(s+i)*1.25
			k.box(ruin+Vector3(3*s,h/2,i*2-3),Vector3(1,h,2),stone,true)
		k.piece("tube",ruin+Vector3(2*s,2.4,-3),Vector3(.86,4.8,.86),stone)
		k.box(ruin+Vector3(1.27*s,4.88,-3),Vector3(2.5,.55,1),stone,false,Vector3(0,0,-s*.55))
	k.box(ruin+Vector3(0,1.2,-3),Vector3(5,2.4,1),stone,true)
	k.box(ruin+Vector3(0,3,-3),Vector3(.17,1.4,.15),wood)
	k.box(ruin+Vector3(0,3.3,-3),Vector3(.9,.17,.15),wood)
	for i in 9:
		var a = PI*i/8
		var stump = sites.oak.point+Vector3(cos(a),0,-sin(a))
		var h = 1.65 + sin(a*5)*.51
		k.piece("taper",stump+Vector3.UP*h*.5,Vector3(.65,h,.65),wood)
	for i in 7:
		var p = sites.reed.point+Vector3(1.3,0,i*.34-1)
		k.piece("tube",p+Vector3.UP*.66,Vector3(.06,1.5,.06),k.mat("71813f"))
		k.piece("taper",p+Vector3.UP*1.41,Vector3(.108,.48,.108),wood)
