extends "res://scripts/war_town.gd"
## Racibórz from 1920 to 1989: before the war (the houses that stood where the concrete blocks are now, from data/1920.bin), in the war, and
## in the time of the blocks. What each level needs besides (sandbags, ruins, the armoured train) it puts down itself with prop().
## Lives at /root/Town/WarTown, like today's.

const LIGHT: Dictionary = preload("res://scripts/era_1648.gd").SUMMER


func build() -> void:
	_begin()
	_finish_nothing()
	_castle_gate()
	(_leaves[0] as Node3D).scale = Vector3.ONE * 0.001          # (no car in this gate)
	_castle_windows()
	_snowfall()
	_snow.emitting = false
	if town.year == 1945:
		_smoke()
	if town.year in [1920, 1921, 1945] or town.year in [1981, 1983]:
		town._column(Vector3(-1.0, town.height(-1.0, 3.5), 3.5))
	blocks.append([-1.0, 3.5, 4.2])
	for w: Array in town.head["jail"]:              # the wall round the prison (its side gate is the gap at -379, 1039)
		for i in 4:
			blocks.append([lerpf(w[0], w[2], (i + 0.5) / 4.0), lerpf(w[1], w[3], (i + 0.5) / 4.0), 0.5])
	for i in 21:
		blocks.append([90.3, -413.0 + i * 1.5, 0.75])
		blocks.append([19.5, -412.0 + i * 1.9, 0.75])
	for i in 15:
		opens.append([83.0 + i * 1.45, -417.4, 1.7])
	set_hour(Settings.arg("hour", "day"))


func _finish_nothing() -> void:
	st.clear()
	_begin()


## Snow falling (or not): the levels in winter turn it on
func snowing(on: bool) -> void:
	_snow.emitting = on
	_snow.amount = 900
	_snow.lifetime = 5.0
	_snow.direction = Vector3(0.1, -1, 0.05)
	_snow.initial_velocity_min = 1.6
	_snow.initial_velocity_max = 2.6
	_snow.scale_amount_min = 0.5
	_snow.scale_amount_max = 1.1
	_snow.color = Color(0.93, 0.95, 1.0, 0.85)


func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = (LIGHT if town.season in ["summer", "autumn"] else HOURS).get(h, LIGHT["day"]).duplicate()
	if town.season == "autumn" and h == "day":
		to["elev"] = 26.0
		to["sun"] = 1.7
		to["sun_col"] = Color(1.0, 0.88, 0.72)
	if h == "night":
		to["ambient"] = 2.4
		to["sun"] = 0.8
		to["sky"] = 0.45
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


func prop(q: Array) -> void:
	match q[0]:
		"sandbags":                                   # from, to
			_sandbag_line(q[1], q[2], q[3] if q.size() > 3 else 1.2)
			_finish()
		"ruin":                                       # where, how tall: a house burning
			ruin(q[1], q[2])
		"bruno":                                      # from, to: the armoured train, along the rails
			_bruno(q[1], q[2])
		"phonehut":                                   # where, which way: boards, a roof of tar paper, a lit window, a pole with its wires
			_phone_hut(q[1], q[2])
		"wire":                                       # from, to
			_wire(q[1], q[2])
		"tower":                                      # a guard tower
			var t := ground(q[1].x, q[1].y)
			for s2: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				beam(t + Vector3(s2.x * 1.2, -0.3, s2.y * 1.2), t + Vector3(s2.x * 1.0, 5.5, s2.y * 1.0), 0.09, LOG)
			box(t + Vector3.UP * 5.5, Vector3.RIGHT, Vector3.BACK, Vector3(2.8, 0.15, 2.8), PLANK)
			box(t + Vector3.UP * 7.2, Vector3.RIGHT, Vector3.BACK, Vector3(3.2, 0.12, 3.2), DARK)
			blocks.append([q[1].x, q[1].y, 1.5])
			_finish()
		"flag":
			_flag_at(q[1], q[2] if q.size() > 2 else 9.0)
		"helicopter":                                 # where, turn: white over blue, standing with its blades drooping
			_helicopter(q[1], q[2] if q.size() > 2 else 0.0)
		"tree":                                       # a Christmas tree with lights
			_christmas(q[1])
		_:
			super.prop(q)


