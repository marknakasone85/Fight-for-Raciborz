extends Node
## The lie of the land from above, in letters (--test=lay --map=east --box=x0,z0,x1,z1 --step=8 --headless): ~ water, # a house or something solid, . open, a digit how high over the water
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	var c := Settings.arg("box", "-700,430,-380,700").split(",")
	var s := float(Settings.arg("step", "8"))
	print("LAY river %.2f" % town.river)
	var z := float(c[1])
	while z < float(c[3]):
		var row := ""
		var x := float(c[0])
		while x < float(c[2]):
			var h: float = town.height(x, z)
			var hit := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, h + 40, z), Vector3(x, h - 3, z), 1))
			var wet: bool = town.has_method("wet_at") and town.wet_at(x, z)
			row += "#" if not hit.is_empty() and hit["position"].y > h + 0.9 else ("~" if wet or h < town.river + 0.3 else str(clampi(int(h - town.river), 0, 9)))
			x += s
		print("LAY %6d %s" % [int(z), row])
		z += s
	print("LAY from x ", c[0])
	var box := Rect2(float(c[0]), float(c[1]), float(c[2]) - float(c[0]), float(c[3]) - float(c[1]))
	for w: Dictionary in town.head["water"]:
		var pts: Array = w.get("pts", w.get("p", []))
		var r := Rect2()
		var any := false
		for ring: Variant in ([pts] if pts.size() > 0 else w.values().filter(func(v: Variant) -> bool: return v is Array)):
			for q: Variant in ring:
				if q is Array and q.size() >= 2 and (q[0] is float or q[0] is int):
					var p := Vector2(q[0], q[1])
					r = Rect2(p, Vector2.ZERO) if not any else r.expand(p)
					any = true
		if any and r.intersects(box):
			print("WATER ", w.keys(), " level ", w.get("level"), " river ", w.get("river"), " ", r)
	get_tree().quit()
