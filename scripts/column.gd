extends Node3D
## The Column of Our Lady on the Rynek (1725 to 1727), after the owner's photographs of 30 December 2026: a three-cornered base with scrolls at its corners, a saint standing on each of them,
## a shaft of clouds with angels' heads looking out, Our Lady on top with the child and a ring of golden stars; round it an iron fence with six sides on a stone kerb.
## The statues are the game's own people (folk.gd), turned to stone. /root/Town/Column, wherever the map's Rynek has it. Which saint stands where isn't checked.

const Folk := preload("res://scripts/folk.gd")
const FRONT := 3.67                                         # which way the front looks (an angle on the map: south-west, a little to the south)

var town: Node3D
var stone: StandardMaterial3D
var gold: StandardMaterial3D
var _st: SurfaceTool


func build() -> void:
	stone = town._paintbox(Color(0.80, 0.72, 0.60), 0.95)
	stone.albedo_texture = _grain()
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.6
	gold = town._paintbox(Color(0.86, 0.64, 0.25), 0.35, 0.85)
	_begin()
	# from the ground up: [how high, how far out the corners are, how wide they are (half)]
	_loft([[-0.4, 3.35, 1.15], [0.95, 3.30, 1.12], [1.02, 3.10, 1.02], [1.95, 3.02, 0.98], [2.05, 2.80, 0.88], [2.18, 2.42, 0.62], [3.80, 2.36, 0.60], [3.92, 2.52, 0.66], [4.05, 2.80, 0.78], [4.32, 2.86, 0.80], [4.42, 2.68, 0.74]])
	_loft([[4.40, 1.55, 0.46], [4.75, 1.42, 0.40], [5.15, 1.12, 0.34], [5.70, 0.98, 0.32], [6.10, 1.06, 0.34], [6.20, 1.24, 0.42], [6.42, 1.28, 0.44], [6.50, 1.05, 0.40]])
	_loft([[6.48, 0.80, 0.36], [6.70, 0.72, 0.34], [7.85, 0.66, 0.32], [7.95, 0.86, 0.40], [8.15, 0.92, 0.42], [8.25, 0.70, 0.36]])
	for k in 3:                                             # the scrolls down the corners, a big one below and a small one above
		var d := _dir(FRONT + PI / 3 + TAU * k / 3.0)
		var t := Vector3(-d.z, 0, d.x)
		for q: Array in [[2.62, 2.58, 0.40, 0.66], [2.62, 2.58, 0.16, 0.70], [2.50, 3.58, 0.24, 0.66], [2.50, 3.58, 0.09, 0.70], [1.30, 4.72, 0.30, 0.36], [1.05, 5.98, 0.18, 0.34]]:
			_roll(d * float(q[0]) + Vector3.UP * float(q[1]), t, q[2], q[3])
		var f := _dir(FRONT + TAU * k / 3.0)                  # a panel on every side, with letters on the front one
		var u := Vector3(-f.z, 0, f.x)
		_slab(f * 1.955 + Vector3.UP * 3.0, u * 0.92, Vector3.UP * 0.62, f * 0.05)
		_slab(f * 1.16 + Vector3.UP * 5.45, u * 0.36, Vector3.UP * 0.44, f * 0.10)          # a coat of arms
		_slab(f * 1.20 + Vector3.UP * 6.0, u * 0.22, Vector3.UP * 0.12, f * 0.10)
	_done(stone)
	_begin()
	var f0 := _dir(FRONT)
	var u0 := Vector3(-f0.z, 0, f0.x)
	for i in 6:                                              # (gilded lines: nobody can read them any more)
		var x := -0.62
		var j := 0
		while x < 0.62:
			var w := 0.05 + 0.02 * float((i * 5 + j * 3) % 4)
			if (i * 7 + j * 5) % 6 > 0:
				_slab(f0 * 2.01 + Vector3.UP * (3.42 - i * 0.16) + u0 * (x + w), u0 * w, Vector3.UP * 0.032, f0 * 0.006)
			x += w * 2.0 + 0.035
			j += 1
	_done(gold)
	_clouds()
	for k in 3:                                             # the saints
		var a := FRONT + PI / 3 + TAU * k / 3.0
		_saint(["heavy", "monk", "guard"][k], [4, 11, 7][k], _dir(a) * 2.05 + Vector3.UP * 4.40, a, 2.35, ["lance", "", "sword"][k] if k != 1 else "")
	_saint("monk", 3, Vector3.UP * 13.05, FRONT, 2.05, "")
	_saint("monk", 8, Vector3.UP * 13.98 + _dir(FRONT) * 0.26 + _dir(FRONT + PI / 2) * 0.24, FRONT, 0.72, "")          # the child on her arm
	_saint("monk", 5, Vector3.UP * 11.75 + _dir(FRONT - PI / 2) * 0.78, FRONT - 0.7, 0.85, "")
	_saint("monk", 6, Vector3.UP * 13.05 + _dir(FRONT + PI / 2) * 0.52, FRONT + 0.6, 0.95, "")
	_begin()                                                # her stars
	var side := _dir(FRONT + PI / 2)
	var mid := Vector3.UP * 15.02
	for i in 24:
		var a := TAU * i / 24.0
		var b := TAU * (i + 1) / 24.0
		town._bar(_st, mid + side * cos(a) * 0.36 + Vector3.UP * sin(a) * 0.36, mid + side * cos(b) * 0.36 + Vector3.UP * sin(b) * 0.36, 0.014)
		if i % 2 == 0:
			for h: Vector3 in [side * 0.055, Vector3.UP * 0.055, (side + Vector3.UP) * 0.035]:
				var c := mid + side * cos(a) * 0.37 + Vector3.UP * sin(a) * 0.37
				town._bar(_st, c - h, c + h, 0.012)
	_done(gold)
	_fence()
	_solid()


