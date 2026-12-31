extends Node3D
## The people who live here (asked, 29 December 2026: "more NPC around town during peace time and war, like groups of people just running away"). /root/Town/Level/Townsfolk, every computer for itself: they're only to look at.
## Nobody shoots at them, nothing hits them, they stand in nobody's way (no bodies), and no message is sent about them. Whoever matters to the story is a fighter (level.gd).
## In groups that share one way (paths.gd): in peace they stroll, stand and talk, eat, carry things; in a town at war (LEAVING) they go off with bundles, cases and handcarts; and when somebody's after you near by, whole groups
## run for it, out of the side streets and past you. They come and go where you aren't looking. MANY by the picture chosen (settings.gd). `--nofolk` leaves them out.
const Folk := preload("res://scripts/folk.gd")
const Words := preload("res://scripts/data/words.gd")
const K := preload("res://scripts/battle/models_mats.gd")
const Machines := preload("res://scripts/machines.gd")
## Not here: 1943 (told with care: the people in it are the story), Haiti, the woods, the maze, indoors, GROM's far-off places, and the team fights
const NOWHERE := ["1943", "haiti", "maze", "beasts", "dragon", "brewery", "grom", "teams", "ages"]
const LEAVING := ["fall", "1945", "allotment", "pocket"]
const MANY := {"low": 16, "high": 28, "ultra": 44}
const CRIES := ["Run!", "This way!", "Don't stop!", "They're coming!", "Leave it! Run!", "Hold my hand!", "To the church!"]
const NEAR := 16.0                       # nobody turns up nearer than this
const FAR := 92.0                        # and further off they're somewhere else

class Group:
	var how := ""                        # "stroll", "talk", "leave", "flee"
	var who: Array[Node3D] = []
	var off: Array[Vector2] = []         # [how far behind the first one, how far to the side]
	var way := PackedVector3Array()
	var long := 0.0
	var at := 0.0
	var speed := 1.3
	var left := 0.0                      # seconds, standing
	var mid := Vector3.ZERO
	var cart: Node3D
	var trip := -1.0                     # who's down on one knee, and for how long
	var tripped := -1
	var voice := -1
	var cried := false
	var done := false                    # nowhere left to go: they wait to be out of sight

var level: Node
var town: Node3D
var groups: Array[Group] = []
var _spare: Array[Node3D] = []
var _made := 0
var _most := 0
var _alarm := 0.0                        # seconds since somebody was after you, counted down
var _foes := PackedVector3Array()
var _look_t := 0.0
var _next := 0.0
var _fresh := true                       # a part of the story has just begun: the town's already full of people, wherever you look
var _stage := 0
var _fresh_t := 0.0
var _odd := false
var _late := 0.0
var _r := RandomNumberGenerator.new()
var _voices: Array[AudioStreamPlayer3D] = []
var _cries: Array[Label3D] = []
var _cart: Node3D
static var _load := {}


func _ready() -> void:
	_r.randomize()
	if level.NAME in NOWHERE or Settings.has_arg("nofolk"):
		set_process(false)
		return
	_most = int(MANY.get(Settings.picture, 32))
	if DisplayServer.get_name() == "headless" and Settings.arg("test") != "townsfolk":          # (a computer player's game runs faster than real time: some of them, to be sure nothing breaks, but not all)
		_most = 10
	for i in 3:
		var p := AudioStreamPlayer3D.new()
		p.bus = "World"
		p.max_distance = 75.0
		p.unit_size = 7.0
		p.volume_db = -9.0
		add_child(p)
		_voices.append(p)
		var l := Label3D.new()
		l.font_size = 44
		l.outline_size = 12
		l.pixel_size = 0.0065
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.modulate = Color(1.0, 0.95, 0.82)
		l.outline_modulate = Color(0, 0, 0, 0.8)
		l.visible = false
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		add_child(l)
		_cries.append(l)
	if level.NAME in LEAVING or level.NAME in ["1920", "1921", "1981", "1983"]:
		_cart = Machines.make("handcart")
		_cart.visible = false
		add_child(_cart)
		_cart.get_node("load").add_child(_heap())


