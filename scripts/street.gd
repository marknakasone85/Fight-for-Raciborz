extends Node3D
## Things of today in the streets: parked cars, zebra crossings and their signs, dashes down the main roads,
## the real street names on posts, and the real bus stops. Everything hangs under this one node, so a level
## set in another age only has to leave it out.

const Cars := preload("res://scripts/cars.gd")
const PAINT := [Color(0.86, 0.86, 0.85), Color(0.62, 0.64, 0.66), Color(0.10, 0.11, 0.12), Color(0.30, 0.32, 0.34), Color(0.45, 0.07, 0.07),
	Color(0.08, 0.16, 0.36), Color(0.62, 0.60, 0.54), Color(0.11, 0.25, 0.18), Color(0.74, 0.74, 0.73), Color(0.20, 0.31, 0.44)]
const GLYPHS := {"S": "0111 1000 0110 0001 1110", "R": "1110 1001 1110 1010 1001", "C": "0111 1000 1000 1000 0111", "1": "0010 0110 0010 0010 0111", "2": "1110 0001 0110 1000 1111", "4": "1001 1001 1111 0001 0001"}

var town: Node3D
var _steel: StandardMaterial3D


func build() -> void:
	_steel = town._paintbox(Color(0.42, 0.43, 0.44), 0.45, 0.6)
	_cars()
	_paint_lines()
	_crossing_signs()
	_corners()
	_stops()
	if town.year == 0 and not Settings.has_arg("nofolk"):                  # (at war, nobody's out for a walk)
		_people()


# ------------------------------------------------------------------ people out walking
var _strollers := []              # [figure, where to, how fast, standing still for]
var _walkers := []                # [figure, the line it walks, where along it, which way, how fast, which side, who's walking with them: [[figure, how far behind, how far to the side], ...]]
var _circles := []                # [where, [figures]]: people who've stopped to talk, or wait for the bus
const OUT := {"low": 70, "high": 120, "ultra": 170}


## Somebody of today
func _one(r: RandomNumberGenerator) -> Node3D:
	var f: Node3D = load("res://scripts/folk.gd").new()
	f.setup("today_w" if r.randf() < 0.5 else "today", r.randi() % 997)
	f.hold("")
	f.shade_far = 24.0
	add_child(f)
	return f


## A pavement, or cobbles where there's no asphalt: not the middle of a road, not a lawn, not a house
func _on_foot(p: Vector2) -> bool:
	var a: Color = town.pixel(0, p.x, p.y)
	return town.pixel(3, p.x, p.y).r < 0.02 and a.r < 0.35 and (town.pixel(1, p.x, p.y).r > 0.55 or a.g > 0.55)


## How far to the side of a street its pavement is (the pictures know), looking on this side first; 0: it hasn't got one
func _pavement(line: PackedVector2Array, side: float) -> float:
	for s: float in [side, -side]:
		var best := 0.0
		var most := 0.55
		for k in 13:
			var o := s * (3.0 + 0.5 * k)
			var yes := 0
			var n := 0
			for i in line.size() - 1:
				var d := (line[i + 1] - line[i]).normalized().orthogonal() * o
				for t: float in [0.2, 0.5, 0.8]:
					n += 1
					yes += int(_on_foot(line[i].lerp(line[i + 1], t) + d))
			if n > 0 and float(yes) / n > most:
				most = float(yes) / n + 0.03
				best = o
		if best != 0.0:
			return best
	return 0.0


## Out of sight, out of mind: they don't even think
func _show_one(f: Node3D, on: bool) -> void:
	if f.visible != on:
		f.visible = on
		f.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


