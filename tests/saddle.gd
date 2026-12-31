extends Node
## On horseback as you see it (--test=saddle [--arms=szabla,kopia] [--year=1683 --level=1683], a window): standing, looking down, trotting, galloping, from the side. shots/saddle_<n>.jpg
var town: Node3D
var n := 0
func snap() -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/saddle_%d.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.9)
	n += 1

func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	if town.level:
		town.level.god = true
		town.level.screen.visible = false
	await get_tree().create_timer(2.0).timeout
	w.place(Vector3(-4, town.floor_at(-4, 48) + 0.1, 48), 0.0)
	var ids := Settings.arg("arms", "szabla").split(",")
	for i in w.arms.LIST.size():
		if w.arms.LIST[i]["id"] == ids[0]:
			w.arms.take(i)
	var f: Node3D = load("res://scripts/folk.gd").new()
	f.setup("man", 5)
	f.only_horse()
	var kind := Settings.arg("ride", "horse")                # (--ride=cart: on a wagon)
	if kind == "cart":
		f.add_wagon(Color(0.66, 0.56, 0.36))
	w.mount_up(kind, 5, f)
	await get_tree().create_timer(0.8).timeout
	await snap()
	w._pitch = -0.75
	w.cam.rotation.x = -0.75
	await get_tree().create_timer(0.4).timeout
	await snap()
	w._pitch = -0.22
	w.cam.rotation.x = -0.22
	for q: Array in [[Vector2(0, 0.5), 1.2], [Vector2(0, 1), 1.6]]:
		w.auto = q[0]
		await get_tree().create_timer(q[1]).timeout
		await snap()
		await get_tree().create_timer(0.12).timeout
		await snap()
	w.auto = Vector2.INF
	print("RESULT %d pictures" % n)
	get_tree().quit()
