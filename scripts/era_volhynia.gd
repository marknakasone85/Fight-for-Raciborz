extends "res://scripts/era_1648.gd"
## Volhynia, July 1943 (LEVEL-1943.md): the village of Lipówka, a wooden church, Petro's farm, the village that defends itself, the bridge over the Bug.
## Where everything stands comes from data/volhynia.bin (tools/volhynia.py: made up). Lives at /root/Town/EraVolhynia.

const STRAW := Color(0.47, 0.41, 0.28)
const LIME := [Color(0.86, 0.84, 0.77), Color(0.72, 0.80, 0.84), Color(0.84, 0.80, 0.66), Color(0.62, 0.50, 0.36)]
const DABROWA := Vector2(-130, -208)
const RING := 62.0                                # the stockade round Dąbrowa


func build() -> void:
	_begin()
	for h: Array in town.old["houses"]:
		var turn := deg_to_rad(h[5])
		var o := ground(h[1], h[2])
		var x := Vector3(cos(turn), 0, -sin(turn))
		var z := Vector3(sin(turn), 0, cos(turn))
		match h[0]:
			"cottage": _cottage(o, x, z, h[3], h[4])
			"barn": _barn(o, x, z, h[3], h[4])
			"church": _church(o, x, z, h[3], h[4])
	_stockade()
	for s: float in [-2.3, 2.3]:                        # posts under the bridge
		for i in 6:
			beam(Vector3(-460.0 + i * 12.0, -1.5, 40.0 + s), Vector3(-460.0 + i * 12.0, 4.9, 40.0 + s), 0.2, LOG)
	_sweep_well(Vector2(318, -90), 0.6)
	_sweep_well(DABROWA + Vector2(2, 4), 1.9)
	_sweep_well(Vector2(322, 158), 2.6)
	for q: Array in [[180, -210, 1.1], [205, -190, 1.0], [225, -225, 1.2], [345, 185, 1.0], [440, -10, 1.1], [470, 5, 1.0], [-220, 130, 1.1], [-260, 160, 1.0], [-540, 160, 1.1], [420, -190, 0.9]]:
		_haystack(Vector2(q[0], q[1]), q[2])
	for q: Vector2 in [Vector2(-70, 50), Vector2(258, -40), Vector2(-374, 49)]:
		_shrine(q)
	_finish()
	_fences()
	_fire(ground(DABROWA.x - 6.0, DABROWA.y - 6.0), true, 1.0)
	_snowfall()
	_snow.emitting = false
	set_hour(Settings.arg("hour", "day"))


