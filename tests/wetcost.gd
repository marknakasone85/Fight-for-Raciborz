extends Node
## What the wet streets, the puddles' mirrors and the clouds' shadows cost, taking turns (--test=wetcost --level=fall --stage=2, a window): works with a busy Mac and the screen asleep
var town: Node3D
func _ready() -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await get_tree().create_timer(5.0).timeout
	town.hud.visible = false
	if town.level:
		town.level.god = true
		town.level.screen.visible = false
	town.walker.arms.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 75
	cam.current = true
	var g: ShaderMaterial = town._ground_mat
	var env: Environment = town._env.environment
	var kinds := {"dry": [0.0, 0.0, false], "clouds": [0.0, 0.8, false], "wet": [1.0, 0.0, false], "wet and mirrors": [1.0, 0.0, true]}
	get_tree().paused = true
	for q: Vector3 in [Vector3(-10, 24, 0), Vector3(60, 160, 0.6), Vector3(120, 40, 3.0)]:
		cam.global_position = Vector3(q.x, town.floor_at(q.x, q.y) + 1.7, q.y)
		cam.rotation = Vector3(-0.12, q.z, 0)
		var t := {}
		for turn in 14:
			for k: String in kinds:
				g.set_shader_parameter("wet", kinds[k][0])
				g.set_shader_parameter("clouds", kinds[k][1])
				env.ssr_enabled = kinds[k][2]
				for i in 5:
					RenderingServer.force_draw(false)
					if i > 2:
						t.get_or_add(k, []).append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		var out := ""
		for k: String in kinds:
			(t[k] as Array).sort()
			out += "%s %.2f   " % [k, t[k][t[k].size() / 4]]
		print("COST ", q, "  ", out)
	get_tree().quit()
