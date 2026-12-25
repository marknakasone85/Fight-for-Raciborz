extends "res://scripts/level.gd"
## Phase 9, 2032: the last Polish pocket (asked). Poland is divided again and Racibórz is one of the last pockets still Polish.
## Three stages: the camp north of the castle in winter (free the people held there); the machines at the castle, where the
## President of Poland, Karol Nawrocki, comes down on wings and fights beside you; and the counter-attack in summer with the Americans,
## the British and the Japanese, over the bridge to the bombed Rynek. Then 15 August, the town rebuilt, and what Poles gave
## the world. The leaders are the owner's (STORY.md): real public figures named with the owner's OK (22 December 2026), made-up ones otherwise.

const WarTown := preload("res://scripts/war_town.gd")
const AREA := Rect2(-150, -700, 620, 860)
const YARD := Vector2(60, -405)
const CAMP := Vector2(300, -600)
const CAMP_W := 100.0
const CAMP_D := 80.0
const BOSACKA := Vector2(430, -395)
const RYNEK := Vector2(2, 30)
const RUINS := [[Vector2(-28, 8), 14.0], [Vector2(36, 52), 12.0], [Vector2(-60, -20), 13.0], [Vector2(70, -110), 11.0], [Vector2(-140, -70), 12.0], [Vector2(20, -60), 15.0]]
const WALL := Vector2(104, -478)                   # their wall across ul. Zamkowa

var _gate_leaves: Array = []
var _open := false
var _hero := 0
var _wall: Node3D
var _wall_down := false
var _wall_body: StaticBody3D
var _gate_body: StaticBody3D
const WALL_CELLS := [[99.0, -478.0, 1.2], [101.5, -478.0, 1.2], [104.0, -478.0, 1.2], [106.5, -478.0, 1.2], [109.0, -478.0, 1.2]]


