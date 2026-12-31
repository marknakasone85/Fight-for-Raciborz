extends Node3D
## Racibórz in January 1241, on top of the houses from data/1241.bin: palisades and gate towers, the castle's gate,
## market stalls, fires, smoke, falling snow, and the time of day. Lives at /root/Town/OldTown.

const Soft := preload("res://scripts/soft.gd")
const Look := preload("res://scripts/battle/look.gd")
const LOG := Color(0.40, 0.30, 0.21)
const PLANK := Color(0.46, 0.36, 0.25)
const DARK := Color(0.10, 0.08, 0.07)

## sky colours, light and fog for each part of the day; hour() glides from one to the next
const HOURS := {
	"day": {"zenith": Color(0.36, 0.50, 0.72), "horizon": Color(0.80, 0.84, 0.90), "haze": Color(0.84, 0.87, 0.92), "sky": 1.0, "ambient": 0.80, "sun": 1.9, "sun_col": Color(1.0, 0.92, 0.84), "elev": 17.0, "az": 128.0, "fog": 0.0011, "night": 0.0, "fire": 0.7},
	"dusk": {"zenith": Color(0.16, 0.22, 0.42), "horizon": Color(0.74, 0.56, 0.50), "haze": Color(0.50, 0.48, 0.56), "sky": 0.55, "ambient": 0.85, "sun": 0.9, "sun_col": Color(1.0, 0.62, 0.40), "elev": 5.0, "az": 62.0, "fog": 0.0020, "night": 0.7, "fire": 1.6},
	"night": {"zenith": Color(0.030, 0.045, 0.11), "horizon": Color(0.09, 0.12, 0.21), "haze": Color(0.075, 0.095, 0.16), "sky": 0.34, "ambient": 1.75, "sun": 0.52, "sun_col": Color(0.60, 0.72, 1.0), "elev": 42.0, "az": 200.0, "fog": 0.0024, "night": 1.0, "fire": 2.4},
	"dawn": {"zenith": Color(0.24, 0.36, 0.62), "horizon": Color(1.0, 0.70, 0.44), "haze": Color(0.86, 0.66, 0.54), "sky": 0.80, "ambient": 0.80, "sun": 1.7, "sun_col": Color(1.0, 0.72, 0.46), "elev": 8.0, "az": -62.0, "fog": 0.0015, "night": 0.25, "fire": 1.0},
}

var town: Node3D
var st := SurfaceTool.new()
var gate_shut := 0.0               # 0 open .. 1 shut
var gate_broken := false
var blocks: Array = []            # [x, z, how wide]: things to walk round (scripts/paths.gd)
var fire_nodes: Array[Node3D] = []
var _fires: Array[OmniLight3D] = []
var _now := {}
var _glide: Tween
var _leaves: Array[Node3D] = []
var _gate_body: StaticBody3D
var _snow: CPUParticles3D


func build() -> void:
	_begin()
	_palisades()
	_gate_towers()
	_bridge_posts()
	_stalls()
	_castle_yard()
	_finish()
	banner(ground(123.0, -423.6) + Vector3.UP * 0.0, 7.4)
	banner(ground(58.0, -396.0), 6.0)
	_castle_gate()
	for f: Array in [[-3.0, 30.0, 0], [24.0, 12.0, 0], [-31.0, 31.5, 0], [-32.0, 6.0, 1], [40.0, -8.0, 1], [181.0, -262.0, 1], [194.0, -266.0, 1], [196.5, -346.0, 1], [210.0, -346.0, 1],
			[85.5, -418.9, 2], [101.0, -416.2, 2], [126.0, -411.5, 1], [126.0, -426.5, 1], [106.0, -409.0, 1], [100.0, -428.0, 1], [66.0, -402.0, 0], [52.0, -424.0, 1], [73.0, -424.0, 1], [160.0, -430.0, 1], [80.0, -204.0, 1], [92.0, -192.0, 1]]:
		_fire(Vector3(f[0], town.floor_at(f[0], f[1]), f[1]), f[2] == 0, 0.45 if f[2] == 2 else 1.0)
	_smoke()
	_snowfall()
	blocks.append([-1.0, 3.5, 1.6])
	for i in 21:                        # the castle's own walls, built by hand in landmarks.gd: the old wall and the gatehouse
		blocks.append([90.3, -413.0 + i * 1.5, 0.75])
		blocks.append([19.5, -412.0 + i * 1.9, 0.75])
	for i in 14:
		blocks.append([83.6 + i * 1.5, -420.9, 0.7])
		blocks.append([83.6 + i * 1.5, -414.0, 0.7])
	set_hour(Settings.arg("hour", "day"))


# ------------------------------------------------------------------ building blocks (as in landmarks.gd)
func _begin() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)


