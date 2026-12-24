extends Node
## The other half of tests/wifi1648.sh: joins 1648, buys a horn bow, shoots a Cossack, follows the host to the wagon fort, shakes the colonel's hand.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend 1648: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var lv: Node = town.level
	say(town.year == 1648 and town.map == "east", "the host's game took me to 1648, east of the town (%d, %s)" % [town.year, town.map])
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1, 20), "I'm told it's stage 1")
	say(await until(func() -> bool: return lv.fighters.size() >= 6, 15), "I see the lookouts and the Cossacks at the carts (%d)" % lv.fighters.size())
	say(await until(func() -> bool: return town.gold == lv.START_GOLD and town.gold > 50, 10), "I've got my %d gold złoty" % lv.START_GOLD)
	var shop: Vector2 = lv.SHOPS["sutler"]["at"]
	town.walker.place(Vector3(shop.x, town.floor_at(shop.x, shop.y) + 0.3, shop.y), 0.0)
	await get_tree().create_timer(0.8).timeout
	lv.interact()
	say(lv.shop == "sutler", "F at the sutler's wagon opens her shop")
	var bow: int = lv._index("hornbow")
	lv.number((lv.SHOPS["sutler"]["goods"] as Array).find("hornbow") + 1)
	say(await until(func() -> bool: return lv.kit["arms"].has(bow) and town.gold == lv.START_GOLD - 40, 10), "I bought a horn bow for 40 (%d left)" % town.gold)
	lv.shop = ""
	town.walker.arms.take(bow)
	var found: Array[Node3D] = []
	await until(func() -> bool:
		for f: Node3D in lv.fighters.values():
			if f.kind == "cossack" and not f.down and f.global_position.distance_to(town.walker.global_position) < 12.0:
				found.append(f)
		return found.size() > 0, 20)
	var foe: Node3D = found[0] if found.size() > 0 else null
	say(foe != null, "a Cossack turned up in front of me")
	if foe:
		for i in 20:
			if not is_instance_valid(foe) or foe.down:
				break
			var to: Vector3 = foe.heart() - town.walker.cam.global_position
			town.walker.rotation.y = atan2(-to.x, -to.z)
			town.walker.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
			town.walker.arms.use()
			await get_tree().create_timer(1.1).timeout
		say(await until(func() -> bool: return not is_instance_valid(foe) or foe.down, 6), "my arrows knocked him down")
		say(await until(func() -> bool: return town.gold >= 13, 6), "the host paid me for it (%d)" % town.gold)
	say(await until(func() -> bool: return int(lv.view["stage"]) == 3, 30), "the host moved us on to the wagon fort")
	say(lv._area == 3, "and my paths moved with it")
	say(await until(func() -> bool: return int(lv.view.get("colonel", 0)) != 0 and lv.fighters.has(int(lv.view["colonel"])), 30), "the colonel asks to talk")
	if int(lv.view.get("colonel", 0)) != 0 and lv.fighters.has(int(lv.view["colonel"])):
		var c: Node3D = lv.fighters[int(lv.view["colonel"])]
		await until(func() -> bool: return c.global_position.distance_to(c.post) < 2.0, 15)
		var p: Vector3 = c.global_position + Vector3(-1.6, 0, 0)
		town.walker.place(Vector3(p.x, town.floor_at(p.x, p.z) + 0.3, p.z), 0.0)
		await get_tree().create_timer(0.8).timeout
		var o: Array = lv._offer(Vector2(town.walker.global_position.x, town.walker.global_position.z))
		say(o.size() > 0 and o[0] == "hand", "F would shake his hand (%s)" % str(o))
		lv.interact()
		say(await until(func() -> bool: return int(lv.view.get("colonel", 0)) == 0, 10), "F shook his hand")
	print("RESULT friend 1648: %d BAD" % bad)
	get_tree().quit()