# ------------------------------------------------------------------ who, and with what
func _somebody() -> Node3D:
	if not _spare.is_empty():
		return _spare.pop_at(_r.randi() % _spare.size())
	if _made >= _most:
		return null
	var f := Folk.new()
	f.setup("woman" if _made % 2 == 0 else "man", _made * 7 + 3)
	f.hold("")
	f.shade_far = 22.0
	_made += 1
	add_child(f)
	var b := MeshInstance3D.new()                        # what they've got with them
	b.name = "Bundle"
	b.visibility_range_end = 90.0
	f._body.add_child(b)
	return f


func _away(f: Node3D) -> void:
	f.visible = false
	f.process_mode = Node.PROCESS_MODE_DISABLED
	f.position = Vector3(0, -50, 0)
	_spare.append(f)


## A sack held in both arms, a small case, a wrapped-up baby, a basket
static func _thing(k: String) -> Mesh:
	if not _load.has(k):
		var h := K.MB.new()
		h.dirt = 0.0
		match k:
			"case":
				h.raw(Color(0.34, 0.21, 0.12), 0.6)
				h.bbox(Vector3.ZERO, Vector3(0.46, 0.30, 0.15), 0.025)
				h.raw(Color(0.20, 0.13, 0.08), 0.6)
				for x: float in [-0.13, 0.13]:
					h.bbox(Vector3(x, 0, 0), Vector3(0.035, 0.31, 0.16), 0.008)
				h.raw(Color(0.62, 0.52, 0.28), 0.35, 0.7)
				for x: float in [-0.13, 0.13]:
					h.box(Vector3(x, 0.10, -0.082), Vector3(0.03, 0.035, 0.01))
			"baby":
				h.raw(Color(0.86, 0.83, 0.76), 0.95)
				h.sphere(Vector3.ZERO, 0.14, 14, 9, Vector3(1.75, 0.92, 0.95))
				h.raw(Color(0.62, 0.70, 0.80), 0.95)
				h.cyl(Vector3(-0.06, 0, 0), Vector3(-0.02, 0, 0), 0.134, 14)
				h.raw(Color(0.86, 0.64, 0.52), 0.7)
				h.sphere(Vector3(0.19, 0.035, 0.035), 0.062, 12, 8)
			"basket":
				h.raw(Color(0.55, 0.40, 0.22), 0.9)
				h.lathe(PackedVector2Array([Vector2(0, -0.10), Vector2(0.14, -0.10), Vector2(0.19, 0.06), Vector2(0.20, 0.08), Vector2(0.175, 0.07), Vector2(0.13, -0.06), Vector2(0, -0.06)]), 16)
				h.raw(Color(0.66, 0.44, 0.22), 0.9)
				for i in 3:
					h.sphere(Vector3(0.07 * cos(i * 2.1), 0.05, 0.07 * sin(i * 2.1)), 0.075, 10, 6)
			_:
				h.raw(Color(0.55, 0.47, 0.35), 0.95)
				h.sphere(Vector3.ZERO, 0.21, 14, 9, Vector3(1.05, 0.88, 0.80))
				h.cyl(Vector3(0.02, 0.17, 0), Vector3(0.04, 0.25, 0), 0.05, 9, true, 0.075)
		var m := h.commit(k)
		m.surface_set_material(0, K.paint_mat("plain", -1, "clean"))
		_load[k] = m
	return _load[k]


## What's on the handcart: cases, sacks and a rolled-up eiderdown
static func _heap() -> Node3D:
	var n := Node3D.new()
	for q: Array in [["case", Vector3(-0.18, 0.80, -0.30), 0.2], ["case", Vector3(0.12, 0.82, 0.24), 1.7], ["sack", Vector3(0.18, 0.86, -0.20), 0.6], ["sack", Vector3(-0.16, 0.90, 0.28), 2.0], ["baby", Vector3(0.0, 1.12, 0.0), 0.4]]:
		var mi := MeshInstance3D.new()
		mi.mesh = _thing(q[0] if q[0] != "baby" else "case")
		mi.position = q[1]
		mi.rotation.y = q[2]
		n.add_child(mi)
	return n


## Dressed for it: hands full, hands over their heads, or just running
func _ready_for(f: Node3D, how: String, i: int) -> void:
	f.visible = true
	f.process_mode = Node.PROCESS_MODE_INHERIT
	f.low = false
	f.state = ""
	var b: MeshInstance3D = f._body.get_node("Bundle")
	var late: bool = town.year == 0 or town.year >= 1900
	var k := ""
	match how:
		"stroll":
			k = ["", "", "", "basket", ""][_r.randi() % 5]
		"leave":
			k = ["case" if late else "sack", "sack", "", "baby", "case" if late else "basket"][(i + _r.randi() % 2) % 5]
		"flee":
			k = ["", "", "fear", "baby", "sack", ""][(i * 2 + _r.randi() % 3) % 6]
	if k == "fear":
		f.state = "fear"
	elif k != "":
		b.mesh = _thing(k)
		b.position = Vector3(0, 1.16, -0.27)
		f.state = "carry"
	b.visible = k != "" and k != "fear"


