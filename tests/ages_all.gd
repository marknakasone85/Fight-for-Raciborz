extends Node
## The whole ending, quickly: tests/game.pl 80 --path . --resolution 1600x900 --position 3200,2200 -- --test=ages_all --level=ages --stage=1 --quick
## Every page loads this again; it says where it is, films a picture in the middle of each dissolve, and at the end checks that you can walk.
var town: Node3D
func _ready() -> void:
	var a: Node = town.get_node("Ages")
	var melting := get_tree().root.has_node("AgesCurtain")
	await get_tree().create_timer(0.9).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/melt_%d.jpg" % [ProjectSettings.globalize_path("res://"), a.n + 1], 0.88)
	print("PAGE %d, year %d%s, %d figures" % [a.n + 1, town.year, ", melting out of the last one" if melting else "", a._movers.size()])
	if a.n < 7:
		return
	while not a.over:
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/melt_9.jpg" % ProjectSettings.globalize_path("res://"), 0.88)
	var ok: bool = town.walker.cam.current and town.hud.visible and town.walker.process_mode == Node.PROCESS_MODE_INHERIT and not get_tree().root.has_node("AgesCurtain")
	print("RESULT ", "ALL GOOD" if ok else "A PROBLEM: you can't walk at the end")
	get_tree().quit()