const Marks_ := preload("res://scripts/landmarks.gd")
func _finish(collide := true) -> MeshInstance3D:
	st.generate_normals()
	var m := Marks_.built()
	var mesh := st.commit()
	mesh.surface_set_material(0, m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	if collide:                         # solid from both sides
		var sh := mesh.create_trimesh_shape()
		sh.backface_collision = true
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
	st.clear()
	_begin()
	return mi


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p in [a, b, c, a, c, d]:
		st.add_vertex(p)


func box(o: Vector3, x: Vector3, z: Vector3, size: Vector3, col: Color) -> void:
	st.set_color(col)
	var a := x * size.x * 0.5
	var b := z * size.z * 0.5
	var u := Vector3.UP * size.y
	var soft := Soft.box(o, a, b, u, 0.07)
	if not soft.is_empty():
		for p in soft:
			st.add_vertex(p)
		return
	var c := [o - a - b, o + a - b, o + a + b, o - a + b]
	quad(c[0] + u, c[1] + u, c[2] + u, c[3] + u)
	quad(c[3], c[2], c[1], c[0])
	for i in 4:
		quad(c[i], c[(i + 1) % 4], c[(i + 1) % 4] + u, c[i] + u)


func beam(a: Vector3, b: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	town._bar(st, a, b, r)


func ground(x: float, z: float) -> Vector3:
	return Vector3(x, town.floor_at(x, z), z)


# ------------------------------------------------------------------ walls of logs
func _palisades() -> void:
	var post := SurfaceTool.new()
	post.begin(Mesh.PRIMITIVE_TRIANGLES)
	post.set_smooth_group(0)
	for i in 7:
		var a := Vector3(cos(TAU * i / 7.0), 0, sin(TAU * i / 7.0)) * 0.17
		var b := Vector3(cos(TAU * (i + 1) / 7.0), 0, sin(TAU * (i + 1) / 7.0)) * 0.17
		town._quad(post, a - Vector3.UP * 1.0, b - Vector3.UP * 1.0, b + Vector3.UP * 0.86, a + Vector3.UP * 0.86)
		for p in [a + Vector3.UP * 0.86, b + Vector3.UP * 0.86, Vector3.UP]:
			post.add_vertex(p)
	post.generate_normals()
	var mesh := post.commit()
	var wood: StandardMaterial3D = town._paintbox(Color.WHITE, 0.95)
	wood.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0, wood)
	var spots: Array[Transform3D] = []
	var cols := PackedColorArray()
	var body := StaticBody3D.new()
	for w in town.old["pale"]:
		var a := Vector3(w[0], 0, w[1])
		var b := Vector3(w[2], 0, w[3])
		var n := maxi(1, int(a.distance_to(b) / 0.33))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			p.y = town.height(p.x, p.z)
			var h := absi(hash(p))
			spots.append(Transform3D(Basis(Vector3.UP, h % 7).scaled(Vector3(1, float(w[4]) * (0.94 + 0.012 * float(h % 10)), 1)), p))
			cols.append(LOG.darkened(0.03 * float(h % 11)).srgb_to_linear())
		var m := (a + b) * 0.5
		var x := (b - a).normalized()
		var z := Vector3(-x.z, 0, x.x)
		var g := minf(town.height(a.x, a.z), town.height(b.x, b.z))
		beam(Vector3(a.x, town.height(a.x, a.z) + float(w[4]) * 0.62, a.z) + z * 0.2, Vector3(b.x, town.height(b.x, b.z) + float(w[4]) * 0.62, b.z) + z * 0.2, 0.07, LOG.darkened(0.2))
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(a.distance_to(b) + 0.15, float(w[4]) + 2.0, 0.42)
		cs.shape = bx
		cs.transform = Transform3D(Basis(x, Vector3.UP, x.cross(Vector3.UP)), Vector3(m.x, g + float(w[4]) * 0.5 - 1.0, m.z))
		body.add_child(cs)
	add_child(body)                          # (after its shapes: adding them one by one to a body in the world is slow)
	town._many(mesh, spots, 120.0, 600.0, cols)


## A tower of logs over each gate of the town
func _gate_towers() -> void:
	for g in town.old["gates"]:
		if g[0] == "castle":
			continue
		var f := Vector3(sin(g[3]), 0, cos(g[3]))
		var x := Vector3(f.z, 0, -f.x)
		var o := ground(g[1], g[2])
		for s: float in [-1.0, 1.0]:
			box(o + x * 3.6 * s - Vector3.UP, x, f, Vector3(1.7, 6.2, 2.6), LOG)
			box(o + x * 2.62 * s + f * 1.5 * s, f, x, Vector3(2.7, 3.1, 0.14), PLANK.darkened(0.2))             # the leaves of the gate, standing open
		box(o + Vector3.UP * 5.2, x, f, Vector3(9.6, 0.25, 3.8), PLANK)
		for s: float in [-1.0, 1.0]:
			box(o + Vector3.UP * 5.4 + f * 1.8 * s, x, f, Vector3(9.6, 1.05, 0.14), LOG.darkened(0.12))
			for e: float in [-1.0, 1.0]:
				beam(o + x * 4.4 * e + f * 1.7 * s + Vector3.UP * 5.3, o + x * 4.4 * e + f * 1.7 * s + Vector3.UP * 7.9, 0.1, LOG)
			st.set_color(Color(0.74, 0.77, 0.82))
			quad(o + x * 5.2 + f * 2.5 * s + Vector3.UP * 7.7, o - x * 5.2 + f * 2.5 * s + Vector3.UP * 7.7, o - x * 5.2 + Vector3.UP * 9.6, o + x * 5.2 + Vector3.UP * 9.6)


func _bridge_posts() -> void:
	var pts: Array = town.head["decks"][0]["pts"]
	for i in pts.size() - 1:
		var a := Vector3(pts[i][0], pts[i][1], pts[i][2])
		var b := Vector3(pts[i + 1][0], pts[i + 1][1], pts[i + 1][2])
		var x := (b - a).normalized()
		var s := x.cross(Vector3.UP).normalized()
		var n := maxi(1, int(a.distance_to(b) / 5.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			for e: float in [-1.0, 0.0, 1.0]:
				beam(p + s * 4.6 * e - Vector3.UP * 0.4, p + s * 5.2 * e - Vector3.UP * 9.0, 0.22, LOG.darkened(0.25))
			beam(p - s * 5.6 - Vector3.UP * 0.6, p + s * 5.6 - Vector3.UP * 0.6, 0.2, LOG.darkened(0.15))
		var m := maxi(1, int(a.distance_to(b) / 0.42))              # the planks
		for k in m:
			var q := a.lerp(b, (k + 0.5) / m)
			var c := PLANK.darkened(0.05 * float((k * 7) % 5))
			if k % 6 == 2 and town.year == 1241:          # (snow between the planks)
				c = Color(0.70, 0.73, 0.78)
			box(q - Vector3.UP * 0.03, s, x, Vector3(10.9, 0.05, 0.38), c)


# ------------------------------------------------------------------ the market
func _stall(at: Vector2, turn: float, cloth: Color, goods: Array) -> void:
	var o := ground(at.x, at.y)
	blocks.append([at.x, at.y, 1.5])
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	for i: float in [-1.0, 1.0]:
		for j: float in [-1.0, 1.0]:
			beam(o + x * 1.5 * i + z * 0.9 * j, o + x * 1.5 * i + z * 0.9 * j + Vector3.UP * (2.1 if j > 0.0 else 2.6), 0.05, LOG)
	box(o + z * 0.75 + Vector3.UP * 0.78, x, z, Vector3(3.1, 0.07, 0.85), PLANK)
	box(o + z * 1.1, x, z, Vector3(3.0, 0.8, 0.06), PLANK.darkened(0.25))
	for i in 6:
		st.set_color(cloth if i % 2 == 0 else Color(0.80, 0.77, 0.68))
		var u0 := x * (-1.75 + i * 3.5 / 6.0)
		var u1 := x * (-1.75 + (i + 1) * 3.5 / 6.0)
		quad(o + u0 + z * 1.45 + Vector3.UP * 2.0, o + u1 + z * 1.45 + Vector3.UP * 2.0, o + u1 - z * 1.1 + Vector3.UP * 2.75, o + u0 - z * 1.1 + Vector3.UP * 2.75)
	for i in goods.size():
		var g: Array = goods[i]
		for k in 5:
			var h := absi(hash([i, k, at.x]))
			var p := o + z * (0.55 + 0.1 * float(h % 5)) + x * (-1.3 + 2.6 * (i + 0.5) / goods.size() + 0.13 * (float(h % 7) - 3.0) * 0.5) + Vector3.UP * 0.85
			var how := Vector3(g[1], g[2], g[3])
			if how.y < 0.115 and how.x > 0.2 or how.z < 0.1:        # (bolts of cloth and bars of iron stay flat)
				box(p, x.rotated(Vector3.UP, h % 6), z.rotated(Vector3.UP, h % 6), how, (g[0] as Color).darkened(0.04 * float(h % 5)))
			else:
				lump(p, x.rotated(Vector3.UP, h % 6), z.rotated(Vector3.UP, h % 6), how * 1.08, (g[0] as Color).darkened(0.04 * float(h % 5)))


func _barrel(at: Vector3, r := 0.33, h := 0.85) -> void:
	var up := [0.0, 0.10, 0.30, 0.5, 0.70, 0.90, 1.0]
	var fat := [0.84, 0.90, 0.975, 1.0, 0.975, 0.90, 0.84]
	for i in 16:                                               # staves, bent over the belly
		var a := Vector3(cos(TAU * i / 16.0), 0, sin(TAU * i / 16.0))
		var b := Vector3(cos(TAU * (i + 1) / 16.0), 0, sin(TAU * (i + 1) / 16.0))
		st.set_color(PLANK.darkened(0.06 + 0.07 * float(absi(hash(i)) % 4)))
		for k in 6:
			quad(at + a * r * fat[k] + Vector3.UP * h * up[k], at + b * r * fat[k] + Vector3.UP * h * up[k], at + b * r * fat[k + 1] + Vector3.UP * h * up[k + 1], at + a * r * fat[k + 1] + Vector3.UP * h * up[k + 1])
		quad(at + a * r * 0.84 + Vector3.UP * h, at + b * r * 0.84 + Vector3.UP * h, at + b * r * 0.77 + Vector3.UP * h, at + a * r * 0.77 + Vector3.UP * h)
		quad(at + a * r * 0.77 + Vector3.UP * h, at + b * r * 0.77 + Vector3.UP * h, at + b * r * 0.77 + Vector3.UP * h * 0.955, at + a * r * 0.77 + Vector3.UP * h * 0.955)
		st.set_color(PLANK.darkened(0.16 if i % 8 < 4 else 0.10))
		for p in [at + Vector3.UP * h * 0.955, at + a * r * 0.77 + Vector3.UP * h * 0.955, at + b * r * 0.77 + Vector3.UP * h * 0.955]:
			st.add_vertex(p)
		st.set_color(Color(0.23, 0.22, 0.21))                  # iron hoops
		for q: Array in [[0.05, 0.10, 0.865, 0.905], [0.27, 0.32, 0.960, 0.980], [0.68, 0.73, 0.980, 0.960], [0.90, 0.95, 0.905, 0.865]]:
			quad(at + a * r * (q[2] + 0.018) + Vector3.UP * h * q[0], at + b * r * (q[2] + 0.018) + Vector3.UP * h * q[0], at + b * r * (q[3] + 0.018) + Vector3.UP * h * q[1], at + a * r * (q[3] + 0.018) + Vector3.UP * h * q[1])


## A loaf, a cheese, an apple, a full sack: something round lying there. size: as wide, high and deep as a box of it would be
func lump(o: Vector3, x: Vector3, z: Vector3, size: Vector3, col: Color, square := 0.75) -> void:
	var rows := [[0.0, 0.80], [0.16, 0.97], [0.42, 1.0], [0.70, 0.86], [0.90, 0.55], [1.0, 0.12]]
	var at := func(k: int, i: int) -> Vector3:
		var c := cos(TAU * i / 12.0)
		var s := sin(TAU * i / 12.0)
		return o + (x * signf(c) * pow(absf(c), square) * size.x * 0.5 + z * signf(s) * pow(absf(s), square) * size.z * 0.5) * float(rows[k][1]) + Vector3.UP * size.y * float(rows[k][0])
	for k in rows.size() - 1:
		st.set_color(col.lightened(0.05 * k) if k > 0 else col.darkened(0.12))
		for i in 12:
			quad(at.call(k, i), at.call(k, i + 1), at.call(k + 1, i + 1), at.call(k + 1, i))


## A farmer's wagon standing there (machines.gd); its bed is what you bump into. long: its bed. The shafts point along turn
func _cart(at: Vector2, turn: float, _load_col: Color) -> void:
	var o := ground(at.x, at.y)
	blocks.append([at.x, at.y, 1.4])
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	box(o + Vector3.UP * 0.68, x, z, Vector3(1.0, 0.08, 2.7), PLANK.darkened(0.3))
	add_child(standing_wagon(o, z, 2.95))


static func standing_wagon(o: Vector3, front: Vector3, long: float) -> Node3D:
	var n: Node3D = preload("res://scripts/machines.gd").make("wagon", "%.2f" % long)
	n.transform = Transform3D(Basis(Vector3.UP.cross(-front).normalized(), Vector3.UP, -front), o + front * 2.6)
	return n


func _stalls() -> void:
	var bread := [Color(0.62, 0.40, 0.20), 0.30, 0.14, 0.20]
	var cheese := [Color(0.86, 0.76, 0.48), 0.24, 0.12, 0.24]
	var pot := [Color(0.42, 0.24, 0.15), 0.18, 0.24, 0.18]
	var cloth := [Color(0.30, 0.36, 0.48), 0.5, 0.10, 0.3]
	var apple := [Color(0.60, 0.16, 0.10), 0.10, 0.10, 0.10]
	_stall(Vector2(6, 20), 0.3, Color(0.62, 0.16, 0.14), [bread, cheese, pot])
	_stall(Vector2(13, 17), 0.3, Color(0.24, 0.36, 0.52), [apple, apple, cheese])
	_stall(Vector2(-8, 14), -0.4, Color(0.70, 0.52, 0.20), [cloth, cloth, pot])
	_stall(Vector2(18, 33), 2.6, Color(0.26, 0.42, 0.26), [pot, bread, apple])
	_stall(Vector2(-14, 50), 2.0, Color(0.55, 0.30, 0.18), [cloth, pot, cloth])
	var iron := [Color(0.42, 0.44, 0.47), 0.5, 0.05, 0.09]
	_stall(Vector2(-27, 28), PI / 2, Color(0.30, 0.28, 0.27), [iron, [Color(0.16, 0.27, 0.52), 0.4, 0.06, 0.45], iron])        # the smith, with his anvil
	box(ground(-30.5, 25.0), Vector3.RIGHT, Vector3.BACK, Vector3(0.45, 0.55, 0.45), LOG)
	box(ground(-30.5, 25.0) + Vector3.UP * 0.55, Vector3.RIGHT, Vector3.BACK, Vector3(0.75, 0.22, 0.24), Color(0.30, 0.31, 0.33))
	_stall(Vector2(31, 1.6), -0.95, Color(0.30, 0.44, 0.30), [[Color(0.30, 0.42, 0.20), 0.3, 0.2, 0.2], pot, [Color(0.50, 0.44, 0.24), 0.25, 0.25, 0.2]])        # the healer
	_cart(Vector2(1, 40), 0.8, Color(0.72, 0.60, 0.32))
	_cart(Vector2(26, 24), 2.2, Color(0.55, 0.44, 0.28))
	for p: Vector2 in [Vector2(9, 24), Vector2(9.8, 23.6), Vector2(9.4, 24.6), Vector2(-24, 24), Vector2(-23.4, 24.8), Vector2(22, 10)]:
		_barrel(ground(p.x, p.y))
	# the well in the middle of the market, where the column stands today
	var o := ground(-1.0, 3.5)
	for i in 4:
		var a := Vector3([-1, 1, 1, -1][i], 0, [-1, -1, 1, 1][i]) * 1.0
		var b := Vector3([1, 1, -1, -1][i], 0, [-1, 1, 1, -1][i]) * 1.0
		for k in 4:
			beam(o + a + Vector3.UP * (0.1 + k * 0.24), o + b + Vector3.UP * (0.1 + k * 0.24), 0.12, LOG.darkened(0.08 * float((i + k) % 3)))
	for s: float in [-1.0, 1.0]:
		beam(o + Vector3(s * 1.2, 0, 0), o + Vector3(s * 1.2, 2.5, 0), 0.09, LOG)
	beam(o + Vector3(-1.3, 2.4, 0), o + Vector3(1.3, 2.4, 0), 0.08, LOG)


# ------------------------------------------------------------------ the castle
func _castle_yard() -> void:
	# a platform behind the palisade on both sides of the gate, with a ramp you can walk up
	for s: float in [-1.0, 1.0]:
		var o := Vector3(118.6, town.height(118.0, -419.0 + 9.0 * s) - 0.2, -419.0 + 9.2 * s)
		var x := Vector3(0, 0, 1)
		var z := Vector3(1, 0, 0)
		box(o + Vector3.UP * 4.2, x, z, Vector3(11.5, 0.16, 3.4), PLANK)
		for i in 5:
			for e: float in [-1.4, 1.4]:
				beam(o + x * (i * 2.7 - 5.4) + z * e, o + x * (i * 2.7 - 5.4) + z * e + Vector3.UP * 4.25, 0.11, LOG)
		beam(o - z * 1.65 + x * (-5.6 if s > 0.0 else -2.6) + Vector3.UP * 5.25, o - z * 1.65 + x * (2.6 if s > 0.0 else 5.6) + Vector3.UP * 5.25, 0.05, LOG)
		for i in 5:
			blocks.append([110.4 + i * 1.5, -419.0 + 12.6 * s, 0.9])
		var foot := ground(108.4, -419.0 + 12.6 * s) - Vector3.UP * 0.15
		var top := Vector3(116.95, o.y + 4.38, -419.0 + 12.6 * s)
		var r := (top - foot).normalized()
		st.set_color(PLANK.darkened(0.1))
		quad(foot - x * 0.95, foot + x * 0.95, top + x * 0.95, top - x * 0.95)
		for i in 12:
			var q := foot.lerp(top, (i + 0.5) / 12.0)
			var up_ := r.cross(x).normalized() * (0.006 if r.cross(x).y > 0.0 else -0.006)          # (painted on: a real rung would trip you)
			st.set_color(LOG.darkened(0.2))
			quad(q - x * 0.95 - r * 0.04 + up_, q + x * 0.95 - r * 0.04 + up_, q + x * 0.95 + r * 0.04 + up_, q - x * 0.95 + r * 0.04 + up_)
		st.set_color(PLANK.darkened(0.25))                    # boarded in underneath, so that nobody walks in and catches their head
		var low := Vector3(top.x, foot.y - 0.3, top.z)
		var deep := Vector3(foot.x, foot.y - 0.3, foot.z)
		for e: float in [-0.93, 0.93]:
			quad(deep + x * e, foot + x * e, top + x * e, low + x * e)
			quad(low + x * e, top + x * e, foot + x * e, deep + x * e)
		quad(low - x * 0.93, top - x * 0.93, top + x * 0.93, low + x * 0.93)
		quad(low + x * 0.93, top + x * 0.93, top - x * 0.93, low - x * 0.93)
		beam(foot + x * 0.95 * s + Vector3.UP * 0.9, top + x * 0.95 * s + Vector3.UP * 0.9, 0.04, LOG)
		beam(foot + x * 0.95 * s, foot + x * 0.95 * s + Vector3.UP * 0.9, 0.05, LOG)
		if r.y > 2.0:
			push_error("ramp")
	# the bell in its frame, by the chapel
	var bo := ground(64.0, -417.0)
	blocks.append([64.0, -417.0, 0.8])
	for s: float in [-1.0, 1.0]:
		beam(bo + Vector3(0.95 * s, 0, 0), bo + Vector3(0.8 * s, 3.4, 0), 0.10, LOG)
		beam(bo + Vector3(0.9 * s, 0, 0.9), bo + Vector3(0.82 * s, 2.6, 0), 0.06, LOG)
		beam(bo + Vector3(0.9 * s, 0, -0.9), bo + Vector3(0.82 * s, 2.6, 0), 0.06, LOG)
	beam(bo + Vector3(-1.1, 3.4, 0), bo + Vector3(1.1, 3.4, 0), 0.11, LOG)
	for i in 14:
		var a := Vector3(cos(TAU * i / 14.0), 0, sin(TAU * i / 14.0))
		var b := Vector3(cos(TAU * (i + 1) / 14.0), 0, sin(TAU * (i + 1) / 14.0))
		var rr := [[0.10, 3.25], [0.24, 3.15], [0.30, 2.75], [0.36, 2.50], [0.46, 2.36]]
		st.set_color(Color(0.55, 0.42, 0.20).darkened(0.06 * float(i % 3)))
		for k in 4:
			quad(bo + a * rr[k][0] + Vector3.UP * rr[k][1], bo + b * rr[k][0] + Vector3.UP * rr[k][1], bo + b * rr[k + 1][0] + Vector3.UP * rr[k + 1][1], bo + a * rr[k + 1][0] + Vector3.UP * rr[k + 1][1])
	beam(bo + Vector3(0, 2.6, 0), bo + Vector3(0.1, 1.0, 0.1), 0.02, Color(0.75, 0.68, 0.5))
	_stall(Vector2(63, -391), 3.0, Color(0.16, 0.24, 0.46), [[Color(0.55, 0.40, 0.24), 0.7, 0.05, 0.05], [Color(0.45, 0.32, 0.2), 0.8, 0.05, 0.05]])
	_stall(Vector2(72, -391), 3.0, Color(0.52, 0.30, 0.14), [[Color(0.62, 0.40, 0.20), 0.3, 0.14, 0.2], [Color(0.86, 0.76, 0.48), 0.24, 0.12, 0.24]])
	for p: Vector2 in [Vector2(77, -392), Vector2(77.8, -391.4), Vector2(77.3, -390.6), Vector2(45, -396), Vector2(105, -430)]:
		_barrel(ground(p.x, p.y))
	_cart(Vector2(50, -398), 1.0, Color(0.72, 0.60, 0.32))


## How high the platform by the gate is, at this z
func deck_y(z: float) -> float:
	return town.height(118.0, -419.0 + (9.0 if z > -419.0 else -9.0)) - 0.2 + 4.37


## A tree trunk on wheels, under a roof of planks and wet hides
func ram_mesh() -> Node3D:
	var x := Vector3.RIGHT
	var z := Vector3.BACK
	for s: float in [-1.0, 1.0]:
		beam(Vector3(1.1 * s, 0.7, -2.2), Vector3(1.1 * s, 0.7, 2.2), 0.09, LOG)
		for e: float in [-2.0, 0.0, 2.0]:
			beam(Vector3(1.1 * s, 0.7, e), Vector3(1.1 * s, 2.0, e), 0.07, LOG)
			for i in 10:
				var a := Vector3(0, sin(TAU * i / 10.0), cos(TAU * i / 10.0)) * 0.42
				var b := Vector3(0, sin(TAU * (i + 1) / 10.0), cos(TAU * (i + 1) / 10.0)) * 0.42
				if absf(e) > 1.0:
					st.set_color(LOG.darkened(0.3))
					for p in [Vector3(1.28 * s, 0.42, e), Vector3(1.28 * s, 0.42, e) + a, Vector3(1.28 * s, 0.42, e) + b]:
						st.add_vertex(p)
		st.set_color(Color(0.30, 0.23, 0.17))
		quad(Vector3(1.45 * s, 1.9, -2.5), Vector3(1.45 * s, 1.9, 2.5), Vector3(0, 2.9, 2.5), Vector3(0, 2.9, -2.5))
		beam(Vector3(0.5 * s, 2.5, -1.4), Vector3(0.0, 1.35, -1.4), 0.03, Color(0.7, 0.62, 0.46))
		beam(Vector3(0.5 * s, 2.5, 1.4), Vector3(0.0, 1.35, 1.4), 0.03, Color(0.7, 0.62, 0.46))
	box(Vector3(0, 1.05, 0.2), x, z, Vector3(0.55, 0.55, 5.6), LOG.lightened(0.06))
	box(Vector3(0, 1.02, -2.9), x, z, Vector3(0.62, 0.62, 0.7), Color(0.28, 0.29, 0.31))
	var m := _finish(false)
	remove_child(m)
	return m


## The feast: long tables in the yard, bread, cheese, honey, beer, and the eagle over it all
func feast() -> void:
	for t: float in [-409.0, -401.0]:
		var o := ground(60.0, t)
		box(o + Vector3.UP * 0.74, Vector3.RIGHT, Vector3.BACK, Vector3(15.0, 0.08, 1.1), PLANK)
		for i in 6:
			for s: float in [-0.4, 0.4]:
				beam(o + Vector3(-7.0 + i * 2.8, 0, s), o + Vector3(-7.0 + i * 2.8, 0.74, s), 0.05, LOG)
		for s: float in [-1.15, 1.15]:
			box(o + Vector3(0, 0.40, s), Vector3.RIGHT, Vector3.BACK, Vector3(15.0, 0.07, 0.34), PLANK.darkened(0.1))
		for i in 34:
			var h := absi(hash([i, t]))
			var p := o + Vector3(-7.2 + i * 0.43, 0.82, -0.35 + 0.1 * float(h % 8))
			var q: Array = [[Color(0.62, 0.40, 0.20), Vector3(0.32, 0.15, 0.22)], [Color(0.86, 0.76, 0.48), Vector3(0.22, 0.12, 0.22)], [Color(0.42, 0.24, 0.15), Vector3(0.13, 0.20, 0.13)], [Color(0.80, 0.50, 0.10), Vector3(0.14, 0.14, 0.14)], [Color(0.56, 0.30, 0.18), Vector3(0.36, 0.08, 0.10)]][h % 5]
			box(p, Vector3.RIGHT.rotated(Vector3.UP, h % 6), Vector3.BACK.rotated(Vector3.UP, h % 6), q[1], (q[0] as Color).darkened(0.03 * float(h % 4)))
	_barrel(ground(51.0, -405.0), 0.5, 1.2)
	_barrel(ground(51.9, -404.0), 0.5, 1.2)
	_finish()
	for x: float in [48.0, 72.0]:
		banner(ground(x, -397.0), 6.5)
	_snow.emitting = false


## A tall banner with the Silesian eagle
func banner(at: Vector3, tall: float) -> void:
	beam(at, at + Vector3.UP * tall, 0.06, LOG)
	beam(at + Vector3.UP * (tall - 0.15), at + Vector3(1.7, tall - 0.15, 0), 0.04, LOG)
	_finish(false)
	var q := PlaneMesh.new()
	q.size = Vector2(1.6, 2.4)
	q.subdivide_depth = 12
	q.orientation = PlaneMesh.FACE_Z
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/data/made.gd").shader("banner")
	m.set_shader_parameter("t", ImageTexture.create_from_image(preload("res://scripts/folk.gd").eagle_picture()))
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = at + Vector3(0.9, tall - 1.4, 0)
	add_child(mi)


## The gate of the castle: two leaves that open and shut, and can be broken
func _castle_gate() -> void:
	var o := ground(121.0, -419.0)
	for s: float in [-1.0, 1.0]:
		box(o + Vector3(0, -1.0, 3.35 * s), Vector3.RIGHT, Vector3.BACK, Vector3(0.7, 5.7, 0.7), LOG)
		beam(o + Vector3(0, 4.7, 3.35 * s), o + Vector3(0, 5.4, 3.35 * s), 0.22, LOG.darkened(0.2))
	_finish()
	for s: float in [-1.0, 1.0]:
		for i in 6:
			box(Vector3(0, 0, -s * (0.24 + i * 0.47)), Vector3.RIGHT, Vector3.BACK, Vector3(0.18, 3.5, 0.45), PLANK.darkened(0.06 * float((i * 5) % 4) + 0.12))
		for h: float in [0.6, 1.8, 3.0]:
			box(Vector3(-0.12, h, -s * 1.4), Vector3.RIGHT, Vector3.BACK, Vector3(0.12, 0.26, 2.75), DARK.lightened(0.05))
		var leaf := _finish(false)
		leaf.position = o + Vector3(0, 0, 2.85 * s)
		_leaves.append(leaf)
	_gate_body = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.4, 4.5, 6.0)
	cs.shape = bx
	cs.position = o + Vector3.UP * 1.25
	_gate_body.add_child(cs)
	add_child(_gate_body)
	shut_gate(false, true)


func shut_gate(shut: bool, at_once := false) -> void:
	gate_broken = false
	gate_shut = 1.0 if shut else 0.0
	if _gate_body == null:                     # (a country without a castle gate: Haiti, Volhynia, the eastern map)
		return
	_gate_body.collision_layer = 1 if shut else 0
	for i in 2:
		_leaves[i].visible = true
		var turn := 0.0 if shut else (-1.75 if i == 0 else 1.75)
		if at_once:
			_leaves[i].rotation = Vector3(0, turn, 0)
		else:
			create_tween().tween_property(_leaves[i], "rotation", Vector3(0, turn, 0), 1.8).set_trans(Tween.TRANS_QUAD)


func shake_gate() -> void:
	for l in _leaves:
		var t := create_tween()
		t.tween_property(l, "position:x", 120.88, 0.05)
		t.tween_property(l, "position:x", 121.0, 0.18)


func break_gate() -> void:
	if gate_broken:
		return
	gate_broken = true
	gate_shut = 0.0
	_gate_body.collision_layer = 0
	for i in 2:
		var t := create_tween()
		t.tween_property(_leaves[i], "rotation", Vector3(0.1, -1.1 if i == 0 else 1.3, PI * 0.47), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


# ------------------------------------------------------------------ fire, smoke, snow
func _fire(at: Vector3, big: bool, strength := 1.0, logs := true) -> void:
	var o := at
	if big and not logs:                                # (a wreck: what burns is the machine)
		o += Vector3.UP * 0.35
	elif big:
		for i in 6:
			var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0)) * 0.55
			beam(at + a, at - a * 0.2 + Vector3.UP * 0.6, 0.07, DARK.lightened(0.05))
		o += Vector3.UP * 0.35
	else:                                               # an iron basket on a pole
		beam(at - Vector3.UP * 0.3, at + Vector3.UP * 1.5, 0.05, DARK)
		for i in 6:
			var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
			beam(at + a * 0.14 + Vector3.UP * 1.45, at + a * 0.26 + Vector3.UP * 1.9, 0.02, DARK)
		o += Vector3.UP * 1.65
	if logs:
		_finish(false).visibility_range_end = 220.0
	var p := CPUParticles3D.new()
	p.amount = 22 if big else 14
	p.lifetime = 0.75
	p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.30 if big else 0.13
	p.direction = Vector3.UP
	p.spread = 12.0
	p.gravity = Vector3(0.3, 1.5, 0)
	p.initial_velocity_min = 0.7
	p.initial_velocity_max = 1.7 if big else 1.2
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2 if big else 0.75
	var c := Curve.new()
	c.add_point(Vector2(0, 0.5))
	c.add_point(Vector2(0.25, 1.0))
	c.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = c
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1.0, 0.78, 0.35, 0.9), Color(1.0, 0.38, 0.08, 0.7), Color(0.25, 0.08, 0.04, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	p.color_ramp = g
	p.mesh = _puff(0.42, true)
	p.anim_offset_max = 1.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.position = o
	p.visibility_range_end = 260.0
	add_child(p)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.58, 0.24)
	l.omni_range = 17.0 if big else 13.0
	l.omni_attenuation = 1.3
	l.position = o + Vector3.UP * 0.6
	l.distance_fade_enabled = true
	l.distance_fade_begin = 110.0
	l.distance_fade_length = 30.0
	l.set_meta("size", (1.5 if big else 1.0) * strength)
	add_child(l)
	_fires.append(l)
	fire_nodes.append(l)
	blocks.append([at.x, at.z, 0.9 if big else 0.3])


