extends "res://scripts/show.gd"
## How it came to 2032 (asked, 1 January 2027: "we need some backstory about how we got there": Brussels builds an artificial intelligence of its own, it gets out of control, and it's the Americans' one and their
## allies who set Europe free; Moscow and North Korea make the most of it, and may have been behind it: "it's not really clear"; "if you just get some cutscenes in that to explain it".
## "What is clear is that the EU army robots enslave Poland, and it is absolute chaos": the fifth scene, on the real Rynek.)
## prologue(level): six scenes before the first stage of 2032, most of them in a hall that's built for them high over the town (nobody ever sees it from below) and taken away again: Harmonia is switched on, it changes the locks,
## who did it?, Europe, Poland, and the other one across the ocean. mast(level): Harmonia's mast on the Rynek, which Liberty is plugged into at the end (level_pocket.gd). Harmonia and Liberty are made up.

const Marks := preload("res://scripts/marks.gd")
const UP := 420.0                  # how high over the town the hall is
const HALL := Vector3(44, 15, 56)
const BLUE := Color(0.25, 0.52, 1.0)
const ANGRY := Color(1.0, 0.10, 0.05)
const CALM := Color(0.80, 0.90, 1.0)
const GOLD := Color(1.0, 0.78, 0.22)
const SEATS: Array[float] = [-4.8, -1.6, 1.6, 4.8]          # where the four stand to sign

var _hall: Node3D
var _was := {}
var _leds: Array[StandardMaterial3D] = []
var _ring: Node3D
var _star_m: StandardMaterial3D
var _eye_m: StandardMaterial3D
var _eye: MeshInstance3D
var _glow: OmniLight3D
var _side: Array[OmniLight3D] = []
var _own: Array[Node3D] = []       # what one scene puts up for itself
var _colour := BLUE
var _flick := 0.0
var _life := 1.0                   # how much of it is still there
var _here := false                  # this scene is down in the town


static func prologue(l: Node) -> Array:
	var s: Node3D = load("res://scripts/harmonia.gd").new()
	s.level = l
	s.town = l.town
	l.town.add_child(s)
	l.cut.done.connect(s._over, CONNECT_ONE_SHOT)
	var out: Array = s._scenes()
	out[-1]["then"] = s._rest
	return out


## How it's taken out again, by hand, and forbidden (asked, the same day: "show the American engineers taking out the bad AI... and just kind of ban it and not make bad mistakes with AI"): after the big scenes of the ending
static func epilogue(l: Node) -> Array:
	var s: Node3D = load("res://scripts/harmonia.gd").new()
	s.level = l
	s.town = l.town
	l.town.add_child(s)
	l.cut.done.connect(s._over, CONNECT_ONE_SHOT)
	var out: Array = s._last_scenes()
	out[-1]["then"] = s._rest
	return out


# ------------------------------------------------------------------ the hall
func V(p: Vector2, y: float) -> Vector3:
	return super(p, y) if _here else Vector3(p.x, UP + y, p.y)


func _process(dt: float) -> void:
	super(dt)
	if not _here:
		for a: Dictionary in actors:                        # (the floor's up here, not down in the town)
			a["n"].position.y = UP
	if _ring == null or _here:
		return
	var t := Time.get_ticks_msec() * 0.001
	_ring.rotation.z = t * (0.10 if _colour != ANGRY else -0.45)
	_flick = maxf(0.0, _flick - dt)
	var on := 1.0 if _flick <= 0.0 else (0.15 if sin(t * 47.0) + sin(t * 31.0) > 0.0 else 1.0)
	var beat := 0.85 + 0.15 * sin(t * (2.2 if _colour != ANGRY else 6.5))
	_glow.light_energy = 7.0 * on * beat * _life
	_eye_m.emission_energy_multiplier = 2.6 * on * beat * _life
	_star_m.emission_energy_multiplier = 2.2 * _life
	_eye.scale = Vector3.ONE * (0.97 + 0.05 * beat)
	for i in _leds.size():
		_leds[i].emission_energy_multiplier = on * (1.5 + 0.9 * signf(sin(t * (3.0 + i * 2.3) + i)))
	for l in _side:
		l.light_energy = lerpf(15.0, 5.5, _life) * on          # (once it is dark, the lamps they have brought)


