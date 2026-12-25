extends Node
## The picture behind the menu when the monster quests are chosen (--test=monsters_picture --level=dragon --stage=3, a window of 1600x900): art/menu_monsters.jpg. Then: godot --headless --path . --import
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv._clear(true)
	lv.set_process(false)
	town.hud.visible = false
	lv.screen.visible = false
	w.arms.visible = false
	var C: GDScript = load("res://scripts/creature.gd")
	var F: GDScript = load("res://scripts/folk.gd")
	var fwd: Vector3 = -w.global_basis.z
	var side: Vector3 = w.global_basis.x
	var yaw: float = w.rotation.y
	var o: Vector3 = w.global_position + fwd * 34.0          # (out on the field, away from the hut and the people)
	o.y = town.floor_at(o.x, o.z)
	for q: Array in [["smok", 15.0, 2.0, -0.55], ["leszy", 11.5, -4.6, -0.40], ["bies", 9.0, 7.6, 0.50], ["bigfoot", 13.0, -11.5, -0.6], ["witch", 7.0, -6.2, -0.6]]:
		var n: Node3D
		if q[0] == "witch":
			n = F.new()
			n.setup("witch", 2)
		else:
			n = C.new()
			n.setup(q[0], 3)
		town.add_child(n)
		var p: Vector3 = o + fwd * float(q[1]) + side * float(q[2])
		n.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
		n.rotation.y = yaw + PI + float(q[3])
	town.sun.light_color = Color(1.0, 0.55, 0.30)
	town._env.environment.ambient_light_energy *= 0.75
	var c := Camera3D.new()
	town.add_child(c)
	c.fov = 62.0
	c.global_position = o + Vector3.UP * 1.1
	c.look_at(o + fwd * 20.0 + Vector3.UP * 5.2)
	c.current = true
	await get_tree().create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://art/menu_monsters.jpg"), 0.88)
	get_tree().quit()
