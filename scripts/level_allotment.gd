extends "res://scripts/level.gd"
## Phase 0, the second level: Uncle's allotment, on Holy Thursday. Two stages: across the whole town by day with the handcart
## (the bridge, the Rynek, the old hospital on ul. Bema, Park Roth), and the huts of the allotments off ul. Ogrodowa, where a
## patrol of eight is going through the gardens. Then: dig, plant, cook, and the bells of Holy Thursday.
## The town at war is scripts/war_town.gd, as in the Fall.

const WarTown := preload("res://scripts/war_town.gd")
const AREA := Rect2(-900, -480, 1160, 1300)
## The way, corner to corner (found by tools, along real streets): the castle's gate, the bridge, the Rynek, ul. Bema, Park Roth, the gardens
const WAY := [Vector2(93, -417), Vector2(121, -403), Vector2(143, -381), Vector2(165, -359), Vector2(187, -337), Vector2(195, -307), Vector2(195, -275),
	Vector2(173, -253), Vector2(151, -231), Vector2(129, -209), Vector2(107, -187), Vector2(85, -165), Vector2(69, -139), Vector2(59, -109), Vector2(49, -79),
	Vector2(37, -51), Vector2(31, -21), Vector2(27, 9), Vector2(15, 37), Vector2(11, 67), Vector2(11, 131), Vector2(11, 195), Vector2(11, 259), Vector2(11, 323),
	Vector2(15, 385), Vector2(23, 447), Vector2(15, 509), Vector2(-3, 569), Vector2(-33, 625), Vector2(-77, 669), Vector2(-129, 695), Vector2(-187, 713),
	Vector2(-249, 721), Vector2(-313, 721), Vector2(-359, 679), Vector2(-403, 635), Vector2(-447, 591), Vector2(-491, 547), Vector2(-535, 501), Vector2(-571, 449),
	Vector2(-599, 421)]
const GARDENS := Vector2(-575, 445)                # where the allotments begin
## What you pass, and what's said about it: [where, who says it, what]
const SIGHTS := [
	[Vector2(195, -300), "", "The Zamkowy bridge, still standing. The charges are at the bottom of the river."],
	[Vector2(5, 40), "Your neighbour, pushing the handcart", "The column of Our Lady. They put it up in 1727, when the plague left the town. Every shop on the square has its door open, and there's nobody in any of them."],
	[Vector2(-30, 600), "Your neighbour, pushing the handcart", "The old hospital. It's been shut since 2004. ... There. A light, on the second floor. It's moving. ... Not today. Keep walking."],
	[Vector2(-200, 716), "Your neighbour, pushing the handcart", "Park Roth. The pond, the old trees, the concert shell. Look at the ducks: nobody's fed them for a week."],
]
const PATROL := [Vector2(11, 150), Vector2(11, 300), Vector2(23, 440), Vector2(11, 300)]          # the scout car's round

var _cart: Node3D
var _seen_sights := {}
var _pusher := 0
var _scout := 0
var _patrol_i := 0
var _uncle := Vector2.ZERO                         # Uncle's hut
var _door := Vector2.ZERO
var _bed := Vector2.ZERO
var _bed_art: Node3D
var _stove_art: Node3D
var _huts: Array[Vector2] = []                     # the huts of these gardens
var _work := {}                                    # the host: who's digging, and for how long
var _hospital: OmniLight3D
var _alerted := false
var _bells_t := 0.0


