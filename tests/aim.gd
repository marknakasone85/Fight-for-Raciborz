extends Node
## Looking down the sights (--test=aim, a window: tests/game.pl 60 --path . --resolution 1280x720 --position 3200,2200 -- --test=aim): how wide each gun shoots from the hip and
## down its sights at 100 m, that the view comes nearer, and a picture of each (shots/aim_*.jpg). Without a window: only the numbers.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var w: CharacterBody3D = town.walker
	var arms: Node3D = w.arms
	var bad := 0
	Settings.args["loose"] = ""
	w.place(Vector3(-6.0, town.height(-6.0, 44.0) + 0.1, 44.0), 0.0)
	var i := -1
	for q: Dictionary in arms.LIST:
		i += 1
		if not arms.SIGHTS.has(q["id"]) or (Settings.has_arg("gun") and Settings.arg("gun") != q["id"]):
			continue
		arms.take(i)
		var far := [0.0, 0.0]
		for on: int in [0, 1]:
			arms.aim_wish = on == 1
			await get_tree().create_timer(0.7).timeout
			for n in 300:
				far[on] = maxf(far[on], tan((-w.cam.global_basis.z).angle_to(arms._wide(q))) * 100.0)
		var near: float = tan(deg_to_rad(Settings.fov * 0.5)) / tan(deg_to_rad(w.cam.fov * 0.5))
		var ok: bool = far[1] < 0.2 and far[0] > 0.7 and near > 1.25
		bad += int(not ok)
		print("%s %-11s from the hip %.1f m wide at 100 m, down the sights %.2f m, %.1f times nearer" % ["ok  " if ok else "BAD ", q["id"], far[0], far[1], near])
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/aim_%s.jpg" % q["id"], 0.9)
	arms.take(arms.LIST.find(arms.LIST.filter(func(d: Dictionary) -> bool: return d["id"] == "hunting")[0]))          # the wheel on the telescope
	await get_tree().create_timer(0.6).timeout
	for n in 6:
		arms._stronger(1.0)
	await get_tree().create_timer(0.3).timeout
	var ok2: bool = absf(arms.power() - 10.0) < 0.1 and arms.LIST[arms.now]["id"] == "hunting"
	print("%s the wheel on the telescope: %.0f times" % ["ok  " if ok2 else "BAD ", arms.power()])
	bad += int(not ok2)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
