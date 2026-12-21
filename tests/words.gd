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
	print("ok   %d lines with numbers or names, %d lines in all" % [n, Words.PL.size()])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
