extends Node3D
## The big scenes in the cut-scenes (asked: crazy, longer, with the important people and their names): actors who only play their part, on every computer for itself.
## `finale(level)` is the ending of 2032: a hero from every age, John Paul II leading the people, the leaders of 2032, everybody together, the victory.
## `ending(level)` is the end of every other level: the last charge (not where nobody was to be killed: QUIET_ENDS) and everybody whose story it was, by name.
## A shot here has, besides a cut-scene's own words: "begin": sets the scene, "cam": (how far through, 0 to 1) -> [from where, at what], "exact": keep to the seconds.

const Machines := preload("res://scripts/machines.gd")
const Folk := preload("res://scripts/folk.gd")
const Tag := preload("res://scripts/nametag.gd")
const Cast := preload("res://scripts/data/cast.gd")
const Punch := preload("res://scripts/punch.gd")
const Shot := preload("res://scripts/shot.gd")

const FIELD := Vector2(-9, 40)     # the middle of the open part of the Rynek
const QUIET_ENDS := ["1943", "1981", "1983", "maze", "hunt", "beasts", "brewery", "dragon", "allotment"]
## Who charges and who runs, level by level
const SIDES := {
	"1241": [["bowman", "guard", "man", "smith"], ["raider", "raider", "heavy", "archer"]], "1648": [["hajduk", "man", "hajduk", "man"], ["cossack", "cossack", "tatar", "musketeer"]],
	"1683": [["hussar", "king", "hajduk", "hussar"], ["janissary", "akinji", "janissary", "sipahi"]], "1794": [["kosynier", "kosynier", "man", "kosynier"], ["prussian", "grenadier"]],
	"haiti": [["polonais", "hwoman", "haitian", "polonais"], ["french", "french", "frofficer"]], "1920": [["legion", "legion", "woman", "legion"], ["bolshevik"]],
	"1921": [["insurgent", "insurgent", "woman", "insurgent"], ["freikorps"]], "grom": [["operator", "seal", "operator", "marine"], ["gunman", "guardsman"]], "1945": [["partisan", "partisan", "woman", "partisan"], ["wehr", "soviet"]], "fall": [["trooper", "today", "trooper", "today_w"], ["soldier"]],
}
## A hero of every age: [name, year, kind, flag, how they fight, what's said]
const HEROES := [
	["Lasota", "1241", "bowman", "", "bow", "One arrow at a time. He still says he's no soldier."],
	["Bartosz", "1648", "hajduk", "pl", "gun", "Nine men, twelve villages, and now all of Europe's robots."],
	["Jan III Sobieski", "1683", "king", "pl", "cut", "Vienna was a rehearsal."],
	["Bartek", "1794", "kosynier", "pl", "cut", "It was made for barley. It does tin as well."],
	["Cécile", "1803", "hwoman", "ht", "cut", "For your freedom and ours. She hasn't forgotten."],
	["Jan Kowalewski", "1920", "legion", "pl", "gun", "He read their orders before they did."],
	["Wojciech", "1921", "insurgent", "pl", "gun", "When something goes bang up here, it's him."],
	["Zosia", "1945", "woman", "pl", "cut", "Sixteen, and she whistles while she does it."],
	["Grzegorz", "1981", "striker", "pl", "punch", "\"Well. We're staying.\""],
	["Captain Sowa", "2027", "trooper", "pl", "gun", "Six cities lost. Not a seventh."],
]

var level: Node
var town: Node3D
var actors: Array = []             # {"n": the node, "f": the body (none: a machine), "kind", "side", "go", "speed", "down", "v": flying, "spin", "how", "next"}
var brawl := false                 # they go for each other by themselves
var slow := 1.0
var _dusk := false
var _todo: Array = []              # [when, what] in this shot
var _t := 0.0
var _hidden: Array = []
var _on := false                   # (and whoever comes while it's on)
var _c := Vector2.ZERO             # the middle of the field, and which way they charge
var _d := Vector2.RIGHT


static func finale(l: Node) -> Array:
	return _closed(_made(l), true)


static func ending(l: Node) -> Array:
	return _closed(_made(l), false)


## After its last scene the actors go, and the real people are back for the pictures that follow
static func _closed(s: Node3D, last: bool) -> Array:
	var out: Array = s._finale() if last else s._ending()
	if not out.is_empty():
		out[-1]["then"] = s._rest
	return out


func _rest() -> void:
	clean()
	_on = false
	for n: Variant in _hidden:
		if is_instance_valid(n):
			n.visible = true
	_hidden.clear()


## Where our side is, on the whole: the camera goes along with them
var _mid := Vector2.INF
func _middle() -> Vector2:
	var sum := Vector2.ZERO
	var n := 0
	for a: Dictionary in actors:
		if a["side"] == 0 and a.has("tag"):
			sum += flat(a)
			n += 1
	if n == 0:
		return _c
	var m := sum / n
	_mid = m if _mid == Vector2.INF else _mid.lerp(m, 0.06)
	return _mid


static func _made(l: Node) -> Node3D:
	var s: Node3D = load("res://scripts/show.gd").new()
	s.level = l
	s.town = l.town
	l.town.add_child(s)
	l.cut.done.connect(s._over, CONNECT_ONE_SHOT)
	return s


