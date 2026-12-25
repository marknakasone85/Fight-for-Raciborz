extends Node
## Anybody, doing anything, in good light (--test=people --who=soldier:3:ru,today:1,... --do=stand,walk,run,aim,kneel,shoot,strike,fall,cheer,talk,eat,punch [--far=4.2] [--high=1.0] [--turn=30] [--fov=40], a window):
## one picture for each act, shots/people_<out><act>.jpg. For fall, strike and punch three moments one after another (fall_1, fall_2, fall_3).
var town: Node3D

func _ready() -> void:
	var o := Vector3(0, 260, 0)
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	var ground := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(60, 0.2, 90)
	b.material = town._paintbox(Color(0.50, 0.50, 0.47))
	ground.mesh = b
	add_child(ground)
	ground.position = o + Vector3(0, -0.1, 0)
	Settings.fov = float(Settings.arg("fov", "40"))
	var F: GDScript = load("res://scripts/folk.gd")
	var who := Settings.arg("who", "soldier:3:ru,trooper:1,today:1,today_w:2").split(",")
	var wide := float(Settings.arg("wide", "0.95"))
	await get_tree().create_timer(1.0).timeout
	for act in Settings.arg("do", "stand").split(","):
		var all: Array = []
		for q in who:
			var p := q.split(":")
			var f: Node3D = F.new()
			f.setup(p[0], int(p[1]) if p.size() > 1 else 1, p[2] if p.size() > 2 else "")
			add_child(f)
			f.position = o + Vector3(-(all.size() - (who.size() - 1) * 0.5) * wide, 0, 0)
			f.rotation.y = deg_to_rad(float(Settings.arg("turn", "25")))
			all.append(f)
		w.look_from(o + Vector3(0, float(Settings.arg("high", "1.05")), -float(Settings.arg("far", "4.6"))), PI, float(Settings.arg("tilt", "-0.03")))
		await get_tree().create_timer(0.35).timeout
		var times: Array = [0.5]
		for f: Node3D in all:
			match act:
				"walk": f.pace = 1.4
				"run": f.pace = 4.2
				"aim", "shoot": f.ready_up(9.0)
				"kneel":
					f.low = true
					f.ready_up(9.0)
				"cheer", "talk": f.state = act
				"eat": f.snack()
				"sit":
					f.state = "sit"
					f.sit_at(0.47)
				"dine":
					f.sit_at(0.47)
					f.snack()
				"work": f.working = ["beat", "rope", "push", "search", "dig", "saw"][all.find(f) % 6]
				"trot": f.pace = 5.0
		match act:
			"walk", "run": times = [0.60, 0.13, 0.13, 0.13]
			"fall": times = [0.22, 0.25, 0.7]
			"strike", "stab", "punch": times = [0.13, 0.15, 0.15]
			"shoot": times = [0.6, 0.05]
			"kneel": times = [0.9]
		for i in times.size():
			if i == 0:
				for k in all.size():
					if act == "fall":
						all[k].fall(Vector3([0.0, 0.0, 1.0, -1.0][k % 4], 0, [1.0, -1.0, 0.3, 0.2][k % 4]))
					elif act in ["strike", "stab", "punch"]:
						all[k].strike("cut" if act == "strike" else act, 0.62)
			elif act == "shoot":
				for f: Node3D in all:
					f.strike("gun")
			await get_tree().create_timer(times[i]).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/people_%s%s%s.jpg" % [Settings.arg("out", ""), act, "" if times.size() == 1 else "_%d" % (i + 1)], 0.92)
		for f: Node3D in all:
			f.queue_free()
		await get_tree().process_frame
	get_tree().quit()
