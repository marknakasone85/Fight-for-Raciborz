extends Node3D
## Bruno, the Freikorps' armoured train of 1921 (asked, 30 December 2026: "some of the places to press F, there is no train"): two gun wagons with turrets that turn, two for the men, and the engine
## between them (the models: machines.gd, bruno_*). /root/Town/WarTown/Bruno on every computer. It stands along a line from `a` towards `b`, the platform on its right; s = metres along it.
## Everything you do to it happens on it: work(what, how far) while somebody's at it, done(what) after (spotart.gd): "hatch", "boiler", "coupling", "coal", "trainflag". go() and it steams away,
## without the two wagons you've uncoupled. The turrets are guns you can fire once it's yours (battery.gd: turret_at, aim).
const Machines := preload("res://scripts/machines.gd")
const KINDS := ["bruno_gun", "bruno_men", "bruno_loco", "bruno_men", "bruno_gun"]
const S := [5.3, 15.85, 28.0, 40.15, 50.7]                  # the middle of each
const WAY := [1.0, 1.0, 1.0, -1.0, -1.0]                     # which way round: 1 its +z the way it goes
const LONG := 55.6
const CAB := 26.72                                           # places along it: the cab's doorway, the coupling, the gunners' door, the front of the engine
const LINK := 21.1
const HATCH := 48.15
const FRONT := 32.6
const RUN := 47.0                                            # how far it goes when it goes

var town: Node3D
var a := Vector2.ZERO
var d := Vector2.DOWN
var n := Vector2.LEFT                                        # towards the platform
var cars: Array[Node3D] = []
var run := 0.0
var speed := 0.0
var _bodies: Array[AnimatableBody3D] = []
var _yaw := [0.0, 0.0]
var _did := {}
var _fire: MeshInstance3D
var _glow: OmniLight3D
var _smoke: CPUParticles3D
var _steam: Array[CPUParticles3D] = []
var _flag: MeshInstance3D
var _links: Array[Node3D] = []
var _going := false
var _t := 0.0


## Somewhere beside it: s metres along, `side` metres out from its middle on the platform's side
static func beside(from: Vector2, to: Vector2, s: float, side := 2.95) -> Vector2:
	var w := (to - from).normalized()
	return from + w * s + Vector2(-w.y, w.x) * side


func setup(t: Node3D, from: Vector2, to: Vector2) -> void:
	town = t
	name = "Bruno"
	a = from
	d = (to - from).normalized()
	n = Vector2(-d.y, d.x)


func _ready() -> void:
	for i in KINDS.size():
		var c := Machines.make(KINDS[i])
		add_child(c)
		cars.append(c)
		var b := AnimatableBody3D.new()                      # solid: you can stand behind it
		b.sync_to_physics = false
		var cs := CollisionShape3D.new()
		var q := BoxShape3D.new()
		q.size = Vector3(2.9, 2.7, float(Machines.BRUNO_LONG[KINDS[i]]) + 0.5)
		cs.shape = q
		cs.position.y = 1.55
		b.add_child(cs)
		c.add_child(b)
		_bodies.append(b)
	var loco := cars[2]
	for s: float in [-1.0, 1.0]:                               # its name, in white paint, on both sides
		for q: Array in [[loco, Vector3(1.268 * s, 1.75, 2.9), 0.0060], [cars[4], Vector3(1.462 * s, 1.36, -1.4), 0.0034]]:
			var l := Label3D.new()
			l.text = "BRUNO"
			l.font_size = 96
			l.pixel_size = q[2]
			l.outline_size = 0
			l.modulate = Color(0.86, 0.86, 0.80, 0.92)
			l.shaded = true
			l.double_sided = false
			l.position = q[1]
			l.rotation.y = PI * 0.5 * s
			l.visibility_range_end = 130.0
			(q[0] as Node3D).add_child(l)
	_fire = MeshInstance3D.new()                               # behind the round door in the cab
	var disc := SphereMesh.new()
	disc.radius = 0.23
	disc.height = 0.46
	disc.radial_segments = 20
	disc.rings = 8
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.05, 0.02)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.42, 0.10)
	m.emission_energy_multiplier = 3.0
	disc.material = m
	_fire.mesh = disc
	_fire.position = Vector3(0.0, 1.92, -0.50)
	_fire.scale = Vector3(1, 1, 0.30)
	loco.add_child(_fire)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.55, 0.22)
	_glow.omni_range = 5.0
	_glow.position = Vector3(0, 2.1, -1.15)
	loco.add_child(_glow)
	_smoke = _cloud(Vector3(0, 3.9, 5.05), 26, 5.5, 2.4)
	loco.add_child(_smoke)
	for s: float in [-1.0, 1.0]:
		var j := _cloud(Vector3(1.35 * s, 0.7, 4.9), 14, 1.6, 1.3)
		j.direction = Vector3(s, 0.15, 0.3)
		j.initial_velocity_min = 2.0
		j.initial_velocity_max = 3.4
		j.color = Color(1, 1, 1, 0.8)
		j.emitting = false
		loco.add_child(j)
		_steam.append(j)
	for i in 4:                                                # the chains between them: two hooks and what hangs there
		var k := Node3D.new()
		add_child(k)
		for e in 7:
			var mi := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.062
			tm.outer_radius = 0.112
			tm.rings = 10
			tm.ring_segments = 6
			tm.material = town._paintbox(Color(0.13, 0.13, 0.135), 0.5, 0.6)
			mi.mesh = tm
			mi.rotation = Vector3(PI * 0.5 * (e % 2), 0, PI * 0.5)
			k.add_child(mi)
		_links.append(k)
	var pole := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.025
	cy.bottom_radius = 0.03
	cy.height = 2.6
	cy.material = town._paintbox(Color(0.55, 0.50, 0.42))
	pole.mesh = cy
	pole.position = Vector3(-1.0, 5.1, -0.5)
	loco.add_child(pole)
	_flag = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.7, 1.05)
	pm.subdivide_width = 14
	pm.orientation = PlaneMesh.FACE_Z
	var fm := ShaderMaterial.new()
	fm.shader = preload("res://scripts/data/made.gd").shader("flag1900")
	pm.material = fm
	_flag.mesh = pm
	_flag.rotation.y = PI * 0.5
	loco.add_child(_flag)
	reset(1)


