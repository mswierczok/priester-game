extends RefCounted

static func dress(k,model,color,hero=false):
	var robe = k.mat(color,"cloth")
	var boots = k.mat("392422","wood")
	var skin = k.mat("d28a5c","leaf")
	var gold = k.mat("e9b955")
	var belt = k.mat("885735","cloth")
	var limbs: Array[Node3D] = []
	for i in 4:
		var pivot := Node3D.new()
		var s := 1 if i%2==0 else -1
		model.add_child(pivot)
		limbs.append(pivot)
		if i<2:
			pivot.position = Vector3(s*.129,.68,0)
			k.piece("tube",Vector3(0,-.315,0),Vector3(.171,.6,.18),boots,Vector3.ZERO,pivot)
			k.piece("rock",Vector3(0,-.58,-.06),Vector3(.19,.19,.32),boots,Vector3.ZERO,pivot)
		else:
			pivot.position = Vector3(s*.262,1.377,0)
			k.piece("taper",Vector3(0,-.28,0),Vector3(.209,.6,.207),robe,Vector3.ZERO,pivot)
			k.piece("tube",Vector3(0,-.522,0),Vector3(.216,.04,.217),gold,Vector3.ZERO,pivot)
			k.piece("rock",Vector3(0,-.643,0),Vector3(.145,.213,.16),skin,Vector3.ZERO,pivot)
	for part in [[.668,.89,.73,robe],[.267,.046,.73,gold],[1.22,.5,.534,robe],[1,.115,.569,boots],[1.41,.2,.77,robe],[1.498,.1,.326,k.mat("ffefcb")]]:
		k.piece("taper",Vector3.UP*part[0],Vector3(part[2],part[1],part[2]*.81),part[3],Vector3.ZERO,model)
	k.piece("rock",Vector3.UP*1.683,Vector3(.361,.428,.369),skin,Vector3.ZERO,model)
	k.piece("rock",Vector3(0,1.774,.026),Vector3(.388,.31,.397),boots,Vector3.ZERO,model)
	k.piece("rock",Vector3(0,1.676,.112),Vector3(.34,.32,.231),boots,Vector3.ZERO,model)
	for s in [-1,1]:
		k.piece("rock",Vector3(.074*s,1.702,-.163),Vector3(.028,.039,.033),boots,Vector3.ZERO,model)
	if hero:
		k.piece("taper",Vector3(0,1.25,.182),Vector3(.54,.56,.27),k.mat("7c2d26","cloth"),Vector3.ZERO,model)
		k.box(Vector3(.028,1.261,.318),Vector3(.03,.24,.028),gold,false,Vector3.ZERO,model)
		k.box(Vector3(.028,1.309,.318),Vector3(.15,.03,.03),gold,false,Vector3.ZERO,model)
		k.box(Vector3(-.263,.909,.153),Vector3(.216,.258,.14),belt,false,Vector3(0,-.46,0),model)
		k.box(Vector3(.269,.946,.13),Vector3(.146,.33,.198),boots,false,Vector3(.1,.45,.12),model)
		k.box(Vector3(.27,.96,.138),Vector3(.112,.308,.21),gold,false,Vector3(.1,.45,.12),model)
	return limbs
