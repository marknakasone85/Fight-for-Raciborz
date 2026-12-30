extends "res://scripts/brickwork.gd"
## Christmas on the Rynek, as the owner photographed and filmed it on 30 December 2026: the big tree in its golden drum with the town's name in lights, the golden carousel that goes round
## (step up on it: it takes you along), a white dome with a bar in it, wooden huts, the fireworks tent beside St James's, small firs in front of the shops. Where each thing stands
## was worked out from two photographs and two films, to a metre or two; the huts are a guess. Names on the signs are made up.
## /root/Town/Christmas: on a walk in today's town, by the calendar or chosen in the Settings (town.gd walk_season()).

const Folk := preload("res://scripts/folk.gd")
const TREE := Vector2(7.2, -25.5)
const CAROUSEL := Vector2(17.6, -30.6)
const DOME := Vector2(-6.8, -38.6)
const HUTS := [[-13.6, -25.5, 1.75], [-15.2, -17.8, 1.80], [13.4, 41.5, -1.35], [11.4, 48.6, -1.30]]          # x, z, which way the counter looks
const FIRS := [[12.7, -41.1, 0.30], [2.6, -43.2, 0.26], [12.5, -50.0, 0.32], [15.0, -20.6, 0.27], [30.4, -9.2, 0.20], [27.9, -0.6, 0.20], [25.6, 7.6, 0.19], [22.6, 18.0, 0.20], [6.0, 11.2, 0.22], [-7.4, -4.6, 0.20]]
const TENT := Vector2(38.2, -26.1)                          # its near corner by the church wall
const GOLD := Color(0.78, 0.58, 0.22)

var _turning: AnimatableBody3D
var _riders: Array[Node3D] = []
var _t := 0.0


## Where not to walk: [x, z, how wide]
static func blocks() -> Array:
	var out := [[TREE.x, TREE.y, 3.0], [CAROUSEL.x, CAROUSEL.y, 3.6], [DOME.x, DOME.y, 5.6]]
	for h: Array in HUTS:
		out.append([h[0], h[1], 2.1])
	for f: Array in FIRS:
		out.append([f[0], f[1], 0.9])
	for i in 4:
		for j in 3:
			out.append([TENT.x + 1.0 + i * 2.2, TENT.y + 1.0 + j * 2.0, 1.4])
	return out


func build() -> void:
	begin()
	_drum()
	_dome()
	_huts()
	_tent()
	commit()
	_tree()
	_carousel()
	var spots: Array[Transform3D] = []
	for f: Array in FIRS:
		var y: float = town.floor_at(f[0], f[1])
		spots.append(Transform3D(Basis(Vector3.UP, float(f[0])).scaled(Vector3(1.55, 1.0, 1.55) * float(f[2])), Vector3(f[0], y + 0.05, f[1])))
	town._many(Trees.tree_mesh("mountains", 2), spots, 200.0, 300.0)
	var body := StaticBody3D.new()
	for f: Array in FIRS:
		var cs := CollisionShape3D.new()
		var c := CylinderShape3D.new()
		c.radius = 0.35
		c.height = 2.4
		cs.shape = c
		cs.position = Vector3(f[0], town.floor_at(f[0], f[1]) + 1.2, f[1])
		body.add_child(cs)
	add_child(body)
	for q: Array in [[TREE, 5.0, Color(1.0, 0.82, 0.50), 11.0], [CAROUSEL, 2.9, Color(1.0, 0.80, 0.45), 7.0], [DOME, 1.8, Color(1.0, 0.72, 0.42), 8.0]]:
		var l := OmniLight3D.new()
		l.position = Vector3(q[0].x, town.floor_at(q[0].x, q[0].y) + float(q[1]), q[0].y)
		l.light_color = q[2]
		l.light_energy = 1.1
		l.omni_range = q[3]
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 90.0
		add_child(l)