## Friends in a ring on the pavement, and people waiting for the bus (asked, 29 December 2026: more people about)
func _standing_about(r: RandomNumberGenerator) -> void:
	for s: Array in town.head.get("stops", []):              # [its name, x, z, which way it faces]
		var p := Vector2(s[1], s[2])
		if p.length() > 900.0:
			continue
		var out := Vector2(sin(float(s[3])), cos(float(s[3])))
		var along := Vector2(out.y, -out.x)
		var who := []
		for i in r.randi_range(1, 5):
			var q := p + along * (-1.5 + 0.85 * i + r.randf_range(-0.2, 0.2)) + out * r.randf_range(0.35, 1.7)
			if town.pixel(3, q.x, q.y).r > 0.02:
				continue
			var f := _one(r)
			f.position = Vector3(q.x, town.height(q.x, q.y), q.y)
			f.rotation.y = atan2(-out.x, -out.y) + r.randf_range(-0.7, 0.7)          # (looking up the road for it)
			if r.randf() < 0.25:
				f.snack()
			who.append(f)
		if who.size() > 0:
			_circles.append([p, who, false])
	var names: Array = town.head["streets"].keys()
	for tries_ in 700:
		if _circles.size() > 70:
			break
		var line: Array = town.head["streets"][names[r.randi() % names.size()]].pick_random()
		if line.size() < 2:
			continue
		var k := r.randi() % (line.size() - 1)
		var a := Vector2(line[k][0], line[k][1])
		var b := Vector2(line[k + 1][0], line[k + 1][1])
		var o := _pavement(PackedVector2Array([a, b]), 1.0 if r.randf() < 0.5 else -1.0)
		var p := a.lerp(b, r.randf_range(0.15, 0.85)) + (b - a).normalized().orthogonal() * o
		if o == 0.0 or p.length() > 700.0 or not _on_foot(p) or _circles.any(func(o: Array) -> bool: return (o[0] as Vector2).distance_to(p) < 14.0):
			continue
		_ring(r, p, r.randi_range(2, 4))
	for i in 6:                                              # and on the Rynek
		_ring(r, _on_square(r), r.randi_range(2, 5))
	_at_tables.call_deferred(r)                              # (the square is built after the streets)


func _at_tables(r: RandomNumberGenerator) -> void:
	var square: Node = town.get_node_or_null("Rynek")
	if square:                                               # at the tables under the umbrellas, two by two
		for i in range(0, square.chairs.size() - 1, 2):
			if r.randf() < 0.45:
				continue
			var who := []
			for k in 2:
				if k == 1 and r.randf() < 0.25:
					break
				var q: Array = square.chairs[i + k]
				var f := _one(r)
				f.position = q[0]
				f.rotation.y = atan2(-(q[1] as Vector2).x, -(q[1] as Vector2).y)
				f.sit_at(0.46)
				if r.randf() < 0.5:
					f.snack()
				who.append(f)
			_circles.append([Vector2(square.chairs[i][0].x, square.chairs[i][0].z), who, false])


func _ring(r: RandomNumberGenerator, p: Vector2, n: int) -> void:
	for i in 9:
		if not _on_foot(p + Vector2.from_angle(i * 0.78) * 0.62 * sqrt(n) * float(i > 0)):
			return
	var who := []
	for i in n:
		var a := TAU * i / n + r.randf() * 0.4
		var q := p + Vector2(cos(a), sin(a)) * 0.60 * sqrt(n)
		var f := _one(r)
		f.position = Vector3(q.x, town.height(q.x, q.y), q.y)
		f.rotation.y = atan2(q.x - p.x, q.y - p.y)
		who.append(f)
	_circles.append([p, who, true])


## People on the pavements, walking up and down the real streets, by themselves or two and three together. Only this computer's: decoration.
func _people() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1989
	var names: Array = town.head["streets"].keys()
	var tries := 0
	var out := 0
	while out < int(OUT.get(Settings.picture, 120)) and tries < 1600:
		tries += 1
		var line: Array = town.head["streets"][names[r.randi() % names.size()]].pick_random()
		var mid: Array = line[line.size() / 2]
		if Vector2(mid[0], mid[1]).length() > 650.0 or line.size() < 2:
			continue
		var pts := PackedVector2Array()
		for q in line:
			pts.append(Vector2(q[0], q[1]))
		var side := _pavement(pts, 1.0 if r.randf() < 0.5 else -1.0)
		if side == 0.0:                                         # (along the edge of the road, where there's none)
			side = 4.6 if r.randf() < 0.5 else -4.6
			if r.randf() < 0.6:
				continue
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup("today_w" if r.randf() < 0.5 else "today", r.randi() % 997)
		f.hold("")
		add_child(f)
		var mates := []
		for i in [0, 0, 0, 1, 1, 2][r.randi() % 6]:
			mates.append([_one(r), 0.15 + 0.9 * float(i), 0.72 if i == 0 else 0.1])
		_walkers.append([f, pts, r.randf() * _length(pts), 1.0 if r.randf() < 0.5 else -1.0, r.randf_range(1.1, 1.55), side, mates])
		out += 1 + mates.size()
	_standing_about(r)
	for i in 24:                       # and people strolling about the Rynek
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup("today_w" if i % 2 == 0 else "today", 500 + i * 37)
		f.hold("")
		add_child(f)
		var p := _on_square(r)
		f.position = Vector3(p.x, town.height(p.x, p.y), p.y)
		if i % 2 == 0:                     # (every other one with a giant pieróg: pierogi.gd)
			f.snack()
		_strollers.append([f, _on_square(r, p), r.randf_range(0.9, 1.35), 0.0])


