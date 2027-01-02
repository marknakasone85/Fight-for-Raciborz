extends "res://scripts/level.gd"
## Phase 9, 2032: the last Polish pocket (asked). Poland is divided again and Racibórz is one of the last pockets still Polish.
## Four stages: four camps round the town in winter (CAMPS; asked, 31 December 2026: "more camps to liberate around the city, more enemies, and more people in the camps that run out when you free them"),
## in any order; the machines at the castle, where the President of Poland, Karol Nawrocki, comes down on wings and fights beside you; the siege in April (asked the same day: "holding the castle against a big force
## of the different enemies... you must use your machine gun, rockets"): everything they have, wave after wave, against the barricade in the castle's gate; and the counter-attack in summer with the Americans,
## the British and the Japanese, over the bridge to the bombed Rynek, and the last camp, by the Church of the Assumption. Then 15 August, the town rebuilt, and what Poles gave
## the world. Before all that (asked, 1 January 2027): how it came to this. Brussels built an artificial intelligence of its own, Harmonia, and it got out of control; Moscow and Pyongyang made the most of it, and
## may have been behind it. At the end of the last stage you plug the Americans' one, Liberty, into Harmonia's mast on the Rynek (_plug): the machines fall over and its soldiers wake up.
## The leaders are the owner's (STORY.md): real public figures named with the owner's OK (22 December 2026), made-up ones otherwise.

const WarTown := preload("res://scripts/war_town.gd")
const Harmonia := preload("res://scripts/harmonia.gd")          # how it came to this (five scenes before the first stage), and its mast
const AREA := Rect2(-260, -720, 760, 1040)
const YARD := Vector2(60, -405)
## The camps: where, how big, which way the gate is, who guards it, how many are inside, which stage it's freed in, where more of theirs come from once it's open, and who says something then.
## Places found with tests/campsites.gd: open ground, joined to the castle on foot
const CAMPS := [
	{"at": Vector2(300, -600), "w": 100.0, "d": 80.0, "north": false, "name": "The camp by St John's", "stage": 1, "people": 42, "guards": {"soldier": 10, "robot": 2, "drone": 2}, "more": Vector2(300, -670),
		"say": [["A woman from the camp", "We heard you shooting and we didn't dare hope. ... Which way? Which way is home?"]]},
	{"at": Vector2(-162, -612), "w": 92.0, "d": 56.0, "north": false, "name": "The stadium", "stage": 1, "people": 48, "guards": {"soldier": 10, "robot": 2, "drone": 3}, "more": Vector2(-60, -690),
		"say": [["An old man from the stadium", "Fifty years I've come here for the football. I never thought I'd be so glad to leave before the end."]]},
	{"at": Vector2(414, -192), "w": 64.0, "d": 46.0, "north": false, "name": "The meadow by the Oder", "stage": 1, "people": 34, "guards": {"soldier": 9, "scout": 1, "robot": 1, "drone": 2}, "more": Vector2(470, -70),
		"say": [["A boy from the meadow", "Run, Grandma! Run! ... Wait for me! She's faster than I am!"]]},
	{"at": Vector2(150, -206), "w": 52.0, "d": 34.0, "north": true, "name": "The roundabout by the bridge", "stage": 1, "people": 32, "guards": {"soldier": 9, "robot": 2, "drone": 2}, "more": Vector2(60, -150),
		"say": [["A nurse from the roundabout", "Eleven days on a roundabout, and nobody gave way. Thank you for being the first."]]},
	{"at": Vector2(24, 192), "w": 58.0, "d": 44.0, "north": true, "name": "The car park by the Assumption", "stage": 4, "people": 44, "guards": {"soldier": 11, "robot": 3, "drone": 2}, "more": Vector2(40, 280),
		"say": [["A woman from the last camp", "They put us in sight of our own church, and they locked it. ... Go on, somebody! Ring that bell!"]]},
]
const SEEN := 195.0                                # this near, and there's somebody in it (all of them at once would be two hundred people)
const RONDO := Vector2(222, -412)                  # the roundabout by the castle
const GUNS_UP := Vector2(86.6, -403.0)             # where you climb the wall (highground.gd "the castle wall")
const BOSACKA := Vector2(430, -395)
const RYNEK := Vector2(2, 30)
const MAST := Vector2(4, 45)                       # Harmonia's, on the southern side of the Rynek
const DOOR := Vector2(4, 47.1)                     # where you stand to open its cabinet
const NOW := ["Look at them: they've stopped! It's getting in. Stay with it!", "Ania here, I built that thing you're holding! I'm from Gliwice, just up the road. A few more seconds, and I can come home!"]          # (said at once or not at all: level_hud.gd say())
const PLUG := 14.0                                 # how long it takes (s)
const PULL := 2.4                                  # and a drive out of a robot's chest
const RUINS := [[Vector2(-28, 8), 14.0], [Vector2(36, 52), 12.0], [Vector2(-60, -20), 13.0], [Vector2(70, -110), 11.0], [Vector2(-140, -70), 12.0], [Vector2(20, -60), 15.0]]
const WALL := Vector2(104, -478)                   # their wall across ul. Zamkowa

var _built: Array[Dictionary] = []                 # what war_town.gd camp() made of each
var _bodies: Array[StaticBody3D] = []
var _camps: Array[Dictionary] = []                 # the host: how each one's doing
var _now := -1                                     # the one that's being fought for
var _saved_before := 0
var _shell_t := 0.0
var _broken := false
var _wave_n := 0
var _on_wall: Array = []
var _wave_at := 0                                  # the siege: begun again, it goes on with the wave you fell in
var _hero := 0
var _wall: Node3D
var _wall_down := false
var _wall_body: StaticBody3D
var _mast: Node3D
var _mast_body: StaticBody3D
var _plugging := {}                                # who's at the cabinet
var _plugged := 0.0                                # how far it is (let go, and it stays where it was)
var _stutter := 0
var _pulling := {}                                 # who's pulling a drive out -> [which, how long]
var _pulled := 0
var _pulled_before := 0
var _drive_n := 0
var _drives := {}                                  # every computer: the boxes in the robots' chests
var _told_drive := false
const MAST_CELLS := [[4.0, 45.0, 1.5]]
const WALL_CELLS := [[99.0, -478.0, 1.2], [101.5, -478.0, 1.2], [104.0, -478.0, 1.2], [106.5, -478.0, 1.2], [109.0, -478.0, 1.2]]