func _over() -> void:
	if _dusk:
		town.era.set_hour(level.view["hour"], 0.0)
	for n: Variant in _hidden:
		if is_instance_valid(n):
			n.visible = true
	queue_free()


## Everybody who's really there goes out of the picture while this is on
func _hide_others() -> void:
	_on = true
	for n in level.get_children():
		if n is Node3D and n.visible and not n in level._poles:
			_hidden.append(n)
			n.visible = false


# ------------------------------------------------------------------ actors
func add(kind: String, at: Vector2, side: int, o := {}) -> Dictionary:
	var n := Node3D.new()
	var f: Node3D = null
	add_child(n)
	if kind == "robot":
		n.add_child(Machines.make("robot"))
	else:
		f = Folk.new()
		var v := int(o.get("v", actors.size() * 7 + 3))
		f.setup(kind, v, str(o.get("army", ["ru", "de", "eu"][actors.size() % 3])) if kind == "soldier" else "")
		n.add_child(f)
		if o.has("hold"):
			f.hold(o["hold"])
	n.position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
	var a := {"n": n, "f": f, "kind": kind, "side": side, "go": null, "speed": 4.0, "down": false, "v": Vector3.ZERO, "spin": 0.0, "how": o.get("how", "cut"), "next": 0.0, "home": at}
	if o.has("name"):
		var t := Tag.new()
		n.add_child(t)
		t.named([o["name"], o.get("what", ""), o.get("flag", "")])
		t.big = 1.5
		t.position.y = 2.3 if f == null or not f.riding else 3.1
		a["tag"] = t
	if o.has("flag_up"):               # a flag on a pole over the shoulder
		var p: Node3D = level.pole(o["flag_up"])
		p.scale = Vector3.ONE * 0.46
		p.position = Vector3(0.25, 0.25, 0.0)
		p.get_child(1).position.y = 6.2
		n.add_child(p)
	face(a, at + Vector2(o.get("face", _d if side == 0 else -_d)))
	actors.append(a)
	return a


func face(a: Dictionary, to: Vector2) -> void:
	var n: Node3D = a["n"]
	n.rotation.y = atan2(n.position.x - to.x, n.position.z - to.y)


func flat(a: Dictionary) -> Vector2:
	return Vector2(a["n"].position.x, a["n"].position.z)


func go(a: Dictionary, to: Vector2, speed: float) -> void:
	a["go"] = to
	a["speed"] = speed


func at(secs: float, what: Callable) -> void:
	_todo.append([secs, what])


func clean() -> void:
	for a: Dictionary in actors:
		a["n"].queue_free()
	actors.clear()
	_todo.clear()
	_t = 0.0
	brawl = false
	slow = 1.0
	_mid = Vector2.INF


func strike(a: Dictionary) -> void:
	if a["f"] and not a["down"]:
		a["f"].strike(a["how"], 0.5)


## Down with him: how far he flies says how hard it was
func hit(b: Dictionary, dir: Vector2, hard := 1.0, words := false) -> void:
	if b["down"]:
		return
	b["down"] = true
	b["go"] = null
	var n: Node3D = b["n"]
	var way := Vector3(dir.x, 0, dir.y).normalized()
	var heart := n.global_position + Vector3.UP * (2.0 if b["kind"] == "robot" else 1.3)
	if b.has("tag"):
		b["tag"].queue_free()
	if b["f"]:
		b["f"].fall(way)
	if hard > 0.4:
		b["v"] = way * (4.5 + 5.0 * hard) + Vector3.UP * (2.5 + 3.6 * hard)
		b["spin"] = randf_range(3.0, 7.0) * hard
	if words:
		Punch.burst(town, heart, way, b["kind"] == "robot")
		Sfx.at("clang" if b["kind"] == "robot" else "thunk", heart)
		Sfx.at("boom", heart, -8.0)
	else:
		level.puff(heart, Color(0.75, 0.70, 0.62), 8)
		Sfx.at("hit" if b["f"] else "clang", heart, -3.0)
	if b["f"]:
		Sfx.at("hurt", heart, -6.0)


func shoot(a: Dictionary, b: Dictionary, hard := 0.5) -> void:
	if a["down"] or b["down"]:
		return
	face(a, flat(b))
	strike(a)
	var from: Vector3 = a["n"].global_position + Vector3.UP * 1.45 + (b["n"].global_position - a["n"].global_position).normalized() * 0.8
	var to: Vector3 = b["n"].global_position + Vector3.UP * (2.0 if b["kind"] == "robot" else 1.25)
	if a["how"] == "bow":
		Sfx.at("twang", from)
		level._fly(from, to, from.distance_to(to) / 42.0)
	else:
		Sfx.at("rifle" if town.year > 1960 else ("mosin" if town.year > 1900 else "musket"), from, -3.0)
		Shot.fire(town, from, to, {"col": Color(1.0, 0.70, 0.30), "body": true})
	hit(b, flat(b) - flat(a), hard)


