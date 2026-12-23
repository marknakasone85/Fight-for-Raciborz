extends "res://tests/friendstory.gd"
## The other half of tests/wifihigh.sh
func _ready() -> void:
	await get_tree().process_frame
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	say(await until(func() -> bool: return lv._let_in, 30), "the host let me in")
	if town.level_name == "dragon":
		var smok := func() -> Node3D:
			for id: int in lv.fighters:
				if lv.fighters[id].kind == "smok":
					return lv.fighters[id]
			return null
		say(await until(func() -> bool: return smok.call() != null, 30), "I see the dragon")
		say((town.era.things["sheep"] as Array).map(func(m: Node3D) -> bool: return m.visible) == [true, false, true], "and two of the three sheep")
		var f: Node3D = smok.call()
		say(await until(func() -> bool: return is_instance_valid(f) and f.beast._parts["mouth"][0].get_node("Fire").emitting, 15), "I see his fire")
		say(await until(func() -> bool: return is_instance_valid(f) and f.beast._full > 0.0, 15), "his belly swells")
		say(await until(func() -> bool: return is_instance_valid(f) and f.down and f.beast._dead, 15), "and he bursts, here too")
		print("RESULT friend high: %d BAD" % bad)
		get_tree().quit()
		return
	say(await until(func() -> bool: return (lv.view.get("nests", []) as Array).size() >= 2 and town.high._nests.size() >= 2, 30), "I see their planks and sandbags")
	var q: Array = lv.view["nests"][0]
	say(await until(func() -> bool: return lv.fighters.has(int(q[4])) and absf(lv.fighters[int(q[4])].global_position.y - float(q[1])) < 0.6, 10), "and one of them lying there, up on the roof")
	var foot: Vector2 = town.high.LOOKOUTS[0]["foot"]
	w.place(Vector3(foot.x, town.floor_at(foot.x, foot.y) + 0.2, foot.y), 0.0)
	await get_tree().create_timer(0.6).timeout
	say(lv.offer().size() > 0 and lv.offer()[0] == "climb", "F would take me up (%s)" % str(lv.offer()))
	lv.interact()
	await get_tree().create_timer(1.5).timeout
	say(town.high.up(w.global_position), "I'm up")
	var shot := false
	for n: Array in lv.view["nests"]:                        # (whichever I see; from the ground if I see none from here)
		var f: Node3D = lv.fighters.get(int(n[4]))
		if f == null or f.down:
			continue
		if not lv.sees(w.cam.global_position, f.heart()):
			continue
		for k in 12:
			lv._c_strike.rpc_id(1, int(n[4]), lv._index("wz29"), Vector3.FORWARD, false)
			await get_tree().create_timer(0.4).timeout
			if not is_instance_valid(f) or f.down:
				shot = true
				break
		if shot:
			break
	if not shot:
		lv.interact()
		var n: Array = lv.view["nests"][0]
		var v: Vector3 = lv.vantage(Vector3(n[0], n[1], n[2]), w.global_position, 60.0)
		w.place(v + Vector3.UP * 0.2, 0.0)
		await get_tree().create_timer(1.0).timeout
		for k in 12:
			lv._c_strike.rpc_id(1, int(n[4]), lv._index("wz29"), Vector3.FORWARD, false)
			await get_tree().create_timer(0.4).timeout
	say(await until(func() -> bool: return lv.view["nests"].any(func(n: Array) -> bool: return not lv.fighters.has(int(n[4])) or not is_instance_valid(lv.fighters[int(n[4])]) or lv.fighters[int(n[4])].down), 15), "one of them is down")
	await get_tree().create_timer(2.0).timeout
	print("RESULT friend high: %d BAD" % bad)
	get_tree().quit()