## Somewhere on the Rynek, not in the column's fence
func _on_square(r: RandomNumberGenerator, from := Vector2.INF) -> Vector2:
	for tries_ in 400:
		var p := Vector2(r.randf_range(-30, 34), r.randf_range(-12, 52))
		if town.Rynek.is_open(p, 0) and town.pixel(3, p.x, p.y).r < 0.02 and (from == Vector2.INF or _clear(from, p)):
			return p
	return Vector2(14, 48) if from == Vector2.INF else from


## Nothing in the way between the two (the column, the seats, the trees, the umbrellas)
func _clear(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 0.8) + 1
	for i in range(2, n):
		if not town.Rynek.is_open(a.lerp(b, float(i) / n), 0):
			return false
	return true


func _length(p: PackedVector2Array) -> float:
	var l := 0.0
	for i in p.size() - 1:
		l += p[i].distance_to(p[i + 1])
	return l


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var me := Vector2(cam.global_position.x, cam.global_position.z)
	if me.distance_to(Vector2(2, 20)) < 220.0:
		var r := RandomNumberGenerator.new()
		r.randomize()
		for s: Array in _strollers:
			var f: Node3D = s[0]
			var at := f_pos(f)
			if float(s[3]) > 0.0:                          # stopped to look at something
				s[3] = float(s[3]) - dt
				f.pace = 0.0
				continue
			var to: Vector2 = s[1]
			if at.distance_to(to) < 0.6:
				s[1] = _on_square(r, at)
				s[3] = r.randf_range(0.0, 6.0)
				continue
			var d := (to - at).normalized()
			at += d * float(s[2]) * dt
			f.global_position = Vector3(at.x, town.height(at.x, at.y), at.y)
			f.rotation.y = lerp_angle(f.rotation.y, atan2(-d.x, -d.y), minf(1.0, dt * 5.0))
			f.pace = float(s[2])
	for w: Array in _walkers:
		var f: Node3D = w[0]
		var pts: PackedVector2Array = w[1]
		var near_ := me.distance_to(pts[0]) < 260.0 or me.distance_to(pts[pts.size() - 1]) < 260.0 or me.distance_to(f_pos(f)) < 160.0
		_show_one(f, near_)
		for m: Array in w[6]:
			_show_one(m[0], near_)
		if not near_:
			continue
		var total := _length(pts)
		w[2] = float(w[2]) + float(w[3]) * float(w[4]) * dt
		if float(w[2]) > total or float(w[2]) < 0.0:          # at the end of the street: turn round
			w[3] = -float(w[3])
			w[2] = clampf(float(w[2]), 0.0, total)
		var at := float(w[2])
		var i := 0
		while i < pts.size() - 2 and at > pts[i].distance_to(pts[i + 1]):
			at -= pts[i].distance_to(pts[i + 1])
			i += 1
		var a := pts[i]
		var b := pts[i + 1]
		var d := (b - a).normalized()
		var p := a.lerp(b, clampf(at / maxf(a.distance_to(b), 0.01), 0.0, 1.0)) + d.orthogonal() * float(w[5])
		var y: float = town.height(p.x, p.y)
		if town.pixel(3, p.x, p.y).r > 0.05:                    # a house in the way: through the middle of the street instead
			p -= d.orthogonal() * float(w[5]) * 0.6
		f.global_position = Vector3(p.x, y, p.y)
		var go := d * float(w[3])
		f.rotation.y = lerp_angle(f.rotation.y, atan2(-go.x, -go.y), minf(1.0, dt * 6.0))
		f.pace = float(w[4])
		for m: Array in w[6]:                                    # beside them, on the side away from the houses, or a step behind
			var o: Node3D = m[0]
			var q := p - go * float(m[1]) - d.orthogonal() * signf(float(w[5])) * float(m[2])
			o.global_position = Vector3(q.x, town.height(q.x, q.y), q.y)
			o.rotation.y = f.rotation.y
			o.pace = f.pace
	_talk_t += dt
	for c: Array in _circles:
		var near_ := me.distance_to(c[0]) < 130.0
		var who: Array = c[1]
		for i in who.size():
			_show_one(who[i], near_)
			if near_ and c[2]:                                    # one after another they've something to say
				who[i].state = "talk" if int(_talk_t / 4.0 + absf((c[0] as Vector2).x)) % who.size() == i else ""


