extends Node
## The leaders of 2032, their names over their heads, and Karol Nawrocki's fists (--test=fists --hud --level=pocket --stage=3, a window): shots/fists_01.jpg ... : all of them, then the fight in pictures a sixth of a second apart.
var town: Node3D
var n := 0
func snap() -> void:
	n += 1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/fists_%02d.jpg" % n, 0.9)
func _ready() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	await get_tree().create_timer(3.0).timeout
	var y: Vector3 = Vector3(lv.YARD.x, 0, lv.YARD.y)
	w.place(Vector3(y.x + 5.5, town.floor_at(y.x + 5.5, y.z - 1.0) + 0.1, y.z - 1.0), -PI * 0.5)
	w.arms.visible = false
	await get_tree().create_timer(0.8).timeout
	await snap()
	var h: Node3D = lv.fighters[lv._hero]
	for id: int in lv.fighters.keys():                    # just him and them
		if lv.fighters[id].d["side"] == 1:
			lv.fighters[id].queue_free()
			lv.fighters.erase(id)
	h.global_position = Vector3(60, town.floor_at(60, -396), -396)
	var foes: Array = Settings.arg("foes", "robot,soldier,soldier,robot").split(",")
	for i in foes.size():
		var f: Node3D = lv._spawn(foes[i], Vector2(72.0 + i * 3.2, -396.0 + (i % 2) * 1.6), 0.2)
		f.hunt = true
	w.place(Vector3(70, town.floor_at(70, -386) + 0.1, -386), 0.0)
	for i in 34:
		w.rotation.y = atan2(w.global_position.x - h.global_position.x, w.global_position.z - h.global_position.z)
		await get_tree().create_timer(0.16).timeout
		if n < 27:
			await snap()
	get_tree().quit()