# ------------------------------------------------------------------ where
func _cam() -> Camera3D:
	return get_viewport().get_camera_3d()


## Could you see somebody standing there?
func _seen(p: Vector3) -> bool:
	var c := _cam()
	if c == null:
		return false
	var q := p + Vector3.UP * 1.3
	if not c.is_position_in_frustum(q):
		return false
	var ray := PhysicsRayQueryParameters3D.create(c.global_position, q, 1)
	return town.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## Somewhere people walk, so far from there
func _place(o: Vector3, near: float, far: float, hidden: bool) -> Vector3:
	for i in 7:
		var a := _r.randf() * TAU
		var d := _r.randf_range(near, far)
		var p := o + Vector3(cos(a) * d, 0, sin(a) * d)
		if not level.paths.knows(p):
			continue
		var c: Vector2i = level.paths.nearest(p, 5)
		if level.paths.grid.is_point_solid(c):
			continue
		p = level.paths.place(c)
		if absf(p.y - o.y) > 14.0 or not level.paths.joined(p, o) or (hidden and _seen(p)):
			continue
		return p
	return Vector3.INF


## The way there with its corners cut
func _route(g: Group, a: Vector3, b: Vector3) -> bool:
	var w: PackedVector3Array = level.paths.find(a, b)
	if w.size() < 4:
		return false
	var out := PackedVector3Array([w[0]])
	var i := 0
	while i < w.size() - 1:
		var j := mini(i + 9, w.size() - 1)
		while j > i + 1 and not level.paths.clear(w[i], w[j]):
			j -= 1
		out.append(w[j])
		i = j
	g.way = out
	g.at = 0.0
	g.long = 0.0
	for k in out.size() - 1:
		g.long += Vector2(out[k].x - out[k + 1].x, out[k].z - out[k + 1].z).length()
	return g.long > 6.0


## Where on it you are after so many metres, and which way it goes there
static func _along(w: PackedVector3Array, s: float) -> Array:
	s = maxf(0.0, s)
	for k in w.size() - 1:
		var a := Vector2(w[k].x, w[k].z)
		var b := Vector2(w[k + 1].x, w[k + 1].z)
		var l := a.distance_to(b)
		if s <= l or k == w.size() - 2:
			return [a.lerp(b, clampf(s / maxf(l, 0.01), 0.0, 1.0)), (b - a).normalized()]
		s -= l
	return [Vector2(w[0].x, w[0].z), Vector2.UP]


## How far along it somebody is
static func _nearest_on(w: PackedVector3Array, p: Vector3) -> float:
	var best := 0.0
	var far := 1e9
	var s := 0.0
	for k in w.size() - 1:
		var a := Vector2(w[k].x, w[k].z)
		var b := Vector2(w[k + 1].x, w[k + 1].z)
		var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b)
		var d := q.distance_squared_to(Vector2(p.x, p.z))
		if d < far:
			far = d
			best = s + a.distance_to(q)
		s += a.distance_to(b)
	return best


## Away from them, and if it can be past you, so that you see it
func _refuge(from: Vector3, me: Vector3) -> Vector3:
	var best := Vector3.INF
	var most := -1e9
	var c := _cam()
	var ahead := me - c.global_basis.z * 13.0 if c else me
	for i in 7:
		var p := _place(from, 32.0, 62.0, false)
		if p == Vector3.INF:
			continue
		var worst := 60.0
		for e in _foes:
			worst = minf(worst, e.distance_to(p))
			var q := Geometry3D.get_closest_point_to_segment(e, from, p)
			if q.distance_to(e) < 9.0:
				worst -= 70.0
		var by := Geometry3D.get_closest_point_to_segment(ahead, from, p).distance_to(ahead)
		worst += 46.0 if by < 10.0 else (24.0 if by < 18.0 else 0.0)
		if worst > most:
			most = worst
			best = p
	return best


