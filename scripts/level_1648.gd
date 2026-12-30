extends "res://scripts/level.gd"
## Phase 2, 1648: the Wild Fields, east of Racibórz (LEVEL-1648.md). Three stages on the eastern map (data/east.bin, with 1648's villages from
## data/1648.bin): the long bridge over the old river, watched by Tatar lookouts; Corpus Christi in Brzezie, with the Cossacks watching from the
## hill until the last hymn; the wagon fort on the hill above Brzezie, from noon to dusk, and the colonel's handshake. Then St John's Night.
## The scenery is scripts/era_1648.gd; the shared parts (fighting, shops, food, traps, horses, Wi-Fi) are in level.gd.

const Era := preload("res://scripts/era_1648.gd")
## Each stage's own piece of the map, for the paths (2 m squares): the bridge and Obora; Brzezie; the hill
const AREAS := [Rect2(), Rect2(-760, -1480, 820, 560), Rect2(150, 560, 560, 480), Rect2(1100, 790, 400, 380)]
const LOOKOUTS := [Vector2(-236.0, -1196.0), Vector2(-120.0, -1380.0)]      # Tatars on their horses, watching the bridge and the Obora road
const SIGHT := 120.0
const SEEN_AFTER := 5.0                   # seconds in a lookout's sight before he blows his horn
const WATCHERS := Vector2(600.0, 650.0)   # the Cossacks on the hill east of Brzezie, watching the procession
const ROUTE := [Era.DOOR, Era.ALTARS[0], Era.ALTARS[1], Era.ALTARS[2], Era.DOOR]
const SERGEANT := "Bartosz, the hajduks' sergeant"
const COLONEL := "Colonel Ostap Hrycenko"

var _area := -1
var _looked := {}                           # the host: lookout -> seconds he's been looking at one of you
var _tied: Array[Node3D] = []             # the carters, tied to the wheels (everybody sees them; the fighters come later)
var _carters: Array[int] = []
var _priest := 0
var _flock: Array[int] = []               # the people walking behind him
var _leg := 0
var _prayed := 0.0
var _truce := true
var _fair := 0                            # the host: they notice how you fight: not firing first, and the handshake
var _colonel := 0
var _max := {}                            # fighter -> health at the start
var _mound: Array[int] = []
var _shook := false
var _killed_him := false
var _fair_from := {}                      # the host: how fair it stood when each stage began (a stage played again starts from there)


