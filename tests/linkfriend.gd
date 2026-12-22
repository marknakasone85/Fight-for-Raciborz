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
	say(await until(func() -> bool: return get_tree().current_scene and get_tree().current_scene.get("together") and get_tree().current_scene.together._welcomed, 25), "the host let me in")
	match c:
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