# ------------------------------------------------------------------ groups
## How many there may be just now: fewer in a fight, and fewer still when the computer's puffing
var _thin := 1.0
func _room() -> int:
	var leading: bool = "_st" in level and str(level._st.get("do", "")) == "escort"          # (you're bringing people somewhere: not too many others who look like them)
	return int(_most * _thin * (0.7 if _alarm > 0.0 else 1.0) * (0.4 if leading else 1.0)) - _busy()


func _busy() -> int:
	return _made - _spare.size()


func _count(how: String) -> int:
	var n := 0
	for g in groups:
		n += int(g.how == how and not g.done)
	return n


func _new(how: String, n: int, at: Vector3) -> Group:
	var g := Group.new()
	g.how = how
	g.mid = at
	for i in n:
		var f := _somebody()
		if f == null:
			break
		_ready_for(f, how, g.who.size())
		g.off.append(_spot(i, how))
		f.global_position = _ground(Vector2(at.x + _r.randf_range(-0.8, 0.8), at.z + _r.randf_range(-0.8, 0.8)))
		g.who.append(f)
	if g.who.is_empty():
		return null
	groups.append(g)
	return g


## Where in the group: [how far behind the first, how far to the side]. Two by two when there's time, a loose crowd when there isn't
func _spot(i: int, how: String) -> Vector2:
	if how == "flee":
		return Vector2((i / 3) * 1.7 + _r.randf_range(0.0, 1.1), [0.0, 1.25, -1.25][i % 3] * _r.randf_range(0.8, 1.5) + _r.randf_range(-0.2, 0.2))
	return Vector2((i / 2) * 1.1 + _r.randf_range(0.0, 0.4), (0.60 if i % 2 == 0 else -0.60) * _r.randf_range(0.9, 1.15))


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func _end(g: Group) -> void:
	for f in g.who:
		_away(f)
	if g.cart:
		g.cart.visible = false
	if g.voice >= 0:
		_voices[g.voice].stop()
	groups.erase(g)


func _run(g: Group, me: Vector3) -> void:
	var from: Vector3 = g.who[0].global_position
	var to := _refuge(from, me)
	g.done = to == Vector3.INF or not _route(g, from, to)
	g.speed = _r.randf_range(4.0, 4.9) if g.cart == null else 3.0


## Everybody who's out turns and runs
func _scare(me: Vector3) -> void:
	for g in groups.duplicate():                          # whoever's close by runs along: a crowd, not couples
		if not g in groups or g.cart:
			continue
		for o in groups.duplicate():
			if o == g or o.cart or o.how == "flee" or g.how == "flee" or g.who.size() + o.who.size() > 9 or o.who[0].global_position.distance_to(g.who[0].global_position) > 17.0:
				continue
			g.who.append_array(o.who)
			g.off.append_array(o.off)
			if o.voice >= 0:
				_voices[o.voice].stop()
			groups.erase(o)
	for g in groups:
		if g.how == "flee":
			continue
		g.how = "flee"
		g.left = 0.0
		for i in g.who.size():
			g.off[i] = _spot(i, "flee")
			if g.who[i].state == "push":
				g.off[i] = Vector2(1.35, 0.0)
			elif g.who[i].state != "carry":
				_ready_for(g.who[i], "flee", i)
		_run(g, me)


func _cry(g: Group, i: int) -> void:
	g.cried = true
	var l := _cries[i]
	l.text = Words.of(CRIES[_r.randi() % CRIES.size()])
	l.visible = true
	l.set_meta("on", g.who[0])
	Sfx.at("shout", g.who[0].global_position + Vector3.UP * 1.5, -7.0)
	get_tree().create_timer(1.9, false).timeout.connect(func() -> void: l.visible = false)


## Somebody who isn't one of these shouts something (the people running out of a camp, 2032)
var _next_cry := 0
func cry_over(who: Node3D, text: String) -> void:
	if _cries.is_empty():
		return
	_next_cry = (_next_cry + 1) % _cries.size()
	var l := _cries[_next_cry]
	l.text = Words.of(text)
	l.visible = true
	l.set_meta("on", who)
	Sfx.at("shout", who.global_position + Vector3.UP * 1.5, -5.0)
	get_tree().create_timer(1.8, false).timeout.connect(func() -> void: l.visible = false)


