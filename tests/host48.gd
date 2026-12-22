extends Node
## One half of tests/wifi1648.sh: hosts 1648 and watches a friend buy a horn bow, shoot a Cossack, move on with everybody to the wagon
## fort, and shake the colonel's hand.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host 1648: %s" % ["ok  " if ok else "BAD ", what])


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
	var bow: int = lv._index("hornbow")
	say(await until(func() -> bool: return lv._kits.has(pid), 15), "the friend's level is ready")
	say(await until(func() -> bool: return lv._kits.has(pid) and lv._kits[pid]["arms"].has(bow), 25), "they bought a horn bow, and paid for it (%s gold left)" % str(t._gold.get(pid, "?")))
	var before: int = lv._killed
	var at: Vector3 = lv.place_of(id)
	var foe: Node3D = lv._spawn("cossack", Vector2(at.x, at.z - 7.0), 0.2)
	foe.hunt = false
	foe.hp = 30.0
	foe.d = foe.d.duplicate()
	foe.d["dmg"] = 0
	say(await until(func() -> bool: return lv._killed > before, 25), "they shot down a Cossack I made in front of them")
	say(int(t._gold.get(pid, 0)) >= 13, "and got their gold for it (%d)" % int(t._gold.get(pid, 0)))
	lv._begin(3)
	say(lv._area == 3, "the wagon fort has its own paths")
	await get_tree().create_timer(3.0).timeout
	var E: Script = lv.Era
	var c: Node3D = lv._spawn("ataman", E.FORT + Vector2(E.FORT_R + 9.0, 0), 0.5)
	lv._colonel = c.id
	lv._max[c.id] = c.hp
	lv._yield()
	say(int(lv.view.get("colonel", 0)) == c.id, "the colonel throws his sabre down and asks to talk")
	say(await until(func() -> bool: return lv._shook, 40), "my friend went out and shook his hand")
	await get_tree().create_timer(2.0).timeout
	_end()


func _end() -> void:
	print("RESULT host 1648: %d BAD" % bad)
	get_tree().quit()
