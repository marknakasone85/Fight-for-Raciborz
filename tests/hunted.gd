extends Node
## Pictures of a boss, or of any step of a level told as a list (--test=hunted --hud --level=beasts --stage=1 --step=2, a window): shots/hunt_<level>_<stage>_1.jpg to _4.jpg, two seconds apart, looking at whoever's nearest.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	var n := int(Settings.arg("step", "2"))
	if lv.has_method("light") or Settings.has_arg("lit"):
		lv._show({"lit": [0, 1, 2, 3]})
	lv._lines.clear()
	lv._i = n - 1
	lv._next_step()
	await get_tree().create_timer(0.3).timeout
	var at := Settings.arg("at", "").split(",", false)
	for i in 4:
		var f: Node3D = null
		var near := 1e9
		for id: int in lv.fighters:
			var o: Node3D = lv.fighters[id]
			if not o.down and int(o.d["side"]) == (0 if Settings.has_arg("friend") else 1) and o.global_position.distance_to(w.global_position) < near + (0.0 if o.kind in ["wolf", "witch", "utopek", "skrzat"] else 40.0):
				near = o.global_position.distance_to(w.global_position) - (0.0 if o.kind in ["wolf", "witch", "utopek", "skrzat"] else 40.0)
				f = o
		if f and i == 0:
			var p := Vector3(f.global_position.x, 0, f.global_position.z) + (Vector3(float(at[0]), 0, float(at[1])) if at.size() == 2 else Vector3(-7, 0, -3))
			p = lv.paths.place(lv.paths.nearest(p))
			w.place(p + Vector3.UP * 0.2, 0.0)
		for k in 100:
			await get_tree().process_frame
			if is_instance_valid(f) and f.is_inside_tree():
				var to: Vector3 = f.heart() - w.cam.global_position
				w.rotation.y = atan2(-to.x, -to.z)
				w.cam.rotation.x = clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.6, 0.9)
		await RenderingServer.frame_post_draw
		print("HUNTED %d, looking at %s" % [i + 1, f.kind if is_instance_valid(f) else "nobody"])
		get_viewport().get_texture().get_image().save_jpg("%s/shots/hunt_%s_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, Settings.arg("stage", "1"), i + 1], 0.9)
	get_tree().quit()
