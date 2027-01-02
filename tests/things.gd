extends Node
## Machines and things from close by, in good light (--test=things --what=scout:ru,tank,... [--far=6] [--high=1.6] [--fov=45] [--turn=35] [--look=1.05: how high it looks] [--out=], a window): one picture each from in front and one from behind, shots/thing_<out><what>_a.jpg, _b.jpg
var town: Node3D

func _ready() -> void:
	var o := Vector3(0, 260, 0)
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	var ground := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(90, 0.2, 90)
	b.material = town._paintbox(Color(0.50, 0.50, 0.47))
	ground.mesh = b
	add_child(ground)
	ground.position = o + Vector3(0, -0.1, 0)
	Settings.fov = float(Settings.arg("fov", "45"))
	await get_tree().create_timer(1.0).timeout
	for q in Settings.arg("what", "scout:ru,scout:de,scout:eu,armcar:red,armcar:kaiser,tank,hydrant,fieldgun,robot,drone").split(","):
		var p := q.split(":")
		var n: Node3D
		match p[0]:
			"car":
				n = town.get_node("Street").car_model(int(p[1]), false)
			"kind":                                         # cars.gd, one of its kinds
				n = load("res://scripts/cars.gd").one(int(p[1]), Color(0.80, 0.80, 0.78) if p[1] == "3" else (Color(0.20, 0.42, 0.62) if p[1] == "4" else Color(0.70, 0.13, 0.10)))
			"truck":
				n = load("res://scripts/battle/truck_model.gd").build()
			"bag":
				n = MeshInstance3D.new()
				n.mesh = load("res://scripts/war_town.gd").new()._bag()
			"wagon":
				n = load("res://scripts/folk.gd").wagon(Color(0.66, 0.56, 0.36))
			"horse", "cart":
				n = load("res://scripts/folk.gd").new()
				n.setup("man", 3)
				n.mount()
				n.only_horse()
				if p[0] == "cart":
					n.add_wagon(Color(0.66, 0.56, 0.36))
			"loco", "coach":
				n = load("res://scripts/machines.gd").make(p[0], "17.0")
			"handcart":
				n = load("res://scripts/war_town.gd").handcart()
			_:
				var t0 := Time.get_ticks_usec()
				n = load("res://scripts/machines.gd").make(p[0], p[1] if p.size() > 1 else "")
				print("%s made in %d ms" % [q, (Time.get_ticks_usec() - t0) / 1000])
		add_child(n)
		n.position = o + (Vector3(0, 1.1, 0) if p[0] == "drone" else Vector3.ZERO)
		var far := float(p[2]) if p.size() > 2 else float(Settings.arg("far", {"drone": "2.6", "robot": "6.0", "fieldgun": "5.2", "tank": "8.5", "hydrant": "9.5"}.get(p[0], "7.0")))
		var high := float(Settings.arg("high", "1.7"))
		for side in 2:
			n.rotation.y = deg_to_rad(float(Settings.arg("turn", "38"))) + PI * side
			for i in 20:
				if n.has_meta("go"):
					load("res://scripts/machines.gd").move(n, 1.6, 0.0, 0.05)
				await get_tree().process_frame
			w.look_from(o + Vector3(0, high, -far), PI, -atan2(high - float(Settings.arg("look", "1.05")), far))
			await get_tree().create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/thing_%s%s_%s.jpg" % [Settings.arg("out", ""), q.replace(":", "-"), "ab"[side]], 0.92)
		n.queue_free()
	get_tree().quit()