static func _puff(size: float, glow: bool) -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	if size > 0.2:                                        # billows and tongues, four of each, instead of round spots (December 2026)
		m.albedo_texture = preload("res://scripts/battle/effects_gen.gd").tex("flames" if glow else "puffs")
		m.particles_anim_h_frames = 2
		m.particles_anim_v_frames = 2
	else:
		m.albedo_texture = _soft()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if glow else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if glow:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	return q


static var _soft_tex: GradientTexture2D
static func _soft() -> GradientTexture2D:
	if _soft_tex == null:
		_soft_tex = GradientTexture2D.new()
		_soft_tex.fill = GradientTexture2D.FILL_RADIAL
		_soft_tex.fill_from = Vector2(0.5, 0.5)
		_soft_tex.fill_to = Vector2(0.5, 0.0)
		_soft_tex.width = 64
		_soft_tex.height = 64
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_soft_tex.gradient = g
	return _soft_tex


## Smoke from the roofs of the nearer houses
func _smoke() -> void:
	var k := 0
	for h in town.old["houses"]:
		if Vector2(h[0], h[1]).length() > 190.0 or absi(hash(h[0])) % 5 != 0 or k >= 34:
			continue
		k += 1
		var p := CPUParticles3D.new()
		p.amount = 14
		p.lifetime = 9.0
		p.preprocess = 9.0
		p.direction = Vector3(0.35, 1, 0.1)
		p.spread = 7.0
		p.gravity = Vector3(0.10, 0.03, 0.03)
		p.initial_velocity_min = 0.7
		p.initial_velocity_max = 1.1
		p.scale_amount_min = 0.7
		p.scale_amount_max = 1.5
		var c := Curve.new()
		c.add_point(Vector2(0, 0.25))
		c.add_point(Vector2(1, 1.0))
		p.scale_amount_curve = c
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.55, 0.55, 0.57, 0.0), Color(0.55, 0.55, 0.57, 0.30), Color(0.65, 0.66, 0.69, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
		p.color_ramp = g
		p.mesh = _puff(2.6, false)
		p.anim_offset_max = 1.0
		p.angle_min = -180.0
		p.angle_max = 180.0
		p.position = Vector3(h[0], float(h[5]) + float(h[6]) + float(h[2]) * 0.62, h[1])
		p.visibility_range_end = 420.0
		add_child(p)


func _snowfall() -> void:
	_snow = CPUParticles3D.new()
	_snow.amount = 900
	_snow.lifetime = 6.0
	_snow.preprocess = 6.0
	_snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_snow.emission_box_extents = Vector3(24, 1, 24)
	_snow.direction = Vector3(0.25, -1, 0.1)
	_snow.spread = 14.0
	_snow.gravity = Vector3.ZERO
	_snow.initial_velocity_min = 1.8
	_snow.initial_velocity_max = 3.0
	_snow.scale_amount_min = 0.5
	_snow.scale_amount_max = 1.2
	_snow.local_coords = false
	_snow.color = Color(0.92, 0.95, 1.0, 0.85)
	_snow.mesh = _puff(0.055, false)
	_snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_snow)


