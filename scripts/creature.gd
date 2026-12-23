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
var _breath := 0.0                 # the dragon's fire: seconds left, of which this many are flames
var _breath_out := 1.0
var _full := 0.0                   # and how much of the lake is inside him: 0 to 1
var _belly := 0.0


## How tall, how thick, where its heart is, and above what height a hit is in the head
const SIZE := {"mothman": [2.3, 0.55, 1.5, 1.85], "bigfoot": [2.6, 0.62, 1.6, 2.15], "bear": [1.5, 0.75, 0.95, 1.25], "wolf": [1.0, 0.45, 0.6, 0.85], "basilisk": [2.2, 0.75, 1.2, 1.75],
	"leszy": [3.3, 0.60, 2.0, 2.75], "bies": [2.0, 0.42, 1.4, 1.78], "smok": [3.0, 1.35, 1.9, 3.4]}


func setup(k: String, n := 0) -> void:
	kind = k
	_t = float(absi(n) % 17) * 0.7
	match k:
		"mothman": _moth()
		"bigfoot": _foot()
		"bear": _paws(Color(0.27, 0.18, 0.11, A_HAIR), 1.0, 1.0)
		"wolf": _paws(Color(0.40, 0.38, 0.35, A_HAIR).darkened(0.06 * float(absi(n) % 4)), 0.62, 0.52)
		"basilisk": _lizard()
		"leszy": _tree()
		"bies": _devil()
		"smok": _smok()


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


