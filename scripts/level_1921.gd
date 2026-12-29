extends "res://scripts/level_story.gd"
## Phase 6, 1921: the Third Silesian Uprising. Three stages: the points and the telephone at the station on the night it began; the armoured
## train; and over the water to Ostróg and the castle, which the real rising never took. Then the flag, and 11 November brought forward.

const WOJCIECH := "Wojciech, a miner from Rybnik"
const ROZALIA := "Rozalia, who knows the railway"
const STATION := Vector2(420, 215)
const TRAIN := [Vector2(489, 156), Vector2(446, 240)]          # Bruno's line, from its last wagon southwards (bruno.gd); the places on it, as you get at them from the platform:
const HATCH := Vector2(464.43, 197.52)
const CAB := Vector2(474.20, 178.44)
const LINK := Vector2(476.76, 173.44)
const FRONT := Vector2(471.52, 183.68)
const SIDE := Vector2(472.7, 178.0)
const HUT := Vector2(434.98, 174.93)          # the railway's telephone hut
const YARD := Vector2(60, -405)
const YARDS := [Vector2(545, 176), Vector2(520, 246), Vector2(548, 214)]          # over the tracks: open ground
const NESTS := [Vector2(150, -392), Vector2(132, -424)]


var phone_turn := 0.0                      # which way the telephone on the hut's wall faces (spotart.gd)


