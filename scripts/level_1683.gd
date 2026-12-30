extends "res://scripts/level_story.gd"
## Phase 3, 1683: Sobieski rides for Vienna. The King feasted at Racibórz castle on 24 August 1683, on his way to break the siege; in the game
## the Sultan's raiders try to stop him here. Three stages in the walled town (data/1700.bin): the night riders, the King's supper, the Charge.

const SMITH := Vector2(-24.6, 28)
const YARD := Vector2(66, -404)
const CAMP := Vector2(205, -418)
const KING := "King Jan III Sobieski"
const CAPTAIN := "Captain Zbroja of the castle"


func _fill() -> void:
	NAME = "1683"
	FOOD_HINT = "the market women sell bread"
	GATE_HP = 1500.0
	START_GOLD = 50
	START_KIT = {"arms": [2], "hat": false, "shield": false, "mail": false, "food": {"bread": 2, "pierogi": 1}, "traps": {}}
	GOODS = {
		"hornbow": ["Polish horn bow", 40, "far, quick and quiet"], "pistol": ["Wheel-lock pistol", 60, "one heavy shot, then a long wait"], "musket": ["Musket", 70, "the farthest and hardest; very slow"],
		"koncerz": ["Koncerz", 55, "the hussars' long thrusting sword: through mail"], "hat": ["Szyszak", 30, "the Polish lobster-tail helmet: 14% less harm"], "mail": ["Hussar's half-armour", 90, "38% less harm"],
		"bread": ["Rye bread", 3, "+40 food, +22 health"], "pierogi": ["Pierogi with buckwheat and cheese", 6, "+45 food, +40 health"], "kielbasa": ["Kiełbasa", 5, "smoked sausage: +35 food, +30 health"],
		"honey": ["Honey", 8, "+15 food, +60 health"], "beer": ["Racibórz beer", 4, "+10 food, and courage for a minute"], "herbs": ["Healer's herbs", 10, "+80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"], "pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "pierogi": [45.0, 40.0], "kielbasa": [35.0, 30.0], "honey": [15.0, 60.0], "beer": [10.0, 12.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"smith": {"name": "Master Balcer the swordsmith, ul. Długa", "at": SMITH, "who": ["smith", -28.6, 28.0, 90.0], "say": "The King's hussars buy their steel from me. You can too.", "goods": ["hornbow", "pistol", "musket", "koncerz", "hat", "mail", "garlic", "fence"], "from": 1, "to": 1},
		"market": {"name": "The market women", "at": Vector2(6.7, 22.2), "who": ["woman", 5.6, 18.8, 163.0], "say": "Twenty thousand horsemen are coming to supper. Buy now, there'll be nothing left.", "goods": ["bread", "pierogi", "kielbasa", "honey", "beer", "herbs"], "from": 1, "to": 2},
		"armoury": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["hajduk", 63.2, -389.6, 8.0], "say": "For the walls: pitch, stakes, muskets. For the brave: that long sword.", "goods": ["musket", "pistol", "koncerz", "hat", "mail", "garlic", "fence", "pitch"], "from": 3, "to": 3},
		"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "What the King left. He left very little.", "goods": ["bread", "pierogi", "kielbasa", "honey", "herbs"], "from": 3, "to": 3},
	}
	PROPS = [["tent", CAMP + Vector2(8, -18), 0.0], ["tent", CAMP + Vector2(17, -9), 0.0, Color(0.16, 0.38, 0.30)], ["tent", CAMP + Vector2(20, 6), 0.0, Color(0.70, 0.52, 0.18)], ["tent", CAMP + Vector2(10, 16), 0.0, Color(0.20, 0.28, 0.52)]]
	FEAST = {"at": Vector2(60, -405), "title": "1683.  We came, we saw, God conquered", "sub": "Sobieski's table: supper in the castle yard", "hour": "dusk"}
	ENDING = "The night riders, the King's supper and the great charge: %d of the Sultan's men didn't go home.\nIt took you %s."
	TRUE_ = "King Jan III Sobieski really was here: he stopped at Racibórz castle on 24 August 1683, on his way to Vienna, and dined. On 12 September he led about eighteen thousand horsemen down the Kahlenberg hill, the largest cavalry charge in history, with the winged hussars in front, and the siege of Vienna was broken. \"We came, we saw, God conquered,\" he wrote to the Pope. The Turks never reached Racibórz: that part is the game."
	PLAY = [{},
		{"name": "The night riders", "sub": "Racibórz, 23 August 1683", "hour": "dusk", "home": Vector2(-5, 40),
			"cut": [{"from": V(-200, 120, 260), "to": V(-90, 70, 140), "look": V(0, 12, 20), "secs": 9.0, "title": "Racibórz, August 1683",
					"text": "The Sultan's army, a hundred thousand strong, has closed round Vienna. If Vienna falls, the road into Europe is open. The Emperor has begged Poland for help, and Poland is coming."},
				{"from": V(-60, 40, 80), "to": V(-30, 25, 50), "look": V(10, 10, 0), "secs": 8.0, "title": "A walled town",
					"text": "Racibórz has a brick wall, gates that shut at dusk, and a castle over the river. Tomorrow the King of Poland will ride through it with twenty thousand horsemen, and he will want supper."}],
			"people": [["hajduk", Vector2(-14, 8)], ["hajduk", Vector2(20, 26)], ["hajduk", Vector2(-3, 33)], ["man", Vector2(4, 10), {"n": 5, "spread": 14.0}], ["woman", Vector2(4, 10), {"n": 5, "spread": 14.0}]],
			"steps": [
				{"do": "buy", "max": 45.0, "goal": "The King comes tomorrow. Buy something better at the swordsmith's, ul. Długa",
					"say": [[CAPTAIN, "The King of Poland sleeps in this town tomorrow. Tonight there are fires on the hills to the west, and they aren't ours."]]},
				{"do": "fight", "left": 1, "min": 8.0, "max": 80.0, "goal": "Defend the Rynek", "wave": [[{"akinji": 4}, Vector2(-82, -34)]],
					"say": [[CAPTAIN, "Riders in ul. Długa! They want the King's hay and the King's bread. Don't let them burn it!"]]},
				{"do": "use", "goal": "Put out the fires on the market", "spots": [[Vector2(9, 24), "F   Beat out the fire", 3.0], [Vector2(-10, 17), "F   Beat out the fire", 3.0], [Vector2(24, 30), "F   Beat out the fire", 3.0]],
					"wave": [[{"akinji": 2, "janissary": 2}, Vector2(-12, 112)]], "say": [[CAPTAIN, "The stalls are burning! Water, blankets, anything!"]]},
				{"do": "points", "max": 420.0, "goal": "They're still in the streets. Drive them out of both gates", "points": [[Vector2(-58, -24), "The west gate", {"akinji": 3}], [Vector2(76, -4), "The east gate", {"akinji": 3}]], "pay": [10, "The gates are ours again"]},
				{"do": "fight", "min": 4.0, "max": 90.0, "goal": "Defend the Rynek", "wave": [[{"sipahi": 2, "akinji": 3}, Vector2(104, -4)]],
					"say": [[CAPTAIN, "Horsemen from the east gate! Get behind something, and take them when they turn!"]], "pay": [18, "The King will have his supper"],
					"after": [["A market woman", "They burned two stalls and my best hat. The pierogi are fine. God is good."]]},
				{"do": "wait", "secs": 11.0, "goal": "Eat something. Tomorrow is a long day"}]},
		{"name": "The King's supper", "sub": "24 August 1683", "hour": "day", "home": Vector2(4, 12),
			"cut": [{"from": V(300, 120, -120), "to": V(230, 60, -200), "look": V(190, 5, -300), "secs": 9.0, "title": "24 August 1683",
				"text": "All day they come over the hills: wagons, cannon, and the winged hussars with leopard skins on their shoulders. The King rides ahead to the castle. His cooks are still in the market."}],
			"people": [["man", Vector2(14, -34), {"n": 4, "spread": 4.0, "tag": "cooks"}], ["woman", Vector2(14, -34), {"n": 4, "spread": 4.0, "tag": "cooks"}], ["hajduk", Vector2(8, -40)], ["hajduk", Vector2(20, -48)]],
			"steps": [
				{"do": "wait", "secs": 8.0, "goal": "The cooks are ready to go", "mark": Vector2(14, -34), "say": [[KING, "I've ridden since dawn and I've eaten a radish. Bring my cooks to the castle, friend, and bring them warm."]]},
				{"do": "escort", "tag": "cooks", "to": Vector2(80, -404), "r": 14.0, "goal": "Bring the King's cooks over the bridge to the castle. Stay with them", "max": 420.0,
					"waves": [[14.0, {"akinji": 3}, Vector2(-34, 6)], [48.0, {"akinji": 3, "janissary": 1}, Vector2(82, -160)], [90.0, {"sipahi": 2}, Vector2(120, -215)], [135.0, {"akinji": 3, "janissary": 2}, Vector2(186, -395)]],
					"say": [["The King's cook", "Mind the dumplings! If one of those raiders touches the dumplings I shall fight him myself."]], "pay": [25, "The King dines"]},
				{"do": "wait", "secs": 15.0, "goal": "The King is at table. Get your breath back",
					"say": [[KING, "Now that is a dumpling. Tell me: what do they put in the beer here, that it's better than Kraków's?"], [CAPTAIN, "Sire. Riders from the south. The Pasha knows you're here. He's coming along the river with everything he has."]]}]},
		{"name": "The Charge", "sub": "Before dawn", "hour": "dawn", "ease": 0.74, "home": YARD, "gate": true, "drums": true, "arms": ["szabla", "hornbow"],
			"cut": [{"from": V(300, 60, -470), "to": V(250, 30, -440), "look": V(205, 6, -418), "secs": 8.0, "title": "The Pasha's camp",
					"text": "By morning there are tents in front of the castle gate, silk ones, and drums that don't stop. The King has two hundred hussars in the yard. The Pasha has two thousand men."},
				{"from": V(20, 30, -370), "to": V(45, 16, -390), "look": V(70, 6, -408), "secs": 8.0, "title": "The winged hussars",
					"text": "Poland's heavy cavalry: a lance five metres long, a steel breastplate, and on their backs wings of eagle feathers. In a hundred years they have hardly lost a battle."}],
			"people": [["hajduk", Vector2(108, -415)], ["hajduk", Vector2(108, -423)], ["hussar", Vector2(60, -398)], ["hussar", Vector2(54, -402)], ["hussar", Vector2(48, -400)],
				["janissary", CAMP + Vector2(0, -6), {"n": 3, "tag": "camp", "stay": true}], ["akinji", CAMP + Vector2(2, 8), {"n": 4, "tag": "camp", "stay": true}]],
			"steps": [
				{"do": "wait", "secs": 26.0, "goal": "They're coming for the gate. Stakes, pitch and muskets are in the yard; the platforms are by the gate", "mark": Vector2(118, -409),
					"say": [[KING, "Two thousand of them. Good: I was afraid I'd have to go looking. Hold the gate until the sun is up. Then open it."]]},
				{"do": "fight", "left": 1, "min": 10.0, "max": 100.0, "goal": "Hold the gate", "wave": [[{"akinji": 5, "janissary": 2}, Vector2(196, -420)]]},
				{"do": "fight", "left": 2, "min": 10.0, "max": 100.0, "goal": "Hold the gate", "wave": [[{"akinji": 4, "janissary": 3}, Vector2(192, -420)]],
					"say": [[CAPTAIN, "Diggers under the wall! Hear that? Dried peas on a drum, sire: when they jump, somebody's digging. Pitch on them!"]], "pay": [20, "The gate held until sunrise"]},
				{"do": "wait", "secs": 9.0, "hour": "day", "call": "_open_up", "give": ["kopia", "koncerz"], "goal": "Take a lance. Get on a horse (F). When the gate opens, ride", "mark": Vector2(72, -409),
					"say": [[KING, "The sun's up. Lances! ... You, with the sabre. Can you ride? Then ride with me."]]},
				{"do": "clear", "tag": "camp", "max": 200.0, "goal": "Charge! Through their camp, and out the other side", "mark": CAMP, "people": [["hussar", Vector2(112, -419), {"n": 3, "spread": 2.0}]],
					"say": [[KING, "Jesus Maria, forward!"]]},
				{"do": "points", "max": 420.0, "goal": "Take the two ends of their camp", "points": [[CAMP + Vector2(-6, -12), "The drums", {"janissary": 3}], [CAMP + Vector2(12, 12), "The powder tents", {"janissary": 2, "akinji": 2}]]},
				{"do": "boss", "kind": "pasha", "at": CAMP + Vector2(16, 0), "with": {"janissary": 2, "sipahi": 2}, "goal": "The Pasha himself, in green and gold. Finish it", "max": 240.0,
					"say": [["The Pasha", "Who are these people with wings?"]], "pay": [40, "The field is ours"],
					"after": [[KING, "We came. We saw. God conquered. ... Write that down, somebody, I may want it again in Vienna."]]},
				{"do": "wait", "secs": 9.0, "goal": "It's over. They've left the tents, the coffee and the drums"}]}]


## The gate opens, and the hussars ride out
func _open_up() -> void:
	_shut(false)
	_show({"gate": -1.0})
	for i in 2:
		var h := _make(_new_id(), "horse", paths.place(paths.nearest(Vector3(74 + i * 5, 0, -409 + i * 3))), false)
		h.yaw = -PI / 2
	for id: int in fighters:
		if fighters[id].kind == "hussar":
			fighters[id].post = paths.place(paths.nearest(Vector3(CAMP.x - 10, 0, CAMP.y)))


func _stable(s: int) -> void:
	for q: Vector2 in ([[Vector2(-21, -6)], [Vector2(-4, -54), Vector2(24, -58)], []][s - 1] as Array):
		var f := _make(_new_id(), "horse", paths.place(paths.nearest(Vector3(q.x, 0, q.y))), false)
		f.yaw = 0.7
