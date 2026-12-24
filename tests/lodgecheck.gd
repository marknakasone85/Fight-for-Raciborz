extends Node
## The armouries and inns of a level: hold W in at the door, up to the counter, buy, and out again; the notice board; the fire.  tests/game.pl 90 --headless --path . -- --test=lodgecheck --level=1241 --stage=1
## In a window with --hud: shots/lodge_<level>_<n>_<out|in|shop>.jpg
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func key(k: int, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/lodge_%s_%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, n], 0.88)


func walk(to: Vector3, secs: float) -> bool:
	var w: CharacterBody3D = town.walker
	var t := 0.0
	key(KEY_W, true)
	while t < secs:
		var d := to - w.global_position
		if Vector2(d.x, d.z).length() < 0.45:
			break
		w.rotation.y = atan2(-d.x, -d.z)
		await get_tree().physics_frame
		t += 1.0 / 60.0
	key(KEY_W, false)
	await get_tree().physics_frame
	return Vector2(to.x - w.global_position.x, to.z - w.global_position.z).length() < 0.9


func _ready() -> void:
	await get_tree().create_timer(3.0 if DisplayServer.get_name() == "headless" else 8.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	lv.screen._scouts_t = 0.01
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	w.set_process_unhandled_input(true)
	for i in town.lodges.houses.size():
		var h: Dictionary = town.lodges.houses[i]
		if int(Settings.arg("only", str(i))) != i or int(lv.view["stage"]) < int(h["from"]) or int(lv.view["stage"]) > int(h["to"]):
			continue
		var o: Vector3 = h["o"]
		var z: Vector3 = h["z"]
		var x: Vector3 = h["x"]
		var hd: float = h["size"].z * 0.5
		var start := o + z * (hd + 7.0)
		for far: float in [7.0, 5.5, 4.0, 3.0]:                    # (a wagon may stand there: then from nearer)
			start = o + z * (hd + far)
			start.y = town.floor_at(start.x, start.z) + 0.2
			if w.fits(start):
				break
		w.place(start, atan2(z.x, z.z))
		w._pitch = 0.02
		w.cam.rotation.x = 0.02
		await get_tree().create_timer(0.4).timeout
		await snap("%d_out" % i)
		var inn: bool = h["what"] == "inn"
		var a := await walk(o + z * (hd - 0.8), 6.0)
		w._pitch = -0.02
		w.cam.rotation.x = -0.02
		w.rotation.y = atan2(z.x, z.z)
		await snap("%d_in" % i)
		var till := o + (x * -1.2 - z * 1.1 if inn else x * 0.6 + z * 0.35)
		var b := await walk(till, 6.0)
		w.rotation.y = atan2(z.x, z.z)
		if not b:
			print("     stopped at %s, wanted %s; goes in: %s" % [w.global_position, till, a])
			for j in w.get_slide_collision_count():
				print("     up against %s at %s" % [w.get_slide_collision(j).get_collider().get_path(), w.get_slide_collision(j).get_position()])
		say(b and town.lodges.inside(w.global_position) == i and w.boxed < 0.6, "%s %d: in at the door and up to the counter" % [h["what"], i])
		town.set_gold(500)
		var f: Array = lv.offer()
		say(f.size() > 0 and str(f[0]) == "shop:lodge_%d" % i, "F: %s" % [f])
		lv.interact()
		await get_tree().create_timer(0.3).timeout
		await snap("%d_shop" % i)
		var had: String = str(lv.kit)
		lv.number(lv.SHOPS["lodge_%d" % i]["goods"].size())           # (the last thing: ammunition or food, never something you've got already)
		await get_tree().create_timer(0.2).timeout
		say(str(lv.kit) != had, "bought the last thing of %d: %s" % [lv.SHOPS["lodge_%d" % i]["goods"].size(), lv.SHOPS["lodge_%d" % i]["goods"]])
		lv.shop = ""
		if inn:
			var c := await walk(h["fire"], 6.0)
			lv.hp = 20.0
			lv._rested = 0
			f = lv.offer()
			say(c and f.size() > 0 and f[0] == "rest", "by the fire: %s" % [f])
			lv.interact()
			await get_tree().create_timer(3.2).timeout
			say(lv.hp >= lv.full - 0.1, "and my health is back (%d)" % int(lv.hp))
			await walk(o + z * (hd - 1.4), 5.0)
			c = await walk(h["board"], 6.0)
			f = lv.offer()
			say(c and f.size() > 0 and f[0] == "board", "the notice board: %s" % [f])
			lv.interact()
			await get_tree().create_timer(0.3).timeout
			say(lv._told_where, "and it told me where to search")
		await walk(o + z * (hd - 1.0), 5.0)
		var d := await walk(start, 6.0)
		say(d, "and out again")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