func _init() -> void:
	NAME = "allotment"
	STAGES = ["", "Across the town", "The huts"]
	SUBTITLES = ["", "Holy Thursday, the next morning", "The allotments off ul. Ogrodowa"]
	HOURS = ["day", "day", "day"]
	SEASONS = ["bare", "bare", "bare"]
	SPAWN_STAGE = 2
	GATE_HP = 1000.0
	START_GOLD = 20
	FOOD_HINT = "the open shop on the Rynek, or Mrs Jadwiga in the gardens"
	CARRY_STAGES = []
	ARMIES = {1: ["ru", "eu"], 2: ["de"]}
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1, "kabanosy": 1}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"],
		"bread": ["Bread", 3, "+40 food, +22 health"], "kabanosy": ["Kabanosy", 5, "thin dry sausages: +30 food, +30 health"], "tea": ["Tea with lemon", 2, "+8 food, +10 health, warm hands"],
		"honey": ["Honey", 8, "last year's, from the gardens: +15 food, +60 health"], "kluski": ["Kluski", 4, "plain dumplings: +50 food, +30 health"], "aid": ["First-aid kit", 10, "+80 health, no food"],
		"hat": ["Helmet", 20, "14% less harm"], "mail": ["Plate vest", 40, "38% less harm"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "kabanosy": [30.0, 30.0], "tea": [8.0, 10.0], "honey": [15.0, 60.0], "kluski": [50.0, 30.0], "aid": [0.0, 80.0]}
	TRAPS = []
	SHOPS = {
		"rynek": {"name": "A shop on the Rynek, door open", "at": Vector2(-18.0, 30.0), "who": ["man", -21.0, 31.5, 100.0], "say": "Nobody's here. There's a jar by the till: people are paying what they can.", "goods": ["bread", "kabanosy", "tea", "aid"], "from": 1, "to": 1},
		"jadwiga": {"name": "Mrs Jadwiga's hut", "at": Vector2(-590.0, 440.0), "who": ["woman", -592.0, 437.5, 30.0], "say": "Take what you need. Bring back what you can.", "goods": ["tea", "honey", "kluski", "aid"], "from": 2, "to": 2},
	}
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	CUTS = {
		1: [{"from": V.call(120, 70, -330), "to": V.call(60, 60, -150), "look": V.call(0, 15, 40), "look2": V.call(-100, 10, 500), "secs": 9.0, "title": "Holy Thursday",
			"text": "Morning. The town is whole, and empty. The captain is counting: four hundred people, food for five days. Your uncle had an allotment on the far side of town."}],
		2: [{"from": V.call(-480, 60, 360), "to": V.call(-560, 35, 420), "look": V.call(-680, 5, 500), "secs": 8.0, "title": "The allotments",
			"text": "Hundreds of little huts and gardens, each one somebody's whole summer. A patrol of eight is going through them, kicking doors in and filling sacks."}],
		"end": [{"from": V.call(40, 120, -100), "to": V.call(10, 90, 60), "look": V.call(30, 25, 110), "secs": 8.0, "title": "Evening Mass",
			"text": "At the Gloria every bell in Racibórz rings at once. Then, as in every Catholic church on Holy Thursday, they fall silent until Easter. It's suddenly very quiet."},
			{"from": V.call(260, 30, -230), "to": V.call(225, 12, -265), "look": V.call(178, 3, -290), "secs": 9.0, "title": "One bell doesn't stop",
			"text": "It goes on and on, down by the river. The Oder is much too high, brown and quick. Somebody's standing in it up to the waist, quite still, facing the town."}],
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
	for h: Array in town.head["huts"]:                    # the huts
		if AREA.has_point(Vector2(h[0], h[1])):
			more.append([h[0], h[1], 1.6])
	paths.add(more, true)
	paths.way = WAY.map(func(v: Vector2) -> Array: return [v.x, v.y])


func inside(_p: Vector3) -> bool:
	return false


func _level_ready() -> void:
	for h: Array in town.head["huts"]:
		if h[0] > -860.0 and h[0] < -530.0 and h[1] > 340.0 and h[1] < 615.0:
			_huts.append(Vector2(h[0], h[1]))
	_huts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(Vector2(-640, 470)) < b.distance_to(Vector2(-640, 470)))
	_uncle = _huts[0] if _huts.size() > 0 else Vector2(-640, 470)
	for c: Node3D in town.era.charges:                    # (yesterday's charges are in the river)
		c.visible = false
	town.era.raise_flag()
	town.era.castle_lit(false)
	_hospital = OmniLight3D.new()                         # a light in a window of the old hospital
	_hospital.light_color = Color(1.0, 0.85, 0.6)
	_hospital.omni_range = 4.0
	_hospital.light_energy = 0.0
	town.add_child(_hospital)
	_hospital.global_position = Vector3(-41, town.height(-41, 618) + 8.0, 618)
	var d := paths.place(paths.nearest(Vector3(_uncle.x + 3.0, 0, _uncle.y)))          # the hut's door, and the bed in front of it: open ground
	_door = Vector2(d.x, d.z)
	var b := paths.place(paths.nearest(Vector3(_uncle.x, 0, _uncle.y + 6.0)))
	_bed = Vector2(b.x, b.z)
	_bed_art = Spotart.stand(self, town, "bed", _bed + Vector2(0, 1.6), 0.3)          # what you dig, and what you cook on
	_stove_art = Spotart.stand(self, town, "stove", _door + Vector2(1.6, 1.4), 1.2)


