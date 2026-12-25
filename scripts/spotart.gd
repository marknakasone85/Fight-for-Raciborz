extends Node3D
## The thing itself, wherever a level tells you to do something (asked: "put out the fire", and there was no fire): view["spots"] -> a fire, a lever, a letter box ... at each of them, on every computer
## (level.gd _seen() calls show_all). When the work is done it changes: the fire's out, the lever's over, the door's open. Which thing: WHAT, by what the screen says there. No collision: nobody gets stuck on them.
## tests/spots.gd photographs every spot of a stage, before and after.
const Built := preload("res://scripts/landmarks.gd")
const Folk := preload("res://scripts/folk.gd")
const WOOD := Color(0.42, 0.29, 0.17)
const DARK := Color(0.12, 0.10, 0.09)
const IRON := Color(0.17, 0.18, 0.19)
const PAPER := Color(0.93, 0.91, 0.84)
const BRICK := Color(0.50, 0.24, 0.17)

const WHAT := {"Beat out the fire": "fire", "Slip it under the baker's door": "bakery", "Slip it into the brewer's barrel": "barrel", "Slip it into the priest's hand": "priest", "Give it to the smith": "smith", "Hold the blade in the fire": "hearth",
	"Hammer it straight": "anvil", "Fix the wire": "mast", "Plug it into the set": "set", "Cut the wire": "pole", "Tap out the false order": "key", "Throw the points": "lever", "Cut the telephone": "phone",
	"Pull on the rope": "flagpole", "Cut the chain": "gate", "Open the cells": "cell", "Turn the handle": "press", "Under the wiper of the milk van": "van", "Into the hymn books": "books",
	"Through the school letter box": "letterbox", "On the seat of the bus": "bus", "Roll it out from under the van": "vanwheel", "Behind the hymn books. Really": "bookwheel", "Behind the school": "wheel",
	"Out of the fountain": "tubwheel", "Tighten the nuts": "bus", "All together: push!": "gate", "Tighten the bolts": "bolts", "Look at the footprint": "print", "Put the pot of pierogi down": "pot",
	"Shoulder a sack of malt": "sack", "Take a comb of honey": "honey", "Open the old brewmaster's chest": "chest", "Plant the oak": "hole", "Pour the salt": "salt", "Put the sheep down": "stake",
	"Pick up the book in the ashes": "ashes", "Look into the hut": "bundle", "Spring the snare": "snare", "Cut the ropes": "ropes", "Hold the cup for him": "cot", "Dig out the clay": "clay", "Uncouple the wagons": "coupling",
	"Open the boiler door": "boiler", "Get the gunners out": "hatch", "Look under the operator's seat": "seat",
	"Carry the crate of medicine": "chest", "Start the generator": "press", "Open the water main": "lever", "Hand out the pierogi": "pot", "Turn the signpost round": "stake", "Cut the telephone wire": "pole", "Let the air out of the tyre": "vanwheel",
	"Cut the wires on the charge": "charge", "Boil the pierogi": "pot", "Cut the padlock": "gate"}
const WALLS := ["bakery", "letterbox", "cell"]          # these belong on the nearest wall, if there's one

var st := SurfaceTool.new()
var town: Node3D
var what := ""
var _x := Vector3.RIGHT
var _z := Vector3.BACK
var _stays: Node3D                         # what's there before and after
var _before: Node3D
var _after: Node3D
var _done := false
var spot := Vector2.INF                    # where the level says it is
var turned := INF
var _alone := false                        # no wall anywhere near


static func show_all(lv: Node, spots: Array, fresh: bool) -> void:
	var have: Dictionary = lv.get_meta("spotart", {})
	if fresh:
		for n: Node in have.values():
			n.queue_free()
		have = {}
	var here := {}
	for q: Variant in spots:
		if typeof(q) != TYPE_ARRAY or q.size() < 4 or have.size() > 60:
			continue
		var k := "%.1f %.1f %s" % [float(q[1]), float(q[2]), q[3]]
		here[k] = true
		if not have.has(k):
			var w: String = WHAT.get(str(q[3]).trim_prefix("F   "), "")
			if w == "pole" and lv.NAME == "1943":
				w = "charge"
			if w == "":
				continue
			var n: Node3D = load("res://scripts/spotart.gd").new()
			n.town = lv.town
			n.what = w
			n.position = Vector3(float(q[1]), lv.town.floor_at(float(q[1]), float(q[2])), float(q[2]))
			n.spot = Vector2(float(q[1]), float(q[2]))
			lv.add_child(n)
			have[k] = n
	for k: String in have:
		if not here.has(k) and not have[k]._done:
			have[k].finish()
	lv.set_meta("spotart", have)


## The same for something that isn't a spot: put there once, facing `turn` (level_allotment.gd, war_town.gd). finish() when it's done
static func stand(on: Node, town_: Node3D, w: String, at: Vector2, turn := INF) -> Node3D:
	var n: Node3D = load("res://scripts/spotart.gd").new()
	n.town = town_
	n.what = w
	n.turned = turn
	n.position = Vector3(at.x, town_.floor_at(at.x, at.y), at.y)
	on.add_child(n)
	return n


func _ready() -> void:
	if is_inf(turned):
		_face()
	else:
		_z = Vector3(sin(turned), 0, cos(turned))
		_x = Vector3.UP.cross(_z)
	_stays = _group("both_")
	_before = _group("make_")
	_after = _group("done_")
	if _after:
		_after.visible = false


func _group(which: String) -> Node3D:
	if not has_method(which + what):
		return null
	var n := Node3D.new()
	add_child(n)
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	call(which + what, n)
	st.generate_normals()
	var m := st.commit()
	if m.get_surface_count() > 0:
		m.surface_set_material(0, Built.built())
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.visibility_range_end = 260.0
		n.add_child(mi)
	st = SurfaceTool.new()
	return n


## While somebody works on it, 0 to 1
func progress(k: float) -> void:
	if what == "fire" and _before:             # lower and lower
		for c in _before.get_children():
			if c is CPUParticles3D:
				c.scale = Vector3.ONE * lerpf(1.0, 0.30, k)
			elif c is OmniLight3D:
				c.light_energy = lerpf(2.2, 0.5, k)
	elif what == "flagpole" and _before:       # up it goes
		_before.position.y = 4.8 * k


func finish() -> void:
	_done = true
	if _before:
		_before.visible = false
		for l in _before.find_children("*", "AudioStreamPlayer3D", true, false):
			l.queue_free()
	if _after:
		_after.visible = true
	if what == "fire" and town.level:
		town.level.puff(global_position + Vector3.UP * 0.8, Color(0.75, 0.75, 0.75), 22)


## Which way it faces: out from the nearest wall; and if it hangs on one, there it goes
func _face() -> void:
	var best := 6.0
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 1.3
	for i in 24:
		var d := Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0))
		var q := PhysicsRayQueryParameters3D.create(from, from + d * 6.0, 1, [town.walker.get_rid()])
		q.hit_back_faces = false
		var r := space.intersect_ray(q)
		if r and absf(r["normal"].y) < 0.3 and from.distance_to(r["position"]) < best:
			best = from.distance_to(r["position"])
			_z = Vector3(r["normal"].x, 0, r["normal"].z).normalized()
			if what in WALLS:
				position = Vector3(r["position"].x, position.y, r["position"].z) + _z * 0.03
	if best >= 6.0:
		var a := float(absi(hash(Vector2i(position.x, position.z))) % 628) * 0.01
		_z = Vector3(sin(a), 0, cos(a))
		_alone = true
	_x = Vector3.UP.cross(_z)
	if what == "gate":                         # across the way through: where there's a wall close by on both sides
		var least := 14.0
		for i in 18:
			var d := Vector3(cos(PI * i / 18.0), 0, sin(PI * i / 18.0))
			var far := [0.0, 0.0]
			for s in 2:
				var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + d * (7.0 if s == 0 else -7.0), 1, [town.walker.get_rid()]))
				far[s] = 7.0 if r.is_empty() else from.distance_to(r["position"])
			if far[0] + far[1] < least and maxf(far[0], far[1]) < 7.0:
				least = far[0] + far[1]
				_x = d
				_z = d.cross(Vector3.UP)
				position = Vector3(from.x, position.y, from.z) + d * (far[0] - far[1]) * 0.5


# ------------------------------------------------------------------ building: everything measured from the spot, x to the right, y up, z towards you
func P(x: float, y: float, z: float) -> Vector3:
	return _x * x + Vector3.UP * y + _z * z


