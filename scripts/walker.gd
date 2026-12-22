extends CharacterBody3D
## You, on foot, on a horse, on a wagon or in a car. W A S D, Shift to run, Space to jump, F to fly about and look.

const Arms := preload("res://scripts/arms.gd")

var town: Node3D
var arms: Arms
var cam := Camera3D.new()
var flying := false
var frozen := false
var drive := Vector3.INF         # a test's own player walks with this instead of the keys
var lying := false
var _pitch := 0.0
var _bob := 0.0
var _shake := 0.0
## Riding and driving: "" on foot, "horse", "cart" (a wagon with its horse) or "car". look: which one, for the others to see
var ride := ""
var look := 0
var seat: Node3D                 # what you sit on, as you see it
var speed := 0.0                 # forward, when riding or driving
var auto := Vector2.INF          # a test's steering (x) and throttle (y) instead of the keys
var _shape: CollisionShape3D
var _foot: Shape3D
const RIDES := {                  # top speed, with Shift, how quick to pick up, where your eyes are, the shape that bumps into things
	"horse": {"top": 7.0, "fast": 11.5, "pick": 4.0, "eye": Vector3(0, 2.14, 0.28), "box": Vector3(0.9, 1.9, 2.3), "mid": Vector3(0, 0.95, -0.05)},
	"cart": {"top": 5.5, "fast": 7.5, "pick": 2.2, "eye": Vector3(0, 2.25, 1.35), "box": Vector3(2.0, 1.8, 5.6), "mid": Vector3(0, 0.9, 1.3)},
	"car": {"top": 15.0, "fast": 24.0, "pick": 6.0, "eye": Vector3(-0.36, 1.2, 0.12), "box": Vector3(1.8, 1.25, 4.2), "mid": Vector3(0, 0.625, 0)},
}


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
	_shape = cs
	_foot = cap
	cam.position.y = 1.66
	cam.fov = Settings.fov
	cam.far = 3500.0
	cam.near = 0.06
	add_child(cam)
	cam.current = true
	arms = Arms.new()
	arms.town = town
	arms.cam = cam
	cam.add_child(arms)
	floor_max_angle = deg_to_rad(66)          # (a river bank or a ditch, on hands and knees: everybody else walks up them too, and nobody's left at the bottom)
	floor_snap_length = 0.45
	if Settings.args.has("shots") or Settings.args.has("test"):
		set_process_unhandled_input(false)      # checks and pictures never touch the real mouse
		arms.set_process_unhandled_input(false)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func place(p: Vector3, yaw: float) -> void:
	global_position = p
	velocity = Vector3.ZERO
	rotation.y = yaw
	_pitch = 0.0
	cam.rotation.x = 0.0


func look_from(p: Vector3, yaw: float, pitch: float) -> void:
	frozen = true
	global_position = p - Vector3.UP * cam.position.y
	rotation.y = yaw
	cam.rotation.x = pitch


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and ride in ["cart", "car"]:
		cam.rotation.y = clampf(cam.rotation.y - e.relative.x * Settings.mouse, -1.9, 1.9)          # look round; the wheel steers
		_pitch = clampf(_pitch - e.relative.y * Settings.mouse, -1.2, 1.0)
		cam.rotation.x = _pitch
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= e.relative.x * Settings.mouse
		_pitch = clampf(_pitch - e.relative.y * Settings.mouse, -1.5, 1.5)
		cam.rotation.x = _pitch
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not town.hud.paused():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				town.hud.pause(not town.hud.paused())
			KEY_TAB:
				town.hud.pause(not town.hud.paused())
			KEY_F:
				if town.level != null:
					town.level.interact()
				elif town.rooms and town.rooms.offer() != "":
					town.rooms.use()
				elif ride == "car" or town.street_car() >= 0:
					town.car_door()
				else:
					flying = not flying
			KEY_G:
				if town.level != null:
					town.level.set_trap()
			KEY_T:
				if town.level != null:
					town.level.next_trap()
			KEY_R:
				if town.level != null:
					town.level.eat()
			KEY_H:
				town.hud.toggle_help()
			_:
				if e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9 and town.level != null:
					town.level.number(e.physical_keycode - KEY_0)
				elif e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9:
					town.go_to(e.physical_keycode - KEY_1)


