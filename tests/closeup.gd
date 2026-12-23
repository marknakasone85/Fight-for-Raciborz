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
