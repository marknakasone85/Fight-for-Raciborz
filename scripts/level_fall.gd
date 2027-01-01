extends "res://scripts/level.gd"
## Phase 0, the Fall: today's Racibórz, a Wednesday in late March 2027. Four stages: the last train, the road from the east on
## ul. Bosacka, the Zamkowy bridge, and the castle's gate; then bread and salt, and the chest in the castle well.
## The shared parts (fighting, shops, food, traps, Wi-Fi) are in level.gd; the town at war is scripts/war_town.gd.

const WarTown := preload("res://scripts/war_town.gd")
const AREA := Rect2(-80, -580, 1240, 880)          # what the paths cover: from the castle to past the railway, and the station
## The ways people walk, corner to corner: from the platform to the Church of the Assumption; and from the railway on
## ul. Bosacka along the river to the bridge and the castle's gate (found by tools, following the real streets)
const TO_CHURCH := [Vector2(456, 202), Vector2(453, 219), Vector2(441, 243), Vector2(417, 267), Vector2(393, 273), Vector2(369, 273), Vector2(345, 287),
	Vector2(321, 291), Vector2(297, 291), Vector2(273, 269), Vector2(249, 253), Vector2(225, 253), Vector2(201, 263), Vector2(177, 247), Vector2(159, 223),
	Vector2(141, 207), Vector2(117, 207), Vector2(93, 183), Vector2(69, 159), Vector2(45, 135), Vector2(23, 112)]
const TO_CASTLE := [Vector2(853, -287), Vector2(805, -287), Vector2(757, -287), Vector2(733, -289), Vector2(709, -305), Vector2(661, -305), Vector2(613, -315),
	Vector2(565, -317), Vector2(517, -309), Vector2(445, -309), Vector2(397, -313), Vector2(349, -319), Vector2(301, -329), Vector2(253, -329), Vector2(229, -331),
	Vector2(205, -331), Vector2(181, -343), Vector2(157, -367), Vector2(133, -391), Vector2(109, -415)]
const PLATFORM := Vector2(456.7, 200)               # the middle of the platform, between the long station building and the train
const ALONG := Vector2(-0.453, 0.891)              # the way the platform runs (south)
const DOOR := Vector2(24, 111)                     # the west door of the Church of the Assumption
const EAST := Vector2(1050, -216)                  # where ul. Bosacka comes in from the east
const RONDO := Vector2(222, -412)                  # the roundabout by the castle
const OLD_WOMAN := Vector2(197.5, -316.0)          # in the middle of the Zamkowy bridge
const TAKE := ["flour", "potatoes", "medicine", "ammunition", "radio", "blankets"]
const TAKE_NAMES := {"flour": "Flour", "potatoes": "Seed potatoes", "medicine": "Medicine", "ammunition": "Ammunition", "radio": "A radio", "blankets": "Blankets"}

var _cart: Node3D
var _crates: Array[Node3D] = []
var _granny: Node3D
var _hurt_man: Node3D                              # the wounded soldier at the church door
var _wounded: Array[Node3D] = []                   # on ul. Bosacka, waiting to be carried
var _carrier := {}                                 # the host: which wounded each player carries
var _drone_n := 0
var _priest := 0
var _pusher := 0
var _way_i := 0
var _bells_t := 0.0
var _passed := 0
var _lost := 0
var _granny_t := 0.0
var _folk_t := 0.0
var _work := {}                                    # the host: who's taking which charge off, and for how long so far
var _shell_t := 0.0


