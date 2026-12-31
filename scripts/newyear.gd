extends Node3D
## New Year's Eve on the Rynek, after the owner's own films of it (31 December 2025, in the snow; midnight on 1 January 2025, over the roofs): night, snow coming down, the young trees hung with
## golden lights, crowns of light on the lamps, a horse and carriage made of nothing but lights, rockets over the roofs all evening, and at midnight (you hear them counting) the whole sky at once.
## /root/Town/NewYear, on a walk in today's town: on 31 December and 1 January, or chosen in the Settings (town.gd walk_season()). The tree, the carousel and the huts come from christmas.gd.

const Folk := preload("res://scripts/folk.gd")
const Rynek := preload("res://scripts/rynek.gd")
const CARRIAGE := Vector2(-20.8, 18.5)
const LAMPS := [[-17, 30], [14, 30], [-18, 2], [18, -8], [-14, -30], [16, -38], [20, 10]]          # (landmarks.gd _lamps(): those on the square)
const COUNT := 75.0                                         # seconds until midnight
const COLOURS := [Color(1.0, 0.20, 0.16), Color(1.0, 0.66, 0.20), Color(0.24, 1.0, 0.34), Color(0.30, 0.50, 1.0), Color(1.0, 0.24, 0.80), Color(1.0, 0.96, 0.86)]

var town: Node3D
var _snow: CPUParticles3D
var _t := 0.0
var _next := 3.0
var _said := 99
var _salvo := 0.0
var _crowd: Array[Node3D] = []
var _spark: SphereMesh
var _r := RandomNumberGenerator.new()
var _up := 0                                                # rockets in the air


func build() -> void:
	_night()
	_snowfall()
	var gold := _light(Color(1.0, 0.56, 0.15), 1.7)
	var white := _light(Color(0.55, 0.74, 1.0), 1.9)
	_trees(gold)
	_lamps(gold, white)
	_carriage(gold, white)
	_people()
	_spark = SphereMesh.new()
	_spark.radius = 0.17                                     # (streaks, flying lengthwise: they're 50 to 170 metres away)
	_spark.height = 1.9
	_spark.radial_segments = 4
	_spark.rings = 2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true                            # (no brighter than this, or every colour burns out to white)
	m.disable_fog = true
	_spark.material = m


static func _light(c: Color, how: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## The sky as it is on such a night: dark, a low cloud with the town's light on it
func _night() -> void:
	var env: Environment = town._env.environment
	var sky: ShaderMaterial = env.sky.sky_material
	var haze := Color(0.140, 0.110, 0.112)
	var horizon := Color(0.215, 0.158, 0.145)
	for q: Array in [["zenith_color", Color(0.046, 0.041, 0.054)], ["overcast", 0.93], ["sun_disk_energy", 0.0], ["horizon_color", horizon], ["haze_color", haze], ["sky_energy", 0.42], ["overcast_color", haze.lerp(horizon, 0.4)], ["ground_color", haze * 0.8]]:
		sky.set_shader_parameter(q[0], q[1])
	env.ambient_light_energy = 4.4
	env.fog_light_color = haze
	env.fog_light_energy = 0.42
	env.fog_density = 0.0022
	town.sun.light_color = Color(1.0, 0.91, 0.82)          # (not the moon: the town's own light, coming back off the cloud)
	town.sun.light_energy = 0.40
	town.sun.rotation = Vector3(-deg_to_rad(48.0), deg_to_rad(200.0), 0)
	town._walls.set_shader_parameter("night", 1.0)
	town.cloudy(0.0)
	_glow(Vector3(-11.6, town.height(-11.6, 97.0) + 5.4, 97.5), Color(1.0, 0.88, 0.70), 3.2, 11.0)          # (somebody has put a lamp on the pierogi)
	var fronts: Node = town.get_node_or_null("Fronts")
	if fronts:
		for m: StandardMaterial3D in fronts._shine:
			m.emission_energy_multiplier = 0.32


func _snowfall() -> void:
	_snow = CPUParticles3D.new()
	_snow.amount = 900
	_snow.lifetime = 6.0
	_snow.preprocess = 6.0
	_snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_snow.emission_box_extents = Vector3(22, 1, 22)
	_snow.direction = Vector3(0.3, -1, 0.1)
	_snow.spread = 14.0
	_snow.gravity = Vector3.ZERO
	_snow.initial_velocity_min = 1.7
	_snow.initial_velocity_max = 2.8
	_snow.scale_amount_min = 0.5
	_snow.scale_amount_max = 1.2
	_snow.local_coords = false
	_snow.color = Color(0.95, 0.92, 0.88, 0.8)
	_snow.mesh = preload("res://scripts/old_town.gd")._puff(0.05, false)
	_snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_snow)


