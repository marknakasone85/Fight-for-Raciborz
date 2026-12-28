extends "res://tests/friend.gd"
## The friend's half of tests/badwifi.sh: --case=stall|bye|ghost|ages|treat
var _had := {}
func _ready() -> void:
	await get_tree().process_frame
	for k: String in ["test", "join", "host", "find"]:       # (the next page would start all this again)
		_had[k] = Settings.args.has(k)
		Settings.args.erase(k)
	reparent(get_tree().root)
	var t: Node = town.together
	var c := Settings.arg("case")
	if c == "knock":
		await _knock()
		await _end()
		return
	say(await until(func() -> bool: return get_tree().current_scene and get_tree().current_scene.get("together") and get_tree().current_scene.together._welcomed, 25), "the host let me in")
	match c:
		"frozen":                                # one of the two computers stood still for 40 s loading its first town
			await get_tree().create_timer(8.0).timeout
			say(Net.is_online() and t.people.has(1), "and 8 s later I'm still in, with the host")
		"stall":
			say(await until(func() -> bool: return Net.silence() > 3.2, 25), "the Wi-Fi died")
			await get_tree().create_timer(0.4).timeout
			var shown: String = town.level.screen._note.text if town.level else town.hud._with.text
			say("3 s" in shown or "4 s" in shown, "the screen says so (%s)" % shown)
			say(await until(func() -> bool: return Net.silence() < 0.5, 20), "it came back")
			await get_tree().create_timer(1.0).timeout
			say(Net.is_online() and t.people.has(1), "and I'm still in the game")
		"bye":
			say(await until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.name == "Menu", 20), "the host left, and I'm back at the first screen")
			say("closed the game" in Net.last_status, "it says why (%s)" % Net.last_status)
		"ghost":
			if _had["find"]:
				say(await until(func() -> bool: return town.gold == 7, 10), "one press on Join again, and my gold is there (%d)" % town.gold)
				await get_tree().create_timer(2.0).timeout
			else:
				await get_tree().create_timer(2.0).timeout
				print("DYING")
				OS.kill(OS.get_process_id())
		"treat":
			say(await until(func() -> bool: return t.people.has(1), 10), "I can see the host")
			await get_tree().create_timer(1.5).timeout
			t.treat("milkbar")
			say(await until(func() -> bool: return town.gold > 0 and town.gold < 20, 15), "I paid for my pierogi (%d left)" % town.gold)
		"rude":
			say(await until(func() -> bool: return t.people.has(1), 10), "I can see the host")
			await get_tree().create_timer(0.5).timeout
			say(not str(Net.players).contains("pid"), "I'm not told anybody's own number (%s)" % str(Net.players))
			var s: Node = town.get_node("Street")
			var me: Vector3 = town.walker.global_position
			for i in 40:                             # huge, broken, in the sky, and all of them at once
				t._c_car.rpc_id(1, i, Transform3D(Basis().scaled(Vector3.ONE * 100000.0), me), false)
				t._c_car.rpc_id(1, i, Transform3D(Basis(Vector3(NAN, 0, 0), Vector3.UP, Vector3.BACK), me), true)
				t._c_car.rpc_id(1, i, Transform3D(Basis(), me + Vector3.UP * 300.0), true)
			var near := 0
			for i in s.parked.size():
				near = i if s.parked[i]["t"].origin.distance_to(me) < s.parked[near]["t"].origin.distance_to(me) else near
			town.walker.global_position = s.parked[near]["t"].origin + Vector3(2, 0.5, 0)
			await get_tree().create_timer(0.6).timeout
			t._c_car.rpc_id(1, near, s.parked[near]["t"], true)      # and one properly, then gone without a word
			for i in 200:
				t._c_hello.rpc_id(1, 99999999)
				t._c_use.rpc_id(1, 99999 - i)
			await get_tree().create_timer(1.5).timeout
			say(Net.is_online(), "the host is still there")
		"rudelevel":
			say(await until(func() -> bool: return town.level.brought_in > 0, 15), "I'm in the level")
			await get_tree().create_timer(2.0).timeout
			for i in 60:
				town.level._c_ready.rpc_id(1)
				for k in 3:
					town.level._c_trap.rpc_id(1, "grenade", town.walker.global_position + Vector3(3, 0, 0), 0.0)
			await get_tree().create_timer(2.0).timeout
			say(int(town.level.kit["traps"].get("grenade", 0)) <= 3, "no more grenades than I was given (%s)" % str(town.level.kit["traps"]))
		"ages":
			var seen := {}
			var end := Time.get_ticks_msec() + 60000
			while Time.get_ticks_msec() < end:
				var now: Node = get_tree().current_scene
				if now and now.get_node_or_null("Ages"):
					seen[now.get_node("Ages").n + 1] = true
					if now.get_node("Ages").over:
						break
				await get_tree().create_timer(0.1).timeout
			town = get_tree().current_scene
			say(seen.size() >= 3 and seen.has(8), "the pages turned for me too %s" % str(seen.keys()))
			say(town.get_node_or_null("Ages") != null and town.get_node("Ages").over and town.hud.visible, "and at the end I can walk about")
			say(await until(func() -> bool: return town.together.people.has(1), 10), "with the host beside me")
	await _end()


## Never let in: the wrong version again and again, and a dozen connections that say nothing
func _knock() -> void:
	var peer := ENetMultiplayerPeer.new()
	peer.create_client("127.0.0.1", int(Settings.arg("knock-port")))
	multiplayer.multiplayer_peer = peer
	say(await until(func() -> bool: return peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, 10), "I'm at the door")
	for i in 400:
		Net._register.rpc_id(1, "Rude\nname", Net.TAG, "r0", "x", "")
	await get_tree().create_timer(2.0).timeout
	var idle := []
	for i in 12:
		var e := ENetConnection.new()
		e.create_host(1)
		e.connect_to_host("127.0.0.1", int(Settings.arg("knock-port")), 3, 1000 + i)
		idle.append(e)
	var end := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < end:
		for e: ENetConnection in idle:
			e.service()
		await get_tree().process_frame
