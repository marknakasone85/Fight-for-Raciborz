extends "res://scripts/level_story.gd"
## The second monster hunt (asked: "monster hunts all over the area": a moth man at the bridge on the canal, a sasquatch in the forest, bears, witches). October 2026, in peace, on the eastern map: the long
## bridge over the Ulga canal at night, the Obora forest at dusk, and the Widok hill at midnight (LEVEL-BEASTS.md). The moth man isn't killed, and nor is Bigfoot: one came to warn, the other was hungry.

const ELA := "Grandmother Ela"
const MIREK := "Mirek, who drives a lorry"
const OLEK := "Olek, the forest ranger"
const JAGA := "Baba Jaga"
const WEST := Vector2(-503.8, -1258.2)            # the long bridge, from end to end
const EAST := Vector2(-283.0, -1220.9)
const EDGE := Vector2(306, -1586)                 # where the path goes into the wood
const HIVES := Vector2(612, -1700)
const CLEARING := Vector2(462, -1868)
const HILL := Vector2(1752, 1664)
const POTS := [Vector2(1741, 1684), Vector2(1764, 1690), Vector2(1772, 1668)]
const HUT := Vector2(1782, 1700)

var _begged := false


static func _on(t: float, side: float) -> Vector2:          # a place on the bridge: how far along, and how far to the side
	var d := (EAST - WEST).normalized()
	return WEST.lerp(EAST, t) + Vector2(-d.y, d.x) * side


