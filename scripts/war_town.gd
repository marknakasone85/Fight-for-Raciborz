extends "res://scripts/old_town.gd"
## Today's Racibórz at war, for the Fall (phase 0, March 2027): the last train at the station, sandbags at the railway on
## ul. Bosacka, the charges on the Zamkowy bridge, the barricade in the castle's gate and the sandbags across its yard,
## sleet, smoke on every horizon, and the lights going out. Uses old_town.gd's building blocks, fire and time of day.
## Lives at /root/Town/WarTown.

const OLIVE := Color(0.30, 0.32, 0.25)
const SAND := Color(0.56, 0.50, 0.38)
const TRAIN := [Vector2(491.7, 150.0), Vector2(446.0, 240.0)]        # where the last train stands, on the first track
const GATE := Vector3(103.4, 0, -417.4)                                  # the mouth of the castle's gate, outside
const YARD_LINE := [Vector2(21.0, -373.0), Vector2(90.6, -382.5)]       # sandbags across the open side of the yard
const RAILWAY := Vector2(852.0, -288.0)                                 # the rear guard, where ul. Bosacka goes under the railway
const AMBULANCE := Vector2(702.0, -316.0)
const TRUCK := Vector2(214.0, -372.0)

var opens: Array = []             # [x, z, how wide]: squares to open for walking (the gate's passage through its house)
var gate_cells: Array = []        # what the barricade shuts
var charges: Array[Node3D] = []   # on the bridge
var lit := 1.0                    # the town's windows: 0 when the lights go out
var _castle_lights: Array[OmniLight3D] = []
var _flag: Node3D


func build() -> void:
	blocks.append([-1.0, 3.5, 4.4])
	blocks.append_array(preload("res://scripts/rynek.gd").blocks(town.year))
	_begin()
	_train()
	_sandbag_line(YARD_LINE[0], YARD_LINE[1], 1.15)
	_rear_guard()
	_finish()
	_castle_gate()
	var Art := preload("res://scripts/spotart.gd")
	Art.stand(self, town, "ambulance", AMBULANCE, 1.9)          # the ambulance on ul. Bosacka, and the engineers' truck by the bridge
	Art.stand(self, town, "truck", TRUCK, 0.2)
	blocks.append([AMBULANCE.x, AMBULANCE.y, 2.4])
	blocks.append([TRUCK.x, TRUCK.y, 2.8])
	_bridge_charges()
	_castle_windows()
	_smoke()
	_snowfall()
	for f: Array in [[905.0, -262.0], [928.0, -246.0], [470.0, 262.0]]:       # burning cars past the railway; the tracks south of the station come later
		_wreck_car(Vector3(f[0], town.floor_at(f[0], f[1]), f[1]), float(f[0]))
	# the castle's own walls, built by hand in landmarks.gd, and the passage through the gatehouse
	for i in 21:
		blocks.append([90.3, -413.0 + i * 1.5, 0.75])
		blocks.append([19.5, -412.0 + i * 1.9, 0.75])
	for i in 15:
		opens.append([83.0 + i * 1.45, -417.4, 1.7])
	opens.append_array(town.Station.opens())                                 # the car park by the new station
	for i in 14:
		blocks.append([83.6 + i * 1.5, -420.9, 0.7])
		blocks.append([83.6 + i * 1.5, -414.0, 0.7])
	for i in 4:
		gate_cells.append([GATE.x - 0.4, GATE.z - 2.2 + i * 1.45, 0.9])
	set_hour(Settings.arg("hour", "dusk"))


# ------------------------------------------------------------------ the last train
func _train() -> void:
	var a := Vector3(TRAIN[0].x, 0, TRAIN[0].y)
	var b := Vector3(TRAIN[1].x, 0, TRAIN[1].y)
	var z := (b - a).normalized()
	var x := Vector3(-z.z, 0, z.x)
	var l := a.distance_to(b)
	var cars := 5
	for i in cars:
		var mid := a + z * (l * (i + 0.5) / cars)
		var long := l / cars - 1.2
		var car: Node3D = preload("res://scripts/machines.gd").make("loco" if i == 0 else "coach", "%.2f" % long)
		add_child(car)
		car.transform = Transform3D(Basis(z.cross(Vector3.UP).normalized() * -1.0, Vector3.UP, z), ground(mid.x, mid.z) + Vector3.UP * 0.10)
		for k in int(long / 1.5):
			var p := mid - z * (long * 0.5) + z * (k * 1.5)
			blocks.append([p.x, p.z, 1.9])


