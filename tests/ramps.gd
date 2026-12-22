extends Node
## Up and down both ramps to the platforms by the castle gate in 1241, down the middle and near the edges:
## tests/game.pl 60 --headless --fixed-fps 60 --path . -- --test=ramps --level=1241 --stage=1
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	town.level.god = true
	var w: CharacterBody3D = town.walker
	var bad := 0
	for s: float in [1.0, -1.0]:
		for off: float in [0.0, 0.45, -0.45, 0.7, -0.7]:
			var z := -419.0 + 12.6 * s + off
			var a := Vector3(105.5, 0, z)
			var b := Vector3(117.8, 0, z)
			w.place(Vector3(a.x, town.floor_at(a.x, a.z) + 0.3, a.z), 0.0)
			await get_tree().create_timer(0.3).timeout
			for leg: Array in [["up", b], ["down", a]]:
				var t := 0.0
				while Vector2(w.global_position.x - leg[1].x, w.global_position.z - z).length() > 0.5 and t < 8.0:
					var d: Vector3 = leg[1] - w.global_position
					d.y = 0.0
					w.drive = d.normalized() * 3.0
					await get_tree().physics_frame
					t += 1.0 / 60.0
				w.drive = Vector3.ZERO
				var ok: bool = t < 8.0 and (leg[0] == "down" or w.global_position.y > town.era.deck_y(z) - 0.4)
				bad += int(not ok)
				print("%s ramp %d, %.2f m from the middle, %s: %.1f s, at %s" % ["ok  " if ok else "BAD ", int(s), off, leg[0], t, w.global_position])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
