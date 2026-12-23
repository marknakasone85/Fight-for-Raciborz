extends Node
## The dragon's fire by itself, at a few moments (a window: --test=flames): shots/fl_<n>.jpg
var town: Node3D
func _ready() -> void:
	town.hud.visible = false
	town.walker.arms.visible = false
	await get_tree().create_timer(2.0).timeout
	var o := Vector3(0, 260, 0)
	var c: Node3D = load("res://scripts/creature.gd").new()
	c.setup("smok", 3)
	add_child(c)
	c.position = o
	c.rotation.y = PI * 0.5 + PI
	town.walker.look_from(o + Vector3(7.0, 3.0, 13.0), 0.0, 0.0)
	await get_tree().create_timer(0.5).timeout
	var t0 := Time.get_ticks_msec()
	c.breathe(0.5, 1.2)
	get_tree().create_timer(2.2).timeout.connect(func() -> void: c.breathe(0.3, 1.5))
	for i in 6:
		while Time.get_ticks_msec() - t0 < 600 + i * 450:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/fl_%d.jpg" % i, 0.9)
	var p: CPUParticles3D = c._parts["mouth"][0].get_node("Fire")
	print("FLAMES ramp ", p.color_ramp.offsets, p.color_ramp.colors, " curve ", p.scale_amount_curve.sample(0.0), " ", p.scale_amount_curve.sample(1.0))
	get_tree().quit()