func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for i in _fires.size():
		var l := _fires[i]
		l.light_energy = float(_now.get("fire", 1.0)) * float(l.get_meta("size")) * (0.86 + 0.10 * sin(t * 9.0 + i * 2.1) + 0.07 * sin(t * 23.0 + i))
	if town.walker:
		_snow.global_position = town.walker.cam.global_position + Vector3(0, 11, 0)


# ------------------------------------------------------------------ the time of day
func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = HOURS.get(h, HOURS["day"])
	if _glide:
		_glide.kill()
	if seconds <= 0.0 or _now.is_empty():
		_paint_sky(to)
		return
	var from := _now.duplicate()
	_glide = create_tween()
	_glide.tween_method(func(k: float) -> void:
		var m := {}
		for key: String in to:
			m[key] = lerp(from[key], to[key], k)
		_paint_sky(m), 0.0, 1.0, seconds)


func _paint_sky(m: Dictionary) -> void:
	_now = m
	var env: Environment = town._env.environment
	var sky: ShaderMaterial = env.sky.sky_material
	sky.set_shader_parameter("zenith_color", m["zenith"])
	sky.set_shader_parameter("horizon_color", m["horizon"])
	sky.set_shader_parameter("haze_color", m["haze"])
	sky.set_shader_parameter("sky_energy", m["sky"])
	sky.set_shader_parameter("overcast_color", (m["haze"] as Color).lerp(m["horizon"], 0.4))
	sky.set_shader_parameter("ground_color", (m["haze"] as Color) * 0.8)
	env.ambient_light_energy = m["ambient"]
	env.fog_light_color = m["haze"]
	env.fog_light_energy = m["sky"]
	env.fog_density = m["fog"]
	town.sun.light_color = m["sun_col"]
	town.sun.light_energy = m["sun"]
	town.sun.rotation = Vector3(-deg_to_rad(m["elev"]), deg_to_rad(m["az"]), 0)
	town._walls.set_shader_parameter("night", m["night"])
	town.cloudy(smoothstep(0.7, 1.5, float(m["sun"])) * smoothstep(10.0, 24.0, float(m["elev"])) * 0.8)