# ------------------------------------------------------------------ the leszy: the lord of the forest, as old as the oaks and made of the same stuff
func _tree() -> void:
	var bark := Color(0.29, 0.23, 0.16, A_HIDE)
	var pale := Color(0.42, 0.34, 0.23, A_HIDE)
	var moss := Color(0.25, 0.36, 0.13, A_HAIR)
	var leaf := Color(0.52, 0.34, 0.08, A_HAIR)
	var body := _keep("body", _piece("tree_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(1.30, 0.24, 0.20, bark), Folk._y(1.55, 0.33, 0.26, bark.darkened(0.1)), Folk._y(1.95, 0.36, 0.28, bark), Folk._y(2.35, 0.47, 0.32, pale), Folk._y(2.62, 0.40, 0.27, bark), Folk._y(2.78, 0.17, 0.16, bark)], 3), 16)
		for i in 26:                                       # ridges of bark, up and down
			var a := TAU * i / 26.0
			var h := absi(hash([i, "bark"]))
			var y0 := 1.35 + 0.02 * float(h % 20)
			var o := func(y: float) -> Vector3: return Vector3(cos(a) * lerpf(0.30, 0.44, (y - 1.3) / 1.3), y, sin(a) * lerpf(0.23, 0.31, (y - 1.3) / 1.3))
			Folk._loft(st, [[o.call(y0), Vector3(0.028, 0, 0), Vector3(0, 0, 0.028), bark.darkened(0.25)], [o.call(y0 + 0.5), Vector3(0.036, 0, 0), Vector3(0, 0, 0.036), pale.darkened(0.1 * float(h % 3))], [o.call(minf(2.55, y0 + 1.0)), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), bark]], 5)
		_shag(st, 36, 2.30, 2.70, 0.46, 0.31, moss)          # moss on his shoulders, and leaves in it
		for i in 34:
			var h := absi(hash([i, "leaf"]))
			var a := TAU * float(h % 360) / 360.0
			Folk._ball(st, Vector3(cos(a) * 0.50, 2.45 + 0.012 * float((h / 7) % 22), sin(a) * 0.34), Vector3(0.065, 0.022, 0.05), leaf.lerp(Color(0.62, 0.16, 0.06, A_HAIR), 0.3 * float(h % 4)), 6)))
	var head := _keep("head", _piece("tree_head", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(-0.10, 0.12, 0.13, bark), Folk._y(0.02, 0.17, 0.18, bark, 0, -0.03), Folk._y(0.20, 0.20, 0.20, pale, 0, -0.02), Folk._y(0.38, 0.17, 0.17, bark), Folk._y(0.46, 0.06, 0.06, bark)], 3), 16)
		Folk._loft(st, Folk._smooth([Folk._y(0.24, 0.028, 0.03, pale, 0, -0.205), Folk._y(0.14, 0.038, 0.055, pale, 0, -0.225), Folk._y(0.06, 0.045, 0.05, bark, 0, -0.215)], 2), 8)          # a nose like a knot in the wood
		Folk._loft(st, [[Vector3(-0.17, 0.265, -0.135), Vector3(0, 0.030, 0), Vector3(0, 0, -0.045), bark.darkened(0.3)], [Vector3(0.0, 0.225, -0.215), Vector3(0, 0.034, 0), Vector3(0, 0, -0.03), bark.darkened(0.35)], [Vector3(0.17, 0.265, -0.135), Vector3(0, 0.030, 0), Vector3(0, 0, -0.045), bark.darkened(0.3)]], 8)
		for i in 40:                                       # a beard of moss, down to his chest
			var h := absi(hash([i, "beard"]))
			var x := lerpf(-0.15, 0.15, float(i % 10) / 9.0)
			var o := Vector3(x, 0.03 - 0.03 * float(i / 10), -0.20 + absf(x) * 0.5)
			Folk._loft(st, [[o, Vector3(0.026, 0, 0), Vector3(0, 0, 0.022), moss], [o + Vector3(x * 0.2, -0.26 - 0.012 * float(h % 20), -0.07), Vector3(0.022, 0, 0), Vector3(0, 0, 0.018), moss.lightened(0.05 * float(h % 4))], [o + Vector3(x * 0.1, -0.50 - 0.016 * float(h % 20), -0.01), Vector3(0.003, 0, 0), Vector3(0, 0, 0.003), moss]], 5)
		for s: float in [-1.0, 1.0]:                       # antlers that are branches, with the last leaves on them
			var last := Vector3(0.10 * s, 0.38, 0.0)
			for k in 6:
				var now := last + Vector3((0.17 - 0.02 * k) * s, 0.17 + 0.02 * float(k % 2), 0.05 * sin(k * 1.7))
				var r := 0.045 - 0.006 * k
				Folk._loft(st, [[last, Vector3(r, 0, 0), Vector3(0, 0, r), bark], [now, Vector3(r * 0.8, 0, 0), Vector3(0, 0, r * 0.8), bark.lightened(0.04)]], 7)
				var twig := now + Vector3(-0.05 * s, 0.24, 0.10 * (1.0 if k % 2 == 0 else -1.0))
				Folk._loft(st, [[now, Vector3(r * 0.6, 0, 0), Vector3(0, 0, r * 0.6), bark], [twig, Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), pale]], 5)
				for j in 3:
					Folk._ball(st, twig + Vector3(0.05 * (j - 1), -0.05 * j, 0.03 * j), Vector3(0.050, 0.016, 0.036), leaf.darkened(0.1 * float((j + k) % 3)), 5)
				last = now, Vector3(0, 2.80, -0.06), body))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.078 * s, 0.205, -0.182), 0.026, Color(0.45, 1.0, 0.20), head)
		_keep("arm", _piece("tree_arm%d" % int(s), func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.06, 0.13, 0.13, bark), Folk._y(-0.30, 0.095, 0.10, pale), Folk._y(-0.70, 0.075, 0.08, bark), Folk._y(-0.80, 0.105, 0.105, bark.darkened(0.1)), Folk._y(-1.25, 0.060, 0.065, bark, 0, -0.10), Folk._y(-1.50, 0.075, 0.08, pale, 0, -0.14)], 3), 11)
			Folk._ball(st, Vector3(0, 0.05, 0), Vector3(0.155, 0.15, 0.155), bark, 12)
			_shag(st, 9, -0.55, 0.05, 0.12, 0.12, moss)
			for i in 5:                                    # fingers of root, half a metre long
				var o := Vector3(0.05 * (i - 2), -1.52, -0.15)
				var m := o + Vector3(0.045 * (i - 2), -0.24, -0.09)
				Folk._loft(st, [[o, Vector3(0.024, 0, 0), Vector3(0, 0, 0.024), bark], [m, Vector3(0.019, 0, 0), Vector3(0, 0, 0.019), bark.darkened(0.15)], [m + Vector3(0.015 * (i - 2), -0.26, 0.10), Vector3(0.003, 0, 0), Vector3(0, 0, 0.003), bark.darkened(0.4)]], 6), Vector3(0.46 * s, 2.50, 0), body))
		_keep("leg", _piece("tree_leg%d" % int(s), func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.10, 0.17, 0.18, bark), Folk._y(-0.45, 0.125, 0.13, bark), Folk._y(-0.70, 0.145, 0.15, pale), Folk._y(-1.15, 0.12, 0.13, bark), Folk._y(-1.34, 0.17, 0.18, bark.darkened(0.15))], 3), 12)
			Folk._ball(st, Vector3(0, 0.08, 0), Vector3(0.18, 0.16, 0.19), bark, 12)
			for i in 7:                                    # roots for feet
				var a := TAU * i / 7.0 + 0.3
				Folk._loft(st, [[Vector3(cos(a) * 0.10, -1.26, sin(a) * 0.10), Vector3(0.05, 0, 0), Vector3(0, 0.05, 0), bark], [Vector3(cos(a) * 0.36, -1.40, sin(a) * 0.36 - 0.06), Vector3(0.030, 0, 0), Vector3(0, 0.030, 0), bark.darkened(0.1)], [Vector3(cos(a) * 0.62, -1.42, sin(a) * 0.58 - 0.10), Vector3(0.005, 0, 0), Vector3(0, 0.005, 0), bark.darkened(0.3)]], 6), Vector3(0.20 * s, 1.42, 0)))
	_shine(Vector3(0, 3.0, -0.9), Color(0.40, 1.0, 0.25), 6.0, 1.0, body)