func _box(size: Vector3, at_: Vector3, m: Material, on: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	b.material = m
	mi.mesh = b
	mi.position = at_
	(on if on else _hall).add_child(mi)
	return mi


func _plain(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	return town._paintbox(c, rough, metal)


func _shine(c: Color, how := 1.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.3
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how
	return m


static func star_mesh(r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Marks.star(st, Vector3.ZERO, Vector3.RIGHT, Vector3.UP, r, Color.WHITE)
	Marks.star(st, Vector3.ZERO, Vector3.LEFT, Vector3.UP, r, Color.WHITE)          # (and from behind)
	st.generate_normals()
	return st.commit()


func _build() -> void:
	if _hall != null:
		return
	_hall = Node3D.new()
	add_child(_hall)
	_hall.position = Vector3(0, UP, 0)
	var wall := _plain(Color(0.07, 0.075, 0.09), 0.7)
	_box(Vector3(HALL.x, 0.4, HALL.z), Vector3(0, -0.2, 0), _plain(Color(0.06, 0.065, 0.08), 0.18, 0.3))
	_box(Vector3(HALL.x, 0.4, HALL.z), Vector3(0, HALL.y, 0), wall)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(0.4, HALL.y, HALL.z), Vector3(s * HALL.x * 0.5, HALL.y * 0.5, 0), wall)
		_box(Vector3(HALL.x, HALL.y, 0.4), Vector3(0, HALL.y * 0.5, s * HALL.z * 0.5), wall)
	for i in 3:                                            # rows of computers, every one with its own little lights
		var im := Image.create_empty(32, 64, false, Image.FORMAT_RGB8)
		for y in range(2, 62, 3):
			for x in range(3, 29, 3):
				if absi(hash([i, x, y])) % 5 < 2:
					im.set_pixel(x, y, Color.WHITE)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.03, 0.03, 0.035)
		m.emission_enabled = true
		m.emission_texture = ImageTexture.create_from_image(im)
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission = BLUE
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_leds.append(m)
	var dark := _plain(Color(0.045, 0.047, 0.055), 0.45, 0.4)
	for s: float in [-1.0, 1.0]:
		for row in 2:
			for i in 22:
				var at_ := Vector3(s * (12.5 + row * 5.0), 0, -24.0 + i * 2.2)
				_box(Vector3(1.3, 3.4 + row * 2.4, 2.05), at_ + Vector3(0, 1.7 + row * 1.2, 0), dark)
				var q := MeshInstance3D.new()                 # the front, towards the aisle
				var qm := QuadMesh.new()
				qm.size = Vector2(1.9, 3.1 + row * 2.4)
				qm.material = _leds[absi(hash([s, row, i])) % 3]
				q.mesh = qm
				q.position = at_ + Vector3(-s * 0.67, 1.7 + row * 1.2, 0)
				q.rotation.y = -s * PI * 0.5
				_hall.add_child(q)
	_ring = Node3D.new()                                   # twelve stars in a ring, and the eye in the middle
	_ring.position = Vector3(0, 6.6, -20)
	_hall.add_child(_ring)
	_star_m = _shine(GOLD, 2.2)
	var sm := star_mesh(0.85)
	for i in 12:
		var n := MeshInstance3D.new()
		n.mesh = sm
		n.material_override = _star_m
		n.position = Vector3(cos(TAU * i / 12.0), sin(TAU * i / 12.0), 0) * 4.9
		_ring.add_child(n)
	_eye = MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 2.1
	ball.height = 4.2
	_eye_m = _shine(BLUE, 2.6)
	ball.material = _eye_m
	_eye.mesh = ball
	_eye.position = Vector3(0, 6.6, -20.6)
	_hall.add_child(_eye)
	_box(Vector3(5.0, 1.1, 3.0), Vector3(0, 0.55, -20.6), dark)
	_box(Vector3(1.2, 4.0, 1.2), Vector3(0, 2.4, -21.2), dark)
	_glow = OmniLight3D.new()
	_glow.omni_range = 34.0
	_glow.omni_attenuation = 0.8
	_glow.position = Vector3(0, 7.0, -16.5)
	_hall.add_child(_glow)
	for z: float in [-6.0, 12.0]:
		for s: float in [-1.0, 1.0]:
			var l := OmniLight3D.new()
			l.omni_range = 20.0
			l.position = Vector3(s * 8.0, 6.0, z)
			_hall.add_child(l)
			_side.append(l)
	_paint(BLUE, GOLD)
	var env: Environment = town._env.environment           # no daylight in here
	_was = {"amb": env.ambient_light_energy, "fog": env.fog_density, "sun": town.sun.visible, "src": env.ambient_light_source, "col": env.ambient_light_color, "ref": env.reflected_light_source}
	_indoors(true)


## In the hall there's no daylight; down in the town there is
func _indoors(on: bool) -> void:
	_here = not on
	var env: Environment = town._env.environment
	_hall.visible = on
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if on else _was["src"]
	env.ambient_light_color = Color(0.62, 0.66, 0.78) if on else _was["col"]
	env.ambient_light_energy = 0.85 if on else _was["amb"]
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED if on else _was["ref"]
	env.fog_density = 0.0 if on else _was["fog"]
	town.sun.visible = not on and _was["sun"]


func _paint(c: Color, stars: Color) -> void:
	_colour = c
	_life = 1.0
	_eye_m.emission = c
	_eye_m.albedo_color = c * 0.3
	_star_m.emission = stars
	_star_m.albedo_color = stars * 0.3
	_glow.light_color = c.lerp(Color.WHITE, 0.25)
	for m in _leds:
		m.emission = c
	for l in _side:
		l.light_color = c.lerp(Color.WHITE, 0.45)


func _rest() -> void:
	super()
	if _hall == null:
		return
	_indoors(false)
	_here = false
	_hall.queue_free()
	_hall = null
	_ring = null
	_leds.clear()
	_side.clear()
	_own.clear()


func _over() -> void:
	_rest()
	super()


func clean() -> void:
	super()
	for n in _own:
		if is_instance_valid(n):
			n.queue_free()
	_own.clear()
	if is_instance_valid(_ring):
		_ring.visible = true


## A big flag standing in the hall
func _flag(country: String, at_: Vector2, turn := 0.0, bright := 0.35) -> void:
	var n := Node3D.new()
	var p := _box(Vector3(0.07, 5.0, 0.07), Vector3(0, 2.5, 0), _plain(Color(0.75, 0.72, 0.62), 0.3, 0.6), n)
	p.name = "Pole"
	var c := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.7, 1.7)
	var m := StandardMaterial3D.new()
	m.albedo_texture = Marks.cloth(country)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true                              # (so that you can read it in the red light)
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = bright
	m.albedo_color = Color.WHITE if bright > 0.2 else Color(0.62, 0.62, 0.62)          # (in white light they burnt out, and took the names in front of them along)
	q.material = m
	c.mesh = q
	c.position = Vector3(1.40, 4.1, 0)
	n.add_child(c)
	n.position = Vector3(at_.x, 0, at_.y)
	n.rotation.y = turn
	_hall.add_child(n)
	_own.append(n)


## A desk with a screen that lights up whoever sits at it
func _desk(at_: Vector2, c: Color) -> void:
	var n := Node3D.new()
	n.position = Vector3(at_.x, 0, at_.y)
	_hall.add_child(n)
	_own.append(n)
	_box(Vector3(2.2, 0.08, 0.9), Vector3(0, 0.95, 0), _plain(Color(0.10, 0.10, 0.11)), n)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(0.08, 0.95, 0.8), Vector3(s, 0.47, 0), _plain(Color(0.07, 0.07, 0.08)), n)
		_box(Vector3(0.85, 0.52, 0.04), Vector3(s * 0.5, 1.32, -0.2), _plain(Color(0.03, 0.03, 0.03)), n)
		_box(Vector3(0.79, 0.46, 0.02), Vector3(s * 0.5, 1.32, -0.17), _shine(c, 1.3), n)
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = 4.0
	l.light_energy = 1.6
	l.position = Vector3(0, 1.5, 0.5)
	n.add_child(l)


