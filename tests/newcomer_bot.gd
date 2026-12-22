extends Node
## See newcomer.gd
var town: Node3D
var lv: Node
var w: CharacterBody3D
var held := {}
var t := 0.0
var goal := ""
var goal_t := 0.0
var stage := -1
var lost := 0.0                      # how long there's been nothing to go by
var path := PackedVector3Array()
var pi_ := 0
var path_t := 0.0
var f_t := 0.0
var r_t := 0.0
var tab_t := 60.0
var stuck_t := 0.0
var stuck_at := Vector3.ZERO
var shopped := {}
var downs := 0
var was_down := false
var way := 1.0
var no_t := 0.0
var found := 0
var walked := 0.0
var foe_was: Node3D = null
var foe_hp := 0.0
var foe_t := 0.0
var leave := 0.0


func key(k: int, down: bool) -> void:
	if bool(held.get(k, false)) == down:
		return
	held[k] = down
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func tap(k: int) -> void:
	key(k, true)
	await get_tree().create_timer(0.08, true, false, true).timeout
	key(k, false)
	await get_tree().create_timer(0.08, true, false, true).timeout


func say(s: String) -> void:
	print("%5d s  %s" % [int(t), s])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_physics_process(false)
	await get_tree().create_timer(1.0).timeout
	var menu: Control = get_tree().current_scene
	await tap(KEY_ENTER)                                   # "I understand"
	for i in menu.LEVELS.size():
		if menu.LEVELS[i][2] == Settings.arg("play", "1241"):
			menu._which.select(i)
			menu._which.item_selected.emit(i)
	for b: Button in menu.find_children("*", "Button", true, false):
		if b.text == "Play":
			b.pressed.emit()
			break
	while not (get_tree().current_scene and "level" in get_tree().current_scene and get_tree().current_scene.level):
		await get_tree().create_timer(0.1).timeout
	_in_town()


func _in_town() -> void:
	town = get_tree().current_scene
	lv = town.level
	w = town.walker
	lv.paths.finish()
	print("PLAYING ", lv.NAME)
	set_physics_process(true)


func _look(at: Vector3) -> void:
	var d: Vector3 = at - w.cam.global_position
	w.rotation.y = lerp_angle(w.rotation.y, atan2(-d.x, -d.z), 0.25)
	if w.ride in ["", "horse"]:
		w.cam.rotation.x = clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2)
		w._pitch = w.cam.rotation.x


func _walk(to: Vector3, near: float, dt: float) -> bool:
	var p := w.global_position
	if Vector2(to.x - p.x, to.z - p.z).length() < near:
		key(KEY_W, false)
		return true
	path_t -= dt
	if path_t <= 0.0:
		path_t = 1.0
		path = lv.paths.find(p, to)
		pi_ = 0
	var aim := to
	while pi_ < path.size():
		if Vector2(path[pi_].x - p.x, path[pi_].z - p.z).length() < 1.3:
			pi_ += 1
			continue
		aim = path[pi_]
		break
	var d := Vector3(aim.x - p.x, 0, aim.z - p.z)
	w.rotation.y = lerp_angle(w.rotation.y, atan2(-d.x, -d.z), 0.3)
	w.cam.rotation.x = 0.0
	key(KEY_W, true)
	key(KEY_SHIFT, to.distance_to(p) > 14.0)
	if t - walked > 0.1:                                   # (stood still on purpose in between: shopping, fighting)
		stuck_t = 0.0
		stuck_at = p
	walked = t
	stuck_t += dt
	if stuck_t > 3.0:
		if stuck_at.distance_to(p) < 0.6 and not lv.down:
			var by := PackedStringArray()
			for i in w.get_slide_collision_count():
				var c := w.get_slide_collision(i)
				if c.get_normal().y < 0.7:
					by.append("%s at %s, facing %s" % [c.get_collider().name if c.get_collider() else "?", c.get_position().snappedf(0.1), c.get_normal().snappedf(0.1)])
			say("     bumping into: %s; next step of the way %s, %d of %d; velocity %s, frozen %s, lying %s, ride %s, W %s, drive %s, paused %s %s, moves %s, blocking %s, down %s" % ["; ".join(by) if by.size() > 0 else "nothing", str(path[pi_].snappedf(0.1)) if pi_ < path.size() else "-", pi_, path.size(), str(w.velocity.snappedf(0.1)), w.frozen, w.lying, w.ride, Input.is_physical_key_pressed(KEY_W), w.drive, town.hud.paused(), get_tree().paused, w.is_physics_processing(), lv.blocking, lv.down])
			say("STUCK at %.1f, %.1f (%.1f high) going to %.1f, %.1f" % [p.x, p.z, p.y, to.x, to.z])
			key(KEY_SPACE, true)
			key(KEY_A if way > 0.0 else KEY_D, true)
			way = -way
			get_tree().create_timer(0.7).timeout.connect(func() -> void:
				key(KEY_SPACE, false)
				key(KEY_A, false)
				key(KEY_D, false))
			path_t = 0.0
		stuck_at = p
		stuck_t = 0.0
	return false