func _fill() -> void:
	NAME = "1921"
	AREA = Rect2(-140, -540, 700, 840)
	FOOD_HINT = "Rozalia's basket has bread and dripping"
	START_GOLD = 45
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 2, "kielbasa": 1}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"],
		"revolver": ["Nagant revolver", 45, "seven quick shots"], "axe": ["Miner's axe", 10, "doors, coal, helmets"], "hat": ["Miner's helmet", 15, "14% less harm"], "mail": ["Boiler plate under a coat", 60, "38% less harm"],
		"bread": ["Bread and dripping", 3, "+40 food, +22 health"], "kielbasa": ["Silesian sausage", 5, "+35 food, +30 health"], "kluski": ["Kluski śląskie", 6, "Silesian dumplings with a dimple for the gravy: +50 food, +40 health"], "beer": ["Racibórz beer", 4, "+10 food, and courage for a minute"], "aid": ["Field dressing", 10, "+80 health, no food"],
		"grenade": ["Dynamite from the mine", 8, "throw it (G), then get down: stops wheels too"], "fence": ["Barbed wire", 12, "3 m of wire on stakes (G): nobody walks through"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "kielbasa": [35.0, 30.0], "kluski": [50.0, 40.0], "beer": [10.0, 12.0], "aid": [0.0, 80.0]}
	TRAPS = ["grenade", "fence"]
	trap_pick = "grenade"
	SHOPS = {
		"basket": {"name": "Rozalia's basket", "at": Vector2(376, 196), "who": ["woman", 374.0, 198.5, 40.0], "say": "Bread on top. Dynamite underneath. Don't mix them up.", "goods": ["revolver", "axe", "hat", "mail", "grenade", "bread", "kluski", "aid"], "from": 1, "to": 2},
		"lorry": {"name": "The home-made armoured lorry", "at": Vector2(101, -176), "who": ["insurgent", 98.5, -175.0, 100.0], "say": "We call her Korfanty. She goes, mostly.", "goods": ["revolver", "grenade", "fence", "hat", "mail", "bread", "kluski", "beer", "aid"], "from": 3, "to": 3},
	}
	phone_turn = atan2(434.0 - HUT.x, 176.0 - HUT.y)
	PROPS = [["bruno", TRAIN[0], TRAIN[1]], ["phonehut", HUT, phone_turn], ["crates", Vector2(97, -179), 0.3], ["cart", Vector2(95, -172), 0.5, Color(0.24, 0.24, 0.24)],
		["sandbags", NESTS[0] + Vector2(-3, 3), NESTS[0] + Vector2(3, 5)], ["sandbags", NESTS[1] + Vector2(3, -4), NESTS[1] + Vector2(3, 4)]]
	FEAST = {"at": Vector2(60, -405), "title": "1921.  The castle is ours", "sub": "The flag, a brass band of eleven miners, and Silesian dumplings", "hour": "dusk"}
	ENDING = "The points, the train and the castle: %d of the Freikorps gave it up.\nIt took you %s."
	TRUE_ = "On the night of 2 May 1921 the miners and railwaymen of Upper Silesia rose for the third time, to join Poland. First they blew up the railway bridges, so that no troops could be sent. Wojciech Korfanty led them; the Germans had the Freikorps, and both sides had armoured trains. A Racibórz regiment of about 3,000 fought along the Oder, but the town itself stayed German, and Ostróg wasn't taken. The richest part of the coalfield did go to Poland in 1922. Racibórz came in 1945. Taking the castle in 1921 is the game."
	PLAY = [{},
		{"name": "The points", "sub": "Racibórz station, the night of 2 May 1921", "hour": "night", "home": Vector2(382, 190), "arms": ["wz29"],
			"cut": [{"from": V(300, 90, 60), "to": V(360, 45, 130), "look": V(450, 8, 200), "secs": 9.0, "title": "2 May 1921",
					"text": "In March, Upper Silesia voted on whether to be German or Polish. Nobody liked how the line was going to be drawn. Tonight, for the third time in three years, the miners have come up out of the ground with rifles."},
				{"from": V(520, 24, 120), "to": V(505, 14, 140), "look": V(470, 5, 190), "secs": 8.0, "title": "The armoured train",
					"text": "The Freikorps keep an armoured train in the station yard. The railwaymen call it Bruno. If the points are set wrong and the telephone's dead, Bruno isn't going anywhere."}],
			"watch": {"sight": 30.0, "after": 3.0, "wave": {"freikorps": 4}, "at": Vector2(425, 114), "say": [["A sentry", "Halt! Wer da? ... Alarm!"]]},
			"people": [["freikorps", Vector2(470, 175), {"calm": true, "walk": [Vector2(474, 170), Vector2(446, 222)]}], ["freikorps", Vector2(512, 170), {"calm": true, "walk": [Vector2(514, 160), Vector2(480, 226)]}],
				["freikorps", Vector2(424, 190), {"calm": true, "walk": [Vector2(428, 182), Vector2(398, 238)]}], ["insurgent", Vector2(380, 186), {"n": 2}]],
			"steps": [
				{"do": "wait", "secs": 9.0, "goal": "Listen to Rozalia", "say": [[ROZALIA, "My father threw those points for thirty years. Two levers on the line, one telephone in the hut. Do it quietly and we're home for breakfast."]]},
				{"do": "use", "goal": "Set the points against the train and cut the telephone. Keep behind the sentries", "max": 420.0,
					"spots": [[Vector2(518, 128), "F   Throw the points", 3.0], [Vector2(468, 246), "F   Throw the points", 3.0], [Vector2(434, 176), "F   Cut the telephone", 3.0]], "pay": [20, "Bruno is stuck"]},
				{"do": "go", "at": Vector2(382, 190), "r": 12.0, "max": 200.0, "goal": "Back to the others", "say": [[ROZALIA, "Now listen. ... There. That's the bridge at Olza. And that's the next one. Tonight there isn't a railway in Silesia."]], "call": "_bridges_go"},
				{"do": "fight", "min": 8.0, "max": 110.0, "goal": "Hold the station square", "wave": [[{"freikorps": 5}, Vector2(360, 100)], [{"freikorps": 3}, Vector2(425, 114)]], "pay": [15, "The square is ours"]},
				{"do": "points", "max": 420.0, "goal": "Two posts are left by the line. Take them", "points": [[Vector2(430, 150), "The signal box", {"freikorps": 3}], [Vector2(396, 262), "The goods yard", {"freikorps": 3}]]},
				{"do": "wait", "secs": 9.0, "goal": "Eat something. In the morning, the train"}]},
		{"name": "Bruno", "sub": "3 May, first light", "hour": "dawn", "home": Vector2(382, 190), "arms": ["wz29"], "drums": true,
			"cut": [{"from": V(420, 30, 250), "to": V(445, 16, 235), "look": V(475, 5, 185), "secs": 8.0, "title": "You can't beat it",
				"text": "Two big guns, forty men and steel plate as thick as your thumb. You can't beat it. But it has a crew, and a boiler, and a door."}],
			"people": [["insurgent", Vector2(386, 194), {"n": 4, "spread": 4.0}], ["freikorps", Vector2(478, 166), {"n": 3, "tag": "crew", "stay": true, "spread": 4.0}], ["freikorps", Vector2(452, 216), {"n": 3, "tag": "crew", "stay": true, "spread": 4.0}]],
			"roofs": [[0, Vector2(398, 200), "freikorps", 2, "roofs"]],
			"steps": [
				{"do": "clear", "tag": "roofs", "max": 220.0, "goal": "Marksmen on the roofs cover the square. Watch for the glint, and shoot first", "shell": [5.0, 30.0, 34.0], "say": [[WOJCIECH, "They're up on the roofs, and Bruno shelling us for his breakfast. Keep moving!"]]},
				{"do": "clear", "tag": "crew", "max": 240.0, "goal": "Clear the platform", "mark": SIDE, "shell": [6.0, 30.0, 34.0], "call": "_with_you", "pay": [15, "The platform is clear"]},
				{"do": "use", "goal": "Take the train: the guns, the boiler, the coupling", "home": Vector2(462, 184), "spots": [[HATCH, "F   Get the gunners out", 4.0], [CAB, "F   Open the boiler door", 4.0], [LINK, "F   Uncouple the wagons", 4.0]],
					"wave": [[{"freikorps": 4}, Vector2(360, 100)]]},
				{"do": "hold", "at": SIDE, "r": 40.0, "secs": 75.0, "goal": "They want it back, over the tracks. Climb into a turret (F) and let Bruno answer", "cannon": true, "mass": true,
					"ours": [[Vector2(487.50, 158.94), 1.2, 3.2, 1, 0], [Vector2(464.99, 202.91), 1.2, 3.2, 1, 1]], "waves": [[3.0, {"freikorps": 6}, YARDS[0]], [28.0, {"freikorps": 6}, YARDS[1]], [52.0, {"freikorps": 5}, YARDS[2]]], "call": "_with_you", "pay": [25, "Bruno works for us now"],
					"say": [[WOJCIECH, "They're coming over the goods yard! There's a gun at each end of this thing. Up you go!"]], "after": [[ROZALIA, "Father would be proud. He'd also say you've left the damper open."]]},
				{"do": "use", "goal": "Get Bruno ready to go: coal on the fire, and our flag", "spots": [[CAB, "F   Shovel coal into the fire", 6.0], [FRONT, "F   Raise our flag on the train", 4.0]]},
				{"do": "wait", "secs": 19.0, "goal": "Next stop, the river", "call": "_steam_away", "say": [[ROZALIA, "Stand clear! I've always wanted to say that."]]}]},
		{"name": "Over the water", "sub": "Ostróg and the castle", "hour": "day", "home": Vector2(107, -187), "arms": ["wz29", "wz28"], "drums": true,
			"cut": [{"from": V(90, 60, -150), "to": V(110, 30, -200), "look": V(110, 8, -400), "secs": 8.0, "title": "What they couldn't take",
				"text": "Three thousand Racibórz men fought along this river in 1921, and never got across. This time there's a train on our side."}],
			"people": [["insurgent", Vector2(108, -190), {"n": 6, "spread": 5.0}], ["freikorps", NESTS[0], {"n": 3, "hold": true, "tag": "nests", "spread": 2.0}], ["freikorps", NESTS[1], {"n": 3, "hold": true, "tag": "nests", "spread": 2.0}],
				["freikorps", Vector2(190, -330), {"n": 4, "stay": true, "tag": "bridge", "spread": 5.0}]],
			"steps": [
				{"do": "wait", "secs": 14.0, "goal": "Dynamite at the lorry. Then over the bridge", "mark": Vector2(101, -176), "give": ["wz28", "grenade"], "say": [[WOJCIECH, "My grandfather dug coal under this town and wasn't allowed to say good morning in his own language. Over the water, lads."]]},
				{"do": "clear", "tag": "bridge", "max": 220.0, "goal": "Take the bridge", "mark": Vector2(192, -320), "call": "_with_you"},
				{"do": "points", "max": 420.0, "goal": "Take the far bank, house by house", "points": [[Vector2(150, -386), "The ferry houses", {"freikorps": 3}], [Vector2(214, -392), "ul. Bosacka", {"freikorps": 3}]], "call": "_with_you"},
				{"do": "clear", "tag": "nests", "max": 260.0, "goal": "Two machine-gun nests in front of the castle. Never by the front door: go round, and use the dynamite", "mark": NESTS[0], "call": "_with_you", "pay": [20, "The nests are quiet"]},
				{"do": "boss", "kind": "armcar", "at": Vector2(240, -404), "with": {"freikorps": 4}, "max": 200.0, "goal": "Their armoured car, from ul. Bosacka! Dynamite!", "say": [[WOJCIECH, "Listen: an engine. Where's that dynamite?"]], "pay": [20, "It won't be going to Berlin"]},
				{"do": "use", "goal": "Up on the gatehouse with the flag", "spots": [[Vector2(108, -417), "F   Pull on the rope", 6.0]], "say": [["The Freikorps colonel", "You will find everything in order. There is an inventory. Except the brewery. I am only human."]]},
				{"do": "wait", "secs": 11.0, "goal": "There. White and red", "call": "_flag_up", "pay": [40, "The castle is ours"]}]}]


