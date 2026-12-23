extends Node3D
## The bodies of the beasts in the hunts (asked: a moth man at the canal bridge, a sasquatch in the forest, bears, witches): what isn't shaped like a person, or a horse. Built from folk.gd's
## tubes and painted by its shader, and moved here: wings beat, legs run, a blow lands. fighter.gd puts one inside a fighter of its kind and tells it how fast it's going (pace) and what it does.

const Folk := preload("res://scripts/folk.gd")
const A_HAIR := Folk.A_HAIR
const A_HIDE := Folk.A_HIDE

static var _made := {}
static var _glow: StandardMaterial3D
static var _wing_mat: StandardMaterial3D

var kind := ""
var pace := 0.0
var lift := 0.0                    # how high it is off the ground
var _t := 0.0
var _step := 0.0
var _hit := 0.0                    # a blow: 1 when it begins, down to 0
var _hit_len := 0.7
var _parts := {}                   # name -> [Node3D]
var _dead := false


## How tall, how thick, where its heart is, and above what height a hit is in the head
const SIZE := {"mothman": [2.3, 0.55, 1.5, 1.85], "bigfoot": [2.6, 0.62, 1.6, 2.15], "bear": [1.5, 0.75, 0.95, 1.25], "wolf": [1.0, 0.45, 0.6, 0.85], "basilisk": [2.2, 0.75, 1.2, 1.75]}


func setup(k: String, n := 0) -> void:
	kind = k
	_t = float(absi(n) % 17) * 0.7
	match k:
		"mothman": _moth()
		"bigfoot": _foot()
		"bear": _paws(Color(0.27, 0.18, 0.11, A_HAIR), 1.0, 1.0)
		"wolf": _paws(Color(0.40, 0.38, 0.35, A_HAIR).darkened(0.06 * float(absi(n) % 4)), 0.62, 0.52)
		"basilisk": _lizard()


func _piece(key: String, make: Callable, at := Vector3.ZERO, to: Node3D = null) -> Node3D:
	if not _made.has(key):
		var st := Folk._new()
		make.call(st)
		_made[key] = Folk._done(st)
	var pivot := Node3D.new()
	pivot.position = at
	(to if to else self).add_child(pivot)
	var mi := MeshInstance3D.new()
	mi.mesh = _made[key]
	mi.visibility_range_end = 320.0
	pivot.add_child(mi)
	return pivot


func _keep(nm: String, p: Node3D) -> Node3D:
	if not _parts.has(nm):
		_parts[nm] = []
	_parts[nm].append(p)
	return p


## An eye that burns in the dark
func _eye(at: Vector3, r: float, c: Color, to: Node3D) -> void:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.vertex_color_use_as_albedo = true
		_glow.albedo_color = Color(2.6, 2.6, 2.6)            # (brighter than white: it blooms)
	var key := "eye %s %.3f" % [c.to_html(), r]
	if not _made.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		preload("res://scripts/face.gd").ball(st, Vector3.ZERO, Vector3.ONE * r, c, 12, 8)
		st.generate_normals()
		var m := st.commit()
		m.surface_set_material(0, _glow)
		_made[key] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _made[key]
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(mi)


func _shine(at: Vector3, c: Color, far: float, how: float, to: Node3D) -> void:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = far
	l.light_energy = how
	l.shadow_enabled = false
	l.position = at
	to.add_child(l)


