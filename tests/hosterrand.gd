extends Node
## tests/wifierrand.sh: the host's side. A friend reads the board, brings the goat home, finds the casket, and has brought a weapon.
var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host errand: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var lv: Node = town.level
	var t: Node = town.together
	say(await until(func() -> bool: return t.people.size() == 1, 45), "a friend arrived")
	if t.people.is_empty():
		print("RESULT host errand: 1 BAD")
		get_tree().quit()
		return
	var pid := Net.player_pid(t.people.keys()[0])
	say(await until(func() -> bool: return lv._kits.has(pid) and int(lv._kits[pid].get("kept", 0)) == 1, 25), "they brought a weapon of their own: %s" % [lv._kits.get(pid, {}).get("arms", [])])
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	seed(3)
	say(await until(func() -> bool: return not (lv.view["job"] as Dictionary).is_empty(), 25), "they read the notice board: %s" % str((lv.view["job"] as Dictionary).get("kind", "")))
	lv._show({"job": {}})
	lv.extras._done = false
	lv.extras._new_job(t.people.keys()[0], "goat")
	say(await until(func() -> bool: return int((lv.view["job"] as Dictionary).get("step", 0)) == 2, 25), "they've got the goat")
	var gold: int = town.gold
	say(await until(func() -> bool: return (lv.view["job"] as Dictionary).is_empty(), 25) and town.gold > gold, "she's home, and I got my share (%d)" % (town.gold - gold))
	say(await until(func() -> bool: return lv.extras._gone, 25), "they found the casket")
	say(await until(func() -> bool: return Profile.data["relics"].has(lv.NAME), 3), "and it's mine as well")
	lv._show({"party": true})
	await get_tree().create_timer(6.0).timeout
	print("RESULT host errand: %d BAD" % bad)
	get_tree().quit()
