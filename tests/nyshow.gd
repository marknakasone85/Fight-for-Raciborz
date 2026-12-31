extends Node
## New Year's Eve in pictures, one every few seconds round midnight: --test=nyshow --season=newyear, a window. shots/ny_<n>.jpg
var town: Node3D
func _ready() -> void:
	town.hud.visible = Settings.has_arg("hud")
	town.walker.visible = false
	var ny: Node = town.get_node("NewYear")
	var cam := Camera3D.new()
	cam.fov = 78.0
	add_child(cam)
	var at := [[12.0, 26.0, -52.0, 17.0], [-8.0, 33.0, 8.0, 20.0], [22.0, -6.0, -80.0, 16.0], [0.0, 44.0, -20.0, 22.0], [-4.0, 40.0, 10.0, 24.0], [14.0, 20.0, -60.0, 24.0]]
	await get_tree().create_timer(3.0).timeout
	ny._t = float(Settings.arg("from", "58"))
	for i in at.size():
		var q: Array = at[i]
		town.walker.place(Vector3(q[0], town.floor_at(q[0], q[1]) + 0.1, q[1]), 0.0)
		cam.position = Vector3(q[0], town.floor_at(q[0], q[1]) + 1.65, q[1])
		cam.rotation = Vector3(deg_to_rad(q[3]), -deg_to_rad(q[2]), 0)
		cam.current = true
		await get_tree().create_timer(float(Settings.arg("every", "4.6"))).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/ny_%d.jpg" % [ProjectSettings.globalize_path("res://"), i], 0.9)
		print("NY %d at %.0f s, %d rockets up" % [i, ny._t, ny._up])
	print("RESULT %d frames a second" % Engine.get_frames_per_second())
	get_tree().quit()
