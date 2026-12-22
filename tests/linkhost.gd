extends "res://tests/host.gd"
## The host's half of tests/badwifi.sh: --case=stall|bye|ghost|ages|treat|crowd
var _had := {}
func _ready() -> void:
	await get_tree().process_frame
	for k: String in ["test", "join", "host", "find"]:       # (the next page would start all this again)
		_had[k] = Settings.args.has(k)
		Settings.args.erase(k)
	reparent(get_tree().root)                    # (still there when the next page loads)
	var t: Node = town.together
	if Settings.arg("case") == "ages":
		await _ages()
		return
	var c := Settings.arg("case")
	if c == "knock":                             # somebody outside the door
		var peak := 0
		var last := []
		var end := Time.get_ticks_msec() + 14000
		while Time.get_ticks_msec() < end:
			last.append(multiplayer.get_peers().size())          # (what lasts half a second: they all come in at once)
			if last.size() > 30:
				last.pop_front()
				peak = maxi(peak, last.min())
			await get_tree().process_frame
		var f := FileAccess.open(Net.log_path(), FileAccess.READ)
		var lines := f.get_as_text().get_slice("---- The Fight", f.get_as_text().get_slice_count("---- The Fight") - 1).count("Turned somebody away")
		say(lines >= 1 and lines <= 3, "told no once, not hundreds of times (%d lines in the log)" % lines)
		say(peak >= 3 and peak <= 7, "one computer can't fill the seats (%d connections at most)" % peak)
		say(Net.players.size() == 1, "and nobody got in")
		_end()
		return
	say(await until(func() -> bool: return t.people.size() == 1, 60), "a friend arrived")
	match c:
		"frozen":
			await until(func() -> bool: return t.people.is_empty(), 30)
		"stall":
			await until(func() -> bool: return t.people.is_empty(), 45)
		"bye":
			await get_tree().create_timer(2.0).timeout
			Net.leave()
			await get_tree().create_timer(1.5).timeout
		"ghost":                                 # their computer dies; they come back before we've noticed
			var pid := Net.player_pid(t.people.keys()[0])
			var old: int = t.people.keys()[0]
			t._gold[pid] = 7
			say(await until(func() -> bool: return t.people.size() == 1 and not t.people.has(old), 45), "the friend is back, and only once")
			say(Net.players.size() == 2 and int(t._gold.get(pid, 0)) == 7, "their old self is gone, their gold isn't")
			await until(func() -> bool: return t.people.is_empty(), 30)
		"treat":
			t._gold[Net.player_pid(t.people.keys()[0])] = 20
			say(await until(func() -> bool: return int(t._gold.values()[0]) < 20, 25), "they bought pierogi, and I took the gold (%s left)" % str(t._gold.values()[0]))
			await until(func() -> bool: return t.people.is_empty(), 30)
		"rude":                                  # somebody who plays by none of the rules (today's town: the cars)
			var s: Node = town.get_node("Street")
			var before := []
			for i in 40:
				before.append(s.parked[i]["t"])
			await until(func() -> bool: return t.people.is_empty(), 40)
			await get_tree().create_timer(0.5).timeout
			var ok_ := true
			var moved := 0
			for i in s.parked.size():
				var x: Transform3D = s.parked[i]["t"]
				ok_ = ok_ and x.is_finite() and absf(x.basis.determinant() - 1.0) < 0.01 and x.origin.y < 60.0
				moved += 1 if i < 40 and x != before[i] else 0
			say(ok_, "no car is huge, broken or in the sky")
			say(moved <= 1, "cars far away from them stayed where they were (%d moved)" % moved)
			say(t._drivers.is_empty() and not s.parked.any(func(q: Dictionary) -> bool: return q.get("taken", false)), "the car they were in is free again")
			say(town.walker.global_position.y < 60.0, "and I'm still on the ground (%.0f m)" % town.walker.global_position.y)
		"rudelevel":
			var most := 0
			var given := 0
			while not t.people.is_empty():
				given = maxi(given, int(town.level._kit_of(t.people.keys()[0])["traps"].get("grenade", 0)))
				most = maxi(most, town.level._traps.size())
				await get_tree().process_frame
			say(given == 3, "they were given three grenades (%d)" % given)
			say(most >= 1 and most <= 3, "grenades: only the ones they were given (%d at once)" % most)
	_end()


func _ages() -> void:
	if true:
		if true:
			say(await until(func() -> bool: return get_tree().current_scene and get_tree().current_scene.get("together") and get_tree().current_scene.together.people.size() == 1, 45), "a friend arrived")
			var last := func() -> bool: return get_tree().current_scene and get_tree().current_scene.get_node_or_null("Ages") and get_tree().current_scene.get_node("Ages").over
			say(await until(last, 60), "the ending played to the end")
			town = get_tree().current_scene
			say(await until(func() -> bool: return town.together.people.size() == 1, 15), "and my friend is standing here with me")
			await get_tree().create_timer(2.0).timeout
	_end()
