extends Node
## Picture quality and the start-up flags (everything after -- on the command line, as --name=value).

var quality := 2                 # 0 low, 1 high, 2 ultra (the borrowed trees and sky look at this)
var mouse := 0.0022
var fov := 72.0
var args := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var s := a.trim_prefix("--")
		var i := s.find("=")
		args[s if i < 0 else s.substr(0, i)] = "" if i < 0 else s.substr(i + 1)
	quality = int(args.get("quality", str(quality)))
	# big screens: draw about 1080 lines and scale up
	var h := DisplayServer.window_get_size().y
	if h > 1200:
		get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		get_viewport().scaling_3d_scale = clampf(1080.0 / h, 0.5, 1.0)


## What the player set in the menus (pages.gd)
func apply() -> void:
	mouse = 0.0022 * clampf(float(Profile.data["mouse"]), 0.2, 3.0)
	var v := clampf(float(Profile.data["volume"]), 0.0, 1.0)
	AudioServer.set_bus_mute(0, v < 0.01)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.01)))


func has_arg(n: String) -> bool:
	return args.has(n)


func arg(n: String, fallback := "") -> String:
	return str(args.get(n, fallback))
