extends RefCounted
## Giant pierogi (asked: seen in the hand, eaten by big crowds, and too big on purpose). mesh(bites): one of them, 0 to 3 bites gone; heap(): a platter of them.
## Folk.snack() puts one in somebody's hands, level.gd _crowd() brings the crowd to every victory, walker/arms.gd bite() is yours.

const WIDE := 0.37                    # half as long as it is: a real one would be 0.04
static var _kept := {}
static var _mat: StandardMaterial3D


static func dough() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = true
		_mat.roughness = 0.32                       # butter
		_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat


const RIM := 0.75                     # how far out the belly goes; the rest is the thin edge, pressed together in pleats
const PLEATS := 10.0


## Lying flat: the fold along x, the pleated edge towards -z (away from whoever holds it), the middle at 0. A plump half-moon, as a real one is
static func mesh(bites := 0) -> ArrayMesh:
	if _kept.has(bites):
		return _kept[bites]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far := [1.0, 0.42, -0.12, -0.55][bites] as float      # eaten from the right
	var nx := 70
	var ns := 13                                               # 0 the fold, 9 where the belly ends, 13 the edge
	var last := acos(-far)
	var p := func(i: int, j: int, up: float) -> Vector3:
		var a := last * float(i) / nx                          # round the half-moon
		var x := -cos(a)
		var s := (float(j) / 9.0 * RIM) if j <= 9 else lerpf(RIM, 1.0, (j - 9) / 4.0)
		if bites > 0:                                          # teeth marks
			x -= (1.0 - pow(absf(s * 2.0 - 1.0), 2.0)) * 0.13 * pow(float(i) / nx, 8.0) + 0.02 * absf(sin(s * 14.0)) * pow(float(i) / nx, 12.0)
		var round_ := sqrt(maxf(0.0, 1.0 - x * x))
		var out := clampf((s - RIM) / (1.0 - RIM), 0.0, 1.0)  # how far into the edge
		var wave := sin(a * PLEATS * 2.0)
		var deep := pow(round_, 0.85) * (1.0 + 0.018 * wave * out)
		var q := s / RIM                                       # across the belly: round at the fold, fullest a little behind the middle, down to the edge
		q = (q - 0.42) / (0.42 if q < 0.42 else 0.58)
		var fat := 0.0 if out > 0.0 else 0.46 * pow(round_, 0.55) * pow(maxf(0.0, 1.0 - pow(absf(q), 2.3)), 0.5)
		var y := fat * (1.0 if up > 0.0 else -0.62) + 0.022 * up * smoothstep(0.0, 0.12, round_)          # (flatter underneath: it lay in a pan)
		y += (0.050 * wave * sqrt(out) + 0.03 * out) * smoothstep(0.0, 0.35, round_)                                  # the pleats, up and down
		return Vector3(x * WIDE, y * WIDE, (0.42 - s * deep * 1.05) * WIDE)
	var col := func(i: int, j: int, up: float) -> Color:
		var c := Color(0.97, 0.80, 0.47)
		var x := -cos(last * float(i) / nx)
		if j >= 10:                                            # the edge: paler in the hollows, crisp on the ridges
			return Color(0.98, 0.84, 0.55).lerp(Color(0.80, 0.52, 0.22), smoothstep(0.35, 1.0, sin(last * float(i) / nx * PLEATS * 2.0)) * (0.35 + 0.15 * (j - 10)))
		var brown := 0.0                                       # fried in butter: brown where it lay in the pan
		for k: Array in [[-0.42, 3.4, 0.34], [0.12, 4.6, 0.42], [0.55, 3.0, 0.28], [-0.05, 2.0, 0.25]]:
			brown = maxf(brown, 1.0 - Vector2(x - k[0], (j - k[1]) * 0.105).length() / float(k[2]))
		return c.lerp(Color(0.74, 0.43, 0.14), clampf(brown * (1.5 if up > 0.0 else 2.4), 0.0, 0.78))
	st.set_smooth_group(1)
	for up: float in [1.0, -1.0]:
		for i in nx:
			for j in ns:
				for q: Array in ([[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]] if up > 0.0 else [[i, j], [i + 1, j + 1], [i + 1, j], [i, j], [i, j + 1], [i + 1, j + 1]]):
					st.set_color(col.call(q[0], q[1], up))
					st.add_vertex(p.call(q[0], q[1], up))
	st.set_smooth_group(-1)
	for i in nx:                                               # the outside of the edge
		for q: Array in [[i, 1.0], [i + 1, 1.0], [i + 1, -1.0], [i, 1.0], [i + 1, -1.0], [i, -1.0]]:
			st.set_color(Color(0.94, 0.80, 0.52))
			st.add_vertex(p.call(q[0], ns, q[1]))
	if bites > 0:                                              # what's inside: potato and white cheese
		for j in ns:
			for q: Array in [[j, 1.0], [j + 1, 1.0], [j + 1, -1.0], [j, 1.0], [j + 1, -1.0], [j, -1.0]]:
				st.set_color(Color(0.99, 0.95, 0.80).darkened(0.05 * float(absi(hash([j, q[0]])) % 3)))
				st.add_vertex(p.call(nx, q[0], q[1]))
	for i in 11:                                               # fried onion and crisp bacon on top
		var x := -0.62 + 0.125 * i
		if x > far - 0.12:
			break
		var j := 2 + absi(hash([i, 5])) % 5
		var o: Vector3 = p.call(int(acos(-x) / last * nx), j, 1.0) + Vector3.UP * 0.006
		var bacon := i % 3 == 1
		var t := Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * (0.013 if bacon else 0.034)
		var w := Vector3(-t.z, 0, t.x) * (0.8 if bacon else 0.26)
		var h := Vector3.UP * (0.017 if bacon else 0.009)
		var c := Color(0.55, 0.17, 0.10) if bacon else Color(0.70, 0.40, 0.11)
		var e: Array[Vector3] = [o - t - w, o + t - w, o + t + w, o - t + w]
		for k in 4:                                            # a small slab: its sides and its top
			var a0 := e[k]
			var b0 := e[(k + 1) % 4]
			for v: Vector3 in [a0, b0, b0 + h, a0, b0 + h, a0 + h]:
				st.set_color(c.darkened(0.25))
				st.add_vertex(v)
		for v: Vector3 in [e[0] + h, e[1] + h, e[2] + h, e[0] + h, e[2] + h, e[3] + h]:
			st.set_color(c)
			st.add_vertex(v)
	st.generate_normals()
	var m := st.commit()
	m.surface_set_material(0, dough())
	_kept[bites] = m
	return m