func _init() -> void:
	ONE_SIDE = [1]
	NAME = "1648"
	STAGES = ["", "The bridge", "Corpus Christi", "The wagon fort"]
	SUBTITLES = ["", "East of Racibórz, June 1648", "Brzezie, the Thursday after Trinity", "The hill above Brzezie, noon"]
	HOURS = ["day", "day", "day", "day"]
	SEASONS = ["summer", "summer", "summer", "summer"]
	DRUM_STAGES = [3]
	SPAWN_STAGE = 3
	GATE_HP = 1000.0
	START_GOLD = 50
	CARRY_STAGES = []
	FOOD_HINT = "the sutler by the bridge sells bread"
	START_KIT = {"arms": [2], "hat": false, "shield": false, "mail": false, "food": {"bread": 2, "pierogi": 1}, "traps": {}}
	GOODS = {
		"nadziak": ["Nadziak", 45, "the war hammer: through armour"], "hornbow": ["Polish horn bow", 40, "far, quick and quiet"],
		"pistol": ["Wheel-lock pistol", 60, "one heavy shot, then a long wait"], "musket": ["Musket", 70, "the farthest and hardest; very slow"],
		"hat": ["Szyszak", 30, "the Polish lobster-tail helmet: 14% less harm"], "mail": ["Breastplate", 90, "38% less harm"],
		"bread": ["Rye bread", 3, "+40 food, +22 health"], "pierogi": ["Pierogi with cabbage and mushrooms", 6, "+45 food, +40 health"],
		"kielbasa": ["Kiełbasa", 5, "smoked sausage: +35 food, +30 health"], "honey": ["Honey", 8, "+15 food, +60 health"],
		"beer": ["Racibórz beer", 4, "+10 food, and courage for a minute"], "mead": ["Mead", 6, "honey wine: +12 food, +25 health"],
		"herbs": ["Healer's herbs", 10, "+80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"],
		"pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "pierogi": [45.0, 40.0], "kielbasa": [35.0, 30.0], "honey": [15.0, 60.0], "beer": [10.0, 12.0], "mead": [12.0, 25.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"sutler": {"name": "Zośka the sutler, by the bridge", "at": Era.SUTLER + Vector2(-0.2, -1.7), "who": ["woman", Era.SUTLER.x + 0.3, Era.SUTLER.y + 2.0, 350.0],
			"say": "Muskets from Gdańsk, bows like the Tatars' own, and sausage. Pay what it says.", "goods": ["hornbow", "pistol", "musket", "nadziak", "hat", "bread", "kielbasa", "beer", "garlic"], "from": 1, "to": 1},
		"inn": {"name": "Mrs Agata's inn, Brzezie", "at": Era.INN + Vector2(1.5, -0.6), "who": ["woman", Era.INN.x - 1.9, Era.INN.y + 0.7, 69.0],
			"say": "Pierogi first. Nobody fights well on an empty stomach, not even Cossacks.", "goods": ["pierogi", "bread", "beer", "mead", "honey", "herbs", "hornbow", "fence", "garlic"], "from": 2, "to": 2},
		"store": {"name": "The quartermaster's wagon", "at": Era.STORE + Vector2(2.2, -2.8), "who": ["hajduk", Era.STORE.x + 1.1, Era.STORE.y - 1.4, 38.0],
			"say": "Powder's dry, stakes are sharp. Take what you can carry.", "goods": ["musket", "pistol", "hornbow", "hat", "mail", "pierogi", "herbs", "fence", "pitch"], "from": 3, "to": 3},
	}
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(-720, 80, -1420), "to": V.call(-600, 45, -1320), "look": V.call(-300, 8, -1230), "secs": 9.0, "title": "Racibórz, June 1648",
			"text": "Far to the east the Cossacks of Bohdan Khmelnytsky have risen, and with the Tatars of Crimea beside them they have beaten the Polish armies at Żółte Wody and Korsuń."},
			{"from": V.call(-560, 30, -1290), "to": V.call(-500, 22, -1265), "look": V.call(-283, 10, -1221), "secs": 8.0, "title": "A Polish town, for a while",
			"text": "Since 1645 the duchy of Racibórz has been pledged to the Polish kings of the Vasa family. This summer, bands of riders are crossing the open country east of the town."}],
		2: [{"from": V.call(540, 95, 640), "to": V.call(460, 70, 730), "look": V.call(403, 45, 807), "secs": 9.0, "title": "Brzezie, Corpus Christi",
			"text": "The village has carried the Blessed Sacrament to altars in the open air every Corpus Christi for as long as anybody remembers. It isn't stopping for an army on the hill."}],
		3: [{"from": V.call(1170, 150, 890), "to": V.call(1235, 120, 935), "look": V.call(1288, 96, 978), "secs": 9.0, "title": "The hill above Brzezie",
			"text": "From the top you can see to the Oder. The farmers have chained every wagon in the village into a ring: a tabor, the Cossacks' own trick."}],
		"end": [{"from": V.call(-470, 26, -1300), "to": V.call(-430, 18, -1255), "look": V.call(-400, 4, -1200), "secs": 9.0, "title": "St John's Night",
			"text": "The shortest night. On the old river the girls float wreaths of flowers with a candle in each. Far off on the other bank, other candles are floating too."}],
	}


# ------------------------------------------------------------------ setting up
func _paths() -> void:
	_set_area(clampi(int(Settings.arg("stage", str(Net.cfg.get("stage", 1)))), 1, SPAWN_STAGE), false)


## The stages are far apart: each has its own piece of the map to find the way round (set up again when the stage changes)
func _set_area(s: int, join := true) -> void:
	if s == _area or s < 1 or s >= AREAS.size():
		return
	_area = s
	paths.setup(town, town.era.blocks, AREAS[s], 2.0)
	paths.inside_of = func(_p: Vector3) -> bool: return false
	if join:
		paths.join()


func inside(p: Vector3) -> bool:
	match int(view.get("stage", 1)):
		1: return p.x < Era.BRIDGE_W.x + 6.0
		2: return Vector2(p.x, p.z).distance_to(Era.CHURCH) < 24.0
		3: return town.era.in_fort(p)
	return false


func _level_ready() -> void:
	for q: Array in [[Vector2(2.6, 1.0), 200.0, 7], [Vector2(-1.8, 3.2), 120.0, 8]]:          # tied to the wheels of the milk carts
		_tied.append(_stand("man", Era.CARTS + q[0], q[1], q[2]))


func _late(_id: int, mine: Dictionary) -> void:
	if not mine["arms"].has(2):
		mine["arms"].append(2)


