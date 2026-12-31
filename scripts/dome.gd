extends "res://scripts/brickwork.gd"
## The round restaurant on the Rynek, from inside too (asked, 31 December 2026: the owner had lunch in it and sent photographs): dark ribs up to one point with cream cloth between them, paper lanterns, a pole wound with rope
## and a garland, a bar with lit panels all round it, wicker chairs, table lamps, and by the south window a free table with a plate of pierogi: F, and you look out at the Column of Our Lady.
## christmas.gd makes it (/root/Town/Christmas/Dome). No real names: neither the restaurant's nor what's on its menu.

const Folk := preload("res://scripts/folk.gd")
const Smith := preload("res://scripts/gunsmith.gd")
const Pierogi := preload("res://scripts/pierogi.gd")
const Words := preload("res://scripts/data/words.gd")
const AT := Vector2(-6.8, -38.6)
const SIDES := 20
const WALL := 4.60                                         # from the middle to the windows
const DOOR := 14                                           # which side stands open: the north, a little to the west
const WOOD_ := Color(0.150, 0.082, 0.052)
const CLOTH := Color(0.90, 0.80, 0.62)
const YOURS := PI * 0.5                                    # the free table: the south window
const HIGH := 0.05                                         # the floor

var _y := 0.0
var _plate: Node3D
var _left := 8                                             # what's still on it
var _sitting := false
var _t := 0.0
var _fly: MeshInstance3D
var _fly_t := -1.0
var _back := Vector3.ZERO


func ang(i: float) -> float:
	return TAU * i / SIDES


func spot(a: float, r: float, h: float) -> Vector3:
	return Vector3(AT.x + cos(a) * r, _y + h, AT.y + sin(a) * r)


## The curve of the roof: k 0 at its foot, 1 at the top
func _vault(a: float, k: float, inside := 0.0) -> Vector3:
	return spot(a, (5.35 - inside) * cos(k * PI / 2), 2.42 + (2.55 - inside) * sin(k * PI / 2))


func build() -> void:
	_y = town.floor_at(AT.x, AT.y)
	begin()
	_shell()
	_walls()
	_bar_()
	for i in 8:
		var a := YOURS + TAU * i / 8.0
		if absf(wrapf(a - ang(DOOR + 0.5), -PI, PI)) > 0.55:
			_table(a, i == 0)
	_screen(YOURS - TAU / 16.0)
	_screen(YOURS + TAU / 16.0)
	commit()
	var pane: MeshInstance3D = get_node_or_null("Clear")
	if pane:                                                   # (clean windows: you want to see the Column through them)
		pane.mesh.surface_get_material(0).albedo_color = Color(0.70, 0.80, 0.84, 0.045)
		pane.mesh.surface_get_material(0).metallic_specular = 0.35
	_pole()
	_lanterns()
	_people()
	for q: Array in [[0.0, 0.0, 3.1, 1.5, 6.5], [YOURS, 3.4, 1.25, 0.35, 2.2]]:
		var l := OmniLight3D.new()
		l.position = spot(q[0], q[1], q[2])
		l.light_color = Color(1.0, 0.83, 0.60)
		l.light_energy = q[3]
		l.omni_range = q[4]
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.0
		add_child(l)


