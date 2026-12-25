extends "res://scripts/level.gd"
## The monster hunt (asked: a campaign of Polish monsters): the first hunt, in today's town at war. Three stages: the utopki
## that the Oder gives back at night by the castle bridge; the strzyga in the old hospital on ul. Bema (the light in the
## window), who has two souls and must be put down twice; and the noon lady, the południca, in the fields by the allotments,
## who asks riddles at midday. Answer with 1, 2 or 3; answer wrong and she comes for you with her scythe.

const AREA := Rect2(-720, -460, 1040, 1260)
const BRIDGE := Vector2(196, -312)
const HOSPITAL := Vector2(-38, 622)
const FIELD := Vector2(-480, 520)
const RIVER_SPOTS := [Vector2(176, -286), Vector2(180, -296), Vector2(208, -290), Vector2(212, -300), Vector2(186, -334), Vector2(214, -332), Vector2(170, -320), Vector2(222, -312)]
## The noon lady's riddles: [the question, three answers, which is right (1-3)]
const RIDDLES := [
	["What stands in the field on one leg, wears a golden head, and bows lower the fuller it gets?", ["A scarecrow", "Rye", "A stork"], 2],
	["What runs all day and never leaves its bed?", ["The Oder", "A dog on a chain", "A clock"], 1],
	["What can you put in a bucket to make it lighter?", ["Feathers", "A hole", "Water from the Oder"], 2],
]

var _lives := {}                                   # the host: a strzyga's second soul, still in her
var _where := HOSPITAL                             # where she was last
var _asked_n := 0
var _wrong := 0


func _init() -> void:
	NAME = "hunt"
	STAGES = ["", "The drowned", "The strzyga", "The noon lady"]
	SUBTITLES = ["", "A monster hunt: the Oder at night", "The old hospital on ul. Bema", "Midday, in the fields"]
	HOURS = ["night", "night", "night", "day"]
	SEASONS = ["bare", "bare", "bare", "summer"]
	SPAWN_STAGE = 3
	START_GOLD = 30
	FOOD_HINT = "the old woman on the bridge has bread"
	CARRY_STAGES = []
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"],
		"bread": ["Bread", 3, "+40 food, +22 health"], "aid": ["First-aid kit", 10, "+80 health, no food"], "garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt and slow them"],
		"pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"], "hat": ["Helmet", 20, "14% less harm"], "mail": ["Plate vest", 40, "38% less harm"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "aid": [0.0, 80.0]}
	TRAPS = ["garlic", "pitch"]
	SHOPS = {
		"granny": {"name": "The old woman on the bridge", "at": Vector2(197.5, -306.0), "who": ["woman", 197.5, -309.0, 20.0], "say": "My mother sold bread to the hunters on this bridge. So do I.", "goods": ["bread", "aid", "garlic", "pitch", "hat", "mail"], "from": 1, "to": 3},
	}
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(300, 50, -200), "to": V.call(240, 22, -270), "look": V.call(196, 2, -312), "secs": 9.0, "title": "The monster hunt",
			"text": "The old stories of this land are full of things that wait in rivers, in empty houses and in the fields at noon. In wartime, people say, they come out."}],
		2: [{"from": V.call(60, 60, 520), "to": V.call(0, 25, 580), "look": V.call(-38, 10, 622), "secs": 8.0, "title": "The strzyga",
			"text": "Born with two hearts and two souls, the old people say. When she dies, one soul goes, and the other stays and hunts by night. You have to put her down twice."}],
		3: [{"from": V.call(-380, 40, 440), "to": V.call(-440, 15, 490), "look": V.call(-480, 3, 520), "secs": 8.0, "title": "The południca",
			"text": "The noon lady walks the fields at midday in white, with a scythe. She asks the reapers riddles. Answer well and she goes. Answer badly, and she doesn't."}],
		"end": [{"from": V.call(-300, 80, 400), "to": V.call(-100, 60, 200), "look": V.call(0, 20, 30), "secs": 8.0, "title": "The first hunt",
			"text": "The drowned, the strzyga and the noon lady. The old stories have more: the leszy in the woods, the bies, and a dragon under the Wawel."}],
	}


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
				more.append([tr.origin.x, tr.origin.z, 1.4])
	for h: Array in town.head["huts"]:
		if AREA.has_point(Vector2(h[0], h[1])):
			more.append([h[0], h[1], 1.6])
	paths.add(more, true)
	paths.way = []