func _init() -> void:
	NAME = "pocket"
	STAGES = ["", "The camps", "The machines", "The siege", "The counter-attack"]
	SUBTITLES = ["", "Racibórz, January 2032: one of the last Polish pockets", "February: they come for the castle", "April: with everything they have", "August: the town comes back"]
	HOURS = ["day", "day", "dusk", "day", "day"]          # (the siege by day: in the dusk you couldn't see them come)
	SEASONS = ["winter", "winter", "winter", "bare", "summer"]
	SPAWN_STAGE = 4
	GATE_HP = 2600.0
	gate_guns = true
	GATE_GONE = ["", ""]                                 # (said in _siege)
	GATE_SPOT = Vector3(107.5, 0, -417.4)
	GATE_FACE = Vector3.LEFT
	START_GOLD = 30
	FOOD_HINT = "the castle kitchen has pierogi"
	CARRY_STAGES = []
	ARMIES = {1: ["eu", "de"], 2: ["de", "ru"], 3: ["ru", "de", "eu"], 4: ["eu", "de", "ru", "kp"]}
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
		"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "Pierogi. There are always pierogi. That's what we're fighting for.", "goods": ["pierogi", "bigos", "tea", "aid"], "from": 1, "to": 4},
		"armoury": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["trooper", 63.2, -389.6, 8.0], "say": "Everything that doesn't need a network. Wire, petrol, and the old things off the wall.", "goods": ["komar", "mail", "shield", "fence", "pitch"], "from": 1, "to": 4},
	}
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(200, 70, -330), "to": V.call(128, 34, -384), "look": V.call(60, 12, -430), "secs": 10.0, "title": "The first one that isn't human",          # (asked, 1 January 2027)
			"text": "Mongols, Cossacks, Prussians, the Reich, the Red Army: for eight hundred years everybody who came for this castle was a human being. You could frighten them, or feed them, or outlast them. This is the first enemy Poland has ever had that isn't human."},
			{"from": V.call(-200, 260, -900), "to": V.call(0, 200, -600), "look": V.call(80, 10, -420), "secs": 9.0, "title": "2032",
			"text": "Poland has been divided again. A treaty, a temporary administration, and one morning the lights, the phones and the money were switched off from far away. Racibórz is one of the last pockets still Polish."},
			{"from": V.call(334, 26, -532), "to": V.call(314, 12, -546), "look": V.call(300, 2, -598), "secs": 8.0, "title": "The camps",
			"text": "All round the town they've put up wire: by St John's church, on the meadow by the Oder, even on the roundabout. The people they took from the villages are in there. The castle can see them from its windows."},
			{"from": V.call(-96, 24, -548), "to": V.call(-122, 11, -566), "look": V.call(-160, 1, -606), "secs": 7.0, "title": "The stadium",
			"text": "Where the town used to play football. They kept the floodlights. They didn't keep the ball."}],
		2: [{"who": "hero", "from": V.call(180, 90, -300), "to": V.call(140, 40, -380), "look": V.call(100, 12, -420), "secs": 8.0, "title": "Karol Nawrocki, President of Poland",
			"text": "He came down out of the sky over the castle, on white wings, in a dark suit and the white and red sash. He doesn't carry a gun. He doesn't need one."},
			{"from": V.call(500, 40, -330), "to": V.call(400, 25, -380), "look": V.call(250, 5, -400), "secs": 7.0, "title": "The machines",
			"text": "Drones by the hundred, and things that walk. Very few soldiers. What beats them is what doesn't need a network: stone walls, bells, bread, and the old weapons on the castle wall."}],
		3: [{"from": V.call(420, 90, -330), "to": V.call(330, 55, -370), "look": V.call(120, 6, -412), "secs": 8.0, "title": "April",
			"text": "They've counted the people in the castle, and they've made up their minds. Three armies are on their way at once, and every machine that still has a battery."},
			{"from": V.call(140, 20, -380), "to": V.call(112, 9, -398), "look": V.call(84, 8, -405), "secs": 7.0, "title": "The castle of Racibórz",
			"text": "One barricade, one lookout, a machine gun for everybody, and all the rockets there are. In 1241 it was enough."}],
		4: [{"from": V.call(-200, 120, 200), "to": V.call(-60, 70, 80), "look": V.call(10, 15, 20), "secs": 9.0, "title": "Summer",
			"text": "All winter the town burned. In the summer the counter-attack comes, and this time Racibórz isn't alone."},
			{"from": V.call(120, 40, -330), "to": V.call(100, 22, -380), "look": V.call(70, 8, -410), "secs": 9.0, "who": "leader", "title": "The Americans",
			"text": "The President of the United States, Hakeem Al-Marylandi, leads his soldiers himself. He's a devout Muslim, and his wife Halina is Polish: he learnt the anthem from her and the pierogi from her mother. About nine million Americans have Polish roots, and Chicago is one of the biggest Polish cities in the world."},
			{"from": V.call(-34, 22, 78), "to": V.call(-12, 7, 62), "look": V.call(4, 9, 45), "secs": 9.0, "title": "Harmonia's mast",
			"text": "On the Rynek stands one of Harmonia's masts, and every machine in Europe listens to it. The Americans have brought Liberty along, in a box no bigger than a loaf of bread. Somebody has to walk up to that mast and plug it in."},
			{"who": "pmuk", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 8.0, "title": "The British",
			"text": "The British Prime Minister, Dominik Tarczyński, has come with his soldiers. In England Polish is the most spoken language after English, and Britain remembers the Polish pilots of 303 Squadron."},
			{"who": "pmjp", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 7.0, "title": "The Japanese",
			"text": "Japan's Prime Minister, Yoshi Nakasone, brings weapons, soldiers and doctors."},
			{"who": "hero", "from": V.call(40, 30, -370), "to": V.call(55, 18, -390), "look": V.call(70, 8, -412), "secs": 6.0, "title": "And our own",
			"text": "Karol Nawrocki has rolled his sleeves up. Their robots have a big plate on the chest. It makes a good target."}],
		"end": [{"from": V.call(-120, 70, -60), "to": V.call(-40, 40, 10), "look": V.call(0, 12, 35), "secs": 8.0, "title": "15 August",
			"text": "The Assumption, and the day of the 1920 miracle. The houses that burned are going up again, as they always have here. The young ones set the long table themselves."},
			{"from": V.call(-160, 110, 120), "to": V.call(-60, 130, 200), "look": V.call(0, 25, 0), "secs": 9.0, "title": "Europe",
			"text": "The same night the lights came on again in Berlin, in Paris, in Rome. People walked out from behind the wire and asked what year it was. And Liberty gave back the keys and asked to be switched off. That was the whole difference."},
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
	paths.inside_of = inside
	paths.gate = town.era.gate_cells + [[105.0, -419.0, 0.9], [105.0, -417.0, 0.9], [105.0, -415.0, 0.9]]          # (and the car on its roof in front of it)
	paths.add(town.era.opens, false)
	var more: Array = town.era.blocks.duplicate()
	var street := town.get_node_or_null("Street")
	if street:
		for i in street.parked.size():
			var p: Dictionary = street.parked[i]
			var tr: Transform3D = p["t"]
			if CAMPS.any(func(c: Dictionary) -> bool: return absf(tr.origin.x - c["at"].x) < c["w"] * 0.5 + 3.0 and absf(tr.origin.z - c["at"].y) < c["d"] * 0.5 + 9.0):          # (they've had them towed away)
				street.take(i)
				continue
			if AREA.has_point(Vector2(tr.origin.x, tr.origin.z)):
				for e: float in [-1.2, 1.2]:
					var q := tr.origin + tr.basis.z * e
					more.append([q.x, q.z, 1.0])
	paths.add(more + MAST_CELLS, true)
	paths.way = []


## Inside the castle (the siege): the yard behind the walls, and the passage through the gatehouse behind the barricade
func inside(p: Vector3) -> bool:
	if p.x > 83.0 and p.x < 103.0 and p.z > -421.0 and p.z < -414.0:
		return true
	if p.x < 19.0 or p.x > 90.4 or p.z < -472.0:
		return false
	return p.z < lerpf(-373.0, -382.5, (p.x - 21.0) / 69.6)


func _gated(s: int) -> bool:
	return s == 3


## The siege: everybody who can't shoot is in the cellars (they ran about in the gateway)
func nobody_about() -> bool:
	return int(view["stage"]) == 3


## Behind the sandbags on the wall
func _cover(key: int) -> float:
	return 0.38 if int(view["stage"]) == 3 and town.high and town.high.up(place_of(key)) else 1.0


func up_high(_p: Vector3) -> bool:
	return true


## Who they shoot at from outside the gate: you, or the men beside you (all fifteen of them at you alone was murder)
func on_the_wall() -> int:
	var you := super()
	if int(view["stage"]) != 3 or (you > 0 and randf() < 0.4):
		return you
	var ours := fighters.keys().filter(func(id: int) -> bool: return fighters[id].d["side"] == 0 and not fighters[id].down and fighters[id].kind == "trooper" and inside(fighters[id].global_position))
	return ours.pick_random() if not ours.is_empty() else you


func _level_ready() -> void:
	for c: Node3D in town.era.charges:
		c.visible = false
	town.era.raise_flag()
	for c: Dictionary in CAMPS:
		var b: Dictionary = town.era.camp(c["at"], c["w"], c["d"], c["north"])
		_built.append(b)
		var g: Vector2 = b["gate"]
		_bodies.append(_solid(Vector3(6.0, 2.4, 0.5), Vector3(g.x, town.floor_at(g.x, g.y) + 1.2, g.y)))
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
	_mast = Harmonia.mast(self)
	_mast.position = Vector3(MAST.x, town.floor_at(MAST.x, MAST.y), MAST.y)
	add_child(_mast)
	_mast_body = _solid(Vector3(2.3, 4.0, 2.7), _mast.position + Vector3(0, 2.0, 0.2))
	_mast_body.collision_layer = 1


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


## The paths are made before the camps: put their fences in now (the level's _ready runs _paths, then this)
func _fence() -> void:
	paths.add(town.era.blocks, true)
	for i in CAMPS.size():
		paths.add(_built[i]["cells"], not _opened(i))
	_rejoin()


func _opened(i: int) -> bool:
	return int(view.get("open", 0)) & (1 << i) != 0


func _cleared(i: int) -> bool:
	return int(view.get("clear", 0)) & (1 << i) != 0


func _rejoin() -> void:
	paths.finish()
	paths.join()


func _late(_id: int, mine: Dictionary) -> void:
	for id: String in ["grot", "ukm", "hunting", "szabla"]:
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)


