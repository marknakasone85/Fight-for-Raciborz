extends Node
## The plate of pierogi on the big sign (scripts/fronts.gd), photographed on its own: --test=plate_picture --nolevel --out=<file.png>, in a window. tools/signs.py makes the signs out of it.
const P := preload("res://scripts/pierogi.gd")
var town: Node3D

func _ready() -> void:
	var v := SubViewport.new()          # (its own little world)
	v.size = Vector2i(1100, 1100)
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_8X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(1.0, 0.95, 0.88)
	env.environment.ambient_light_energy = 0.55
	v.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.95, -0.7, 0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	v.add_child(sun)
	var y := 0.0
	for q: Array in [[1.50, Color(0.12, 0.27, 0.62)], [1.40, Color(0.95, 0.76, 0.22)], [1.30, Color(0.80, 0.13, 0.12)], [1.17, Color(0.97, 0.95, 0.90)], [1.12, Color(0.22, 0.48, 0.25)], [1.06, Color(0.97, 0.95, 0.90)]]:
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = float(q[0]) - 0.06
		c.height = 0.05
		c.radial_segments = 96
		var m := StandardMaterial3D.new()
		m.albedo_color = q[1]
		m.roughness = 0.18
		c.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.position.y = y
		y += 0.006
		v.add_child(mi)
	var r := RandomNumberGenerator.new()
	r.seed = 1108
	var put := func(p: Vector3, turn: float, tilt := 0.0) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = P.mesh(0)
		mi.position = p
		mi.rotation = Vector3(tilt, turn, 0)
		mi.scale = Vector3.ONE * 1.12
		v.add_child(mi)
	for i in 8:
		var a := TAU * i / 8.0
		put.call(Vector3(cos(a) * 0.80, 0.14, sin(a) * 0.80), -a - PI / 2 + r.randf_range(-0.18, 0.18), 0.10)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		put.call(Vector3(cos(a) * 0.27, 0.27, sin(a) * 0.27), -a - PI / 2, 0.16)
	for i in 150:                                              # fried bacon and onion in the middle, chives everywhere
		var chive := i % 3 == 0
		var a := r.randf() * TAU
		var d := r.randf() * (0.95 if chive else 0.62)
		var b := BoxMesh.new()
		b.size = Vector3(0.075, 0.018, 0.018) if chive else Vector3(r.randf_range(0.05, 0.09), 0.04, r.randf_range(0.04, 0.07))
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.20, 0.50, 0.12) if chive else [Color(0.55, 0.20, 0.10), Color(0.72, 0.34, 0.16), Color(0.86, 0.60, 0.26)][i % 3]
		m.roughness = 0.35
		b.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = b
		mi.position = Vector3(cos(a) * d, 0.42 - d * 0.16 + r.randf() * 0.03, sin(a) * d)
		mi.rotation = Vector3(r.randf_range(-0.4, 0.4), r.randf() * TAU, r.randf_range(-0.4, 0.4))
		v.add_child(mi)
	var cam := Camera3D.new()
	cam.fov = 34.0
	v.add_child(cam)
	cam.look_at_from_position(Vector3(0, 4.6, 2.9), Vector3(0, 0.05, 0.05))
	cam.current = true
	await get_tree().create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(Settings.arg("out"))
	print("RESULT saved")
	get_tree().quit()