func _enemy(far: float) -> Node3D:
	var best: Node3D = null
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if not is_instance_valid(f) or f.down or f.d["side"] != 1:
			continue
		var d: float = f.global_position.distance_to(w.global_position)
		if d < far and not f.has_meta("calm") and f.kind != "fieldgun" and (d < 3.0 or lv.sees(w.cam.global_position, f.global_position + Vector3.UP * 1.3)):
			far = d
			best = f
	return best


func _physics_process(dt: float) -> void:
	if not is_instance_valid(town) or town != get_tree().current_scene:          # on to the next phase
		set_physics_process(false)
		await get_tree().create_timer(1.0).timeout
		while not (get_tree().current_scene and "level" in get_tree().current_scene and get_tree().current_scene.level):
			await get_tree().create_timer(0.1).timeout
		_in_town()
		return
	t += dt
	if Settings.has_arg("chatty") and fmod(t, 5.0) < dt:
		say("     at %.0f, %.0f, hp %d, %s %s, targets %s, prompt %s" % [w.global_position.x, w.global_position.z, lv.hp, w.arms.LIST[w.arms.now]["id"], w.ride, str(lv.screen.targets()).left(90), town.hud._prompt_text])
	if t > float(Settings.arg("secs", "900")):
		print("ENOUGH: %s, stage %d, down %d times, at \"%s\"" % [lv.NAME, stage, downs, goal])
		print("     found %d things to eat, %d gold, loyalty %d" % [found, town.gold, int(Profile.data["loyalty"])])
		get_tree().quit()
		return
	if get_tree().paused:
		return
	if lv.cut.playing:
		f_t -= dt
		if f_t <= 0.0:
			f_t = 1.5
			tap(KEY_SPACE)
		return
	var v: Dictionary = lv.view
	if int(v["stage"]) != stage:
		stage = int(v["stage"])
		say("--- stage %d: %s" % [stage, lv.STAGES[stage]])
	if str(v["goal"]) != goal:
		if goal != "" and t - goal_t > 150.0:
			say("SLOW: %d s on \"%s\"" % [int(t - goal_t), goal])
		goal = str(v["goal"])
		goal_t = t
		say("goal: %s   | %s" % [goal, v["note"]])
	if v["party"]:
		say("WON %s, down %d times" % [lv.NAME, downs])
		print("FINISHED ", lv.NAME, ", found ", found, " things to eat, ", town.gold, " gold, loyalty ", Profile.data["loyalty"])
		get_tree().quit()
		return
	if lv.down and not was_down:
		downs += 1
		say("down")
	was_down = lv.down
	if lv.down:
		return
	if w.boxed > 1.0 and f_t < 0.0:                         # shut in: F, as the screen says
		say("SHUT IN at %.1f, %.1f" % [w.global_position.x, w.global_position.z])
		f_t = 1.5
		tap(KEY_F)
		return
	tab_t -= dt
	f_t -= dt
	r_t -= dt
	if tab_t < 0.0:                                        # reads the mission page now and then
		tab_t = 120.0
		key(KEY_W, false)
		await tap(KEY_TAB)
		if not town.hud.paused():
			say("TAB didn't open the mission")
		await get_tree().create_timer(0.3, true, false, true).timeout
		await tap(KEY_TAB)
		if town.hud.paused():
			say("TAB didn't close it")
		return
	if (lv.hp < 55.0 or lv.hunger < 25.0) and r_t < 0.0 and lv._has_food():
		r_t = 2.0
		tap(KEY_R)
	if lv.shop != "":                                      # buys what it can afford, dearest first, then leaves
		var id: String = lv.shop
		var goods: Array = lv.SHOPS[id]["goods"]
		if not shopped.has(id):
			shopped[id] = true
			var had: int = town.gold
			for i in range(goods.size(), 0, -1):
				await tap(KEY_0 + i)
			say("shop %s: %d gold spent" % [id, had - town.gold])
		await tap(KEY_F)
		f_t = 1.5
		return
	if goal.begins_with("Answer her") and f_t < 0.0:
		f_t = 3.0
		tap(KEY_1 + randi() % 3)
	var arms: Node3D = w.arms
	var gun: bool = arms.LIST[arms.now]["kind"] in ["bolt", "shot", "auto"]
	var foe := _enemy(28.0 if gun and arms.visible else 7.0) if w.ride in ["", "horse"] else null
	if foe and foe == foe_was and foe.hp >= foe_hp - 0.1:          # shooting at somebody it can't hit: leaves them be for a while
		foe_t += dt
		if foe_t > 14.0:
			say("NO USE: %s at %.0f, %.0f, %.0f m away, hp %d, me at %.0f, %.0f with %s, %d shots" % [foe.kind, foe.global_position.x, foe.global_position.z, foe.global_position.distance_to(w.global_position), foe.hp, w.global_position.x, w.global_position.z, arms.LIST[arms.now]["id"], lv.bolts])
			leave = 12.0
			foe_t = 0.0
	else:
		foe_t = 0.0
	foe_was = foe
	foe_hp = foe.hp if foe else 0.0
	leave -= dt
	if leave > 0.0:
		foe = null
	arms.aim_wish = foe != null and gun and foe.global_position.distance_to(w.global_position) > 9.0 and lv.can_fight()          # (far off: down the sights)
	if foe and lv.can_fight():
		lost = 0.0
		_look(foe.heart() if foe.has_method("heart") else foe.global_position + Vector3.UP)
		var d: float = foe.global_position.distance_to(w.global_position)
		key(KEY_SHIFT, false)
		key(KEY_W, d > (float(arms.LIST[arms.now].get("reach", 2.0)) * 0.8 if not gun else 24.0))
		if not gun and d > 3.0:
			_walk(foe.global_position, 1.4, dt)
		if arms.busy <= 0.0 and (gun or d < 2.6):
			arms.use()
		return
	var o: Array = lv.offer()
	no_t = no_t + dt if o.size() > 0 and town.hud._prompt_text == "" and lv.shop == "" else 0.0
	if no_t > 0.6:
		say("NO PROMPT for " + str(o))
		no_t = -99.0
	var wants: bool = "horse" in goal.to_lower() or "ride" in goal.to_lower() or "drive" in goal.to_lower() or "mount" in goal.to_lower() or "wagon" in goal.to_lower() or "saddle" in goal.to_lower()
	if o.size() > 0 and f_t <= 0.0 and not (str(o[0]) == "getoff" and wants) and not (str(o[0]).begins_with("mount:") and not wants) and not (str(o[0]).begins_with("shop:") and shopped.has(str(o[0]).substr(5))):
		f_t = 1.2
		if str(o[0]).begins_with("find:"):
			found += 1
		tap(KEY_F)
	var best: Array = []
	for m: Array in lv.screen.targets():
		if best.is_empty() or w.global_position.distance_to(m[0]) < w.global_position.distance_to(best[0]):
			best = m
	for q: Array in lv.view.get("found", []):              # something to eat close by (the pale dots on the small map)
		var at := Vector3(q[2], w.global_position.y, q[3])
		if at.distance_to(w.global_position) < 16.0 and int(lv.kit["food"].get(q[1], 0)) < 3 and lv.paths.joined(at, w.global_position):
			best = [Vector3(q[2], town.floor_at(q[2], q[3]), q[3]), "", Color.WHITE, true]
	if best.is_empty():
		key(KEY_W, false)
		lost += dt
		if lost > 25.0:
			say("LOST: nothing to go by for 25 s, the screen says \"%s\" | \"%s\"" % [goal, v["note"]])
			lost = -60.0
			var who := PackedStringArray()
			for id: int in lv.fighters:
				var f: Node3D = lv.fighters[id]
				if is_instance_valid(f) and not f.down and f.d["side"] == 1:
					who.append("%s %.0f m%s%s%s" % [f.kind, f.global_position.distance_to(w.global_position), " calm" if f.has_meta("calm") else "", " hunts" if f.hunt else "", " in sight" if lv.paths.clear(w.global_position, f.global_position) else ""])
			say("     I'm at %.0f, %.0f; left: %s" % [w.global_position.x, w.global_position.z, ", ".join(who.slice(0, 8))])
		return
	lost = maxf(0.0, lost)
	_walk(best[0], 0.9, dt)
