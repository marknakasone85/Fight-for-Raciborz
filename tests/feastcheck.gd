extends Node
## Does anybody stand inside somebody else at the feast, in a table, or walk on the spot? (--test=feastcheck --level=1945 --stage=3 [--headless --fixed-fps 60], a window: a picture from above and one from close by)
var town: Node3D
func wait(s: float) -> void:
	await get_tree().create_timer(s, false, true).timeout
func people() -> Array:
	var l: Array = []
	var lv: Node = town.level
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if not f.down and not f.kind in f.MACHINES and f.global_position.distance_to(lv._seated) < 70.0:          # (not a patrol that's still out there: the test goes straight to the feast)
			l.append([f, "%s %d" % [f.kind, id]])
	for q: Array in lv._cast:
		if is_instance_valid(q[1]):
			l.append([q[1], "cast " + str(q[0][0])])
	for n: Node in lv.get_children():
		if n is Node3D and n.get_script() == lv.Folk and n.visible and not l.any(func(q: Array) -> bool: return q[0] == n):
			l.append([n, "crowd"])
	for n: Node in town.era.get_children():
		if n is Node3D and n.get_script() == lv.Folk and n.visible:
			l.append([n, "era"])
	return l
func _ready() -> void:
	await wait(2.0)
	var lv: Node = town.level
	lv.god = true
	if lv.has_method("_party"):
		lv._party()
	else:
		lv._show({"party": true, "end": {"saved": 1, "killed": 1, "secs": 100, "bank": 1}})
	await wait(9.0)
	var a := {}
	for q: Array in people():
		a[q[0]] = q[0].global_position
	await wait(2.0)
	var l := people()
	var bad := 0
	var out: Array = []
	var space := town.get_world_3d().direct_space_state
	for i in l.size():
		var p: Vector3 = l[i][0].global_position
		for j in range(i + 1, l.size()):
			var d := Vector2(p.x - l[j][0].global_position.x, p.z - l[j][0].global_position.z).length()
			if d < 0.72 and absf(p.y - l[j][0].global_position.y) < 1.5:
				bad += 1
				out.append("%s and %s, %.2f m" % [l[i][1], l[j][1], d])
		var s := SphereShape3D.new()
		s.radius = 0.16
		var c := PhysicsShapeQueryParameters3D.new()
		c.shape = s
		c.transform.origin = p + Vector3.UP * 0.62
		c.collision_mask = 1
		if not space.intersect_shape(c, 1).is_empty() and l[i][0].get("state") != "sit":
			bad += 1
			out.append("%s in something solid at %s" % [l[i][1], p.round()])
		if l[i][0] is Node3D and "speed_now" in l[i][0] and l[i][0].speed_now > 0.5 and a.has(l[i][0]) and a[l[i][0]].distance_to(p) < 0.25:
			bad += 1
			out.append("%s walks on the spot" % l[i][1])
	print("FEAST %s: %d people, %d wrong   %s" % [town.level_name, l.size(), bad, "; ".join(out.slice(0, 7))])
	get_tree().quit()