func _speak(g: Group, nm: String) -> void:
	for i in _voices.size():
		if not _voices[i].playing and not groups.any(func(o: Group) -> bool: return o.voice == i):
			var w: AudioStream = Sfx._get_one(nm)
			if w == null:
				return
			g.voice = i
			_voices[i].stream = w
			_voices[i].volume_db = -7.0 if nm == "panic" else -13.0
			_voices[i].play(_r.randf() * 2.0)
			return


## Somebody new, where you aren't looking
func _bring(me: Vector3) -> void:
	var night: bool = str(level.view.get("hour", "day")) == "night"
	var room := _room()
	if _alarm > 0.0:
		if _count("flee") >= 3 or room < 3:
			return
		var p := _place(me, 20.0, 46.0, true)
		if p == Vector3.INF:
			return
		for e in _foes:
			if e.distance_to(p) < 12.0:
				return
		var g := _new("flee", mini(room, _r.randi_range(5, 9)), p)
		if g == null:
			return
		_run(g, me)
		if g.done:
			_end(g)
			return
		if _cart and not _cart.visible and _r.randf() < 0.45:
			_push_cart(g)
			g.speed = 3.0
		return
	if room < 1 + int(_most * (0.55 if night else 0.15)):
		return
	var p := _place(me, 7.0 if _fresh else NEAR, 40.0 if _fresh or _r.randf() < 0.6 else 62.0, not _fresh)
	if p == Vector3.INF:
		return
	if level.NAME in LEAVING:
		var g := _new("leave", mini(room, _r.randi_range(2, 5)), p)
		if g == null:
			return
		var to := _past(p, me)
		if to == Vector3.INF or not _route(g, p, to):
			_end(g)
			return
		g.speed = _r.randf_range(1.35, 1.75)
		if _cart and not _cart.visible and _r.randf() < 0.5:
			_push_cart(g)
	elif _r.randf() < 0.42:
		_chat(_new("talk", mini(room, _r.randi_range(2, 5)), p), p)
	else:
		var g := _new("stroll", mini(room, [1, 1, 2, 2, 3][_r.randi() % 5]), p)
		if g:
			_walk_on(g, p)


## Where to next: as often as not somewhere you'd see them go
func _past(from: Vector3, me: Vector3) -> Vector3:
	var c := _cam()
	if c and _r.randf() < 0.6:
		var p := _place(me - c.global_basis.z * _r.randf_range(4.0, 26.0) + c.global_basis.x * _r.randf_range(-16.0, 16.0), 0.0, 6.0, false)
		if p != Vector3.INF and p.distance_to(from) > 12.0 and p.distance_to(from) < 75.0:
			return p
	return _place(from, 20.0, 55.0, false)


## It's over: they slow down, look round, and stand together for a while
func _calm(g: Group) -> void:
	if g.voice >= 0:
		_voices[g.voice].stop()
		g.voice = -1
	g.tripped = -1
	for f in g.who:
		f.low = false
		if f.state == "fear":
			f.state = ""
	g.done = false
	if g.cart:
		for i in range(1, g.off.size()):
			g.off[i] = _spot(i, "leave") + Vector2(1.2, 0)
		g.how = "leave"
		g.speed = 1.4
	else:
		_chat(g, level.paths.place(level.paths.nearest(g.who[0].global_position, 5)))


func _push_cart(g: Group) -> void:
	g.cart = _cart
	_cart.visible = true
	_cart.global_position = g.who[0].global_position
	var b: MeshInstance3D = g.who[0]._body.get_node("Bundle")
	b.visible = false
	g.who[0].state = "push"
	g.off[0] = Vector2(1.35, 0.0)
	for i in range(1, g.off.size()):
		g.off[i].x += 1.2


func _walk_on(g: Group, from: Vector3) -> void:
	var to := _past(from, town.walker.global_position)
	if to == Vector3.INF or not _route(g, from, to):
		_chat(g, from)
		return
	g.how = "stroll"
	g.speed = _r.randf_range(1.0, 1.4)
	for f in g.who:
		if f.state in ["talk", "eat"]:
			f.state = ""
			if f._snack:
				f._snack.visible = false


func _taken(p: Vector3) -> bool:
	for k: String in ["search", "found"]:
		for q: Variant in level.view.get(k, []):
			if typeof(q) == TYPE_ARRAY and q.size() >= 4 and Vector2(q[2], q[3]).distance_to(Vector2(p.x, p.z)) < 1.9:
				return true
	return groups.any(func(o: Group) -> bool: return o.how == "talk" and o.mid.distance_to(p) < 3.0 and not o.mid.is_equal_approx(p))