func _helicopter(at: Vector2, turn: float) -> void:
	var o := ground(at.x, at.y)
	_hums(o, "helicopter", 200.0)
	var x := Vector3(cos(turn), 0, -sin(turn))                  # the way it's pointing
	var z := Vector3(sin(turn), 0, cos(turn))
	var white := Color(0.90, 0.90, 0.88)
	var blue := Color(0.16, 0.28, 0.52)
	var glass := Color(0.10, 0.14, 0.18)
	var rings := [[5.4, 0.35, 0.40, 1.65], [4.9, 0.95, 0.85, 1.75], [3.9, 1.22, 1.15, 1.9], [-2.6, 1.25, 1.2, 1.95], [-4.2, 0.85, 0.8, 2.3], [-9.6, 0.24, 0.28, 3.0]]
	for i in rings.size() - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in 12:
			var u0 := TAU * k / 12.0
			var u1 := TAU * (k + 1) / 12.0
			var p := func(r: Array, u: float) -> Vector3: return o + x * float(r[0]) + z * cos(u) * float(r[1]) + Vector3.UP * (float(r[3]) + sin(u) * float(r[2]))
			var side := absf(cos((u0 + u1) * 0.5))
			var up := sin((u0 + u1) * 0.5)
			st.set_color(glass if i == 1 and up > -0.2 and up < 0.8 else (blue if up < -0.3 or (side > 0.9 and i > 1) else white))
			quad(p.call(a, u0), p.call(a, u1), p.call(b, u1), p.call(b, u0))
			quad(p.call(b, u0), p.call(b, u1), p.call(a, u1), p.call(a, u0))
	for s: float in [-1.0, 1.0]:
		for i in 4:
			box(o + x * (2.2 - i * 1.3) + z * 1.24 * s + Vector3.UP * 2.05, x, z, Vector3(0.5, 0.5, 0.06), glass)
		beam(o + x * -1.4 + z * 0.9 * s + Vector3.UP * 1.1, o + x * -1.6 + z * 1.7 * s + Vector3.UP * 0.45, 0.07, DARK)
		box(o + x * -1.6 + z * 1.7 * s, x, z, Vector3(0.9, 0.8, 0.25), DARK)
	box(o + x * 3.6, x, z, Vector3(0.7, 0.6, 0.5), DARK)
	box(o + x * 0.6 + Vector3.UP * 2.9, x, z, Vector3(3.6, 0.75, 1.3), white.darkened(0.06))
	beam(o + x * 0.6 + Vector3.UP * 3.6, o + x * 0.6 + Vector3.UP * 4.25, 0.14, DARK)
	for i in 5:
		var d := x.rotated(Vector3.UP, TAU * i / 5.0 + 0.3)
		beam(o + x * 0.6 + Vector3.UP * 4.2, o + x * 0.6 + d * 4.6 + Vector3.UP * 4.15, 0.07, DARK)
		beam(o + x * 0.6 + d * 4.6 + Vector3.UP * 4.15, o + x * 0.6 + d * 8.4 + Vector3.UP * 3.65, 0.06, DARK)
	box(o + x * -9.6 + Vector3.UP * 2.9, x, z, Vector3(1.0, 2.0, 0.14), blue)
	for i in 3:
		var d := (x * cos(TAU * i / 3.0) + Vector3.UP * sin(TAU * i / 3.0)) * 1.2
		beam(o + x * -9.7 + z * 0.3 + Vector3.UP * 4.4, o + x * -9.7 + z * 0.3 + Vector3.UP * 4.4 + d, 0.05, DARK)
	box(o + z * 1.9, x, z, Vector3(1.0, 0.35, 0.8), PLANK)
	for i in 10:
		var p := at + Vector2(x.x, x.z) * (4.8 - i * 1.5)
		blocks.append([p.x, p.y, 1.7 if i < 7 else 0.8])
	_finish()


