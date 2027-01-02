extends Node
## How it came to 2032 (--test=prologue --level=pocket --stage=1, a window): three pictures of each of its fifteen pictures, shots/prologue_1a.jpg ...; without a window: do they play, and is the town as it was afterwards?
## --last: the scenes at the end: who built Liberty, where it's taken out and forbidden and the robots' pierogi (epilogue_1a ...).  --mast: Harmonia's mast on the Rynek instead, before and after (--stage=4).
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.5).timeout
	var lv: Node = town.level
	lv.god = true
	var head := DisplayServer.get_name() == "headless"
	var snap := func(n: String) -> void:
		if not head:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/shots/%s.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.9)
	if Settings.has_arg("mast"):
		lv._clear(false)
		var c := Camera3D.new()
		town.add_child(c)
		c.current = true
		for q: Array in [["mast_far", Vector3(-22, 4, 66), Vector3(4, 8, 45), 0], ["mast_near", Vector3(6.5, 2.0, 51.0), Vector3(4, 3.0, 45), 0], ["mast_top", Vector3(-3, 9, 52), Vector3(4, 12.0, 45), 0], ["mast_off", Vector3(-3, 7, 55), Vector3(4, 10.0, 45), 1]]:
			var y: float = town.floor_at(4, 45)
			c.global_position = q[1] + Vector3.UP * y
			c.look_at(q[2] + Vector3.UP * y)
			if q[3] == 1:
				lv._show({"mast": 2})
				await get_tree().create_timer(4.0).timeout
			await get_tree().create_timer(0.6).timeout
			await snap.call(q[0])
		get_tree().quit()
		return
	var env: Environment = town._env.environment
	var was := [env.ambient_light_energy, env.fog_density, town.sun.visible, env.ambient_light_source]
	var l: Array = load("res://scripts/harmonia.gd").epilogue(lv) if Settings.has_arg("last") else load("res://scripts/harmonia.gd").prologue(lv)
	lv.cut.play(l)
	var ok: bool = l.size() == (7 if Settings.has_arg("last") else 15)
	var worst := 0.0
	for i in mini(l.size(), int(Settings.arg("to", "99"))):
		if i + 1 < int(Settings.arg("from", "1")):          # (--from=5 --to=8: only those)
			lv.cut._next = true
			await get_tree().process_frame
			await get_tree().process_frame
			continue
		var s: float = l[i]["secs"]
		for k in (6 if Settings.has_arg("more") else 3):          # (--more: six pictures of each)
			var left: float = s * ([0.10, 0.16, 0.16, 0.16, 0.16, 0.16] if Settings.has_arg("more") else [0.12, 0.38, 0.40])[k]
			while left > 0.0:
				await get_tree().process_frame
				left -= get_process_delta_time()
				if k > 0:
					worst = maxf(worst, get_process_delta_time())
			await snap.call(("epilogue" if Settings.has_arg("last") else "prologue") + "_%d%s" % [i + 1, "abcdef"[k]])
		ok = ok and lv.cut.playing and (lv.cut._cam.global_position.y > 400.0) == (i != 8 and not (Settings.has_arg("last") and i > 2))
		lv.cut._next = true
		await get_tree().process_frame
		await get_tree().process_frame
	if Settings.has_arg("to"):
		print("ok   PROLOGUE: pictures up to %s, slowest frame %d ms" % [Settings.arg("to", ""), int(worst * 1000)])
		get_tree().quit()
		return
	for i in 10:
		await get_tree().process_frame
	ok = ok and not lv.cut.playing and was == [env.ambient_light_energy, env.fog_density, town.sun.visible, env.ambient_light_source]
	print("%s PROLOGUE: %d scenes, slowest frame %d ms, %s" % ["ok  " if ok else "BAD ", l.size(), int(worst * 1000), "over, and the town's as it was" if ok else "something's left over"])
	get_tree().quit()