# ------------------------------------------------------------------ the bies: a devil, black, with a goat's legs
func _devil() -> void:
	var skin := Color(0.23, 0.07, 0.06, A_HIDE)
	var fur := Color(0.10, 0.085, 0.09, A_HAIR)
	var horn := Color(0.44, 0.38, 0.28, 0.25)
	var body := _keep("body", _piece("devil_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(0.98, 0.19, 0.16, fur), Folk._y(1.12, 0.18, 0.14, skin), Folk._y(1.35, 0.21, 0.15, skin.lightened(0.04)), Folk._y(1.56, 0.27, 0.165, skin.lightened(0.06)), Folk._y(1.70, 0.20, 0.13, skin), Folk._y(1.80, 0.085, 0.09, skin)], 3), 16)
		for s: float in [-1.0, 1.0]:                       # chest and belly
			Folk._ball(st, Vector3(0.095 * s, 1.50, -0.135), Vector3(0.105, 0.070, 0.026), skin.lightened(0.05), 12)
			for i in 3:
				Folk._ball(st, Vector3(0.048 * s, 1.35 - 0.085 * i, -0.135), Vector3(0.045, 0.036, 0.012), skin.lightened(0.03), 8)
		_shag(st, 16, 0.95, 1.16, 0.19, 0.155, fur)
		var last := Vector3(0, 1.02, 0.15)                 # a tail with a tuft
		for i in 9:
			var now := last + Vector3(0.05 * sin(i * 0.9), -0.10 + 0.032 * i, 0.10)
			var r := 0.030 - 0.002 * i
			Folk._loft(st, [[last, Vector3(r, 0, 0), Vector3(0, r, 0), skin], [now, Vector3(r * 0.9, 0, 0), Vector3(0, r * 0.9, 0), skin]], 7)
			last = now
		Folk._loft(st, [[last, Vector3(0.05, 0, 0), Vector3(0, 0.05, 0), fur], [last + Vector3(0, 0.10, 0.14), Vector3(0.004, 0, 0), Vector3(0, 0.004, 0), fur]], 7)))
	var head := _keep("head", _piece("devil_head", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._y(-0.05, 0.075, 0.08, skin), Folk._y(0.03, 0.095, 0.105, skin, 0, -0.02), Folk._y(0.13, 0.112, 0.120, skin, 0, -0.01), Folk._y(0.23, 0.085, 0.095, skin), Folk._y(0.28, 0.03, 0.03, fur)], 3), 14)
		Folk._loft(st, Folk._smooth([Folk._z(-0.09, 0.065, 0.055, skin, 0.045), Folk._z(-0.155, 0.050, 0.040, skin.lightened(0.05), 0.030), Folk._z(-0.185, 0.030, 0.026, Color(0.09, 0.05, 0.05, A_HIDE), 0.030)], 2), 10)
		Folk._loft(st, [[Vector3(-0.10, 0.155, -0.075), Vector3(0, 0.014, 0), Vector3(0, 0, -0.02), fur], [Vector3(0.0, 0.112, -0.125), Vector3(0, 0.016, 0), Vector3(0, 0, -0.02), fur], [Vector3(0.10, 0.155, -0.075), Vector3(0, 0.014, 0), Vector3(0, 0, -0.02), fur]], 6)
		Folk._loft(st, [[Vector3(0, -0.02, -0.11), Vector3(0.030, 0, 0), Vector3(0, 0, 0.025), fur], [Vector3(0, -0.17, -0.13), Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), fur]], 6)          # a goat's beard
		for s: float in [-1.0, 1.0]:
			var last := Vector3(0.065 * s, 0.21, -0.03)      # horns, ringed, curling back
			for i in 8:
				var a := i * 0.33
				var now := last + Vector3(0.022 * s, 0.075 * cos(a), 0.075 * sin(a))
				var r := 0.030 - 0.0034 * i
				Folk._loft(st, [[last, Vector3(r, 0, 0), Vector3(0, 0, r), horn.darkened(0.15 * float(i % 2))], [now, Vector3(r * 0.88, 0, 0), Vector3(0, 0, r * 0.88), horn]], 8)
				last = now
			Folk._loft(st, [[Vector3(0.10 * s, 0.13, 0.0), Vector3(0, 0.035, 0), Vector3(0, 0, 0.012), skin], [Vector3(0.22 * s, 0.17, 0.05), Vector3(0, 0.004, 0), Vector3(0, 0, 0.003), skin]], 6), Vector3(0, 1.84, -0.02), body))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.042 * s, 0.115, -0.106), 0.0145, Color(1.0, 0.35, 0.04), head)
		_keep("arm", _piece("devil_arm%d" % int(s), func(st: SurfaceTool) -> void:
			Folk._loft(st, Folk._smooth([Folk._y(0.04, 0.075, 0.08, skin), Folk._y(-0.16, 0.062, 0.066, skin.lightened(0.05)), Folk._y(-0.36, 0.045, 0.048, skin), Folk._y(-0.62, 0.035, 0.038, skin, 0, -0.05), Folk._y(-0.72, 0.045, 0.03, skin, 0, -0.07)], 3), 10)
			Folk._ball(st, Vector3(0, 0.02, 0), Vector3(0.092, 0.095, 0.092), skin.lightened(0.04), 12)
			for i in 4:
				Folk._loft(st, [[Vector3(0.018 * (i - 1.5), -0.74, -0.075), Vector3(0.011, 0, 0), Vector3(0, 0, 0.011), skin], [Vector3(0.024 * (i - 1.5), -0.90, -0.10), Vector3(0.002, 0, 0), Vector3(0, 0, 0.002), horn]], 5), Vector3(0.27 * s, 1.62, 0), body))
		_keep("leg", _piece("devil_leg", func(st: SurfaceTool) -> void:          # a goat's hind legs: back, forward, down to the hoof
			Folk._loft(st, Folk._smooth([[Vector3(0, 0.06, 0), Vector3(0.105, 0, 0), Vector3(0, 0, 0.12), fur], [Vector3(0, -0.30, -0.10), Vector3(0.095, 0, 0), Vector3(0, 0, 0.105), fur], [Vector3(0, -0.52, 0.06), Vector3(0.055, 0, 0), Vector3(0, 0, 0.065), fur], [Vector3(0, -0.66, 0.12), Vector3(0.045, 0, 0), Vector3(0, 0, 0.05), fur], [Vector3(0, -0.92, 0.0), Vector3(0.040, 0, 0), Vector3(0, 0, 0.045), fur]], 3), 11)
			_shag(st, 9, -0.46, 0.02, 0.092, 0.10, fur)
			Folk._loft(st, [[Vector3(0, -0.90, 0.0), Vector3(0.044, 0, 0), Vector3(0, 0, 0.05), Color(0.05, 0.045, 0.04, 0.25)], [Vector3(0, -1.0, -0.02), Vector3(0.060, 0, 0), Vector3(0, 0, 0.075), Color(0.05, 0.045, 0.04, 0.25)]], 10), Vector3(0.105 * s, 1.0, 0)))
	_shine(Vector3(0, 1.5, -0.7), Color(1.0, 0.30, 0.08), 6.5, 1.5, body)


