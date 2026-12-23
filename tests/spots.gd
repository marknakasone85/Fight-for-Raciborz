extends Node
## A picture of every place where a level tells you to do something, to see whether what it talks about is there (asked: a fire you had to put out wasn't there to see).
##   tests/game.pl 110 --path . --resolution 640x400 --position 3200,2200 -- --test=spots --level=1683 --stage=1      -> shots/spot_1683_1_<step>_<n>.jpg
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	var s: int = lv.view["stage"]
	lv.god = true
	town.hud.visible = false
	lv.screen.visible = false
	var cam := Camera3D.new()
	cam.fov = 62.0
	add_child(cam)
	cam.current = true
	town.walker.process_mode = Node.PROCESS_MODE_DISABLED
	var steps: Array = lv.PLAY[s]["steps"]
	for i in steps.size():
		if steps[i]["do"] != "use":
			continue
		for id: int in lv.fighters.keys():
			if lv.fighters[id].d["side"] == 1:
				lv.drop(id)
		lv._i = i - 1
		lv._next_step()
		var l: Array = steps[i]["spots"]
		for j in l.size():
			var at := Vector3(l[j][0].x, town.floor_at(l[j][0].x, l[j][0].y), l[j][0].y)
			town.walker.place(at + Vector3(0.4, 0.1, 0.4), 0.0)
			await get_tree().create_timer(0.5).timeout
			at.y = town.walker.global_position.y
			town.walker.visible = false
			var best := at + Vector3(0, 2.2, 4.6)
			var far := 0.0
			for a in 12:
				var d := Vector3(cos(TAU * a / 12.0), 0, sin(TAU * a / 12.0)) * 4.6 + Vector3.UP * 2.0
				var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.0, at + d, 1, [town.walker.get_rid()]))
				var f: float = 4.6 if r.is_empty() else (r["position"] as Vector3).distance_to(at + Vector3.UP)
				if f > far + 0.3:
					far = f
					best = at + Vector3.UP + (d - Vector3.UP).normalized() * maxf(1.2, f - 0.3)
			for n: Node3D in lv.get_meta("spotart", {}).values():          # from its front, if there's room
				if Vector2(n.position.x, n.position.z).distance_to(Vector2(at.x, at.z)) < 6.5 and not n._done:
					var big: float = 7.5 if n.what in ["van", "vanwheel", "bus", "mast", "pole", "flagpole"] else 4.2
					var e: Vector3 = n.position + (n._z + n._x * 0.45).normalized() * big + Vector3.UP * (2.4 if big > 5.0 else 1.9)
					var r2 := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(n.position + n._z * 0.3 + Vector3.UP * 1.2, e, 1, [town.walker.get_rid()]))
					if not r2.is_empty():
						e = (r2["position"] as Vector3).lerp(n.position + Vector3.UP * 1.2, 0.1)
					best = e
					at = n.position + Vector3.UP * (0.8 if big > 5.0 else 0.1)
			cam.look_at_from_position(best, at + Vector3.UP * 0.7)
			cam.current = true
			await get_tree().create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/shots/spot_%s_%d_%02d_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, s, i, j], 0.85)
			if Settings.has_arg("after"):
				for q: Array in lv._left.duplicate():
					if q[1] == l[j][0]:
						lv._left.erase(q)
				lv._show_spots()
				await get_tree().create_timer(0.8).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("%s/shots/spot_%s_%d_%02d_%db.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, s, i, j], 0.85)
			print("SPOT %s_%d_%02d_%d %s" % [town.level_name, s, i, j, l[j][1]])
	get_tree().quit()
