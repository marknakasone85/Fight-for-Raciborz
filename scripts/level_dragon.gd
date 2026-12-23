extends "res://scripts/level_story.gd"
## The third monster hunt (LEVEL-DRAGON.md; from STORY.md's list of Polish monsters): the leszy in the Obora forest, the bies at a wayside shrine at midnight, and the Wawel dragon at the flooded gravel pits, beaten
## the old way: a sheep full of sulphur, a great thirst, and a lake. October 2026, eastern map. The leszy isn't killed: somebody felled his oaks.

const ELA := "Grandmother Ela"
const OLEK := "Olek, the forest ranger"
const LENA := "Lena, from the brewery"
const BIES := "The bies"
const EDGE := Vector2(306, -1586)                 # where the path goes into the wood
const LOST := [Vector2(372, -1714), Vector2(424, -1752), Vector2(346, -1662)]
const STUMP := Vector2(470, -1762)
const SHRINE := Vector2(-640, 470)
const SACKS := [Vector2(-632, 458), Vector2(-652, 462), Vector2(-646, 484)]
const SHEEP := [Vector2(-522, 520), Vector2(-506, 560), Vector2(-522, 602)]
const SHORE := Vector2(-468, 560)                 # where he drinks

var _by := 0.0                                    # how long he's been at a sheep, or at the water
var _begged := false