## A circle, facing each other; one of them talks. By themselves they have something to eat, or look at the sky
func _chat(g: Group, at: Vector3) -> void:
	if g == null:
		return
	for i in 6:                                           # (not on top of a chest, or in somebody's barrel)
		if not _taken(at):
			break
		var p := _place(at, 1.5, 5.0, false)
		at = p if p != Vector3.INF else at
	g.how = "talk"
	g.left = _r.randf_range(14.0, 50.0)
	g.mid = at
	var n := g.who.size()
	for i in n:
		var a := TAU * i / n + 0.4
		var p := Vector2(at.x + cos(a) * 0.62 * sqrt(n), at.z + sin(a) * 0.62 * sqrt(n)) if n > 1 else Vector2(at.x, at.z)
		if not level.paths.open(Vector3(p.x, 0, p.y)):
			p = Vector2(at.x, at.z) + Vector2(cos(a), sin(a)) * 0.3
		g.off[i] = p
		if n == 1 and g.who[i].state == "" and _r.randf() < 0.5:
			g.who[i].snack()
			g.who[i]._snack.visible = true


# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	if not level._ready_ or int(level.view["stage"]) < 1:
		return
	if level.view["party"] or level.has_method("nobody_about") and level.nobody_about():                               # (the whole town's at the table: level.gd _crowd())
		for g in groups.duplicate():
			_end(g)
		return
	var c := _cam()
	if c == null:
		return
	var me := c.global_position if level.cut.playing else town.walker.global_position as Vector3
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.4
		var fps := Engine.get_frames_per_second()
		_thin = clampf(_thin + (-0.05 if fps < 44.0 else 0.01), 0.35, 1.0) if not Settings.has_arg("test") else 1.0
		_foes.clear()
		for id: int in level.fighters:
			var f: Node3D = level.fighters[id]
			if not f.down and int(f.d["side"]) == 1 and not f.has_meta("calm") and not f.has_meta("perch") and f.global_position.distance_to(me) < 105.0:
				_foes.append(f.global_position)
		var was := _alarm > 0.0
		if not _foes.is_empty():
			_alarm = 9.0
			if not was:
				_scare(me)
		for g in groups.duplicate():
			var p: Vector3 = g.who[0].global_position
			var d := p.distance_to(me)
			if d > FAR and (d > FAR * 1.5 or not _seen(p)) or (g.done and d > 9.0 and not g.who.any(func(f: Node3D) -> bool: return _seen(f.global_position))):
				_end(g)
	_alarm = maxf(0.0, _alarm - dt)
	if int(level.view["stage"]) != _stage:                # everybody afresh, where this part begins
		_stage = int(level.view["stage"])
		for g in groups.duplicate():
			_end(g)
		_fresh = true
		_fresh_t = 0.0
	if _fresh:
		_fresh_t += dt
		for i in 2:
			_bring(me)
		if _fresh_t > 1.2 or _alarm > 0.0 or _busy() >= int(_most * 0.8):
			_fresh = _made < 6 and _fresh_t < 1.2
	_next -= dt
	if _next <= 0.0 and _room() > 0:
		_next = _r.randf_range(0.5, 1.6) if _alarm > 0.0 else _r.randf_range(0.25, 0.9)
		_bring(me)
	_odd = not _odd
	for g in groups.duplicate():                          # (those far off take every other frame)
		if g.who[0].global_position.distance_squared_to(me) < 1600.0:
			_move(g, dt, me)
		elif _odd:
			_move(g, _late + dt, me)
	_late = dt if not _odd else 0.0
	for l in _cries:
		if l.visible and is_instance_valid(l.get_meta("on")):
			l.global_position = (l.get_meta("on") as Node3D).global_position + Vector3.UP * 2.15