## A blow: the view jerks to one side
func jolt(k: float, side: float) -> void:
	var t := create_tween()
	t.tween_property(cam, "rotation:z", k * side, 0.05)
	t.tween_property(cam, "rotation:z", 0.0, 0.3)


## A shake of the view (borrowed from Fog Apocalypse's player.shake)
func shake(k: float) -> void:
	_shake = minf(1.0, _shake + k)


func _process(dt: float) -> void:
	_shake = maxf(0.0, _shake - dt * 2.5)
	var t := Time.get_ticks_msec() * 0.001
	cam.h_offset = sin(t * 47.0) * 0.06 * _shake * _shake
	cam.v_offset = sin(t * 61.0 + 1.3) * 0.05 * _shake * _shake


func lie_down(on: bool) -> void:
	lying = on
	arms.visible = not on
	arms.firing = false
	velocity = Vector3.ZERO
	var t := create_tween().set_parallel()
	t.tween_property(cam, "position:y", 0.35 if on else 1.66, 0.6)
	t.tween_property(cam, "rotation:z", 0.9 if on else 0.0, 0.6)


func pace() -> float:
	return Vector2(velocity.x, velocity.z).length() if ride == "" else absf(speed)


## Up onto a horse, a wagon's seat, or into a car. model: what you'll see of it
func mount_up(kind: String, which: int, model: Node3D) -> void:
	get_off()
	ride = kind
	look = which
	seat = model
	add_child(model)
	var r: Dictionary = RIDES[kind]
	var b := BoxShape3D.new()
	b.size = r["box"]
	_shape.shape = b
	_shape.position = r["mid"]
	cam.position = r["eye"]
	cam.rotation = Vector3.ZERO
	_pitch = 0.0
	speed = 0.0
	arms.visible = kind != "car"
	flying = false


func get_off() -> void:
	if ride == "":
		return
	ride = ""
	if is_instance_valid(seat):
		seat.queue_free()
	seat = null
	_shape.shape = _foot
	_shape.position = Vector3(0, 0.875, 0)
	cam.position = Vector3(0, 1.66, 0)
	cam.rotation = Vector3(_pitch, 0, 0)
	arms.visible = not lying
	speed = 0.0


func _ride(dt: float, move: Vector3, fast: bool, still: bool) -> void:
	var r: Dictionary = RIDES[ride]
	var throttle := -move.z
	var steer := -move.x
	if auto != Vector2.INF:
		steer = auto.x
		throttle = auto.y
	if still:
		throttle = 0.0
	var top: float = r["fast"] if fast else r["top"]
	var want := throttle * (top if throttle > 0.0 else top * 0.35)
	var rate: float = r["pick"] if absf(want) > absf(speed) else r["pick"] * 2.2
	speed = move_toward(speed, want, rate * dt)
	if ride == "horse":                   # a horse goes where you look; A and D sidestep
		velocity.x = 0.0
		velocity.z = 0.0
		var v := -global_basis.z * speed + global_basis.x * (-steer) * 1.6
		velocity = Vector3(v.x, velocity.y, v.z)
	else:                                 # wheels: turn more the faster you go, up to a point
		var turn := steer * clampf(absf(speed) / 4.0, 0.0, 1.0) * (1.5 if ride == "car" else 0.9) * signf(speed if absf(speed) > 0.1 else 1.0)
		rotation.y += turn * dt
		var v := -global_basis.z * speed
		velocity = Vector3(v.x, velocity.y, v.z)
	velocity.y -= 18.0 * dt
	move_and_slide()
	var ahead := (-global_basis.z).dot(get_real_velocity())          # a wall takes the speed off you
	if absf(ahead) < absf(speed) - 0.5:
		speed = ahead
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	if is_instance_valid(seat) and seat.get("pace") != null:
		seat.pace = absf(speed)
	_bob += absf(speed) * dt * 1.2
	if ride == "horse":
		cam.position.y = 2.14 + absf(sin(_bob * 1.6)) * 0.06 * minf(1.0, absf(speed) / 5.0)
	if town.level != null:
		town.level.ridden(self, dt)
	elif town.has_method("driven"):
		town.driven(self, dt)