func _wire(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2.5))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var g := ground(p.x, p.y)
		beam(g - Vector3.UP * 0.3, g + Vector3.UP * 1.3, 0.05, LOG.darkened(0.2))
		if i < n:
			var q := a.lerp(b, float(i + 1) / n)
			var g2 := ground(q.x, q.y)
			for h: float in [0.35, 0.8, 1.2]:
				beam(g + Vector3.UP * h, g2 + Vector3.UP * (h + (0.2 if i % 2 == 0 else -0.15)), 0.012, Color(0.35, 0.34, 0.32))
		blocks.append([p.x, p.y, 0.9])
		blocks.append([p.x + (b.x - a.x) / n * 0.5, p.y + (b.y - a.y) / n * 0.5, 0.9])
	_finish()


## The railwaymen's hut with the telephone on its wall: that side is the one with nothing else on it
func _phone_hut(at: Vector2, turn: float) -> void:
	var o := ground(at.x, at.y)
	var z := Vector3(sin(turn), 0, cos(turn))
	var x := Vector3.UP.cross(z)
	var boards := Color(0.30, 0.24, 0.17)
	box(o - Vector3.UP * 0.3, x, z, Vector3(2.5, 0.42, 2.5), Color(0.36, 0.34, 0.31))
	box(o + Vector3.UP * 0.1, x, z, Vector3(2.2, 2.3, 2.2), boards)
	for s: float in [-1.0, 1.0]:                            # the boards' edges, the corners
		for i in 7:
			box(o + x * 1.105 * s + z * (-0.9 + i * 0.3) + Vector3.UP * 0.12, z, x, Vector3(0.03, 2.24, 0.02), boards.darkened(0.35))
			box(o + z * 1.105 * s + x * (-0.9 + i * 0.3) + Vector3.UP * 0.12, x, z, Vector3(0.03, 2.24, 0.02), boards.darkened(0.35))
		for k: float in [-1.0, 1.0]:
			box(o + x * 1.10 * s + z * 1.10 * k + Vector3.UP * 0.1, x, z, Vector3(0.12, 2.3, 0.12), boards.darkened(0.2))
	box(o + Vector3.UP * 2.40, x, z, Vector3(2.9, 0.12, 2.9), Color(0.09, 0.09, 0.095))
	box(o + Vector3.UP * 2.52 , x, z, Vector3(1.6, 0.10, 2.8), Color(0.08, 0.08, 0.085))
	box(o + x * 1.12 + Vector3.UP * 1.15, x, z, Vector3(0.04, 0.75, 0.9), Color(0.55, 0.52, 0.44))
	box(o - z * 1.12 + Vector3.UP * 0.12, x, z, Vector3(0.85, 1.95, 0.05), Color(0.16, 0.24, 0.18))
	beam(o - x * 1.5 - z * 0.9 - Vector3.UP * 0.4, o - x * 1.5 - z * 0.9 + Vector3.UP * 6.2, 0.09, LOG)          # the pole
	box(o - x * 1.5 - z * 0.9 + Vector3.UP * 5.7, x, z, Vector3(1.3, 0.09, 0.09), LOG)
	for k: float in [-0.5, 0.5]:
		beam(o - x * (1.5 - k) - z * 0.9 + Vector3.UP * 5.8, o - x * 0.4 + z * 0.9 + Vector3.UP * 2.45, 0.012, DARK)
	_finish()
	var pane := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.02, 0.60, 0.74)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.5, 0.4, 0.2)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.72, 0.36)
	m.emission_energy_multiplier = 0.9
	bm.material = m
	pane.mesh = bm
	add_child(pane)
	pane.global_transform = Transform3D(Basis(x, Vector3.UP, z), o + x * 1.145 + Vector3.UP * 1.52)
	var lamp := OmniLight3D.new()                           # over the telephone
	lamp.light_color = Color(1.0, 0.76, 0.42)
	lamp.light_energy = 1.7
	lamp.omni_range = 6.0
	lamp.position = o + z * 1.75 + Vector3.UP * 2.35
	add_child(lamp)
	var bulb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	sm.material = m
	bulb.mesh = sm
	bulb.position = o + z * 1.32 + Vector3.UP * 2.28
	add_child(bulb)
	for p: Vector2 in [at, at + Vector2(x.x, x.z) * 0.9, at - Vector2(x.x, x.z) * 1.1, at - Vector2(z.x, z.z) * 0.9]:
		blocks.append([p.x, p.y, 0.9])