func _init() -> void:
	NAME = "fall"
	STAGES = ["", "The last train", "The road from the east", "The Zamkowy bridge", "The castle gate"]
	SUBTITLES = ["", "Racibórz, Wednesday, late March", "Ul. Bosacka, where it goes under the railway", "Night", "The last hours of the night"]
	HOURS = ["dusk", "dusk", "dusk", "night", "night"]
	SEASONS = ["bare", "bare", "bare", "bare", "bare"]          # late March: no leaves yet
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(620, 150, -420), "to": V.call(360, 120, -260), "look": V.call(60, 15, -40), "look2": V.call(0, 15, 30), "secs": 9.0, "title": "Racibórz",
			"text": "A town on the Oder, in the south of Poland, at the edge of Silesia. A castle older than the town's charter, a market square, and churches older than Poland's kings."},
			{"from": V.call(640, 70, 60), "to": V.call(540, 35, 140), "look": V.call(470, 8, 190), "look2": V.call(460, 8, 205), "secs": 8.0, "title": "Wednesday, late March",
			"text": "The war has come from every side at once, and Poland is falling back town by town. The last train from the east is coming in."},
			{"from": V.call(-60, 40, 60), "to": V.call(-20, 25, 50), "look": V.call(0, 12, 30), "secs": 8.0, "title": "The Rynek",
			"text": "The market square, laid out in the 1200s. The column of Our Lady in the middle went up in 1727, when the plague left the town."}],
		2: [{"from": V.call(760, 90, -120), "to": V.call(800, 45, -230), "look": V.call(885, 8, -272), "secs": 8.0, "title": "Ul. Bosacka",
			"text": "The old road east, to Opole and Kraków, goes under the railway here. Tonight it's the only way in, and the last soldiers of the rear guard are holding it."}],
		3: [{"from": V.call(300, 60, -200), "to": V.call(240, 30, -280), "look": V.call(198, 8, -318), "look2": V.call(190, 8, -300), "secs": 9.0, "title": "The Zamkowy bridge",
			"text": "The castle bridge. In 1945, on Good Friday before dawn, the retreating army blew it up. The town built it again. It has always been built again."}],
		4: [{"from": V.call(200, 70, -330), "to": V.call(130, 40, -380), "look": V.call(60, 12, -430), "secs": 8.0, "title": "The castle of Racibórz",
			"text": "The seat of the Piast dukes of Racibórz since the 1200s, on what was an island in the Oder. It has thrown back armies before: the Mongols broke their teeth on it, eight hundred years ago."},
			{"from": V.call(22, 24, -378), "to": V.call(42, 17, -398), "look": V.call(71, 20, -429), "secs": 8.0, "title": "The chapel of St Thomas",
			"text": "Built around 1290 by Duke Przemysław, after he sheltered the Bishop of Wrocław here. They call it the pearl of Silesian Gothic. Tonight it's the field hospital."}],
		"end": [{"from": V.call(170, 50, -470), "to": V.call(128, 38, -440), "look": V.call(93, 25, -417), "secs": 8.0, "title": "Dawn",
			"text": "There was no Polish flag in the castle. A white tablecloth from the brewery and a red banner from the chapel, sewn together, go up on the gatehouse."},
			{"from": V.call(60, 120, -260), "to": V.call(20, 90, -80), "look": V.call(20, 30, 0), "secs": 8.0, "title": "The bells",
			"text": "The chapel's little bell rings, and one by one the churches of the town answer. That's the sound of winning in this game."}],
	}
	GATE_HP = 1300.0
	START_GOLD = 25
	ARMIES = {1: ["ru"], 2: ["ru"], 3: ["ru", "de"], 4: ["eu", "de", "ru"]}          # (PHASE-0.md: four roads, and a different flag on each)
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}, "traps": {}}
	GATE_SPOT = Vector3(107.5, 0, -417.4)
	GATE_FACE = Vector3.LEFT
	RAM_SPOT = Vector3(108.0, 0, -417.4)
	GATE_SOUND = Vector3(103.4, 3, -417.4)
	HELPER = "Captain Sowa"
	GATE_GONE = ["Captain Sowa", "The barricade's gone! Hold them in the yard!"]
	FOOD_HINT = "somebody always has soup: the church door, the sergeant, the castle kitchen"
	CARRY_STAGES = []
	WELL = Vector2(47.0, -431.0)
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"],
		"vis100": ["VIS 100", 30, "the army's pistol"], "fireaxe": ["Fire axe", 10, "for doors, and close up"], "hunting": ["Hunting rifle", 35, "slow, far, through a vest"],
		"ukm": ["UKM-2000", 60, "the machine gun"], "komar": ["RPG-76 Komar", 45, "rockets: two stop an armoured car"],
		"hat": ["Helmet", 20, "14% less harm"], "mail": ["Plate vest", 40, "38% less harm"], "shield": ["Police riot shield", 25, "hold the right button behind it"],
		"bread": ["Bread", 3, "+40 food, +22 health"], "soup": ["Żurek", 4, "sour rye soup with sausage: +45 food, +30 health"], "kabanosy": ["Kabanosy", 5, "thin dry sausages: +30 food, +30 health"],
		"tea": ["Tea with lemon", 2, "+8 food, +10 health, warm hands"], "aid": ["First-aid kit", 10, "+80 health, no food"],
		"garlic": ["Tyre spikes", 6, "spikes to scatter (G): hurt and slow whoever walks on them"], "fence": ["Barbed wire", 12, "3 m of wire on stakes (G): nobody walks through"],
		"pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "soup": [45.0, 30.0], "kabanosy": [30.0, 30.0], "tea": [8.0, 10.0], "aid": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"church": {"name": "Soup at the church door", "at": Vector2(19.5, 116.5), "who": ["woman", 18.0, 118.5, 300.0], "say": "Eat. You're soaked. Everybody's soaked.", "goods": ["soup", "bread", "tea"], "from": 1, "to": 1},
		"crate": {"name": "Sergeant Kowalczyk's crate", "at": Vector2(829.0, -299.0), "who": ["trooper", 826.5, -301.5, 60.0], "say": "Helmets, vests, plasters. Take what fits and pay what you can.", "goods": ["komar", "hat", "mail", "aid", "kabanosy", "garlic"], "from": 2, "to": 2},
		"hunter": {"name": "Mr Wawrzyniec, the hunter", "at": Vector2(826.0, -284.0), "who": ["man", 823.5, -282.5, 120.0], "say": "Forty years I've shot boar on the Oder. Never thought I'd do this.", "goods": ["hunting", "fireaxe", "kabanosy", "tea"], "from": 2, "to": 2},
		"truck": {"name": "The engineers' truck", "at": Vector2(209.0, -366.0), "who": ["trooper", 207.0, -368.5, 30.0], "say": "We've got wire and spikes. What we haven't got is time.", "goods": ["komar", "fence", "garlic", "aid", "hat", "mail"], "from": 3, "to": 3},
		"armoury": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["trooper", 63.2, -389.6, 8.0], "say": "Wire, petrol, and what the police left behind.", "goods": ["komar", "fence", "pitch", "garlic", "shield", "hat", "mail"], "from": 4, "to": 4},
		"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "Four hundred people and one stove. Eat quickly.", "goods": ["soup", "bread", "tea", "kabanosy"], "from": 4, "to": 4},
	}


# ------------------------------------------------------------------ setting up
func _paths() -> void:
	var t0 := Time.get_ticks_msec()
	paths.setup(town, [], AREA, 2.0)
	paths.inside_of = inside
	paths.add(town.era.opens, false)
	var more: Array = town.era.blocks.duplicate()
	var street := town.get_node_or_null("Street")
	if street:
		for p: Dictionary in street.parked:            # the parked cars
			var tr: Transform3D = p["t"]
			if AREA.has_point(Vector2(tr.origin.x, tr.origin.z)):
				for e: float in [-1.2, 1.2]:
					var q := tr.origin + tr.basis.z * e
					more.append([q.x, q.z, 1.0])
	paths.add(more, true)
	if Settings.has_arg("clock"):
		print("     clock: today's paths %d ms" % (Time.get_ticks_msec() - t0))


