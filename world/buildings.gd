extends RefCounted

var k
var stone
var dark
var oak
var light
var slate
var cream
var bell := Node3D.new()
var market := StaticBody3D.new()
var bridge := StaticBody3D.new()

func build(kit):
	k = kit
	stone = k.mat("ac9983","stone")
	dark = k.mat("48302a","wood")
	oak = k.mat("935b34","wood")
	light = k.mat("ffb448","light")
	slate = k.mat("38445b","stone")
	cream = k.mat("efd7ab","soil")
	for p in [Vector3(-10,0,15),Vector3(11,0,23),Vector3(-11,0,31),Vector3(13,0,13),Vector3(-19,0,19),Vector3(-21,0,0),Vector3(9,0,-12),Vector3(27,0,-7),Vector3(-34,0,17),Vector3(-52,0,22),Vector3(32,0,34)]:
		house(p,k.mat(["964733","78382a","6e4640","a54e2a"][k.random.randi()%4],"stone"))
	church(Vector3(-3,0,-21))
	monastery(Vector3(94,0,-60))
	for x in [14,19,23]:
		for z in [-17,-21,-25]:
			cross_at(Vector3(x,0,z),stone,1.35)
			k.box(Vector3(x,.13,z+.9),Vector3(1,.26,2),stone)
	for i in 12:
		for j in 17:
			k.piece("taper",Vector3(-60+i*.66,.5,13+j*.59),Vector3(.51,1.25,.48),k.mat("d6a53f"))
	for row in [[-24,12,6],[-59,11,7],[9,17,4],[12,-28,6]]:
		for i in row[2]:
			var p := Vector3(row[0]+i*2,0,row[1])
			k.box(p+Vector3.UP*.55,Vector3(.15,1.1,.15),oak)
			for y in [.31,.76]:
				k.box(p+Vector3(1,y,0),Vector3(2,.14,.12),dark)
			k.solid(p+Vector3(1,.42,0),Vector3(2,.84,.16))
	for p in [Vector3(-3,0,24),Vector3(4,0,12),Vector3(-5,0,1),Vector3(6,0,-7),Vector3(-47,0,7),Vector3(36,0,4),Vector3(58,0,8),Vector3(90,0,-32)]:
		lantern(p)
	k.parent.add_child(market)
	k.parent.add_child(bridge)
	stall(Vector3(-7,0,6),"9e3529",null)
	stall(Vector3(7,0,3),"32686b",market)
	stall(Vector3(-4,0,-5),"c68233",market)
	for x in range(38,56):
		var body = bridge if x>41 and x<53 else null
		k.box(Vector3(x,.07,7),Vector3(.97,.14,4),oak,true,Vector3.ZERO,body)
		for s in [-1,1]:
			k.box(Vector3(x,.88,7+s*1.95),Vector3(1,.14,.16),dark,false,Vector3.ZERO,body)
			if x%2==0:
				k.box(Vector3(x,.02,7+s*1.95),Vector3(.22,2.4,.22),dark,false,Vector3.ZERO,body)
	k.box(Vector3(47,.09,65),Vector3(15,.18,1.15),dark,true)
	platform(Vector3(-95,0,65),7,oak)
	for p in [Vector3(-69,0,-58),Vector3(-80,0,-62),Vector3(-74,0,-67)]:
		k.piece("tube",p+Vector3.UP*1.9,Vector3(1.3,3.8,1.3),stone)
		k.solid(p+Vector3.UP*1.9,Vector3(1,3.8,1))
		cross_at(p+Vector3.UP*3.8,stone,1.6)

func cross_at(p,m,h,node=null):
	k.box(p+Vector3.UP*h*.5,Vector3(.115,1,.10)*h,m,false,Vector3.ZERO,node)
	k.box(p+Vector3.UP*h*.67,Vector3(.62,.115,.10)*h,m,false,Vector3.ZERO,node)

func lantern(p):
	k.box(p+Vector3.UP*1.41,Vector3(.17,2.82,.17),dark)
	k.box(p+Vector3(0,2.85,0),Vector3(1.16,.14,.14),dark)
	k.box(p+Vector3(.47,2.47,0),Vector3(.29,.55,.29),light)
	k.piece("spire",p+Vector3(.47,2.85,0),Vector3(.65,.39,.65),slate)
	k.lamp(p+Vector3(.47,2.42,0),"ffac4a",3.1,5)

func gable(p,w,depth,h,m):
	var slope := atan2(h,w/2)
	for side in [-1,1]:
		k.box(p+Vector3(side*w*.25,h*.5,0),Vector3(sqrt(w*w*.25+h*h)+1,.29,depth+1),m,false,Vector3(0,0,-side*slope))
	for i in 12:
		k.box(p+Vector3(0,h*(i+.48)/12,0),Vector3(w*(1-i/12.0),h/12,depth),cream)

