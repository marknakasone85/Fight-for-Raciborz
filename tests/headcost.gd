extends Node
## Old heads against new, taking turns, so that whatever else the computer is doing hits both the same (--test=headcost [--n=40], a window, --disable-vsync before the --): milliseconds of the graphics card's time.
var town: Node3D
func _ready() -> void:
	Engine.max_fps = 0
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	await get_tree().create_timer(2.0).timeout
	w.look_from(Vector3(-10, town.floor_at(-10, 24) + 1.6, 24), 0.0, -0.03)
	var F: GDScript = load("res://scripts/folk.gd")
	var sets: Array = [[], [], []]                     # nobody, painted heads, real heads
	for k in 2:
		if k == 0:
			Settings.args["old-heads"] = ""
			Settings.args["old-bodies"] = ""
		else:
			Settings.args.erase("old-heads")
			Settings.args.erase("old-bodies")
		F._made.clear()
		var t := Time.get_ticks_usec()
		for i in int(Settings.arg("n", "40")):
			var f: Node3D = F.new()
			f.setup(["soldier", "trooper", "today", "today_w"][i % 4], i, "ru" if i % 4 == 0 else "")
			town.add_child(f)
			var x := -10.0 + (i % 8 - 3.5) * 1.1
			var z := 20.0 - (i / 8) * 1.6
			f.global_position = Vector3(x, town.floor_at(x, z), z)
			f.rotation.y = PI
			sets[k + 1].append(f)
		print("%s: made in %d ms" % [["painted", "real"][k], (Time.get_ticks_usec() - t) / 1000])
	var got: Array = [[], [], []]
	for turn in 8:
		for k in 3:
			for j in 3:
				for f: Node3D in sets[j]:
					f.visible = j == k
			for i in 4:                                     # (drawn without showing it: with the screen asleep a window gets one picture a second)
				RenderingServer.force_draw(false)
			for i in 10:
				RenderingServer.force_draw(false)
				got[k].append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	for k in 3:
		got[k].sort()
		print("%-14s %.2f ms (a quarter of the time under %.2f)" % [["nobody", "painted heads", "real heads"][k], got[k][got[k].size() / 2], got[k][got[k].size() / 4]])
	get_tree().quit()
