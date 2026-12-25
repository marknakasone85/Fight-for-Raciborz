extends "res://scripts/level.gd"
## 1241: the Mongols at Racibórz. Four stages: the market, the bridge, the gate, the arrow; then the feast.
## The shared parts (fighting, shops, food, traps, horses, Wi-Fi) are in level.gd.

const WEST := Vector2(-82, -34)
const SOUTH := Vector2(-12, 112)
const EAST := Vector2(104, -4)

var _granny: Node3D
var _granny_t := 0.0
var _road_t := 0.0


func _init() -> void:
	ONE_SIDE = [2]                    # (behind the people on the road, not in front of them)
	NAME = "1241"
	SUBTITLES = ["", "Racibórz, January 1241", "Before dark", "After dark", "The last hour of the night"]
	HOURS = ["day", "day", "dusk", "night", "night"]
	DRUM_STAGES = [2, 3, 4]
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(300, 140, -300), "to": V.call(160, 90, -120), "look": V.call(0, 10, 20), "secs": 9.0, "title": "Racibórz, January 1241",
			"text": "A wooden town behind a palisade: a market, the church of St James, and the duke's castle over the frozen Oder. From the east comes news of an army nobody here has ever seen."},
			{"from": V.call(-40, 30, -40), "to": V.call(-10, 18, -20), "look": V.call(22, 10, -4), "secs": 8.0, "title": "A young town",
			"text": "Racibórz has been a town for only twenty-four years: Duke Kazimierz of Opole gave it its charter in 1217, and invited settlers to come and build."},
			{"from": V.call(140, 50, -300), "to": V.call(110, 30, -360), "look": V.call(60, 10, -430), "secs": 8.0, "title": "Duke Mieszko the Fat",
			"text": "The castle belongs to Duke Mieszko, Kazimierz's son, called the Fat. He is young, and he will ride to Legnica in April."}],
		2: [{"from": V.call(60, 60, -120), "to": V.call(130, 35, -230), "look": V.call(190, 6, -300), "secs": 8.0, "title": "The Mongols",
			"text": "Riders from the steppe, thousands of them, who have burned Kraków and crossed the Vistula. The town can't be held. Everybody goes to the castle, over the river."}],
		3: [{"from": V.call(220, 60, -360), "to": V.call(160, 30, -400), "look": V.call(115, 10, -419), "secs": 8.0, "title": "The castle",
			"text": "The castle on its island has one way in: the gate. The Mongols have come round it on every side."}],
		4: [{"from": V.call(70, 30, -380), "to": V.call(55, 20, -415), "look": V.call(47, 4, -431), "secs": 8.0, "title": "The legend",
			"text": "The story goes that one arrow from these walls killed their leader, and that they carved his head in stone. The well in the yard is older than the story."}],
		"end": [{"from": V.call(40, 90, -300), "to": V.call(60, 50, -360), "look": V.call(60, 10, -405), "secs": 8.0, "title": "The castle holds",
			"text": "In April the Mongols beat the Polish knights at Legnica. The next year they went home. Racibórz castle never fell to them."}],
	}
	STAGES = ["", "The market", "The bridge", "The gate", "The arrow"]
	GATE_HP = 1500.0
	START_GOLD = 40
	GOODS = {
		"pierogi": ["St Hyacinth's pierogi", 6, "+45 food, +40 health"],
		"spear": ["Spear", 15, "long reach"], "bow": ["Hunting bow", 25, "from far away"], "mace": ["Mace", 35, "goes through armour"], "sword": ["Knight's sword", 40, "quick"],
		"hat": ["Kettle hat", 25, "14% less harm"], "shield": ["Shield with the Silesian eagle", 30, "hold the right button behind it"], "mail": ["Mail shirt", 80, "38% less harm"],
		"bread": ["Bread", 3, "fills you up (+40 food, +22 health)"], "cheese": ["Smoked cheese", 5, "+30 food, +35 health"], "honey": ["Honey", 8, "+15 food, +60 health"],
		"beer": ["Beer", 4, "+10 food, and courage for a minute"], "herbs": ["Healer's herbs", 10, "+80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"],
		"pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "cheese": [30.0, 35.0], "honey": [15.0, 60.0], "beer": [10.0, 12.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"smith": {"name": "Bolko the smith, ul. Długa", "at": Vector2(-24.6, 28), "who": ["smith", -28.6, 28.0, 90.0], "say": "Iron first, talking after.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail", "garlic", "fence"], "from": 1, "to": 1},
		"hunter": {"name": "Lasota the hunter", "at": Vector2(-7.0, 16.2), "who": ["bowman", -8.5, 12.8, 205.0], "say": "A bow is for people who like to stay alive.", "goods": ["bow", "spear"], "from": 1, "to": 1},
		"market": {"name": "The market women", "at": Vector2(6.7, 22.2), "who": ["woman", 5.6, 18.8, 163.0], "say": "Eat. Nobody ever won anything hungry.", "goods": ["bread", "cheese", "honey", "beer"], "from": 1, "to": 1},
		"healer": {"name": "Ofka the healer, by St James's", "at": Vector2(29.5, 2.8), "who": ["woman", 32.6, 0.8, 238.0], "say": "Tastes like a ditch. Works.", "goods": ["herbs", "bread"], "from": 1, "to": 1},
		"fletcher": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["bowman", 63.2, -389.6, 8.0], "say": "Whatever we've got. Pay if you live.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail", "garlic", "fence", "pitch"], "from": 2, "to": 4},
		"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "The soup's gone. There's bread.", "goods": ["bread", "cheese", "honey", "beer", "herbs"], "from": 2, "to": 4},
	}
	WELL = Vector2(47.0, -431.0)
	BELL = Vector2(64.0, -417.0)


