extends Node
## Films another test, without the screen's words (tests/movie.sh): --test=movie --run=oath --secs=40 [--hud: with them] [--from=5: "FILM from" is said that late]. Best picture, 30 pictures a second, the game's own sounds
var town: Node3D
var _t := 0.0
var _said := false


func _ready() -> void:
	process_priority = 3000
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.choose("ultra")
	get_tree().root.scaling_3d_scale = 1.0
	get_tree().root.msaa_3d = Viewport.MSAA_4X
	if not Settings.has_arg("music"):                      # (the video gets its own)
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), true)
	var t: Node = load("res://tests/%s.gd" % Settings.arg("run")).new()
	t.set("town", town)
	add_child(t)


func _process(dt: float) -> void:
	_t += dt
	if not _said and _t >= float(Settings.arg("from", "0")):
		_said = true
		print("FILM from %d" % Engine.get_process_frames())
	if not Settings.has_arg("hud"):
		town.hud.visible = false
		if town.level != null and town.level.get("screen") != null:
			town.level.screen.visible = false
	if _t > float(Settings.arg("secs", "20")):
		print("FILM to %d" % Engine.get_process_frames())
		get_tree().quit()