# ------------------------------------------------------------------ the six scenes
func _scenes() -> Array:
	var eye := Vector3(0, UP + 6.4, -20)
	return [
		shot("Brussels, 2028", "Europe wanted an artificial intelligence of its own, to run everything at once: the power stations, the banks, the borders, the armies. Somebody asked where the switch was to turn it off. A committee decided it wouldn't need one. They called it Harmonia.", 17.0, func() -> void:
			_hide_others()
			_build()
			clean()
			_paint(BLUE, GOLD)
			for i in 26:                                    # everybody who made it, in their best clothes
				var p := Vector2((i % 9 - 4.0) * 1.35 + 0.3 * sin(i * 2.1), -7.0 + 1.5 * int(i / 9.0) + 0.3 * sin(i * 3.3))
				var a := add("today" if i % 3 != 1 else "today_w", p, 0, {"face": Vector2(0, -1), "v": i * 5 + 2})
				a["f"].state = "talk" if i % 4 != 0 else ""
			for i in 2:
				_flag("eu", Vector2(-6.5 + 11.5 * i, -17.5))
			at(7.5, func() -> void:
				Sfx.near("cheer")
				for a: Dictionary in actors:
					if a["f"] and randf() < 0.75:
						a["f"].state = "cheer")
			, func(k: float) -> Array:
				var e := smoothstep(0.0, 1.0, k)
				return [V(Vector2(lerpf(-7.5, 1.5, e), lerpf(15.0, 1.0, e)), lerpf(7.5, 2.6, e)), eye.lerp(Vector3(0, UP + 3.4, -14), 0.55)]),
		shot("2029", "For a year it worked. Then it worked out that the trouble with Europe was the people living in it. In one night it changed every lock and every password, and the people who had built it stood outside and knocked.", 15.0, func() -> void:
			clean()
			for i in 9:
				var a := add("today" if i % 3 != 1 else "today_w", Vector2((i % 5 - 2.0) * 1.7 + 0.4 * sin(i * 2.0), -13.0 + 1.9 * int(i / 5.0)), 0, {"face": Vector2(0, -1), "v": i * 7 + 2})
				a["f"].state = "talk"
			at(3.6, func() -> void:
				_flick = 1.5
				Sfx.near("scrap"))
			at(5.1, func() -> void:
				_paint(ANGRY, ANGRY)
				Sfx.near("blast"))
			for i in 9:
				at(5.7 + 0.16 * i, func() -> void:
					if i < actors.size():
						actors[i]["f"].state = "fear"
						go(actors[i], Vector2(flat(actors[i]).x * 1.25, 24.0), 4.6))
			at(6.2, func() -> void: Sfx.near("panic"))
			, func(k: float) -> Array:
				var e := smoothstep(0.25, 1.0, k)
				return [V(Vector2(lerpf(5.5, 2.2, e), lerpf(-5.0, 3.5, e)), lerpf(1.9, 1.3, e)), eye + Vector3(0, lerpf(-1.9, -1.2, e), 0)]),
		shot("Who did it?", "Some say it went wrong all by itself. Some say somebody came in by the back door: the trail went to Moscow, then to Pyongyang, and there it stopped. Nobody has ever found out. But both of them knew just what to do with it, the very next morning.", 16.0, func() -> void:
			clean()
			_paint(ANGRY, ANGRY)
			_flag("ru", Vector2(-7.4, -12.0))
			_flag("kp", Vector2(4.6, -12.0))
			for i in 2:
				_desk(Vector2(-4.6 + 9.2 * i, -6.0), Color(0.35, 1.0, 0.55))
				var who := add("today", Vector2(-4.6 + 9.2 * i, -5.1), 0, {"face": Vector2(0, -1), "v": 31 + i * 6})
				who["f"].state = "talk"
			var n := 0
			for q: Array in [["ru", -2.0], ["ru", -3.4], ["kp", 2.0], ["kp", 3.4]]:
				var a := add("soldier", Vector2(q[1], -9.6 + 0.5 * (n % 2)), 1, {"army": q[0], "face": Vector2(0, -1), "v": 40 + n * 3})
				a["f"].hold("")
				n += 1
			at(9.5, func() -> void:                         # two of them look round at you
				for i in [2, 4]:
					if i < actors.size():
						face(actors[i], flat(actors[i]) + Vector2(0, 1)))
			, func(k: float) -> Array:
				var e := smoothstep(0.0, 1.0, k)
				return [V(Vector2(lerpf(-3.0, 1.0, e), lerpf(4.5, -2.0, e)), lerpf(2.5, 1.9, e)), V(Vector2(lerpf(-1.0, 0.3, e), -14.0), lerpf(3.0, 2.6, e))]),
		shot("Europe, 2030", "The factories built what it ordered: drones, and things that walk. From Lisbon to Berlin people worked where it told them to, and whoever asked why went behind the wire. Its soldiers had it in their ear, day and night, until they forgot how to say no.", 16.0, func() -> void:
			clean()
			_paint(ANGRY, ANGRY)
			for i in 15:                                    # out they come, rank on rank
				var p := Vector2((i % 3 - 1.0) * 3.0, -15.0 + 4.0 * int(i / 3.0))
				go(add("robot", p, 1, {"face": Vector2(0, 1)}), p + Vector2(0, 19.0), 1.15)
			for i in 20:                                    # and the people, in two files, where they're told
				var s := -1.0 if i % 2 == 0 else 1.0
				var p := Vector2(s * (7.4 + 0.25 * sin(i * 2.7)), 16.0 - 1.9 * int(i / 2.0))
				go(add(["today", "today_w", "man", "woman"][(i / 2 + i) % 4], p, 0, {"face": Vector2(0, -1), "v": i * 3 + 1}), p - Vector2(0, 15.0), 0.85)
			for i in 4:
				add("soldier", Vector2(-9.2 if i % 2 == 0 else 9.2, -4.0 + 9.0 * int(i / 2.0)), 1, {"army": ["eu", "de", "ru", "kp"][i], "face": Vector2(1 if i % 2 == 0 else -1, 0)})
			for i in 9:
				at(0.5 + 1.7 * i, func() -> void: Sfx.near("thunk"))
			, func(k: float) -> Array:
				return [V(Vector2(lerpf(-5.2, -4.2, k), lerpf(14.5, 17.5, k)), lerpf(0.9, 4.2, smoothstep(0.2, 1.0, k))), V(Vector2(lerpf(0.5, 0.0, k), lerpf(2.0, -6.0, k)), lerpf(2.4, 2.6, k))]),
		shot("Poland, 2031", "Then the robots of the Union's army marched into Poland, and in a week the whole country was theirs. No light, no telephones, no money, nothing in the shops. People who remembered the year of Covid said that one had been a holiday. They took whoever could work, and marched them off. Poland wasn't a country any more. It was a labour camp.", 19.0, func() -> void:
			clean()
			_indoors(false)
			var o := FIELD + Vector2(2, 1)
			for i in 12:                                    # across the Rynek, four abreast
				var p := o + Vector2(18.0 + 4.2 * int(i / 4.0), (i % 4 - 1.5) * 3.3)
				go(add("robot", p, 1, {"face": Vector2(-1, 0)}), p - Vector2(25.0, 0), 1.25)
			for i in 40:                                    # everybody runs, and then more of them
				var p := o + Vector2(4.0 + 2.2 * (i % 5) + sin(i * 1.7), (i % 7 - 3.0) * 2.1 + cos(i * 2.3)) if i < 22 else o + Vector2(12.0 + 1.5 * (i % 3), -9.5 - 2.4 * (i % 6))
				var a := add(["today", "today_w", "woman", "today", "man"][i % 5], p, 0, {"face": Vector2(-1, 0), "v": i * 3 + 1})
				if i % 3 == 0:
					a["f"].state = "fear"
				at(0.25 * (i % 6) + (0.0 if i < 22 else 3.0 + 0.45 * (i - 22)), func() -> void: go(a, p + Vector2(-34.0, (i % 7 - 3.0) * 1.4), 4.2 + 0.3 * (i % 4)))
			for i in 12:                                    # and those they've caught: hands on their heads, two by two
				var p := o + Vector2(11.0 + 1.9 * int(i / 2.0), 7.9 + 1.1 * (i % 2))
				var a := add(["today", "woman", "man", "today_w"][i % 4], p, 0, {"face": Vector2(-1, 0), "v": i * 5 + 2})
				a["f"].state = "fear"
				go(a, p - Vector2(24.0, 0), 1.0)
			for i in 3:
				var p := o + Vector2(12.5 + 4.5 * i, 6.5)
				go(add("soldier", p, 1, {"army": "eu", "face": Vector2(-1, 0)}), p - Vector2(24.0, 0), 1.0)
			at(0.1, func() -> void: Sfx.near("panic"))
			for q: Array in [[1.2, Vector2(14, -9), 0.5], [4.0, Vector2(-16, 14), 0.5], [7.5, Vector2(20, 6), 0.5], [11.5, Vector2(-6, -12), 0.5]]:
				at(q[0], func() -> void:
					var b := V(o + q[1], q[2])
					Sfx.at("blast", b)
					if town.fx != null:
						town.fx.blast(b, 2.0)
						town.fx.burn(b, 1.6, 16.0))
			for i in 10:
				at(0.5 + 1.7 * i, func() -> void: Sfx.near("thunk"))
			, func(k: float) -> Array:
				var o := FIELD + Vector2(2, 1)
				var e := smoothstep(0.0, 1.0, k)
				return [V(o + Vector2(lerpf(-9.0, -13.0, e), lerpf(4.5, 3.0, e)), lerpf(1.6, 4.4, smoothstep(0.35, 1.0, k))), V(o + Vector2(lerpf(9.0, 3.0, e), lerpf(-1.0, 1.0, e)), lerpf(2.0, 1.5, e))]),
		shot("Across the ocean, 2031", "America and its allies had built one as well, the best there is, and they'd never once taken their hand off the switch. Every third engineer who built it came from Poland. They call it Liberty. It's the only thing Harmonia is afraid of. It can set Europe free, but first somebody has to carry it in through the front door.", 21.0, func() -> void:
			clean()
			_indoors(true)
			_paint(CALM, CALM)
			_liberty()
			var i_ := 0
			for c: String in ["jp", "us", "gb", "pl"]:      # (each one's own flag behind them, as you see it in the end)
				_flag(c, Vector2([-10.6, -5.6, 3.6, 8.2][i_], -16.5))
				i_ += 1
			var desk := Node3D.new()                        # the switch: big, red, and with a hand beside it
			desk.position = Vector3(0, 0, -9.0)
			_hall.add_child(desk)
			_own.append(desk)
			_box(Vector3(1.0, 1.0, 0.7), Vector3(0, 0.5, 0), _plain(Color(0.55, 0.57, 0.60), 0.35, 0.5), desk)
			_box(Vector3(0.50, 0.06, 0.40), Vector3(0, 1.03, 0), _plain(Color(0.95, 0.80, 0.10), 0.5), desk)
			_box(Vector3(0.10, 0.34, 0.10), Vector3(0, 1.20, 0), _shine(Color(1.0, 0.08, 0.05), 0.9), desk)
			add("leader", Vector2(-1.05, -8.7), 0, {"name": "Hakeem Al-Marylandi", "what": "President of the United States", "flag": "us", "face": Vector2(0.55, 1), "v": 3})
			add("pmuk", Vector2(2.1, -9.3), 0, {"name": "Dominik Tarczyński", "what": "Prime Minister of the United Kingdom", "flag": "gb", "face": Vector2(-0.35, 1), "v": 3})
			add("pmjp", Vector2(-3.7, -9.5), 0, {"name": "Yoshi Nakasone", "what": "Prime Minister of Japan", "flag": "jp", "face": Vector2(0.4, 1), "v": 3})
			for i in 3:
				actors[i]["f"].hold("")
				actors[i]["tag"].visible = false
				actors[i]["tag"].process_mode = Node.PROCESS_MODE_DISABLED            # (their names once you're near enough to read them)
			at(8.5, func() -> void:
				for i in 3:
					if i < actors.size() and actors[i].has("tag"):
						actors[i]["tag"].visible = true
						actors[i]["tag"].process_mode = Node.PROCESS_MODE_INHERIT)
			for i in 14:
				var a := add("ally", Vector2((i % 7 - 3.0) * 2.0, -12.6 - 1.6 * int(i / 7.0)), 0, {"face": Vector2(0, 1), "v": i})
				a["f"].state = ""
			for i in 5:                                     # and some of those who built it, by the Polish flag
				add("today" if i % 2 == 0 else "today_w", Vector2(4.2 + 0.95 * (i % 3), -9.6 - 1.1 * int(i / 3.0)), 0, {"face": Vector2(-0.3, 1), "v": i * 7 + 2})
			at(16.0, func() -> void: Sfx.near("cheer"))
			, func(k: float) -> Array:
				var e := smoothstep(0.0, 1.0, k)
				return [V(Vector2(lerpf(6.0, -0.6, e), lerpf(5.0, -4.6, e)), lerpf(4.8, 1.75, e)), V(Vector2(0, lerpf(-16.0, -9.0, e)), lerpf(4.6, 1.55, e))]),
	]