# ------------------------------------------------------------------ the moth man: grey, no neck, eyes like a car's back lights
func _moth() -> void:
	var fur := Color(0.20, 0.19, 0.20, A_HAIR)
	var body := _keep("body", _piece("moth_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(0.72, 0.10, 0.09, fur), Folk._y(0.90, 0.20, 0.17, fur), Folk._y(1.25, 0.27, 0.22, fur.lightened(0.05)), Folk._y(1.60, 0.33, 0.25, fur.lightened(0.10)), Folk._y(1.86, 0.27, 0.22, fur.lightened(0.05)), Folk._y(2.04, 0.17, 0.16, fur), Folk._y(2.13, 0.03, 0.03, fur)], 3), 20)
		for i in 26:                                       # a ruff of long fur round the shoulders
			var a := TAU * i / 26.0
			var o := Vector3(cos(a) * 0.29, 1.66 + 0.05 * float(i % 3), sin(a) * 0.23)
			Folk._loft(st, [[o, Vector3(0.05, 0, 0), Vector3(0, 0, 0.05), fur.lightened(0.18)], [o + Vector3(cos(a) * 0.12, -0.22, sin(a) * 0.10), Vector3(0.006, 0, 0), Vector3(0, 0, 0.006), fur.lightened(0.05)]], 5)
		for s: float in [-1.0, 1.0]:                       # feelers, like combs
			var last := Vector3(0.06 * s, 2.05, -0.10)
			for i in 6:
				var now := last + Vector3(0.05 * s, 0.075 - 0.012 * i, -0.02)
				Folk._loft(st, [[last, Vector3(0.010, 0, 0), Vector3(0, 0, 0.010), fur], [now, Vector3(0.008, 0, 0), Vector3(0, 0, 0.008), fur]], 5)
				for d: float in [-1.0, 1.0]:
					Folk._loft(st, [[now, Vector3(0.005, 0, 0), Vector3(0, 0, 0.005), fur], [now + Vector3(0.05 * d, 0.03, 0.03), Vector3(0.002, 0, 0), Vector3(0, 0, 0.002), fur]], 4)
				last = now))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.115 * s, 1.88, -0.200), 0.075, Color(1.0, 0.06, 0.03), body)
		var w := _keep("wing_l" if s < 0.0 else "wing_r", Node3D.new())
		w.position = Vector3(0.14 * s, 1.62, 0.14)
		body.add_child(w)
		var mi := MeshInstance3D.new()
		mi.mesh = _wing(s)
		mi.visibility_range_end = 400.0
		w.add_child(mi)
		_keep("leg", _piece("moth_leg", func(st: SurfaceTool) -> void:
			Folk._loft(st, [Folk._y(0.05, 0.085, 0.085, fur), Folk._y(-0.35, 0.055, 0.060, fur), Folk._y(-0.70, 0.030, 0.034, fur.darkened(0.3)), Folk._y(-0.76, 0.028, 0.03, fur.darkened(0.4))], 10)
			for t in 3:
				Folk._loft(st, [[Vector3(0.03 * (t - 1), -0.74, -0.02), Vector3(0.012, 0, 0), Vector3(0, 0.012, 0), Color(0.07, 0.06, 0.06, A_HIDE)], [Vector3(0.06 * (t - 1), -0.80, -0.16), Vector3(0.003, 0, 0), Vector3(0, 0.003, 0), Color(0.07, 0.06, 0.06, A_HIDE)]], 5), Vector3(0.10 * s, 0.82, 0), body))
	_shine(Vector3(0, 1.86, -0.9), Color(1.0, 0.10, 0.05), 6.0, 1.5, body)


## A moth's wing, front and hind, with a pattern like two more eyes
func _wing(s: float) -> Mesh:
	var key := "moth_wing%d" % int(s)
	if _made.has(key):
		return _made[key]
	if _wing_mat == null:
		_wing_mat = StandardMaterial3D.new()
		_wing_mat.vertex_color_use_as_albedo = true
		_wing_mat.vertex_color_is_srgb = true
		_wing_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_wing_mat.roughness = 0.95
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge := [[0.0, 0.10], [0.5, 0.62], [1.2, 1.05], [2.0, 1.25], [2.45, 1.10], [2.35, 0.62], [2.05, 0.10], [1.75, -0.12], [1.70, -0.55], [1.45, -1.05], [1.05, -1.30], [0.65, -1.15], [0.30, -0.65], [0.0, -0.25]]
	var tint := func(p: Vector2) -> Color:
		var d := p.length()
		var c := Color(0.27, 0.25, 0.24).lerp(Color(0.44, 0.40, 0.36), 0.5 + 0.5 * sin(d * 9.0 + p.y * 3.0))
		for q: Array in [[Vector2(1.55, 0.55), 0.26], [Vector2(1.05, -0.65), 0.20]]:
			var r: float = p.distance_to(q[0]) / float(q[1])
			if r < 1.0:
				c = Color(0.05, 0.04, 0.05) if r < 0.45 else (Color(0.72, 0.42, 0.12) if r < 0.75 else Color(0.80, 0.74, 0.60))
		return c.darkened(0.35 * smoothstep(1.9, 2.5, d))
	var n := 12
	for i in edge.size() - 1:
		var a := Vector2(edge[i][0], edge[i][1])
		var b := Vector2(edge[i + 1][0], edge[i + 1][1])
		for j in n:
			var k0 := float(j) / n
			var k1 := float(j + 1) / n
			for m in 4:
				var f0 := m / 4.0
				var f1 := (m + 1) / 4.0
				var q := [a.lerp(b, f0) * k0, a.lerp(b, f0) * k1, a.lerp(b, f1) * k1, a.lerp(b, f1) * k0]
				for v: int in [0, 1, 2, 0, 2, 3]:
					var p: Vector2 = q[v]
					st.set_color(tint.call(p))
					st.add_vertex(Vector3(p.x * s, p.y, 0.05 * sin(p.x * 2.2) + 0.03 * p.length()))
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _wing_mat)
	_made[key] = mesh
	return mesh


