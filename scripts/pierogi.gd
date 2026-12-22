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


## Lying flat: the fold along x, the crimped edge towards -z (away from whoever holds it), the middle at 0
static func mesh(bites := 0) -> ArrayMesh:
	if _kept.has(bites):
		return _kept[bites]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far := [1.0, 0.42, -0.12, -0.55][bites] as float      # eaten from the right
	var nx := 26
	var ns := 9
	var p := func(i: int, j: int, up: float) -> Vector3:
		var x := lerpf(-1.0, far, float(i) / nx)
		var s := float(j) / ns
		if bites > 0:                                      # teeth marks
			x -= (1.0 - pow(absf(s * 2.0 - 1.0), 2.0)) * 0.13 * pow(float(i) / nx, 8.0) + 0.02 * absf(sin(s * 14.0)) * pow(float(i) / nx, 12.0)
		var round_ := sqrt(maxf(0.0, 1.0 - x * x))
		var deep := round_ * (1.0 + (0.05 * sin(acos(clampf(x, -1.0, 1.0)) * 19.0) if j == ns else 0.0))
		var fat := 0.42 * pow(round_, 0.7) * pow(sin(PI * clampf(0.10 + s * 0.98, 0.0, 1.0)), 0.75) if j < ns - 1 else 0.035
		return Vector3(x * WIDE, fat * up * WIDE, (0.42 - s * deep * 1.05) * WIDE)
	var col := func(i: int, j: int) -> Color:
		var c := Color(0.95, 0.88, 0.68)
		if j >= ns - 1:
			c = Color(0.90, 0.80, 0.56) if i % 2 == 0 else Color(0.97, 0.91, 0.74)
		elif absi(hash([i, j])) % 11 == 0:                     # where the pan has browned it
			c = Color(0.86, 0.66, 0.36)
		return c
	for up: float in [1.0, -1.0]:
		st.set_smooth_group(1 if up > 0.0 else 2)
		for i in nx:
			for j in ns:
				for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
					st.set_color(col.call(q[0], q[1]))
					st.add_vertex(p.call(q[0], q[1], up))
	st.set_smooth_group(-1)
	for i in nx:                                               # the fold
		for q: Array in [[i, 1.0], [i + 1, 1.0], [i + 1, -1.0], [i, 1.0], [i + 1, -1.0], [i, -1.0]]:
			st.set_color(Color(0.95, 0.88, 0.68))
			st.add_vertex(p.call(q[0], 0, q[1]))
	if bites > 0:                                              # what's inside: potato and white cheese
		for j in ns:
			for q: Array in [[j, 1.0], [j + 1, 1.0], [j + 1, -1.0], [j, 1.0], [j + 1, -1.0], [j, -1.0]]:
				st.set_color(Color(0.98, 0.93, 0.76).darkened(0.04 * float(absi(hash([j, q[0]])) % 3)))
				st.add_vertex(p.call(nx, q[0], q[1]))
	for i in 9:                                                # fried onion on top
		var x := -0.72 + 0.17 * i
		if x > far - 0.12:
			break
		var o := Vector3(x * WIDE, WIDE * (0.42 * pow(sqrt(1.0 - x * x), 0.7) + 0.006), (0.12 - 0.20 * float(absi(hash([i, 5])) % 5) * 0.25) * WIDE)
		var t := Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 0.035
		var w := Vector3(-t.z, 0, t.x) * 0.3
		for v: Vector3 in [o - t - w, o + t - w, o + t + w + Vector3.UP * 0.008, o - t - w, o + t + w + Vector3.UP * 0.008, o - t + w]:
			st.set_color(Color(0.66, 0.38, 0.12))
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
	var n := 0
	for ring_ in 5:
		n += maxi(1, int(TAU * (1.08 - ring_ * 0.26) / 0.42))
	mm.instance_count = n
	var i := 0
	var ring := 0
	while i < n:
		var r := maxf(0.0, 1.08 - ring * 0.26)
		var k := mini(n - i, maxi(1, int(TAU * r / 0.42)))
		for q in k:
			var a := TAU * q / k + ring * 0.4
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, -0.35), Vector3(cos(a) * r, 0.76 + ring * 0.19, sin(a) * r)))
			i += 1
		ring += 1
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	root.add_child(mi)
	return root
