extends Node
## Explosions, flashes, bullets and holes, in a window (--test=fxshow): shots/fx_<what>_<n>.jpg on the Rynek.
var town: Node3D
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/fx_%s.jpg" % n, 0.92)

func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	var o := Vector3(-10, town.floor_at(-10, 24), 24)
	w.look_from(o + Vector3(0, 1.6, 0), 0.0, -0.04)
	await get_tree().create_timer(2.5).timeout
	var F: GDScript = load("res://scripts/folk.gd")
	var men: Array = []
	for i in 4:
		var f: Node3D = F.new()
		f.setup("soldier" if i % 2 == 0 else "trooper", i + 1, "ru" if i % 2 == 0 else "")
		town.add_child(f)
		f.global_position = Vector3(o.x - 3.0 + i * 2.0, o.y, o.z - 6.0 - 0.6 * i)
		f.rotation.y = -PI * 0.5 if i % 2 == 0 else PI * 0.5 + 0.3
		men.append(f)
	var fx: Node3D = town.fx
	for f: Node3D in men:
		f.ready_up(30.0)
	await get_tree().create_timer(0.8).timeout
	for f: Node3D in men:
		f.strike("gun")
		fx.shoot(f.tip(), f.tip() - f.global_basis.z * 40.0 + Vector3(0, randf_range(-1, 2), 0), {})
	await get_tree().process_frame
	await snap("a_flash1")
	await get_tree().create_timer(0.03).timeout
	await snap("a_flash2")
	# holes in the wall of a house on the west side
	w.look_from(Vector3(-22, town.floor_at(-22, 14) + 1.6, 14), PI * 0.5, 0.0)
	await get_tree().create_timer(0.5).timeout
	var cam := get_viewport().get_camera_3d()
	for i in 14:
		var way := (-cam.global_basis.z + Vector3(randf_range(-0.12, 0.12), randf_range(-0.10, 0.08), randf_range(-0.16, 0.16))).normalized()
		var r: Dictionary = town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + way * 80.0, 1, [w.get_rid()]))
		if not r.is_empty():
			fx.shoot(cam.global_position + Vector3(0.1, -0.15, 0) + way, r["position"], {"hit": true, "normal": r["normal"]})
			if i == 13:
				print("wall ", (r["position"] as Vector3).distance_to(cam.global_position))
	await get_tree().create_timer(0.08).timeout
	await snap("b_wall1")
	await get_tree().create_timer(0.12).timeout
	await snap("b_wall2")
	await get_tree().create_timer(2.5).timeout
	Settings.fov = 30.0
	await get_tree().create_timer(0.3).timeout
	await snap("b_wall3")
	Settings.fov = 72.0
	w.look_from(o + Vector3(0, 1.6, 0), 0.0, 0.02)
	await get_tree().create_timer(0.3).timeout
	var at := o + Vector3(1.0, 0.1, -16.0)
	fx.blast(at, 1.6)
	var n := 1
	for t: float in [0.03, 0.10, 0.2, 0.4, 0.9, 1.8]:
		await get_tree().create_timer(t).timeout
		await snap("c_blast%d" % n)
		n += 1
	fx.wreck(o + Vector3(-5.0, 0.4, -14.0))
	fx.shoot(o + Vector3(4, 1.5, -4), o + Vector3(0, 2.5, -45), {"rocket": true, "flash": 1.2})
	await get_tree().create_timer(0.25).timeout
	await snap("d_wreck1")
	await get_tree().create_timer(2.5).timeout
	await snap("d_wreck2")
	print("particles ", fx.stats())
	get_tree().quit()
