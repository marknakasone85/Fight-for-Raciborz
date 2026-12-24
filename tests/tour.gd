extends Node
## Pictures of places as a player stands there, with everything a level has: --at="name,x,z,yaw;..." (yaw in degrees, 0 north, 90 west) and the start as "home". Clears the enemy away with --peace.
##   tests/game.pl 60 --path . --resolution 1280x720 --position 3200,2200 -- --test=tour --hud --level=grom --stage=1 --at="quay,-440,-326,-90"        -> shots/tour_<name>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(9.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	if Settings.has_arg("peace"):
		for id: int in lv.fighters.keys():
			if lv.fighters[id].d["side"] == 1:
				lv.drop(id)
	for q: String in str(Settings.arg("at", "")).split(";", false):
		var c := q.split(",")
		if c.size() >= 4:
			w.place(Vector3(float(c[1]), town.floor_at(float(c[1]), float(c[2])) + 0.1, float(c[2])), deg_to_rad(float(c[3])))
			w.cam.rotation.x = deg_to_rad(float(c[4])) if c.size() > 4 else 0.0
			w._pitch = w.cam.rotation.x
		await get_tree().create_timer(1.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/tour_%s_%s.jpg" % [town.level_name, c[0]]), 0.88)
	get_tree().quit()