var _talk_t := 0.0


func f_pos(f: Node3D) -> Vector2:
	return Vector2(f.global_position.x, f.global_position.z)


# ------------------------------------------------------------------ cars
## Rings along the car from nose to tail: [z, half width, bottom, waist, top]
const BODIES := [
	{"rings": [[-1.98, 0.70, 0.34, 0.50, 0.60], [-1.86, 0.82, 0.22, 0.58, 0.72], [-0.95, 0.86, 0.20, 0.66, 0.92], [1.55, 0.86, 0.20, 0.70, 0.96], [1.86, 0.82, 0.26, 0.68, 0.93], [1.95, 0.72, 0.36, 0.60, 0.86]],
		"cab": [-1.02, -0.30, 1.42, 1.84], "tall": 1.46, "wheels": [-1.24, 1.22]},
	{"rings": [[-2.28, 0.72, 0.34, 0.50, 0.58], [-2.14, 0.84, 0.22, 0.58, 0.70], [-1.05, 0.88, 0.20, 0.66, 0.90], [1.75, 0.88, 0.20, 0.70, 0.96], [2.18, 0.84, 0.26, 0.68, 0.94], [2.28, 0.74, 0.36, 0.60, 0.86]],
		"cab": [-1.12, -0.36, 1.72, 2.14], "tall": 1.47, "wheels": [-1.38, 1.36]},
	{"rings": [[-2.55, 0.80, 0.36, 0.60, 0.80], [-2.42, 0.94, 0.24, 0.70, 0.98], [-1.75, 0.97, 0.22, 0.80, 1.18], [2.35, 0.97, 0.24, 0.90, 1.22], [2.48, 0.95, 0.30, 0.90, 1.22], [2.52, 0.92, 0.36, 0.80, 1.20]],
		"cab": [-1.85, -1.15, 2.40, 2.50], "tall": 2.02, "wheels": [-1.60, 1.50], "van": true},
]


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st


func _plate() -> StandardMaterial3D:
	var im := Image.create(104, 23, false, Image.FORMAT_RGB8)
	im.fill(Color(0.92, 0.92, 0.90))
	im.fill_rect(Rect2i(0, 0, 9, 23), Color(0.05, 0.16, 0.55))
	var x := 14
	for ch in "SRC 1241":
		if ch == " ":
			x += 7
			continue
		var rows: PackedStringArray = GLYPHS[ch].split(" ")
		for j in 5:
			for i in 4:
				if rows[j][i] == "1":
					im.fill_rect(Rect2i(x + i * 2, 4 + j * 3, 2, 3), Color(0.03, 0.03, 0.03))
		x += 11
	im.generate_mipmaps()
	var m: StandardMaterial3D = town._paintbox(Color.WHITE, 0.4)
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Every parked car: kind, where, colour, where it's drawn, its bumpers ("node" once somebody has driven it)
var parked: Array[Dictionary] = []
var _meshes: Array[Mesh] = []