func _fill() -> void:
	NAME = "dragon"
	FOOD_HINT = "Grandmother Ela has some in her car"
	LOYAL = false
	START_GOLD = 45
	FINDS = 6
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1, "pierogi": 1}, "traps": {"pitch": 1}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"], "bread": ["Bread", 3, "+40 food, +22 health"], "tea": ["Tea from a thermos", 2, "+8 food, +15 health"], "aid": ["First-aid kit", 10, "+80 health, no food"],
		"vis100": ["VIS 100", 30, "the army's pistol"], "crossbow": ["Crossbow", 45, "slow, hard, and through scales"], "nadziak": ["Nadziak", 45, "the war hammer: through armour"],
		"hat": ["Miner's helmet", 20, "14% less harm"], "mail": ["Fireman's coat", 45, "38% less harm"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt and slow them"], "pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "tea": [8.0, 15.0], "aid": [0.0, 80.0]}
	TRAPS = ["garlic", "pitch"]
	var all := ["pierogi", "bread", "tea", "aid", "vis100", "crossbow", "nadziak", "hat", "mail", "garlic", "pitch"]
	SHOPS = {
		"car1": {"name": "Olek's jeep", "at": EDGE + Vector2(-6, 5), "who": ["today", EDGE.x - 8.0, EDGE.y + 6.5, 60.0], "say": "Take the petrol. I never said that. A forest ranger never said that.", "goods": all, "from": 1, "to": 1},
		"car2": {"name": "Grandmother Ela's car", "at": Vector2(-706, 492), "who": ["woman", -708.5, 494.0, 60.0], "say": "Salt's in the front, soup's in the back. Don't mix them up. Well, a little.", "goods": all, "from": 2, "to": 2},
		"car3": {"name": "Grandmother Ela's car", "at": Vector2(-618, 548), "who": ["woman", -620.5, 546.5, 100.0], "say": "The coat's a fireman's. He said bring it back clean. I said we'd see.", "goods": all, "from": 3, "to": 3},
	}
	PROPS = [["stump", STUMP], ["stump", STUMP + Vector2(9, 6)], ["stump", STUMP + Vector2(-8, 8)], ["sapling", STUMP + Vector2(2.5, -3.5)], ["sapling", STUMP + Vector2(6.5, 3.0)], ["sapling", STUMP + Vector2(-4.5, 4.0)],
		["shrine", SHRINE, 0.6], ["sack", SACKS[0], 0.3], ["sack", SACKS[1], 1.4], ["sack", SACKS[2], 2.2],
		["sheep", SHEEP[0], 0.7], ["sheep", SHEEP[1], 2.0], ["sheep", SHEEP[2], -0.6], ["trailer", Vector2(-606, 540), 0.5], ["fire", Vector2(-612, 566)]]
	FEAST = {"at": Vector2(-606, 556), "title": "The dragon of Racibórz", "sub": "Breakfast by the lake. It's a little lower than it was", "hour": "dawn"}
	ENDING = "%d of them won't trouble anybody again, and a forest has its lord back.\nIt took you %s."
	TRUE_ = "The dragon lived under Wawel hill in Kraków. The oldest book that tells of him, by Master Wincenty, is from about 1200; there the king's sons do it. In the version every Polish child knows, it's a shoemaker's boy called Skuba, with a sheepskin full of sulphur. A bronze dragon stands under Wawel today, and breathes real fire every few minutes. The leszy, the lord of the forest who makes people walk in circles, and the bies, a devil older than the devil, are in the stories of all the Slavs. What none of them ever did, as far as we know, is come to Racibórz."
	var wood := Rect2(236, -1960, 420, 420)
	var field := Rect2(-800, 396, 352, 330)
	PLAY = [{},
		{"name": "The lord of the forest", "sub": "Obora, before dark", "hour": "dusk", "season": "autumn", "home": EDGE, "area": wood, "arms": ["hunting", "fireaxe", "szabla"],
			"cut": [{"from": V(170, 95, -1470), "to": V(250, 62, -1545), "look": V(420, 25, -1720), "secs": 8.0, "title": "Round and round",
					"text": "Three people went into the Obora forest this morning for mushrooms. It's a forest you can cross in an hour. They've been ringing since noon, and every time they say the same: we've just passed that oak again."},
				{"from": V(484, 20, -1748), "to": V(478, 15, -1754), "look": V(468, 10, -1763), "secs": 7.0, "title": "Three stumps", "text": "Somebody came at night with a chainsaw and a lorry. The biggest of the three was a sapling when Sobieski rode to Vienna."}],
			"people": [["today_w", LOST[0], {"tag": "lost", "stay": true}], ["today", LOST[1], {"tag": "lost", "stay": true}], ["today_w", LOST[2], {"tag": "lost", "stay": true}]],
			"steps": [
				{"do": "wait", "secs": 15.0, "goal": "Listen to Olek", "say": [[OLEK, "My grandfather would have said: the leszy's leading them. The lord of the forest. You turn your coat inside out, and then you can see the way."], [OLEK, "I've turned my coat inside out. Don't tell the office."]]},
				{"do": "use", "goal": "Find the three mushroom pickers", "max": 300.0, "wave": [[{"wolf": 3}, Vector2(440, -1790)]], "horn": "howl",
					"spots": [[LOST[0], "F   Come with me", 1.2], [LOST[1], "F   Come with me", 1.2], [LOST[2], "F   Come with me", 1.2]], "pay": [15, "Three people and eleven kilos of mushrooms"]},
				{"do": "escort", "tag": "lost", "to": EDGE + Vector2(6, -6), "r": 12.0, "max": 240.0, "goal": "Bring them out of the forest. Don't let go of each other", "waves": [[10.0, {"wolf": 3}, Vector2(400, -1640)]],
					"say": [["A mushroom picker", "We passed that oak nine times. The last time, it had moved."]], "pay": [20, "All three, and the mushrooms"]},
				{"do": "boss", "kind": "leszy", "at": STUMP + Vector2(10, -8), "hp": 950, "with": {"wolf": 2}, "who": "The leszy", "max": 420.0, "home": Vector2(436, -1748), "mark": STUMP, "goal": "The leszy, by the three stumps. He's as old as the trees: use fire, use the axe, and keep moving",
					"say": [[OLEK, "That tree. That tree over there. It's LOOKING at us."]], "pay": [40, "He's stopped"]},
				{"do": "wait", "secs": 13.0, "goal": "He's gone down on one knee, by the biggest stump", "say": [[OLEK, "He isn't guarding them. ... He's holding its hand. What's left of it."], [OLEK, "I've got three little oaks in the jeep. For the school. Quick."]]},
				{"do": "use", "goal": "Plant three oaks where the old ones stood", "max": 160.0, "spots": [[STUMP + Vector2(2.5, -3.5), "F   Plant the oak", 3.0], [STUMP + Vector2(6.5, 3.0), "F   Plant the oak", 3.0], [STUMP + Vector2(-4.5, 4.0), "F   Plant the oak", 3.0]], "pay": [30, "In three hundred years they'll be a sight"]},
				{"do": "wait", "secs": 14.0, "goal": "Let him go", "call": "_home_he_goes", "say": [[OLEK, "He's bowed. Did you see that? To US. ... I'm going to find that lorry."], [ELA, "Good. Now, dears, about the lake. Something's been eating Mr Zenek's sheep. Whole."]]}]},
		{"name": "The bies", "sub": "A shrine by the road, midnight", "hour": "night", "season": "autumn", "home": Vector2(-694, 486), "area": field, "arms": ["hunting", "fireaxe", "szabla"],
			"cut": [{"from": V(-740, 40, 420), "to": V(-690, 22, 446), "look": V(-640, 9, 470), "secs": 8.0, "title": "A crossroads",
					"text": "Every village in Poland has a shrine where two roads meet. People will tell you it's for travellers. The old ones will tell you it's for keeping something in."},
				{"from": V(-628, 10, 474), "to": V(-632, 9, 473), "look": V(-646, 8, 466), "secs": 6.0, "title": "Yellow sacks", "text": "You can't buy sulphur at midnight. But there's always been somebody who has some."}],
			"steps": [
				{"do": "wait", "secs": 17.0, "goal": "Listen to Grandmother Ela", "say": [[ELA, "It's a dragon. Don't look at me like that. It's THE dragon, he's come down the river. In Kraków they finished him with sulphur, and guess who sits on all the sulphur."],
					[ELA, "A bies. A devil, but older, and with worse manners. Pour salt round the shrine, three heaps, and he can't get away from you. Mind you, you can't get away from him either."]]},
				{"do": "use", "goal": "Pour the salt: three heaps round the shrine", "max": 240.0, "wave": [[{"utopek": 3}, Vector2(-560, 560)]], "horn": "splash",
					"spots": [[SHRINE + Vector2(9, 2), "F   Pour the salt", 2.0], [SHRINE + Vector2(-6, 8), "F   Pour the salt", 2.0], [SHRINE + Vector2(-3, -9), "F   Pour the salt", 2.0]], "pay": [15, "The ring is closed"]},
				{"do": "boss", "kind": "bies", "at": SHRINE + Vector2(3, 3), "hp": 900, "with": {"utopek": 2}, "who": BIES, "max": 420.0, "mark": SHRINE, "goal": "The bies. He's never where you last saw him: turn round",
					"say": [[BIES, "Salt! How charming. How ... rustic. Shall we make a bargain, before I eat you?"], [ELA, "He says that to everybody. DON'T SHAKE HANDS!"]], "pay": [40, "He's gone back where he came from, by the short way"]},
				{"do": "use", "goal": "Take his sulphur: three sacks", "max": 160.0, "spots": [[SACKS[0], "F   Shoulder a sack of sulphur", 2.0], [SACKS[1], "F   Shoulder a sack of sulphur", 2.0], [SACKS[2], "F   Shoulder a sack of sulphur", 2.0]], "pay": [20, "It smells of eggs, and of him"]},
				{"do": "wait", "secs": 12.0, "goal": "To the lake. It's nearly morning", "say": [[ELA, "Open the windows, all of them. And somebody hold my sewing box."]]}]},
		{"name": "The dragon", "sub": "The flooded gravel pits, first light", "hour": "dawn", "season": "autumn", "home": Vector2(-604, 560), "area": field, "arms": ["hunting", "fireaxe", "szabla"], "drums": true,
			"cut": [{"from": V(-640, 46, 640), "to": V(-590, 26, 610), "look": V(-440, 8, 560), "secs": 8.0, "title": "The gravel pits",
					"text": "They dug gravel here for the motorway, and then the water came. It's deep, it's clean, and people swim in it in July. This morning it's steaming."},
				{"from": V(-500, 9, 552), "to": V(-494, 10, 554), "look": V(-466, 7, 562), "secs": 7.0, "title": "Something has been drinking", "text": "The grass along the shore is burnt in a half circle, eleven metres across. In the middle of it lies one sheep's bell."}],
			"steps": [
				{"do": "wait", "secs": 19.0, "goal": "Listen to Grandmother Ela", "say": [[ELA, "There was a shoemaker's boy, Skuba. He took a sheepskin, stuffed it with sulphur, sewed it up and left it by the cave. The dragon ate it, and it burned him so that he drank half the Vistula."],
					[LENA, "And then?"], [ELA, "And then there was a very loud noise, and Kraków needed new windows."]]},
				{"do": "use", "goal": "Stuff three sheepskins with sulphur, and sew them up", "max": 200.0,
					"spots": [[Vector2(-603, 538), "F   Stuff the sheepskin", 3.0], [Vector2(-608, 543), "F   Sew it up", 3.0], [Vector2(-603, 545), "F   Give it a face", 2.0]], "pay": [15, "Three very nice sheep"], "after": [[LENA, "This one's looking at me."]]},
				{"do": "use", "goal": "THE DRAGON! Bullets bounce off him. Put the sheep out on the grass, and run sideways from his fire", "max": 260.0, "call": "_he_comes",
					"spots": [[SHEEP[0], "F   Put the sheep down", 1.6], [SHEEP[1], "F   Put the sheep down", 1.6], [SHEEP[2], "F   Put the sheep down", 1.6]],
					"say": [[LENA, "It's ... it's quite a LARGE dragon."], [ELA, "When he throws his head back, count one, and run to the side!"]]},
				{"do": "eat", "max": 90.0, "goal": "Get back, and let him eat", "say": [[ELA, "That's it. Good boy. Eat up. All three, there's a good dragon."]]},
				{"do": "drink", "max": 70.0, "goal": "He's on fire inside, and he's drinking the lake! His belly's as thin as a balloon: SHOOT IT", "pay": [100, "The dragon of Racibórz"],
					"say": [[LENA, "He's getting bigger. Is he meant to be getting bigger?"], [ELA, "Behind the car, everybody! And somebody shoot him!"]]},
				{"do": "wait", "secs": 17.0, "goal": "It's raining lake", "call": "_rain", "say": [[LENA, "There's a carp on my head."], [ELA, "Kraków had a dragon for a thousand years, and what did they do with him? A statue. ... Who's hungry?"]]}]}]