func _init() -> void:
	NAME = "pocket"
	STAGES = ["", "The camp", "The machines", "The counter-attack"]
	SUBTITLES = ["", "Racibórz, January 2032: one of the last Polish pockets", "February: they come for the castle", "August: the town comes back"]
	HOURS = ["day", "day", "dusk", "day"]
	SEASONS = ["winter", "winter", "winter", "summer"]
	SPAWN_STAGE = 3
	START_GOLD = 30
	FOOD_HINT = "the castle kitchen has pierogi"
	CARRY_STAGES = []
	ARMIES = {1: ["eu", "de"], 2: ["de", "ru"], 3: ["eu", "de", "ru"]}
	START_KIT = {"arms": [], "hat": true, "shield": false, "mail": false, "food": {"pierogi": 2}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 4, "ruskie, with potato and cheese: +45 food, +35 health"], "bigos": ["Bigos", 5, "hunter's stew: +50 food, +30 health"],
		"tea": ["Tea with lemon", 2, "+8 food, +10 health, warm hands"], "aid": ["First-aid kit", 10, "+80 health, no food"],
		"hat": ["Helmet", 20, "14% less harm"], "mail": ["Plate vest", 40, "38% less harm"], "shield": ["Police riot shield", 25, "hold the right button behind it"],
		"komar": ["RPG-76 Komar", 45, "rockets: for robots and armoured cars"],
		"fence": ["Barbed wire", 12, "3 m of wire on stakes (G): nobody walks through"], "pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"pierogi": [45.0, 35.0], "bigos": [50.0, 30.0], "tea": [8.0, 10.0], "aid": [0.0, 80.0]}
	TRAPS = ["fence", "pitch"]
	SHOPS = {
		"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "Pierogi. There are always pierogi. That's what we're fighting for.", "goods": ["pierogi", "bigos", "tea", "aid"], "from": 1, "to": 3},
		"armoury": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["trooper", 63.2, -389.6, 8.0], "say": "Everything that doesn't need a network. Wire, petrol, and the old things off the wall.", "goods": ["komar", "mail", "shield", "fence", "pitch"], "from": 1, "to": 3},
	}
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(-200, 260, -900), "to": V.call(0, 200, -600), "look": V.call(80, 10, -420), "secs": 9.0, "title": "2032",
			"text": "Poland has been divided again. A treaty, a temporary administration, and one morning the lights, the phones and the money were switched off from far away. Racibórz is one of the last pockets still Polish."},
			{"from": V.call(420, 60, -520), "to": V.call(360, 35, -560), "look": V.call(300, 2, -600), "secs": 8.0, "title": "The camp",
			"text": "On the north bank, past ul. Bosacka, they've put up wire. The people they took from the villages are in there. The castle can see it from its windows."}],
		2: [{"who": "hero", "from": V.call(180, 90, -300), "to": V.call(140, 40, -380), "look": V.call(100, 12, -420), "secs": 8.0, "title": "Karol Nawrocki, President of Poland",
			"text": "He came down out of the sky over the castle, on white wings, in a dark suit and the white and red sash. He doesn't carry a gun. He doesn't need one."},
			{"from": V.call(500, 40, -330), "to": V.call(400, 25, -380), "look": V.call(250, 5, -400), "secs": 7.0, "title": "The machines",
			"text": "Drones by the hundred, and things that walk. Very few soldiers. What beats them is what doesn't need a network: stone walls, bells, bread, and the old weapons on the castle wall."}],
		3: [{"from": V.call(-200, 120, 200), "to": V.call(-60, 70, 80), "look": V.call(10, 15, 20), "secs": 9.0, "title": "Summer",
			"text": "All winter the town burned. In the summer the counter-attack comes, and this time Racibórz isn't alone."},
			{"from": V.call(120, 40, -330), "to": V.call(100, 22, -380), "look": V.call(70, 8, -410), "secs": 9.0, "who": "leader", "title": "The Americans",
			"text": "The President of the United States, Hakeem Al-Marylandi, leads his soldiers himself. He's a devout Muslim, and his wife Halina is Polish: he learnt the anthem from her and the pierogi from her mother. About nine million Americans have Polish roots, and Chicago is one of the biggest Polish cities in the world."},
			{"who": "pmuk", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 8.0, "title": "The British",
			"text": "The British Prime Minister, Dominik Tarczyński, has come with his soldiers. In England Polish is the most spoken language after English, and Britain remembers the Polish pilots of 303 Squadron."},
			{"who": "pmjp", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 7.0, "title": "The Japanese",
			"text": "Japan's Prime Minister, Yoshi Nakasone, brings weapons, soldiers and doctors."},
			{"who": "hero", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 6.0, "title": "And our own",
			"text": "Karol Nawrocki has rolled his sleeves up. Their robots have a big plate on the chest. It makes a good target."}],
		"end": [{"from": V.call(-120, 70, -60), "to": V.call(-40, 40, 10), "look": V.call(0, 12, 35), "secs": 8.0, "title": "15 August",
			"text": "The Assumption, and the day of the 1920 miracle. The houses that burned are going up again, as they always have here. The young ones set the long table themselves."},
			{"from": V.call(40, 150, 250), "to": V.call(10, 120, 120), "look": V.call(0, 20, 0), "secs": 9.0, "title": "Poles in the world",
			"text": "Copernicus put the Sun in the middle. Maria Skłodowska-Curie won two Nobel prizes. Łukasiewicz lit the first paraffin lamp. Funk found vitamins. Modrzejewski bridged American rivers. Rejewski's team broke the Enigma."},
			{"from": V.call(10, 120, 120), "to": V.call(-30, 90, 60), "look": V.call(0, 20, 0), "secs": 9.0, "title": "And more",
			"text": "Chopin. Banach. Pilecki, who went into Auschwitz on purpose. Irena Sendler, who carried children out of the ghetto. John Paul II. Solidarity. And Eichendorff, the poet, born just down the road at Łubowice."},
			{"from": V.call(-30, 90, 60), "to": V.call(-10, 60, 50), "look": V.call(0, 12, 35), "secs": 8.0, "title": "Racibórz",
			"text": "A small town in a good country."}],
	}


# ------------------------------------------------------------------ setting up
func _paths() -> void:
	paths.setup(town, [], AREA, 2.0)
	paths.inside_of = func(_p: Vector3) -> bool: return false
	paths.add(town.era.opens, false)
	var more: Array = town.era.blocks.duplicate()
	var street := town.get_node_or_null("Street")
	if street:
		for p: Dictionary in street.parked:
			var tr: Transform3D = p["t"]
			if AREA.has_point(Vector2(tr.origin.x, tr.origin.z)):
				for e: float in [-1.2, 1.2]:
					var q := tr.origin + tr.basis.z * e
					more.append([q.x, q.z, 1.0])
	paths.add(more, true)
	paths.add(town.era.camp_gate, true)
	paths.way = []


