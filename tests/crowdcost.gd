extends Node
## What people cost the graphics card (--test=crowdcost, a window, --disable-vsync before the --, nothing else running): the Rynek empty, then with a crowd of soldiers of 2027 in front of you.
var town: Node3D

func _measure(n: String) -> void:
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for i in 60:
		await get_tree().process_frame
	var g: Array = []
	var c: Array = []
	var t := Time.get_ticks_usec()
	for i in 200:
		await get_tree().process_frame
		g.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		c.append(RenderingServer.viewport_get_measured_render_time_cpu(rid) + Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	var ms := (Time.get_ticks_usec() - t) / 200000.0
	g.sort()
	c.sort()
	print("%-22s %5.1f ms a frame (%d fps)  graphics card %.1f  processor %.1f  draws %d  triangles %d k" % [n, ms, int(1000.0 / ms), g[100], c[100],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])

func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	await get_tree().create_timer(3.0).timeout
	w.look_from(Vector3(-10, town.floor_at(-10, 24) + 1.6, 24), 0.0, -0.03)
	await _measure("empty")
	var Folk: GDScript = load("res://scripts/folk.gd")
	var all: Array = []
	for far: float in [5.0, 30.0]:
		for i in 40:
			var f: Node3D = Folk.new()
			f.setup("soldier" if i % 2 == 0 else "trooper", i, "ru" if i % 2 == 0 else "")
			town.add_child(f)
			var x := -10.0 + (i % 8 - 3.5) * 1.1
			var z := 24.0 - far - (i / 8) * 1.6
			f.global_position = Vector3(x, town.floor_at(x, z), z)
			f.rotation.y = PI
			f.pace = 2.0
			all.append(f)
		await _measure("40 people from %d m" % int(far))
		if far < 10.0:
			for f: Node3D in all:
				f.queue_free()
			all.clear()
	if "fx" in town and town.fx != null:                    # a firefight: twenty of them firing, a grenade every second, a wreck burning
		for f: Node3D in all:
			f.pace = 0.0
			f.ready_up(60.0)
		town.fx.wreck(Vector3(-4, town.floor_at(-4, 4) + 0.4, 4))
		var t := Timer.new()
		t.wait_time = 0.1
		add_child(t)
		var n := [0]
		t.timeout.connect(func() -> void:
			n[0] += 1
			for i in 4:
				var f: Node3D = all[(n[0] * 4 + i) % 20]
				f.strike("gun")
				if f.tip() != Vector3.INF:
					town.fx.shoot(f.tip(), w.global_position + Vector3(randf_range(-6, 6), randf_range(0, 3), randf_range(2, 9)), {"hit": true, "normal": Vector3(0, 0.2, -1).normalized()})
			if n[0] % 10 == 0:
				var x := randf_range(-18, 0)
				town.fx.blast(Vector3(x, town.floor_at(x, 8), randf_range(2, 14))))
		t.start()
		await get_tree().create_timer(2.0).timeout
		await _measure("a firefight")
		if Settings.has_arg("parts"):
			for q: Array in [["without its smoke", "Smoke"], ["without its fire", "Fire"], ["without its sparks and bits", "Sparks"], ["without its lights", ""]]:
				for c in town.fx.get_children():
					if q[1] != "" and str(c.name) == q[1] or q[1] == "" and c is OmniLight3D:
						if q[1] != "":
							c.visible = false
						else:
							c.position.y = -900.0
							c.top_level = false
				await _measure("  " + q[0])
				for c in town.fx.get_children():
					if q[1] != "" and str(c.name) == q[1]:
						c.visible = true
		t.stop()
		for f: Node3D in all:
			f.queue_free()
		await get_tree().create_timer(12.0).timeout
		await _measure("and quiet again")
	var tri := 0
	for m: Mesh in Folk.parts("trooper", 1, "").values().filter(func(q: Variant) -> bool: return q is Mesh):
		for s in m.get_surface_count():
			tri += m.surface_get_array_index_len(s) / 3 if m.surface_get_array_index_len(s) > 0 else m.surface_get_array_len(s) / 3
	print("one trooper's parts: %d triangles" % tri)
	get_tree().quit()
