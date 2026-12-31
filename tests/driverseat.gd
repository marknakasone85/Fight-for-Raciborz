extends Node
## From the driver's seat (--test=driverseat, a window): gets into the nearest parked car, looks ahead, left and down at the bonnet, drives off. shots/drive_1..4.jpg
var town: Node3D
func snap(n: int) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/drive_%d.jpg" % n, 0.9)
func _ready() -> void:
	await get_tree().create_timer(2.5).timeout
	var s: Node = town.get_node("Street")
	var w: CharacterBody3D = town.walker
	var best := int(Settings.arg("car", "0"))
	var t: Transform3D = s.parked[best]["t"]
	w.place(t * Vector3(-1.9, 0.3, 0), t.basis.get_euler().y)
	await get_tree().create_timer(0.5).timeout
	w.mount_up("car", best, s.car_model(best, true))
	s.take(best)
	await snap(1)
	w.cam.rotation = Vector3(-0.30, 0, 0)
	await snap(2)
	w.auto = Vector2(0.9, 0.35)                             # turning left
	await snap(3)
	w.auto = Vector2.INF
	print("RESULT in the %s" % w.ride)
	get_tree().quit()
