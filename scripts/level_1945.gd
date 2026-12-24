extends "res://scripts/level_story.gd"
## Phase 7: fire from both sides. January 1945: the Germans in the town, the Red Army at its edge, and the underground between them. In the game
## the rising wins this time. Three stages: down into the cellars, the prison on ul. Eichendorffa, and the Hour. Then Candlemas in a church with
## no roof.

const ZOSIA := "Zosia, a messenger"
const MAJOR := "Major \"Jodła\" of the underground"
const FATHER := "Father Ludwik"
const PRISON_IN := Vector2(-396, 1062)


func _fill() -> void:
	NAME = "1945"
	AREA = Rect2(-200, -240, 420, 560)
	FOOD_HINT = "the nuns have soup in the cellar"
	START_GOLD = 45
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1, "soup": 1}, "traps": {}}
	GOODS = {
		"vis": ["Vis wz. 35", 80, "the best pistol of the war, made in Radom"], "blyskawica": ["Błyskawica", 90, "the underground's own submachine gun"], "hat": ["Helmet wz. 31", 20, "14% less harm"], "mail": ["Flyer's jacket with plates sewn in", 60, "38% less harm"],
		"bread": ["Black bread", 3, "+40 food, +22 health"], "soup": ["Nettle soup", 4, "+35 food, +20 health"], "pierogi": ["Pierogi with nothing much in them", 5, "+40 food, +30 health"], "aid": ["Field dressing", 10, "+80 health, no food"],
		"grenade": ["Filipinka", 10, "the underground's grenade: throw it (G); stops wheels too"], "pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "soup": [35.0, 20.0], "pierogi": [40.0, 30.0], "aid": [0.0, 80.0]}
	TRAPS = ["grenade", "pitch"]
	trap_pick = "grenade"
	SHOPS = {
		"cellar": {"name": "A cellar door on ul. Opawska", "at": Vector2(3, 262), "who": ["partisan", 0.5, 264.0, 60.0], "say": "Password? ... Never mind, you've got an honest face. What do you need?", "goods": ["vis", "blyskawica", "grenade", "pitch", "hat", "mail", "bread", "soup", "aid"], "from": 1, "to": 1},
		"crypt": {"name": "The crypt of the Assumption", "at": Vector2(34, 128), "who": ["woman", 36.5, 129.0, 270.0], "say": "God forgive us, sister, pass me the grenades.", "goods": ["vis", "blyskawica", "grenade", "pitch", "hat", "mail", "bread", "pierogi", "aid"], "from": 3, "to": 3},
	}
	PROPS = [["ruin", Vector2(-28, 8), 13.0], ["ruin", Vector2(36, 52), 12.0], ["ruin", Vector2(-60, -20), 13.0], ["ruin", Vector2(20, -60), 14.0], ["ruin", Vector2(-40, 120), 12.0], ["heap", Vector2(12, 172), 0.0, 7.0], ["heap", Vector2(-44, -10), 1.2, 6.0],
		["tower", Vector2(-404, 1048)], ["sandbags", Vector2(4, 44), Vector2(12, 47)], ["sandbags", Vector2(22, 12), Vector2(27, 20)]]
	FEAST = {"at": Vector2(8, 34), "title": "1945.  The Hour", "sub": "Candlemas: everybody brings a candle to a church with no roof", "hour": "night"}
	ENDING = "The cellars, the prison and the Hour: %d of both armies were driven out.\nIt took you %s."
	TRUE_ = "In 1939 Germany attacked Poland from the west and, two weeks later, the Soviet Union from the east. Six million Polish citizens died in the war, half of them Jews. Poland never surrendered and never had a government that worked for the enemy; its underground army, the AK, was one of the biggest in Europe, and made its own Błyskawica guns and Filipinka grenades in secret workshops. In 1944 Warsaw rose for 63 days. Polish prisoners really were held in Racibórz prison. The Red Army took the town on 31 March 1945 and much of the centre burned. The rising here is the game: this time it wins."
	PLAY = [{},
		{"name": "The cellars", "sub": "Racibórz, January 1945", "season": "winter", "hour": "dusk", "home": Vector2(11, 266), "arms": ["wz29"],
			"cut": [{"from": V(-160, 120, 200), "to": V(-80, 70, 110), "look": V(0, 12, 20), "secs": 9.0, "title": "January 1945",
					"text": "The sixth winter of the war. The Red Army is a day's march away, the Germans have orders to hold every house, and between the two of them there are eleven thousand people with nowhere to go but down."},
				{"from": V(40, 30, 200), "to": V(25, 14, 160), "look": V(10, 6, 60), "secs": 8.0, "title": "Under the street",
					"text": "Every old house here has a cellar, and somebody has been knocking holes from one to the next. You can walk from ul. Opawska to the Rynek and never see the sky."}],
			"people": [["woman", Vector2(12, 246), {"n": 5, "tag": "people", "spread": 4.0}], ["man", Vector2(12, 246), {"n": 3, "tag": "people", "spread": 4.0}], ["partisan", Vector2(10, 252), {"n": 2}]],
			"steps": [
				{"do": "wait", "secs": 12.0, "goal": "Eight people to get to the church. The cellar door has guns, if you can pay", "mark": Vector2(3, 262), "say": [[ZOSIA, "The cellar's full of water past number nine. We'll have to go along the top. The children think it's an adventure. Don't tell them it isn't."]]},
				{"do": "escort", "tag": "people", "to": Vector2(38, 134), "r": 11.0, "max": 380.0, "goal": "Bring them along ul. Opawska to the crypt of the Assumption",
					"waves": [[12.0, {"wehr": 3}, Vector2(11, 175)], [44.0, {"soviet": 3}, Vector2(11, 300)], [75.0, {"wehr": 4}, Vector2(11, 95)]], "shell": [6.0, 34.0, 26.0], "pay": [20, "Everybody's under the church"],
					"after": [[FATHER, "Down the steps, mind your heads. There's soup. It's mostly the idea of soup."]]},
				{"do": "fight", "min": 4.0, "left": 0, "max": 80.0, "goal": "Hold the church door", "wave": [[{"wehr": 4}, Vector2(11, 67)]], "pay": [10, "The door held"]},
				{"do": "wait", "secs": 10.0, "goal": "Rest. The Major wants you", "say": [[MAJOR, "They're moving the prisoners on ul. Eichendorffa tomorrow. You know what moving means. So we go tonight."]]}]},
		{"name": "The prison", "sub": "ul. Eichendorffa, after midnight", "season": "winter", "hour": "night", "home": Vector2(-352, 1004), "arms": ["wz29", "blyskawica"], "area": Rect2(-600, 955, 345, 225),
			"cut": [{"from": V(-300, 70, 980), "to": V(-340, 40, 1010), "look": V(-430, 6, 1080), "secs": 8.0, "title": "Red brick",
				"text": "Built in the nineteenth century, and seldom empty since. Poles from half of Silesia have been through that gate. The dogs are inside tonight, because of the cold."}],
			"watch": {"sight": 28.0, "after": 3.0, "wave": {"wehr": 4}, "at": Vector2(-500, 1020), "say": [["A guard", "Alarm! Alarm!"]]},
			"people": [["wehr", Vector2(-400, 1064), {"calm": true, "walk": [Vector2(-392, 1064), Vector2(-440, 1052)]}], ["wehr", Vector2(-470, 1044), {"calm": true, "walk": [Vector2(-476, 1040), Vector2(-446, 1050)]}],
				["wehr", Vector2(-372, 1030), {"calm": true, "asleep": true}], ["wehr", Vector2(-340, 1088), {"calm": true, "walk": [Vector2(-336, 1090), Vector2(-370, 1074)]}], ["partisan", Vector2(-350, 1000), {"n": 3}]],
			"steps": [
				{"do": "use", "goal": "Open the side gate without waking them. They see what's in front of them", "max": 300.0, "spots": [[Vector2(-384, 1041), "F   Cut the chain", 4.0]], "say": [[MAJOR, "Four outside. The one at the gate is asleep on his feet. Bolt cutters, and not a sound."]]},
				{"do": "use", "goal": "Get the cell doors open", "max": 420.0, "spots": [[Vector2(-378, 1068), "F   Open the cells", 5.0], [Vector2(-420, 1058), "F   Open the cells", 5.0], [Vector2(-468, 1044), "F   Open the cells", 5.0]], "pay": [20, "The doors are open"]},
				{"do": "escort", "tag": "free", "to": Vector2(-346, 1000), "r": 11.0, "max": 300.0, "goal": "Out by the side gate, all of them", "people": [["man", Vector2(-400, 1062), {"n": 9, "tag": "free", "spread": 7.0}]],
					"waves": [[2.0, {"wehr": 4}, Vector2(-500, 1022)], [26.0, {"wehr": 4}, Vector2(-308, 1086)]], "say": [["A prisoner", "What day is it? ... Then I've missed Christmas. Give me that rifle."]], "pay": [25, "They're out"]},
				{"do": "fight", "min": 4.0, "left": 1, "max": 80.0, "goal": "Hold them off while the others get away", "wave": [[{"wehr": 4}, Vector2(-390, 1062)]]},
				{"do": "wait", "secs": 9.0, "goal": "Into the dark. Tomorrow, everybody"}]},
		{"name": "The Hour", "sub": "Five in the afternoon", "season": "winter", "hour": "dusk", "home": Vector2(11, 96), "arms": ["wz29", "blyskawica", "ur"], "drums": true, "roofs": [[3, Vector2(8, 34), "wehr", 3, "roofs"]],
			"cut": [{"from": V(-70, 50, 90), "to": V(-40, 26, 60), "look": V(6, 5, 24), "secs": 8.0, "title": "The Hour",
				"text": "In Warsaw it was called W Hour: five o'clock, when the trams are full and nobody notices one more person with a heavy bag. Tonight every cellar door in Racibórz opens at once."}],
			"people": [["partisan", Vector2(14, 92), {"n": 6, "spread": 6.0}], ["wehr", Vector2(6, 26), {"n": 5, "tag": "square", "stay": true, "spread": 10.0}], ["wehr", Vector2(24, 10), {"n": 3, "tag": "square", "stay": true, "spread": 4.0}]],
			"steps": [
				{"do": "wait", "secs": 14.0, "goal": "Filipinki in the crypt. Wait for the bell", "mark": Vector2(34, 128), "give": ["grenade", "ur"], "say": [[MAJOR, "This long one's called \"Ur\". The crates said Uruguay, so the Germans wouldn't ask. It goes through a tank. It also goes through your shoulder."]]},
				{"do": "clear", "tag": "square", "max": 220.0, "goal": "The Hour! Take the Rynek", "mark": Vector2(8, 28), "call": "_all_out", "say": [["Everybody", "Now!"]], "pay": [20, "The Rynek is ours"]},
				{"do": "hold", "at": Vector2(8, 30), "r": 36.0, "secs": 100.0, "goal": "Hold the Rynek. From the west the Germans, from the east the Soviets",
					"waves": [[3.0, {"wehr": 5}, Vector2(-82, -34)], [28.0, {"soviet": 5}, Vector2(104, -4)], [55.0, {"wehr": 5}, Vector2(11, 150)], [78.0, {"soviet": 6}, Vector2(49, -85)]], "call": "_all_out",
					"say": [[ZOSIA, "Two armies! Which lot do we shoot first?"], [MAJOR, "Work first, pleasure later."]], "pay": [20, "The Rynek held"]},
				{"do": "clear", "tag": "roofs", "max": 200.0, "goal": "Marksmen on the roofs! Watch for the glint. The church tower is high ground: climb it",
					"say": [[MAJOR, "Get down! Rooftops. When you see a flash, that's the sun on his glass, and you have about two seconds."], [ZOSIA, "Father has the key to the tower. It's by the north corner."]], "pay": [15, "The roofs are quiet"]},
				{"do": "points", "max": 420.0, "goal": "Clear the streets round the Rynek", "points": [[Vector2(-128.0, 30.0), "ul. Długa", {"wehr": 4}], [Vector2(14, -34), "St James's", {"wehr": 3}], [Vector2(76, -4), "The east side", {"soviet": 3}]], "pay": [15, "The streets are ours"]},
				{"do": "boss", "kind": "tank", "at": Vector2(88, -10), "with": {"soviet": 4}, "max": 240.0, "goal": "A tank! The Ur, or a filipinka up close", "say": [[MAJOR, "Now, then. Uruguay."]], "pay": [30, "It stopped at the column of Our Lady"]},
				{"do": "fight", "left": 1, "min": 3.0, "max": 90.0, "goal": "The last of them", "pay": [40, "The town is free"],
					"after": [[FATHER, "The roof's gone. So we shall be able to see the stars. Bring candles, it's Candlemas."]]},
				{"do": "wait", "secs": 10.0, "goal": "Listen. Nothing. Nothing at all"}]}]


func _all_out() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	for id: int in fighters:
		if fighters[id].kind == "partisan":
			fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-9, 9), 0, to.y + randf_range(-9, 9))))