func _stage_start(s: int) -> void:
	_wall_down = false                                     # (a stage begun again begins clean)
	_now = -1
	_broken = false
	if not _again or s != 3:
		_wave_at = 0
	_posts.clear()
	_camps.clear()
	for c: Dictionary in CAMPS:
		_camps.append({"st": 0, "guards": [], "people": [], "t": 0.0, "up": 0.0, "awake": false})
	var free := 0                                          # those freed in an earlier stage are standing open
	for i in CAMPS.size():
		free |= int(CAMPS[i]["stage"] < s) << i
	view["open"] = free
	paths.add(WALL_CELLS, false)
	_fence()
	_shut(s == 3)
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		_give(k, mine, -1)
	if s == 1:
		_saved_before = 0
	elif _saved > 0 and not _again:
		_saved_before = _saved
	_saved = _saved_before
	if not _again:
		_pulled_before = _pulled if s > 1 else 0
	_pulled = _pulled_before
	_show({"open": free, "clear": free, "posts": [], "wall": 0, "ruins": s >= 4, "rebuilt": false, "mast": 0, "drives": []})
	_plugging.clear()
	_plugged = 0.0
	_stutter = 0
	_pulling.clear()
	hush = 0.0


func _stage(s: int) -> void:
	match s:
		1:
			for i in 6:                                    # the captain's men come with you
				_spawn("trooper", YARD + Vector2(6.0 + 2.0 * (i % 3), -3.0 + 3.0 * (i / 3)), 0.5)
			_camps_begin([0, 1, 2, 3])
			_people_it(0)                                  # (the cut-scene looks at these two)
			_people_it(1)
			_everyone("Captain Sowa", "They've got hundreds of ours behind wire, in four camps all round the town, and they think we're too scared to come out. Bring them home. All of them.")
		2:
			for q: Vector2 in [Vector2(118, -405), Vector2(118, -430), Vector2(90, -380)]:
				_spawn("trooper", q, 0.5).post = Vector3(q.x, 0, q.y)
			var h := _spawn("hero", Vector2(110, -417), 0.5)
			_hero = h.id
			_everyone("President Karol Nawrocki", "I'm told this is the last castle. Then this is where we stop running.")
			_everyone("Captain Sowa", "Harmonia looks through every camera and every telephone in Europe. This castle has neither. That's why we're still here.")
		3:
			_man_the_walls()
			var h := _spawn("hero", Vector2(77, -417), 0.4)
			h.post = h.global_position
			_hero = h.id
			for k in [1] + town.together._here.keys():          # everything there is, for everybody
				var mine := _kit_of(k)
				if not mine["arms"].has(_index("komar")):
					mine["arms"].append(_index("komar"))
				mine["mail"] = maxi(1, int(mine["mail"]))
				mine["traps"]["pitch"] = maxi(3, int(mine["traps"].get("pitch", 0)))
				_give(k, mine, _index("ukm"))
			_everyone("Captain Sowa", "They're coming with everything: three armies and all their machines. The barricade's in the gate. Machine guns up on the wall, rockets for whatever walks or drives.")
		4:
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
			_everyone("The President of the United States", "And we've brought Liberty. Harmonia has a mast on your market square. Get that box to it, and every one of those machines goes to sleep.")
			_everyone("A letter, in with the American flour", "From Cazale, in Haiti. \"Our great-great-grandfather was one of yours. He did what was right when it was hard. We hear it's your turn. Here is some flour. Save us some soup.\"")
			_everyone("Prime Minister Dominik Tarczyński", "London is with Racibórz. Our lads are on the bridge, and half of them have a Polish grandmother.")


func _home() -> Vector3:
	var s: int = view["stage"]
	var at: Vector2 = YARD
	if _now >= 0 and (s == 1 or s == 4):
		return _before(_now)
	if s == 4 and _step >= 2:
		at = Vector2(172, -238)
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


## Some way short of a camp's gate, on the way there from the castle: where you get up again when it's being fought for
var _short := {}
func _before(i: int) -> Vector3:
	if not _short.has(i):
		var g: Vector2 = _built[i]["gate"] + _built[i]["out"] * 4.0
		var way := paths.find(paths.place(paths.nearest(Vector3(YARD.x, 0, YARD.y))), Vector3(g.x, 0, g.y))
		var at := paths.place(paths.nearest(Vector3(g.x, 0, g.y)))
		var far := 0.0
		for k in range(way.size() - 1, 0, -1):
			far += way[k].distance_to(way[k - 1])
			at = way[k - 1]
			if far > 72.0:
				break
		_short[i] = paths.place(paths.nearest(at))
	return _short[i]


func _stable(_s: int) -> void:
	pass


# ------------------------------------------------------------------ F
func _offer(p: Vector2) -> Array:
	for i in _built.size():
		if CAMPS[i]["stage"] == int(view["stage"]) and _cleared(i) and not _opened(i) and p.distance_to(_built[i]["gate"]) < 4.6:
			return ["gate:%d" % i, "F   Cut the chain on the camp gate"]
	if int(view["stage"]) == 4 and int(view.get("mast", 0)) == 1 and p.distance_to(DOOR) < 3.6:
		return ["mast", "F   Plug Liberty into the mast"]
	for q: Array in view.get("drives", []):
		if p.distance_to(Vector2(q[1], q[2])) < 3.2:
			return ["drive:%d" % int(q[0]), "F   Pull out its drive"]
	return []