func _stage_start(s: int) -> void:
	_set_area(s)
	if _fair_from.has(s):                     # (everybody went down: the stage again, and what was noticed in it forgotten)
		_fair = _fair_from[s]
	else:
		_fair_from[s] = _fair
	if s == 3:
		_shook = false
		_killed_him = false
	_looked.clear()
	_carters.clear()
	_flock.clear()
	_mound.clear()
	_max.clear()
	_priest = 0
	_colonel = 0
	_leg = 1
	_prayed = 0.0
	_truce = true
	_show({"tied": 1 if s == 1 else 0, "colonel": 0, "ring": 0 if s == 3 else 15})


func _stage(s: int) -> void:
	match s:
		1:
			for q: Vector2 in LOOKOUTS:
				var f := _spawn("tatar", q, 0.5)
				f.hunt = false
				f.post = f.global_position
				f.set_meta("eye", true)
			for i in 4:                                    # the ones guarding the carts and the carters
				var g := _spawn("cossack" if i < 3 else "musketeer", Era.CARTS + Vector2(-6 + 4 * i, -5), 1.5)
				g.hunt = false
				g.post = g.global_position
				g.set_meta("guard", true)
				_max[g.id] = g.hp
			_everyone(SERGEANT, "Racibórz, June 1648. You'll want more than that sabre out there. Zośka's wagon has muskets, if you can pay.")
		2:
			var p := _spawn("priest", Era.DOOR, 0.5)
			p.post = p.global_position
			_priest = p.id
			for i in 9:
				var f := _spawn("man" if i % 2 == 0 else "woman", Era.DOOR + Vector2(4, 4), 3.0)
				f.post = f.global_position
				_flock.append(f.id)
			var h := _spawn("hajduk", Era.DOOR + Vector2(-6, 2), 1.0)
			h.post = h.global_position
			for i in 5:                                    # on the hill, watching
				var c := _spawn("cossack" if i < 4 else "musketeer", WATCHERS, 10.0)
				c.hunt = false
				c.post = c.global_position
				c.set_meta("watching", true)
				_max[c.id] = c.hp
		3:
			for g: Array in town.era.gaps():                # two hajduks at each way in
				for e: float in [-2.2, 2.2]:
					var at: Vector2 = (g[0] as Vector2) - (g[1] as Vector2) * 3.0 + (g[1] as Vector2).orthogonal() * e
					var h := _spawn("hajduk", at, 0.3)
					h.post = h.global_position
			for i in 6:
				var f := _spawn("man" if i % 2 == 0 else "woman", Era.FORT + Vector2(-3, 2), 4.0)
				f.post = f.global_position
			_everyone(SERGEANT, "Every wagon in Brzezie, and a hundred of them coming. Stakes and caltrops in the gaps, and keep your head below the boards.")


func _ease() -> float:                    # the wagon fort: they come from everywhere as it is
	return {1: 0.72, 3: 0.75}.get(int(view["stage"]), 1.0)          # (and the first part you do nearly alone)


func _home() -> Vector3:
	var s: int = view["stage"]
	var at: Vector2 = [Era.BRIDGE_W, Era.BRIDGE_W, Era.DOOR, Era.FORT][clampi(s, 0, 3)]
	if s == 1 and _step >= 4:                       # by the carters, on their way back
		for id: int in _carters:
			if fighters.has(id) and not fighters[id].down:
				return paths.place(paths.nearest(fighters[id].global_position + Vector3(2, 0, 2)))
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _stable(s: int) -> void:
	var at: Array = [[Era.SUTLER + Vector2(7, 5), Era.SUTLER + Vector2(9, 7)], [Era.DOOR + Vector2(-12, 8)], []][s - 1]
	for q: Vector2 in at:
		var f := _make(_new_id(), "horse", paths.place(paths.nearest(Vector3(q.x, 0, q.y))), false)
		f.yaw = 1.2


# ------------------------------------------------------------------ F: the handshake
func _offer(p: Vector2) -> Array:
	if int(view["stage"]) == 3 and int(view.get("ring", 15)) != 15:
		for k in Era.LOOSE.size():
			if not int(view["ring"]) & (1 << k) and p.distance_to(town.era.waiting(k)) < 3.6:
				return ["wagon:%d" % k, "F   Push the wagon into the ring"]
	if int(view["stage"]) == 3 and int(view.get("colonel", 0)) != 0 and fighters.has(int(view["colonel"])):
		var c: Fighter = fighters[int(view["colonel"])]
		if not c.down and p.distance_to(Vector2(c.global_position.x, c.global_position.z)) < 3.5:
			return ["hand", "F   Shake the colonel's hand"]
	return []


