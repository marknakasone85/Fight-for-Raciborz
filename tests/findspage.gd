extends Node
## A picture of the page with what you've found, and of the clickable map: tests/game.pl 40 --path . --resolution 1600x900 --position 3200,2200 -- --test=findspage --nolevel --profile=t_home
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(6.0).timeout
	for q: String in ["atlas", "finds"]:
		if q == "finds":
			town.atlas.visible = false
			Profile.data["relics"].erase("1945")
			town.hud.visible = true
			town.hud.pause(true, "finds")
		get_tree().paused = false
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/page_%s.jpg" % q), 0.9)
	get_tree().quit()
