extends Node3D

var lighting := preload("lighting.gd").new()
var river := preload("river.gd").new()
var buildings := preload("buildings.gd").new()
var kit

func build(player):
	kit = preload("kit.gd").new(self)
	add_child(lighting)
	preload("land.gd").new().build(kit)
	buildings.build(kit)
	add_child(river)
	river.build(kit,player.rig.view)
	kit.flush()
	player.limbs = preload("people.gd").dress(kit,player.model,"26314a",true)
	player.ladders.assign([Vector3(-11,11,-10.03),Vector3(-95,7,67.98)])
	rebuild(false)

func rebuild(done):
	for part in [buildings.bridge,buildings.market]:
		part.visible = done
		part.collision_layer = 1 if done else 0