## Old sandstone: fine grain, darker streaks and stains
static func _grain() -> ImageTexture:
	var a := FastNoiseLite.new()
	a.seed = 9
	a.frequency = 0.012
	a.fractal_octaves = 5
	var im := Image.create(256, 256, false, Image.FORMAT_RGB8)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for y in 256:
		for x in 256:
			var u := x / 256.0
			var v := y / 256.0
			var n := lerpf(lerpf(a.get_noise_2d(x, y), a.get_noise_2d(x - 256, y), u), lerpf(a.get_noise_2d(x, y - 256), a.get_noise_2d(x - 256, y - 256), u), v)
			var g := clampf(0.92 + n * 0.38, 0.66, 1.0) * r.randf_range(0.95, 1.0)
			im.set_pixel(x, y, Color(g, g * 0.985, g * 0.96))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func _dir(a: float) -> Vector3:                       # (an angle on the map: 0 north, a quarter turn east)
	return Vector3(sin(a), 0, -cos(a))


func _begin() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_st.set_smooth_group(-1)


func _done(mat: Material) -> void:
	_st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = _st.commit()
	mi.mesh.surface_set_material(0, mat)
	add_child(mi)


## A three-cornered block with its corners cut off, level upon level
func _loft(rings: Array) -> void:
	var at := func(q: Array) -> PackedVector3Array:
		var out := PackedVector3Array()
		for k in 3:
			var d := _dir(FRONT + PI / 3 + TAU * k / 3.0)
			var t := Vector3(-d.z, 0, d.x) * float(q[2])
			out.append(d * float(q[1]) - t + Vector3.UP * float(q[0]))
			out.append(d * float(q[1]) + t + Vector3.UP * float(q[0]))
		return out
	for i in rings.size() - 1:
		var a: PackedVector3Array = at.call(rings[i])
		var b: PackedVector3Array = at.call(rings[i + 1])
		for k in 6:
			var n := (k + 1) % 6
			town._quad(_st, a[k], a[n], b[n], b[k])
	var top: PackedVector3Array = at.call(rings[-1])
	for k in range(1, 5):
		for v: Vector3 in [top[0], top[k], top[k + 1]]:
			_st.add_vertex(v)


## A roll of stone, its axis along t
func _roll(o: Vector3, t: Vector3, r: float, half: float) -> void:
	var u := Vector3.UP
	var w := t.cross(u)
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		var p := (u * sin(a) + w * cos(a)) * r
		var q := (u * sin(b) + w * cos(b)) * r
		town._quad(_st, o + p - t * half, o + q - t * half, o + q + t * half, o + p + t * half)
		for s: float in [-1.0, 1.0]:
			var c := o + t * half * s
			for v: Vector3 in [c, c + (p if s > 0.0 else q), c + (q if s > 0.0 else p)]:
				_st.add_vertex(v)