func _cloud(at: Vector3, many: int, life: float, big: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = many
	p.lifetime = life
	p.local_coords = false
	p.direction = Vector3(0.12, 1, 0.05)
	p.spread = 9.0
	p.gravity = Vector3(0.25, 0.30, 0.10)
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 2.6
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.4
	var c := Curve.new()
	c.add_point(Vector2(0, 0.22))
	c.add_point(Vector2(1, 1.0))
	p.scale_amount_curve = c
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.62, 0.62, 0.63, 0.0), Color(0.66, 0.66, 0.67, 0.42), Color(0.78, 0.78, 0.80, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.10, 1.0])
	p.color_ramp = g
	p.mesh = preload("res://scripts/old_town.gd")._puff(big, false)
	p.anim_offset_max = 1.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = at
	return p


## As it stands when a stage begins: theirs and shut; by the third it's gone
func reset(stage: int) -> void:
	_did.clear()
	_going = false
	speed = 0.0
	run = 0.0 if stage < 3 else RUN
	for q: String in ["hatch", "boiler", "coupling", "coal", "trainflag"]:
		work(q, 0.0)
	for j in _steam:
		j.emitting = false
	_smoke.color = Color(1, 1, 1, 0.55)
	_smoke.speed_scale = 1.0
	_yaw = [atan2(-d.x, -d.y) + 2.5, atan2(-d.x, -d.y) - 0.7]
	_put()


func _rail(s: float) -> Vector3:
	var p := a + d * s
	return Vector3(p.x, town.height(p.x, p.y) + 0.31, p.y)


func _put() -> void:
	for i in cars.size():
		var off := run if i > 1 else 0.0
		var h: float = float(Machines.BRUNO_LONG[KINDS[i]]) * 0.5 - 1.9
		var p := _rail(float(S[i]) + off - h)
		var q := _rail(float(S[i]) + off + h)
		var z := (q - p).normalized() * float(WAY[i])
		var x := Vector3.UP.cross(z).normalized()
		cars[i].global_transform = Transform3D(Basis(x, z.cross(x), z), (p + q) * 0.5)
	for i in _links.size():
		var s := (float(S[i]) + float(Machines.BRUNO_LONG[KINDS[i]]) * 0.5 + float(S[i + 1]) - float(Machines.BRUNO_LONG[KINDS[i + 1]]) * 0.5) * 0.5
		var k := _links[i]
		var o := _rail(s + (run if i > 1 else 0.0))
		var loose: bool = i == 1 and float(_did.get("coupling", 0.0)) > 0.6
		for e in 7:
			var u := (e - 3) / 3.0
			(k.get_child(e) as Node3D).global_position = o + Vector3(d.x, 0, d.y) * u * 0.42 + Vector3.UP * (0.86 - 0.20 * (1.0 - u * u) if not loose else (0.86 - 0.62 * minf(1.0, e / 3.0)) if e < 4 else 0.62 - 0.12 * e)
			if loose and e >= 4:                             # it hangs down from the wagon that stays
				(k.get_child(e) as Node3D).global_position = o - Vector3(d.x, 0, d.y) * 0.34 + Vector3.UP * (0.80 - 0.10 * (e - 3))


