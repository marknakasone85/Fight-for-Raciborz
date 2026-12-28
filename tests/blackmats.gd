extends Node
## Which new materials does the graphics card lose? (--test=blackmats [--level=...], a window): 20 white squares, each with a material of its own, 30 times, a tenth of a second apart from the first moment on;
## then a picture straight down on them. Every row is one moment: # is a black one. (28 December 2026: about fifteen in a row went black for good.)
var town: Node3D
const N := 20
func _ready() -> void:
	var o := Vector3(0, 900, 0)
	var drop := Settings.arg("drop").split(",", false)          # (--drop=...: without these, to find out what does it)
	if Settings.has_arg("list"):
		var by := {}
		for c in town.get_children():
			var k := "%s/%s" % [c.get_class(), str(c.name).rstrip("0123456789")]
			by[k] = int(by.get(k, 0)) + 1
		print(by)
	for c in town.get_children():
		if c != self and (c.get_class() in drop or str(c.name) in drop) and not c is Camera3D:
			c.queue_free() if not c.get_class() in ["WorldEnvironment"] else c.set("environment", Environment.new())
	if "post" in drop:
		RenderingServer.viewport_set_disable_3d(get_viewport().get_viewport_rid(), false)
		get_viewport().screen_space_aa = 0
		get_viewport().scaling_3d_scale = 1.0
		get_viewport().msaa_3d = 0
	var rows := 30
	var sq := QuadMesh.new()
	sq.size = Vector2(0.9, 0.9)
	var at: Array = []
	for r in rows:
		for i in N:
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.9, 0.9, 0.88 - 0.001 * i)
			var mi := MeshInstance3D.new()
			mi.mesh = sq
			mi.material_override = m
			add_child(mi)
			mi.global_position = o + Vector3(i, 0, r)
			mi.rotation.x = -PI * 0.5
		at.append([Time.get_ticks_msec(), Engine.get_frames_drawn()])
		await get_tree().create_timer(float(Settings.arg("gap", "0.1"))).timeout
	await get_tree().create_timer(2.0).timeout
	var cam := Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = rows + 2
	cam.global_position = o + Vector3(N * 0.5 - 0.5, 20, rows * 0.5 - 0.5)
	cam.rotation.x = -PI * 0.5
	cam.current = true
	town.hud.visible = false
	if town.level:
		town.level.screen.visible = false
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.save_png("res://shots/blackmats.png")
	var bad := 0
	for r in rows:
		var s := ""
		for i in N:
			var p := cam.unproject_position(o + Vector3(i, 0, r)) * float(im.get_width()) / get_viewport().get_visible_rect().size.x
			var l := im.get_pixelv(Vector2i(p)).get_luminance()
			s += "#" if l < 0.05 else "."
			bad += int(l < 0.05)
		if "#" in s:
			print("%6d ms, frame %d  %s" % [at[r][0], at[r][1], s])
	print("RESULT %d of %d black" % [bad, rows * N])
	get_tree().quit()