func _process(dt: float) -> void:
	if _on:
		_hide_others()
	dt *= slow
	_t += dt
	while not _todo.is_empty() and _todo.any(func(q: Array) -> bool: return q[0] <= _t):
		for q: Array in _todo.duplicate():
			if q[0] <= _t:
				_todo.erase(q)
				q[1].call()
	if brawl:
		_fight()
	for a: Dictionary in actors:
		var n: Node3D = a["n"]
		if a["v"] != Vector3.ZERO:                          # through the air
			n.position += a["v"] * dt
			a["v"] += Vector3.DOWN * 15.0 * dt
			n.rotation.y += float(a["spin"]) * dt
			var low: float = town.floor_at(n.position.x, n.position.z)
			if n.position.y <= low and a["v"].y < 0.0:
				n.position.y = low
				a["v"] = Vector3.ZERO
				if a["kind"] == "robot":
					n.rotation.x = PI * 0.46
					level.puff(n.global_position + Vector3.UP * 0.4, Color(0.35, 0.33, 0.30), 14)
					Machines.burnt(n.get_child(0))              # and it burns where it lies
					if town.fx != null:
						town.fx._exp_air(n.global_position + Vector3.UP * 0.6, 0.8, town.fx._q)
						town.fx.burn(n.global_position + Vector3.UP * 0.3, 1.1, 14.0)
			elif a["kind"] == "robot":
				n.rotation.x = minf(PI * 0.46, n.rotation.x + dt * 2.6)
			continue
		if a["down"]:
			continue
		var pace := 0.0
		if a["go"] != null:
			var p := flat(a)
			var way: Vector2 = a["go"] - p
			if way.length() < 0.15:
				a["go"] = null
			else:
				var s := minf(float(a["speed"]) * dt, way.length())
				p += way.normalized() * s
				n.position = Vector3(p.x, maxf(town.floor_at(p.x, p.y), n.position.y if a.has("fly") else -99.0), p.y)
				n.rotation.y = lerp_angle(n.rotation.y, atan2(-way.x, -way.y), minf(1.0, dt * 9.0))
				pace = a["speed"]
		if a["f"]:
			a["f"].pace = pace * slow
		else:
			Machines.move(n.get_child(0), pace, 0.0, dt)


## Each of ours goes for the nearest of theirs, and theirs go down in front of them
func _fight() -> void:
	for a: Dictionary in actors:
		if a["side"] != 0 or a["down"] or _t < float(a["next"]):
			continue
		var best: Dictionary = {}
		var far := 1e9
		for b: Dictionary in actors:
			if b["side"] == 1 and not b["down"]:
				var d := flat(a).distance_to(flat(b))
				if d < far:
					far = d
					best = b
		if best.is_empty():
			if a["go"] == null and a["f"] and a["f"].state == "":
				a["f"].state = "cheer"
			continue
		var shoots: bool = a["how"] in ["gun", "bow"]
		if far < (9.0 if shoots else 2.2):
			a["next"] = _t + randf_range(0.55, 0.95)
			if shoots:
				shoot(a, best, randf_range(0.3, 0.9))
			else:
				strike(a)
				var dir := flat(best) - flat(a)
				var hard := 1.7 if a["how"] == "punch" else (1.2 if a["f"] and a["f"].riding else randf_range(0.3, 1.0))
				at(_t + 0.16, func() -> void: hit(best, dir, hard, a["how"] == "punch" or best["kind"] == "robot"))
		elif a["go"] == null or randf() < 0.05:
			go(a, flat(best), 9.0 if a["f"] and a["f"].riding else 6.2)


func V(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y) + y, p.y)


func shot(title: String, text: String, secs: float, begin: Callable, cam: Callable) -> Dictionary:
	return {"from": Vector3.ZERO, "to": Vector3.ZERO, "look": Vector3.ZERO, "title": title, "text": text, "secs": secs, "exact": true, "begin": begin, "cam": cam}


func fireworks(o: Vector2, secs: float) -> void:
	var t := 0.4
	while t < secs:
		var p := V(o + Vector2(randf_range(-34, 4), randf_range(-24, 24)), randf_range(17.0, 30.0))
		var c: Color = [Color(1, 1, 1), Color(1.0, 0.16, 0.18), Color(1.0, 0.80, 0.25)][randi() % 3]
		at(t, func() -> void: _rocket(p, c))
		t += randf_range(0.18, 0.5)


func _rocket(p: Vector3, c: Color) -> void:
	var e := CPUParticles3D.new()
	e.emitting = false
	e.one_shot = true
	e.amount = 90
	e.lifetime = 1.7
	e.explosiveness = 1.0
	e.direction = Vector3.UP
	e.spread = 180.0
	e.initial_velocity_min = 8.0
	e.initial_velocity_max = 11.0
	e.damping_min = 3.0
	e.damping_max = 5.0
	e.gravity = Vector3(0, -3.5, 0)
	var b := SphereMesh.new()
	b.radius = 0.14
	b.height = 0.28
	b.radial_segments = 6
	b.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	b.material = m
	e.mesh = b
	add_child(e)
	e.global_position = p
	e.emitting = true
	var l := OmniLight3D.new()                             # and it lights up the houses
	l.light_color = c
	l.omni_range = 45.0
	l.light_energy = 6.0
	add_child(l)
	l.global_position = p
	var t := l.create_tween()
	t.tween_property(l, "light_energy", 0.0, 1.1)
	t.tween_callback(l.queue_free)
	Sfx.at("boom", p, -4.0)
	get_tree().create_timer(2.2).timeout.connect(e.queue_free)