func _use(who: int, what: String) -> void:
	if what.begins_with("wagon:") and int(view["stage"]) == 3:
		var k := int(what.get_slice(":", 1))
		var at := place_of(who)
		if k >= 0 and k < Era.LOOSE.size() and at != Vector3.INF and not int(view.get("ring", 15)) & (1 << k) and Vector2(at.x, at.z).distance_to(town.era.waiting(k)) < 6.0:
			_show({"ring": int(view["ring"]) | (1 << k)})
			_purse(5, "A wagon in the ring")
		return
	if what != "hand" or int(view["stage"]) != 3 or _step != 10 or not fighters.has(_colonel):
		return
	var p := place_of(who)
	if p == Vector3.INF or p.distance_to(fighters[_colonel].global_position) > 5.0:
		return
	_shook = true
	_fair += 1
	_step = 20
	_t = 0.0
	_everyone(COLONEL, "... You fight like us, and you pray like my mother. Your farmer's boy is in the hollow; he's had water. We'll be gone by morning.")
	_purse(30, "You shook hands")
	_show({"goal": "", "mark": null, "colonel": 0})


func _view_changed(was: Dictionary) -> void:
	if int(view.get("stage", 0)) != int(was.get("stage", 0)) and not _host():
		_set_area(int(view["stage"]))
	if int(view.get("ring", 15)) != int(was.get("ring", 15)):
		for k in Era.LOOSE.size():
			town.era.roll(k, int(view["ring"]) & (1 << k) != 0, int(view["ring"]) == 0)
	if int(view.get("tied", 1)) != int(was.get("tied", 1)):
		for t in _tied:
			t.visible = int(view.get("tied", 1)) == 1


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _bridge(dt)
		2: _procession(dt)
		3: _tabor(dt)


func _guards() -> int:
	var n := 0
	for id: int in fighters:
		n += int(fighters[id].has_meta("guard") and not fighters[id].down)
	return n


## The lookouts: anybody in plain sight of one of them, near enough, for five seconds, and he blows his horn and the riders come
func _eyes(dt: float) -> void:
	var worst := 0.0
	for id: int in fighters.keys():
		var f: Fighter = fighters[id]
		if not f.has_meta("eye") or f.down:
			continue
		var seen := false
		for k in standing():
			var p := place_of(k)
			seen = seen or (f.global_position.distance_to(p) < SIGHT and sees(f.heart(), p + Vector3.UP * 1.5))
		var s: float = float(_looked.get(id, 0.0))
		s = minf(SEEN_AFTER, s + dt) if seen else maxf(0.0, s - dt * 0.5)
		_looked[id] = s
		worst = maxf(worst, s)
		if s >= SEEN_AFTER:
			f.remove_meta("eye")
			f.hunt = true
			_hear("horn", f.heart() + Vector3.UP * 3.0)
			_everyone("", "A horn! The lookout has seen you, and he's calling the others.")
			_wave({"tatar": 2, "cossack": 2}, Vector2(f.global_position.x + 60.0, f.global_position.z), 8.0)
	if worst > 0.3 and _step < 3:
		_note("A lookout is watching you: %d%%" % int(worst / SEEN_AFTER * 100.0))


