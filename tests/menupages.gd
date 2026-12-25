extends Node
## The menu's pages during a game (--test=menupages --hud --level=1920 --stage=1, a window): does each one fit on the screen? shots/page_<what>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var bad := 0
	process_mode = Node.PROCESS_MODE_ALWAYS
	town.hud.pause(true)
	for l: String in ["pl", "en"]:
		Profile.data["lang"] = l
		TranslationServer.set_locale(l)
		for w: String in ["mission", "how", "finds", "settings"]:
			town.hud._open(w)
			await get_tree().create_timer(0.4, true).timeout
			var p: Control = town.hud._page
			var end: float = p.global_position.y + p.size.y * p.scale.y
			var ok := end <= p.get_viewport_rect().size.y
			bad += int(not ok)
			print("%s %s (%s) ends at %d of %d" % ["ok  " if ok else "BAD ", w, l, end, p.get_viewport_rect().size.y])
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("res://shots/page_%s_%s.jpg" % [w, l], 0.9)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d BAD" % bad)
	get_tree().paused = false
	get_tree().quit()
