extends RefCounted

var path := "user://weidenau.json"

func store(story, player):
	var pos = player.position
	if story.hazards.escort:
		pos = story.hazards.REFUGES[story.hazards.checkpoint]
	elif not player.is_on_floor() or story.hazards.in_shadow:
		pos = Vector3(94,-15,-47) if pos.y < -8 else story.hazards.last_bank
	if pos.y < -8 and absf(pos.z+66.0)<1.5:
		pos = Vector3(94,-15,-64)
	var data := {
		"version":1,"index":story.index,"seals":story.seals,"inventory":story.inventory,
		"notes":story.notes,"xp":story.xp,"talents":story.talents,"cloak":story.cloak,
		"relic":story.relic,"checkpoint":story.hazards.checkpoint,
		"position":[pos.x,pos.y,pos.z],"yaw":player.rig.rotation.y
	}
	var f := FileAccess.open(path+".new",FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify(data))
	f.flush()
	if f.get_error()!=OK:
		return false
	f.close()
	return DirAccess.rename_absolute(path+".new",path)==OK

func restore(story, player):
	if not FileAccess.file_exists(path):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary or d.get("version")!=1:
		return false
	for field in ["index","seals","checkpoint","yaw","xp"]:
		if typeof(d.get(field)) not in [TYPE_FLOAT,TYPE_INT]:
			return false
	if d.index<0 or d.index>story.steps.size() or d.checkpoint<0 or d.checkpoint>3 or d.seals<0 or d.seals>3:
		return false
	if not d.get("notes") is Dictionary or not d.get("cloak") is bool or not d.get("relic") is String:
		return false
	if not d.get("position") is Array or d.position.size()!=3:
		return false
	for v in d.position:
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or absf(v)>149:
			return false
	for field in ["talents","inventory"]:
		if not d.get(field) is Array:
			return false
		for entry in d[field]:
			if not entry is String:
				return false
	story.index = int(d.index)
	story.seals = int(d.seals)
	story.inventory = d.inventory
	story.notes = d.notes
	story.xp = int(d.xp)
	story.talents = d.talents
	story.cloak = d.cloak
	story.relic = d.relic
	story.gifts.talents = story.talents
	story.gifts.unlocked.clear()
	for i in story.index:
		if story.steps[i].has("give"):
			story.gifts.unlocked.append(story.steps[i].give)
	var h = story.hazards
	h.escort = story.current().site=="home"
	h.checkpoint = mini(int(d.checkpoint),2) if h.escort else 0
	player.warp(Vector3(d.position[0],d.position[1]+.09,d.position[2]))
	player.rig.rotation.y = d.yaw
	return true