# ------------------------------------------------------------------ the Wawel dragon: nine metres from his nose to the end of his tail
func _smok() -> void:
	var hide := Color(0.16, 0.30, 0.14, 0.57)               # (0.57: scales, as on the basilisk)
	var dark := Color(0.09, 0.17, 0.09, 0.57)
	var pale := Color(0.66, 0.58, 0.30, 0.57)
	var horn := Color(0.62, 0.56, 0.42, 0.25)
	var body := _keep("body", _piece("smok_body", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(2.10, 0.42, 0.46, hide, 1.62), Folk._z(1.45, 0.78, 0.86, hide, 1.74), Folk._z(0.55, 0.98, 1.06, hide, 1.86), Folk._z(-0.45, 0.96, 1.04, hide, 1.96), Folk._z(-1.25, 0.72, 0.82, hide, 2.10), Folk._z(-1.80, 0.40, 0.48, hide, 2.24)], 4), 24)
		for i in 15:                                       # plates along the back
			var z := lerpf(-1.70, 2.00, i / 14.0)
			var y := 2.64 + 0.40 * sin(PI * clampf((z + 1.9) / 4.1, 0.0, 1.0))
			var h := 0.30 + 0.30 * sin(PI * i / 14.0)
			Folk._loft(st, [[Vector3(0, y - 0.12, z), Vector3(0.050, 0, 0), Vector3(0, 0, 0.17), dark], [Vector3(0, y + h * 0.6, z + 0.10), Vector3(0.026, 0, 0), Vector3(0, 0, 0.10), Color(0.42, 0.12, 0.07, 0.57)], [Vector3(0, y + h, z + 0.22), Vector3(0.004, 0, 0), Vector3(0, 0, 0.01), Color(0.62, 0.18, 0.08, 0.57)]], 7)))
	_keep("belly", _piece("smok_belly", func(st: SurfaceTool) -> void:          # by itself, so that it can swell
		Folk._loft(st, Folk._smooth([Folk._z(1.35, 0.30, 0.30, pale, 0.18), Folk._z(0.75, 0.66, 0.60, pale, 0.0), Folk._z(0.0, 0.80, 0.70, pale.lightened(0.05), -0.05), Folk._z(-0.75, 0.66, 0.62, pale, 0.02), Folk._z(-1.45, 0.34, 0.36, pale, 0.22)], 4), 22), Vector3(0, 1.42, 0.05), body))
	var from: Node3D = body
	for i in 6:                                            # the neck, in pieces: it rears, it bends, it strikes
		var r := lerpf(0.42, 0.25, i / 5.0)
		var r2 := lerpf(0.42, 0.25, (i + 1) / 6.0)
		from = _keep("neck", _piece("smok_neck%d" % i, func(st: SurfaceTool) -> void:
			Folk._loft(st, [Folk._z(0.12, r * 0.98, r * 1.05, hide), Folk._z(-0.20, r, r * 1.08, hide), Folk._z(-0.58, r2, r2 * 1.06, hide)], 16)
			Folk._loft(st, [[Vector3(0, -r * 0.42, 0.10), Vector3(r * 0.72, 0, 0), Vector3(0, r * 0.70, 0), pale], [Vector3(0, -r2 * 0.42, -0.56), Vector3(r2 * 0.72, 0, 0), Vector3(0, r2 * 0.70, 0), pale]], 12)
			Folk._loft(st, [[Vector3(0, r * 0.9, -0.12), Vector3(0.035, 0, 0), Vector3(0, 0, 0.12), dark], [Vector3(0, r * 0.9 + 0.30, 0.05), Vector3(0.004, 0, 0), Vector3(0, 0, 0.01), Color(0.62, 0.18, 0.08, 0.57)]], 6), Vector3(0, 2.26, -1.62) if i == 0 else Vector3(0, 0, -0.52), from))
	var head := _keep("head", _piece("smok_head", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(0.18, 0.22, 0.22, hide), Folk._z(-0.10, 0.31, 0.26, hide, 0.04), Folk._z(-0.38, 0.27, 0.20, hide, 0.05), Folk._z(-0.75, 0.185, 0.125, hide, 0.02), Folk._z(-1.02, 0.165, 0.105, hide, 0.02), Folk._z(-1.12, 0.07, 0.05, dark, 0.01)], 4), 18)
		for s: float in [-1.0, 1.0]:
			Folk._ball(st, Vector3(0.080 * s, 0.105, -1.02), Vector3(0.050, 0.042, 0.055), dark, 9)          # nostrils
			Folk._loft(st, [[Vector3(0.12 * s, 0.24, -0.46), Vector3(0.05, 0, 0), Vector3(0, 0.032, 0), dark], [Vector3(0.21 * s, 0.27, -0.24), Vector3(0.06, 0, 0), Vector3(0, 0.045, 0), dark], [Vector3(0.23 * s, 0.24, -0.02), Vector3(0.03, 0, 0), Vector3(0, 0.02, 0), dark]], 7)          # a heavy brow
			var last := Vector3(0.17 * s, 0.22, 0.02)
			for i in 7:                                      # horns
				var now := last + Vector3(0.045 * s, 0.07 + 0.012 * i, 0.13)
				var r := 0.062 - 0.0075 * i
				Folk._loft(st, [[last, Vector3(r, 0, 0), Vector3(0, r, 0), horn.darkened(0.12 * float(i % 2))], [now, Vector3(r * 0.86, 0, 0), Vector3(0, r * 0.86, 0), horn]], 9)
				last = now
			for i in 8:                                      # teeth over the lip
				var z := -0.42 - 0.085 * i
				var long := 0.13 if i in [6, 7] else 0.075
				Folk._loft(st, [[Vector3(lerpf(0.22, 0.13, i / 7.0) * s, -0.045, z), Vector3(0.018, 0, 0), Vector3(0, 0, 0.022), Color(0.93, 0.90, 0.78, 0.25)], [Vector3(lerpf(0.225, 0.135, i / 7.0) * s, -0.045 - long, z + 0.01), Vector3(0.002, 0, 0), Vector3(0, 0, 0.002), Color(0.93, 0.90, 0.78, 0.25)]], 5)
			for i in 4:                                      # a frill of spines behind the jaw
				Folk._loft(st, [[Vector3(0.25 * s, 0.10 - 0.09 * i, 0.02), Vector3(0.012, 0, 0), Vector3(0, 0.035, 0), Color(0.42, 0.12, 0.07, 0.57)], [Vector3((0.50 - 0.05 * i) * s, 0.16 - 0.15 * i, 0.34), Vector3(0.002, 0, 0), Vector3(0, 0.004, 0), Color(0.62, 0.18, 0.08, 0.57)]], 6), Vector3(0, 0, -0.56), from))
	_keep("jaw", _piece("smok_jaw", func(st: SurfaceTool) -> void:
		Folk._loft(st, Folk._smooth([Folk._z(0.06, 0.20, 0.09, hide), Folk._z(-0.30, 0.19, 0.075, hide), Folk._z(-0.70, 0.135, 0.055, pale), Folk._z(-0.92, 0.05, 0.03, pale)], 3), 14)
		Folk._loft(st, [[Vector3(0, 0.055, -0.10), Vector3(0.10, 0, 0), Vector3(0, 0.02, 0), Color(0.62, 0.10, 0.08, 0.3)], [Vector3(0, 0.065, -0.62), Vector3(0.05, 0, 0), Vector3(0, 0.012, 0), Color(0.72, 0.14, 0.10, 0.3)]], 8)
		for s: float in [-1.0, 1.0]:
			for i in 6:
				var z := -0.25 - 0.10 * i
				Folk._loft(st, [[Vector3(lerpf(0.165, 0.075, i / 5.0) * s, 0.04, z), Vector3(0.015, 0, 0), Vector3(0, 0, 0.018), Color(0.93, 0.90, 0.78, 0.25)], [Vector3(lerpf(0.17, 0.08, i / 5.0) * s, 0.125, z), Vector3(0.002, 0, 0), Vector3(0, 0, 0.002), Color(0.93, 0.90, 0.78, 0.25)]], 5), Vector3(0, -0.13, -0.10), head))
	from = body
	for i in 10:                                           # the tail
		var r := lerpf(0.42, 0.05, i / 9.0)
		var r2 := lerpf(0.42, 0.05, (i + 1) / 10.0)
		from = _keep("tail", _piece("smok_tail%d" % i, func(st: SurfaceTool) -> void:
			Folk._loft(st, [Folk._z(-0.08, r, r * 1.02, hide), Folk._z(0.52, r2, r2 * 1.02, hide)], 14)
			Folk._loft(st, [[Vector3(0, r * 0.85, 0.10), Vector3(0.030, 0, 0), Vector3(0, 0, 0.12), dark], [Vector3(0, r * 0.85 + 0.26 - 0.014 * i, 0.28), Vector3(0.004, 0, 0), Vector3(0, 0, 0.01), Color(0.62, 0.18, 0.08, 0.57)]], 6)
			if i == 9:                                       # and what it ends in
				Folk._loft(st, [[Vector3(0, 0, 0.45), Vector3(0.06, 0, 0), Vector3(0, 0.03, 0), dark], [Vector3(0, 0, 0.72), Vector3(0.24, 0, 0), Vector3(0, 0.03, 0), Color(0.42, 0.12, 0.07, 0.57)], [Vector3(0, 0, 1.12), Vector3(0.01, 0, 0), Vector3(0, 0.01, 0), Color(0.62, 0.18, 0.08, 0.57)]], 8), Vector3(0, 1.62, 1.98) if i == 0 else Vector3(0, 0, 0.48), from))
	for q: Array in [[-1.0, -0.95], [1.0, -0.95], [-1.0, 1.25], [1.0, 1.25]]:
		var back: bool = q[1] > 0.0
		_keep("paw", _piece("smok_leg%d" % int(back), func(st: SurfaceTool) -> void:
			var k := 1.2 if back else 0.95
			Folk._ball(st, Vector3(0, 0.18, 0), Vector3(0.27 * k, 0.36 * k, 0.42 * k), hide, 14)          # the shoulder, the thigh
			Folk._loft(st, Folk._smooth([[Vector3(0, 0.25, 0), Vector3(0.24 * k, 0, 0), Vector3(0, 0, 0.36 * k), hide], [Vector3(0, -0.35, -0.10), Vector3(0.23 * k, 0, 0), Vector3(0, 0, 0.32 * k), hide], [Vector3(0, -0.80, 0.14), Vector3(0.15 * k, 0, 0), Vector3(0, 0, 0.18 * k), hide], [Vector3(0, -1.25, 0.06), Vector3(0.125 * k, 0, 0), Vector3(0, 0, 0.14 * k), dark], [Vector3(0, -1.42, 0.0), Vector3(0.17 * k, 0, 0), Vector3(0, 0, 0.20 * k), dark]], 3), 13)
			for i in 4:
				var x := 0.13 * (i - 1.5)
				Folk._loft(st, [[Vector3(x, -1.42, -0.08), Vector3(0.062, 0, 0), Vector3(0, 0.062, 0), dark], [Vector3(x * 1.7, -1.47, -0.40), Vector3(0.045, 0, 0), Vector3(0, 0.045, 0), dark], [Vector3(x * 1.9, -1.54, -0.66), Vector3(0.004, 0, 0), Vector3(0, 0.004, 0), horn]], 7), Vector3(0.80 * float(q[0]), 1.55, q[1])))
	for s: float in [-1.0, 1.0]:
		_eye(Vector3(0.215 * s, 0.165, -0.33), 0.052, Color(1.0, 0.62, 0.06), head)
		var w := _keep("wing_l" if s < 0.0 else "wing_r", Node3D.new())
		w.position = Vector3(0.62 * s, 2.72, -0.65)
		body.add_child(w)
		var mi := MeshInstance3D.new()
		mi.mesh = _bat(s)
		mi.visibility_range_end = 400.0
		w.add_child(mi)
	var mouth := Node3D.new()                              # where the fire comes from
	mouth.position = Vector3(0, -0.06, -0.95)
	head.add_child(mouth)
	_keep("mouth", mouth)
	mouth.add_child(_flames())
	_shine(Vector3(0, 0, -1.2), Color(1.0, 0.45, 0.10), 20.0, 0.0, mouth)


