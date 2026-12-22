extends Node
## Pictures of the newer things (--test=look2 --hud --level=X, a window): food by a wall, armour in the shop, a reward, looking down the sights at somebody, shut inside a house. shots/look2_<level>_1.jpg ...
var town: Node3D
func snap(n: int) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/look2_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, n], 0.9)
func _ready() -> void:
	await get_tree().create_timer(3.5).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	Profile.data["loyalty"] = 41
	lv.kit["hat"] = 2 if lv.GOODS.has("hat") else 0
	var l: Array = lv.view["found"].filter(func(q: Array) -> bool: return q[1] == Settings.arg("food", "pierogi"))
	var q: Array = l[0] if l.size() > 0 else lv.view["found"][0]
	var at := Vector3(q[2], town.floor_at(q[2], q[3]), q[3])
	for i in 16:                                        # from where there's room to stand back
		var p := at + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0) * 1.7
		p.y = town.floor_at(p.x, p.z) + 0.1
		if w.fits(p) and not w._wall_between(at + Vector3.UP, p + Vector3.UP):
			w.place(p, atan2(p.x - at.x, p.z - at.z))
			break
	w.cam.rotation.x = -0.62
	await get_tree().create_timer(0.7).timeout
	await snap(1)
	w.cam.rotation.x = 0.0
	town.set_gold(75)
	for id: String in lv.SHOPS:
		if int(lv.view["stage"]) >= lv.SHOPS[id]["from"] and int(lv.view["stage"]) <= lv.SHOPS[id]["to"] and ("hat" in lv.SHOPS[id]["goods"] or "mail" in lv.SHOPS[id]["goods"]):
			lv.kit["hat"] = 1
			lv.kit["up"] = {lv.kit["arms"][0]: 1} if lv.kit["arms"].size() > 0 else {}
			w.place(Vector3(lv.SHOPS[id]["at"].x, town.floor_at(lv.SHOPS[id]["at"].x, lv.SHOPS[id]["at"].y) + 0.3, lv.SHOPS[id]["at"].y), w.rotation.y)
			lv.shop = id
			break
	await get_tree().create_timer(0.5).timeout
	await snap(2)
	lv.shop = ""
	lv.kit["mail"] = 1
	var i: int = lv._index(Settings.arg("gun", "wz29"))
	if not lv.kit["arms"].has(i):
		lv.kit["arms"].append(i)
	lv._dress(i)
	w.place(lv._home() + Vector3.UP * 0.2, 0.0)
	var f: Node3D = lv._spawn(Settings.arg("foe", "bolshevik"), Vector2(w.global_position.x, w.global_position.z - 30.0), 0.5)
	f.d = f.d.duplicate()
	f.d["dmg"] = 0
	f.d["speed"] = 0.0
	w.arms.aim_wish = true
	await get_tree().create_timer(0.7).timeout
	var to: Vector3 = f.heart() - w.cam.global_position
	w.rotation.y = atan2(-to.x, -to.z)
	w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
	await get_tree().create_timer(0.2).timeout
	await snap(3)
	f.hp = 1.0
	w.arms.use()
	await get_tree().create_timer(0.12).timeout
	await snap(4)
	w.arms.aim_wish = false
	for k in 4000:
		var c := Vector2i(randi_range(2, lv.paths.W - 3), randi_range(2, lv.paths.H - 3))
		if lv.paths.grid.is_point_solid(c):
			w.place(lv.paths.place(c) + Vector3.UP * 0.1, 0.0)
			if w.shut_in():
				break
	await get_tree().create_timer(1.8).timeout
	await snap(5)
	town.hud.pause(true)
	await get_tree().create_timer(0.3).timeout
	await snap(6)
	get_tree().quit()