# ------------------------------------------------------------------ the handcart, the ambulance, a drone
## A builder's handcart: a tray on two wheels, handles behind. What's loaded on it shows (load()).
static func handcart() -> Node3D:
	return preload("res://scripts/machines.gd").make("handcart")


## What's on the handcart (the names from the level's TAKE)
static func load_cart(cart: Node3D, items: Array) -> void:
	var held: Node3D = cart.get_node("load")
	for c in held.get_children():
		c.queue_free()
	var cols := {"flour": Color(0.92, 0.90, 0.84), "potatoes": Color(0.50, 0.38, 0.24), "medicine": Color(0.90, 0.92, 0.94), "ammunition": Color(0.30, 0.34, 0.22),
		"radio": Color(0.12, 0.12, 0.13), "blankets": Color(0.55, 0.20, 0.18)}
	for i in items.size():
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.42, 0.34, 0.38)
		var m := StandardMaterial3D.new()
		m.albedo_color = cols.get(items[i], Color.GRAY)
		bm.material = m
		mi.mesh = bm
		mi.position = Vector3(-0.22 + 0.44 * float(i % 2), 0.85 + 0.34 * float(i / 2), -0.3 + 0.4 * float(i % 2))
		held.add_child(mi)


## A crate on the platform, with what's in it written on the side
func crate(at: Vector3, what: String) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.5, 0.5)
	bm.material = town._paintbox(Color(0.55, 0.44, 0.30))
	mi.mesh = bm
	mi.position.y = 0.25
	n.add_child(mi)
	var l := Label3D.new()
	l.text = what
	l.font_size = 40
	l.pixel_size = 0.004
	l.position = Vector3(0, 0.3, 0.26)
	l.modulate = Color(0.12, 0.1, 0.08)
	l.outline_size = 0
	n.add_child(l)
	n.position = at
	add_child(n)
	return n


## A small drone (machines.gd), a red light under it
static func drone() -> Node3D:
	var n: Node3D = preload("res://scripts/machines.gd").make("drone")
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.1, 0.05)
	l.omni_range = 3.0
	l.light_energy = 2.0
	l.position.y = -0.2
	n.add_child(l)
	return n


