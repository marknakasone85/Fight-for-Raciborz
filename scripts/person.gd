extends Node3D
## Somebody you can see: a townsperson in a long coat, who walks, holds a weapon and swings it. Used for friends.

const Arms := preload("res://scripts/arms.gd")
const COATS := [Color(0.23, 0.27, 0.36), Color(0.40, 0.16, 0.14), Color(0.24, 0.32, 0.20), Color(0.42, 0.33, 0.20)]

## Who a friend is in each story; anywhere else, somebody of today
const AGES := {"1920": "legion", "1921": "insurgent", "1943": "partisan", "1945": "partisan", "1981": "striker", "1983": "striker", "grom": "operator", "fall": "trooper", "allotment": "trooper", "pocket": "trooper", "teams": "trooper"}

var town: Node3D
var folk: Node3D                 # in 1241: somebody of that time
var riding := 0                   # as together.riding_code()
var _car: Node3D
var goal := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var pace := 0.0
var arm := -1
var _legs: Array[Node3D] = []
var _right := Node3D.new()
var _left := Node3D.new()
var _head := Node3D.new()
var _held: Node3D
var _step := 0.0
var _label := Label3D.new()


func setup(nm: String, i: int) -> void:
	if town and town.old_book != "":            # (1241 and 1648: dressed for their age)
		folk = load("res://scripts/folk.gd").new()
		folk.setup("player", i)
		add_child(folk)
		_name_tag(nm)
		return
	if town:                                    # and in every other age too: a face, hands, the clothes of the time, and they lie down when they're down
		folk = load("res://scripts/folk.gd").new()
		folk.setup(AGES.get(town.level_name, "today"), 3 + i * 7)
		add_child(folk)
		_name_tag(nm)
		return
	var coat := _m(COATS[posmod(i, COATS.size())], 0.95)
	var skin := _m(Color(0.76, 0.56, 0.45), 0.7)
	var dark := _m(Color(0.10, 0.08, 0.07), 0.9)
	var trousers := _m(Color(0.17, 0.155, 0.14), 0.95)
	var belt := _m(Color(0.28, 0.17, 0.09), 0.7)
	for s in [1.0, -1.0]:
		var l := Node3D.new()
		l.position = Vector3(0.10 * s, 0.86, 0)
		add_child(l)
		_legs.append(l)
		_cyl(l, 0.062, 0.095, 0.80, Vector3(0, -0.40, 0), trousers)
		_cyl(l, 0.070, 0.078, 0.34, Vector3(0, -0.62, 0), dark)
		var boot := _ball(l, 0.075, Vector3(0, -0.81, -0.045), dark)
		boot.scale = Vector3(0.9, 0.7, 1.75)
	_cyl(self, 0.27, 0.185, 0.52, Vector3(0, 0.78, 0), coat)            # the skirt of the coat
	_cyl(self, 0.185, 0.215, 0.50, Vector3(0, 1.24, 0), coat)
	_cyl(self, 0.196, 0.196, 0.055, Vector3(0, 1.01, 0), belt)
	var sh := _ball(self, 0.215, Vector3(0, 1.45, 0), coat)
	sh.scale = Vector3(1.08, 0.42, 0.78)
	for h in [[_right, 0.235], [_left, -0.235]]:
		h[0].position = Vector3(h[1], 1.43, 0)
		add_child(h[0])
		_cyl(h[0], 0.050, 0.068, 0.60, Vector3(0, -0.29, 0), coat)
		_ball(h[0], 0.050, Vector3(0, -0.62, 0), skin)
	_head.position = Vector3(0, 1.62, 0)
	add_child(_head)
	_cyl(_head, 0.060, 0.055, 0.12, Vector3(0, -0.07, 0), skin)
	var f := _ball(_head, 0.115, Vector3(0, 0.07, 0), skin)
	f.scale = Vector3(0.92, 1.16, 1.0)
	_ball(_head, 0.022, Vector3(0, 0.055, -0.118), skin)
	for x in [0.040, -0.040]:
		_ball(_head, 0.0135, Vector3(x, 0.092, -0.100), dark)
	_cyl(_head, 0.140, 0.128, 0.085, Vector3(0, 0.180, 0.008), dark)     # a fur cap
	_ball(_head, 0.118, Vector3(0, 0.205, 0.008), coat).scale = Vector3(1, 0.62, 1)
	_name_tag(nm)


## In a team fight: a bib of the team's colour over the coat, and the name in it too (0 the Whites, 1 the Reds)
func side(t: int) -> void:
	var c := Color(0.95, 0.95, 0.93) if t == 0 else Color(0.84, 0.08, 0.14)
	_label.modulate = c if t == 0 else Color(1.0, 0.42, 0.40)
	_label.outline_modulate = Color(0.03, 0.03, 0.04)
	var bib := _cyl(folk._body if folk else self, 0.225, 0.262, 0.44, Vector3(0, 1.22, 0), _m(c, 0.9))
	bib.scale = Vector3(1.0, 1.0, 0.80)


func _name_tag(nm: String) -> void:
	_label.text = nm
	_label.position.y = 2.15
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 40
	_label.pixel_size = 0.005
	_label.outline_size = 10
	_label.no_depth_test = true
	add_child(_label)


