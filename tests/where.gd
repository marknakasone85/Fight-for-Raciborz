extends Node
## Looking at places (a scratch test): --test=where --pts="x,z;x,z" --ref="x,z": open on the paths? joined to ref? what's around?
var town: Node3D

func _ready() -> void:
	var lv: Node = town.level
	lv.paths.finish()
	var r: PackedStringArray = str(Settings.arg("ref", "0,0")).split(",")
	var ref := Vector3(float(r[0]), 0, float(r[1]))
	for q: String in str(Settings.arg("pts", "")).split(";", false):
		var c: PackedStringArray = q.split(",")
		var p := Vector3(float(c[0]), 0, float(c[1]))
		var open := ""
		for dz in range(-3, 4):
			var row := ""
			for dx in range(-3, 4):
				row += "." if lv.paths.open(p + Vector3(dx * 2, 0, dz * 2)) else "#"
			open += row + " "
		print("%s: open %s, joined to %s: %s, find %d, floor %.1f, around: %s" % [p, lv.paths.open(p), ref, lv.paths.joined(p, ref), lv.paths.find(p, ref).size(), town.floor_at(p.x, p.z), open])
		var sp := town.get_world_3d().direct_space_state
		var o := Vector3(p.x, town.floor_at(p.x, p.z) + 1.0, p.z)
		var hits := []
		for i in 8:
			var d := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
			var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 4.0))
			if not hit.is_empty():
				var col: Node = hit["collider"]
				hits.append("%d: %.1f m %s/%s" % [i * 45, o.distance_to(hit["position"]), col.get_parent().name if col.get_parent() else "", col.name])
		var down := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 5, o - Vector3.UP * 5))
		print("   walls: %s   under: %s" % [hits, (down["collider"] as Node).get_parent().name + "/" + (down["collider"] as Node).name if not down.is_empty() else "nothing"])
	get_tree().quit()