## A platter as wide as a cartwheel, with a hill of them on it
static func heap() -> Node3D:
	var root := Node3D.new()
	var plate := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.45
	c.bottom_radius = 1.15
	c.height = 0.10
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.93, 0.93, 0.95)
	pm.roughness = 0.2
	c.material = pm
	plate.mesh = c
	plate.position.y = 0.62
	root.add_child(plate)
	var leg := MeshInstance3D.new()
	var l := CylinderMesh.new()
	l.top_radius = 0.5
	l.bottom_radius = 0.6
	l.height = 0.6
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.36, 0.23, 0.13)
	l.material = lm
	leg.mesh = l
	leg.position.y = 0.3
	root.add_child(leg)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh(0)
	var put: Array[Transform3D] = []                       # piled up as they fell, the pleats outwards, each of them to be seen
	var g := RandomNumberGenerator.new()
	g.seed = 1217
	for q: Array in [[1.06, 10, 0.76, 0.05], [0.74, 7, 0.86, 0.20], [0.80, 8, 0.99, 0.28], [0.46, 5, 1.13, 0.30], [0.36, 4, 1.32, 0.40], [0.0, 1, 1.50, 0.12]]:
		for k: int in q[1]:
			var a := TAU * (k + g.randf_range(-0.10, 0.10)) / float(q[1]) + float(q[2]) * 5.0
			var b := Basis(Vector3.UP, -PI * 0.5 - a + g.randf_range(-0.38, 0.38)) * Basis(Vector3.RIGHT, -float(q[3]) + g.randf_range(-0.10, 0.10)) * Basis(Vector3.BACK, g.randf_range(-0.16, 0.16))
			put.append(Transform3D(b, Vector3(cos(a) * float(q[0]), float(q[2]) + g.randf_range(-0.02, 0.03), sin(a) * float(q[0]))))
	mm.instance_count = put.size()
	for i in put.size():
		mm.set_instance_transform(i, put[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	root.add_child(mi)
	return root
