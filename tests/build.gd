extends Node
## How long it takes to make somebody the first time (--test=build --headless is fine): every kind once, in thousandths of a second. A fight stutters if it's much over 16.
var town: Node3D
func _ready() -> void:
	var F: GDScript = load("res://scripts/folk.gd")
	var worst := []
	var all := 0.0
	var kinds: Array = ["man", "woman", "today", "today_w", "soldier", "trooper", "ally", "raider", "heavy", "archer", "rider", "guard", "captain", "cossack", "tatar", "hajduk", "priest", "hero", "leader"] + F.UNI.keys()
	if town.level_name != "":                               # (in a level: its own people, after the 3 s it takes to begin; they should be waiting)
		await get_tree().create_timer(3.0).timeout
		kinds = load("res://scripts/data/kinds.gd").OF[town.level_name]
	for k: String in kinds:
		var t := Time.get_ticks_usec()
		var f: Node3D = F.new()
		f.setup(k, 3, "ru" if k == "soldier" else "")
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		worst.append([ms, k])
		all += ms
		f.free()
	worst.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	print("BUILD %d kinds, %.1f ms each, the slowest %s" % [worst.size(), all / worst.size(), worst.slice(0, 5)])
	get_tree().quit()