## A dragon's wing, leather between long bones: too small to carry him by now
func _bat(s: float) -> Mesh:
	var key := "bat%d" % int(s)
	if _made.has(key):
		return _made[key]
	if _wing_mat == null:
		_wing(1.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tips := [Vector3(1.0, 1.15, 0.25), Vector3(2.35, 1.30, 0.95), Vector3(2.55, 0.35, 1.45), Vector3(2.05, -0.35, 1.75), Vector3(1.15, -0.55, 1.85), Vector3(0.15, -0.30, 1.55)]
	var skin := Color(0.40, 0.12, 0.07)
	for i in range(1, tips.size()):
		var a: Vector3 = tips[i - 1] * Vector3(s, 1, 1)
		var b: Vector3 = tips[i] * Vector3(s, 1, 1)
		var root := Vector3.ZERO if i > 1 else Vector3.ZERO
		var n := 7
		for j in n:
			for m in n:
				var f := func(u: float, v: float) -> Vector3:
					var e := a.lerp(b, v)
					e -= e * 0.16 * sin(PI * v)                   # (the edge hangs in between the bones)
					return root.lerp(e, u) + Vector3(0, -0.12 * sin(PI * v) * u, 0)
				var q := [f.call(j / float(n), m / float(n)), f.call((j + 1) / float(n), m / float(n)), f.call((j + 1) / float(n), (m + 1) / float(n)), f.call(j / float(n), (m + 1) / float(n))]
				for v: int in [0, 1, 2, 0, 2, 3]:
					st.set_color(skin.lightened(0.10 * float(j) / n).darkened(0.12 * float((j + m) % 2)))
					st.add_vertex(q[v])
	for t: Vector3 in tips:                                # the bones
		var e := t * Vector3(s, 1, 1)
		var x := e.cross(Vector3.UP).normalized() * 0.045
		var y := e.cross(x).normalized() * 0.045
		for k in 6:
			var a0 := TAU * k / 6.0
			var a1 := TAU * (k + 1) / 6.0
			var q := [x * cos(a0) + y * sin(a0), x * cos(a1) + y * sin(a1), e + (x * cos(a1) + y * sin(a1)) * 0.25, e + (x * cos(a0) + y * sin(a0)) * 0.25]
			for v: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(Color(0.12, 0.19, 0.10))
				st.add_vertex(q[v])
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _wing_mat)
	_made[key] = mesh
	return mesh