func _fill() -> void:
	NAME = "beasts"
	FOOD_HINT = "Grandmother Ela has some in her car"
	LOYAL = false                                        # (monsters aren't invaders)
	START_GOLD = 45
	FINDS = 7
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"bread": 1, "pierogi": 1}, "traps": {}}
	GOODS = {
		"pierogi": ["Pierogi", 6, "+45 food, +40 health"], "bread": ["Bread", 3, "+40 food, +22 health"], "tea": ["Tea from a thermos", 2, "+8 food, +15 health"], "aid": ["First-aid kit", 10, "+80 health, no food"],
		"vis100": ["VIS 100", 30, "the army's pistol"], "crossbow": ["Crossbow", 45, "slow, hard, and through scales"], "nadziak": ["Nadziak", 45, "the war hammer: through armour"],
		"hat": ["Miner's helmet", 20, "14% less harm"], "mail": ["Motorcycle jacket", 45, "38% less harm"],
		"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt and slow them"], "pitch": ["Petrol bottle", 10, "throw it (G): fire on the ground for ten seconds"],
	}
	FOOD = {"pierogi": [45.0, 40.0], "bread": [40.0, 22.0], "tea": [8.0, 15.0], "aid": [0.0, 80.0]}
	TRAPS = ["garlic", "pitch"]
	var all := ["pierogi", "bread", "tea", "aid", "vis100", "crossbow", "nadziak", "hat", "mail", "garlic", "pitch"]
	SHOPS = {
		"car1": {"name": "Grandmother Ela's car", "at": Vector2(-556, -1272), "who": ["woman", -558.0, -1274.5, 60.0], "say": "It's all in the boot. Take the jacket, it was my husband's. He never once fell off.", "goods": all, "from": 1, "to": 1},
		"car2": {"name": "Olek's jeep", "at": EDGE + Vector2(-6, 5), "who": ["today", EDGE.x - 8.0, EDGE.y + 6.5, 60.0], "say": "Everything in here is either for deer or for people who look for deer.", "goods": all, "from": 2, "to": 2},
		"car3": {"name": "Grandmother Ela's car", "at": Vector2(1712, 1634), "who": ["woman", 1709.5, 1632.0, 130.0], "say": "Eat first. Never go to a witches' supper hungry. You'd take something.", "goods": all, "from": 3, "to": 3},
	}
	PROPS = [["lamp", _on(0.16, 4.6)], ["lamp", _on(0.40, -4.6)], ["lamp", _on(0.62, 4.6)], ["lamp", _on(0.86, -4.6)],
		["print", Vector2(362, -1706), 0.5], ["print", Vector2(384, -1724), 0.8], ["print", Vector2(404, -1744), 0.3], ["hives", HIVES, 0.4], ["bench", CLEARING + Vector2(4, -3), 0.6], ["fire", CLEARING + Vector2(-6, 5)],
		["cauldron", POTS[0]], ["cauldron", POTS[1]], ["cauldron", POTS[2]], ["hut", HUT, -2.3], ["stones", HILL + Vector2(6, 16), 0.2], ["fire", HILL + Vector2(6, 16)]]
	FEAST = {"at": HILL + Vector2(-14, -8), "title": "The beasts of Racibórz", "sub": "Sunrise on the Widok hill, and breakfast for everybody", "hour": "dawn"}
	ENDING = "%d of them won't trouble anybody again. Two others only needed somebody to listen.\nIt took you %s."
	TRUE_ = "The moth man was seen round Point Pleasant in West Virginia in 1966 and 1967, until the Silver Bridge fell there on 15 December 1967 and 46 people died. The bridge fell because one bar of its chains had cracked. Bigfoot is an American too. The witches' meetings on a bald hill, and Baba Jaga in her mortar, are old Polish and Slavic stories. The bridge, the Obora forest and the Widok hill are real, and wolves really have come back to Silesia's big forests."
	var wood := Rect2(236, -1960, 420, 420)
	PLAY = [{},
		{"name": "The moth man", "sub": "The long bridge, after midnight", "hour": "night", "season": "autumn", "home": Vector2(-552, -1264), "area": Rect2(-650, -1350, 470, 230), "arms": ["hunting", "fireaxe", "szabla"],
			"cut": [{"from": V(-620, 60, -1180), "to": V(-520, 26, -1220), "look": V(-393, 8, -1240), "secs": 9.0, "title": "The long bridge",
					"text": "The canal takes the river's floods round the town, and a long bridge goes over it to Obora. Every night this week, drivers have seen two red lights above it. They don't belong to a car."},
				{"from": V(-420, 9, -1262), "to": V(-400, 14, -1256), "look": V(-380, 22, -1232), "secs": 7.0, "title": "Two red eyes",
					"text": "As tall as a man and half as tall again, says everybody who has stopped to look. Grey. With wings. Nobody has stopped twice."}],
			"steps": [
				{"do": "wait", "secs": 17.0, "goal": "Listen to Mirek", "say": [[MIREK, "Eyes like brake lights! I drove in America for six years, I know what that is. They had one in West Virginia. They've even got a statue of him!"],
					[ELA, "A moth, then. Good. My mother had moths. Somebody's turned the lamps off on that bridge. Go and turn them on, and he'll come to you."]]},
				{"do": "use", "goal": "Light the four lamps on the bridge", "max": 300.0,
					"spots": [[_on(0.16, 3.6), "F   Turn the lamp on", 1.2], [_on(0.40, -3.6), "F   Turn the lamp on", 1.2], [_on(0.62, 3.6), "F   Turn the lamp on", 1.2], [_on(0.86, -3.6), "F   Turn the lamp on", 1.2]],
					"wave": [[{"utopek": 3}, _on(0.95, 0.0)]], "horn": "splash", "say": [[ELA, "And mind the edges. When it's dark on the canal, the drowned come up to look at the road."]], "pay": [15, "There's light on the bridge"]},
				{"do": "boss", "kind": "mothman", "at": _on(0.55, 0.0), "hp": 760, "who": "The moth man", "max": 420.0, "home": _on(0.10, 0.0), "goal": "The moth man. When he goes round a lamp, shoot. When he dives, get out of the way",
					"say": [[MIREK, "THERE HE IS! ABOVE YOU! I'm staying in the lorry!"]], "pay": [40, "He's had enough"]},
				{"do": "wait", "secs": 19.0, "goal": "He's looking down at the bridge", "say": [[ELA, "Wait. Put that down. He's had a hundred chances to hurt somebody, and he's hurt nobody. What does he keep looking at?"],
					[MIREK, "In America ... he came before the bridge fell. Everybody said he brought it down. What if he was trying to TELL them?"]]},
				{"do": "use", "goal": "Find the loose bolts under the railing and tighten them, before the morning bus", "max": 240.0,
					"spots": [[_on(0.30, 3.8), "F   Tighten the bolts", 3.5], [_on(0.52, -3.8), "F   Tighten the bolts", 3.5], [_on(0.73, 3.8), "F   Tighten the bolts", 3.5]],
					"wave": [[{"utopek": 3}, _on(0.05, 0.0)]], "horn": "splash", "pay": [40, "Not one of them would have held till Christmas"], "after": [[MIREK, "The school bus goes over here at ten to seven. ... Forty-one children. My daughter's one of them."]]},
				{"do": "wait", "secs": 12.0, "goal": "Look up", "call": "_farewell", "say": [[ELA, "There he goes. Thank you! ... Well, somebody ought to say it to him."]]}]},
		{"name": "The forest", "sub": "Obora, the next evening", "hour": "dusk", "season": "autumn", "home": EDGE, "area": wood, "arms": ["hunting", "fireaxe", "szabla"],
			"cut": [{"from": V(180, 90, -1480), "to": V(250, 60, -1540), "look": V(420, 25, -1720), "secs": 8.0, "title": "The Obora forest",
					"text": "Oaks older than anybody's grandmother, ravines, ponds, and a hedge maze where children get lost on purpose. On Tuesday a picnic bench was found up a tree. A big tree."},
				{"from": V(352, 20, -1692), "to": V(358, 16, -1700), "look": V(362, 12, -1706), "secs": 6.0, "title": "Fifty-two centimetres", "text": "The ranger measured the footprint twice. Then he measured his own, to be sure the tape was right."}],
			"people": [["deer", EDGE + Vector2(14, -14), {"tag": "deer"}]],
			"steps": [
				{"do": "wait", "secs": 14.0, "goal": "Listen to Olek", "say": [[OLEK, "Wolves I understand. They've come back, and good. A bear I could understand, if he'd taken a wrong turn in the mountains. But this has toes. Five of them. And it's flat-footed."]]},
				{"do": "use", "goal": "Follow the footprints into the forest", "max": 260.0, "wave": [[{"wolf": 3}, Vector2(430, -1770)]], "horn": "howl",
					"spots": [[Vector2(362, -1706), "F   Look at the footprint", 1.5], [Vector2(384, -1724), "F   Look at the footprint", 1.5], [Vector2(404, -1744), "F   Look at the footprint", 1.5]], "pay": [15, "He's going uphill, and he's carrying something heavy"]},
				{"do": "clear", "tag": "pack", "mark": Vector2(436, -1776), "max": 240.0, "goal": "The pack is between you and the hill", "people": [["wolf", Vector2(436, -1776), {"n": 5, "tag": "pack", "stay": true, "spread": 7.0}]],
					"say": [[OLEK, "Get your back against an oak. They'll come from both sides: that's what they're good at."]], "pay": [20, "The way is clear"]},
				{"do": "boss", "kind": "bear", "at": HIVES + Vector2(-8, 4), "hp": 420, "who": "The bear", "max": 300.0, "home": Vector2(470, -1760), "mark": HIVES, "goal": "There's a bear at the beehives, and he's seen you",
					"say": [[OLEK, "Oh no. The hives. That's not him, that's an ordinary bear! Ordinary bears are WORSE!"]], "pay": [30, "The honey's safe, what's left of it"]},
				{"do": "go", "at": CLEARING, "r": 11.0, "max": 260.0, "goal": "Broken branches, all the way up to the clearing by the maze", "say": [[OLEK, "Look how high up they're broken. Two and a half metres. ... I'm going to stop looking up now."]]},
				{"do": "boss", "kind": "bigfoot", "at": CLEARING + Vector2(16, 12), "hp": 1000, "who": "Bigfoot", "max": 420.0, "home": Vector2(446, -1850), "goal": "BIGFOOT", "say": [[OLEK, "Mother of God. He's bigger than my jeep."]], "pay": [40, "He's sitting down"]},
				{"do": "use", "goal": "He's holding his stomach. Give him the pot of pierogi", "max": 120.0, "call": "_hungry", "spots": [[CLEARING + Vector2(4, -1), "F   Put the pot of pierogi down", 2.5]],
					"say": [[OLEK, "Wait, wait! Don't shoot! Listen to that. That isn't growling. That's his STOMACH."]]},
				{"do": "wait", "secs": 19.0, "goal": "Let him eat", "say": [[OLEK, "Forty pierogi. With the pot. ... He's licking the lid."], [OLEK, "He can stay. I'll put him down as a large deer."]]}]},
		{"name": "The bald hill", "sub": "The Widok hill, midnight", "hour": "night", "season": "autumn", "home": Vector2(1718, 1638), "area": Rect2(1620, 1540, 240, 240), "arms": ["hunting", "fireaxe", "szabla"], "drums": true,
			"cut": [{"from": V(1660, 100, 1560), "to": V(1700, 84, 1610), "look": V(1762, 62, 1682), "secs": 9.0, "title": "The Widok hill",
					"text": "From up here you can see all of Racibórz. That's why people come by day. By night, once a year, others come, and they don't come for the view."},
				{"from": V(1764, 74, 1672), "to": V(1770, 72, 1680), "look": V(1782, 68, 1700), "secs": 7.0, "title": "The hut", "text": "It wasn't here yesterday. It's standing on two legs, and every so often it changes foot."}],
			"steps": [
				{"do": "wait", "secs": 15.0, "goal": "Listen to Grandmother Ela", "say": [[ELA, "Three pots. As long as they boil, there'll be milk gone sour from here to Rybnik, and worse. Tip them over. They'll be cross. Shoot them off their brooms, dear, they bounce."]]},
				{"do": "use", "goal": "Tip over the three pots", "max": 300.0, "wave": [[{"witch": 2}, HILL + Vector2(20, 26)]], "horn": "cackle",
					"spots": [[POTS[0] + Vector2(-2.4, -1.6), "F   Tip the pot over", 2.5], [POTS[1] + Vector2(-2.4, -1.6), "F   Tip the pot over", 2.5], [POTS[2] + Vector2(-2.4, -1.6), "F   Tip the pot over", 2.5]], "pay": [25, "Three pots, all over the grass"]},
				{"do": "fight", "left": 0, "min": 4.0, "max": 150.0, "goal": "Shoot the witches off their brooms"},
				{"do": "boss", "kind": "babajaga", "at": HUT + Vector2(-8, -6), "hp": 850, "with": {"witch": 2}, "who": JAGA, "max": 420.0, "home": Vector2(1730, 1650), "goal": "Baba Jaga, in her mortar",
					"say": [[JAGA, "WHO spilt my SOUP?"], [ELA, "That's her. Don't let her get you with the pestle. And whatever she offers you, say you've eaten."]], "pay": [60, "Baba Jaga's gone, and she's left her spoon"]},
				{"do": "fight", "left": 0, "min": 2.0, "max": 90.0, "goal": "The last of them"},
				{"do": "wait", "secs": 12.0, "goal": "Sit down. It's getting light", "hour": "dawn", "say": [[ELA, "Is that everybody? ... Good. Now help me carry this pot to the car."]]}]}]


