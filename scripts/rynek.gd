extends Node3D
## The Rynek as it is since the autumn of 2026 (asked): pale sandstone in the middle, eighteen young plane trees in round beds of grasses and flowers, and two very
## large seats of white concrete with wooden backs (11.5 m by 4.2 m, eleven pieces each: three rings in a row, two of them open), one on each side of the Column of Our Lady;
## the restaurants' big umbrellas. Sizes and numbers from the town's own announcements and the local papers; the rings' shape and place, the trees' stakes and the dry winter
## grass from the owner's photographs and film (30 December 2026). Today, 2027 and 2032 only: town.new_rynek().
## /root/Town/Rynek. The paving is in shaders/ground.gdshader ("rynek").

const Trees := preload("res://scripts/battle/props_trees.gd")
const COLUMN := Vector2(-1.0, 3.5)
const SOUTH := Vector2(-0.24, 0.971)                       # along the square, and across it
const EAST := Vector2(0.971, 0.24)
const SEATS := [-14.6, 17.0]                                # how far along from the column the two seats' middles are
const RINGS := [[4.0, -0.35, -0.95], [0.0, 0.35, 0.0], [-4.0, -0.35, 2.1]]          # along, across, and which way it's open (0: closed)
const R_OUT := 1.72
const R_IN := 0.96
const UMBRELLAS := [[16.0, 12.5, 4, "round"], [10.0, 38.0, 4, "tent"], [-22.5, 37.0, 4, "round"], [-19.5, 1.5, 4, "tent"], [-21.5, 17.5, 6, "tent"]]

var town: Node3D
var _flowers: Array = []
var _grass: Array = []
var _trees: Array = []


static func at(along: float, across: float) -> Vector2:
	return COLUMN + SOUTH * along + EAST * across


## Where the trees stand: round the pale oval, six on each long side, four round its northern end and two at the southern one (from the owner's films)
static func trees() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 6:
		for s: float in [-1.0, 1.0]:
			out.append(at(-13.0 + i * 7.6, s * 8.6))
	for q: Array in [[-17.9, 7.3], [-21.6, 3.6], [-17.9, -7.3], [-21.6, -3.6], [31.4, 4.6], [31.4, -4.6]]:
		out.append(at(q[0], q[1]))
	return out


## (in 2032 the feast's long table stands where the southern seat was)
static func seats(year: int) -> Array:
	return [SEATS[0]] if year == 2032 else SEATS


## Things to walk round: [x, z, how wide]
static func blocks(year: int) -> Array:
	var out := []
	for s: float in seats(year):
		for q: Array in RINGS:                              # (the whole ring: nobody needs to get inside it)
			var p := at(s + q[0], q[1])
			out.append([p.x, p.y, 2.0])
		for m: float in [-2.0, 2.0]:                         # (where they touch)
			var p := at(s + m, 0.0)
			out.append([p.x, p.y, 1.0])
	for t in trees():
		out.append([t.x, t.y, 0.6])
	return out


static func is_open(p: Vector2, year: int) -> bool:
	if p.distance_to(COLUMN) < 6.2:
		return false
	for q: Array in blocks(year) + (preload("res://scripts/christmas.gd").blocks() if year == 0 else []):          # (kept clear all year round: it's only where people stroll)
		if p.distance_to(Vector2(q[0], q[1])) < float(q[2]) + 0.8:
			return false
	for u: Array in UMBRELLAS if year == 0 else []:
		if p.distance_to(Vector2(u[0], u[1])) < 6.5:
			return false
	return true


func build() -> void:
	_seats()
	_beds()
	var spots: Array[Transform3D] = []
	for t in trees():
		var h := absi(hash(t))
		spots.append(Transform3D(Basis(Vector3.UP, float(h % 628) / 100.0).scaled(Vector3.ONE * (0.88 + float(h % 25) / 100.0)), _up(t)))
	for q: Array in town._many(Trees.tree_mesh("young", 0), spots, 200.0, 420.0):
		if not q[0] in _trees:
			_trees.append(q[0])
	if town.year == 0 and town.walk_season() in ["summer", "autumn"]:          # (nobody sits outside in the cold)
		_umbrellas()


