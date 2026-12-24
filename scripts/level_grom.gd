extends "res://scripts/level_story.gd"
## Between 1983 and 2032 (LEVEL-GROM.md, asked): free Poland builds an army of its own again, and GROM, its special unit, goes where its allies go. Four short missions with real ones behind them:
## Haiti 1994 (nobody shoots at anybody), the arrest in Slavonia in 1997, the oil terminal in the Gulf in 2003, hostages in Afghanistan. Its people are made up; nobody real is named except in "what's true".
## The enemy is never a nation or a faith: a tyrant's guards, an accused man's bodyguards, kidnappers.

const BORSUK := "Major \"Borsuk\" of GROM"
const MIKE := "Mike, a US Navy SEAL"
const OWEN := "Corporal Owen, Royal Marines"
const DOCTOR := "Doctor Ania"
const CAR := Vector2(330, -331)
const DECK := Vector2(-352, 334)
const LAND := Vector2(248, 420)


func _fill() -> void:
	NAME = "grom"
	AREA = Rect2(-478, -545, 330, 330)
	FOOD_HINT = "the unit's cook always has something in the pot"
	START_GOLD = 50
	START_KIT = {"arms": [], "hat": true, "shield": false, "mail": false, "food": {"bread": 1, "pierogi": 2}, "traps": {}}
	GOODS = {
		"mp5": ["MP5", 45, "quiet and quick, up close"], "carbine": ["Carbine with a red dot", 70, "further, and harder"],
		"hat": ["Kevlar helmet", 20, "14% less harm"], "mail": ["Vest with plates", 60, "38% less harm"],
		"bread": ["Army biscuits", 3, "+35 food, +20 health"], "pierogi": ["Pierogi from the unit's cook", 6, "+45 food, +40 health"], "tea": ["Coffee, black", 2, "+8 food, +14 health"], "aid": ["Field dressing", 10, "+80 health, no food"],
		"grenade": ["Stun grenade", 8, "throw it (G)"],
	}
	FOOD = {"bread": [35.0, 20.0], "pierogi": [45.0, 40.0], "tea": [8.0, 14.0], "aid": [0.0, 80.0]}
	TRAPS = ["grenade"]
	trap_pick = "grenade"
	SHOPS = {
		"quay": {"name": "The unit's cook, on the quay", "at": Vector2(-438, -337), "who": ["operator", -436.5, -340.0, 200.0], "say": "Two hundred pierogi, and thirty-five degrees in the shade. Eat. That's an order.", "goods": ["pierogi", "bread", "tea", "aid"], "from": 1, "to": 1},
		"barn": {"name": "Boxes in the back of a van", "at": Vector2(214, -319), "who": ["operator", 216.5, -319.5, 90.0], "say": "Quietly. It's in the box marked \"tomatoes\".", "goods": ["mp5", "mail", "grenade", "pierogi", "bread", "tea", "aid"], "from": 2, "to": 2},
		"boat": {"name": "What came up the ladder with you", "at": Vector2(-470, 330), "who": ["seal", -473.0, 331.5, 90.0], "say": "Take what you need. Is it true you've got dumplings?", "goods": ["mp5", "carbine", "mail", "grenade", "pierogi", "bread", "tea", "aid"], "from": 3, "to": 3},
		"heli": {"name": "The crew chief", "at": Vector2(224, 446), "who": ["operator", 221.5, 447.5, 90.0], "say": "Take plenty. It's a long walk back if I leave without you. I won't.", "goods": ["mp5", "carbine", "mail", "grenade", "pierogi", "bread", "tea", "aid"], "from": 4, "to": 4},
	}
	PROPS = [["car", CAR, 0.0, Color(0.07, 0.07, 0.08)], ["block", Vector2(352, -328)]]
	FEAST = {"at": Vector2(262, 446), "turn": 0.6, "title": "One table", "sub": "Poles, Americans, Britons, twenty people who are going home, and four hundred pierogi", "hour": "dusk", "who": [["operator", 5], ["seal", 4], ["marine", 3], ["today", 3], ["today_w", 3]]}
	ENDING = "Four missions on three continents: %d men with guns put them down, one way or the other.\nIt took you %s."
	TRUE_ = "GROM was formed on 13 July 1990, months after Poland became free. The word means thunderbolt. Its first commander, Colonel Sławomir Petelicki, began with nobody but himself. It carries the name and the traditions of the Cichociemni, the Silent Unseen, who parachuted into occupied Poland. In 1994 fifty-one of its soldiers served in Haiti beside the Americans. In June 1997, for the tribunal in The Hague, it arrested Slavko Dokmanović, a former mayor of Vukovar, accused over a massacre; he died before there was a verdict. Poland joined NATO in 1999. In March 2003 GROM and the US Navy SEALs took an oil terminal in the Gulf, by some accounts without a single shot, so that it couldn't be blown up; the game adds a fight. In Afghanistan it freed about twenty hostages. The people here, the harbour, the farm and the valley are made up. So is the number of pierogi."
	PLAY = [{},
		{"name": "The first one", "sub": "Haiti, September 1994", "hour": "day", "home": Vector2(-448, -330), "area": Rect2(-478, -545, 330, 330), "arms": ["mp5"],
			"cut": [{"from": V(-560, 60, -250), "to": V(-520, 30, -300), "look": V(-400, 8, -335), "secs": 10.0, "title": "The thunderbolt",
					"text": "1989: Poland is free. The next summer it starts a new unit, out of nothing. They call it GROM: thunderbolt. Its soldiers take their name and their sign from the Silent Unseen, who jumped into occupied Poland by night."},
				{"from": V(-300, 40, -240), "to": V(-280, 22, -280), "look": V(-250, 6, -360), "secs": 9.0, "title": "Haiti, 1994",
					"text": "Their first mission abroad. The generals who stole this country are going, and somebody has to look after the people who come to help. Poles have been here before. That time, they changed sides."}],
			"people": [["operator", Vector2(-444, -324), {"n": 3, "tag": "ours", "spread": 3.0}], ["ally", Vector2(-452, -340), {"n": 2, "spread": 2.0}], ["hman", Vector2(-404, -328), {"n": 4, "spread": 8.0}], ["hwoman", Vector2(-376, -262), {"n": 5, "spread": 9.0}], ["hman", Vector2(-212, -480), {"n": 3, "spread": 7.0}], ["hwoman", Vector2(-216, -474), {"n": 3, "spread": 7.0}]],
			"steps": [
				{"do": "wait", "secs": 14.0, "goal": "Listen to the Major", "say": [[BORSUK, "Fifty-one of us, and the whole world watching. We're not here to fight. We're here so that nobody has to."], [DOCTOR, "The hospital has eleven doctors, no light and no water. I've brought all three. It's in the crates."]]},
				{"do": "use", "goal": "Unload the medicine", "max": 240.0, "pay": [10, "Everything's off the ship"], "spots": [[Vector2(-447, -319), "F   Carry the crate of medicine", 2.5], [Vector2(-438, -350), "F   Carry the crate of medicine", 2.5]]},
				{"do": "escort", "tag": "doctors", "to": Vector2(-250, -345), "r": 12.0, "max": 360.0, "goal": "Walk the doctors to the hospital", "call": "_with_us",
					"people": [["today_w", Vector2(-436, -331), {"n": 3, "tag": "doctors", "spread": 2.5}], ["today", Vector2(-436, -331), {"n": 3, "tag": "doctors", "spread": 2.5}]],
					"say": [["A woman at the market", "Polonè? You're Polonè? ... My grandmother said you'd come back. She said you were always late."]], "pay": [20, "The doctors are at the hospital"]},
				{"do": "use", "goal": "Light and water for the hospital", "max": 240.0, "pay": [15, "The lamps are on, and somebody's singing"], "spots": [[Vector2(-229, -353), "F   Start the generator", 4.0], [Vector2(-272, -350), "F   Open the water main", 4.0]]},
				{"do": "use", "goal": "There's a queue of children outside. Hand out the pierogi", "max": 200.0, "people": [["hwoman", Vector2(-262, -340), {"n": 3, "spread": 4.0}], ["hman", Vector2(-258, -338), {"n": 3, "spread": 4.0}]], "spots": [[Vector2(-256, -342), "F   Hand out the pierogi", 4.0]],
					"after": [["A small boy", "It's a bread that's hiding something!"]]},
				{"do": "go", "at": Vector2(-214, -478), "r": 11.0, "max": 300.0, "goal": "An old man up in the hills has asked to see you", "say": [[BORSUK, "There's a village up there called Cazale. Take the pot. You'll see why."]]},
				{"do": "wait", "secs": 19.0, "goal": "Listen to the old man of Cazale", "say": [["The old man of Cazale", "Look at my eyes. Blue. My father's too. A soldier came in a ship, in 1802, to put us back in chains. He looked at us, and he turned his coat."], ["The old man of Cazale", "We never knew what to call his village. So we called ourselves Polonè. Sit down. The soup's hot."], [BORSUK, "... Give him the whole pot."]]}]},
		{"name": "The sealed paper", "sub": "Eastern Slavonia, June 1997", "hour": "dawn", "home": Vector2(206, -316), "area": Rect2(110, -560, 450, 390), "arms": ["mp5"],
			"cut": [{"from": V(120, 50, -260), "to": V(180, 26, -290), "look": V(330, 5, -330), "secs": 10.0, "title": "June 1997",
				"text": "Six years ago there was a massacre near the town of Vukovar. In The Hague there's a paper with a man's name on it, and it's sealed, so that he won't run. He thinks he's on his way to a meeting. Somebody has to be waiting on the road."}],
			"watch": {"sight": 24.0, "after": 4.2, "wave": {"bodyguard": 2}, "at": Vector2(470, -330), "say": [["One of his bodyguards", "Who's that? By the road! Turn round, turn round!"]]},
			"people": [["bodyguard", Vector2(292, -334), {"calm": true, "walk": [Vector2(292, -334), Vector2(372, -334)], "tag": "patrol"}], ["bodyguard", Vector2(348, -372), {"calm": true, "walk": [Vector2(348, -376), Vector2(338, -418)], "tag": "patrol"}],
				["bodyguard", Vector2(254, -286), {"calm": true, "walk": [Vector2(254, -284), Vector2(288, -286)], "tag": "patrol"}], ["operator", Vector2(212, -314), {"n": 2, "tag": "ours", "spread": 2.0}], ["woman", Vector2(404, -350), {"n": 2, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 13.0, "goal": "Listen to the Major", "say": [[BORSUK, "No shooting. He's going to a court, alive, with a lawyer. That's the whole point of us. Keep behind his men: they look where they walk."]]},
				{"do": "use", "goal": "Get everything ready without being seen", "max": 460.0, "pay": [25, "Everything's ready, and nobody has noticed"],
					"spots": [[Vector2(262, -324), "F   Turn the signpost round", 2.0], [Vector2(356, -388), "F   Cut the telephone wire", 2.0], [Vector2(400, -351), "F   Let the air out of the tyre", 2.0]]},
				{"do": "use", "goal": "His car has stopped at the barrier. Open the door", "mark": Vector2(330, -328.6), "max": 200.0, "call": "_with_us", "spots": [[Vector2(330, -328.6), "F   Open the car door", 3.0]], "after": [[BORSUK, "By order of the tribunal in The Hague. You have the right to an interpreter. Mind your head."]], "pay": [30, "He's under arrest, and nobody's been hurt"]},
				{"do": "wait", "secs": 13.0, "goal": "Listen to the woman by the road", "say": [["A woman by the road", "I had two brothers. ... You didn't even raise your voice."], [BORSUK, "No, ma'am. We let the judge do that."]]}]},
		{"name": "The terminal", "sub": "The Gulf, the night of 20 March 2003", "hour": "night", "home": Vector2(-468, 328), "area": Rect2(-484, 274, 256, 112), "arms": ["mp5"], "drums": true,
			"cut": [{"from": V(-560, 40, 400), "to": V(-520, 22, 370), "look": V(-420, 9, 330), "secs": 10.0, "title": "The biggest tap in the world",
				"text": "Nearly all of a country's oil goes out over two steel islands in the sea. The dictator's men have orders to open the valves and light it. The Gulf would be black for years. Four boats, no lights: Americans in two of them, Poles in the others."}],
			"people": [["operator", Vector2(-466, 332), {"n": 2, "tag": "ours", "spread": 2.0}], ["seal", Vector2(-468, 325), {"n": 2, "tag": "ours", "spread": 2.0}], ["guardsman", Vector2(-438, 304), {"n": 2, "tag": "west", "stay": true, "spread": 4.0}], ["guardsman", Vector2(-442, 350), {"n": 2, "tag": "west", "stay": true, "spread": 4.0}]],
			"steps": [
				{"do": "wait", "secs": 13.0, "goal": "Listen to Mike", "say": [[MIKE, "Nobody shoots at a pipe. I mean it. There's enough in there to paint the whole Gulf black."], [BORSUK, "Hear that? Aim small. And try not to fall in, it's my only dry uniform."]]},
				{"do": "clear", "tag": "west", "max": 200.0, "goal": "Take the west platform", "mark": Vector2(-440, 330), "call": "_with_us", "pay": [15, "The west platform is ours"]},
				{"do": "points", "max": 420.0, "goal": "On along the pipes", "call": "_with_us", "points": [[Vector2(-352, 335), "The tanks", {"guardsman": 3}], [Vector2(-262, 332), "The east platform", {"guardsman": 4}]]},
				{"do": "use", "goal": "There are charges on the valves. Get them off", "max": 300.0, "pay": [25, "Not one drop"], "spots": [[Vector2(-430, 322), "F   Cut the wires on the charge", 3.0], [Vector2(-361, 337), "F   Cut the wires on the charge", 3.0], [Vector2(-341, 323), "F   Cut the wires on the charge", 3.0], [Vector2(-262, 312), "F   Cut the wires on the charge", 3.0]]},
				{"do": "hold", "at": DECK, "r": 44.0, "secs": 75.0, "goal": "Hold the terminal till the marines come", "call": "_with_us", "waves": [[4.0, {"guardsman": 4}, Vector2(-238, 330)], [32.0, {"guardsman": 5}, Vector2(-440, 370)], [55.0, {"guardsman": 4}, Vector2(-238, 330)]],
					"say": [[MIKE, "Boats! They want it back!"]], "pay": [20, "The terminal's safe"]},
				{"do": "use", "goal": "Somebody has found a cooker in the control room", "max": 120.0, "people": [["marine", Vector2(-276, 334), {"n": 3, "spread": 2.0}]], "spots": [[Vector2(-272, 336), "F   Boil the pierogi", 5.0]], "say": [[OWEN, "Royal Marines! We've come to relieve ... What's that smell?"]]},
				{"do": "wait", "secs": 16.0, "hour": "dawn", "goal": "Breakfast, with the sun coming up over the Gulf", "say": [[MIKE, "What do you call these?"], [BORSUK, "Pierogi. My grandmother carried that recipe across a front line."], [MIKE, "I'd carry it across two. ... Is there any more?"]]}]},
		{"name": "Twenty people", "sub": "Afghanistan, in the mountains", "hour": "dusk", "home": Vector2(230, 440), "area": Rect2(130, 210, 370, 330), "arms": ["mp5", "carbine"], "drums": true,
			"cut": [{"from": V(140, 90, 500), "to": V(190, 60, 460), "look": V(330, 12, 310), "secs": 10.0, "title": "Behind the wall",
				"text": "They were building a school and digging a well. Kidnappers took them for money: teachers, drivers, two nurses, twenty of them. The village knows where they are. An old man walked eleven hours to tell us, because one of the nurses had looked after his granddaughter."}],
			"people": [["operator", Vector2(240, 424), {"n": 4, "tag": "ours", "spread": 4.0}], ["seal", Vector2(246, 416), {"n": 2, "tag": "ours", "spread": 3.0}], ["gunman", Vector2(352, 332), {"n": 4, "tag": "gate", "stay": true, "spread": 5.0}], ["gunman", Vector2(300, 408), {"n": 2, "tag": "road", "stay": true, "spread": 4.0}]],
			"steps": [
				{"do": "wait", "secs": 13.0, "goal": "Listen to the Major", "say": [[BORSUK, "Twenty people. We go in fast and we come out with twenty. If somebody runs at you with his hands up, he's one of ours."]]},
				{"do": "clear", "tag": "road", "max": 200.0, "goal": "The lookouts on the road", "mark": Vector2(300, 408), "call": "_with_us"},
				{"do": "clear", "tag": "gate", "max": 240.0, "goal": "Take the gate", "mark": Vector2(352, 326), "call": "_with_us", "pay": [15, "We're at the gate"]},
				{"do": "boss", "kind": "kingpin", "at": Vector2(346, 292), "with": {"gunman": 4}, "who": "The kidnappers' leader", "max": 260.0, "goal": "The man who sells people. Stop him", "call": "_with_us", "pay": [30, "He won't be selling anybody again"]},
				{"do": "use", "goal": "They're in the long house at the back", "max": 200.0, "spots": [[Vector2(356, 278.5), "F   Cut the padlock", 4.0]], "after": [["A nurse", "Is it ... Are you Polish? You're Polish! ... Everybody up! Shoes on! It's OUR lot!"]]},
				{"do": "escort", "tag": "free", "to": LAND, "r": 14.0, "max": 420.0, "goal": "Bring all twenty to the helicopter", "call": "_with_us", "people": [["today", Vector2(356, 283), {"n": 4, "tag": "free", "spread": 3.0}], ["today_w", Vector2(354, 284), {"n": 4, "tag": "free", "spread": 3.0}]],
					"waves": [[22.0, {"gunman": 3}, Vector2(430, 275)], [60.0, {"gunman": 3}, Vector2(290, 360)]], "pay": [30, "Twenty out of twenty"]},
				{"do": "hold", "at": LAND, "r": 34.0, "secs": 60.0, "goal": "Hold the landing ground while they get in", "call": "_with_us", "waves": [[3.0, {"gunman": 5}, Vector2(330, 366)], [30.0, {"gunman": 5}, Vector2(190, 476)]], "pay": [20, "Everybody's in"]},
				{"do": "wait", "secs": 11.0, "goal": "It's over. Get your breath back", "say": [["A nurse", "I dreamt about food for five weeks. Do you know what about? ... You'll laugh."], [BORSUK, "I won't. The pot's on."]]}]}]


## The others go where you're going
func _with_us() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _st.get("to", _home_at)))
	if _st.has("points"):
		to = _st["points"][0][0]
	for id: int in _up("ours"):
		fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-6, 6), 0, to.y + randf_range(-6, 6))))
