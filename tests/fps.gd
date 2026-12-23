extends Node
## Frames a second in a level (tests/game.pl 60 --path . --resolution 1600x900 -- --test=fps --level=pocket --stage=3): after 7 s to settle, 5 s counted.
## Add --disable-vsync before the -- to see past the screen's own 60, and nothing else may run. --quality=0..2, --render-scale=0.7 (settings.gd).
var town: Node3D
var t := 0.0
var frames := 0
var low := 999.0
var gpu := 0.0

func _ready() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

	if Settings.has_arg("old"):                             # (as it was up to 0.9.6)
		await get_tree().process_frame
		var vp := get_viewport()
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if DisplayServer.window_get_size().y > 1200 else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = clampf(1080.0 / DisplayServer.window_get_size().y, 0.5, 1.0)
		vp.msaa_3d = Viewport.MSAA_2X
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		vp.anisotropic_filtering_level = Viewport.ANISOTROPY_4X
		vp.texture_mipmap_bias = 0.0

func _process(dt: float) -> void:
	t += dt
	if t > 6.0 and Settings.has_arg("pic") and not has_meta("pic"):          # (and a picture of it into shots/)
		set_meta("pic", true)
		var way := Settings.arg("pic", "play")
		get_viewport().get_texture().get_image().save_jpg("%s/shots/%s_%s_%s.jpg" % [ProjectSettings.globalize_path("res://"), way if way != "" else "play", town.level_name, Settings.arg("stage", "1")], 0.86)
	if t > 7.0:
		frames += 1
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
		low = minf(low, 1.0 / maxf(dt, 0.0001))
	if t > 12.0:
		print("FPS %s stage %s: %.0f on average, %.0f at worst, %d fighters" % [town.level_name, Settings.arg("stage", "1"), frames / 5.0, low, town.level.fighters.size() if town.level else 0])
		var vp := get_viewport()
		print("    window %s, drawn at %.2f (way %d), quality %d, graphics card %.1f ms a frame" % [DisplayServer.window_get_size(), vp.scaling_3d_scale, vp.scaling_3d_mode, Settings.quality, gpu / maxf(1.0, frames)])
		get_tree().quit()
