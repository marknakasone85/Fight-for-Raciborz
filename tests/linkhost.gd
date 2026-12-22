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
	say(await until(func() -> bool: return t.people.size() == 1, 45), "a friend arrived")
	match c:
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