# ------------------------------------------------------------------ what only this level does
func _stage_start(s: int) -> void:
	super(s)
	_begged = false
	_by = 0.0
	_show({"sheep": [0, 0, 0], "oaks": [], "sacks": []})


func _spot_done(q: Array) -> void:
	var said: String = q[2]
	if said.contains("sheep down"):
		var l: Array = (view["sheep"] as Array).duplicate()
		l[int(q[0])] = 1
		_show({"sheep": l})
	elif said.contains("oak"):
		_show({"oaks": view.get("oaks", []) + [int(q[0])]})
	elif said.contains("sulphur"):
		_show({"sacks": view.get("sacks", []) + [int(q[0])]})
	super(q)


func _view_changed(was: Dictionary) -> void:
	super(was)
	var era: Node = town.era
	if not era.has_method("thing"):
		return
	for i in 3:
		era.thing("sheep", i, int((view.get("sheep", [0, 0, 0]) as Array)[i]) == 1)
		era.thing("sapling", i, (view.get("oaks", []) as Array).any(func(k: Variant) -> bool: return int(k) == i))
		era.thing("sack", i, not (view.get("sacks", []) as Array).any(func(k: Variant) -> bool: return int(k) == i))


func _smok() -> Fighter:
	for id: int in fighters:
		if fighters[id].kind == "smok" and not fighters[id].down:
			return fighters[id]
	return null