func _late(_id: int, mine: Dictionary) -> void:
	for id: String in ["grot", "hunting", "vis100"]:
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)


func _stage_start(s: int) -> void:
	_work.clear()
	_alerted = false
	var brought := _cart_load() if s == 1 else []          # what came on the last train's handcart is worth something now
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		if brought.has("medicine"):
			mine["food"]["aid"] = int(mine["food"].get("aid", 0)) + 2
		if brought.has("blankets"):
			mine["food"]["tea"] = int(mine["food"].get("tea", 0)) + 3
		_give(k, mine, -1)
	_show({"pusher": 0, "hut": 0, "bed": 0, "cooked": 0, "sights": [], "light": 0})


func _stage(s: int) -> void:
	match s:
		1:
			var pu := _spawn("man", WAY[1], 0.5)
			pu.post = pu.global_position
			_pusher = pu.id
			_show({"pusher": _pusher, "cart": _cart_load()})
			var sc := _spawn("scout", PATROL[1], 1.0)
			sc.hunt = false
			_scout = sc.id
			_patrol_i = 1
			_everyone("Captain Sowa", "Who here can grow a potato? ... You. Your uncle had an allotment, didn't he? Take the handcart and your neighbour. Bring back what grows.")
			if _cart_load().has("medicine"):
				_everyone("Doctor Lis", "You brought the medicine off that train. Take two of these with you, then, and don't be proud about using them.")
			if _cart_load().has("blankets"):
				_everyone("A grandmother in the castle hall", "Eleven of us slept under your blankets. Here's a flask of tea for the road. No, take it.")
		2:
			for i in 8:
				var at: Vector2 = _huts[(i * 7 + 3) % maxi(1, _huts.size())] if _huts.size() > 0 else GARDENS
				var f := _spawn("soldier", at + Vector2(2.5, 0), 1.0)
				f.hunt = false
				f.post = f.global_position
			var pu := _spawn("man", GARDENS + Vector2(8, -8), 0.5)
			pu.post = pu.global_position
			_pusher = pu.id
			_show({"pusher": _pusher, "cart": _cart_load()})
			if _cart_load().has("ammunition"):
				var co := _spawn("trooper", GARDENS + Vector2(5, -5), 0.5)
				co.post = co.global_position
				_everyone("A corporal from the castle", "You're the one who put the ammunition on the cart? Then this magazine's yours, really. I'll come and spend it with you.")
			_everyone("Mr Zenek", "Listen. Doors. They're going through the huts, hut by hut. Eight of them. We know these lanes and they don't.")


## The three things from the last train's handcart (the Fall remembers them), or flour, potatoes and medicine
func _cart_load() -> Array:
	var c: Variant = Profile.data.get("fall_cart", [])
	return c if c is Array and (c as Array).size() > 0 else ["flour", "potatoes", "medicine"]


func _home() -> Vector3:
	var s: int = view["stage"]
	var at: Vector2 = WAY[0] if s == 1 else GARDENS
	if s == 1:                                         # (on the way: the last corner somebody got to)
		at = WAY[int(view.get("leg", 0))]
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _stable(_s: int) -> void:
	pass


# ------------------------------------------------------------------ F
func _offer(p: Vector2) -> Array:
	if int(view["stage"]) != 2 or int(view.get("clear", 0)) == 0:
		return []
	if int(view.get("hut", 0)) == 0 and p.distance_to(_door) < 3.0:
		return ["hut", "F   Open Uncle's hut"]
	if int(view.get("hut", 0)) == 1 and int(view.get("bed", 0)) == 0 and p.distance_to(_bed) < 2.5:
		return ["bed", "F   Dig the first bed (stay with it)"]
	if int(view.get("bed", 0)) == 1 and int(view.get("cooked", 0)) == 0 and p.distance_to(_door) < 3.0:
		return ["cook", "F   Light the stove and cook"]
	return []