func inside(_p: Vector3) -> bool:
	return false


func _level_ready() -> void:
	for c: Node3D in town.era.charges:
		c.visible = false
	town.era.raise_flag()
	_gate_leaves = town.era.camp(CAMP, CAMP_W, CAMP_D)
	_wall = Node3D.new()                                  # their wall of concrete blocks across ul. Zamkowa
	for i in 6:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.9, 2.6, 0.9)
		bm.material = town._paintbox(Color(0.55, 0.55, 0.53))
		mi.mesh = bm
		mi.position = Vector3(-5.0 + i * 2.0, 1.3, 0)
		_wall.add_child(mi)
	_wall.position = Vector3(WALL.x, town.floor_at(WALL.x, WALL.y), WALL.y)
	add_child(_wall)
	_wall.visible = false
	_wall_body = _solid(Vector3(12.0, 2.6, 1.0), _wall.position + Vector3(0, 1.3, 0))          # (solid while it stands)
	_gate_body = _solid(Vector3(6.0, 2.4, 0.5), Vector3(CAMP.x, town.floor_at(CAMP.x, CAMP.y + CAMP_D * 0.5) + 1.2, CAMP.y + CAMP_D * 0.5))


func _solid(size: Vector3, at: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	b.add_child(cs)
	add_child(b)
	b.global_position = at
	b.collision_layer = 0
	return b


## The paths are made before the camp: put its fence in now (the level's _ready runs _paths, then this)
func _fence() -> void:
	paths.add(town.era.blocks, true)
	paths.add(town.era.camp_gate, not _open)
	_rejoin()


func _rejoin() -> void:
	paths.finish()
	paths.join()


func _late(_id: int, mine: Dictionary) -> void:
	for id: String in ["grot", "ukm", "hunting", "szabla"]:
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)


func _stage_start(s: int) -> void:
	_open = false                                          # (a stage begun again begins clean)
	_wall_down = false
	paths.add(WALL_CELLS, false)
	_fence()
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		_give(k, mine, -1)
	_saved = 0
	_show({"open": 0, "wall": 0, "ruins": s >= 3, "rebuilt": false})


func _stage(s: int) -> void:
	match s:
		1:
			for i in 8:                                    # the guards, round the wire
				var a := TAU * i / 8.0
				var at := CAMP + Vector2(cos(a) * (CAMP_W * 0.5 + 6.0), sin(a) * (CAMP_D * 0.5 + 6.0))
				var f := _spawn("soldier", at, 1.0)
				f.hunt = false
				f.post = f.global_position
			var r := _spawn("robot", CAMP + Vector2(0, CAMP_D * 0.5 + 8.0), 0.5)
			r.hunt = false
			r.post = r.global_position
			for i in 2:
				var d := _spawn("drone", CAMP + Vector2(-30 + 60 * i, 0), 1.0)
				d.hunt = false
				d.post = d.global_position
			for i in 16:                                    # the people inside
				var f := _spawn("man" if i % 2 == 0 else "woman", CAMP + Vector2(randf_range(-30, 30), randf_range(-25, 25)), 0.5)
				f.post = f.global_position
			_everyone("Captain Sowa", "They've got four hundred of ours behind that wire, and they think we're too scared to come out. Bring them home.")
		2:
			for q: Vector2 in [Vector2(118, -405), Vector2(118, -430), Vector2(90, -380)]:
				_spawn("trooper", q, 0.5).post = Vector3(q.x, 0, q.y)
			var h := _spawn("hero", Vector2(110, -417), 0.5)
			_hero = h.id
			_everyone("President Karol Nawrocki", "I'm told this is the last castle. Then this is where we stop running.")
		3:
			_show({"ruins": true})
			var i_ := 0                                    # the four of them in a row, so that you can see who's come (asked)
			for k: String in ["leader", "hero", "pmuk", "pmjp"]:
				var l := _spawn(k, YARD + Vector2(13.0, -6.0 + i_ * 3.4), 0.05)
				l.yaw = PI * 0.5
				l.post = l.global_position
				l.hunt = k != "hero"
				if k == "hero":
					_hero = l.id
				i_ += 1
			for i in 12:
				_spawn("ally", YARD + Vector2(randf_range(17, 26), randf_range(-11, 11)), 1.0).yaw = PI * 0.5
			_everyone("The President of the United States", "Mr President. We'd have been here sooner, but the pierogi line at O'Hare was very long.")
			_everyone("The President of the United States", "My wife's family is from Tarnów. She told me: go and help them, or sleep in the Oval Office. I would have come anyway. I love this country.")
			_everyone("A letter, in with the American flour", "From Cazale, in Haiti. \"Our great-great-grandfather was one of yours. He did what was right when it was hard. We hear it's your turn. Here is some flour. Save us some soup.\"")
			_everyone("Prime Minister Dominik Tarczyński", "London is with Racibórz. Our lads are on the bridge, and half of them have a Polish grandmother.")