func _bridge(dt: float) -> void:
	_eyes(dt)
	if _step == 0:
		_step = 1
		_show({"goal": "Buy what you need at the sutler's wagon, then go to the bridge", "mark": [Era.SUTLER.x, Era.SUTLER.y]})
	elif _step == 1:
		var bought := false
		for k: String in _kits:
			bought = bought or _kits[k]["arms"].size() - int(_kits[k].get("kept", 0)) > 1 or _kits[k]["mail"] or _kits[k]["hat"]
		var gone := false                          # (you needn't buy anything: walking on is enough)
		for k in standing():
			var p := place_of(k)
			gone = gone or Vector2(p.x, p.z).distance_to(Era.SUTLER) > 28.0
		if ((bought or gone) and _t > 12.0) or _t > 60.0:
			_step = 2
			_t = 0.0
			_everyone(SERGEANT, "Two carts went over to Obora at dawn for milk, and nobody's come back. Tatars, the shepherds say. They sit their horses on the high ground and watch; if one sees you for long, he blows his horn.")
			_show({"goal": "Cross the bridge and find the carts at Obora", "mark": [Era.CARTS.x, Era.CARTS.y]})
	elif _step == 2:
		var near := false
		for k in standing():
			var p := place_of(k)
			near = near or Vector2(p.x, p.z).distance_to(Era.CARTS) < 60.0
		var stirred := false
		for id: int in fighters:
			stirred = stirred or (fighters[id].has_meta("guard") and _max.has(id) and fighters[id].hp < float(_max[id]) - 0.5)
		for id: int in _max:                       # (one killed outright is gone from the list)
			stirred = stirred or not fighters.has(id)
		if near or stirred:
			_step = 3
			_t = 0.0
			for id: int in fighters:
				if fighters[id].has_meta("guard"):
					fighters[id].hunt = true
			_everyone("Jan the carter", "Here! They've tied us to the wheels!")
			_show({"goal": "Free the carters", "mark": null})
	elif _step == 3:
		_note("%d of them left" % _guards())
		if (_guards() == 0 and _t > 2.0) or _t > 240.0:
			_step = 4
			_t = 0.0
			_show({"tied": 0})
			for i in _tied.size():
				var c := _make(_new_id(), "man", paths.place(paths.nearest(_tied[i].global_position)), false)
				c.post = paths.place(paths.nearest(Vector3(Era.BRIDGE_W.x - 10.0 - 3.0 * i, 0, Era.BRIDGE_W.y - 6.0)))
				_carters.append(c.id)
			_everyone("Jan the carter", "They took the horses and the milk and went for their friends. Forty of them, at least. Over the bridge, quick!")
			_show({"goal": "Get the carters back over the bridge", "mark": [Era.BRIDGE_W.x, Era.BRIDGE_W.y]})
	elif _step >= 4 and _step < 10:
		var out := 0
		var home := 0
		for id: int in _carters:
			if fighters.has(id) and not fighters[id].down:
				if inside(fighters[id].global_position):
					home += 1
				else:
					out += 1
		_note("%d safe   ·   %d on the road" % [home, out])
		if _step == 4 and _t > 14.0:
			_step = 5
			_hear("horn", Vector3(40, 20, -1250))
			_everyone(SERGEANT, "Riders, behind you! Keep them off the carters!")
			_wave({"tatar": 2, "cossack": 3}, Vector2(30.0, -1250.0), 8.0)
		elif _step == 5 and _t > 45.0:
			_step = 6
			_hear("horn", Vector3(-60, 20, -1440))
			_wave({"tatar": 3}, Vector2(-60.0, -1440.0), 8.0)
		if out == 0 and _t > 3.0 or _t > 300.0:
			_step = 10
			_t = 0.0
			_purse(12 + 6 * home, "%d carters home" % home)
			_everyone(SERGEANT, "That was their scouts, no more. In Brzezie they're getting ready for Corpus Christi as if nothing were happening. Get some food and go up there.")
			_show({"goal": "Eat something, and get your breath back", "mark": null, "note": ""})
	elif _step == 10 and _t > 14.0:
		_begin(2)


