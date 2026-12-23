extends Node
## One from four sides, bitten, a platter, and somebody with one in their hands: shots/pierogi.jpg
##   tests/game.pl 40 --path . --resolution 1600x900 --position 3200,2200 -- --test=pierogi --shots=x --nolevel
const P := preload("res://scripts/pierogi.gd")
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var o := Vector3(-1.0, town.floor_at(-1.0, 22.0) + 1.0, 22.0)
	var k := 0
	for q: Array in [[0, Vector3(-0.95, 0.0, 0), Vector3(0.75, 0.0, 0)], [0, Vector3(0, 0.0, 0), Vector3(0.9, PI, 0)], [0, Vector3(0.95, 0.0, 0), Vector3(0.15, PI * 0.8, 0)], [1, Vector3(-0.95, 0.75, 0), Vector3(0.8, PI, 0)], [2, Vector3(0.0, 0.75, 0), Vector3(0.8, PI, 0)], [0, Vector3(0.95, 0.75, 0), Vector3(-0.9, 0.3, 0)]]:
		var m := MeshInstance3D.new()
		m.mesh = P.mesh(q[0])
		m.position = o + q[1]
		m.rotation = q[2]
		add_child(m)
		k += 1
	var h: Node3D = P.heap()
	h.position = o + Vector3(3.2, -0.6, 0.0)
	add_child(h)
	var f := preload("res://scripts/folk.gd").new()
	f.setup("woman", 12)
	f.snack()
	add_child(f)
	f.position = Vector3(o.x - 1.75, town.floor_at(o.x - 1.75, 22.0), 22.0)
	f.rotation.y = PI
	var cam := Camera3D.new()
	cam.fov = 52.0
	add_child(cam)
	cam.look_at_from_position(o + Vector3(0.7, 0.75, 3.1), o + Vector3(0.7, 0.25, 0))
	cam.current = true
	town.hud.visible = false
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://") + "/shots/pierogi.jpg", 0.9)
	get_tree().quit()