func _move(g: Group, dt: float, me: Vector3) -> void:
	if g.how == "talk":
		g.left -= dt
		for i in g.who.size():
			var f := g.who[i]
			var p := Vector2(f.global_position.x, f.global_position.z)
			var d := g.off[i] - p
			if d.length() > 0.12:
				_step(f, d, minf(1.2, d.length() / maxf(dt, 0.001)), dt)
			else:
				f.pace = 0.0
				if g.who.size() > 1:
					f.rotation.y = lerp_angle(f.rotation.y, atan2(f.global_position.x - g.mid.x, f.global_position.z - g.mid.z), minf(1.0, dt * 4.0))
				if f.state in ["", "talk"]:
					f.state = "talk" if g.who.size() > 1 and int(g.left / 4.0) % g.who.size() == i else ""
		if g.voice < 0 and g.who.size() > 2:
			_speak(g, "murmur")
		if g.voice >= 0:
			_voices[g.voice].global_position = g.mid + Vector3.UP * 1.5
		if g.left <= 0.0:
			if g.voice >= 0:
				_voices[g.voice].stop()
				g.voice = -1
			for i in g.who.size():
				g.off[i] = _spot(i, "stroll")
			_walk_on(g, g.mid)
		return
	var first: Vector3 = g.who[0].global_position
	if g.how == "flee" and _alarm <= 0.0:
		_calm(g)
		return
	if g.done:                                            # nowhere left to run: down by the wall
		for i in g.who.size():
			g.who[i].pace = 0.0
			if g.how == "flee" and i % 3 != 1:
				g.who[i].low = true
		return
	if g.tripped >= 0:                                    # one's down, one waits, the others look back
		g.trip -= dt
		if g.trip <= 0.0:
			g.who[g.tripped].low = false
			g.tripped = -1
	elif g.how == "flee" and g.who.size() > 3 and g.cart == null and _r.randf() < dt * 0.05 and g.at > 6.0:
		g.tripped = _r.randi_range(1, g.who.size() - 1)
		g.trip = 1.3
		g.who[g.tripped].low = true
	g.at += g.speed * dt * (0.35 if g.tripped >= 0 else 1.0)
	for i in g.who.size():
		var f := g.who[i]
		if i == g.tripped:
			f.pace = 0.0
			continue
		var q := _along(g.way, g.at - g.off[i].x + (1.6 if g.how != "stroll" else 0.8))
		var side: Vector2 = (q[1] as Vector2).orthogonal() * g.off[i].y
		var to: Vector2 = q[0] + side
		if not level.paths.clear(f.global_position, Vector3(to.x, 0, to.y)):          # (a corner between: along the middle of the way, the way the first one went)
			to = q[0]
			if not level.paths.clear(f.global_position, Vector3(to.x, 0, to.y)):
				to = _along(g.way, maxf(0.0, _nearest_on(g.way, f.global_position) + 1.2))[0]
		var from_me := to - Vector2(me.x, me.z)              # (round you, not through you)
		if from_me.length() < 1.3 and not level.cut.playing:
			to += from_me.normalized() * (1.3 - from_me.length()) if from_me.length() > 0.05 else Vector2(1.3, 0)
		var d := to - Vector2(f.global_position.x, f.global_position.z)
		if d.length() < 0.08:
			f.pace = 0.0
			continue
		_step(f, d, clampf(d.length() * 2.6, g.speed * 0.55, g.speed * 1.45), dt)
	if g.cart:
		var q := _along(g.way, g.at + 1.4)
		var p := _ground(q[0])
		g.cart.global_position = g.cart.global_position.lerp(p, minf(1.0, dt * 8.0))
		g.cart.rotation.y = lerp_angle(g.cart.rotation.y, atan2(-(q[1] as Vector2).x, -(q[1] as Vector2).y), minf(1.0, dt * 5.0))
		Machines.move(g.cart, g.speed, 0.0, dt)
	if g.how == "flee":
		if g.voice < 0:
			_speak(g, "panic")
		if not g.cried and first.distance_to(me) < 30.0:
			for i in _cries.size():
				if not _cries[i].visible:
					_cry(g, i)
					break
	if g.voice >= 0:
		_voices[g.voice].global_position = first + Vector3.UP * 1.5
	if g.at >= g.long - 0.5:
		match g.how:
			"flee":
				_run(g, me)
			"leave":
				var to := _past(first, me)
				g.done = to == Vector3.INF or not _route(g, first, to)
			_:
				_chat(g, first)


func _step(f: Node3D, d: Vector2, speed: float, dt: float) -> void:
	var n := d.normalized()
	var go := minf(d.length(), speed * dt)
	var p := Vector2(f.global_position.x, f.global_position.z) + n * go
	f.global_position = _ground(p)
	f.rotation.y = lerp_angle(f.rotation.y, atan2(-n.x, -n.y), minf(1.0, dt * 9.0))
	f.pace = lerpf(f.pace, speed, minf(1.0, dt * 8.0))