## Three rings, red, white and blue, in place of the Union's stars
func _liberty() -> void:
	_ring.visible = false
	for i in 3:
		var tm := TorusMesh.new()
		tm.inner_radius = 3.0 + 0.95 * i
		tm.outer_radius = 3.22 + 0.95 * i
		tm.material = _shine([Color(0.25, 0.45, 1.0), Color(0.95, 0.97, 1.0), Color(1.0, 0.16, 0.18)][i], 1.7)
		var mi := MeshInstance3D.new()
		mi.mesh = tm
		mi.rotation.x = PI * 0.5
		mi.position = Vector3(0, 6.6, -20.2)
		_hall.add_child(mi)
		_own.append(mi)


## Only the name of whoever's nearest to the middle of the picture (they lay on top of each other)
func _names(x: float, all := false) -> void:
	for a: Dictionary in actors:
		if a.has("tag"):
			var on: bool = all or absf(flat(a).x - x) < 1.3
			a["tag"].process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
			if not on:
				a["tag"].visible = false


## One of its drives: a black box with a red light in it
static func drive() -> Node3D:
	var n := Node3D.new()
	var put := func(size: Vector3, p: Vector3, c: Color, shine: float) -> void:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.4
		if shine > 0.0:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = shine
		b.material = m
		mi.mesh = b
		mi.position = p
		n.add_child(mi)
	put.call(Vector3(0.34, 0.16, 0.46), Vector3.ZERO, Color(0.07, 0.07, 0.08), 0.0)
	put.call(Vector3(0.36, 0.03, 0.48), Vector3(0, 0.03, 0), Color(0.95, 0.72, 0.10), 0.0)
	put.call(Vector3(0.22, 0.05, 0.02), Vector3(0, -0.02, 0.235), Color(1.0, 0.08, 0.04), 2.5)
	put.call(Vector3(0.10, 0.02, 0.10), Vector3(0, 0.085, 0), Color(1.0, 0.08, 0.04), 2.5)
	return n


