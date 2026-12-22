extends Node3D
## Things of today in the streets: parked cars, zebra crossings and their signs, dashes down the main roads,
## the real street names on posts, and the real bus stops. Everything hangs under this one node, so a level
## set in another age only has to leave it out.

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
	if town.year == 0:                  # (at war, nobody's out for a walk)
		_people()


# ------------------------------------------------------------------ people out walking
var _strollers := []              # [figure, where to, how fast, standing still for]
var _walkers := []                # [figure, the line it walks, where along it, which way, how fast, which side]


## About seventy people on the pavements, walking up and down the real streets. Only this computer's: decoration.
func _people() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1989
	var names: Array = town.head["streets"].keys()
	var tries := 0
	while _walkers.size() < 72 and tries < 900:
		tries += 1
		var line: Array = town.head["streets"][names[r.randi() % names.size()]].pick_random()
		var mid: Array = line[line.size() / 2]
		if Vector2(mid[0], mid[1]).length() > 650.0 or line.size() < 2:
			continue
		var pts := PackedVector2Array()
		for q in line:
			pts.append(Vector2(q[0], q[1]))
		var side := 4.6 if r.randf() < 0.5 else -4.6
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup("today_w" if r.randf() < 0.5 else "today", r.randi() % 997)
		f.hold("")
		add_child(f)
		_walkers.append([f, pts, r.randf() * _length(pts), 1.0 if r.randf() < 0.5 else -1.0, r.randf_range(1.1, 1.55), side])
	for i in 20:                       # and people strolling about the Rynek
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
		f.visible = near_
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


func _car_mesh(b: Dictionary) -> ArrayMesh:
	var body := _st()
	var dark := _st()
	var lamp := _st()
	var red := _st()
	var alloy := _st()
	var rings: Array = b["rings"]
	var loops := []
	for r in rings:
		var w: float = r[1]
		loops.append([Vector3(-w * 0.94, r[2], r[0]), Vector3(-w, r[3], r[0]), Vector3(-w * 0.93, r[4], r[0]), Vector3(w * 0.93, r[4], r[0]), Vector3(w, r[3], r[0]), Vector3(w * 0.94, r[2], r[0])])
	for i in loops.size() - 1:
		for k in 5:
			town._quad(body, loops[i][k], loops[i + 1][k], loops[i + 1][k + 1], loops[i][k + 1])
	for e: Array in [loops[0], loops[-1]]:
		town._quad(body, e[0], e[1], e[4], e[5])
		town._quad(body, e[1], e[2], e[3], e[4])
	# the cabin: glass all round, a roof and pillars in the body's colour
	var c: Array = b["cab"]
	var y0: float = rings[2][4] - 0.02
	var y1: float = b["tall"]
	var w0: float = rings[2][1] * 0.92
	var w1: float = w0 * (0.93 if b.has("van") else 0.78)
	var lo := [Vector3(-w0, y0, c[0]), Vector3(w0, y0, c[0]), Vector3(w0, y0, c[3]), Vector3(-w0, y0, c[3])]
	var hi := [Vector3(-w1, y1, c[1]), Vector3(w1, y1, c[1]), Vector3(w1, y1, c[2]), Vector3(-w1, y1, c[2])]
	for i in 4:
		var side: SurfaceTool = body if b.has("van") and i > 0 else dark
		town._quad(side, lo[i], lo[(i + 1) % 4], hi[(i + 1) % 4], hi[i])
		town._bar(body, lo[i], hi[i], 0.035)
	if b.has("van"):
		for s: float in [-1.0, 1.0]:
			town._quad(dark, Vector3(s * (w0 + 0.012), y0 + 0.02, c[0] + 0.25), Vector3(s * (w0 + 0.012), y0 + 0.02, -0.55), Vector3(s * (w1 + 0.02), y1 - 0.22, -0.55), Vector3(s * (w1 + 0.02), y1 - 0.22, c[1] + 0.02))
	var up := Vector3.UP * 0.055
	town._quad(body, hi[0] + up, hi[1] + up, hi[2] + up, hi[3] + up)
	for i in 4:
		town._quad(body, hi[i], hi[(i + 1) % 4], hi[(i + 1) % 4] + up, hi[i] + up)
	for s: float in [-1.0, 1.0]:
		if not b.has("van"):
			town._bar(body, Vector3(s * w0, y0, lerpf(c[0], c[3], 0.50)), Vector3(s * w1, y1, lerpf(c[1], c[2], 0.46)), 0.04)
		town._bar(dark, Vector3(s * (w0 + 0.02), y0 + 0.04, c[0] + 0.28), Vector3(s * (w0 + 0.20), y0 + 0.10, c[0] + 0.30), 0.06)        # mirrors
		for z: float in b["wheels"]:
			_wheel(dark, alloy, Vector3(s * rings[2][1], 0.31, z), s)
	# lights and number plates (SRC is Racibórz)
	var f: Array = rings[1]
	var t: Array = rings[-2]
	for s: float in [-1.0, 1.0]:
		town._quad(lamp, Vector3(s * f[1] * 0.98, 0.52, f[0] - 0.015), Vector3(s * f[1] * 0.52, 0.50, rings[0][0] - 0.01), Vector3(s * f[1] * 0.52, 0.62, rings[0][0] + 0.02), Vector3(s * f[1] * 0.98, 0.68, f[0] - 0.005))
		town._quad(red, Vector3(s * t[1] * 0.99, 0.62, t[0] + 0.03), Vector3(s * t[1] * 0.70, 0.62, rings[-1][0] + 0.01), Vector3(s * t[1] * 0.70, 0.82, rings[-1][0] + 0.01), Vector3(s * t[1] * 0.99, 0.84, t[0] + 0.03))
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.metallic = 0.25
	paint.roughness = 0.32
	paint.clearcoat_enabled = true
	paint.clearcoat = 0.6
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var glass: StandardMaterial3D = town._paintbox(Color(0.018, 0.021, 0.024), 0.12)
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	var white: StandardMaterial3D = town._paintbox(Color(0.72, 0.74, 0.75), 0.55)          # (shiny ones caught the sun like a torch)
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tail: StandardMaterial3D = town._paintbox(Color(0.42, 0.02, 0.02), 0.2)
	tail.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh: ArrayMesh = null
	for q: Array in [[body, paint], [dark, glass], [lamp, white], [red, tail], [alloy, _steel]]:
		q[0].generate_normals()
		mesh = q[0].commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, q[1])
	var plate := _st()
	for e: Array in [[rings[0][0] - 0.02, -1.0, 0.43], [rings[-1][0] + 0.02, 1.0, 0.52]]:
		var x: float = 0.26 * e[1]
		var v := [Vector3(-x, e[2], e[0]), Vector3(x, e[2], e[0]), Vector3(x, e[2] + 0.115, e[0]), Vector3(-x, e[2] + 0.115, e[0])]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for i in [0, 1, 2, 0, 2, 3]:
			plate.set_uv(uv[i])
			plate.add_vertex(v[i])
	plate.generate_normals()
	mesh = plate.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, _plate())
	return mesh