func _home() -> Vector3:
	var s: int = view["stage"]
	var at: Vector2 = YARD
	if s == 1 and _open:
		at = CAMP + Vector2(0, CAMP_D * 0.5 + 10.0)
	elif s == 3 and _step >= 2:
		at = Vector2(150, -230)
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _stable(_s: int) -> void:
	pass


# ------------------------------------------------------------------ F
func _offer(p: Vector2) -> Array:
	if int(view["stage"]) == 1 and int(view.get("open", 0)) == 0 and int(view.get("clear", 0)) == 1 and p.distance_to(CAMP + Vector2(0, CAMP_D * 0.5)) < 4.0:
		return ["gate", "F   Cut the chain on the camp gate"]
	return []


func _use(who: int, what: String) -> void:
	var p := place_of(who)
	if p == Vector3.INF:
		return
	if what == "gate" and int(view["stage"]) == 1 and not _open and int(view.get("clear", 0)) == 1 and Vector2(p.x, p.z).distance_to(CAMP + Vector2(0, CAMP_D * 0.5)) < 6.0:
		_open = true
		paths.add(town.era.camp_gate, false)
		_rejoin()
		_show({"open": 1})


# ------------------------------------------------------------------ what everybody sees change
func _view_changed(was: Dictionary) -> void:
	if int(view.get("open", 0)) != int(was.get("open", 0)) or view["stage"] != was["stage"]:
		var open: bool = int(view.get("open", 0)) == 1
		for i in _gate_leaves.size():
			create_tween().tween_property(_gate_leaves[i], "rotation:y", (1.6 if i == 0 else -1.6) if open else 0.0, 1.5).set_trans(Tween.TRANS_QUAD)
		_gate_body.collision_layer = 0 if open or int(view["stage"]) != 1 else 1
		if open and int(was.get("open", 0)) == 0:
			sound("break", Vector3(CAMP.x, 5, CAMP.y + CAMP_D * 0.5))
	if bool(view.get("ruins", false)) and not bool(was.get("ruins", false)):
		for q: Array in RUINS:
			town.era.ruin(q[0], q[1])
	if int(view.get("wall", 0)) != int(was.get("wall", 0)):
		_wall.visible = int(view["wall"]) == 1
		_wall_body.collision_layer = 1 if int(view["wall"]) == 1 else 0
		if int(view["wall"]) == 1:                        # (standing: its blocks where they were built)
			for i in _wall.get_child_count():
				var c: Node3D = _wall.get_child(i)
				c.position = Vector3(-5.0 + i * 2.0, 1.3, 0)
				c.rotation = Vector3.ZERO
		if int(view["wall"]) == 2:                        # he's punched it down
			_wall.visible = true
			var t := create_tween().set_parallel()
			for c: Node3D in _wall.get_children():
				t.tween_property(c, "position", c.position + Vector3(randf_range(-3, 3), -0.9, randf_range(-6, -2)), 0.6)
				t.tween_property(c, "rotation", Vector3(randf_range(-1, 1), randf(), randf_range(-1.5, 1.5)), 0.6)
			sound("break", _wall.position + Vector3.UP * 2.0)
			town.walker.shake(0.4)
	if bool(view.get("rebuilt", false)) and not bool(was.get("rebuilt", false)):
		town.era.rebuild()
		town.era.table_at(RYNEK + Vector2(0, -12), 30.0)


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _camp(dt)
		2: _machines(dt)
		3: _counter(dt)


