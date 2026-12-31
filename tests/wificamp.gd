extends Node
## Both halves of tests/wificamp.sh: the host (who clears the guards away) and the friend (who cuts the chain and counts who runs past).
var town: Node3D
var bad := 0
var me := ""
const I := 3                       # the roundabout by the bridge


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s 2032: %s" % ["ok  " if ok else "BAD ", me, what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func inside_wire(lv: Node) -> int:
	var c: Dictionary = lv.CAMPS[I]
	return lv.fighters.values().filter(func(f: Node3D) -> bool: return is_instance_valid(f) and f.kind in ["man", "woman"] and absf(f.global_position.x - c["at"].x) < c["w"] * 0.5 and absf(f.global_position.z - c["at"].y) < c["d"] * 0.5).size()


func _ready() -> void:
	me = "host" if Settings.has_arg("host") else "friend"
	if me == "host":
		await _host()
	else:
		await _friend()
	print("RESULT %s 2032: %d BAD" % [me, bad])
	await get_tree().create_timer(1.5 if me == "friend" else 0.2).timeout
	get_tree().quit()


func _host() -> void:
	var lv: Node = town.level
	var t: Node = town.together
	say(await until(func() -> bool: return t.people.size() == 1, 45), "a friend arrived")
	if t.people.is_empty():
		return
	var pid := Net.player_pid(t.people.keys()[0])
	say(await until(func() -> bool: return lv._kits.has(pid), 15), "their level is ready")
	say(await until(func() -> bool: return int(lv._camps[I]["st"]) == 1, 20), "they walked up to the camp, and there's somebody in it")
	await get_tree().create_timer(1.5).timeout
	for id: int in lv._camps[I]["guards"].duplicate():
		if lv.fighters.has(id):
			lv._take(id, 9999.0, Vector3.FORWARD, 1)
	say(await until(func() -> bool: return lv._cleared(I), 10), "the guards are gone")
	say(await until(func() -> bool: return lv._opened(I), 20), "the friend cut the chain")
	say(await until(func() -> bool: return int(lv._camps[I]["st"]) == 4, 50), "everybody's out: %d" % lv._saved)
	lv._begin(3)
	await get_tree().create_timer(1.0).timeout
	say(town.era.gate_shut > 0.5 and lv._kits[pid]["arms"].has(lv._index("komar")), "the siege: the barricade's in the gate, the friend has rockets")
	lv._step = 10
	say(await until(func() -> bool: return lv._foes() >= 8, 10), "here they come: %d" % lv._foes())
	await get_tree().create_timer(5.0).timeout
	lv.hit_gate(99999.0)
	say(town.era.gate_shut < 0.5, "the barricade's gone")
	await get_tree().create_timer(4.0).timeout


func _friend() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	say(await until(func() -> bool: return int(lv.view["stage"]) == 1 and lv.kit["arms"].size() > 0, 25), "I'm in the first part, with my weapons")
	var b: Dictionary = lv._built[I]
	var g: Vector2 = b["gate"] + b["out"] * 2.4
	w.place(Vector3(g.x, town.floor_at(g.x, g.y) + 0.2, g.y), PI)
	say(await until(func() -> bool: return inside_wire(lv) >= 18, 20), "I see people behind the wire: %d" % inside_wire(lv))
	say(lv._bodies[I].collision_layer == 1, "the gate's shut")
	say(await until(func() -> bool: return lv._cleared(I), 25), "nobody guards it any more")
	w.place(Vector3(g.x, town.floor_at(g.x, g.y) + 0.2, g.y), PI)
	await get_tree().create_timer(0.6).timeout
	lv.interact()
	say(await until(func() -> bool: return lv._opened(I), 8), "F cut the chain")
	say(lv._bodies[I].collision_layer == 0, "and I can walk in")
	say(await until(func() -> bool: return inside_wire(lv) <= 1, 45), "they've all run past me: %d left" % inside_wire(lv))
	say(await until(func() -> bool: return int(lv.view["stage"]) == 3, 40), "the siege")
	say(await until(func() -> bool: return town.era.gate_shut > 0.5 and lv.kit["arms"].has(lv._index("komar")), 10), "the barricade's shut and I've got the rocket launcher")
	say(await until(func() -> bool: return lv.fighters.values().filter(func(f: Node3D) -> bool: return is_instance_valid(f) and f.d["side"] == 1).size() >= 8, 20), "I see them coming")
	say(await until(func() -> bool: return town.era.gate_shut < 0.5, 25), "I see the barricade break")
