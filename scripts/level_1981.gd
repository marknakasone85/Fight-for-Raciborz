extends "res://scripts/level_story.gd"
## Phase 8: Solidarity. December 1981: tanks in the snow, the telephones dead, and ten million people who've had enough. Nobody is killed in
## this one: the riot police go down and are dragged off, and so are you. Three stages: the leaflets, the strike at the works, and Christmas Eve,
## when the shields are lowered. The town of the concrete blocks, as it really was: today's map without today's cars.

const ALA := "Ala, a printer"
const GRZEGORZ := "Grzegorz, a welder"
const FATHER := "Father Stefan"
const WORKS := Vector2(222, -128)


func _fill() -> void:
	NAME = "1981"
	AREA = Rect2(-200, -240, 560, 460)
	FOOD_HINT = "the queue on the Rynek has reached the bread"
	START_GOLD = 30
	FINDS = 6
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1, "tea": 1}, "traps": {}}
	GOODS = {
		"hat": ["Motorbike helmet", 15, "14% less harm"], "mail": ["Three jumpers and a sheepskin", 30, "38% less harm"], "shield": ["Dustbin lid", 8, "hold the right button behind it"],
		"bread": ["Bread, one loaf each", 3, "+40 food, +22 health"], "pierogi": ["Milk-bar pierogi", 5, "+45 food, +40 health"], "tea": ["Tea in a glass", 2, "+8 food, +10 health, warm hands"], "vinegar": ["Vinegar", 1, "it's all the shop has: +2 food"], "aid": ["Plasters and vodka", 8, "+80 health, no food"],
		"fence": ["Park benches", 8, "3 m of benches across the street (G)"], "pitch": ["Smoke from a tyre", 8, "throw it (G): nobody walks through that for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "pierogi": [45.0, 40.0], "tea": [8.0, 10.0], "vinegar": [2.0, 0.0], "aid": [0.0, 80.0]}
	TRAPS = ["fence", "pitch"]
	trap_pick = "fence"
	SHOPS = {
		"queue": {"name": "The queue on the Rynek. Nobody knows what for", "at": Vector2(-12, 44), "who": ["today_w", -14.5, 45.5, 60.0], "say": "I've been here since four. They say there'll be ham. There won't be ham.", "goods": ["bread", "vinegar", "tea", "pierogi", "hat", "mail", "aid"], "from": 1, "to": 1},
		"canteen": {"name": "The works canteen", "at": Vector2(214, -118), "who": ["today_w", 211.5, -116.5, 60.0], "say": "Strikers eat free. All right, nearly free.", "goods": ["shield", "hat", "mail", "fence", "pitch", "bread", "pierogi", "tea", "aid"], "from": 2, "to": 2},
		"parish": {"name": "Parcels from Sweden, at the parish hall", "at": Vector2(34, 128), "who": ["priest", 36.5, 129.0, 270.0], "say": "Coffee, chocolate, and eleven left shoes. God works in mysterious ways.", "goods": ["bread", "pierogi", "tea", "aid", "hat", "mail"], "from": 3, "to": 3},
	}
	PROPS = [["table", Vector2(-86, -46), 0.4, Color(0.16, 0.30, 0.20)], ["heap", WORKS + Vector2(9, -8), 0.5, 7.0], ["heap", WORKS + Vector2(-9, 5), 0.5, 5.0], ["flag", WORKS + Vector2(-4, 6), 8.0], ["fire", WORKS + Vector2(1, 4)], ["tree", Vector2(14, 18)], ["fire", Vector2(-18, 22)]]
	FEAST = {"at": Vector2(4, 36), "title": "Christmas Eve", "sub": "One long table across the Rynek, and one empty place at it", "hour": "night"}
	ENDING = "The leaflets, the strike and Christmas Eve: %d riot policemen went home with a headache.\nIt took you %s."
	TRUE_ = "In August 1980 the shipyard in Gdańsk went on strike, and out of it came Solidarity, the first free trade union in the communist world, with ten million members. On 13 December 1981 the generals put tanks on the streets; thousands were locked up, and dozens were killed, nine of them miners at the Wujek mine in Katowice. Solidarity went on underground, with printing presses in cellars and candles in windows. In June 1989 Poland voted, and the communists lost everything they could lose; the Berlin Wall came down five months later. On Christmas Eve Polish families still leave one place empty, for an unexpected guest."
	PLAY = [{},
		{"name": "The leaflets", "sub": "Racibórz, 13 December 1981", "season": "winter", "hour": "dusk", "home": Vector2(-84, -40), "arms": ["fists"],
			"cut": [{"from": V(-150, 90, 150), "to": V(-70, 50, 80), "look": V(5, 10, 20), "secs": 9.0, "title": "13 December 1981",
					"text": "On Sunday morning there was no children's hour on the television. There was a general in dark glasses. The telephones were dead, and there were tanks in the snow."},
				{"from": V(-50, 40, -14), "to": V(-62, 28, -26), "look": V(-86, 12, -46), "secs": 8.0, "title": "The printing press",
					"text": "It's a mangle, a silk stocking and a tin of boot polish. It prints four hundred an hour, and they've been looking for it for a year."}],
			"watch": {"sight": 28.0, "after": 3.0, "wave": {"zomo": 4}, "at": Vector2(58, -58), "say": [["A ZOMO sergeant", "You! What's in the bag? ... Get him!"]], "horn": "shout"},
			"people": [["zomo", Vector2(-40, -10), {"calm": true, "walk": [Vector2(-44, -14), Vector2(-16, 8)]}], ["zomo", Vector2(10, 14), {"calm": true, "walk": [Vector2(12, 12), Vector2(20, 33), Vector2(4, 44)]}],
				["zomo", Vector2(11, 80), {"calm": true, "walk": [Vector2(11, 74), Vector2(11, 118)]}], ["zomo", Vector2(37, -51), {"calm": true, "walk": [Vector2(37, -48), Vector2(54, -92)]}],
				["today", Vector2(-10, 48), {"n": 4, "spread": 3.0}], ["today_w", Vector2(-10, 48), {"n": 4, "spread": 3.0}]],
			"steps": [
				{"do": "use", "goal": "Print the leaflets", "spots": [[Vector2(-86, -43.6), "F   Turn the handle", 6.0]], "say": [[ALA, "Mind the ink, it's boot polish. It says: \"Winter is yours, spring will be ours.\" I didn't make it up. I wish I had."]]},
				{"do": "use", "goal": "Get them round the town. Stay behind the patrols", "max": 460.0, "pay": [25, "By morning everybody's read it"],
					"spots": [[Vector2(-28, 20), "F   Under the wiper of the milk van", 1.5], [Vector2(31, -20), "F   Into the hymn books", 1.5], [Vector2(12, 128), "F   Through the school letter box", 1.5], [Vector2(56, -100), "F   On the seat of the bus", 1.5]]},
				{"do": "go", "at": Vector2(-84, -40), "r": 10.0, "max": 200.0, "goal": "Home, before the curfew", "after": [[ALA, "Candle in the window. Look: there's another. And another. Look at the blocks!"]]},
				{"do": "wait", "secs": 9.0, "goal": "A candle in every window"}]},
		{"name": "The strike", "sub": "The works, two days later", "season": "winter", "hour": "day", "home": WORKS, "arms": ["fists", "hockey"], "drums": true,
			"cut": [{"from": V(160, 50, -60), "to": V(190, 24, -90), "look": V(224, 5, -130), "secs": 8.0, "title": "The strike",
				"text": "Two thousand people have stopped work and locked themselves in. There's a cross on the gate, a picture of the Pope, and a man with an accordion who only knows three songs."}],
			"people": [["striker", WORKS, {"n": 6, "spread": 6.0}], ["today_w", WORKS + Vector2(-4, 8), {"n": 3, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 22.0, "goal": "They'll come for the gate. Benches and dustbin lids are at the canteen", "mark": Vector2(214, -118), "say": [[GRZEGORZ, "Nobody throws anything first. Nobody hits a man who's down. And nobody opens this gate."]]},
				{"do": "hold", "at": WORKS, "r": 32.0, "secs": 95.0, "goal": "Hold the gate of the works", "waves": [[3.0, {"zomo": 5}, Vector2(262, -148)], [34.0, {"zomo": 6}, Vector2(170, -165)], [66.0, {"zomo": 6}, Vector2(262, -148)]], "horn": "shout",
					"pay": [20, "The gate held"]},
				{"do": "points", "max": 420.0, "goal": "Push their road blocks away", "points": [[Vector2(262, -148), "The road block", {"zomo": 4}], [Vector2(170, -165), "The side gate", {"zomo": 4}]], "horn": "shout"},
				{"do": "boss", "kind": "hydrant", "at": Vector2(268, -146), "with": {"zomo": 4}, "max": 200.0, "goal": "The water cannon! Get in close and pull its hoses off", "say": [[GRZEGORZ, "Water, at minus ten! Get under it, it can't aim down. Go for the hoses!"]], "pay": [20, "It won't be watering anybody"], "horn": "shout"},
				{"do": "wait", "secs": 11.0, "goal": "They've gone. Somebody's singing", "say": [["The man with the accordion", "Right. This is the fourth song I know."]]}]},
		{"name": "The shields", "sub": "Christmas Eve", "season": "winter", "hour": "night", "home": Vector2(12, 150), "arms": ["fists"],
			"cut": [{"from": V(60, 60, 200), "to": V(40, 34, 160), "look": V(20, 6, 110), "secs": 8.0, "title": "Christmas Eve",
				"text": "Nobody's allowed out after ten. At ten, all the doors open. Nobody's carrying anything but a candle."}],
			"people": [["today", Vector2(12, 140), {"n": 6, "tag": "walk", "spread": 5.0}], ["today_w", Vector2(12, 140), {"n": 6, "tag": "walk", "spread": 5.0}], ["priest", Vector2(12, 132), {"tag": "walk"}], ["zomo", Vector2(10, 52), {"n": 6, "calm": true, "spread": 5.0, "tag": "line"}]],
			"steps": [
				{"do": "wait", "secs": 9.0, "goal": "Everybody's coming", "say": [[FATHER, "No sticks. No stones. If they hit you, sing louder."]]},
				{"do": "escort", "tag": "walk", "to": Vector2(11, 78), "r": 10.0, "max": 260.0, "goal": "Walk with them to the Rynek", "waves": [[16.0, {"zomo": 3}, Vector2(-40, 110)]], "horn": "shout"},
				{"do": "wait", "secs": 15.0, "goal": "A line of shields across the street. Don't raise your hand", "mark": Vector2(10, 60),
					"say": [["A ZOMO officer", "Disperse! This is an illegal... this is... Kowalski, is that your mother?"], ["A voice in the crowd", "Marek! You've no hat on! Come here, there's soup."], ["A ZOMO officer", "... Shields down. I said, shields down. It's Christmas Eve."]]},
				{"do": "escort", "tag": "walk", "to": Vector2(6, 36), "r": 12.0, "max": 200.0, "call": "_shields_down", "goal": "Through the line, all together", "pay": [50, "Nobody won. Everybody won"]},
				{"do": "wait", "secs": 9.0, "goal": "Look up. The first star"}]}]


func _level_ready() -> void:
	blood = false                                      # (not in this one, whatever the setting says)


## They stand aside, and then they come too
func _shields_down() -> void:
	for id: int in _up("line"):
		var f: Fighter = fighters[id]
		f.d = f.d.duplicate()
		f.d["side"] = 0
		f.d["how"] = ""
		f.remove_from_group("target")
		f.remove_meta("calm")
		f.post = paths.place(paths.nearest(Vector3(24 + randf_range(-4, 4), 0, 40 + randf_range(-6, 6))))
