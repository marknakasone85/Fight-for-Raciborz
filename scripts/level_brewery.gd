extends "res://scripts/level_story.gd"
## The castle brewery (asked: "the Racibórz brewery"), October 2026: in the hall rooms.gd has built in the castle's north wing, where the brewery really is. By day the first barrel, with cellar goblins
## (skrzaty) stealing whatever isn't nailed down; by night the basilisk, whose look kills, and the old way of dealing with one: a mirror (LEVEL-BREWERY.md). That the last brewmaster before the wars took
## his recipe to the grave is what they really say.

const Rooms := preload("res://scripts/rooms.gd")
const TAD := "Tadeusz, the master brewer"
const LENA := "Lena, his apprentice"
const YARD := Vector2(66, -410)

var _stared := -99.0


## A place in the hall: straight in from the door, and to the right
static func _hall(u: float, v: float) -> Vector2:
	var p := Rooms.brew_plan()
	return p["o"] + p["x"] * u + p["al"] * v


func _fill() -> void:
	NAME = "brewery"
	AREA = Rect2(-10, -500, 190, 160)
	FOOD_HINT = "the bar's open"
	LOYAL = false                                        # (monsters aren't invaders)
	START_GOLD = 40
	FINDS = 4
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"], "bread": ["Bread and dripping", 3, "+40 food, +22 health"], "beer": ["Castle beer", 4, "+10 food, and courage for a minute"], "honeybeer": ["Honey beer", 7, "the castle's own: +15 food, +35 health, and courage"],
		"aid": ["First-aid kit", 10, "+80 health, no food"], "crossbow": ["Crossbow", 45, "slow, hard, and through scales"], "nadziak": ["Nadziak", 45, "the war hammer: through armour"],
		"hat": ["Szyszak", 25, "the Polish lobster-tail helmet: 14% less harm"], "mail": ["Breastplate", 60, "38% less harm"], "garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt and slow them"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "beer": [10.0, 12.0], "honeybeer": [15.0, 35.0], "aid": [0.0, 80.0]}
	TRAPS = ["garlic"]
	SHOPS = {
		"museum": {"name": "The castle museum's shop", "at": Vector2(83, -404), "who": ["today_w", 85.5, -403.0, 280.0], "say": "They're copies. Good copies. Bring them back clean, and I never saw you.", "goods": ["nadziak", "crossbow", "hat", "mail", "garlic", "pierogi", "aid"], "from": 1, "to": 2},
	}
	PROPS = [["sacks", Vector2(92, -391), 0.3], ["hops", Vector2(40, -404), 0.5], ["barrels", Vector2(58, -441), 0.0], ["cart", Vector2(76, -396), 0.8, Color(0.72, 0.62, 0.36)], ["torch", Vector2(52, -432)], ["torch", Vector2(80, -424)]]
	FEAST = {"at": YARD, "title": "The first barrel", "sub": "Racibórz honey beer, from a recipe nobody had seen for a hundred years", "hour": "dusk"}
	ENDING = "One barrel, one recipe, and %d uninvited guests seen off.\nIt took you %s."
	TRUE_ = "The brewery is real, and it's still there, in the castle's north wing. It's on record in 1567; after a fire in 1858 it was rebuilt to run on steam, with its cellars deep in the castle hill, and beer was kept in wooden barrels until 1945. They do say that one of its brewmasters took his secret recipe to the grave. Goblins in the cellar, and a basilisk killed with a mirror, are old Polish stories: the best-known basilisk lived under Warsaw."
	var kettle_l := _hall(6.7, -2.6)
	var kettle_r := _hall(6.7, 2.4)
	var vats := _hall(4.6, -4.9)
	PLAY = [{},
		{"name": "The first barrel", "sub": "The castle brewery, an October morning", "hour": "day", "season": "autumn", "home": Vector2(70, -414), "cell": 1.0, "arms": ["szabla", "fireaxe"],
			"cut": [{"from": V(120, 40, -360), "to": V(84, 26, -396), "look": V(42, 14, -456), "secs": 9.0, "title": "The castle brewery",
					"text": "There has been beer in this castle for as long as anybody has written things down. On Saturday it's the brewery's birthday, and the whole town is coming to drink its health."},
				{"from": V(46, 13, -449), "to": V(44, 12.6, -453), "look": V(38, 12.4, -464), "secs": 7.0, "title": "Somebody's been in", "text": "The kettles were polished last night. This morning there are small muddy footprints on them. On the inside, too."}],
			"steps": [
				{"do": "wait", "secs": 16.0, "goal": "Listen to Tadeusz", "say": [[TAD, "Four things go into a beer: water, malt, hops and time. Into ours, honey as well. Yesterday I had all of them. Today I've got time."], [LENA, "They took it. The little ones, out of the cellar. I saw a hat!"]]},
				{"do": "clear", "tag": "thieves", "mark": _hall(2.4, 0.0), "max": 240.0, "goal": "Into the brewery! Throw the goblins out", "people": [["skrzat", _hall(6.0, 0.0), {"n": 6, "tag": "thieves", "stay": true, "spread": 3.0}]],
					"say": [[TAD, "Get out of my kettle! You, with the beard! ... You, with the OTHER beard!"]], "pay": [15, "Six goblins, out of the door"]},
				{"do": "use", "goal": "Bring what the beer needs: water, malt, hops and honey", "max": 320.0, "wave": [[{"skrzat": 3}, Vector2(98, -418)]], "horn": "cackle",
					"spots": [[_well() + Vector2(2.6, 1.0), "F   Draw water from the castle's well", 3.0], [Vector2(87.6, -394.0), "F   Shoulder a sack of malt", 2.0], [Vector2(42.5, -402.0), "F   Pick the hops", 3.0], [Vector2(74.0, -393.5), "F   Take a comb of honey", 2.0]],
					"pay": [20, "Everything a beer needs, except patience"]},
				{"do": "use", "goal": "Into the kettles with it", "max": 200.0,
					"spots": [[kettle_l, "F   Pour in the water and the malt", 3.0], [kettle_r, "F   Throw in the hops", 2.5], [vats, "F   Stir in the honey", 3.0]], "say": [[LENA, "The notebook says: \"slowly, as if you loved somebody\". That's the whole page."]]},
				{"do": "hold", "at": _hall(5.0, 0.0), "r": 13.0, "secs": 46.0, "goal": "It's boiling! Don't let them near the kettles", "horn": "cackle",
					"waves": [[2.0, {"skrzat": 4}, Vector2(70, -434)], [18.0, {"skrzat": 4}, Vector2(96, -418)], [34.0, {"skrzat": 5}, Vector2(66, -428)]], "say": [[TAD, "More of them! There's never been so many. It's as if something was driving them UP."]], "pay": [30, "Not a drop stolen"]},
				{"do": "fight", "left": 0, "min": 2.0, "max": 60.0, "goal": "See the last of them off"},
				{"do": "wait", "secs": 15.0, "goal": "Listen at the cellar door", "mark": _hall(11.0, 0.0), "say": [[LENA, "The notebook again. \"The recipe is in the lowest cellar. I shan't go down for it. I have seen what sits on it.\""], [TAD, "Rats. ... Say it's rats."]]}]},
		{"name": "The basilisk", "sub": "The same night", "hour": "night", "season": "autumn", "home": Vector2(72, -408), "cell": 1.0, "arms": ["szabla", "fireaxe", "hunting"], "drums": true,
			"cut": [{"from": V(84, 22, -398), "to": V(62, 15, -424), "look": V(42, 12, -456), "secs": 8.0, "title": "Out of a cock's egg",
					"text": "A cock's egg, hatched by a toad: that's where a basilisk comes from, the old people say. It sits on treasure in deep cellars. It has the head of a cock, the tail of a snake, and whoever it looks at falls down dead."},
				{"from": V(41, 12.4, -458), "to": V(39, 12.2, -461), "look": V(35.8, 11.8, -467.6), "secs": 6.0, "title": "The cellar door", "text": "There were seven bolts on it. There are two."}],
			"steps": [
				{"do": "wait", "secs": 21.0, "goal": "Take the copper tray, and listen to Lena", "call": "_tray", "say": [[LENA, "Take this: the big tray, polished. In Warsaw they killed one with a mirror. It looked at itself, and that was that."],
					[LENA, "When its eyes light up, hold the tray up: the RIGHT button, with the sabre or the axe in your hand. Or turn your back on it. Whatever you do, don't stand there and look!"]]},
				{"do": "fight", "left": 0, "min": 4.0, "max": 120.0, "goal": "The goblins are running away from something", "wave": [[{"skrzat": 5}, _hall(4.0, 0.0)]], "horn": "cackle"},
				{"do": "boss", "kind": "basilisk", "at": _hall(8.6, 0.0), "hp": 900, "who": "The basilisk", "max": 480.0, "home": Vector2(76, -404), "goal": "The basilisk. Its eyes light up: tray up (right button), or look away",
					"say": [[TAD, "That's not rats."]], "pay": [60, "It looked at itself, and that was that"]},
				{"do": "use", "goal": "Go down for the recipe", "max": 160.0, "spots": [[_hall(11.0, 0.0), "F   Open the old brewmaster's chest", 3.5]], "say": [[LENA, "It's quiet down there. It's really quiet. Come on. Before Tadeusz says rats again."]]},
				{"do": "wait", "secs": 17.0, "goal": "Read it", "say": [[LENA, "It's one line. A hundred years, seven bolts and a monster, for one line. \"More honey than you think. And don't hurry it.\""], [TAD, "... He was right. The old devil was RIGHT."]]}]}]


static func _well() -> Vector2:
	return Vector2(47.0, -431.0)


func _tray() -> void:
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		mine["shield"] = true
		_give(k, mine, _index("szabla"))


func _late(id: int, mine: Dictionary) -> void:
	super(id, mine)
	if int(view["stage"]) >= 2:
		mine["shield"] = true


## Its own look, back at it (level.gd hurt_me: somebody held the tray up in time)
func _use(who: int, what: String) -> void:
	if what != "mirror":
		super(who, what)
		return
	if not fighters.has(_boss) or fighters[_boss].down or fighters[_boss].kind != "basilisk" or _all - _stared < 1.5 or not _near(who, Vector2(fighters[_boss].global_position.x, fighters[_boss].global_position.z), 20.0):
		return
	_stared = _all
	var f: Fighter = fighters[_boss]
	f.slow = 3.0
	f._held = 1.6
	f._cool = maxf(f._cool, 3.0)
	_hear("hiss", f.heart())
	_everyone("", ["It saw itself! Again!", "It's shaking its head. It doesn't like what it sees.", "Straight back in its face!"][randi() % 3])
	_take(_boss, 215.0, (place_of(who) - f.global_position).normalized(), who)