func inside(_p: Vector3) -> bool:
	return false


func _level_ready() -> void:
	for c: Node3D in town.era.charges:
		c.visible = false
	town.era.raise_flag()


func _late(_id: int, mine: Dictionary) -> void:
	for id: String in ["grot", "fireaxe", "hunting"]:
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)


func _stage_start(s: int) -> void:
	_lives.clear()
	_asked_n = 0
	_wrong = 0
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		_give(k, mine, -1)
	_show({"riddle": -1})


func _stage(s: int) -> void:
	match s:
		1:
			_everyone("The old woman on the bridge", "Hunting, are you? They come up on this side, where the water turns. Don't let them get hold of you: they're cold, and they don't let go.")
		2:
			_everyone("", "The light's in the window again. Second floor.")
		3:
			_everyone("", "Midday. Not a breath of wind. The rye's gone quiet.")


func _home() -> Vector3:
	var at: Vector2 = [BRIDGE, BRIDGE + Vector2(30, -50), HOSPITAL + Vector2(30, -60), FIELD + Vector2(60, -40)][int(view["stage"])]
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _stable(_s: int) -> void:
	pass


# ------------------------------------------------------------------ the riddles: 1, 2 or 3
func _number(n: int) -> bool:
	if int(view.get("riddle", -1)) < 0 or n < 1 or n > 3:
		return false
	if _host():
		_use(1, "answer:%d" % n)
	else:
		_c_use_thing.rpc_id(1, "answer:%d" % n)
	return true


func _use(who: int, what: String) -> void:
	var r := int(view.get("riddle", -1))
	if not what.begins_with("answer:") or r < 0 or int(view["stage"]) != 3:
		return
	var p := place_of(who)
	if p == Vector3.INF or Vector2(p.x, p.z).distance_to(FIELD) > 40.0:
		return
	var n := int(what.substr(7))
	var q: Array = RIDDLES[r]
	if n == int(q[2]):
		_everyone("The południca", ["Hm. A reaper who thinks.", "So. The river. You've been listening to your grandmother.", "A hole. ... Yes."][r])
		_asked_n += 1
		if _asked_n >= RIDDLES.size():
			_show({"riddle": -1, "note": ""})
			_step = 10
			_t = 0.0
		else:
			_ask(_asked_n)
	else:
		_wrong += 1
		_show({"riddle": -1, "note": ""})
		_everyone("The południca", "Wrong.")
		_step = 20                                     # she comes
		_t = 0.0


func _ask(i: int) -> void:
	var q: Array = RIDDLES[i]
	_everyone("The południca", q[0])
	_show({"riddle": i, "note": "1  %s     2  %s     3  %s" % [q[1][0], q[1][1], q[1][2]], "goal": "Answer her: 1, 2 or 3"})


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _river()
		2: _strzyga(dt)
		3: _noon()


func _river() -> void:
	if _step == 0:
		_step = 1
		_t = 0.0
		_show({"goal": "The drowned are coming up by the bridge: twelve of them", "mark": [BRIDGE.x, BRIDGE.y]})
	elif _step >= 1 and _step <= 4:
		if _t > (4.0 if _step == 1 else 26.0) and _foes() <= 1:
			for i in 3:
				var at: Vector2 = RIVER_SPOTS[(i * 3 + _step) % RIVER_SPOTS.size()]
				_wave({"utopek": 1}, at, 1.5)
				_hear("splash", Vector3(at.x, 1, at.y))
			_step += 1
			_t = 0.0
		_note("%d down of 12" % _killed)
	elif _step == 5:
		_note("%d down of 12" % _killed)
		if _foes() == 0 and _t > 6.0:
			_step = 6
			_t = 0.0
			_purse(20, "The drowned are back in the river")
			_everyone("The old woman on the bridge", "That's them. Now, the old hospital on ul. Bema. Something's been lighting candles in there since the war started.")
			_show({"goal": "", "mark": null, "note": ""})
	elif _step == 6 and _t > 8.0:
		_begin(2)


