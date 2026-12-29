extends Node
## A player made by the computer, for tests/story.sh: plays one stage of any level told as a list (scripts/level_story.gd: phases 3 to 8) the
## way a middling person would, step by step, and says how it went. First it checks that every place in the story can be got to.

var town: Node3D
var lv: Node
var w: CharacterBody3D
var stage := 1
var t := 0.0
var downs := 0
var again := 0
var was_down := false
var was_i := -1
var path := PackedVector3Array()
var pi_ := 0
var path_t := 0.0
var react := 0.0
var side := 1.0
var low := 100.0
var log_t := 0.0
var stuck_t := 0.0
var van := Vector3.INF
var van_t := -1.0
var van_for := 0
var stuck_at := Vector3.ZERO
var stuck := 0
var limit := 1000.0
var meal := 0.0
var after := 0.0
var shots := 0
var bad := 0
var throw_t := 0.0


func _ready() -> void:
	lv = town.level
	w = town.walker
	stage = int(lv.view["stage"])
	seed(int(Settings.arg("seed", "1")))
	lv.paths.finish()
	var from: Vector3 = lv._home()
	for q: Array in _places(lv.PLAY[stage], "stage"):
		var p := Vector3(q[1].x, 0, q[1].y)
		var n: Vector3 = lv.paths.place(lv.paths.nearest(p))
		if not lv.paths.joined(from, p) or Vector2(n.x - p.x, n.z - p.z).length() > 4.0:
			say(false, "there's no way to %s (%d, %d): nearest open %s" % [q[0], p.x, p.z, n.round()])
	for k: String in lv.SHOPS:
		if k.begins_with("in_") or k.begins_with("lodge_"):             # (you go in by the door: tests/rooms.gd, tests/lodgecheck.gd)
			continue
		var h: Dictionary = lv.SHOPS[k]
		if stage >= h["from"] and stage <= h["to"]:
			var p := Vector3(h["at"].x, 0, h["at"].y)
			var n: Vector3 = lv.paths.place(lv.paths.nearest(p))
			if not lv.paths.joined(from, p) or Vector2(n.x - p.x, n.z - p.z).length() > 2.5:
				say(false, "there's no way to %s: nearest open %s" % [h["name"], n.round()])


## Every place written down in a stage
func _places(v: Variant, name_: String) -> Array:
	var out: Array = []
	if v is Vector2:
		out.append([name_, v])
	elif v is Array:
		for x: Variant in v:
			out.append_array(_places(x, name_))
	elif v is Dictionary:
		for k: Variant in v:
			if str(k) != "cut" and str(k) != "ours":          # (a gun stands where it stands, or up on a train)
				out.append_array(_places(v[k], name_ + "/" + str(k)))
	return out


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", what])


func _physics_process(dt: float) -> void:
	t += dt
	react -= dt
	throw_t -= dt
	low = minf(low, lv.hp)
	if lv.down and not was_down:
		downs += 1
		print("     down at %d s, step %d (%s), %s" % [int(t), lv._i, lv._st.get("do", ""), lv.view["note"]])
	was_down = lv.down
	if lv._i < was_i and int(lv.view["stage"]) == stage and not lv.view["party"]:
		again += 1
		print("     the stage begins again at %d s" % int(t))
	if lv._i != was_i and Settings.has_arg("chatty"):
		print("     %3d s  step %d: %s  | %s" % [int(t), lv._i, lv._st.get("do", ""), lv.view["goal"]])
	was_i = lv._i
	log_t -= dt
	if log_t < 0.0 and Settings.has_arg("chatty"):
		log_t = 15.0
		print("     %3d s  health %d  gold %d  at %d %d  %s  foes %d | %s" % [int(t), int(lv.hp), town.gold, int(w.global_position.x), int(w.global_position.z), w.arms.LIST[w.arms.now]["id"], lv._foes(), lv.view["note"]])
		if Settings.has_arg("where"):
			for id: int in lv.fighters:
				if lv.fighters[id].d["side"] == 1 and not lv.fighters[id].down:
					print("         %s at %s post %s hunt %s target %d speed %.1f" % [lv.fighters[id].kind, lv.fighters[id].global_position.round(), lv.fighters[id].post.round(), lv.fighters[id].hunt, lv.choose(lv.fighters[id]), lv.fighters[id].speed_now])
		if lv._st.get("do", "") == "escort":          # (who isn't there yet, and where they are)
			for id: int in lv._up(lv._st["tag"]):
				var f: Node3D = lv.fighters[id]
				if not f.has_meta("home"):
					print("         %s %d at %s going to %s, %s" % [f.kind, id, f.global_position.snappedf(0.1), f.post.round(), "near" if f.global_position.distance_to(w.global_position) < 26.0 else "I'm %d m off" % int(f.global_position.distance_to(w.global_position))])
	if lv.view["party"] or int(lv.view["stage"]) != stage:
		if after == 0.0:
			for q: String in lv._late_steps:
				if not q.ends_with("fight") and not q.ends_with("buy"):
					say(false, "step %s only ended because time ran out" % q)
			if lv.battery.fired > 0:
				print("     %d shots with the cannon, %d hit somebody" % [lv.battery.fired, lv.battery.hits])
			print("ok   stage %d won in %d s, down %d times, begun again %d times, lowest health %d, %d gold, %d fallen" % [stage, int(t), downs, again, int(low), town.gold, lv._killed])
		after += dt
		w.drive = Vector3.ZERO
		if after > 3.0:
			_end(bad == 0 and again == 0 and stuck < 14)
		return
	if t > limit:
		say(false, "stage %d isn't over after %d s: step %d %s, %s, I'm at %s" % [stage, int(t), lv._i, lv._st.get("do", ""), lv.view["note"], w.global_position.round()])
		for id: int in lv.fighters:
			var f: Node3D = lv.fighters[id]
			print("       %s at %s, health %d, going to %s" % [f.kind, f.global_position.round(), int(f.hp), f.post.round()])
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