## Something that goes on making a noise where it stands
func _hums(at: Vector3, nm: String, far: float, db := -8.0) -> void:
	var n := Node3D.new()
	n.position = at + Vector3.UP * 2.0
	add_child(n)
	Sfx.burn.call_deferred(n, nm, far, db)


## The armoured train of 1921: bruno.gd
var bruno: Node3D
func _bruno(a: Vector2, b: Vector2) -> void:
	_hums(ground(a.x, a.y) + Vector3((b - a).normalized().x, 0, (b - a).normalized().y) * 28.0, "steam", 120.0)
	bruno = preload("res://scripts/bruno.gd").new()
	bruno.setup(town, a, b)
	add_child(bruno)
	var s := 0.0
	while s < bruno.LONG:
		var p := a + (b - a).normalized() * s
		blocks.append([p.x, p.y, 1.75])
		s += 1.2


func _flag_at(at: Vector2, tall: float) -> void:
	var o := ground(at.x, at.y)
	beam(o, o + Vector3.UP * tall, 0.06, PLANK)
	_finish(false)
	var q := PlaneMesh.new()
	q.size = Vector2(2.6, 1.6)
	q.subdivide_width = 14
	q.orientation = PlaneMesh.FACE_Z
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/data/made.gd").shader("flag1900")
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = o + Vector3(1.35, tall - 0.9, 0)
	add_child(mi)


func _christmas(at: Vector2) -> void:
	var o := ground(at.x, at.y)
	beam(o, o + Vector3.UP * 1.4, 0.16, LOG)
	for i in 6:
		var r := 2.6 - i * 0.40
		var y := 1.0 + i * 1.15
		for k in 10:
			st.set_color(Color(0.07, 0.17, 0.08).lightened(0.03 * float(k % 3)))
			for p: Vector3 in [o + Vector3(cos(TAU * k / 10.0) * r, y, sin(TAU * k / 10.0) * r), o + Vector3(cos(TAU * (k + 1) / 10.0) * r, y, sin(TAU * (k + 1) / 10.0) * r), o + Vector3.UP * (y + 2.0)]:
				st.add_vertex(p)
	_finish()
	for i in 26:
		var a := i * 2.4
		var y := 1.2 + i * 0.24
		var r := 2.55 * (1.0 - i / 30.0)
		var s := SphereMesh.new()
		s.radius = 0.07
		s.height = 0.14
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = [Color(1.0, 0.8, 0.4), Color(1.0, 0.3, 0.2), Color(0.4, 0.8, 1.0)][i % 3]
		s.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = s
		mi.position = o + Vector3(cos(a) * r, y, sin(a) * r)
		add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.45)
	l.omni_range = 18.0
	l.light_energy = 2.2
	l.position = o + Vector3.UP * 4.0
	add_child(l)
	blocks.append([at.x, at.y, 2.2])


## Every phase after 1918 ends under the white and red
func banner(at: Vector3, tall: float) -> void:
	_flag_at(Vector2(at.x, at.z), tall + 1.0)


func feast() -> void:
	pass
