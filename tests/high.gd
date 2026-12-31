extends Node
## High ground (--test=high --headless [--level=1945 --stage=3]): up each tower with F, can you fall off, can you see and shoot from there, and down again; and are there roofs for marksmen round these places (--near="8,34;...")?
## In a window (--hud) it takes pictures.
var town: Node3D
var bad := 0
func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", what])

func key(k: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k as Key
	e.keycode = k as Key
	e.pressed = down
	Input.parse_input_event(e)

func press_f() -> void:
	key(KEY_F, true)
	await get_tree().physics_frame
	key(KEY_F, false)
	await get_tree().create_timer(0.3).timeout

func shoot(nm: String) -> void:
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/%s.jpg" % nm, 0.9)
		print("PIC ", nm)

func _ready() -> void:
	await get_tree().create_timer(1.2).timeout
	var h: Node3D = town.high
	var w: CharacterBody3D = town.walker
	var lv: Node = town.level
	if lv:
		lv.god = true
	for i in h.LOOKOUTS.size():
		if not h.here(i):
			continue
		var q: Dictionary = h.LOOKOUTS[i]
		var f: Vector2 = q["foot"]
		w.place(Vector3(f.x, town.floor_at(f.x, f.y) + 0.2, f.y), 0.0)
		await get_tree().create_timer(0.4).timeout
		say(h.offer().begins_with("F   Climb up") and not w.shut_in(), "%s: at its foot: \"%s\"" % [q["name"], h.offer()])
		var d := (q.get("door", q["at"]) as Vector2) - f
		w.rotation.y = atan2(-d.x, -d.y)
		await shoot("high_%d_foot" % i)
		await use_()
		await get_tree().create_timer(0.7).timeout
		var c: Vector3 = h.deck(i)
		say(w.is_on_floor() and w.global_position.distance_to(c) < 1.0 and not w.shut_in(), "   up: %.1f m over the street" % (w.global_position.y - town.floor_at(c.x, c.z)))
		await shoot("high_%d_up" % i)
		w.cam.rotation.x = -0.42
		await shoot("high_%d_down" % i)
		w.cam.rotation.x = 0.0
		for k in 8:                                        # run at every side, jumping
			w.rotation.y = TAU * k / 8.0
			key(KEY_W, true)
			key(KEY_SHIFT, true)
			for j in 3:
				key(KEY_SPACE, true)
				await get_tree().create_timer(0.12).timeout
				key(KEY_SPACE, false)
				await get_tree().create_timer(0.45).timeout
			key(KEY_W, false)
			key(KEY_SHIFT, false)
		await get_tree().create_timer(0.5).timeout
		say(absf(w.global_position.y - c.y) < 0.95 and h.up(w.global_position), "   eight runs at the railing: still up there (%.1f)" % (w.global_position.y - c.y))
		var seen := 0
		var all := 0
		for r in range(20, 100, 10):
			for k in 24:
				var p := Vector3(c.x + cos(TAU * k / 24.0) * r, 0, c.z + sin(TAU * k / 24.0) * r)
				if lv == null or lv.paths.open(p):
					all += 1
					p.y = town.floor_at(p.x, p.z) + 1.4
					var hit := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * 1.65 + (p - c).normalized() * 0.6, p, 1, [w.get_rid()]))
					seen += int(hit.is_empty())
		print("     sees %d of %d places within 90 m" % [seen, all])
		await use_()
		say(not h.up(w.global_position) and Vector2(w.global_position.x, w.global_position.z).distance_to(f) < 1.0, "   and down again")
	if lv:
		lv.paths.finish()
		for q: String in str(Settings.arg("near", "")).split(";", false):
			var a := Vector2(float(q.split(",")[0]), float(q.split(",")[1]))
			w.place(Vector3(a.x, town.floor_at(a.x, a.y) + 0.2, a.y), 0.0)
			await get_tree().create_timer(0.3).timeout
			var t0 := Time.get_ticks_msec()
			var who: Array = lv._perch(str(Settings.arg("kind", "wehr")), a, 3)
			print("ROOFS round %s: %d, %d ms" % [a, who.size(), Time.get_ticks_msec() - t0])
			for id: int in who:
				var f: Node3D = lv.fighters[id]
				var v: Vector3 = lv.vantage(f.global_position, w.global_position, 60.0)
				say(v != Vector3.INF, "   one at %s, %.1f m up, %.0f m off; you see him from %s" % [f.global_position.round(), f.global_position.y - town.height(f.global_position.x, f.global_position.z), f.global_position.distance_to(w.global_position), v.round() if v != Vector3.INF else "NOWHERE"])
			if not who.is_empty():
				var f: Node3D = lv.fighters[who[0]]
				w.place(lv.vantage(f.global_position, w.global_position, 40.0) + Vector3.UP * 0.2, 0.0)
				var to: Vector3 = f.heart() - w.cam.global_position
				w.rotation.y = atan2(-to.x, -to.z)
				w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
				await get_tree().create_timer(0.4).timeout
				f.act("glint")
				await get_tree().create_timer(1.1).timeout
				await shoot("high_glint")
				f.act("glint")
				w.cam.fov = 20.0
				await get_tree().create_timer(0.9).timeout
				await shoot("high_near")
				w.cam.fov = 75.0
				var p: Vector3 = f.global_position
				lv._take(who[0], 500.0, Vector3.FORWARD, 1)
				await get_tree().create_timer(0.7).timeout
				await shoot("high_fall")
				await get_tree().create_timer(3.0).timeout
				if is_instance_valid(f):
					say(absf(f.global_position.y - town.floor_at(f.global_position.x, f.global_position.z)) < 0.5, "   shot: he falls off the roof, %.1f m, to the ground" % (p.y - f.global_position.y))
			lv._clear(true)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()


func use_() -> void:                                         # (tests have the walker's own keys switched off: what F does)
	town.high.use()
	await get_tree().create_timer(0.3).timeout
