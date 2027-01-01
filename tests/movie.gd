extends Node
## Films another test, without the screen's words (tests/movie.sh): --test=movie --run=oath --secs=40 [--hud: with them] [--no-blood] [--no-voice] [--from=5: "FILM from" is said that late]. Best picture, 30 pictures a second, the game's own sounds
const TAG := preload("res://scripts/nametag.gd")
var town: Node3D
var _t := 0.0
var _said := false
var _forced := 0
var _fovs := {}                                          # camera -> as the game wants it


func _ready() -> void:
	process_priority = 3000
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.choose("ultra")
	get_tree().root.scaling_3d_scale = 1.0
	get_tree().root.msaa_3d = Viewport.MSAA_4X
	if not Settings.has_arg("music"):                      # (the video gets its own)
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), true)
	if Settings.has_arg("no-voice"):                       # (the video says it itself)
		Profile.data["voices"] = 0.0
	var first := Before.new()                              # (a square picture: see below)
	first.of = self
	first.process_mode = Node.PROCESS_MODE_ALWAYS
	first.process_priority = -3000
	add_child(first)
	if Settings.arg("run") == "":                          # (nobody plays: a level's own cut-scenes, with --cuts)
		return
	var t: Node = load("res://tests/%s.gd" % Settings.arg("run")).new()
	t.set("town", town)
	add_child(t)


## Before anybody moves: every camera as the game left it
class Before extends Node:
	var of: Node
	func _process(_dt: float) -> void:
		var c := get_viewport().get_camera_3d()
		if of._fovs.has(c):
			c.fov = of._fovs[c]


func _process(dt: float) -> void:
	_t += dt
	if Settings.has_arg("no-blood") and town.level != null:
		town.level.blood = false
	if not _said and _t >= float(Settings.arg("from", "0")):
		_said = true
		print("FILM from %d" % Engine.get_process_frames())
	if not Settings.has_arg("hud"):
		town.hud.visible = false
		if town.level != null and town.level.get("screen") != null:
			town.level.screen.visible = false
			for k: String in ["_top", "_bottom", "_title", "_text", "_skip", "_vow"]:          # (the voices stay; the video has its own words)
				town.level.cut.get(k).visible = false
	if not Settings.has_arg("hud") and Engine.get_process_frames() % 3 == 0:          # nobody's name over their head either
		var stack: Array[Node] = [town]
		while stack.size() > 0:
			var o: Node = stack.pop_back()
			var sc: Script = o.get_script()
			if sc != null and (sc == TAG or sc.get_base_script() == TAG):          # (and the green signs over the sellers)
				o.visible = false
				o.process_mode = Node.PROCESS_MODE_DISABLED
				continue
			stack.append_array(o.get_children())
	var cam := get_viewport().get_camera_3d()              # filmed square (SIZE=1920x1920), its middle is what the game shows at 16:9: one film for wide and tall
	var size := get_viewport().get_visible_rect().size
	if cam != null and size.x < size.y * 1.1:
		_fovs[cam] = cam.fov
		cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(cam.fov) * 0.5) * 16.0 / 9.0))
	if not DisplayServer.window_can_draw():             # (macOS stops drawing a window it thinks nobody can see, behind another one or with the screen asleep, and the film stands still: 1 January 2027)
		RenderingServer.force_draw(false, dt)
		_forced += 1
	if _t > float(Settings.arg("secs", "20")):
		print("FILM to %d, %d of them drawn by hand" % [Engine.get_process_frames(), _forced])
		get_tree().quit()
