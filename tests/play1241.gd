extends Node
## A player made by the computer, for tests/level.sh: plays one stage of 1241 the way a middling person would
## (aims a bit off, takes a moment to react, eats when hurt) and says how it went.

var town: Node3D
var lv: Node
var w: CharacterBody3D
var stage := 1
var t := 0.0
var downs := 0
var was_down := false
var path := PackedVector3Array()
var pi_ := 0
var path_t := 0.0
var react := 0.0
var side := 1.0
var low := 100.0
var log_t := 0.0
var up := 0                  # climbing: 0 on the ground, 1 at the foot, 2 on the ramp, 3 on the platform
var stuck_t := 0.0
var stuck_at := Vector3.ZERO
var stuck := 0
var limit := 420.0
var frame := 0
var meal := 0.0
var started := Time.get_ticks_msec()
var after := 0.0


func _ready() -> void:
	lv = town.level
	w = town.walker
	stage = clampi(int(Settings.arg("stage", "1")), 1, 4)
	seed(int(Settings.arg("seed", "1")))
	if stage != 1:
		return
	lv.paths.finish()
	var places := {"the west gate": Vector2(-262, -133), "the south gate": Vector2(-51, 310), "the east gate": Vector2(207, -21), "the river gate": Vector2(85, -197), "the bridge": Vector2(195, -308), "the castle gate": Vector2(125, -419),
		"the castle yard": Vector2(62, -404), "the well": lv.WELL + Vector2(3, 0), "the bell": lv.BELL + Vector2(0, 2)}
	for k: String in lv.SHOPS:
		if k.begins_with("in_") or k.begins_with("lodge_"):             # (you go in by the door: tests/rooms.gd, tests/lodgecheck.gd)
			continue
		places[lv.SHOPS[k]["name"]] = lv.SHOPS[k]["at"]
	for k: String in places:
		var p := Vector3(places[k].x, 0, places[k].y)
		if not lv.paths.joined(Vector3(0, 0, 40), p) or lv.paths.place(lv.paths.nearest(p)).distance_to(Vector3(p.x, town.floor_at(p.x, p.z), p.z)) > 2.6:
			say(false, "there's no way to " + k)
			stuck = 99


func say(ok: bool, what: String) -> void:
	print("%s %s" % ["ok  " if ok else "BAD ", what])


func _physics_process(dt: float) -> void:
	if Settings.has_arg("clock") and Engine.get_physics_frames() % 900 == 0:
		print("     clock: frame %.2f ms, physics %.2f ms, script %s" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, lv.clock])
		print("     %d s played in %d s: %.1f times real time, %d fighters" % [int(t), (Time.get_ticks_msec() - started) / 1000, t / maxf(0.1, (Time.get_ticks_msec() - started) / 1000.0), lv.fighters.size()])
		lv.clock = {}
	t += dt
	react -= dt
	if Settings.has_arg("film") and int(t / 7.0) > frame:
		frame = int(t / 7.0)
		get_viewport().get_texture().get_image().save_jpg("%s/film%d_%02d.jpg" % [Settings.arg("film"), stage, frame], 0.88)
	low = minf(low, lv.hp)
	if lv.down and not was_down:
		downs += 1
		up = 0
		print("     down at %d s, step %d, %s" % [int(t), lv._step, lv.view["note"]])
	was_down = lv.down
	log_t -= dt
	if log_t < 0.0 and Settings.has_arg("chatty"):
		log_t = 10.0
		print("     %3d s  step %d  health %d  gold %d  at %d %d  up %d  | %s | %s" % [int(t), lv._step, int(lv.hp), town.gold, int(w.global_position.x), int(w.global_position.z), up, lv.view["goal"], lv.view["note"]])
	if lv.view["party"] and Settings.has_arg("film") and after < 45.0:          # stay for the feast
		after += dt
		if after - dt <= 0.0:
			w.place(lv.paths.place(lv.paths.nearest(Vector3(66, 0, -395))) + Vector3.UP * 0.3, 0.0)
		w.drive = Vector3.ZERO
		_look(Vector3(59, 10.0, -405), dt)
		return
	if int(lv.view["stage"]) != stage or lv.view["party"]:
		say(true, "stage %d won in %d s, down %d times, lowest health %d, %d gold, %d saved, %d fallen, gate at %d%%" % [stage, int(t), downs, int(low), town.gold, lv._saved, lv._killed, int(maxf(0, lv._gate) / lv.GATE_HP * 100)])
		_end(downs < 3 and stuck < 12)
		return
	if t > limit:
		say(false, "stage %d isn't over after %d s: step %d, %s, %s, I'm at %s" % [stage, int(t), lv._step, lv.view["goal"], lv.view["note"], w.global_position])
		for id: int in lv.fighters:
			var f: Node3D = lv.fighters[id]
			print("       %s at %s, health %d, target %d, going to %s, path %d of %d (next in %.1f s), open here %s" % [f.kind, f.global_position.round(), int(f.hp), f.target, f.post.round(), f._i, f._path.size(), f._path_t, lv.paths.open(f.global_position)])
		_end(false)
		return
	if lv.down:
		w.drive = Vector3.ZERO
		return
	play(dt)


