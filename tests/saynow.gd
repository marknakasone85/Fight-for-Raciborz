extends Node
## Who's heard first (--test=saynow --level=pocket --stage=4): somebody with a name before the small hints, what only makes sense now before everybody, and never late
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var lv: Node = town.level
	var h: Node = lv.screen
	h._queue.clear()
	h._say_t = 99.0
	h.say("", "hint one")
	h.say("", "hint two")
	h.say("Captain Sowa", "named")
	h.say("Ania, an engineer", lv.NOW[1])
	var got: Array = h._queue.map(func(q: Array) -> String: return q[1])
	var ok: bool = got == [lv.NOW[1], "named", "hint one", "hint two"]
	await get_tree().create_timer(5.6).timeout
	var late: bool = not h._queue.any(func(q: Array) -> bool: return q[1] in lv.NOW) and h._queue.size() == 3
	print("%s SAYNOW in order: %s; the late one is dropped: %s\nRESULT %s" % ["ok  " if ok and late else "BAD ", ok, late, "ALL GOOD" if ok and late else "PROBLEMS"])
	get_tree().quit()