func _he_comes() -> void:
	var f := _spawn("smok", Vector2(-486, 640), 2.0)
	f.hunt = true
	_boss = f.id
	_hear("roar", f.global_position)


## A sheep, and then the lake: he can't think of anything else
func lure(f: Fighter) -> Vector3:
	if f.kind != "smok":
		return Vector3.INF
	if _st.get("do", "") == "drink":
		return Vector3(SHORE.x, 0, SHORE.y)
	if _st.get("do", "") == "eat":
		var best := Vector3.INF
		for i in 3:
			if int(view["sheep"][i]) == 1:
				var p := Vector3(SHEEP[i].x, 0, SHEEP[i].y)
				if best == Vector3.INF or f._flat(p) < f._flat(best):
					best = p
		return best
	return Vector3.INF


func _is_done(dt: float) -> bool:
	var f := _smok()
	match str(_st["do"]):
		"eat":
			if f == null:
				return true
			var to := lure(f)
			if to == Vector3.INF:
				return true
			if f._flat(to) < 5.6:
				if _by == 0.0:
					acted(f.id, "bite")
				_by += dt
				if _by > 1.5:
					_by = 0.0
					var l: Array = (view["sheep"] as Array).duplicate()
					for i in 3:
						if Vector2(to.x, to.z).distance_to(SHEEP[i]) < 0.5:
							l[i] = 2
					_show({"sheep": l})
					_note("%d to go" % l.count(1))
			return false
		"drink":
			if f == null:
				return true
			if f._flat(Vector3(SHORE.x, 0, SHORE.y)) < 5.6:
				if _by == 0.0:
					acted(f.id, "swell")
					f.d = f.d.duplicate()
					f.d["armour"] = 1.35
					f.hp = 1300.0
				if int(_by / 2.2) != int((_by + dt) / 2.2):
					_hear("gulp", f.global_position)
				_by += dt
			if _by > 34.0:                                 # (he bursts by himself in the end, as in the story)
				_take(f.id, 99999.0, Vector3.FORWARD, 0)
			return false
	return super(dt)


