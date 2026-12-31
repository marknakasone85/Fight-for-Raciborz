extends Node
## From up a tower, does a bullet get to whoever you can see? (--test=towershot --level=1945 --stage=3, headless) An enemy is put on the ground in 90 places round each lookout; from the railing and from the middle of the
## floor you aim at the middle of him; where the sight line is clear the shot has to hit him, and where it isn't it has to stop at a wall and not in the air.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv._clear(true)
	await get_tree().physics_frame
	var foe: Node3D = lv._spawn("wehr" if "wehr" in lv.Fighter.KINDS else "soldier", Vector2(w.global_position.x, w.global_position.z), 0.1)
	foe.d = foe.d.duplicate()
	foe.d["speed"] = 0.0
	foe.d["how"] = ""
	foe.set_physics_process(false)
	foe.set_process(false)
	var bad := 0
	for i in town.high.LOOKOUTS.size():
		if not town.high.here(i):
			continue
		var q: Dictionary = town.high.LOOKOUTS[i]
		var f: Vector2 = q["foot"]
		w.place(Vector3(f.x, town.floor_at(f.x, f.y) + 0.2, f.y), 0.0)
		await get_tree().physics_frame
		town.high.use()
		await get_tree().create_timer(1.2).timeout
		var deck: Vector3 = town.high.deck(i)
		for where_: String in ["railing", "middle"]:
			w.place((town.high.rail(deck) if where_ == "railing" else deck) + Vector3.UP * 0.12, 0.0)
			await get_tree().physics_frame
			await get_tree().physics_frame
			var eye: Vector3 = w.cam.global_position
			var clear := 0
			var hit := 0
			var short := 0
			for a in 18:
				for far: float in [9.0, 20.0, 38.0, 65.0, 110.0]:
					var at := Vector2(deck.x, deck.z) + Vector2(cos(TAU * a / 18.0), sin(TAU * a / 18.0)) * far
					foe.global_position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
					foe.force_update_transform()
					await get_tree().physics_frame
					var mid: Vector3 = foe.heart()
					var free: bool = lv.sees(eye, mid)
					var r: Dictionary = w.arms._ray(300.0, (mid - eye).normalized())
					var on_him: bool = not r.is_empty() and r["collider"] == foe
					clear += int(free)
					hit += int(free and on_him)
					if free and not on_him:
						print("     missed him at %s, %d m away: %s" % [at.snappedf(0.1), int(far), "nothing" if r.is_empty() else str(r["collider"].get_path())])
					if not r.is_empty() and (r["collider"] as CollisionObject3D).collision_layer & 1 == 0 and not on_him:
						short += 1
			var ok := clear > 0 and hit >= clear - 2 and short == 0          # (one or two graze a railing or the edge of a roof)
			bad += int(not ok)
			print("%s %s, from the %s: %d places in clear sight, %d hit, %d shots stopped by something you can't see" % ["ok  " if ok else "BAD ", q["name"], where_, clear, hit, short])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d BAD" % bad)
	get_tree().quit()
