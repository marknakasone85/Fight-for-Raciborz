extends Node
## Where would somebody get stuck? (--test=snags --level=X --stage=N, tests/snags.sh does all of them.) Slides a body the player's size from every open square of the paths
## that hangs together with the start to the next one, and lists where the paths say it's open and something solid is in the way, or a step too high to climb.
var town: Node3D

func _ready() -> void:
	if Settings.has_arg("merge"):
		_merge(Settings.arg("merge"))
		return
	for i in 3:
		await get_tree().physics_frame
	var lv: Node = town.level
	var p: RefCounted = lv.paths
	p.finish()
	var t0 := Time.get_ticks_msec()
	var sp := town.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.30
	cap.height = 1.2                              # (from 0.46 m up: walker.gd steps onto anything lower)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collision_mask = 1
	q.exclude = [town.walker.get_rid()]
	var home: Vector3 = lv._home()
	var part: int = p._part[p.nearest(home).y * p.W + p.nearest(home).x] if p._part.size() == p.W * p.H else 0
	var inside := {}
	var between := {}
	var inside_c := {}
	var gaps_c := []
	var n := 0
	var tried := 0
	for j in p.H - 1:
		for i in p.W - 1:
			var c := Vector2i(i, j)
			if p.grid.is_point_solid(c) or (part != 0 and p._part[j * p.W + i] != part):
				continue
			var edge := false                     # (only near something: the middle of a field is a field)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
				var e := c + d
				edge = edge or e.x < 0 or e.y < 0 or e.x >= p.W or e.y >= p.H or p.grid.is_point_solid(e)
			if not edge and not Settings.has_arg("all"):
				continue
			tried += 1
			var a: Vector3 = p.place(c)
			q.transform = Transform3D(Basis(), a + Vector3.UP * 1.06)
			q.motion = Vector3.ZERO
			var hit := sp.intersect_shape(q, 1)
			if not hit.is_empty():
				n += 1
				inside[Vector2i(int(a.x), int(a.z))] = _name(hit[0]["collider"])
				inside_c[c] = true
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				if p.grid.is_point_solid(c + d):
					continue
				var b: Vector3 = p.place(c + d)
				q.transform = Transform3D(Basis(), b + Vector3.UP * 1.06)
				q.motion = Vector3.ZERO
				if not sp.intersect_shape(q, 1).is_empty():
					continue                      # (said when it's that square's turn)
				q.transform = Transform3D(Basis(), a + Vector3.UP * 1.06)
				q.motion = b - a
				if sp.cast_motion(q)[0] < 0.98:
					between[Vector2i(int(a.x), int(a.z))] = snappedf(b.y - a.y, 0.1)
					if absf(b.y - a.y) < 0.4:              # (more is a bank: the ground itself is in the way of a straight line, and you walk up it)
						gaps_c.append([c, c + d])
	if Settings.has_arg("bake"):
		_bake(p, q, sp, part, inside_c, gaps_c)
	var by := {}
	for k: Vector2i in inside:
		by[inside[k]] = int(by.get(inside[k], 0)) + 1
	print("SNAGS %s %s: %d of %d squares have something solid in them %s, %d gaps don't let you through, %d ms" % [town.level_name, Settings.arg("stage", "1"), inside.size(), tried, by, between.size(), Time.get_ticks_msec() - t0])
	print("   in: %s" % str(inside.keys()).left(int(Settings.arg("most", "700"))))
	print("   gaps: %s" % str(between).left(int(Settings.arg("most", "700"))))
	get_tree().quit()


## Writes the squares to shut into --bake=FILE. A square that would cut off a piece of the town stays open: there's a way past the wall in it.
func _bake(p: RefCounted, q: PhysicsShapeQueryParameters3D, sp: PhysicsDirectSpaceState3D, part: int, inside: Dictionary, gaps: Array) -> void:
	var shut := inside.duplicate()
	var wide := CapsuleShape3D.new()
	wide.radius = 0.48
	wide.height = 1.2
	q.shape = wide
	q.motion = Vector3.ZERO
	for g: Array in gaps:                         # the one of the two that's nearer the wall
		for c: Vector2i in g:
			q.transform = Transform3D(Basis(), p.place(c) + Vector3.UP * 1.06)
			if not shut.has(c) and not sp.intersect_shape(q, 1).is_empty():
				shut[c] = true
		if not shut.has(g[0]) and not shut.has(g[1]):          # (a fence between them, near neither)
			shut[g[0]] = true
	var w: int = p.W
	var here := func(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < w and c.y < p.H and not p.grid.is_point_solid(c) and (part == 0 or p._part[c.y * w + c.x] == part)
	var again := true
	var kept := 0
	while again:
		again = false
		var reach := {}
		var start: Vector2i = p.nearest(town.level._home())
		shut.erase(start)
		var todo: Array[Vector2i] = [start]
		reach[start] = 1
		var group := 1
		var sizes := {1: 0}
		var scan := 0
		while true:
			while not todo.is_empty():
				var c: Vector2i = todo.pop_back()
				sizes[group] += 1
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var e := c + d
					if not reach.has(e) and not shut.has(e) and here.call(e):
						reach[e] = group
						todo.append(e)
			while scan < w * p.H:                 # the next piece that isn't reached any more
				var c := Vector2i(scan % w, scan / w)
				scan += 1
				if not reach.has(c) and not shut.has(c) and here.call(c):
					group += 1
					sizes[group] = 0
					reach[c] = group
					todo.append(c)
					break
			if todo.is_empty():
				break
		for c: Vector2i in shut.keys():
			var a := false
			var b := 0
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var g: int = reach.get(c + d, 0)
				a = a or g == 1
				b = maxi(b, sizes[g] if g > 1 else 0)
			if a and b >= 6:
				shut.erase(c)
				kept += 1
				again = true
				break
	var out := PackedInt32Array()
	for c: Vector2i in shut:
		out.append(c.y * w + c.x)
	var f := FileAccess.open(Settings.arg("bake"), FileAccess.WRITE)
	f.store_var({p.key(): out})
	f.close()
	print("BAKED %s: %d squares shut, %d left open because there's no other way" % [p.key(), out.size(), kept])


func _merge(dir: String) -> void:
	var all := {}
	if Settings.has_arg("more"):                # (a second look, with the first one's squares shut: what it found is added)
		all = town.level.paths._known_snags().duplicate()
	for n in DirAccess.get_files_at(dir):
		if n.ends_with(".snags"):
			var d: Dictionary = FileAccess.open(dir + "/" + n, FileAccess.READ).get_var()
			for k: String in d:
				var set_ := {}
				for i: int in all.get(k, PackedInt32Array()):
					set_[i] = true
				for i: int in d[k]:
					set_[i] = true
				var list := PackedInt32Array(set_.keys())
				list.sort()
				all[k] = list
	var f := FileAccess.open_compressed("res://data/snags.bin", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	f.store_var(all)
	f.close()
	print("MERGED %d pieces of the map into data/snags.bin" % all.size())
	get_tree().quit()


func _name(n: Node) -> String:
	while n and n != town and str(n.name).begins_with("@"):
		n = n.get_parent()
	return str(n.name) if n else "?"