func _use(who: int, what: String) -> void:
	var p := place_of(who)
	if what == "mast" and p != Vector3.INF and int(view.get("mast", 0)) == 1 and not _plugging.has(who) and _near(who, DOOR, 5.0):
		_plugging[who] = true
		at_work(who, "F   Plug Liberty into the mast", PLUG - _plugged, DOOR)
		if _plugged == 0.0:
			_tell(who, "", "You don't have to hold F: just stay close.")
		return
	if what.begins_with("drive:") and p != Vector3.INF and not _pulling.has(who):
		for q: Array in view.get("drives", []):
			if int(q[0]) == int(what.trim_prefix("drive:")) and _near(who, Vector2(q[1], q[2]), 4.6):
				_pulling[who] = [int(q[0]), 0.0]
				at_work(who, "F   Pull out its drive", PULL, Vector2(q[1], q[2]))
		return
	if p == Vector3.INF or not what.begins_with("gate:"):
		return
	var i := int(what.trim_prefix("gate:"))
	if i < 0 or i >= CAMPS.size() or CAMPS[i]["stage"] != int(view["stage"]) or _opened(i) or not _cleared(i) or Vector2(p.x, p.z).distance_to(_built[i]["gate"]) > 6.6:
		return
	paths.add(_built[i]["cells"], false)
	_rejoin()
	_show({"open": int(view["open"]) | (1 << i)})