func _flames() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Fire"
	p.emitting = false
	p.amount = 120
	p.lifetime = 0.85
	p.preprocess = 0.85                                    # (or the flames not lit yet hang in his mouth as a black ball)
	p.local_coords = false
	p.direction = Vector3(0, -0.10, -1)
	p.spread = 9.0
	p.initial_velocity_min = 11.0
	p.initial_velocity_max = 16.0
	p.gravity = Vector3(0, 2.2, 0)
	p.damping_min = 1.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var c := Curve.new()
	c.add_point(Vector2(0, 0.25))
	c.add_point(Vector2(0.4, 0.9))
	c.add_point(Vector2(1, 1.6))
	c.max_value = 2.0
	p.scale_amount_curve = c
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.84, 0.40, 0.75), Color(1.0, 0.50, 0.08, 0.70), Color(0.80, 0.16, 0.03, 0.45), Color(0.12, 0.09, 0.08, 0.0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(1.15, 1.15)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES          # (painted, not added: against a bright sky added light is nothing at all)
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.45, 1.10, 0.90)
	m.albedo_texture = _soft()
	q.material = m
	p.mesh = q
	return p


static var _soft_pic: ImageTexture
static func _soft() -> ImageTexture:
	if _soft_pic == null:
		var im := Image.create(48, 48, false, Image.FORMAT_RGBA8)
		for y in 48:
			for x in 48:
				var r := Vector2(x - 23.5, y - 23.5).length() / 24.0
				im.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - r, 0.0, 1.0), 1.6)))
		_soft_pic = ImageTexture.create_from_image(im)
	return _soft_pic


