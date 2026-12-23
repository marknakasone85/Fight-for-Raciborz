extends Node
## Marksmen: can each be hit from where vantage() says? (--test=snipertest --level=1945 --stage=3 --near="8,34" --rounds=6 --headless) Stands there, aims with the camera and asks the bullets' own ray.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var lv: Node = town.level
	lv.god = true
	lv.paths.finish()
	var w: CharacterBody3D = town.walker
	var bad := 0
	var all := 0
	for r in int(Settings.arg("rounds", "6")):
		for q: String in str(Settings.arg("near", "")).split(";", false):
			var a := Vector2(float(q.split(",")[0]), float(q.split(",")[1]))
			w.place(Vector3(a.x, town.floor_at(a.x, a.y) + 0.2, a.y), 0.0)
			await get_tree().physics_frame
			for id: int in lv._perch(str(Settings.arg("kind", "wehr")), a, 3):
				var f: Node3D = lv.fighters[id]
				all += 1
				var v: Vector3 = lv.vantage(f.global_position, w.global_position, 60.0)
				if v == Vector3.INF:
					bad += 1
					print("BAD  nowhere to shoot at %s from" % f.global_position.round())
					continue
				w.place(v + Vector3.UP * 0.2, 0.0)
				await get_tree().create_timer(0.15).timeout
				var see: bool = lv.sees(w.cam.global_position, f.heart())
				var d: Vector3 = f.heart() - w.cam.global_position
				var hit := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(w.cam.global_position, w.cam.global_position + d * 1.2, 5, [w.get_rid()]))
				var ok: bool = see and not hit.is_empty() and hit["collider"] == f
				bad += int(not ok)
				if not ok:
					print("BAD  %s from %s (stands at %s): sees %s, the bullet meets %s" % [f.global_position.round(), v.round(), w.global_position.snappedf(0.1), see, hit.get("collider", "nothing")])
			lv._clear(true)
	print("RESULT %s: %d of %d can be shot" % ["ALL GOOD" if bad == 0 else "PROBLEMS", all - bad, all])
	get_tree().quit()
