extends Node
## How the machines go down (--test=robots --level=pocket --stage=1, a window): robots, a drone, an armoured car stopped one after another, pictures as they fall: shots/robot_<n>.jpg. Headless: do they lie down, and does anybody stand in the wreck?
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	town.hud.visible = Settings.has_arg("hud")
	lv.screen.visible = Settings.has_arg("hud")
	for id: int in lv.fighters.keys():
		lv.drop(id)
	w.place(Vector3(-4, town.floor_at(-4, 30) + 0.1, 30), 0.0)
	await get_tree().create_timer(0.6).timeout
	var l: Array[Node3D] = []
	var kinds := ["robot", "robot", "robot", "drone", "scout", "tank"]
	var n := 0
	for i in kinds.size():                                    # one at a time, close by
		var p := Vector2(-6.0 + (i % 3) * 3.0, 19.0 - (i % 2) * 2.0)
		var f: Node3D = lv._spawn(kinds[i], p, 0.1)
		f.set_physics_process(false)
		f.global_position = Vector3(p.x, town.floor_at(p.x, p.y) + (2.6 if kinds[i] == "drone" else 0.0), p.y)
		f.yaw = PI + 0.4
		f.rotation.y = f.yaw
		l.append(f)
		await get_tree().create_timer(0.5).timeout
		var dir: Vector3 = ((f.global_position - w.global_position) * Vector3(1, 0, 1)).normalized()
		lv._fell(f.id, dir)                                  # as the game does it
		for k in 6:
			await get_tree().create_timer([0.05, 0.35, 0.35, 0.5, 0.9, 2.2][k]).timeout
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("res://shots/robot_%02d.jpg" % n, 0.9)
			n += 1
	await get_tree().create_timer(2.0).timeout
	for f in l:
		if is_instance_valid(f) and f.kind == "robot":
			var top: Node3D = f.machine.get_node("Top")
			say(top.global_position.y - town.floor_at(top.global_position.x, top.global_position.z) < 1.0, "robot %d lies down: its middle is %.2f m over the ground" % [f.id, top.global_position.y - town.floor_at(top.global_position.x, top.global_position.z)])
			say(f.down and f.collision_layer == 0, "nothing to bump into")
	lv._sweep()
	await get_tree().create_timer(3.0).timeout
	say(l.all(func(f: Variant) -> bool: return not is_instance_valid(f) or f.kind == "drone"), "swept away afterwards")
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d BAD" % bad))
	get_tree().quit()
