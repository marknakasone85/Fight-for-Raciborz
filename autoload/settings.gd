extends Node
## The picture (asked, December 2026: sharp first, fancy light second) and the start-up flags (everything after -- on the command line, as --name=value).
## Three pictures to choose from. "lines": how many lines the town is drawn with, scaled up to the window's (FSR 1: the second kind leaves smears behind leaves in the wind, which it
## can't follow). What light and trees do with 0, 1 and 2: battle/look.gd, props_trees.gd, town.gd picture(). tests/fps.gd and tests/cost.gd measure it.
const PICTURES := {"low": {"q": 0, "lines": 900.0, "msaa": 0}, "high": {"q": 1, "lines": 1200.0, "msaa": 0}, "ultra": {"q": 2, "lines": 1600.0, "msaa": 1}}
const STEPS := [1.0, 0.9, 0.8, 0.7]          # when it can't keep up, a little less sharp for a while (_process)

signal changed

var quality := 1                 # 0 low, 1 high, 2 ultra (the borrowed trees and sky look at this)
var picture := "high"
var mouse := 0.0022
var fov := 72.0
var args := {}
var _step := 0
var _opened := false
var _slow := 0.0
var _easy := 0.0
var _calm := 0.0                 # (not up again before this many seconds)
var _wait := 40.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var s := a.trim_prefix("--")
		var i := s.find("=")
		args[s if i < 0 else s.substr(0, i)] = "" if i < 0 else s.substr(i + 1)
	get_tree().root.size_changed.connect(draw_size)
	choose("high")
	set_process(auto())


## Not in checks and pictures: they want the same picture every time
func auto() -> bool:
	return DisplayServer.get_name() != "headless" and (has_arg("auto") or not (has_arg("test") or has_arg("shots") or has_arg("probe") or has_arg("render-scale")))


func choose(p: String) -> void:
	picture = p if PICTURES.has(p) else "high"
	if has_arg("quality"):
		picture = ["low", "high", "ultra"][clampi(int(arg("quality")), 0, 2)]
	quality = PICTURES[picture]["q"]
	_step = 0
	draw_size()
	changed.emit()


## How sharp: again whenever the window changes
func draw_size() -> void:
	var vp := get_tree().root
	var size := DisplayServer.window_get_size()
	if size.y < 1:
		return
	var p: Dictionary = PICTURES[picture]
	var k := clampf(float(arg("lines", str(p["lines"]))) / size.y, 0.4, 1.0) * float(STEPS[_step])
	if has_arg("render-scale"):
		k = clampf(float(arg("render-scale")), 0.3, 1.0)
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if k < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = k
	vp.fsr_sharpness = 0.25
	vp.texture_mipmap_bias = clampf(log(k) / log(2.0), -0.5, 0.0)
	vp.anisotropic_filtering_level = [Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_8X, Viewport.ANISOTROPY_16X][clampi(quality, 0, 2)]          # (8 for 16 and the simpler corner shade: 0.6 ms, and nobody can see it: tests/turns.gd)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM if quality >= 2 else RenderingServer.ENV_SSAO_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
	vp.msaa_3d = int(arg("msaa", str(p["msaa"]))) as Viewport.MSAA
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if quality >= 1 else Viewport.SCREEN_SPACE_AA_FXAA
	vp.mesh_lod_threshold = size.x * k / 1600.0 * [1.7, 1.5, 1.0][quality]          # (trees get simpler at the same distance on every screen: props_trees.gd LOD_M)


## Too slow for two seconds because of the graphics card: one step less sharp; easy going for ten: one step back
func _process(dt: float) -> void:
	var rid := get_tree().root.get_viewport_rid()
	if get_tree().current_scene == null or get_tree().current_scene.name != &"Town" or get_tree().paused or dt > 0.25:          # (dt: it's loading)
		_slow = 0.0
		_easy = 0.0
		return
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
	var hz := DisplayServer.screen_get_refresh_rate()
	var aim := minf(60.0, hz if hz > 20.0 else 60.0)
	var fps := Engine.get_frames_per_second()
	_calm = maxf(0.0, _calm - dt)
	_slow = _slow + dt if fps < aim * 0.95 and gpu > 900.0 / aim else 0.0
	_easy = _easy + dt if fps > aim * 0.96 and gpu < 720.0 / aim else 0.0
	if _slow > 2.0 and _step < STEPS.size() - 1:
		_step += 1
		_slow = 0.0
		_calm = _wait
		_wait = minf(_wait * 2.0, 600.0)                       # (it was too much before: longer until the next try)
		draw_size()
	elif _easy > 10.0 and _step > 0 and _calm <= 0.0:
		_step -= 1
		_easy = 0.0
		draw_size()


## The window: all of the screen, or a good part of it (it used to open at 1600 x 900, which is small on a Retina screen)
func window(full: bool, first := false) -> void:
	if DisplayServer.get_name() == "headless" or (first and not args.is_empty()):          # (a test's window stays where the test puts it)
		return
	if first and _opened:                                 # (back on the first screen after a game: leave the window alone)
		return
	_opened = true
	var w := get_tree().root
	if full:
		w.mode = Window.MODE_FULLSCREEN
		return
	if w.mode == Window.MODE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED
		await get_tree().create_timer(1.2).timeout               # (a Mac takes a moment over it, and forgets a size it's given meanwhile)
		if w.mode != Window.MODE_WINDOWED:
			return
	elif not first:
		return
	var r := DisplayServer.screen_get_usable_rect(w.current_screen)
	var s := Vector2(r.size) * 0.88
	s = Vector2(minf(s.x, s.y * 16.0 / 9.0), minf(s.y, s.x * 9.0 / 16.0))
	if s.x > 800.0:
		w.size = Vector2i(s)
		w.position = r.position + (r.size - Vector2i(s)) / 2


## What the player set in the menus (pages.gd)
func apply() -> void:
	mouse = 0.0022 * clampf(float(Profile.data["mouse"]), 0.2, 3.0)
	var v := clampf(float(Profile.data["volume"]), 0.0, 1.0)
	AudioServer.set_bus_mute(0, v < 0.01)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.01)))
	if str(Profile.data["picture"]) != picture and not has_arg("quality"):
		choose(str(Profile.data["picture"]))


func has_arg(n: String) -> bool:
	return args.has(n)


func arg(n: String, fallback := "") -> String:
	return str(args.get(n, fallback))
