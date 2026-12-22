extends SceneTree
## Writes the music to sound files, to listen to or measure (no window):  godot --headless --path . --script res://tests/tunes.gd -- FOLDER [town,piast...]
const Music := preload("res://scripts/audio/music.gd")
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	Music.S.init_noise()
	for nm: String in (a[1].split(",") if a.size() > 1 else PackedStringArray(Music.THEMES.keys())):
		for fight: bool in [false, true]:
			var t := Time.get_ticks_msec()
			var b := Music.render(nm, fight)
			var f := FileAccess.open("%s/%s_%s.f32" % [a[0], nm, "battle" if fight else "calm"], FileAccess.WRITE)
			f.store_buffer(b.to_byte_array())
			print("%s %s: %.0f s of music, made in %.1f s" % [nm, "battle" if fight else "calm", b.size() / float(Music.R), (Time.get_ticks_msec() - t) / 1000.0])
	quit()