func window(p,w,h,church_window=false):
	k.box(p,Vector3(w+.24,h+.24,.14),dark)
	k.box(p+Vector3(0,0,.08),Vector3(w,h,.09),light)
	k.box(p+Vector3(0,0,.15),Vector3(.095,h,.08),dark)
	k.box(p+Vector3(0,.1,.15),Vector3(w,.11,.08),dark)
	if church_window:
		k.piece("tube",p+Vector3.UP*h*.5,Vector3(w,.17,w),light,Vector3(PI/2,0,0))
		cross_at(p+Vector3(0,-.32,.19),dark,w)
	else:
		for side in [-1,1]:
			k.box(p+Vector3(side*(w*.5+.32),0,.05),Vector3(.4,h,.12),oak)

func house(p,roof):
	k.box(p+Vector3.UP*1.14,Vector3(7,2.28,7),stone,true)
	k.box(p+Vector3.UP*3.45,Vector3(7.5,2.4,7.5),cream,true)
	gable(p+Vector3.UP*4.65,7.55,7.55,3.2,roof)
	for y in [2.28,4.59]:
		k.box(p+Vector3.UP*y,Vector3(7.8,.24,7.8),dark)
	for s in [-1,1]:
		for j in [-3.6,-1.24,1.24,3.6]:
			k.box(p+Vector3(j,3.5,s*3.78),Vector3(.19,2.4,.15),dark)
			k.box(p+Vector3(s*3.78,3.5,j),Vector3(.15,2.4,.19),dark)
		for x in [-2.4,2.4]:
			k.box(p+Vector3(x,3.49,s*3.78),Vector3(.17,3.18,.18),dark,false,Vector3(0,0,.78*sign(x)))
			k.box(p+Vector3(s*3.78,3.49,x),Vector3(.17,3.18,.18),dark,false,Vector3(.78*sign(x),0,0))
		k.box(p+Vector3(s*3.55,1.14,3.55),Vector3(.23,2.28,.23),dark)
		window(p+Vector3(2.28*s,1.37,3.54),1,1)
		window(p+Vector3(0,3.48,3.76*s),1.1,1.39)
		k.box(p+Vector3(s*3.57,1.32,0),Vector3(.09,1.1,.95),light)
		k.box(p+Vector3(s*3.63,1.32,0),Vector3(.10,1.2,.1),dark)
	k.box(p+Vector3(0,1,3.54),Vector3(1.38,2,.17),oak)
	k.box(p+Vector3(0,5.99,3.8),Vector3(.23,2.85,.21),dark)
	k.box(p+Vector3(2,6.6,-1.4),Vector3(.98,3.25,.92),stone)
	k.box(p+Vector3(2,8.15,-1.4),Vector3(1.24,.32,1.22),dark)

func platform(p,h,m):
	for s in [-1,1]:
		for j in [-1,1]:
			k.box(p+Vector3(s*2,h*.5,j*2),Vector3(.36,h,.36),m,true)
	k.box(p+Vector3.UP*(h-.2),Vector3(5,.4,5),m,true)
	for x in [-.63,.63]:
		k.box(p+Vector3(x,h*.5,2.62),Vector3(.13,h,.15),oak)
	for i in int(h*3):
		k.box(p+Vector3(0,i/3.0,2.65),Vector3(1.4,.12,.16),oak)

func church(p):
	gable(p+Vector3.UP*8,11,16,5.5,slate)
	k.solid(p+Vector3.UP*8,Vector3(11,.34,16))
	k.box(p+Vector3(0,4,-8),Vector3(11,8,.6),stone,true)
	for s in [-1,1]:
		k.box(p+Vector3(s*5.36,4,0),Vector3(.5,8,16),stone,true)
		k.box(p+Vector3(s*3.5,4,8),Vector3(4,8,.64),stone,true)
		window(p+Vector3(3.47*s,4.8,8.34),1.21,3.2,true)
		for z in [-7,-2,3,8]:
			k.box(p+Vector3(s*5.62,3.6,z),Vector3(1.36,7.2,1.08),stone,true)
			k.box(p+Vector3(s*4.98,4.5,z-1.6),Vector3(.31,3,1),light)
	k.box(p+Vector3(0,6,8),Vector3(3,4,.64),stone,true)
	for i in 12:
		var a := PI*i/11
		k.box(p+Vector3(cos(a)*1.62,2.72+sin(a)*1.62,8.36),Vector3(.46,.51,.51),cream,false,Vector3(0,0,a))
	k.piece("tube",p+Vector3(0,7,8.33),Vector3(3,.23,3),dark,Vector3(PI/2,0,0))
	k.piece("tube",p+Vector3(0,7,8.45),Vector3(2.68,.11,2.68),light,Vector3(PI/2,0,0))
	for i in 6:
		k.box(p+Vector3(0,7,8.54),Vector3(.11,2.8,.15),dark,false,Vector3(0,0,i*PI/6))
	cross_at(p+Vector3(0,13.3,8),oak,2.32)
	k.box(p+Vector3(0,.61,-5),Vector3(3.5,1.22,1.2),stone,true)
	cross_at(p+Vector3(0,1.2,-5),light,3)
	k.lamp(p+Vector3(0,3,-4),"ffae42",5,9)
	for i in 4:
		for side in [-1,1]:
			k.box(p+Vector3(3*side,.23,i*2-2),Vector3(3,.46,.54),dark,true)
	var tower := Vector3(-11,0,-13)
	k.box(tower+Vector3.UP*5.4,Vector3(4.96,10.8,4.96),stone,true)
	platform(tower,11,stone)
	for side in [-1,1]:
		for j in [-1,1]:
			k.box(tower+Vector3(2.24*side,13,2.24*j),Vector3(.67,4,.67),stone,true)
	for y in [5,10.7,15]:
		k.box(tower+Vector3.UP*y,Vector3(5.58,.44,5.58),cream)
	k.piece("roof",tower+Vector3.UP*19,Vector3(8.7,8,8.7),slate,Vector3(0,PI/4,0))
	cross_at(tower+Vector3.UP*22.65,oak,2.5)
	bell.position = tower+Vector3.UP*14.77
	k.parent.add_child(bell)
	var bronze = k.mat("eba846")
	bronze.metallic = .72
	bronze.roughness = .33
	k.piece("taper",Vector3.DOWN*1.39,Vector3(1.88,1.98,1.88),bronze,Vector3.ZERO,bell)
	k.piece("taper",Vector3.DOWN*2.35,Vector3(2.34,.45,2.34),bronze,Vector3.ZERO,bell)
	k.piece("rock",Vector3.DOWN*2.62,Vector3.ONE*.46,dark,Vector3.ZERO,bell)

