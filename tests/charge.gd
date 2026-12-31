extends Node
## A scene set up for the camera (--test=charge, filmed with tests/movie.sh --run=charge): so many of theirs in front of you, so many of ours beside you, and you among them, fighting.
##   --level=1683 --stage=1 --at=-4,48 --turn=0 --arm=kopia [--ride=horse] --foes=akinji:12,janissary:6 --ours=hussar:10 --far=55 [--go=1] [--shoot=0.8] [--hour=dusk] [--view=eyes|front|side|high] [--wait=1.5]
## In a window by itself: six pictures, shots/charge_<n>.jpg
var town: Node3D
var lv: Node
var w: CharacterBody3D
var foes: Array[Node3D] = []
var ours: Array[Node3D] = []
var t := 0.0
var on := false
var next_shot := 0.6
var fwd := Vector3.FORWARD
var side := Vector3.RIGHT
var home := Vector3.ZERO
var cam: Camera3D


func _ready() -> void:
	seed(int(Settings.arg("seed", "3")))
	lv = town.level
	if not Settings.has_arg("hud"):
		town.hud.visible = false
		lv.screen.visible = false
	w = town.walker
	lv.god = true
	await get_tree().create_timer(0.4).timeout
	if Settings.arg("hour") != "" and town.era != null:
		town.era.set_hour(Settings.arg("hour"))
	for id: int in lv.fighters.keys():
		lv.drop(id)
	var at := Settings.arg("at", "-4,48").split(",")
	w.place(Vector3(float(at[0]), town.floor_at(float(at[0]), float(at[1])) + 0.1, float(at[1])), deg_to_rad(float(Settings.arg("turn", "0"))))
	await get_tree().physics_frame
	home = w.global_position
	fwd = -w.global_basis.z
	side = w.global_basis.x
	if Settings.arg("ride") == "horse":
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup("man", 5)
		f.only_horse()
		w.mount_up("horse", 5, f)
	for i in w.arms.LIST.size():
		if w.arms.LIST[i]["id"] == Settings.arg("arm", "szabla"):
			if not w.arms.owned.has(i):
				w.arms.owned.append(i)
			w.arms.take(i)
	var far := float(Settings.arg("far", "40"))
	_line(foes, Settings.arg("foes"), far, 2.1, true)
	_line(ours, Settings.arg("ours"), 0.0, 2.9, false)
	if Settings.arg("view", "eyes") != "eyes":
		cam = Camera3D.new()
		cam.fov = 60.0
		cam.far = 2500.0
		add_child(cam)
		cam.current = true
		w.visible = false
	for f: Node3D in foes + ours:
		f.set_physics_process(false)
	await get_tree().create_timer(float(Settings.arg("wait", "1.2"))).timeout
	for f: Node3D in foes + ours:
		f.set_physics_process(true)
	on = true
	if Settings.arg("run") == "":
		for i in 6:
			await get_tree().create_timer(1.4).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/%s_%d.jpg" % [Settings.arg("out", "charge"), i], 0.88)
		print("RESULT %d of theirs still up, %d of ours" % [foes.filter(func(f: Node3D) -> bool: return is_instance_valid(f) and not f.down).size(), ours.filter(func(f: Node3D) -> bool: return is_instance_valid(f) and not f.down).size()])
		get_tree().quit()