## Inside the castle: the yard behind the sandbags, and the passage through the gatehouse behind the barricade
func inside(p: Vector3) -> bool:
	if p.x > 83.0 and p.x < 103.0 and p.z > -421.0 and p.z < -414.0:
		return true
	if p.x < 19.0 or p.x > 90.4 or p.z < -472.0:
		return false
	var edge := lerpf(-373.0, -382.5, (p.x - 21.0) / 69.6)          # the sandbags along the south
	return p.z < edge


func up_high(_p: Vector3) -> bool:
	return true


func _level_ready() -> void:
	for i in TAKE.size():
		var s := 12.0 + i * 2.0
		var p := PLATFORM + ALONG * s
		_crates.append(town.era.crate(Vector3(p.x, town.floor_at(p.x, p.y), p.y), TAKE_NAMES[TAKE[i]]))
	_hurt_man = _stand("trooper", DOOR + Vector2(-3.0, -4.5), 120.0, 3)
	_hurt_man.hold("")
	_hurt_man.fall(Vector3(1, 0, 0))
	_granny = _stand("woman", OLD_WOMAN, 20.0, 11)
	for q: Vector2 in [Vector2(848, -293), Vector2(844, -283)]:
		var w := _stand("trooper", q, 90.0, absi(int(q.y)))
		w.hold("")
		w.fall(Vector3(0, 0, 1))
		w.visible = false
		_wounded.append(w)
	_show_stage_things(0)


func _show_stage_things(s: int) -> void:
	for c in _crates:
		c.visible = s == 1
	_hurt_man.visible = s == 1
	_granny.visible = s == 3
	if s != 2:
		for w in _wounded:
			w.visible = false


func _level_process(dt: float, me: Vector3) -> void:
	if not is_instance_valid(_cart) and view.get("pusher", 0) != 0 and fighters.has(int(view["pusher"])):          # (and again, if the puppet carrying it was dropped)
		_cart = WarTown.handcart()
		_cart.position = Vector3(0, 0, -1.6)
		fighters[int(view["pusher"])].folk.add_child(_cart)
		WarTown.load_cart(_cart, view.get("cart", []))
	_granny_t -= dt
	if _granny.visible and _granny_t < 0.0 and me.distance_to(_granny.position) < 5.0 and int(view.get("woman", 0)) == 0:
		_granny_t = 30.0
		screen.say("The old woman on the bridge", "Go on, go round me. I'm not in a hurry.")


func _late(_id: int, mine: Dictionary) -> void:
	_arms_for(mine, int(view["stage"]))


## What everybody has by now: the pistol from the church door, the rifle from the man who stayed, the castle's machine gun
func _arms_for(mine: Dictionary, s: int) -> void:
	for q: Array in [["vis100", s >= 2 or int(view.get("pistol", 0)) == 1], ["grot", s >= 2], ["ukm", s >= 4]]:
		var i := _index(q[0])
		if q[1] and not mine["arms"].has(i):
			mine["arms"].append(i)


func _arm_everybody(id: String, say: Array) -> void:
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)
			_give(k, mine, i)
	if not say.is_empty():
		_everyone(say[0], say[1])


func _gated(s: int) -> bool:
	return s == 4


func _stage_start(s: int) -> void:
	paths.way = (TO_CHURCH if s == 1 else TO_CASTLE).map(func(v: Vector2) -> Array: return [v.x, v.y])
	paths.gate = town.era.gate_cells
	_shut(s == 4)
	_carrier.clear()
	_priest = 0
	_pusher = 0
	_way_i = 0
	if s >= 2:
		for k in [1] + town.together._here.keys():
			var mine := _kit_of(k)
			_arms_for(mine, s)
			_give(k, mine, -1)
	_show({"carrying": [], "wounded": [0, 0], "charges": [false, false, false, false], "woman": 0, "flag": false, "lit": s >= 4, "dark": s >= 2,
		"strike": s >= 2, "pusher": 0})


func _stage(s: int) -> void:
	match s:
		1:
			for i in 16:
				var p := PLATFORM + ALONG * randf_range(-16, 26) + Vector2(-ALONG.y, ALONG.x) * randf_range(-1.5, 1.5)
				_spawn("man" if i % 2 == 0 else "woman", p, 0.5).post = Vector3.INF
			var pu := _spawn("man", PLATFORM + ALONG * 8.0, 0.3)
			pu.post = pu.global_position
			_pusher = pu.id
			_show({"pusher": _pusher, "cart": []})
			_everyone("The driver", "There's no more line. This is Racibórz.")
		2:
			for q: Vector2 in [Vector2(849, -296), Vector2(855, -281), Vector2(838, -303), Vector2(842, -276)]:
				_spawn("trooper", q, 0.4).post = Vector3(q.x, 0, q.y)
			_arm_everybody("grot", ["A soldier who's staying", "Take it. I'm staying here with the others. Short bursts, and keep your head down."])
		3:
			for q: Vector2 in [Vector2(200, -349), Vector2(195, -344)]:
				_spawn("trooper", q, 0.3).post = Vector3(q.x, 0, q.y)
			_everyone("Lieutenant Rak", "Orders: when they reach the roundabout, the bridge goes up. Get across, all of you.")
		4:
			for q: Vector2 in [Vector2(86, -419.5), Vector2(86, -415.5), Vector2(60, -384), Vector2(40, -380)]:
				_spawn("trooper", q, 0.3).post = Vector3(q.x, 0, q.y)
			var c := _spawn("trooper", Vector2(76, -410), 0.3)
			c.post = c.global_position
			for i in 12:
				var f := _spawn("man" if i % 2 == 0 else "woman", Vector2(48, -420), 9.0)
				f.post = f.global_position
			_everyone("Captain Sowa", "I've lost six cities. I'm not good at this. But this one has walls.")


