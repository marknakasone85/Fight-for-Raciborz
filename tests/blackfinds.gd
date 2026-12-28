extends Node
## Do the things lying about ever go black? (--test=blackfinds --level=1241 --stage=1, a window): looks at each from 1.6 m, says which parts are nearly black, and again 4 s later. shots/bf_<n>.jpg of the dark ones
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	var lv: Node = town.level
	lv.god = true
	town.hud.visible = false
	lv.screen.visible = false
	town.walker.arms.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 40
	cam.current = true
	for turn in 2:
		var dark := 0
		var n := 0
		for q: Array in lv.view["found"]:
			var p := Vector3(q[2], town.floor_at(q[2], q[3]) + 0.25, q[3])
			cam.global_position = p + Vector3(0.9, 1.0, 0.9)
			cam.look_at(p)
			for i in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			var c := 0
			for i in 21:
				for j in 21:
					var x := im.get_pixel(int(im.get_width() * (0.40 + 0.01 * i)), int(im.get_height() * (0.40 + 0.01 * j)))
					c += int(x.get_luminance() < 0.02)
			n += 1
			if c > 40:
				dark += 1
				if turn == 0:
					var near: Node3D = null
					for k in lv._found_nodes if "_found_nodes" in lv else {}:
						pass
					for m in lv.find_children("*", "MeshInstance3D", true, false):
						if (m as Node3D).global_position.distance_to(p) < 1.2 and m.is_visible_in_tree():
							var mt: Material = m.material_override if m.material_override else (m.mesh.material if m.mesh is PrimitiveMesh else null)
							if mt is StandardMaterial3D:
								print("   ", m.mesh.get_class(), " ", mt.albedo_color, " rid ", mt.get_rid().get_id() & 0xffffffff, " param ", RenderingServer.material_get_param(mt.get_rid(), "albedo"), " rough ", RenderingServer.material_get_param(mt.get_rid(), "roughness"))
								if Settings.has_arg("heal"):
									mt.albedo_color = mt.albedo_color.lightened(0.01)
				im.save_jpg("res://shots/bf_%d_%d.jpg" % [turn, n], 0.9)
		print("turn %d: %d of %d dark" % [turn, dark, n])
		await get_tree().create_timer(4.0).timeout
	get_tree().quit()
