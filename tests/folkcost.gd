extends Node
## What the townspeople cost (--test=folkcost --level=1920 --stage=1 [--war], a window, nothing else running): with them and without them, taking turns, five times; graphics card and processor apart.
var town: Node3D
func _ready() -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await get_tree().create_timer(6.0).timeout
	var lv: Node = town.level
	var t: Node3D = lv.get_node("Townsfolk")
	lv.god = true
	town.walker.rotation.y = float(Settings.arg("turn", "0.6"))
	var g := {true: [], false: []}
	var c := {true: [], false: []}
	var out := 0
	for k in 10:
		var on := k % 2 == 0
		t.visible = on
		t.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		if on and Settings.has_arg("war"):
			t._alarm = 60.0
			t._foes = PackedVector3Array([town.walker.global_position + Vector3(30, 0, 0)])
			t._look_t = 99.0
			t._scare(town.walker.global_position)
		for i in 60:
			var t0 := Time.get_ticks_usec()
			if on:
				t.propagate_call("_process", [0.016])
			var t1 := Time.get_ticks_usec()
			RenderingServer.force_draw(false)
			if i > 14:
				g[on].append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
				c[on].append((t1 - t0) / 1000.0)
			if i % 12 == 11:
				await get_tree().process_frame
		out = maxi(out, t._busy())
	for on: bool in [true, false]:
		g[on].sort()
		c[on].sort()
	print("%d people: graphics card %.2f ms with them, %.2f without; processor %.2f ms a frame, the slowest %.1f" % [out, g[true][g[true].size() / 2], g[false][g[false].size() / 2], c[true][c[true].size() / 2], c[true][-1]])
	get_tree().quit()
