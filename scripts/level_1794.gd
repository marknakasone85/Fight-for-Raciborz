extends "res://scripts/level_story.gd"
## Phase 4, 1794: the partitions. Poland is being cut up by its neighbours, and Kościuszko has called the peasants to arms. In the game the
## Tsarina's grenadiers and the King of Prussia's men have split Racibórz between them with a wall across the Rynek. Three stages in the walled
## town: past the patrols with the call to rise, the forge where scythes are set straight, and the guns on the Rynek. Then (asked) over the bridge for two more guns,
## and you fire all of them yourself at whoever comes up the other bank (battery.gd). Then Dożynki.

const FORGE := Vector2(-24.6, 28)
const BARTEK := "Bartek the reaper"
const TERESA := "Teresa, who prints things"
const GUNS := [Vector2(14, 6), Vector2(20, 16)]
const BANK := [Vector2(230, -363), Vector2(247, -364)]          # the rise on the castle's side, over the bridge and the whole of the other bank
const SOUTH := 3.12


func _fill() -> void:
	NAME = "1794"
	FOOD_HINT = "Teresa's sister sells bread at the well"
	START_GOLD = 40
	START_KIT = {"arms": [2], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
	GOODS = {
		"pistol": ["Flintlock pistol", 50, "one heavy shot, then a long wait"], "musket": ["Flintlock musket", 60, "the farthest and hardest; very slow"],
		"hat": ["Four-cornered cap with iron inside", 20, "14% less harm"], "mail": ["Sheepskin over a breastplate", 70, "38% less harm"],
		"bread": ["Rye bread", 3, "+40 food, +22 health"], "pierogi": ["Potato pierogi", 6, "potatoes have come at last: +45 food, +40 health"], "apple": ["Apples", 3, "+20 food, +15 health"],
		"honey": ["Honey", 8, "+15 food, +60 health"], "herbs": ["Healer's herbs", 10, "+80 health, no food"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"], "pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"bread": [40.0, 22.0], "pierogi": [45.0, 40.0], "apple": [20.0, 15.0], "honey": [15.0, 60.0], "herbs": [0.0, 80.0]}
	TRAPS = ["garlic", "fence", "pitch"]
	SHOPS = {
		"well": {"name": "Teresa's sister, with a basket", "at": Vector2(-22, 206), "who": ["woman", -19.0, 207.0, 250.0], "say": "Keep your voice down. The tall ones are Prussians, the green ones are the Tsarina's.", "goods": ["bread", "pierogi", "apple", "honey", "herbs"], "from": 1, "to": 1},
		"forge": {"name": "The forge, ul. Długa", "at": FORGE, "who": ["smith", -28.6, 28.0, 90.0], "say": "Ploughs in front, muskets under the coal.", "goods": ["pistol", "musket", "hat", "mail", "garlic", "fence", "pitch", "bread", "herbs"], "from": 2, "to": 3},
		"boat": {"name": "Teresa's sister, by the river", "at": Vector2(168, -222), "who": ["woman", 166.0, -220.0, 215.0], "say": "Bread, honey, and whatever the smith gave me. Then I'm going to stand behind something.", "goods": ["bread", "pierogi", "honey", "herbs", "musket", "mail", "garlic", "fence", "pitch"], "from": 4, "to": 4},
	}
	PROPS = [["heap", Vector2(-40, 22), 1.5, 7.0], ["sacks", Vector2(-18, 40)], ["cart", Vector2(-14, 46), 0.6, Color(0.70, 0.60, 0.30)]]
	FEAST = {"at": Vector2(4, 32), "title": "1794.  The harvest is ours", "sub": "Dożynki: the wreath of wheat goes through the hole in the wall", "hour": "dusk"}
	ENDING = "The call to rise, the forge, the guns on the Rynek and the two across the river: %d grenadiers and Prussians gave the town back.\nIt took you %s."
	TRUE_ = "Between 1772 and 1795 Poland was divided three times by its neighbours, Russia and Prussia every time and Austria twice, until nothing was left of it for 123 years. In 1794 Tadeusz Kościuszko, who had fought for America's freedom, called everybody to rise, peasants too. At Racławice scythemen with their blades set straight ran at the Russian guns and took them; Bartosz Głowacki put out a cannon's fuse with his cap. Racibórz had been Prussian since 1742. Dożynki, with its wreath of corn, is still held every autumn."
	var prus: Array = [Vector2(-60, 40), Vector2(-24, 62), Vector2(8, 58)]
	var russ: Array = [Vector2(36, 10), Vector2(18, -30), Vector2(6, -14)]
	PLAY = [{},
		{"name": "Papers, please", "sub": "Racibórz, September 1794", "hour": "day", "home": Vector2(-26, 214),
			"cut": [{"from": V(-140, 110, 240), "to": V(-60, 60, 120), "look": V(5, 12, 15), "secs": 9.0, "title": "Cut in two",
					"text": "The neighbours have been sharing out Poland for twenty years, a piece at a time. Now the King of Prussia's soldiers hold one side of the Rynek and the Tsarina's grenadiers the other, and there's a fine for speaking Polish out loud."},
				{"from": V(-70, 26, 200), "to": V(-45, 14, 190), "look": V(-24, 6, 212), "secs": 8.0, "title": "Kościuszko's call",
					"text": "But in Kraków a man in a peasant's coat has called the whole nation to rise. The paper is wet from the press. Somebody has to carry it through the town."}],
			"watch": {"sight": 32.0, "after": 3.5, "wave": {"prussian": 2, "grenadier": 1}, "at": Vector2(-60, 60), "say": [["A Prussian sergeant", "Halt! Papers! ... He's running! Fire!"]]},
			"people": [["prussian", prus[0], {"calm": true, "walk": prus, "tag": "patrol"}], ["prussian", prus[2], {"calm": true, "walk": [prus[2], prus[1], prus[0]], "tag": "patrol"}],
				["prussian", Vector2(-20, 128), {"calm": true, "walk": [Vector2(-20, 128), Vector2(-14, 96)], "tag": "patrol"}],
				["grenadier", russ[0], {"calm": true, "walk": russ, "tag": "patrol"}], ["grenadier", russ[1], {"calm": true, "walk": [russ[1], russ[2], russ[0]], "tag": "patrol"}],
				["man", Vector2(0, 26), {"n": 4, "spread": 12.0}], ["woman", Vector2(0, 26), {"n": 4, "spread": 12.0}]],
			"steps": [
				{"do": "wait", "secs": 9.0, "goal": "Listen to Teresa", "say": [[TERESA, "Four copies. One for the bakers, one for the brewers, one for the smith, one for the priest. Walk, don't run. And stay out from under their noses."]]},
				{"do": "use", "goal": "Leave the call to rise in four places. Keep behind the patrols: they see what's in front of them", "max": 420.0,
					"spots": [[Vector2(-34, 96), "F   Slip it under the baker's door", 2.0], [Vector2(-48, -6), "F   Slip it into the brewer's barrel", 2.0], [Vector2(34, 2), "F   Slip it into the priest's hand", 2.0], [FORGE, "F   Give it to the smith", 2.0]],
					"pay": [25, "The whole town has read it"], "after": [["The smith", "\"Every man with a scythe.\" ... Well. I've got eleven scythes, and a hammer."]]},
				{"do": "wait", "secs": 9.0, "goal": "Into the forge, before they count heads", "mark": FORGE}]},
		{"name": "The forge", "sub": "That night", "hour": "night", "ease": 0.85, "home": Vector2(-20, 34), "arms": ["szabla", "kosa"],
			"cut": [{"from": V(-4, 30, 62), "to": V(-10, 23, 48), "look": V(-25, 12, 28), "secs": 8.0, "title": "The scythe",
				"text": "A scythe is for barley. But take the blade off, turn it, and fix it straight on the end of the pole, and a farmer can reach further than a bayonet."}],
			"people": [["kosynier", Vector2(-18, 30)], ["kosynier", Vector2(-20, 24)], ["man", Vector2(-24, 34), {"n": 3, "spread": 3.0}]],
			"steps": [
				{"do": "use", "goal": "Set the scythes straight at the forge", "spots": [[Vector2(-22.5, 25), "F   Hold the blade in the fire", 5.0], [Vector2(-22, 31), "F   Hammer it straight", 5.0]],
					"say": [["The smith", "Hold it there. Now turn it. My grandfather made ploughs out of swords. Somebody's always got to be going the other way."]]},
				{"do": "hold", "at": FORGE, "r": 26.0, "secs": 85.0, "goal": "Hold the forge while the rest are made",
					"waves": [[6.0, {"prussian": 3}, Vector2(-82, -34)], [34.0, {"grenadier": 3}, Vector2(40, 30)], [60.0, {"prussian": 2, "grenadier": 1}, Vector2(-12, 100)]],
					"say": [[BARTEK, "They've heard the hammer. When they fire, count to one and run at them. They can't load faster than you can run."]], "pay": [15, "Eleven scythes"]},
				{"do": "clear", "tag": "store", "max": 200.0, "goal": "Take back the corn: the sheds by the east gate", "mark": Vector2(120, -6),
					"people": [["prussian", Vector2(120, -8), {"n": 3, "tag": "store", "stay": true, "spread": 5.0}], ["grenadier", Vector2(134, -6), {"n": 1, "tag": "store", "stay": true}], ["kosynier", Vector2(-10, 22), {"n": 4}]],
					"call": "_follow", "say": [[BARTEK, "They've locked up the whole harvest. Our harvest. I cut that barley myself."]], "pay": [20, "The corn is back"]},
				{"do": "points", "max": 420.0, "goal": "Now the east gate, so that nobody else walks in", "points": [[Vector2(96, -8), "The east gate", {"prussian": 3}]], "counter": [[2.0, {"prussian": 4}, Vector2(-60, -22)]], "stand": 35.0},
				{"do": "wait", "secs": 10.0, "goal": "Eat something. In the morning, the guns", "say": [[TERESA, "They've put two cannon on the Rynek, pointing at the church. They think we'll stay indoors."]]}]},
		{"name": "The guns on the Rynek", "sub": "Morning", "hour": "dawn", "ease": 0.82, "home": Vector2(-22, 60), "arms": ["szabla", "kosa"], "drums": true,
			"cut": [{"from": V(-50, 40, 90), "to": V(-30, 20, 60), "look": V(14, 6, 10), "secs": 8.0, "title": "Two bronze cannon",
				"text": "At Racławice in the spring, men with scythes ran straight at the Russian guns, and one of them put out the fuse with his cap. Everybody here has heard the story. Nobody here has tried it."}],
			"people": [["kosynier", Vector2(-22, 56), {"n": 5, "spread": 4.0}], ["fieldgun", GUNS[0], {"stay": true}], ["fieldgun", GUNS[1], {"stay": true}],
				["grenadier", Vector2(16, 2), {"n": 4, "tag": "crew", "stay": true, "spread": 3.0}], ["prussian", Vector2(26, 18), {"n": 3, "tag": "crew", "stay": true, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 8.0, "goal": "Get ready to run", "say": [[BARTEK, "When I take my cap off, run. Don't stop, don't look at the hole in the end of it. Run."]]},
				{"do": "clear", "tag": "crew", "max": 220.0, "goal": "Run at the guns!", "mark": GUNS[0], "shell": [3.6, 20.0, 34.0], "call": "_follow", "pay": [20, "The guns are ours"],
					"after": [[BARTEK, "Out! It went out! With my cap! ... My mother made that cap."]]},
				{"do": "use", "goal": "Turn the guns round", "ours": [[GUNS[0], 0.0, 3.2, 0], [GUNS[1], 0.0, 3.2, 0]], "spots": [[GUNS[0] + Vector2(-1.6, 0.6), "F   Put your shoulder to the wheel", 4.0], [GUNS[1] + Vector2(-1.6, 0.6), "F   Put your shoulder to the wheel", 4.0]]},
				{"do": "hold", "at": Vector2(12, 14), "r": 34.0, "secs": 95.0, "goal": "Hold the Rynek. The guns are yours now: F at one of them", "ours": [[GUNS[0], -1.4, 3.2, 1], [GUNS[1], 1.6, 3.2, 1]], "cannon": true, "call": "_our_guns",
					"waves": [[4.0, {"grenadier": 4}, Vector2(104, -4)], [34.0, {"prussian": 3}, Vector2(-82, -34)], [66.0, {"grenadier": 2, "prussian": 2}, Vector2(-12, 112)]],
					"say": [[TERESA, "Here they all come. Together! They haven't agreed on anything in years."]]},
				{"do": "points", "max": 420.0, "goal": "Two of their posts are left. Take them", "points": [[Vector2(14, -34), "St James's", {"prussian": 3}], [Vector2(-58, -24), "The west gate", {"grenadier": 2}]]},
				{"do": "fight", "left": 1, "min": 3.0, "max": 90.0, "goal": "Finish it", "pay": [40, "The Rynek is ours"]},
				{"do": "wait", "secs": 9.0, "goal": "Eat something. There are two more guns across the river", "say": [[TERESA, "They've two more over there, on the castle's bank. And there's a whole column coming up the road to help them."]]}]},
		{"name": "Across the river", "sub": "The same afternoon", "hour": "day", "ease": 0.85, "home": Vector2(176, -226), "arms": ["szabla", "kosa"], "drums": true,
			"cut": [{"from": V(120, 34, -190), "to": V(168, 22, -236), "look": V(206, 6, -320), "secs": 8.0, "title": "The bridge to the castle",
					"text": "On the far bank two more cannon look down on the only bridge. Whoever has them has the river. Bartek has counted his men twice. It's the same number both times."},
				{"from": V(214, 13, -384), "to": V(262, 12, -380), "look": V(238, 4, -270), "secs": 8.0, "title": "From up here you can see all of it",
					"text": "The bridge, the road, the whole of the other bank. They put the guns in the right place. It would be a shame not to use them."}],
			"people": [["kosynier", Vector2(172, -230), {"n": 7, "spread": 4.0, "tag": "ours"}], ["fieldgun", BANK[0], {"stay": true}], ["fieldgun", BANK[1], {"stay": true}],
				["grenadier", Vector2(210, -350), {"n": 3, "tag": "bridge", "stay": true, "spread": 3.0}],
				["grenadier", BANK[0] + Vector2(2, -3), {"n": 3, "tag": "crew", "stay": true, "spread": 3.0}], ["prussian", BANK[1] + Vector2(2, -3), {"n": 3, "tag": "crew", "stay": true, "spread": 3.0}]],
			"steps": [
				{"do": "wait", "secs": 8.0, "goal": "Get your men together", "mark": Vector2(196, -262), "say": [[BARTEK, "I've got one cap left, and there are two of them. So: over the bridge fast, and don't stop on the planks."]]},
				{"do": "clear", "tag": "bridge", "max": 240.0, "goal": "Lead the men across the river", "mark": Vector2(210, -350), "shell": [4.2, 24.0, 30.0], "call": "_follow", "pay": [15, "Everybody's over"]},
				{"do": "clear", "tag": "crew", "max": 240.0, "goal": "Take the two cannon on the bank", "home": Vector2(206, -352), "mark": BANK[0], "shell": [4.6, 24.0, 28.0], "call": "_follow", "pay": [20, "Four guns"],
					"after": [[BARTEK, "Left one out, right one out. And I've still got my cap."]]},
				{"do": "use", "goal": "Turn the guns round", "home": Vector2(226, -374), "ours": [[BANK[0], SOUTH, 1.25, 0], [BANK[1], SOUTH, 1.25, 0]], "spots": [[BANK[0] + Vector2(-1.8, -0.8), "F   Put your shoulder to the wheel", 4.0], [BANK[1] + Vector2(1.8, -0.8), "F   Put your shoulder to the wheel", 4.0]],
					"say": [[TERESA, "There they are, on the other side! The whole column! And they think those guns are still theirs."]]},
				{"do": "hold", "at": Vector2(238, -364), "r": 26.0, "secs": 100.0, "goal": "Fire across the river: F at a cannon. Ball for far off, grapeshot for the bridge", "cannon": true, "mass": true, "call": "_behind_guns",
					"ours": [[BANK[0], SOUTH, 1.25, 1], [BANK[1], SOUTH, 1.25, 1]],
					"waves": [[2.0, {"prussian": 7, "grenadier": 3}, Vector2(236, -240)], [34.0, {"grenadier": 7, "prussian": 3}, Vector2(176, -240)], [68.0, {"prussian": 6, "grenadier": 5}, Vector2(266, -240)]],
					"say": [[BARTEK, "Point it where they are, not where you'd like them to be. Ball for over there. If they get onto the bridge, give them the grape."]], "pay": [25, "Nobody got across"]},
				{"do": "fight", "left": 1, "min": 3.0, "max": 120.0, "goal": "Finish it", "cannon": true, "mass": true, "at": Vector2(238, -364), "r": 60.0, "pay": [40, "The town is one town"],
					"after": [["The Prussian colonel", "This wasn't in the treaty."], [BARTEK, "It was in ours."]]},
				{"do": "wait", "secs": 9.0, "goal": "Back to the Rynek. Somebody's bringing the wreath"}]}]


## The scythemen go where you go
func _follow() -> void:
	var to: Vector2 = _st.get("mark", _st.get("at", _home_at))
	for id: int in fighters:
		if fighters[id].kind == "kosynier":
			fighters[id].post = paths.place(paths.nearest(Vector3(to.x + randf_range(-5, 5), 0, to.y + randf_range(-5, 5))))


## Out of the way of the guns, and ready for whoever gets over the bridge
func _behind_guns() -> void:
	for i in _up("ours").size():
		var f: Fighter = fighters[_up("ours")[i]]
		f.post = paths.place(paths.nearest(Vector3(203.0 + 2.3 * i, 0, -351.0 - 1.4 * (i % 2))))


## The captured guns on the Rynek fire by themselves every few seconds, where most of them are, unless one of you does it
func _our_guns() -> void:
	_follow()
	var go := _tries
	for i in 7:
		get_tree().create_timer(9.0 + i * 12.0, false, true).timeout.connect(func() -> void:
			if _tries != go or view["party"] or battery.ms() * 0.001 - battery.last < 14.0 or battery.at >= 0:
				return
			for id: int in fighters:
				var f: Fighter = fighters[id]
				if f.d["side"] == 1 and not f.down and f.global_position.distance_to(Vector3(GUNS[0].x, f.global_position.y, GUNS[0].y)) > 24.0:
					var ours := false                  # (not on top of our own)
					for k in standing():
						ours = ours or place_of(k).distance_to(f.global_position) < 11.0
					for o: int in fighters:
						ours = ours or (fighters[o].d["side"] == 0 and fighters[o].global_position.distance_to(f.global_position) < 7.0)
					if ours:
						continue
					_hear("blast", Vector3(GUNS[0].x, 12, GUNS[0].y))
					var at := f.global_position
					get_tree().create_timer(0.35, false, true).timeout.connect(func() -> void: boom(at, 90.0, 6.0))
					return)
