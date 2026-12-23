extends Node
## The dragon by his lake, breathing fire, without the screen's own things (a window: --test=portrait --level=dragon --stage=3): shots/portrait_1.jpg to _4
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	lv.god = true
	lv._i = 1
	lv._next_step()
	lv._lines.clear()
	lv._show({"sheep": [1, 1, 0]})
	await get_tree().create_timer(0.3).timeout
	var f: Node3D = lv._smok()
	town.hud.visible = false
	lv.screen.visible = false
	town.walker.arms.visible = false
	f.global_position = Vector3(-496, town.height(-496, 540), 540)
	f.set_meta("aboard", [0, 0])                              # (he stays where he's put)
	f.yaw = 0.35
	for i in 4:
		var a := [Vector3(-513, 2.0, 531), Vector3(-509, 1.7, 522), Vector3(-516, 3.2, 545), Vector3(-505, 1.4, 518)][i] as Vector3
		var at := Vector3(a.x, town.height(a.x, a.z) + a.y, a.z)
		var to := f.global_position + Vector3(0, 2.6, -4.0) - at
		town.walker.look_from(at, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
		f.act("fire")
		await get_tree().create_timer(2.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/portrait_%d.jpg" % (i + 1), 0.92)
		await get_tree().create_timer(1.4).timeout
	get_tree().quit()