# ------------------------------------------------------------------ 2032: the camp, the bombed houses, the long table
## A camp of wire on posts (2032: five of them round the town, level_pocket.gd CAMPS): a gate in its south side (or the north one), two watchtowers, army tents along the back, lamps on poles.
## Returns {"leaves": the gate's two, "cells": the squares it shuts (for the level to open), "gate": where it is, "out": which way is out, "towers": where somebody stands on top}, and fills blocks for the rest
func camp(o: Vector2, w: float, d: float, north := false) -> Dictionary:
	var corners := [o + Vector2(-w, -d) * 0.5, o + Vector2(w, -d) * 0.5, o + Vector2(w, d) * 0.5, o + Vector2(-w, d) * 0.5]
	var wire := Color(0.35, 0.34, 0.32)
	var side := 0 if north else 2
	var out := -1.0 if north else 1.0
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var n := int(a.distance_to(b) / 3.0)
		for j in n + 1:
			var p := a.lerp(b, float(j) / n)
			if i == side and absf(p.x - o.x) < 3.0:          # (the gate's gap)
				continue
			var g := ground(p.x, p.y)
			beam(g - Vector3.UP * 0.3, g + Vector3.UP * 2.6, 0.06, DARK.lightened(0.1))
			if j < n:
				var q := a.lerp(b, float(j + 1) / n)
				if not (i == side and absf(q.x - o.x) < 3.0):
					var g2 := ground(q.x, q.y)
					for h: float in [0.5, 1.2, 1.9, 2.5]:
						beam(g + Vector3.UP * h, g2 + Vector3.UP * h, 0.012, wire)
			blocks.append([p.x, p.y, 0.9])
	var towers: Array[Vector3] = []                                  # the watchtowers, in two corners: one by the back, one by the gate
	for c: Vector2 in [Vector2(-1, -out), Vector2(1, out)]:
		var tx := o.x + c.x * (w * 0.5 - 3.0)
		var tz := o.y + c.y * (d * 0.5 - 3.0)
		var t := ground(tx, tz)
		for s2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			beam(t + Vector3(s2.x * 1.2, -0.3, s2.y * 1.2), t + Vector3(s2.x * 1.0, 7.1, s2.y * 1.0), 0.09, LOG)
		for y: float in [1.8, 3.6]:                                   # braces
			beam(t + Vector3(-1.1, y - 1.2, -1.1), t + Vector3(1.05, y + 0.6, -1.05), 0.05, LOG)
			beam(t + Vector3(1.1, y - 1.2, 1.1), t + Vector3(-1.05, y + 0.6, 1.05), 0.05, LOG)
		box(t + Vector3.UP * 5.5, Vector3.RIGHT, Vector3.BACK, Vector3(2.8, 0.15, 2.8), PLANK)
		for e: float in [-1.35, 1.35]:                                 # planks as high as a man's belt
			box(t + Vector3(0, 6.0, e), Vector3.RIGHT, Vector3.BACK, Vector3(2.8, 0.5, 0.06), PLANK.darkened(0.15))
			box(t + Vector3(e, 6.0, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.06, 0.5, 2.8), PLANK.darkened(0.15))
		box(t + Vector3.UP * 7.9, Vector3.RIGHT, Vector3.BACK, Vector3(3.2, 0.12, 3.2), DARK)
		for s2 in [Vector2(-1, -1), Vector2(1, 1)]:
			beam(t + Vector3(s2.x * 1.0, 7.0, s2.y * 1.0), t + Vector3(s2.x * 1.0, 7.9, s2.y * 1.0), 0.06, LOG)
		towers.append(t + Vector3.UP * 5.6)
		blocks.append([tx, tz, 1.7])
	var tents := clampi(int((w - 24.0) / 12.0), 2, 5)               # where they've had to sleep
	for i in tents:
		var c := ground(o.x + (i - (tents - 1) * 0.5) * 12.0, o.y - out * (d * 0.5 - 7.0))
		var cloth := Color(0.33, 0.36, 0.27).darkened(0.05 * float(i % 3))
		for s2: float in [-1.0, 1.0]:
			st.set_color(cloth)
			var q := [c + Vector3(-3.6, 0.0, s2 * 2.3), c + Vector3(3.6, 0.0, s2 * 2.3), c + Vector3(3.6, 2.5, 0), c + Vector3(-3.6, 2.5, 0)]
			quad(q[0], q[1], q[2], q[3])
			quad(q[3] - Vector3.UP * 0.02, q[2] - Vector3.UP * 0.02, q[1], q[0])
			beam(c + Vector3(s2 * 3.55, 0, 0), c + Vector3(s2 * 3.55, 2.65, 0), 0.05, LOG)
			for k: float in [-1.0, 1.0]:
				beam(c + Vector3(s2 * 3.6, 1.9, k * 0.5), c + Vector3(s2 * 4.9, -0.05, k * 2.5), 0.012, wire)
		for x: float in [-2.6, 0.0, 2.6]:
			blocks.append([c.x + x, c.z, 2.0])
	for c: Vector2 in [Vector2(1, -out), Vector2(-1, out)]:          # lamps in the other two corners
		var g := ground(o.x + c.x * (w * 0.5 - 1.6), o.y + c.y * (d * 0.5 - 1.6))
		beam(g, g + Vector3.UP * 6.4, 0.07, DARK)
		box(g + Vector3(-c.x * 0.3, 6.4, -c.y * 0.3), Vector3.RIGHT, Vector3.BACK, Vector3(0.9, 0.35, 0.5), Color(0.80, 0.80, 0.74))
		blocks.append([g.x, g.z, 0.7])
	_finish()
	var leaves: Array = []
	for s2: float in [-1.0, 1.0]:
		var leaf := Node3D.new()
		var iron := Color(0.24, 0.25, 0.25)                       # a frame of steel tube with bars and wire in it
		for y: float in [0.12, 1.25, 2.4]:
			beam(Vector3(-s2 * 0.05, y, 0), Vector3(-s2 * 2.82, y, 0), 0.045, iron)
		for i in 12:
			beam(Vector3(-s2 * (0.05 + i * 0.252), 0.12, 0), Vector3(-s2 * (0.05 + i * 0.252), 2.4, 0), 0.045 if i in [0, 11] else 0.016, iron)
		for i in 6:
			beam(Vector3(-s2 * 0.05, 0.12 + i * 0.38, 0), Vector3(-s2 * 2.8, 0.5 + i * 0.38, 0), 0.010, iron.lightened(0.3))
		if s2 > 0.0:                                              # the notice, and the chain that holds the two together
			box(Vector3(-1.4, 1.35, 0.06), Vector3.RIGHT, Vector3.BACK, Vector3(1.1, 0.55, 0.03), Color(0.86, 0.74, 0.12))
			for i in 3:
				box(Vector3(-1.4, 1.46 + i * 0.13, 0.08), Vector3.RIGHT, Vector3.BACK, Vector3(0.8 - 0.15 * i, 0.05, 0.01), Color(0.08, 0.08, 0.08))
			for i in 9:
				box(Vector3(-2.62 - i * 0.06, 1.05 - 0.10 * sin(PI * i / 8.0), 0.08), Vector3.RIGHT, Vector3.BACK, Vector3(0.075, 0.045, 0.045), Color(0.66, 0.65, 0.60))
			box(Vector3(-2.86, 0.80, 0.09), Vector3.RIGHT, Vector3.BACK, Vector3(0.13, 0.15, 0.06), Color(0.72, 0.55, 0.22))
		var made := _finish(false)
		made.reparent(leaf, false)
		leaf.position = ground(o.x + s2 * 2.9 * out, o.y + d * 0.5 * out)
		leaf.rotation.y = PI if north else 0.0                     # (its notice faces whoever comes)
		leaf.set_meta("shut", leaf.rotation.y)
		add_child(leaf)
		leaves.append(leaf)
	var cells: Array = []
	for x in range(-2, 3):
		cells.append([o.x + x * 1.2, o.y + d * 0.5 * out, 0.9])
	return {"leaves": leaves, "cells": cells, "gate": Vector2(o.x, o.y + d * 0.5 * out), "out": Vector2(0, out), "towers": towers}


