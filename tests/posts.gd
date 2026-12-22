extends Node
## Pictures of the positions with their flags (--test=posts --hud --level=1945 --stage=3, a window): shots/posts_<level>_1.jpg (before) and _2.jpg (the first one taken).
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	lv.god = true
	lv.screen._title_t = 0.0
	var steps: Array = lv.PLAY[lv.view["stage"]]["steps"]
	for i in steps.size():
		if steps[i]["do"] == "points":
			lv._clear(false)
			lv._i = i - 1
			lv._next_step()
			break
	for n in [1, 2]:
		var q: Array = lv._posts[0]
		if n == 2:
			for id: int in q[3]:
				if lv.fighters.has(id):
					lv.fighters[id].queue_free()
					lv.fighters.erase(id)
			q[2] = 0.7
			lv._posts_tell()
		var at := Vector3(q[0].x, 0, q[0].y)
		for a in 12:
			var p: Vector3 = lv.paths.place(lv.paths.nearest(at + Vector3(15, 0, 0).rotated(Vector3.UP, TAU * a / 12.0)))
			if lv.sees(p + Vector3.UP * 1.6, at + Vector3.UP * (town.floor_at(at.x, at.z) + 1.5)) or a == 11:
				town.walker.place(p + Vector3.UP * 0.2, atan2(p.x - at.x, p.z - at.z))
				break
		town.walker.cam.rotation.x = 0.06
		await get_tree().create_timer(1.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/posts_%s_%d.jpg" % [town.level_name, n], 0.9)
	get_tree().quit()