## He breathes in (you see the light in his throat), and then out: secs of fire. Told by fighter.gd on every computer
func breathe(wind: float, secs: float) -> void:
	_hit = 1.0
	_hit_len = wind + secs
	_breath = wind + secs
	_breath_out = secs
	var fire: CPUParticles3D = _parts["mouth"][0].get_node("Fire")
	var l: OmniLight3D = _parts["mouth"][0].get_child(1)
	var t := create_tween()
	t.tween_property(l, "light_energy", 1.6, wind)
	t.tween_callback(func() -> void: fire.emitting = true)
	t.tween_property(l, "light_energy", 3.2, 0.12)
	t.tween_interval(maxf(0.1, secs - 0.12))
	t.tween_callback(func() -> void: fire.emitting = false)
	t.tween_property(l, "light_energy", 0.0, 0.5)


## Full of lake
func swell(k: float) -> void:
	_full = k


## And then he isn't there any more: water, steam, a head and a tail
func burst() -> void:
	_dead = true
	for nm: String in ["belly", "wing_l", "wing_r", "paw", "neck"]:
		for n: Node3D in _parts.get(nm, []):
			if nm != "neck":
				n.visible = false
	for q: Array in [[Color(0.62, 0.80, 0.90, 0.85), 260, 15.0, 0.55, 2.6], [Color(0.92, 0.94, 0.95, 0.5), 90, 7.0, 2.2, 3.2], [Color(1.0, 0.80, 0.25, 1.0), 60, 12.0, 0.16, 2.2]]:
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.explosiveness = 0.94
		p.amount = q[1]
		p.lifetime = q[4]
		p.direction = Vector3.UP
		p.spread = 75.0
		p.initial_velocity_min = float(q[2]) * 0.4
		p.initial_velocity_max = q[2]
		p.gravity = Vector3(0, -9.0 if float(q[3]) < 1.0 else -0.6, 0)
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.5
		var g := Gradient.new()
		g.colors = PackedColorArray([q[0], Color(q[0].r, q[0].g, q[0].b, 0.0)])
		p.color_ramp = g
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = _soft()
		var qm := QuadMesh.new()
		qm.size = Vector2.ONE * float(q[3])
		qm.material = m
		p.mesh = qm
		add_child(p)
		p.position = Vector3(0, 1.8, 0)
		p.emitting = true
	var body: Node3D = _parts["body"][0]
	for q: Array in [[_parts["neck"][0], Vector3(-1.5, 0.35, -6.5)], [_parts["tail"][0], Vector3(1.2, 0.25, 6.0)]]:          # what's left lands on the grass
		var n: Node3D = q[0]
		var was := n.global_transform
		body.remove_child(n)
		add_child(n)
		n.global_transform = was
		var a := n.position
		var t := create_tween()
		t.tween_method(func(k: float) -> void: n.position = a.lerp(q[1], k) + Vector3.UP * sin(PI * k) * 5.0, 0.0, 1.0, 1.4)
		create_tween().tween_property(n, "rotation", Vector3(-0.15, 2.0, 1.2), 1.4)
	for n in body.get_children():
		if n is MeshInstance3D:
			n.visible = false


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
	t.tween_property(self, "position:y", 0.35 if kind in ["bear", "wolf"] else (0.9 if kind == "smok" else 0.25), 0.7)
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
	_breath = maxf(0.0, _breath - dt)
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
		"leszy":
			for i in 2:
				_parts["leg"][i].rotation.x = sin(_step * 0.9 + PI * i) * 0.50 * run
				_parts["arm"][i].rotation = Vector3(-sin(_step * 0.9 + PI * i) * 0.35 * run + 0.10 + 2.3 * blow + 0.05 * sin(_t * 0.7 + i), 0, (0.20 if i == 1 else -0.20) * (1.0 - blow))
			body.rotation = Vector3(-0.10 * run - 0.30 * blow, 0, 0.03 * sin(_t * 0.5))
			_parts["head"][0].rotation = Vector3(0.10, sin(_t * 0.4) * 0.3 * (1.0 - run), 0.06 * sin(_t * 0.31))
		"bies":
			for i in 2:
				_parts["leg"][i].rotation.x = sin(_step * 1.5 + PI * i) * 0.62 * run
				_parts["arm"][i].rotation = Vector3(-sin(_step * 1.5 + PI * i) * 0.5 * run + 0.25 + 1.5 * blow, 0, (0.30 if i == 1 else -0.30))
			body.position.y = absf(cos(_step * 1.5)) * 0.07 * run
			body.rotation.x = -0.12 * run - 0.12 * blow
			_parts["head"][0].rotation = Vector3(0.05 - 0.3 * blow, sin(_t * 1.1) * 0.35 * (1.0 - run), 0.12 * sin(_t * 0.8))
		"smok":
			for i in 4:
				_parts["paw"][i].rotation.x = sin(_step * 0.8 + [0.0, PI, PI, 0.0][i]) * 0.42 * run
			body.position.y = absf(sin(_step * 0.8)) * 0.06 * run - 0.25 * _full
			body.rotation.z = sin(_step * 0.8) * 0.03 * run
			_belly = move_toward(_belly, _full, dt * 0.12)
			var big := 1.0 + 0.85 * _belly + 0.03 * _belly * sin(_t * 7.0)
			_parts["belly"][0].scale = Vector3(big * 1.02, big, 1.0 + 0.30 * _belly)
			# the neck: up and back when he breathes in, down and out when it comes
			var out := clampf(_breath_out - _breath, 0.0, 0.35) / 0.35 if _breath > 0.0 else 0.0
			var in_ := clampf(_breath - _breath_out, 0.0, 0.6) / 0.6 if _breath > 0.0 else 0.0
			var rear := in_ * 0.35 - out * 0.50 - _full * 1.05 - (0.6 * blow if _breath <= 0.0 else 0.0)
			for i in 6:
				var bend: float = [0.95 + rear, 0.10 + 0.25 * in_, -0.12, -0.25 - 0.10 * in_, -0.32, -0.30][i]
				_parts["neck"][i].rotation = Vector3(bend + 0.04 * sin(_t * 1.1 - i * 0.6), 0.07 * sin(_t * 0.8 - i * 0.5) * (1.0 - out), 0)
			_parts["head"][0].rotation = Vector3(-0.10 + 0.30 * out + 0.45 * _full, 0.15 * sin(_t * 0.6) * (1.0 - out), 0)
			_parts["jaw"][0].rotation.x = -0.10 - 0.05 * sin(_t * 1.3) - 0.62 * out - (0.5 * blow if _breath <= 0.0 else 0.0)
			for i in _parts["tail"].size():
				_parts["tail"][i].rotation = Vector3(-0.10 if i < 3 else 0.055, sin(_t * 1.3 - i * 0.45) * 0.13, 0)
			for k: String in ["wing_l", "wing_r"]:
				_parts[k][0].rotation = Vector3(0.0, 0.0, (1.0 if k == "wing_l" else -1.0) * (0.12 * sin(_t * 1.6) - 0.25 * blow))


## About to look at you, or at anybody: told by fighter.gd, so that everybody sees it coming
func glare(secs: float) -> void:
	strike(secs)
