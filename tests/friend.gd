extends Node
## The other half of tests/wifi.sh: joins, walks, fights and leaves.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s: %s" % ["ok  " if ok else "BAD ", Profile.player_name(), what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var t: Node = town.together
	say(await until(func() -> bool: return t._welcomed, 20), "the host let me in")
	say(await until(func() -> bool: return t.people.has(1), 10), "I can see the host")
	if Settings.has_arg("again"):
		say(town.gold == 1, "my gold was still there when I came back (%d)" % town.gold)
		await _end()
		return
	say(await until(func() -> bool: return t.people.size() == int(Settings.arg("friends", "1")), 25), "I can see everybody")
	say(t.people.values().all(func(p: Node3D) -> bool: return p.goal.distance_to(town.walker.global_position) > 0.7), "nobody is standing inside me")
	# hitting from the other side of town must not count
	town.walker.place(Vector3(300, town.height(300, 300), 300), 0)
	await get_tree().create_timer(0.6).timeout
	t.strike(0, 0, Vector3.FORWARD)
	await get_tree().create_timer(0.6).timeout
	say(town.men[0].hp == 100.0, "a hit from 400 m away is refused")
	# walk up and use the scythe
	var m: Vector3 = town.men[0].global_position
	town.walker.place(m + Vector3(0, 0.1, 1.6), 0.0)
	town.walker.cam.rotation.x = -0.28
	town.walker.arms.take(4)
	await get_tree().create_timer(0.8).timeout
	if Settings.has_arg("fighter"):
		for i in 3:
			if town.men[0].down:
				break
			town.walker.arms.use()
			await get_tree().create_timer(1.2).timeout
		say(await until(func() -> bool: return town.men[0].down, 5), "I knocked straw man 1 down")
		say(await until(func() -> bool: return town.gold == 1, 5), "and got my gold (%d)" % town.gold)
	else:
		say(await until(func() -> bool: return town.men[0].down, 12), "I saw straw man 1 go down")
	say(await until(func() -> bool: return town.men[1].down, 15), "I saw the host knock straw man 2 down")
	if Settings.has_arg("fighter"):           # and drive off in a parked car
		var s: Node = town.get_node("Street")
		var spot: Transform3D = s.parked[0]["t"]
		town.walker.place(spot.origin + spot.basis.x * 1.6 + Vector3.UP * 0.3, 0.0)
		await get_tree().create_timer(0.3).timeout
		town.car_door()
		say(town.walker.ride == "car", "I got into a parked car")
		town.walker.auto = Vector2(0, 1)
		await get_tree().create_timer(2.5).timeout
		town.walker.auto = Vector2.INF
		await get_tree().create_timer(1.2).timeout
		town.car_door()
		await get_tree().create_timer(1.0).timeout
	await _end()


func _end() -> void:
	await get_tree().create_timer(1.0).timeout
	print("RESULT %s: %d BAD" % [Profile.player_name(), bad])
	get_tree().quit()