# ------------------------------------------------------------------ what only this level does
func _spot_done(q: Array) -> void:
	var said: String = q[2]
	if said.contains("lamp"):                            # it stays lit, on every computer (_view_changed)
		_show({"lit": view.get("lit", []) + [int(q[0])]})
	elif said.contains("footprint"):
		_everyone(OLEK, ["Fifty-two centimetres. I'd need a bigger form.", "Deeper here. He's stopped, and turned round. He knows we're behind him.", "And here he's stood on one leg to get something out of his toes."][int(q[0]) % 3])
	elif said.contains("over"):
		_hear("splash", Vector3(q[1].x, town.floor_at(q[1].x, q[1].y) + 1.0, q[1].y))
		_wave({"witch": 1}, HILL + Vector2(22, 24), 5.0)
	super(q)


func _stage_start(s: int) -> void:
	super(s)
	_begged = false
	_show({"lit": []})


func _view_changed(was: Dictionary) -> void:
	super(was)
	if view.get("lit", []) != was.get("lit", []) and town.era.has_method("light"):
		for i in town.era.lamps.size():
			var on: bool = i in view.get("lit", []) or float(i) in view.get("lit", [])
			if on != (i in was.get("lit", []) or float(i) in was.get("lit", [])):
				town.era.light(i, on)


