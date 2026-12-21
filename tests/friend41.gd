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
	say(await until(func() -> bool: return town.gold == 40, 10), "I've got my 40 gold złoty")
	var shop: Vector2 = lv.SHOPS["smith"]["at"]
	town.walker.place(Vector3(shop.x + 0.5, town.height(shop.x + 0.5, shop.y) + 0.3, shop.y), 0.0)
	await get_tree().create_timer(0.8).timeout
	lv.interact()
	say(lv.shop == "smith", "F at the smith opens his shop")
	lv.number(1)
	say(await until(func() -> bool: return lv.kit["arms"].has(9) and town.gold == 25, 10), "I bought a spear for 15 (%d left)" % town.gold)
	town.walker.arms.take(9)
	var found: Array[Node3D] = []                 # (a closure can't hand back a plain variable)
	await until(func() -> bool:
		for f: Node3D in lv.fighters.values():
			if f.kind == "raider" and not f.down and f.global_position.distance_to(town.walker.global_position) < 6.0:
				found.append(f)
		return found.size() > 0, 15)
	var foe: Node3D = found[0] if found.size() > 0 else null
	say(foe != null, "a raider turned up in front of me")
	if foe:
		for i in 30:
			if foe.down or not is_instance_valid(foe):
				break
			var to: Vector3 = foe.heart() - town.walker.cam.global_position
			town.walker.rotation.y = atan2(-to.x, -to.z)
			town.walker.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
			town.walker.arms.use()
			await get_tree().create_timer(0.35).timeout
		say(await until(func() -> bool: return not is_instance_valid(foe) or foe.down, 6), "my spear knocked him down")
		say(await until(func() -> bool: return town.gold >= 27, 6), "the host paid me for it (%d)" % town.gold)
	say(await until(func() -> bool: return lv.down, 15), "a hard blow put me down")
	say(await until(func() -> bool: return not lv.down and lv.hp > 0.0, 20), "somebody helped me up (%d health)" % int(lv.hp))
	await get_tree().create_timer(1.0).timeout
	print("RESULT friend 1241: %d BAD" % bad)
	get_tree().quit()