## A line of invaders
func foes(n: int, o: Vector2, wide: float, deep: float, robots := 0) -> Array:
	var out: Array = []
	for i in n:
		var row := i % 3
		var p := o + _d * (deep * (row - 1) * 0.5) + _d.orthogonal() * wide * ((i + 0.5) / n - 0.5) + Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3))
		out.append(add("robot" if i % maxi(1, n / maxi(1, robots)) == 1 and robots > 0 else "soldier", p, 1))
	return out


# ------------------------------------------------------------------ 2032: the ending
func _finale() -> Array:
	_c = FIELD
	var out: Array = []
	var side := _d.orthogonal()                             # (north or south of the way they charge)
	out.append(shot("Racibórz, 15 August 2032", "They came with tanks, with robots, with drones. They had thought of everything. They hadn't thought of who lives here.", 8.5, func() -> void:
		_hide_others()
		clean()
		var l := foes(26, _c + _d * 13.0, 24.0, 6.0, 5)
		for a: Dictionary in l:
			go(a, flat(a) - _d * 9.0, 1.15)
		var i := 0
		for h: Array in HEROES:                            # (they're made now, so that nothing stops for them later)
			add(h[2], _c - _d * 15.0 + side * (i - 4.5) * 2.0, 0, {"v": 11 + i * 3, "how": h[4]})
			i += 1
		, func(k: float) -> Array: return [V(_c - _d * lerpf(26, 19, k), lerpf(15.0, 3.6, k)), V(_c + _d * 6.0, 1.5)]))
	for i in HEROES.size():
		out.append(_hero(HEROES[i], i))
	out.append_array(_pope())
	out.append(_four())
	out.append(_leader(["Hakeem Al-Marylandi", "President of the United States", "leader", "us", "gun"], "His wife Halina comes from Tarnów. She told him not to come home until it was done.", _rapid))
	out.append(_leader(["Dominik Tarczyński", "Prime Minister of the United Kingdom", "pmuk", "gb", "cut"], "He came with a sabre. In London they'd asked him to bring an umbrella.", _sabre))
	out.append(_leader(["Yoshi Nakasone", "Prime Minister of Japan", "pmjp", "jp", "cut"], "He draws his sword only once. One breath, one step, one line, and ten of them fall.", _one_line))
	out.append(_leader(["Karol Nawrocki", "President of Poland", "hero", "pl", "punch"], "And then our own President came down out of the sky, with nothing but his fists.", _from_above))
	out.append(_all_together())
	out.append(_victory())
	return out


func _hero(h: Array, i: int) -> Dictionary:
	var flip := 1.0 if i % 2 == 0 else -1.0                # (from one side, then from the other)
	var side := _d.orthogonal() * flip
	return shot("%s, %s" % [Tag.Words.of(h[0]), h[1]], h[5], 4.4, func() -> void:
		clean()
		var far: bool = h[4] in ["gun", "bow"]
		var a := add(h[2], _c - _d * (6.0 if far else 9.0), 0, {"v": 11 + i * 3, "how": h[4], "name": h[0], "what": h[1], "flag": h[3]})
		if h[0] == "Zosia":
			a["f"].hold("szabla")
		var l: Array = []
		for k in 4:
			l.append(add("robot" if k == 3 and i % 2 == 1 else "soldier", _c + _d * (k * 1.5 + (2.0 if far else -0.4)) + side * (0.9 * (k % 2) - 0.45), 1, {"army": ["ru", "de", "eu"][(i + k) % 3]}))
			go(l[k], flat(l[k]) - _d * 1.2, 1.5)
		if far:
			for k in 4:
				at(0.7 + 0.75 * k, func() -> void: shoot(a, l[k], 0.55 + 0.15 * k))
		else:
			go(a, _c + _d * 3.2, 5.0)
			for k in 4:
				at(1.35 + 0.42 * k, func() -> void: strike(a))
				at(1.50 + 0.42 * k, func() -> void: hit(l[k], _d + side * randf_range(-0.7, 0.7), 0.7 + 0.25 * k, k == 3 or h[4] == "punch"))
		, func(k: float) -> Array:                         # in front of them and to one side, going along
			var p := flat(actors[0]) if actors.size() > 0 else _c
			return [V(p + _d * lerpf(2.1, 0.4, k) + side * lerpf(2.5, 4.3, smoothstep(0.2, 0.8, k)), lerpf(1.45, 1.25, k)), V(p + _d * lerpf(0.1, 1.5, smoothstep(0.2, 0.7, k)), 1.62)])


