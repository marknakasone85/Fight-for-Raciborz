extends Node
## Pictures from any place, to put beside a photograph: tests/game.pl 60 --path . --resolution 900x1200 --position 3200,2200 -- --test=postcard --season=winter --at="x,z,height,turn,tilt,fov;..." [--out=name]  -> shots/<out>_<n>.jpg
## (turn 0 looks north, 90 east)
var town: Node3D

func _ready() -> void:
	town.hud.visible = false
	town.walker.visible = false
	var cam := Camera3D.new()
	cam.far = 1500.0
	add_child(cam)
	await get_tree().create_timer(2.0).timeout
	var i := 0
	for t: String in Settings.arg("at").split(";"):
		var q := t.split_floats(",")
		town.walker.place(Vector3(q[0], town.floor_at(q[0], q[1]) + 0.1, q[1]), 0.0)
		cam.fov = q[5] if q.size() > 5 else 60.0
		cam.position = Vector3(q[0], town.floor_at(q[0], q[1]) + q[2], q[1])
		cam.rotation = Vector3(deg_to_rad(q[4]), -deg_to_rad(q[3]), 0)
		cam.current = true
		await get_tree().create_timer(1.2).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), Settings.arg("out", "postcard"), i], 0.9)
		i += 1
	print("RESULT %d pictures" % i)
	get_tree().quit()
