extends Node
## Can you step over low things, and only low things? (tests/game.pl 60 --headless --path . -- --test=kerbs) Puts slabs of different heights in front of the player
## on the Rynek, walks at each straight and at a slant, and up a flight of stairs. walker.gd _step_up().
var town: Node3D
var bad := 0


func slab(at: Vector3, size: Vector3, yaw: float) -> StaticBody3D:
	var b := StaticBody3D.new()
	var s := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = size
	s.shape = x
	b.add_child(s)
	add_child(b)
	b.global_position = at
	b.rotation.y = yaw
	return b


func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	var w: CharacterBody3D = town.walker
	var y := 60.0                                          # (up in the air, on a floor of its own: nothing else in the way)
	var o := Vector3(0, y, 0)
	slab(o + Vector3(0, -0.5, 0), Vector3(40, 1, 40), 0)
	for q: Array in [[0.10, true], [0.15, true], [0.25, true], [0.40, true], [0.60, false], [1.10, false]]:
		for yaw: float in [0.0, 0.7]:
			var b := slab(o + Vector3(0, float(q[0]) * 0.5, -4), Vector3(9, q[0], 4), yaw)
			w.place(o + Vector3(0, 0.05, 2.5), 0.0)
			await get_tree().create_timer(0.2).timeout
			w.drive = Vector3(0, 0, -2.9)
			var top := 0.0
			for i in 150:
				await get_tree().physics_frame
				top = maxf(top, w.global_position.y - y)
			var over := w.global_position.z < -3.0 and top > float(q[0]) - 0.06
			bad += int(over != q[1])
			print("%s a slab %.2f m high, %s: %s" % ["ok  " if over == q[1] else "BAD ", q[0], "at a slant" if yaw > 0.0 else "straight on", "over it" if over else "stopped"])
			b.free()
	var stairs: Array = []
	for i in 10:
		stairs.append(slab(o + Vector3(0, 0.09 + i * 0.18, -1.0 - i * 0.30 - 3.0), Vector3(3, 0.18, 6), 0))
	w.place(o + Vector3(0, 0.05, 2.0), 0.0)
	var high := 0.0
	for i in 260:
		await get_tree().physics_frame
		high = maxf(high, w.global_position.y - y)
	bad += int(high < 1.75)
	print("%s ten stairs: %.2f m up" % ["ok  " if high > 1.75 else "BAD ", high])
	w.drive = Vector3.INF
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