func _end(ok: bool) -> void:
	if stuck > 0:
		print("     (I got stuck %d times)" % stuck)
	print("RESULT ", "ALL GOOD" if ok else "PROBLEMS")
	set_physics_process(false)
	get_tree().quit()


func owns(arm: int) -> bool:
	return w.arms.owned.has(arm)


func play(dt: float) -> void:
	meal -= dt
	if (lv.hp < 48.0 or lv.hunger < 30.0) and meal <= 0.0 and lv._has_food():          # (its own timer: trying to eat mustn't hold up a blow)
		lv.eat()
		meal = 2.0
	if _shopping(dt):
		return
	var foe := _foe()
	var wall: bool = stage == 3 and town.era.gate_shut > 0.5 or (stage == 4 and lv._step >= 31 and lv._step < 50 and town.era.gate_shut > 0.5)
	if stage == 4 and lv.view["mark"] != null and (lv.view["well"] or lv.view["bell"]) and lv._step in [10, 21]:
		if up > 0:
			_climb_down(dt)
			return
		var m := Vector3(lv.view["mark"][0], 0, lv.view["mark"][1])
		if foe == null or foe.global_position.distance_to(w.global_position) > 7.0:
			if _flat(m) < 2.9:
				w.drive = Vector3.ZERO
				if react <= 0.0:
					react = 1.2
					lv.interact()
			else:
				_walk(m, 6.0, dt)
			return
	if wall and (foe == null or not lv.inside(foe.global_position)):
		if up < 3:
			_climb(dt)
			return
		w.drive = Vector3.ZERO
		if foe:
			_fight(foe, dt, false)
		return
	if up > 0 and foe and lv.inside(foe.global_position):
		_climb_down(dt)
		return
	if foe and foe.global_position.distance_to(w.global_position) < (30.0 if stage != 2 else 22.0):
		_fight(foe, dt, true)
	elif lv.view["mark"] != null and stage != 1:
		var m := Vector3(lv.view["mark"][0], 0, lv.view["mark"][1])
		if _flat(m) > 6.0 or lv.view["goal"].begins_with("Get inside"):
			_walk(m if not lv.view["goal"].begins_with("Get inside") else Vector3(104, 0, -419), 6.0, dt)
		else:
			w.drive = Vector3.ZERO
	elif stage == 1 and _flat(Vector3(6, 0, 12)) > 12.0:
		_walk(Vector3(6, 0, 12), 5.0, dt)
	else:
		w.drive = Vector3.ZERO


func _shopping(dt: float) -> bool:
	var want := {}
	if stage == 1 and lv._step <= 1:
		want = {"smith": ["shield"] if not lv.kit["shield"] else [], "market": ["bread"] if int(lv.kit["food"].get("bread", 0)) < 3 else []}
	elif stage == 1 and lv._step == 5:
		want = {"market": ["bread"] if int(lv.kit["food"].get("bread", 0)) < 3 else [], "smith": ["sword"] if not owns(0) else []}
	elif stage == 3 and lv._step == 1:
		want = {"kitchen": ["bread"] if int(lv.kit["food"].get("bread", 0)) < 3 else [], "fletcher": ["sword"] if not owns(0) else []}
	for k: String in want:
		for item: String in want[k]:
			if town.gold < int(lv.GOODS[item][1]):
				continue
			var at := Vector3(lv.SHOPS[k]["at"].x, 0, lv.SHOPS[k]["at"].y)
			if _flat(at) > 2.8:
				_walk(at, 6.0, dt)
			elif react <= 0.0:
				w.drive = Vector3.ZERO
				react = 0.5
				if lv.shop != k:
					lv.shop = k
				else:
					lv.number(lv.SHOPS[k]["goods"].find(item) + 1)
			return true
	lv.shop = ""
	return false


func _foe() -> Node3D:
	var best: Node3D = null
	var far := 1e9
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if f.down or f.d["side"] == 0 or f.kind == "ram":
			continue
		if f.kind == "chief" and (lv._step != 31 or lv.bolts < 1 or not f.has_meta("came")):
			continue
		var d := f.global_position.distance_to(w.global_position)
		if f.kind == "chief":
			d = 0.0
		elif stage == 3 and d > 80.0:
			continue
		elif up == 3 and not lv.sees(w.cam.global_position, f.heart()):
			d += 300.0
		if d < far:
			far = d
			best = f
	return best


func _flat(p: Vector3) -> float:
	return Vector2(p.x - w.global_position.x, p.z - w.global_position.z).length()


func _look(p: Vector3, dt: float, off := 0.0) -> float:
	var a: Vector3 = w.cam.global_position
	var d := p - a
	var yaw := atan2(-d.x, -d.z) + off
	var pitch := atan2(d.y, Vector2(d.x, d.z).length())
	w.rotation.y = lerp_angle(w.rotation.y, yaw, minf(1.0, dt * 9.0))
	w.cam.rotation.x = lerpf(w.cam.rotation.x, pitch, minf(1.0, dt * 9.0))
	return absf(angle_difference(w.rotation.y, yaw)) + absf(w.cam.rotation.x - pitch)


