extends Node
## Fires, smoke and wrecks in a level (--test=fireshow --level=fall --stage=2, a window): shots/fire_<n>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	town.hud.visible = false
	lv.screen.visible = false
	w.arms.visible = false
	var fwd: Vector3 = -w.global_basis.z
	var side: Vector3 = w.global_basis.x
	var on := func(a: float, b: float) -> Vector3:
		var p: Vector3 = w.global_position + fwd * a + side * b
		return Vector3(p.x, town.floor_at(p.x, p.z), p.z)
	var car: Node3D = preload("res://scripts/machines.gd").make("scout", "ru")
	town.add_child(car)
	car.global_position = on.call(13.0, -5.0)
	car.rotation.y = w.rotation.y + 0.7
	if town.era.has_method("blaze"):
		town.era.blaze(on.call(13.0, -5.0) + Vector3.UP * 1.2)
	town.fx.wreck(on.call(13.0, -5.0) + Vector3.UP * 0.5)
	town.era._fire(on.call(8.0, 1.0), true)
	town.era._fire(on.call(9.0, 4.0), false)
	var n := Node3D.new()
	town.add_child(n)
	n.global_position = on.call(8.0, 6.5)
	lv.art.make_fire(n) if "art" in lv else null
	for i in 3:
		await get_tree().create_timer([0.3, 1.5, 4.0][i]).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/fire_%s_%d.jpg" % [town.level_name, i], 0.92)
	get_tree().quit()
