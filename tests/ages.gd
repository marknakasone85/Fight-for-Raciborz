extends Node
## Pictures of the ending's chapter, and does it go on? tests/game.pl 30 --path . --resolution 1600x900 --position 3200,2200 -- --test=ages --level=ages --stage=N -> shots/ages_N.jpg
var town: Node3D
func _ready() -> void:
	var a: Node = town.get_node("Ages")
	await get_tree().create_timer(5.5).timeout
	for k in 2:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/ages_%d.jpg" % [ProjectSettings.globalize_path("res://"), a.n + 1], 0.88)
	print("RESULT ", "ALL GOOD" if a._title.modulate.a > 0.9 and a._cam.current else "A PROBLEM")
	get_tree().quit()
