extends Node
## What each part of the picture costs, on a computer that's busy with other things too: everything as it is and with one thing changed, taking turns, drawn without being shown
## (--test=turns [--level=fall --stage=1] [--people=20], a window, --disable-vsync before the --). The difference is what counts.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	get_tree().paused = true
	process_mode = PROCESS_MODE_ALWAYS
	var vp := get_viewport()
	var rid := vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var env: Environment = town._env.environment
	var sun: DirectionalLight3D = town.sun
	var Look: GDScript = load("res://scripts/battle/look.gd")
	var set_ := func(o: Object, k: String, v: Variant) -> Array: return [func() -> void: o.set(k, v), func(was: Variant) -> void: o.set(k, was), o.get(k)]
	var ao := func(q: int, half: bool, blur: int) -> Array: return [func() -> void: RenderingServer.environment_set_ssao_quality(q, half, 0.5, blur, 50.0, 300.0), func(_w: Variant) -> void: RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50.0, 300.0), 0]
	var tries := {
		"no corner shade (SSAO)": set_.call(env, "ssao_enabled", false),
		"SSAO very low": ao.call(RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, true, 2),
		"SSAO half size, low": ao.call(RenderingServer.ENV_SSAO_QUALITY_LOW, true, 2),
		"SSAO low, one blur": ao.call(RenderingServer.ENV_SSAO_QUALITY_LOW, true, 1),
		"8 for 16 at a slant": set_.call(vp, "anisotropic_filtering_level", 3),
		"no haze": set_.call(env, "volumetric_fog_enabled", false),
		"no glow": set_.call(env, "glow_enabled", false),
		"glow in fewer steps": [func() -> void:
			env.set_glow_level(5, 0.0)
			env.set_glow_level(4, 0.0), func(_w: Variant) -> void:
			env.set_glow_level(5, 0.4)
			env.set_glow_level(4, 0.7), 0],
		"shadows to 200 m": set_.call(sun, "directional_shadow_max_distance", 200.0),
		"shadows to 120 m": set_.call(sun, "directional_shadow_max_distance", 120.0),
		"no shadows": set_.call(sun, "shadow_enabled", false),
		"harder shadow edges": [func() -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW), func(_w: Variant) -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM), 0],
		"edges a little harder": [func() -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW), func(_w: Variant) -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM), 0],
		"smaller shadow map": [func() -> void: RenderingServer.directional_shadow_atlas_set_size(3072, true), func(_w: Variant) -> void: RenderingServer.directional_shadow_atlas_set_size(4096, true), 0],
		"textures less sharp at a slant": set_.call(vp, "anisotropic_filtering_level", 2),
		"no edge smoothing": set_.call(vp, "screen_space_aa", 0),
		"nine tenths as sharp": set_.call(vp, "scaling_3d_scale", vp.scaling_3d_scale * 0.9),
	}
	var spots := [[-10.0, 24.0, 0.0], [-10.0, 24.0, 2.4], [40.0, -20.0, 1.2]]
	if Settings.has_arg("only"):
		for k: String in tries.keys():
			if not Array(Settings.arg("only").split(",")).any(func(q: String) -> bool: return k.contains(q)):
				tries.erase(k)
	print("window %s, scale %.2f, SSAO quality %d" % [str(DisplayServer.window_get_size()), vp.scaling_3d_scale, Settings.quality])
	var gain := {}
	var base: Array = []
	for turn in 9:
		var s: Array = spots[turn % 3]
		town.walker.look_from(Vector3(s[0], town.floor_at(s[0], s[1]) + 1.7, s[1]), s[2], -0.04)
		for k: String in tries:
			var pair: Array = []
			for on in 2:
				if on == 1:
					tries[k][0].call()
				RenderingServer.force_draw(false)
				RenderingServer.force_draw(false)
				RenderingServer.force_draw(false)
				var g: Array = []
				for i in 5:
					RenderingServer.force_draw(false)
					g.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
				g.sort()
				pair.append(g[2])
				if on == 1:
					tries[k][1].call(tries[k][2])
			base.append(pair[0])
			gain[k] = gain.get(k, []) + [pair[1] - pair[0]]
	base.sort()
	print("everything: %.1f ms" % base[base.size() / 2])
	for k: String in gain:
		gain[k].sort()
		print("  %-32s %+.2f ms   (between %+.2f and %+.2f)" % [k, gain[k][4], gain[k][2], gain[k][6]])
	get_tree().quit()