# ------------------------------------------------------------------ things a level puts down (level_story.gd): the same on every computer
const FOODS := [[Color(0.62, 0.40, 0.20), Vector3(0.32, 0.15, 0.22)], [Color(0.92, 0.86, 0.66), Vector3(0.24, 0.06, 0.20)], [Color(0.42, 0.24, 0.15), Vector3(0.13, 0.20, 0.13)], [Color(0.80, 0.50, 0.10), Vector3(0.14, 0.14, 0.14)], [Color(0.60, 0.14, 0.12), Vector3(0.14, 0.12, 0.14)]]

## [what, where, which way (radians), and for some a colour or a size]
func prop(q: Array) -> void:
	var at: Vector2 = q[1]
	var turn: float = q[2] if q.size() > 2 else 0.0
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	match q[0]:
		"tent":                                       # a round striped tent with a pennant
			var col: Color = q[3] if q.size() > 3 else Color(0.62, 0.14, 0.12)
			var r := 2.6
			for i in 12:
				var a := Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * r
				var b := Vector3(cos(TAU * (i + 1) / 12.0), 0, sin(TAU * (i + 1) / 12.0)) * r
				st.set_color(col if i % 2 == 0 else Color(0.84, 0.79, 0.66))
				quad(o + a - Vector3.UP * 0.3, o + b - Vector3.UP * 0.3, o + b * 0.95 + Vector3.UP * 1.9, o + a * 0.95 + Vector3.UP * 1.9)
				for p: Vector3 in [o + a * 1.12 + Vector3.UP * 1.75, o + b * 1.12 + Vector3.UP * 1.75, o + Vector3.UP * 4.3]:
					st.add_vertex(p)
			beam(o + Vector3.UP * 4.1, o + Vector3.UP * 5.6, 0.04, LOG)
			box(o + Vector3(0.45, 5.2, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.9, 0.3, 0.02), Color(0.80, 0.62, 0.20))
			blocks.append([at.x, at.y, 2.8])
		"heap":                                       # a barricade of carts, tables and beams across a street; size = how wide
			var wide: float = q[3] if q.size() > 3 else 8.0
			for i in int(wide * 3.0):
				var h := absi(hash([at, i]))
				var p := o + x * (-wide * 0.5 + wide * (i + 0.5) / (wide * 3.0)) + z * (float(h % 10) / 10.0 - 0.5) + Vector3.UP * (0.25 * float(h % 4))
				var y2 := float(h % 13) * 0.24
				box(p, x.rotated(Vector3.UP, y2), z.rotated(Vector3.UP, y2), Vector3(0.7 + 0.12 * float(h % 9), 0.35 + 0.08 * float(h % 5), 0.3 + 0.07 * float(h % 6)), [PLANK, LOG, PLANK.darkened(0.3), Color(0.40, 0.30, 0.24)][h % 4])
			for i in int(wide / 1.4) + 1:
				var p := at + Vector2(x.x, x.z) * (-wide * 0.5 + i * 1.4)
				blocks.append([p.x, p.y, 0.8])
		"cart":
			_cart(at, turn, q[3] if q.size() > 3 else Color(0.66, 0.56, 0.36))
		"stall":
			_stall(at, turn, q[3] if q.size() > 3 else Color(0.55, 0.12, 0.10), [[Color(0.62, 0.40, 0.20), 0.30, 0.14, 0.20], [Color(0.86, 0.76, 0.48), 0.24, 0.12, 0.24], [Color(0.42, 0.24, 0.15), 0.18, 0.24, 0.18]])
		"crates":
			for i in 6:
				var p := o + x * (0.75 * float(i % 3) - 0.75) + Vector3.UP * (0.52 * float(i / 3)) + z * (0.1 * float(i % 2))
				box(p, x, z, Vector3(0.7, 0.5, 0.55), PLANK.darkened(0.08 * float(i % 3)))
			blocks.append([at.x, at.y, 1.2])
		"sacks":                                      # corn or flour
			for i in 9:
				var p := o + x * (0.55 * float(i % 4) - 0.8) + Vector3.UP * (0.36 * float(i / 4)) + z * (0.08 * float(i % 3))
				box(p, x.rotated(Vector3.UP, 0.2 * (i % 3)), z.rotated(Vector3.UP, 0.2 * (i % 3)), Vector3(0.5, 0.36, 0.72), Color(0.74, 0.66, 0.50).darkened(0.05 * float(i % 3)))
			blocks.append([at.x, at.y, 1.2])
		"barrels":
			for i in 4:
				_barrel(o + x * (0.8 * float(i % 2) - 0.4) + z * (0.8 * float(i / 2) - 0.4), 0.36, 0.95)
			blocks.append([at.x, at.y, 1.1])
		"hives":                                      # hollow logs with little roofs, stood in a half ring, and the bees about them
			for i in 6:
				var a := turn + PI * float(i) / 5.0
				var p := ground(at.x + cos(a) * 5.0, at.y + sin(a) * 5.0)
				beam(p - Vector3.UP * 0.2, p + Vector3.UP * 1.15, 0.30, LOG.lightened(0.03 * float(i % 3)))
				box(p + Vector3.UP * 1.12, x, z, Vector3(0.95, 0.10, 0.95), PLANK)
				box(p + Vector3.UP * 1.22, x, z, Vector3(0.70, 0.12, 0.70), Color(0.62, 0.52, 0.30))
				box(p + Vector3(-cos(a), 0, -sin(a)) * 0.29 + Vector3.UP * 0.55, x, z, Vector3(0.12, 0.16, 0.12), DARK)
				blocks.append([p.x, p.z, 0.7])
			var b := bees(3.5, 46)
			b.position = o + Vector3.UP * 1.3
			add_child(b)
			Sfx.burn(b, "bees", 30.0, -8.0)
		"spring":                                     # water coming up between stones, with a hollow log to carry it off
			for i in 11:
				var a := TAU * float(i) / 11.0
				var h := absi(hash([at, i]))
				var p := ground(at.x + cos(a) * 1.15, at.y + sin(a) * 1.15)
				box(p - Vector3.UP * 0.15, x.rotated(Vector3.UP, a), z.rotated(Vector3.UP, a), Vector3(0.5 + 0.05 * float(h % 5), 0.36 + 0.05 * float(h % 4), 0.42), Color(0.46, 0.45, 0.42).darkened(0.05 * float(h % 4)))
			box(o + Vector3.UP * 0.02, x, z, Vector3(1.9, 0.07, 1.9), Color(0.20, 0.33, 0.36))
			blocks.append([at.x, at.y, 1.2])
		"pipe":                                       # hollow logs end to end along the ground, to q[3]
			var to: Vector2 = q[3]
			var n := int(at.distance_to(to) / 3.2)
			for i in n:
				var p0 := at.lerp(to, float(i) / n)
				var p1 := at.lerp(to, float(i + 1) / n)
				beam(ground(p0.x, p0.y) + Vector3.UP * 0.06, ground(p1.x, p1.y) + Vector3.UP * 0.06, 0.13, LOG)
				box(ground(p0.x, p0.y) - Vector3.UP * 0.08, x, z, Vector3(0.34, 0.30, 0.34), DARK.lightened(0.06))
		"table":                                      # one table with something on it
			box(o + Vector3.UP * 0.74, x, z, Vector3(2.0, 0.07, 0.9), PLANK)
			for i in 4:
				var p := o + x * (0.9 if i % 2 == 0 else -0.9) + z * (0.35 if i < 2 else -0.35)
				beam(p, p + Vector3.UP * 0.74, 0.04, LOG)
			box(o + Vector3.UP * 0.81, x, z, Vector3(0.6, 0.35, 0.45), q[3] if q.size() > 3 else Color(0.20, 0.22, 0.24))
			blocks.append([at.x, at.y, 1.2])
		"wall":                                       # a wall of planks and posts, or of concrete: across a street; how wide, what colour
			var wide: float = q[3] if q.size() > 3 else 10.0
			var col: Color = q[4] if q.size() > 4 else PLANK.darkened(0.25)
			for i in int(wide / 0.5):
				box(o + x * (-wide * 0.5 + 0.25 + i * 0.5) - Vector3.UP * 0.2, x, z, Vector3(0.49, 3.1 + 0.05 * float(i % 3), 0.16), col.darkened(0.04 * float(i % 4)))
			for i in int(wide / 1.2) + 1:
				var p := at + Vector2(x.x, x.z) * (-wide * 0.5 + i * 1.2)
				blocks.append([p.x, p.y, 0.7])
	if q[0] == "fire":
		_fire(o, true, 1.2)
	elif q[0] == "torch":
		_fire(o, false, 1.2)
	elif q[0] == "banner":
		banner(o, 7.0)
	elif q[0] == "pipe":
		_finish(false)                             # (nobody trips over it)
	else:
		_finish()


