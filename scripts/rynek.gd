extends Node3D
## The Rynek as it is since the autumn of 2026 (asked): pale sandstone in the middle, eighteen young plane trees in round beds of grasses and flowers, and two very
## large curved seats of white concrete with wooden backs (11.5 m by 4.2 m, eleven pieces each), one on each side of the Column of Our Lady; the restaurants' big umbrellas.
## Sizes and numbers from the town's own announcements and the local papers; exactly where each thing stands is my reading of them. Today, 2027 and 2032 only: town.new_rynek().
## /root/Town/Rynek. The paving is in shaders/ground.gdshader ("rynek").

const Trees := preload("res://scripts/battle/props_trees.gd")
const COLUMN := Vector2(-1.0, 3.5)
const SOUTH := Vector2(-0.24, 0.971)                       # along the square, and across it
const EAST := Vector2(0.971, 0.24)
const SEATS := [-12.5, 13.0]                                # how far along from the column the two seats' middles are
const UMBRELLAS := [[16.0, 12.5, 4, "round"], [10.0, 38.0, 4, "tent"], [-22.5, 37.0, 4, "round"], [-19.5, 1.5, 4, "tent"], [-21.5, 17.5, 6, "tent"]]

var town: Node3D
var _flowers: Array = []
var _trees: Array = []


static func at(along: float, across: float) -> Vector2:
	return COLUMN + SOUTH * along + EAST * across


## Where the trees stand: [x, z]
static func trees() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 9:
		for s: float in [-1.0, 1.0]:
			out.append(at(-35.5 + i * 7.0, s * (8.6 + 0.5 * float(i % 2))))
	return out


## (in 2032 the feast's long table stands where the southern seat was)
static func seats(year: int) -> Array:
	return [SEATS[0]] if year == 2032 else SEATS


## Along one seat, k 0 to 1: a bean-shaped ring, open at one end
static func _ring(k: float) -> Vector2:
	var a := lerpf(0.30, TAU - 0.30, k)
	return Vector2(cos(a) * 5.35, sin(a) * 1.70 * (0.74 + 0.26 * cos(a) * cos(a)))


## Things to walk round: [x, z, how wide]
static func blocks(year: int) -> Array:
	var out := []
	for s: float in seats(year):
		for i in 9:                                         # (the whole ring: nobody needs to get inside it)
			for j: float in [-1.0, 0.0, 1.0]:
				var p := at(s - 5.0 + i * 1.25, j * 1.3)
				out.append([p.x, p.y, 1.2])
	for t in trees():
		out.append([t.x, t.y, 0.6])
	return out


static func is_open(p: Vector2, year: int) -> bool:
	if p.distance_to(COLUMN) < 6.2:
		return false
	for q: Array in blocks(year):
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
	if town.year == 0:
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


func _seats() -> void:
	var stone := _begin()
	var wood := _begin()
	var steel := _begin()
	for s: float in seats(town.year):
		var n := 66
		var inner: Array[Vector2] = []
		var outer: Array[Vector2] = []
		for i in n + 1:
			var k := float(i) / n
			var d := (_ring(minf(k + 0.004, 1.0)) - _ring(maxf(k - 0.004, 0.0))).normalized().orthogonal() * 0.395
			var c := _ring(k)
			for q: Array in [[inner, c + d], [outer, c - d]]:
				(q[0] as Array).append(at(s + (q[1] as Vector2).x, (q[1] as Vector2).y))
		var y: float = town.floor_at(at(s, 0).x, at(s, 0).y)
		var lo := y - 0.25
		var hi := y + 0.45
		for i in n:
			if i % 6 == 5:                                  # (the joints between the eleven pieces)
				hi = y + 0.44
			else:
				hi = y + 0.45
			var a := inner[i]
			var b := inner[i + 1]
			var c := outer[i + 1]
			var d := outer[i]
			town._quad(stone, Vector3(a.x, hi, a.y), Vector3(b.x, hi, b.y), Vector3(c.x, hi, c.y), Vector3(d.x, hi, d.y))
			town._quad(stone, Vector3(a.x, lo, a.y), Vector3(b.x, lo, b.y), Vector3(b.x, hi, b.y), Vector3(a.x, hi, a.y))
			town._quad(stone, Vector3(c.x, lo, c.y), Vector3(d.x, lo, d.y), Vector3(d.x, hi, d.y), Vector3(c.x, hi, c.y))
		for e: Array in [[inner[0], outer[0]], [outer[n], inner[n]]]:
			town._quad(stone, Vector3(e[0].x, lo, e[0].y), Vector3(e[1].x, lo, e[1].y), Vector3(e[1].x, y + 0.45, e[1].y), Vector3(e[0].x, y + 0.45, e[0].y))
		for m in 11:                                        # a wooden seat with a back on every piece
			var k := (m + 0.5) / 11.0
			var c2 := _ring(k)
			var along2 := (_ring(k + 0.004) - _ring(k - 0.004)).normalized()
			var out2 := -along2.orthogonal()
			if out2.dot(c2) < 0.0:
				out2 = -out2
			if m % 3 == 1:                                  # (some look in, at the grass)
				out2 = -out2
			var t := Vector3((SOUTH * along2.x + EAST * along2.y).x, 0, (SOUTH * along2.x + EAST * along2.y).y)
			var o := Vector3((SOUTH * out2.x + EAST * out2.y).x, 0, (SOUTH * out2.x + EAST * out2.y).y)
			var p := Vector3(at(s + c2.x, c2.y).x, y + 0.45, at(s + c2.x, c2.y).y)
			for j in 4:
				var q := p + o * (0.27 - j * 0.16) + Vector3.UP * 0.035
				town._bar(wood, q - t * 0.72, q + t * 0.72, 0.035)
				town._bar(wood, q - t * 0.72 + Vector3.RIGHT * 0.001 + o * 0.07, q + t * 0.72 + o * 0.07, 0.034)
			for j in 4:
				var q := p - o * (0.30 + j * 0.035) + Vector3.UP * (0.13 + j * 0.13)
				town._bar(wood, q - t * 0.72, q + t * 0.72, 0.045)
			for e: float in [-0.62, 0.62]:
				town._bar(steel, p - o * 0.27 + t * e, p - o * 0.44 + t * e + Vector3.UP * 0.58, 0.018)
	_mesh(stone, town._paintbox(Color(0.84, 0.80, 0.71), 0.7), true)
	_mesh(wood, town._paintbox(Color(0.66, 0.47, 0.25), 0.7))
	_mesh(steel, town._paintbox(Color(0.35, 0.35, 0.36), 0.4, 0.8))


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
	for s: float in seats(town.year):
		spots.append([at(s, 0), 4.4, 0.75])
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
			_flowers.append(f)


## A tuft of thin grass bending outwards: 26 blades
func _tuft() -> Mesh:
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
