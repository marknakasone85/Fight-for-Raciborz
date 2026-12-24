extends Node
## Where can an armoury or an inn stand?  tests/lodges.sh does every stage of every level and writes scripts/data/lodges.gd.
##   --test=lodges --level=X --stage=N --out=file     one stage: the best places near where it begins, as lines  "arms x z turn score"
##   --test=lodgecheck --level=X --stage=N            with the houses standing: can you walk in at the door, up to the counter and out again? (a window: shots/lodge_<level>_<n>_*.jpg)
const Lodges := preload("res://scripts/lodges.gd")
var town: Node3D


func _ready() -> void:
	for i in 4:
		await get_tree().physics_frame
	await get_tree().create_timer(2.5).timeout
	var lv: Node = town.level
	var p: RefCounted = lv.paths
	p.finish()
	var home: Vector3 = lv._home()
	var s: int = lv.view["stage"]
	var avoid: Array[Vector2] = []
	for k: String in lv.SHOPS:
		if not k.begins_with("lodge_"):
			avoid.append(lv.SHOPS[k]["at"])
	for h: Array in lv.view.get("spots", []):
		avoid.append(Vector2(h[1], h[2]))
	if lv.view["mark"] != null:
		avoid.append(Vector2(lv.view["mark"][0], lv.view["mark"][1]))
	if "PLAY" in lv:                                           # everything that story talks about, in any stage
		_places(lv.PLAY, avoid)
		for q: Array in lv.PROPS:
			_places(q, avoid)
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		avoid.append(Vector2(f.global_position.x, f.global_position.z))
	var far := Vector3.INF                                     # which way the story goes: never across that
	if lv.view["mark"] != null:
		far = Vector3(lv.view["mark"][0], 0, lv.view["mark"][1])
	var way: PackedVector3Array = p.find(home, far) if far != Vector3.INF else PackedVector3Array()
	var out := ""
	var space := town.get_world_3d().direct_space_state
	for what: String in ["arms", "inn"]:
		var size: Vector3 = Lodges.SIZE[what]
		var best: Array = []
		for ring in range(5, 34):
			var r := ring * (1.5 if what == "arms" else 2.4) + (0.0 if what == "arms" else 4.0)
			for a in 28:
				var o := Vector2(home.x, home.z) + Vector2.from_angle(TAU * (a + 0.5 * (ring % 2)) / 28.0) * r
				var to := Vector2(home.x, home.z) - o
				var turn := atan2(to.x, to.y)
				var score := _score(lv, p, space, o, turn, size, avoid, way, home)
				if score > 0.0:
					best.append([score - r * (0.035 if what == "arms" else 0.012), o, turn])
		best.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		var kept: Array = []
		for b: Array in best:
			if kept.size() < 3 and _still_joined(p, b[1], b[2], size, home, far):
				kept.append(b)
				out += "%s %.2f %.2f %.3f %.2f %.1f %.1f\n" % [what, b[1].x, b[1].y, b[2], b[0], home.x, home.z]
	if out == "":
		out = "none 0 0 0 0 %.1f %.1f\n" % [home.x, home.z]
	print(out)
	var f := FileAccess.open(Settings.arg("out"), FileAccess.WRITE)
	f.store_string(out)
	f.close()
	get_tree().quit()


func _places(v: Variant, into: Array[Vector2]) -> void:
	match typeof(v):
		TYPE_VECTOR2:
			into.append(v)
		TYPE_ARRAY:
			for x: Variant in v:
				_places(x, into)
		TYPE_DICTIONARY:
			for k: Variant in v:
				if str(k) not in ["cut", "roofs", "area", "home"]:
					_places(v[k], into)


func _score(lv: Node, p: RefCounted, space: PhysicsDirectSpaceState3D, o: Vector2, turn: float, size: Vector3, avoid: Array[Vector2], way: PackedVector3Array, home: Vector3) -> float:
	var z := Vector2(sin(turn), cos(turn))
	var x := Vector2(cos(turn), -sin(turn))
	var lo := 99.0
	var hi := -99.0
	for i in 6:
		for j in 7:
			var q := o + x * ((size.x + 1.6) * (i / 5.0 - 0.5)) + z * ((size.z + 1.6) * (j / 6.0 - 0.5) + (2.6 if j == 6 else 0.0))
			var w := Vector3(q.x, 0, q.y)
			if not p.knows(w) or not p.open(w):
				return 0.0
			var y: float = town.height(q.x, q.y)
			if town.floor_at(q.x, q.y) > y + 0.1:               # (a bridge)
				return 0.0
			lo = minf(lo, y)
			hi = maxf(hi, y)
	if hi - lo > 0.75 or lo < town.river + 0.6:
		return 0.0
	var reach := Vector2(size.x, size.z).length() * 0.5
	for a: Vector2 in avoid:
		if a.distance_to(o) < reach + 2.6:
			return 0.0
	for i in way.size():
		if i < 60 and Vector2(way[i].x, way[i].z).distance_to(o) < reach + 1.5:
			return 0.0
	if o.distance_to(Vector2(home.x, home.z)) < reach + 2.5:
		return 0.0
	var b := BoxShape3D.new()
	b.size = Vector3(size.x + 1.4, 3.4, size.z + 1.4)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = b
	q.collision_mask = 1
	q.transform = Transform3D(Basis(Vector3(x.x, 0, x.y), Vector3.UP, Vector3(z.x, 0, z.y)), Vector3(o.x, hi + 2.2, o.y))
	if not space.intersect_shape(q, 1).is_empty():
		return 0.0
	var eye := home + Vector3.UP * 1.6                          # seen from where you begin: a shop front you can't miss
	var door := Vector3(o.x + z.x * size.z * 0.5, hi + 2.0, o.y + z.y * size.z * 0.5)
	var seen: bool = lv.sees(eye, door)
	return 3.0 - (hi - lo) * 1.2 + (1.2 if seen else 0.0)


## With the house there, does everything still hang together?
func _still_joined(p: RefCounted, o: Vector2, turn: float, size: Vector3, home: Vector3, far: Vector3) -> bool:
	var z := Vector2(sin(turn), cos(turn))
	var x := Vector2(cos(turn), -sin(turn))
	var shut: Array[Vector2i] = []
	for i in 13:
		for j in 11:
			var q := o + x * ((size.x + 1.4) * (i / 12.0 - 0.5)) + z * ((size.z + 1.4) * (j / 10.0 - 0.5))
			var c: Vector2i = p.cell(Vector3(q.x, 0, q.y))
			if not p.grid.is_point_solid(c):
				p.grid.set_point_solid(c, true)
				shut.append(c)
	p.join()
	p.finish()
	var ok := true
	var h: Vector3 = p.place(p.nearest(home))
	for a in 16:                                              # all round it, and where the story goes
		var q := o + Vector2.from_angle(TAU * a / 16.0) * (Vector2(size.x, size.z).length() * 0.5 + 3.0)
		var w := Vector3(q.x, 0, q.y)
		if p.open(w) and not p.joined(p.place(p.cell(w)), h):
			ok = false
	if far != Vector3.INF and not p.joined(p.place(p.nearest(far)), h):
		ok = false
	for c in shut:
		p.grid.set_point_solid(c, false)
	p.join()
	p.finish()
	return ok