func _strzyga(_dt: float) -> void:
	if _step == 0:
		_step = 1
		_t = 0.0
		_show({"goal": "Go to the old hospital on ul. Bema", "mark": [HOSPITAL.x, HOSPITAL.y]})
	elif _step == 1:
		var near := false
		for k in standing():
			near = near or Vector2(place_of(k).x, place_of(k).z).distance_to(HOSPITAL) < 45.0
		if near or _t > 90.0:
			_step = 2
			_t = 0.0
			var s := _spawn("strzyga", HOSPITAL + Vector2(6, -10), 1.0)
			_lives[s.id] = true
			_wave({"utopek": 2}, HOSPITAL + Vector2(-10, -14), 3.0)
			_hear("groan", Vector3(HOSPITAL.x, 10, HOSPITAL.y))
			_everyone("", "The candle goes out. Something comes down the stairs, fast.")
			_show({"goal": "The strzyga: put her down twice", "mark": null})
	elif _step == 2:
		var any := false
		for id: int in fighters.keys():
			if fighters.has(id) and fighters[id].kind == "strzyga":
				any = true
				_where = Vector2(fighters[id].global_position.x, fighters[id].global_position.z)
		if not any and _lives.size() > 0:               # her second soul gets up out of her
			_lives.clear()
			var again := _spawn("strzyga", _where, 1.0)
			again.d = again.d.duplicate()
			again.d["speed"] = 7.6
			again.d["dmg"] = 17
			_hear("groan", again.heart())
			_everyone("", "She's getting up. The other soul. Again!")
		elif not any and _t > 3.0:
			_step = 3
			_t = 0.0
			_purse(40, "The strzyga is gone")
			_everyone("", "The window's dark. For good, this time.")
			_show({"goal": "", "note": ""})
	elif _step == 3 and _t > 8.0:
		_begin(3)


func _noon() -> void:
	if _step == 0:
		_step = 1
		_t = 0.0
		_show({"goal": "The fields by the allotments, at noon", "mark": [FIELD.x, FIELD.y]})
	elif _step == 1:
		for k in standing():
			if Vector2(place_of(k).x, place_of(k).z).distance_to(FIELD) < 22.0:
				_step = 2
				_t = 0.0
				var p := _spawn("poludnica", FIELD + Vector2(0, -6), 0.5)
				p.hunt = false
				p.post = p.global_position
				_ask(0)
				break
	elif _step == 20:                                  # a wrong answer: she comes for you
		_step = 21
		for id: int in fighters:
			if fighters[id].kind == "poludnica":
				fighters[id].hunt = true
		_show({"goal": "She's coming. Fight her, or run till the sun moves", "riddle": -1})
	elif _step == 21 and (_foes() == 0 or _t > 90.0):
		_step = 10
		_t = 0.0
	elif _step == 10:
		_step = 11
		_t = 0.0
		for id: int in fighters.keys():
			if fighters.has(id) and fighters[id].kind == "poludnica":
				fighters[id].fleeing = true
				fighters[id].post = paths.place(paths.nearest(Vector3(FIELD.x - 120, 0, FIELD.y + 60)))
		if _wrong > 0:
			_everyone("The południca", "The sun's moved. ... You may go.")
		else:
			_everyone("The południca", "You may go. And the rye with you.")
		_purse(60 if _wrong == 0 else 30, "The noon lady is gone")
		_show({"goal": "", "note": ""})
	elif _step == 11 and _t > 8.0:
		_step = 12
		_show({"party": true, "end": {"saved": _asked_n, "killed": _killed, "secs": int(_all), "bank": town.gold}})


func _feast() -> void:
	Sfx.near("cheer")
	screen.title("The first hunt", "Next in the old stories: the leszy, the bies, and the dragon")
	Profile.won("hunt", town.gold)
	hp = 100.0


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	return (W.of("%d riddles answered, %d monsters put down.\nIt took you %s.\n\n" % [e["saved"], e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ W.of("WHAT'S TRUE\nUtopce (the drowned), strzygi and the południca are real Polish and Silesian folklore. The strzyga's two souls, and the noon lady's riddles in the fields at midday, are how the old stories tell it. The hunt isn't.\n\n")
		+ W.of("F: on to the next quest. Esc to leave." if _host() else "Your host can take everybody on to the next quest. Esc to leave."))
