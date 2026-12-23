extends "res://tests/hoststory.gd"
## One half of tests/wifihigh.sh: hosts 1945, puts marksmen on the roofs, and watches a friend climb the tower and shoot one; then the same with the dragon's sheep in the third hunt (--level=dragon)
func _ready() -> void:
	await get_tree().process_frame
	var lv: Node = town.level
	var t: Node = town.together
	say(await until(func() -> bool: return t.people.size() == 1 and lv._kits.size() == 2, 40), "a friend arrived, with their things")
	if town.level_name == "dragon":
		lv._begin(3)
		await get_tree().create_timer(1.0).timeout
		lv._i = 1
		lv._next_step()
		lv._show({"sheep": [1, 0, 1]})
		await get_tree().create_timer(6.0).timeout
		var f: Node3D = lv._smok()
		say(f != null, "the dragon has come")
		lv.acted(f.id, "fire")
		await get_tree().create_timer(4.0).timeout
		lv.acted(f.id, "swell")
		await get_tree().create_timer(3.0).timeout
		lv._take(f.id, 1e9, Vector3.FORWARD, 0)
		await get_tree().create_timer(5.0).timeout
		print("RESULT host high: %d BAD" % bad)
		get_tree().quit()
		return
	lv._i = 2
	lv._next_step()                                          # (the marksmen's part)
	await get_tree().create_timer(0.5).timeout
	var ids: Array = lv._up("roofs")
	say(ids.size() >= 2, "%d marksmen on the roofs" % ids.size())
	say(await until(func() -> bool: return t._here.keys().any(func(k: int) -> bool: return town.high.up(lv.place_of(k))), 30), "my friend is up the tower")
	say(await until(func() -> bool: return lv._up("roofs").size() < ids.size(), 30), "and shot one of them")
	await get_tree().create_timer(3.0).timeout
	print("RESULT host high: %d BAD" % bad)
	get_tree().quit()
