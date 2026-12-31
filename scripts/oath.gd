extends "res://scripts/show.gd"
## The oath (asked: like the really hardcore Warhammer 40,000 videos: slow pans over the warriors, their weapons, their faces, their willingness to die for Poland and what it means to them). A row of them before
## the fight, in smoke and sparks, lit by one fire: along the row at the height of their belts, over their shoulders at what's coming, the weapon in a hand, half a face, another, and the one in the middle from
## below. One line to a picture, in capitals (data/oaths.gd), a drum on every cut. shots(level, stage) gives them to the cut-scene, before the stage's own pictures.

const Oaths := preload("res://scripts/data/oaths.gd")

var _o := Vector2.ZERO             # the middle of the row
var _u := Vector2.RIGHT            # along it
var _v := Vector2.DOWN             # the way they're looking
var _was := {}
var _fire: OmniLight3D
var _key: OmniLight3D
var _dust: Array = []
var _def := {}
var _mid_one := 0


static func shots(l: Node, stage: int) -> Array:
	var d: Dictionary = Oaths.OF.get(l.NAME, {})
	if d.is_empty() or l.town.old_book == "ages":
		return []
	var last: int = l.STAGES.size() - 1
	var lines: Array = d["first"] if stage == 1 else (d["last"] if stage == last and last > 1 else [])
	if lines.is_empty():
		return []
	var s: Node3D = load("res://scripts/oath.gd").new()
	s.level = l
	s.town = l.town
	s._def = d
	l.town.add_child(s)
	l.cut.done.connect(s._over, CONNECT_ONE_SHOT)
	if not s._place():
		return []
	var out: Array = s._pictures(lines)
	out[-1]["then"] = s._rest
	return out


## Somewhere near where you begin: open ground, long enough for the row, with room for a camera in front of it and something far away behind
func _place() -> bool:
	var home: Vector3 = level._home()
	var n: int = (_def["who"] as Array).size()
	var gap := _gap()
	var best := -1.0
	for r: float in [0.0, 6.0, 11.0, 17.0, 24.0, 32.0]:
		for i in (12 if r > 0.0 else 1):
			var o := Vector2(home.x, home.z) + Vector2.RIGHT.rotated(TAU * i / 12.0) * r
			for k in 12:
				var u := Vector2.RIGHT.rotated(TAU * k / 12.0)
				var v := u.orthogonal()
				var ok := 0.0
				var y0: float = town.floor_at(o.x, o.y)
				for q: Vector2 in [o + u * gap * n * 0.5, o - u * gap * n * 0.5, o, o + v * 3.0, o + v * 3.0 + u * 4.0, o + v * 3.0 - u * 4.0, o - v * 2.5, o + v * 9.0, o + v * 16.0, o + v * 25.0]:
					if level.paths.open(Vector3(q.x, 0, q.y)) and absf(town.floor_at(q.x, q.y) - y0) < 1.0 + q.distance_to(o) * 0.06:
						ok += 1.0
					elif q.distance_to(o) < 8.0:
						ok -= 4.0
				var eye := Vector3(o.x, y0 + 1.2, o.y)
				if not level.sees(eye, eye + Vector3(v.x, 0.15, v.y) * 22.0):
					ok -= 1.5
				ok -= r * 0.03
				if ok > best:
					best = ok
					_o = o
					_u = u
					_v = v
		if best > 9.0:
			break
	return best > 0.0


func _gap() -> float:
	return 2.3 if "hussar" in _def["who"] else 1.05


