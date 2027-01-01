extends Node
## A player made by the computer, for tests/pocket.sh: plays one stage of 2032, the last pocket (phase 9), the way a
## middling person would, and says how it went. Shares its way of walking and aiming with play1241.gd.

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
var limit := 600.0
var frame := 0
var meal := 0.0
var started := Time.get_ticks_msec()
var after := 0.0
var shots := 0
var most := 0
var idle := 0.0


func _ready() -> void:
	lv = town.level
	w = town.walker
	stage = clampi(int(Settings.arg("stage", "1")), 1, 4)
	limit = [0.0, 1500.0, 600.0, 1100.0, 1100.0][stage]
	seed(int(Settings.arg("seed", "1")))
	if stage != 1:
		return
	lv.paths.finish()
	var places := {"the castle yard": lv.YARD, "the Rynek": lv.RYNEK, "ul. Bosacka": lv.BOSACKA, "the wall": lv.WALL + Vector2(0, 4)}
	for i in lv.CAMPS.size():
		places["the gate of: " + lv.CAMPS[i]["name"]] = lv._built[i]["gate"] + lv._built[i]["out"] * 2.5
		places["where they come from: " + lv.CAMPS[i]["name"]] = lv.CAMPS[i]["more"]
	for v: Vector2 in [lv.NORTH, lv.SOUTH, lv.RONDO]:
		places["a wave's place %s" % v] = v
	for k: String in lv.SHOPS:
		if k.begins_with("in_") or k.begins_with("lodge_"):             # (you go in by the door: tests/rooms.gd, tests/lodgecheck.gd)
			continue
		places[lv.SHOPS[k]["name"]] = lv.SHOPS[k]["at"]
	for k: String in places:
		var p := Vector3(places[k].x, 0, places[k].y)
		if not lv.paths.joined(Vector3(60, 0, -405), p) or lv.paths.place(lv.paths.nearest(p)).distance_to(Vector3(p.x, town.floor_at(p.x, p.z), p.z)) > 2.6:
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
		get_viewport().get_texture().get_image().save_jpg("%s/fall%d_%02d.jpg" % [Settings.arg("film"), stage, frame], 0.88)
	low = minf(low, lv.hp)
	most = maxi(most, lv.fighters.size())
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
			_end(downs < 6 and stuck < 12)
		return
	if int(lv.view["stage"]) != stage:
		say(true, "stage %d won in %d s, down %d times, lowest health %d, %d gold, %d got past, %d fallen" % [stage, int(t), downs, int(low), town.gold, lv.get("_passed") if lv.get("_passed") != null else 0, lv._killed])
		_end(downs < 6 and stuck < 12)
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


## The chest in the well, at the end
func _well() -> void:
	say(lv.view.get("rebuilt", false), "the town is rebuilt at the end")
	say(lv._plugged >= lv.PLUG, "Liberty went into the mast (%d%%)" % int(100.0 * lv._plugged / lv.PLUG))
	say(lv._pulled > 0 and lv._t < 900.0, "%d drives pulled out of the robots" % lv._pulled)
	say(not lv._mast.visible, "and the mast is gone")


