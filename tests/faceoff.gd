extends Node
## Who's who in the middle of a level (--test=faceoff --hud --level=X --stage=N --foes=soldier,robot --ours=trooper, a window): three pictures, at 9, 22 and 45 m: shots/face_<level>_1.jpg ...
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv.screen._title_t = 0.0
	var all: Array[Node3D] = []
	var who: Array = Settings.arg("foes", "soldier,soldier,soldier").split(",") + Settings.arg("ours", "trooper").split(",")
	var fwd: Vector3 = -w.global_basis.z
	var side: Vector3 = w.global_basis.x
	for k: String in who:
		for i in (4 if k == "soldier" else 0):              # (a handful of each army: they go by fives)
			lv._new_id()
		var f: Node3D = lv._spawn(k, Vector2(w.global_position.x, w.global_position.z), 0.1)
		f.d = f.d.duplicate()
		f.d["dmg"] = 0
		f.d["how"] = ""
		f.d["speed"] = 0.0
		all.append(f)
	var n := 1
	for far: float in [9.0, 22.0, 45.0]:
		for i in all.size():
			var at: Vector3 = w.global_position + fwd * far + side * (i - (all.size() - 1) * 0.5) * (1.5 if far < 12.0 else 2.4)
			all[i].global_position = Vector3(at.x, town.floor_at(at.x, at.z), at.z)
			all[i].yaw = w.rotation.y + PI + 0.25
			all[i].rotation.y = all[i].yaw
			all[i].set_physics_process(false)
		w.cam.rotation.x = -0.02
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/face_%s_%d.jpg" % [town.level_name, n], 0.9)
		n += 1
	get_tree().quit()