func _fight(f: Node3D, dt: float, move: bool) -> void:
	var d := _flat(f.global_position)
	var heart: Vector3 = f.heart()
	var sight: bool = town.level.sees(w.cam.global_position, heart)
	var arm := 8
	if f.kind == "chief":
		arm = 1
	elif owns(11) and (d > 6.0 or not move) and (sight or not move):
		arm = 11
	elif owns(0):
		arm = 0
	if w.arms.now != arm and w.arms.busy <= 0.0:
		w.arms.take(arm)
	var reach: float = w.arms.LIST[arm]["reach"]
	var lead: Vector3 = heart + Vector3(sin(f.yaw + PI), 0, cos(f.yaw + PI)) * f.speed_now * 0.05
	var off := _look(lead, dt, sin(t * 2.3) * 0.022)
	lv.bot_block = move and f._wind > 0.0 and f._wind < 0.28 and d < 3.0 and lv.kit["shield"] and sin(t * 7.1) > -0.3
	if d < reach and off < (0.35 if arm != 11 and arm != 1 else 0.06) and react <= 0.0 and (sight or arm in [0, 8]):
		w.arms.use()
		react = randf_range(0.05, 0.4)
	if not move:
		return
	if arm == 11 and sight and d < 30.0:
		w.drive = Vector3.ZERO
	elif d > reach * 0.8 or not sight:
		_walk(f.global_position, 5.0, dt, false)
	else:
		var x: Vector3 = w.global_basis.x * side
		if randf() < dt * 0.8:
			side = -side
		w.drive = x * 1.6 + (w.global_basis.z * 1.5 if d < 1.3 else Vector3.ZERO)


func _walk(to: Vector3, speed: float, dt: float, face := true) -> void:
	path_t -= dt
	if path_t <= 0.0:
		path_t = 1.0
		path = lv.paths.find(w.global_position, to)
		pi_ = 0
	var aim := to
	while pi_ < path.size():
		if _flat(path[pi_]) < 1.2 and pi_ + 1 < path.size():
			pi_ += 1
			continue
		aim = path[pi_]
		break
	var dir := Vector3(aim.x - w.global_position.x, 0, aim.z - w.global_position.z)
	w.drive = dir.normalized() * speed if dir.length() > 0.2 else Vector3.ZERO
	if face and dir.length() > 0.3:
		w.rotation.y = lerp_angle(w.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, dt * 8.0))
		w.cam.rotation.x = lerpf(w.cam.rotation.x, 0.0, minf(1.0, dt * 4.0))
	stuck_t += dt
	if stuck_t > 3.0:
		if stuck_at.distance_to(w.global_position) < 0.7:
			stuck += 1
			if Settings.has_arg("chatty"):
				print("     stuck at %s going to %s" % [w.global_position, to])
			w.place(lv.paths.place(lv.paths.nearest(w.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))) + Vector3.UP * 0.3, w.rotation.y)
		stuck_at = w.global_position
		stuck_t = 0.0


func _climb(dt: float) -> void:
	var z := -406.4
	if up == 0:
		_walk(Vector3(106.5, 0, z), 6.0, dt)
		if _flat(Vector3(106.5, 0, z)) < 1.3:
			up = 1
	elif up == 1:
		_straight(Vector3(117.6, 0, z), dt)
		if _flat(Vector3(117.6, 0, z)) < 0.6:
			up = 2
	else:
		_straight(Vector3(120.0, 0, -414.2), dt)
		if _flat(Vector3(120.0, 0, -414.2)) < 0.6:
			up = 3
			if w.global_position.y < town.era.deck_y(-409.0) - 0.4:
				say(false, "I'm not on the platform: %.1f m high, it's at %.1f" % [w.global_position.y, town.era.deck_y(-409.0)])


func _climb_down(dt: float) -> void:
	if up == 3:
		_straight(Vector3(117.6, 0, -406.4), dt)
		if _flat(Vector3(117.6, 0, -406.4)) < 0.6:
			up = 1
	else:
		_straight(Vector3(106.0, 0, -406.4), dt)
		if _flat(Vector3(106.0, 0, -406.4)) < 1.0:
			up = 0


func _straight(to: Vector3, dt: float) -> void:
	var d := Vector3(to.x - w.global_position.x, 0, to.z - w.global_position.z)
	w.drive = d.normalized() * minf(5.0, d.length() * 4.0 + 0.6)
	w.rotation.y = lerp_angle(w.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 8.0))
	stuck_t += dt
	if stuck_t > 4.0:
		if stuck_at.distance_to(w.global_position) < 0.4:
			stuck += 1
			say(false, "stuck on the ramp at %s, going to %s" % [w.global_position, to])
			up = 0
		stuck_at = w.global_position
		stuck_t = 0.0