static func _shiny(c: Color, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.55
	m.roughness = 0.32
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	return m


func _put(mesh: Mesh, at: Vector3, mat: Material, to: Node3D = self, far := 400.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.visibility_range_end = far
	to.add_child(mi)
	return mi


static func _drum_mesh(r0: float, r1: float, h: float, n := 40) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = h
	c.radial_segments = n
	c.rings = 1
	return c


# ------------------------------------------------------------------ the tree
func _drum() -> void:
	var y: float = town.floor_at(TREE.x, TREE.y)
	_put(_drum_mesh(2.65, 2.65, 1.3), Vector3(TREE.x, y + 0.25, TREE.y), _shiny(GOLD, 0.25))
	_put(_drum_mesh(2.72, 2.72, 0.08), Vector3(TREE.x, y + 0.90, TREE.y), _shiny(Color(0.95, 0.80, 0.45), 0.5))
	for side in 2:                                             # the town's name in lights, letter by letter round the drum: to the church, and to the column
		var a: float = [0.62, 3.75][side]                         # (an angle on the map: 0 north, a quarter turn east)
		for q: Array in [["I", 0.0, 0.20], ["♥", 0.0, 0.30], ["R", 0.10, 0.215], ["a", 0.0, 0.185], ["c", 0.0, 0.155], ["i", 0.0, 0.105], ["b", 0.0, 0.185], ["ó", 0.0, 0.195], ["r", 0.0, 0.135], ["z", 0.0, 0.17]]:
			a -= float(q[1]) + float(q[2]) * 0.5
			var l := Label3D.new()
			l.text = q[0]
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.font_size = 128
			l.pixel_size = 0.0078
			l.outline_size = 18
			l.outline_modulate = Color(0.60, 0.44, 0.16)
			l.modulate = Color(1.0, 0.22, 0.20) if q[0] == "♥" else Color(1.0, 0.97, 0.88)
			l.shaded = false
			l.double_sided = false
			var b := a + 0.78
			l.position = Vector3(TREE.x + sin(b) * 2.80, y + 0.50, TREE.y - cos(b) * 2.80)
			l.rotation.y = PI - b
			l.visibility_range_end = 160.0
			add_child(l)
			a -= float(q[2]) * 0.5
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = 2.75
	c.height = 6.0
	cs.shape = c
	cs.position = Vector3(TREE.x, y + 3.0, TREE.y)
	body.add_child(cs)
	add_child(body)


func _tree() -> void:
	var y: float = town.floor_at(TREE.x, TREE.y)
	var o := Vector3(TREE.x, y + 0.7, TREE.y)
	var tall := 13.4
	var r := RandomNumberGenerator.new()
	r.seed = 24
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide := func(k: float) -> float: return 2.35 * pow(1.0 - k, 0.92) + 0.06
	var rows := 58
	for i in rows:                                            # row over row of sprays, hanging a little
		var k := float(i) / rows
		var w: float = wide.call(k)
		var n := maxi(6, int(w * 17.0))
		for j in n:
			var a := TAU * (j + r.randf() * 0.7) / n + i * 0.6
			var d := Vector3(cos(a), 0, sin(a))
			var s := Vector3(-d.z, 0, d.x) * r.randf_range(0.10, 0.17)
			var from := d * w * 0.55 + Vector3.UP * (tall * k + 0.34)
			var tip := d * w * r.randf_range(0.93, 1.10) + Vector3.UP * (tall * k - r.randf_range(0.02, 0.22))
			var c := Color(0.045, 0.135, 0.055).lerp(Color(0.10, 0.24, 0.10), r.randf())
			for q: Array in [[from - s, 0.55], [from + s, 0.55], [tip + s * 0.55, 1.25], [from - s, 0.55], [tip + s * 0.55, 1.25], [tip - s * 0.55, 1.25]]:
				st.set_color(c * float(q[1]))
				st.set_normal((d + Vector3.UP * 0.6).normalized())
				st.add_vertex(q[0])
	var green := StandardMaterial3D.new()
	green.vertex_color_use_as_albedo = true
	green.vertex_color_is_srgb = true
	green.cull_mode = BaseMaterial3D.CULL_DISABLED
	green.roughness = 0.95
	_put(st.commit(), o, green)
	_put(_drum_mesh(1.75, 0.02, tall * 0.96, 20), o + Vector3.UP * tall * 0.48, town._paintbox(Color(0.03, 0.08, 0.035), 1.0))
	var ball := SphereMesh.new()                               # balls and lights
	ball.radius = 0.075
	ball.height = 0.15
	ball.radial_segments = 8
	ball.rings = 4
	var sets := [[], [], []]
	for i in 620:
		var k := pow(r.randf(), 1.45) * 0.97
		var a := r.randf() * TAU
		var w: float = wide.call(k)
		sets[i % 3].append(Transform3D(Basis().scaled(Vector3.ONE * (r.randf_range(0.9, 1.5) if i % 3 < 2 else 0.5)), o + Vector3(cos(a), 0, sin(a)) * w * 1.03 + Vector3.UP * (tall * k + 0.02)))
	for q: Array in [[0, _shiny(Color(0.92, 0.90, 0.86), 0.12)], [1, _shiny(Color(0.86, 0.66, 0.28), 0.12)], [2, _shiny(Color(1.0, 0.90, 0.66), 3.2)]]:
		var list: Array[Transform3D] = []
		list.assign(sets[q[0]])
		var m: SphereMesh = ball.duplicate()
		m.material = q[1]
		town._many(m, list, 200.0, 140.0 if q[0] < 2 else 320.0)
	var fl := SurfaceTool.new()                                # snowflakes, and the star on top
	fl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flake := func(c: Vector3, out: Vector3, size: float, arms: int, barbs: bool) -> void:
		var x := out.cross(Vector3.UP).normalized()
		var u := x.cross(out).normalized()
		for i in arms:
			var a := TAU * i / arms
			var e := (x * cos(a) + u * sin(a)) * size
			town._bar(fl, c, c + e, 0.014)
			if barbs:
				for s: float in [-0.55, 0.55]:
					var b := (x * cos(a + s) + u * sin(a + s)) * size * 0.42
					town._bar(fl, c + e * 0.55, c + e * 0.55 + b, 0.010)
	for i in 34:
		var k := 0.04 + 0.80 * pow(float(i) / 34.0, 1.15)
		var a := i * 2.4
		var d := Vector3(cos(a), 0.18, sin(a)).normalized()
		flake.call(o + Vector3(cos(a), 0, sin(a)) * (float(wide.call(k)) * 1.09 + 0.05) + Vector3.UP * tall * k, d, 0.34, 6, true)
	flake.call(o + Vector3.UP * (tall + 0.75), Vector3(0.5, 0, 0.8).normalized(), 0.85, 8, false)
	flake.call(o + Vector3.UP * (tall + 0.75), Vector3(-0.8, 0, 0.5).normalized(), 0.85, 8, false)
	fl.generate_normals()
	_put(fl.commit(), Vector3.ZERO, _shiny(Color(1.0, 0.95, 0.80), 1.1))


# ------------------------------------------------------------------ the carousel
func _carousel() -> void:
	var y: float = town.floor_at(CAROUSEL.x, CAROUSEL.y)
	var o := Vector3(CAROUSEL.x, y, CAROUSEL.y)
	_turning = AnimatableBody3D.new()                          # (whoever stands on it goes round with it)
	_turning.position = o
	_turning.sync_to_physics = false
	add_child(_turning)
	for q: Array in [[2.85, 0.38, 0.19], [0.75, 4.2, 2.2]]:
		var cs := CollisionShape3D.new()
		var c := CylinderShape3D.new()
		c.radius = q[0]
		c.height = q[1]
		cs.shape = c
		cs.position.y = q[2]
		_turning.add_child(cs)
	var gold := _shiny(GOLD, 0.10)
	var light := _shiny(Color(1.0, 0.88, 0.60), 2.6)
	var silver := _shiny(Color(0.62, 0.63, 0.66), 0.10)
	_put(_drum_mesh(2.92, 2.85, 0.46), Vector3(0, 0.14, 0), gold, _turning)
	_put(_drum_mesh(2.78, 2.78, 0.02), Vector3(0, 0.375, 0), town._paintbox(Color(0.13, 0.13, 0.14), 0.7), _turning)
	_put(_drum_mesh(0.42, 0.85, 1.5, 24), Vector3(0, 2.75, 0), silver, _turning)
	_put(_drum_mesh(0.78, 0.42, 1.7, 24), Vector3(0, 1.2, 0), silver, _turning)
	var cloth := SurfaceTool.new()                              # the canopy: twelve gores up to a point, a scalloped edge
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	cloth.set_smooth_group(-1)
	var trim := SurfaceTool.new()
	trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	trim.set_smooth_group(-1)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var m := (a + b) * 0.5
		var at := func(e: float, rad: float, h: float) -> Vector3: return Vector3(cos(e) * rad, h, sin(e) * rad)
		var prev := [at.call(a, 3.15, 3.55), at.call(b, 3.15, 3.55)]
		for q: Array in [[2.2, 3.98], [1.1, 4.42], [0.45, 5.0], [0.06, 5.75]]:
			var next := [at.call(a, q[0], q[1]), at.call(b, q[0], q[1])]
			town._quad(cloth, prev[1], prev[0], next[0], next[1])
			prev = next
		town._quad(cloth, at.call(a, 3.15, 3.55), at.call(b, 3.15, 3.55), at.call(b, 0.8, 3.45), at.call(a, 0.8, 3.45))
		for s in 4:                                              # the edge hangs down in a curve and stands up in a fan
			var e := lerpf(a, b, s / 4.0)
			var f := lerpf(a, b, (s + 1) / 4.0)
			var d0 := 0.16 + 0.20 * sin(PI * s / 4.0)
			var d1 := 0.16 + 0.20 * sin(PI * (s + 1) / 4.0)
			town._quad(trim, at.call(e, 3.19, 3.62 - d0), at.call(f, 3.19, 3.62 - d1), at.call(f, 3.17, 3.72), at.call(e, 3.17, 3.72))
		if i % 3 == 0:
			for s in 7:
				var c: float = m + (s - 3) * 0.055
				var h := 0.75 - 0.065 * absf(s - 3) * absf(s - 3) * 0.6
				town._bar(trim, at.call(m, 3.17, 3.68), at.call(c, 3.25, 3.68 + h), 0.045)
	cloth.generate_normals()
	trim.generate_normals()
	_put(cloth.commit(), Vector3.ZERO, _shiny(Color(0.72, 0.60, 0.36), 0.06), _turning)
	_put(trim.commit(), Vector3.ZERO, _shiny(Color(0.90, 0.76, 0.42), 0.18), _turning)
	var strings := SurfaceTool.new()                            # strings of lights down the middle
	strings.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 22:
		var a := TAU * i / 22.0
		var d := Vector3(cos(a), 0, sin(a))
		town._bar(strings, d * 0.87 + Vector3.UP * 3.46, d * 0.45 + Vector3.UP * 2.03, 0.011)
		town._bar(strings, d * 0.45 + Vector3.UP * 2.03, d * 0.80 + Vector3.UP * 0.40, 0.011)
	strings.generate_normals()
	_put(strings.commit(), Vector3.ZERO, light, _turning, 120.0)
	var bulb := SphereMesh.new()
	bulb.radius = 0.035
	bulb.height = 0.07
	bulb.radial_segments = 6
	bulb.rings = 3
	bulb.material = light
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bulb
	mm.instance_count = 144
	for i in 144:
		var a := TAU * i / 72.0
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(cos(a) * 3.12, 3.40, sin(a) * 3.12) if i < 72 else Vector3(cos(a) * lerpf(0.9, 2.9, float(i % 6) / 5.0), 3.42, sin(a) * lerpf(0.9, 2.9, float(i % 6) / 5.0))))
	var bulbs := MultiMeshInstance3D.new()
	bulbs.multimesh = mm
	bulbs.visibility_range_end = 120.0
	bulbs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_turning.add_child(bulbs)
	var pole := _drum_mesh(0.028, 0.028, 3.1, 8)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 6:                                                # six horses, each on its pole; children on every other one
		var a := TAU * i / 6.0
		var p := Vector3(cos(a) * 2.02, 0.38, sin(a) * 2.02)
		_put(pole, p + Vector3.UP * 1.55, gold, _turning)
		var h := Folk.new()
		h.setup("today" if i % 4 < 2 else "today_w", 40 + i * 7)
		h.mount()
		h.scale = Vector3.ONE * 0.56
		h.position = p + Vector3.UP * 0.12
		h.rotation.y = -a + PI                                    # (nose first, the way it turns)
		_turning.add_child(h)
		if i % 2 == 1:
			h.hold("")
			h._body.visible = false
		h._process(0.2)
		h.set_process(false)
		for mi: MeshInstance3D in h.horse.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = gold if i % 2 == 0 else silver
		_riders.append(h)