func _cars() -> void:
	var spots := [[] as Array[Transform3D], [] as Array[Transform3D], [] as Array[Transform3D]]
	var cols := [PackedColorArray(), PackedColorArray(), PackedColorArray()]
	var mine := [[], [], []]
	var body := StaticBody3D.new()          # (filled before it goes into the world: one shape at a time in it is very slow)
	for c in town.head["cars"]:
		if town.new_rynek() and preload("res://scripts/fronts.gd").here(c[0], c[1], 2.6) or town.built_since(c[0], c[1], 2.6) or (not town.fresh.is_empty() and preload("res://scripts/yards.gd").taken(town, c[0], c[1])):          # (a house stands there now, or it's somebody's football pitch)
			continue
		var k := int(c[3])
		var turn := Basis(Vector3.UP, c[2])
		var fwd := turn * Vector3(0, 0, -1.3)
		var side := turn * Vector3(0.75, 0, 0)
		var y0: float = town.height(c[0] - fwd.x, c[1] - fwd.z)
		var y1: float = town.height(c[0] + fwd.x, c[1] + fwd.z)
		var ys: float = town.height(c[0] + side.x, c[1] + side.z) - town.height(c[0] - side.x, c[1] - side.z)
		var z := -Vector3(fwd.x * 2.0, y1 - y0, fwd.z * 2.0).normalized()
		var x := Vector3(side.x * 2.0, ys, side.z * 2.0).normalized()
		var up := z.cross(x).normalized()
		var t := Transform3D(Basis(up.cross(z).normalized(), up, z), Vector3(c[0], (y0 + y1) * 0.5 + 0.02, c[1]))
		spots[k].append(t)
		var h := absi(hash(Vector2(c[0], c[1])))
		var col: Color = PAINT[0] if k == 2 and h % 3 > 0 else PAINT[h % PAINT.size()]
		cols[k].append(col)
		var shapes := _bumpers(k, t)
		for q in shapes:
			body.add_child(q)
		mine[k].append(parked.size())
		parked.append({"k": k, "t": t, "col": col, "shapes": shapes})
	add_child(body)
	var plate := _plate()
	for k in 3:
		_meshes.append(Cars.mesh(k, plate))
		var where: Array = []
		_mine(func() -> void: where.append_array(town._many(_meshes[k], spots[k], 60.0, 420.0, cols[k], true)))
		for j in mine[k].size():
			parked[mine[k][j]]["drawn"] = where[j]


func _bumpers(k: int, t: Transform3D) -> Array[CollisionShape3D]:
	var out: Array[CollisionShape3D] = []
	var low := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	var l: float = -BODIES[k]["rings"][0][0] * 2.0
	bx.size = Vector3(1.75, 0.95 if k < 2 else 2.0, l)
	low.shape = bx
	low.transform = t.translated_local(Vector3(0, bx.size.y * 0.5, 0))
	out.append(low)
	if k < 2:
		var top := CollisionShape3D.new()
		var bt := BoxShape3D.new()
		bt.size = Vector3(1.4, 0.5, l * 0.52)
		top.shape = bt
		top.transform = t.translated_local(Vector3(0, 1.2, l * 0.09))
		out.append(top)
	return out


## The car you could get into from here (3 m), or -1
func near_car(p: Vector3) -> int:
	var best := -1
	var far := 3.2
	for i in parked.size():
		var d: float = (parked[i]["t"] as Transform3D).origin.distance_to(p)
		if d < far and not parked[i].get("taken", false):
			far = d
			best = i
	return best


## Somebody's driving it: it's no longer where it was
func take(i: int) -> void:
	var p: Dictionary = parked[i]
	p["taken"] = true
	for q: CollisionShape3D in p["shapes"]:
		q.disabled = true
	if p.has("node"):
		p["node"].visible = false
	else:
		var d: Array = p["drawn"]
		(d[0] as MultiMeshInstance3D).multimesh.set_instance_transform(d[1], Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3.ZERO))


