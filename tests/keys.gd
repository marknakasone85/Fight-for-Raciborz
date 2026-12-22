extends Node
## Do the keys do what the screen says? (tests/game.pl 30 --headless --path . -- --test=keys --level=1920) Presses W, A, S, D and the arrows, one by one, then the weapons (1, 2, wheel), the bigger map,
## hiding the keys, the mission page (and that the game stops while you read it, and goes on), and that every page of the menu opens.
var town: Node3D
var bad := 0
func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("ok   " if ok else "BAD  ", what)
func tap(k: int) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().create_timer(0.12, true, false, true).timeout
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.0).timeout
	town.level.god = true
	var w: CharacterBody3D = town.walker
	for q: Array in [[KEY_W, Vector3.FORWARD], [KEY_S, Vector3.BACK], [KEY_A, Vector3.LEFT], [KEY_D, Vector3.RIGHT], [KEY_UP, Vector3.FORWARD], [KEY_DOWN, Vector3.BACK], [KEY_LEFT, Vector3.LEFT], [KEY_RIGHT, Vector3.RIGHT]]:
		w.place(town.level._home() + Vector3.UP * 0.3, 0.0)
		await get_tree().create_timer(0.3).timeout
		var from := w.global_position
		for down: bool in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = q[0]
			e.keycode = q[0]
			e.pressed = down
			Input.parse_input_event(e)
			await get_tree().create_timer(0.7 if down else 0.1).timeout
		var went := (w.global_position - from).dot(q[1])
		bad += int(went < 0.8)
		print("%s %s moved me %.1f m" % ["ok  " if went >= 0.8 else "BAD ", OS.get_keycode_string(q[0]), went])
	var arms: Node3D = w.arms
	w.set_process_unhandled_input(true)                # (off in tests, so that they never touch the real mouse)
	arms.set_process_unhandled_input(true)
	var hud: CanvasLayer = town.hud
	for i in [0, 1]:                                       # two weapons to choose from
		if not arms.owned.has(i):
			arms.owned.append(i)
	if (town.level.kit["arms"] as Array).is_empty():         # (the Fall begins with empty hands: nothing to change to)
		town.level.kit["arms"] = [0, 1]
	arms.take(arms.owned[0])
	await get_tree().create_timer(0.6).timeout
	await tap(KEY_2)
	say(arms.now == arms.owned[1], "2 takes the second weapon")
	await get_tree().create_timer(0.6).timeout
	await tap(KEY_1)
	say(arms.now == arms.owned[0], "1 takes the first")
	await get_tree().create_timer(0.6).timeout
	await tap(KEY_E)
	say(arms.now == arms.owned[1], "E takes the next")
	await tap(KEY_M)
	say(hud._map.big, "M makes the map bigger")
	await tap(KEY_M)
	say(not hud._map.big, "and small again")
	var had := bool(Profile.data["keys"])
	await tap(KEY_H)
	say(bool(Profile.data["keys"]) != had, "H hides the keys")
	await tap(KEY_H)
	say(bool(Profile.data["keys"]) == had, "and shows them")
	for k: int in [KEY_TAB, KEY_ESCAPE]:
		await tap(k)
		say(hud.paused() and get_tree().paused and hud._page != null and not town.level.screen.visible, "%s opens the menu and the game stops" % OS.get_keycode_string(k))
		for page: String in ["how", "settings", "mission"]:
			hud._open(page)
			await get_tree().process_frame
			say(hud._page.get_child(0).get_child_count() == 1, "the page: " + page)
		await tap(k)
		say(not hud.paused() and not get_tree().paused and town.level.screen.visible, "and again: on with the game")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