func _physics_process(dt: float) -> void:
	_t += dt
	if _turning:
		_turning.rotation.y = fposmod(_turning.rotation.y - dt * 0.42, TAU)
		for i in _riders.size():
			_riders[i].position.y = 0.52 + 0.13 * sin(_t * 1.7 + i * PI)


# ------------------------------------------------------------------ the dome, the huts, the tent
func _dome() -> void:
	var y: float = town.floor_at(DOME.x, DOME.y)
	var o := Vector3(DOME.x, y, DOME.y)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var at := func(a: float, k: float) -> Vector3: return Vector3(cos(a) * 5.35 * cos(k * PI / 2), 2.35 + 2.35 * sin(k * PI / 2), sin(a) * 5.35 * cos(k * PI / 2))
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		for j in 6:
			town._quad(st, at.call(b, j / 6.0), at.call(a, j / 6.0), at.call(a, (j + 1) / 6.0), at.call(b, (j + 1) / 6.0))
		town._quad(st, at.call(a, 0.0), at.call(b, 0.0), at.call(b, 0.0) - Vector3.UP * 0.28, at.call(a, 0.0) - Vector3.UP * 0.28)
	st.generate_normals()
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.90, 0.90, 0.87)
	white.roughness = 0.55
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	_put(st.commit(), o, white)
	var dark := Color(0.19, 0.12, 0.09)
	for i in 16:                                               # a wall of dark wood and lit windows all round, and a counter on the side of the square
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		var p := Vector2(cos(a), sin(a)) * 4.55 + DOME
		var q := Vector2(cos(b), sin(b)) * 4.55 + DOME
		var d := (q - p).normalized()
		var len_ := p.distance_to(q)
		frame(p, d, Vector2(-d.y, d.x))
		slab("paint", 0.0, len_, 0.0, 0.15, y - 0.4, y + 0.85, dark)
		slab("paint", 0.0, 0.14, 0.0, 0.15, y + 0.85, y + 2.4, dark)
		slab("glow" if i % 3 != 1 else "glass", 0.14, len_, 0.06, 0.10, y + 0.85, y + 2.05, Color.WHITE)
		slab("paint", 0.0, len_, 0.0, 0.15, y + 2.05, y + 2.4, dark)
		slab("soft", 0.14, len_, 0.03, 0.06, y + 1.42, y + 1.48, dark)
		slab("paint", -0.05, len_ + 0.05, -0.32, 0.0, y + 0.95, y + 1.02, Color(0.42, 0.27, 0.16))
	for a: float in [-0.35, 1.5, 3.6]:
		var d := Vector2(cos(a), sin(a))
		var l := Label3D.new()
		l.text = "GRZANIEC"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 110
		l.pixel_size = 0.0075
		l.outline_size = 0
		l.modulate = Color(0.45, 0.10, 0.09)
		l.position = Vector3(DOME.x + d.x * 4.95, y + 3.42, DOME.y + d.y * 4.95)
		l.rotation = Vector3(-0.62, atan2(d.x, d.y), 0)
		l.visibility_range_end = 120.0
		add_child(l)


