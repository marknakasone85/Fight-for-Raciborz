extends Node
## The same places with other ways of turning light into colour, side by side (--test=tone, a window): shots/tone_<place>_<way>.jpg
var town: Node3D
const WAYS := {"a_agx": [Environment.TONE_MAPPER_AGX, 1.0, 1.02, 1.05], "b_filmic": [Environment.TONE_MAPPER_FILMIC, 0.92, 1.04, 1.03], "c_aces": [Environment.TONE_MAPPER_ACES, 0.72, 0.98, 1.0], "d_agx2": [Environment.TONE_MAPPER_AGX, 1.06, 1.16, 1.10]}
func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	await get_tree().create_timer(3.0).timeout
	var env: Environment = town._env.environment
	print("was ", env.tonemap_exposure, " ", env.adjustment_saturation, " ", env.adjustment_contrast)
	for v: Array in [["rynek", -10, 24, 0.3, 0.04], ["street", 60, 160, 0.5, 0.02], ["castle", 48, -392, -0.14, 0.04]]:
		w.look_from(Vector3(v[1], town.floor_at(v[1], v[2]) + 1.6, v[2]), v[3], v[4])
		await get_tree().create_timer(1.0).timeout
		for k: String in WAYS:
			env.tonemap_mode = WAYS[k][0]
			env.tonemap_exposure = WAYS[k][1]
			env.adjustment_saturation = WAYS[k][2]
			env.adjustment_contrast = WAYS[k][3]
			for i in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/tone_%s_%s.jpg" % [v[0], k], 0.92)
	get_tree().quit()