func box(x: float, y: float, z: float, wide: float, tall: float, deep: float, c: Color, turn := 0.0, lean := 0.0) -> void:
	st.set_color(c)
	var a := _x.rotated(Vector3.UP, turn)
	var b := _z.rotated(Vector3.UP, turn)
	var u := Vector3.UP.rotated(a, lean)
	b = b.rotated(a, lean)
	var o := P(x, y, z)
	a *= wide * 0.5
	b *= deep * 0.5
	u *= tall
	var q := [o - a + b, o + a + b, o + a - b, o - a - b]
	_quad(q[0] + u, q[1] + u, q[2] + u, q[3] + u)
	_quad(q[3], q[2], q[1], q[0])
	for i in 4:
		_quad(q[i], q[(i + 1) % 4], q[(i + 1) % 4] + u, q[i] + u)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p: Vector3 in [a, c, b, a, d, c]:
		st.add_vertex(p)


func bar(a: Vector3, b: Vector3, r: float, c: Color) -> void:
	st.set_color(c)
	town._bar(st, a, b, r)


## A round thing: rings of [how wide, how high], one over the other, with a lid on it
func pot(x: float, y: float, z: float, rings: Array, c: Color, lid := true) -> void:
	for i in rings.size() - 1:
		for k in 14:
			var a := TAU * k / 14.0
			var b := TAU * (k + 1) / 14.0
			st.set_color(c.darkened(0.08 * float(i % 2)))
			_quad(P(x + cos(b) * rings[i][0], y + rings[i][1], z + sin(b) * rings[i][0]), P(x + cos(a) * rings[i][0], y + rings[i][1], z + sin(a) * rings[i][0]),
				P(x + cos(a) * rings[i + 1][0], y + rings[i + 1][1], z + sin(a) * rings[i + 1][0]), P(x + cos(b) * rings[i + 1][0], y + rings[i + 1][1], z + sin(b) * rings[i + 1][0]))
	if lid:
		for k in 14:
			var a := TAU * k / 14.0
			var b := TAU * (k + 1) / 14.0
			for p: Vector3 in [P(x, y + rings[-1][1], z), P(x + cos(a) * rings[-1][0], y + rings[-1][1], z + sin(a) * rings[-1][0]), P(x + cos(b) * rings[-1][0], y + rings[-1][1], z + sin(b) * rings[-1][0])]:
				st.add_vertex(p)


