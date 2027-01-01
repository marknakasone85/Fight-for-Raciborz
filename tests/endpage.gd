extends Node
## The page at the end of a level, "what's true": does all of it fit on the screen? (--test=endpage --hud --level=pocket --stage=4 [--lang=en], a window: shots/endpage_<level>.jpg; without one it only measures)
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var lv: Node = town.level
	lv._clear(false)
	lv._show({"party": true, "rebuilt": true, "goal": "", "mark": null, "end": {"saved": 44, "killed": 109, "secs": 1900, "bank": 1571, "drives": 3}})
	var h: Node = lv.screen
	var t := 0.0
	while not h._end.visible and t < 20.0:
		await get_tree().create_timer(0.5).timeout
		t += 0.5
	await get_tree().create_timer(0.5).timeout
	var high: float = h._end.get_viewport_rect().size.y
	var r: Rect2 = h._end.get_global_rect()
	var ok: bool = h._end.visible and r.position.y >= 0.0 and r.end.y <= high and r.size.y >= h._end_text.get_minimum_size().y
	print("%s ENDPAGE %s: from %d to %d of %d, letters %d" % ["ok  " if ok else "BAD ", town.level_name, int(r.position.y), int(r.end.y), int(high), h._end_text.get_theme_font_size("font_size")])
	if DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_jpg("res://shots/endpage_%s.jpg" % town.level_name, 0.9)
	get_tree().quit()
