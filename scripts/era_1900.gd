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
	if town.year in [1920, 1921, 1945] or town.year == 1981:
		town._column(Vector3(-1.0, town.height(-1.0, 3.5), 3.5))
	blocks.append([-1.0, 3.5, 4.2])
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
		"tree":                                       # a Christmas tree with lights
			_christmas(q[1])
		_:
			super.prop(q)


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


## An armoured train: an engine between two gun wagons and two for men, all riveted plate
func _bruno(a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	var x := Vector3(d.x, 0, d.y)
	var z := Vector3(-d.y, 0, d.x)
	var plate := Color(0.30, 0.33, 0.28)
	var at := a
	for i in 5:
		var l := 9.0 if i != 2 else 11.0
		var c := at + d * l * 0.5
		var o := ground(c.x, c.y)
		var col := plate.darkened(0.05 * float(i % 3))
		box(o + Vector3.UP * 0.75, x, z, Vector3(l - 0.5, 0.35, 2.7), DARK.lightened(0.06))
		box(o + Vector3.UP * 1.1, x, z, Vector3(l - 0.7, 2.3, 2.9), col)
		if i == 2:                                      # the engine: a boiler under plates, a chimney, a cab
			box(o + Vector3.UP * 3.4 - x * 1.5, x, z, Vector3(5.5, 0.8, 1.8), col.darkened(0.1))
			beam(o + Vector3.UP * 3.8 - x * 3.4, o + Vector3.UP * 5.0 - x * 3.4, 0.28, DARK)
			box(o + Vector3.UP * 3.4 + x * 3.6, x, z, Vector3(2.4, 1.0, 2.7), col)
		elif i in [0, 4]:                               # a turret and its gun
			box(o + Vector3.UP * 3.4, x, z, Vector3(2.6, 1.0, 2.2), col.darkened(0.12))
			var s := -1.0 if i == 0 else 1.0
			beam(o + Vector3.UP * 3.95 + x * 1.2 * s, o + Vector3.UP * 4.15 + x * 4.0 * s, 0.10, DARK)
		for k in 4:                                      # firing slits, wheels
			for s: float in [-1.0, 1.0]:
				box(o + x * (-3.0 + k * 2.0) + z * 1.46 * s + Vector3.UP * 2.3, x, z, Vector3(0.6, 0.16, 0.05), Color(0.03, 0.03, 0.03))
				box(o + x * (-3.0 + k * 2.0) + z * 1.0 * s + Vector3.UP * 0.05, x, z, Vector3(0.85, 0.8, 0.2), DARK)
		for k in int(l / 1.2) + 1:
			var p := at + d * minf(k * 1.2, l)
			blocks.append([p.x, p.y, 1.7])
		at += d * l
	_finish()


func _flag_at(at: Vector2, tall: float) -> void:
	var o := ground(at.x, at.y)
	beam(o, o + Vector3.UP * tall, 0.06, PLANK)
	_finish(false)
	var q := PlaneMesh.new()
	q.size = Vector2(2.6, 1.6)
	q.subdivide_width = 14
	q.orientation = PlaneMesh.FACE_Z
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial; render_mode cull_disabled; void vertex(){ float k = UV.x; VERTEX.z += sin(k*6.0 - TIME*3.0)*0.16*k; } void fragment(){ ALBEDO = UV.y < 0.5 ? vec3(0.86, 0.86, 0.84) : vec3(0.70, 0.04, 0.08); ROUGHNESS = 0.95; BACKLIGHT = ALBEDO*0.3; }"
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
