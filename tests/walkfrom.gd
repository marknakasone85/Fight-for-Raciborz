extends Node
## Hold W from one place towards another, with the level's fighters gone (--test=walkfrom --level=1945 --stage=3 --pts="x,z>x,z;..." --headless): is anything in the way? For places where a computer player got stuck
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var w: CharacterBody3D = town.walker
	if town.level:
		town.level.god = true
	var bad := 0
	for q: String in str(Settings.arg("pts", "")).split(";", false):
		var a := q.split(">")[0].split(",")
		var b := q.split(">")[1].split(",")
		var from := Vector2(float(a[0]), float(a[1]))
		var to := Vector2(float(b[0]), float(b[1]))
		for id: int in (town.level.fighters.keys() if town.level else []):
			town.level.fighters[id].global_position.y -= 60.0
		w.place(Vector3(from.x, town.floor_at(from.x, from.y) + 0.2, from.y), atan2(from.x - to.x, from.y - to.y))
		var e := InputEventKey.new()
		e.physical_keycode = KEY_W
		e.keycode = KEY_W
		e.pressed = true
		Input.parse_input_event(e)
		var t := 0.0
		while t < 12.0 and Vector2(w.global_position.x, w.global_position.z).distance_to(to) > 0.8:
			await get_tree().physics_frame
			t += 1.0 / Engine.physics_ticks_per_second
		e = e.duplicate()
		e.pressed = false
		Input.parse_input_event(e)
		await get_tree().create_timer(0.2).timeout
		var d := Vector2(w.global_position.x, w.global_position.z).distance_to(to)
		bad += int(d > 1.3)
		print("%s %s to %s: %.1f s, %.1f m short" % ["ok  " if d <= 1.3 else "BAD ", from, to, t, d])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
