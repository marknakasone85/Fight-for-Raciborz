extends Node
## Can you go into the churches and the shops? (tests/game.pl 60 --headless --path . -- --test=rooms [--level=1981]) Walks in at every door with W, buys something
## in the free walk (or sees the shop in a level), and walks out again. rooms.gd says what's inside.
var town: Node3D
var bad := 0


func key(k: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k as Key
	e.keycode = k as Key
	e.pressed = down
	Input.parse_input_event(e)


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


## Hold W from one place towards another, for so many seconds
func walk(from: Vector2, to: Vector2, secs: float) -> Vector3:
	var w: CharacterBody3D = town.walker
	var d := to - from
	if from != Vector2.INF:
		w.place(Vector3(from.x, town.height(from.x, from.y) + 0.3, from.y), atan2(-d.x, -d.y))
		await get_tree().create_timer(0.25).timeout
	key(KEY_W, true)
	var t := 0.0
	while t < secs and Vector2(w.global_position.x, w.global_position.z).distance_to(to) > 0.7:
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	for i in w.get_slide_collision_count():
		var h := w.get_slide_collision(i)
		if absf(h.get_normal().y) < 0.6 and Settings.has_arg("chatty"):
			print("     up against %s at %s, facing %s" % [h.get_collider().get_path(), h.get_position(), h.get_normal()])
	key(KEY_W, false)
	await get_tree().create_timer(0.25).timeout
	return w.global_position


## The station: the hall from the street, the terrace from the platform, the car park; and out of each of them again
func _station() -> void:
	var st: Script = town.Station
	var at := func(s: float, d: float) -> Vector2:
		var p: Vector3 = st.at(s, d, 0.0)
		return Vector2(p.x, p.z)
	for q: Array in [["the hall", 2.4, -7.0, 2.4, 5.5, st.LOW], ["the terrace", 8.0, 18.0, 8.0, 9.5, st.HIGH], ["the car park", 57.0, -6.0, 57.0, 6.0, st.LOW]]:
		var a: Vector2 = at.call(q[1], q[2])
		var b: Vector2 = at.call(q[3], q[4])
		var p := await walk(a, b, 6.0)
		say(Vector2(p.x, p.z).distance_to(b) < 1.2 and absf(p.y - float(q[5])) < 0.35, "the station, %s: walked in, floor %.2f" % [q[0], p.y])
		town.walker.rotation.y = atan2((b - a).x, (b - a).y)
		p = await walk(Vector2.INF, a, 6.0)
		say(Vector2(p.x, p.z).distance_to(a) < 1.2, "   and out again")


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	if Settings.has_arg("station"):
		await _station()
		print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
		get_tree().quit()
		return
	var r: Node3D = town.rooms
	if town.level != null:
		town.level.god = true
	for k: String in r.CHURCHES:
		var c: Dictionary = r.CHURCHES[k]
		var x: Vector2 = c["x"]
		var door: Vector2 = c["door"][0]
		var way: float = (float(c["nave"][1]) + float(c["nave"][2])) * 0.5 if c["pillars"] else (float(c["choir"][2]) + float(c["choir"][3])) * 0.5
		var o: Vector2 = c["o"] + Vector2(-x.y, x.x) * way
		var p := await walk(door - x * 5.0, door + x * 4.0, 5.0)
		town.walker.rotation.y = atan2(-(o + x * 5.5).x + p.x, -(o + x * 5.5).y + p.z)
		p = await walk(Vector2.INF, o + x * 5.5, 2.0)
		town.walker.rotation.y = atan2(-x.x, -x.y)
		p = await walk(Vector2.INF, o + x * 26.0, 9.0)
		say(r.inside(p) == k and Vector2(p.x, p.z).distance_to(door) > 20.0, "%s: walked in, %.0f m from the door, floor %.2f m over the ground" % [c["name"], Vector2(p.x, p.z).distance_to(door), p.y - town.height(p.x, p.z)])
		p = await walk(door + x * 6.0, door - x * 4.0, 6.0)
		say(r.inside(p) == "" and Vector2(p.x, p.z).distance_to(door - x * 4.0) < 1.2, "and out again")
	if r.Chapel.stands(town.year):                                # the castle's chapel, and not through the wall beside its door
		var x: Vector2 = r.Chapel.X.normalized()
		var o: Vector2 = r.Chapel.O
		var z := Vector2(-x.y, x.x)
		var p := await walk(o - x * 6.0, o + x * 10.0 + z * 0.2, 7.0)
		say(r.inside(p) == "church_thomas" and Vector2(p.x, p.z).distance_to(o) > 8.0, "the castle's chapel: walked in, %.0f m from the door" % Vector2(p.x, p.z).distance_to(o))
		p = await walk(o + x * 4.6, o - x * 5.0, 6.0)
		say(r.inside(p) == "" and Vector2(p.x, p.z).distance_to(o - x * 5.0) < 1.2, "and out again")
		p = await walk(o - x * 4.0 + z * 2.8, o + x * 5.0 + z * 2.8, 2.5)
		say(r.inside(p) == "", "   and not through its wall")
	if r.shops_open(town.year):
		town.gold = 20
		for k: String in r.SHOPS:
			var c: Dictionary = r.shop_plan(k)
			var x: Vector2 = c["x"]
			var door: Vector2 = c["door"]
			var p := await walk(door - x * 3.0, door + x * (float(c["deep"]) - 3.7), 5.0)
			var in_shop: bool = r.inside(p) == "shop_" + k
			var had: int = town.gold
			if town.level == null:
				r.use()                      # (what F does: tests have the walker's keys switched off)
				await get_tree().create_timer(0.2).timeout
				say(in_shop and had - town.gold == int(r.SHOPS[k]["price"]), "%s: in at the door, paid %d: %s" % [r.SHOPS[k]["name"], had - town.gold, town.hud._fact.text.left(60)])
			else:
				var o: Array = town.level._what() if town.level.has_method("_what") else []
				say(in_shop, "%s: in at the door; sells %s" % [r.SHOPS[k]["name"], str(town.level.SHOPS.get("in_" + k, {}).get("goods", []))])
			var glass: Vector2 = c["window"]
			p = await walk(glass - x * 2.5, glass + x * 3.0, 1.6)
			say(r.inside(p) == "", "   and not through the window")
	if town.new_rynek():
		await _station()
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
