extends "res://scripts/level_story.gd"
## Phase 7, first part: Volhynia, July 1943 (LEVEL-1943.md, asked). Bandera's movement has set out to drive the Poles from Volhynia by killing them. Franek, an
## engine driver from Racibórz, has come over the Bug with a few friends to get families out. Three stages on their own map (data/volhynia.bin): the night
## before, Sunday, and the bridge. It's about bringing people out, not about paying anybody back: nobody here is an enemy because of the language they speak,
## and Petro, who speaks Ukrainian, is the bravest man in it. The killing itself is never shown.

const FRANEK := "Franek, an engine driver from Racibórz"
const HANKA := "Hanka, the schoolteacher"
const PETRO := "Petro, their Ukrainian neighbour"
const PRIEST := "Father Jan"
const KRUK := "Commander \"Kruk\" of the UPA"
const CHURCH := Vector2(112, 94)
const EDGE := Vector2(-72, 6)                # where the path to Dąbrowa goes into the wood
const DABROWA := Vector2(-130, -190)
const EAST_END := Vector2(-380, 40)
const WEST_END := Vector2(-486, 44)


func _fill() -> void:
	NAME = "1943"
	FOOD_HINT = "Hanka's kitchen has bread and milk"
	START_GOLD = 45
	LOYAL = false
	FINDS = 6
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}, "traps": {}}
	GOODS = {
		"vis": ["Vis wz. 35", 45, "the best pistol of the war, made in Radom"], "blyskawica": ["Submachine gun from a parachute drop", 80, "quick, loud, close up"],
		"hat": ["Helmet wz. 31", 18, "14% less harm"], "mail": ["Flyer's jacket with plates sewn in", 55, "38% less harm"],
		"bread": ["Rye bread from Lipówka", 3, "+40 food, +22 health"], "milk": ["Sour milk", 2, "+20 food, +20 health"], "pierogi": ["Pierogi with buckwheat and cheese", 5, "+45 food, +40 health"], "aid": ["Field dressing", 10, "+80 health, no food"],
		"grenade": ["Filipinka", 10, "the underground's grenade: throw it (G); stops wheels too"], "fence": ["Harrows, teeth up", 8, "3 m of iron teeth across the road (G)"],
	}
	FOOD = {"bread": [40.0, 22.0], "milk": [20.0, 20.0], "pierogi": [45.0, 40.0], "aid": [0.0, 80.0]}
	TRAPS = ["grenade", "fence"]
	trap_pick = "grenade"
	SHOPS = {
		"kitchen": {"name": "Hanka's kitchen", "at": Vector2(217, 24), "who": ["woman", 215.0, 26.5, 60.0], "say": "Take the bread. We can't carry the oven. Leave something in the jar, it's for the children's shoes.", "goods": ["vis", "hat", "bread", "milk", "pierogi", "aid", "fence"], "from": 1, "to": 1},
		"sacristy": {"name": "The sacristy cupboard", "at": Vector2(104, 98), "who": ["man", 102.0, 100.0, 60.0], "say": "Under the candles. No, under the other candles. The bishop doesn't know.", "goods": ["vis", "blyskawica", "grenade", "fence", "hat", "mail", "bread", "pierogi", "aid"], "from": 2, "to": 2},
		"wagon": {"name": "Dąbrowa's wagon", "at": Vector2(-226, 34), "who": ["partisan", -224.0, 36.5, 200.0], "say": "Everything we have is on this wagon. Everybody we have is behind it.", "goods": ["vis", "blyskawica", "grenade", "fence", "hat", "mail", "bread", "milk", "pierogi", "aid"], "from": 3, "to": 3},
	}
	PROPS = [["cart", Vector2(206, 36), 0.5, Color(0.62, 0.52, 0.34)], ["cart", Vector2(-222, 42), 1.5, Color(0.55, 0.45, 0.38)], ["cart", Vector2(-206, 44), 1.7, Color(0.42, 0.36, 0.44)], ["cart", Vector2(-190, 46), 1.6, Color(0.60, 0.52, 0.36)],
		["heap", Vector2(-384, 31), 0.2, 6.0], ["heap", Vector2(-383, 49), -0.2, 6.0], ["smoke", Vector2(392, -52)], ["crates", Vector2(-478, 32), 0.3], ["torch", Vector2(-478, 47)]]
	FEAST = {"at": Vector2(-512, 50), "title": "Over the river", "sub": "Bread from the flour they carried. After the war some of these families will be given a new town to live in. It's called Racibórz", "hour": "dusk"}
	ENDING = "The families of Lipówka are over the Bug, and everybody in Hanka's register said \"here\". %d of the band were stopped.\nIt took you %s."
	TRUE_ = "In 1943 the UPA, the army of Stepan Bandera's movement, set out to drive the Poles from Volhynia by killing them. Bandera himself was in a German camp at the time. On Sunday, 11 July 1943, about a hundred villages were attacked in one day, some of them during Mass. In Volhynia alone historians count fifty to sixty thousand Polish dead, most of them farming families. Polish units took revenge, and thousands of Ukrainians who had done nothing were killed too. Some Ukrainians warned their Polish neighbours or hid them, and hundreds paid for it with their lives. One Polish village, Przebraże, really did hold out, with thousands of people from all round behind its wire. After the war the Poles who were left had to go west, and some of them, from Łuck, the capital of Volhynia, made their home in Racibórz. Franek, Petro, Lipówka and the train are made up. Most families had nobody to come for them. That's why it's worth knowing."
	var doors: Array = [Vector2(287, -72), Vector2(304, -50), Vector2(342, -121), Vector2(369, -91)]
	PLAY = [{},
		{"name": "The night before", "sub": "Volhynia, Saturday, 10 July 1943", "hour": "dusk", "home": Vector2(206, 28), "area": Rect2(20, -260, 440, 480), "arms": ["wz29"],
			"cut": [{"from": V(120, 70, 190), "to": V(180, 40, 120), "look": V(300, 8, -40), "secs": 10.0, "title": "Volhynia, July 1943",
					"text": "East of the Bug the villages stand side by side: Polish, Ukrainian, Czech. They've married each other's daughters for three hundred years. Since the spring whole Polish villages have been going silent, one after another."},
				{"from": V(180, 16, 60), "to": V(196, 10, 46), "look": V(214, 7, 22), "secs": 9.0, "title": "Franek",
					"text": "Franek drives a train. He's from Racibórz, the Germans put him on the eastern line, and on Thursday he forgot to turn back. Over the river there's an empty goods train with its fire lit. It will wait until Sunday night."}],
			"watch": {"sight": 25.0, "after": 3.5, "wave": {"upa": 3}, "at": Vector2(440, -150), "say": [["A man with a rifle, in the dark", "Who's that at the door? Stop! Stop, or I'll shoot!"]], "horn": "shout"},
			"people": [["upa", Vector2(330, -92), {"calm": true, "walk": [Vector2(330, -92), Vector2(400, -138)]}], ["upa", Vector2(290, -58), {"calm": true, "walk": [Vector2(284, -52), Vector2(320, -82)]}], ["upa", Vector2(298, 56), {"calm": true, "walk": [Vector2(284, 34), Vector2(318, 104)]}]],
			"steps": [
				{"do": "wait", "secs": 18.0, "goal": "Listen to Hanka. Her kitchen has what you need", "mark": Vector2(217, 24), "say": [[HANKA, "My grandfather's buried here. I've taught both languages in that school for eleven years. I'm not going because somebody's drawn a line."], [FRANEK, "Miss, I saw Gaj yesterday, from the train. There's nobody in Gaj. ... There's nobody. Please."]]},
				{"do": "use", "goal": "Wake four houses in Lipówka, quietly. Their men are walking up and down the road", "max": 420.0,
					"spots": [[doors[0], "F   Knock on the shutter", 2.0], [doors[1], "F   Knock on the shutter", 2.0], [doors[2], "F   Knock on the shutter", 2.0], [doors[3], "F   Knock on the shutter", 2.0]], "pay": [15, "Four families are up, with their shoes in their hands"]},
				{"do": "use", "goal": "There's a light at Petro's farm. Go carefully", "max": 260.0, "spots": [[Vector2(350, 146), "F   Open the barn", 3.0]],
					"after": [[PETRO, "Two of the Nowaks' and two of the Wójciks'. Since Tuesday, under the hay. They're good, they don't cough. ... Yesterday men came and told me to bring an axe on Sunday. I'll bring it. I'll cut the bridge rope with it, if you need a rope cut."]]},
				{"do": "escort", "tag": "free", "to": CHURCH, "r": 12.0, "max": 420.0, "goal": "Take them all across the fields to the church",
					"people": [["woman", Vector2(338, 142), {"n": 3, "tag": "free", "spread": 3.0}], ["man", Vector2(338, 142), {"n": 2, "tag": "free", "spread": 3.0}], ["woman", Vector2(316, 118), {"n": 3, "tag": "free", "spread": 3.0}]],
					"waves": [[30.0, {"upa": 3}, Vector2(262, -30)], [70.0, {"upa": 2}, Vector2(268, 190)]], "say": [[HANKA, "All right. I'm coming. I've brought the school register. Somebody has to know who everybody is."]], "pay": [25, "Everybody in the register is here"]},
				{"do": "wait", "secs": 14.0, "goal": "The church is unlocked. Sleep, if you can", "hour": "night", "say": [[PRIEST, "Tomorrow's Sunday. They'll come from all the farms, whatever I say. ... Then we'll say Mass early, and short. God can count."]]}]},
		{"name": "Sunday", "sub": "11 July 1943, early Mass", "hour": "dawn", "home": CHURCH, "area": Rect2(-250, -300, 460, 500), "arms": ["wz29", "vis"],
			"cut": [{"from": V(40, 50, 10), "to": V(76, 24, 44), "look": V(112, 9, 108), "secs": 9.0, "title": "Sunday",
				"text": "That morning it happened in a hundred villages at once. They'd chosen Sunday because everybody would be in one place. In this one, somebody is standing at the door."}],
			"people": [["woman", CHURCH + Vector2(8, 4), {"n": 5, "tag": "people", "spread": 3.0}], ["man", CHURCH + Vector2(-8, 6), {"n": 3, "tag": "people", "spread": 3.0}], ["priest", CHURCH + Vector2(3, 5), {"tag": "people"}], ["partisan", CHURCH + Vector2(0, -8), {"n": 3, "tag": "ours", "spread": 5.0}]],
			"steps": [
				{"do": "wait", "secs": 20.0, "goal": "The sacristy cupboard has more than candles in it", "mark": Vector2(104, 98), "say": [[PETRO, "They're at the crossroads. Forty, maybe more. My brother's boy is with them. He's seventeen. ... If you see him, he has a red bicycle."], [PRIEST, "Go in peace. I mean it. Go. By the side door."]]},
				{"do": "hold", "at": CHURCH, "r": 34.0, "secs": 85.0, "goal": "Hold the church while they get ready to leave",
					"waves": [[3.0, {"upa": 4}, Vector2(190, 12)], [28.0, {"upa": 4}, Vector2(20, 60)], [56.0, {"upa": 5}, Vector2(196, 60)]], "pay": [20, "The door held"], "say": [[FRANEK, "Nobody gets to this door! Nobody!"]]},
				{"do": "escort", "tag": "people", "to": EDGE, "r": 12.0, "max": 420.0, "goal": "Along the road, to the path into the wood", "waves": [[20.0, {"upa": 3}, Vector2(120, 180)], [62.0, {"upa": 3}, Vector2(-150, 90)]], "pay": [20, "Into the trees, all of them"]},
				{"do": "go", "at": DABROWA, "r": 12.0, "max": 240.0, "goal": "Through the wood to Dąbrowa, the village with a wall", "call": "_through_the_wood"},
				{"do": "wait", "secs": 17.0, "goal": "They've shut the gate behind you", "mark": DABROWA, "hour": "day", "people": [["partisan", DABROWA + Vector2(6, 8), {"n": 4, "spread": 5.0}], ["woman", DABROWA + Vector2(-6, -6), {"n": 4, "spread": 5.0}]],
					"say": [["The blacksmith of Dąbrowa", "Two thousand people behind this fence, and it was a village of nineteen chimneys. Come in. Somebody will move up."], [HANKA, "Nowak, four. Wójcik, four. ... Everybody say \"here\", loudly. I want to hear it."]]}]},
		{"name": "The bridge over the Bug", "sub": "The same night", "hour": "dusk", "home": Vector2(-214, 34), "area": Rect2(-560, -130, 420, 350), "arms": ["wz29", "vis"], "drums": true,
			"cut": [{"from": V(-300, 50, 130), "to": V(-340, 28, 90), "look": V(-430, 5, 40), "secs": 9.0, "title": "The Bug",
				"text": "On the far side stands the train, with steam up. On this side Kruk's men have the bridge. Three wagons, the smallest children on top, and nobody has cried yet."}],
			"people": [["partisan", Vector2(-222, 28), {"n": 5, "tag": "ours", "spread": 5.0}], ["woman", Vector2(-204, 36), {"n": 5, "tag": "people", "spread": 4.0}], ["man", Vector2(-204, 36), {"n": 3, "tag": "people", "spread": 4.0}],
				["upa", Vector2(-374, 40), {"n": 5, "tag": "bridge", "stay": true, "spread": 6.0}], ["upa", Vector2(-478, 42), {"n": 2, "tag": "bridge", "stay": true, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 14.0, "goal": "Get ready. The wagon has what's left", "mark": Vector2(-226, 34), "say": [[FRANEK, "I've driven over that bridge a hundred times. I never looked at it before. Isn't that stupid?"]]},
				{"do": "clear", "tag": "bridge", "max": 260.0, "goal": "Take the bridge", "mark": EAST_END, "call": "_all_out", "pay": [20, "The bridge is ours"]},
				{"do": "use", "goal": "They've tied charges under it. Get them off", "max": 200.0, "spots": [[Vector2(-404, 41), "F   Cut the wire", 4.0], [Vector2(-450, 39), "F   Cut the wire", 4.0]], "say": [[PETRO, "I said I'd bring the axe."]]},
				{"do": "escort", "tag": "people", "to": WEST_END, "r": 12.0, "max": 460.0, "goal": "Bring them over", "waves": [[24.0, {"upa": 3}, Vector2(-300, 120)], [66.0, {"upa": 3}, Vector2(-290, -60)]], "call": "_all_out", "pay": [25, "Over. Every one of them"]},
				{"do": "boss", "kind": "kruk", "at": Vector2(-290, 28), "with": {"upa": 4}, "who": KRUK, "max": 280.0, "mark": EAST_END, "goal": "Commander Kruk wants them back. Hold the end of the bridge", "call": "_all_out",
					"say": [[KRUK, "Petro! You're a traitor to your own people!"], [PETRO, "These are my people. That one's my godson. He owes me a hen."]], "pay": [40, "He won't be coming over"]},
				{"do": "wait", "secs": 16.0, "goal": "Hanka's reading the register", "mark": WEST_END, "say": [[HANKA, "Nowak. Wójcik. Zieliński. ... Petro, how do you spell yours? You're in it now."], [PETRO, "I'm going back for the cow. And for my brother's boy. ... Somebody has to be there when it's over."]]}]}]


## Our people go where it's happening
func _all_out() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _st.get("to", _home_at)))
	for id: int in _up("ours"):
		fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-5, 7), 0, to.y + randf_range(-7, 7))))


func _through_the_wood() -> void:
	for id: int in _up("ours") + _up("people"):
		fighters[id].post = paths.place(paths.nearest(Vector3(DABROWA.x + randf_range(-9, 9), 0, DABROWA.y + randf_range(-9, 9))))
