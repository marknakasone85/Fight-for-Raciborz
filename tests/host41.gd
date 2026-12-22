extends Node
## One half of the 1241 part of tests/wifi.sh: hosts the level, watches a friend buy, fight, go down and get up.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host 1241: %s" % ["ok  " if ok else "BAD ", what])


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
	var pid := Net.player_pid(id)
	say(await until(func() -> bool: return lv._kits.has(pid), 15), "the friend's level is ready")
	say(await until(func() -> bool: return lv._kits.has(pid) and lv._kits[pid]["arms"].has(9), 25), "they bought a spear, and paid for it (%s gold left)" % str(t._gold.get(pid, "?")))
	var before: int = lv._killed
	var at: Vector3 = lv.place_of(id)
	for f: Node3D in lv.fighters.values():          # (the town's guards would get there first)
		if f.kind in ["guard", "captain"]:
			f.post = Vector3(-60, 0, 60)
			f.global_position = Vector3(-60, town.height(-60, 60), 60)
	var foe: Node3D = lv._spawn("raider", Vector2(at.x, at.z - 2.2), 0.2)
	foe.hunt = false
	foe.hp = 30.0
	foe.d = foe.d.duplicate()
	foe.d["dmg"] = 0
	say(await until(func() -> bool: return lv._killed > before, 20), "they knocked down a raider I made in front of them")
	say(int(t._gold.get(pid, 0)) >= 27, "and got their gold for it (%d)" % int(t._gold.get(pid, 0)))
	var hitter: Node3D = lv._spawn("raider", Vector2(-60, 70), 0.2)
	hitter.hunt = false
	lv.blow(hitter, id, 500.0)
	say(await until(func() -> bool: return lv._downs.has(id), 10), "they went down when hit hard")
	say(await until(func() -> bool: return not lv._downs.has(id), 20), "and got up again")
	t.pay(id, 100)                                     # (for the smith)
	say(await until(func() -> bool: return lv.made(9, lv._kits[pid]) == 1, 25), "they had their spear made better")
	say(await until(func() -> bool: return lv._riders.has(id) and t.people.has(id) and t.people[id].riding >= 1000 and t.people[id].riding < 2000, 40), "I see them riding a horse")
	say(await until(func() -> bool: return not lv._riders.has(id), 15), "and getting down again, leaving the horse")
	await get_tree().create_timer(2.0).timeout
	_end()


func _end() -> void:
	print("RESULT host 1241: %d BAD" % bad)
	get_tree().quit()