func _home() -> Vector3:
	var s: int = view["stage"]
	var at: Vector2 = [PLATFORM, PLATFORM, Vector2(826, -292), Vector2(211, -362), Vector2(60, -405)][s]
	if s == 1 and fighters.has(_priest):
		var p: Vector3 = fighters[_priest].global_position
		at = Vector2(p.x + 2.0, p.z + 2.0)
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _stable(_s: int) -> void:
	pass


## What's to be loaded, carried and taken apart, each with its own diamond
func _marks() -> Array:
	var s: int = view["stage"]
	var out: Array = []
	if s == 1 and not view.get("dark", false) and str(view["goal"]).begins_with("Help unload"):
		var cart: Array = view.get("cart", [])
		for i in TAKE.size():
			if not cart.has(TAKE[i]):
				out.append([_crates[i].position, ""])
	elif s == 2 and int(view.get("fallback", 0)) == 1 and not carrying():          # (with him on your shoulders it's the ambulance)
		for i in _wounded.size():
			if int(view.get("wounded", [0, 0])[i]) == 0 and _wounded[i].visible:
				out.append([_wounded[i].position, "A wounded man"])
	elif s == 3 and int(view.get("woman", 0)) == 1:
		var ch: Array = view.get("charges", [])
		for i in ch.size():
			if not ch[i]:
				out.append([town.era.charges[i].position, "A charge"])
	return out


# ------------------------------------------------------------------ F: what's here to use
func _offer(p: Vector2) -> Array:
	var s: int = view["stage"]
	if s == 1 and not view.get("dark", false):
		var cart: Array = view.get("cart", [])
		for i in TAKE.size():
			if not cart.has(TAKE[i]) and cart.size() < 3 and p.distance_to(Vector2(_crates[i].position.x, _crates[i].position.z)) < 1.8:
				return ["crate:%d" % i, "F   Put the %s on the handcart (%d of 3)" % [TAKE_NAMES[TAKE[i]].to_lower(), cart.size() + 1]]
	if s == 1 and int(view.get("church", 0)) == 1 and int(view.get("pistol", 0)) == 0 and p.distance_to(Vector2(_hurt_man.position.x, _hurt_man.position.z)) < 2.6:
		return ["soldier", "F   Kneel by the wounded soldier"]
	if s == 2:
		var w: Array = view.get("wounded", [0, 0])
		if carrying():
			if p.distance_to(WarTown.AMBULANCE) < 8.0:
				return ["ambulance", "F   Lift him into the ambulance"]
		else:
			for i in _wounded.size():
				if int(w[i]) == 0 and _wounded[i].visible and p.distance_to(Vector2(_wounded[i].position.x, _wounded[i].position.z)) < 2.2:
					return ["lift:%d" % i, "F   Pick him up (you can't shoot while you carry him)"]
	if s == 3:
		if int(view.get("woman", 0)) == 0 and p.distance_to(OLD_WOMAN) < 2.8:
			return ["woman", "F   Talk to the old woman"]
		if int(view.get("woman", 0)) == 1:
			var ch: Array = view.get("charges", [])
			for i in ch.size():
				var c: Node3D = town.era.charges[i]
				if not ch[i] and p.distance_to(Vector2(c.position.x, c.position.z)) < 2.2:
					return ["charge:%d" % i, "F   Pull the wires out and take the charge off"]
	if view["well"] and p.distance_to(WELL) < 4.2:
		return ["well", "F   Look down the well"]
	return []


func _use(who: int, what: String) -> void:
	var s: int = view["stage"]
	var p := place_of(who)
	if p == Vector3.INF:
		return
	var at := Vector2(p.x, p.z)
	if what.begins_with("crate:") and s == 1:
		var i := clampi(int(what.substr(6)), 0, TAKE.size() - 1)
		var cart: Array = (view.get("cart", []) as Array).duplicate()
		if cart.has(TAKE[i]) or cart.size() >= 3 or at.distance_to(Vector2(_crates[i].position.x, _crates[i].position.z)) > 3.0:
			return
		cart.append(TAKE[i])
		_show({"cart": cart})
		_everyone("", "%s on the handcart: %d of 3." % [TAKE_NAMES[TAKE[i]], cart.size()])
	elif what == "soldier" and s == 1 and int(view.get("pistol", 0)) == 0 and at.distance_to(Vector2(_hurt_man.position.x, _hurt_man.position.z)) < 4.0:
		_show({"pistol": 1})
		_arm_everybody("vis100", ["The wounded soldier", "I can't stand up. You can. ... Take it. There's a full one in it."])
	elif what.begins_with("lift:") and s == 2:
		var i := clampi(int(what.substr(5)), 0, 1)
		var w: Array = (view["wounded"] as Array).duplicate()
		if int(w[i]) != 0 or _carrier.has(who) or at.distance_to(Vector2(_wounded[i].position.x, _wounded[i].position.z)) > 3.5:
			return
		w[i] = 1
		_carrier[who] = i
		var c: Array = (view["carrying"] as Array).duplicate()
		c.append(who)
		_show({"wounded": w, "carrying": c})
		_tell(who, "The wounded soldier", ["Mind my leg. ... Mind it!", "Don't drop me. Please don't drop me."][i])
	elif what == "ambulance" and s == 2 and _carrier.has(who) and at.distance_to(WarTown.AMBULANCE) < 10.0:
		var i: int = _carrier[who]
		_carrier.erase(who)
		var w: Array = (view["wounded"] as Array).duplicate()
		w[i] = 2
		var c: Array = (view["carrying"] as Array).duplicate()
		c.erase(who)
		_show({"wounded": w, "carrying": c})
		_purse(5, "A wounded man in the ambulance")
	elif what == "woman" and s == 3 and int(view.get("woman", 0)) == 0 and at.distance_to(OLD_WOMAN) < 4.0:
		_show({"woman": 1})
		_everyone("The old woman on the bridge", "Not again. In forty-five they blew this bridge up with my father standing on it. I'm not moving.")
		_step = 2
		_t = 0.0
	elif what.begins_with("charge:") and s == 3:
		var i := clampi(int(what.substr(7)), 0, 3)
		var c: Node3D = town.era.charges[i]
		if view["charges"][i] or at.distance_to(Vector2(c.position.x, c.position.z)) > 3.5 or (_work.has(who) and _work[who][0] == i):
			return
		_work[who] = [i, 0.0]
		_hear("tick", c.position)
		at_work(who, "Pull the wires out and take the charge off", 5.0, Vector2(c.position.x, c.position.z))
		_tell(who, "", "Pulling the wires out, one at a time. You don't have to hold F: just stay close.")
	elif what == "well" and view["well"] and _near(who, WELL, 6.0):
		_tell(who, "At the bottom of the well", "A rope, and on it an old iron chest. Inside, wrapped in oilcloth: a crossbow bolt, a rusty key, a sabre's hilt, a medal and a Solidarity badge. Every age of this town is in there. Next, from the menu: Uncle's allotment, and then 1241, the Mongols at the gate.")
		Profile.reached("1241", 1)