## A house hit from the air: fire in its roof, a column of smoke, rubble in the street. rebuild() takes it all away again.
var _ruins: Array[Node3D] = []
func ruin(at: Vector2, tall: float) -> void:
	var n := Node3D.new()
	add_child(n)
	var g := ground(at.x, at.y)
	_begin()
	for i in 14:
		var h := absi(hash([at, i]))
		var o := g + Vector3(float(h % 90) / 10.0 - 4.5, 0.1, float((h / 90) % 90) / 10.0 - 4.5)
		box(o, Vector3.RIGHT.rotated(Vector3.UP, h % 7), Vector3.BACK.rotated(Vector3.UP, h % 7), Vector3(0.6 + float(h % 5) * 0.2, 0.3 + float(h % 3) * 0.25, 0.5 + float(h % 4) * 0.2), Color(0.42, 0.38, 0.34).darkened(0.08 * float(h % 4)))
	var rubble := _finish(false)
	rubble.reparent(n)
	var before := get_child_count()
	_fire(g + Vector3.UP * tall, true, 1.8)                # (fire up in the roof: its logs aren't wanted there)
	var made: Array[Node] = []
	for i in range(before, get_child_count()):
		made.append(get_child(i))
	for c: Node in made:
		c.reparent(n)
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = false
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = 16.0
	p.preprocess = 16.0
	p.direction = Vector3(0.2, 1, 0.05)
	p.spread = 8.0
	p.gravity = Vector3(0.4, 0.2, 0.1)
	p.initial_velocity_min = 2.5
	p.initial_velocity_max = 3.5
	var g2 := Gradient.new()
	g2.colors = PackedColorArray([Color(0.1, 0.09, 0.09, 0.0), Color(0.12, 0.11, 0.11, 0.6), Color(0.3, 0.3, 0.3, 0.0)])
	g2.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
	p.color_ramp = g2
	p.mesh = _puff(9.0, false)
	p.anim_offset_max = 1.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.position = g + Vector3.UP * (tall + 1.0)
	p.visibility_range_end = 2500.0
	n.add_child(p)
	_ruins.append(n)


