extends Node
## Every place in a stage where you press F, through your own eyes: standing there and looking at what you're working on, with the words on the screen (--test=spoteye --hud --level=1921 --stage=2, a window) -> shots/eye_<level>_<stage>_<n>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	var s: int = lv.view["stage"]
	var n := 0
	var steps: Array = lv.PLAY[s]["steps"]
	for i in steps.size():
		if steps[i]["do"] != "use":
			continue
		for id: int in lv.fighters.keys():
			if lv.fighters[id].d["side"] == 1 and lv.fighters[id].kind != "fieldgun":
				lv.drop(id)
		lv._i = i - 1
		lv._next_step()
		await get_tree().create_timer(0.6).timeout
		for q: Array in (lv.view["spots"] as Array).duplicate():
			var at := Vector3(q[1], town.floor_at(q[1], q[2]) + 0.1, q[2])
			var best := 0.0
			var far := 99.0
			w.place(at, 0.0)
			await get_tree().create_timer(0.3).timeout
			for a in 24:                                     # towards the nearest solid thing: that's what it's about
				var d := Vector3(sin(TAU * a / 24.0), 0, cos(TAU * a / 24.0))
				var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.4, at + Vector3.UP * 1.4 + d * 6.0, 1, [w.get_rid()]))
				if not r.is_empty() and (r["position"] as Vector3).distance_to(at) < far:
					far = (r["position"] as Vector3).distance_to(at)
					best = atan2(-d.x, -d.z)
			if far > 90.0 or Settings.has_arg("back"):          # nothing there to face, or --back: from three steps away
				var out := Vector3(2.0, 0, 2.0) if far > 90.0 else Vector3(sin(best), 0, cos(best)) * 1.9
				at += out
				at.y = town.floor_at(at.x, at.z) + 0.1
				best = atan2(out.x, out.z)
			w.place(at, best)
			w._pitch = -0.02
			w.cam.rotation.x = -0.02
			await get_tree().create_timer(0.7).timeout
			n += 1
			print("EYE %d %s, something solid %.1f m away" % [n, q[3], far])
			get_viewport().get_texture().get_image().save_jpg("res://shots/eye_%s_%d_%d.jpg" % [town.level_name, s, n], 0.9)
	get_tree().quit()