## Down while carrying somebody: he's on the ground where you fell
func _down(who: int) -> void:
	if _carrier.has(who) and int(view["stage"]) == 2:
		_drop(who)
	super._down(who)


func _drop(who: int) -> void:
	if _carrier.has(who):
		var i: int = _carrier[who]
		_carrier.erase(who)
		var w: Array = (view["wounded"] as Array).duplicate()
		w[i] = 0
		var c: Array = (view["carrying"] as Array).duplicate()
		c.erase(who)
		var p := place_of(who)
		var at: Array = view.get("wounded_at", [[848, -293], [844, -283]]).duplicate(true)
		if p != Vector3.INF:
			at[i] = [p.x, p.z]
		_show({"wounded": w, "carrying": c, "wounded_at": at})


# ------------------------------------------------------------------ what everybody sees change
func _view_changed(was: Dictionary) -> void:
	if view["stage"] != was["stage"]:
		_show_stage_things(view["stage"])
		if int(view["stage"]) != 1:
			_cart = null
	if view.get("cart", []) != was.get("cart", []) or view["stage"] != was["stage"]:
		if is_instance_valid(_cart):
			WarTown.load_cart(_cart, view.get("cart", []))
		for i in TAKE.size():
			_crates[i].visible = int(view["stage"]) == 1 and not (view.get("cart", []) as Array).has(TAKE[i])
	if view.get("pusher", 0) != was.get("pusher", 0):
		_cart = null
	if bool(view.get("dark", false)) != bool(was.get("dark", false)):
		town.era.lights(0.0 if view["dark"] else 1.0, 0.0 if int(was["stage"]) == 0 else 2.5)
	if bool(view.get("strike", false)) and not bool(was.get("strike", false)):
		Sfx.burn(town.era.blaze(Vector3(447, town.floor_at(447, 292), 292)))
		if int(was["stage"]) != 0:
			sound("blast", Vector3(447, 10, 292), 6.0)
			town.walker.shake(0.5)
	if int(view.get("drone", 0)) != int(was.get("drone", 0)):
		_fly_drone(int(view["drone"]))
	if view.get("wounded", []) != was.get("wounded", []) or view.get("wounded_at", []) != was.get("wounded_at", []) or int(view.get("fallback", 0)) != int(was.get("fallback", 0)) or view["stage"] != was["stage"]:
		var w: Array = view.get("wounded", [0, 0])
		var at: Array = view.get("wounded_at", [[848, -293], [844, -283]])
		for i in _wounded.size():
			_wounded[i].visible = int(view["stage"]) == 2 and int(view.get("fallback", 0)) == 1 and int(w[i]) == 0
			_wounded[i].position = Vector3(at[i][0], town.floor_at(at[i][0], at[i][1]), at[i][1])
	if view.get("charges", []) != was.get("charges", []) or view["stage"] != was["stage"]:          # (on the bridge only while it's the bridge's turn)
		var ch: Array = view.get("charges", [])
		for i in mini(ch.size(), town.era.charges.size()):
			town.era.charges[i].visible = int(view["stage"]) == 3 and not ch[i]
	if bool(view.get("lit", false)) != bool(was.get("lit", false)):
		town.era.castle_lit(view["lit"])
	if bool(view.get("flag", false)) and not bool(was.get("flag", false)):
		town.era.raise_flag()
	if carrying() != (was.get("carrying", []) as Array).has(_me()):
		if not carrying():
			_dress()


## A drone across the sky: from the east, low over the station, and away
func _fly_drone(n: int) -> void:
	var d: Node3D = WarTown.drone()
	town.add_child(d)
	var a := Vector3(760, 70, 80) if n % 2 == 1 else Vector3(780, 80, -200)
	var b := Vector3(120, 55, 330) if n % 2 == 1 else Vector3(100, 60, -520)
	d.global_position = a
	Sfx.burn(d, "drone", 320.0, 2.0)
	var t := d.create_tween()
	t.tween_property(d, "global_position", b, 26.0)
	t.parallel().tween_method(func(_k: float) -> void: preload("res://scripts/machines.gd").move(d, 9.0, 0.0, 0.016), 0.0, 1.0, 26.0)
	t.tween_callback(d.queue_free)


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _train(dt)
		2: _road()
		3: _bridge(dt)
		4: _gate_stage()


