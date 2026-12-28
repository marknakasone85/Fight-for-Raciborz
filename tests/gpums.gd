extends Node
## What a frame costs the graphics card from fixed places, for comparing two versions of the game (--test=gpums [--level=... --stage=N | --year=0] [--pts="x,z,turn;..."], a window, nothing else running): it draws by itself, so the screen may be asleep.
var town: Node3D
func _ready() -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await get_tree().create_timer(5.0).timeout
	town.hud.visible = false
	if town.level:
		town.level.god = true
		town.level.screen.visible = false
	town.walker.arms.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 75
	cam.current = true
	var all := 0.0
	if Settings.has_arg("list"):                            # the heaviest things there are, by who made them
		var by := {}
		for m in town.find_children("*", "MeshInstance3D", true, false) + town.find_children("*", "MultiMeshInstance3D", true, false):
			var n := 0
			var me: Mesh = m.mesh if m is MeshInstance3D else m.multimesh.mesh
			if me == null:
				continue
			for i in me.get_surface_count():
				var il: int = me.surface_get_array_index_len(i) if me is ArrayMesh else 0
				n += int(il if il > 0 else (me.surface_get_array_len(i) if me is ArrayMesh else 300)) / 3
			var k: String = str(town.get_path_to(m.get_parent())) + " " + m.get_class()
			by[k] = int(by.get(k, 0)) + n * (1 if m is MeshInstance3D else m.multimesh.instance_count)
			if m is MultiMeshInstance3D:
				k = "  one of many: %d, %s" % [n, str(me.get_aabb().size.snappedf(0.1))]
				by[k] = int(by.get(k, 0)) + n * m.multimesh.instance_count
		var ks := by.keys()
		ks.sort_custom(func(a: String, b: String) -> bool: return by[a] > by[b])
		for k: String in ks.slice(0, 26):
			print("ms  %9d  %s" % [by[k], k])
	var pts := Settings.arg("pts", "-10,24,0;14,34,2.4;60,160,0.6;-60,-40,1.2;200,-340,-1.6;120,40,3.0").split(";")
	for q in pts:
		var p := q.split(",")
		cam.global_position = Vector3(float(p[0]), town.floor_at(float(p[0]), float(p[1])) + 1.65, float(p[1]))
		cam.rotation = Vector3(-0.03, float(p[2]), 0)
		var l := PackedFloat32Array()
		for i in 40:
			RenderingServer.force_draw(false)
			if i > 14:
				l.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			if i % 10 == 9:
				await get_tree().process_frame
		l.sort()
		all += l[l.size() / 2]
		print("   %s: %.1f ms, %d thousand triangles, %d draws" % [q, l[l.size() / 2], RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	print("MEAN %.2f ms" % (all / pts.size()))
	get_tree().quit()
