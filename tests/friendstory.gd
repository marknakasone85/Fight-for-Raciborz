extends Node
## The other half of tests/wifistory.sh: joins 1794, works at the forge, and goes on to Haiti with the host.
## (It lives under the root, so it's still there when the next phase loads.)

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend story: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	await get_tree().process_frame
	reparent(get_tree().root)
	var lv: Node = town.level
	say(town.year == 1794, "the host's game took me to 1794 (%d)" % town.year)
	if town.year != 1794:                                    # (the computer was so busy that the host had gone on: nothing here can be looked at)
		print("RESULT friend story: too late")
		get_tree().quit()
		return
	say(await until(func() -> bool: return int(lv.view["stage"]) == 2 and (lv.view.get("spots", []) as Array).size() == 2, 40), "stage 2: two things to do at the forge")
	var q: Array = lv.view["spots"][0]
	town.walker.place(Vector3(q[1] + 0.6, town.floor_at(q[1] + 0.6, q[2]) + 0.3, q[2]), 0.0)
	await get_tree().create_timer(0.8).timeout
	say(lv.offer().size() > 0 and str(lv.offer()[0]).begins_with("spot:"), "F would work the blade, not open the shop (%s)" % str(lv.offer()))
	lv.interact()
	say(await until(func() -> bool: return (lv.view.get("spots", []) as Array).size() < 2, 15), "I held it in the fire until it was done")
	say(await until(func() -> bool: return lv.view["party"], 25), "the feast")
	Settings.args.erase("test")
	say(await until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get("year") == 1803 and get_tree().current_scene.get("level") != null, 40), "the host took me on to Haiti")
	town = get_tree().current_scene
	say(await until(func() -> bool: return town.level.fighters.size() > 5 and int(town.level.view["stage"]) == 1, 25), "and I see the people there")
	say(await until(func() -> bool: return town.level._let_in, 10), "and the host gave me my things")
	await get_tree().create_timer(1.5).timeout
	print("RESULT friend story: %d BAD" % bad)
	get_tree().quit()
