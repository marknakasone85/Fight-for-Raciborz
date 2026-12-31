extends Node
## Christmas on the Rynek with a body (--test=xmaswalk --season=christmas --headless --fixed-fps 60): walk at everything from twelve sides, then stand on the carousel and see that it takes you round and lets you off
const X := preload("res://scripts/christmas.gd")
var town: Node3D
var bad := 0

func say(ok: bool, what: String) -> void:
	print(("ok   " if ok else "BAD  ") + what)
	bad += int(not ok)

func _ready() -> void:
	var w: CharacterBody3D = town.walker
	await get_tree().create_timer(2.0).timeout
	var car := Vector3(X.CAROUSEL.x, town.floor_at(X.CAROUSEL.x, X.CAROUSEL.y), X.CAROUSEL.y)
	var stuck := 0
	var goals := [X.TREE, X.DOME, X.TENT + Vector2(3, 2.5), Vector2(-5.4, 20.5), Vector2(4.4, -10.0), Vector2(22, -57)]
	if town.get_node_or_null("NewYear"):
		goals.append(town.get_node("NewYear").CARRIAGE)
	for h: Array in X.HUTS:
		goals.append(Vector2(h[0], h[1]))
	for f: Array in X.FIRS:
		goals.append(Vector2(f[0], f[1]))
	for g: Vector2 in goals:
		for k in 8:
			var d := Vector2.from_angle(TAU * k / 8.0 + 0.2)
			var from: Vector2 = g + d * 7.5
			if town.pixel(3, from.x, from.y).r > 0.02:
				continue
			w.place(Vector3(from.x, town.floor_at(from.x, from.y) + 0.1, from.y), atan2(d.x, d.y))
			_key(KEY_W, true)
			for i in 100:
				await get_tree().physics_frame
			_key(KEY_W, false)
			var at := Vector2(w.global_position.x, w.global_position.z)
			_key(KEY_S, true)                                     # and back out again
			for i in 45:
				await get_tree().physics_frame
			_key(KEY_S, false)
			if at.distance_to(Vector2(w.global_position.x, w.global_position.z)) < 1.0:
				stuck += 1
				print("     stuck at (%.1f, %.1f), height %.2f, going for (%.1f, %.1f)" % [at.x, at.y, w.global_position.y - town.floor_at(at.x, at.y), g.x, g.y])
	say(stuck == 0, "%d things walked into from every side, stuck %d times" % [goals.size(), stuck])
	w.place(car + Vector3(4.2, 0.1, 0), PI / 2)                 # up onto the carousel, by the kerb-step
	_key(KEY_W, true)
	for i in 34:
		await get_tree().physics_frame
	_key(KEY_W, false)
	var up := w.global_position - car
	say(up.y > 0.25 and Vector2(up.x, up.z).length() < 2.9, "you can step up on it (%.2f m up, %.1f m from the middle)" % [up.y, Vector2(up.x, up.z).length()])
	var a0 := atan2(up.x, up.z)
	for i in 240:
		await get_tree().physics_frame
	var after := w.global_position - car
	say(absf(angle_difference(a0, atan2(after.x, after.z))) > 1.0 and after.y > 0.25, "it takes you along (%.0f degrees in four seconds, %.1f m from the middle)" % [rad_to_deg(absf(angle_difference(a0, atan2(after.x, after.z)))), Vector2(after.x, after.z).length()])
	w.place(w.global_position + Vector3.UP * 0.03, atan2(-after.x, -after.z))
	_key(KEY_W, true)
	for i in 100:
		await get_tree().physics_frame
	_key(KEY_W, false)
	var off := w.global_position - car
	say(Vector2(off.x, off.z).length() > 3.0, "and off again (%.1f m from the middle)" % Vector2(off.x, off.z).length())
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d BAD" % bad))
	get_tree().quit()

func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)