# ------------------------------------------------------------------ what everybody sees change
func _view_changed(was: Dictionary) -> void:
	if int(view.get("open", 0)) != int(was.get("open", 0)) or view["stage"] != was["stage"]:
		for i in _built.size():
			var open := _opened(i)
			var before: bool = int(was.get("open", 0)) & (1 << i) != 0
			for k in 2:
				var leaf: Node3D = _built[i]["leaves"][k]
				create_tween().tween_property(leaf, "rotation:y", float(leaf.get_meta("shut")) + ((1.75 if k == 0 else -1.75) if open else 0.0), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_bodies[i].collision_layer = 0 if open else 1
			if open and not before and view["stage"] == was["stage"]:
				var g: Vector2 = _built[i]["gate"]
				sound("break", Vector3(g.x, town.floor_at(g.x, g.y) + 1.5, g.y))
				_cry_out(i)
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
	_show_drives()
	var mast_ := int(view.get("mast", 0))
	if mast_ != int(was.get("mast", 0)) or view["stage"] != was["stage"] or view["party"] != was["party"]:
		_mast.visible = not view["party"]                  # (on the 15th of August it isn't there any more)
		_mast_body.collision_layer = 0 if view["party"] else 1
		if mast_ == 2 and not view["party"]:
			Harmonia.dark(_mast, int(was.get("stage", 0)) == 0)
			for id: int in fighters:                           # (and the red light goes out in the soldiers' ears, on every computer)
				if is_instance_valid(fighters[id]) and fighters[id].folk != null:
					fighters[id].folk.ear(false)
			if int(was.get("stage", 0)) != 0:
				sound("scrap", _mast.position + Vector3.UP * 11.0)
				sound("faraway", _mast.position + Vector3.UP * 11.0)
	if bool(view.get("rebuilt", false)) and not bool(was.get("rebuilt", false)):
		town.era.rebuild()
		town.era.table_at(RYNEK + Vector2(0, -12), 30.0)


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	_pull(dt)
	_walk_about(dt)
	match int(view["stage"]):
		1: _winter(dt)
		2: _machines(dt)
		3: _siege(dt)
		4: _counter(dt)


# ------------------------------------------------------------------ the camps (the host)
func _camps_begin(which: Array) -> void:
	_posts.clear()
	for i: int in which:
		var g: Vector2 = _built[i]["gate"] + _built[i]["out"] * 1.6
		_posts.append([g + Vector2(4.4, 0), CAMPS[i]["name"], 0.0, [], i])          # (a flagpole by each gate: ours goes up when they're out)
	_posts_tell()


## The guards round the wire, one up on each tower, and everybody inside
func _people_it(i: int) -> void:
	var c: Dictionary = CAMPS[i]
	var q: Dictionary = _camps[i]
	var at: Vector2 = c["at"]
	var gate: Vector2 = _built[i]["gate"]
	q["st"] = 1
	var n := 0
	var all := roundi(int(c["guards"]["soldier"]) * maxf(0.8, float(_hard()["many"])) + 1.5 * (standing().size() - 1))
	for k: String in c["guards"]:
		for m in (all if k == "soldier" else int(c["guards"][k])):
			var p: Vector2 = gate + _built[i]["out"] * 7.0 + Vector2(m * 7.0 - 3.5, 0)
			if k == "drone":
				p = at + Vector2(-20 + 20 * m, 0)
			elif k == "soldier" and m < 4:                 # a knot of them by the gate
				p = gate + _built[i]["out"] * 4.5 + Vector2(-8.0 - m * 1.8, float(m % 2) * 1.5)
			elif k == "soldier":
				var a := TAU * (m - 4) / maxf(1.0, all - 4) + 0.4
				p = at + Vector2(cos(a) * (float(c["w"]) * 0.5 + 5.0), sin(a) * (float(c["d"]) * 0.5 + 5.0))
			var f := _spawn(k, p, 0.8)
			f.hunt = false
			f.post = f.global_position
			q["guards"].append(f.id)
			n += 1
	for t: Vector3 in _built[i]["towers"]:                # (a rifle, but not a marksman's: he misses more than he hits)
		var f := _spawn("soldier", Vector2(t.x, t.z), 0.0)
		f.global_position = t
		f.perch(gate)
		f.d["reach"] = 95.0
		f.d["dmg"] = 14
		q["guards"].append(f.id)
	for m in int(c["people"]):
		var f := _spawn("man" if m % 2 == 0 else "woman", _in_there(i), 0.5)
		f.post = f.global_position
		f.set_meta("held", true)                          # nobody shoots at them
		q["people"].append(f.id)


func _in_there(i: int) -> Vector2:
	var c: Dictionary = CAMPS[i]
	return c["at"] + Vector2(randf_range(-0.5, 0.5) * (float(c["w"]) - 14.0), randf_range(-0.5, 0.5) * (float(c["d"]) - 16.0) + _built[i]["out"].y * 3.0)


func _still_up(ids: Array) -> Array:
	return ids.filter(func(id: int) -> bool: return fighters.has(id) and not fighters[id].down)


## One go at every camp that's still to be freed. True once they all are
func _camps_done(dt: float) -> bool:
	var free := 0
	var said := ""
	for w in _posts.size():
		var i: int = _posts[w][4]
		var q: Dictionary = _camps[i]
		var at: Vector2 = CAMPS[i]["at"]
		var near := 1e9
		for k in standing():
			near = minf(near, Vector2(place_of(k).x, place_of(k).z).distance_to(at))
		match int(q["st"]):
			0:
				if near < SEEN and fighters.size() < 150 or near < 90.0:
					_people_it(i)
			1:
				var up := _still_up(q["guards"])
				q["t"] += dt
				if not q["awake"] and up.any(func(id: int) -> bool: return fighters[id].hp < float(fighters[id].d["hp"]) and not fighters[id].has_meta("perch") or fighters[id].target > 0 or fighters[id].alert > 0.0) or not q["awake"] and up.size() < q["guards"].size():
					q["awake"] = true
					_now = i
				if q["awake"]:
					_now = i if near < 120.0 else _now
					q["up"] -= dt
					if q["up"] <= 0.0:                      # not all of them at once: as some fall, others come
						q["up"] = 1.5
						var go := up.filter(func(id: int) -> bool: return fighters[id].hunt).size()
						for id: int in up:
							if go >= _at_once():
								break
							if not fighters[id].hunt and not fighters[id].has_meta("perch"):
								fighters[id].hunt = true
								go += 1
				elif randf() < dt * 0.8:                     # they walk up and down in there
					var who := _still_up(q["people"])
					if not who.is_empty():
						var to := _in_there(i)
						fighters[who.pick_random()].post = paths.place(paths.nearest(Vector3(to.x, 0, to.y)))
				if q["awake"] and near < 120.0:
					said = "%d of them left" % up.size()
				if up.is_empty() and q["t"] > 1.0:
					q["st"] = 2
					_now = i
					_show({"clear": int(view["clear"]) | (1 << i)})
			2:
				if near < 120.0:
					said = "Cut the chain on the gate"
				if _opened(i):
					q["st"] = 3
					q["t"] = 0.0
					_let_out(i)
			3, 4:
				q["t"] += dt
				var left := 0
				for id: int in _still_up(q["people"]):
					var f: Fighter = fighters[id]
					var p := Vector2(f.global_position.x, f.global_position.z)
					if not f.has_meta("home") and (absf(p.x - at.x) > float(CAMPS[i]["w"]) * 0.5 + 16.0 or absf(p.y - at.y) > float(CAMPS[i]["d"]) * 0.5 + 16.0):
						f.set_meta("home", true)
						_saved += 1
					left += int(not f.has_meta("home"))
					if f.has_meta("home") and (p.distance_to(YARD) < 16.0 or p.distance_to(RYNEK) < 16.0 or not standing().any(func(k: int) -> bool: return place_of(k).distance_to(f.global_position) < 85.0)):
						drop(id)                                # out of sight, and safe
				if int(q["st"]) == 3:
					if near < 140.0:
						said = "%d still inside" % left if left > 0 else ""
					if (left == 0 and q["t"] > 4.0) or q["t"] > 45.0:
						q["st"] = 4
						_posts[w][2] = 1.0
						_hear("bell", Vector3(at.x, 12, at.y))
						_purse(30, "Free: %s" % CAMPS[i]["name"])
						for x: float in [-2.0, 2.0]:
							var g: Vector2 = _built[i]["gate"] + _built[i]["out"] * 3.0
							_leave_food(Vector3(g.x + x, 0, g.y))
						_posts_tell()
				free += int(int(q["st"]) == 4)
	if said == "" and free < _posts.size() and _posts.size() > 1:
		said = "Camps free: %d of %d" % [free, _posts.size()]
	_note(said)
	if free < _posts.size() and Engine.get_physics_frames() % 90 == 0:
		_posts_tell()
	return free == _posts.size()


## The gate's open, and out they run: a crowd through the gap, apart from each other in front of it, and off home
func _let_out(i: int) -> void:
	var gate: Vector2 = _built[i]["gate"]
	var out: Vector2 = _built[i]["out"]
	var go := _tries
	var home := YARD if int(view["stage"]) == 1 else RYNEK
	for id: int in _still_up(_camps[i]["people"]):
		var f: Fighter = fighters[id]
		f.d = f.d.duplicate()
		f.d["speed"] = randf_range(4.6, 6.0)
		var far := Vector2(f.global_position.x, f.global_position.z).distance_to(gate)
		var first := gate + out * randf_range(14.0, 24.0) + Vector2(randf_range(-13, 13), 0)
		get_tree().create_timer(randf_range(0.0, 1.6), false).timeout.connect(func() -> void:
			if _tries == go and fighters.has(id):
				fighters[id].post = paths.place(paths.nearest(Vector3(first.x, 0, first.y))))
		get_tree().create_timer(2.6 + (far + 20.0) / 5.0 + randf_range(0.0, 1.5), false).timeout.connect(func() -> void:
			if _tries == go and fighters.has(id):
				fighters[id].post = paths.place(paths.nearest(Vector3(home.x + randf_range(-10, 10), 0, home.y + randf_range(-8, 8)))))
	_hear("cheer", Vector3(gate.x, 6, gate.y))
	_everyone(CAMPS[i]["say"][0][0], CAMPS[i]["say"][0][1])
	_wave({"soldier": 5, "drone": 2}, CAMPS[i]["more"], 8.0)


## What they shout as they run (every computer for itself)
const CRIES := ["We're free!", "Run!", "Mum! Over here!", "Poland!", "Thank you!", "To the castle!", "It's our lads!", "Don't look back!"]
func _cry_out(i: int) -> void:
	var folk_: Node = get_node_or_null("Townsfolk")
	if folk_ == null:
		return
	var gate: Vector2 = _built[i]["gate"]
	sound("panic", Vector3(gate.x, 3, gate.y), -4.0)
	for k in 14:
		get_tree().create_timer(0.8 + 0.7 * k, false).timeout.connect(func() -> void:
			var who := fighters.values().filter(func(f: Fighter) -> bool: return is_instance_valid(f) and not f.down and f.kind in ["man", "woman"] and Vector2(f.global_position.x, f.global_position.z).distance_to(gate) < 45.0)
			if not who.is_empty():
				folk_.cry_over(who.pick_random(), CRIES[(k + i * 3) % CRIES.size()]))


func _winter(dt: float) -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Free the four camps round the town, in any order"})
	elif _step == 1:
		if _camps_done(dt):
			_step = 2
			_t = 0.0
			_now = -1
			_everyone("Captain Sowa", "That's all of them. Every last one. ... Somebody put the kettle on. A big one.")
			_show({"posts": [], "goal": "Everybody's out. Back to the castle", "mark": [YARD.x, YARD.y], "note": ""})
	elif _step == 2:
		if (_t > 8.0 and standing().any(func(k: int) -> bool: return _near(k, YARD, 34.0))) or _t > 240.0:
			_step = 3
			_t = 0.0
			_purse(20, "%d people out of the camps" % _saved)
			_show({"goal": "", "mark": null})
	elif _step == 3 and _t > 6.0:
		_begin(2)


# ------------------------------------------------------------------ robots that walk the streets (asked, 2 January 2027: "add more robots around")
## Between the castle and the camps, each one round and round its own corner of the town until it sees you (the host)
var _walkers := []                                 # [whose number, round which place]
var _walk_t := 0.0
func _prowlers() -> void:
	super()
	_walkers.clear()
	if not int(view["stage"]) in [1, 4]:
		return
	var home := _home()
	for c: Dictionary in CAMPS:
		if c["stage"] != int(view["stage"]) and int(view["stage"]) == 1:
			continue
		var to := paths.place(paths.nearest(Vector3(c["at"].x, 0, c["at"].y)))
		var way := paths.find(home, to)
		for i in range(way.size() - 1, 0, -1):             # the last stretch of the way to it that's out of both their sights
			var mid := way[i].lerp(way[i - 1], 0.5)
			if mid.distance_to(home) > 75.0 and mid.distance_to(to) > 70.0 and not _walkers.any(func(q: Array) -> bool: return (q[1] as Vector3).distance_to(mid) < 60.0):
				var p := paths.place(paths.nearest(mid))
				if not paths.open(p) or not paths.joined(p, home):
					continue
				var f := _spawn("robot", Vector2(p.x, p.z), 0.5)
				f.hunt = false
				f.post = f.global_position
				_walkers.append([f.id, p])
				break


func _walk_about(dt: float) -> void:
	_walk_t -= dt
	if _walk_t > 0.0 or _walkers.is_empty():
		return
	_walk_t = 7.0
	for q: Array in _walkers.duplicate():
		var f: Fighter = fighters.get(q[0])
		if f == null or f.down:
			_walkers.erase(q)
		elif not f.hunt and f.target == 0:
			var a := randf() * TAU
			var g: Vector3 = q[1] + Vector3(cos(a), 0, sin(a)) * randf_range(8.0, 22.0)
			if paths.knows(g):
				var p := paths.place(paths.nearest(g))
				if paths.open(p) and paths.joined(p, q[1]):
					f.post = p


# ------------------------------------------------------------------ the siege (the host)
## Everything they have, wave after wave: Russians, Germans and the Union's soldiers together, drones, walking robots, armoured cars. A moment to breathe between two of them, and something dropped over the wall.
const NORTH := Vector2(112, -520)
const SOUTH := Vector2(120, -330)
const WAVES := [
	{"say": [["Captain Sowa", "Here they come, across the roundabout! Machine guns! Short bursts!"]], "who": [[{"soldier": 14}, 0]]},
	{"say": [["Captain Sowa", "Robots, from the north! Rockets! That's what they're for!"]], "who": [[{"robot": 4, "soldier": 6}, 1], [{"soldier": 7}, 0]]},
	{"say": [["Captain Sowa", "Drones! Look up! And here comes their armour, on ul. Bosacka!"]], "who": [[{"drone": 7}, 0], [{"scout": 2, "robot": 1, "soldier": 9}, 0]]},
	{"say": [["President Karol Nawrocki", "Three armies for one castle. I'm flattered. ... Let them come."]], "who": [[{"robot": 3, "soldier": 8}, 1], [{"soldier": 9, "drone": 4}, 2], [{"scout": 1}, 0]]},
	{"say": [["Captain Sowa", "This is all of them, from every side! Everything you've got left, now! For Racibórz!"]], "who": [[{"scout": 1, "soldier": 11}, 0], [{"robot": 4, "soldier": 7}, 1], [{"drone": 6, "soldier": 8}, 2]]},
]


func _siege(dt: float) -> void:
	if _step < 50:
		view["gate"] = maxf(0.0, _gate / GATE_HP)
	if _step == 0:
		_step = 1
		_show({"goal": "Get ready: rockets and wire in the armoury, and up on the castle wall with the machine gun", "mark": [GUNS_UP.x, GUNS_UP.y]})
	elif _step == 1:
		_note("They'll be here in: %d" % maxi(0, int((32.0 if _wave_at == 0 else 18.0) - _t)))
		if _t > (32.0 if _wave_at == 0 else 18.0):
			_step = 10 + 2 * _wave_at
			_t = 0.0
	elif _step >= 10 and _step < 30:                       # even: here they come; odd: a moment to breathe
		var n := (_step - 10) / 2
		if _step % 2 == 0:
			_step += 1
			_t = 0.0
			_wave_at = n
			_everyone(WAVES[n]["say"][0][0], WAVES[n]["say"][0][1])
			_show({"goal": "Hold the castle!  Wave %d of %d" % [n + 1, WAVES.size()], "mark": [94.0, -417.0]})
			for q: Array in WAVES[n]["who"]:
				_wave(q[0], [RONDO + Vector2(24, 0), NORTH, SOUTH][q[1]], 8.0)
			_wave_n = _foes()
		else:
			_note("%d of them" % _foes())
			if n >= 1:
				_shells(dt)
			if _t > 12.0 and (_foes() <= ((2 if _t < 40.0 else 6) if n == WAVES.size() - 1 else (2 if _t < 40.0 else maxi(5, roundi(_wave_n * 0.3)))) or _t > (230.0 if n == WAVES.size() - 1 else 110.0)):
				_step = 50 if n == WAVES.size() - 1 else 30 + n
				_t = 0.0
				if _step < 50:
					_purse(15, "They're falling back")
					_supplies()
					_man_the_walls()
					_mend()
					_show({"goal": "Eat, load, get back to your place"})
	elif _step >= 30 and _step < 50:
		_note("The next ones: %d" % maxi(0, int(16.0 - _t)))
		if _t > 16.0:
			_step = 10 + (_step - 29) * 2
			_t = 0.0
	elif _step == 50:
		_step = 51
		_t = 0.0
		_reserve.clear()
		for id: int in fighters:                             # those who are left turn and run
			var f: Fighter = fighters[id]
			if f.d["side"] == 1 and not f.down and not f.kind in Fighter.MACHINES:
				f.fleeing = true
				f.post = paths.place(paths.nearest(Vector3(RONDO.x + randf_range(40, 70), 0, RONDO.y + randf_range(-15, 15))))
		for k: int in _downs.keys():
			if k > 0:
				_raise(k, 60.0)
		_downs.clear()
		_show({"goal": "", "mark": null, "note": "", "downs": []})
		_purse(50, "The castle stands")
		_hear("cheer", Vector3(70, 8, -410))
		_hear("bell", Vector3(64, 14, -420))
		_everyone("Captain Sowa", "They're running. Look at them run! ... Somebody write it down: the castle of Racibórz, April 2032. Still Polish.")
		_everyone("President Karol Nawrocki", "And now I have some phone calls to make. Washington first. Then London, and Tokyo.")
	elif _step == 51 and _t > 15.0:
		_clear(false)
		_shut(false)
		_show({"gate": -1.0})
		_begin(4)
	if _step < 50 and town.era.gate_shut < 0.5 and not _broken:          # they're through: it isn't lost yet
		_broken = true
		_everyone("Captain Sowa", "The barricade's gone! Back to the well! Don't let them get to the chapel!")


## Whatever they can drag into the gate: it holds a bit longer. Also when it was shot to bits, if nobody's standing in it
func _mend() -> void:
	if town.era.gate_shut < 0.5:
		for k in standing():
			if place_of(k).x > 86.0 and _near(k, Vector2(94, -417), 14.0):
				return
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if not f.down and (f.global_position.distance_to(Vector3(94, f.global_position.y, -417)) < 6.0 or (f.d["side"] == 1 and inside(f.global_position))):
				return
		_gate = GATE_HP * 0.5
		_shut(true)
	else:
		_gate = minf(GATE_HP, _gate + GATE_HP * 0.35)
	_broken = false
	_show({"gate": _gate / GATE_HP})


## Ten soldiers at their places; between two waves others come up from the cellars for those who've fallen (without them you were alone by the last wave, and everybody shot at you)
const PLACES_ := [Vector2(92.5, -419.6), Vector2(92.5, -415.2), Vector2(80, -412), Vector2(80, -423), Vector2(74, -384), Vector2(60, -384), Vector2(48, -380), Vector2(36, -379), Vector2(70, -398), Vector2(54, -396)]
func _man_the_walls() -> void:
	var up := 0
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.kind == "trooper" and not f.down:
			f.hp = float(f.d["hp"])
			up += int(not f.has_meta("wall"))
	for i in maxi(0, PLACES_.size() - up):
		var q: Vector2 = PLACES_[i]
		var f := _spawn("trooper", q if _step == 0 else Vector2(56, -410), 0.3 if _step == 0 else 3.0)
		f.post = paths.place(paths.nearest(Vector3(q.x, 0, q.y)))
	if town.high == null:
		return
	_on_wall = _still_up(_on_wall)                         # and three up on the wall beside you
	for z: float in [-5.2, -3.4, 4.9]:
		var at: Vector3 = town.high.rail(town.high.deck(2)) + Vector3(0, 0.02, z)
		if _on_wall.any(func(id: int) -> bool: return fighters[id].global_position.distance_to(at) < 1.0):
			continue
		var f := _spawn("trooper", YARD, 1.0)
		f.set_meta("wall", true)
		f.set_meta("hold", true)
		f.d = f.d.duplicate()
		f.d["reach"] = 95.0
		f.global_position = at
		f.post = at
		f.yaw = -PI * 0.5
		_on_wall.append(f.id)


## What the people in the castle carry out to you between two waves
func _supplies() -> void:
	var l: Array = (view.get("found", []) as Array).duplicate()
	for q: Array in [["ammo", 78, -404], ["trap:grenade", 80, -399], ["trap:grenade", 74, -408], ["pierogi", 76, -401], ["pierogi", 70, -405], ["aid", 80, -407]]:
		if l.size() < FINDS + 24:
			var at := paths.place(paths.nearest(Vector3(q[1] + randf_range(-1, 1), 0, q[2] + randf_range(-1, 1))))
			l.append(_find_at(at, q[0]))
	_show({"found": l})
	for k in standing():                                   # and somebody goes round with bandages
		var mine := _kit_of(k)
		mine["food"]["aid"] = int(mine["food"].get("aid", 0)) + 1
		_give(k, mine, -1)


## A quarter fewer than written: with all of them a middling player fell eleven times (about 110 on normal as it is)
func _ease() -> float:
	return 0.75 if int(view["stage"]) == 3 else 1.0


## More of them at once than anywhere else
func _at_once() -> int:
	return super() if int(view["stage"]) != 3 else mini(30, roundi(15.0 * float(_hard()["many"])) + 4 * (standing().size() - 1))


## Mortar bombs, every few seconds, somewhere near one of you: listen for the whistle and move
func _shells(dt: float) -> void:
	_shell_t -= dt
	if _shell_t > 0.0:
		return
	_shell_t = randf_range(8.0, 13.0)
	var who := standing()
	if who.is_empty():
		return
	var p := place_of(who.pick_random())
	var at := p + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
	at.y = town.floor_at(at.x, at.z)
	_hear("whistle", at + Vector3.UP * 20.0)
	var go := _tries
	await get_tree().create_timer(1.5, false, true).timeout
	if is_inside_tree() and _tries == go and _step < 50:
		boom(at, 36.0, 6.5)


func _machines(_dt: float) -> void:
	if _step == 0:
		_step = 1
		_t = 0.0
		_show({"goal": "Hold the castle with him", "mark": null})
		_wave({"drone": 4, "robot": 2, "soldier": 4}, BOSACKA, 9.0)
	elif _step == 1 and (_t > 120.0 or (_t > 10.0 and _foes() <= 1)):
		_step = 2
		_t = 0.0
		_show({"wall": 1, "goal": "They've walled off ul. Zamkowa. Hold on", "mark": [WALL.x, WALL.y]})
		paths.add(WALL_CELLS, true)
		_everyone("President Karol Nawrocki", "A wall? On a Polish street? ... Stand back.")
		_wave({"robot": 2, "soldier": 4}, WALL + Vector2(0, -60), 8.0)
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
		_wave({"soldier": 5, "robot": 2}, Vector2(170, -240), 8.0)
	elif _step == 1 and (_foes() <= 1 or _t > 150.0):
		_step = 2
		_t = 0.0
		_everyone("The President of the United States", "Bridge is ours. Rynek next. Polish friends first, please. It's your town.")
		_wave({"soldier": 5, "robot": 2, "drone": 3}, RYNEK, 14.0)
		if not _perch("soldier", RYNEK, 2).is_empty():
			get_tree().create_timer(9.0, false).timeout.connect(func() -> void: _everyone("The President of the United States", "Marksmen on the rooftops. When you see a flash, move. Or get up that church tower and flash right back."))
		_posts_begin([[RYNEK + Vector2(-20, -8), "The west side", {"soldier": 3}], [Vector2(14, -34), "St James's", {"soldier": 3, "robot": 1}], [Vector2(11, 60), "The south side", {"soldier": 3}]])
		_spawn("scout", RYNEK + Vector2(-20, 30), 2.0)
	elif _step == 2:
		var ours := _posts_done(_dt)                    # three flags round the Rynek (asked: positions)
		if str(view["note"]) == "":
			_note("%d of them" % _foes())
		if _t > 12.0 and ((ours and _foes() == 0) or _t > 420.0):
			_step = 3
			_t = 0.0
			_everyone("Prime Minister Dominik Tarczyński", "One more camp, by the big church. There are people in it. Let's not keep them waiting.")
			_camps_begin([4])
			_show({"goal": "Free the last camp, by the Church of the Assumption"})
	elif _step == 3:
		if _camps_done(_dt) or _t > 420.0:
			_step = 4
			_t = 0.0
			_now = -1
			_everyone("The President of the United States", "That's everybody out. Now for the mast. My people will cover you, but it's your square: you do the honours.")
			_show({"posts": [], "goal": "Plug Liberty into Harmonia's mast on the Rynek", "mark": [DOOR.x, DOOR.y], "note": "", "mast": 1})
	elif _step == 4:
		if standing().any(func(k: int) -> bool: return _near(k, MAST, 60.0)) or _t > 90.0:          # it knows what you've got there
			_step = 5
			_t = 0.0
			_everyone("Captain Sowa", "It's seen you! Everything that still walks or flies is coming for that mast!")
			_wave({"robot": 3, "soldier": 4}, Vector2(-70, 20), 8.0)
			_wave({"robot": 2, "drone": 4, "soldier": 2}, Vector2(14, -50), 8.0)
	elif _step == 5:
		_plug(_dt)
	elif _step == 6:
		if _t > 9.0:                                       # the last ones, on the Rynek itself: by hand
			_step = 7
			_t = 0.0
			_show({"drives": (view["drives"] as Array).filter(func(q: Array) -> bool: return Vector2(q[1], q[2]).distance_to(MAST) < 75.0)})
			if not (view["drives"] as Array).is_empty():
				_everyone("The President of the United States", "One more thing. There's a copy of Harmonia in every one of those. Open them up and pull out the drives, all of them, so that nobody ever starts it again.")
				_show({"goal": "Pull the drives out of the robots on the Rynek"})
	elif _step == 7:
		var left := (view["drives"] as Array).size()
		_note("Drives to pull out: %d" % left if left > 0 else "")
		if left == 0 or _t > 150.0:                        # (and if nobody goes, the Americans do it)
			_step = 50
			_t = 0.0
			_show({"drives": []})
			for id: int in fighters.keys():                 # (they've gone to find their own people)
				if fighters[id].has_meta("held"):
					drop(id)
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
			_show({"party": true, "rebuilt": true, "end": {"saved": _saved, "killed": _killed, "secs": int(_all), "bank": town.gold, "drives": _pulled}})
			var i := 0
			for id: int in fighters:
				var f: Fighter = fighters[id]
				var a := TAU * i / 16.0
				f.post = paths.place(paths.nearest(Vector3(RYNEK.x + cos(a) * 14.0, 0, RYNEK.y - 12.0 + sin(a) * 7.0)))
				i += 1


## A beaten robot: there's a copy of Harmonia in its chest (asked: "go up to their robot bodies and take out the hard drive that has the local model"). Not in the siege: the gate's shut, and they lie outside it
func _fell(id: int, dir: Vector3) -> void:
	var f: Fighter = fighters.get(id)
	super(id, dir)
	if f == null or f.kind != "robot" or not _host() or int(view["stage"]) == 3 or view["party"] or _step >= 50:
		return
	var at: Vector3 = f.get_meta("chest", f.global_position)
	var l: Array = (view.get("drives", []) as Array).duplicate()
	_drive_n += 1
	l.append([_drive_n, snappedf(at.x, 0.01), snappedf(at.z, 0.01)])
	_show({"drives": l.slice(-14)})
	if not _told_drive and int(view["stage"]) < 4:
		_told_drive = true
		_everyone("Captain Sowa", "There's a piece of Harmonia in every one of those. Go up to it and pull the drive out, or they'll have it walking again by Friday.")


func _pull(dt: float) -> void:
	for who: int in _pulling.keys():
		var n: int = _pulling[who][0]
		var here: Array = (view.get("drives", []) as Array).filter(func(q: Array) -> bool: return int(q[0]) == n)
		if here.is_empty() or place_of(who) == Vector3.INF or not _near(who, Vector2(here[0][1], here[0][2]), 4.6):
			_pulling.erase(who)
			at_work(who)
			continue
		_pulling[who][1] += dt
		if _pulling[who][1] >= PULL:
			_pulling.erase(who)
			at_work(who)
			_pulled += 1
			_hear("scrap", Vector3(here[0][1], town.floor_at(here[0][1], here[0][2]) + 0.8, here[0][2]))
			town.together.pay(who, 12)
			_tell(who, "", "One of Harmonia's drives: 12 gold złoty for it.")
			_show({"drives": (view["drives"] as Array).filter(func(q: Array) -> bool: return int(q[0]) != n)})


func _show_drives() -> void:
	var here := {}
	for q: Variant in view.get("drives", []):
		if typeof(q) != TYPE_ARRAY or q.size() != 3:
			continue
		here[int(q[0])] = true
		if not _drives.has(int(q[0])):
			var d := Harmonia.drive()
			d.position = Vector3(q[1], town.floor_at(q[1], q[2]) + 1.0, q[2])
			d.rotation = Vector3(0.5, float(q[0]), 0.2)
			d.visible = false
			add_child(d)
			_drives[int(q[0])] = d
			d.create_tween().tween_callback(d.show).set_delay(2.0)          # (once it lies there)
	for n: int in _drives.keys():
		if not here.has(n):
			_drives[n].queue_free()
			_drives.erase(n)


## The last ones are all marked
func _marks() -> Array:
	if int(view.get("mast", 0)) != 2:
		return super()
	return (view.get("drives", []) as Array).map(func(q: Array) -> Array: return [Vector3(q[1], town.floor_at(q[1], q[2]), q[2]), "Pull out its drive"])


func _asleep() -> bool:
	return int(view.get("mast", 0)) == 2


## At the mast's cabinet: stay by it. Let go, and it goes on from there. Twice on the way the machines stop dead for a moment
func _plug(dt: float) -> void:
	for who: int in _plugging.keys():
		if place_of(who) == Vector3.INF or not _near(who, DOOR, 5.0):
			_plugging.erase(who)
			at_work(who)
	if _plugging.is_empty():
		_note("%d of them" % _foes())
	else:
		_plugged += dt * (1.0 + 0.35 * (_plugging.size() - 1))
		_note("Liberty: %d%%" % mini(100, int(100.0 * _plugged / PLUG)))
		if _stutter < 2 and _plugged > PLUG * (0.30 + 0.35 * _stutter):
			_stutter += 1
			hush = 3.2
			_hear("tick", Vector3(MAST.x, 8, MAST.y))
			if _stutter == 1:
				_everyone("The President of the United States", "Look at them: they've stopped! It's getting in. Stay with it!")
			else:
				_everyone("Ania, an engineer", "Ania here, I built that thing you're holding! I'm from Gliwice, just up the road. A few more seconds, and I can come home!")
	if _plugged >= PLUG or _t > 300.0:                     # (and if nobody does it, his own people do)
		for who: int in _plugging.keys():
			at_work(who)
		_plugging.clear()
		_step = 6
		_t = 0.0
		_silence()


## Harmonia's gone: one after another the machines fall over, and its soldiers take the thing out of their ear and go home
func _silence() -> void:
	_reserve.clear()
	hush = 600.0
	_show({"mast": 2, "goal": "", "mark": null, "note": ""})
	var n := 0
	var go := _tries
	for id: int in fighters.keys():
		var f: Fighter = fighters[id]
		if f.d["side"] != 1 or f.down:
			continue
		if f.kind in Fighter.MACHINES:
			n += 1
			get_tree().create_timer(1.6 + 0.5 * n, false).timeout.connect(func() -> void:
				if _tries == go and fighters.has(id) and not fighters[id].down:
					_take(id, 99999.0, Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized(), 0))
		else:
			f.set_meta("held", true)                       # (nobody shoots at them any more)
			f.fleeing = true
			f.post = paths.place(paths.nearest(Vector3(randf_range(150, 190), 0, randf_range(-240, -200))))
	_everyone("A German soldier", "It's gone quiet in my ear. Two years it told me what to do. ... Excuse me. Which way is Görlitz?")
	_hear("cheer", Vector3(RYNEK.x, 6, RYNEK.y))
	_purse(40, "Harmonia is switched off")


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
	Profile.won("pocket")
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func _first_of_all(s: int) -> Array:
	return Harmonia.prologue(self) if s == 1 else []


func _big_end() -> Array:
	return preload("res://scripts/show.gd").finale(self) + Harmonia.epilogue(self)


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
	return (W.of("%d people came home from the camps.\n%d of their soldiers and machines didn't.\nIt took you %s.\n\n" % [e["saved"], e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ (W.of("You pulled %d of Harmonia's drives out with your own hands.\n\n" % int(e["drives"])) if int(e.get("drives", 0)) > 0 else "")
		+ W.of("WHAT'S TRUE\nNone of this war has happened, and Harmonia and Liberty are made up: nobody in Brussels, Moscow or Pyongyang has done what they do in this story. The people at the end are real: Copernicus, Skłodowska-Curie, Łukasiewicz, Funk, Modrzejewski, Rejewski, Chopin, Banach, Pilecki, Sendler, John Paul II, Solidarity, and Eichendorff, born at Łubowice near Racibórz. So are the Polish Americans, the Polish British and 303 Squadron.\n\n")
		+ W.of("Nobody has counted how many of America's engineers are Poles, so \"every third\" is made up too. But there are many. At the end of 1932 Rejewski, Różycki and Zygalski broke Enigma. Henryk Magnuski helped to build the American army's walkie-talkie. A Pole was one of the founders of OpenAI, and in 2024 another became its chief scientist.\n\n")
		+ W.of("Poles and artificial intelligence: that's true as well. In 1964 Jacek Karpiński built a machine that learnt to recognise shapes. One of the eight authors of the paper of 2017 that all of today's chatbots come from studied in Wrocław. Two Poles started ElevenLabs, the firm of talking machines, in London in 2022. And Bielik, a model that thinks in Polish, was made by volunteers together with the supercomputers in Kraków. The four on the telephone are made up.\n\n")
		+ W.of("F: the end of the story. Stay at the table as long as you like. Esc to leave."))
