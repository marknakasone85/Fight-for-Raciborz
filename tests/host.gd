extends Node
## One half of tests/wifi.sh: opens the town and watches friends come, play, leave and come back.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	var t: Node = town.together
	var want := int(Settings.arg("friends", "1"))
	say(await until(func() -> bool: return t.people.size() == want, 45), "%d friend(s) arrived and can be seen" % want)
	if t.people.is_empty():
		_end()
		return
	var id: int = t.people.keys()[0]
	var at: Vector3 = t.people[id].goal
	say(await until(func() -> bool: return t.people.has(id) and t.people[id].goal.distance_to(at) > 2.0, 20), "I see a friend walking")
	say(await until(func() -> bool: return t.people.values().any(func(p: Node3D) -> bool: return p.arm == 4), 20), "I see the scythe in a friend's hand")
	say(await until(func() -> bool: return town.men[0].down, 20), "a friend knocked straw man 1 down")
	say(town.gold == 0, "their gold isn't mine")
	t.strike(1, 3, Vector3.FORWARD)
	say(town.men[1].down and town.gold == 1, "I knocked straw man 2 down and got my gold")
	say(await until(func() -> bool: return t.people.is_empty(), 40), "everybody left, and nobody's ghost stayed behind")
	if Settings.has_arg("again"):
		say(await until(func() -> bool: return t.people.size() == 1, 40), "the friend came back")
		await until(func() -> bool: return t.people.is_empty(), 40)
	_end()


func _end() -> void:
	print("RESULT host: %d BAD" % bad)
	get_tree().quit()