func _level_ready() -> void:
	_granny = _stand("woman", Vector2(198.6, -314.0), 200.0, 4)
	var b: Vector3 = town.head["decks"][0]["pts"].map(func(p: Array) -> Vector3: return Vector3(p[0], p[1], p[2]))[3]
	_granny.position.y = b.y


func _level_process(dt: float, me: Vector3) -> void:
	_granny_t -= dt
	if _granny_t < 0.0 and me.distance_to(_granny.position) < 6.0 and int(view["stage"]) < 4:
		_granny_t = 40.0
		screen.say("The old woman on the bridge", ["I've crossed this bridge for seventy years. Let them go round.", "Mongols? I've buried three husbands. Mind the ice.", "You go. I'm waiting for the fish."][randi() % 3])


func _late(_id: int, mine: Dictionary) -> void:
	if int(view["stage"]) >= 3 and not mine["arms"].has(11):
		mine["arms"].append(11)


func _gated(s: int) -> bool:
	return s >= 3


func _stage_start(s: int) -> void:
	if s <= 2:
		_saved = 0
		_alive = 14
	elif _saved < 0:
		_saved = 11
		_alive = 11
	_shut(s >= 3)
	_gate = GATE_HP if s < 4 else GATE_HP * 0.7


func _stage(s: int) -> void:
	match s:
		1:
			for i in 14:
				_spawn("man" if i % 2 == 0 else "woman", Vector2(4, 10), 24.0).post = Vector3.INF
			for q: Vector2 in [Vector2(-14, 8), Vector2(20, 26)]:
				_spawn("guard", q, 0.5).post = Vector3(q.x, 0, q.y)
			_spawn("captain", Vector2(-3, 33), 0.5).post = Vector3(-3, 0, 33)
			_everyone("The captain of the castle", "Racibórz, January 1241. Scouts from the east, they say. Buy yourself something better than that axe.")
		2:
			for i in 14:
				var f := _spawn("man" if i % 2 == 0 else "woman", Vector2(12, -62), 9.0)
				f.set_meta("go", i * 1.3)
			for i in 2:
				_spawn("guard", Vector2(4, -52), 3.0)
			_spawn("captain", Vector2(20, -80), 1.0)
			_everyone("The captain", "The town can't be held. Everybody to the castle! You: stay behind them and keep the riders off.")
		3, 4:
			for q: Vector2 in [Vector2(108, -415), Vector2(108, -423)]:
				_spawn("guard", q, 0.5).post = Vector3(q.x, 0, q.y)
			_spawn("captain", Vector2(110, -419), 0.5).post = Vector3(110, 0, -419)
			for z: float in [-425.0, -409.5]:
				var b := _spawn("bowman", Vector2(118.6, z), 0.0)
				b.global_position = Vector3(119.9, town.era.deck_y(z), z)
				b.post = b.global_position
			for i in mini(_saved, 11):
				var f := _spawn("man" if i % 2 == 0 else "woman", Vector2(66, -404), 7.0)
				f.post = f.global_position
			for k in [1] + town.together._here.keys():
				var mine := _kit_of(k)
				if not mine["arms"].has(11):
					mine["arms"].append(11)
					_give(k, mine, 11)
			_everyone("The captain", "Take a bow, everybody, and get up on the platforms." if s == 3 else "They're coming back, and this time he's with them. Look: the one with the red plume.")