## Parked again, wherever they left it (from now on it's a car of its own, not one of the many)
func leave(i: int, t: Transform3D) -> void:
	var p: Dictionary = parked[i]
	p["taken"] = false
	p["t"] = t
	if not p.has("node"):
		var n := car_model(i, false)
		add_child(n)
		p["node"] = n
		var body := StaticBody3D.new()
		var shapes := _bumpers(p["k"], Transform3D())
		for q in shapes:
			body.add_child(q)
		n.add_child(body)
		p["shapes"] = shapes
	(p["node"] as Node3D).global_transform = t
	p["node"].visible = true
	for q: CollisionShape3D in p["shapes"]:
		q.disabled = false


## One car on its own, in its own colour. seat: as seen from the driver's seat (a little lower, so the bonnet shows)
func car_model(i: int, seat: bool) -> Node3D:
	var p: Dictionary = parked[i]
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[p["k"]]
	var m: ShaderMaterial = Cars.paint().duplicate()
	m.set_shader_parameter("tint", Vector3(p["col"].r, p["col"].g, p["col"].b))
	mi.set_surface_override_material(0, m)
	if seat:                               # from the driver's seat the glass is glass
		m.set_shader_parameter("hole", Vector2(float(Cars.SHAPE[p["k"]]["cab"][0]) + 0.13, float(Cars.SHAPE[p["k"]]["ribs"][4][1]) * 0.90))
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.55, 0.62, 0.66, 0.12)
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.roughness = 0.05
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.set_surface_override_material(1, g)
		mi.add_child(Cars.inside(p["k"], preload("res://scripts/walker.gd").RIDES["car"]["eye"]))
	return mi


## Whatever `make` adds to the town is moved under this node
func _mine(make: Callable) -> void:
	var before: int = town.get_child_count()
	make.call()
	for i in range(town.get_child_count() - 1, before - 1, -1):
		var c: Node = town.get_child(i)
		if c != self:
			c.reparent(self, false)


# ------------------------------------------------------------------ paint on the roads
func _paint_lines() -> void:
	var tiles := {}
	var put := func(a: Vector2, b: Vector2, w: float) -> void:
		var k := Vector2i(floori(a.x / 160.0), floori(a.y / 160.0))
		if not tiles.has(k):
			tiles[k] = _st()
		var s := (b - a).normalized().orthogonal() * w * 0.5
		var n := maxi(1, int(a.distance_to(b) / 1.5))
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			var v := []
			for t: Vector2 in [p - s, q - s, q + s, p + s]:
				v.append(Vector3(t.x, town.height(t.x, t.y) + 0.03, t.y))
			town._quad(tiles[k], v[0], v[1], v[2], v[3])
	for z in town.head["zebras"]:
		var along := Vector2(sin(z[2]), cos(z[2]))
		var over := along.orthogonal()
		var n := int(z[3] / 1.0)
		for i in n:
			var c := Vector2(z[0], z[1]) + over * (i - (n - 1) * 0.5) * 1.0
			put.call(c - along * 1.9, c + along * 1.9, 0.5)
	var near_zebra := func(p: Vector2) -> bool:
		for z in town.head["zebras"]:
			if p.distance_squared_to(Vector2(z[0], z[1])) < 36.0:
				return true
		return false
	for line in town.head["dashes"]:
		var left := 6.0
		for i in line.size() - 1:
			var a := Vector2(line[i][0], line[i][1])
			var b := Vector2(line[i + 1][0], line[i + 1][1])
			var d := a.distance_to(b)
			var t := left
			while t + 2.0 < d:
				var p := a.lerp(b, t / d)
				if town.height(p.x, p.y) > town.river + 3.2 and not near_zebra.call(p) and maxf(absf(p.x), absf(p.y)) < town.half - 5.0:
					put.call(p, a.lerp(b, (t + 2.0) / d), 0.13)
				t += 6.0
			left = maxf(0.0, t - d)
	var white: StandardMaterial3D = town._paintbox(Color(0.72, 0.72, 0.70), 0.75)
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in tiles:
		tiles[k].generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = tiles[k].commit()
		mi.mesh.surface_set_material(0, white)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 330.0
		add_child(mi)


# ------------------------------------------------------------------ signs
func _pole(st: SurfaceTool, tall: float) -> void:
	town._bar(st, Vector3(0, -0.3, 0), Vector3(0, tall, 0), 0.03)