func _train(_dt: float) -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Help unload. The handcart takes three things out of the six on the platform", "mark": [PLATFORM.x + ALONG.x * 17, PLATFORM.y + ALONG.y * 17]})
		Sfx.loop("radio", true, -6.0)
	elif _step == 1 and _t > 5.0:
		_step = 2
		_everyone("The President, on the station's loudspeakers", "People of Poland. Hold on. Look after each other. Wherever you are now, that is Poland, and that is where ...")
	elif _step == 2 and _t > 13.0:
		_step = 3
		_everyone("", "... and then only static.")
	elif _step == 3:
		var cart: Array = view.get("cart", [])
		if cart.size() >= 3 or _t > 95.0:
			_step = 4
			_t = 0.0
			while cart.size() < 3:                    # (whoever's left loads what's nearest)
				for k: String in TAKE:
					if not cart.has(k):
						cart = cart + [k]
						break
			_show({"cart": cart, "goal": "Listen", "mark": null, "drone": 1})
			_everyone("Somebody on the platform", "What's that humming? ... Up there. Everybody down!")
	elif _step == 4 and _t > 9.0:
		_step = 5
		_t = 0.0
		Sfx.loop("radio", false)
		_show({"dark": true, "strike": true})
		_hear("blast", Vector3(447, 10, 292))
		var p := _spawn("priest", PLATFORM + ALONG * -4.0, 0.3)
		_priest = p.id
		_way_i = 0
		_everyone("A priest with a storm lantern", "Stay close to the light, all of you. The Church of the Assumption. It's not far. Follow me, and bring the handcart.")
	elif _step == 5:
		if str(view["goal"]) == "Listen":
			_show({"goal": "Follow the priest's lantern to the church", "mark": [DOOR.x, DOOR.y]})
		_lead()
		_note("The church: %d m" % int(_left_of_way()))
		if fighters.has(_priest) and Vector2(fighters[_priest].global_position.x, fighters[_priest].global_position.z).distance_to(DOOR) < 4.0:
			_step = 6
			_t = 0.0
			for id: int in fighters:
				if fighters[id].d["how"] == "":
					fighters[id].post = paths.place(paths.nearest(Vector3(DOOR.x - 6 + randf_range(-5, 5), 0, DOOR.y + randf_range(-6, 6))))
			_everyone("The priest", "In you go. There's soup, and the chapel's warm. In the Polish chapel they're writing the names of the missing on the wall.")
			_show({"goal": "There's a wounded soldier by the door", "mark": [_hurt_man.position.x, _hurt_man.position.z], "note": "", "church": 1})
	elif _step == 6 and int(view.get("pistol", 0)) == 1:
		_step = 7
		_t = 0.0
		_purse(10, "You got everybody to the church")
		_show({"goal": "Rest by the door and eat something (R). They'll call you in a moment", "mark": null})
	elif _step == 7 and _t > 22.0:
		_step = 8
		_t = 0.0
		_everyone("A soldier at the back", "The road's still open in the east. There are people on it. Who can walk?")
	elif _step == 8 and _t > 8.0:
		_begin(2)


## The priest goes from corner to corner, waiting for whoever's behind; everybody walks after his lantern
func _lead() -> void:
	if not fighters.has(_priest):
		return
	var pr: Fighter = fighters[_priest]
	var here := Vector2(pr.global_position.x, pr.global_position.z)
	if _way_i < TO_CHURCH.size() and here.distance_to(TO_CHURCH[_way_i]) < 3.5:
		_way_i += 1
	var behind := 1e9
	for k in standing():
		var p := place_of(k)
		behind = minf(behind, Vector2(p.x, p.z).distance_to(here))
	var goal: Vector2 = TO_CHURCH[mini(_way_i, TO_CHURCH.size() - 1)]
	pr.post = pr.global_position if behind > 30.0 else paths.place(paths.nearest(Vector3(goal.x, 0, goal.y)))
	view["mark"] = [here.x, here.y]
	var n := 0
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.d["how"] != "" or f.kind == "priest":
			continue
		n += 1
		var back := pr.global_basis.z * (2.5 + 1.1 * float(n / 3)) + pr.global_basis.x * (float(n % 3) - 1.0) * 1.3
		if (Engine.get_physics_frames() + n) % 20 == 0:
			f.post = paths.place(paths.nearest(pr.global_position + back))


func _left_of_way() -> float:
	if not fighters.has(_priest):
		return 0.0
	var p: Vector3 = fighters[_priest].global_position
	var d := Vector2(p.x, p.z).distance_to(TO_CHURCH[mini(_way_i, TO_CHURCH.size() - 1)])
	for i in range(_way_i, TO_CHURCH.size() - 1):
		d += TO_CHURCH[i].distance_to(TO_CHURCH[i + 1])
	return d