## While somebody's at it, 0 to 1
func work(what: String, k: float) -> void:
	_did[what] = k
	match what:
		"hatch":
			var door: Node3D = cars[4].get_node_or_null("Door")
			if door:
				door.rotation.y = 1.95 * smoothstep(0.35, 1.0, k)
		"boiler":
			var door: Node3D = cars[2].get_node_or_null("FireDoor")
			if door:
				door.rotation.y = -1.9 * smoothstep(0.35, 1.0, k)
			_fire.scale = Vector3(1, 1, 0.30) * lerpf(0.75, 1.0, k)
		"coupling":
			_put()
		"coal":
			_smoke.color = Color(1, 1, 1, lerpf(0.55, 1.2, k))
		"trainflag":
			_flag.visible = k > 0.02
			_flag.position = Vector3(-1.0, lerpf(4.4, 5.85, k), -1.38)


func done(what: String) -> void:
	work(what, 1.0)
	if what == "boiler":                                       # she blows off
		_steam_for(5.0)
		Sfx.at("hiss", cars[2].global_position + Vector3.UP * 2.0, 4.0)
	elif what == "coupling":
		Sfx.at("clang", _rail(LINK), 2.0)
	elif what == "hatch":
		Sfx.at("scrap", _rail(HATCH), 2.0)
	elif what == "coal":
		_steam_for(4.0)


func _steam_for(secs: float) -> void:
	for j in _steam:
		j.emitting = true
	get_tree().create_timer(secs, false).timeout.connect(func() -> void:
		if not _going:
			for j in _steam:
				j.emitting = false)


## All aboard
func go() -> void:
	if _going:
		return
	_going = true
	_smoke.color = Color(0.72, 0.72, 0.74, 1.7)
	_smoke.speed_scale = 1.5
	_steam_for(6.0)
	Sfx.at("toot", cars[2].global_position + Vector3.UP * 4.0)
	Sfx.burn(cars[2], "steam", 170.0, 0.0)


## The turrets: 0 on the wagon at the back, 1 at the front
func turret(i: int) -> Node3D:
	return cars[0 if i == 0 else 4].get_node_or_null("Turret")


func turret_at(i: int) -> Vector3:
	return turret(i).global_position


## Where you stand on the platform to climb into it
func side(i: int) -> Vector3:
	var p := beside(a, a + d, float(S[0 if i == 0 else 4]) + (run if i == 1 else 0.0), 3.1)
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func aim(i: int, yaw: float, kick := 0.0) -> void:
	_yaw[i] = yaw
	turret(i).global_basis = Basis(Vector3.UP, yaw)
	turret(i).position = Vector3(0, 2.94, -2.0) + turret(i).basis.z * 0.12 * kick * kick


func rids() -> Array[RID]:
	var l: Array[RID] = []
	for b in _bodies:
		l.append(b.get_rid())
	return l


## It's fired at you (sound("cannon") on every computer: level_1921.gd): round goes the nearer turret, and a flash
func fires(at: Vector3, to: Vector3) -> void:
	var i := 0 if turret_at(0).distance_to(at) < turret_at(1).distance_to(at) else 1
	aim(i, atan2(turret_at(i).x - to.x, turret_at(i).z - to.z))
	var way := Vector3(to.x - turret_at(i).x, 0, to.z - turret_at(i).z).normalized()
	if town.fx != null:
		town.fx._flare(turret_at(i) + Vector3.UP * 0.5 + way * 3.3, way, 2.0)


func _process(dt: float) -> void:
	_t += dt
	var open := smoothstep(0.35, 1.0, float(_did.get("boiler", 0.0)))
	_glow.light_energy = lerpf(0.25, 2.4 + 0.5 * float(_did.get("coal", 0.0)), open) * (0.88 + 0.08 * sin(_t * 11.0) + 0.06 * sin(_t * 23.7))
	for i in 2:
		turret(i).global_basis = Basis(Vector3.UP, _yaw[i])
	if not _going or run >= RUN:
		return
	speed = minf(speed + dt * 0.42, 6.0) if RUN - run > 9.0 else maxf(0.5, speed - dt * 1.5)
	run = minf(RUN, run + speed * dt)
	_put()
	var r := run / 0.62
	for i in 3:
		(cars[2].get_node("Wheel%d" % i) as Node3D).rotation.x = r
	(cars[2].get_node("Rod") as Node3D).position = Vector3(0, 0.62 + 0.24 * cos(r), 0.24 * sin(r))