func _up(p: Vector2, h := 0.0) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y) + h, p.y)


func _mesh(st: SurfaceTool, mat: Material, solid := false) -> MeshInstance3D:
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, mat)
	mi.visibility_range_end = 420.0
	add_child(mi)
	if solid:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = mi.mesh.create_trimesh_shape()
		(cs.shape as ConcavePolygonShape3D).backface_collision = true
		b.add_child(cs)
		add_child(b)
	return mi


func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st


## One board: its middle, half its length along x, half its height along y, half its thickness along z
func _board(st: SurfaceTool, o: Vector3, x: Vector3, y: Vector3, z: Vector3) -> void:
	for q: Array in [[x, y, z], [y, x, -z], [y, z, x], [z, y, -x], [z, x, y], [x, z, -y]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var n: Vector3 = q[2]
		town._quad(st, o + n - a - b, o + n - a + b, o + n + a + b, o + n + a - b)


func _seats() -> void:
	var stone := _begin()
	var wood := _begin()
	var steel := _begin()
	for s: float in seats(town.year):
		var mid := at(s, 0)
		var y: float = town.floor_at(mid.x, mid.y)
		var lo := y - 0.25
		for ring: Array in RINGS:
			var o := Vector2(s + float(ring[0]), ring[1])
			var open: float = 0.0 if ring[2] == 0.0 else 0.56          # (half the gap, as an angle)
			var n := 48
			for i in n:
				var a0: float = ring[2] + open + (TAU - open * 2.0) * i / n
				var a1: float = ring[2] + open + (TAU - open * 2.0) * (i + 1) / n
				var hi := y + (0.39 if i % 12 == 11 else 0.40)          # (the joints between the pieces; no higher than a step, so nobody's ever shut in a ring)
				var p: Array[Vector3] = []
				for q: Array in [[a0, R_IN], [a1, R_IN], [a1, R_OUT], [a0, R_OUT]]:
					var w := at(o.x + cos(q[0]) * float(q[1]), o.y + sin(q[0]) * float(q[1]))
					p.append(Vector3(w.x, 0, w.y))
				var t := Vector3.UP * hi
				var f := Vector3.UP * lo
				town._quad(stone, p[0] + t, p[1] + t, p[2] + t, p[3] + t)
				town._quad(stone, p[0] + f, p[1] + f, p[1] + t, p[0] + t)
				town._quad(stone, p[2] + f, p[3] + f, p[3] + t, p[2] + t)
				if open > 0.0 and i == 0:
					town._quad(stone, p[3] + f, p[0] + f, p[0] + t, p[3] + t)
				if open > 0.0 and i == n - 1:
					town._quad(stone, p[1] + f, p[2] + f, p[2] + t, p[1] + t)
			for m in [[PI * 0.5, 1], [PI * 1.02, 1], [PI * 1.5, 1], [PI * 0.02, 1]] if open == 0.0 else [[ring[2] + PI * 0.52, 1], [ring[2] + PI, 1], [ring[2] + PI * 1.48, 1]]:
				_seat(wood, steel, o, m[0], y + 0.40)
		for e: Array in [[RINGS[0], RINGS[1]], [RINGS[1], RINGS[2]]]:          # the short piece from one ring to the next
			var a := Vector2(e[0][0], e[0][1])
			var b := Vector2(e[1][0], e[1][1])
			var d := (b - a).normalized()
			var side := Vector2(-d.y, d.x) * 0.38
			var p: Array[Vector3] = []
			for q: Vector2 in [a + d * (R_OUT - 0.06) - side, a + d * (R_OUT - 0.06) + side, b - d * (R_OUT - 0.06) + side, b - d * (R_OUT - 0.06) - side]:
				var w := at(s + q.x, q.y)
				p.append(Vector3(w.x, 0, w.y))
			var t := Vector3.UP * (y + 0.395)
			var f := Vector3.UP * lo
			town._quad(stone, p[0] + t, p[1] + t, p[2] + t, p[3] + t)
			town._quad(stone, p[1] + f, p[2] + f, p[2] + t, p[1] + t)
			town._quad(stone, p[3] + f, p[0] + f, p[0] + t, p[3] + t)
	var pale: StandardMaterial3D = town._paintbox(Color(0.85, 0.81, 0.73), 0.75)
	pale.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(stone, pale, true)
	var brown: StandardMaterial3D = town._paintbox(Color(0.43, 0.25, 0.155), 0.55)
	brown.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(wood, brown)
	_mesh(steel, town._paintbox(Color(0.13, 0.13, 0.14), 0.45, 0.6))


## A wooden seat on a ring, its back to the outside: three boards to sit on, three to lean on, two arm rests
func _seat(wood: SurfaceTool, steel: SurfaceTool, o: Vector2, a: float, y: float) -> void:
	var c := at(o.x + cos(a) * 1.34, o.y + sin(a) * 1.34)
	var out2 := (SOUTH * cos(a) + EAST * sin(a)).normalized()
	var out := Vector3(out2.x, 0, out2.y)
	var t := Vector3(-out.z, 0, out.x)
	var p := Vector3(c.x, y, c.y)
	for j in 3:
		_board(wood, p + out * (0.12 - j * 0.155) + Vector3.UP * 0.045, t * 0.56, out * 0.070, Vector3.UP * 0.022)
	var up := (Vector3.UP + out * 0.16).normalized()
	for j in 3:
		_board(wood, p + out * 0.24 + up * (0.12 + j * 0.185), t * 0.56, up * 0.086, out * 0.024)
	for e: float in [-0.50, 0.50]:
		var b := p + t * e
		town._bar(steel, b + out * 0.27 + Vector3.UP * 0.34, b - out * 0.17 + Vector3.UP * 0.26, 0.014)
		town._bar(steel, b - out * 0.17 + Vector3.UP * 0.26, b - out * 0.23 + Vector3.UP * 0.03, 0.014)


## Round the trees and inside the seats: dark edging, soil, ornamental grasses, purple flowers
func _beds() -> void:
	var edge := _begin()
	var soil := _begin()
	var r := RandomNumberGenerator.new()
	r.seed = 2026
	var tufts: Array[Transform3D] = []
	var balls: Array[Transform3D] = []
	var spikes: Array[Transform3D] = []
	var spots := []
	for t in trees():
		spots.append([t, 1.9, 1.9])
	for q: Array in spots:
		var c: Vector2 = q[0]
		var y: float = town.floor_at(c.x, c.y)
		for i in 28:
			var p: Array[Vector2] = []
			for a: float in [TAU * i / 28.0, TAU * (i + 1) / 28.0]:
				for g: float in [0.0, 0.22]:
					p.append(c + SOUTH * cos(a) * (float(q[1]) + g) + EAST * sin(a) * (float(q[2]) + g))
			town._quad(edge, Vector3(p[0].x, y + 0.03, p[0].y), Vector3(p[1].x, y + 0.03, p[1].y), Vector3(p[3].x, y + 0.03, p[3].y), Vector3(p[2].x, y + 0.03, p[2].y))
			for v: Vector3 in [Vector3(c.x, y + 0.09, c.y), Vector3(p[0].x, y + 0.03, p[0].y), Vector3(p[2].x, y + 0.03, p[2].y)]:
				soil.add_vertex(v)
		for i in 44:
			var a := r.randf() * TAU
			var k := sqrt(r.randf_range(0.03, 0.92))
			var p := c + SOUTH * cos(a) * float(q[1]) * k + EAST * sin(a) * float(q[2]) * k
			var b := Basis(Vector3.UP, r.randf() * TAU)
			var o := Vector3(p.x, y + 0.05, p.y)
			tufts.append(Transform3D(b.scaled(Vector3(1.0, r.randf_range(0.7, 1.25), 1.0)), o))
			if i % 3 == 0:
				balls.append(Transform3D(b, o + Vector3(0.1, r.randf_range(0.5, 0.75), 0.0)))
			elif i % 3 == 1:
				spikes.append(Transform3D(b.scaled(Vector3(1.0, r.randf_range(0.8, 1.2), 1.0)), o))
	for q: Array in [[edge, Color(0.13, 0.13, 0.14)], [soil, Color(0.16, 0.12, 0.08)]]:
		var m: StandardMaterial3D = town._paintbox(q[1])
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mesh(q[0], m)
	for q: Array in [[_tuft(), tufts], [_ball(), balls], [_spike(), spikes]]:
		var from: int = town.get_child_count()
		town._many(q[0], q[1], 40.0, 90.0)
		for i in range(from, town.get_child_count()):
			var f := town.get_child(i) as GeometryInstance3D
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(_grass if q[1] == tufts else _flowers).append(f)
	var post := _begin()                                       # three stakes round every tree, and the black band that holds it
	var band := _begin()
	for t in trees():
		var o := _up(t)
		var turn := float(absi(hash(t)) % 100) / 16.0
		var p: Array[Vector3] = []
		for k in 3:
			var a := turn + TAU * k / 3.0
			p.append(o + Vector3(cos(a) * 0.55, 0, sin(a) * 0.55))
			town._bar(post, p[k] - Vector3.UP * 0.2, p[k] + Vector3.UP * 1.45, 0.045)
		for k in 3:
			town._bar(band, p[k] + Vector3.UP * 1.30, o + Vector3.UP * 1.36, 0.018)
	_mesh(post, town._paintbox(Color(0.56, 0.43, 0.29), 0.9))
	_mesh(band, town._paintbox(Color(0.05, 0.05, 0.05), 0.8))


## A tuft of thin grass bending outwards: 26 blades
func _tuft(dry := false) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 26:
		var a := TAU * i / 26.0 + float(i % 3)
		var d := Vector3(cos(a), 0, sin(a))
		var w := d.cross(Vector3.UP) * 0.011
		var h := 0.42 + 0.20 * float((i * 7) % 5) / 5.0
		var o := d * (0.03 + 0.02 * float(i % 4))
		var m := o + d * 0.10 + Vector3.UP * h * 0.7
		var e := o + d * (0.24 + 0.05 * float(i % 3)) + Vector3.UP * h
		var c := Color(0.50, 0.52, 0.26).lerp(Color(0.72, 0.64, 0.38), float((i * 5) % 7) / 7.0)
		if dry:                                                # (cut short by the winter)
			c = Color(0.62, 0.50, 0.33).lerp(Color(0.74, 0.64, 0.46), float((i * 5) % 7) / 7.0)
		st.set_normal(Vector3.UP)
		st.set_color(c.darkened(0.35))
		for v: Vector3 in [o - w, o + w]:
			st.add_vertex(v)
		st.set_color(c)
		st.add_vertex(m + w)
		st.set_color(c.darkened(0.35))
		st.add_vertex(o - w)
		st.set_color(c)
		for v: Vector3 in [m + w, m - w, m - w, m + w, e]:
			st.add_vertex(v)
	return _painted(st)


func _ball() -> Mesh:                                      # an allium: a purple globe on a stalk
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0.25, 0.38, 0.16))
	town._bar(st, Vector3(0, -0.6, 0), Vector3.ZERO, 0.007)
	st.set_color(Color(0.56, 0.22, 0.58))
	for i in 6:
		for s: float in [-1.0, 1.0]:
			var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0)) * 0.065
			var b := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0)) * 0.065
			for v: Vector3 in [a, b, Vector3.UP * 0.065 * s]:
				st.add_vertex(v)
	st.generate_normals()
	return _painted(st)