func _crossing_signs() -> void:
	# the blue square with a white triangle and someone walking, the same all over Poland
	var im := Image.create(64, 64, false, Image.FORMAT_RGB8)
	im.fill(Color(0.03, 0.20, 0.56))
	for y in range(10, 54):
		var w := int((y - 10) * 0.56)
		im.fill_rect(Rect2i(32 - w, y, w * 2 + 1, 1), Color(0.93, 0.93, 0.92))
	var black := Color(0.03, 0.03, 0.03)
	im.fill_rect(Rect2i(30, 24, 5, 5), black)
	for i in 10:
		im.fill_rect(Rect2i(30, 29 + i, 4, 1), black)
		im.fill_rect(Rect2i(30 - i / 2, 39 + i, 3, 1), black)
		im.fill_rect(Rect2i(32 + i / 2, 39 + i, 3, 1), black)
		im.fill_rect(Rect2i(32 + i - 5, 32 + absi(i - 5) / 2, 1, 2), black)
	im.generate_mipmaps()
	var face: StandardMaterial3D = town._paintbox(Color.WHITE, 0.4)
	face.albedo_texture = ImageTexture.create_from_image(im)
	var st := _st()
	_pole(st, 2.75)
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _steel)
	var plate := QuadMesh.new()
	plate.size = Vector2(0.62, 0.62)
	plate.material = face
	var back := QuadMesh.new()
	back.size = Vector2(0.62, 0.62)
	back.material = _steel
	var poles: Array[Transform3D] = []
	var fronts: Array[Transform3D] = []
	var backs: Array[Transform3D] = []
	for z in town.head["zebras"]:
		var along := Vector3(sin(z[2]), 0, cos(z[2]))
		var over := Vector3(along.z, 0, -along.x)
		for s: float in [1.0, -1.0]:
			var p: Vector3 = Vector3(z[0], 0, z[1]) - over * s * (z[3] * 0.5 + 0.8) - along * s * 2.2
			p.y = town.height(p.x, p.z)
			if town.paint(0, 0, p.x, p.z) > 0.3 or town.paint(3, 0, p.x, p.z) > 0.0:
				continue
			var turn := Basis.looking_at(along * s, Vector3.UP)
			poles.append(Transform3D(turn, p))
			fronts.append(Transform3D(turn, p + Vector3.UP * 2.42 - along * s * 0.04))
			backs.append(Transform3D(turn.rotated(Vector3.UP, PI), p + Vector3.UP * 2.42 - along * s * 0.035))
	_mine(func() -> void:
		town._many(mesh, poles, 160.0, 160.0)
		town._many(plate, fronts, 160.0, 160.0)
		town._many(back, backs, 160.0, 160.0))


