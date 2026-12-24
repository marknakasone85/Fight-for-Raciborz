extends "res://scripts/level_story.gd"
## Phase 5, 1920: the Miracle. The Red Army is at the gates of Warsaw, and in the game a second one has come down the Oder. What stops them is
## what really stopped them: Poles were reading their coded messages. Three stages in the town as it was before the war (data/1920.bin):
## the aerial on the Rynek and the radio cart; the wires on the far bank, by night; the bridge, and the Gap.

const JAN := "Lieutenant Jan Kowalewski, who breaks codes"
const HANKA := "Hanka, telephone girl"
const SERGEANT := "Sergeant Mazur"
const TOWN_END := Vector2(107, -187)
const FAR := Vector2(195, -307)
const CART := Vector2(60, -108)
const TRUCK := Vector2(300, -404)


func _fill() -> void:
	NAME = "1920"
	AREA = Rect2(-200, -560, 640, 760)
	FOOD_HINT = "the field kitchen has pea soup"
	START_GOLD = 45
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
	GOODS = {
		"szabla": ["Cavalry sabre", 40, "for when it gets close"], "lanca": ["Uhlan's lance", 45, "best from a horse, at the gallop"], "hat": ["Steel helmet", 20, "14% less harm"], "mail": ["Greatcoat over a chest plate", 60, "38% less harm"],
		"bread": ["Army bread", 3, "+40 food, +22 health"], "soup": ["Pea soup with bacon", 5, "+50 food, +30 health"], "pierogi": ["Pierogi with cabbage and mushrooms", 6, "+45 food, +40 health"], "tea": ["Tea with lemon", 2, "+8 food, +10 health, warm hands"], "aid": ["Field dressing", 10, "+80 health, no food"],
		"grenade": ["Hand grenade", 8, "throw it (G), then get down: stops wheels too"], "fence": ["Barbed wire", 12, "3 m of wire on stakes (G): nobody walks through"],
	}
	FOOD = {"bread": [40.0, 22.0], "soup": [50.0, 30.0], "pierogi": [45.0, 40.0], "tea": [8.0, 10.0], "aid": [0.0, 80.0]}
	TRAPS = ["grenade", "fence"]
	trap_pick = "grenade"
	SHOPS = {
		"kitchen": {"name": "The field kitchen", "at": Vector2(-9, 30), "who": ["legion", -12.0, 31.5, 60.0], "say": "Pea soup. It's always pea soup. The war's run on it.", "goods": ["szabla", "grenade", "fence", "hat", "mail", "bread", "soup", "pierogi", "aid"], "from": 1, "to": 2},
		"lorry": {"name": "The supply lorry", "at": Vector2(101, -176), "who": ["legion", 98.5, -175.0, 100.0], "say": "Grenades, wire, dressings. Sign here. Never mind, don't sign.", "goods": ["lanca", "grenade", "fence", "hat", "mail", "bread", "soup", "tea", "aid"], "from": 3, "to": 3},
	}
	PROPS = [["table", Vector2(12, 40), 0.2], ["cart", Vector2(-13, 34), 0.4, Color(0.30, 0.32, 0.26)], ["cart", CART, 0.5, Color(0.28, 0.26, 0.20)], ["cart", TRUCK, 1.5, Color(0.28, 0.26, 0.20)], ["crates", Vector2(97, -179), 0.3],
		["sandbags", Vector2(110, -206), Vector2(119, -199)], ["sandbags", Vector2(127, -192), Vector2(134, -187)], ["flag", Vector2(7, 43), 9.0]]
	FEAST = {"at": Vector2(92, -168), "title": "1920.  They're going home", "sub": "One long table by the river: pierogi and varenyky", "hour": "dusk"}
	ENDING = "The aerial, the wires and the Gap: %d of the Red Army stopped here.\nIt took you %s."
	TRUE_ = "In August 1920 the Red Army stood outside Warsaw, and Europe expected Poland to fall. It didn't: Marshal Piłsudski struck through a gap in their front, and they were thrown back. It's called the Miracle on the Vistula, but it had help. Lieutenant Jan Kowalewski and his mathematicians had broken the Russian codes, and hundreds of messages were read in Warsaw before the Russian generals got them. Ukrainian soldiers under Petliura fought beside the Poles. Upper Silesia was in the hands of the Allies that summer, waiting to vote, and its Second Uprising was days away; the battle in Racibórz is the game."
	PLAY = [{},
		{"name": "The aerial", "sub": "Racibórz, August 1920", "season": "summer", "hour": "day", "home": Vector2(14, 34), "arms": ["wz29", "revolver"], "roofs": [[1, Vector2(12, 38), "bolshevik", 1]],
			"cut": [{"from": V(-150, 110, 190), "to": V(-60, 60, 90), "look": V(5, 14, 20), "secs": 9.0, "title": "August 1920",
					"text": "Poland has been back on the map for less than two years. Now the Red Army is marching west to carry the revolution to Berlin and Paris, and Poland is in the way."},
				{"from": V(-26, 30, 66), "to": V(-10, 21, 54), "look": V(12, 13, 38), "secs": 8.0, "title": "The man who listens",
					"text": "One night a young officer was given a pile of coded Russian telegrams to look at, because the usual man was at his sister's wedding. By morning he had begun to read them."}],
			"people": [["legion", Vector2(4, 40)], ["legion", Vector2(22, 26)], ["legion", Vector2(-6, 14)], ["man", Vector2(12, 43)], ["man", Vector2(-4, 48), {"n": 3, "spread": 8.0}], ["woman", Vector2(-4, 48), {"n": 3, "spread": 8.0}]],
			"steps": [
				{"do": "use", "goal": "Run the aerial wire across the Rynek, from post to post", "spots": [[Vector2(27, 9), "F   Fix the wire", 3.0], [Vector2(-10, 10), "F   Fix the wire", 3.0], [Vector2(12, 37), "F   Plug it into the set", 3.0]],
					"say": [[JAN, "They talk all day long, you know. They think nobody can hear. Get me a wire up high and I'll tell you what General Budyonny had for breakfast."]]},
				{"do": "hold", "at": Vector2(12, 38), "r": 34.0, "secs": 80.0, "goal": "Keep them off the lieutenant while he listens",
					"waves": [[4.0, {"bolshevik": 4}, Vector2(-82, -34)], [30.0, {"bolshevik": 4}, Vector2(11, 135)], [56.0, {"bolshevik": 5}, Vector2(49, -85)]],
					"say": [[JAN, "Shh. ... Yes. Yes! \"To all\", \"to all\". They always begin with \"to all\". Keep them quiet over there, would you?"]], "pay": [15, "He heard it all"],
					"after": [[JAN, "It's a new key. I can hear them, but I can't read them. There's a radio cart in ul. Odrzańska, and in it there'll be a little book."]]},
				{"do": "clear", "tag": "cart", "max": 200.0, "goal": "Take the radio cart in ul. Odrzańska", "mark": CART, "people": [["bolshevik", CART + Vector2(-2, 5), {"n": 5, "tag": "cart", "stay": true, "spread": 5.0}]]},
				{"do": "use", "goal": "Find the code book", "spots": [[CART + Vector2(-2.4, 1.0), "F   Look under the operator's seat", 4.0]], "wave": [[{"bolshevik": 3}, Vector2(107, -180)]], "pay": [20, "The code book"],
					"after": [[JAN, "Oh, that's beautiful. He's underlined the difficult bits for us."]]},
				{"do": "fight", "min": 3.0, "max": 80.0, "goal": "See them off"},
				{"do": "wait", "secs": 9.0, "goal": "Tonight, over the river"}]},
		{"name": "The wires", "sub": "The far bank, by night", "season": "summer", "hour": "night", "home": Vector2(129, -209), "arms": ["wz29", "revolver"],
			"cut": [{"from": V(120, 60, -160), "to": V(160, 30, -230), "look": V(230, 5, -390), "secs": 8.0, "title": "The weak spot",
				"text": "Their army does nothing without orders. Cut the wires and they'll stand still. Or, better: send them orders of your own."}],
			"watch": {"sight": 30.0, "after": 3.0, "wave": {"bolshevik": 4}, "at": Vector2(330, -400), "say": [[SERGEANT, "They've seen us! No more tiptoes, then."]]},
			"people": [["bolshevik", Vector2(170, -400), {"calm": true, "walk": [Vector2(170, -405), Vector2(150, -385), Vector2(130, -400)]}], ["bolshevik", Vector2(215, -390), {"calm": true, "walk": [Vector2(212, -398), Vector2(240, -402)]}],
				["bolshevik", Vector2(292, -396), {"n": 2, "calm": true, "spread": 3.0}], ["bolshevik", Vector2(270, -404), {"calm": true, "walk": [Vector2(262, -404), Vector2(284, -404)]}]],
			"steps": [
				{"do": "go", "at": FAR + Vector2(-4, -26), "r": 12.0, "goal": "Over the bridge. Keep out of their sight", "say": [[HANKA, "Four wires go into that exchange. I've plugged them in and out for six years. I'll tell you which posts."]]},
				{"do": "use", "goal": "Cut the wires. They see what's in front of them: go round behind", "max": 400.0,
					"spots": [[Vector2(141, -374), "F   Cut the wire", 2.5], [Vector2(118, -396), "F   Cut the wire", 2.5], [Vector2(232, -388), "F   Cut the wire", 2.5]], "pay": [15, "Not a word gets through"]},
				{"do": "use", "goal": "Send them an order from their own radio truck", "max": 300.0, "spots": [[TRUCK + Vector2(-0.5, 2.6), "F   Tap out the false order", 7.0]],
					"say": [[JAN, "Now send this. Slowly, he has a slow hand. \"To all. Second Army turn north at dawn.\" That leaves a gap you could drive a wedding through."]], "pay": [20, "The Second Army is marching the wrong way"]},
				{"do": "go", "at": Vector2(129, -209), "r": 14.0, "max": 200.0, "goal": "Back over the bridge", "wave": [[{"bolshevik": 4}, Vector2(330, -400)]], "say": [[SERGEANT, "Somebody's found the truck. Run!"]]},
				{"do": "fight", "min": 2.0, "left": 1, "max": 60.0, "goal": "Hold the bridge end"}, {"do": "wait", "secs": 8.0, "goal": "Two hours' sleep"}]},
		{"name": "The Gap", "sub": "15 August 1920", "ease": 0.78, "season": "summer", "hour": "dawn", "home": TOWN_END, "arms": ["wz29", "revolver", "wz28"], "drums": true,
			"cut": [{"from": V(70, 40, -140), "to": V(95, 20, -170), "look": V(160, 4, -260), "secs": 8.0, "title": "The Assumption",
				"text": "15 August, the feast of Our Lady of the Herbs. Everybody in church this morning is holding a bunch of flowers. Everybody not in church is behind a sandbag."}],
			"people": [["legion", Vector2(112, -201)], ["legion", Vector2(117, -197)], ["legion", Vector2(129, -188)], ["legion", Vector2(104, -190), {"n": 2}]],
			"steps": [
				{"do": "wait", "secs": 16.0, "goal": "Grenades and wire at the supply lorry. They're coming over the bridge", "mark": Vector2(101, -176), "give": ["grenade", "wz28"],
					"say": [[SERGEANT, "Here. Machine gun. It pulls up and to the right, and it eats like a horse. Short bursts."]]},
				{"do": "fight", "left": 1, "min": 10.0, "max": 90.0, "goal": "Hold the bridge", "wave": [[{"bolshevik": 7}, Vector2(190, -330)]], "shell": [4.5, 26.0, 34.0]},
				{"do": "fight", "min": 10.0, "max": 130.0, "goal": "Hold the bridge", "wave": [[{"bolshevik": 6, "armcar": 1}, Vector2(192, -335)]], "say": [[SERGEANT, "Armoured car! Rifles won't do it. Grenades, close as you dare!"]], "pay": [20, "The bridge held"],
					"after": [[JAN, "It worked. Oh, it worked! The Second Army's gone north. There's nobody on their left. Nobody at all!"]]},
				{"do": "go", "at": FAR + Vector2(-6, -40), "r": 14.0, "max": 260.0, "goal": "Through the gap: over the bridge, now!", "call": "_charge_on", "people": [["legion", TOWN_END, {"n": 4, "spread": 4.0}], ["bolshevik", Vector2(160, -365), {"n": 3, "stay": true}]]},
				{"do": "points", "max": 420.0, "goal": "Take the far bank, house by house", "points": [[Vector2(150, -386), "The telephone exchange", {"bolshevik": 3}], [Vector2(214, -392), "The radio truck", {"bolshevik": 4}]], "call": "_charge_on", "counter": [[2.0, {"bolshevik": 5}, Vector2(330, -400)]], "stand": 35.0, "pay": [15, "The far bank is ours"]},
				{"do": "clear", "tag": "staff", "max": 260.0, "goal": "Their general's headquarters. End it", "mark": Vector2(250, -400), "call": "_charge_on",
					"people": [["bolshevik", Vector2(250, -400), {"n": 6, "tag": "staff", "stay": true, "spread": 8.0}], ["armcar", Vector2(290, -402), {"tag": "staff", "stay": true}]], "pay": [40, "The Miracle on the Oder"],
					"after": [["A Red soldier, with his hands up", "Is it true? Can we go home?"], [SERGEANT, "Go on. Home's that way. Mind the river."]]},
				{"do": "wait", "secs": 9.0, "goal": "Nobody shoots at their backs"}]}]


func _charge_on() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	for id: int in fighters:
		if fighters[id].kind == "legion":
			fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-6, 6), 0, to.y + randf_range(-6, 6))))