func _use(who: int, what: String) -> void:
	var p := place_of(who)
	if p == Vector3.INF or int(view["stage"]) != 2:
		return
	var at := Vector2(p.x, p.z)
	var cart: Array = view.get("cart", [])
	if what == "hut" and int(view.get("hut", 0)) == 0 and at.distance_to(_door) < 5.0:
		_show({"hut": 1})
		_everyone("Uncle's hut", "A stove, a water butt, a brick oven out the back, and on the shelf a jar of last year's honey.")
		for k in [1] + town.together._here.keys():
			var mine := _kit_of(k)
			mine["food"]["honey"] = int(mine["food"].get("honey", 0)) + 1
			_give(k, mine, -1)
	elif what == "bed" and int(view.get("bed", 0)) == 0 and int(view.get("hut", 0)) == 1 and at.distance_to(_bed) < 4.0 and not _work.has(who):
		_work[who] = 0.0
		at_work(who, "Dig the first bed (stay with it)", 6.0, _bed)
		_tell(who, "", "You don't have to hold F: just stay close.")
	elif what == "cook" and int(view.get("cooked", 0)) == 0 and int(view.get("bed", 0)) == 1 and at.distance_to(_door) < 5.0:
		_show({"cooked": 1})
		if cart.has("flour"):
			_everyone("", "Flour from the handcart, warm water, a pinch of salt. Roll it, cut it, boil it till it floats. The first plain dumplings, and a loaf in the oven for the castle.")
		else:
			_everyone("Mrs Jadwiga", "No flour? I've half a bag. ... Roll it thinner. Thinner! There. Now they'll float.")
		for k in [1] + town.together._here.keys():
			var mine := _kit_of(k)
			mine["food"]["kluski"] = int(mine["food"].get("kluski", 0)) + 3
			_give(k, mine, -1)


# ------------------------------------------------------------------ what everybody sees change
func _view_changed(was: Dictionary) -> void:
	if int(view.get("bed", 0)) == 1 and _bed_art and not _bed_art._done:
		_bed_art.finish()
	if int(view.get("cooked", 0)) == 1 and _stove_art and not _stove_art._done:
		_stove_art.finish()
	if view.get("pusher", 0) != was.get("pusher", 0):
		_cart = null
	if view.get("cart", []) != was.get("cart", []) and is_instance_valid(_cart):
		WarTown.load_cart(_cart, view.get("cart", []))
	if int(view.get("light", 0)) != int(was.get("light", 0)) and _hospital:
		var t := create_tween()
		for i in 4:
			t.tween_property(_hospital, "light_energy", 2.2, 0.6)
			t.tween_property(_hospital, "global_position:x", _hospital.global_position.x + (3.0 if i % 2 == 0 else -3.0), 1.2)
			t.tween_property(_hospital, "light_energy", 0.4, 0.8)
		t.tween_property(_hospital, "light_energy", 0.0, 1.0)


func _level_process(_dt: float, _me: Vector3) -> void:
	if not is_instance_valid(_cart) and view.get("pusher", 0) != 0 and fighters.has(int(view["pusher"])):
		_cart = WarTown.handcart()
		_cart.position = Vector3(0, 0, -1.6)
		fighters[int(view["pusher"])].folk.add_child(_cart)
		WarTown.load_cart(_cart, view.get("cart", []))


# ------------------------------------------------------------------ the host: the story
func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _across(dt)
		2: _gardens(dt)


