extends Node
## A player made by the computer, for tests/1648.sh: plays one stage of 1648 (level_1648.gd) the way a middling person would, and says how
## it went: buys a musket, crosses the bridge, walks with the procession without firing first, holds the wagon fort, shakes the colonel's hand.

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
var stuck_t := 0.0
var stuck_at := Vector3.ZERO
var stuck := 0
var limit := 900.0
var frame := 0
var meal := 0.0
var started := Time.get_ticks_msec()
var after := 0.0
var shots := 0


func _ready() -> void:
	lv = town.level
	w = town.walker
	stage = clampi(int(Settings.arg("stage", "1")), 1, 3)
	seed(int(Settings.arg("seed", "1")))
	lv.paths.finish()
	var E: Script = lv.Era
	var places: Dictionary = [{}, {"the sutler": lv.SHOPS["sutler"]["at"], "the bridge's far end": E.BRIDGE_E, "the carts": E.CARTS, "lookout 1": lv.LOOKOUTS[0], "lookout 2": lv.LOOKOUTS[1]},
		{"the inn": lv.SHOPS["inn"]["at"], "altar 1": E.ALTARS[0], "altar 2": E.ALTARS[1], "altar 3": E.ALTARS[2], "the hill": lv.WATCHERS},
		{"the store": lv.SHOPS["store"]["at"], "the mound": E.BARROW, "outside the east gap": E.FORT + Vector2(E.FORT_R + 9.0, 0), "outside the west gap": E.FORT - Vector2(E.FORT_R + 9.0, 0)}][stage]
	var from: Vector3 = lv._home()
	for k: String in places:
		var p := Vector3(places[k].x, 0, places[k].y)
		if not lv.paths.joined(from, p) or lv.paths.place(lv.paths.nearest(p)).distance_to(Vector3(p.x, town.floor_at(p.x, p.z), p.z)) > 4.5:
			say(false, "there's no way to %s (%d, %d): nearest open %s" % [k, p.x, p.z, lv.paths.place(lv.paths.nearest(p)).round()])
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
		get_viewport().get_texture().get_image().save_jpg("%s/fall%d_%02d.jpg" % [Settings.arg("film"), stage, frame], 0.88)
	low = minf(low, lv.hp)
	if lv.down and not was_down:
		downs += 1
		print("     down at %d s, step %d, %s" % [int(t), lv._step, lv.view["note"]])
	was_down = lv.down
	log_t -= dt
	if log_t < 0.0 and Settings.has_arg("chatty"):
		log_t = 10.0
		print("     %3d s  step %d  health %d  gold %d  at %d %d  arm %s  shots %d | %s | %s" % [int(t), lv._step, int(lv.hp), town.gold, int(w.global_position.x), int(w.global_position.z), w.arms.LIST[w.arms.now]["id"], shots, lv.view["goal"], lv.view["note"]])
	if lv.view["party"]:
		if after == 0.0:
			say(true, "stage %d won in %d s, down %d times, lowest health %d, %d gold, %d got past, %d fallen, gate at %d%%" % [stage, int(t), downs, int(low), town.gold, lv.get("_passed") if lv.get("_passed") != null else 0, lv._killed, int(maxf(0, lv._gate) / lv.GATE_HP * 100)])
		after += dt
		w.drive = Vector3.ZERO
		if after > (40.0 if Settings.has_arg("film") else 3.0):
			_well()
			_end(downs < 3 and stuck < 12)
		return
	if int(lv.view["stage"]) != stage:
		say(true, "stage %d won in %d s, down %d times, lowest health %d, %d gold, %d got past, %d fallen" % [stage, int(t), downs, int(low), town.gold, lv.get("_passed") if lv.get("_passed") != null else 0, lv._killed])
		_end(downs < 3 and stuck < 12)
		return
	if t > limit:
		say(false, "stage %d isn't over after %d s: step %d, %s, %s, I'm at %s" % [stage, int(t), lv._step, lv.view["goal"], lv.view["note"], w.global_position])
		for id: int in lv.fighters:
			var f: Node3D = lv.fighters[id]
			print("       %s at %s, health %d, target %d, going to %s, path %d of %d, open here %s" % [f.kind, f.global_position.round(), int(f.hp), f.target, f.post.round(), f._i, f._path.size(), lv.paths.open(f.global_position)])
		_end(false)
		return
	if lv.down:
		w.drive = Vector3.ZERO
		return
	play(dt)


## At the end: how fairly it went
func _well() -> void:
	say(lv._fair >= 0, "fair play %d, handshake %s" % [lv._fair, lv._shook])


func _end(ok: bool) -> void:
	if stuck > 0:
		print("     (I got stuck %d times)" % stuck)
	print("RESULT ", "ALL GOOD" if ok else "PROBLEMS")
	set_physics_process(false)
	get_tree().quit()


func owns(id: String) -> bool:
	return w.arms.owned.has(lv._index(id)) and not (lv.kit["arms"] as Array).is_empty()