func steps() -> float:
	return _bob


const STEP := 0.42                    # as high as you step without thinking about it: kerbs, stairs, the edge of a bridge
var _lag := Vector3.ZERO               # the eyes follow a step a moment later, so it isn't a jolt
var _hit := KinematicCollision3D.new()


## Something low in the way: up onto it, if there's room to stand there. (Without this the smallest kerb, 12 cm, held you like a wall)
func _step_up(way: Vector3) -> void:
	var t := global_transform
	if not test_move(t, way * 0.06) or test_move(t, Vector3.UP * STEP):
		return
	var up := t.translated(Vector3.UP * STEP)
	for far: float in [0.36, 0.55]:       # (at a slant the first isn't over the edge yet)
		if test_move(up, way * far):
			return
		if test_move(up.translated(way * far), Vector3.DOWN * STEP, _hit) and _hit.get_normal().y > 0.7:
			var to := up.origin + way * far + _hit.get_travel()
			if to.y - t.origin.y > 0.03:
				_lag += t.origin - to
				global_position = to
			return


func _physics_process(dt: float) -> void:
	if frozen or lying:
		return
	var still: bool = town.hud.paused()
	var k := func(a: Key, b: Key) -> float: return 0.0 if still else float(Input.is_physical_key_pressed(b)) - float(Input.is_physical_key_pressed(a))
	var move := Vector3(clampf(k.call(KEY_A, KEY_D) + k.call(KEY_LEFT, KEY_RIGHT), -1.0, 1.0), 0, clampf(k.call(KEY_W, KEY_S) + k.call(KEY_UP, KEY_DOWN), -1.0, 1.0))          # (W A S D, or the arrows)
	var fast: bool = Input.is_physical_key_pressed(KEY_SHIFT) and (town.level == null or not town.level.weary())
	if ride != "":
		_ride(dt, move, fast, still)
		return
	if flying:
		var dir: Vector3 = cam.global_basis * move + Vector3.UP * k.call(KEY_C, KEY_SPACE)
		global_position += dir.limit_length() * dt * (90.0 if fast else 22.0)
		velocity = Vector3.ZERO
		return
	var want: Vector3 = (global_basis * move).limit_length() * ((6.4 if fast else 2.9) if town.level == null or not town.level.blocking else 1.9)
	if drive != Vector3.INF:
		want = drive
	var grip := 12.0 if is_on_floor() else 2.5
	velocity.x = lerpf(velocity.x, want.x, minf(1.0, grip * dt))
	velocity.z = lerpf(velocity.z, want.z, minf(1.0, grip * dt))
	velocity.y -= 18.0 * dt
	if is_on_floor() and Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = 5.6
	elif is_on_floor() and want.length() > 0.3:
		_step_up(want.normalized())
	move_and_slide()
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	var was := int(_bob / PI)
	_bob += pace() * dt * 1.9
	if int(_bob / PI) != was and is_on_floor():
		Sfx.at(town.underfoot(), global_position)
	_lag = _lag.lerp(Vector3.ZERO, minf(1.0, 11.0 * dt))
	cam.position = Vector3(0, 1.66 + sin(_bob * 2.0) * 0.022 * minf(1.0, pace() / 3.0), 0) + global_basis.inverse() * _lag