func _spike() -> Mesh:                                     # lavender-blue spikes
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var a := TAU * i / 7.0
		var e := Vector3(cos(a) * 0.17, 0.55 + 0.04 * float(i % 3), sin(a) * 0.17)
		st.set_color(Color(0.30, 0.42, 0.24))
		town._bar(st, Vector3.ZERO, e * 0.6, 0.006)
		st.set_color(Color(0.46, 0.40, 0.70))
		town._bar(st, e * 0.6, e, 0.017)
	st.generate_normals()
	return _painted(st)


func _painted(st: SurfaceTool) -> Mesh:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	var mesh := st.commit()
	mesh.surface_set_material(0, m)
	return mesh


## Winter: no flowers
func season(s: String) -> void:
	for f: Node3D in _flowers:
		f.visible = not s in ["winter", "bare"]
	if not _grass.is_empty():
		var g := _tuft(s in ["winter", "bare", "autumn"])
		for f: MultiMeshInstance3D in _grass:
			f.multimesh.mesh = g
	for t: MultiMeshInstance3D in _trees:
		t.multimesh.mesh = Trees.tree_mesh("young_bare" if s in ["winter", "bare"] else "young", 0)


var chairs: Array = []                  # [where, which way the table is]: street.gd seats people on them
## The restaurants' cream umbrellas, as wide as rooms, with tables under them
func _umbrellas() -> void:
	var cloth := _begin()
	var pole := _begin()
	var wood := _begin()
	for u: Array in UMBRELLAS:
		var round_: bool = u[3] == "round"
		for i in int(u[2]):
			var side := 2.35
			var c := Vector2(u[0], u[1]) + SOUTH * (float(i / 2) - (float(u[2]) / 2.0 - 1.0) * 0.5) * side * 2.0 + EAST * (float(i % 2) - 0.5) * side * 2.0
			if town.pixel(3, c.x, c.y).r > 0.02:
				continue
			var o := _up(c)
			var n := 8 if round_ else 4
			var rad := side * (1.06 if round_ else 1.40)
			town._bar(pole, o, o + Vector3.UP * 3.5, 0.045)
			for k in n:
				var p: Array[Vector3] = []
				for j in 2:
					var a := TAU * (k + j) / n + (0.0 if round_ else PI / 4)
					var d := SOUTH * cos(a) + EAST * sin(a)
					p.append(o + Vector3(d.x * rad, 2.55, d.y * rad))
				var top := o + Vector3.UP * 3.45
				for v: Vector3 in [top, p[1], p[0], top - Vector3.UP * 0.02, p[0], p[1]]:
					cloth.add_vertex(v)
				town._quad(cloth, p[0], p[1], p[1] - Vector3.UP * 0.22, p[0] - Vector3.UP * 0.22)
				town._quad(cloth, p[1], p[0], p[0] - Vector3.UP * 0.22, p[1] - Vector3.UP * 0.22)
			for e: float in [-1.0, 1.0]:                    # two tables, four chairs
				var t := o + Vector3(EAST.x, 0, EAST.y) * e * 1.15
				for h: float in [0.72, 0.745]:
					for k in 8:
						var a := TAU * k / 8.0
						var b := TAU * (k + 1) / 8.0
						for v: Vector3 in [t + Vector3(0, h, 0), t + Vector3(cos(a) * 0.42, h, sin(a) * 0.42), t + Vector3(cos(b) * 0.42, h, sin(b) * 0.42)] if h > 0.73 else [t + Vector3(0, h, 0), t + Vector3(cos(b) * 0.42, h, sin(b) * 0.42), t + Vector3(cos(a) * 0.42, h, sin(a) * 0.42)]:
							wood.add_vertex(v)
				town._bar(pole, t, t + Vector3.UP * 0.72, 0.03)
				for g: float in [-1.0, 1.0]:
					var ch := t + Vector3(SOUTH.x, 0, SOUTH.y) * g * 0.78
					var back := Vector3(SOUTH.x, 0, SOUTH.y) * g * 0.2
					chairs.append([ch, -SOUTH * g])
					var sd := Vector3(EAST.x, 0, EAST.y) * 0.2
					for h: float in [0.44, 0.46]:
						town._quad(wood, ch + sd + back + Vector3.UP * h, ch - sd + back + Vector3.UP * h, ch - sd - back + Vector3.UP * h, ch + sd - back + Vector3.UP * h)
					for l: Vector3 in [sd + back, sd - back, -sd + back, -sd - back]:
						town._bar(pole, ch + l, ch + l + Vector3.UP * (0.9 if l.dot(back) > 0.0 else 0.45), 0.014)
					town._bar(wood, ch + sd + back + Vector3.UP * 0.8, ch - sd + back + Vector3.UP * 0.8, 0.05)
	var cream: StandardMaterial3D = town._paintbox(Color(0.93, 0.89, 0.80), 0.95)
	cream.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(cloth, cream)
	_mesh(pole, town._paintbox(Color(0.13, 0.13, 0.13), 0.5, 0.4))
	var w: StandardMaterial3D = town._paintbox(Color(0.36, 0.23, 0.14))
	w.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(wood, w)
