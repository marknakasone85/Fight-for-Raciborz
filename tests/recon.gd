extends Node
## The scouts' report for every stage of every level, in Polish, and whether each of its lines has its Polish:
##   tests/game.pl 40 --headless --path . -- --test=recon --nolevel
var town: Node3D

func _ready() -> void:
	Profile.data["lang"] = "pl"
	var Recon := preload("res://scripts/data/recon.gd")
	var W := preload("res://scripts/data/words.gd")
	var bad := 0
	for id: String in town.LEVELS:
		var lv: Node = load("res://scripts/" + str(town.LEVELS[id][1]).get_file()).new()
		lv.town = town
		for s in range(1, lv.STAGES.size()):
			if id in Recon.NONE:
				continue
			var l: Array = Recon.lines(lv, s)
			print("%s %d" % [id, s])
			for q: Array in l:
				print("     %s | %s" % q)
			for q: Array in Recon.of(lv, s):
				for t: String in [q[0], q[3]] + q[2].map(func(a: Array) -> String: return a[0]) + q[2].map(func(a: Array) -> String: return a[1]):
					if t != "" and W.of(t) == t and not W.PL.has(t):
						print("BAD  no Polish: %s" % t)
						bad += 1
				if q[2].is_empty() and str(q[0]) in ["Armoured car", "Tank"] and id != "allotment":          # (there you're meant to hide from it)
					print("BAD  nothing stops the %s in %s %d" % [q[0], id, s])
					bad += 1
		lv.free()
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