func owns(id: String) -> bool:
	return w.arms.owned.has(lv._index(id)) and not (lv.kit["arms"] as Array).is_empty()


func play(dt: float) -> void:
	meal -= dt
	if (lv.hp < 50.0 or lv.hunger < 30.0) and meal <= 0.0 and lv._has_food():
		lv.eat()
		meal = 2.0
	if _shopping(dt):
		return
	var st: Dictionary = lv._st
	if _gunner(dt):
		return
	var foe := _foe()
	if foe and foe.global_position.distance_to(w.global_position) < (60.0 if st.get("do", "") in ["go", "use", "escort"] else 120.0):
		_fight(foe, dt)
		return
	var to := w.global_position
	var near := 5.0
	if st.get("do", "") == "use":
		var far := 1e9
		for q: Array in lv.view["spots"]:
			var p := Vector3(q[1], 0, q[2])
			if _flat(p) < far:
				far = _flat(p)
				to = p
		near = 2.6
		if far <= 3.0:
			w.drive = Vector3.ZERO
			if not lv._busy.has(1) and react <= 0.0:
				react = 0.8
				lv.interact()
			return
	elif lv.view["mark"] != null:
		to = Vector3(lv.view["mark"][0], 0, lv.view["mark"][1])
		near = 4.0 if st.get("do", "") == "go" else 8.0
	if _flat(to) > near:
		if _careful(dt):
			return
		_walk(to, 5.5, dt)
	else:
		w.drive = Vector3.ZERO


## At the cannon we've taken: whoever's far off gets a ball, whoever's nearer the grapeshot, and with somebody at my throat I leave it
func _gunner(dt: float) -> bool:
	var b: Node3D = lv.battery
	if not lv._st.get("cannon", false) or lv.view.get("guns", []).is_empty():
		if b.at >= 0:
			b.leave()
		return false
	var best: Node3D = null
	var most := 0.0
	var close := 1e9
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if not b._theirs(f):
			continue
		var d := _flat(f.global_position)
		close = minf(close, d)
		if d < 16.0 or d > 225.0 or not lv.sees(w.cam.global_position, f.heart()):
			continue
		var n := 0.0
		for o: int in lv.fighters:
			if b._theirs(lv.fighters[o]) and lv.fighters[o].global_position.distance_to(f.global_position) < 7.0:
				n += 1.0
		n -= d * 0.004
		if n > most:
			most = n
			best = f
	if close < 13.0:
		if b.at >= 0:
			b.leave()
		return false
	if b.at >= 0 and b.loaded(b.at) == false and b.guns().size() > 1 and b.loaded(1 - b.at) and b.place(0).distance_to(b.place(1)) < 25.0:          # the other one's ready
		b.leave()
	if b.at < 0:
		var i := 0
		for k in b.guns().size():
			if (b.loaded(k) or b.place(0).distance_to(b.place(1)) > 25.0) and (not b.loaded(i) or _flat(b.place(k)) < _flat(b.place(i))):
				i = k
		if b.near() == i:
			lv.interact()
		else:
			_walk(b.stand(i), 5.5, dt)
		return true
	w.drive = Vector3.ZERO
	if Settings.has_arg("where") and int(t * 0.3) != int((t - dt) * 0.3):
		print("         gunner at %d, best %s, loaded %s, fired %d" % [b.at, best.global_position.round() if best else "nobody", b.loaded(b.at), b.fired])
		for id: int in lv.fighters:
			if b._theirs(lv.fighters[id]):
				var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(w.cam.global_position, lv.fighters[id].heart(), 1, [w.get_rid()]))
				print("            %d m, in the way: %s" % [int(_flat(lv.fighters[id].global_position)), str(r["collider"].get_path()) + " " + str(r["position"].round()) if not r.is_empty() else "nothing"])
				break
	if best == null:
		return true
	b.choose(1 if _flat(best.global_position) < 80.0 else 0)
	var lead: Vector3 = best.global_position + (Vector3(-sin(best.yaw), 0, -cos(best.yaw)) * best.speed_now * b.flight(b.place(b.at), best.global_position) if b.kind == 0 else Vector3.ZERO)
	if _look(lead + Vector3.UP * 1.0, dt) < 0.02 and b.loaded(b.at) and b._since > 0.4 and absf(angle_difference(b._yaw[b.at], w.rotation.y)) < 0.05:
		b.fire()
	return true


