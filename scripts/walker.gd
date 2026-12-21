extends CharacterBody3D
## You, on foot. W A S D, Shift to run, Space to jump, F to fly about and look.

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


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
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
	floor_max_angle = deg_to_rad(50)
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
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= e.relative.x * Settings.mouse
		_pitch = clampf(_pitch - e.relative.y * Settings.mouse, -1.5, 1.5)
		cam.rotation.x = _pitch
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not town.hud.paused():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				town.hud.pause(not town.hud.paused())
			KEY_F:
				if town.level != null:
					town.level.interact()
				else:
					flying = not flying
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
	return Vector2(velocity.x, velocity.z).length()


func steps() -> float:
	return _bob


func _physics_process(dt: float) -> void:
	if frozen or lying:
		return
	var still: bool = town.hud.paused()
	var k := func(a: Key, b: Key) -> float: return 0.0 if still else float(Input.is_physical_key_pressed(b)) - float(Input.is_physical_key_pressed(a))
	var move := Vector3(k.call(KEY_A, KEY_D), 0, k.call(KEY_W, KEY_S))
	var fast := Input.is_physical_key_pressed(KEY_SHIFT)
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
	move_and_slide()
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	var was := int(_bob / PI)
	_bob += pace() * dt * 1.9
	if town.level != null and int(_bob / PI) != was and is_on_floor():
		town.level.sound("step", global_position)
	cam.position.y = 1.66 + sin(_bob * 2.0) * 0.022 * minf(1.0, pace() / 3.0)
