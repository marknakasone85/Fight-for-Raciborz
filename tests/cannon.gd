extends Node
## Pictures of the cannon you fire yourself (--test=cannon --level=1794 --stage=4 --hud, a window): the map before and after, behind the gun, a ball on its way, where it lands, grapeshot, from the side. shots/cannon_1..8.jpg
var town: Node3D
var n := 0
func snap() -> void:
	n += 1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/cannon_%d.jpg" % n, 0.9)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	await wait(3.0)
	if town.level_name == "1921":                      # (out of Bruno's turrets instead: --level=1921 --stage=2)
		await _turrets()
		return
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var b: Node3D = lv.battery
	lv.god = true
	w.place(Vector3(222, 7.5, -352), -0.9)
	await wait(1.0)
	snap()                                             # before: theirs
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1 and lv.fighters[id].kind != "fieldgun":
			lv._take(id, 9999.0, Vector3.FORWARD, 1)
	while lv._st.get("do", "") != "use":
		lv._i = 2 if lv._i < 3 else lv._i
		lv._next_step()
		await wait(0.1)
	await wait(0.8)
	snap()                                             # taken
	lv._next_step()
	await wait(3.0)
	w.place(b.place(0) + Vector3(0, 0.1, -2.6), 3.1)
	await wait(0.4)
	print("OFFER ", lv.offer())
	lv.interact()
	await wait(9.0)
	var f: Node3D = null
	for id: int in lv.fighters:
		if b._theirs(lv.fighters[id]) and lv.fighters[id].global_position.z > -285.0:
			f = lv.fighters[id]
	var to: Vector3 = f.heart() - w.cam.global_position
	w.rotation.y = atan2(-to.x, -to.z)
	w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
	await wait(0.6)
	snap()                                             # aiming
	b.fire()
	await wait(0.12)
	snap()                                             # the flash
	await wait(0.7)
	snap()                                             # on its way
	await wait(0.75)
	snap()                                             # there
	b._near = 0.0
	b.choose(1)
	await wait(3.6)
	w.rotation.y = 3.12 + 0.55
	w.cam.rotation.x = -0.05
	await wait(0.5)
	b.fire()
	await wait(0.15)
	snap()
	b.leave()
	w.arms.visible = false
	w.place(b.place(0) + Vector3(-5.5, 0.1, 2.5), -2.4)
	await wait(0.4)
	b.at = -1
	b._full.clear()
	b._next.clear()
	b._fire(1, 0, b.place(0) + Vector3(10, 0, 90), 0)
	await wait(0.10)
	snap()
	print("CANNON fired %d hit %d" % [b.fired, b.hits])
	get_tree().quit()


func _turrets() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var b: Node3D = lv.battery
	lv.god = true
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	lv._off_the_roofs()
	lv._i = 2
	lv._next_step()
	await wait(9.0)
	w.place(b.stand(1) + Vector3.UP * 0.1, 1.5)
	await wait(0.6)
	print("OFFER ", lv.offer())
	snap()
	lv.interact()
	await wait(1.0)
	var f: Node3D = null
	for id: int in lv.fighters:
		if b._theirs(lv.fighters[id]):
			f = lv.fighters[id]
	for i in 12:
		var to: Vector3 = f.heart() - w.cam.global_position
		w.rotation.y = lerp_angle(w.rotation.y, atan2(-to.x, -to.z), 0.5)
		w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
		await wait(0.12)
	snap()
	b.fire()
	await wait(0.10)
	snap()
	await wait(1.1)
	snap()
	lv.interact()
	await wait(0.5)
	snap()
	print("CANNON fired %d hit %d, back on my feet at %s, tied %s" % [b.fired, b.hits, w.global_position.round(), w.tied])
	get_tree().quit()