## A wheel standing (or lying) there: middle, how big, the way its axle points
func wheel(o: Vector3, r: float, axle: Vector3, c := Color(0.07, 0.07, 0.075)) -> void:
	var u := axle.cross(Vector3.UP if absf(axle.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := axle.cross(u).normalized()
	for q: Array in [[r, r * 0.62, 0.13, c], [r * 0.62, r * 0.14, 0.09, Color(0.60, 0.61, 0.62)], [r * 0.14, 0.0, 0.11, IRON]]:
		for k in 18:
			var a := u * cos(TAU * k / 18.0) + v * sin(TAU * k / 18.0)
			var b := u * cos(TAU * (k + 1) / 18.0) + v * sin(TAU * (k + 1) / 18.0)
			var w: Vector3 = axle * float(q[2])
			for s: float in [1.0, -1.0]:
				st.set_color(q[3])
				for p: Vector3 in ([o + a * q[0] + w * s, o + b * q[0] + w * s, o + b * q[1] + w * s, o + a * q[0] + w * s, o + b * q[1] + w * s, o + a * q[1] + w * s]):
					st.add_vertex(p)
				for p: Vector3 in ([o + a * q[0] + w * s, o + b * q[1] + w * s, o + b * q[0] + w * s, o + a * q[0] + w * s, o + a * q[1] + w * s, o + b * q[1] + w * s]):
					st.add_vertex(p)
			st.set_color(q[3])
			_quad(o + a * q[0] + w, o + b * q[0] + w, o + b * q[0] - w, o + a * q[0] - w)
			_quad(o + a * q[0] - w, o + b * q[0] - w, o + b * q[0] + w, o + a * q[0] + w)


func flames(n: Node3D, at: Vector3, big: float) -> void:
	var p := CPUParticles3D.new()
	p.amount = int(20 * big) + 8
	p.lifetime = 0.8
	p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.42 * big
	p.direction = Vector3.UP
	p.spread = 12.0
	p.gravity = Vector3(0.3, 1.8 * big, 0)
	p.initial_velocity_min = 0.7 * big
	p.initial_velocity_max = 1.8 * big
	p.scale_amount_min = 0.6 * big
	p.scale_amount_max = 1.5 * big
	var c := Curve.new()
	c.add_point(Vector2(0, 0.5))
	c.add_point(Vector2(0.25, 1.0))
	c.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = c
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1.0, 0.78, 0.35, 0.9), Color(1.0, 0.38, 0.08, 0.7), Color(0.25, 0.08, 0.04, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	p.color_ramp = g
	p.mesh = preload("res://scripts/old_town.gd")._puff(0.5, true)
	p.anim_offset_max = 1.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.position = at
	n.add_child(p)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.56, 0.22)
	l.omni_range = 9.0 * big + 3.0
	l.light_energy = 2.2
	l.position = at + Vector3.UP * 0.7
	n.add_child(l)


func smoke(n: Node3D, at: Vector3, thick: float) -> void:
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.direction = Vector3(0.25, 1, 0.1)
	p.spread = 9.0
	p.gravity = Vector3(0.15, 0.2, 0.05)
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.5
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.16, 0.15, 0.14, 0.0), Color(0.18, 0.17, 0.16, thick), Color(0.40, 0.40, 0.41, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	p.color_ramp = g
	p.mesh = preload("res://scripts/old_town.gd")._puff(1.5, false)
	p.anim_offset_max = 1.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.position = at
	n.add_child(p)


func person(n: Node3D, kind: String, at: Vector3, seed_: int) -> void:
	var f := Folk.new()
	f.setup(kind, seed_)
	f.hold("")
	f.state = "talk"
	n.add_child(f)
	f.position = at
	f.rotation.y = atan2(-_z.x, -_z.z)


# ------------------------------------------------------------------ 1683, 1794
func _pile(c: float) -> void:                 # a stall's planks and boxes, thrown down
	for i in 9:
		var h := absi(hash([what, i]))
		box((i % 3 - 1) * 0.42, 0.02 + 0.22 * float(i / 4), (i % 4 - 1.5) * 0.30, 0.85, 0.09, 0.16, WOOD.darkened(c + 0.05 * (h % 3)), h % 6, 0.12 * (h % 3))
	box(-0.35, 0.0, 0.1, 0.5, 0.42, 0.45, WOOD.darkened(c), 0.4)
	box(0.45, 0.0, -0.25, 0.42, 0.36, 0.42, WOOD.darkened(c + 0.1), 1.0)
	bar(P(-0.8, 0.0, -0.4), P(0.5, 1.1, 0.2), 0.05, WOOD.darkened(c + 0.1))


func make_fire(n: Node3D) -> void:
	_pile(0.35)
	flames(n, P(0, 0.45, 0), 1.5)
	flames(n, P(0.6, 0.25, 0.3), 0.8)
	smoke(n, P(0, 1.6, 0), 0.55)
	Sfx.burn(n, "fire", 40.0, -5.0)


func done_fire(n: Node3D) -> void:
	_pile(0.80)
	pot(0, 0.0, 0, [[1.15, 0.0], [1.0, 0.03]], Color(0.07, 0.06, 0.055))
	smoke(n, P(0, 0.4, 0), 0.16)


func both_bakery(_n: Node3D) -> void:         # a door, a step, and a gilt pretzel over it
	box(0, 0.0, 0.0, 1.15, 2.05, 0.08, WOOD.darkened(0.2))
	for i in 4:
		box(-0.42 + i * 0.28, 0.10, 0.045, 0.24, 1.85, 0.03, WOOD)
	box(0.38, 1.0, 0.08, 0.05, 0.16, 0.06, IRON)
	box(0, 0.0, 0.35, 1.5, 0.12, 0.6, Color(0.55, 0.53, 0.49))
	bar(P(0, 2.75, 0), P(0, 2.75, 0.85), 0.025, IRON)
	var last := Vector3.ZERO
	for i in 25:
		var a := TAU * i / 24.0
		var p := P(sin(a * 2.0) * 0.26 * (0.7 + 0.3 * cos(a)), 2.38 + cos(a) * 0.22, 0.75)
		if i > 0:
			bar(last, p, 0.045, Color(0.80, 0.55, 0.16))
		last = p


func done_bakery(_n: Node3D) -> void:
	box(-0.1, 0.125, 0.12, 0.22, 0.012, 0.22, PAPER, 0.2)


func both_barrel(_n: Node3D) -> void:
	for q: Array in [[0.0, 0.0], [0.85, -0.25], [0.35, -0.85]]:
		pot(q[0], 0, q[1], [[0.30, 0.0], [0.38, 0.30], [0.38, 0.62], [0.30, 0.92]], WOOD.lightened(0.05))
		for y: float in [0.16, 0.74]:
			pot(q[0], y, q[1], [[0.365, 0.0], [0.365, 0.05]], IRON, false)
	bar(P(0, 0.35, 0.37), P(0, 0.35, 0.50), 0.03, WOOD.lightened(0.2))


func done_barrel(_n: Node3D) -> void:
	box(0, 0.93, 0, 0.21, 0.012, 0.28, PAPER, 0.5)


func both_priest(n: Node3D) -> void:
	person(n, "priest", P(0, 0, -0.9), 5)


func both_smith(n: Node3D) -> void:
	person(n, "smith", P(0, 0, -0.9), 9)


func both_hearth(n: Node3D) -> void:
	box(0, 0, -0.3, 1.5, 0.75, 1.0, BRICK)
	box(0, 0.75, -0.72, 1.5, 0.75, 0.16, BRICK.darkened(0.15))
	box(0, 0.75, -0.3, 1.1, 0.05, 0.7, Color(0.95, 0.36, 0.08))
	box(-0.67, 0.75, -0.3, 0.16, 0.16, 1.0, BRICK.darkened(0.1))
	box(0.67, 0.75, -0.3, 0.16, 0.16, 1.0, BRICK.darkened(0.1))
	flames(n, P(0, 0.85, -0.35), 0.55)
	Sfx.burn(n, "fire", 22.0, -10.0)


func make_hearth(_n: Node3D) -> void:
	_scythe(P(-0.2, 0.86, -0.2), true)


func _scythe(o: Vector3, bent: bool) -> void:
	var last := o
	for i in range(1, 9):
		var k := i / 8.0
		var p := o + _x * 0.85 * k + _z * (0.22 * sin(k * 2.2) if bent else 0.02)
		bar(last, p, 0.018, Color(0.98, 0.52, 0.18) if bent and k > 0.3 and k < 0.9 else Color(0.62, 0.63, 0.65))
		last = p


func both_anvil(_n: Node3D) -> void:
	pot(0, 0, 0, [[0.30, 0.0], [0.27, 0.55]], WOOD)
	box(0, 0.55, 0, 0.34, 0.10, 0.22, IRON)
	box(0, 0.65, 0, 0.20, 0.10, 0.14, IRON)
	box(0, 0.75, 0, 0.56, 0.13, 0.19, IRON.lightened(0.1))
	pot(0.36, 0.77, 0, [[0.07, 0.0], [0.05, 0.08]], IRON.lightened(0.1))
	bar(P(0.55, 0.02, 0.35), P(0.62, 0.62, 0.05), 0.02, WOOD)
	box(0.62, 0.58, 0.04, 0.09, 0.09, 0.20, IRON)


func make_anvil(_n: Node3D) -> void:
	_scythe(P(-0.45, 0.90, 0.02), true)


func done_anvil(_n: Node3D) -> void:
	_scythe(P(-0.45, 0.90, 0.02), false)


# ------------------------------------------------------------------ 1920, 1921
func both_mast(_n: Node3D) -> void:           # a tall post, a ladder against it
	bar(P(0, -0.3, 0), P(0, 6.4, 0), 0.08, WOOD.darkened(0.2))
	bar(P(-0.45, 6.0, 0), P(0.45, 6.0, 0), 0.04, WOOD)
	for s: float in [-0.35, 0.35]:
		pot(s, 6.03, 0, [[0.05, 0.0], [0.035, 0.13]], Color(0.90, 0.90, 0.87))
	for s: float in [-0.2, 0.2]:
		bar(P(s, 0, 0.95), P(s, 3.7, 0.12), 0.025, WOOD.lightened(0.1))
	for i in 9:
		bar(P(-0.2, 0.35 + i * 0.38, 0.95 - 0.087 * i), P(0.2, 0.35 + i * 0.38, 0.95 - 0.087 * i), 0.018, WOOD.lightened(0.1))


func make_mast(_n: Node3D) -> void:           # the coil of wire waiting at its foot
	for i in 4:
		var last := P(-0.75, 0.05 + i * 0.03, 0.42)
		for k in range(1, 15):
			var a := TAU * k / 14.0
			var p := P(-0.75 + sin(a) * 0.24, 0.05 + i * 0.03, 0.18 + cos(a) * 0.24)
			bar(last, p, 0.012, Color(0.72, 0.42, 0.20))
			last = p


func done_mast(_n: Node3D) -> void:           # and strung across to the set
	var to := Vector3(12.0, 0, 38.5) - global_position
	to.y = town.floor_at(12.0, 38.5) + 1.3 - global_position.y
	var from := P(0.35, 6.16, 0)
	if to.length() > 70.0:
		to = P(12, 6.0, 0)
	var last := from
	for i in range(1, 15):
		var k := i / 14.0
		var p := from.lerp(to, k) + Vector3.DOWN * 1.1 * sin(PI * k)
		bar(last, p, 0.014, Color(0.10, 0.10, 0.10))
		last = p


func both_set(_n: Node3D) -> void:            # the wireless: a box with dials, a horn, headphones, on a field table
	box(0, 0.0, -0.9, 1.5, 0.05, 0.8, WOOD, 0.0)
	for s: Vector2 in [Vector2(-0.65, -0.6), Vector2(0.65, -0.6), Vector2(-0.65, -1.2), Vector2(0.65, -1.2)]:
		bar(P(s.x, 0, s.y), P(s.x, 0.76, s.y), 0.03, WOOD.darkened(0.2))
	box(0, 0.74, -0.9, 1.5, 0.05, 0.8, WOOD)
	_radio(-0.1, 0.79, -0.95)


func _radio(x: float, y: float, z: float) -> void:
	box(x, y, z, 0.80, 0.42, 0.36, Color(0.26, 0.17, 0.10))
	box(x, y + 0.03, z + 0.185, 0.74, 0.36, 0.02, Color(0.09, 0.09, 0.09))
	for i in 3:
		var o := P(x - 0.24 + i * 0.24, y + 0.24, z + 0.20)
		bar(o, o + _z * 0.04, 0.065, Color(0.80, 0.78, 0.70))
		bar(o + _z * 0.04, o + _z * 0.05, 0.022, Color(0.70, 0.52, 0.22))
	for i in 5:
		bar(P(x - 0.28 + i * 0.14, y + 0.09, z + 0.20), P(x - 0.28 + i * 0.14, y + 0.09, z + 0.24), 0.014, Color(0.72, 0.55, 0.25))
	for s: float in [-0.09, 0.09]:
		bar(P(x + 0.58 + s, y, z + 0.16), P(x + 0.58 + s, y + 0.05, z + 0.16), 0.055, Color(0.10, 0.10, 0.10))


func done_set(_n: Node3D) -> void:
	bar(P(0.25, 1.0, -0.9), P(0.9, 0.05, -0.5), 0.012, DARK)
	box(-0.4, 1.16, -0.74, 0.05, 0.05, 0.03, Color(1.0, 0.85, 0.35))


func both_key(_n: Node3D) -> void:            # a Morse key and the set, on a box behind the truck
	box(0, 0.0, -0.7, 1.1, 0.70, 0.6, WOOD.darkened(0.15))
	_radio(-0.1, 0.70, -0.8)
	box(0.0, 0.70, -0.46, 0.16, 0.025, 0.10, WOOD.lightened(0.1))
	bar(P(-0.05, 0.755, -0.46), P(0.07, 0.765, -0.46), 0.010, Color(0.78, 0.60, 0.26))


func done_key(_n: Node3D) -> void:
	box(0.3, 0.71, -0.45, 0.2, 0.006, 0.14, PAPER, 0.3)


func both_pole(_n: Node3D) -> void:           # a telephone pole
	bar(P(0, -0.3, -0.5), P(0, 5.8, -0.5), 0.09, WOOD.darkened(0.25))
	for y: float in [5.2, 5.6]:
		bar(P(-0.6, y, -0.5), P(0.6, y, -0.5), 0.045, WOOD.darkened(0.1))
		for s: float in [-0.5, -0.2, 0.2, 0.5]:
			pot(s, y + 0.04, -0.5, [[0.04, 0.0], [0.03, 0.10]], Color(0.90, 0.90, 0.87))
	bar(P(0.10, 0.0, -0.42), P(0.10, 5.2, -0.42), 0.015, DARK)
	box(0.0, 1.05, -0.36, 0.26, 0.36, 0.14, Color(0.30, 0.33, 0.30))


func make_pole(_n: Node3D) -> void:
	for q: Array in [[-0.5, 14.0], [0.5, 14.0], [-0.5, -14.0], [0.5, -14.0]]:
		var last := P(q[0], 5.35, -0.5)
		for i in range(1, 8):
			var k := i / 7.0
			var p := P(q[0] + q[1] * k, 5.35 - 0.7 * sin(PI * 0.5 * k), -0.5)
			bar(last, p, 0.012, DARK)
			last = p


func done_pole(_n: Node3D) -> void:           # and the ends of it hanging down
	for s: float in [-0.5, 0.5]:
		var last := P(s, 5.35, -0.5)
		for i in range(1, 7):
			var p := P(s + 0.10 * sin(i * 1.3), 5.35 - i * 0.82, -0.5 + 0.08 * i)
			bar(last, p, 0.012, DARK)
			last = p


func both_phone(_n: Node3D) -> void:
	bar(P(0, -0.2, -0.3), P(0, 2.5, -0.3), 0.08, WOOD.darkened(0.2))
	box(0, 1.15, -0.16, 0.40, 0.55, 0.22, Color(0.16, 0.22, 0.18))
	box(0, 1.72, -0.16, 0.50, 0.06, 0.34, IRON)
	for s: float in [-0.08, 0.08]:
		bar(P(s, 1.58, -0.04), P(s, 1.58, 0.0), 0.045, Color(0.78, 0.60, 0.26))
	bar(P(-0.14, 1.34, 0.0), P(0.14, 1.34, 0.0), 0.028, DARK)


func make_phone(_n: Node3D) -> void:
	bar(P(0.1, 1.15, -0.16), P(0.12, 0.0, -0.10), 0.02, DARK)


func done_phone(_n: Node3D) -> void:
	bar(P(0.1, 1.15, -0.16), P(0.12, 0.85, -0.10), 0.02, DARK)
	bar(P(0.12, 0.0, -0.10), P(0.45, 0.12, 0.20), 0.02, DARK)


func both_lever(_n: Node3D) -> void:          # a points lever with its white and black weight
	box(0, 0, 0, 1.1, 0.12, 0.40, WOOD.darkened(0.4))
	box(0, 0.12, 0, 0.34, 0.24, 0.26, IRON)
	bar(P(0, 0.12, -0.1), P(0, 0.12, -2.0), 0.03, IRON)
	bar(P(0, 0.3, -0.25), P(0, 1.5, -0.25), 0.03, IRON)
	box(0, 1.45, -0.25, 0.34, 0.34, 0.34, Color(0.95, 0.95, 0.90))
	box(0, 1.50, -0.07, 0.20, 0.24, 0.02, Color(1.0, 0.85, 0.40))


func _lever(s: float) -> void:
	bar(P(0, 0.28, 0), P(0.85 * s, 0.95, 0), 0.03, Color(0.74, 0.16, 0.12))
	pot(0.62 * s, 0.62, 0, [[0.15, 0.0], [0.17, 0.10], [0.15, 0.20]], Color(0.92, 0.92, 0.90) if s < 0.0 else Color(0.10, 0.10, 0.10))


func make_lever(_n: Node3D) -> void:
	_lever(-1.0)


func done_lever(_n: Node3D) -> void:
	_lever(1.0)


func both_flagpole(_n: Node3D) -> void:
	bar(P(0, -0.3, -0.8), P(0, 7.0, -0.8), 0.07, Color(0.88, 0.87, 0.83))
	pot(0, 7.0, -0.8, [[0.05, 0.0], [0.10, 0.08], [0.04, 0.18]], Color(0.80, 0.62, 0.20))
	bar(P(0.09, 0.9, -0.72), P(0.09, 6.9, -0.74), 0.012, PAPER)
	box(0.07, 1.0, -0.74, 0.05, 0.16, 0.05, IRON)


func _flag(y: float) -> void:
	for i in 7:
		var w := 0.05 * sin(i * 1.1)
		box(0.24 + i * 0.27, y + 0.45, -0.8 + w, 0.275, 0.45, 0.02, Color(0.95, 0.95, 0.93))
		box(0.24 + i * 0.27, y, -0.8 + w, 0.275, 0.45, 0.02, Color(0.82, 0.08, 0.18))


func make_flagpole(_n: Node3D) -> void:
	_flag(1.1)


func done_flagpole(_n: Node3D) -> void:
	_flag(5.9)


func both_hatch(_n: Node3D) -> void:          # steps up to the armoured train, for whoever wants in
	_steps()


func _steps() -> void:
	for i in 3:
		box(0, 0.0, -0.3 - i * 0.32, 0.8, 0.25 + i * 0.25, 0.32, WOOD.darkened(0.1 * i))


func both_boiler(_n: Node3D) -> void:
	_steps()
	box(1.0, 0.0, -0.4, 0.8, 0.35, 0.6, Color(0.06, 0.06, 0.065))                     # coal, and a shovel in it
	bar(P(1.0, 0.3, -0.3), P(1.35, 1.2, 0.1), 0.02, WOOD)


func done_boiler(n: Node3D) -> void:
	smoke(n, P(0, 1.5, -1.2), 0.5)


func both_coupling(_n: Node3D) -> void:
	box(0.7, 0.0, -0.4, 0.5, 0.3, 0.3, Color(0.45, 0.12, 0.10))                       # a toolbox, and a red lamp on it
	pot(0.7, 0.3, -0.4, [[0.07, 0.0], [0.07, 0.16], [0.04, 0.22]], Color(0.85, 0.15, 0.10))


func done_coupling(_n: Node3D) -> void:       # the chain, on the ground
	for i in 9:
		box(-0.7 + i * 0.15, 0.0, 0.1 * sin(i * 1.4), 0.17, 0.05, 0.08, IRON, 0.5 * i)


func both_seat(_n: Node3D) -> void:
	box(0, 0, -0.5, 0.6, 0.45, 0.4, WOOD.darkened(0.2))
	box(0, 0.45, -0.5, 0.62, 0.08, 0.42, Color(0.32, 0.20, 0.12))


func make_seat(_n: Node3D) -> void:
	box(0.12, 0.0, -0.22, 0.24, 0.05, 0.17, Color(0.52, 0.10, 0.10), 0.3)


# ------------------------------------------------------------------ 1943, 1945
func both_charge(_n: Node3D) -> void:
	pass


func make_charge(_n: Node3D) -> void:         # sticks tied to the bridge's post, and the wire that leads away
	for i in 7:
		var a := TAU * i / 7.0
		bar(P(cos(a) * 0.09, 0.05, -0.2 + sin(a) * 0.09), P(cos(a) * 0.09, 0.50, -0.2 + sin(a) * 0.09), 0.045, Color(0.62, 0.20, 0.13))
	pot(0, 0.2, -0.2, [[0.145, 0.0], [0.145, 0.05]], Color(0.75, 0.68, 0.50), false)
	bar(P(0, 0.5, -0.2), P(0, 0.62, -0.2), 0.02, IRON)
	var last := P(0, 0.62, -0.2)
	for i in range(1, 12):
		var p := P(0.35 * i, 0.03 if i > 1 else 0.3, -0.2 + 0.12 * sin(i * 1.7))
		bar(last, p, 0.014, Color(0.75, 0.62, 0.15))
		last = p


func done_charge(_n: Node3D) -> void:
	bar(P(0, 0.03, -0.2), P(0.5, 0.03, 0.0), 0.014, Color(0.75, 0.62, 0.15))


func _leaf(open_: bool) -> void:              # a gate of iron bars, two leaves
	for s: float in [-1.0, 1.0]:
		var d := P(0, 0, 0) if not open_ else Vector3.ZERO
		for i in 7:
			var k := 0.12 + i * 0.22
			var p := P(s * (1.6 - k), 0, 0.12) if not open_ else P(s * 1.6, 0, 0.12 + k)
			bar(p + d + Vector3.UP * 0.05, p + d + Vector3.UP * 2.6, 0.022, IRON)
		for y: float in [0.25, 1.35, 2.45]:
			bar(P(s * 1.58, y, 0.12), P(s * 0.06, y, 0.12) if not open_ else P(s * 1.6, y, 1.62), 0.035, IRON)


func both_gate(_n: Node3D) -> void:
	for s: float in [-1.75, 1.75]:
		box(s, 0, 0.12, 0.32, 2.9, 0.32, BRICK)
		box(s, 2.9, 0.12, 0.42, 0.12, 0.42, Color(0.60, 0.57, 0.52))


func make_gate(_n: Node3D) -> void:
	_leaf(false)
	for i in 8:
		box(-0.24 + i * 0.07, 1.20 - 0.10 * sin(PI * i / 7.0), 0.19, 0.08, 0.05, 0.05, Color(0.60, 0.58, 0.52), 0.0, 0.7 * (i % 2))
	box(0, 1.0, 0.20, 0.13, 0.15, 0.06, Color(0.72, 0.55, 0.22))


func done_gate(_n: Node3D) -> void:
	_leaf(true)
	box(0.1, 0.0, 0.5, 0.35, 0.04, 0.12, Color(0.60, 0.58, 0.52), 0.6)


func both_cell(n: Node3D) -> void:
	if _alone:                                 # a row of cells of its own, then: brick, with a flat roof and bars
		for s: float in [-1.0, 1.0]:
			box(s * 2.0, 0, -0.05, 2.35, 2.75, 0.22, BRICK.darkened(0.1))
			box(s * 3.06, 0, -1.6, 0.22, 2.75, 3.1, BRICK.darkened(0.15))
			box(s * 2.0, 1.45, 0.065, 0.72, 0.55, 0.02, Color(0.03, 0.03, 0.03))
			for i in 4:
				bar(P(s * 2.0 - 0.24 + i * 0.16, 1.45, 0.09), P(s * 2.0 - 0.24 + i * 0.16, 2.0, 0.09), 0.016, IRON.lightened(0.2))
		box(0, 2.35, -0.05, 1.9, 0.40, 0.22, BRICK.darkened(0.1))
		box(0, 0, -3.1, 6.3, 2.75, 0.22, BRICK.darkened(0.15))
		box(0, 2.75, -1.55, 6.7, 0.18, 3.6, Color(0.34, 0.34, 0.35))
	box(0, 2.46, 0.20, 0.16, 0.10, 0.12, Color(1.0, 0.86, 0.50))          # and a lamp over the door
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.80, 0.50)
	l.omni_range = 7.0
	l.light_energy = 1.6
	l.position = P(0, 2.35, 0.7)
	n.add_child(l)
	box(-0.72, 0, 0.06, 0.22, 2.35, 0.20, Color(0.42, 0.40, 0.37))
	box(0.72, 0, 0.06, 0.22, 2.35, 0.20, Color(0.42, 0.40, 0.37))
	box(0, 2.2, 0.06, 1.66, 0.22, 0.20, Color(0.42, 0.40, 0.37))
	box(0, 0, 0.0, 1.24, 2.2, 0.04, Color(0.02, 0.02, 0.02))