func _slab(o: Vector3, x: Vector3, y: Vector3, z: Vector3) -> void:
	for q: Array in [[x, y, z], [y, x, -z], [y, z, x], [z, y, -x], [z, x, y], [x, z, -y]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var n: Vector3 = q[2]
		town._quad(_st, o + n - a - b, o + n - a + b, o + n + a + b, o + n + a - b)


## The shaft: rolls of cloud, close together, and little winged heads looking out of them
func _clouds() -> void:
	var puff := SphereMesh.new()
	puff.radius = 1.0
	puff.height = 2.0
	puff.radial_segments = 18
	puff.rings = 9
	puff.material = stone
	var lumps: Array[Transform3D] = []
	var wings: Array[Transform3D] = []
	var r := RandomNumberGenerator.new()
	r.seed = 1727
	for i in 15:
		var y := 8.35 + i * 0.325
		var wide := lerpf(0.60, 0.40, i / 14.0)
		for k in 4:
			var a := TAU * k / 4.0 + i * 0.83 + r.randf_range(-0.2, 0.2)
			var s := wide * r.randf_range(0.72, 1.0)
			lumps.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(s, s * r.randf_range(0.55, 0.75), s)), position + _dir(a) * wide * 0.52 + Vector3.UP * y))
		if i % 2 == 1:
			for k in 2:
				var a := FRONT + (k - 0.5) * 2.0 + i * 1.1
				var p := position + _dir(a) * wide * 1.36 + Vector3.UP * (y + 0.1)
				lumps.append(Transform3D(Basis().scaled(Vector3(0.115, 0.14, 0.115)), p))
				lumps.append(Transform3D(Basis().scaled(Vector3(0.10, 0.07, 0.10)), p + Vector3.UP * 0.10))
				for s: float in [-1.0, 1.0]:
					var t := _dir(a + PI / 2) * s
					wings.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3(0.15, 0.055, 0.03)), p + t * 0.17 - Vector3.UP * 0.10))
	town._many(puff, lumps, 200.0, 900.0)
	var leaf: SphereMesh = puff.duplicate()
	leaf.material = gold
	town._many(leaf, wings, 200.0, 220.0)
	_begin()
	town._bar(_st, Vector3.UP * 8.1, Vector3.UP * 13.2, 0.42)
	_slab(Vector3.UP * 13.0, Vector3.RIGHT * 0.42, Vector3.UP * 0.10, Vector3.BACK * 0.42)
	_done(stone)


## Somebody of the game's own people, in stone
func _saint(kind: String, n: int, at: Vector3, a: float, tall: float, holds: String) -> void:
	var f := Folk.new()
	f.setup(kind, n)
	add_child(f)
	f.position = at
	f.rotation.y = PI - a
	if holds != "" and Folk.Arms.LIST.any(func(q: Dictionary) -> bool: return q["id"] == holds):
		f.hold(holds)
	f.scale = Vector3.ONE * tall / 1.8
	f._process(0.4)
	f._process(0.4)
	f.set_process(false)
	for mi: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = stone
		mi.visibility_range_end = 500.0
		mi.layers = 1


func _fence() -> void:
	_begin()
	for i in 6:                                             # the kerb it stands on
		var a := Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6))
		var b := Vector3(cos((i + 1) * TAU / 6), 0, sin((i + 1) * TAU / 6))
		var u := Vector3.UP * 0.17
		town._quad(_st, a * 5.22 - Vector3.UP * 0.4, b * 5.22 - Vector3.UP * 0.4, b * 5.22 + u, a * 5.22 + u)
		town._quad(_st, a * 5.22 + u, b * 5.22 + u, b * 4.72 + u, a * 4.72 + u)
		for q: Array in [[Vector3.ZERO, a * 4.72 + u * 0.7, b * 4.72 + u * 0.7]]:
			for v: Vector3 in [q[0] + u * 0.7, q[1], q[2]]:
				_st.add_vertex(v)
	var m: StandardMaterial3D = stone.duplicate()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_done(m)
	_begin()
	for i in 6:
		var a := Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6)) * 5.0
		var b := Vector3(cos((i + 1) * TAU / 6), 0, sin((i + 1) * TAU / 6)) * 5.0
		var d := (b - a).normalized()
		for h: float in [0.26, 0.50, 1.05]:
			town._bar(_st, a + Vector3.UP * h, b + Vector3.UP * h, 0.017)
		for j in 24:
			var p := a.lerp(b, j / 24.0)
			town._bar(_st, p + Vector3.UP * 0.15, p + Vector3.UP * (1.42 if j == 0 else (1.24 if j % 2 == 0 else 1.10)), 0.034 if j == 0 else 0.011)
			if j == 0:                                           # a knob on every corner post
				town._bar(_st, p + Vector3.UP * 1.38, p + Vector3.UP * 1.50, 0.055)
			elif j % 2 == 0:                                      # a spear's point, and curls on both sides of it
				town._bar(_st, p + Vector3.UP * 1.20, p + Vector3.UP * 1.27, 0.026)
			var q := a.lerp(b, (j + 0.5) / 24.0) + Vector3.UP * 0.38          # rings along the bottom
			for k in 8:
				var e := TAU * k / 8.0
				var g := TAU * (k + 1) / 8.0
				town._bar(_st, q + (d * cos(e) + Vector3.UP * sin(e)) * 0.092, q + (d * cos(g) + Vector3.UP * sin(g)) * 0.092, 0.008)
	_done(town._paintbox(Color(0.05, 0.05, 0.055), 0.5, 0.5))


func _solid() -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 4.95
	cyl.height = 3.0
	cs.shape = cyl
	body.add_child(cs)
	body.position = Vector3.UP
	add_child(body)
	var post := CollisionShape3D.new()
	var tall := CylinderShape3D.new()
	tall.radius = 1.1
	tall.height = 15.0
	post.shape = tall
	post.position = Vector3.UP * 6.5
	body.add_child(post)
