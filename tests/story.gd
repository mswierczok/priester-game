extends SceneTree

func _initialize():
	var a = preload("res://scripts/gifts.gd").new()
	var h = preload("res://scripts/hazards.gd").new()
	var story = preload("res://scripts/story.gd").new(a,h)
	assert(not story.restored())
	for i in story.steps.size():
		var step = story.current()
		assert(story.index==i and story.sites.has(step.site))
		if step.site=="home":
			story.act("home")
			assert(story.index==i)
			h.escort = false
			story.advance()
			continue
		if step.has("need"):
			story.act(step.site)
			assert(story.index==i)
			for id in step.need:
				assert(id in a.unlocked)
				a.remaining[id] = 3
		if step.site=="seal":
			a.remaining.Lumen = 5
			story.act("star")
			story.act("cross")
			assert(story.seals==0)
			for site in story.ORDER:
				story.act(site)
		story.act(step.site)
		a.remaining.clear()
	assert(story.restored() and story.index==story.steps.size())
	story.act("ruin")
	var xp = story.xp
	story.act("ruin")
	assert(xp == story.xp and story.inventory.has("Pilgermedaille"))
	assert(story.learn("Lumen",0) and not story.learn("Lumen",0))
	h.shade.free()
	print("PASS story")
	quit()