func play(dt: float) -> void:
	meal -= dt
	if (lv.hp < 50.0 or lv.hunger < 30.0) and meal <= 0.0 and lv._has_food():
		lv.eat()
		meal = 2.0
	if stage == 3 and lv._step == 0 and lv.view["mark"] != null and int(lv.view.get("ring", 15)) != 15:          # the last wagons, into the ring
		var at := Vector3(lv.view["mark"][0], 0, lv.view["mark"][1])
		if _flat(at) > 3.2:
			_walk(at, 6.0, dt)
		else:
			w.drive = Vector3.ZERO
			_press()
		return
	if _shopping(dt):
		return
	var v: Dictionary = lv.view
	if stage == 3 and int(v.get("colonel", 0)) != 0 and lv.fighters.has(int(v["colonel"])):          # he wants to talk: go and shake his hand
		var c: Node3D = lv.fighters[int(v["colonel"])]
		if _flat(c.global_position) > 2.5:
			_walk(c.global_position, 5.0, dt)
		else:
			w.drive = Vector3.ZERO
			_look(c.heart(), dt)
			_press()
		return
	var foe := _foe()
	if foe:
		_fight(foe, dt)
		return
	var to: Vector3 = lv._home()
	if v["mark"] != null:
		to = Vector3(v["mark"][0], 0, v["mark"][1])
	elif stage == 2 and lv.fighters.has(lv._priest):              # walk with the procession
		to = lv.fighters[lv._priest].global_position + Vector3(3, 0, 3)
	if _flat(to) > 5.0:
		_walk(to, 6.0, dt)
	else:
		w.drive = Vector3.ZERO


func _press() -> void:
	if react <= 0.0:
		react = 0.8
		lv.interact()


func _shopping(dt: float) -> bool:
	var want := {}
	var shop: String = ["", "sutler", "inn", "store"][stage]
	if lv._step <= 1:
		want = {shop: (["musket", "bread", "bread"] if stage == 1 else (["hornbow", "pierogi", "pierogi"] if stage == 2 else ["musket", "hat", "pierogi"]))}
	for k: String in want:
		for item: String in want[k]:
			if town.gold < int(lv.GOODS[item][1]) or (item in ["musket", "hat", "hornbow"] and _has(item)) or (item in ["bread", "pierogi", "fence"] and int(lv.kit["food"].get(item, lv.kit["traps"].get(item, 0))) >= 2):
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


func _has(item: String) -> bool:
	if item == "hat":
		return bool(lv.kit["hat"])
	return owns(item)


## Whoever's nearest and fighting: not the Cossacks watching the procession, not anybody running away, not the colonel once he's asked to talk
func _foe() -> Node3D:
	var best: Node3D = null
	var far := 1e9
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if f.down or f.d["side"] == 0 or f.fleeing or f.d["how"] == "" or (f.has_meta("watching") and not f.hunt) or (f.has_meta("eye") and lv._step < 2):
			continue
		var d := f.global_position.distance_to(w.global_position)
		if d > 120.0:
			continue
		if not lv.sees(w.cam.global_position, f.heart()):
			d += 60.0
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


## The musket for anybody far off (then wait for it), the sabre close up
func _fight(f: Node3D, dt: float) -> void:
	var d := _flat(f.global_position)
	var heart: Vector3 = f.heart()
	var sight: bool = lv.sees(w.cam.global_position, heart)
	var arm := "szabla"
	if d > 6.0:
		for id: String in ["musket", "hornbow", "pistol"]:          # the first one that's loaded
			var g: int = lv._index(id)
			if owns(id) and (w.arms.now != g or w.arms.busy <= 0.0) and d < float(w.arms.LIST[g]["reach"]):
				arm = id
				break
	var i: int = lv._index(arm)
	if w.arms.now != i and w.arms.busy <= 0.0:
		w.arms.take(i)
	var reach: float = w.arms.LIST[i]["reach"]
	var off := _look(heart, dt, sin(t * 2.3) * 0.012)
	if d < reach and off < 0.05 and sight and react <= 0.0:
		if w.arms.busy <= 0.0:
			shots += 1
		w.arms.use()
		react = randf_range(0.1, 0.35)
	var E: Script = lv.Era
	var ring: bool = stage == 3 and lv._step != 4 and Vector2(f.global_position.x, f.global_position.z).distance_to(E.FORT) > E.FORT_R + 6.0
	if ring and (not sight or d > reach * 0.8):            # in the wagon fort: let them come; don't go out after them
		var c: Vector3 = Vector3(E.FORT.x, 0, E.FORT.y)
		if _flat(c) > 6.0:
			_walk(c, 5.0, dt, false)
		else:
			w.drive = Vector3.ZERO
	elif not sight or d > minf(reach * 0.8, 45.0):
		_walk(f.global_position, 5.0, dt, false)
	else:
		if randf() < dt * 0.5:
			side = -side
		w.drive = w.global_basis.x * side * 1.2


func _walk(to: Vector3, speed: float, dt: float, face := true) -> void:
	path_t -= dt
	if path_t <= 0.0:
		path_t = 1.0
		path = lv.paths.find(w.global_position, to)
		pi_ = 0
	var aim := to
	while pi_ < path.size():
		if _flat(path[pi_]) < 1.4 and pi_ + 1 < path.size():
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
