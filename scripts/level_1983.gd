extends "res://scripts/level_story.gd"
## Phase 8, second part: June 1983 (LEVEL-1983.md, asked). The Pope is praying at Góra św. Anny, forty kilometres away, and Racibórz rises, without a shot. Nobody is
## killed in this one either: people go down and get up. Three stages: the wheels of the bus, the prison gate, and the helicopter that wasn't in the programme.
## John Paul II really was at Góra św. Anny that day. He never landed on the Rynek: that, and what he says here apart from the two famous lines, is made up.

const ALA := "Ala, a printer"
const GRZEGORZ := "Grzegorz, a welder"
const FATHER := "Father Stefan"
const POPE := "John Paul II"
const COLONEL := "Colonel Wrona of the riot police"
const BUS := Vector2(56, -96)
const GATE := Vector2(-374, 1034)          # the street side of the prison's side gate
const CHURCH := Vector2(34, 126)


func _fill() -> void:
	NAME = "1983"
	AREA = Rect2(-200, -240, 560, 460)
	FOOD_HINT = "somebody's grandmother is selling buns on the Rynek"
	START_GOLD = 35
	FINDS = 6
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}, "traps": {}}
	GOODS = {
		"hat": ["Motorbike helmet", 15, "14% less harm"], "mail": ["Leather jacket, and a cookery book under it", 30, "38% less harm"], "shield": ["Dustbin lid", 8, "hold the right button behind it"],
		"bread": ["Bun with plum jam", 3, "+35 food, +22 health"], "pierogi": ["Milk-bar pierogi", 5, "+45 food, +40 health"], "tea": ["Orangeade in a bag", 2, "+8 food, +12 health"], "aid": ["Plasters and vodka", 8, "+80 health, no food"],
		"fence": ["Park benches", 8, "3 m of benches across the street (G)"], "pitch": ["Smoke from a tyre", 8, "throw it (G): nobody walks through that for ten seconds"],
	}
	FOOD = {"bread": [35.0, 22.0], "pierogi": [45.0, 40.0], "tea": [8.0, 12.0], "aid": [0.0, 80.0]}
	TRAPS = ["fence", "pitch"]
	trap_pick = "fence"
	SHOPS = {
		"granny": {"name": "Somebody's grandmother, with a pram full of buns", "at": Vector2(-12, 44), "who": ["today_w", -14.5, 45.5, 60.0], "say": "The baby? There's no baby. There's sixty buns and a flag. Don't shout.", "goods": ["bread", "tea", "pierogi", "hat", "mail", "aid"], "from": 1, "to": 1},
		"van": {"name": "The milk van by the prison wall", "at": Vector2(-352, 1000), "who": ["striker", -349.5, 998.5, 220.0], "say": "Today it isn't milk. Well, some of it's milk.", "goods": ["shield", "hat", "mail", "fence", "pitch", "bread", "pierogi", "tea", "aid"], "from": 2, "to": 2},
		"square": {"name": "The whole of ul. Długa, with baskets", "at": Vector2(13, 42), "who": ["today_w", 15.0, 43.5, 300.0], "say": "Is it true? Is it really him? Take a bun. Take two, take him one.", "goods": ["shield", "hat", "mail", "fence", "pitch", "bread", "pierogi", "tea", "aid"], "from": 3, "to": 3},
	}
	PROPS = [["helicopter", Vector2(-18, 22), 0.5], ["flag", Vector2(6, 40), 9.0], ["flag", Vector2(30, 118), 8.0], ["heap", Vector2(64, -112), 0.4, 6.0], ["tower", Vector2(-404, 1048)], ["flag", Vector2(-360, 1010), 8.0]]
	FEAST = {"at": Vector2(4, 36), "title": "4 June 1989", "sub": "Six years later Poland votes, and it's over. The same table, the same people, and somebody has kept a bun", "hour": "dusk", "who": [["today", 5], ["today_w", 5], ["striker", 3]]}
	ENDING = "The bus, the prison and the Rynek: %d policemen went home to think about it.\nIt took you %s. Nobody fired a shot."
	TRUE_ = "Karol Wojtyła, from Wadowice, became Pope John Paul II in October 1978. \"Be not afraid,\" he said on his first day. In June 1979 he came to Warsaw and prayed: \"Let your Spirit descend, and renew the face of the earth. Of this land.\" A year later there was Solidarity. In June 1983, with martial law suspended but not over, he came again, and on 21 June he prayed at Góra św. Anny, about forty kilometres from Racibórz, with a huge crowd. In 1984 the secret police murdered a priest who stood by Solidarity, Father Jerzy Popiełuszko. In 1989 the government had to sit down at a round table, and on 4 June Poland voted. It was done without a war: that part of the game is true. The bus, the prison gate and the helicopter on the Rynek are made up."
	PLAY = [{},
		{"name": "The wheels of the bus", "sub": "Racibórz, Monday, 20 June 1983", "hour": "dusk", "home": Vector2(-84, -40), "arms": ["fists"],
			"cut": [{"from": V(-150, 90, 150), "to": V(-70, 50, 80), "look": V(5, 10, 20), "secs": 9.0, "title": "June 1983",
					"text": "Two summers after the tanks. Solidarity is forbidden, and everybody's in it. Tomorrow the Pope, a Pole from Wadowice, prays at Góra św. Anny. That's forty kilometres away."},
				{"from": V(96, 30, -60), "to": V(84, 18, -74), "look": V(56, 5, -98), "secs": 8.0, "title": "Forty kilometres",
					"text": "The parish has a bus. This afternoon some men in raincoats came and took its wheels away, for a safety check. It's a very old trick, and Racibórz knows older ones."}],
			"watch": {"sight": 27.0, "after": 3.0, "wave": {"zomo": 4}, "at": Vector2(58, -58), "say": [["A ZOMO sergeant", "Citizen! Where are you going with that wheel?"]], "horn": "shout"},
			"people": [["zomo", Vector2(-40, -10), {"calm": true, "walk": [Vector2(-44, -14), Vector2(-16, 8)]}], ["zomo", Vector2(10, 14), {"calm": true, "walk": [Vector2(12, 12), Vector2(20, 33), Vector2(4, 44)]}],
				["zomo", Vector2(11, 80), {"calm": true, "walk": [Vector2(11, 74), Vector2(11, 118)]}], ["today_w", Vector2(-10, 48), {"n": 3, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 13.0, "goal": "Listen to Ala", "say": [[ALA, "Four wheels. One's behind the school, one's in the fountain, one's under the milk van, and one's in the hymn books, don't ask me how. And two hundred people are standing at the back door of the church."]]},
				{"do": "use", "goal": "Find the four wheels. Don't let the patrols see you", "max": 460.0, "pay": [20, "Four wheels, and one of them is even the right size"],
					"spots": [[Vector2(-28, 20), "F   Roll it out from under the van", 2.0], [Vector2(31, -20), "F   Behind the hymn books. Really", 2.0], [Vector2(12, 128), "F   Behind the school", 2.0], [Vector2(12, 34), "F   Out of the fountain", 2.0]]},
				{"do": "use", "goal": "Put them back on the bus", "max": 200.0, "spots": [[BUS + Vector2(0, -4), "F   Tighten the nuts", 6.0]], "say": [[GRZEGORZ, "Give me that. I weld boilers. ... It's got three nuts. Three's plenty. It's a holy bus."]]},
				{"do": "escort", "tag": "pilgrims", "to": BUS + Vector2(-2, 2), "r": 12.0, "max": 360.0, "goal": "Bring the pilgrims to the bus", "horn": "shout",
					"people": [["today", Vector2(24, 4), {"n": 5, "tag": "pilgrims", "spread": 4.0}], ["today_w", Vector2(24, 4), {"n": 5, "tag": "pilgrims", "spread": 4.0}], ["priest", Vector2(24, 6), {"tag": "pilgrims"}]],
					"waves": [[18.0, {"zomo": 4}, Vector2(-24, -63)], [52.0, {"zomo": 4}, Vector2(110, -70)]], "pay": [20, "Forty seats, ninety-one people"]},
				{"do": "wait", "secs": 11.0, "goal": "It's started. It's actually started", "say": [[FATHER, "If anybody stops us, we're a football team. ... Yes, Mrs Kowalska, you're the goalkeeper."]]}]},
		{"name": "The gate", "sub": "ul. Eichendorffa, the next morning", "hour": "day", "home": Vector2(-352, 1008), "arms": ["fists", "hockey"], "area": Rect2(-600, 955, 345, 225), "drums": true,
			"cut": [{"from": V(-290, 60, 975), "to": V(-325, 34, 1000), "look": V(-400, 6, 1050), "secs": 9.0, "title": "The football team",
				"text": "They got as far as the edge of the town. By midnight all ninety-one were in the prison on ul. Eichendorffa, singing. By six in the morning the street outside was full, and nobody had called anybody. Every telephone had somebody listening on it."}],
			"people": [["striker", Vector2(-356, 1010), {"n": 6, "tag": "ours", "spread": 6.0}], ["today_w", Vector2(-348, 1002), {"n": 4, "spread": 4.0}], ["zomo", GATE + Vector2(4, -4), {"n": 5, "tag": "gate", "stay": true, "spread": 5.0}]],
			"steps": [
				{"do": "wait", "secs": 16.0, "goal": "The milk van has dustbin lids", "mark": Vector2(-352, 1000), "say": [[GRZEGORZ, "Same as last time. Nobody throws anything first. Nobody hits a man who's down. But this gate we DO open."], [ALA, "Listen. They're singing inside. They've got to the fourth verse. Nobody knows the fourth verse!"]]},
				{"do": "clear", "tag": "gate", "max": 220.0, "goal": "Push them away from the side gate", "mark": GATE, "call": "_together", "pay": [15, "The gate's free"]},
				{"do": "points", "max": 420.0, "goal": "Free both ends of the street", "points": [[Vector2(-308, 1086), "The corner", {"zomo": 3}], [Vector2(-490, 1022), "The far end", {"zomo": 4}]], "horn": "shout", "call": "_together"},
				{"do": "hold", "at": Vector2(-366, 1024), "r": 32.0, "secs": 70.0, "goal": "Hold the street in front of the gate", "horn": "shout", "call": "_together", "waves": [[3.0, {"zomo": 5}, Vector2(-308, 1086)], [34.0, {"zomo": 6}, Vector2(-500, 1022)]], "pay": [15, "The street held"]},
				{"do": "boss", "kind": "hydrant", "at": Vector2(-316, 1078), "with": {"zomo": 4}, "max": 200.0, "goal": "The water cannon again. Pull its hoses off", "horn": "shout", "say": [[GRZEGORZ, "In June! Lovely! I've been wanting a bath since Easter!"]], "pay": [20, "It rained on ul. Eichendorffa, once"]},
				{"do": "use", "goal": "Open it", "max": 200.0, "spots": [[Vector2(-377, 1037), "F   All together: push!", 5.0]], "after": [["A prison guard", "It opens outwards. You have to pull. ... I didn't say anything. My wife's in there with you lot."]]},
				{"do": "escort", "tag": "free", "to": Vector2(-346, 1000), "r": 12.0, "max": 300.0, "goal": "Bring them out", "people": [["today", Vector2(-396, 1062), {"n": 5, "tag": "free", "spread": 5.0}], ["today_w", Vector2(-396, 1062), {"n": 5, "tag": "free", "spread": 5.0}], ["priest", Vector2(-394, 1060), {"tag": "free"}]], "pay": [25, "Ninety-one. Mrs Kowalska counted them"]},
				{"do": "wait", "secs": 14.0, "goal": "Everybody's looking up", "say": [[FATHER, "We've missed him. It's over by now, at St Anne's. He'll be flying to Kraków. ... What's that noise?"]]}]},
		{"name": "The helicopter", "sub": "The Rynek, that evening", "hour": "dusk", "home": Vector2(10, 38), "arms": ["fists", "hockey"],
			"cut": [{"from": V(-70, 60, 80), "to": V(-44, 26, 52), "look": V(-16, 4, 22), "secs": 9.0, "title": "It wasn't in the programme",
				"text": "It came in low over the castle and sat down on the Rynek like a tired stork. The pilot got out first and said he'd had a warning light. Then he winked."}],
			"people": [["pope", Vector2(8, 27), {"tag": "walk"}], ["priest", Vector2(10, 26), {"tag": "walk"}], ["today", Vector2(2, 32), {"n": 5, "tag": "walk", "spread": 5.0}], ["today_w", Vector2(4, 24), {"n": 5, "tag": "walk", "spread": 5.0}], ["striker", Vector2(6, 40), {"n": 6, "tag": "ours", "spread": 6.0}]],
			"steps": [
				{"do": "wait", "secs": 19.0, "goal": "It's him. It's really him", "say": [[POPE, "I was told there were ninety-one people who couldn't come to me. ... So. Which one is the goalkeeper?"], [FATHER, "Holy Father, we have a church, it's just down there, it isn't tidy, we didn't ..."], [POPE, "Then let's walk."]]},
				{"do": "escort", "tag": "walk", "to": CHURCH, "r": 13.0, "max": 420.0, "goal": "Walk with him to the Church of the Assumption", "horn": "shout", "call": "_together",
					"waves": [[14.0, {"zomo": 4}, Vector2(-40, 100)], [48.0, {"zomo": 4}, Vector2(71, 86)]], "say": [["A voice on a loudspeaker", "This gathering is illegal. Citizens will go home. Citizens will not kneel in the road."]], "pay": [20, "He shook every hand on ul. Długa"]},
				{"do": "hold", "at": Vector2(30, 118), "r": 34.0, "secs": 80.0, "goal": "Hold the church door while he prays", "horn": "shout", "call": "_together", "waves": [[4.0, {"zomo": 5}, Vector2(11, 60)], [30.0, {"zomo": 5}, Vector2(12, 190)], [56.0, {"zomo": 5}, Vector2(11, 60)]],
					"say": [[POPE, "Be not afraid."]], "pay": [20, "The door held, and they never stopped singing"]},
				{"do": "boss", "kind": "colonel", "at": Vector2(11, 62), "with": {"zomo": 4}, "who": COLONEL, "max": 240.0, "goal": "Colonel Wrona, in person", "horn": "shout", "say": [[COLONEL, "I have orders! I have orders from Warsaw! From higher than Warsaw!"], [GRZEGORZ, "Higher than Warsaw? So has he."]], "pay": [40, "The colonel is sitting on the kerb. Somebody's given him a bun"]},
				{"do": "wait", "secs": 24.0, "goal": "The last line of shields. He's walking towards them. Don't raise your hand", "mark": Vector2(18, 100), "call": "_he_walks_out",
					"people": [["zomo", Vector2(12, 84), {"n": 7, "calm": true, "tag": "line", "spread": 4.0}]],
					"say": [[POPE, "Good evening, boys. Long day? ... Where are you from? And your mothers?"], ["A young ZOMO man", "From ... from Rybnik, Holy Father. ... Can I take this helmet off? It's boiling."], [POPE, "Let your Spirit descend, and renew the face of the earth. Of this land."]]},
				{"do": "wait", "secs": 9.0, "call": "_shields_down", "goal": "Listen to the bells. All of them, all over the town"}]}]


func _level_ready() -> void:
	blood = false                                      # (not in this one, whatever the setting says)


## Nobody, on either side, raises a hand to him
func choose(f: Fighter) -> int:
	var k := super(f)
	return 0 if k < 0 and fighters.has(k) and fighters[k].kind == "pope" else k


func _together() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _st.get("to", _home_at)))
	for id: int in _up("ours"):
		fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-7, 7), 0, to.y + randf_range(-7, 7))))


func _he_walks_out() -> void:
	for id: int in _up("walk"):
		var far := 0.0 if fighters[id].kind == "pope" else randf_range(4.0, 10.0)
		fighters[id].post = paths.place(paths.nearest(Vector3(13 + randf_range(-0.4, 0.4) * far, 0, 90 + far)))


## They take their helmets off, and then they're just some young men from Rybnik
func _shields_down() -> void:
	for id: int in _up("line"):
		var f: Fighter = fighters[id]
		f.d = f.d.duplicate()
		f.d["side"] = 0
		f.d["how"] = ""
		f.remove_from_group("target")
		f.remove_meta("calm")