## Corpus Christi: the procession goes from altar to altar, and nobody fires until the last hymn ends. Unless you do.
func _procession(dt: float) -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Walk with the procession to the altars. Don't be the first to fire", "mark": [ROUTE[1].x, ROUTE[1].y]})
		_everyone("Father Melchior", "We have carried the Sacrament to these altars every Corpus Christi since before the Swedes, and we're carrying it today. Whoever wants a fight can wait for the last hymn.")
	elif _step == 1:
		if _truce and _broken():
			_truce = false
			_fair -= 1
			_step = 3
			_t = 0.0
			_attack()
			_everyone("Old Kuba, the headman", "Who fired? ... Then it's started. Everybody into the churchyard!")
			return
		_walk(dt)
		if _t > 420.0:                             # (if the procession can't get somewhere, the hymn ends where it is)
			_step = 2
			_t = 0.0
	elif _step == 2 and _truce and _broken():
		_truce = false
		_fair -= 1
		_step = 3
		_t = 0.0
		_attack()
		_everyone("Old Kuba, the headman", "Who fired? ... Then it's started. Everybody into the churchyard!")
	elif _step == 2 and _t > 9.0:
		_fair += 1
		_step = 3
		_t = 0.0
		_attack()
		_everyone("Old Kuba, the headman", "Amen. ... And there they come. Everybody into the churchyard!")
	elif _step == 3 and (_t > 75.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_hear("horn", Vector3(420, 40, 590))
		_everyone(SERGEANT, "Tatars, from the north road! They shoot from the saddle: get behind a wall!")
		_wave({"tatar": 2, "cossack": 2}, Vector2(420.0, 600.0), 8.0)
	elif _step == 4 and (_t > 80.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 5
		_t = 0.0
		_hear("horn", Vector3(380, 40, 1020))
		_everyone(SERGEANT, "And from the south, through the gardens. Muskets: when one fires, run at him before he loads again!")
		_wave({"cossack": 3, "musketeer": 2}, Vector2(380.0, 1010.0), 8.0)
	elif _step == 5 and _t > 6.0 and (_foes() == 0 or _t > 150.0):
		_step = 6
		_t = 0.0
		_purse(20, "Brzezie held")
		_everyone("Old Kuba, the headman", "Brzezie's with the town, then. We've got wagons, and chains, and a hill they'll have to climb. Up you go: we'll bring the rest.")
		_show({"goal": "Eat something. The farmers are taking their wagons up the hill", "mark": null, "note": ""})
	elif _step == 6 and _t > 14.0:
		_begin(3)
		return
	if _step >= 3 and _step <= 5:
		_note("%d of them left" % _foes())


## Did one of you hurt one of the Cossacks on the hill, during the procession?
func _broken() -> bool:
	for id: int in _max:
		if not fighters.has(id) or fighters[id].down:          # (killed outright: gone from the list)
			return true
		if fighters[id].has_meta("watching") and fighters[id].hp < float(_max[id]) - 0.5:
			return true
	return false


func _walk(dt: float) -> void:
	if not fighters.has(_priest):
		_step = 2
		_t = 0.0
		return
	var pr: Fighter = fighters[_priest]
	var goal: Vector2 = ROUTE[_leg]
	pr.post = paths.place(paths.nearest(Vector3(goal.x, 0, goal.y)))
	var i := 0
	for id: int in _flock:                             # two by two behind him
		if fighters.has(id) and Engine.get_physics_frames() % 20 == 0:
			var back := (Vector2(pr.global_position.x, pr.global_position.z) - goal).normalized() if pr.global_position.distance_to(pr.post) > 2.0 else Vector2(0, 1)
			var q := Vector2(pr.global_position.x, pr.global_position.z) + back * (3.0 + 1.6 * float(i / 2)) + back.orthogonal() * (0.9 if i % 2 == 0 else -0.9)
			fighters[id].post = paths.place(paths.nearest(Vector3(q.x, 0, q.y)))
		i += 1
	if pr.global_position.distance_to(pr.post) < 2.5:
		if _leg == ROUTE.size() - 1:
			_step = 2
			_t = 0.0
			_everyone("Father Melchior", "Tantum ergo Sacramentum ... The last hymn. Go in peace.")
			_show({"goal": "The last hymn is ending", "mark": null})
			return
		if _prayed == 0.0:
			_hear("bell", Vector3(Era.CHURCH.x, 50, Era.CHURCH.y))
			_everyone("Father Melchior", ["The first altar. Bless this village, its fields and its people.", "The second altar. Bless the rye, the barley, and the hands that cut them.", "The third altar. Bless the town over the river, and whoever is to be our King, and keep the war from our door."][_leg - 1])
			if _leg == 2:
				_everyone("Old Kuba, the headman", "Birch boughs on every altar, as every year. Afterwards everybody takes a twig home for luck. The Cossacks on the hill haven't moved. They're watching the procession, not us.")
		_prayed += dt
		if _prayed > 14.0:
			_prayed = 0.0
			_leg += 1
			_show({"mark": [ROUTE[_leg].x, ROUTE[_leg].y]})


## The Cossacks come down off the hill; the villagers go to the churchyard
func _attack() -> void:
	_hear("horn", Vector3(WATCHERS.x, 60, WATCHERS.y))
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.has_meta("watching"):
			f.hunt = true
		elif f.d["how"] == "" and not f.kind in ["horse", "cart"]:
			f.post = paths.place(paths.nearest(Vector3(Era.DOOR.x + randf_range(-6, 6), 0, Era.DOOR.y + randf_range(-6, 6))))
	_max.clear()
	_wave({"cossack": 2}, WATCHERS + Vector2(60, 40), 8.0)
	_show({"goal": "Defend the church", "mark": null})


## The wagon fort: noon to dusk, the mound, the colonel
func _tabor(dt: float) -> void:
	if _step == 0:
		var left := []                                     # the last four wagons first: you push them in, or the farmers do
		for k in Era.LOOSE.size():
			if not int(view.get("ring", 15)) & (1 << k):
				left.append(town.era.waiting(k))
		if not left.is_empty() and _t < 50.0:
			var me: Vector3 = town.walker.global_position
			left.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(Vector2(me.x, me.z)) < b.distance_to(Vector2(me.x, me.z)))
			var g := "Close the ring: push the last wagons in (F). %d to go" % left.size()
			if g != str(view["goal"]):
				_show({"goal": g, "mark": [left[0].x, left[0].y]})
			return
		if not left.is_empty():
			_everyone("Old Kuba", "Leave the rest, we've got them. All together, lads: heave!")
			_show({"ring": 15})
		else:                                              # all four by yourselves: two more muskets come to stand with you
			for i in 2:
				var h := _spawn("hajduk", Era.FORT + Vector2(-2.0 + 4.0 * i, -3.0), 1.0)
				h.post = h.global_position
			_everyone("Old Kuba", "All four, and you didn't wait for us? Then these two lads with muskets can stand with you instead of pushing.")
		_step = 1
		_t = 0.0
		_show({"goal": "Get ready. Caltrops and stakes in the two ways in (G); buy at the quartermaster's wagon", "mark": [Era.STORE.x, Era.STORE.y]})
	elif _step == 1:
		_note("They'll be here in %d" % maxi(0, int(45.0 - _t)))
		if _t > 45.0:
			_step = 2
			_t = 0.0
			_hear("horn", Vector3(1460, 110, 980))
			_everyone(SERGEANT, "From the east! Hold the gap, and let them come to you!")
			_show({"goal": "Hold the wagon fort", "mark": null})
			_wave({"cossack": 5, "musketeer": 2}, Vector2(1460.0, 985.0), 10.0)
	elif _step == 2 and (_t > 90.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_hear("horn", Vector3(1120, 110, 975))
		_everyone(SERGEANT, "Tatars! They ride round and round and shoot over the boards. Heads down, and shoot the horses' riders when they turn!")
		_wave({"tatar": 4, "cossack": 3}, Vector2(1120.0, 975.0), 10.0)
	elif _step == 3 and (_t > 100.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_show({"hour": "dusk"})
		for i in 4:                                        # musketeers up on the old mound: from there they can see into the ring
			var m := _spawn("musketeer", Era.BARROW + Vector2(randf_range(-3, 3), randf_range(-3, 3)), 1.0)
			m.set_meta("hold", true)
			m.post = m.global_position
			_mound.append(m.id)
		_wave({"cossack": 4}, Vector2(1460.0, 985.0), 8.0)
		_everyone(SERGEANT, "They're up on the old mound: from there their muskets see right into the ring. Somebody take that mound off them!")
		_show({"goal": "Take the mound", "mark": [Era.BARROW.x, Era.BARROW.y]})
	elif _step == 4:
		var left := _mound.filter(func(id: int) -> bool: return fighters.has(id) and not fighters[id].down).size()
		_note("%d on the mound" % left)
		if (left == 0 and _foes() <= 2) or _t > 160.0:
			_step = 5
			_t = 0.0
			_purse(15, "The mound is ours")
			_hear("horn", Vector3(1460, 110, 980))
			var c := _spawn("ataman", Vector2(1450.0, 985.0), 1.0)
			_colonel = c.id
			_max[c.id] = c.hp
			_wave({"cossack": 4, "musketeer": 1, "tatar": 1}, Vector2(1455.0, 990.0), 10.0)
			for i in 3:                                    # Brzezie's men come up the hill with their flails, and two more muskets
				var h := _spawn("hajduk" if i < 2 else "guard", Era.FORT + Vector2(-8, 3), 3.0)
				h.post = h.global_position
			_everyone(SERGEANT, "That's the colonel himself, with the white feather. Everything they've got. And here's Kuba with two more muskets. Hold!")
			_show({"goal": "Hold the ring", "mark": null})
	elif _step == 5:
		_note("%d of them left" % _foes())
		if fighters.has(_colonel) and not fighters[_colonel].down and fighters[_colonel].hp < float(_max[_colonel]) * 0.35:
			_yield()
		elif not fighters.has(_colonel) or fighters[_colonel].down:
			_step = 20
			_t = 0.0
			_killed_him = true
			_everyone(SERGEANT, "The colonel's down. ... They're carrying him off. That's the end of it.")
			_flee()
		elif _t > 220.0:
			_yield()
	elif _step == 10:
		if not fighters.has(_colonel) or fighters[_colonel].down:      # killed after he threw his sabre down
			_step = 20
			_t = 0.0
			_killed_him = true
			_fair -= 2
			_everyone(SERGEANT, "He'd thrown his sabre down. ... They'll remember that, on both sides.")
			_show({"goal": "", "mark": null, "colonel": 0})
		elif _t > 75.0:
			_step = 20
			_t = 0.0
			_everyone(COLONEL, "No? ... As you like. We'll take our own wounded, then.")
			_show({"goal": "", "mark": null, "colonel": 0})
			fighters[_colonel].fleeing = true
			fighters[_colonel].post = Vector3(1480, 0, 985)
	elif _step == 20 and _t > 9.0:
		_step = 21
		_t = 0.0
		_clear(false)
		_purse(40, "The fields are ours")
		_show({"party": true, "hour": "night", "goal": "", "mark": null, "note": "",
			"end": {"saved": 0, "killed": _killed, "secs": int(_all), "bank": town.gold, "fair": _fair, "shook": _shook, "killed_him": _killed_him}})
		var i := 0
		for id: int in fighters:                                  # everybody to the table and the fire
			var f: Fighter = fighters[id]
			if f.d["side"] == 0 and not f.kind in ["horse", "cart"]:
				var a := TAU * i / 10.0
				f.post = paths.place(paths.nearest(Vector3(Era.FORT.x + 1.0 + cos(a) * 7.0, 0, Era.FORT.y - 1.0 + sin(a) * 5.0)))
				i += 1
	elif _step == 21:
		if int(_t / 3.4) != int((_t - 0.017) / 3.4) and _t < 40.0:
			_hear("bell", Vector3(Era.CHURCH.x, 50, Era.CHURCH.y))
	if _step >= 2 and _step <= 3:
		_note("%d of them left" % _foes())


## Hurt badly, the colonel throws down his sabre and asks to talk; the rest pull back
func _yield() -> void:
	_step = 10
	_t = 0.0
	var c: Fighter = fighters[_colonel]
	c.hunt = false
	c.d = c.d.duplicate()
	c.d["how"] = ""                                       # done fighting
	c.post = paths.place(paths.nearest(Vector3(Era.FORT.x + Era.FORT_R + 9.0, 0, Era.FORT.y)))
	_flee()
	_everyone(COLONEL, "Enough! ... Enough. I have eleven wounded in that hollow and I want them back, and you can have your farmer's boy. Will you shake on it?")
	_show({"goal": "Go out to the colonel at the east gap. F to shake his hand", "mark": [Era.FORT.x + Era.FORT_R + 9.0, Era.FORT.y], "colonel": _colonel})


## Nobody on our side goes after the colonel once he's thrown his sabre down
func choose(f: Fighter) -> int:
	var t := super(f)
	return 0 if _step >= 10 and t == _colonel and _colonel != 0 else t


func _flee() -> void:
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.d["side"] == 1 and id != _colonel:
			f.fleeing = true
			f.post = paths.place(paths.nearest(Vector3(1480, 0, 985 + randf_range(-60, 60))))


func _feast() -> void:
	Sfx.loop("drums", false)
	Sfx.loop("feast", true)
	Sfx.loop("crowd", true)
	Sfx.near("cheer")
	town.era.feast()
	screen.title("1648.  The fields are ours", "St John's Night: bonfires, and wreaths on the water")
	Profile.data["1648_fair"] = float((view["end"] as Dictionary).get("fair", 0))          # (for the phases where it matters)
	Profile.won("1648")
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func _crowd_at() -> Vector2:
	return Era.FORT


func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4 and not f.kind in ["horse", "cart"]:
			f.folk.hold("")
			_enjoy(f.folk, id)
	if randf() < 0.35:
		sound("cheer", Vector3(Era.FORT.x, 100, Era.FORT.y))


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	var fair := ""
	if bool(e.get("shook", false)):
		fair = W.of("You shook the colonel's hand. They fought fair and so did you, and both sides will remember it.\n")
	elif bool(e.get("killed_him", false)):
		fair = W.of("The colonel didn't leave the hill. Nobody shook anybody's hand.\n")
	if int(e.get("fair", 0)) < 0:
		fair += W.of("Somebody on your side fired first in Brzezie. The Cossacks noticed.\n")
	return (W.of("You brought the carters home, kept Corpus Christi in Brzezie and held the wagon fort from noon to dusk: %d Cossacks and Tatars didn't.\nIt took you %s.\n\n" % [e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ fair + "\n"
		+ W.of("WHAT'S TRUE\nIn 1648 the Cossacks of Bohdan Khmelnytsky rose against the Commonwealth, with the Crimean Tatars beside them, and beat the Polish armies at Żółte Wody and Korsuń. The wagon fort, the tabor, was invented by the Hussites in Bohemia two hundred years before; Cossacks and Poles both used it. From 1645 to 1666 the duchy of Racibórz was pledged to the Polish kings of the Vasa family. Brzezie's church of Sts Matthew and Matthias was built in 1904-1906. Corpus Christi processions still go to four altars hung with birch boughs, and on St John's Night wreaths with candles are still floated on the water. The Cossacks never reached Racibórz: that part is the game.\n\n")
		+ W.of("Esc to leave."))