func _cell(turn: float, x: float, z: float) -> void:
	box(x, 0.02, z, 1.2, 2.15, 0.07, Color(0.27, 0.31, 0.30), turn)


func make_cell(_n: Node3D) -> void:
	_cell(0.0, 0, 0.07)
	box(0, 1.45, 0.11, 0.34, 0.24, 0.03, Color(0.05, 0.05, 0.05))
	for i in 3:
		bar(P(-0.09 + i * 0.09, 1.45, 0.135), P(-0.09 + i * 0.09, 1.69, 0.135), 0.012, IRON.lightened(0.2))
	box(0.25, 0.95, 0.13, 0.62, 0.09, 0.05, IRON.lightened(0.15))
	for y: float in [0.3, 1.9]:
		box(0, y, 0.115, 1.2, 0.08, 0.02, IRON)


func done_cell(_n: Node3D) -> void:
	_cell(PI * 0.5 - 0.3, -0.75, 0.62)


# ------------------------------------------------------------------ 1981, 1983
func both_press(_n: Node3D) -> void:          # a duplicator: a drum, a tray of paper, a handle
	box(0, 0.0, -0.9, 1.3, 0.05, 0.75, WOOD)
	for s: Vector2 in [Vector2(-0.55, -0.62), Vector2(0.55, -0.62), Vector2(-0.55, -1.18), Vector2(0.55, -1.18)]:
		bar(P(s.x, 0, s.y), P(s.x, 0.80, s.y), 0.03, WOOD.darkened(0.2))
	box(0, 0.80, -0.9, 1.3, 0.05, 0.75, WOOD)
	for s: float in [-0.26, 0.26]:
		box(s, 0.85, -0.9, 0.05, 0.46, 0.36, Color(0.22, 0.34, 0.28))
	bar(P(-0.24, 1.10, -0.9), P(0.24, 1.10, -0.9), 0.17, Color(0.62, 0.63, 0.62))
	bar(P(0.28, 1.10, -0.9), P(0.42, 1.10, -0.9), 0.02, IRON)
	bar(P(0.42, 1.10, -0.9), P(0.42, 0.93, -0.78), 0.02, IRON)
	bar(P(0.42, 0.93, -0.78), P(0.54, 0.93, -0.78), 0.03, Color(0.60, 0.12, 0.10))
	box(-0.05, 0.85, -0.60, 0.34, 0.03, 0.26, PAPER)