func monastery(p):
	for side in [-1,1]:
		k.box(p+Vector3(side*13,5,0),Vector3(2,10,35),stone,true)
		for z in [-14,-9,-4,1,6,11,16]:
			var a = p+Vector3(side*9,0,z)
			k.piece("tube",a+Vector3.UP*4,Vector3(1.5,8,1.5),stone)
			k.solid(a+Vector3.UP*4,Vector3(1.42,8,1.42))
			k.box(a+Vector3.UP*8,Vector3(2,1,4.98),stone)
		var t = p+Vector3(side*7,0,16)
		k.box(t+Vector3.UP*7,Vector3(6,14,5),stone,true)
		window(t+Vector3(0,8,2.51),1.7,5,true)
		for i in 4:
			k.box(t+Vector3(-2+i*1.35,14,1.98),Vector3(.97,1.88,1),stone)
		k.box(p+Vector3(side*3,10,16),Vector3(1.4,7,2),stone,true,Vector3(0,0,-side*.82))
	k.box(p+Vector3(0,7,-16),Vector3(26,14,2),stone,true)
	cross_at(p+Vector3(0,5,-14.91),light,7)
	k.box(p+Vector3(0,.21,0),Vector3(4,.42,4),slate,true)
	# Underground gallery with columns, reached through the central hatch.
	k.box(p+Vector3(0,-15.5,0),Vector3(24,1,32),slate,true)
	k.box(p+Vector3(0,-8,0),Vector3(24,1,32),stone,true)
	# A fallen lintel leaves a 1.33 m gap above the floor.
	k.box(p+Vector3(0,-11,-6),Vector3(24,5.34,1),stone,true)
	k.box(p+Vector3(0,-13.36,-6),Vector3(24,.61,1.32),oak,true)
	for side in [-1,1]:
		k.box(p+Vector3(0,-13.23,-6+.68*side),Vector3(3.2,.054,.04),light)
		k.lamp(p+Vector3(0,-14,-6+side),"ffbc67",2.4,4)
	for side in [-1,1]:
		k.box(p+Vector3(12*side,-12,0),Vector3(1,8,32),stone,true)
		k.box(p+Vector3(0,-12,16*side),Vector3(24,8,1),stone,true)
		for z in range(-12,13,6):
			var a = p+Vector3(side*5,-12,z)
			k.piece("tube",a,Vector3(1.4,7,1.4),stone)
			k.solid(a,Vector3(1.36,7,1.36))
			k.box(a+Vector3(-side*.91,1.67,0),Vector3(4,.75,1.12),stone,false,Vector3(0,0,-side*.67))
			k.lamp(a+Vector3(-side,0,0),"5ea7e8",2.4,7)

func stall(p,color,node):
	for i in 9:
		k.box(p+Vector3((i-4)*.5,2.67,0),Vector3(.5,.13,3.2),k.mat(color if i%2 else "ecd5a4","cloth"),false,Vector3(.21,0,0),node)
	for x in [-2,2]:
		k.box(p+Vector3(x,1.3,0),Vector3(.13,2.6,.13),dark,false,Vector3.ZERO,node)
	k.box(p+Vector3(0,.52,.56),Vector3(4,1,1.22),oak,true,Vector3.ZERO,node)
	for i in 32:
		k.piece("rock",p+Vector3(k.random.randf_range(-1.83,1.83),1.15,k.random.randf_range(.15,.95)),Vector3.ONE*.31,k.mat("ba4221" if i%2 else "a4b83a"),Vector3.ZERO,node)