func _pope() -> Array:
	var from := Vector2(0.5, 97)
	var line := Vector2(1, 62)
	var up := Vector2(0, -1)
	var pope: Array = [null]
	var them: Array = []
	var crowd := func(at_: Vector2) -> void:
		clean()
		them.clear()
		pope[0] = add("pope", at_, 0, {"name": "John Paul II", "flag": "va", "face": up})
		pope[0]["f"].state = "talk"
		for i in 54:
			var p := at_ - up * (3.0 + 1.5 * int(i / 6.0)) + Vector2((i % 6 - 2.5) * 2.1 + 0.6 * sin(i * 3.7), 0.5 * sin(i * 1.9))
			var o := {"face": up, "v": i * 5 + 1}
			if i % 5 == 2:
				o["flag_up"] = "pl" if i % 2 == 0 else "va"
			add(["today", "today_w", "priest", "today", "woman", "striker"][i % 6] if i > 5 else ["today_w", "priest", "today", "today_w", "priest", "today"][i], p, 0, o)
		for i in 15:
			them.append(add("robot" if i % 5 == 2 else "soldier", line + Vector2((i - 7) * 1.35, 0.4 * (i % 2)), 1, {"face": -up}))
	return [
		shot("John Paul II", "He said it in Warsaw in 1979, and the whole country heard: let the Spirit come down and renew the face of the land. This land.", 11.0, func() -> void:
			crowd.call(from)
			for a: Dictionary in actors:
				if a["side"] == 0:
					go(a, flat(a) + up * 24.0, 1.9)
			, func(k: float) -> Array: return [V(from + up * (lerpf(3.4, 7.0, k) + 20.9 * k) + Vector2(lerpf(-1.6, 1.8, k), 0), lerpf(1.5, 2.5, k)), V(from + up * 20.9 * k, 1.7)]),
		shot("\"Do not be afraid\"", "He doesn't lift a hand. He just keeps walking, and behind him there are more and more of them.", 10.5, func() -> void:
			crowd.call(line - up * 17.0)
			for a: Dictionary in actors:
				if a["side"] == 0:
					go(a, flat(a) + up * 26.0, 2.6)
			for i in them.size():
				var b: Dictionary = them[i]
				at(2.2 + 0.28 * absi(i - 7), func() -> void:
					if b["f"]:                            # they put their rifles down, and go home
						b["f"].hold("")
						Sfx.at("thunk", b["n"].global_position)
						go(b, flat(b) + Vector2(signf(i - 7.4) * 7.0, -26.0), 5.2)
					else:                                 # and the robots have nobody to tell them what to do
						b["down"] = true
						level.puff(b["n"].global_position + Vector3.UP * 2.0, Color(0.3, 0.3, 0.32), 16)
						Sfx.at("clang", b["n"].global_position)
						b["n"].create_tween().tween_property(b["n"], "rotation:x", PI * 0.46, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT))
			at(5.0, func() -> void:
				Sfx.near("cheer")
				for a: Dictionary in actors:
					if a["side"] == 0 and a != pope[0] and a["f"] and randf() < 0.6:
						a["f"].state = "cheer")
			, func(k: float) -> Array: return [V(line + up * lerpf(5.0, 12.0, k) + Vector2(lerpf(5.0, 1.5, k), 0), lerpf(2.0, 4.6, k)), V(line - up * lerpf(6.0, -1.0, k), 1.5)]),
	]


## The four of them, side by side, before each has his turn (asked, 1 January 2027: "the cut scenes of the leaders at the end are unclear"): who they are, and that they came themselves
func _four() -> Dictionary:
	var across := _d.orthogonal()
	return shot("They came themselves", "Four of them came in person: the President of the United States, the Prime Minister of the United Kingdom, the Prime Minister of Japan, and our own President. Their generals had told them to stay at home.", 13.0, func() -> void:
		clean()
		var i := 0
		for h: Array in [["leader", "Hakeem Al-Marylandi", "President of the United States", "us", "gun"], ["pmuk", "Dominik Tarczyński", "Prime Minister of the United Kingdom", "gb", "cut"], ["pmjp", "Yoshi Nakasone", "Prime Minister of Japan", "jp", "cut"], ["hero", "Karol Nawrocki", "President of Poland", "pl", "punch"]]:
			var a := add(h[0], _c - _d * 14.0 + across * (i - 1.5) * 2.5, 0, {"v": 3, "how": h[4], "name": h[1], "what": h[2], "flag": h[3]})
			if h[0] in ["pmuk", "pmjp"]:
				a["f"].hold("szabla" if h[0] == "pmuk" else "koncerz")
			a["tag"].big = 1.25
			go(a, flat(a) + _d * 13.0, 1.0)
			i += 1
		for k in 14:                                      # and their people behind them
			var b := add("ally" if k % 2 == 0 else "trooper", _c - _d * (19.0 + 1.6 * int(k / 7.0)) + across * (k % 7 - 3.0) * 1.9, 0, {"v": k})
			go(b, flat(b) + _d * 13.0, 1.0)
		, func(k: float) -> Array:                         # along the four faces, and then all of them together
			var p := _c - _d * (14.0 - 13.0 * k)
			var e := smoothstep(0.0, 0.72, k)
			var out_ := smoothstep(0.66, 0.95, k)
			var x := lerpf(-3.75, 3.75, e) * (1.0 - out_)
			return [V(p + _d * lerpf(3.1, 6.4, out_) + across * x, lerpf(1.6, 1.9, out_)), V(p + across * x, lerpf(1.72, 1.55, out_))])


