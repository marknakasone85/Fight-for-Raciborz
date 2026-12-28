extends Node
## tests/wifierrand.sh: the friend's side.
var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend errand: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func stand(x: float, z: float) -> void:
	town.walker.place(Vector3(x, town.floor_at(x, z) + 0.2, z), 0.0)
	await get_tree().create_timer(0.9).timeout


func _ready() -> void:
	var lv: Node = town.level
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1 and lv._let_in, 25), "I'm in")
	say(await until(func() -> bool: return town.gold == 500, 6), "and my own money came with me (%d)" % town.gold)
	var sword: int = lv.extras.index("sword")
	say(await until(func() -> bool: return lv.kit["arms"].has(sword), 8) and lv.made(sword, lv.kit) == 2 and town.walker.arms.owned.has(sword), "my own sword's in my hands, as good as I'd made it (%s)" % [lv.kit])
	lv.extras._c_bring.rpc_id(1, "grot", 3)
	lv.extras._c_bring.rpc_id(1, "axe", 3)
	await get_tree().create_timer(1.5).timeout
	say(not lv.kit["arms"].has(lv.extras.index("grot")), "a second one, or a rifle in 1648: no")
	for h: Dictionary in town.lodges.houses:
		if h["what"] == "inn" and int(h["from"]) == 1:
			await stand(h["board"].x, h["board"].z)
			break
	var o: Array = lv.offer()
	lv.interact()
	say(o.size() == 2 and o[0] == "board" and await until(func() -> bool: return not (lv.view["job"] as Dictionary).is_empty(), 8), "I read the notice board, and there's a job")
	say(await until(func() -> bool: return (lv.view["job"] as Dictionary).get("kind", "") == "goat", 8), "it's the goat")
	var j: Dictionary = lv.view["job"]
	await stand(j["at"][0] + 1.2, j["at"][1])
	say(lv.extras._thing != null and lv.extras._thing.global_position.distance_to(town.walker.global_position) < 2.0, "there she is, on my screen too")
	lv.interact()
	say(await until(func() -> bool: return int((lv.view["job"] as Dictionary).get("step", 0)) == 2, 8), "I've got her")
	var gold: int = town.gold
	await stand(j["to"][0] + 1.0, j["to"][1])
	say(await until(func() -> bool: return (lv.view["job"] as Dictionary).is_empty() and town.gold > gold, 8), "home, and paid (%d)" % (town.gold - gold))
	var rel: Array = lv.view["search"].filter(func(q: Array) -> bool: return q[1] == "relic")
	say(rel.size() == 1, "a casket somewhere")
	if rel.size() == 1:
		await stand(rel[0][2] + 1.2, rel[0][3])
		lv.interact()
		say(await until(func() -> bool: return Profile.data["relics"].has(lv.NAME), 8), "what was in it is mine")
	say(await until(func() -> bool: return lv.view["party"], 15), "the feast")
	await get_tree().create_timer(1.0).timeout
	say((Profile.data["kept"] as Dictionary).has(lv.NAME), "and I keep %s" % [Profile.data["kept"].get(lv.NAME)])
	print("RESULT friend errand: %d BAD" % bad)
	get_tree().quit()
