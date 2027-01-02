extends RefCounted
## The scouts' report (asked: to know before a fight what's coming, armoured cars above all, and which weapon stops it). level_hud.gd shows it as a stage begins, pages.gd on the mission page (Tab).
## of(level, stage) -> [[name, how many, roughly, [[what stops it, where you get it], ...], a word of advice], ...], the dangerous ones first. Worked out on every computer for itself.
## A level told with level_story.gd is read out of its own list; the others are counted here by hand. Not where it doesn't belong (Volhynia, 1981, 1983) or would spoil it (the monsters).
const Marks := preload("res://scripts/marks.gd")
const NONE := ["1943", "1981", "1983", "hunt", "beasts", "brewery", "dragon", "teams", "ages"]
const BY_HAND := {
	"fall": {2: {"scout": 1, "soldier": 10}, 3: {"scout": 1, "soldier": 12}, 4: {"scout": 1, "soldier": 20}},
	"allotment": {1: {"scout": 1, "soldier": 2}, 2: {"soldier": 8}},
	"pocket": {1: {"scout": 1, "robot": 11, "drone": 17, "soldier": 60}, 2: {"scout": 1, "robot": 4, "drone": 7, "soldier": 9}, 3: {"scout": 4, "robot": 12, "drone": 17, "soldier": 80}, 4: {"scout": 1, "robot": 16, "drone": 11, "soldier": 38}},
	"1241": {1: {"heavy": 1, "rider": 4, "archer": 2, "raider": 10}, 2: {"heavy": 1, "rider": 2, "archer": 2, "raider": 8}, 3: {"ram": 1, "heavy": 3, "rider": 2, "archer": 7, "raider": 16}, 4: {"heavy": 2, "archer": 2, "raider": 3}},
	"1648": {1: {"tatar": 9, "musketeer": 2, "cossack": 6}, 2: {"tatar": 2, "musketeer": 4, "cossack": 10}, 3: {"ataman": 1, "tatar": 5, "musketeer": 4, "cossack": 16}},
}
## What stops them: weapons and things to throw, the best first, and a word of advice. The first ones here come first in the report.
const STOPS := {
	"tank": [["ur", "grenade", "komar"], "Everything else bounces off."],
	"armcar": [["ur", "grenade", "komar", "wz29"], "Most guns bounce off."],
	"scout": [["komar", "grenade", "ukm", "hunting"], "Most guns bounce off."],
	"robot": [["komar", "ukm", "hunting"], "Aim for its head."],
	"fieldgun": [[], "Go for the men round it, not the gun."],
	"ram": [[], "Shoot the men who push it."],
	"roofs": [[], "When you see a glint up there, move."],
	"kingpin": [["carbine", "mp5"], "He wears a vest: aim for the head."],
	"ataman": [["musket", "nadziak"], "He wears armour: a blade glances off."],
	"pasha": [["musket", "nadziak", "koncerz"], "He wears armour: a blade glances off."],
	"heavy": [["mace", "crossbow"], "In iron from head to foot: a blade glances off."],
	"drone": [["grot", "ukm"], "Fast guns are best against it."],
	"rider": [["spear", "bow"], ""], "tatar": [["musket", "hornbow"], ""], "sipahi": [["musket", "hornbow"], ""],
}


static func _count(into: Dictionary, who: Variant) -> void:
	if typeof(who) == TYPE_DICTIONARY:
		for k: String in who:
			into[k] = int(into.get(k, 0)) + int(who[k])