# ------------------------------------------------------------------ the big one in the wood
func _foot() -> void:
	var fur := Color(0.33, 0.20, 0.12, A_HAIR)
	var skin := Color(0.26, 0.17, 0.13, Folk.A_SKIN)
	var body := _keep("body", _piece("foot_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(1.02, 0.26, 0.22, fur), Folk._y(1.20, 0.34, 0.28, fur), Folk._y(1.50, 0.37, 0.30, fur.lightened(0.04)), Folk._y(1.80, 0.43, 0.30, fur.lightened(0.06)), Folk._y(2.00, 0.36, 0.27, fur, 0, -0.03), Folk._y(2.12, 0.20, 0.20, fur, 0, -0.07)], 3), 22)
		_shag(st, 60, 1.05, 2.02, 0.40, 0.30, fur), Vector3.ZERO))
	var head := _keep("head", _piece("foot_head", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(-0.06, 0.13, 0.14, fur), Folk._y(0.03, 0.15, 0.17, fur, 0, -0.02), Folk._y(0.14, 0.155, 0.17, fur, 0, -0.01), Folk._y(0.27, 0.12, 0.14, fur, 0, 0.02), Folk._y(0.39, 0.05, 0.06, fur, 0, 0.05), Folk._y(0.42, 0.01, 0.01, fur, 0, 0.05)], 3), 18)          # (a head that comes to a point, as they all say)
		Folk._loft(st, Folk._smooth([Folk._z(-0.13, 0.105, 0.115, skin, 0.09), Folk._z(-0.18, 0.095, 0.105, skin, 0.085), Folk._z(-0.215, 0.062, 0.060, skin, 0.055), Folk._z(-0.225, 0.02, 0.02, skin, 0.05)], 2), 16)
		Folk._loft(st, [[Vector3(-0.095, 0.155, -0.185), Vector3(0, 0.022, 0), Vector3(0, 0, -0.03), fur.darkened(0.25)], [Vector3(0.0, 0.150, -0.205), Vector3(0, 0.024, 0), Vector3(0, 0, -0.03), fur.darkened(0.25)], [Vector3(0.095, 0.155, -0.185), Vector3(0, 0.022, 0), Vector3(0, 0, -0.03), fur.darkened(0.25)]], 8)
		Folk._loft(st, [[Vector3(-0.045, 0.022, -0.222), Vector3(0, 0.006, 0), Vector3(0, 0, -0.008), Color(0.10, 0.05, 0.05)], [Vector3(0.045, 0.022, -0.222), Vector3(0, 0.006, 0), Vector3(0, 0, -0.008), Color(0.10, 0.05, 0.05)]], 6)
		for s: float in [-1.0, 1.0]:
			Folk._ball(st, Vector3(0.018 * s, 0.075, -0.228), Vector3(0.012, 0.009, 0.008), Color(0.07, 0.04, 0.04), 6), Vector3(0, 2.10, -0.10), body))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.047 * s, 0.112, -0.200), 0.017, Color(0.90, 0.50, 0.12), head)
		_keep("arm", _piece("foot_arm", func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.08, 0.05, 0.06, fur), Folk._y(0.0, 0.14, 0.15, fur), Folk._y(-0.35, 0.115, 0.125, fur), Folk._y(-0.62, 0.090, 0.10, fur), Folk._y(-0.98, 0.085, 0.09, fur, 0, -0.10)], 3), 14)
			_shag(st, 26, -0.95, 0.0, 0.10, 0.11, fur)
			Folk._ball(st, Vector3(0, -1.08, -0.15), Vector3(0.075, 0.11, 0.095), skin, 10)
			for i in 4:
				Folk._loft(st, [[Vector3(0.045 - 0.03 * i, -1.13, -0.17), Vector3(0.017, 0, 0), Vector3(0, 0, 0.018), skin], [Vector3(0.045 - 0.03 * i, -1.27, -0.20), Vector3(0.013, 0, 0), Vector3(0, 0, 0.013), skin.darkened(0.15)]], 6), Vector3(0.44 * s, 1.88, 0), body))
		_keep("leg", _piece("foot_leg", func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.06, 0.16, 0.17, fur), Folk._y(-0.40, 0.145, 0.155, fur), Folk._y(-0.72, 0.105, 0.115, fur), Folk._y(-1.00, 0.095, 0.105, fur)], 3), 14)
			_shag(st, 26, -0.98, 0.0, 0.13, 0.14, fur)
			Folk._loft(st, [Folk._z(0.12, 0.05, 0.05, skin, -1.03), Folk._z(0.0, 0.085, 0.06, skin, -1.03), Folk._z(-0.20, 0.105, 0.045, skin, -1.05), Folk._z(-0.32, 0.085, 0.03, skin, -1.06), Folk._z(-0.36, 0.03, 0.02, skin, -1.065)], 10), Vector3(0.17 * s, 1.08, 0), body))          # (the feet)