func _with_you() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	for id: int in fighters:
		if fighters[id].kind == "insurgent":
			fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-6, 6), 0, to.y + randf_range(-6, 6))))


## Far off, one railway bridge after another
func _bridges_go() -> void:
	for i in 4:
		get_tree().create_timer(2.0 + i * 1.7, false, true).timeout.connect(func() -> void: _hear("blast", Vector3(560 + i * 60, 10, 300)))


## Off it goes, on every computer
func _steam_away() -> void:
	_show({"train": 1})


## Bruno shells you as long as it's theirs: you hear it, and see which gun it was
func _shells(dt: float) -> void:
	var was := _shell_t
	super(dt)
	if _shell_t > was and int(view["stage"]) == 2 and not standing().is_empty():
		_hear("cannon", town.era.bruno.turret_at(randi() % 2))


func sound(nm: String, at: Vector3, db := 0.0) -> void:
	super(nm, at, db)
	if nm == "cannon" and (view.get("guns", []) as Array).is_empty() and town.era.bruno != null:
		town.era.bruno.fires(at, town.walker.global_position)


func _flag_up() -> void:
	_show({"flag": 1})


func _view_changed(was: Dictionary) -> void:
	super(was)
	if town.era.bruno != null:
		if int(view.get("stage", 0)) != int(was.get("stage", 0)) or int(view.get("tries", 0)) != int(was.get("tries", 0)):
			town.era.bruno.reset(int(view.get("stage", 1)))
		if int(view.get("train", 0)) == 1 and int(was.get("train", 0)) == 0:
			town.era.bruno.go()
	if int(view.get("flag", 0)) == 1 and int(was.get("flag", 0)) == 0:
		town.era.raise_flag()
