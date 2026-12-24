extends Node
## Your house on the Rynek: in at the door, every age's place, F at each, and out again.  tests/home.sh writes a profile with everything in it (or --profile=t_home0: nothing) and runs this.
## In a window: shots/home_<name>.jpg
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func key(on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_W
	e.keycode = KEY_W
	e.pressed = on
	Input.parse_input_event(e)


func walk(to: Vector3, secs: float) -> bool:
	var w: CharacterBody3D = town.walker
	var t := 0.0
	key(true)
	while t < secs and Vector2(to.x - w.global_position.x, to.z - w.global_position.z).length() > 0.4:
		w.rotation.y = atan2(w.global_position.x - to.x, w.global_position.z - to.z)
		await get_tree().physics_frame
		t += 1.0 / 60.0
	key(false)
	await get_tree().physics_frame
	return Vector2(to.x - w.global_position.x, to.z - w.global_position.z).length() < 0.75


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/home_%s.jpg" % n), 0.88)


func _ready() -> void:
	await get_tree().create_timer(2.0 if DisplayServer.get_name() == "headless" else 7.0).timeout
	var r: Node3D = town.rooms
	var w: CharacterBody3D = town.walker
	if town.atlas:
		town.atlas.visible = false
	w.set_process_unhandled_input(true)
	var c: Dictionary = r.shop_plan("home")
	var x := Vector3(c["x"].x, 0, c["x"].y)
	var z := Vector3(-x.z, 0, x.x)
	var o := Vector3(c["o"].x, 0, c["o"].y)
	var door := Vector3(c["door"].x, 0, c["door"].y)
	var spot := func(u: float, v: float) -> Vector3: return o + x * u + z * v
	var start := door - x * 6.0
	w.place(Vector3(start.x, town.height(start.x, start.z) + 0.2, start.z), atan2(-x.x, -x.z))
	await snap("front")
	say(await walk(door + x * 1.2, 7.0) and r.inside(w.global_position) == "shop_home", "in at the door (%s)" % r.inside(w.global_position))
	w.rotation.y = atan2(-x.x, -x.z)
	await snap("in")
	var full: bool = not (Profile.data["kept"] as Dictionary).is_empty()
	say(r._bays.size() == (16 if full else 0), "%d places have something in them" % r._bays.size())
	var s := signf((door - o).dot(z))
	var got := 0
	for k: String in r._bays:
		var to: Vector3 = r._bays[k]
		var here: Vector3 = w.global_position - o
		var there: Vector3 = to - o                                       # round the table: along the side you're on, across at the front or the back
		if signf(here.dot(z)) != signf(there.dot(z)) and here.dot(x) < 8.0 and there.dot(x) < 8.0:
			await walk(spot.call(8.6, 3.2 * signf(here.dot(z))), 6.0)
			await walk(spot.call(8.6, 3.2 * signf(there.dot(z))), 6.0)
		elif there.dot(x) > 8.0 and here.dot(x) < 8.0:
			await walk(spot.call(8.6, 3.2 * signf(here.dot(z))), 6.0)
		var ok := await walk(to, 6.0)
		var hint: String = r.hint()
		r.use()
		var chosen: bool = Profile.data["with"] == k
		var second: String = r.hint()
		ok = ok and hint != "" and chosen and second != "" and second != hint
		got += int(ok)
		if not ok:
			print("     %s: %s / %s / with %s, at %s, wanted %s" % [k, hint, second, Profile.data["with"], w.global_position, to])
		if k in ["1241", "1920", "pocket"]:
			var d := (to - o)
			var out: Vector3 = Vector3(r.shop_plan("home")["x"].x, 0, r.shop_plan("home")["x"].y) if d.dot(x) > 8.0 else z * signf(d.dot(z))
			w.rotation.y = atan2(-out.x, -out.z)
			w._pitch = -0.12
			w.cam.rotation.x = -0.12
			await snap("bay_" + k)
	say(got == r._bays.size(), "F at %d of them: the weapon goes with you, and then the thing tells its story" % got)
	w.place((spot.call(9.3, 0.0) as Vector3) + Vector3.UP * (w.global_position.y + 0.1), atan2(x.x, x.z))
	await snap("back")
	w.place((spot.call(8.6, 3.2 * s) as Vector3) + Vector3.UP * (w.global_position.y + 0.1), atan2(x.x, x.z))
	await get_tree().create_timer(0.3).timeout
	await walk(door + x * 1.6, 7.0)
	say(await walk(door - x * 4.0, 7.0) and r.inside(w.global_position) == "", "and out again")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
