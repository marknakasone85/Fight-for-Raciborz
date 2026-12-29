extends Node
## The wet streets with and without the houses in them, and the clouds' shadows from high up (--test=wetlook --season=autumn, a window)  -> shots/wetlook_1..4.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	town.set_season("autumn")
	town.hud.visible = false
	town.walker.arms.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.fov = 70
	var n := 0
	for q: Array in [[Vector3(-10, 1.2, 24), -0.10, 0.0, 1], [Vector3(-10, 1.2, 24), -0.10, 0.0, 2], [Vector3(20, 70, 90), -0.42, 0.3, 1], [Vector3(300, 60, -200), -0.30, 2.0, 1]]:
		cam.global_position = Vector3(q[0].x, town.floor_at(q[0].x, q[0].z) + q[0].y, q[0].z)
		cam.rotation = Vector3(q[1], q[2], 0)
		Settings.quality = q[3]
		town._mirrors()
		await get_tree().create_timer(1.2).timeout
		n += 1
		get_viewport().get_texture().get_image().save_jpg("res://shots/wetlook_%d.jpg" % n, 0.9)
	get_tree().quit()