func rebuild() -> void:
	for n in _ruins:
		for l in n.get_children():
			if l is OmniLight3D:
				_fires.erase(l)
				fire_nodes.erase(l)
		n.queue_free()
	_ruins.clear()


## The long table of 15 August, on the Rynek
func table_at(o: Vector2, along: float) -> void:
	for t: float in [-4.0, 4.0]:
		var g := ground(o.x, o.y + t)
		box(g + Vector3.UP * 0.74, Vector3.RIGHT, Vector3.BACK, Vector3(along, 0.08, 1.1), Color(0.93, 0.92, 0.88))
		for i in int(along / 2.5):
			for s2: float in [-0.4, 0.4]:
				beam(g + Vector3(-along * 0.5 + 1.0 + i * 2.5, 0, s2), g + Vector3(-along * 0.5 + 1.0 + i * 2.5, 0.74, s2), 0.04, PLANK)
		for i in int(along * 2.2):
			var h := absi(hash([i, t]))
			var p := g + Vector3(-along * 0.5 + 0.4 + i * 0.45, 0.82, -0.35 + 0.1 * float(h % 8))
			var q: Array = [[Color(0.86, 0.76, 0.52), Vector3(0.22, 0.06, 0.22)], [Color(0.62, 0.40, 0.20), Vector3(0.32, 0.15, 0.22)], [Color(0.80, 0.70, 0.55), Vector3(0.14, 0.14, 0.14)], [Color(0.65, 0.12, 0.10), Vector3(0.16, 0.12, 0.16)]][h % 4]
			box(p, Vector3.RIGHT, Vector3.BACK, q[1], q[0])
	_finish()



func _sandbag_line(a: Vector2, b: Vector2, tall: float) -> void:
	var p := Vector3(a.x, 0, a.y)
	var q := Vector3(b.x, 0, b.y)
	var z := (q - p).normalized()
	var x := Vector3(-z.z, 0, z.x)
	var l := p.distance_to(q)
	var rows := int(tall / 0.27)
	var n := int(l / 0.62)
	for r in rows:
		for i in n:
			var o := p + z * ((i + 0.5 + 0.5 * float(r % 2)) * l / (n + 0.5))
			var g := ground(o.x, o.z) + Vector3.UP * (r * 0.27 - 0.1)
			var h := absi(hash([r, i]))
			box(g, z, x, Vector3(0.6, 0.27, 0.42), SAND.darkened(0.04 * float(h % 5)).lerp(OLIVE, 0.1 * float(h % 3)))
	for i in int(l / 1.4) + 1:
		var o := p + z * minf(i * 1.4, l)
		blocks.append([o.x, o.z, 0.7])


## Sandbags either side of the road where it goes under the railway, and a burnt-out car across one lane
func _rear_guard() -> void:
	var r := RAILWAY
	_sandbag_line(r + Vector2(-2, -12), r + Vector2(3, -4), 1.2)
	_sandbag_line(r + Vector2(4, 5), r + Vector2(9, 13), 1.2)
	_sandbag_line(r + Vector2(-14, -18), r + Vector2(-10, -8), 1.2)


