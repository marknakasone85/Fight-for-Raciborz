extends Node
## Your hands at work: in a window a picture of every movement (shots/work_<movement>_1.jpg, _2.jpg), then a real task from F to done, with how the fire goes down.
##   tests/game.pl 100 --path . --resolution 800x500 --position 3200,2200 -- --test=working --hud --level=1683 --stage=1
## Headless: only the task: the hands come up, the fire button brings the weapon back, the ring closes, and afterwards the weapon is in your hands again.
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/work_%s.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.88)


func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var D := preload("res://scripts/doing.gd")
	lv.god = true
	lv.screen._scouts_t = 0.01
	if DisplayServer.get_name() != "headless":
		var seen := {}
		w.cam.rotation.x = -0.35
		if Settings.has_arg("only-pics"):
			lv.screen.visible = false
			town.hud.visible = false
			town.era.set_hour("day")
		for t: String in D.HOW:
			var k: String = D.HOW[t][0] + "_" + D.HOW[t][1]
			if seen.has(k):
				continue
			seen[k] = true
			w.arms.work(t, 3.0)
			await get_tree().create_timer(0.75 if not Settings.has_arg("only-pics") else 0.55).timeout
			await snap(k + "_1")
			await get_tree().create_timer(0.36).timeout
			await snap(k + "_2")
		w.arms.work("", 0.0)
	if Settings.has_arg("only-pics"):                      # (in half a minute, by daylight and without the words)
		print("RESULT pictures")
		get_tree().quit()
		return
	for q: String in D.HOW:                                # every one of them can be shown
		w.arms.work(q, 1.0)
		for i in 3:
			await get_tree().process_frame
	w.arms.work("", 0.0)
	await get_tree().create_timer(0.5).timeout
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	var steps: Array = lv.PLAY[lv.view["stage"]]["steps"]
	for i in steps.size():
		if steps[i]["do"] == "use":
			lv._i = i - 1
			lv._next_step()
			break
	var spot: Array = lv.view["spots"][0]
	w.place(Vector3(spot[1], town.floor_at(spot[1], spot[2]) + 0.1, spot[2] + 2.2), 0.0)
	w.cam.rotation.x = -0.30
	await get_tree().create_timer(0.4).timeout
	lv.interact()
	await get_tree().create_timer(0.7).timeout
	var h: Node3D = w.arms.doing
	print("     ", h.words, h.visible, w.arms._hand.visible, w.arms.visible, h._out, h._away, w.arms._snack_t)
	say(h.words != "" and h.visible and not w.arms._hand.visible, "F: the tool's in my hands, the weapon's away (%s)" % h.words)
	say(h.progress() > 0.1 and h.progress() < 0.5, "the ring's at %d%%" % int(h.progress() * 100))
	await snap("task_1")
	w.arms.use()
	await get_tree().create_timer(0.4).timeout
	say(w.arms._hand.visible, "the fire button: the weapon's up at once")
	await get_tree().create_timer(1.5).timeout
	await snap("task_2")
	var n: int = lv.view["spots"].size()
	for i in 80:
		await get_tree().create_timer(0.1).timeout
		if lv.view["spots"].size() < n:
			break
	await get_tree().create_timer(0.5).timeout
	say(lv.view["spots"].size() == n - 1 and h.words == "" and w.arms._hand.visible and (lv.view["work"] as Array).is_empty(), "done: the weapon's back in my hands")
	await snap("task_3")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