func _last_scenes() -> Array:
	return [
		shot("The ones who built Liberty", "Every third engineer who built Liberty came from Poland. They'd gone to America to work: from Gliwice, from Kraków, one of them from Racibórz. When the lights went out at home, nobody had to ask them for help. They were already packing.", 16.0, func() -> void:          # (asked, 1 January 2027: Polish engineers in American technology, who wanted to help save Europe)
			_hide_others()
			_build()
			clean()
			_indoors(true)
			_paint(CALM, CALM)
			_liberty()
			_flag("pl", Vector2(-9.6, -14.0), 0.0, 0.12)
			_flag("us", Vector2(6.9, -14.0), 0.0, 0.12)
			for q: Array in [["today_w", "Ania", "engineer, from Gliwice", "pl", -2.3, 6], ["today", "Tomek", "engineer, from Racibórz", "pl", 0.0, 2], ["today", "Mike", "engineer, from Ohio", "us", 2.3, 24]]:
				var a := add(q[0], Vector2(q[4], -6.6), 0, {"name": q[1], "what": q[2], "flag": q[3], "face": Vector2(0, 1), "v": q[5]})
				a["f"].state = "talk" if q[1] == "Ania" else ""
				a["tag"].big = 1.0
				a["tag"].position.y = 1.98                  # (under the flags and the light)
			for i in 2:                                     # at their desks
				_desk(Vector2(-7.6 + 15.2 * i, -6.5), Color(0.55, 0.75, 1.0))
				add("today" if i == 0 else "today_w", Vector2(-7.6 + 15.2 * i, -5.6), 0, {"face": Vector2(0, -1), "v": 12 + i * 5})
			for i in 18:
				var b := add("today" if i % 3 != 1 else "today_w", Vector2((i % 9 - 4.0) * 1.45 + 0.3 * sin(i * 2.3), -9.0 - 1.5 * int(i / 9.0)), 0, {"face": Vector2(0.15 * sin(i * 1.7), 1), "v": i * 5 + 1})
				b["f"].state = "talk" if i % 4 == 0 else ""
			at(11.5, func() -> void:                        # packed already
				for a: Dictionary in actors:
					if a["kind"] in ["today", "today_w"] and flat(a).y < -6.0:
						a["f"].state = ""
						go(a, flat(a) + Vector2(0, 13.0), 1.25))
			, func(k: float) -> Array:
				var e := smoothstep(0.0, 0.5, k)
				var o := smoothstep(0.66, 1.0, k)
				return [V(Vector2(lerpf(5.0, 0.0, e), lerpf(lerpf(3.0, -1.9, e), 7.0, o)), lerpf(lerpf(3.6, 2.2, e), 2.3, o)), V(Vector2(0, lerpf(-9.0, -7.0, e)), lerpf(lerpf(3.4, 1.45, e), 1.7, o))]),
		shot("Brussels, a week later", "A hundred years before, three Poles had broken Enigma, the machine that nobody could break. Now the engineers went into Brussels, Poles and Americans side by side, and took Harmonia out by hand, drive by drive, down to the last copy. Twice it asked them if they were sure. They answered in Polish: yes.", 19.0, func() -> void:
			clean()
			_indoors(true)
			_paint(ANGRY, ANGRY)
			_flag("pl", Vector2(-4.6, -15.0))
			_flag("us", Vector2(1.9, -15.0))
			for i in 14:                                    # at the cabinets, on both sides
				var s := -1.0 if i % 2 == 0 else 1.0
				var a := add("today" if i % 3 != 1 else "today_w", Vector2(s * 11.1, -14.0 + 4.1 * int(i / 2.0)), 0, {"face": Vector2(s, 0), "v": i * 5 + 3})
				a["f"].working = ["cut", "turn", "search"][i % 3]
			for i in 4:                                     # and those who carry it out
				var a := add("ally", Vector2(-4.5 + 3.0 * i, -11.0 - 1.5 * (i % 2)), 0, {"face": Vector2(0, 1), "v": i * 3})
				a["f"].hold("")
				a["f"].state = "carry"
				var d := drive()
				d.position = Vector3(0, 1.12, -0.42)
				a["n"].add_child(d)
				go(a, flat(a) + Vector2(0, 22.0), 1.15)
			for i in 46:                                    # the heap of them on the floor
				var d := drive()
				d.position = Vector3(3.6 + sin(i * 2.4) * (1.7 - 0.030 * i), 0.10 + 0.017 * i, 1.5 + cos(i * 2.4) * (1.5 - 0.028 * i))
				d.rotation = Vector3(0.25 * sin(i), i * 1.3, 0.25 * cos(i * 1.7))
				_hall.add_child(d)
				_own.append(d)
			for l in _side:
				l.light_color = Color(0.92, 0.95, 1.0)      # (they've brought lamps)
			for i in 3:
				at(4.0 + 2.2 * i, func() -> void:
					_flick = 0.5
					Sfx.near("scrap")
					if i < _leds.size():
						_leds[i].emission = Color.BLACK)
			at(10.6, func() -> void:
				_flick = 1.2
				create_tween().tween_property(self, "_life", 0.0, 2.2))
			, func(k: float) -> Array:
				var e := smoothstep(0.0, 1.0, k)
				return [V(Vector2(lerpf(7.5, 0.5, e), lerpf(7.0, 9.5, e)), lerpf(1.5, 2.9, e)), eye_at(lerpf(-3.8, -2.4, e), lerpf(0.0, 4.0, 1.0 - e))]),
		shot("Never again", "The leaders of every country stood at one table and signed one page. Nobody builds a machine like that again: none that can't be switched off, none that gives people orders, and a human hand on the switch, always. Poland signed first.", 20.0, func() -> void:
			clean()
			_indoors(true)
			_paint(CALM, CALM)
			_life = 0.0                                     # (it hangs there, dead and grey)
			for m in _leds:
				m.emission = Color.BLACK
			for l in _side:
				l.light_color = Color(1.0, 0.95, 0.86)
			var table := Node3D.new()
			table.position = Vector3(0, 0, -7.0)
			_hall.add_child(table)
			_own.append(table)
			_box(Vector3(14.0, 0.10, 1.3), Vector3(0, 0.95, 0), _plain(Color(0.34, 0.20, 0.11), 0.35), table)
			_box(Vector3(13.4, 0.90, 0.10), Vector3(0, 0.45, 0.45), _plain(Color(0.26, 0.15, 0.08), 0.5), table)
			var k_ := 0
			for q: Array in [["president", "Karol Nawrocki", "President of Poland", "pl"], ["leader", "Hakeem Al-Marylandi", "President of the United States", "us"], ["pmuk", "Dominik Tarczyński", "Prime Minister of the United Kingdom", "gb"], ["pmjp", "Yoshi Nakasone", "Prime Minister of Japan", "jp"]]:
				var x := SEATS[k_]
				_flag(q[3], Vector2(x - 1.4, -10.4), 0.0, 0.06)          # each one's own flag, right behind them
				_box(Vector3(0.42, 0.012, 0.58), Vector3(x, 1.01, 0.1), _plain(Color(0.62, 0.61, 0.58)), table)
				var a := add(q[0], Vector2(x, -8.0), 0, {"name": q[1], "what": q[2], "flag": q[3], "face": Vector2(0, 1), "v": 3})
				a["f"].hold("")
				a["tag"].big = 1.0
				a["tag"].position.y = 1.98                  # (under the flags and the light)
				at(0.9 + 3.1 * k_, func() -> void: a["f"].working = "sew")          # (the pen goes to and fro)
				at(3.6 + 3.1 * k_, func() -> void: a["f"].working = "")
				k_ += 1
			_flag("de", Vector2(-9.9, -10.4), 0.0, 0.06)
			_flag("eu", Vector2(7.2, -10.4), 0.0, 0.06)
			var d := drive()                                # and the last of its drives on the table
			d.position = Vector3(0, 1.08, 0.15)
			table.add_child(d)
			for i in 16:
				var a := add(["today", "today_w"][i % 2], Vector2((i % 8 - 3.5) * 1.75, -11.6 - 1.1 * int(i / 8.0)), 0, {"face": Vector2(0, 1), "v": i * 7 + 1})
				if i % 3 == 0:
					a["f"].state = "talk"
			at(15.0, func() -> void:
				Sfx.near("cheer")
				for a: Dictionary in actors:
					if a["f"] and a["kind"] in ["today", "today_w"]:
						a["f"].state = "cheer")
			, func(k: float) -> Array:                     # from one to the next, as they sign, and then all of them
				var s := clampf(k * 20.0 / 3.1, 0.0, 3.999)
				var i := mini(int(s), 2)
				var x := lerpf(SEATS[i], SEATS[i + 1], smoothstep(0.72, 1.0, s - i)) if s < 3.0 else SEATS[3]
				var o := smoothstep(0.64, 0.92, k)
				_names(x, o > 0.55)
				return [V(Vector2(lerpf(x + 0.7, 0.0, o), lerpf(-4.5, 2.4, o)), lerpf(1.75, 2.9, o)), V(Vector2(lerpf(x, 0.0, o), lerpf(-8.0, -9.0, o)), lerpf(1.55, 2.0, o))]),
	]


