extends Node
## The drives in the robots' chests and the cabinet of Harmonia's mast, as you see them (--test=drives --hud --level=pocket --stage=4, a window): shots/hd_1.jpg ... : a beaten robot with its drive, your hands at it, the cabinet, your hands at that, the machines standing still.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv._clear(false)
	lv._step = 40                                          # (a step that does nothing)
	lv._t = 0.0
	var snap := func(n: int) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/hd_%d.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.9)
	var look := func(from: Vector2, at: Vector3) -> void:
		w.place(Vector3(from.x, town.floor_at(from.x, from.y) + 0.1, from.y), 0.0)
		var d: Vector3 = at - w.cam.global_position
		w.rotation.y = atan2(-d.x, -d.z)
		w.cam.rotation.x = atan2(d.y, Vector2(d.x, d.z).length())
	lv._show({"mast": 2 if Settings.has_arg("asleep") else 1})          # (--asleep: switched off by Liberty, not beaten)
	for i in 2:
		var f: Node3D = lv._spawn("robot", Vector2(-12 + i * 9, 44), 0.0)
		f.hunt = false
	w.place(Vector3(-8, town.floor_at(-8, 50) + 0.1, 50), 0.0)
	await get_tree().create_timer(0.5).timeout
	for id: int in lv.fighters.keys():
		if lv.fighters[id].kind == "robot":
			lv._take(id, 99999.0, Vector3(0, 0, -1), 0)
	await get_tree().create_timer(4.5).timeout
	var n := 1
	for q: Array in lv.view["drives"]:
		var at := Vector3(q[1], town.floor_at(q[1], q[2]) + 0.9, q[2])
		look.call(Vector2(q[1] + 1.2, q[2] + 2.6), at)
		await get_tree().create_timer(0.5).timeout
		await snap.call(n)
		n += 1
	lv._use(1, "drive:%d" % int(lv.view["drives"][-1][0]))
	await get_tree().create_timer(1.3).timeout
	await snap.call(n)
	lv._step = 5
	lv._show({"drives": []})
	look.call(Vector2(lv.DOOR.x + 0.3, lv.DOOR.y + 1.3), Vector3(lv.MAST.x, town.floor_at(4, 45) + 1.5, lv.MAST.y + 1.3))
	await get_tree().create_timer(0.6).timeout
	await snap.call(n + 1)
	lv._use(1, "mast")
	await get_tree().create_timer(3.0).timeout
	await snap.call(n + 2)
	get_tree().quit()