## Tufts of long hair all round something, so that its outline isn't smooth
static func _shag(st: SurfaceTool, n: int, y0: float, y1: float, rx: float, rz: float, c: Color) -> void:
	for i in n * 3:
		var h := absi(hash([i, n]))
		var a := TAU * float(h % 360) / 360.0
		var y := lerpf(y0, y1, float((h / 360) % 100) / 100.0)
		var o := Vector3(cos(a) * rx * 0.93, y, sin(a) * rz * 0.93)
		Folk._loft(st, [[o, Vector3(0.028, 0, 0), Vector3(0, 0, 0.028), c.darkened(0.03 * float(h % 3))], [o + Vector3(cos(a) * rx * 0.14, -0.15, sin(a) * rz * 0.14), Vector3(0.003, 0, 0), Vector3(0, 0, 0.003), c.darkened(0.08)]], 4, false)


# ------------------------------------------------------------------ on four legs: a bear, a wolf. how big, and how heavy it is for its size
func _paws(fur: Color, big: float, fat: float) -> void:
	var bear := kind == "bear"
	var dark := fur.darkened(0.4)
	var up := 0.95 if bear else 0.98
	var wide := 0.36 * fat / 1.0 if bear else 0.21
	scale = Vector3.ONE * big * (1.12 if bear else 1.0)
	var body := _keep("body", _piece("paws_body_%s_%s" % [kind, fur.to_html()], func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(0.78, 0.08, 0.10, fur, up - 0.02), Folk._z(0.62, wide * 0.80, wide * 0.95, fur, up - 0.02), Folk._z(0.20, wide * 0.98, wide * 1.12, fur, up - 0.05), Folk._z(-0.25, wide, wide * 1.18, fur, up), Folk._z(-0.55, wide * 0.80, wide * 0.98, fur, up + 0.08), Folk._z(-0.72, wide * 0.5, wide * 0.62, fur, up + 0.12)], 3), 18)
		for i in 170:                                      # rough fur along the back and sides
			var h := absi(hash([i, kind]))
			var a := PI * float(h % 180) / 180.0
			var z := lerpf(0.65, -0.55, float((h / 180) % 100) / 100.0)
			var o := Vector3(cos(a) * wide * 0.96, up + sin(a) * wide * 1.05, z)
			Folk._loft(st, [[o, Vector3(0.024, 0, 0), Vector3(0, 0.024, 0), fur.darkened(0.03 * float(h % 3))], [o + Vector3(cos(a) * 0.03, sin(a) * 0.02 - 0.03, 0.12), Vector3(0.003, 0, 0), Vector3(0, 0.003, 0), fur.darkened(0.08)]], 4, false)
		if bear:
			Folk._ball(st, Vector3(0, up + 0.02, 0.80), Vector3(0.06, 0.06, 0.06), dark, 8)
		else:                                              # a brush of a tail
			Folk._loft(st, Folk._smooth([[Vector3(0, up, 0.74), Vector3(0.04, 0, 0), Vector3(0, 0.04, 0), fur], [Vector3(0, up - 0.18, 1.02), Vector3(0.075, 0, 0), Vector3(0, 0.07, 0.03), fur], [Vector3(0, up - 0.48, 1.18), Vector3(0.05, 0, 0), Vector3(0, 0.03, 0.04), dark], [Vector3(0, up - 0.60, 1.20), Vector3(0.006, 0, 0), Vector3(0, 0, 0.006), dark]], 2), 10)))
	var head := _keep("head", _piece("paws_head_%s_%s" % [kind, fur.to_html()], func(st: SurfaceTool) -> void:
		var k := 1.0 if bear else 0.78
		Folk._loft(st, Folk._smooth([Folk._z(0.16, 0.20 * k, 0.22 * k, fur, -0.04), Folk._z(-0.02, 0.185 * k, 0.185 * k, fur), Folk._z(-0.15, 0.160 * k, 0.150 * k, fur), Folk._z(-0.22, 0.110 * k, 0.105 * k, fur.lightened(0.12), -0.040), Folk._z(-0.345, 0.078 * k, 0.074 * k, fur.lightened(0.10), -0.055), Folk._z(-0.385, 0.03, 0.03, fur, -0.05)], 3), 16)
		Folk._ball(st, Vector3(0, -0.022, -0.375), Vector3(0.036, 0.027, 0.024), Color(0.03, 0.03, 0.03, 0.25), 8)
		Folk._loft(st, Folk._smooth([Folk._z(-0.20, 0.060 * k, 0.03, dark, -0.125), Folk._z(-0.31, 0.050 * k, 0.020, dark, -0.148), Folk._z(-0.36, 0.02, 0.01, dark, -0.150)], 2), 10)          # the jaw, open a little
		for s: float in [-1.0, 1.0]:
			if bear:
				Folk._ball(st, Vector3(0.145 * s, 0.155, -0.01), Vector3(0.060, 0.062, 0.028), fur.darkened(0.1), 10)
			else:
				Folk._loft(st, [[Vector3(0.080 * s, 0.11, 0.0), Vector3(0.042, 0, 0), Vector3(0, 0, 0.018), fur], [Vector3(0.105 * s, 0.27, 0.02), Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), dark]], 6)
			for i in 3:                                     # teeth
				Folk._loft(st, [[Vector3((0.034 - 0.006 * i) * s, -0.095, -0.245 - 0.040 * i), Vector3(0.008, 0, 0), Vector3(0, 0, 0.008), Color(0.92, 0.90, 0.80, 0.25)], [Vector3((0.034 - 0.006 * i) * s, -0.135, -0.250 - 0.040 * i), Vector3(0.001, 0, 0), Vector3(0, 0, 0.001), Color(0.92, 0.90, 0.80, 0.25)]], 5), Vector3(0, up + 0.16, -0.82), body))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3((0.078 if bear else 0.062) * s, 0.075 if bear else 0.055, -0.178), 0.019 if bear else 0.017, Color(0.05, 0.03, 0.02) if bear else Color(1.0, 0.78, 0.22), head)
	for q: Array in [[-1.0, -0.46], [1.0, -0.46], [-1.0, 0.52], [1.0, 0.52]]:
		_keep("paw", _piece("paws_leg_%s_%s_%d" % [kind, fur.to_html(), int(q[1] > 0.0)], func(st: SurfaceTool) -> void:
			var r := 0.135 if bear else 0.075
			var back := 0.06 if q[1] > 0.0 else 0.0
			Folk._loft(st, Folk._smooth([Folk._y(0.08, r * 0.9, r * 1.2, fur), Folk._y(-0.16, r, r * 1.15, fur), Folk._y(-0.48, r * 0.70, r * 0.74, fur, 0, back), Folk._y(-0.82, r * 0.66, r * 0.70, fur.darkened(0.15))], 3), 12)
			Folk._loft(st, [Folk._z(0.09, r * 0.6, 0.05, dark, -0.87), Folk._z(-0.06, r * 0.95, 0.06, dark, -0.87), Folk._z(-0.18, r * 0.75, 0.035, dark, -0.895)], 10)
			for i in 4:                                    # claws
				Folk._loft(st, [[Vector3(r * 0.5 * (i - 1.5) / 1.5, -0.89, -0.17), Vector3(0.010, 0, 0), Vector3(0, 0.010, 0), Color(0.12, 0.10, 0.08, 0.25)], [Vector3(r * 0.55 * (i - 1.5) / 1.5, -0.93, -0.17 - (0.09 if bear else 0.05)), Vector3(0.002, 0, 0), Vector3(0, 0.002, 0), Color(0.12, 0.10, 0.08, 0.25)]], 5), Vector3(float(q[0]) * wide * 0.62, up - 0.03, q[1]), body))