func _across(_dt: float) -> void:
	var lead := Vector3.INF                         # whoever's furthest along
	var leg: int = int(view.get("leg", 0))
	var most := -1
	for k in standing():                            # whoever's furthest along the way (a corner within 40 m of them; never back)
		var p := place_of(k)
		var best := -1
		var far := 40.0
		for i in range(leg, WAY.size()):
			var d := Vector2(p.x, p.z).distance_to(WAY[i])
			if d < far:
				far = d
				best = i
		if best > most or lead == Vector3.INF:
			most = maxi(best, most)
			lead = p
	leg = maxi(leg, most)
	if leg != int(view.get("leg", 0)):
		_show({"leg": leg})
	if _step == 0:
		_step = 1
		_show({"goal": "Take the handcart across the town to the allotments", "mark": [GARDENS.x, GARDENS.y]})
	if fighters.has(_pusher) and lead != Vector3.INF:          # your neighbour follows you with the handcart
		var pu: Fighter = fighters[_pusher]
		if (Engine.get_physics_frames() % 30) == 0:
			pu.post = paths.place(paths.nearest(lead - (lead - pu.global_position).normalized() * 3.0)) if pu.global_position.distance_to(lead) > 5.0 else pu.global_position
	for i in SIGHTS.size():                              # what you pass
		var q: Array = SIGHTS[i]
		if not _seen_sights.has(i) and lead != Vector3.INF and Vector2(lead.x, lead.z).distance_to(q[0]) < 30.0:
			_seen_sights[i] = true
			_everyone(q[1], q[2])
			if i == 2:
				_show({"light": 1})
	if fighters.has(_scout):                             # the scout car goes round and round
		var sc: Fighter = fighters[_scout]
		if not sc.hunt:
			var to: Vector2 = PATROL[_patrol_i]
			sc.post = Vector3(to.x, 0, to.y)
			if Vector2(sc.global_position.x, sc.global_position.z).distance_to(to) < 6.0:
				_patrol_i = (_patrol_i + 1) % PATROL.size()
			if sc.target != 0 and sc.target > 0:          # it's seen you
				sc.hunt = true
				_everyone("Mr Zenek", "It's seen us! Get behind something!")
				_wave({"soldier": 2}, Vector2(sc.global_position.x, sc.global_position.z), 4.0)
	if lead != Vector3.INF and Vector2(lead.x, lead.z).distance_to(GARDENS) < 22.0 and _step == 1:
		_step = 2
		_t = 0.0
		_purse(15, "You crossed the town")
	elif _step == 2 and _t > 3.0:
		_begin(2)
	if _step == 1:
		_note("The allotments: %d m" % int(_left(leg, lead)))


func _left(leg: int, at: Vector3) -> float:
	if at == Vector3.INF:
		return 0.0
	var d := Vector2(at.x, at.z).distance_to(WAY[leg])
	for i in range(leg, WAY.size() - 1):
		d += WAY[i].distance_to(WAY[i + 1])
	return d


