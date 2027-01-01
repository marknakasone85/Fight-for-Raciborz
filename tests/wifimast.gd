extends Node
## Both halves of tests/wifimast.sh: the host (who goes straight to the last job) and the friend (who does it).
var town: Node3D
var bad := 0
var me := ""


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s 2032: %s" % ["ok  " if ok else "BAD ", me, what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	me = "host" if Settings.has_arg("host") else "friend"
	if me == "host":
		await _host()
	else:
		await _friend()
	print("RESULT %s 2032: %d BAD" % [me, bad])
	await get_tree().create_timer(1.5 if me == "friend" else 0.2).timeout
	get_tree().quit()


func _host() -> void:
	var lv: Node = town.level
	var t: Node = town.together
	say(await until(func() -> bool: return t.people.size() == 1, 45), "a friend arrived")
	if t.people.is_empty():
		return
	var pid := Net.player_pid(t.people.keys()[0])
	say(await until(func() -> bool: return lv._kits.has(pid), 15), "their level is ready")
	await get_tree().create_timer(1.0).timeout
	lv._clear(false)
	lv._show({"posts": [], "mast": 1, "mark": [lv.DOOR.x, lv.DOOR.y]})
	lv._step = 4
	say(await until(func() -> bool: return lv._step == 5, 20), "it has seen them")
	say(await until(func() -> bool: return not lv._plugging.is_empty(), 20), "the friend is at the cabinet")
	say(await until(func() -> bool: return lv._step == 6, 40), "Liberty's in")
	say(await until(func() -> bool: return lv._step == 7, 30), "the machines are down: %d drives" % (lv.view["drives"] as Array).size())
	var n: int = (lv.view["drives"] as Array).size()
	say(n > 0 and await until(func() -> bool: return (lv.view["drives"] as Array).size() < n, 20), "the friend pulled one out")
	await get_tree().create_timer(3.0).timeout


func _friend() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	say(await until(func() -> bool: return int(lv.view["stage"]) == 4 and lv.kit["arms"].size() > 0, 25), "I'm in the last part, with my weapons")
	lv.god = true
	say(await until(func() -> bool: return int(lv.view.get("mast", 0)) == 1, 25), "I'm told to go to the mast")
	var at := Vector3(lv.DOOR.x, town.floor_at(lv.DOOR.x, lv.DOOR.y + 0.8) + 0.2, lv.DOOR.y + 0.8)
	w.place(at, 0.0)
	say(lv._mast.visible, "I see it")
	var end := Time.get_ticks_msec() + 45000
	while int(lv.view["mast"]) == 1 and Time.get_ticks_msec() < end:          # (knocked about, or down: back to it)
		if not lv.down and lv._work_seen.is_empty():
			w.place(at, 0.0)
			await get_tree().create_timer(0.3).timeout
			lv.interact()
		await get_tree().create_timer(0.5).timeout
	say(int(lv.view["mast"]) == 2, "Liberty's in, and the mast goes dark")
	say(await until(func() -> bool: return not lv._marks().is_empty() and lv.view["goal"] != "", 30), "I see where the drives are: %d" % lv._marks().size())
	await get_tree().create_timer(2.5).timeout
	if lv._marks().is_empty():
		return
	var gold: int = town.gold
	var n: int = lv._marks().size()
	var d: Vector3 = lv._marks()[0][0]
	w.place(lv.paths.place(lv.paths.nearest(d)) + Vector3.UP * 0.2, 0.0)
	await get_tree().create_timer(0.6).timeout
	lv.interact()
	say(await until(func() -> bool: return lv._marks().size() < n, 12), "I pulled one out")
	say(await until(func() -> bool: return town.gold > gold, 4), "and got gold for it")