# ------------------------------------------------------------------ the basilisk: a cock's head and legs, a snake's tail, scales all over
func _lizard() -> void:
	var scale_ := Color(0.20, 0.36, 0.20, 0.57)             # (0.57: the rings the shader draws on mail are very good scales)
	var pale := Color(0.62, 0.58, 0.32, 0.57)
	var red := Color(0.72, 0.07, 0.06)
	var gold := Color(0.86, 0.62, 0.14, A_HIDE)
	var body := _keep("body", _piece("liz_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(0.60, 0.16, 0.17, scale_, 0.92), Folk._z(0.25, 0.34, 0.36, scale_, 1.00), Folk._z(-0.10, 0.36, 0.40, scale_, 1.05), Folk._z(-0.38, 0.24, 0.30, scale_, 1.20), Folk._z(-0.46, 0.12, 0.15, scale_, 1.34)], 3), 20)
		Folk._loft(st, Folk._smooth([[Vector3(0, 1.22, -0.30), Vector3(0.22, 0, 0), Vector3(0, 0.12, 0.18), scale_], [Vector3(0, 1.52, -0.50), Vector3(0.15, 0, 0), Vector3(0, 0.05, 0.14), scale_], [Vector3(0, 1.80, -0.50), Vector3(0.12, 0, 0), Vector3(0, -0.02, 0.12), scale_], [Vector3(0, 1.95, -0.52), Vector3(0.11, 0, 0), Vector3(0, -0.03, 0.11), scale_]], 3), 14)
		for i in 9:                                        # a crest of spines down the neck and back
			var t := i / 8.0
			var o := Vector3(0, lerpf(1.92, 1.38, t), lerpf(-0.36, 0.35, t))
			Folk._loft(st, [[o, Vector3(0.018, 0, 0), Vector3(0, 0.02, 0.055), red.darkened(0.2)], [o + Vector3(0, 0.17, 0.10), Vector3(0.002, 0, 0), Vector3(0, 0, 0.004), red]], 5)
		for s: float in [-1.0, 1.0]:                       # stumps of wings
			for i in 6:
				Folk._feather(st, Transform3D(Basis.from_euler(Vector3(0.30 + 0.12 * i, 0.5 * s, -0.5 * s)), Vector3(0.28 * s, 1.22 - 0.05 * i, -0.05 + 0.06 * i)), 0.50 + 0.05 * i, 0.13, Color(0.42, 0.16, 0.07, A_HAIR).darkened(0.05 * i), Vector3.RIGHT, Vector3.UP)))
	var from := body
	for i in 7:                                            # the tail, in pieces, so that it can swing
		var r := lerpf(0.17, 0.025, i / 6.0)
		var r2 := lerpf(0.17, 0.025, (i + 1) / 7.0)
		from = _keep("tail", _piece("liz_tail%d" % i, func(st: SurfaceTool) -> void:
			Folk._loft(st, [Folk._z(-0.04, r, r, scale_ if i % 2 == 0 else pale), Folk._z(0.40, r2, r2, scale_ if i % 2 == 0 else pale)], 12), Vector3(0, 0.92, 0.56) if i == 0 else Vector3(0, 0, 0.36), from))
	var head := _keep("head", _piece("liz_head", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(0.12, 0.10, 0.11, scale_), Folk._z(-0.02, 0.145, 0.150, scale_), Folk._z(-0.16, 0.115, 0.115, scale_), Folk._z(-0.22, 0.065, 0.065, gold, -0.01)], 3), 14)
		Folk._loft(st, [[Vector3(0, 0.00, -0.18), Vector3(0.060, 0, 0), Vector3(0, 0.050, 0), gold], [Vector3(0, -0.02, -0.33), Vector3(0.036, 0, 0), Vector3(0, 0.030, 0), gold], [Vector3(0, -0.09, -0.43), Vector3(0.005, 0, 0), Vector3(0, 0.005, 0), gold.darkened(0.3)]], 10)          # the beak
		for i in 5:                                        # the comb
			var o := Vector3(0, 0.12 - 0.015 * absf(i - 1.5), -0.13 + 0.065 * i)
			Folk._loft(st, [[o, Vector3(0.020, 0, 0), Vector3(0, 0, 0.045), red], [o + Vector3(0, 0.12 + 0.03 * sin(i * 1.3), 0.02), Vector3(0.012, 0, 0), Vector3(0, 0, 0.024), red], [o + Vector3(0, 0.16 + 0.03 * sin(i * 1.3), 0.025), Vector3(0.002, 0, 0), Vector3(0, 0, 0.004), red]], 8)
		for s: float in [-1.0, 1.0]:                       # wattles
			Folk._loft(st, [[Vector3(0.035 * s, -0.07, -0.18), Vector3(0.014, 0, 0), Vector3(0, 0, 0.03), red], [Vector3(0.04 * s, -0.17, -0.17), Vector3(0.022, 0, 0), Vector3(0, 0, 0.035), red], [Vector3(0.04 * s, -0.23, -0.17), Vector3(0.004, 0, 0), Vector3(0, 0, 0.008), red]], 8), Vector3(0, 2.02, -0.54), body))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.118 * s, 0.045, -0.100), 0.046, Color(1.0, 0.86, 0.10), head)
		_keep("leg", _piece("liz_leg", func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.10, 0.10, 0.14, scale_), Folk._y(-0.16, 0.12, 0.16, scale_), Folk._y(-0.42, 0.050, 0.060, gold, 0, 0.06), Folk._y(-0.86, 0.034, 0.040, gold, 0, -0.02)], 3), 12)
			for q: Array in [[-0.10, -0.24], [0.0, -0.30], [0.10, -0.24], [0.0, 0.14]]:          # a cock's foot
				Folk._loft(st, [[Vector3(0, -0.88, -0.02), Vector3(0.030, 0, 0), Vector3(0, 0.026, 0), gold], [Vector3(q[0], -0.93, q[1]), Vector3(0.018, 0, 0), Vector3(0, 0.016, 0), gold], [Vector3(float(q[0]) * 1.2, -0.96, float(q[1]) * 1.3), Vector3(0.003, 0, 0), Vector3(0, 0.003, 0), Color(0.1, 0.08, 0.05, 0.25)]], 7), Vector3(0.22 * s, 0.97, 0.05), body))
	var stare := OmniLight3D.new()                          # its look, when it's about to kill with it
	stare.light_color = Color(1.0, 0.90, 0.20)
	stare.omni_range = 16.0
	stare.light_energy = 0.0
	stare.position = Vector3(0, 2.05, -1.1)
	add_child(stare)
	_keep("stare", stare)