func _huts() -> void:
	var wood := Color(0.50, 0.355, 0.215)
	var names := ["PIERNIKI", "OSCYPEK", "PIEROGI", "BOMBKI"]
	for i in HUTS.size():
		var h: Array = HUTS[i]
		var look := Vector2(sin(h[2]), -cos(h[2]))
		var t := Vector2(-look.y, look.x)
		var mid := Vector2(h[0], h[1])
		var y: float = town.floor_at(h[0], h[1])
		frame(mid + look * 1.1 - t * 1.5, t, -look)
		for k in 8:                                              # boards
			var c := wood.darkened(0.10 * float((k * 5 + i) % 3))
			var y0 := y - 0.3 + k * 0.32 if k > 0 else y - 0.6
			var y1 := y - 0.3 + (k + 1) * 0.32
			slab("paint", 0.0, 3.0, 2.12, 2.2, y0, y1, c)
			slab("paint", 0.0, 0.08, 0.0, 2.2, y0, y1, c)
			slab("paint", 2.92, 3.0, 0.0, 2.2, y0, y1, c)
			if k < 4:
				slab("paint", 0.0, 3.0, 0.0, 0.08, y0, y1, c)
		slab("paint", -0.1, 3.1, -0.35, 0.35, y + 0.98, y + 1.05, wood.lightened(0.12))
		slab("glow", 0.5, 2.5, 1.98, 2.0, y + 1.95, y + 2.02)
		var tr: SurfaceTool = _s["soft"]                          # the roof: two slopes and a gable front and back
		for q: Array in [[[-0.3, -0.7, 2.12], [-0.3, 2.45, 2.12], [1.5, 2.45, 3.15], [1.5, -0.7, 3.15]], [[1.5, -0.7, 3.15], [1.5, 2.45, 3.15], [3.3, 2.45, 2.12], [3.3, -0.7, 2.12]]]:
			tr.set_color(Color(0.17, 0.15, 0.14))
			town._quad(tr, p3(q[0][0], q[0][1], y + q[0][2]), p3(q[1][0], q[1][1], y + q[1][2]), p3(q[2][0], q[2][1], y + q[2][2]), p3(q[3][0], q[3][1], y + q[3][2]))
		for d: float in [0.02, 2.18]:
			tr.set_color(wood)
			for v: Vector3 in [p3(0.0, d, y + 2.26), p3(3.0, d, y + 2.26), p3(1.5, d, y + 3.12)]:
				tr.add_vertex(v)
		slab("paint", 0.35, 2.65, -0.06, 0.0, y + 2.28, y + 2.66, Color(0.42, 0.09, 0.08))
		_label(names[i], 1.5, y + 2.47, -0.08, 0.26, Color(1.0, 0.93, 0.76))
		for k in 13:                                             # lights along the roof's edge
			var e := absf(k / 12.0 - 0.5) * 2.0
			slab("glow", -0.3 + 3.6 * k / 12.0 - 0.03, -0.3 + 3.6 * k / 12.0 + 0.03, -0.74, -0.68, y + 3.10 - e * 1.03, y + 3.16 - e * 1.03)
		for k in 9:                                              # what's for sale
			slab("soft", 0.25 + k * 0.29, 0.43 + k * 0.29, -0.15, 0.12, y + 1.05, y + 1.15 + 0.06 * float((k * 7 + i) % 4), [Color(0.62, 0.34, 0.14), Color(0.90, 0.78, 0.50), Color(0.78, 0.14, 0.13), Color(0.25, 0.42, 0.24)][(k + i) % 4])
		var f := Folk.new()                                      # who sells it
		f.setup("woman" if i % 2 == 0 else "man", 31 + i * 9)
		var p := mid - look * 0.1
		f.position = Vector3(p.x, y + 0.14, p.y)
		f.rotation.y = atan2(-look.x, -look.y)
		f.state = "talk" if i % 2 == 0 else ""
		add_child(f)


