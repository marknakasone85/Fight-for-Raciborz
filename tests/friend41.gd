extends Node
## The other half of the 1241 part of tests/wifi.sh: joins 1241, buys a spear, fights, goes down, gets up.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend 1241: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var lv: Node = town.level
	say(town.year == 1241, "the host's game took me to 1241")
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1, 20), "I'm told it's stage 1")
	say(await until(func() -> bool: return lv.fighters.size() >= 10, 15), "I see the people of the town (%d)" % lv.fighters.size())
	say(await until(func() -> bool: return town.gold == lv.START_GOLD and town.gold > 40, 10), "I've got my %d gold złoty" % lv.START_GOLD)
	say(await until(func() -> bool: return lv.brought_in > 0, 10), "the host put me at the start")
	var shop: Vector2 = lv.SHOPS["smith"]["at"]
	town.walker.place(Vector3(shop.x + 0.5, town.height(shop.x + 0.5, shop.y) + 0.3, shop.y), 0.0)
	await get_tree().create_timer(0.8).timeout
	lv.interact()
	say(lv.shop == "smith" and lv.brought_in == 1, "F at the smith opens his shop, and I wasn't snatched back to the start (%d, %s)" % [lv.brought_in, str(town.walker.global_position)])
	lv.number(1)
	say(await until(func() -> bool: return lv.kit["arms"].has(9) and town.gold == lv.START_GOLD - 15, 10), "I bought a spear for 15 (%d left)" % town.gold)
	town.walker.arms.take(9)
	var found: Array[Node3D] = []                 # (a closure can't hand back a plain variable)
	await until(func() -> bool:
		for f: Node3D in lv.fighters.values():
			if f.kind == "raider" and not f.down and f.global_position.distance_to(town.walker.global_position) < 6.0:
				found.append(f)
		found.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(town.walker.global_position) < b.global_position.distance_to(town.walker.global_position))
		return found.size() > 0 and found[0].global_position.distance_to(town.walker.global_position) < 3.2, 15)      # (the nearest: others may be about)
	var foe: Node3D = found[0] if found.size() > 0 else null
	say(foe != null, "a raider turned up in front of me")
	if foe:
		var felled := func() -> bool:             # (somebody my own spear hit is down, on my screen: another raider can walk in between, so not only the one I picked)
			for id: int in lv._struck:
				if lv._dead.has(id):
					return true
			return false
		for i in 30:
			if felled.call():
				break
			if not is_instance_valid(foe) or foe.down or foe.global_position.distance_to(town.walker.global_position) > 3.5:
				for f: Node3D in lv.fighters.values():
					if f.kind == "raider" and not f.down and f.global_position.distance_to(town.walker.global_position) < 3.5:
						foe = f
			if is_instance_valid(foe) and not foe.down:
				var to: Vector3 = foe.heart() - town.walker.cam.global_position
				town.walker.rotation.y = atan2(-to.x, -to.z)
				town.walker.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
			town.walker.arms.use()
			await get_tree().create_timer(0.35).timeout
		var fell: bool = await until(felled, 6)
		say(fell, "my spear knocked him down")
		if not fell:
			print("     struck %s, dead %s" % [str(lv._struck), str(lv._dead)])
			for f: Node3D in lv.fighters.values():
				if f.kind == "raider":
					print("     raider %d, %.1f m off, down %s" % [f.id, f.global_position.distance_to(town.walker.global_position), f.down])
		say(await until(func() -> bool: return town.gold >= 27, 6), "the host paid me for it (%d)" % town.gold)
	say(await until(func() -> bool: return lv.down, 15), "a hard blow put me down")
	say(await until(func() -> bool: return not lv.down and lv.hp > 0.0, 20), "somebody helped me up (%d health)" % int(lv.hp))
	if town.gold < 60:
		await until(func() -> bool: return town.gold >= 60, 8)          # (the host has been generous: host41.gd)
	town.walker.place(Vector3(shop.x + 0.5, town.height(shop.x + 0.5, shop.y) + 0.3, shop.y), 0.0)
	await get_tree().create_timer(0.8).timeout
	town.walker.arms.take(9)
	lv.shop = "smith"
	var purse: int = town.gold
	lv.improve()
	say(await until(func() -> bool: return lv.made(9, lv.kit) == 1 and town.gold == purse - 30, 8), "the smith made my spear better for 30 (%d left)" % town.gold)
	lv.shop = ""
	say(await until(func() -> bool: return (lv.view["found"] as Array).size() >= 5 and lv._find_nodes.size() == (lv.view["found"] as Array).size(), 8), "there's food lying about on my screen too (%d)" % (lv.view["found"] as Array).size())
	for i in 6:                                                 # (somebody else, or a horse, may be in the way of one)
		if (lv.view["found"] as Array).size() <= i:
			break
		var q: Array = lv.view["found"][i]
		var had := int(lv.kit["food"].get(q[1], 0))
		town.walker.place(Vector3(q[2], town.floor_at(q[2], q[3]) + 0.2, q[3]), 0.0)
		await get_tree().create_timer(0.6).timeout
		var o: Array = lv.offer()
		if o.size() == 0 or not str(o[0]).begins_with("find:"):
			continue
		lv.interact()
		say(await until(func() -> bool: return int(lv.kit["food"].get(q[1], 0)) == had + 1 and not lv._find_nodes.has(int(q[0])), 6), "I took the %s, the host agrees, and it's gone" % q[1])
		break
	var cache: Array = lv.view["search"][0]                    # a chest or a haystack: the host opens it for me, and everybody sees it open
	town.walker.place(Vector3(cache[2] + 0.8, town.floor_at(cache[2], cache[3]) + 0.2, cache[3]), 0.0)
	await get_tree().create_timer(0.8).timeout
	var there: Array = lv.offer()
	lv.interact()
	say(there.size() > 0 and str(there[0]).begins_with("search:") and await until(func() -> bool: return lv.view["search"].any(func(q: Array) -> bool: return int(q[0]) == int(cache[0]) and int(q[4]) == 1), 8), "I searched the %s" % cache[1])
	await get_tree().create_timer(0.5).timeout
	for i in town.lodges.houses.size():                        # and the armoury sells to me too
		var h: Dictionary = town.lodges.houses[i]
		if h["what"] == "arms" and int(h["from"]) == 1:
			var at: Vector2 = lv.SHOPS["lodge_%d" % i]["at"]
			town.walker.place(Vector3(at.x, town.floor_at(at.x, at.y) + 0.1, at.y), 0.0)
			await get_tree().create_timer(0.8).timeout
			lv.interact()
			var before := int(lv.kit.get("good", 0))
			var had: int = town.gold
			lv.number(9)
			say(await until(func() -> bool: return int(lv.kit.get("good", 0)) > before and town.gold == had - 12, 8), "and bought iron points in the armoury (%s, %d left)" % [lv.shop, town.gold])
			lv.shop = ""
	var horse: Array[Node3D] = []
	for f: Node3D in lv.fighters.values():
		if f.kind == "horse":
			horse.append(f)
	say(horse.size() > 0, "I see the horses in the market")
	if horse.size() > 0:
		town.walker.place(horse[0].global_position + Vector3(1.2, 0.3, 0), 0.0)
		await get_tree().create_timer(0.5).timeout
		lv.interact()
		say(await until(func() -> bool: return town.walker.ride == "horse", 6), "F put me on a horse")
		town.walker.auto = Vector2(0, 1)
		await get_tree().create_timer(2.0).timeout
		town.walker.auto = Vector2.INF
		await get_tree().create_timer(2.5).timeout
	lv.interact()
	await get_tree().create_timer(1.5).timeout
	print("RESULT friend 1241: %d BAD" % bad)
	get_tree().quit()