## A car that burns on (and burnt before): a black shell, and the fire on it
func _wreck_car(at: Vector3, turn: float) -> void:
	var z := Vector3.FORWARD.rotated(Vector3.UP, turn)
	var x := Vector3(-z.z, 0, z.x)
	box(at + Vector3.UP * 0.25, x, z, Vector3(1.75, 0.7, 4.3), Color(0.08, 0.07, 0.07))
	box(at + Vector3.UP * 0.95, x, z, Vector3(1.6, 0.55, 2.2), Color(0.06, 0.05, 0.05))
	_finish()
	_fire(at + Vector3.UP * 0.9, true, 1.4)
	blocks.append([at.x, at.z, 2.2])


## The level's fires that start later (where the drone hits)
## A machine's (wreck) has no logs under it: they used to hang in the air beside every tank and robot
func blaze(at: Vector3, wreck := false) -> OmniLight3D:
	_fire(at, true, 1.6, not wreck)
	var by := at + (Vector3(0.5, 0, 0.4) if wreck else Vector3(2.5, 0, 1.5))
	_fire(by, true, 1.0, not wreck)
	return _fires[-1]


# ------------------------------------------------------------------ the castle's gate: a barricade in its mouth
func _castle_gate() -> void:
	var o := ground(GATE.x, GATE.z)
	var car := _shell(Color(0.55, 0.12, 0.10))                 # a car on its roof, across the arch behind the sandbags
	car.position = o + Vector3(1.6, 1.25, 0)
	car.rotation = Vector3(0, PI / 2, PI)
	var bags := Node3D.new()                                  # sandbags, low enough to shoot over, and pallets either side
	for r in 5:
		for i in 9:
			var mi := MeshInstance3D.new()
			mi.mesh = _bag()
			mi.position = Vector3(-0.7, r * 0.27 + 0.12, -2.4 + (i + 0.5 * float(r % 2)) * 0.55)
			mi.rotation.y = 0.1 * float(absi(hash([r, i])) % 5 - 2)
			bags.add_child(mi)
	for s: float in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 1.2, 1.2)
		bm.material = town._paintbox(Color(0.62, 0.50, 0.34))
		p.mesh = bm
		p.position = Vector3(-1.2, 1.4, 1.2 * s)
		p.rotation.z = 0.25 * s
		bags.add_child(p)
	bags.position = o
	add_child(car)
	add_child(bags)
	for c: Node3D in bags.get_children():                  # (where each was, to put the barricade back after it's broken)
		c.set_meta("home", c.transform)
	_leaves = [car, bags]
	_gate_body = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(3.2, 1.45, 5.8)
	cs.shape = bx
	cs.position = o + Vector3(0.8, 0.72, 0)
	_gate_body.add_child(cs)
	add_child(_gate_body)
	shut_gate(false, true)


func _shell(col: Color) -> Node3D:
	var n := Node3D.new()
	var car := preload("res://scripts/cars.gd").one(1, col)
	car.position.y = -0.75
	n.add_child(car)
	return n


static var _bag_m: Mesh
func _bag() -> Mesh:                     # a full sack: bulging, flattened by the ones on top
	if _bag_m == null:
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		var at := func(i: int, k: int) -> Vector3:
			var a := TAU * i / 14.0
			var b := -PI * 0.5 + PI * k / 7.0
			var c := cos(a)
			var s := sin(a)
			var r := pow(maxf(cos(b), 0.0), 0.55)
			return Vector3(signf(s) * pow(absf(s), 0.62) * 0.225 * r, signf(sin(b)) * pow(absf(sin(b)), 0.75) * 0.148, signf(c) * pow(absf(c), 0.55) * 0.305 * r)
		for i in 14:
			for k in 7:
				for p: Vector3 in [at.call(i, k), at.call(i + 1, k + 1), at.call(i + 1, k), at.call(i, k), at.call(i, k + 1), at.call(i + 1, k + 1)]:
					t.add_vertex(p)
		t.index()
		t.generate_normals()
		_bag_m = t.commit()
		_bag_m.surface_set_material(0, town._paintbox(SAND))
	return _bag_m


