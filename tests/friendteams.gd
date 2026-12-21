extends Node
## The other half of tests/wifiteams.sh: joins a team fight as a Red, finds the host and shoots them down.
var town: Node3D
var bad := 0

func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s friend teams: %s" % ["ok  " if ok else "BAD ", what])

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
	say(town.level_name == "teams", "the host's game is a team fight")
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1 and town.together.people.has(1), 20), "it's on, and I can see the host")
	var grot: int = lv._index("grot")
	say(await until(func() -> bool: return lv.kit["arms"].has(grot), 10), "I've got a Grot")
	w.arms.take(grot)
	var host: Node3D = town.together.people[1]
	await get_tree().create_timer(1.0).timeout
	w.place(host.global_position + Vector3(0, 0.3, 4.0), 0.0)
	await get_tree().create_timer(0.6).timeout
	for i in 120:
		if (lv.view["downs"] as Array).has(1):
			break
		w.place(host.global_position + Vector3(0, 0.3, 4.0), w.rotation.y)
		var to: Vector3 = host.global_position + Vector3.UP * 1.1 - w.cam.global_position
		w.rotation.y = atan2(-to.x, -to.z)
		w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
		w.arms.use()
		await get_tree().create_timer(0.1).timeout
	say(await until(func() -> bool: return (lv.view["downs"] as Array).has(1), 5), "I shot the host down")
	say(await until(func() -> bool: return lv.down, 25), "then they got me")
	say(await until(func() -> bool: return not lv.down, 15), "and I got up again, at the Rynek")
	say(Vector2(w.global_position.x, w.global_position.z).distance_to(lv.BASES[1]) < 12.0, "(at %s)" % w.global_position.round())
	await get_tree().create_timer(1.0).timeout
	print("RESULT friend teams: %d BAD" % bad)
	get_tree().quit()
