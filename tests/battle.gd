extends Node
## What a real battle costs, processor and graphics card apart (--test=battle --level=fall --stage=1 [--n=30], a window, --disable-vsync before the --, nothing else running): thirty enemies who think, run and shoot, ten metres to forty off.
## --parts: the same with one thing switched off at a time.
var town: Node3D

func _measure(n: String) -> void:
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for i in 20:
		await get_tree().process_frame
	var g: Array = []
	var c: Array = []
	var p: Array = []
	var ph: Array = []
	var fr: Array = []
	var last := Time.get_ticks_usec()
	for i in 240:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		fr.append((now - last) / 1000.0)
		last = now
		g.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		c.append(RenderingServer.viewport_get_measured_render_time_cpu(rid) + RenderingServer.get_frame_setup_time_cpu())
		p.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		ph.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	for a: Array in [g, c, p, ph, fr]:
		a.sort()
	print("%-34s frame %5.1f ms (%d fps), slowest of 100: %.1f | graphics %.1f | drawing cpu %.1f | scripts %.1f | physics %.1f | draws %d, %d k triangles, %d fighters" % [n, fr[120], int(1000.0 / fr[120]), fr[237], g[120], c[120], p[120], ph[120],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, town.level.fighters.size()])

func _ready() -> void:
	Engine.max_fps = 0
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	await get_tree().create_timer(4.0).timeout
	var p := Vector3(-10, town.floor_at(-10, 24) + 0.3, 24)
	w.place(p, 0.0)
	await get_tree().create_timer(1.0).timeout
	await _measure("the stage as it begins")
	for i in int(Settings.arg("n", "30")):
		var at := Vector2(-10 + (i % 10 - 4.5) * 3.0, 12 - (i / 10) * 10.0)
		var f: Node3D = lv._spawn("soldier", at, 0.5)
		if f:
			f.hp = 1.0e6
			f.hunt = true
	await get_tree().create_timer(2.0).timeout
	await _measure("a battle")
	await _measure("a battle, a bit later")
	if Settings.has_arg("parts"):
		town.sun.shadow_enabled = false
		await _measure("without shadows")
		town.sun.shadow_enabled = true
		var far: float = town.sun.directional_shadow_max_distance
		town.sun.directional_shadow_max_distance = 120.0
		await _measure("shadows only to 120 m")
		town.sun.directional_shadow_max_distance = far
		for f: Node3D in lv.fighters.values():
			f.set_process(false)
			f.set_physics_process(false)
		await _measure("everybody stands still (no thinking)")
		for f: Node3D in lv.fighters.values():
			if f.folk:
				f.folk.set_process(false)
		await _measure("  and no arms and legs moving")
		for f: Node3D in lv.fighters.values():
			f.visible = false
		await _measure("  and nobody drawn")
		lv.set_process(false)
		lv.set_physics_process(false)
		await _measure("  and no level")
	get_tree().quit()
