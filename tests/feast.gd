extends Node
## Pictures of a level's victory feast: the crowd with its giant pierogi, a platter, and yours. Counts them too.
## tests/game.pl 40 --path . --resolution 1600x900 --position 3200,2200 -- --test=feast --level=1920   -> shots/feast_<level>_1.jpg ...
var town: Node3D
func snap(n: int) -> void:
	for k in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/feast_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, n], 0.88)
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	if lv.has_method("_party"):
		lv._party()
	else:
		lv._show({"party": true, "end": {"saved": 5, "killed": 50, "secs": 600, "bank": 10, "fair": 1}})
	await get_tree().create_timer(1.5).timeout
	var at: Vector2 = lv._crowd_at()
	var eating := 0
	for f in lv.find_children("*", "", true, false):
		eating += int("state" in f and str(f.state) == "eat")
	print("FEAST %s: %d people eating, %d platters" % [town.level_name, eating, lv._platters])
	if at != Vector2.INF:
		lv.screen.visible = false
		var spots := [Vector3(at.x + 5.0, 2.2, at.y + 14.0), Vector3(at.x - 4.5, 1.7, at.y + 6.5)]
		for i in 2:
			var p: Vector3 = spots[i]
			w.look_from(Vector3(p.x, town.floor_at(p.x, p.z) + p.y, p.z), atan2(p.x - at.x, p.z - at.y), -0.12)
			await get_tree().create_timer(0.6).timeout
			await snap(i + 1)
		w.arms._snack_t = -1.0
		w.arms.bite()
		await get_tree().create_timer(0.5).timeout
		await snap(3)
		await get_tree().create_timer(0.8).timeout
		await snap(4)
	print("RESULT ", "ALL GOOD" if (eating > 20) == (at != Vector2.INF) else "A PROBLEM")
	get_tree().quit()
