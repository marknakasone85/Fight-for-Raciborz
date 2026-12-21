extends Node
## For pictures: into a parked car in today's town, a drive down the street, and out again.   tests/film.sh drive

var town: Node3D


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var s: Node = town.get_node("Street")
	var best := 0
	for i in s.parked.size():
		if s.parked[i]["t"].origin.distance_to(Vector3(30, 0, 200)) < s.parked[best]["t"].origin.distance_to(Vector3(30, 0, 200)):
			best = i
	var t: Transform3D = s.parked[best]["t"]
	town.walker.place(t.origin + t.basis.x * 1.6 + Vector3.UP * 0.3, 0.0)
	await get_tree().create_timer(0.3).timeout
	town.car_door()
	town.walker.auto = Vector2(0, 1)
	await get_tree().create_timer(2.2).timeout
	get_viewport().get_texture().get_image().save_jpg("%s/drive_in.jpg" % Settings.arg("film"), 0.88)
	town.walker.auto = Vector2(0.6, 0.7)
	await get_tree().create_timer(1.6).timeout
	town.walker.auto = Vector2.INF
	await get_tree().create_timer(1.6).timeout
	town.car_door()
	town.walker.rotation.y += PI * 0.5
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_jpg("%s/drive_out.jpg" % Settings.arg("film"), 0.88)
	get_tree().quit()
