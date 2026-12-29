extends Node
## Bruno, the armoured train of 1921 (--test=brunolook --level=1921 --stage=2, a window): the whole of it, each thing you do to it before and after, out of a turret, and going. shots/bruno_1..12.jpg
var town: Node3D
var n := 0
var cam := Camera3D.new()
func snap() -> void:
	n += 1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/bruno_%d.jpg" % n, 0.9)
func look(from: Vector3, to: Vector3) -> void:
	cam.global_position = from
	cam.look_at(to)
	await get_tree().create_timer(0.5).timeout
	await snap()
func P(s: float, side: float, up: float) -> Vector3:
	var b: Node3D = town.era.bruno
	var p: Vector2 = b.beside(b.a, b.a + b.d, s, side)
	return Vector3(p.x, town.height(p.x, p.y) + up, p.y)
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var b: Node3D = town.era.bruno
	lv.god = true
	lv.set_process(false)
	town.hud.visible = false
	lv.screen.visible = false
	add_child(cam)
	cam.current = true
	cam.fov = 62
	town.era.set_hour("day")
	await look(P(64, 12, 3.2), P(30, 0, 1.8))
	await look(P(-8, -13, 3.5), P(25, 0, 1.8))
	await look(P(b.HATCH + 2.2, 4.6, 1.9), P(b.HATCH - 0.4, 0, 1.6))
	b.work("hatch", 1.0)
	await look(P(b.HATCH + 2.2, 4.6, 1.9), P(b.HATCH - 0.4, 0, 1.6))
	await look(P(b.CAB - 0.9, 3.2, 2.2), P(b.CAB + 0.5, 0.2, 2.1))
	b.done("boiler")
	await look(P(b.CAB - 0.9, 3.2, 2.2), P(b.CAB + 0.5, 0.2, 2.1))
	await look(P(b.LINK, 3.4, 1.7), P(b.LINK, 0, 0.9))
	b.done("coupling")
	b.done("trainflag")
	await look(P(b.LINK, 3.4, 1.7), P(b.LINK, 0, 0.9))
	b.go()
	await get_tree().create_timer(7.0).timeout
	await look(P(62, 9, 2.4), P(36, 0, 2.2))
	await get_tree().create_timer(3.0).timeout
	await look(P(48, -11, 2.4), P(52, 0, 2.2))
	await look(P(5, 5, 3.0), P(60, 0, 2.2))
	await look(Vector3(431, town.height(431, 180) + 1.9, 180.5), Vector3(436, town.height(436, 174) + 1.3, 174))
	get_tree().quit()
