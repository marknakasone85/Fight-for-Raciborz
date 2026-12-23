extends Node
## One half of tests/wififall.sh: hosts the Fall (phase 0), watches a friend load the handcart, get the rifle, fight, see
## one of ours fall (rage), carry a wounded soldier, go down with him, and get up.

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host fall: %s" % ["ok  " if ok else "BAD ", what])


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
	say(await until(func() -> bool: return (lv.view.get("cart", []) as Array).size() >= 1, 25), "they put something on the handcart (%s)" % [lv.view.get("cart", [])])
	lv._begin(2)
	say(await until(func() -> bool: return lv._kits[pid]["arms"].has(lv._index("grot")), 10), "on ul. Bosacka they've got the Grot")
	await get_tree().create_timer(1.5).timeout
	var before: int = lv._killed
	var at: Vector3 = lv.place_of(id)
	for f: Node3D in lv.fighters.values():          # (the rear guard would get there first)
		if f.kind == "trooper":
			f.post = Vector3(830, 0, -330)
			f.global_position = Vector3(830, town.floor_at(830, -330), -330)
	var foe: Node3D = lv._spawn("soldier", Vector2(at.x, at.z - 4.0), 0.2)
	foe.hunt = false
	foe.hp = 30.0
	foe.d = foe.d.duplicate()
	foe.d["dmg"] = 0
	say(await until(func() -> bool: return lv._killed > before, 20), "they shot a soldier I put in front of them")
	say(int(t._gold.get(pid, 0)) >= 29, "and got their gold for it (%d)" % int(t._gold.get(pid, 0)))
	var komar: int = lv._index("komar")
	var his: Dictionary = lv._kit_of(id)
	his["arms"].append(komar)
	lv._give(id, his, komar)
	at = lv.place_of(id)
	var way := Vector3(0, 0, -20)
	for a in 16:                                      # where there's room for an armoured car
		var d := Vector3(cos(TAU * a / 16.0), 0, sin(TAU * a / 16.0)) * 20.0
		if lv.sees(at + Vector3.UP * 1.6, at + d + Vector3.UP * 1.4):
			way = d
	var car: Node3D = lv._spawn("scout", Vector2(at.x + way.x, at.z + way.z), 0.1)
	car.d = car.d.duplicate()
	car.d["dmg"] = 0
	car.d["speed"] = 0.0
	var whole: float = car.hp
	say(await until(func() -> bool: return not is_instance_valid(car) or car.hp < whole - 300.0, 15), "their first rocket hit the armoured car")
	say(await until(func() -> bool: return not is_instance_valid(car) or car.down, 15), "and the next ones stopped it")
	lv._leave_food(lv.place_of(id), "arm:ak")
	say(await until(func() -> bool: return lv._kit_of(id)["arms"].has(lv._index("ak")), 12), "they picked up the rifle somebody dropped")
	lv._leave_food(lv.place_of(id), "ammo")
	say(await until(func() -> bool: return int(lv._kit_of(id).get("good", 0)) == 20, 12), "and the good ammunition")
	lv.at_work(id, "Dig the first bed (stay with it)", 3.0, Vector2(1, 1))
	lv.at_work(1, "F   Hammer it straight", 3.0, Vector2(2, 2))
	await get_tree().create_timer(0.8).timeout
	say(t.people[id].folk.working == "dig", "I see them digging")
	say(town.walker.arms.doing != null and town.walker.arms.doing.words == "Hammer it straight", "and I've got a hammer in my hand")
	await get_tree().create_timer(1.5).timeout
	lv.at_work(id)
	lv.at_work(1)
	await get_tree().create_timer(0.3).timeout
	say(t.people[id].folk.working == "", "they've stopped")
	at = lv.place_of(id)
	var ours: Node3D = lv._spawn("trooper", Vector2(at.x + 3.0, at.z), 0.2)
	lv._take(ours.id, 999.0, Vector3.RIGHT, 0)
	say(await until(func() -> bool: return lv._rage_of(id) > 10.0, 5), "seeing one of ours fall made them angry (rage %d)" % int(lv._rage_of(id)))
	lv._step = 3
	lv._t = 999.0
	say(await until(func() -> bool: return int(lv.view.get("fallback", 0)) == 1, 5), "the fall-back is on")
	say(await until(func() -> bool: return (lv.view["carrying"] as Array).has(id), 25), "they picked up a wounded soldier")
	await get_tree().create_timer(2.0).timeout                # (time for them to see it)
	var hitter: Node3D = lv._spawn("soldier", Vector2(840, -330), 0.2)
	hitter.hunt = false
	lv.blow(hitter, id, 500.0)
	say(await until(func() -> bool: return lv._downs.has(id), 10), "they went down when hit hard")
	say(not (lv.view["carrying"] as Array).has(id) and int(lv.view["wounded"].min()) == 0, "and the wounded man was left on the ground")
	say(await until(func() -> bool: return not lv._downs.has(id), 20), "and they got up again")
	await get_tree().create_timer(2.0).timeout
	_end()


func _end() -> void:
	print("RESULT host fall: %d BAD" % bad)
	get_tree().quit()
