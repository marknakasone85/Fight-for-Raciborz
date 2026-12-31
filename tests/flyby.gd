extends Node
## A slow camera flight over today's town, for the videos (--test=flyby --season=summer --from=x,h,z --to=x,h,z --look=x,h,z [--look2=x,h,z] --secs=8 [--fov=55]; h: metres over the ground there). In a window by itself: three pictures, shots/fly_<n>.jpg
var town: Node3D
var cam := Camera3D.new()
var t := 0.0
var p: Array[Vector3] = []


func at(k: String, other := "") -> Vector3:
	var q := Settings.arg(k, Settings.arg(other, "0,2,0")).split(",")
	return Vector3(float(q[0]), town.height(float(q[0]), float(q[2])) + float(q[1]), float(q[2]))


func _ready() -> void:
	process_priority = 100
	p = [at("from"), at("to", "from"), at("look"), at("look2", "look")]
	cam.fov = float(Settings.arg("fov", "55"))
	cam.far = 4000.0
	add_child(cam)
	cam.current = true
	town.walker.visible = false
	town.walker.place(Vector3(p[2].x, town.floor_at(p[2].x, p[2].z) + 0.1, p[2].z), 0.0)
	town.walker.cam.visible = false
	town.walker.frozen = true
	if Settings.arg("run") == "":
		for i in 3:
			t = float(Settings.arg("secs", "8")) * [0.05, 0.5, 0.95][i]
			await get_tree().create_timer(0.8).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/%s_%d.jpg" % [Settings.arg("out", "fly"), i], 0.9)
		get_tree().quit()


func _process(dt: float) -> void:
	town.hud.visible = false
	if Settings.arg("run") != "":
		t += dt
	var k := clampf(t / float(Settings.arg("secs", "8")), 0.0, 1.0)
	cam.global_position = p[0].lerp(p[1], k)
	cam.look_at(p[2].lerp(p[3], smoothstep(0.0, 1.0, k)))