func _words(text: String, at: Vector3, turn: float, size: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = size / 64.0
	l.outline_size = 0
	l.modulate = col
	l.shaded = true
	l.double_sided = false
	l.position = at
	l.rotation.y = turn
	l.visibility_range_end = 60.0
	add_child(l)


## The two streets that meet, on a post at the corner
func _corners() -> void:
	var st := _st()
	_pole(st, 3.0)
	st.generate_normals()
	var pole := st.commit()
	pole.surface_set_material(0, _steel)
	var plate := BoxMesh.new()
	plate.size = Vector3(1, 0.26, 0.03)
	plate.material = town._paintbox(Color(0.035, 0.13, 0.42), 0.45)
	var poles: Array[Transform3D] = []
	var plates: Array[Transform3D] = []
	for c in town.head["corners"]:
		var p := Vector3(c[0], town.height(c[0], c[1]), c[1])
		poles.append(Transform3D(Basis(), p))
		for i in c[2].size():
			var text: String = c[2][i][0]
			var turn: float = c[2][i][1] + PI / 2
			var w := 0.24 + text.length() * 0.092
			var o: Vector3 = p + Vector3.UP * (2.86 - float(i) * 0.3)
			plates.append(Transform3D(Basis(Vector3.UP, turn) * Basis().scaled(Vector3(w, 1, 1)), o))
			for s in 2:
				_words(text, o + Vector3(sin(turn + PI * s), 0, cos(turn + PI * s)) * 0.022, turn + PI * s, 0.19, Color(0.93, 0.93, 0.92))
	_mine(func() -> void:
		town._many(pole, poles, 160.0, 170.0)
		town._many(plate, plates, 160.0, 170.0))


## Glass shelters with the names the stops really have
func _stops() -> void:
	var frame := _st()
	for x: float in [-1.7, 0.0, 1.7]:
		town._bar(frame, Vector3(x, -0.2, -0.65), Vector3(x, 2.35, -0.65), 0.035)
	for x: float in [-1.7, 1.7]:
		town._bar(frame, Vector3(x, -0.2, 0.55), Vector3(x, 2.35, 0.55), 0.035)
	town._bar(frame, Vector3(-1.85, 2.38, -0.05), Vector3(1.85, 2.38, -0.05), 0.045)
	for z: float in [-0.8, 0.75]:
		town._bar(frame, Vector3(-1.85, 2.38, z), Vector3(1.85, 2.38, z), 0.05)
	for z: float in [-0.45, -0.32, -0.19]:
		town._bar(frame, Vector3(-1.4, 0.48, z), Vector3(0.9, 0.48, z), 0.04)
	town._bar(frame, Vector3(2.6, -0.3, 0.6), Vector3(2.6, 2.9, 0.6), 0.035)
	frame.generate_normals()
	var mesh := frame.commit()
	mesh.surface_set_material(0, town._paintbox(Color(0.10, 0.22, 0.17), 0.45, 0.3))
	var pane := _st()
	town._quad(pane, Vector3(-1.7, 0.25, -0.65), Vector3(1.7, 0.25, -0.65), Vector3(1.7, 2.2, -0.65), Vector3(-1.7, 2.2, -0.65))
	for x: float in [-1.7, 1.7]:
		town._quad(pane, Vector3(x, 0.25, -0.62), Vector3(x, 0.25, 0.5), Vector3(x, 2.2, 0.5), Vector3(x, 2.2, -0.62))
	town._quad(pane, Vector3(-1.85, 2.42, -0.8), Vector3(1.85, 2.42, -0.8), Vector3(1.85, 2.42, 0.75), Vector3(-1.85, 2.42, 0.75))
	pane.generate_normals()
	mesh = pane.commit(mesh)
	var glass: StandardMaterial3D = town._paintbox(Color(0.55, 0.64, 0.66, 0.28), 0.06)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(1, glass)
	var sign_ := _st()
	town._quad(sign_, Vector3(2.32, 2.3, 0.64), Vector3(2.88, 2.3, 0.64), Vector3(2.88, 2.86, 0.64), Vector3(2.32, 2.86, 0.64))
	town._quad(sign_, Vector3(-1.5, 2.44, 0.80), Vector3(1.5, 2.44, 0.80), Vector3(1.5, 2.72, 0.80), Vector3(-1.5, 2.72, 0.80))
	sign_.generate_normals()
	mesh = sign_.commit(mesh)
	var blue: StandardMaterial3D = town._paintbox(Color(0.03, 0.17, 0.50), 0.45)
	blue.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(2, blue)
	var spots: Array[Transform3D] = []
	var body := StaticBody3D.new()
	for s in town.head["stops"]:
		var t := Transform3D(Basis(Vector3.UP, s[3]), Vector3(s[1], town.height(s[1], s[2]), s[2]))
		spots.append(t)
		_words(s[0], t * Vector3(0, 2.58, 0.82), s[3], minf(0.2, 5.2 / maxf(1.0, s[0].length())), Color(0.95, 0.95, 0.94))
		_words("BUS", t * Vector3(2.6, 2.58, 0.66), s[3], 0.24, Color(0.95, 0.95, 0.94))
		for w: Array in [[Vector3(0, 1.1, -0.65), Vector3(3.4, 2.4, 0.08)], [Vector3(-1.7, 1.1, 0), Vector3(0.08, 2.4, 1.2)], [Vector3(1.7, 1.1, 0), Vector3(0.08, 2.4, 1.2)]]:
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = w[1]
			cs.shape = bx
			cs.transform = t.translated_local(w[0])
			body.add_child(cs)
	add_child(body)
	_mine(func() -> void: town._many(mesh, spots, 200.0, 260.0))