func _road() -> void:
	_people_on_the_road()
	if _step == 0:
		_step = 1
		_show({"goal": "Hold the road while the people get past. Buy them minutes", "mark": null, "fallback": 0, "wounded_at": [[848, -293], [844, -283]]})
	elif _step == 1 and _t > 24.0:
		_step = 2
		_t = 0.0
		_everyone("Sergeant Kowalczyk", "Movement past the railway! A patrol, on foot. Let them come into the light.")
		_show({"goal": "Hold the road"})
		_wave({"soldier": 4}, EAST, 8.0)
	elif _step == 2 and (_t > 100.0 or (_t > 10.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_everyone("Sergeant Kowalczyk", "Engine! A scout car, and men behind it. Rifles won't do much to it: get round its side, or get the hunter's rifle on it.")
		_wave({"soldier": 4}, EAST, 8.0)
		_perch("soldier", Vector2(826, -292), 1)
		_spawn("scout", EAST, 2.0)
	elif _step == 3 and (_t > 200.0 or (_t > 10.0 and _scouts() == 0 and _foes() <= 2)):
		_step = 4
		_t = 0.0
		_purse(15, "The road held")
		_everyone("Sergeant Kowalczyk", "That's bought us ten minutes. Fall back! Two of ours are hit: carry them to the ambulance. I'll cover you.")
		_show({"goal": "Carry the wounded to the ambulance", "mark": [WarTown.AMBULANCE.x, WarTown.AMBULANCE.y], "fallback": 1})
	elif _step == 4:
		for who: int in _carrier.keys():                   # somebody left the game carrying one: he's put down where they were
			if who != 1 and not town.together._here.has(who):
				_drop(who)
		var w: Array = view["wounded"]
		_note("Wounded in the ambulance: %d of 2" % w.count(2))
		if _t > 300.0 and w.count(2) < 2:                 # (and in the end the ambulance crew go for them themselves)
			_carrier.clear()
			_show({"wounded": [2, 2], "carrying": []})
			_everyone("The ambulance driver", "Leave it, I'll get them myself. Go!")
			w = view["wounded"]
		if _foes() < 3 and _gates_t < _all:            # they keep coming, a few at a time
			_gates_t = _all + 24.0
			_wave({"soldier": 2}, EAST, 6.0)
		if w.count(2) == 2:
			_step = 5
			_t = 0.0
			_everyone("The ambulance driver", "Got them. I'm going for the bridge, and so should you. Everybody back!")
			_show({"goal": "Back to the Zamkowy bridge", "mark": null, "note": ""})
	elif _step == 5 and _t > 8.0:
		_begin(3)
	if _step >= 2 and _step <= 3:
		_note("%d of them   ·   %d people got past" % [_foes(), _passed])


func _scouts() -> int:
	var n := 0
	for id: int in fighters:
		n += int(fighters[id].kind == "scout")
	return n


## People coming in from the east in twos and threes, and going on west to the bridge
func _people_on_the_road() -> void:
	_folk_t -= get_physics_process_delta_time()
	if _step >= 1 and _step <= 4 and _folk_t <= 0.0:
		_folk_t = 14.0
		for i in randi_range(2, 3):
			var f := _spawn("man" if randf() < 0.5 else "woman", EAST + Vector2(-20, -4), 3.0)
			f.post = paths.place(paths.nearest(Vector3(560, 0, -316)))
	for id: int in fighters.keys():
		if not fighters.has(id):
			continue
		var f: Fighter = fighters[id]
		if f.d["how"] == "" and not f.down and f.global_position.x < 600.0:
			_passed += 1
			f.queue_free()
			fighters.erase(id)
			for p: int in town.together._here:
				_s_gone.rpc_id(p, id)


## Five seconds' work for each charge, and you have to stay with it
func _charges(dt: float) -> void:
	for who: int in _work.keys():
		var i: int = _work[who][0]
		var c: Node3D = town.era.charges[i]
		var p := place_of(who)
		if p == Vector3.INF or Vector2(p.x, p.z).distance_to(Vector2(c.position.x, c.position.z)) > 3.2 or view["charges"][i]:
			_work.erase(who)
			at_work(who)
			if p != Vector3.INF:
				_tell(who, "", "You let go of it.")
			continue
		_work[who][1] = float(_work[who][1]) + dt
		if float(_work[who][1]) >= 5.0:
			_work.erase(who)
			at_work(who)
			var ch: Array = (view["charges"] as Array).duplicate()
			ch[i] = true
			_show({"charges": ch})
			_hear("tick", c.position)
			_everyone("", "A charge off the bridge: %d of 4." % ch.count(true))


func _bridge(dt: float) -> void:
	_charges(dt)
	if _step == 0:
		_step = 1
		_show({"goal": "There's an old woman in the middle of the bridge", "mark": [OLD_WOMAN.x, OLD_WOMAN.y]})
	elif _step == 2:
		_step = 3
		_t = 0.0
		_everyone("Lieutenant Rak", "Leave those! ... She won't move, will she. Fine. Fine! Take them off, and be quick about it. Red wires first.")
		_show({"goal": "Take the four charges off the bridge", "mark": null})
		_wave({"soldier": 3}, RONDO + Vector2(170, 14), 8.0)
		_gates_t = _all + 25.0
	elif _step == 3:
		var ch: Array = view["charges"]
		_note("Charges off: %d of 4" % ch.count(true))
		if _foes() < 5 and _gates_t < _all:
			_gates_t = _all + 24.0
			_wave({"soldier": 3}, RONDO + Vector2(160, 14), 8.0)
		if ch.count(true) == 4:
			_step = 4
			_t = 0.0
			_everyone("Lieutenant Rak", "Then we hold it. Here they come, with the car!")
			_show({"goal": "Hold the bridge"})
			_wave({"soldier": 6}, RONDO + Vector2(150, 18), 8.0)
			_perch("soldier", Vector2(200, -345), 1)
			_spawn("scout", RONDO + Vector2(190, 14), 2.0)
	elif _step == 4:
		_note("%d of them left" % _foes())
		if _t > 10.0 and (_foes() == 0 or _t > 220.0):
			_step = 5
			_t = 0.0
			_purse(20, "The bridge still stands")
			_show({"lit": true, "goal": "", "note": ""})
			_everyone("The old woman on the bridge", "Look. Up there. Somebody's lighting the castle's windows.")
	elif _step == 5 and _t > 12.0:
		_begin(4)


func _gate_stage() -> void:
	if _step < 50:
		view["gate"] = maxf(0.0, _gate / GATE_HP)
	if _step == 0:
		_step = 1
		_arm_everybody("ukm", ["Captain Sowa", "There's one machine gun and not much for it. Short bursts. The barricade's in the gate; the sandbags hold the south."])
		_show({"goal": "Get ready: the armoury and the kitchen are in the yard", "mark": [62.6, -393.6]})
	elif _step == 1:
		_note("They'll try before dawn: %d" % maxi(0, int(50.0 - _t)))
		if _t > 16.0 and not view.has("legend"):
			_show({"legend": 1})
			_everyone("An old man by the well", "In 1241 the Mongols stood where they'll stand. One arrow from these walls killed their leader. They carved his head in stone. It's in the museum over the river.")
		if _t > 34.0 and not view.has("brussels"):         # (five years later: 2032)
			_show({"brussels": 1})
			_everyone("The radio in the castle kitchen", "... and in Brussels they have announced a European artificial intelligence, to put an end to wars and to queues. It will have no switch, because it will never need one. And now, the weather.")
		if _t > 50.0:
			_step = 2
			_t = 0.0
			_show({"goal": "Hold the gate", "mark": [94.0, -417.0]})
			_wave({"soldier": 8}, RONDO, 8.0)
	elif _step == 2 and (_t > 100.0 or (_t > 10.0 and _foes() <= 2)):
		_step = 3
		_t = 0.0
		_everyone("Captain Sowa", "Mortars! Keep moving, don't bunch up. And here's the car: let it come close, it's blind on its sides.")
		_wave({"soldier": 6}, RONDO, 7.0)
		_spawn("scout", RONDO + Vector2(12, 4), 2.0)
	elif _step == 3 and (_t > 120.0 or (_t > 10.0 and _foes() <= 2)):
		_step = 4
		_t = 0.0
		_everyone("Captain Sowa", "The last of them. Hold on: it's nearly light.")
		_wave({"soldier": 6}, RONDO + Vector2(0, 30), 8.0)
	elif _step == 4 and _t > 10.0 and (_foes() == 0 or _t > 200.0):
		_step = 50
		_t = 0.0
	elif _step == 50:                                      # dawn
		_step = 51
		_t = 0.0
		for k: int in _downs.keys():
			if k > 0:
				_raise(k, 60.0)
		_downs.clear()
		_clear(false)
		_show({"goal": "", "mark": null, "hour": "dawn", "downs": [], "flag": true})
		_everyone("", "Somebody's found a white tablecloth in the brewery, and somebody else a red banner in the chapel.")
	elif _step == 51:
		_ring()
		if _t > 12.0 and not view.has("count"):
			_show({"count": 1})
			_everyone("Captain Sowa", "Four hundred mouths. Food for five days. ... Who here can grow a potato?")
		if _t > 22.0:
			_step = 52
			_t = 0.0
			_shut(false)
			_purse(40, "The flag is up on the castle")
			_show({"party": true, "gate": -1.0, "note": "", "goal": "", "well": true, "end": {"saved": _passed, "killed": _killed, "secs": int(_all), "bank": town.gold}})
			var i := 0
			for id: int in fighters:
				var f: Fighter = fighters[id]
				var a := TAU * i / 14.0
				f.post = paths.place(paths.nearest(Vector3(60 + cos(a) * 9.5, 0, -405 + sin(a) * 6.0)))
				i += 1
	elif _step == 52:
		_ring()
		return
	if _step >= 2 and _step <= 4:
		_note("%d of them" % _foes())
	if _step >= 3 and _step <= 4:
		_shells(get_physics_process_delta_time())


## Mortar bombs, every few seconds, somewhere near one of you: listen for the whistle and move
func _shells(dt: float) -> void:
	_shell_t -= dt
	if _shell_t > 0.0:
		return
	_shell_t = randf_range(7.0, 12.0)
	var who := standing()
	if who.is_empty():
		return
	var p := place_of(who.pick_random())
	var at := p + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8))
	at.y = town.floor_at(at.x, at.z)
	_hear("whistle", at + Vector3.UP * 20.0)
	await get_tree().create_timer(1.5, false, true).timeout
	if is_inside_tree() and int(view["stage"]) == 4 and _step < 50:
		boom(at, 42.0, 7.0)


