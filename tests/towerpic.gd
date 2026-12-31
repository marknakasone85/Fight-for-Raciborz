extends Node
## A burst from up the church tower and the lookout, as you see it (--test=towerpic --hud --level=fall --stage=4, a window): shots/tower_<n>_<m>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv._clear(true)
	for i in town.high.LOOKOUTS.size():
		if not town.high.here(i):
			continue
		var f: Vector2 = town.high.LOOKOUTS[i]["foot"]
		w.place(Vector3(f.x, town.floor_at(f.x, f.y) + 0.2, f.y), 0.0)
		await get_tree().physics_frame
		town.high.use()
		await get_tree().create_timer(1.5).timeout
		var deck: Vector3 = town.high.deck(i)
		w.place(town.high.rail(deck) + Vector3.UP * 0.12, 0.0)
		await get_tree().create_timer(0.3).timeout
		var best := Vector3.INF
		for a in 24:
			var at := Vector2(deck.x, deck.z) + Vector2(cos(TAU * a / 24.0), sin(TAU * a / 24.0)) * 42.0
			var p := Vector3(at.x, town.floor_at(at.x, at.y), at.y)
			if best == Vector3.INF and lv.sees(w.cam.global_position, p + Vector3.UP * 1.1):
				best = p
		if best == Vector3.INF:
			continue
		for k in 4:
			var foe: Node3D = lv._spawn("soldier", Vector2(best.x + (k - 1.5) * 1.6, best.z), 0.1)
			foe.d = foe.d.duplicate()
			foe.d["speed"] = 0.0
			foe.d["how"] = ""
			foe.hp = 5000.0
		var way: Vector3 = (best + Vector3.UP * 1.0 - w.cam.global_position).normalized()
		w.rotation.y = atan2(-way.x, -way.z)
		w.cam.rotation.x = asin(way.y)
		w._pitch = w.cam.rotation.x
		for k in w.arms.LIST.size():
			if w.arms.LIST[k]["id"] == "grot":
				if not w.arms.owned.has(k):
					w.arms.owned.append(k)
				w.arms.take(k)
		await get_tree().create_timer(0.8).timeout
		for s in 8:
			w.arms._shoot(w.arms.LIST[w.arms.now])
			await get_tree().create_timer(0.09).timeout
			if s in [3, 7]:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("res://shots/tower_%d_%d.jpg" % [i, s], 0.92)
	get_tree().quit()