func done_press(_n: Node3D) -> void:
	for i in 5:
		box(-0.45 + 0.02 * i, 0.85 + i * 0.03, -0.65, 0.24, 0.03, 0.32, PAPER.darkened(0.03 * (i % 2)), 0.08 * i)


func _nysa(c: Color, wheels: int) -> void:    # a little Polish van
	var z := -1.7
	box(0, 0.42, z, 4.1, 0.75, 1.75, c)
	box(-0.25, 1.17, z, 3.4, 0.78, 1.66, Color(0.93, 0.92, 0.88))
	box(-0.25, 1.95, z, 3.2, 0.07, 1.56, c)
	box(1.52, 1.25, z, 0.10, 0.58, 1.45, Color(0.12, 0.16, 0.19), 0.0)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			box(1.0 - i * 1.0, 1.28, z + s * 0.835, 0.78, 0.48, 0.03, Color(0.12, 0.16, 0.19))
		box(2.06, 0.75, z + s * 0.6, 0.04, 0.2, 0.2, Color(0.95, 0.93, 0.80))
	box(2.08, 0.42, z, 0.10, 0.12, 1.8, Color(0.70, 0.70, 0.70))
	var k := 0
	for q: Vector2 in [Vector2(1.3, 0.86), Vector2(-1.3, 0.86), Vector2(1.3, -0.86), Vector2(-1.3, -0.86)]:
		if k < wheels:
			wheel(P(q.x, 0.36, z + q.y), 0.36, _z)
		k += 1


func both_van(_n: Node3D) -> void:
	_nysa(Color(0.20, 0.42, 0.62), 4)


func done_van(_n: Node3D) -> void:
	box(1.62, 1.42, -1.4, 0.02, 0.26, 0.20, PAPER)


func both_vanwheel(_n: Node3D) -> void:
	_nysa(Color(0.20, 0.42, 0.62), 4)


func make_vanwheel(_n: Node3D) -> void:
	wheel(P(0.1, 0.13, -0.75), 0.42, Vector3.UP)


func _pew() -> void:                          # a shelf of hymn books by the church door
	box(0, 0, -0.5, 1.5, 0.06, 0.36, WOOD)
	for s: float in [-0.72, 0.72]:
		box(s, 0, -0.5, 0.06, 1.25, 0.36, WOOD)
	for y: float in [0.40, 0.80, 1.20]:
		box(0, y, -0.5, 1.5, 0.05, 0.36, WOOD)
	for r in 3:
		for i in 15:
			var h := absi(hash([r, i, 3]))
			box(-0.63 + i * 0.09, 0.06 + r * 0.40 - (0.0 if r == 0 else 0.01), -0.48, 0.075, 0.24 + 0.02 * (h % 4), 0.20, [Color(0.36, 0.09, 0.09), Color(0.10, 0.13, 0.28), Color(0.12, 0.10, 0.09), Color(0.16, 0.26, 0.16)][h % 4])


func both_books(_n: Node3D) -> void:
	_pew()


func done_books(_n: Node3D) -> void:
	for i in 4:
		box(-0.5 + i * 0.32, 0.62 + 0.40 * (i % 2), -0.40, 0.02, 0.16, 0.16, PAPER)


func both_bookwheel(_n: Node3D) -> void:
	_pew()


func make_bookwheel(_n: Node3D) -> void:
	wheel(P(1.05, 0.42, -0.35), 0.42, (_x * 0.35 + _z).normalized())


func both_letterbox(_n: Node3D) -> void:
	box(0, 0, 0.0, 1.3, 2.3, 0.08, Color(0.20, 0.30, 0.24))
	for s: float in [-0.33, 0.33]:
		box(s, 1.25, 0.05, 0.42, 0.75, 0.02, Color(0.14, 0.17, 0.19))
		box(s, 0.2, 0.05, 0.42, 0.65, 0.02, Color(0.16, 0.25, 0.20))
	box(0, 1.02, 0.06, 0.36, 0.10, 0.03, Color(0.78, 0.60, 0.26))
	box(0, 1.05, 0.08, 0.28, 0.035, 0.01, Color(0.03, 0.03, 0.03))
	box(0, 2.42, 0.08, 1.2, 0.26, 0.04, Color(0.75, 0.12, 0.12))
	box(0, 2.45, 0.11, 0.9, 0.05, 0.01, PAPER)
	box(0, 2.56, 0.11, 0.7, 0.05, 0.01, PAPER)
	box(0, 0, 0.35, 1.7, 0.14, 0.6, Color(0.56, 0.54, 0.50))


