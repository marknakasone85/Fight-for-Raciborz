extends Node
## Pictures of people in the streets, for shadows and faces (--test=street [--out=name] [--year=...], a window): shots/street_<out>_1.jpg ...
var town: Node3D
func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	var F: GDScript = load("res://scripts/folk.gd")
	await get_tree().create_timer(2.5).timeout
	var at := Vector3(-10, 0, 16)
	for i in 9:
		var f: Node3D = F.new()
		f.setup(["today", "today_w"][i % 2], i)
		town.add_child(f)
		var p := at + Vector3((i % 3 - 1) * 1.5 + 0.4 * (i / 3), 0, -(i / 3) * 3.0 - 0.6 * (i % 2))
		p.y = town.floor_at(p.x, p.z)
		f.global_position = p
		f.rotation.y = PI + [0.4, -0.3, 0.1, -0.6, 0.9, 0.0, 2.0, -1.2, 0.5][i]
		f.state = "talk" if i % 4 == 0 else ""
	var n := 0
	for q: Array in [[-10, 19.4, 0.0, -0.04], [-6.5, 17.0, 0.9, -0.12], [-10.6, 17.6, -0.15, 0.0], [-14, 10, -1.9, -0.1], [-20, 30, -0.4, -0.05]]:
		n += 1
		w.look_from(Vector3(q[0], town.floor_at(q[0], q[1]) + 1.62, q[1]), q[2], q[3])
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/street_%s_%d.jpg" % [Settings.arg("out", "a"), n], 0.92)
	get_tree().quit()
