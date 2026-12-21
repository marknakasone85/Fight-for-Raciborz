extends Node
## One half of tests/wifiteams.sh: hosts a team fight, is shot down by a friend of the other team, and shoots back.
var town: Node3D
var bad := 0

func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host teams: %s" % ["ok  " if ok else "BAD ", what])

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
		_end()
		return
	var id: int = t.people.keys()[0]
	say(lv.team(1) == 0 and lv.team(id) == 1, "I'm a White and they're a Red")
	say(await until(func() -> bool: return lv._kits.has(Net.player_pid(id)), 15), "the friend's level is ready")
	say(await until(func() -> bool: return lv.down, 40), "they shot me down")
	say(await until(func() -> bool: return int(lv.view["score"][1]) >= 1, 5), "and the Reds scored (%s)" % [lv.view["score"]])
	say(await until(func() -> bool: return not lv.down, 15), "I got up again")
	var grot: int = lv._index("grot")
	for i in 8:                                     # (as if I'd hit them: the same call my rifle makes)
		lv.pvp(id, grot, Vector3.FORWARD, Vector3.ZERO)
		await get_tree().create_timer(0.3).timeout
		if lv._downs.has(id):
			break
	say(await until(func() -> bool: return lv._downs.has(id), 6), "my shots put them down")
	say(await until(func() -> bool: return int(lv.view["score"][0]) >= 1, 5), "and the Whites scored (%s)" % [lv.view["score"]])
	await get_tree().create_timer(9.0).timeout          # (time for them to get up again)
	_end()

func _end() -> void:
	print("RESULT host teams: %d BAD" % bad)
	get_tree().quit()