## Whitewashed logs, blue or cream round the windows, a deep roof of straw
func _cottage(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var h := absi(hash(o.snapped(Vector3.ONE)))
	var c: Color = LIME[h % 4]
	box(o - Vector3.UP * 0.7, x, z, Vector3(w + 0.2, 1.0, d + 0.2), Color(0.42, 0.40, 0.36))
	for i in 9:
		box(o + Vector3.UP * (0.3 + i * 0.27), x, z, Vector3(w - 0.04 * float(i % 2), 0.27, d - 0.04 * float(i % 2)), c.darkened(0.035 * float(i % 3)))
	for s: float in [-1.0, 1.0]:
		var f := z * (d * 0.5 + 0.02) * s
		for e: float in [-0.32, 0.30]:
			var p := o + x * w * e + f
			box(p + Vector3.UP * 1.0, x, z, Vector3(1.15, 1.15, 0.06), Color(0.24, 0.38, 0.56) if h % 2 == 0 else Color(0.30, 0.42, 0.28))
			box(p + Vector3.UP * 1.12, x, z, Vector3(0.85, 0.90, 0.09), DARK.lightened(0.05))
			box(p + Vector3.UP * 1.12, x, z, Vector3(0.05, 0.90, 0.12), Color(0.85, 0.84, 0.80))
			box(p + Vector3.UP * 1.54, x, z, Vector3(0.85, 0.05, 0.12), Color(0.85, 0.84, 0.80))
	box(o + z * (d * 0.5 + 0.03) + Vector3.UP * 0.3, x, z, Vector3(1.0, 1.95, 0.08), PLANK.darkened(0.2))
	box(o + z * (d * 0.5 + 0.6) - Vector3.UP * 0.2, x, z, Vector3(1.6, 0.5, 1.0), Color(0.45, 0.43, 0.40))
	_thatch(o + Vector3.UP * 2.65, x, z, w + 1.3, d + 1.6, 2.9)
	box(o + x * w * 0.12 + Vector3.UP * 4.4, x, z, Vector3(0.6, 1.9, 0.6), Color(0.76, 0.72, 0.66))


func _thatch(o: Vector3, x: Vector3, z: Vector3, w: float, d: float, up: float) -> void:
	var c := STRAW.darkened(0.05 * float(absi(hash(o)) % 4))
	var r := w * 0.5 - d * 0.32
	var steps := 5
	for i in steps:                                      # in layers, each a little over the one below
		var k0 := float(i) / steps
		var k1 := float(i + 1) / steps + 0.02
		var a := [lerpf(w * 0.5, r, k0) + 0.10, lerpf(d * 0.5, 0.0, k0) + 0.10, up * k0]
		var b := [lerpf(w * 0.5, r, k1), lerpf(d * 0.5, 0.0, minf(k1, 1.0)), up * k1]
		for q: Array in [[-1.0, 1.0, 1.0, 1.0], [1.0, 1.0, 1.0, -1.0], [1.0, -1.0, -1.0, -1.0], [-1.0, -1.0, -1.0, 1.0]]:
			st.set_color(c.darkened(0.05 * float(i % 2) + (0.08 if absf(q[1] - q[3]) > 1.0 else 0.0)))
			quad(o + x * a[0] * q[0] + z * a[1] * q[1] + Vector3.UP * a[2], o + x * a[0] * q[2] + z * a[1] * q[3] + Vector3.UP * a[2],
				o + x * b[0] * q[2] + z * b[1] * q[3] + Vector3.UP * b[2], o + x * b[0] * q[0] + z * b[1] * q[1] + Vector3.UP * b[2])
	box(o - Vector3.UP * 0.15, x, z, Vector3(w, 0.16, d), c.darkened(0.4))


func _barn(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var n := int(w / 0.4)
	box(o - Vector3.UP * 0.5, x, z, Vector3(w - 0.1, 3.4, d - 0.1), PLANK.darkened(0.45))
	for s: float in [-1.0, 1.0]:
		for i in n:
			box(o + x * (-w * 0.5 + (i + 0.5) * w / n) + z * d * 0.5 * s - Vector3.UP * 0.3, x, z, Vector3(w / n - 0.04, 3.2, 0.07), PLANK.darkened(0.12 + 0.05 * float((i * 7) % 4)))
		for i in int(d / 0.4):
			box(o + z * (-d * 0.5 + (i + 0.5) * d / int(d / 0.4)) + x * w * 0.5 * s - Vector3.UP * 0.3, x, z, Vector3(0.07, 3.2, d / int(d / 0.4) - 0.04), PLANK.darkened(0.12 + 0.05 * float((i * 5) % 4)))
	box(o + z * (d * 0.5 + 0.05), x, z, Vector3(2.8, 2.7, 0.08), PLANK.darkened(0.05))
	_thatch(o + Vector3.UP * 2.95, x, z, w + 1.2, d + 1.4, 3.4)


## The church: dark boards, a steep roof of shingles, a tower over the door, a small turret for the little bell
func _church(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var board := Color(0.36, 0.26, 0.18)
	var tin := Color(0.34, 0.30, 0.27)
	box(o - Vector3.UP * 0.8, x, z, Vector3(w + 0.4, 1.3, d + 0.4), Color(0.48, 0.46, 0.42))
	box(o + Vector3.UP * 0.4, x, z, Vector3(w - 0.1, 5.2, d - 0.1), board.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		for i in 40:
			box(o + z * (-d * 0.5 + (i + 0.5) * d / 40.0) + x * w * 0.5 * s + Vector3.UP * 0.4, x, z, Vector3(0.08, 5.2, d / 40.0 - 0.03), board.darkened(0.05 * float((i * 7) % 4)))
		for i in 20:
			box(o + x * (-w * 0.5 + (i + 0.5) * w / 20.0) + z * d * 0.5 * s + Vector3.UP * 0.4, x, z, Vector3(w / 20.0 - 0.03, 5.2, 0.08), board.darkened(0.05 * float((i * 5) % 4)))
		for i in 4:                                      # tall windows
			var p := o + z * (-d * 0.5 + 6.0 + i * 4.2) + x * (w * 0.5 + 0.05) * s
			box(p + Vector3.UP * 1.9, x, z, Vector3(0.08, 2.5, 1.2), Color(0.82, 0.80, 0.74))
			box(p + Vector3.UP * 2.0, x, z, Vector3(0.12, 2.3, 0.95), Color(0.18, 0.24, 0.32))
	for s: float in [-1.0, 1.0]:                        # the roof
		for i in 7:
			var k0 := i / 7.0
			var k1 := (i + 1) / 7.0
			st.set_color(tin.darkened(0.05 * float(i % 3)))
			var a := o + x * (w * 0.5 + 0.8) * (1.0 - k0) * s + Vector3.UP * (5.3 + 5.4 * k0 + 0.05)
			var b := o + x * (w * 0.5 + 0.8) * (1.0 - k1) * s + Vector3.UP * (5.3 + 5.4 * k1)
			var e := z * (d * 0.5 + 0.6)
			quad(a - e * s, a + e * s, b + e * s, b - e * s)
			quad(b - e * s, b + e * s, a + e * s, a - e * s)
		st.set_color(board.darkened(0.1))
		for p: Vector3 in [o - x * w * 0.5 + z * d * 0.5 * s + Vector3.UP * 5.5, o + x * w * 0.5 + z * d * 0.5 * s + Vector3.UP * 5.5, o + z * d * 0.5 * s + Vector3.UP * 10.6]:
			st.add_vertex(p)
		for p: Vector3 in [o + x * w * 0.5 + z * d * 0.5 * s + Vector3.UP * 5.5, o - x * w * 0.5 + z * d * 0.5 * s + Vector3.UP * 5.5, o + z * d * 0.5 * s + Vector3.UP * 10.6]:
			st.add_vertex(p)
	var t := o - z * (d * 0.5 + 0.6)                      # the tower, over the door (it looks north, to the road)
	for i in 30:
		box(t + Vector3.UP * (-0.4 + i * 0.4), x, z, Vector3(4.6 - i * 0.03, 0.4, 4.0 - i * 0.03), board.darkened(0.04 * float(i % 3)))
	box(t - z * 2.03 + Vector3.UP * 0.35, x, z, Vector3(2.0, 2.9, 0.08), PLANK)
	box(t - z * 2.07 + Vector3.UP * 0.35, x, z, Vector3(0.06, 2.9, 0.08), DARK)
	for s: float in [-1.0, 1.0]:
		box(t - z * 1.7 * s + Vector3.UP * 9.3, x, z, Vector3(1.4, 1.5, 0.4), DARK)
	for i in 8:                                          # a tin cap and a cross
		box(t + Vector3.UP * (11.6 + i * 0.5), x, z, Vector3(4.6 * (1.0 - i / 8.6), 0.5, 4.2 * (1.0 - i / 8.6)), tin.darkened(0.04 * float(i % 2)))
	beam(t + Vector3.UP * 15.4, t + Vector3.UP * 17.4, 0.06, Color(0.75, 0.60, 0.24))
	beam(t + Vector3.UP * 16.7 - x * 0.5, t + Vector3.UP * 16.7 + x * 0.5, 0.05, Color(0.75, 0.60, 0.24))
	for i in 3:
		blocks.append([t.x - 1.5 + i * 1.5, t.z - 1.0, 1.3])


## Dąbrowa's own wall: a bank of earth, sharpened stakes, a watch tower either side of the way in (the south)
func _stockade() -> void:
	var n := 150
	for i in n:
		var a := TAU * i / n
		if absf(angle_difference(a, PI * 0.5)) < 0.075:
			continue
		var g := ground(DABROWA.x + cos(a) * RING, DABROWA.y + sin(a) * RING * 0.86)
		var d := Vector3(cos(a), 0, sin(a))
		beam(g - Vector3.UP * 0.4, g + Vector3.UP * (2.2 + 0.12 * float((i * 7) % 5)), 0.13, LOG.darkened(0.05 * float(i % 4)))
		beam(g + d.cross(Vector3.UP) * 1.2 - Vector3.UP * 0.4, g + d.cross(Vector3.UP) * 1.2 + Vector3.UP * (2.1 + 0.12 * float((i * 5) % 5)), 0.12, LOG.darkened(0.05 * float((i + 2) % 4)))
		box(g + d * 0.9 - Vector3.UP * 0.7, d.cross(Vector3.UP), d, Vector3(2.7, 1.5, 1.5), Color(0.34, 0.27, 0.18))
		blocks.append([g.x, g.z, 1.3])
	for s: float in [-9.0, 9.0]:
		_tower(Vector2(DABROWA.x + s, DABROWA.y + RING * 0.86 - 5.0))


func _tower(at: Vector2) -> void:
	var t := ground(at.x, at.y)
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		beam(t + Vector3(q.x * 1.3, -0.3, q.y * 1.3), t + Vector3(q.x * 1.0, 6.6, q.y * 1.0), 0.10, LOG)
	box(t + Vector3.UP * 4.6, Vector3.RIGHT, Vector3.BACK, Vector3(2.8, 0.15, 2.8), PLANK)
	for q: Array in [[Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT]]:
		for s: float in [-1.0, 1.0]:
			box(t + q[1] * 1.3 * s + Vector3.UP * 4.75, q[0], q[1], Vector3(2.7, 0.9, 0.08), PLANK.darkened(0.15))
	for i in 5:
		box(t + Vector3.UP * (6.5 + i * 0.25), Vector3.RIGHT, Vector3.BACK, Vector3(3.6 * (1.0 - i / 5.6), 0.26, 3.6 * (1.0 - i / 5.6)), STRAW.darkened(0.05 * float(i % 2)))
	blocks.append([at.x, at.y, 1.6])


## Low fences of split rails in front of Lipówka's cottages, sunflowers over them
func _fences() -> void:
	_begin()
	for h: Array in town.old["houses"]:
		if h[0] != "cottage":
			continue
		var turn := deg_to_rad(h[5])
		var x := Vector3(cos(turn), 0, -sin(turn))
		var z := Vector3(sin(turn), 0, cos(turn))
		var c: Vector3 = Vector3(h[1], 0, h[2]) + z * (h[4] * 0.5 + 3.2)
		for i in 7:
			var p: Vector3 = c + x * (-7.0 + i * 1.5)
			if i in [4, 5] or town.pixel(0, p.x, p.z).r > 0.2:
				continue
			var g := ground(p.x, p.z)
			for k in 5:
				box(g + x * (k * 0.3) - Vector3.UP * 0.1, x, z, Vector3(0.12, 1.05 + 0.06 * float((k + i) % 3), 0.03), PLANK.lightened(0.05 * float(k % 3)))
			beam(g + Vector3.UP * 0.7, g + x * 1.5 + Vector3.UP * 0.7, 0.03, LOG)
			if i % 2 == 0:
				var s := g + z * -0.6 + x * 0.4
				var tall := 1.7 + 0.2 * float(i % 3)
				beam(s, s + Vector3.UP * tall, 0.02, Color(0.30, 0.42, 0.16))
				for k in 3:
					box(s + Vector3.UP * (0.5 + 0.35 * k), x.rotated(Vector3.UP, k * 2.0), z.rotated(Vector3.UP, k * 2.0), Vector3(0.45, 0.02, 0.22), Color(0.26, 0.40, 0.14))
				box(s + Vector3.UP * (tall - 0.16) + z * 0.05, x, z, Vector3(0.36, 0.36, 0.03), Color(0.92, 0.70, 0.10))
				box(s + Vector3.UP * (tall - 0.08) + z * 0.07, x, z, Vector3(0.19, 0.19, 0.04), Color(0.22, 0.13, 0.07))
	_finish(false)


func feast() -> void:
	pass


func prop(q: Array) -> void:
	if q[0] == "smoke":                                  # a cottage that has burned: the stove and the chimney are left, and smoke
		var o := ground(q[1].x, q[1].y)
		box(o, Vector3.RIGHT, Vector3.BACK, Vector3(1.4, 1.5, 1.2), Color(0.66, 0.62, 0.56))
		box(o + Vector3.UP * 1.5, Vector3.RIGHT, Vector3.BACK, Vector3(0.7, 3.4, 0.7), Color(0.58, 0.54, 0.48))
		for i in 12:
			var h := absi(hash([q[1], i]))
			beam(o + Vector3(float(h % 9) - 4.0, 0.1, float((h / 9) % 7) - 3.0), o + Vector3(float((h / 63) % 9) - 4.0, 0.3 + 0.15 * float(h % 5), float((h / 567) % 7) - 3.0), 0.12, DARK)
		blocks.append([q[1].x, q[1].y, 1.4])
		_finish()
		_fire(o + Vector3(2.0, 0, 1.0), true, 0.7)
	else:
		super.prop(q)