func done_letterbox(_n: Node3D) -> void:
	box(0, 0.98, 0.13, 0.20, 0.12, 0.02, PAPER, 0.0, 0.3)


func both_bus(_n: Node3D) -> void:
	var z := -2.2
	box(0, 0.50, z, 8.6, 0.95, 2.3, Color(0.74, 0.16, 0.12))
	box(0, 1.45, z, 8.5, 0.95, 2.22, Color(0.92, 0.89, 0.78))
	box(0, 2.40, z, 8.2, 0.12, 2.05, Color(0.92, 0.89, 0.78))
	for s: float in [-1.0, 1.0]:
		for i in 6:
			box(-3.3 + i * 1.15, 1.52, z + s * 1.12, 0.98, 0.70, 0.03, Color(0.12, 0.16, 0.19))
		box(4.32, 0.85, z + s * 0.8, 0.04, 0.24, 0.24, Color(0.95, 0.93, 0.80))
	box(4.27, 1.45, z, 0.05, 0.85, 1.95, Color(0.12, 0.16, 0.19))
	box(3.45, 0.55, z + 1.17, 0.85, 1.75, 0.03, Color(0.28, 0.30, 0.31))
	for q: Vector2 in [Vector2(2.4, -1.12), Vector2(-2.6, -1.12)]:
		wheel(P(q.x, 0.48, z + q.y), 0.48, _z)


func make_bus(_n: Node3D) -> void:            # up on blocks in 1983, until the wheels are on; in 1981 it has them
	for x: float in [2.4, -2.6]:
		if town.level.NAME == "1983":
			box(x, 0.0, -1.2, 0.5, 0.5, 0.5, WOOD.darkened(0.2))
			wheel(P(x + 0.9, 0.13, -0.55), 0.48, Vector3.UP)
		else:
			wheel(P(x, 0.48, -1.08), 0.48, _z)


func done_bus(_n: Node3D) -> void:
	for x: float in [2.4, -2.6]:
		wheel(P(x, 0.48, -1.08), 0.48, _z)
	if town.level.NAME == "1981":
		box(1.4, 1.60, -1.05, 0.22, 0.28, 0.02, PAPER)


func both_wheel(_n: Node3D) -> void:
	for i in 3:
		box(-0.7 + i * 0.7, 0, -0.9, 0.55, 0.9, 0.5, Color(0.36, 0.38, 0.38).darkened(0.08 * i))          # the school's dustbins
		box(-0.7 + i * 0.7, 0.9, -0.9, 0.60, 0.06, 0.55, Color(0.24, 0.26, 0.26))


func make_wheel(_n: Node3D) -> void:
	wheel(P(0.25, 0.42, -0.45), 0.42, (_x * 0.2 + _z).normalized())


func both_tubwheel(_n: Node3D) -> void:       # a small stone basin
	pot(0, 0, -0.6, [[1.05, 0.0], [1.05, 0.45], [0.88, 0.45], [0.88, 0.30]], Color(0.60, 0.58, 0.53), false)
	pot(0, 0.28, -0.6, [[0.88, 0.0], [0.88, 0.02]], Color(0.20, 0.33, 0.36))
	pot(0, 0, -0.6, [[0.16, 0.0], [0.12, 0.85], [0.30, 0.95], [0.30, 1.02]], Color(0.60, 0.58, 0.53))


func make_tubwheel(_n: Node3D) -> void:
	wheel(P(0.45, 0.42, -0.2), 0.42, (_x * 0.6 + Vector3.UP * 0.5 + _z * 0.4).normalized())


func both_ambulance(n: Node3D) -> void:       # 2027: along x, its nose to the right
	var white := Color(0.94, 0.94, 0.92)
	var red := Color(0.82, 0.10, 0.12)
	box(-0.55, 0.45, 0, 4.1, 2.05, 2.05, white)
	box(1.95, 0.45, 0, 1.3, 0.95, 1.95, white)
	box(1.72, 1.40, 0, 0.85, 0.85, 1.85, Color(0.10, 0.13, 0.16), 0.0)
	box(1.40, 2.22, 0, 0.55, 0.28, 1.9, white)
	box(-0.55, 0.40, 0, 4.2, 0.10, 2.08, IRON)
	box(2.62, 0.45, 0, 0.10, 0.28, 1.9, IRON)
	for s: float in [-1.0, 1.0]:
		box(0.0, 1.05, s * 1.0, 5.1, 0.26, 0.09, red)                                       # the stripe, and the cross on each side
		box(-0.9, 1.55, s * 1.03, 0.22, 0.72, 0.03, red)
		box(-0.9, 1.80, s * 1.03, 0.72, 0.22, 0.03, red)
		box(2.63, 0.85, s * 0.72, 0.04, 0.20, 0.34, Color(1.0, 0.97, 0.80))
		box(1.55, 1.45, s * 0.94, 0.62, 0.62, 0.03, Color(0.10, 0.13, 0.16))
		box(-2.62, 0.80, s * 0.86, 0.03, 0.40, 0.16, red)
		wheel(P(1.75, 0.40, s * 0.95), 0.40, _z)
		wheel(P(-1.65, 0.40, s * 0.95), 0.40, _z)
	box(1.15, 2.50, 0, 0.30, 0.16, 1.3, Color(0.15, 0.35, 0.95))
	box(-2.61, 0.55, 0, 0.03, 1.85, 1.7, Color(0.84, 0.84, 0.82))
	bar(P(-2.63, 0.55, 0), P(-2.63, 2.4, 0), 0.02, IRON)
	var l := OmniLight3D.new()
	l.light_color = Color(0.30, 0.50, 1.0)
	l.omni_range = 9.0
	l.position = P(1.15, 2.8, 0)
	n.add_child(l)
	var t := create_tween().set_loops()
	t.tween_property(l, "light_energy", 2.4, 0.12)
	t.tween_property(l, "light_energy", 0.0, 0.5)


func both_truck(_n: Node3D) -> void:          # the engineers': a cab, and a canvas over the back
	var green := Color(0.25, 0.29, 0.19)
	box(-1.2, 0.85, 0, 4.4, 0.75, 2.3, green)
	box(-1.2, 1.60, 0, 4.3, 1.25, 2.25, Color(0.36, 0.37, 0.26))
	box(-1.2, 2.85, 0, 4.3, 0.22, 1.7, Color(0.33, 0.34, 0.24))
	for i in 5:
		box(-3.2 + i * 1.0, 1.60, 0, 0.06, 1.30, 2.29, Color(0.28, 0.29, 0.20))
	box(1.85, 0.75, 0, 1.6, 1.0, 2.2, green)
	box(1.65, 1.75, 0, 1.15, 0.85, 2.1, green)
	box(2.24, 1.80, 0, 0.03, 0.62, 1.85, Color(0.10, 0.13, 0.16))
	box(2.68, 0.65, 0, 0.12, 0.35, 2.3, IRON)
	for s: float in [-1.0, 1.0]:
		box(1.70, 1.80, s * 1.06, 0.75, 0.58, 0.03, Color(0.10, 0.13, 0.16))
		box(2.66, 1.15, s * 0.85, 0.05, 0.22, 0.24, Color(1.0, 0.97, 0.80))
		for x: float in [1.75, -1.6, -2.8]:
			wheel(P(x, 0.52, s * 1.05), 0.52, _z)
		box(-1.2, 1.95, s * 1.15, 0.50, 0.17, 0.02, Color(0.95, 0.95, 0.93))                  # white over red
		box(-1.2, 1.78, s * 1.15, 0.50, 0.17, 0.02, Color(0.82, 0.08, 0.18))


func both_bed(_n: Node3D) -> void:            # Uncle's first bed
	for x: float in [-1.35, 1.35]:
		box(x, 0, 0, 0.08, 0.20, 1.5, WOOD)
	for z: float in [-0.72, 0.72]:
		box(0, 0, z, 2.7, 0.20, 0.08, WOOD)
	box(1.65, 0.0, 0.5, 0.34, 0.12, 0.24, WOOD.lightened(0.1))                                 # potatoes to plant
	for i in 5:
		pot(1.55 + 0.05 * i, 0.12, 0.42 + 0.09 * (i % 3), [[0.05, 0.0], [0.055, 0.05], [0.02, 0.08]], Color(0.70, 0.54, 0.32))