## A cloud of bees, r metres across
func bees(r: float, n: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 1.6
	p.preprocess = 1.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = r
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.4
	p.tangential_accel_min = -6.0
	p.tangential_accel_max = 6.0
	var m := BoxMesh.new()
	m.size = Vector3(0.035, 0.03, 0.05)
	m.material = town._paintbox(Color(0.30, 0.20, 0.05), 0.8)
	p.mesh = m
	p.visibility_range_end = 90.0
	return p


## A long table with food on it, two bonfires and a banner: how every phase ends
func feast_at(at: Vector2, turn := 0.0) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	for t: float in [-2.4, 2.4]:
		var g := o + z * t
		g.y = town.floor_at(g.x, g.z)
		box(g + Vector3.UP * 0.74, x, z, Vector3(12.0, 0.07, 1.1), Color(0.93, 0.92, 0.88))
		for i in 5:
			for s: float in [-0.4, 0.4]:
				beam(g + x * (-5.4 + i * 2.7) + z * s, g + x * (-5.4 + i * 2.7) + z * s + Vector3.UP * 0.74, 0.05, LOG)
		for s: float in [-1.15, 1.15]:
			box(g + z * s + Vector3.UP * 0.40, x, z, Vector3(12.0, 0.07, 0.34), PLANK.darkened(0.1))
		for i in 28:
			var h := absi(hash([i, t]))
			var q: Array = FOODS[h % 5]
			box(g + x * (-5.6 + i * 0.41) + z * (-0.35 + 0.1 * float(h % 8)) + Vector3.UP * 0.82, x.rotated(Vector3.UP, h % 6), z.rotated(Vector3.UP, h % 6), q[1], (q[0] as Color).darkened(0.03 * float(h % 4)))
	_finish()
	for s: float in [-1.0, 1.0]:
		var f := o + x * 8.5 * s
		_fire(Vector3(f.x, town.floor_at(f.x, f.z), f.z), true, 1.3)
	banner(ground(at.x + x.x * 7.2, at.y + x.z * 7.2), 6.5)
