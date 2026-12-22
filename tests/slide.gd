extends Node
## Step on the toboggan run (tests/game.pl 40 --headless --path . -- --test=slide --map=east --nolevel): are you at the bottom, and how long did it take?
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var l: PackedVector2Array = town.arboretum.run_line()
	town.walker.place(Vector3(l[1].x, town.height(l[1].x, l[1].y) + 0.6, l[1].y), 2.0)
	var t := 0.0
	var top := 0.0
	while t < 25.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		top = maxf(top, town.arboretum._fast)
		if t > 1.0 and town.arboretum._slid < 0.0:
			break
	var p: Vector3 = town.walker.global_position
	var off := Vector2(p.x, p.z).distance_to(l[-1])
	print("down in %.1f s, top speed %.0f km/h, %.1f m from the end, %.1f m above the ground" % [t, top * 3.6, off, p.y - town.height(p.x, p.z)])
	print("RESULT ", "ALL GOOD" if off < 4.0 and t > 4.0 and t < 20.0 else "PROBLEMS")
	get_tree().quit()
