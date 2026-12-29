extends "res://scripts/level_story.gd"
## Side quest, 1802 and 1803: the Poles of Haiti (LEVEL-HAITI.md, asked). Wojtek from a village near Racibórz joined Napoleon's Polish Legions to win Poland
## back, and was shipped to Saint-Domingue to put down people fighting to stop being slaves. Three stages on the island (data/haiti.bin): the landing, the
## order he won't carry out, and Vertières beside the Haitians. It's their revolution: they lead it and they win it. You never fight them, in any stage.

const KUBA := "Kuba, from the next village"
const MOREL := "Captain Morel"
const CECILE := "Cécile, who leads the camp"
const CAPOIS := "General Capois"
const CAMP := Vector2(-206, 186)
const BEND := Vector2(-104, 92)          # where the path starts to climb and the trees close over it
const MILL := Vector2(28, -43)
const GUNS := [Vector2(381, -62), Vector2(382, -38)]


func _fill() -> void:
	POST_FLAG = "ht"
	NAME = "haiti"
	FOOD_HINT = "the market woman by the road sells mangoes"
	START_GOLD = 35
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}, "traps": {}}
	for i in LIST_().size():
		if LIST_()[i]["id"] == "charleville":
			START_KIT["arms"] = [i]
	GOODS = {
		"pistol": ["Flintlock pistol", 50, "one heavy shot, then a long wait"], "szabla": ["Szabla", 35, "a dead lancer's: light and very quick"],
		"lanca": ["Lancer's lance", 45, "white and red, and four metres of not coming any closer"], "hat": ["A czapka with an iron plate in it", 20, "14% less harm"], "mail": ["A cuirassier's breastplate", 70, "38% less harm"],
		"bread": ["Ship's biscuit", 2, "+30 food, +10 health. Tap it first"], "mango": ["Mangoes", 3, "+20 food, +25 health"], "cassava": ["Cassava bread", 4, "+40 food, +25 health"],
		"griot": ["Griot", 7, "fried pork with sour orange: +45 food, +45 health"], "herbs": ["Leaf tea", 10, "it brings the fever down: +80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [30.0, 10.0], "mango": [20.0, 25.0], "cassava": [40.0, 25.0], "griot": [45.0, 45.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "pitch"]
	SHOPS = {
		"market": {"name": "The market woman", "at": Vector2(12, -266), "who": ["hwoman", 14.5, -267.0, 240.0], "say": "Soldier. You're all so pale. Eat a mango. No, you peel it first.", "goods": ["mango", "cassava", "griot", "herbs"], "from": 1, "to": 1},
		"kuba": {"name": "What Kuba has put aside", "at": Vector2(70, -58), "who": ["polonais", 72.0, -56.0, 40.0], "say": "Don't ask where I got it. Ask what it costs.", "goods": ["szabla", "pistol", "hat", "cassava", "mango", "herbs", "garlic"], "from": 2, "to": 2},
		"camp": {"name": "Cécile's people, with the baskets", "at": Vector2(206, 12), "who": ["hwoman", 204.0, 14.0, 20.0], "say": "Take what you need. Pay what you have. After today there'll be nobody to pay.", "goods": ["lanca", "pistol", "hat", "mail", "griot", "cassava", "mango", "herbs", "pitch"], "from": 3, "to": 3},
	}
	PROPS = [["crates", Vector2(-7, -306), 0.3], ["barrels", Vector2(7, -308)], ["sacks", Vector2(9, -312)], ["cart", Vector2(64, -40), 0.8, Color(0.52, 0.56, 0.24)], ["crates", Vector2(74, -60), 0.4],
		["sacks", Vector2(202, 17)], ["cart", Vector2(210, 18), 1.2, Color(0.72, 0.52, 0.22)], ["heap", Vector2(292, -22), 1.35, 10.0]]
	FEAST = {"at": Vector2(212, -8), "title": "1 January 1804.  Haiti is free", "sub": "Soup joumou: the pumpkin soup only the masters were allowed. Today everybody has some", "hour": "dusk", "who": [["hman", 4], ["hwoman", 5], ["indigene", 3], ["polonais", 2]]}
	ENDING = "The people of the plantation got to the hills, and the fort on the ridge fell. %d of the French didn't go home.\nIt took you %s. Wojtek tries to explain pierogi. Cécile says: so, soup, but with a lid."
	TRUE_ = "About five thousand men of the Polish Legions really were sent to Saint-Domingue in 1802 and 1803. They had joined Napoleon to win Poland back. Most of them died there, more of fever than of bullets. Some would not do what they were ordered to, and some went over to the people they'd been sent to fight. At Vertières, on 18 November 1803, François Capois went on shouting \"Forward!\" after his horse was shot from under him, and they say the French stopped their drums to salute him. On 1 January 1804 Haiti became the first country ever founded by people who had freed themselves from slavery. A few hundred Poles stayed. The constitution of 1805 made them citizens, and in Cazale people still speak of their Polish great-great-grandfathers. Wojtek is made up. On the first of January, Haiti still eats soup joumou."
	var spots: Array = [Vector2(6, -52), Vector2(2, -40), Vector2(12, -34), Vector2(24, -26)]
	var tied: Array = []
	for i in 4:
		tied.append([["hman", "hwoman", "hwoman", "hman"][i], spots[i] + Vector2(1.2, 0.4), {"tag": "free", "spread": 0.4, "n": 2}])
	var round_: Array = [Vector2(24, -46), Vector2(-4, -50), Vector2(-8, -24), Vector2(26, -20)]
	PLAY = [{},
		{"name": "The landing", "sub": "Saint-Domingue, September 1802", "hour": "day", "home": Vector2(0, -372), "area": Rect2(-170, -398, 400, 440),
			"cut": [{"from": V(190, 60, -560), "to": V(110, 34, -500), "look": V(10, 6, -340), "secs": 10.0, "title": "Whose freedom?",
					"text": "Poland isn't on the map any more. Wojtek, from a village near Racibórz, joined Napoleon's Polish Legions because they promised him it was the way to win her back. Then they put him on a ship."},
				{"from": V(60, 26, -410), "to": V(26, 12, -388), "look": V(0, 5, -330), "secs": 8.0, "title": "Saint-Domingue",
					"text": "Seven weeks at sea. Nobody has told them where they're going, or whom they're going to fight. He has a musket, a biscuit, and a little picture of Our Lady of Częstochowa sewn into his coat."}],
			"people": [["polonais", Vector2(1, -366), {"n": 3, "tag": "ours", "spread": 2.0}],          # (the sick lie where the spots are: spotart.gd "cot")
				["francais", Vector2(3, -296), {"n": 2, "spread": 3.0}], ["francais", Vector2(40, -60), {"n": 2, "spread": 4.0}], ["hwoman", Vector2(18, -262), {"n": 2, "spread": 4.0}], ["hman", Vector2(-20, -240), {"n": 2, "spread": 6.0}]],
			"steps": [
				{"do": "wait", "secs": 9.0, "goal": "Off the ship at last", "say": [[KUBA, "Dry land! It's still moving. Is it meant to be still moving? ... Wojtek, look at those trees. Somebody's forgotten to give them branches."]]},
				{"do": "use", "goal": "The fever's here before you. Take water to the men on the beach", "call": "_together",
					"spots": [[Vector2(-12, -300), "F   Hold the cup for him", 3.0], [Vector2(15, -302), "F   Hold the cup for him", 3.0], [Vector2(-5, -284), "F   Hold the cup for him", 3.0]],
					"say": [["A sergeant who landed in June", "There were eighty of us. That's us there. It isn't the bullets."]], "pay": [15, "Three months' pay, all at once. That's never good"]},
				{"do": "go", "at": Vector2(30, -200), "r": 12.0, "goal": "March inland with the others", "call": "_together",
					"say": [[MOREL, "Welcome to the richest colony in the world, gentlemen. Bandits have burned it. You'll put that right."], [KUBA, "Bandits. All right. We know about bandits."]]},
				{"do": "go", "at": Vector2(46, -52), "r": 10.0, "goal": "On to the burned plantation", "call": "_together", "hour": "dusk"},
				{"do": "use", "goal": "Look round the plantation", "call": "_together",
					"spots": [[MILL + Vector2(5.2, 2.4), "F   Look at the mill", 2.0], [Vector2(-22, -30), "F   Look into the hut", 2.0], [Vector2(109, -100), "F   Pick up the book in the ashes", 2.0]],
					"say": [[KUBA, "What's this wheel for? There's nowhere to tie a horse. There's only ... Wojtek. Come and look at these. They're too small for a horse."]],
					"after": [[KUBA, "It's an account book. Sugar, so many barrels. Rum. Mules. And then names. Marie, 20 years. Jean, 9 years. And a price after each one."], [KUBA, "Those weren't bandits, were they? They lived here."]]},
				{"do": "wait", "secs": 17.0, "goal": "Sit by the fire. Nobody's saying much", "mark": Vector2(8, -28), "say": [[KUBA, "My father had to work on the count's land four days a week. He said the worst of it wasn't the work. It was that somebody had counted him."]]}]},
		{"name": "The order", "sub": "The same plantation, a month later", "hour": "night", "home": Vector2(62, -62), "area": Rect2(-300, -190, 440, 440),
			"cut": [{"from": V(90, 34, -10), "to": V(60, 20, -20), "look": V(8, 7, -42), "secs": 9.0, "title": "The order",
				"text": "Eight people were found hiding in the cane. One had a cooking pot, one had a knife for the cane. Captain Morel has written \"rebels\" in his report. It's to be done at sunrise, and it's to be done by the Poles."}],
			"watch": {"sight": 24.0, "after": 3.5, "wave": {"french": 2}, "at": Vector2(70, -110), "say": [["A French sentry", "Hey! What are you doing with those ropes? Polonais! Stop!"]]},
			"people": tied + [["french", round_[0], {"calm": true, "walk": round_, "tag": "guards"}], ["french", round_[2], {"calm": true, "walk": round_, "tag": "guards"}], ["french", Vector2(40, -26), {"calm": true, "walk": [Vector2(40, -26), Vector2(20, -52)], "tag": "guards"}],
				["polonais", Vector2(66, -66), {"n": 3, "tag": "ours", "spread": 2.0}]],
			"steps": [
				{"do": "wait", "secs": 13.0, "goal": "Listen", "say": [[MOREL, "At sunrise. All eight. Your company, corporal. That's an order, not a conversation."], [KUBA, "Wojtek? ... I can't. I looked at them and it was my mother's kitchen. I can't."]]},
				{"do": "use", "goal": "Nobody's going to shoot anybody. Cut them loose, and keep out of the sentries' sight", "max": 420.0,
					"spots": [[spots[0], "F   Cut the ropes", 1.5], [spots[1], "F   Cut the ropes", 1.5], [spots[2], "F   Cut the ropes", 1.5], [spots[3], "F   Cut the ropes", 1.5]],
					"say": [[KUBA, "You're really doing it. Good. Wait for me. I'd rather be shot than be asked again."]]},
				{"do": "fight", "left": 0, "min": 6.0, "max": 170.0, "goal": "They've found out. There's no going back now", "wave": [[{"french": 4}, Vector2(96, -140)]], "call": "_raise_alarm",
					"say": [[MOREL, "Traitors! I'll have every one of you against the wall beside them!"], [KUBA, "He says that as if it was the worse side to be on."]], "pay": [20, "The captain's pay chest was open"]},
				{"do": "escort", "tag": "free", "to": BEND, "r": 12.0, "goal": "Take them up the path, as far as the trees", "max": 560.0, "call": "_together",
					"waves": [[28.0, {"french": 2}, Vector2(20, -80)], [75.0, {"french": 2}, Vector2(-20, -20)]], "pay": [25, "They all have names. You've learnt some of them"]},
				{"do": "go", "at": CAMP, "r": 9.0, "goal": "Follow the path up. Somebody's watching you from the trees", "call": "_climb", "hour": "dawn"},
				{"do": "wait", "secs": 20.0, "goal": "Put your musket on the ground, slowly", "mark": CAMP, "give": ["machete"],
					"people": [["maroon", CAMP + Vector2(-8, 4), {"n": 3, "spread": 4.0}], ["indigene", CAMP + Vector2(2, 9), {"n": 3, "spread": 4.0}], ["hwoman", CAMP + Vector2(-3, 6)]],
					"say": [[CECILE, "Soldiers of Bonaparte, in my camp, with my cousin on their arm. ... Which one of you did his own side shoot at tonight? All of you? Then sit down. There's food."], [CECILE, "This cut cane for a man who's dead. Now it's yours. Don't thank me. Tomorrow you'll carry water like everybody else."]]}]},
		{"name": "Vertières", "sub": "18 November 1803, before the sun is high", "hour": "dawn", "home": Vector2(200, 4), "area": Rect2(120, -190, 340, 290), "arms": ["charleville", "machete"], "drums": true,
			"cut": [{"from": V(230, 40, 60), "to": V(270, 34, 34), "look": V(398, 40, -54), "secs": 9.0, "title": "Vertières",
				"text": "A year later the army of the people who were slaves stands before the last French forts. General Dessalines has said it's today. Whoever wants to go on being afraid can go home."}],
			"people": [["capois", Vector2(214, 2)], ["indigene", Vector2(208, 4), {"n": 6, "spread": 7.0, "tag": "ours"}], ["maroon", Vector2(212, -4), {"n": 4, "spread": 6.0, "tag": "ours"}], ["polonais", Vector2(198, 0), {"n": 2, "spread": 3.0, "tag": "ours"}],
				["french", Vector2(300, -24), {"n": 5, "tag": "line", "stay": true, "spread": 6.0}], ["fieldgun", GUNS[0], {"stay": true}], ["fieldgun", GUNS[1], {"stay": true}],
				["french", Vector2(384, -50), {"n": 6, "tag": "crew", "stay": true, "spread": 7.0}]],
			"steps": [
				{"do": "wait", "secs": 12.0, "goal": "Get ready. When General Capois goes, everybody goes", "say": [[CECILE, "You don't have to be in front, Polonais. It's our war."], [KUBA, "We know. We'd still like to be somewhere near the front."]]},
				{"do": "clear", "tag": "line", "max": 240.0, "goal": "Take the barricade on the road", "mark": Vector2(300, -24), "call": "_together", "pay": [15, "The road is open"]},
				{"do": "points", "max": 420.0, "goal": "Take the trenches on both sides of the road", "points": [[Vector2(330, -60), "The upper trench", {"french": 2}], [Vector2(332, -8), "The lower trench", {"french": 2}]], "call": "_together"},
				{"do": "clear", "tag": "crew", "max": 260.0, "goal": "Up the ridge, to the guns!", "mark": GUNS[0], "shell": [3.6, 20.0, 32.0], "call": "_together",
					"say": [[CAPOIS, "Forward! Forward! ... That was only my horse. Forward!"], [KUBA, "They've shot his hat off now. He's still going. He's STILL going."]], "pay": [25, "The guns are quiet"],
					"after": [["A French drummer, on the wall", "Stop firing! Stop! ... The general sends his compliments to the officer who has just had his horse shot. Now you may go on."]]},
				{"do": "use", "goal": "Turn the guns round", "ours": [[GUNS[0], -1.4, 3.2, 0], [GUNS[1], -1.4, 3.2, 0]], "spots": [[GUNS[0] + Vector2(-2.2, 1.0), "F   Put your shoulder to the wheel", 4.0], [GUNS[1] + Vector2(-2.2, 1.0), "F   Put your shoulder to the wheel", 4.0]]},
				{"do": "hold", "at": Vector2(378, -48), "r": 32.0, "secs": 70.0, "goal": "Hold the ridge. The guns are yours now: F at one of them", "ours": [[GUNS[0], -1.4, 3.2, 1], [GUNS[1], -1.4, 3.2, 1]], "cannon": true, "call": "_together",
					"waves": [[4.0, {"french": 3}, Vector2(436, -80)], [38.0, {"french": 3}, Vector2(430, -20)]], "say": [[CECILE, "They want it back. They always want it back."]]},
				{"do": "boss", "kind": "frofficer", "at": Vector2(428, -60), "with": {"french": 3}, "who": MOREL, "mark": Vector2(412, -56), "goal": "Captain Morel, with the last of them", "call": "_together", "max": 260.0,
					"say": [[MOREL, "You! I know you! You're the one with the ropes!"]], "pay": [40, "It's over"], "after": [[KUBA, "He asked for terms. Me! He asked me! I told him he's got the wrong people. Ask her."]]},
				{"do": "wait", "secs": 12.0, "goal": "Sit down. Somebody's singing", "call": "_sing", "say": [[CECILE, "You could go home now, Polonais. ... No, I suppose they haven't given you one. Well. There's room."]]}]}]


static func LIST_() -> Array:
	return preload("res://scripts/arms.gd").LIST


## Your friends go where you're going
func _together() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	if _st["do"] == "use":
		to = _st["spots"][0][0]
	for id: int in fighters:
		if id in _up("ours") or fighters[id].kind == "capois":
			fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-6, 6), 0, to.y + randf_range(-6, 6))))


## The people you freed know the way: everybody goes up together
func _climb() -> void:
	_together()
	for id: int in _up("free"):
		fighters[id].post = paths.place(paths.nearest(Vector3(CAMP.x + randf_range(-7, 7), 0, CAMP.y + randf_range(-3, 10))))


## If you got them all loose without being seen, somebody notices now
func _raise_alarm() -> void:
	if not _raised_:
		_alarm({})
	_together()


func _sing() -> void:
	for i in 3:
		get_tree().create_timer(1.0 + i * 3.4, false, true).timeout.connect(func() -> void: _hear("cheer", Vector3(385, 40, -50)))