# ------------------------------------------------------------------ the light: drained colours, one fire, smoke and sparks
func _mood() -> void:
	if not _was.is_empty():
		return
	var env: Environment = town._env.environment
	_was = {"on": env.adjustment_enabled, "sat": env.adjustment_saturation, "con": env.adjustment_contrast, "bri": env.adjustment_brightness, "amb": env.ambient_light_energy, "fog": env.fog_density, "fogc": env.fog_light_color, "foge": env.fog_light_energy, "sun": town.sun.light_energy, "sunc": town.sun.light_color, "sunr": town.sun.rotation}
	var quiet: bool = _def["tone"] == "quiet"
	if town.era != null and town.era.has_method("set_hour"):
		town.era.set_hour("dusk", 0.0)
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.52 if not quiet else 0.40
	env.adjustment_contrast = 1.22                      # (1.38 up to 0.9.17: dark hair and beards went flat black)
	env.adjustment_brightness = 1.02
	env.ambient_light_energy = 0.26
	env.fog_density = 0.0055
	env.fog_light_color = Color(0.20, 0.15, 0.13) if not quiet else Color(0.17, 0.19, 0.24)
	env.fog_light_energy = 0.38
	town.sun.light_energy = 0.55
	town.sun.light_color = Color(1.0, 0.50, 0.26) if not quiet else Color(0.72, 0.80, 1.0)
	town.sun.rotation = Vector3(-0.20, atan2(_v.x, _v.y) + PI + 0.75, 0)          # (from behind them, low: everybody has a bright edge)
	_fire = _light(V(_o - _v * 4.6 + _u * 2.4, 1.2), Color(1.0, 0.44, 0.14) if not quiet else Color(0.95, 0.72, 0.46), 15.0, 5.5 if not quiet else 2.4)
	_key = _light(V(_o + _v * 2.0 - _u * 3.4, 1.9), Color(1.0, 0.74, 0.50) if not quiet else Color(0.88, 0.90, 1.0), 8.0, 3.0)
	_dust.append(_sparks(V(_o - _v * 2.5, 0.2), Vector3(7, 0.2, 2.5), quiet))
	_dust.append(_smoke(V(_o - _v * 6.0, 0.4), Vector3(12, 0.5, 2.0)))