func _rain() -> void:
	_show({"rain": 1})
	for i in 5:
		get_tree().create_timer(1.0 + i * 0.7, false).timeout.connect(func() -> void: _hear("splash", Vector3(SHORE.x - 14.0 - i * 5.0, 8, SHORE.y + 9.0 * (i - 2))))


func _story(dt: float) -> void:
	if _st.get("do", "") == "boss" and fighters.has(_boss) and not fighters[_boss].down and not _begged:          # the leszy gives up before it's too late
		var f: Fighter = fighters[_boss]
		if f.kind == "leszy" and f.hp < float(_st["hp"]) * 0.24:
			_begged = true
			var at := f.global_position
			var turn := f.yaw
			drop(f.id)
			var g := _spawn("leszyfriend", Vector2(at.x, at.z), 0.1)
			g.yaw = turn
			g.post = paths.place(paths.nearest(Vector3(STUMP.x - 2.6, 0, STUMP.y - 1.5)))
			for id: int in fighters:                       # (and his wolves go with him)
				if fighters[id].kind == "wolf" and not fighters[id].down:
					fighters[id].fleeing = true
					fighters[id].post = Vector3(at.x + 90.0, 0, at.z - 60.0)
			_hear("howl", at)
	super(dt)


func _home_he_goes() -> void:
	for id: int in fighters:
		if fighters[id].kind == "leszyfriend":
			fighters[id].post = paths.place(paths.nearest(Vector3(560, 0, -1880)))
	_hear("howl", Vector3(560, 20, -1880))