func _line(l: Array[Node3D], what: String, far: float, gap: float, theirs: bool) -> void:
	var kinds: Array[String] = []
	for q: String in what.split(",", false):
		for i in int(q.get_slice(":", 1)):
			kinds.append(q.get_slice(":", 0))
	if theirs:
		kinds.shuffle()
	var wide := 9
	for i in kinds.size():
		var row := i / wide
		var n := mini(wide, kinds.size() - row * wide)
		var s := (i % wide - (n - 1) * 0.5) * gap
		if not theirs:                                     # (room for you in the middle)
			s += gap * 0.5 * (1.0 if s >= 0.0 else -1.0)
		var p := home + side * (s + randf_range(-0.3, 0.3)) + fwd * (far + row * 3.0 * (1.0 if theirs else -1.0) + (randf_range(-0.8, 0.8) if theirs else randf_range(-1.5, 1.8)))
		var f: Node3D = lv._spawn(kinds[i], Vector2(p.x, p.z), 0.1)
		f.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
		f.yaw = atan2(fwd.x, fwd.z) if theirs else atan2(-fwd.x, -fwd.z)
		f.rotation.y = f.yaw
		if theirs:
			f.hunt = true
			f.d = f.d.duplicate()
			f.d["armour"] = 1.0 if not kinds[i] in ["tank", "robot", "armcar", "scout"] else f.d.get("armour", 1.0)
		else:
			f.post = home + fwd * (far + 25.0) + side * s
			f.set_meta("squad", -1)
		l.append(f)


func _nearest() -> Node3D:
	var best: Node3D = null
	var d := 1e9
	for f in foes:
		if is_instance_valid(f) and not f.down:
			var v: Vector3 = f.global_position - w.global_position
			var k := v.length() * (1.0 if v.normalized().dot(-w.global_basis.z) > 0.6 else 3.0)
			if k < d:
				d = k
				best = f
	return best


func _process(dt: float) -> void:
	t += dt
	if not Settings.has_arg("hud"):
		town.hud.visible = false
		lv.screen.visible = false
	if cam:
		_shoot_from()
		return
	if not on:
		return
	var go := float(Settings.arg("go", "0"))
	var foe := _nearest()
	if foe == null:
		w.auto = Vector2(0, go) if w.ride != "" else Vector2.INF
		return
	var to: Vector3 = foe.heart() - w.cam.global_position if foe.has_method("heart") else foe.global_position + Vector3.UP * 1.2 - w.cam.global_position
	w.rotation.y = lerp_angle(w.rotation.y, atan2(-to.x, -to.z), minf(1.0, dt * (2.2 if w.ride != "" else 5.0)))
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	w._pitch = lerpf(w._pitch, pitch, minf(1.0, dt * 6.0))
	w.cam.rotation.x = w._pitch
	if w.ride != "":
		w.auto = Vector2(0, go)
	elif go > 0.0 and to.length() > 2.0:
		w.drive = Vector3(to.x, 0, to.z).normalized() * 5.2 * go
	else:
		w.drive = Vector3.ZERO
	next_shot -= dt
	var blade: bool = w.arms.LIST[w.arms.now]["kind"] in ["cut", "stab"]
	w.arms.aim_wish = Settings.has_arg("sights")
	if next_shot < 0.0 and w.arms.busy <= 0.0 and (not blade or to.length() < 3.6 + (2.0 if w.ride != "" else 0.0)):
		w.arms.use()
		next_shot = float(Settings.arg("shoot", "0.5"))


## From outside: "front": low, ahead of them, going back as they come; "side": along with them; "high": over the field
func _shoot_from() -> void:
	var mid := Vector3.ZERO
	var n := 0
	for f in ours:
		if is_instance_valid(f) and not f.down:
			mid += f.global_position
			n += 1
	if n == 0:
		return
	mid /= n
	match Settings.arg("view"):
		"front":
			var p := mid + fwd * 9.5 + side * (2.2 * sin(t * 0.3))
			cam.global_position = Vector3(p.x, town.floor_at(p.x, p.z) + 0.85, p.z)
			cam.look_at(mid + Vector3.UP * 1.75)
		"side":
			var p := mid + side * 11.0 + fwd * 3.0
			cam.global_position = Vector3(p.x, town.floor_at(p.x, p.z) + 1.5, p.z)
			cam.look_at(mid + fwd * 1.5 + Vector3.UP * 1.4)
		_:
			var p := home + fwd * 14.0 + side * (24.0 - t * 0.7)
			cam.global_position = Vector3(p.x, town.floor_at(p.x, p.z) + 8.5 - t * 0.2, p.z)
			cam.look_at(home + fwd * 26.0 + Vector3.UP)
