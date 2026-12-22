extends RefCounted
## The way round the houses, fences and river for everybody the computer moves: a grid of squares (1.5 m over the old
## town of 1241, the bridge and the castle; 2 m over the part of today's town a level needs).

var CELL := 1.5
var X0 := -360.0
var Z0 := -570.0
var W := 460
var H := 612

var town: Node3D
var way: Array = []               # corners of the main road, for long trips
var inside_of := Callable()       # is a place inside what the gate shuts (the level's own, if it has one)
var gate: Array = []              # and the squares its gate shuts
var today := false                # today's town (not 1241's)
var grid := AStarGrid2D.new()
var shut := false                 # the castle's gate
var _part := PackedInt32Array()   # which squares hang together
var _job := -1


## area and cell: the part of the town, and the size of a square, when it isn't 1241's; then the houses are today's
func setup(t: Node3D, blocks: Array, area := Rect2(), cell_ := 0.0) -> void:
	town = t
	finish()
	grid = AStarGrid2D.new()                # (a level may set up again for each stage's own piece of the map)
	_part = PackedInt32Array()
	today = area.size != Vector2.ZERO
	if today:
		CELL = cell_
		X0 = area.position.x
		Z0 = area.position.y
		W = int(area.size.x / cell_)
		H = int(area.size.y / cell_)
	else:
		way = town.old["way"]
	grid.region = Rect2i(0, 0, W, H)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.jumping_enabled = true
	grid.update()
	var im: Image = town.houses_picture()
	im.convert(Image.FORMAT_L8)
	var px := im.get_data()
	var s := im.get_width()
	var hf: float = town.half
	var k_ := s / (2.0 * hf)              # pixels a metre
	var wet: float = town.river + 0.55
	for j in H:
		var z := Z0 + (j + 0.5) * CELL
		var b := int((z + hf) * k_)
		for i in W:
			var x := X0 + (i + 0.5) * CELL
			var a := int((x + hf) * k_)
			var k := b * s + a
			var built := px[k] + px[k + 1] + px[k - 1] + px[k + s] + px[k - s] > 90 if not today else px[k] > 110
			if built or (town.hgt[int((z + hf) / town.cell) * int(town.n) + int((x + hf) / town.cell)] < wet and town.floor_at(x, z) < wet + 1.0):
				grid.set_point_solid(Vector2i(i, j))
	if today:                             # ponds stand higher than the river: their water is in the map as 3 m squares
		var ponds: Array = []
		for w: Dictionary in town.head["water"]:
			if not w["river"]:
				for c: Array in w["cells"]:
					var x: float = c[0] * town.cell - town.half + 1.5
					var z: float = c[1] * town.cell - town.half + 1.5
					if x > X0 - 3.0 and z > Z0 - 3.0 and x < X0 + W * CELL + 3.0 and z < Z0 + H * CELL + 3.0:
						ponds.append([x, z, 1.4])
		add(ponds, true)
	add(blocks, true)
	_bridge_sides()
	_shut_snags()


