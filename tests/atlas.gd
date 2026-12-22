extends Node
## The map you click on (--test=atlas; in a window it takes a picture too): can you stand at every place on it, in the open or indoors, and walk away? For the places of this map (--map=east: the others). Then a click on a pin.
var town: Node3D
func _ready() -> void:
	for i in 5:
		await get_tree().physics_frame
	var a: Control = town.atlas
	var w: CharacterBody3D = town.walker
	var bad := 0
	for i in a.SPOTS.size():
		if a.SPOTS[i][0] != town.map:
			continue
		a.toggle(true)
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = a._pin(i)
		a._input(click)
		for k in 25:
			await get_tree().physics_frame
		var p := w.global_position
		var q: Array = a.spot(i)
		var free := 0
		for k in 8:
			free += int(not w._wall_between(p + Vector3.UP, p + Vector3.UP + Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 8.0) * 2.5))
		var ahead := 0.0                                      # how far you see straight on
		var eye: Vector3 = w.cam.global_position
		var r := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye - w.cam.global_basis.z * 60.0, 1, [w.get_rid()]))
		ahead = 60.0 if r.is_empty() else eye.distance_to(r["position"])
		var ok: bool = not a.visible and Vector2(p.x - q[2], p.z - q[3]).length() < 1.0 and w.is_on_floor() and free >= 5 and not w.shut_in() and ahead > 4.0
		bad += int(not ok)
		print("%s %2d %s: on the ground %s, %d of 8 ways free, %d m of view" % ["ok  " if ok else "BAD ", i + 1, q[1], w.is_on_floor(), free, int(ahead)])
		if DisplayServer.get_name() != "headless" and Settings.has_arg("pictures"):
			await get_tree().create_timer(0.5).timeout
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.resize(480, 270)
			im.save_jpg("res://shots/spot_%02d.jpg" % (i + 1), 0.88)
	if DisplayServer.get_name() != "headless":
		a.toggle(true)
		a._over = 10 if town.map == "centre" else 21
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/atlas_%s.jpg" % town.map, 0.9)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