## One of the leaders of 2032 and what they do to a crowd of invaders
func _leader(h: Array, text: String, how: Callable) -> Dictionary:
	var side := -_d.orthogonal()
	var what: String = Tag.Words.of(h[1])
	if what != h[1]:                                       # (in Polish it isn't a capital after a comma)
		what = what[0].to_lower() + what.substr(1)
	return shot("%s, %s" % [Tag.Words.of(h[0]), what], text, 8.5 if h[2] != "hero" else 10.5, func() -> void:          # (asked: it wasn't clear who they were)
		clean()
		var a := add(h[2], _c - _d * 7.0, 0, {"v": 3, "how": h[4], "name": h[0], "what": h[1], "flag": h[3]})
		how.call(a)
		, func(k: float) -> Array:
			var p := flat(actors[0]) if actors.size() > 0 else _c
			var y: float = actors[0]["n"].position.y - town.floor_at(p.x, p.y) if actors.size() > 0 else 0.0
			if h[2] == "pmjp" and k > 0.27:                # he stands with his back to them, and behind him they fall
				return [V(p + _d * lerpf(3.0, 4.2, k) + side * 1.3, 1.45), V(p - _d * 1.5, 1.5)]
			return [V(p + _d * lerpf(2.2, -0.6, smoothstep(0.1, 0.7, k)) + side * lerpf(2.9, 5.2, smoothstep(0.1, 0.6, k)), lerpf(1.3, 1.9, k)), V(p + _d * lerpf(0.0, 1.6, smoothstep(0.1, 0.6, k)), 1.62 + y)])


func _rapid(a: Dictionary) -> void:
	var l := foes(13, _c + _d * 4.0, 9.0, 5.0, 3)
	for b: Dictionary in l:
		go(b, flat(b) - _d * 5.0, 1.9)
	go(a, _c - _d * 4.6, 1.2)
	for i in l.size():
		at(1.0 + 0.42 * i, func() -> void: shoot(a, l[i], 0.5 + 0.09 * i))


func _sabre(a: Dictionary) -> void:
	a["f"].hold("szabla")
	var l: Array = []
	for i in 9:
		l.append(add("robot" if i in [4, 8] else "soldier", _c + _d * (i * 1.5 - 4.0) + _d.orthogonal() * (0.9 if i % 2 == 0 else -0.9), 1))
	go(a, _c + _d * 9.5, 2.9)
	for i in l.size():
		at(0.75 + 0.54 * i, func() -> void: strike(a))
		at(0.92 + 0.54 * i, func() -> void: hit(l[i], _d * 0.5 + _d.orthogonal() * (1.0 if i % 2 == 0 else -1.0), 0.8 + 0.1 * i, l[i]["kind"] == "robot"))


## He's through them before they've seen him; and then they fall
func _one_line(a: Dictionary) -> void:
	a["f"].hold("koncerz")
	var l: Array = []
	for i in 10:
		l.append(add("robot" if i == 9 else "soldier", _c + _d * (i * 1.0 - 4.0) + _d.orthogonal() * (0.8 if i % 2 == 0 else -0.8), 1))
	at(1.6, func() -> void:
		strike(a)
		Sfx.at("swing", a["n"].global_position, 4.0)
		go(a, _c + _d * 7.6, 30.0))
	at(2.3, func() -> void: face(a, flat(a) + _d))
	for i in l.size():
		at(4.0 + 0.07 * i, func() -> void: hit(l[i], _d.orthogonal() * (1.0 if i % 2 == 0 else -1.0), 0.75, i == 9))