## Squares that look open on the map but have a wall's corner, a post or a gate's side in them (data/snags.bin: found by sliding a body along every path,
## tests/snags.sh --bake; do that again when a town's houses or things change). People would walk through it, and players would get stuck on it.
static var _snags := {}
static func _known_snags() -> Dictionary:
	if _snags.is_empty() and FileAccess.file_exists("res://data/snags.bin") and (not Settings.has_arg("bake") or Settings.has_arg("more")):
		var f := FileAccess.open_compressed("res://data/snags.bin", FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
		var d: Variant = f.get_var() if f else null
		if typeof(d) == TYPE_DICTIONARY:
			_snags = d
	return _snags


func _shut_snags() -> void:
	for i: int in _known_snags().get(key(), PackedInt32Array()):
		if i >= 0 and i < W * H:
			grid.set_point_solid(Vector2i(i % W, i / W))


## Which level, and which piece of the map in which squares
func key() -> String:
	return "%s %d %d %d %d %.2f" % [town.level_name, int(X0), int(Z0), W, H, CELL]


## Nobody climbs from the river bank straight up onto a bridge: the squares right beside a deck are shut where its side is higher than a step
func _bridge_sides() -> void:
	var low: Array[Vector2i] = []
	for f: Array in town._floors:
		var r: Rect2 = f[1]
		var a := cell(Vector3(r.position.x, 0, r.position.y))
		var b := cell(Vector3(r.end.x, 0, r.end.y))
		for j in range(a.y, b.y + 1):
			for i in range(a.x, b.x + 1):
				var c := Vector2i(i, j)
				if grid.is_point_solid(c):
					continue
				var at := place(c)
				if at.y > town.height(at.x, at.z) + 0.3:            # (on the deck itself)
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var e := c + d
					if e.x >= 0 and e.y >= 0 and e.x < W and e.y < H and not grid.is_point_solid(e):
						var up := place(e)
						if up.y > at.y + 0.4 and up.y > town.height(up.x, up.z) + 0.3:
							low.append(c)
							break
	for c in low:
		grid.set_point_solid(c)


## [x, z, how wide]: squares to walk round (or, with on false, open again)
func add(blocks: Array, on: bool) -> void:
	for q: Array in blocks:
		var r: float = q[2]
		for j in range(int((q[1] - r - Z0) / CELL), int((q[1] + r - Z0) / CELL) + 1):
			for i in range(int((q[0] - r - X0) / CELL), int((q[0] + r - X0) / CELL) + 1):
				if i >= 0 and j >= 0 and i < W and j < H:
					grid.set_point_solid(Vector2i(i, j), on)


## Numbers the pieces of open ground, with the castle's gate open, on a background thread (it takes about half a
## second). Until it's done every two places count as joined.
func join() -> void:
	_shut_snags()                         # (again: a level may have opened a street or a gateway since)
	var solid := PackedByteArray()
	solid.resize(W * H)
	for s in W * H:
		solid[s] = 1 if grid.is_point_solid(Vector2i(s % W, s / W)) else 0
	_job = WorkerThreadPool.add_task(_number.bind(solid), false, "paths")


func _number(solid: PackedByteArray) -> void:
	var part := PackedInt32Array()
	part.resize(W * H)
	part.fill(0)
	var n := 0
	var todo := PackedInt32Array()
	todo.resize(W * H)
	for s in W * H:
		if part[s] != 0 or solid[s] == 1:
			continue
		n += 1
		part[s] = n
		var top := 0
		todo[0] = s
		top = 1
		while top > 0:
			top -= 1
			var c := todo[top]
			var x := c % W
			if x > 0 and part[c - 1] == 0 and solid[c - 1] == 0:
				part[c - 1] = n
				todo[top] = c - 1
				top += 1
			if x < W - 1 and part[c + 1] == 0 and solid[c + 1] == 0:
				part[c + 1] = n
				todo[top] = c + 1
				top += 1
			if c >= W and part[c - W] == 0 and solid[c - W] == 0:
				part[c - W] = n
				todo[top] = c - W
				top += 1
			if c < W * (H - 1) and part[c + W] == 0 and solid[c + W] == 0:
				part[c + W] = n
				todo[top] = c + W
				top += 1
	_part = part


func joined(a: Vector3, b: Vector3) -> bool:
	if _part.size() != W * H:
		return true
	var i := nearest(a)
	var j := nearest(b)
	return _part[i.y * W + i.x] == _part[j.y * W + j.x]


func finish() -> void:
	if _job >= 0:
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1


## A stake fence: the squares along it shut (or open again)
func block(ends: Array, on: bool) -> void:
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	for i in 13:
		var p := a.lerp(b, i / 12.0)
		for o: Vector3 in [Vector3.ZERO, Vector3(0.6, 0, 0), Vector3(-0.6, 0, 0), Vector3(0, 0, 0.6), Vector3(0, 0, -0.6)]:
			grid.set_point_solid(cell(p + o), on)


## Inside the castle's fence
static func inside(p: Vector3) -> bool:
	return p.x < 121.0 and p.x > -30.0 and p.z < -375.0 and p.z > -530.0


func shut_gate(on: bool) -> void:
	shut = on
	if inside_of.is_valid():              # a level with its own gate
		add(gate, on)
		return
	for z in range(-424, -413):
		for x: float in [120.3, 121.8]:
			var c := cell(Vector3(x, 0, z))
			grid.set_point_solid(c, on or absf(z + 419.0) > 2.6)


func cell(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int((p.x - X0) / CELL), 0, W - 1), clampi(int((p.z - Z0) / CELL), 0, H - 1))


func place(c: Vector2i) -> Vector3:
	var x := X0 + (c.x + 0.5) * CELL
	var z := Z0 + (c.y + 0.5) * CELL
	return Vector3(x, town.floor_at(x, z), z)


## Is it on this level's piece of the map at all?
func knows(p: Vector3) -> bool:
	return p.x > X0 and p.z > Z0 and p.x < X0 + W * CELL and p.z < Z0 + H * CELL


func open(p: Vector3) -> bool:
	return not grid.is_point_solid(cell(p))


## The nearest open square
func nearest(p: Vector3, far := 9) -> Vector2i:
	var c := cell(p)
	if not grid.is_point_solid(c):
		return c
	for r in range(1, far):
		var best := Vector2i(-1, -1)
		var d := 1e9
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				if maxi(absi(i), absi(j)) == r:
					var q := Vector2i(clampi(c.x + i, 0, W - 1), clampi(c.y + j, 0, H - 1))
					var e := Vector2(i, j).length()
					if e < d and not grid.is_point_solid(q):
						d = e
						best = q
		if best.x >= 0:
			return best
	return c


## For a long trip: the next corner of the main road from the market to the castle, so nobody has to work out the
## whole way at once (that takes long enough to make the picture stutter)
func stage_post(a: Vector3, b: Vector3) -> Vector3:
	if Vector2(a.x - b.x, a.z - b.z).length() < 75.0 or way.is_empty():
		return b
	var i := _on_way(a, way)
	var j := _on_way(b, way)
	if absi(i - j) < 2:
		return b
	var near := Vector2(way[i][0] - a.x, way[i][1] - a.z).length()
	var k := i if near > 40.0 and not today else i + signi(j - i) * mini(2, absi(j - i))          # (always ahead: never back to the last one; in today's town never back at all, or it flips at 40 m)
	return Vector3(way[k][0], 0, way[k][1])


func _on_way(p: Vector3, way: Array) -> int:
	var best := 0
	var far := 1e9
	for i in way.size():
		var d := Vector2(way[i][0] - p.x, way[i][1] - p.z).length_squared()
		if d < far:
			far = d
			best = i
	return best


func find(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	if (shut and _in(a) != _in(b)) or not joined(a, b):          # (looking for a way that isn't there takes a third of a second)
		return out
	b = stage_post(a, b)
	var ids := grid.get_id_path(nearest(a), nearest(b))
	for i in ids.size():
		out.append(place(ids[i]))
	return out


func _in(p: Vector3) -> bool:
	return inside_of.call(p) if inside_of.is_valid() else inside(p)


## Nothing in the way between two spots (so corners can be cut)
func clear(a: Vector3, b: Vector3) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z).length()
	var n := int(d / 0.7) + 1
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		if grid.is_point_solid(cell(p)):
			return false
	return true