func _cast_at(stage: Variant) -> Vector3:          # (the second stage begins on the Rynek, but you get up by the last of the people)
	return paths.place(paths.nearest(Vector3(-5, 0, 40))) if typeof(stage) == TYPE_INT and stage == 2 else super(stage)


func _home() -> Vector3:
	var s: int = view["stage"]
	var at := Vector2(-5, 40) if s < 2 else Vector2(84, -405)
	if s == 2 and _step < 10:                               # by the last of the people still on the road
		for id: int in fighters:
			if fighters[id].d["how"] == "" and not inside(fighters[id].global_position):
				return paths.place(paths.nearest(fighters[id].global_position + Vector3(2, 0, 2)))
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _use(who: int, what: String) -> void:
	if what == "well" and view["well"] and _near(who, WELL, 6.0):
		_everyone("Lasota the hunter", "There's a chest down there. The old duke's crossbow, and three bolts. My grandfather swore it never missed.")
		var mine := _kit_of(who)
		if not mine["arms"].has(1):
			mine["arms"].append(1)
		_give(who, mine, 1)
		_bolts_for(who, 3)
		if _step < 20:
			_step = 20
			_t = 0.0
	elif what == "bell" and view["bell"] and _near(who, BELL, 6.0):
		_step = 30
		_t = 0.0


func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _market()
		2: _bridge(dt)
		3: _siege()
		4: _arrow_stage()