func shut_gate(shut: bool, at_once := false) -> void:
	if _gate_body == null:                                  # (no castle here: the hunts out east)
		return
	gate_broken = false
	gate_shut = 1.0 if shut else 0.0
	_gate_body.collision_layer = 1 if shut else 0
	var o := ground(GATE.x, GATE.z)
	for i in 2:
		var l: Node3D = _leaves[i]
		l.visible = shut
		var to := o + (Vector3(1.6, 1.25, 0) if i == 0 else Vector3.ZERO)
		if at_once or not shut:
			l.position = to
		else:                                  # dragged into place
			l.position = to + Vector3(9.0, 0, 0)
			create_tween().tween_property(l, "position", to, 2.4).set_trans(Tween.TRANS_QUAD)
		if i == 0:
			l.rotation = Vector3(0, PI / 2, PI)
		else:
			for c: Node3D in l.get_children():
				if c.has_meta("home"):
					c.transform = c.get_meta("home")


func shake_gate() -> void:
	for l: Node3D in _leaves:
		var x := l.position.x
		var t := create_tween()
		t.tween_property(l, "position:x", x - 0.12, 0.05)
		t.tween_property(l, "position:x", x, 0.18)


func break_gate() -> void:
	if gate_broken:
		return
	gate_broken = true
	gate_shut = 0.0
	_gate_body.collision_layer = 0
	var t := create_tween().set_parallel()
	t.tween_property(_leaves[0], "rotation", Vector3(0.3, PI * 0.35, PI * 0.8), 0.7)
	t.tween_property(_leaves[0], "position", _leaves[0].position + Vector3(-1.5, -0.3, 2.4), 0.7)
	for c: Node3D in (_leaves[1] as Node3D).get_children():
		t.tween_property(c, "position", c.position + Vector3(randf_range(-4.0, -1.0), -c.position.y + 0.12, randf_range(-1.5, 1.5)), 0.6)


# ------------------------------------------------------------------ the bridge, the castle's windows, the flag
func _bridge_charges() -> void:
	var deck: Array = town.head["decks"][0]["pts"]
	for k: float in [0.22, 0.42, 0.62, 0.82]:
		var i := int(k * (deck.size() - 1))
		var f := k * (deck.size() - 1) - i
		var p := Vector3(deck[i][0], deck[i][1], deck[i][2]).lerp(Vector3(deck[i + 1][0], deck[i + 1][1], deck[i + 1][2]), f)
		var side := 1.0 if int(k * 10) % 4 == 2 else -1.0
		var c := Node3D.new()
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.45, 0.32, 0.6)
		bm.material = town._paintbox(Color(0.36, 0.38, 0.26))
		mi.mesh = bm
		mi.position.y = 0.16
		c.add_child(mi)
		var w := MeshInstance3D.new()                 # the red wire to the next one
		var cm := CylinderMesh.new()
		cm.top_radius = 0.012
		cm.bottom_radius = 0.012
		cm.height = 1.2
		cm.material = town._paintbox(Color(0.75, 0.06, 0.06))
		w.mesh = cm
		w.position = Vector3(0, 0.05, 0.8)
		w.rotation.x = PI / 2
		c.add_child(w)
		c.position = p + Vector3(4.6 * side, 0.02, 0)
		add_child(c)
		charges.append(c)


## The castle's windows: dark until somebody lights them at the end of the bridge stage
func _castle_windows() -> void:
	for q: Array in [[40.0, -452.0], [66.0, -446.0], [30.0, -420.0], [76.0, -428.0], [52.0, -470.0]]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.70, 0.40)
		l.omni_range = 11.0
		l.light_energy = 0.0
		l.position = ground(q[0], q[1]) + Vector3.UP * 5.0
		add_child(l)
		_castle_lights.append(l)


func castle_lit(on: bool) -> void:
	for l in _castle_lights:
		create_tween().tween_property(l, "light_energy", 1.6 if on else 0.0, 4.0)


