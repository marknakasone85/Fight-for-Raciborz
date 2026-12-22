extends "res://scripts/level_story.gd"
## Phase 2, the second half: July 1648, the Obora wood (LEVEL-MAZE.md). What's left of the riders has caught the village's berry pickers and hidden them in
## the old hedge maze. Three stages on the eastern map, in the real arboretum's wood (scripts/arboretum.gd): the wood, the maze in the mist, the camp by the
## Shady Pond. Then the feast of Our Lady of the Berries.

const A := preload("res://scripts/arboretum.gd")
const WALENTY := "Walenty the forester"
const KASIA := "Kasia, who picks berries"
const CAPTAIN := "Captain Black Hryń"
const EDGE := Vector2(306, -1586)                 # where the path goes into the wood
const TRAIL := [Vector2(350, -1690), Vector2(424, -1764), Vector2(470, -1846)]          # where the deer goes
const WAY_IN := Vector2(470, -1916)

var _deer := 0


func _fill() -> void:
	NAME = "maze"
	FOOD_HINT = "the forester's wife has bread and berries"
	START_GOLD = 45
	START_KIT = {"arms": [2], "hat": false, "shield": false, "mail": false, "food": {"bread": 2, "berries": 1}, "traps": {}}
	GOODS = {
		"nadziak": ["Nadziak", 45, "the war hammer: through armour"], "hornbow": ["Polish horn bow", 40, "far, quick and quiet"],
		"pistol": ["Wheel-lock pistol", 60, "one heavy shot, then a long wait"], "musket": ["Musket", 70, "the farthest and hardest; very slow"],
		"hat": ["Szyszak", 30, "the Polish lobster-tail helmet: 14% less harm"], "mail": ["Breastplate", 90, "38% less harm"],
		"bread": ["Rye bread", 3, "+40 food, +22 health"], "berries": ["A basket of bilberries", 4, "from this wood: +20 food, +35 health"], "honey": ["Honey", 8, "+15 food, +60 health"],
		"herbs": ["Healer's herbs", 10, "+80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"], "pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "berries": [20.0, 35.0], "honey": [15.0, 60.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"cart": {"name": "The forester's wife, with her cart", "at": EDGE + Vector2(-5, 4), "who": ["woman", EDGE.x - 7.0, EDGE.y + 5.0, 60.0], "say": "Take the bow. In a wood, whoever makes a noise first loses.", "goods": ["hornbow", "nadziak", "pistol", "hat", "bread", "berries", "herbs", "garlic"], "from": 1, "to": 1},
		"store": {"name": "What they left behind", "at": Vector2(462, -1890), "who": ["man", 460.0, -1888.0, 150.0], "say": "They ran and left their packs. It was all ours to begin with.", "goods": ["musket", "pistol", "hornbow", "hat", "mail", "bread", "berries", "honey", "herbs", "fence", "pitch"], "from": 2, "to": 2},
		"hajduks": {"name": "The hajduks' packs", "at": Vector2(441, -1791), "who": ["man", 439.0, -1792.0, 200.0], "say": "We brought what we could carry. You carry the rest.", "goods": ["musket", "pistol", "hat", "mail", "bread", "berries", "honey", "herbs", "fence", "pitch"], "from": 3, "to": 3},
	}
	PROPS = [["cart", EDGE + Vector2(-8, 8), 0.5, Color(0.45, 0.36, 0.22)], ["sacks", Vector2(458, -1886)],
		["tent", A.GLADE + Vector2(6, 8), 0.3, Color(0.16, 0.16, 0.18)], ["tent", A.GLADE + Vector2(-3, 14), 1.0, Color(0.16, 0.16, 0.18)], ["sacks", A.GLADE + Vector2(9, 1)]]
	FEAST = {"at": Vector2(462, -1868), "title": "1648.  The wood is ours again", "sub": "Our Lady of the Berries: from today everybody may pick them", "hour": "dusk"}
	ENDING = "Everybody who went out for berries came home with some: %d of the riders didn't.\nIt took you %s."
	TRUE_ = "The wood is real: the Obora forest, on the hills east of the Oder, sold to the town of Racibórz in 1928. Since about 2000 it has been the Arboretum of the Moravian Gate, with old oaks, ravines, ponds, little animals to visit and a hedge maze with a platform to look at it from. There was no maze there in 1648: we planted it early. The second of July is Our Lady of the Berries, and in many places nobody ate the summer's berries before it."
	var ends: Array = A.far_ends(8)
	var guards: Array = []
	for i in range(4, 8):
		guards.append(["cossack" if i % 2 == 0 else "musketeer", ends[i], {"stay": true, "tag": "maze"}])
	var spots: Array = []
	var held: Array = []
	for i in 4:
		spots.append([ends[i], "F   Cut the ropes", 2.0])
		held.append([["woman", "man", "woman", "woman"][i], ends[i], {"tag": "pickers", "spread": 0.3}])
	var wood := Rect2(236, -1960, 420, 420)
	PLAY = [{},
		{"name": "The wood", "sub": "Obora, July 1648", "hour": "day", "home": EDGE, "area": wood, "arms": ["szabla"],
			"cut": [{"from": V(180, 90, -1480), "to": V(250, 60, -1540), "look": V(420, 25, -1720), "secs": 9.0, "title": "The Obora wood",
					"text": "The colonel shook hands and rode home. Not all of his riders did. Some have gone into the wood above Obora, where the oaks are older than the town."},
				{"from": V(330, 30, -1600), "to": V(345, 24, -1640), "look": V(352, 14, -1690), "secs": 7.0, "title": "The berry pickers",
					"text": "Yesterday four people went up for bilberries, for the feast. Their baskets came back. A dog was carrying one of them."}],
			"people": [["deer", EDGE + Vector2(14, -14), {"tag": "deer"}], ["man", EDGE + Vector2(-3, 1)]],
			"steps": [
				{"do": "wait", "secs": 9.0, "goal": "Listen to Walenty the forester", "say": [[WALENTY, "See him? He won't go near a man with a gunpowder smell on him. Follow the deer, and you'll go round them, not into them."]]},
				{"do": "go", "at": TRAIL[0], "r": 9.0, "goal": "Follow the deer into the wood", "call": "_lead"},
				{"do": "use", "goal": "They've set snares on the path. Spring them before somebody's child does", "call": "_lead", "max": 200.0,
					"spots": [[Vector2(362, -1706), "F   Spring the snare", 1.5], [Vector2(384, -1724), "F   Spring the snare", 1.5], [Vector2(402, -1744), "F   Spring the snare", 1.5]],
					"say": [[WALENTY, "Wire, at the height of a boot. My father would have hanged a man for that. I'd only shout."]], "pay": [15, "Three snares, good wire"]},
				{"do": "clear", "tag": "scouts", "max": 220.0, "goal": "Riders ahead, between the oaks", "mark": TRAIL[1], "call": "_lead",
					"people": [["cossack", TRAIL[1], {"n": 3, "tag": "scouts", "stay": true, "spread": 7.0}], ["musketeer", TRAIL[1] + Vector2(10, -8), {"n": 2, "tag": "scouts", "stay": true, "spread": 5.0}]],
					"say": [[WALENTY, "He's stopped. When he stops, you stop. ... Five of them. Use the trees: a musket ball doesn't go through an oak."]], "pay": [20, "The path is safe"]},
				{"do": "go", "at": TRAIL[2], "r": 9.0, "goal": "On, to the clearing at the top", "call": "_lead"},
				{"do": "fight", "left": 0, "min": 8.0, "max": 120.0, "goal": "They've seen you", "wave": [[{"cossack": 3, "tatar": 1}, Vector2(520, -1846)]],
					"after": [[WALENTY, "There. That's where they've put them. In the old hedge maze. God help whoever has to go in there."]]},
				{"do": "wait", "secs": 8.0, "goal": "Rest under the hedge. The mist is coming up"}]},
		{"name": "The maze", "sub": "Before sunrise", "hour": "mist", "home": Vector2(464, -1900), "area": Rect2(440.6, -1977.2, 117, 125.1), "cell": 0.9, "arms": ["szabla"],
			"cut": [{"from": V(440, 70, -1850), "to": V(470, 58, -1880), "look": V(500, 24, -1916), "secs": 9.0, "title": "The old hedge maze",
				"text": "They say a lord of Obora planted it for his wife, and that she knew every turn of it, and he never learnt. Four people are tied up somewhere inside. So are the men guarding them, in a way."}],
			"people": held + guards,
			"steps": [
				{"do": "wait", "secs": 8.0, "goal": "Buy what you need, then go in", "mark": WAY_IN, "say": [[WALENTY, "There's a platform on the far side. Go up, and you'll have the whole thing on your map. From down here you can only guess. Keep one hand on the hedge."]]},
				{"do": "use", "goal": "Find the four of them in the maze and cut them loose", "spots": spots, "max": 600.0,
					"say": [[KASIA, "Over here! No, not there! Here! ... Mind the corner, he's behind the corner!"]], "pay": [30, "All four of them"],
					"after": [[KASIA, "I counted the turns when they brought us in. Left, left, right. Or it was right, right, left."]]},
				{"do": "escort", "tag": "pickers", "to": WAY_IN, "r": 7.0, "goal": "Bring them out of the maze", "max": 420.0,
					"waves": [[15.0, {"cossack": 2}, Vector2(538, -1930)], [60.0, {"musketeer": 1}, Vector2(538, -1930)]], "pay": [20, "Everybody's out"]},
				{"do": "wait", "secs": 9.0, "goal": "Count them again", "say": [[KASIA, "Their captain's by the Shady Pond, in the black tent. He ate all our berries. All of them. He has a blue mouth."]]}]},
		{"name": "The Shady Pond", "sub": "The same morning", "hour": "dawn", "home": Vector2(446, -1786), "area": wood, "arms": ["szabla", "hornbow"], "drums": true,
			"cut": [{"from": V(480, 60, -1740), "to": V(440, 40, -1700), "look": V(392, 22, -1652), "secs": 8.0, "title": "The black tent",
				"text": "Black Hryń answers to no colonel and no king. He has the best clearing in the wood, a pond to water his horses, and nowhere left to go."}],
			"people": [["man", Vector2(446, -1783), {"n": 2, "spread": 2.0}], ["hajduk", Vector2(443, -1784), {"n": 3, "spread": 3.0, "tag": "ours"}]],
			"steps": [
				{"do": "wait", "secs": 7.0, "goal": "Get your breath back", "say": [[WALENTY, "Three hajduks from the hill have come, and one of them has a bow for you. They heard the shouting. The whole duchy heard the shouting."]]},
				{"do": "clear", "tag": "pickets", "max": 220.0, "goal": "The guards by the pond first", "mark": Vector2(452, -1668), "call": "_together",
					"people": [["musketeer", Vector2(446, -1668), {"n": 2, "tag": "pickets", "stay": true, "spread": 4.0}], ["cossack", Vector2(440, -1660), {"n": 3, "tag": "pickets", "stay": true, "spread": 5.0}]], "pay": [15, "The pond is ours"]},
				{"do": "boss", "kind": "ataman", "at": A.GLADE, "with": {"cossack": 3, "musketeer": 1}, "who": CAPTAIN, "hp": 450, "home": Vector2(440, -1674), "max": 400.0, "mark": A.GLADE, "goal": "Black Hryń himself", "call": "_together",
					"say": [[CAPTAIN, "Berries? You've come up here with swords about BERRIES?"], [WALENTY, "Yes."]], "pay": [40, "The captain's purse"]},
				{"do": "go", "at": A.RUN[7], "r": 9.0, "goal": "The last of them are getting away! Down the timber slide after them", "max": 200.0,
					"say": [[WALENTY, "The slide! We send logs down it. Sit down, keep your elbows in, and don't tell my wife!"]]},
				{"do": "fight", "left": 0, "min": 5.0, "max": 120.0, "goal": "Finish it, at the bottom", "wave": [[{"cossack": 3}, Vector2(284, -1580)]],
					"after": [[WALENTY, "Again? ... No. No, once is enough. ... Maybe once more."]]},
				{"do": "wait", "secs": 8.0, "goal": "Back up to the clearing. They're laying the table"}]}]


## The deer goes on ahead to wherever you're going next, and waits for you there
func _lead() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", Vector2(410, -1752)))
	if _st["do"] == "clear":
		to = Vector2(404, -1748)
	for id: int in _up("deer"):
		fighters[id].post = paths.place(paths.nearest(Vector3(to.x + 5.0, 0, to.y - 3.0)))


func _together() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	for id: int in _up("ours"):
		fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-5, 5), 0, to.y + randf_range(-5, 5))))