func _m(c: Color, r: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = r
	return m


func _cyl(to: Node3D, low: float, high: float, tall: float, at: Vector3, m: Material) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = low
	c.top_radius = high
	c.height = tall
	c.radial_segments = 16
	return _put(to, c, at, m)


func _ball(to: Node3D, r: float, at: Vector3, m: Material) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return _put(to, s, at, m)


func _put(to: Node3D, mesh: Mesh, at: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.material_override = m
	to.add_child(mi)
	return mi


func hold(i: int) -> void:
	if i == arm or i < 0 or i >= Arms.LIST.size():
		return
	arm = i
	if folk:
		folk.hold(Arms.LIST[i]["id"])
		return
	if _held:
		_held.queue_free()
	_held = Arms.held(Arms.LIST[i]["id"])
	_held.position = Vector3(0, -0.62, 0)
	_held.rotation.x = -PI / 2
	_right.add_child(_held)


## What you see when they use it
func use(i: int) -> void:
	hold(i)
	if folk:
		var k: String = Arms.LIST[arm]["kind"]
		folk.strike("bow" if k == "bolt" else k)
		if town.level:
			town.level.sound(Arms.bang(Arms.LIST[arm]), global_position + Vector3.UP)
		if k in ["shot", "auto"]:
			_shot(Arms.LIST[arm])
		return
	var t := create_tween()
	if Arms.LIST[arm]["kind"] in ["cut", "stab"]:
		t.tween_property(_right, "rotation", Vector3(2.5, 0, 0.3), 0.14)
		t.tween_property(_right, "rotation", Vector3(0.5, 0, -0.5), 0.12)
	else:
		t.tween_property(_right, "rotation:x", 1.75, 0.04)
	t.tween_interval(0.12)


## A friend's shot: the flash, and the bullet as far as whatever's in the way (who it hit, the host knows)
func _shot(w: Dictionary) -> void:
	if town.fx == null or not folk.visible:
		return
	var way := (Basis.from_euler(Vector3(pitch, yaw, 0)) * Vector3.FORWARD).normalized()
	var from: Vector3 = folk.tip()
	if from == Vector3.INF:
		from = global_position + Vector3.UP * 1.47 + way * 0.9
	var on := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + way * 160.0, 5))
	var o: Object = on.get("collider")
	preload("res://scripts/shot.gd").fire(town, from, on.get("position", from + way * 160.0), {"hit": not on.is_empty(), "normal": on.get("normal", Vector3.UP), "body": o != null and o.has_method("hit"), "flash": 0.6, "rocket": true} if w.has("blast") else {"hit": not on.is_empty(), "normal": on.get("normal", Vector3.UP), "body": o != null and o.has_method("hit"), "flash": 0.42 if w["kind"] == "auto" else 0.6})
	if w["id"] in ["musket", "charleville", "pistol"] and town.level:
		town.level.puff(from + way * 0.6, Color(0.88, 0.88, 0.86), 16)


## On foot, on a horse, on a wagon, in a car
func ride(code: int) -> void:
	if code == riding:
		return
	riding = code
	if _car:
		_car.queue_free()
		_car = null
	var body: Node3D = folk if folk else self
	if folk:
		folk.unmount()
		var w := folk.get_node_or_null("Wagon")
		if w:
			w.queue_free()
	for c in get_children():
		if c is MeshInstance3D and c != _car:
			c.visible = code < 3000
	if code >= 1000 and code < 2000 and folk:
		folk.mount()
	elif code == 2000 and folk:
		folk.only_horse()
		folk._body.visible = true
		folk.add_wagon(Color(0.66, 0.56, 0.36))
		folk._body.position = Vector3(0, 0.95, 1.35)            # on the wagon's seat
	elif code >= 3000:
		var s: Node = town.get_node_or_null("Street") if town else null
		if s and code - 3000 < s.parked.size():
			_car = s.car_model(code - 3000, false)
			add_child(_car)
		if folk:
			folk.visible = false
		_label.position.y = 2.4
		return
	if folk:
		folk.visible = true
	body.visible = true
	_label.position.y = 2.15 if code == 0 else 3.0


## Down, or up again
func lie(on: bool) -> void:
	if folk and on != (folk.state == "down"):
		if on:
			folk.fall(global_basis.z)
		else:
			folk.state = ""
			folk._body.rotation = Vector3.ZERO
			folk._body.position = Vector3.ZERO


func _process(dt: float) -> void:
	if position.distance_to(goal) > 8.0:
		position = goal
	position = position.lerp(goal, minf(1.0, dt * 12.0))
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, dt * 14.0))
	if folk:
		folk.pace = pace
		folk.aim = clampf(pitch, -0.7, 0.7)
		return
	if riding >= 3000:
		return
	_head.rotation.x = clampf(pitch, -0.7, 0.7)
	_step += pace * dt * 1.9
	var a := sin(_step) * clampf(pace / 5.0, 0.0, 1.0) * 0.75
	_legs[0].rotation.x = a
	_legs[1].rotation.x = -a
	_left.rotation.x = lerpf(_left.rotation.x, 1.15 if arm in [1, 3, 4, 6, 7] else a * 0.8, minf(1.0, dt * 10.0))
	_left.rotation.z = lerpf(_left.rotation.z, 0.55 if arm in [1, 3, 4, 6, 7] else 0.0, minf(1.0, dt * 10.0))
	_right.rotation = _right.rotation.lerp(Vector3(1.35 + clampf(pitch, -0.6, 0.6), 0, 0), minf(1.0, dt * 6.0))