func _alert() -> void:
	for id: int in fighters:
		if fighters[id].d["side"] == 1:
			fighters[id].hunt = true


func _camp(_dt: float) -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Free the people in the camp north of the castle", "mark": [CAMP.x, CAMP.y + CAMP_D * 0.5], "clear": 0})
	elif _step == 1:
		for id: int in fighters:                            # until they know you're there
			var f: Fighter = fighters[id]
			if f.d["side"] == 1 and (f.hp < float(f.d["hp"]) or f.target > 0):
				_alert()
				break
		_note("%d of them" % _enemies())
		if _t > 4.0 and _enemies() == 0:
			_step = 2
			_show({"clear": 1, "goal": "Cut the chain on the gate", "note": ""})
	elif _step == 2 and _open:
		_step = 3
		_t = 0.0
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.d["how"] == "":
				f.post = paths.place(paths.nearest(Vector3(YARD.x + randf_range(-10, 10), 0, YARD.y + randf_range(-8, 8))))
		_everyone("A woman from the camp", "We heard you shooting and we didn't dare hope. ... Which way? Which way is home?")
		_show({"goal": "Get them to the castle. Drones are coming", "mark": [YARD.x, YARD.y]})
		_wave({"drone": 3, "soldier": 4}, CAMP + Vector2(0, -70), 10.0)
	elif _step == 3:
		var left := 0
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.d["how"] == "" and not f.down:
				if Vector2(f.global_position.x, f.global_position.z).distance_to(YARD) < 28.0:
					if not f.has_meta("home"):
						f.set_meta("home", true)
						_saved += 1
				else:
					left += 1
		_note("%d home   ·   %d on the way" % [_saved, left])
		if (left == 0 and _t > 5.0) or _t > 240.0:
			_step = 4
			_t = 0.0
			_purse(10 + _saved * 2, "%d people out of the camp" % _saved)
			_show({"goal": "", "mark": null})
	elif _step == 4 and _t > 6.0:
		_begin(2)


func _machines(_dt: float) -> void:
	if _step == 0:
		_step = 1
		_t = 0.0
		_show({"goal": "Hold the castle with him", "mark": null})
		_wave({"drone": 4, "robot": 1, "soldier": 4}, BOSACKA, 9.0)
	elif _step == 1 and (_t > 120.0 or (_t > 10.0 and _foes() <= 1)):
		_step = 2
		_t = 0.0
		_show({"wall": 1, "goal": "They've walled off ul. Zamkowa. Hold on", "mark": [WALL.x, WALL.y]})
		paths.add(WALL_CELLS, true)
		_everyone("President Karol Nawrocki", "A wall? On a Polish street? ... Stand back.")
		_wave({"robot": 1, "soldier": 5}, WALL + Vector2(0, -60), 8.0)
		_spawn("scout", BOSACKA, 2.0)
		_wave({"drone": 3}, BOSACKA + Vector2(-60, 0), 8.0)
	elif _step == 2:
		if fighters.has(_hero) and not _wall_down:          # he goes for the wall, and through it
			var h: Fighter = fighters[_hero]
			if h.target == 0:
				h.post = Vector3(WALL.x, 0, WALL.y + 3.0)
			if Vector2(h.global_position.x, h.global_position.z).distance_to(WALL) < 5.0 or _t > 45.0:
				_wall_down = true
				acted(h.id, "punch")
				_show({"wall": 2})
				paths.add(WALL_CELLS, false)
		if _t > 12.0 and (_foes() == 0 or _t > 220.0):
			_step = 3
			_t = 0.0
			_purse(25, "The castle holds")
			_everyone("President Karol Nawrocki", "Spring's coming. And in the summer we're taking the town back.")
			_show({"goal": "", "mark": null})
	elif _step == 3 and _t > 9.0:
		_begin(3)
	if _step >= 1 and _step <= 2:
		_note("%d of them" % _foes())


