extends RefCounted

var sites := {}

func nearest(p: Vector3, radius := 2.5) -> String:
	var id := ""
	for key in sites:
		var d := p.distance_to(sites[key])
		if d < radius:
			id = key
			radius = d
	return id
