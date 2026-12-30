extends Node
## Falling, and what's said (--test=honour --replay --hud --level=1945 --stage=3 [--only-honour: without the last seconds again], a window with --fixed-fps 20): pictures shots/honour_<level>_1..8.jpg
var town: Node3D
var t := 0.0
var n := 0
var on := false
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	if Settings.has_arg("only-honour"):
		Profile.data["replay"] = false
	await get_tree().create_timer(2.5).timeout
	var from: Vector3 = town.walker.global_position - town.walker.global_basis.z * 14.0 + Vector3.UP
	for i in 9:
		if not lv.down:
			lv.hurt_me(60.0, from, "gun")
	on = true
func _process(dt: float) -> void:
	if not on:
		return
	var r: Node = town.level.replay
	if r._vow.visible:
		t += dt / maxf(Engine.time_scale, 0.05)
		if t > 0.6 + n * 1.45:
			n += 1
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/honour_%s_%d.jpg" % [town.level_name, n], 0.9)
	elif n > 0 or not town.level.down:
		print("HONOUR %s: %d pictures, %.1f s, up again %s, time runs at %.1f, my own eyes %s" % [town.level_name, n, t, not town.level.down, Engine.time_scale, town.walker.cam.current])
		get_tree().quit()