## Somebody calm is about to see me: stand behind something, or let them pass
func _careful(dt: float) -> bool:
	if lv._raised_ or (lv.PLAY[stage].get("watch", {}) as Dictionary).is_empty():
		return false
	for id: int in lv._seen_for:
		if float(lv._seen_for[id]) > 1.0 and lv.fighters.has(id):
			var f: Node3D = lv.fighters[id]
			var away: Vector3 = (w.global_position - f.global_position)
			away.y = 0
			var best := Vector3.INF
			for i in 12:                                   # a place near me it can't see
				var p: Vector3 = w.global_position + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 12.0) * 9.0
				if lv.paths.open(p) and not lv.sees(f.heart(), Vector3(p.x, town.floor_at(p.x, p.z) + 1.4, p.z)):
					best = p
					break
			_walk(best if best != Vector3.INF else w.global_position + away.normalized() * 10.0, 6.0, dt)
			return true
	return false


func _shopping(dt: float) -> bool:
	if lv._i > 1 or lv._raised_:
		return false
	for k: String in lv.SHOPS:
		if k.begins_with("in_") or k.begins_with("lodge_"):             # (you go in by the door: tests/rooms.gd, tests/lodgecheck.gd)
			continue
		var h: Dictionary = lv.SHOPS[k]
		if stage < h["from"] or stage > h["to"]:
			continue
		for item: String in h["goods"]:
			var arm: int = lv._index(item)
			var cost := int(lv.GOODS[item][1])
			var want: bool = (item == "mail" and not lv.kit["mail"]) or (item == "hat" and not lv.kit["hat"]) or (arm >= 0 and not owns(item)) or (lv.FOOD.has(item) and int(lv.kit["food"].get(item, 0)) < 2) or (item == "grenade" and int(lv.kit["traps"].get("grenade", 0)) < 4)
			if not want or town.gold < cost:
				continue
			var at := Vector3(h["at"].x, 0, h["at"].y)
			if _flat(at) > 40.0:
				continue
			if _flat(at) > 2.8:
				_walk(at, 6.0, dt)
			elif react <= 0.0:
				w.drive = Vector3.ZERO
				react = 0.4
				if lv.shop != k:
					lv.shop = k
				else:
					lv.number((h["goods"] as Array).find(item) + 1)
			return true
	lv.shop = ""
	return false


func _foe() -> Node3D:
	var best: Node3D = null
	var far := 1e9
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if f.kind == "smok" and lv._st.get("do", "") != "drink":          # (nothing goes through his scales: the sheep first)
			continue
		if f.down or f.d["side"] == 0 or f.fleeing or f.has_meta("calm") or f.kind == "fieldgun":
			continue
		if not f.hunt and lv._st.get("do", "") in ["wait", "hold", "fight"] and f.global_position.distance_to(w.global_position) > 60.0:
			continue
		var d := f.global_position.distance_to(w.global_position)
		if not lv.sees(w.cam.global_position, f.heart()):
			d += 50.0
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


