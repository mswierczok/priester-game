extends RefCounted

var k
var noise := FastNoiseLite.new()
const TRACKS = [
	[Vector2(0,125),Vector2(0,-16)], [Vector2(-58,7),Vector2(40,7)],
	[Vector2(-49,7),Vector2(-75,-61)], [Vector2(-75,-61),Vector2(-10,-29)],
	[Vector2(0,42),Vector2(-96,65)], [Vector2(54,7),Vector2(94,-18)],
	[Vector2(94,-18), Vector2(94,-62)], [Vector2(94,-18),Vector2(125,68)],
	[Vector2(18,7),Vector2(18,-30)], [Vector2(-10,-29),Vector2(18,-30)],
	[Vector2(25,7),Vector2(25,65)], [Vector2(25,65),Vector2(40,65)]]

func distance(p: Vector2):
	var d := 500.0
	for segment in TRACKS:
		d = minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,segment[0],segment[1])))
	return minf(d, p.distance_to(Vector2(0,6)) - 6)

func build(kit):
	k = kit
	noise.frequency = 0.145
	var earth = k.mat("ffffff","soil")
	earth.vertex_color_use_as_albedo = true
	for bounds in [[-150,40],[54,150]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(earth)
		var count := 0
		for x in range(bounds[0],bounds[1]+1):
			for z in range(-150,151):
				var n := noise.get_noise_2d(x,z)
				var d: float = distance(Vector2(x,z))
				var col := Color("63723d").lerp(Color("bec271"),0.47+n*0.9)
				col = col.lerp(Color("d3b48a"),1-smoothstep(1.35,2.95,d+n*1.55))
				if abs(x-47)<9:
					col = Color("a39376")
				st.set_color(col)
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(x,0,z))
				if z > -150 and x > bounds[0]:
					for i in [0,-301,-1,-1,-301,-302]:
						st.add_index(count+i)
				count += 1
		var ground := MeshInstance3D.new()
		ground.mesh = st.commit()
		k.parent.add_child(ground)
		k.solid(Vector3((bounds[1]+bounds[0])*0.5,-1,0),Vector3(bounds[1]-bounds[0],2,300))
		for x in bounds:
			var bank = k.piece("box",Vector3(x,-1.03,0),Vector3(0.08,2,300),k.mat("76644a","soil"),Vector3.ZERO,k.parent)
			bank.layers = 2
	for side in [-1,1]:
		k.solid(Vector3(147*side,8,0),Vector3(1,20,300))
		k.solid(Vector3(0,8,147*side),Vector3(300,20,1))
	# Layered silhouettes, with separate foothills hiding the region boundary.
	for i in 102:
		var p: Vector3 = Vector3.FORWARD.rotated(Vector3.UP,i*2.4)*k.random.randf_range(221,370)
		var h: float = k.random.randf_range(54,134)
		k.piece("spire",p,Vector3(185,h*2,185),k.mat("556375"),Vector3(0,i,0.12))
		if h > 90:
			k.piece("spire",p+Vector3(-h*0.091,h*0.75,0),Vector3(48,h*0.51,48),k.mat("dfdcd2"),Vector3(0,i,0.12))
	for i in 100:
		var p := Vector3(k.random.randf_range(-164,164),-4,k.random.randf_range(160,172)).rotated(Vector3.UP,(i%4)*PI/2)
		k.piece("rock",p,Vector3(65,k.random.randf_range(24,62),64),k.mat("4e6045","soil"))
	scatter()

func scatter():
	var r = k.random
	var leaf = ["536638","899344","b98938","cb6629","6f8438"]
	for i in (780 if OS.has_feature("web") else 1450):
		var x: float = r.randf_range(-149,149)
		var z: float = r.randf_range(-149,149)
		var pos := Vector2(x,z)
		if distance(pos)<3.8 or absf(x-47)<9 or (absf(x)<34 and absf(z)<39) or (absf(x-95)<23 and absf(z+60)<30) or pos.distance_to(Vector2(-48,15))<14:
			continue
		if pos.distance_to(Vector2(-75,-61))<6 or pos.distance_to(Vector2(-95,65))<8:
			continue
		var height = r.randf_range(4.0,12.0)
		var tint = leaf[r.randi()%5]
		if pos.distance_to(Vector2(124,68))<12 or pos.distance_to(Vector2(-112,-90))<6 or pos.distance_to(Vector2(-114,30))<4:
			continue
		tree(Vector3(x,0,z),height,tint,i%3!=0)
	for p in [Vector3(-8,0,21),Vector3(7,0,17),Vector3(9,0,-4),Vector3(-15,0,-5),Vector3(14,0,-22),Vector3(-22,0,10)]:
		tree(p,7.6,leaf[r.randi()%5],false)
	for i in (8200 if OS.has_feature("web") else 25500):
		var x: float = r.randf_range(-115,115)
		var z: float = r.randf_range(-112,112)
		if i<(3500 if OS.has_feature("web") else 10000):
			x *= 0.32
			z *= 0.4
		if absf(x-47)<7 or (absf(x+3)<6 and absf(z+21)<9) or (absf(x-94)<16 and absf(z+60)<22):
			continue
		var d: float = distance(Vector2(x,z))
		if d < 2.4:
			if i%6==0:
				k.piece("rock",Vector3(x,0,z),Vector3(.34,.056,.25),k.mat("a4947b"))
			continue
		var h: float = r.randf_range(.1,.45)
		var mat = k.mat(["88993e","bbc35f","6c803c"][i%3])
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		for j in 3:
			k.piece("blade",Vector3(x+j*.099,h*.4,z),Vector3(.09,h,.12),mat,Vector3(.17,j,(j-1)*.52))
		if i%8==0:
			k.piece("rock",Vector3(x,h,z),Vector3(.119,.09,.118),k.mat(["fff3cf","ffc532","af87cd"][i%3]))
	for i in 250:
		var p := Vector3(47+(-1 if i%2==0 else 1)*r.randf_range(6.6,8.2),-.21,r.randf_range(-140,140))
		k.piece("rock",p,Vector3(1.6,1.14,1.75),k.mat("817866","soil"))

func tree(p, h, color, pine):
	var bark = k.mat("594334","wood")
	k.piece("taper",p+Vector3.UP*h*.33,Vector3(.075, .7, .075)*h,bark)
	k.solid(p+Vector3.UP*2,Vector3(h*.052,4,h*.052))
	if pine:
		for i in 4:
			var w = (0.53-i*.09)*h
			k.piece("spire",p+Vector3.UP*h*(.41+.156*i),Vector3(w,h*.45,w),k.mat(["274439","37513a","445e39","58723f"][i]))
	else:
		for i in 9:
			var a := i*2.399
			var offset: Vector3 = Vector3(sin(a)*.215,.58+i*.044,cos(a)*.215)*h
			k.piece("rock",p+offset,Vector3(.46,.38,.45)*h,k.mat(color,"leaf"),Vector3(.23,a,.31))
			if i<5:
				k.piece("taper",p+Vector3(offset.x*.45,h*.50,offset.z*.45),Vector3(.037,.37,.037)*h,bark,Vector3(.64,a,0))
