extends Node
## Checks the Polish (tests/game.pl 20 --headless --path . -- --test=words): every line with a number or a name in it is
## found and filled in, and keeps its numbers.
const Words := preload("res://scripts/data/words.gd")
var town: Node3D

func _ready() -> void:
	Profile.data["lang"] = "pl"
	var bad := 0
	var n := 0
	for k: String in Words.PL:
		var pl: String = Words.PL[k]
		if k.count("%d") != pl.count("%d") or k.count("%s") != pl.count("%s"):
			print("BAD  the numbers and names don't match: %s" % k.left(60))
			bad += 1
			continue
		if not ("%d" in k or "%s" in k):
			continue
		var en := k.replace("%%", "%")
		var nums := 0
		while "%d" in en or "%s" in en:
			var d := en.find("%d")
			var s := en.find("%s")
			if d >= 0 and (s < 0 or d < s):
				en = en.substr(0, d) + str(17 + nums) + en.substr(d + 2)
				nums += 1
			else:
				en = en.substr(0, s) + "flour" + en.substr(s + 2)
		var out := Words.of(en)
		n += 1
		if out == en or (nums > 0 and not str(17) in out):
			print("BAD  not found: %s -> %s" % [en.left(60), out.left(60)])
			bad += 1
	# what every level sells and says about itself, the briefings, and the pages of the menus
	var lines := {}
	var hon := preload("res://scripts/data/honour.gd")
	for t: String in [hon.TITLE, hon.UNDER] + hon.MONSTERS + hon.QUIET + hon.LINES:
		lines[t] = "honour"
	for q: Array in hon.QUOTES:
		lines[q[0]] = "honour"
		lines[q[1]] = "honour"
	for b: Array in preload("res://scripts/data/briefs.gd").OF.values():
		for t: String in b:
			lines[t] = "briefs"
	for q: Array in preload("res://scripts/data/game_data.gd").DIFFICULTY_SAYS:
		lines[q[1]] = "difficulty"
		lines[q[2]] = "difficulty"
	for q: Array in preload("res://scripts/atlas.gd").SPOTS:
		lines[q[1]] = "atlas"
		lines[q[5]] = "atlas"
	for t: String in preload("res://scripts/marks.gd").NAMES.values() + ["Enemy", "On your side", "One of ours: don't shoot"]:
		lines[t] = "marks"
	for l: Dictionary in preload("res://scripts/data/cast.gd").OF.values():
		for a: Array in l.values():
			for q: Array in a:
				for t: String in [q[0], q[1], q[4]]:
					if not Words.PL.has(t) and t != "":
						print("BAD  no Polish (cast): %s" % t.left(90))
						bad += 1
	for m in RegEx.create_from_string("(?:shot\\(\"((?:[^\"\\\\]|\\\\.)*)\", |, )\"((?:[^\"\\\\]|\\\\.)* (?:[^\"\\\\]|\\\\.)*[.!])\"").search_all(FileAccess.get_file_as_string("res://scripts/show.gd")):
		for t: String in [m.get_string(1), m.get_string(2)]:
			t = t.c_unescape()
			if t != "" and not "%" in t:
				lines[t] = "show"
	for d: Dictionary in preload("res://scripts/data/oaths.gd").OF.values():
		for t: String in d["first"] + d["last"]:
			lines[t] = "oaths"
	for q: Array in preload("res://scripts/menu.gd").LEVELS:
		lines[q[0]] = "menu"
		for t: String in q[3]:
			lines[t] = "menu"
	for id: String in town.LEVELS:
		var lv: Node = load("res://scripts/" + str(town.LEVELS[id][1]).get_file()).new()
		for g: Array in lv.GOODS.values():
			lines[g[0]] = id
			lines[g[2]] = id
		for h: Dictionary in lv.SHOPS.values():
			lines[h["name"]] = id
			lines[h["say"]] = id
		for t: String in lv.STAGES:
			lines[t] = id
		var told: Array = lv.SUBTITLES.duplicate()          # and everything it tells you on the way: cut-scenes, goals, what people say, what you're paid for, the end
		for shots: Array in lv.CUTS.values():
			for q: Dictionary in shots:
				told.append_array([q.get("title", ""), q.get("text", "")])
		if "PLAY" in lv:
			told.append_array([lv.FEAST.get("title", ""), lv.FEAST.get("sub", ""), lv.ENDING, lv.TRUE_, lv.FOOD_HINT])
			for st: Dictionary in lv.PLAY:
				for q: Dictionary in st.get("steps", []):
					told.append_array([q.get("goal", ""), q.get("who", ""), q.get("pay", [0, ""])[1]])
					for l: Array in q.get("say", []) + q.get("after", []):
						told.append_array(l)
					for sp: Array in q.get("spots", []):
						told.append(sp[1])
		for t: String in told:
			if not (t.length() < 7 and t.is_valid_int()):
				lines[t] = id
		lv.free()
	var re := RegEx.create_from_string("(?:text\\(|_part\\([lrg], |_key\\([lrg], \\[.*?\\], |_dot\\([lrg], \"\\w+\", .*?, |_tick\\(|_slider\\(|\\]\\], |\\[)\"([^\"]*)\"")
	for f: String in ["pages", "hud"]:
		for m in re.search_all(FileAccess.get_file_as_string("res://scripts/%s.gd" % f)):
			if " " in m.get_string(1):
				lines[m.get_string(1)] = f
	for t: String in lines:
		if t.length() > 2 and not t.begins_with("ul. ") and t != "Racibórz" and not Words.PL.has(t) and Words.of(t) == t:
			print("BAD  no Polish (%s): %s" % [lines[t], t.left(90)])
			bad += 1
	print("ok   %d lines of goods, shops, stages, briefings and menus" % lines.size())
	print("ok   %d lines with numbers or names, %d lines in all" % [n, Words.PL.size()])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
