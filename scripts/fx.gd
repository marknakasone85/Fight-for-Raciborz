extends "res://scripts/battle/effects.gd"
## Fire, smoke, sparks, dust and holes (asked, December 2026: "accurate explosions, muzzle flash, bullets that are visible, and holes where they land"). The particles are Goat War Front's (battle/effects.gd: six pools for the
## whole town, made once, so a shot costs a few numbers and no new nodes); this is what our guns, grenades and wrecks do with them. /root/Town/Fx on every computer, `town.fx`; not there without a window.
##   shoot(from, to, o)   a flash, a bullet you can see, and where it lands dust, sparks and a hole (Shot.fire calls it)
##   blast(at, size)      a grenade, a shell     cloud(at, colour, n)   a puff of whatever it is      blood(at, way, n)      burn(at, size, seconds)

const SPEED := 330.0              # slower than a real one, so that you can see it go
const ROCKET := 85.0
const MANY := 128                 # bullets in the air at once
const BRASS := Color(0.80, 0.58, 0.22)

var town: Node3D
var _air: Array = []              # [from, way, how far, how long it's been going, the options, the rocket's body]
var _streaks := MultiMeshInstance3D.new()
var _muzzles: Array[MeshInstance3D] = []
var _muzzle_t := PackedFloat32Array()
var _next_muzzle := 0
var _shell: Mesh


func _ready() -> void:
	name = "Fx"
	super()
	wind = Vector3(1.1, 0.0, 0.5)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = Gen.mesh("quad")
	mm.instance_count = MANY
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-6000, -600, -6000), Vector3(12000, 2400, 12000))
	_streaks.multimesh = mm
	_streaks.top_level = true
	_streaks.material_override = tracer_material()
	(tracer_material() as ShaderMaterial).set_shader_parameter("color", Vector3(1.0, 1.0, 1.0))
	(tracer_material() as ShaderMaterial).set_shader_parameter("core", Vector3(1.0, 0.95, 0.86))
	_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streaks)
	for i in 20:
		var m := MeshInstance3D.new()
		m.mesh = Gen.mesh("flash")
		m.material_override = _flash_material()
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		m.visible = false
		add_child(m)
		_muzzles.append(m)
		_muzzle_t.append(0.0)


# ------------------------------------------------------------------ shots
func shoot(from: Vector3, to: Vector3, o := {}) -> void:
	var far := maxf(0.05, from.distance_to(to))
	var way := (to - from) / far
	var body: Node3D = null
	if o.get("water", false):
		for i in 14:                                         # a jet from a hose or a water cannon
			var d := (way + _sphere() * 0.035).normalized()
			_drop(from + way * randf() * 2.0, d * randf_range(24.0, 34.0) + Vector3.UP * 1.5, _jit(_c.C_WATER, 0.05), minf(1.6, far / 26.0), randf_range(0.03, 0.06), 0.7, 0.2, 0.05)
		for i in 3:
			_puff(from + way * randf_range(0.5, 3.0), way * randf_range(14.0, 22.0), _jit(_c.C_SPRAY, 0.05), 0.2, randf_range(0.9, 1.5), minf(1.1, far / 24.0), -1.0, 0.6)
	else:
		_flare(from, way, float(o.get("flash", 0.5)))
	if o.has("rocket"):
		body = _rocket_body()
		add_child(body)
		body.global_transform = Transform3D(_along(way), from)
		attach_trail(body, "rocket")
		for i in 7:                                          # what comes out behind
			_puff(from - way * 0.8, -way * randf_range(4.0, 12.0) + _sphere() * 1.2, _jit(_c.C_GUNSMOKE, 0.1), 0.3, randf_range(1.2, 2.2), randf_range(1.2, 2.4), 0.4, 3.0, 1.0)
	if _air.size() >= MANY:
		_air.pop_front()
	_air.append([from, way, far, 0.0, o, body])


static func _along(way: Vector3) -> Basis:
	return Basis.looking_at(way, Vector3.UP if absf(way.y) < 0.98 else Vector3.RIGHT)


func _rocket_body() -> Node3D:
	if _shell == null:
		var c := CylinderMesh.new()
		c.top_radius = 0.018
		c.bottom_radius = 0.034
		c.height = 0.34
		c.radial_segments = 10
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.24, 0.27, 0.17)
		c.material = m
		_shell = c
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _shell
	mi.rotation.x = -PI / 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	n.top_level = true
	return n