## Down out of the sky on white wings, and every blow sends somebody over the roofs
func _from_above(a: Dictionary) -> void:
	var l: Array = []
	for i in 11:
		l.append(add("robot" if i % 3 == 0 else "soldier", _c + _d * (i * 1.35 - 3.6) + _d.orthogonal() * (0.8 if i % 2 == 0 else -0.8), 1))
	var n: Node3D = a["n"]
	var ground := n.position.y
	n.position.y = ground + 15.0
	a["fly"] = true
	var t := n.create_tween()
	t.tween_property(n, "position:y", ground, 1.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	go(a, _c - _d * 4.9, 1.25)
	at(1.75, func() -> void:
		Punch.burst(town, n.global_position + Vector3.UP * 0.4, Vector3.UP, true)
		Sfx.at("blast", n.global_position)
		go(a, _c + _d * 9.6, 2.35))
	for i in l.size():
		at(2.35 + 0.56 * i, func() -> void: strike(a))
		at(2.52 + 0.56 * i, func() -> void:
			hit(l[i], _d + _d.orthogonal() * (0.8 if i % 2 == 0 else -0.8), 1.5 + 0.12 * i, true)
			slow = 0.45 if i in [0, 6, 10] else 1.0)
		at(2.70 + 0.56 * i, func() -> void: slow = 1.0)


func _all_together() -> Dictionary:
	return shot("All of them", "Eight hundred years, on one square, all at once.", 14.0, func() -> void:
		clean()
		foes(27, _c + _d * 9.0, 25.0, 9.0, 6)
		_ours(-17.0, 0.0)
		brawl = true
		Sfx.near("horn")
		at(2.6, func() -> void: slow = 0.4)
		at(3.5, func() -> void: slow = 1.0)
		at(8.0, func() -> void: Sfx.near("cheer", 2.0))
		, func(k: float) -> Array:
			var a := lerpf(2.7, 0.7, k)
			return [V(_middle() + _d.rotated(a) * lerpf(8.5, 13.0, k), lerpf(1.5, 6.0, smoothstep(0.4, 1.0, k))), V(_middle() + _d * 2.0, 1.5)])


## Everybody on our side: the heroes and the leaders by name, the hussars, the townspeople
func _ours(back: float, cheer: float) -> void:
	var side := _d.orthogonal()
	var all: Array = []
	for h: Array in HEROES:
		all.append([h[2], h[0], h[1], h[3], h[4]])
	for h: Array in [["leader", "Hakeem Al-Marylandi", "President of the United States", "us", "gun"], ["pmuk", "Dominik Tarczyński", "Prime Minister of the United Kingdom", "gb", "cut"],
			["hero", "Karol Nawrocki", "President of Poland", "pl", "punch"], ["pmjp", "Yoshi Nakasone", "Prime Minister of Japan", "jp", "cut"]]:
		all.insert(3 + 2 * (all.size() - HEROES.size()), h)
	for i in all.size():
		var q: Array = all[i]
		var o := {"v": 11 + i * 3, "how": q[4], "name": q[1], "what": q[2] if cheer > 0.0 else "", "flag": q[3]}
		if q[0] in ["pmuk", "pmjp"]:
			o["hold"] = "szabla" if q[0] == "pmuk" else "koncerz"
		add(q[0], _c + _d * (back + 1.6 * (i % 2)) + side * (i - (all.size() - 1) * 0.5) * 1.75, 0, o)
	for i in 5:
		add("hussar", _c + _d * (back - 4.0) + side * (i - 2.0) * 5.0, 0, {"how": "stab", "v": i})
	for i in 16:
		var o := {"how": "cut", "v": i * 3}
		if i % 4 == 1:
			o["flag_up"] = "pl"
		add(["today", "today_w"][i % 2], _c + _d * (back - 7.0 - (i % 2)) + side * (i - 7.5) * 1.5, 0, o)


func _victory() -> Dictionary:
	return shot("Racibórz is free", "Lasota, Bartosz, the King, Bartek, Cécile, Jan, Wojciech, Zosia, Grzegorz, the captain. And you.", 17.0, func() -> void:
		clean()
		town.era.set_hour("dusk", 0.0)                       # (evening: for the fireworks)
		_dusk = true
		_ours(0.0, 1.0)
		var p := add("pope", _c + _d * 1.0 + _d.orthogonal() * 1.75, 0, {"name": "John Paul II", "flag": "va"})
		p["f"].state = "talk"
		for a: Dictionary in actors:
			if a["f"] and a != p and not a["f"].riding:
				a["f"].state = "cheer"
		fireworks(_c, 16.5)
		Sfx.near("triumph")                                   # a whole town shouting, every bell in it, and a salute
		Sfx.near("peal")
		for i in 3:
			at(3.0 + 2.8 * i, func() -> void: Sfx.at("cannon", V(_c + _d * 60.0 + Vector2(40.0 - 40.0 * i, 0), 4.0), 4.0))
		at(9.5, func() -> void: Sfx.near("chant", 2.0))
		, func(k: float) -> Array:
			if k < 0.55:                                  # along the row, face by face
				var j := smoothstep(0.0, 1.0, k / 0.55)
				var p := _c + _d.orthogonal() * lerpf(-11.0, 11.0, j)
				return [V(p + _d * 4.4, 1.7), V(p, 1.75)]
			var j := smoothstep(0.0, 1.0, (k - 0.55) / 0.45)   # and up over everybody, with the sky full
			for a: Dictionary in actors:                   # (the names would lie on top of each other from out here)
				if a.has("tag"):
					a["tag"].big = lerpf(1.5, 0.55, j)
			return [V(_c + _d * lerpf(8.0, 19.0, j) + _d.orthogonal() * lerpf(11.0, 0.0, j), lerpf(1.9, 4.2, j)), V(_c + _d.orthogonal() * lerpf(6.0, 0.0, j), lerpf(1.7, 6.0, j))])


# ------------------------------------------------------------------ the end of every other level
func _ending() -> Array:
	var out: Array = []
	if not _find_field():
		return out
	var who: Array = []                                    # everybody whose story it was, once each
	for s: Variant in (Cast.OF.get(level.NAME, {}) as Dictionary):
		for q: Array in Cast.OF[level.NAME][s]:
			if not who.any(func(w: Array) -> bool: return w[0] == q[0]):
				who.append(q)
	if who.is_empty():
		return out
	var began := false
	if SIDES.has(level.NAME) and not level.NAME in QUIET_ENDS:
		var ours: Array = SIDES[level.NAME][0]
		var theirs: Array = SIDES[level.NAME][1]
		began = true
		out.append(shot("The last charge", "They'll tell it for a hundred years, and every year there'll be a few more of them in it.", 12.0, func() -> void:
			_hide_others()
			clean()
			for i in 18:
				add(theirs[i % theirs.size()], _c + _d * (4.0 + 1.6 * (i % 3)) + _d.orthogonal() * ((i + 0.5) / 18.0 - 0.5) * 9.0, 1, {"v": i * 3})
			for i in mini(who.size(), 5):
				add(who[i][2], _c - _d * 7.0 + _d.orthogonal() * (i - (mini(who.size(), 5) - 1) * 0.5) * 2.0, 0, {"name": who[i][0], "flag": who[i][3], "how": _way(who[i][2]), "v": 7 + absi(hash(who[i][0])) % 90})
			for i in 9:
				add(ours[i % ours.size()], _c - _d * (9.0 + 1.4 * (i % 2)) + _d.orthogonal() * (i - 4.0) * 1.1, 0, {"how": _way(ours[i % ours.size()]), "v": i * 7 + 2})
			brawl = true
			Sfx.near("horn")
			at(0.7, func() -> void: Sfx.near("cheer", -2.0))
			if town.year < 1300:                                # (over their heads)
				at(0.4, func() -> void: Sfx.at("arrows", V(_c, 5.0), 6.0))
			elif town.year < 1900:
				for i in 3:
					at(0.9 + 2.3 * i, func() -> void: Sfx.at("cannon", V(_c + _d * 70.0 + _d.orthogonal() * (i - 1.0) * 40.0, 3.0), 3.0))
			at(1.9, func() -> void: slow = 0.4)
			at(2.7, func() -> void: slow = 1.0)
			, func(k: float) -> Array:
				var a := lerpf(2.5, 0.9, k)
				return [V(_middle() + _d.rotated(a) * lerpf(6.5, 9.0, k), lerpf(1.5, 4.0, k)), V(_middle() + _d * 1.5, 1.45)]))
	var names := ", ".join(who.map(func(q: Array) -> String: return Tag.Words.of(q[0])))
	out.append(shot("Whose story it was", names + ".", 6.0 + 1.6 * who.size(), func() -> void:
		if not began:
			_hide_others()
		clean()
		for i in who.size():
			var a := add(who[i][2], _c + _d.orthogonal() * (i - (who.size() - 1) * 0.5) * 1.7, 0, {"name": who[i][0], "what": who[i][1], "flag": who[i][3], "v": 7 + absi(hash(who[i][0])) % 90})
			at(1.0 + 1.2 * i, func() -> void: a["f"].state = "cheer" if a["kind"] != "priest" and level.NAME != "1943" else "talk")
		if not level.NAME in ["1943", "1981"]:
			for i in 12:
				var f := add(["man", "woman"][i % 2] if town.year < 1950 else ["today", "today_w"][i % 2], _c - _d * (2.2 + 1.3 * (i % 2)) + _d.orthogonal() * (i - 5.5) * 0.95, 0, {"v": i * 5})
				f["f"].state = "cheer"
			if level.NAME in ["1648", "1683", "1794", "haiti", "1920", "1921", "1945", "1983", "fall", "1241"]:          # (won: not a band of monsters seen off)
				Sfx.near("triumph", -3.0)
			else:
				Sfx.near("cheer")
		if not level.NAME in ["1981", "haiti", "grom"]:         # the town's bells, softly where people are to be remembered
			Sfx.near("peal", -9.0 if level.NAME == "1943" else -3.0)
		, func(k: float) -> Array:
			var w := (who.size() - 1) * 0.85
			var p := _c + _d.orthogonal() * lerpf(-w, w, smoothstep(0.0, 1.0, k))
			return [V(p + _d * lerpf(4.0, 5.2, k), 1.7), V(p, 1.65)]))
	return out


func _way(kind: String) -> String:
	if kind == "bowman":
		return "bow"
	if kind in ["hajduk", "trooper", "today", "polonais", "legion", "insurgent", "partisan"]:
		return "gun"
	return "stab" if kind in ["hussar", "guard"] else "cut"


## Somewhere open near the feast, long enough to charge across
func _find_field() -> bool:
	var o: Vector3 = level._cast_at("end")
	var best := -1.0
	for r: float in [0.0, 9.0, 18.0, 27.0, 38.0]:
		for i in (1 if r == 0.0 else 8):
			var c := Vector2(o.x, o.z) + Vector2(r, 0).rotated(TAU * i / 8.0)
			for j in 8:
				var d := Vector2.RIGHT.rotated(PI * j / 4.0)
				var free := 0
				for x in range(-10, 11, 2):
					for y in range(-4, 5, 2):
						var p := c + d * x + d.orthogonal() * y
						free += int(level.paths.open(Vector3(p.x, 0, p.y)))
				var q := free / 55.0 - r * 0.004
				if q > best:
					best = q
					_c = c
					_d = d
	return best > 0.72