## The castle chapel's little bell, and then one by one the churches of the town answer
func _ring() -> void:
	_bells_t += get_physics_process_delta_time()
	if _bells_t < 2.8 or _t > 70.0:
		return
	_bells_t = 0.0
	var at: Array[Vector3] = [Vector3(64, 14, -420)]
	if _t > 6.0:
		at.append(Vector3(22, 30, -4))                 # St James's
	if _t > 11.0:
		at.append(Vector3(40, 30, 110))                # the Assumption
	if _t > 16.0:
		at.append(Vector3(-40, 25, -60))
	_hear("bell", at.pick_random())


func _feast() -> void:
	Sfx.loop("feast", true)
	Sfx.loop("crowd", true)
	Sfx.near("cheer")
	town.era.feast()
	town.era.lights(1.0, 6.0)
	screen.title("The Fall.  Bread and salt", "The captain meets you at the gate with a loaf and a pinch of salt")
	Profile.won("fall")
	Profile.reached("allotment", 1)                    # (every computer: what comes next is open now)
	Profile.reached("1241", 1)
	Profile.data["fall_cart"] = view.get("cart", [])          # (Uncle's allotment remembers what came on the handcart)
	Profile.save()
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func _crowd_at() -> Vector2:
	return Vector2(60, -405)


func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4:
			f.folk.hold("")
			_enjoy(f.folk, id)
	if randf() < 0.35:
		sound("cheer", Vector3(60, 11, -405))


func end_words(e: Dictionary) -> String:
	var cart: Array = view.get("cart", [])
	var left := TAKE.filter(func(k: String) -> bool: return not cart.has(k))
	var W := preload("res://scripts/data/words.gd")
	var names := func(a: Array) -> String: return ", ".join(a.map(func(k: String) -> String: return W.of(TAKE_NAMES[k].to_lower()) if TAKE_NAMES.has(k) else W.of(k)))
	return (W.of("%d people came in on the road from the east while you held it.\n%d soldiers from three armies didn't get past.\nIt took you %s.\n\n" % [e["saved"], e["killed"],
		"1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ W.of("On the handcart: %s. Left on the platform: %s. People will remember.\n\n" % [names.call(cart), names.call(left)])
		+ W.of("WHAT'S TRUE\nThe castle stands where the road from the east meets the bridge into the town. In 1945 the retreating army really did blow up the Zamkowy bridge. The Church of the Assumption has a Polish Chapel, and the town's patron is St Marcellus. The war is a story that hasn't happened.\n\n")
		+ W.of("Something's down the castle well. Esc to leave."))