func _counter(_dt: float) -> void:                    # (the summer: over the bridge, and the flags go up one by one)
	_follow()
	if _step == 0:
		_step = 1
		_show({"goal": "Over the bridge, and take back the Rynek", "mark": [RYNEK.x, RYNEK.y]})
		_wave({"soldier": 5, "robot": 1}, Vector2(170, -240), 8.0)
	elif _step == 1 and (_foes() <= 1 or _t > 150.0):
		_step = 2
		_t = 0.0
		_everyone("The President of the United States", "Bridge is ours. Rynek next. Polish friends first, please. It's your town.")
		_wave({"soldier": 5, "robot": 1, "drone": 3}, RYNEK, 14.0)
		if not _perch("soldier", RYNEK, 2).is_empty():
			get_tree().create_timer(9.0, false).timeout.connect(func() -> void: _everyone("The President of the United States", "Marksmen on the rooftops. When you see a flash, move. Or get up that church tower and flash right back."))
		_posts_begin([[RYNEK + Vector2(-20, -8), "The west side", {"soldier": 3}], [Vector2(14, -34), "St James's", {"soldier": 3, "robot": 1}], [Vector2(11, 60), "The south side", {"soldier": 3}]])
		_spawn("scout", RYNEK + Vector2(-20, 30), 2.0)
	elif _step == 2:
		var ours := _posts_done(_dt)                    # three flags round the Rynek (asked: positions)
		if str(view["note"]) == "":
			_note("%d of them" % _foes())
		if _t > 12.0 and ((ours and _foes() == 0) or _t > 420.0):
			_step = 50
			_t = 0.0
	elif _step == 50:
		_step = 51
		_t = 0.0
		_clear(false)
		_everyone("", "Every bell in Racibórz is ringing, and nobody's going to stop them.")
		_show({"goal": "", "mark": null, "note": ""})
	elif _step == 51:
		if int(_t / 2.6) != int((_t - get_physics_process_delta_time()) / 2.6) and _t < 20.0:
			_hear("bell", [Vector3(22, 30, -4), Vector3(40, 30, 110), Vector3(64, 14, -420)].pick_random())
		if _t > 8.0:
			_step = 52
			_purse(50, "Racibórz is free")
			_show({"party": true, "rebuilt": true, "end": {"saved": _saved, "killed": _killed, "secs": int(_all), "bank": town.gold}})
			var i := 0
			for id: int in fighters:
				var f: Fighter = fighters[id]
				var a := TAU * i / 16.0
				f.post = paths.place(paths.nearest(Vector3(RYNEK.x + cos(a) * 14.0, 0, RYNEK.y - 12.0 + sin(a) * 7.0)))
				i += 1


## The allies, the leader and the hero keep up with you
func _follow() -> void:
	if Engine.get_physics_frames() % 40 != 0 or _step >= 50 or cut.playing or (_step <= 1 and _t < 7.0):          # (first they stand there for a moment, to be looked at)
		return
	var who := standing()
	if who.is_empty():
		return
	var lead := place_of(who[0])
	var n := 0
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.kind in ["ally", "leader", "hero", "pmuk", "pmjp"] and f.target == 0:
			n += 1
			f.post = paths.place(paths.nearest(lead + Vector3(cos(n * 1.3) * (4.0 + n * 0.6), 0, sin(n * 1.3) * (4.0 + n * 0.6))))


## The last level: what comes after it is the end of the whole story (ages.gd)
func next_level() -> String:
	return "ages"


func _feast() -> void:
	Sfx.loop("feast", true)
	Sfx.loop("crowd", true)
	Sfx.near("cheer")
	screen.title("2032.  Racibórz is free", "15 August: the long table on the Rynek, and one empty chair")
	Profile.won("pocket", town.gold)
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func _big_end() -> Array:
	return preload("res://scripts/show.gd").finale(self)


func _crowd_at() -> Vector2:
	return RYNEK


func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4:
			f.folk.hold("")
			_enjoy(f.folk, id)
	if randf() < 0.35:
		sound("cheer", Vector3(RYNEK.x, 10, RYNEK.y))


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	return (W.of("%d people came home from the camp.\n%d of their soldiers and machines didn't.\nIt took you %s.\n\n" % [e["saved"], e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ W.of("WHAT'S TRUE\nNone of this war has happened. The people at the end are real: Copernicus, Skłodowska-Curie, Łukasiewicz, Funk, Modrzejewski, Rejewski, Chopin, Banach, Pilecki, Sendler, John Paul II, Solidarity, and Eichendorff, born at Łubowice near Racibórz. So are the Polish Americans, the Polish British and 303 Squadron.\n\n")
		+ W.of("F: the end of the story. Stay at the table as long as you like. Esc to leave."))
