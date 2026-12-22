extends Node
## Pictures of what a player sees in a level: standing at the start, then firing at something, then the big map, a shop, the mission page (Tab), and with the keys hidden.
## (--face: turned the way the game turns you at the start.)
## tests/game.pl 40 --path . --resolution 1600x900 -- --test=look --hud --level=1920 --stage=1 [--arm=wz29]   -> shots/look_<level>_1.jpg ...
var town: Node3D
func snap(n: int) -> void:
	get_viewport().get_texture().get_image().save_jpg("%s/shots/look_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, n], 0.88)
func _ready() -> void:
	await get_tree().create_timer(6.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	snap(1)
	var i: int = lv._index(Settings.arg("gun", "wz29"))
	if not w.arms.owned.has(i):
		w.arms.owned.append(i)
	if not lv.kit["arms"].has(i):
		lv.kit["arms"].append(i)
	w.arms.take(i)
	var f: Node3D = lv._spawn(Settings.arg("foe", "bolshevik"), Vector2(w.global_position.x, w.global_position.z - 16.0), 0.5)
	f.d = f.d.duplicate()
	f.d["dmg"] = 0
	await get_tree().create_timer(0.8).timeout
	var to: Vector3 = f.heart() + Vector3(0.9, 0.3, 0) - w.cam.global_position
	w.rotation.y = atan2(-to.x, -to.z)
	w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
	w.arms.use()
	for k in 3:
		await RenderingServer.frame_post_draw
	snap(2)
	lv.shot(f, 1)
	for k in 3:
		await RenderingServer.frame_post_draw
	snap(3)
	town.hud._map.big = true
	town.hud._map._size()
	await get_tree().create_timer(0.4).timeout
	snap(4)
	town.hud._map.big = false
	town.hud._map._size()
	for id: String in lv.SHOPS:                          # the first shop that's open, then the mission page, then the keys hidden
		if int(lv.view["stage"]) >= lv.SHOPS[id]["from"] and int(lv.view["stage"]) <= lv.SHOPS[id]["to"]:
			w.place(Vector3(lv.SHOPS[id]["at"].x, town.floor_at(lv.SHOPS[id]["at"].x, lv.SHOPS[id]["at"].y) + 0.3, lv.SHOPS[id]["at"].y), w.rotation.y)
			lv.shop = id
			break
	await get_tree().create_timer(0.4).timeout
	snap(5)
	lv.shop = ""
	town.hud.pause(true)
	await get_tree().create_timer(0.4).timeout
	snap(6)
	town.hud.pause(false)
	Profile.data["keys"] = false
	await get_tree().create_timer(0.6).timeout
	snap(7)
	get_tree().quit()
