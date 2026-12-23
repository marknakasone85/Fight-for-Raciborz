extends Node
## Fill the whole screen, and back (--test=window --nolevel: it really does, for five seconds; the Mac must not be locked, or it stays as it is)
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var w := get_tree().root
	var bad := 0
	for full: bool in [true, false]:
		Settings.window(full)
		await get_tree().create_timer(2.6).timeout
		var size := DisplayServer.window_get_size()
		var screen := DisplayServer.screen_get_size(w.current_screen)
		var ok: bool = (w.mode == Window.MODE_FULLSCREEN) == full and (size.y > screen.y * 0.93 if full else size.y < screen.y * 0.93 and size.y > screen.y * 0.6)
		bad += 0 if ok else 1
		print("%s %s: a window of %s on a screen of %s, drawn at %.2f" % ["ok  " if ok else "BAD ", "full" if full else "not full", size, screen, w.scaling_3d_scale])
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "BAD"))
	get_tree().quit()
