extends Node
## A picture of a level's feast (tests/game.pl 40 --path . --resolution 1600x900 -- --test=feast --level=1683): into shots/feast_<level>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var lv: Node = town.level
	lv.god = true
	lv._begin(lv.SPAWN_STAGE)
	await get_tree().create_timer(0.5).timeout
	lv._party()
	await get_tree().create_timer(7.0).timeout
	var at: Vector2 = lv.FEAST["at"]
	var w: CharacterBody3D = town.walker
	var p := at + Vector2(-9, 13)
	w.look_from(Vector3(p.x, town.height(p.x, p.y) + 3.2, p.y), atan2(p.x - at.x, p.y - at.y), -0.16)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_jpg("%s/shots/feast_%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name], 0.86)
	get_tree().quit()