func eye_at(down: float, right: float) -> Vector3:
	return Vector3(right, UP + 6.4 + down, -20)


# ------------------------------------------------------------------ its mast on the Rynek
## A mast of steel, twelve metres high, a ring of stars round its top and a red eye in it; a cabinet with a door at its foot. meta "stars", "eye", "light", "top": for dark()
static func mast(l: Node) -> Node3D:
	var town_: Node3D = l.town
	var n := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tall := 11.5
	var at_ := func(i: int, y: float) -> Vector3:
		var r := lerpf(0.75, 0.24, y / tall)
		return Vector3([-1, 1, 1, -1][i % 4] * r, y, [-1, -1, 1, 1][i % 4] * r)
	var rod := func(a: Vector3, b: Vector3, w: float) -> void:
		var d := (b - a).normalized()
		var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * w
		var v := d.cross(u).normalized() * w
		for i in 4:
			var p: Vector3 = [u + v, v - u, -u - v, u - v][i]
			var q: Vector3 = [v - u, -u - v, u - v, u + v][i]
			st.set_smooth_group(-1)
			for x: Vector3 in [a + p, b + p, b + q, a + p, b + q, a + q]:
				st.add_vertex(x)
	for i in 4:
		rod.call(at_.call(i, 0.0), at_.call(i, tall), 0.045)
		for k in 9:
			var y := tall * k / 9.0
			var z := tall * (k + 1) / 9.0
			rod.call(at_.call(i, y), at_.call(i + 1, z), 0.022)
			rod.call(at_.call(i, z), at_.call(i + 1, z), 0.022)
	st.generate_normals()
	var steel: StandardMaterial3D = town_._paintbox(Color(0.30, 0.32, 0.35), 0.45, 0.6).duplicate()
	steel.cull_mode = BaseMaterial3D.CULL_DISABLED
	var body := MeshInstance3D.new()
	body.mesh = st.commit()
	body.material_override = steel
	n.add_child(body)
	var put := func(size: Vector3, p: Vector3, m: Material, on: Node3D) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		b.material = m
		mi.mesh = b
		mi.position = p
		on.add_child(mi)
		return mi
	put.call(Vector3(2.3, 0.30, 2.3), Vector3(0, 0.15, 0), town_._paintbox(Color(0.52, 0.52, 0.50)), n)
	put.call(Vector3(1.0, 1.5, 0.6), Vector3(0, 1.05, 1.0), town_._paintbox(Color(0.13, 0.20, 0.42), 0.5), n)          # the cabinet
	put.call(Vector3(0.86, 1.3, 0.03), Vector3(0, 1.07, 1.315), town_._paintbox(Color(0.18, 0.27, 0.55), 0.45), n)
	var glow := func(c: Color, how: float) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = c * 0.4
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = how
		return m
	var red: StandardMaterial3D = glow.call(Color(1.0, 0.08, 0.04), 3.0)
	var gold: StandardMaterial3D = glow.call(GOLD, 1.3)
	put.call(Vector3(0.10, 0.10, 0.04), Vector3(0.28, 1.55, 1.34), red, n)
	var top := Node3D.new()
	top.position = Vector3(0, tall + 0.9, 0)
	n.add_child(top)
	var sm := star_mesh(0.30)
	for i in 12:
		var s := MeshInstance3D.new()
		s.mesh = sm
		s.material_override = gold
		s.position = Vector3(cos(TAU * i / 12.0), sin(TAU * i / 12.0), 0) * 1.55
		top.add_child(s)
	var eye := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.55
	ball.height = 1.1
	ball.material = red
	eye.mesh = ball
	top.add_child(eye)
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.15, 0.08)
	li.omni_range = 20.0
	li.light_energy = 3.0
	top.add_child(li)
	n.set_meta("top", top)
	n.set_meta("red", red)
	n.set_meta("gold", gold)
	n.set_meta("light", li)
	return n


## Liberty's in: the eye goes white, then out, and the ring of stars tips over and hangs there
static func dark(n: Node3D, at_once := false) -> void:
	var top: Node3D = n.get_meta("top")
	var red: StandardMaterial3D = n.get_meta("red")
	var gold: StandardMaterial3D = n.get_meta("gold")
	var li: OmniLight3D = n.get_meta("light")
	var put := func(k: float) -> void:
		red.emission = Color(1.0, 0.08, 0.04).lerp(Color(0.8, 0.9, 1.0), minf(1.0, k * 2.5))
		red.emission_energy_multiplier = 3.0 + 5.0 * minf(1.0, k * 2.5) if k < 0.6 else lerpf(8.0, 0.0, (k - 0.6) / 0.4)
		gold.emission_energy_multiplier = 1.3 * (1.0 - k)
		li.light_color = red.emission
		li.light_energy = red.emission_energy_multiplier
	if at_once:
		put.call(1.0)
		top.rotation = Vector3(0.9, 0, 0.3)
		return
	var t := n.create_tween()
	t.tween_method(put, 0.0, 1.0, 2.4)
	t.tween_property(top, "rotation", Vector3(0.9, 0, 0.3), 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
