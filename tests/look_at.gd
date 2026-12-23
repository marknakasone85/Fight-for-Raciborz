extends Node
## Pictures of places in a level, each from three sides: tests/game.pl 60 --path . --resolution 640x400 --position 3200,2200 -- --test=look_at --level=fall --stage=3 --pts="x,z;x,z"  -> shots/at_<level>_<stage>_<n><a|b|c>.jpg
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(9.0).timeout
	var lv: Node = town.level
	lv.god = true
	town.hud.visible = false
	lv.screen.visible = false
	var cam := Camera3D.new()
	cam.fov = 62.0
	add_child(cam)
	var i := 0
	for t: String in Settings.arg("pts").split(";"):
		var v: Variant = lv.get(t.substr(1)) if t.begins_with("@") else Vector2(float(t.get_slice(",", 0)), float(t.get_slice(",", 1)))          # (@_door: something the level knows)
		var x: float = v.x
		var z: float = v.y if v is Vector2 else v.z
		var at := Vector3(x, town.floor_at(x, z), z)
		town.walker.place(at + Vector3(0, 0.2, 14), 0.0)
		town.walker.visible = false
		await get_tree().create_timer(0.6).timeout
		for k in 3:
			var d := Vector3(cos(0.6 + TAU * k / 3.0), 0, sin(0.6 + TAU * k / 3.0)) * float(Settings.arg("far", "5.5"))
			var p := at + d
			p.y = maxf(town.floor_at(p.x, p.z), at.y - 1.0) + 2.3
			cam.look_at_from_position(p, at + Vector3.UP * 0.9)
			cam.current = true
			await get_tree().create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/shots/at_%s_%d_%d%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, lv.view["stage"], i, "abc"[k]], 0.85)
		i += 1
	get_tree().quit()