func _market() -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Buy something to fight with. The smith is at the corner of ul. Długa", "mark": [-24.6, 28.0]})
	elif _step == 1:
		var bought := false
		for k: String in _kits:
			bought = bought or _kits[k]["arms"].size() - int(_kits[k].get("kept", 0)) > 1 or _kits[k]["shield"] or _kits[k]["mail"] or _kits[k]["hat"]
		if (bought and _t > 16.0) or _t > 70.0:
			_step = 2
			_t = 0.0
			_hear("horn", Vector3(-120, 20, -70))
			_everyone("The captain", "Riders, from the west gate! Everybody to St James's! You, with me!")
			_show({"goal": "Defend the market", "mark": null})
			for id: int in fighters:
				if fighters[id].d["how"] == "":
					fighters[id].post = paths.place(paths.nearest(Vector3(34 + randf_range(-5, 5), 0, -10 + randf_range(-6, 6))))
			_wave({"rider": 2, "raider": 3}, WEST)
	elif _step == 2 and (_t > 50.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_hear("horn", Vector3(-20, 20, 160))
		_everyone("The captain", "More of them, from the south! Mind the archers!")
		_wave({"raider": 4, "archer": 2}, SOUTH)
	elif _step == 3 and (_t > 60.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_hear("horn", Vector3(150, 20, -16))
		_everyone("The captain", "From the east too. That one's in iron: a mace, if you've got one!")
		_wave({"rider": 2, "raider": 3, "heavy": 1}, EAST)
	elif _step == 4 and _t > 6.0 and (_foes() == 0 or _t > 150.0):
		_step = 5
		_t = 0.0
		_purse(15, "The market held")
		_everyone("The captain", "That was only the front of it. The whole valley's burning. We go to the castle, now.")
		_show({"goal": "Get your breath back. Eat something", "note": ""})
	elif _step == 5 and _t > 14.0:
		_begin(2)
		return
	if _step >= 2 and _step <= 4:
		_note("%d of them left" % _foes())


func _bridge(dt: float) -> void:
	var on_road := 0
	var last := Vector3.INF
	var front := false
	for id: int in fighters.keys():
		var f: Fighter = fighters[id]
		if f.down or f.d["how"] != "":
			continue
		if f.has_meta("go") and _t > float(f.get_meta("go")) + 3.0:
			f.remove_meta("go")
			f.post = Vector3(66 + (id * 7) % 12, 0, -404 + (id * 5) % 10)
		if inside(f.global_position):
			if not f.has_meta("in"):
				f.set_meta("in", true)
				_saved += 1
		else:
			on_road += 1
			front = front or f.global_position.z < -225.0
			if last == Vector3.INF or f.global_position.z > last.z:
				last = f.global_position
	for id: int in fighters:                                   # the guards stay with the last of them, the captain goes ahead
		var f: Fighter = fighters[id]
		if f.kind == "guard" and last != Vector3.INF:
			f.post = last + Vector3(1.5 if id % 2 == 0 else -1.5, 0, 2.5)
		elif f.kind == "captain":
			f.post = Vector3(110, 0, -419)
	_road_t += dt
	if _step == 0:
		_step = 1
		_road_t = 0.0
		_show({"goal": "Get the people over the bridge and into the castle"})
	elif _step == 1 and _t > 16.0:
		_step = 2
		_wave({"raider": 4}, Vector2(-34, 6), 5.0)
		_everyone("The captain", "Behind you!")
	elif _step == 2 and _t > 52.0:
		_step = 3
		_hear("horn", Vector3(20, 20, -20))
		_wave({"rider": 2, "archer": 2}, Vector2(10, -40), 6.0)
	elif _step == 3 and front:
		_step = 4
		_t = 0.0
		_hear("groan", Vector3(186, 3, -290))
		_everyone("Somebody on the bridge", "There's something in the water. Mother of God, there's people in the water!")
		for q: Vector2 in [Vector2(176, -286), Vector2(180, -289), Vector2(202, -288), Vector2(208, -290), Vector2(188, -334), Vector2(212, -332)]:
			_wave({"utopek": 1}, q, 1.5)
			_hear("splash", Vector3(q.x, 1, q.y))
	elif _step == 4 and _t > 34.0:
		_step = 5
		_t = 0.0
		_everyone("The captain", "Utopki! The drowned. The river gives them back when there's war. Keep them off the people!")
		_wave({"raider": 4, "heavy": 1}, Vector2(74, -170), 6.0)
	elif _step == 5 and _t > 30.0:
		_step = 6
		_t = 0.0
		for q: Vector2 in [Vector2(180, -288), Vector2(206, -289), Vector2(210, -331), Vector2(190, -333)]:
			_wave({"utopek": 1}, q, 1.5)
			_hear("splash", Vector3(q.x, 1, q.y))
	if _step < 10:
		_note("%d safe   ·   %d on the road" % [_saved, on_road])
		view["mark"] = [last.x, last.z] if last != Vector3.INF else null
		if _road_t > 330.0 and on_road > 0:          # whoever's still out there now has been lost to the dark
			for id: int in fighters.keys():
				if fighters.has(id) and fighters[id].d["how"] == "" and not inside(fighters[id].global_position):
					_take(id, 999.0, Vector3.RIGHT, 0)
			on_road = 0
		if on_road == 0 and _t > 3.0 and _step > 0:
			_step = 10
			_t = 0.0
			_everyone("The captain", "That's everybody. Now you! Run, we're shutting the gate!")
			_show({"goal": "Get inside the castle", "mark": [108.0, -419.0]})
	elif _step == 10:
		_note("%d saved" % _saved)
		var all_in := true
		for k in standing():
			all_in = all_in and inside(place_of(k))
		if all_in or _t > 60.0:
			_step = 11
			_t = 0.0
			for k in standing():
				if not inside(place_of(k)):
					_raise(k, 80.0)
			_shut(true)
			_clear(false)
			_purse(10 + _saved, "%d people saved" % _saved)
			_everyone("The captain", "Shut it! ... Good. Now they'll have to knock.")
			_show({"goal": "The gate is shut", "mark": null})
	elif _step == 11 and _t > 7.0:
		_begin(3)


func _siege() -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Get ready. Bread and iron are in the yard; the platforms are by the gate", "mark": [118.0, -409.0]})
	elif _step == 1:
		_note("They'll be here in %d" % maxi(0, int(38.0 - _t)))
		if _t > 38.0:
			_step = 2
			_t = 0.0
			_hear("horn", Vector3(200, 20, -420))
			_show({"goal": "Hold the gate", "mark": [118.0, -409.0]})
			_wave({"raider": 6, "archer": 3}, Vector2(196, -420), 8.0)
	elif _step == 2 and (_t > 80.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_hear("horn", Vector3(200, 20, -420))
		_everyone("The captain", "They've built a ram. It's nothing without the men who push it: shoot the men!")
		_wave({"raider": 6, "archer": 3, "heavy": 1}, Vector2(192, -420), 5.0)
		_spawn("ram", Vector2(188, -419), 1.0)
	elif _step == 3 and (_t > 100.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_hear("horn", Vector3(200, 20, -420))
		_hear("groan", Vector3(160, 8, -420))
		_everyone("Lasota the hunter", "The noise has brought the drowned up the hill. They don't care whose side they're on. They only like the living.")
		_wave({"raider": 4, "archer": 4, "heavy": 2, "rider": 2}, Vector2(196, -420), 8.0)
		_wave({"utopek": 5}, Vector2(186, -395), 6.0)
	elif _step == 4 and _t > 8.0 and (_foes() == 0 or _t > 150.0):
		_step = 5
		_t = 0.0
		_purse(20, "The gate held" if _gate > 0.0 else "The yard held")
		_everyone("The captain", "They're pulling back. ... No. They're making room for somebody.")
		_show({"goal": "Eat, and see to the gate"})
	elif _step == 5 and _t > 13.0:
		_begin(4)
		return
	if _step >= 2 and _step <= 4:
		_note("%d of them left" % _foes())
	view["gate"] = maxf(0.0, _gate / GATE_HP)


func _arrow_stage() -> void:
	if _step < 50:
		view["gate"] = maxf(0.0, _gate / GATE_HP)
	if _step == 0:
		_step = 1
		var c := _spawn("chief", Vector2(182, -421), 0.5)
		c.hunt = false
		c.post = c.global_position
		_chief = c.id
		for q: Vector2 in [Vector2(178, -415), Vector2(178, -427)]:
			var h := _spawn("heavy", q, 0.5)
			h.hunt = false
			h.post = h.global_position
		_hear("horn", Vector3(190, 20, -420))
		_wave({"raider": 3, "archer": 2}, Vector2(170, -419), 7.0)
	elif _step == 1 and _t > 5.0:
		_step = 10
		_t = 0.0
		_everyone("Lasota the hunter", "Our arrows don't reach him, and when they do they bounce. But there's an old story about the well in this yard.")
		_show({"goal": "Go down the well in the castle yard", "mark": [WELL.x, WELL.y], "well": true})
	elif _step == 20:
		_step = 21
		_show({"goal": "He won't come near while it's quiet. Ring the chapel bell", "mark": [BELL.x, BELL.y], "bell": true})
	elif _step == 30:
		_step = 31
		_t = 0.0
		_show({"goal": "He's coming to see who rings. To the platforms. One shot", "mark": [128.0, -419.0], "bell": false})
		_everyone("The captain", "The dead stop when it rings. And look: he's riding in!")
	elif _step == 31:
		if int(_t / 2.6) != int((_t - 0.017) / 2.6) or _t < 0.03:
			if _t < 17.0:
				_hear("bell", Vector3(BELL.x, 14, BELL.y))
		if fighters.has(_chief):
			var c: Fighter = fighters[_chief]
			c.post = paths.place(paths.nearest(Vector3(134, 0, -419)))
			if (c.global_position.distance_to(c.post) < 3.0 or _t > 40.0) and not c.has_meta("came"):          # (or he's got into the yard, and can't)
				c.set_meta("came", _t)
				_hear("shout", c.heart())
			if c.has_meta("came") and _t > float(c.get_meta("came")) + 24.0:
				c.remove_meta("came")
				c.post = Vector3(182, 0, -421)
				_step = 21
				_everyone("Lasota the hunter", "He's turning back. Ring it again! I'll find you more bolts.")
				for k in [1] + town.together._here.keys():
					if _kit_of(k)["arms"].has(1):
						_bolts_for(k, 3)
				_show({"goal": "Ring the chapel bell again", "mark": [BELL.x, BELL.y], "bell": true})
	elif _step == 50:                                          # the arrow has found him
		_step = 51
		_t = 0.0
		for k: int in _downs.keys():
			if k > 0:
				_raise(k, 60.0)
		_downs.clear()
		for id: int in fighters.keys():
			if not fighters.has(id):
				continue
			var f: Fighter = fighters[id]
			if f.kind == "utopek" or f.kind == "ram":
				_take(id, 9999.0, Vector3.RIGHT, 0)
			elif f.d["side"] == 1:
				f.fleeing = true
				f.post = Vector3(300, 0, -426)
		_everyone("Lasota the hunter", "... In the throat. Just like my grandfather said.")
		_show({"goal": "", "mark": null, "bell": false, "well": false, "hour": "dawn", "downs": []})
	elif _step == 51 and _t > 9.0:
		_step = 52
		_clear(false)
		_shut(false)
		_purse(40, "The castle holds")
		var bank: int = town.gold
		_show({"party": true, "gate": -1.0, "note": "", "goal": "", "end": {"saved": _saved, "killed": _killed, "secs": int(_all), "bank": bank}})
		var i := 0
		for id: int in fighters:                                 # everybody to the tables
			var f: Fighter = fighters[id]
			if f.kind != "bowman":
				var a := TAU * i / 14.0
				f.post = paths.place(paths.nearest(Vector3(60 + cos(a) * 9.5, 0, -405 + sin(a) * 6.0)))
				i += 1
	elif _step == 52:
		if int(_t / 3.4) != int((_t - 0.017) / 3.4) and _t < 60.0:
			_hear("bell", Vector3(BELL.x, 14, BELL.y))
		return
	if _step >= 10 and _step < 50 and _foes() < 7 and _gates_t < _all:          # they never quite stop coming
		_gates_t = _all + 13.0
		_wave({"raider": 3, "archer": 1} if randf() < 0.6 else {"heavy": 1, "utopek": 3}, Vector2(186, -418), 7.0)


func _feast() -> void:
	Sfx.loop("drums", false)
	Sfx.loop("feast", true)
	Sfx.loop("crowd", true)
	Sfx.near("cheer")
	town.era.feast()
	_granny.position = Vector3(56.0, town.height(56.0, -399.0), -399.0)
	_granny.state = "cheer"
	screen.title("1241.  The castle holds", "Every bell in the town is ringing")
	Profile.won("1241", town.gold)
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false          # nothing to fight: hands free for bread


## Called every second or so by the screen: people at the feast cheer once they've got there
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


## The horses (and in stage 2 the wagon) waiting at the start of each stage
func _stable(s: int) -> void:
	var at: Array = [[["horse", Vector2(-21, -6), 0.6], ["horse", Vector2(-17, -9), 0.9]], [["cart", Vector2(22, -76), -0.25], ["horse", Vector2(-4, -54), 0.6]], [["horse", Vector2(70, -409), 1.4], ["horse", Vector2(75, -411), 1.2]], [["horse", Vector2(70, -409), 1.4]]][s - 1]
	for q: Array in at:                      # (the wagon faces down ul. Odrzańska, the way to the bridge)
		var f := _make(_new_id(), q[0], paths.place(paths.nearest(Vector3(q[1].x, 0, q[1].y))), false)
		f.yaw = q[2]


## The host: people who've climbed into a wagon go where it goes