# ------------------------------------------------------------------ moving
func strike(secs: float) -> void:
	_hit = 1.0
	_hit_len = maxf(0.2, secs)


func fall(dir: Vector3) -> void:
	if _dead:
		return
	_dead = true
	var t := create_tween().set_parallel()
	t.tween_property(self, "rotation:z", (1.45 if dir.dot(global_basis.x) > 0.0 else -1.45), 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:y", 0.35 if kind in ["bear", "wolf"] else 0.25, 0.7)
	for w: Node3D in _parts.get("wing_l", []) + _parts.get("wing_r", []):
		t.tween_property(w, "rotation", Vector3(0, 0.2, 0), 0.7)
	for l: Node in find_children("*", "OmniLight3D", true, false):
		t.tween_property(l, "light_energy", 0.0, 1.2)


func _process(dt: float) -> void:
	if _dead:
		return
	_t += dt
	_step += dt * (1.5 + pace * (1.7 if kind == "wolf" else 1.25))
	_hit = maxf(0.0, _hit - dt / _hit_len)
	var run := clampf(pace / 3.0, 0.0, 1.0)
	var blow := sin(PI * minf(1.0, (1.0 - _hit) * 1.15)) if _hit > 0.0 else 0.0
	var body: Node3D = _parts["body"][0]
	match kind:
		"mothman":
			var fast := 9.0 if lift > 0.6 else 2.0
			var beat := sin(_t * fast) * (0.62 if lift > 0.6 else 0.06) + (0.15 if lift > 0.6 else 1.15)
			_parts["wing_l"][0].rotation = Vector3(0, -beat, 0.08)
			_parts["wing_r"][0].rotation = Vector3(0, beat, -0.08)
			body.rotation.x = -0.45 * clampf(pace / 9.0, 0.0, 1.0) - 0.5 * blow
			body.position.y = sin(_t * fast - 0.6) * (0.10 if lift > 0.6 else 0.0)
			for i in 2:
				_parts["leg"][i].rotation.x = (0.35 + 0.1 * sin(_t * 2.0 + i) - 1.1 * blow) if lift > 0.6 else sin(_step * 1.4 + PI * i) * 0.5 * run
		"bigfoot":
			for i in 2:
				_parts["leg"][i].rotation.x = sin(_step * 1.3 + PI * i) * 0.62 * run
				_parts["arm"][i].rotation = Vector3(-sin(_step * 1.3 + PI * i) * 0.55 * run + 0.12 + 2.5 * blow, 0, (0.14 if i == 1 else -0.14) * (1.0 - blow))
			body.rotation.x = -0.16 * run - 0.25 * blow
			body.position.y = absf(cos(_step * 1.3)) * 0.05 * run
			_parts["head"][0].rotation = Vector3(0.05, sin(_t * 0.6) * 0.25 * (1.0 - run), 0)
		"bear", "wolf":
			var stand := blow if kind == "bear" else 0.0       # a bear gets up on its hind legs to hit
			for i in 4:
				var a: float = _step * 1.35 + [0.0, 0.5, PI, PI + 0.5][i]
				_parts["paw"][i].rotation.x = sin(a) * 0.70 * run - (1.1 * stand if i < 2 else -0.75 * stand)
			body.rotation.x = 0.75 * stand + sin(_step * 1.35) * 0.06 * run
			body.position = Vector3(0, absf(sin(_step * 1.35)) * 0.07 * run + 0.35 * stand, -0.45 * blow if kind == "wolf" else 0.0)
			_parts["head"][0].rotation = Vector3(-0.55 * stand + 0.12 * sin(_t * 0.9) * (1.0 - run) - (0.4 * blow if kind == "wolf" else 0.0), sin(_t * 0.5) * 0.3 * (1.0 - run), 0)
		"basilisk":
			for i in 2:
				_parts["leg"][i].rotation.x = sin(_step * 1.5 + PI * i) * 0.6 * run
			body.position.y = absf(cos(_step * 1.5)) * 0.05 * run
			_parts["head"][0].position.z = -0.54 - 0.06 * sin(_step * 3.0) * run - 0.28 * blow          # (it nods as it walks, like any hen)
			_parts["head"][0].rotation = Vector3(-0.3 * blow, sin(_t * 0.8) * 0.3 * (1.0 - run) * (1.0 - blow), 0)
			for i in _parts["tail"].size():
				_parts["tail"][i].rotation = Vector3(0.05 if i > 2 else -0.10, sin(_t * 2.2 - i * 0.7) * 0.20, 0)
			(_parts["stare"][0] as OmniLight3D).light_energy = 7.0 * blow


## About to look at you, or at anybody: told by fighter.gd, so that everybody sees it coming
func glare(secs: float) -> void:
	strike(secs)
