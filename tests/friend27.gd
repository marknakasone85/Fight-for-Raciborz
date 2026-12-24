extends Node
## The other half of tests/wififall.sh: joins the Fall, loads the handcart, shoots, gets angry, carries a wounded man.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend fall: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	say(town.year == 2027, "the host's game took me to the Fall")
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1, 20), "I'm told it's stage 1")
	say(await until(func() -> bool: return lv.fighters.size() >= 10, 15), "I see the people off the train (%d)" % lv.fighters.size())
	say(await until(func() -> bool: return town.gold == lv.START_GOLD and town.gold > 25, 10), "I've got my %d gold złoty" % lv.START_GOLD)
	say(not lv.can_fight(), "I've got nothing to fight with yet")
	var c: Node3D = lv._crates[0]
	w.place(c.position + Vector3(0.6, 0.3, 0), 0.0)
	await get_tree().create_timer(0.8).timeout
	lv.interact()
	say(await until(func() -> bool: return (lv.view.get("cart", []) as Array).has("flour"), 8), "F put the flour on the handcart")
	say(await until(func() -> bool: return int(lv.view["stage"]) == 2, 25), "now it's stage 2")
	var grot: int = lv._index("grot")
	say(await until(func() -> bool: return lv.kit["arms"].has(grot), 10), "the soldier who stayed gave me his Grot")
	w.arms.take(grot)
	var found: Array[Node3D] = []
	await until(func() -> bool:
		for f: Node3D in lv.fighters.values():
			if f.kind == "soldier" and not f.down and f.global_position.distance_to(w.global_position) < 8.0:
				found.append(f)
		return found.size() > 0, 15)
	var foe: Node3D = found[0] if found.size() > 0 else null
	say(foe != null, "a soldier turned up in front of me")
	if foe:
		for i in 60:
			if not is_instance_valid(foe) or foe.down:
				break
			var to: Vector3 = foe.heart() - w.cam.global_position
			w.rotation.y = atan2(-to.x, -to.z)
			w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
			w.arms.use()
			await get_tree().create_timer(0.1).timeout
		say(await until(func() -> bool: return not is_instance_valid(foe) or foe.down, 6), "my rifle knocked him down")
		say(await until(func() -> bool: return town.gold >= 29, 6), "the host paid me for it (%d)" % town.gold)
	var komar: int = lv._index("komar")
	say(await until(func() -> bool: return lv.kit["arms"].has(komar), 10), "I've been given the launcher")
	w.arms.take(komar)
	var cars: Array[Node3D] = []
	await until(func() -> bool:
		for f: Node3D in lv.fighters.values():
			if f.kind == "scout" and not f.down:
				cars.append(f)
		return cars.size() > 0, 10)
	say(cars.size() > 0, "an armoured car")
	var fired := 0
	for i in 300:
		if cars.is_empty() or not is_instance_valid(cars[0]) or cars[0].down:
			break
		var to: Vector3 = cars[0].heart() - w.cam.global_position
		w.rotation.y = atan2(-to.x, -to.z)
		w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
		fired += int(w.arms.busy <= 0.0)
		w.arms.use()
		await get_tree().create_timer(0.06).timeout
	say(fired > 0 and fired <= 4, "%d rockets, and it's burning" % fired)
	for k: String in ["arm:ak", "ammo"]:
		var lies: Array = []
		await until(func() -> bool:
			for q: Array in lv.view.get("found", []):
				if q[1] == k:
					lies.append(q)
			return lies.size() > 0, 10)
		if not lies.is_empty():
			w.place(Vector3(lies[0][2] + 0.5, town.floor_at(lies[0][2] + 0.5, lies[0][3]) + 0.1, lies[0][3]), 0.0)
			await get_tree().create_timer(0.6).timeout
			lv.interact()
		say(await until(func() -> bool: return lv.kit["arms"].has(lv._index("ak")) if k != "ammo" else int(lv.kit.get("good", 0)) == 20, 8), "F picked up what an enemy dropped: %s" % lv.find_name(k))
	say(await until(func() -> bool: return w.arms.doing != null and w.arms.doing.words.begins_with("Dig"), 12), "a spade in my hands, when the host says I'm digging")
	say(await until(func() -> bool: return town.together.people.has(1) and town.together.people[1].folk.working == "hammer", 3), "I see the host hammering")
	say(await until(func() -> bool: return w.arms.doing.words == "" and town.together.people[1].folk.working == "", 8), "and we've both stopped")
	say(await until(func() -> bool: return lv.rage > 10.0, 10), "one of ours fell next to me, and I'm angry (rage %d)" % int(lv.rage))
	say(await until(func() -> bool: return int(lv.view.get("fallback", 0)) == 1, 15), "we're falling back")
	await get_tree().create_timer(0.5).timeout
	w.place(lv._wounded[0].position + Vector3(1.0, 0.3, 0), 0.0)
	await get_tree().create_timer(0.8).timeout
	lv.interact()
	say(await until(func() -> bool: return lv.carrying(), 8), "F picked up the wounded soldier")
	say(not lv.can_fight(), "and with him on my back I can't shoot")
	say(await until(func() -> bool: return lv.down, 15), "a hard blow put me down")
	say(await until(func() -> bool: return not lv.down and not lv.carrying(), 20), "I got up, and he's back on the ground")
	await get_tree().create_timer(1.5).timeout
	print("RESULT friend fall: %d BAD" % bad)
	get_tree().quit()
