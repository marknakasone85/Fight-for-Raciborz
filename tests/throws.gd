extends Node
## Throwing and changing weapons (asked):  tests/game.pl 80 --headless --path . -- --test=throws --level=1920 --stage=3     (a window with --hud: shots/throw_1.jpg the arc, shots/aim_clear_*.jpg the sights)
## Where the ring is, the grenade comes down, near and far; it stops an armoured car; the number keys work while a weapon loads, and it's loaded when you come back to it.
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func key(k: int, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/%s.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.88)


func _ready() -> void:
	await get_tree().create_timer(3.5 if DisplayServer.get_name() == "headless" else 8.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var arms: Node3D = w.arms
	lv.god = true
	w.set_process_unhandled_input(true)                # (off in tests, so that they never touch the real mouse)
	lv.screen._scouts_t = 0.01
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	lv.kit["traps"]["grenade"] = 20
	lv.trap_pick = "grenade"
	var dir := Vector3.FORWARD                         # the way with the most room
	var far := 0.0
	for a in 24:
		var d := Vector3(cos(TAU * a / 24.0), 0, sin(TAU * a / 24.0))
		var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(w.cam.global_position, w.cam.global_position + d * 60.0, 1, [w.get_rid()]))
		var f: float = 60.0 if r.is_empty() else w.cam.global_position.distance_to(r["position"])
		if f > far:
			far = f
			dir = d
	w.rotation.y = atan2(-dir.x, -dir.z)
	for q: Array in [[-0.55, "at my feet"], [-0.16, "a little way off"], [-0.03, "far"], [0.35, "as far as I can"]]:
		w._pitch = q[0]
		w.cam.rotation.x = q[0]
		await get_tree().physics_frame
		await get_tree().physics_frame
		var had: Array = lv._traps.keys()
		key(KEY_G, true)
		await get_tree().create_timer(0.25).timeout
		var ring: Vector3 = lv._throw_to()
		var shown: bool = lv._arc_dots != null and lv._arc_dots.visible
		if q[1] == "a little way off":
			await snap("throw_1")
		key(KEY_G, false)
		await get_tree().create_timer(0.1).timeout
		var now: Array = lv._traps.keys().filter(func(k: int) -> bool: return not had.has(k))
		say(shown and now.size() == 1 and (lv._traps[now[0]]["at"] as Vector3).distance_to(ring) < 0.3 and not lv._arc_dots.visible, "%s: %.0f m, the ring shows it and that's where it goes" % [q[1], ring.distance_to(w.global_position)])
	await get_tree().create_timer(3.5).timeout
	var at: Vector3 = w.global_position + dir * minf(24.0, far - 3.0)
	var car: Node3D = lv._spawn("armcar", Vector2(at.x, at.z), 0.1)
	car.d = car.d.duplicate()
	car.d["dmg"] = 0
	car.d["speed"] = 0.0
	var n := 0
	while n < 4 and is_instance_valid(car) and not car.down:
		var to: Vector3 = car.heart() - w.cam.global_position
		w.rotation.y = atan2(-to.x, -to.z)
		w._pitch = atan2(to.y, Vector2(to.x, to.z).length())
		w.cam.rotation.x = w._pitch
		key(KEY_G, true)
		await get_tree().create_timer(0.3).timeout
		if n == 0:
			await snap("throw_2")
		key(KEY_G, false)
		n += 1
		await get_tree().create_timer(2.2).timeout
	say((not is_instance_valid(car) or car.down) and n <= 3, "an armoured car %.0f m away: %d grenades" % [at.distance_to(w.global_position), n])
	# the number keys
	var slow: int = arms.owned.find(lv._index("wz29"))
	if slow >= 0 and arms.owned.size() > 1:
		var other := 0 if slow != 0 else 1
		arms.take(arms.owned[slow])
		await get_tree().create_timer(0.4).timeout
		arms.use()
		await get_tree().create_timer(0.1).timeout
		var left: float = arms.busy
		key(KEY_1 + other, true)
		key(KEY_1 + other, false)
		await get_tree().create_timer(0.12).timeout
		say(left > 0.9 and arms.now == arms.owned[other], "%d while the rifle loads (%.1f s to go): the other weapon" % [other + 1, left])
		key(KEY_1 + slow, true)
		key(KEY_1 + slow, false)
		await get_tree().create_timer(0.12).timeout
		say(arms.now == arms.owned[slow] and arms.busy > 0.5, "straight back: it's still loading (%.1f s)" % arms.busy)
		arms.take(arms.owned[other])
		await get_tree().create_timer(1.4).timeout
		arms.take(arms.owned[slow])
		say(arms.busy < 0.3, "a moment later: it loaded while it was away")
	# the sights
	if DisplayServer.get_name() != "headless":
		for g: String in ["wz29", "grot", "hunting", "ur"]:
			var i: int = lv._index(g)
			if not lv.kit["arms"].has(i):
				lv.kit["arms"].append(i)
			lv._dress(i)
			var f: Node3D = lv._spawn("bolshevik", Vector2((w.global_position + dir * 20.0).x, (w.global_position + dir * 20.0).z), 0.2)
			f.d = f.d.duplicate()
			f.d["dmg"] = 0
			f.d["speed"] = 0.0
			arms.aim_wish = true
			for k in 60:
				var to: Vector3 = f.heart() - w.cam.global_position
				w.rotation.y = atan2(-to.x, -to.z)
				w._pitch = atan2(to.y, Vector2(to.x, to.z).length())
				w.cam.rotation.x = w._pitch
				await get_tree().process_frame
			await snap("aim_clear_" + g)
			arms.aim_wish = false
			lv.drop(f.id)
			await get_tree().create_timer(0.3).timeout
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