func make_bed(_n: Node3D) -> void:            # hard ground and weeds, and the spade stood in it
	box(0, 0, 0, 2.6, 0.06, 1.4, Color(0.34, 0.30, 0.18))
	for i in 14:
		var h := absi(hash([i, 9]))
		bar(P(-1.2 + 0.18 * i, 0.05, float(h % 100) * 0.012 - 0.6), P(-1.2 + 0.18 * i + 0.05, 0.28 + 0.01 * (h % 12), float(h % 100) * 0.012 - 0.56), 0.014, Color(0.34, 0.46, 0.16))
	bar(P(0.2, 0.15, 0.1), P(0.3, 1.15, 0.0), 0.022, WOOD.lightened(0.1))
	bar(P(0.2, 1.15, 0.0), P(0.4, 1.15, 0.0), 0.022, WOOD.lightened(0.1))
	box(0.19, 0.0, 0.11, 0.21, 0.24, 0.02, IRON.lightened(0.25), 0.0, -0.1)


func done_bed(_n: Node3D) -> void:            # dug, in rows
	for i in 5:
		pot(0, 0, 0, [[0.0, 0.0], [0.0, 0.0]], WOOD, false)
		box(0, 0.0, -0.56 + i * 0.28, 2.6, 0.15, 0.17, Color(0.22, 0.15, 0.10).lightened(0.03 * (i % 2)))
	bar(P(-1.6, 0.0, 0.3), P(-1.75, 1.05, 0.1), 0.022, WOOD.lightened(0.1))


func both_stove(_n: Node3D) -> void:          # a brick stove out in the garden, with a pot
	box(0, 0, -0.6, 1.0, 0.80, 0.75, BRICK)
	box(0, 0.80, -0.6, 1.08, 0.05, 0.82, IRON)
	box(0.36, 0.80, -0.82, 0.24, 1.15, 0.24, BRICK.darkened(0.1))
	box(-0.08, 0.18, -0.22, 0.42, 0.34, 0.03, Color(0.03, 0.03, 0.03))
	pot(-0.15, 0.85, -0.58, [[0.22, 0.0], [0.26, 0.10], [0.26, 0.30]], Color(0.22, 0.32, 0.50))
	for i in 7:
		bar(P(0.78 + 0.03 * (i % 2), 0.05 + 0.09 * (i / 3), -0.9 + 0.1 * (i % 3)), P(0.80, 0.05 + 0.09 * (i / 3), -0.3 + 0.1 * (i % 3)), 0.045, WOOD)


func done_stove(n: Node3D) -> void:
	flames(n, P(-0.08, 0.26, -0.26), 0.35)
	smoke(n, P(0.36, 2.0, -0.82), 0.30)


# ------------------------------------------------------------------ the hunts, the brewery, the dragon, Haiti, the maze
func both_bolts(_n: Node3D) -> void:          # a post of the railing, with its foot plate
	box(0, 0, -0.3, 0.42, 0.04, 0.42, IRON.lightened(0.1))
	bar(P(0, 0, -0.3), P(0, 1.15, -0.3), 0.05, Color(0.24, 0.36, 0.30))
	for y: float in [0.6, 1.1]:
		bar(P(-1.5, y, -0.3), P(1.5, y, -0.3), 0.035, Color(0.24, 0.36, 0.30))


func _nuts(up: float) -> void:
	for s: Vector2 in [Vector2(-0.14, -0.44), Vector2(0.14, -0.44), Vector2(-0.14, -0.16), Vector2(0.14, -0.16)]:
		bar(P(s.x, 0.04, s.y), P(s.x, 0.09 + up, s.y), 0.016, Color(0.62, 0.60, 0.55))
		pot(s.x, 0.04 + up, s.y, [[0.045, 0.0], [0.045, 0.045]], Color(0.75, 0.42, 0.18) if up > 0.0 else Color(0.70, 0.70, 0.68))


func make_bolts(_n: Node3D) -> void:
	_nuts(0.10)
	bar(P(0.5, 0.03, 0.1), P(0.95, 0.03, 0.2), 0.022, Color(0.66, 0.66, 0.66))


func done_bolts(_n: Node3D) -> void:
	_nuts(0.0)


func both_print(_n: Node3D) -> void:          # a bare patch of mud, so that what's pressed into it isn't lost in the grass, and a stick to mark it
	pot(0, 0.0, 0, [[0.95, 0.0], [0.80, 0.075]], Color(0.21, 0.15, 0.10))
	pot(0, 0.078, 0.10, [[0.18, 0.0], [0.20, 0.004]], Color(0.06, 0.04, 0.03))
	pot(0, 0.078, -0.16, [[0.23, 0.0], [0.25, 0.004]], Color(0.06, 0.04, 0.03))
	for i in 5:
		pot(-0.20 + i * 0.10, 0.078, -0.50 + 0.025 * absf(i - 1.5), [[0.055, 0.0], [0.06, 0.004]], Color(0.06, 0.04, 0.03))
	bar(P(0.85, 0.0, 0.1), P(0.90, 0.95, 0.12), 0.018, WOOD.lightened(0.2))
	box(0.98, 0.80, 0.12, 0.18, 0.12, 0.01, Color(0.85, 0.15, 0.12))


func done_pot(n: Node3D) -> void:             # a big pot of pierogi, steaming
	pot(0, 0, -0.4, [[0.42, 0.0], [0.55, 0.12], [0.55, 0.50], [0.58, 0.52]], Color(0.24, 0.32, 0.46))
	for i in 7:
		var m := MeshInstance3D.new()
		m.mesh = preload("res://scripts/pierogi.gd").mesh(0)
		m.position = P(cos(i * 0.9) * 0.27 * float(i > 0), 0.60 + 0.02 * (i % 3), -0.4 + sin(i * 0.9) * 0.27 * float(i > 0))
		m.rotation = Vector3(0.2, i * 1.3, 0.1)
		m.scale = Vector3.ONE * 0.75
		n.add_child(m)


func make_pot(_n: Node3D) -> void:            # where he'd see it: a flat stone
	pot(0, 0, -0.4, [[0.80, 0.0], [0.70, 0.16]], Color(0.46, 0.45, 0.42))


func make_sack(_n: Node3D) -> void:
	for i in 3:
		box(-0.35 + 0.35 * i, 0.0, -0.4 - 0.12 * (i % 2), 0.42, 0.62, 0.34, Color(0.74, 0.65, 0.46).darkened(0.05 * i), 0.25 * i)
		box(-0.35 + 0.35 * i, 0.62, -0.4 - 0.12 * (i % 2), 0.16, 0.12, 0.14, Color(0.66, 0.57, 0.40), 0.25 * i)


func done_sack(_n: Node3D) -> void:
	box(0.35, 0.0, -0.4, 0.42, 0.62, 0.34, Color(0.70, 0.62, 0.44), 0.5)
	box(0.35, 0.62, -0.4, 0.16, 0.12, 0.14, Color(0.66, 0.57, 0.40), 0.5)


func both_honey(_n: Node3D) -> void:          # a painted hive on legs
	for s: Vector2 in [Vector2(-0.25, -0.6), Vector2(0.25, -0.6), Vector2(-0.25, -1.0), Vector2(0.25, -1.0)]:
		bar(P(s.x, 0, s.y), P(s.x, 0.35, s.y), 0.03, WOOD)
	box(0, 0.35, -0.8, 0.70, 0.75, 0.60, Color(0.86, 0.66, 0.20))
	box(0, 1.10, -0.8, 0.84, 0.08, 0.74, Color(0.36, 0.20, 0.14))
	box(0, 0.47, -0.49, 0.30, 0.04, 0.03, DARK)
	box(0, 0.42, -0.44, 0.40, 0.03, 0.12, WOOD)


func make_honey(_n: Node3D) -> void:
	box(0.62, 0.0, -0.5, 0.34, 0.5, 0.34, WOOD)
	box(0.62, 0.50, -0.5, 0.28, 0.05, 0.20, Color(0.95, 0.66, 0.12), 0.3)


func both_chest(_n: Node3D) -> void:
	box(0, 0, -0.6, 1.0, 0.48, 0.55, WOOD.darkened(0.25))
	for s: float in [-0.38, 0.0, 0.38]:
		box(s, 0, -0.6, 0.06, 0.49, 0.57, IRON)


func make_chest(_n: Node3D) -> void:
	box(0, 0.48, -0.6, 1.02, 0.16, 0.57, WOOD.darkened(0.15))
	box(0, 0.40, -0.31, 0.12, 0.15, 0.04, Color(0.76, 0.58, 0.24))


