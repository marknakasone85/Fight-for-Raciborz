extends Node
## Everything from a metre or two away (--test=closeup --out=close [--year=...] [--only=walls|ground|faces], a window): walls found by looking for them, the ground at your feet, faces. shots/<out>_<what>.jpg
var town: Node3D
const WALLS := [["house", -14, 0, -90], ["brick", 14, -39, 80], ["farny", 10, 104, 102], ["castle", 48, -400, 8], ["flats", -120, -66, 70], ["shop", -14, 20, -74], ["street", 60, 160, 30], ["door", -128, 30, -68]]
const GROUND := [["rynek", -10, 24], ["cobbles", 48, -392], ["pavement", -128, 30], ["road", 60, 160], ["park", -196, 748]]

func snap(n: String) -> void:
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/%s_%s.jpg" % [ProjectSettings.globalize_path("res://"), Settings.arg("out", "close"), n], 0.92)

func _ready() -> void:
	var only := Settings.arg("only", "walls,ground,faces")
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	await get_tree().create_timer(2.5).timeout
	if "walls" in only:
		for q: Array in WALLS:
			var o := Vector3(q[1], town.floor_at(q[1], q[2]) + 1.55, q[2])
			var d := Vector3(sin(deg_to_rad(q[3])), 0, -cos(deg_to_rad(q[3])))
			var ray := PhysicsRayQueryParameters3D.create(o, o + d * 60.0)
			var hit: Dictionary = town.get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty():
				print("no wall at ", q[0])
				continue
			var n: Vector3 = hit["normal"]
			n = Vector3(n.x, 0, n.z).normalized()
			var side := n.cross(Vector3.UP)
			var at: Vector3 = hit["position"] + n * 1.5 + side * 1.1
			var to: Vector3 = hit["position"] - at
			w.look_from(at, atan2(-to.x, -to.z), -0.04)
			await snap("w_" + str(q[0]))
	if "ground" in only:
		for q: Array in GROUND:
			w.look_from(Vector3(q[1], town.floor_at(q[1], q[2]) + 1.6, q[2]), 0.6, -0.62)
			await snap("g_" + str(q[0]))
	if "beasts" in only:                                    # everything from creature.gd, side by side, by day and by night
		var o := Vector3(0, 260, 0)
		var C: GDScript = load("res://scripts/creature.gd")
		var floor_ := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(80, 0.2, 60)
		fm.material = town._paintbox(Color(0.36, 0.40, 0.30))
		floor_.mesh = fm
		add_child(floor_)
		floor_.position = o + Vector3(0, -0.1, 0)
		var x := -6.0
		var all: Array = []
		for k: String in ["mothman", "bigfoot", "bear", "wolf", "basilisk"]:
			var c: Node3D = C.new()
			c.setup(k, 3)
			add_child(c)
			c.position = o + Vector3(x, 1.0 if k == "mothman" else 0.0, 0)
			c.lift = 1.0 if k == "mothman" else 0.0
			c.rotation.y = PI + 0.55
			c.pace = 2.0
			all.append(c)
			x += {"mothman": 4.4, "bigfoot": 2.5, "bear": 2.5, "wolf": 2.6}.get(k, 0.0)
		for q: Array in [["mothman", -6.0, 5.6], ["bigfoot", -1.6, 4.0], ["bear", 0.9, 3.2], ["wolf", 3.4, 2.6], ["basilisk", 6.0, 4.4]]:
			Settings.fov = 50.0
			w.look_from(o + Vector3(q[1], 1.6, q[2]), 0.0, -0.06)
			await snap("c_" + str(q[0]))
		if "dragon" in only:
			for c: Node3D in all:
				c.queue_free()
			var d: Dictionary = {}
			for q: Array in [["leszy", -6.0], ["bies", -2.0], ["smok", 7.0]]:
				var c: Node3D = C.new()
				c.setup(q[0], 3)
				add_child(c)
				c.position = o + Vector3(q[1], 0, 0)
				c.rotation.y = PI + 0.6
				d[q[0]] = c
			for q: Array in [["leszy", -6.0, 5.6, 2.0], ["bies", -2.0, 3.6, 1.5], ["smok", 7.0, 10.5, 2.2]]:
				w.look_from(o + Vector3(q[1], q[3], q[2]), 0.0, -0.03)
				await snap("c_" + str(q[0]))
			w.look_from(o + Vector3(3.2, 3.2, 5.2), -0.45, 0.02)
			await snap("c_smok_head")
			d["smok"].breathe(0.3, 2.2)
			await get_tree().create_timer(0.9).timeout
			w.look_from(o + Vector3(-1.0, 2.4, 10.5), -0.55, -0.02)
			await snap("c_smok_fire")
			d["smok"].swell(1.0)
			await get_tree().create_timer(9.0).timeout
			w.look_from(o + Vector3(7.0, 2.2, 10.5), 0.0, -0.03)
			await snap("c_smok_full")
			d["smok"].burst()
			await get_tree().create_timer(0.35).timeout
			await snap("c_smok_burst")
			get_tree().quit()
			return
		town.sun.light_energy = 0.05
		town._env.environment.ambient_light_energy *= 0.3
		w.look_from(o + Vector3(0, 1.7, 10.5), 0.0, -0.03)
		await snap("c_night")
	if "faces" in only:
		var o := Vector3(0, 260, 0)
		var x := 0
		var F: GDScript = load("res://scripts/folk.gd")
		var sets := {"a": ["man", "woman", "soldier", "trooper"], "b": ["hero", "leader", "pmuk", "pmjp"], "c": ["pope", "priest", "guard", "hussar"], "d": ["bolshevik", "insurgent", "kosynier", "cossack"]}
		var wall := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(60, 8, 0.2)
		b.material = town._paintbox(Color(0.42, 0.44, 0.42))
		wall.mesh = b
		add_child(wall)
		wall.position = o + Vector3(0, 0, -3)
		for k: String in sets:
			var all: Array = []
			for who: String in sets[k]:
				var f: Node3D = F.new()
				f.setup(who, 3 + x * 2, "ru" if who == "soldier" else "")
				add_child(f)
				f.position = o + Vector3((all.size() - 1.5) * (0.62 if who != "hero" else 0.62), 0, 0)
				f.rotation.y = PI + 0.45
				all.append(f)
				x += 1
			await get_tree().create_timer(0.8).timeout
			Settings.fov = 50.0
			w.look_from(o + Vector3(0, 1.52, 1.55), 0.0, -0.02)
			await snap("f_" + k)
			w.look_from(o + Vector3(0, 1.05, 2.2), 0.0, -0.06)
			await snap("b_" + k)
			for f: Node3D in all:
				f.queue_free()
	get_tree().quit()
