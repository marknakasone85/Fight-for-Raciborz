extends Node
## One place from above and from the sides (--test=tracklook --pts="x,y,z,tox,toy,toz;..." with y and toy above the ground, a window) -> shots/tracklook_N.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	town.hud.visible = false
	if town.level:
		town.level.screen.visible = false
	town.walker.arms.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.fov = 65
	var n := 0
	for s: String in Settings.arg("pts").split(";"):
		var v: PackedFloat64Array = s.split_floats(",")
		cam.global_position = Vector3(v[0], town.height(v[0], v[2]) + v[1], v[2])
		cam.look_at(Vector3(v[3], town.height(v[3], v[5]) + v[4], v[5]))
		await get_tree().create_timer(0.7).timeout
		n += 1
		get_viewport().get_texture().get_image().save_jpg("res://shots/tracklook_%d.jpg" % n, 0.9)
	get_tree().quit()
