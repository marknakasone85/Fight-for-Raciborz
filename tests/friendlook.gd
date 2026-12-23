extends Node
## What a friend looks like, standing and at work: tests/game.pl 40 --path . --resolution 900x560 --position 3200,2200 -- --test=friendlook --level=1945 --stage=1   -> shots/friend_<level>.jpg
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(6.0).timeout
	var w: CharacterBody3D = town.walker
	town.level.god = true
	town.hud.visible = false
	town.level.screen.visible = false
	w.arms.visible = false
	var P := preload("res://scripts/person.gd")
	var fwd := -w.global_basis.z
	var side := w.global_basis.x
	for i in 4:
		var p := P.new()
		p.town = town
		town.add_child(p)
		p.setup(["Ala", "Olek", "Zosia", "Jan"][i], i)
		p.goal = w.global_position + fwd * 3.6 + side * (i - 1.5) * 1.15 - Vector3.UP * 0.05
		p.position = p.goal
		p.yaw = w.rotation.y + PI - 0.3
		p.hold(town.level._index(["wz29", "blyskawica", "grot", "szabla"][i]))
		if town.level_name == "teams":
			p.side(i % 2)
		if i > 1 and p.folk and town.level_name != "teams":
			p.folk.working = ["dig", "push"][i - 2]
	w.cam.rotation.x = -0.10
	await get_tree().create_timer(1.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/shots/friend_%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name], 0.9)
	get_tree().quit()