## A lit lamp calls him, for seven seconds out of seventeen
func lure(f: Fighter) -> Vector3:
	if f.kind != "mothman" or fmod(_t, 17.0) > 7.0:
		return Vector3.INF
	var best := Vector3.INF
	var near := 1e9
	var to: Vector3 = place_of(f.target) if f.target != 0 else f.global_position
	for i: Variant in view.get("lit", []):
		var p: Vector3 = town.era.lamps[int(i)][0]
		if p.distance_to(to) < near:
			near = p.distance_to(to)
			best = p
	return best


func _story(dt: float) -> void:
	if _st.get("do", "") == "boss" and fighters.has(_boss) and not fighters[_boss].down and not _begged:          # these two give up before it's too late
		var f: Fighter = fighters[_boss]
		if f.kind in ["mothman", "bigfoot"] and f.hp < float(_st["hp"]) * 0.24:
			_begged = true
			var at := f.global_position
			var turn := f.yaw
			var was: String = f.kind
			drop(f.id)
			var g := _spawn("bigfriend" if was == "bigfoot" else "mothgone", Vector2(at.x, at.z), 0.1)
			g.global_position = at if was == "mothman" else g.global_position
			g.yaw = turn
			g.post = g.global_position
			if was == "mothman":                          # up to the top of the nearest lamp, and there he sits
				g.post = Vector3(at.x, 0, at.z) + Vector3(300, 0, 160)
			_hear("growl" if was == "bigfoot" else "flutter", at)
	super(dt)


func _hungry() -> void:
	for id: int in fighters:
		if fighters[id].kind == "bigfriend":
			fighters[id].post = paths.place(paths.nearest(Vector3(CLEARING.x + 6.5, 0, CLEARING.y + 1.5)))


## He comes over once more, very high
func _farewell() -> void:
	var a := _on(-0.3, 30.0)
	var g := _spawn("mothgone", _on(0.02, 0.0), 0.5)
	g.global_position = Vector3(a.x, town.height(a.x, a.y) + 16.0, a.y)
	g.post = Vector3(EAST.x + 160.0, 0, EAST.y - 60.0)
	_hear("flutter", g.global_position)