func _light(p: Vector3, c: Color, far: float, how: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = far
	l.light_energy = how
	l.set_meta("how", how)
	l.position = p
	add_child(l)
	return l


func _sparks(p: Vector3, box: Vector3, quiet: bool) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	e.amount = 90 if not quiet else 36
	e.lifetime = 4.0
	e.preprocess = 4.0
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	e.emission_box_extents = box
	e.direction = Vector3(_u.x * 0.5, 1.0, _u.y * 0.5)
	e.spread = 24.0
	e.gravity = Vector3(_u.x, 0.35, _u.y) * 0.5
	e.initial_velocity_min = 0.5
	e.initial_velocity_max = 1.7
	e.tangential_accel_min = -0.7
	e.tangential_accel_max = 0.7
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.016
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(3.4, 1.3, 0.35) if not quiet else Color(1.0, 0.95, 0.85)
	m.material = mat
	e.mesh = m
	e.position = p
	add_child(e)
	return e


func _smoke(p: Vector3, box: Vector3) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	e.amount = 26
	e.lifetime = 9.0
	e.preprocess = 9.0
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	e.emission_box_extents = box
	e.direction = Vector3(_u.x, 0.35, _u.y)
	e.spread = 12.0
	e.gravity = Vector3.UP * 0.05
	e.initial_velocity_min = 0.4
	e.initial_velocity_max = 1.0
	e.scale_amount_min = 0.7
	e.scale_amount_max = 1.5
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.30, 0.24, 0.20, 0.0), Color(0.26, 0.21, 0.18, 0.34), Color(0.20, 0.18, 0.17, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	e.color_ramp = g
	e.mesh = town.era._puff(4.2, false) if town.era != null and town.era.has_method("_puff") else null
	e.anim_offset_max = 1.0
	e.angle_min = -180.0
	e.angle_max = 180.0
	e.position = p
	add_child(e)
	return e


func _process(dt: float) -> void:
	super(dt)
	if is_instance_valid(_fire):
		var t := Time.get_ticks_msec() * 0.001
		_fire.light_energy = float(_fire.get_meta("how")) * (0.82 + 0.12 * sin(t * 8.0) + 0.08 * sin(t * 21.0))


func _rest() -> void:
	super()
	if _was.is_empty():
		return
	var env: Environment = town._env.environment
	env.adjustment_enabled = _was["on"]
	env.adjustment_saturation = _was["sat"]
	env.adjustment_contrast = _was["con"]
	env.adjustment_brightness = _was["bri"]
	env.ambient_light_energy = _was["amb"]
	env.fog_density = _was["fog"]
	env.fog_light_color = _was["fogc"]
	env.fog_light_energy = _was["foge"]
	town.sun.light_energy = _was["sun"]
	town.sun.light_color = _was["sunc"]
	town.sun.rotation = _was["sunr"]
	_was = {}
	if town.era != null and town.era.has_method("set_hour") and str(level.view.get("hour", "")) != "":
		town.era.set_hour(level.view["hour"], 0.0)
	for l: Node in [_fire, _key] + _dust:
		if is_instance_valid(l):
			l.queue_free()
	_dust.clear()


func _over() -> void:
	_rest()
	super()


# ------------------------------------------------------------------ the pictures
func _row() -> void:
	if not actors.is_empty():
		return
	_hide_others()
	_mood()
	_d = _v
	var who: Array = _def["who"]
	_mid_one = who.size() / 2
	for i in who.size():
		var p := _o + _u * (i - (who.size() - 1) * 0.5) * _gap() + _v * (0.45 if i == _mid_one else 0.14 * float((i * 7) % 3 - 1))
		var a := add(who[i], p, 0, {"v": [3, 11, 7, 1, 9, 22, 5, 13][i % 8] + i * 5, "face": _v + _u * 0.10 * float((i * 5) % 3 - 1)})
		if a["f"] and a["f"].has_method("hold") and _def["tone"] == "quiet" and not who[i] in ["partisan"]:
			a["f"].hold("")


func _foes() -> void:
	var foe: Array = _def["foe"]
	for i in (18 if not foe.is_empty() and foe[0] != "robot" else 10) if not foe.is_empty() else 0:
		var p := _o + _v * (25.0 + 2.4 * float(i / 6) + 0.7 * float((i * 5) % 3)) + _u * (float(i % 6) - 2.5) * 2.3
		if not level.paths.open(Vector3(p.x, 0, p.y)):
			continue
		var a := add(foe[i % foe.size()], p, 1, {})
		go(a, p - _v * 14.0, 1.5)
	if not foe.is_empty():
		_dust.append(_light(V(_o + _v * 36.0, 3.0), Color(1.0, 0.40, 0.12), 34.0, 7.0))


func _head(i: int) -> Vector3:
	var a: Dictionary = actors[clampi(i, 0, actors.size() - 1)]
	return a["f"]._head.global_position + Vector3.UP * 0.155 * a["f"].scale.y if a["f"] else a["n"].global_position + Vector3.UP * 1.65


func _look_of(i: int) -> Vector3:          # which way somebody's face is turned
	var a: Dictionary = actors[clampi(i, 0, actors.size() - 1)]
	return -(a["f"]._head as Node3D).global_basis.z.normalized() if a["f"] else Vector3(_v.x, 0, _v.y)


func _pictures(lines: Array) -> Array:
	var u3 := Vector3(_u.x, 0, _u.y)
	var v3 := Vector3(_v.x, 0, _v.y)
	var n: int = (_def["who"] as Array).size()
	var half := (n - 1) * 0.5 * _gap()
	var riding: bool = "hussar" in _def["who"]
	var quiet: bool = _def["tone"] == "quiet"
	var up := 0.95 if riding else 0.0
	var foes: bool = not (_def["foe"] as Array).is_empty()
	var kinds := {
		"pan": [func() -> void: _row(), func(k: float) -> Array:          # along the row, at the height of their belts, looking up
			var s := lerpf(-half - 0.9, half - 0.4, k)
			var c := V(_o + _u * s + _v * (2.0 + up * 1.4), 0.72 + up * 0.6)
			return [c, V(_o + _u * (s + 1.35), 1.28 + up)], 46.0, 2.1 + up],
		"over": [func() -> void:
			_row()
			_foes(), func(k: float) -> Array:                              # over their shoulders, at what's coming
			var c := V(_o - _v * lerpf(2.6, 1.9, k) - _u * lerpf(0.9, 0.2, k), 1.50 + up)
			return [c, V(_o + _v * 22.0 + _u * 1.0, 1.3)], 50.0, 0.0],
		"weapon": [func() -> void: _row(), func(k: float) -> Array:       # the weapon in his hand
			var h: Vector3 = actors[_mid_one]["f"]._hand.global_position
			if riding:                                                      # (from beside him: straight ahead is his horse's neck, and until 0.9.25 the camera went through it)
				var out: float = signf((h - (actors[_mid_one]["f"] as Node3D).global_position).dot(u3))
				return [h + v3 * lerpf(1.10, 0.80, k) + u3 * out * lerpf(1.05, 0.70, k) + Vector3.UP * lerpf(0.05, 0.28, k), h + u3 * out * 0.03 + v3 * 0.12 + Vector3.UP * 0.05]
			return [h + v3 * lerpf(0.78, 0.62, k) + u3 * lerpf(-0.42, 0.34, k) + Vector3.UP * lerpf(-0.02, 0.24, k), h + u3 * lerpf(-0.12, 0.06, k) + Vector3.UP * 0.05], 38.0, 0.75],
		"face": [func() -> void: _row(), func(k: float) -> Array:         # half a face, nearer and nearer
			var h := _head(_mid_one)
			var l := _look_of(_mid_one)
			var side := l.cross(Vector3.UP).normalized()
			return [h + l * lerpf(0.98, 0.60, k) + side * lerpf(0.34, 0.20, k) + Vector3.UP * -0.03, h + side * 0.035 + Vector3.UP * 0.005], 34.0, 0.8],
		"other": [func() -> void: _row(), func(k: float) -> Array:        # somebody else's, from the other side, and the row behind it out of focus
			var i := maxi(0, _mid_one - 1) if n < 5 else _mid_one + 2
			var h := _head(i)
			var l := _look_of(i)
			var side := -l.cross(Vector3.UP).normalized()
			return [h + l * lerpf(0.66, 0.82, k) + side * lerpf(0.66, 0.42, k) + Vector3.UP * 0.02, h - side * 0.06], 34.0, 0.95],
		"hero": [func() -> void:
			_row()
			if not quiet:
				at(_t + 1.5, func() -> void:
					for a: Dictionary in actors:
						if a["side"] == 0 and a["f"] and not a["f"].riding:
							a["f"].state = "cheer"
						elif a["side"] == 0:
							strike(a)
					Sfx.near("cheer")), func(k: float) -> Array:            # from below, against the fire
			var c := V(_o + _v * lerpf(2.5, 3.1, k) * (1.0 + up * 0.7) + _u * lerpf(0.55, -0.35, k), 0.30)
			return [c, V(_o + _v * 0.3, 1.62 + up)], 52.0, 0.0],
	}
	var order: Array = {6: ["pan", "over", "weapon", "face", "other", "hero"], 5: ["pan", "over", "weapon", "face", "hero"], 4: ["pan", "weapon", "face", "hero"], 3: ["pan", "face", "hero"], 2: ["face", "hero"]}[lines.size()]
	var out: Array = []
	for i in lines.size():
		var what: String = order[i]
		if what == "over" and not foes:
			what = "other"
		if what == "weapon" and quiet:
			what = "other" if i % 2 == 0 else "face"
		var q: Array = kinds[what]
		var s := shot("", "", (4.6 if quiet else 4.2) + str(lines[i]).length() * 0.028, q[0], q[1])
		s["vow"] = lines[i]
		s["fov"] = q[2]
		if q[3] > 0.0:
			s["dof"] = q[3]
		s["drum"] = "bell" if quiet else "doom"
		out.append(s)
	return out