## {kind: how many}
static func foes(lv: Node, s: int) -> Dictionary:
	if lv.NAME in NONE:
		return {}
	if BY_HAND.has(lv.NAME):
		return BY_HAND[lv.NAME].get(s, {})
	var out := {}
	if not "PLAY" in lv or s < 1 or s >= lv.PLAY.size():
		return out
	var st: Dictionary = lv.PLAY[s]
	var people: Array = st.get("people", []).duplicate()
	for q: Array in st.get("roofs", []):
		out["roofs"] = int(out.get("roofs", 0)) + int(q[3])
	for t: Dictionary in st.get("steps", []):
		people.append_array(t.get("people", []))
		for w: Array in t.get("wave", []):
			_count(out, w[0])
		for w: Array in t.get("waves", []) + t.get("counter", []):
			_count(out, w[1])
		for p: Array in t.get("points", []):
			_count(out, p[2] if p.size() > 2 else {})
		_count(out, t.get("with", {}))
		if t.get("do", "") == "boss":
			_count(out, {str(t["kind"]): 1})
	for p: Array in people:
		_count(out, {str(p[0]): int(p[2].get("n", 1)) if p.size() > 2 and typeof(p[2]) == TYPE_DICTIONARY else 1})
	for k: String in out.keys():
		if k != "roofs" and int(lv.Fighter.KINDS.get(k, {"side": 0})["side"]) != 1:
			out.erase(k)
	return out


## Of the things that stop somebody, those you have or can get in this stage: [[name, "" (you have it) or where]]
static func stops(lv: Node, kind: String, s: int) -> Array:
	var out: Array = []
	for id: String in STOPS.get(kind, [[]])[0]:
		var i: int = lv._index(id)
		if i >= 0 and (lv.kit.get("arms", []) as Array).has(i) or i < 0 and int((lv.kit.get("traps", {}) as Dictionary).get(id, 0)) > 0:
			out.append([_name(lv, id), ""])
			continue
		var where := ""
		for k: String in lv.SHOPS:
			var h: Dictionary = lv.SHOPS[k]
			if where == "" and id in h["goods"] and s >= int(h["from"]) and s <= int(h["to"]):
				where = h["name"]
		if where == "" and "PLAY" in lv and s >= 1 and s < lv.PLAY.size():
			for t: Dictionary in lv.PLAY[s].get("steps", []):
				if id in t.get("give", []):
					where = "you'll be given it"
		if where != "":
			out.append([_name(lv, id), where])
	return out


static func _name(lv: Node, id: String) -> String:
	return str(lv.Arms.LIST[lv._index(id)]["name"]) if lv._index(id) >= 0 else str(lv.GOODS[id][0] if lv.GOODS.has(id) else id)


static func of(lv: Node, s: int) -> Array:
	var f := foes(lv, s)
	var keys: Array = STOPS.keys().filter(func(k: String) -> bool: return f.has(k))
	var rest: Array = f.keys().filter(func(k: String) -> bool: return not STOPS.has(k))
	rest.sort_custom(func(a: String, b: String) -> bool: return int(f[a]) > int(f[b]))
	var out: Array = []
	for k: String in (keys + rest).slice(0, 6):
		var n: int = f[k]
		var nm := "A marksman on a roof" if k == "roofs" else str(Marks.NAMES.get(k, ""))
		if k == "soldier":
			nm = {"ru": "Russian soldier", "de": "German soldier", "eu": "EU soldier", "kp": "North Korean soldier"}[lv.ARMIES.get(s, ["ru"])[0]]
		if nm == "":
			continue
		out.append([nm, "1" if n == 1 else ("2-5" if n < 6 else ("6-14" if n < 15 else "15+")), stops(lv, k, s), STOPS.get(k, [[], ""])[1]])
		if k in lv.Fighter.WHEELS and out[-1][2].is_empty():
			out[-1][3] = "Nothing you have here stops it: keep out of its sight."
	return out


## The lines of it, in the player's language: [[big, small], ...]
static func lines(lv: Node, s: int) -> Array:
	var W := preload("res://scripts/data/words.gd")
	var out: Array = []
	for q: Array in of(lv, s):
		var how: Array = []
		for w: Array in q[2].slice(0, 3):
			how.append(W.of(w[0]) + (" (%s)" % (W.of("you have it") if w[1] == "" else W.of(w[1]))))
		out.append(["%s  × %s" % [W.of(q[0]), q[1]], ((W.of("Stopped by:") + " " + ", ".join(how) + ".  ") if not how.is_empty() else "") + W.of(q[3])])
	return out