## The flash at the end of a barrel: a star and a tongue of flame for a twentieth of a second, its light on whatever's near, a wisp of smoke
func _flare(at: Vector3, way: Vector3, size: float) -> void:
	var m := _muzzles[_next_muzzle]
	var far := at.distance_to(_cam_pos)
	var s := size * randf_range(0.85, 1.2) * (1.0 + minf(far, 60.0) * 0.022)          # (a little bigger further off, or you'd miss it)
	var b := _along(way) * Basis(Vector3.BACK, randf() * TAU)
	m.global_transform = Transform3D(b.scaled_local(Vector3(s * 0.62, s * 0.62, s * randf_range(1.0, 1.6))), at)
	m.set_instance_shader_parameter("energy", randf_range(4.0, 6.5))
	m.set_instance_shader_parameter("seed", randf())
	m.visible = true
	_muzzle_t[_next_muzzle] = 0.045
	_next_muzzle = (_next_muzzle + 1) % _muzzles.size()
	if far < 120.0:
		_light(at + way * 0.3, L_FLASH, 0.9 + 1.6 * size, 5.0 + 6.0 * size, 0.055)
	if far < 60.0:
		_puff(at + way * 0.12, way * randf_range(1.5, 3.5) + _sphere() * 0.3, Color(0.62, 0.60, 0.57, 0.22), 0.05, randf_range(0.35, 0.65), randf_range(0.5, 1.0), 0.5, 3.5)


## An empty case, out to the right
func brass(at: Vector3, right: Vector3, floor_y: float) -> void:
	_chunk(at, right * randf_range(1.6, 2.6) + Vector3.UP * randf_range(1.2, 2.2) + _sphere() * 0.3, _lin(BRASS), Vector3(0.011, 0.011, 0.034), 2.2, floor_y, 0.35, 22.0)


var _light_t := 0.0
## The smoke lights itself (fx_puff.gdshader): where the sun is, how bright it and the sky are at this hour, and the nearest flash or fire
func _tell_smoke(dt: float) -> void:
	_light_t -= dt
	var best := 0.0
	var at := Vector3(0, -1000, 0)
	for l: OmniLight3D in _lights + _wlights:
		if l.visible:
			var k := l.light_energy / (1.0 + l.global_position.distance_squared_to(_cam_pos) * 0.002)
			if k > best:
				best = k
				at = l.global_position
	for i in [PUFF, TRAIL]:
		var m: ShaderMaterial = _em[i].material_override
		m.set_shader_parameter("fire_at", at)
		m.set_shader_parameter("fire_light", minf(best, 5.0) * 0.8)
	if _light_t > 0.0 or town == null or town.sun == null:
		return
	_light_t = 0.4
	var sun: DirectionalLight3D = town.sun
	var env: Environment = town._env.environment
	var s := sun.light_color.srgb_to_linear() * sun.light_energy * 0.34
	var a := env.fog_light_color.srgb_to_linear() * env.fog_light_energy * 0.60 * clampf(env.ambient_light_energy, 0.3, 1.2)
	for i in [PUFF, TRAIL]:
		var m: ShaderMaterial = _em[i].material_override
		m.set_shader_parameter("sun_way", sun.global_basis.z)
		m.set_shader_parameter("sun_light", Vector3(s.r, s.g, s.b))
		m.set_shader_parameter("sky_light", Vector3(a.r, a.g, a.b))


func _process(dt: float) -> void:
	super(dt)
	_tell_smoke(dt)
	for i in _muzzles.size():
		if _muzzle_t[i] > 0.0:
			_muzzle_t[i] -= dt
			if _muzzle_t[i] <= 0.0:
				_muzzles[i].visible = false
	var mm := _streaks.multimesh
	var shown := 0
	var i := 0
	while i < _air.size():
		var q: Array = _air[i]
		var o: Dictionary = q[4]
		var rocket := o.has("rocket")
		var fast := ROCKET if rocket else SPEED
		q[3] += dt
		var gone: float = q[3] * fast
		if gone - (0.0 if rocket else 5.0) >= q[2]:
			_air.remove_at(i)
			_arrive(q)
			continue
		i += 1
		if rocket:
			if is_instance_valid(q[5]):
				q[5].global_position = q[0] + q[1] * minf(gone, q[2])
			continue
		if o.get("water", false):
			continue
		var head := minf(q[2], gone + 3.0)
		var tail := maxf(0.0, gone - 5.0)
		var way: Vector3 = q[1]
		var mid: Vector3 = q[0] + way * (head + tail) * 0.5
		var to_eye := _cam_pos - mid
		var across := way.cross(to_eye)
		if across.length_squared() < 0.0001:
			continue
		var wide := 0.022 + to_eye.length() * 0.0026          # (as wide on the screen near as far)
		mm.set_instance_transform(shown, Transform3D(Basis(across.normalized() * wide, -way * maxf(0.1, head - tail), way.cross(across).normalized()), mid))
		var c: Color = o.get("col", Color(1.0, 0.74, 0.36))
		mm.set_instance_color(shown, Color(c.r, c.g * c.g, c.b * c.b, 0.85))
		shown += 1
	mm.visible_instance_count = shown