## A gun for anybody far off, a blade close up, a grenade for anything on wheels
func _fight(f: Node3D, dt: float) -> void:
	var d := _flat(f.global_position)
	var heart: Vector3 = f.heart()
	var sight: bool = lv.sees(w.cam.global_position, heart)
	var arm := ""
	lv.bot_block = false
	if f.kind == "basilisk":                              # the tray, in time: most of the time
		var s0: int = lv._index("szabla")
		if w.arms.now != s0 and w.arms.busy <= 0.0:
			w.arms.take(s0)
		_look(heart, dt * 1.6)
		if f._wind > 0.0:
			lv.bot_block = f._wind < 0.9 and (int(t / 9.0) % 5) != 0
			w.drive = Vector3.ZERO
			return
		if d > 8.0:
			_walk(f.global_position, 4.0, dt, false)
		else:
			w.drive = w.global_basis.x * side * 1.5
			if d < 2.4 and react <= 0.0:
				w.arms.use()
				react = 0.3
		return
	if f.kind in f.WHEELS and owns("ur"):
		arm = "ur"
	elif d > 4.5:
		for id: String in ["carbine", "mp5", "blyskawica", "wz28", "wz29", "musket", "charleville", "hornbow", "hunting", "vis", "revolver", "pistol"]:
			var g: int = lv._index(id)
			if owns(id) and (w.arms.now != g or w.arms.busy <= 0.0) and d < float(w.arms.LIST[g]["reach"]):
				arm = id
				break
	if arm == "":
		for id: String in ["koncerz", "kosa", "machete", "szabla", "fireaxe", "hockey", "axe", "fists", "carbine", "mp5", "blyskawica", "vis", "wz29"]:
			if owns(id):
				arm = id
				break
	if arm == "":
		return
	if f.kind in f.WHEELS and d < 15.0 and sight and throw_t <= 0.0 and int(lv.kit.get("traps", {}).get("grenade", 0)) > 0:
		throw_t = 3.0
		lv.trap_pick = "grenade"
		_look(f.global_position, dt, 0.0)
		lv.set_trap()
	if d > 5.0 and d < 14.0 and sight and throw_t <= 0.0 and int(lv.kit.get("traps", {}).get("hive", 0)) > 0:
		throw_t = 6.0
		lv.trap_pick = "hive"
		_look(f.global_position, 1.0, 0.0)
		lv.set_trap()
	var i: int = lv._index(arm)
	if w.arms.now != i and w.arms.busy <= 0.0:
		w.arms.take(i)
	var reach: float = w.arms.LIST[i]["reach"]
	var off := _look(heart, dt, sin(t * 2.3) * 0.012)
	if d < reach + 0.3 and off < 0.06 and sight and react <= 0.0:
		if w.arms.busy <= 0.0:
			shots += 1
		w.arms.use()
		if w.arms.LIST[i]["kind"] != "auto":
			react = randf_range(0.08, 0.3)
	var st: Dictionary = lv._st
	var keep: bool = st.get("do", "") in ["hold", "fight"] and st.has("at") and Vector2(w.global_position.x, w.global_position.z).distance_to(st["at"]) > float(st.get("r", 25.0)) - 4.0
	if keep:
		_walk(Vector3(st["at"].x, 0, st["at"].y), 5.5, dt, false)
	elif lv.town.era.gate_shut > 0.5:                      # the gate's shut: up on the platform, over the wall
		var top := Vector3(118.6, lv.town.era.deck_y(-409.0) + 0.2, -409.0)
		if w.global_position.distance_to(top) > 4.0:
			w.place(top, w.rotation.y)
		w.drive = Vector3.ZERO
	elif f.has_meta("perch") and not sight:                # up on a roof: to where I can see him from
		if van_for != f.id or van_t < t:
			van_for = f.id
			van_t = t + 6.0
			van = lv.vantage(f.global_position, w.global_position, minf(reach * 0.9, 60.0))
		_walk(van if van != Vector3.INF else f.global_position, 5.0, dt, false)
	elif not sight or d > (minf(reach * 0.8, 40.0) if not f.has_meta("perch") else reach * 0.95):
		_walk(f.global_position, 5.0, dt, false)
	else:
		if randf() < dt * 0.5:
			side = -side
		w.drive = w.global_basis.x * side * 1.3


func _walk(to: Vector3, speed: float, dt: float, face := true) -> void:
	path_t -= dt
	if path_t <= 0.0:
		path_t = 1.0
		path = lv.paths.find(w.global_position, to)
		pi_ = 0
	var aim := to
	while pi_ < path.size():
		if _flat(path[pi_]) < (1.4 if lv.paths.CELL > 1.0 else 0.55) and pi_ + 1 < path.size():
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
				var who_ := _foe()
				if who_:
					print("        after %s %d at %s%s, sight %s, open %s, hp %d, %s" % [who_.kind, who_.id, who_.global_position.snappedf(0.1), " on a roof" if who_.has_meta("perch") else "", lv.sees(w.cam.global_position, who_.heart()), lv.paths.open(who_.global_position), int(who_.hp), w.arms.LIST[w.arms.now]["id"]])
				for i in w.get_slide_collision_count():
					var h: KinematicCollision3D = w.get_slide_collision(i)
					print("        against %s facing %s at %s, aiming at %s, drive %s" % [h.get_collider().get_path(), h.get_normal(), h.get_position() - w.global_position, aim, w.drive])
			w.place(lv.paths.place(lv.paths.nearest(w.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))) + Vector3.UP * 0.3, w.rotation.y)
		stuck_at = w.global_position
		stuck_t = 0.0