func _gardens(dt: float) -> void:
	if _step == 0:
		_step = 1
		_gates_t = 0.0
		_show({"goal": "Clear the gardens: eight of them", "mark": null, "clear": 0})
	elif _step == 1:
		if not _alerted:                                   # until they know you're there, they go hut to hut
			if _killed > 0:                                # (one of them gone without a sound counts too)
				_alerted = true
			for id: int in fighters:
				var f: Fighter = fighters[id]
				if f.kind != "soldier":
					continue
				if f.hp < float(f.d["hp"]) or (f.target > 0):
					_alerted = true
				elif randf() < dt / 9.0 and _huts.size() > 0:
					var h: Vector2 = _huts[randi() % _huts.size()]
					f.post = paths.place(paths.nearest(Vector3(h.x + 2.5, 0, h.y)))
			if _alerted:
				for id: int in fighters:
					if fighters[id].kind == "soldier":
						fighters[id].hunt = true
				_everyone("Mr Zenek", "They've seen us! Use the hedges!")
				_gates_t = _all + 12.0
				if _cart_load().has("radio"):                  # (the radio from the train: you hear them calling for help, and there's time)
					_gates_t = _all + 40.0
					_everyone("The radio on the handcart", "... all units, trouble in the gardens by the canal, four men on foot from the road, over ...")
		if _alerted and _gates_t > 0.0 and _gates_t < _all:          # the shooting brings more of them up the road
			_gates_t = -1.0
			_wave({"soldier": 4}, Vector2(-470, 390), 6.0)
			_everyone("Mr Zenek", "More of them, from the road! By the water butts, quick!")
		_note("%d of them" % _enemies())
		if _t > 5.0 and _enemies() == 0 and _gates_t < 0.0:          # (the ones from the road too)
			_step = 2
			_t = 0.0
			_purse(20, "The gardens are yours")
			for i in 6:
				var at: Vector2 = _huts[(i * 5 + 1) % maxi(1, _huts.size())] if _huts.size() > 0 else GARDENS
				var f := _spawn("man" if i % 2 == 0 else "woman", at + Vector2(2.5, 0), 0.5)
				f.post = paths.place(paths.nearest(Vector3(_uncle.x + randf_range(-6, 6), 0, _uncle.y + randf_range(4, 9))))
			_everyone("A neighbour, from under a bed", "Are they gone? ... They are. Holy Mother, they are.")
			_show({"clear": 1, "goal": "Uncle's hut", "mark": [_door.x, _door.y], "note": ""})
	elif _step == 2:
		for who: int in _work.keys():                      # digging: stay with it for six seconds
			var p := place_of(who)
			if p == Vector3.INF or Vector2(p.x, p.z).distance_to(_bed) > 4.0:
				_work.erase(who)
				at_work(who)
				continue
			_work[who] = float(_work[who]) + dt
			if float(_work[who]) > 6.0:
				_work.clear()
				_show({"bed": 1, "work": []})
				if (view.get("cart", []) as Array).has("potatoes"):
					_everyone("", "The first bed, dug. You plant the seed potatoes from the handcart, a foot apart, the way your uncle did.")
				else:
					_everyone("Mrs Jadwiga", "No seed potatoes? Here. My husband kept these for spring. He'd want them in the ground.")
		var g := "Uncle's hut"
		if int(view.get("hut", 0)) == 1:
			g = "Dig the first bed, in front of the hut" if int(view.get("bed", 0)) == 0 else ("Cook: the stove in the hut" if int(view.get("cooked", 0)) == 0 else "")
		if g != view["goal"]:
			_show({"goal": g, "mark": [_bed.x, _bed.y] if g.begins_with("Dig") else [_door.x, _door.y]})
		if int(view.get("cooked", 0)) == 1:
			_step = 3
			_t = 0.0
			_purse(20, "A home")
			_show({"goal": "", "mark": null})
			_everyone("Mr Zenek", "Somebody's got an accordion. Sit down. Eat. Nobody's going to hurry you today.")
	elif _step == 3 and _t > 8.0:
		_step = 4
		_t = 0.0
		_show({"party": true, "end": {"saved": 6, "killed": _killed, "secs": int(_all), "bank": town.gold}})
		var i := 0
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.d["side"] == 0:
				var a := TAU * i / 8.0
				f.post = paths.place(paths.nearest(Vector3(_uncle.x + cos(a) * 4.0, 0, _uncle.y + 7.0 + sin(a) * 3.0)))
				i += 1
	elif _step == 4:
		_bells_t += dt
		if _bells_t > 2.6 and _t < 30.0:
			_bells_t = 0.0
			_hear("bell", [Vector3(22, 30, -4), Vector3(40, 30, 110), Vector3(64, 14, -420)].pick_random())


func _feast() -> void:
	Sfx.loop("feast", true)
	Sfx.loop("crowd", true)
	Sfx.near("cheer")
	screen.title("Uncle's allotment.  A home", "Next: phase 1, 1241. The river has given somebody back")
	Profile.won("allotment", town.gold)
	Profile.reached("1241", 1)
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4:
			f.folk.hold("")
			_enjoy(f.folk, id)


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	return (W.of("You crossed the whole town with a handcart and took the gardens back from %d soldiers.\nIt took you %s.\n\n" % [e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
		+ W.of("WHAT'S TRUE\nThe column of Our Lady on the Rynek was put up in 1727, after the plague. The old hospital on ul. Bema has stood empty for years. On Holy Thursday the church bells ring at the Gloria and then stay silent until Easter. The allotments are real; the war isn't.\n\n")
		+ W.of("Phase 1 is next: 1241, from the menu. Esc to leave."))