func _cloth(col: Color, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow > 0.0:                                             # (daylight comes through it)
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = glow
	return m


func _shell() -> void:
	for skin in 2:                                             # white outside, cream inside
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		var d := 0.0 if skin == 0 else 0.10
		for i in SIDES:
			for j in 8:
				var q := [_vault(ang(i + 1), j / 8.0, d), _vault(ang(i), j / 8.0, d), _vault(ang(i), (j + 1) / 8.0, d), _vault(ang(i + 1), (j + 1) / 8.0, d)]
				if skin == 1:
					q.reverse()
				town._quad(st, q[0], q[1], q[2], q[3])
			if skin == 0:
				town._quad(st, _vault(ang(i), 0.0), _vault(ang(i + 1), 0.0), _vault(ang(i + 1), 0.0) - Vector3.UP * 0.26, _vault(ang(i), 0.0) - Vector3.UP * 0.26)
			else:                                              # from the foot of the roof in to the top of the windows
				town._quad(st, spot(ang(i), WALL - 0.02, 2.10), spot(ang(i + 1), WALL - 0.02, 2.10), _vault(ang(i + 1), 0.0, d), _vault(ang(i), 0.0, d))
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _cloth(Color(0.90, 0.90, 0.87) if skin == 0 else CLOTH, 0.0 if skin == 0 else 0.10)
		mi.visibility_range_end = 400.0 if skin == 0 else 40.0
		add_child(mi)
	var t: SurfaceTool = _s["soft"]
	for i in SIDES:                                            # the ribs, each of them a bent beam, and rings of wood between them
		var a := ang(i)
		var side := Vector3(-sin(a), 0, cos(a)) * 0.055
		var last := []
		for j in 13:
			var k := j / 12.0 * 0.975
			var o := _vault(a, k, 0.11)
			var n := (_vault(a, k, 0.11) - _vault(a, k, 0.30)).normalized()
			var w := side * lerpf(1.0, 0.35, k * k)
			var now := [o - w, o + w, o + w - n * 0.15, o - w - n * 0.15]
			if j > 0:
				t.set_color(WOOD_)
				for e in 4:
					town._quad(t, last[e], last[(e + 1) % 4], now[(e + 1) % 4], now[e])
			last = now
		for k: float in [0.02, 0.23]:
			bar("soft", _vault(ang(i), k, 0.19), _vault(ang(i + 1), k, 0.19), 0.040, WOOD_)
	for a: float in [-0.35, 1.5, 3.6]:
		var d := Vector2(cos(a), sin(a))
		var l := Label3D.new()
		l.text = "PIEROGI"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 110
		l.pixel_size = 0.0075
		l.outline_size = 0
		l.modulate = Color(0.45, 0.10, 0.09)
		l.position = Vector3(AT.x + d.x * 4.98, _y + 3.52, AT.y + d.y * 4.98)
		l.rotation = Vector3(-0.62, atan2(d.x, d.y), 0)
		l.double_sided = false
		l.visibility_range_end = 120.0
		add_child(l)


func _walls() -> void:
	for i in SIDES:
		var p := Vector2(cos(ang(i)), sin(ang(i))) * WALL + AT
		var q := Vector2(cos(ang(i + 1)), sin(ang(i + 1))) * WALL + AT
		var d := (q - p).normalized()
		var long := p.distance_to(q)
		frame(p, d, Vector2(-d.y, d.x))
		slab("paint", -0.075, 0.075, -0.03, 0.17, _y - 0.4, _y + 2.45, WOOD_)
		slab("paint", 0.0, long, 0.0, 0.13, _y + 2.08, _y + 2.45, WOOD_)
		if i == DOOR:                                          # the door stands open inwards, a red bow on it
			slab("paint", 0.075, long - 0.075, 0.0, 0.12, _y - 0.4, _y + HIGH, WOOD_)
			var h := q - d * 0.09
			frame(h, Vector2(-d.y, d.x), d)
			slab("paint", 0.12, 1.22, -0.02, 0.03, _y + 0.07, _y + 0.75, WOOD_)
			slab("clear", 0.22, 1.12, 0.0, 0.01, _y + 0.75, _y + 1.96)
			for s: Array in [[0.12, 0.22, 0.75, 2.05], [1.12, 1.22, 0.75, 2.05], [0.12, 1.22, 1.96, 2.05]]:
				slab("paint", s[0], s[1], -0.02, 0.03, _y + s[2], _y + s[3], WOOD_)
			for s: float in [-1.0, 1.0]:
				var o := p3(0.67, -0.05, _y + 1.55)
				var e := p3(0.67 + 0.17 * s, -0.07, _y + 1.63)
				var f := p3(0.67 + 0.16 * s, -0.07, _y + 1.47)
				for r: Array in [[o, e], [e, f], [f, o], [o, p3(0.67 + 0.09 * s, -0.06, _y + 1.22)]]:
					bar("soft", r[0], r[1], 0.030, Color(0.70, 0.05, 0.06))
			continue
		slab("paint", 0.0, long, 0.0, 0.13, _y - 0.4, _y + 0.78, WOOD_)
		slab("clear", 0.075, long - 0.075, 0.055, 0.065, _y + 0.78, _y + 2.08)
		slab("paint", 0.0, long, -0.10, 0.20, _y + 0.78, _y + 0.82, Color(0.30, 0.17, 0.10))
		slab("soft", 0.075, long - 0.075, 0.03, 0.09, _y + 1.72, _y + 1.76, WOOD_)
		if i % 4 == 2:                                         # curtains
			for k in 5:
				slab("soft", 0.09 + k * 0.045, 0.125 + k * 0.045, 0.14 + 0.02 * float(k % 2), 0.17 + 0.02 * float(k % 2), _y + 0.86, _y + 2.06, Color(0.50, 0.36, 0.22).darkened(0.12 * float(k % 2)))
	var t: SurfaceTool = _s["paint"]                           # dark boards
	for i in SIDES:
		t.set_color(Color(0.34, 0.27, 0.21).darkened(0.05 * float(i % 3)))
		for v: Vector3 in [spot(0, 0, HIGH), spot(ang(i), WALL + 0.05, HIGH), spot(ang(i + 1), WALL + 0.05, HIGH)]:
			t.add_vertex(v)


# ------------------------------------------------------------------ the bar round the pole
func _bar_() -> void:
	var n := 8
	for i in n:
		var a := TAU * (i + 0.5) / n
		var b := TAU * (i + 1.5) / n
		if i == 5:                                             # where you get in behind it: to the north
			continue
		var p := Vector2(cos(a), sin(a)) * 1.62 + AT
		var q := Vector2(cos(b), sin(b)) * 1.62 + AT
		var d := (q - p).normalized()
		var long := p.distance_to(q)
		frame(p, d, Vector2(-d.y, d.x))
		var grey := Color(0.56, 0.55, 0.54)
		slab("paint", 0.0, long, 0.03, 0.40, _y, _y + 1.08, Color(0.26, 0.11, 0.085))
		var lit := BoxMesh.new()
		lit.size = Vector3(long - 0.30, 0.76, 0.012)
		var l := _one(lit, p3(long * 0.5, 0.020, _y + 0.57), _cloth(Color(1.0, 0.90, 0.66), 0.42))
		l.rotation.y = atan2(-_in.x, -_in.y)
		for s: Array in [[0.10, 0.17, 0.13, 1.0], [long - 0.17, long - 0.10, 0.13, 1.0], [0.10, long - 0.10, 0.13, 0.20], [0.10, long - 0.10, 0.93, 1.0]]:
			slab("soft", s[0], s[1], 0.0, 0.03, _y + s[2], _y + s[3], grey)
		slab("paint", -0.06, long + 0.06, -0.10, 0.46, _y + 1.08, _y + 1.13, Color(0.30, 0.125, 0.095))
		if i % 2 == 0:                                         # menus, a till, glasses
			for k in 4:
				slab("soft", 0.30, 0.52, 0.08, 0.34, _y + 1.13 + k * 0.012, _y + 1.14 + k * 0.012, [Color(0.85, 0.84, 0.80), Color(0.30, 0.05, 0.07)][k % 2])
		else:
			for k in 5:
				bar("soft", p3(0.35 + k * 0.10, 0.22 + 0.06 * float(k % 2), _y + 1.13), p3(0.35 + k * 0.10, 0.22 + 0.06 * float(k % 2), _y + 1.24), 0.026, Color(0.80, 0.84, 0.86))
		if i == 1:
			slab("soft", 0.72, 1.02, 0.14, 0.18, _y + 1.20, _y + 1.46, Color(0.05, 0.05, 0.055))
			slab("soft", 0.80, 0.94, 0.12, 0.30, _y + 1.13, _y + 1.20, Color(0.07, 0.07, 0.075))


func _pole() -> void:
	var p := []
	for i in 110:                                              # rope, turn after turn
		var h := 1.0 + i * 0.0165
		p.append([h, 0.098 + 0.007 * float(i % 2)])
	var up := Node3D.new()
	up.position = Vector3(AT.x, _y, AT.y)
	up.rotation.x = -PI * 0.5
	add_child(up)
	p.reverse()                                                # (gunsmith.gd wants the front end last)
	Smith.turned(up, "dome_pole", [[4.86, 0.085], [0.0, 0.085]], 0.0, Smith.steel("dome_dark", WOOD_, WOOD_.lightened(0.1), 0.8, 0.3, 0.0), 14)
	Smith.turned(up, "dome_rope", p, 0.0, Smith.steel("dome_rope", Color(0.58, 0.43, 0.24), Color(0.78, 0.62, 0.38), 0.95, 0.5, 0.0), 16)
	var tufts: Array[Transform3D] = []
	var balls: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	var r := RandomNumberGenerator.new()
	r.seed = 31
	for i in 420:                                              # the garland, winding up it
		var k := i / 420.0
		var a := k * TAU * 5.0
		var o := spot(a, 0.17, 2.35 + k * 1.95)
		tufts.append(Transform3D(Basis.from_euler(Vector3(r.randf() * TAU, r.randf() * TAU, r.randf() * TAU)), o + Vector3(r.randf_range(-0.03, 0.03), r.randf_range(-0.03, 0.03), r.randf_range(-0.03, 0.03))))
		if i % 14 == 0:
			balls.append(Transform3D(Basis(), spot(a, 0.235, 2.33 + k * 1.95)))
		if i % 5 == 0:
			lights.append(Transform3D(Basis(), spot(a + 0.1, 0.225, 2.36 + k * 1.95)))
	for i in SIDES:                                            # and in swags over the windows
		if i == DOOR or i % 2 == 1:
			continue
		for j in 34:
			var k := j / 33.0
			var o := spot(ang(i + k), WALL - 0.10, 1.98 - 0.20 * sin(k * PI))
			tufts.append(Transform3D(Basis.from_euler(Vector3(r.randf() * TAU, r.randf() * TAU, r.randf() * TAU)), o))
			if j % 11 == 5:
				balls.append(Transform3D(Basis(), o - Vector3.UP * 0.06))
	var needle := BoxMesh.new()
	needle.size = Vector3(0.115, 0.012, 0.016)
	_lots(needle, tufts, _cloth(Color(0.075, 0.17, 0.085), 0.0))
	var ball := SphereMesh.new()
	ball.radius = 0.034
	ball.height = 0.068
	ball.radial_segments = 12
	ball.rings = 6
	var red := _cloth(Color(0.62, 0.05, 0.05), 0.05)
	red.roughness = 0.2
	_lots(ball, balls, red)
	var dot := SphereMesh.new()
	dot.radius = 0.009
	dot.height = 0.018
	dot.radial_segments = 6
	dot.rings = 3
	_lots(dot, lights, _cloth(Color(1.0, 0.84, 0.50), 2.2))
	for h: float in [1.62, 2.02]:                              # shelves round it, with bottles
		var c := CylinderMesh.new()
		c.top_radius = 0.36
		c.bottom_radius = 0.36
		c.height = 0.03
		_one(c, spot(0, 0, h), _cloth(Color(0.30, 0.125, 0.095), 0.0))
		for i in 11:
			var b := CylinderMesh.new()
			b.top_radius = 0.012
			b.bottom_radius = 0.030
			b.height = 0.24 + 0.03 * float(i % 3)
			b.radial_segments = 10
			var g := _cloth([Color(0.08, 0.16, 0.08), Color(0.30, 0.13, 0.04), Color(0.55, 0.60, 0.60), Color(0.35, 0.05, 0.05)][i % 4], 0.0)
			g.roughness = 0.1
			_one(b, spot(TAU * i / 11.0, 0.27, h + 0.015 + b.height * 0.5), g)


func _lots(m: Mesh, put: Array[Transform3D], mat: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = put.size()
	for i in put.size():
		mm.set_instance_transform(i, put[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.visibility_range_end = 45.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _one(m: Mesh, at: Vector3, mat: Material, to: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = at
	mi.visibility_range_end = 45.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(mi)
	return mi


func _lanterns() -> void:
	var paper := _cloth(Color(0.93, 0.91, 0.86), 0.22)
	for i in 15:
		var a := i * 2.399
		var r := 0.95 + 0.80 * sqrt(float(i))
		if r > 3.9:
			r = 3.9 - 0.3 * float(i % 3)
		var top := 2.42 + 2.44 * sqrt(maxf(0.0, 1.0 - pow(r / 5.2, 2.0)))
		var h := minf(top - 0.40, 3.75 - 0.16 * r - 0.25 * float(i % 3))
		var big := 0.15 + 0.035 * float((i * 7) % 4)
		var s := SphereMesh.new()
		s.radius = big
		s.height = big * 1.86
		s.radial_segments = 20
		s.rings = 12
		_one(s, spot(a, r, h), paper)
		var c := CylinderMesh.new()
		c.top_radius = 0.004
		c.bottom_radius = 0.004
		c.height = maxf(0.05, top - h - big)
		c.radial_segments = 4
		_one(c, spot(a, r, h + big + c.height * 0.5), _cloth(Color(0.12, 0.09, 0.07), 0.0))


# ------------------------------------------------------------------ tables and chairs
## A table against the windows: its long side towards the middle. s along the wall, d away from the window
func _table(a: float, yours: bool) -> void:
	var out := Vector2(cos(a), sin(a))
	var al := Vector2(-out.y, out.x)
	frame(AT + out * 4.22, al, -out)
	var oak := Color(0.52, 0.33, 0.17)
	for k in 5:                                                # boards
		var b := BoxMesh.new()
		b.size = Vector3(0.158, 0.04, 1.16)
		var m := _one(b, p3(0.0, 0.138 + k * 0.162, _y + 0.755), Smith.wood("dome_oak%d" % (k % 3), oak.darkened(0.08 + 0.05 * float(k % 3)), oak.lightened(0.16 - 0.05 * float(k % 3)), 0.42))
		m.rotation.y = atan2(_along.x, _along.y)
	slab("paint", -0.05, 0.05, 0.40, 0.50, _y + HIGH, _y + 0.735, WOOD_)
	slab("paint", -0.32, 0.32, 0.41, 0.49, _y + HIGH, _y + HIGH + 0.05, WOOD_)
	slab("paint", -0.05, 0.05, 0.18, 0.72, _y + HIGH, _y + HIGH + 0.05, WOOD_)
	var o := p3(-0.36, 0.17, _y + 0.775)                       # a black lamp with a cone of a shade
	bar("soft", o, o + Vector3.UP * 0.30, 0.009, Color(0.03, 0.03, 0.032))
	bar("soft", o, o + Vector3.UP * 0.012, 0.055, Color(0.03, 0.03, 0.032))
	var shade := CylinderMesh.new()
	shade.top_radius = 0.052
	shade.bottom_radius = 0.078
	shade.height = 0.125
	shade.cap_top = true
	shade.cap_bottom = false
	_one(shade, o + Vector3.UP * 0.335, _cloth(Color(0.035, 0.035, 0.038), 0.0))
	var under := CylinderMesh.new()
	under.top_radius = 0.066
	under.bottom_radius = 0.066
	under.height = 0.004
	_one(under, o + Vector3.UP * 0.285, _cloth(Color(1.0, 0.86, 0.62), 1.3))
	for e: float in [-1.0, 1.0]:                               # a basket for bread
		slab("soft", -0.17, 0.17, 0.20 + 0.055 * e, 0.21 + 0.055 * e, _y + 0.775, _y + 0.825, Color(0.80, 0.60, 0.40))
		slab("soft", 0.165 * e - 0.005, 0.165 * e + 0.005, 0.145, 0.265, _y + 0.775, _y + 0.825, Color(0.74, 0.54, 0.35))
	slab("soft", -0.17, 0.17, 0.15, 0.26, _y + 0.775, _y + 0.782, Color(0.70, 0.50, 0.32))
	slab("soft", 0.27, 0.43, 0.12, 0.20, _y + 0.775, _y + 0.835, Color(0.55, 0.32, 0.15))          # oil and vinegar in a little crate
	for k in 2:
		bar("soft", p3(0.31 + k * 0.08, 0.16, _y + 0.80), p3(0.31 + k * 0.08, 0.16, _y + 0.93), 0.021, [Color(0.55, 0.50, 0.25), Color(0.09, 0.05, 0.04)][k])
		bar("soft", p3(0.31 + k * 0.08, 0.16, _y + 0.93), p3(0.31 + k * 0.08, 0.16, _y + 0.985), 0.008, Color(0.05, 0.05, 0.05))
	if yours:
		_chair(p2(0.0, 1.30), out)
		_plate = _dish(p3(0.0, 0.66, _y + 0.776), 8)
		_plate.rotation.y = atan2(-out.x, -out.y)
		_coffee(p3(0.33, 0.50, _y + 0.776))
		return
	for s: float in [-1.0, 1.0]:
		_chair(p2(0.86 * s, 0.46), al * -s)


func p2(s: float, d: float) -> Vector2:
	return _from + _along * s + _in * d


## Black wicker on bent cane; to: where whoever sits in it looks
func _chair(at_: Vector2, to: Vector2) -> void:
	var was := [_from, _along, _in]
	frame(at_, Vector2(-to.y, to.x), to)
	var black := Color(0.045, 0.045, 0.05)
	var cane := Color(0.40, 0.22, 0.10)
	var h := _y + HIGH
	slab("paint", -0.23, 0.23, -0.21, 0.23, h + 0.40, h + 0.45, black)
	for s: float in [-1.0, 1.0]:
		bar("soft", p3(0.21 * s, 0.20, h), p3(0.21 * s, 0.20, h + 0.42), 0.015, cane)
		bar("soft", p3(0.21 * s, -0.24, h), p3(0.23 * s, -0.25, h + 0.86), 0.015, cane)
		var last := p3(0.23 * s, -0.25, h + 0.72)              # the arm: from the back, forward and round down to the seat
		for q: Array in [[0.26, -0.05, 0.69], [0.27, 0.12, 0.65], [0.265, 0.21, 0.57], [0.25, 0.21, 0.48], [0.235, 0.14, 0.43]]:
			var now := p3(float(q[0]) * s, q[1], h + float(q[2]))
			bar("soft", last, now, 0.014, cane)
			last = now
	var prev := p3(-0.23, -0.25, h + 0.86)
	for k in 7:
		var x := lerpf(-0.23, 0.23, k / 6.0)
		var now := p3(x, -0.25 - 0.05 * sin(PI * k / 6.0), h + 0.86 + 0.05 * sin(PI * k / 6.0))
		if k > 0:
			bar("soft", prev, now, 0.014, cane)
			var t: SurfaceTool = _s["soft"]
			t.set_color(black.lightened(0.03 * float(k % 2)))
			town._quad(t, prev - Vector3.UP * 0.40, now - Vector3.UP * 0.40, now, prev)
		prev = now
	frame(was[0], was[1], was[2])


## Between two tables: an arched frame of red-brown wood with rippled glass in it, a scroll of iron on top
func _screen(a: float) -> void:
	var out := Vector2(cos(a), sin(a))
	frame(AT + out * 4.42, -out, Vector2(-out.y, out.x))
	var red := Color(0.36, 0.115, 0.065)
	slab("clear", 0.05, 1.0, -0.006, 0.006, _y + 0.25, _y + 1.12)
	var last := Vector3.ZERO
	for k in 9:
		var now := p3(k / 8.0 * 1.05, 0.0, _y + 1.10 + 0.16 * sin(PI * (0.25 + 0.55 * k / 8.0)))
		if k > 0:
			bar("paint", last, now, 0.032, red)
		last = now
	for s: float in [0.0, 0.52, 1.05]:
		slab("paint", s - 0.03, s + 0.03, -0.03, 0.03, _y, _y + 1.22, red)
	for h: float in [0.22, 0.72]:
		slab("paint", 0.0, 1.05, -0.022, 0.022, _y + h, _y + h + 0.05, red)
	for g in 26:                                               # the ripples
		slab("soft", 0.05 + 0.036 * g, 0.066 + 0.036 * g, -0.009, 0.009, _y + 0.28 + 0.02 * float((g * 7) % 5), _y + 1.06 - 0.02 * float((g * 5) % 4), Color(0.50, 0.44, 0.40))


# ------------------------------------------------------------------ what's on the tables
## Pierogi as they're served there: pale and soft, with bacon, fried onion and spring onion, a pot of cream and some cress
func _dish(at_: Vector3, n: int) -> Node3D:
	var root := Node3D.new()
	root.position = at_
	root.scale = Vector3.ONE * 1.22
	add_child(root)
	var china := _cloth(Color(0.80, 0.80, 0.79), 0.0)
	china.roughness = 0.12
	Smith.turned(_flat(root), "dome_plate", [[0.004, 0.0], [0.004, 0.075], [0.006, 0.085], [0.016, 0.135], [0.019, 0.141], [0.016, 0.142], [0.002, 0.090], [0.0, 0.075], [0.0, 0.0]], 0.0, china, 40)
	for i in n:
		var p := _one(Pierogi.boiled(), Vector3.ZERO, null, root)
		p.name = "P%d" % i
		var a := TAU * i / 8.0 + 0.25
		p.position = Vector3(cos(a) * (0.082 if i % 3 else 0.070), 0.017, sin(a) * (0.080 if i % 2 else 0.068))
		p.rotation = Vector3(0.10 * sin(i * 2.0), -a - PI * 0.5 + 0.5 * sin(i * 3.1), 0.08 * cos(i * 1.7))
	var pot := _flat(root)
	pot.position = Vector3(-0.012, 0.006, 0.0)
	Smith.turned(pot, "dome_pot", [[0.0, 0.0], [0.0, 0.021], [0.030, 0.026], [0.034, 0.028], [0.035, 0.025], [0.024, 0.023], [0.024, 0.0]], 0.0, china, 28)
	var cream := SphereMesh.new()
	cream.radius = 0.022
	cream.height = 0.018
	_one(cream, Vector3(-0.012, 0.034, 0.0), _cloth(Color(0.90, 0.88, 0.82), 0.0), root)
	var cress: Array[Transform3D] = []
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for i in 46:
		cress.append(Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.7, 0.7), r.randf() * TAU, r.randf_range(-0.7, 0.7))), root.transform * (Vector3(0.034, 0.024, -0.012) + Vector3(r.randf_range(-0.020, 0.020), r.randf_range(-0.008, 0.014), r.randf_range(-0.020, 0.020)))))
	var leaf := BoxMesh.new()
	leaf.size = Vector3(0.009, 0.001, 0.006)
	_lots(leaf, cress, _cloth(Color(0.13, 0.30, 0.08), 0.0))
	return root


func _flat(to: Node3D) -> Node3D:                              # (gunsmith.gd turns things along z: stand them up)
	var n := Node3D.new()
	n.rotation.x = -PI * 0.5
	to.add_child(n)
	return n


func _coffee(at_: Vector3) -> void:
	var root := Node3D.new()
	root.position = at_
	add_child(root)
	var china := _cloth(Color(0.86, 0.86, 0.85), 0.0)
	china.roughness = 0.12
	var n := _flat(root)
	Smith.turned(n, "dome_saucer", [[0.002, 0.0], [0.002, 0.030], [0.010, 0.068], [0.012, 0.070], [0.008, 0.068], [0.0, 0.032], [0.0, 0.0]], 0.0, china, 32)
	Smith.turned(n, "dome_cup", [[0.004, 0.0], [0.004, 0.020], [0.010, 0.026], [0.036, 0.040], [0.058, 0.045], [0.058, 0.042], [0.050, 0.040], [0.050, 0.0]], 0.0, china, 32)
	Smith.add(root, Smith.tube("dome_ear", [Vector3(0.041, 0.050, 0), Vector3(0.062, 0.052, 0), Vector3(0.066, 0.036, 0), Vector3(0.036, 0.018, 0)], [Vector2(0.004, 0.003), Vector2(0.004, 0.003), Vector2(0.004, 0.003), Vector2(0.004, 0.003)], Vector3.BACK, 10, 5), china)
	var c := CylinderMesh.new()
	c.top_radius = 0.039
	c.bottom_radius = 0.039
	c.height = 0.002
	_one(c, Vector3(0, 0.0515, 0), _cloth(Color(0.62, 0.44, 0.28), 0.0), root)


func _people() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for i: int in [1, 2, 4, 6, 7]:
		var a := YOURS + TAU * i / 8.0
		if absf(wrapf(a - ang(DOOR + 0.5), -PI, PI)) <= 0.55:
			continue
		var out := Vector2(cos(a), sin(a))
		var al := Vector2(-out.y, out.x)
		var o := AT + out * 4.22 - out * 0.46
		for s: float in ([-1.0, 1.0] if i != 4 else [1.0]):
			var f := Folk.new()
			f.setup("today" if (i + int(s)) % 2 == 0 else "today_w", 60 + i * 7 + int(s))
			f.hold("")
			f.state = "sit" if r.randf() < 0.5 else "talk"
			var p := o + al * 0.86 * s
			add_child(f)
			f.position = Vector3(p.x, _y + HIGH, p.y)
			f.rotation.y = atan2(al.x * s, al.y * s)
			f.sit_at(0.45)
			frame(AT + out * 4.22, al, -out)
			_dish(p3(0.30 * s, 0.60, _y + 0.776), 3 + r.randi() % 5)
	var w := Folk.new()                                        # behind the bar
	w.setup("today_w", 17)
	w.hold("")
	w.position = spot(PI * 0.5, 0.86, HIGH)
	w.rotation.y = PI
	w.state = "talk"
	add_child(w)


# ------------------------------------------------------------------ sitting down (on the free walk)
func _seat_at() -> Vector3:
	return spot(YOURS, 4.22 - 1.30, HIGH)


func inside(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(AT) < WALL and absf(p.y - _y) < 2.0


func hint() -> String:
	if _sitting:
		return "F   Take a pieróg" if _left > 0 else "F   Get up"
	return "F   Sit down to a plate of pierogi" if inside(town.walker.global_position) and town.walker.global_position.distance_to(_seat_at()) < 1.5 else ""


func use() -> void:
	var w: CharacterBody3D = town.walker
	if not _sitting:
		_sitting = true
		_left = 8
		for i in 8:
			_plate.get_node("P%d" % i).visible = true
		_back = w.global_position
		w.tied = true
		w.velocity = Vector3.ZERO
		w.global_position = _seat_at()
		w.rotation.y = 0.0 if absf(YOURS) < 0.01 else PI        # (to the south: the Column)
		w._pitch = -0.42
		w.cam.rotation.x = -0.42
		w.arms.visible = false
		Sfx.near("step_wood")
	elif _left > 0 and _fly_t < 0.0:
		_left -= 1
		_fly = _plate.get_node("P%d" % [4, 5, 3, 6, 2, 7, 1, 0][7 - _left])
		_fly_t = 0.0
	elif _left <= 0:
		get_up()


func get_up() -> void:
	if not _sitting:
		return
	_sitting = false
	var w: CharacterBody3D = town.walker
	w.tied = false
	w.global_position = _back
	w.cam.position = Vector3(0, 1.66, 0)


func _process(dt: float) -> void:
	_t += dt
	if not _sitting:
		return
	var w: CharacterBody3D = town.walker
	w.cam.position = Vector3(0, 1.17, -0.10)                   # sitting down your eyes are lower
	if _fly_t >= 0.0 and _fly != null:                         # up from the plate, and gone
		if _fly_t == 0.0:
			_fly.set_meta("was", _fly.transform)
		_fly_t += dt
		var k := smoothstep(0.0, 0.55, _fly_t)
		var to: Vector3 = _plate.global_transform.affine_inverse() * (w.cam.global_transform * Vector3(0, -0.075, -0.13))
		_fly.position = (_fly.get_meta("was") as Transform3D).origin.lerp(to, k) + Vector3.UP * 0.05 * sin(k * PI)
		if _fly_t > 0.55:
			_fly.visible = false
			_fly.transform = _fly.get_meta("was")
			_fly_t = -1.0
			Sfx.near("eat")
			if _left == 0:
				town.hud.tell("Pierogi ruskie are filled with potatoes, curd cheese and onion. Their name comes from Ruthenia, the old borderland in the east, and not from Russia.")
	if not town.hud.paused():
		for key: Key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SPACE]:
			if Input.is_physical_key_pressed(key) and _fly_t < 0.0:
				get_up()
				return
