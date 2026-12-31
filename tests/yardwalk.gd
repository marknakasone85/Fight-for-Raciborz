extends Node
## Every playground, pitch, monument and petrol station with a body: walk into it from four sides, then turn round; is there always a way out? --test=yardwalk [--map=east] [--part=0/3] --headless --fixed-fps 60
var town: Node3D
func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func _go(w: CharacterBody3D, yaw: float, frames: int) -> float:
	var from := w.global_position
	w.place(from + Vector3.UP * 0.02, yaw)
	_key(KEY_W, true)
	for i in frames:
		await get_tree().physics_frame
	_key(KEY_W, false)
	return Vector2(w.global_position.x - from.x, w.global_position.z - from.z).length()

func _ready() -> void:
	var w: CharacterBody3D = town.walker
	await get_tree().create_timer(1.5).timeout
	var part := Settings.arg("part", "0/1")
	var goals := []
	for y: Dictionary in town.fresh["yards"]:
		if y["k"] != "graves":
			goals.append([y["k"], Vector2(y["b"][0], y["b"][1]), minf(maxf(y["b"][4], y["b"][5]), 14.0)])
	for m: Array in town.fresh["marks"]:
		goals.append([m[0], Vector2(m[2], m[3]), 4.0])
	var stuck := 0
	var tried := 0
	for g in goals.size():
		if g % int(part.get_slice("/", 1)) != int(part.get_slice("/", 0)):
			continue
		for k in 4:
			var d := Vector2.from_angle(TAU * k / 4.0 + g)
			var from: Vector2 = goals[g][1] + d * (float(goals[g][2]) + 3.0)
			if town.pixel(3, from.x, from.y).r > 0.02 or town.height(from.x, from.y) < town.river + 0.5:
				continue
			tried += 1
			w.place(Vector3(from.x, town.floor_at(from.x, from.y) + 0.1, from.y), 0.0)
			await _go(w, atan2(d.x, d.y), 60 + int(float(goals[g][2]) * 6.0))
			var at := w.global_position
			var best := 0.0
			for t in 4:                                           # back, right, left, on
				w.place(at + Vector3.UP * 0.02, 0.0)
				best = maxf(best, await _go(w, atan2(-d.x, -d.y) + [0.0, 0.9, -0.9, PI][t], 45))
				if best > 1.6:
					break
			if best <= 1.6:
				stuck += 1
				print("     stuck at %s, (%.1f, %.1f), %.2f above the ground, %.1f m at best" % [goals[g][0], at.x, at.z, at.y - town.height(at.x, at.z), best])
	print("%s   %d places tried from %d sides, stuck %d times" % ["ok" if stuck == 0 else "BAD", goals.size(), tried, stuck])
	print("RESULT %s" % ("ALL GOOD" if stuck == 0 else "%d BAD" % stuck))
	get_tree().quit()
