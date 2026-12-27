extends Node
## Can somebody get away from here? From each place, hold W for four seconds in sixteen directions (--test=wayout --level=dragon --stage=1 --at="x,z;x,z" [--headless]): how far they got. Nobody's stuck where most ways lead somewhere.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var w: CharacterBody3D = town.walker
	if town.level:
		town.level.god = true
		for f: Node3D in town.level.fighters.values():
			f.global_position.y -= 60.0
	var bad := 0
	var e := InputEventKey.new()
	e.physical_keycode = KEY_W
	e.keycode = KEY_W
	for q: String in str(Settings.arg("at")).split(";", false):
		var o := Vector2(float(q.split(",")[0]), float(q.split(",")[1]))
		var out: Array = []
		for i in 16:
			w.place(Vector3(o.x, town.floor_at(o.x, o.y) + 0.2, o.y), TAU * i / 16.0)
			e = e.duplicate()
			e.pressed = true
			Input.parse_input_event(e)
			for k in 4 * Engine.physics_ticks_per_second:
				await get_tree().physics_frame
			e = e.duplicate()
			e.pressed = false
			Input.parse_input_event(e)
			if Vector2(w.global_position.x, w.global_position.z).distance_to(o) < 3.5:
				var why := ""
				for k in w.get_slide_collision_count():
					var h: KinematicCollision3D = w.get_slide_collision(k)
					why += " %s (%s) facing %s at %s;" % [h.get_collider().name, h.get_collider().get_parent().name, h.get_normal().snappedf(0.01), (h.get_position() - w.global_position).snappedf(0.01)]
				print("     way %d stops at %s:%s" % [i, w.global_position.snappedf(0.01), why])
			out.append(snappedf(Vector2(w.global_position.x, w.global_position.z).distance_to(o), 0.1))
		var free := out.filter(func(d: float) -> bool: return d > 4.0).size()
		bad += int(free < 6)
		print("%s from %s: %d of 16 ways lead away %s" % ["ok  " if free >= 6 else "BAD ", o, free, out])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