func _wheel(dark: SurfaceTool, hub: SurfaceTool, o: Vector3, s: float) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		var p := Vector3(0, sin(a), cos(a))
		var q := Vector3(0, sin(b), cos(b))
		var out := Vector3(s * 0.025, 0, 0)
		var back := Vector3(-s * 0.2, 0, 0)
		var arch := Vector3(s * 0.008, 0.02, 0)
		for t in [o + arch, o + arch + p * 0.37, o + arch + q * 0.37, o + out, o + out + p * 0.31, o + out + q * 0.31]:
			dark.add_vertex(Vector3(t.x, maxf(t.y, 0.0), t.z))
		town._quad(dark, o + out + p * 0.31, o + out + q * 0.31, o + back + q * 0.31, o + back + p * 0.31)
		for t in [o + out * 1.3, o + out * 1.3 + p * 0.19, o + out * 1.3 + q * 0.19]:
			hub.add_vertex(t)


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
	for k in 3:
		_meshes.append(_car_mesh(BODIES[k]))
		var where: Array = []
		_mine(func() -> void: where.append_array(town._many(_meshes[k], spots[k], 120.0, 420.0, cols[k])))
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
	var m: StandardMaterial3D = mi.mesh.surface_get_material(0).duplicate()
	m.vertex_color_use_as_albedo = false
	m.albedo_color = p["col"]
	mi.set_surface_override_material(0, m)
	if seat:                               # from the driver's seat the glass is glass
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.55, 0.62, 0.66, 0.12)
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.roughness = 0.05
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.set_surface_override_material(1, g)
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