## A white tablecloth and a red banner, sewn together, on a pole on the gatehouse
func raise_flag() -> void:
	if _flag:
		return
	var at := ground(93.0, -417.4) + Vector3.UP * 16.8
	_flag = Node3D.new()
	add_child(_flag)
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.05
	cm.height = 6.0
	cm.material = town._paintbox(Color(0.5, 0.42, 0.3))
	pole.mesh = cm
	pole.position = at + Vector3.UP * 3.0
	_flag.add_child(pole)
	var q := PlaneMesh.new()
	q.size = Vector2(2.6, 1.6)
	q.subdivide_width = 14
	q.orientation = PlaneMesh.FACE_Z
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/data/made.gd").shader("flag1900")
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = at + Vector3(1.35, 5.0, 0)
	_flag.add_child(mi)
	var t := create_tween()
	mi.position.y -= 4.6
	t.tween_property(mi, "position:y", mi.position.y + 4.6, 9.0).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------ the sky: smoke, sleet, the lights going out
## Smoke on every horizon: great dark columns, far off
func _smoke() -> void:
	for q: Array in [[1500.0, -900.0], [1900.0, 300.0], [-1400.0, -1300.0], [-1700.0, 900.0], [400.0, 1900.0], [900.0, -1800.0]]:
		var p := CPUParticles3D.new()
		p.amount = 26
		p.lifetime = 40.0
		p.preprocess = 40.0
		p.direction = Vector3(0.25, 1, 0.05)
		p.spread = 6.0
		p.gravity = Vector3(0.6, 0.15, 0.1)
		p.initial_velocity_min = 4.0
		p.initial_velocity_max = 6.0
		p.scale_amount_min = 0.7
		p.scale_amount_max = 1.3
		var c := Curve.new()
		c.add_point(Vector2(0, 0.3))
		c.add_point(Vector2(1, 1.0))
		p.scale_amount_curve = c
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.08, 0.07, 0.07, 0.0), Color(0.10, 0.09, 0.09, 0.55), Color(0.30, 0.29, 0.30, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
		p.color_ramp = g
		p.mesh = _puff(60.0, false)
		p.anim_offset_max = 1.0
		p.angle_min = -180.0
		p.angle_max = 180.0
		p.position = Vector3(q[0], 0, q[1])
		p.visibility_range_end = 6000.0
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)


## Sleet: wet snow, falling fast
func _snowfall() -> void:
	super._snowfall()
	_snow.amount = 1300
	_snow.lifetime = 2.2
	_snow.preprocess = 2.2
	_snow.direction = Vector3(0.15, -1, 0.05)
	_snow.spread = 6.0
	_snow.initial_velocity_min = 7.5
	_snow.initial_velocity_max = 10.0
	_snow.scale_amount_min = 0.4
	_snow.scale_amount_max = 0.9
	_snow.color = Color(0.80, 0.84, 0.90, 0.55)


## The same hours as 1241, but a March night at war is a little lighter: a moon behind the cloud, and things burning
func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = HOURS.get(h, HOURS["day"]).duplicate()
	if h == "night":
		to["ambient"] = 2.6
		to["sun"] = 0.85
		to["sky"] = 0.45
		to["horizon"] = Color(0.16, 0.13, 0.17)          # (the glow of fires on the cloud)
	if _glide:
		_glide.kill()
	if seconds <= 0.0 or _now.is_empty():
		_paint_sky(to)
		return
	var from := _now.duplicate()
	_glide = create_tween()
	_glide.tween_method(func(k: float) -> void:
		var m := {}
		for key: String in to:
			m[key] = lerp(from[key], to[key], k)
		_paint_sky(m), 0.0, 1.0, seconds)


## The lights go out (0) or come back (1)
func lights(on: float, seconds := 0.0) -> void:
	if seconds <= 0.0:
		lit = on
		_paint_sky(_now)
		return
	create_tween().tween_method(func(k: float) -> void:
		lit = k
		_paint_sky(_now), lit, on, seconds)


func _paint_sky(m: Dictionary) -> void:
	super._paint_sky(m)
	town._walls.set_shader_parameter("night", float(m["night"]) * lit)


## The end: bread and salt in the yard (the tables from 1241's feast stand in the same yard), and the sleet stops
func feast() -> void:
	super.feast()