func _label(text: String, s: float, y: float, d: float, tall: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 96
	l.pixel_size = tall / 70.0
	l.modulate = col
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.position = p3(s, d, y)
	l.rotation.y = atan2(-_in.x, -_in.y)
	l.visibility_range_end = 90.0
	add_child(l)


## The fireworks, in a white tent along the south wall of St James's
func _tent() -> void:
	var y: float = town.floor_at(TENT.x + 1.0, TENT.y + 2.5)
	frame(TENT, Vector2(-0.12, 0.993), Vector2(0.993, 0.12))          # (looking at its front: the church on the left)
	var cream := Color(0.89, 0.86, 0.76)
	var wide := 5.4
	var deep := 8.0
	slab("paint", 0.0, 0.06, 0.0, deep, y - 0.3, y + 2.35, cream)
	slab("paint", wide - 0.06, wide, 0.0, deep, y - 0.3, y + 2.35, cream)
	slab("paint", 0.0, wide, deep - 0.06, deep, y - 0.3, y + 2.35, cream)
	var t: SurfaceTool = _s["soft"]
	t.set_color(cream)
	town._quad(t, p3(-0.15, -0.2, y + 2.3), p3(-0.15, deep + 0.1, y + 2.3), p3(wide * 0.5, deep + 0.1, y + 3.55), p3(wide * 0.5, -0.2, y + 3.55))
	town._quad(t, p3(wide * 0.5, -0.2, y + 3.55), p3(wide * 0.5, deep + 0.1, y + 3.55), p3(wide + 0.15, deep + 0.1, y + 2.3), p3(wide + 0.15, -0.2, y + 2.3))
	for d: float in [0.0, deep]:
		for v: Vector3 in [p3(0.0, d, y + 2.3), p3(wide, d, y + 2.3), p3(wide * 0.5, d, y + 3.5)]:
			t.add_vertex(v)
	slab("soft", 0.0, wide, -0.06, 0.0, y + 2.0, y + 2.42, Color(0.24, 0.10, 0.36))
	_label("FAJERWERKI!", wide * 0.5, y + 2.21, -0.08, 0.34, Color(1.0, 0.55, 0.92))
	for s: float in [0.0, wide - 0.45]:                         # the front's curtains, tied back
		slab("soft", s, s + 0.45, -0.03, 0.03, y - 0.1, y + 2.0, cream.darkened(0.05))
	slab("glow", 1.0, wide - 1.0, 2.0, 2.05, y + 2.22, y + 2.26)
	var r := RandomNumberGenerator.new()
	r.seed = 31
	slab("paint", 0.7, wide - 0.7, 1.7, 2.5, y - 0.3, y + 0.92, Color(0.22, 0.20, 0.24))
	for q: Array in [[0.75, wide - 0.8, 1.75, 0.92, 0.45], [0.2, wide - 0.2, 6.6, 0.0, 1.9]]:          # boxes on the counter, and stacks of them behind
		var s: float = q[0]
		while s < float(q[1]) - 0.25:
			var w := r.randf_range(0.18, 0.42)
			var h := 0.0
			while h < float(q[4]) * r.randf_range(0.6, 1.0):
				var up := r.randf_range(0.12, 0.34)
				slab("soft", s, s + w - 0.02, q[2], float(q[2]) + 0.42, y + float(q[3]) + h, y + float(q[3]) + h + up - 0.01, Color.from_hsv(r.randf(), 0.75, r.randf_range(0.5, 0.95)))
				h += up
			s += w
	for q: Array in [["man", 77, 2.2, 3.3, true], ["today", 12, 1.6, 0.6, false], ["today_w", 15, 3.0, 0.4, false]]:
		var f := Folk.new()
		f.setup(q[0], q[1])
		f.position = p3(q[2], q[3], y)
		f.rotation.y = atan2(_in.x, _in.y) if q[4] else atan2(-_in.x, -_in.y)
		add_child(f)