func _end(ok: bool) -> void:
	print("     %d people freed, most fighters at once %d" % [maxi(0, lv._saved), most])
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
	if _shopping(dt):
		return
	var foe := _foe()
	var v: Dictionary = lv.view
	for i in lv.CAMPS.size():
		if lv.CAMPS[i]["stage"] == stage and lv._cleared(i) and not lv._opened(i):
			var q: Vector2 = lv._built[i]["gate"] + lv._built[i]["out"] * 1.5
			var g := Vector3(q.x, 0, q.y)
			if _flat(g) < 2.6:
				w.drive = Vector3.ZERO
				_press()
			else:
				_walk(g, 6.0, dt)
			return
	if stage == 3 and town.era.gate_shut > 0.5 and not Settings.has_arg("below"):          # up on the wall, as you're told
		var foot: Vector2 = town.high.LOOKOUTS[2]["foot"]
		if town.high.up(w.global_position):
			w.drive = Vector3.ZERO
			if foe and lv.sees(w.cam.global_position, foe.heart()):
				_fight(foe, dt)
				idle = 0.0
			idle += dt
			if idle > 14.0 and lv._step % 2 == 1 and lv._step < 30:          # (nobody to be seen from up here: down to the gate, for a while)
				idle = -25.0
				_press()
			var home: Vector3 = town.high.rail(w.global_position)
			w.drive = (home - w.global_position) * Vector3(1, 0, 1) if _flat(home) > 0.3 else Vector3.ZERO
			stuck_t = 0.0                                      # (he stands there on purpose: that isn't being stuck)
		elif idle < 0.0:
			idle += dt
			_below(foe, dt)
		elif _flat(Vector3(foot.x, 0, foot.y)) > 1.6:
			_walk(Vector3(foot.x, 0, foot.y), 6.0, dt)
		else:
			w.drive = Vector3.ZERO
			_press()
		return
	if stage == 3 and town.era.gate_shut > 0.5:
		_below(foe, dt)
		return
	if stage == 4 and lv._step == 7:                       # the drives out of the robots' chests
		var near := Vector3.INF
		for q: Array in v.get("drives", []):
			var p := Vector3(q[1], 0, q[2])
			if near == Vector3.INF or _flat(p) < _flat(near):
				near = p
		if near != Vector3.INF and _flat(near) > 2.4:
			_walk(near, 6.0, dt)
		else:
			w.drive = Vector3.ZERO
			if near != Vector3.INF and lv._pulling.is_empty():
				_press()
		return
	if stage == 4 and int(v.get("mast", 0)) == 1 and lv._step == 5:          # Liberty into the mast: stay there, whoever comes
		var door := Vector3(lv.DOOR.x, 0, lv.DOOR.y + 0.6)
		if _flat(door) > 1.6:
			_walk(door, 6.0, dt)
		else:
			stuck_t = 0.0
			w.drive = Vector3.ZERO
			if lv._plugging.is_empty():
				_press()
			elif foe and lv.sees(w.cam.global_position, foe.heart()):
				_fight(foe, dt)
				w.drive = Vector3.ZERO
		return
	if foe:
		_fight(foe, dt)
		return
	var to := Vector3(lv.YARD.x, 0, lv.YARD.y)
	if stage == 1 and v["mark"] != null:
		to = Vector3(v["mark"][0], 0, v["mark"][1])
	if stage == 2:
		to = Vector3(115, 0, -417)
	elif stage == 4:
		to = Vector3(lv.RYNEK.x, 0, lv.RYNEK.y) if v["mark"] == null else Vector3(v["mark"][0], 0, v["mark"][1])
	if _flat(to) > 4.0:
		_walk(to, 6.0, dt)
	else:
		w.drive = Vector3.ZERO


## Behind the barricade: whoever's in sight, and otherwise back to the gate
func _below(foe: Node3D, dt: float) -> void:
	var at := Vector3(86, 0, -417.5)
	if foe and lv.sees(w.cam.global_position, foe.heart()):
		_fight(foe, dt)
		if _flat(at) > 9.0:
			_walk(at, 5.0, dt, false)
	elif _flat(at) > 1.5:
		_walk(at, 6.0, dt)
	else:
		w.drive = Vector3.ZERO


func _press() -> void:
	if react <= 0.0:
		react = 0.8
		lv.interact()


func _shopping(dt: float) -> bool:
	var want := {}
	if lv._step <= 1 and int(lv.kit["food"].get("pierogi", 0)) < 2 and _flat(Vector3(71.6, 0, -393.6)) < 60.0:
		want = {"kitchen": ["pierogi"]}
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
		if f.down or f.d["side"] == 0:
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


## Guns: the machine gun if there is one, the hunter's rifle for the car, the Grot, then the pistol; keep some way off
func _fight(f: Node3D, dt: float) -> void:
	var d := _flat(f.global_position)
	var heart: Vector3 = f.heart()
	var sight: bool = lv.sees(w.cam.global_position, heart)
	var arm := ""
	for id: String in (["komar", "hunting", "ukm", "grot", "vis100"] if f.kind == "scout" or (f.kind == "robot" and d > 12.0 and owns("komar")) else ["ukm", "grot", "hunting", "vis100", "fireaxe"]):
		if owns(id):
			arm = id
			break
	if arm == "":
		_walk(Vector3(lv._home().x, 0, lv._home().z), 6.0, dt)
		return
	var i: int = lv._index(arm)
	if w.arms.now != i and w.arms.busy <= 0.0:
		w.arms.take(i)
	var reach: float = w.arms.LIST[i]["reach"]
	var off := _look(heart, dt, sin(t * 2.3) * 0.012)
	if d < reach and off < 0.05 and sight and react <= 0.0:
		if w.arms.busy <= 0.0:
			shots += 1
		w.arms.use()
		if w.arms.LIST[i]["kind"] != "auto":
			react = randf_range(0.1, 0.35)
	if not sight or d > minf(reach * 0.8, 45.0):
		_walk(f.global_position, 5.0, dt, false)
	elif d < 12.0 and f.kind != "scout":
		w.drive = -w.global_basis.z * -2.0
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