func done_chest(_n: Node3D) -> void:
	box(0, 0.50, -0.90, 1.02, 0.55, 0.12, WOOD.darkened(0.15), 0.0, 0.25)
	box(0.05, 0.40, -0.6, 0.24, 0.03, 0.18, PAPER, 0.3)


func make_hole(_n: Node3D) -> void:           # a dug hole, the young oak waiting beside it, and a spade
	pot(0, 0.0, 0, [[0.45, 0.0], [0.40, 0.05], [0.28, 0.05]], Color(0.24, 0.17, 0.11), false)
	pot(0, 0.03, 0, [[0.30, 0.0], [0.30, 0.01]], Color(0.06, 0.045, 0.03))
	pot(0.75, 0.0, -0.2, [[0.20, 0.0], [0.24, 0.28]], Color(0.60, 0.50, 0.34))
	bar(P(0.75, 0.25, -0.2), P(0.75, 1.35, -0.2), 0.018, WOOD)
	for i in 9:
		box(0.75 + 0.18 * cos(i * 2.1), 0.75 + 0.07 * i, -0.2 + 0.18 * sin(i * 2.1), 0.17, 0.02, 0.10, Color(0.24, 0.42, 0.14), i * 0.8, 0.3)
	bar(P(-0.6, 0.0, -0.1), P(-0.75, 1.1, -0.25), 0.02, WOOD.lightened(0.1))
	box(-0.58, 0.0, -0.08, 0.20, 0.28, 0.02, IRON.lightened(0.2), 0.3, 0.15)


func make_salt(_n: Node3D) -> void:           # a stone with a cross scratched on it: here
	pot(0, 0, 0, [[0.38, 0.0], [0.30, 0.22]], Color(0.46, 0.45, 0.42))
	box(0, 0.225, 0, 0.36, 0.01, 0.05, Color(0.95, 0.95, 0.95))
	box(0, 0.226, 0, 0.05, 0.01, 0.36, Color(0.95, 0.95, 0.95))


func done_salt(_n: Node3D) -> void:
	for i in 13:
		pot(-2.4 + i * 0.4, 0.0, 0.12 * sin(i * 1.9), [[0.24, 0.0], [0.05, 0.07]], Color(0.97, 0.97, 0.98))


func make_stake(_n: Node3D) -> void:
	bar(P(0, -0.1, 0), P(0, 1.3, 0), 0.03, WOOD.lightened(0.15))
	box(0.20, 1.0, 0, 0.36, 0.24, 0.02, Color(0.94, 0.90, 0.78))


func both_ashes(n: Node3D) -> void:
	pot(0, 0.0, 0, [[1.1, 0.0], [0.7, 0.07]], Color(0.20, 0.19, 0.19))
	for i in 5:
		bar(P(cos(i * 1.3) * 0.9, 0.05, sin(i * 1.3) * 0.7), P(-cos(i * 1.9) * 0.4, 0.16, sin(i * 2.3) * 0.5), 0.05, Color(0.05, 0.045, 0.04))
	smoke(n, P(0.3, 0.2, 0), 0.12)


func make_ashes(_n: Node3D) -> void:
	box(0, 0.09, 0.15, 0.36, 0.07, 0.27, Color(0.36, 0.17, 0.11), 0.4)
	box(0.01, 0.10, 0.15, 0.33, 0.05, 0.25, PAPER.darkened(0.15), 0.4)


func both_bundle(_n: Node3D) -> void:         # what was left at the door
	pot(0.3, 0, -0.2, [[0.16, 0.0], [0.22, 0.14], [0.12, 0.30]], Color(0.52, 0.30, 0.18))
	box(-0.3, 0.0, -0.1, 0.5, 0.16, 0.34, Color(0.62, 0.52, 0.42), 0.4)
	for i in 6:                                   # a chain, open
		box(-0.45 + i * 0.13, 0.0, 0.35 + 0.05 * sin(i * 2.0), 0.15, 0.045, 0.07, IRON, 0.6 * i)


func both_snare(_n: Node3D) -> void:
	bar(P(-0.9, -0.1, -0.4), P(-0.9, 0.55, -0.4), 0.05, WOOD)


func make_snare(_n: Node3D) -> void:          # a loop of rope laid out on trodden leaves, tied to a bent sapling
	pot(0, 0.0, 0, [[0.70, 0.0], [0.62, 0.03]], Color(0.36, 0.25, 0.13))
	var last := P(0.42, 0.06, 0)
	for i in range(1, 17):
		var a := TAU * i / 16.0
		var p := P(cos(a) * 0.42, 0.06, sin(a) * 0.42)
		bar(last, p, 0.022, Color(0.80, 0.70, 0.48))
		last = p
	bar(P(-0.42, 0.06, 0), P(-0.9, 0.5, -0.4), 0.018, Color(0.80, 0.70, 0.48))
	last = P(-1.7, 0.0, -0.9)
	for i in range(1, 9):
		var k := i / 8.0
		var p := P(-1.7 + 0.9 * k, 2.0 * sin(k * 2.5), -0.9 + 0.5 * k)
		bar(last, p, 0.04 - 0.003 * i, WOOD.lightened(0.05))
		last = p
	bar(last, P(-0.9, 0.5, -0.4), 0.014, Color(0.80, 0.70, 0.48))


func done_snare(_n: Node3D) -> void:
	bar(P(-1.7, 0, -0.9), P(-1.5, 2.6, -0.8), 0.035, WOOD.lightened(0.05))
	bar(P(-1.5, 2.6, -0.8), P(-1.4, 1.7, -0.7), 0.018, Color(0.80, 0.70, 0.48))


func both_cot(n: Node3D) -> void:             # a man with the fever, on a mat, his pack under his head; a bucket and a cup
	box(0, 0.0, -1.0, 2.1, 0.06, 0.95, Color(0.72, 0.62, 0.38))
	box(0.80, 0.06, -1.0, 0.36, 0.14, 0.6, Color(0.46, 0.30, 0.20))
	var f := Folk.new()
	f.setup("polonais", 5 + absi(hash(Vector2i(position.x, position.z))) % 40)
	f.hold("")
	n.add_child(f)
	f.position = P(-0.95, 0.06, -1.0)
	f.fall(_x)
	pot(0.65, 0, -0.25, [[0.15, 0.0], [0.19, 0.28]], WOOD.lightened(0.05), false)
	pot(0.65, 0.22, -0.25, [[0.17, 0.0], [0.17, 0.01]], Color(0.30, 0.48, 0.54))


func done_cot(_n: Node3D) -> void:
	pot(0.25, 0.06, -0.42, [[0.045, 0.0], [0.05, 0.10]], Color(0.70, 0.70, 0.68))


func _process(_dt: float) -> void:            # the ropes are round whoever is standing here, not beside them
	if what != "ropes" or _done or _before == null or town.level == null:
		return
	var best := 3.0
	for f: Node3D in town.level.fighters.values():
		if is_instance_valid(f) and int(f.d["side"]) == 0:
			var d := Vector2(f.global_position.x, f.global_position.z).distance_to(Vector2(global_position.x, global_position.z))
			if d < best:
				best = d
				_before.global_position = f.global_position


func make_ropes(_n: Node3D) -> void:          # round whoever is tied up here, at the wrists
	for y: float in [0.86, 0.93, 1.00, 1.22, 1.28]:
		var last := P(0.27, y, 0)
		for i in range(1, 13):
			var a := TAU * i / 12.0
			var p := P(cos(a) * 0.27, y, sin(a) * 0.21)
			bar(last, p, 0.022, Color(0.82, 0.72, 0.50))
			last = p


func done_ropes(_n: Node3D) -> void:
	var last := P(0.5, 0.03, 0.4)
	for i in range(1, 12):
		var p := P(0.5 - 0.09 * i, 0.03, 0.4 + 0.12 * sin(i * 1.5))
		bar(last, p, 0.022, Color(0.82, 0.72, 0.50))
		last = p


func make_clay(_n: Node3D) -> void:
	pot(0, 0, -0.5, [[0.75, 0.0], [0.55, 0.30], [0.20, 0.42]], Color(0.52, 0.30, 0.18))
	bar(P(0.4, 0.2, -0.4), P(0.75, 1.25, -0.1), 0.02, WOOD.lightened(0.1))
	box(0.38, 0.05, -0.42, 0.20, 0.28, 0.02, IRON.lightened(0.2), 0.3, -0.2)


func done_clay(_n: Node3D) -> void:
	box(0, 0.0, -0.5, 0.7, 0.03, 1.3, Color(0.22, 0.38, 0.42))