## One bulb: eight small faces
static func _bulb(st: SurfaceTool, p: Vector3, r: float) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				for v: Vector3 in [Vector3(x * r, 0, 0), Vector3(0, y * r, 0), Vector3(0, 0, z * r)]:
					st.add_vertex(p + v)


func _mesh(st: SurfaceTool, mat: Material) -> ArrayMesh:
	st.generate_normals()
	var m := st.commit()
	m.surface_set_material(0, mat)
	return m


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _put(m: Mesh, at: Vector3, turn := 0.0, far := 320.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = at
	mi.rotation.y = turn
	mi.visibility_range_end = far
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _glow(p: Vector3, c: Color, how: float, far: float) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = how
	l.omni_range = far
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 80.0
	add_child(l)


## The young trees: strings of light wound up the trunk, and more hanging from the top like a pointed hat
func _trees(gold: Material) -> void:
	var st := _begin()
	for i in 34:
		var a := i * 1.15
		_bulb(st, Vector3(cos(a) * 0.10, 0.15 + i * 0.065, sin(a) * 0.10), 0.028)
	for s in 9:
		var a := TAU * s / 9.0
		for i in 20:
			var k := i / 19.0
			var w := 1.32 * pow(k, 0.80) * (1.0 + 0.10 * sin(s * 2.3 + i * 0.9))
			_bulb(st, Vector3(cos(a + 0.12 * sin(i * 0.7)) * w, 6.3 - 3.7 * k - 0.10 * sin(i * 1.7 + s), sin(a + 0.12 * sin(i * 0.7)) * w), 0.030)
	var m := _mesh(st, gold)
	for t: Vector2 in Rynek.trees():
		_put(m, Vector3(t.x, town.floor_at(t.x, t.y), t.y), float(absi(hash(t)) % 60) / 10.0)
	for i in [0, 3, 5, 8, 10, 12, 14, 16]:
		var t: Vector2 = Rynek.trees()[i]
		_glow(Vector3(t.x, town.floor_at(t.x, t.y) + 2.6, t.y), Color(1.0, 0.70, 0.34), 1.1, 7.5)


## The lamps are on, each with a crown of white light and golden icicles under it
func _lamps(gold: Material, white: Material) -> void:
	var glass: StandardMaterial3D = town.lamp_glass
	if glass:
		glass.emission_enabled = true
		glass.emission = Color(1.0, 0.78, 0.48)
		glass.emission_energy_multiplier = 2.4
	var c := _begin()
	var d := _begin()
	for i in 40:
		var a := TAU * i / 40.0
		var o := Vector3(cos(a), 0, sin(a))
		for h: float in [0.0, 0.16]:
			_bulb(c, o * 0.66 + Vector3.UP * (4.05 + h), 0.030)
		if i % 5 == 0:                                        # the crown's points
			for k in 5:
				_bulb(c, o * (0.68 + 0.035 * k) + Vector3.UP * (4.30 + 0.09 * k), 0.028)
				if k == 2:
					for s: float in [-0.10, 0.10]:
						_bulb(c, o.rotated(Vector3.UP, s) * 0.76 + Vector3.UP * 4.52, 0.024)
		if i % 2 == 0:
			for k in 3 + (i * 7) % 5:
				_bulb(d, o * 0.62 + Vector3.UP * (3.96 - 0.11 * k), 0.022)
	var crown := _mesh(c, white)
	var drops := _mesh(d, gold)
	for q: Array in LAMPS:
		var p := Vector3(q[0], town.height(q[0], q[1]), q[1])
		_put(crown, p)
		_put(drops, p)
		_glow(p + Vector3.UP * 3.5, Color(1.0, 0.76, 0.48), 3.4, 24.0)


## The horse and the carriage: points of light all over a horse's body, golden lines and white wheels
func _carriage(gold: Material, white: Material) -> void:
	var y: float = town.floor_at(CARRIAGE.x, CARRIAGE.y)
	var turn := 0.25                                          # (facing north, up the square)
	var o := Vector3(CARRIAGE.x, y, CARRIAGE.y)
	var f := Folk.new()
	f.setup("man", 3)
	f.only_horse()
	add_child(f)
	f._process(0.1)
	var st := _begin()
	_r.seed = 31
	for mi: MeshInstance3D in f.horse.find_children("*", "MeshInstance3D", true, false):
		var t := f.global_transform.affine_inverse() * mi.global_transform
		var v := mi.mesh.get_faces()
		for i in range(0, v.size(), 3):
			var area := (v[i + 1] - v[i]).cross(v[i + 2] - v[i]).length() * 0.5
			var many := area * 340.0
			for k in int(many) + int(_r.randf() < many - int(many)):
				var a := sqrt(_r.randf())
				var b := _r.randf()
				_bulb(st, (t * (v[i] * (1.0 - a) + v[i + 1] * a * (1.0 - b) + v[i + 2] * a * b)) * 1.12, 0.0175)
	f.queue_free()
	_put(_mesh(st, gold), o + Vector3(0, 0, -2.9).rotated(Vector3.UP, turn), turn)
	var w := _begin()
	var wheel := func(c: Vector3, r: float) -> void:
		for i in 28:
			var a := TAU * i / 28.0
			var b := TAU * (i + 1) / 28.0
			town._bar(w, c + Vector3(0, sin(a), cos(a)) * r, c + Vector3(0, sin(b), cos(b)) * r, 0.026)
		for i in 10:
			var a := TAU * i / 10.0
			town._bar(w, c, c + Vector3(0, sin(a), cos(a)) * r, 0.017)
	for s: float in [-0.72, 0.72]:
		wheel.call(Vector3(s, 0.60, -0.75), 0.55)
		wheel.call(Vector3(s, 0.85, 1.35), 0.80)
	for s: float in [-0.34, 0.34]:                                 # the harness and the shafts
		town._bar(w, Vector3(s, 0.95, -0.8), Vector3(s, 1.12, -3.1), 0.02)
	_put(_mesh(w, white), o, turn)
	var g := _begin()
	for s: float in [-0.58, 0.58]:                                 # the sides: a line from the driver's seat, down to the step and up into the hood
		var line := [Vector3(s, 1.95, -1.15), Vector3(s, 1.35, -1.05), Vector3(s, 1.15, -0.45), Vector3(s, 1.95, -0.30), Vector3(s, 2.02, 0.05), Vector3(s, 1.70, 0.22), Vector3(s, 0.75, 0.45), Vector3(s, 0.72, 0.95), Vector3(s, 1.45, 1.10), Vector3(s, 1.95, 1.35), Vector3(s, 2.30, 1.75), Vector3(s, 2.05, 2.05), Vector3(s, 1.30, 1.90), Vector3(s, 0.95, 1.35)]
		for i in line.size() - 1:
			town._bar(g, line[i], line[i + 1], 0.024)
	for q: Array in [[Vector3(0, 1.95, -1.15)], [Vector3(0, 1.15, -0.45)], [Vector3(0, 2.02, 0.05)], [Vector3(0, 0.75, 0.45)], [Vector3(0, 1.45, 1.10)], [Vector3(0, 2.30, 1.75)], [Vector3(0, 1.30, 1.90)]]:
		town._bar(g, q[0] - Vector3.RIGHT * 0.58, q[0] + Vector3.RIGHT * 0.58, 0.022)
	for i in 260:                                               # (and the panels filled with points)
		var s := -0.58 if i % 2 == 0 else 0.58
		var z := _r.randf_range(-0.40, 0.10) if i % 3 == 0 else _r.randf_range(1.15, 1.95)
		var top := 1.95 if i % 3 == 0 else lerpf(1.6, 2.2, (z - 1.15) / 0.8)
		_bulb(g, Vector3(s, _r.randf_range(1.15 if i % 3 == 0 else 1.25, top), z), 0.017)
	_put(_mesh(g, gold), o, turn)
	var seat := _begin()
	for q: Array in [[Vector3(0, 1.22, -0.78), 0.32], [Vector3(0, 1.05, 1.30), 0.34]]:
		var c: Vector3 = q[0]
		for h: float in [0.0, 0.02]:
			town._quad(seat, c + Vector3(-0.55, h, -float(q[1])), c + Vector3(0.55, h, -float(q[1])), c + Vector3(0.55, h, float(q[1])), c + Vector3(-0.55, h, float(q[1])))
	var brown: StandardMaterial3D = town._paintbox(Color(0.42, 0.30, 0.16))
	brown.cull_mode = BaseMaterial3D.CULL_DISABLED
	_put(_mesh(seat, brown), o, turn)
	_glow(o + Vector3.UP * 1.6, Color(1.0, 0.78, 0.46), 1.8, 8.0)
	var body := StaticBody3D.new()                             # (you can't walk through it)
	for q: Array in [[Vector3(0, 1.0, 0.35), Vector3(1.5, 2.0, 3.6)], [Vector3(0, 0.9, -2.9), Vector3(0.7, 1.8, 2.2)]]:
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = q[1]
		cs.shape = b
		cs.position = q[0]
		body.add_child(cs)
	body.position = o
	body.rotation.y = turn
	add_child(body)


## Friends standing about, waiting for midnight
func _people() -> void:
	for g: Array in [[-15.2, 12.5, 3], [-5.0, -13.5, 4], [6.0, -14.8, 3], [-9.8, 14.5, 4], [9.8, 21.0, 5], [2.4, 38.5, 4], [-8.4, 41.0, 3], [21.0, -21.0, 3], [1.5, -33.5, 5]]:
		var n: int = g[2]
		for i in n:
			var a := TAU * i / n + _r.randf() * 0.5
			var p := Vector2(g[0], g[1]) + Vector2(cos(a), sin(a)) * 0.62 * sqrt(n)
			var f := Folk.new()
			f.setup(["today", "today_w"][_r.randi() % 2], _r.randi() % 900)
			f.position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
			f.rotation.y = atan2(cos(a), sin(a))
			f.state = "talk" if i == 0 else ""
			if i == 1:
				f.snack()
			add_child(f)
			_crowd.append(f)


func _process(dt: float) -> void:
	if town.walker:
		_snow.global_position = town.walker.cam.global_position + Vector3(0, 11, 0)
	if get_tree().paused:
		return
	_t += dt
	var left := COUNT - _t
	if left <= 10.5 and left > -1.0 and int(ceil(left)) != _said:
		_said = int(ceil(left))
		if _said > 0 and _said <= 10:
			town.hud.tell("%d..." % _said)
			for f in _crowd:
				f.state = "talk"
		elif _said == 0:
			_midnight()
	_salvo = maxf(0.0, _salvo - dt)
	_next -= dt
	if _next <= 0.0 and _up < (22 if _salvo > 0.0 else 6):
		_next = _r.randf_range(0.06, 0.28) if _salvo > 0.0 else _r.randf_range(0.9, 4.2)
		_launch()


func _midnight() -> void:
	town.hud.tell("Happy New Year, Racibórz!")
	_salvo = 60.0
	Sfx.near("cheer", 2.0)
	Sfx.near("peal", -6.0)
	for f in _crowd:
		f.state = "cheer"
	get_tree().create_timer(16.0).timeout.connect(func() -> void:
		for f in _crowd:
			f.state = "")


## One rocket: up from somewhere behind the houses with a tail of sparks, and it opens
func _launch() -> void:
	var a := _r.randf() * TAU
	if town.walker and _r.randf() < 0.65:                       # (most of them where you're looking)
		var to: Vector3 = -town.walker.global_basis.z
		a = atan2(to.z, to.x) + _r.randf_range(-0.75, 0.75)
	var far := _r.randf_range(38.0, 62.0) if _salvo > 0.0 and _r.randf() < 0.4 else _r.randf_range(70.0, 170.0)
	var p := Vector3(cos(a) * far, 0, 8.0 + sin(a) * far)
	var y: float = town.height(p.x, p.z) + 14.0
	var top := Vector3(p.x + _r.randf_range(-6, 6), y + _r.randf_range(28.0, 52.0), p.z + _r.randf_range(-6, 6))
	var c: Color = COLOURS[_r.randi() % COLOURS.size()]
	_up += 1
	var tail := _burst(26, 0.45, Color(1.0, 0.80, 0.50), 0.4, 1.4, Vector3(0, -2, 0))
	tail.one_shot = false
	tail.explosiveness = 0.0
	tail.scale_amount_min = 0.35
	tail.scale_amount_max = 0.6
	tail.global_position = Vector3(p.x, y, p.z)
	tail.emitting = true
	var t := create_tween()
	t.tween_property(tail, "global_position", top, _r.randf_range(0.9, 1.3)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		tail.emitting = false
		_open(top, c))
	t.tween_interval(3.4)
	t.tween_callback(func() -> void:
		tail.queue_free()
		_up -= 1)


func _open(p: Vector3, c: Color) -> void:
	var kind := _r.randi() % 5
	var e: CPUParticles3D
	match kind:
		0:                                                      # a willow: gold, hanging a long time
			e = _burst(260, 2.9, Color(1.0, 0.76, 0.36), 6.0, 13.0, Vector3(0, -4.2, 0))
		1:                                                      # a ball in two colours
			e = _burst(240, 1.8, c, 12.5, 14.5, Vector3(0, -3.0, 0))
			var f := _burst(130, 1.6, COLOURS[_r.randi() % COLOURS.size()], 6.0, 7.5, Vector3(0, -3.0, 0))
			f.global_position = p
			f.emitting = true
			get_tree().create_timer(2.4).timeout.connect(f.queue_free)
		2:                                                      # crackling
			e = _burst(300, 1.4, Color(1.0, 0.95, 0.82), 4.0, 15.0, Vector3(0, -5.0, 0))
			e.lifetime_randomness = 0.6
		_:
			e = _burst(280, 2.0, c, 7.0, 14.0, Vector3(0, -3.4, 0))
	e.global_position = p
	e.emitting = true
	get_tree().create_timer(3.4).timeout.connect(e.queue_free)
	var l := OmniLight3D.new()                                  # and it lights up the roofs and the snow
	l.light_color = c.lerp(Color.WHITE, 0.38)
	l.omni_range = 80.0
	l.omni_attenuation = 0.8
	l.light_energy = 4.6
	l.shadow_enabled = false
	add_child(l)
	l.global_position = p
	var t := l.create_tween()
	t.tween_property(l, "light_energy", 0.0, 1.2)
	t.tween_callback(l.queue_free)
	var d: float = p.distance_to(town.walker.global_position) if town.walker else 100.0
	get_tree().create_timer(d / 340.0).timeout.connect(func() -> void: Sfx.at("boom", p, -5.0))          # (you see it before you hear it)


func _burst(many: int, secs: float, c: Color, slow: float, fast: float, pull: Vector3) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	e.emitting = false
	e.one_shot = true
	e.amount = many
	e.lifetime = secs
	e.explosiveness = 1.0
	e.direction = Vector3.UP
	e.spread = 180.0
	e.initial_velocity_min = slow * 1.55
	e.initial_velocity_max = fast * 1.55
	e.damping_min = 8.0
	e.damping_max = 10.5
	e.particle_flag_align_y = true
	e.gravity = pull
	e.local_coords = false
	e.mesh = _spark
	var g := Gradient.new()
	g.set_color(0, c.lightened(0.6))
	g.set_color(1, Color(c.r * 0.3, c.g * 0.3, c.b * 0.3))
	g.add_point(0.10, c)
	g.add_point(0.72, c)
	e.color_ramp = g
	var size := Curve.new()
	size.add_point(Vector2(0, 1.0))
	size.add_point(Vector2(0.65, 0.85))
	size.add_point(Vector2(1, 0.0))
	e.scale_amount_curve = size
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(e)
	return e