func _arrive(q: Array) -> void:
	var o: Dictionary = q[4]
	var at: Vector3 = q[0] + q[1] * q[2]
	if is_instance_valid(q[5]):
		q[5].queue_free()
	if not o.get("hit", false) or o.has("rocket"):
		return
	var n: Vector3 = o.get("normal", Vector3.UP)
	if o.get("water", false):
		_imp_water(at, 0.6, 0.8, _q)
		return
	if o.get("body", false):
		impact(at, -q[1], "soldier", 0.4)
		return
	if o.get("metal", false):
		ricochet(at, -q[1] + Vector3.UP * 0.4, q[1])
		impact(at, -q[1], "metal", 0.45)
		Sfx.at("iron", at, -5.0)
		return
	var what := made_of(at, n)
	impact(at, n, what, 0.36)
	if what != "snow" and n.y < 0.65:
		_bullet_hole(at, n)
		if randf() < 0.3:
			ricochet(at, n, q[1])


## What it's struck, as near as anybody can tell from which way it faces and what year it is
func made_of(at: Vector3, n: Vector3) -> String:
	var old: bool = town.old_book != ""
	if n.y > 0.65:
		return "snow" if town.season == "winter" or town.year == 1241 else ("dirt" if old or town.map != "centre" else "concrete")
	return "wood" if town.year in [1241, 1648] and town.map != "grom" else "concrete"


func _bullet_hole(at: Vector3, n: Vector3) -> void:
	if at.distance_squared_to(_cam_pos) > 60.0 * 60.0:
		return
	_hole(at, n, 0.0)
	var d := _holes[posmod(_hole_next - 1, _holes.size() if _holes.size() < MAX_HOLES else MAX_HOLES)]
	var r := randf_range(0.045, 0.075)
	d.size = Vector3(r * 2.0, 0.30, r * 2.0)


# ------------------------------------------------------------------ grenades, shells, wrecks
## size: 1 a hand grenade, 2 a shell, 3 a bomb
func blast(at: Vector3, size := 1.6) -> void:
	var under := _ray_down(at + Vector3.UP * 0.6, 3.0)
	var on: Vector3 = under["position"] if not under.is_empty() else at
	explosion(on + Vector3.UP * 0.15, under.get("normal", Vector3.UP) if not under.is_empty() else Vector3.UP, size, "he", made_of(on, Vector3.UP))


func wreck(at: Vector3) -> void:
	_exp_air(at + Vector3.UP * 0.6, 1.6, _q)
	burn(at, 1.7, 50.0)


func burn(at: Vector3, size: float, seconds: float) -> void:
	wreck_fire(at, size, seconds)


## The fires of the last stage go out
func clear() -> void:
	_wrecks.clear()
	_air.clear()


# ------------------------------------------------------------------ puffs
## What used to be a handful of small boxes: smoke if it's pale and there's a lot of it, fire if it's orange, and otherwise dust and shreds of whatever was hit
func cloud(at: Vector3, col: Color, n: int) -> void:
	var c := _lin(col)
	if col.r > 0.85 and col.b < 0.35:
		for i in clampi(n / 3, 3, 12):
			_fire(at + _sphere() * 0.25, _sphere() * 1.5 + Vector3.UP * 1.5, 0.25, randf_range(0.6, 1.1), randf_range(0.20, 0.45), 2.0, 3.0, 4.5, 0.85, 0.5)
		return
	if n >= 13:                                             # powder smoke, dust off a wall, the bies going
		for i in clampi(n / 2, 6, 20):
			c.a = randf_range(0.45, 0.80)
			_puff(at + _sphere() * 0.22, _sphere() * randf_range(0.5, 2.2) + Vector3.UP * 0.5, _jit(c, 0.10), 0.22, randf_range(1.0, 1.9), randf_range(1.6, 3.4), 0.45, 2.6)
		return
	for i in 3:
		c.a = randf_range(0.35, 0.60)
		_puff(at + _sphere() * 0.06, _sphere() * randf_range(0.4, 1.2), _jit(c, 0.10), 0.08, randf_range(0.35, 0.65), randf_range(0.35, 0.7), 0.2, 3.5)
	c.a = 1.0
	for i in n / 2 + 1:
		_drop(at, _sphere() * randf_range(1.0, 3.0) + Vector3.UP * 1.2, _jit(c, 0.2), 0.9, randf_range(0.012, 0.026), 1.0, 1.0, 0.012, at.y - 1.6)


func blood(at: Vector3, way: Vector3, n: int) -> void:
	var pal: Array = _pal["blood"]
	var d := _safe_normal(way)
	var tt := _tangents(d)
	for i in 2 + n / 6:
		var u := _cone(d, tt[0], tt[1], 0.6)
		_puff(at + u * 0.05, u * randf_range(0.6, 2.4), _jit(pal[0], 0.08), 0.07, randf_range(0.30, 0.60), randf_range(0.25, 0.5), 0.0, 3.5)
	for i in n + 3:
		var u := _cone(d, tt[0], tt[1], 0.8)
		_drop(at, u * randf_range(1.2, 4.6) + Vector3.UP * randf_range(0.2, 1.4), _jit(pal[1], 0.15), 1.1, randf_range(0.010, 0.026), 1.0, 0.8, 0.02, at.y - 1.7)
