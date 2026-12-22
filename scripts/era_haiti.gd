extends "res://scripts/old_town.gd"
## Saint-Domingue, 1802 and 1803 (the side quest, LEVEL-HAITI.md): the bay, the burned plantation, the camp in the hills and the fort on the ridge.
## Where everything stands comes from data/haiti.bin (tools/haiti.py: made up, not measured). Lives at /root/Town/EraHaiti.

const Trees := preload("res://scripts/battle/props_trees.gd")
const STONE := Color(0.56, 0.52, 0.45)
const CHAR := Color(0.075, 0.065, 0.06)
const THATCH := Color(0.50, 0.42, 0.24)
const LIGHT := {
	"day": {"zenith": Color(0.14, 0.38, 0.80), "horizon": Color(0.66, 0.82, 0.94), "haze": Color(0.78, 0.87, 0.94), "sky": 1.1, "ambient": 1.0, "sun": 2.6, "sun_col": Color(1.0, 0.96, 0.87), "elev": 58.0, "az": 170.0, "fog": 0.0004, "night": 0.0, "fire": 0.5},
	"dusk": {"zenith": Color(0.20, 0.24, 0.50), "horizon": Color(1.0, 0.56, 0.34), "haze": Color(0.84, 0.52, 0.42), "sky": 0.8, "ambient": 0.9, "sun": 1.6, "sun_col": Color(1.0, 0.58, 0.32), "elev": 7.0, "az": 75.0, "fog": 0.0010, "night": 0.45, "fire": 1.5},
	"night": {"zenith": Color(0.03, 0.06, 0.15), "horizon": Color(0.11, 0.15, 0.26), "haze": Color(0.09, 0.12, 0.21), "sky": 0.45, "ambient": 2.1, "sun": 0.7, "sun_col": Color(0.62, 0.74, 1.0), "elev": 48.0, "az": 210.0, "fog": 0.0012, "night": 1.0, "fire": 2.5},
	"dawn": {"zenith": Color(0.24, 0.40, 0.70), "horizon": Color(1.0, 0.76, 0.54), "haze": Color(0.92, 0.76, 0.64), "sky": 0.95, "ambient": 0.95, "sun": 2.0, "sun_col": Color(1.0, 0.80, 0.56), "elev": 13.0, "az": -70.0, "fog": 0.0011, "night": 0.12, "fire": 1.0},
}


func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for i in _fires.size():
		_fires[i].light_energy = float(_now.get("fire", 1.0)) * float(_fires[i].get_meta("size")) * (0.86 + 0.10 * sin(t * 9.0 + i * 2.1) + 0.07 * sin(t * 23.0 + i))


func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = LIGHT.get(h, LIGHT["day"])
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


func build() -> void:
	_begin()
	var fires: Array = []
	for h: Array in town.old["houses"]:
		var turn := deg_to_rad(h[5])
		var o := ground(h[1], h[2])
		var x := Vector3(cos(turn), 0, -sin(turn))
		var z := Vector3(sin(turn), 0, cos(turn))
		match h[0]:
			"store", "house": _wooden(o, x, z, h[3], h[4], h[0] == "store")
			"hut": _hut(o, x, z, h[3], h[4])
			"camp":
				_shelter(o, x, z)
			"great":
				_great(o, x, z, h[3], h[4])
				fires.append(o + x * 6.0 + z * 2.0)
			"boiling": _boiling(o, x, z, h[3], h[4])
			"mill": _mill(o)
			"blockhouse": _fort(o)
	for i in 5:                                        # posts under the jetty, and what's been landed on the beach
		for s: float in [-2.3, 2.3]:
			beam(Vector3(s, -6.0, -340.0 - i * 12.0), Vector3(s, 3.0, -340.0 - i * 12.0), 0.16, LOG)
	_ship(Vector3(34.0, 0.0, -430.0))
	_finish()
	_cane()
	for f: Vector3 in fires:
		_fire(f, true, 0.9)
	for f: Vector2 in [Vector2(-208, 198), Vector2(8, -28), Vector2(384, -34)]:
		_fire(ground(f.x, f.y), true, 1.0)
	flag(ground(391.0, -46.0), 9.0, [Color(0.10, 0.16, 0.42), Color(0.90, 0.89, 0.85), Color(0.72, 0.10, 0.12)])
	flag(ground(6.0, -300.0), 8.0, [Color(0.10, 0.16, 0.42), Color(0.90, 0.89, 0.85), Color(0.72, 0.10, 0.12)])
	set_hour(Settings.arg("hour", "day"))


## The Haitians' own: blue and red. They made it from the French one by tearing out the white
func banner(at: Vector3, tall: float) -> void:
	flag(at, tall, [Color(0.10, 0.18, 0.50), Color(0.76, 0.08, 0.12)])


func flag(at: Vector3, tall: float, cols: Array) -> void:
	_begin()
	beam(at - Vector3.UP * 0.4, at + Vector3.UP * tall, 0.06, LOG)
	var w := 2.4 / cols.size()
	for i in cols.size():
		for k in 3:
			var u := (i * w + k * w / 3.0)
			box(at + Vector3(0.1 + u + w / 6.0, tall - 1.7 - 0.05 * sin(u * 3.0), 0.12 * sin(u * 2.6)), Vector3.RIGHT.rotated(Vector3.UP, 0.25 * cos(u * 2.6)), Vector3.BACK.rotated(Vector3.UP, 0.25 * cos(u * 2.6)), Vector3(w / 3.0 + 0.02, 1.5, 0.03), cols[i])
	_finish(false)


## A house of painted boards on low stone feet, shutters, a hipped roof of shingles, a gallery in front
func _wooden(o: Vector3, x: Vector3, z: Vector3, w: float, d: float, store: bool) -> void:
	var c: Color = [Color(0.72, 0.66, 0.52), Color(0.52, 0.62, 0.62), Color(0.70, 0.54, 0.44)][absi(hash(o)) % 3]
	var tall := 4.4 if store else 3.3
	box(o - Vector3.UP * 0.8, x, z, Vector3(w + 0.3, 1.2, d + 0.3), STONE)
	for i in int(tall / 0.28):                          # boards, one over the other
		box(o + Vector3.UP * (0.4 + i * 0.28), x, z, Vector3(w - 0.03 * float(i % 2), 0.28, d - 0.03 * float(i % 2)), c.darkened(0.03 * float(i % 3)))
	for s: float in [-1.0, 1.0]:
		for i in int(w / 2.6):
			var p := o + x * (-w * 0.5 + 1.4 + i * 2.6) + z * (d * 0.5 + 0.02) * s
			var door := i == int(w / 5.2)
			box(p + Vector3.UP * (0.45 if door else 1.35), x, z, Vector3(1.1, 2.1 if door else 1.2, 0.08), DARK.lightened(0.06) if door else Color(0.20, 0.34, 0.30))
			if not door:
				for e: float in [-0.75, 0.75]:
					box(p + x * e + Vector3.UP * 1.35, x, z, Vector3(0.42, 1.2, 0.10), Color(0.24, 0.42, 0.36))
	_hip(o + Vector3.UP * (0.4 + tall), x, z, w + 1.2, d + 1.2, 2.2, Color(0.42, 0.33, 0.26))
	box(o + z * (d * 0.5 + 1.1) - Vector3.UP * 0.5, x, z, Vector3(w, 0.8, 2.2), PLANK)
	for i in int(w / 3.0) + 1:
		var p := o + z * (d * 0.5 + 2.0) + x * (-w * 0.5 + 0.2 + i * (w - 0.4) / int(w / 3.0))
		beam(p, p + Vector3.UP * 3.0, 0.07, LOG.lightened(0.2))
	st.set_color(Color(0.42, 0.33, 0.26).darkened(0.1))
	var a := o + z * (d * 0.5) + Vector3.UP * 3.5
	var b := o + z * (d * 0.5 + 2.5) + Vector3.UP * 2.9
	quad(b - x * (w * 0.5 + 0.3), b + x * (w * 0.5 + 0.3), a + x * (w * 0.5 + 0.3), a - x * (w * 0.5 + 0.3))
	quad(a - x * (w * 0.5 + 0.3), a + x * (w * 0.5 + 0.3), b + x * (w * 0.5 + 0.3), b - x * (w * 0.5 + 0.3))


func _hip(o: Vector3, x: Vector3, z: Vector3, w: float, d: float, up: float, c: Color) -> void:
	var r := maxf(0.05, (w - d) * 0.5)
	var e := [o - x * w * 0.5 + z * d * 0.5, o + x * w * 0.5 + z * d * 0.5, o + x * w * 0.5 - z * d * 0.5, o - x * w * 0.5 - z * d * 0.5]
	var a := o - x * r + Vector3.UP * up
	var b := o + x * r + Vector3.UP * up
	st.set_color(c)
	quad(e[0], e[1], b, a)
	quad(e[2], e[3], a, b)
	st.set_color(c.darkened(0.10))
	for t: Array in [[e[1], e[2], b], [e[3], e[0], a]]:
		for p: Vector3 in t:
			st.add_vertex(p)
	box(o - Vector3.UP * 0.12, x, z, Vector3(w, 0.12, d), c.darkened(0.35))


## Where the enslaved people lived: mud on sticks, a roof of cane leaves, one door, no window
func _hut(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var c := Color(0.50, 0.38, 0.26).darkened(0.05 * float(absi(hash(o)) % 4))
	box(o - Vector3.UP * 0.4, x, z, Vector3(w, 2.5, d), c)
	box(o + z * (d * 0.5 + 0.01), x, z, Vector3(0.85, 1.7, 0.06), DARK)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			beam(o + x * w * 0.5 * s + z * d * 0.5 * e - Vector3.UP * 0.4, o + x * w * 0.5 * s + z * d * 0.5 * e + Vector3.UP * 2.2, 0.08, LOG)
	_hip(o + Vector3.UP * 2.1, x, z, w + 1.3, d + 1.3, 1.9, THATCH.darkened(0.06 * float(absi(hash(o)) % 3)))


## In the hills: poles and palm leaves, open in front
func _shelter(o: Vector3, x: Vector3, z: Vector3) -> void:
	for s: float in [-2.0, 2.0]:
		beam(o + x * s + z * 1.6 - Vector3.UP * 0.4, o + x * s + z * 1.6 + Vector3.UP * 2.3, 0.07, LOG)
		beam(o + x * s + z * 1.6 + Vector3.UP * 2.3, o + x * s - z * 1.7 + Vector3.UP * 0.1, 0.06, LOG)
	for i in 9:
		var p := o + x * (-2.2 + i * 0.55)
		for q: Array in [[THATCH.lerp(Color(0.24, 0.36, 0.14), 0.12 * float(i % 5)), 1.0], [THATCH.darkened(0.3), -1.0]]:
			st.set_color(q[0])
			var a := p + z * 1.9 + Vector3.UP * (2.42 + 0.05 * float(i % 2))
			var b := p - z * 1.8 + Vector3.UP * (0.06 + 0.05 * float(i % 2))
			if q[1] > 0.0:
				quad(b, b + x * 0.6, a + x * 0.6, a)
			else:
				quad(a, a + x * 0.6, b + x * 0.6, b)
	box(o + Vector3.UP * 0.02, x, z, Vector3(3.4, 0.10, 1.6), Color(0.62, 0.52, 0.34))


## The planter's great house, burned in the rising: broken walls you can walk between, black beams
func _great(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	box(o - Vector3.UP * 1.0, x, z, Vector3(w + 1.0, 1.25, d + 1.0), STONE)
	var wall := func(a: Vector3, b: Vector3, gap: int) -> void:
		var n := int(a.distance_to(b) / 1.3)
		var u := (b - a) / n
		var ux := u.normalized()
		var uz := ux.cross(Vector3.UP)
		for i in n:
			var h := absi(hash([a.snapped(Vector3.ONE), i]))
			if i == gap or i == gap + 1:
				continue
			var tall := 1.0 + 0.45 * float(h % 8)
			var c := Color(0.74, 0.68, 0.58).lerp(CHAR, 0.12 * float(h % 5))
			if i % 3 == 1:                              # under a window
				box(a + u * (i + 0.5) + Vector3.UP * 0.2, ux, uz, Vector3(u.length() + 0.01, 0.9, 0.42), c)
			else:
				box(a + u * (i + 0.5) + Vector3.UP * 0.2, ux, uz, Vector3(u.length() + 0.01, tall, 0.42), c)
				box(a + u * (i + 0.5) + Vector3.UP * (0.2 + tall), ux, uz, Vector3(u.length() * 0.7, 0.25, 0.40), CHAR)
			var p := a + u * (i + 0.5)
			blocks.append([p.x, p.z, 0.7])
	var c0 := o - x * w * 0.5 - z * d * 0.5
	var c1 := o + x * w * 0.5 - z * d * 0.5
	var c2 := o + x * w * 0.5 + z * d * 0.5
	var c3 := o - x * w * 0.5 + z * d * 0.5
	wall.call(c0, c1, 12)
	wall.call(c1, c2, 5)
	wall.call(c2, c3, 9)
	wall.call(c3, c0, 5)
	for i in 9:                                         # what's left of the roof
		var h := absi(hash([i, "beam"]))
		var p := o + x * (float(h % 20) - 10.0) + z * (float((h / 20) % 10) - 5.0) + Vector3.UP * 0.4
		beam(p, p + Vector3(float(h % 7) - 3.0, 0.6 + float(h % 4), float(h % 5) - 2.0), 0.14, CHAR)
	box(o - x * 8.0 + Vector3.UP * 0.2, x, z, Vector3(1.6, 7.0, 1.2), Color(0.50, 0.30, 0.24))          # the chimney still stands
	blocks.append([(o - x * 8.0).x, (o - x * 8.0).z, 1.2])


## The boiling house: a long stone shed, one side open, a row of copper kettles over the fires
func _boiling(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	box(o - z * d * 0.5 - Vector3.UP * 0.5, x, z, Vector3(w, 3.6, 0.5), STONE)
	for s: float in [-1.0, 1.0]:
		box(o + x * w * 0.5 * s - Vector3.UP * 0.5, x, z, Vector3(0.5, 3.6, d), STONE.darkened(0.06))
	for i in 5:
		var p := o + z * d * 0.5 + x * (-w * 0.5 + 0.3 + i * (w - 0.6) / 4.0)
		box(p - Vector3.UP * 0.5, x, z, Vector3(0.5, 3.6, 0.5), STONE)
		blocks.append([p.x, p.z, 0.5])
	box(o - z * 2.2 - Vector3.UP * 0.4, x, z, Vector3(w - 3.0, 1.3, 1.9), STONE.darkened(0.15))
	for i in 5:
		var p := o - z * 2.2 + x * (-6.4 + i * 3.2) + Vector3.UP * 0.88
		_barrel(p, 0.72 - i * 0.06, 0.32)
	_hip(o + Vector3.UP * 3.1, x, z, w + 1.4, d + 1.4, 2.8, Color(0.46, 0.27, 0.20))
	box(o + x * (w * 0.5 + 1.0) - Vector3.UP * 0.5, x, z, Vector3(1.5, 9.0, 1.5), Color(0.50, 0.30, 0.24))
	for i in 15:
		var p := o - z * d * 0.5 + x * (-w * 0.5 + i * w / 14.0)
		blocks.append([p.x, p.z, 0.7])
		if i % 2 == 0:
			var q := o - z * 2.2 + x * (-w * 0.5 + 1.5 + i * (w - 3.0) / 14.0)
			blocks.append([q.x, q.z, 1.0])
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var p := o + x * w * 0.5 * s + z * (-d * 0.5 + i * d / 5.0)
			blocks.append([p.x, p.z, 0.7])
	blocks.append([(o + x * (w * 0.5 + 1.0)).x, (o + x * (w * 0.5 + 1.0)).z, 1.1])


## The mill that crushed the cane: three iron rollers on a round stone floor, a long beam that people or mules pushed round
func _mill(o: Vector3) -> void:
	for i in 20:
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		st.set_color(STONE.darkened(0.04 * float(i % 3)))
		for p: Vector3 in [o + Vector3.UP * 0.32, o + Vector3(cos(a), 0, sin(a)) * 4.2 + Vector3.UP * 0.30, o + Vector3(cos(b), 0, sin(b)) * 4.2 + Vector3.UP * 0.30]:
			st.add_vertex(p)
		box(o + Vector3(cos(a + 0.157), 0, sin(a + 0.157)) * 4.2 - Vector3.UP * 0.5, Vector3(-sin(a + 0.157), 0, cos(a + 0.157)), Vector3(cos(a + 0.157), 0, sin(a + 0.157)), Vector3(1.36, 0.82, 0.3), STONE)
	for i in 3:
		_barrel(o + Vector3(-0.62 + i * 0.62, 0.4, 0), 0.30, 1.5)
	box(o + Vector3(0, 1.95, 0), Vector3.RIGHT, Vector3.BACK, Vector3(2.4, 0.22, 0.5), LOG)
	for s: float in [-1.1, 1.1]:
		beam(o + Vector3(s, 0.2, 0), o + Vector3(s, 2.2, 0), 0.12, LOG)
	beam(o + Vector3(0, 2.1, 0), o + Vector3(0, 3.1, 0), 0.13, LOG)
	beam(o + Vector3(0, 3.0, 0), o + Vector3(4.6, 1.3, 1.6), 0.10, LOG)
	beam(o + Vector3(0, 3.0, 0), o + Vector3(-4.6, 1.3, -1.6), 0.10, LOG)
	for s: float in [-1.0, 1.0]:                       # the chains on the beam's ends
		for i in 6:
			box(o + Vector3(4.6 * s, 1.22 - i * 0.12, 1.6 * s), Vector3.RIGHT.rotated(Vector3.UP, i * 1.57), Vector3.BACK.rotated(Vector3.UP, i * 1.57), Vector3(0.09, 0.10, 0.03), Color(0.20, 0.19, 0.18))
	blocks.append([o.x, o.z, 1.6])


## The blockhouse on the ridge: a ring of earth and baskets, a timber house in it, a way in on the west side
func _fort(o: Vector3) -> void:
	for i in 34:
		var a := TAU * i / 34.0
		var d := Vector3(cos(a), 0, sin(a))
		if absf(angle_difference(a, PI)) < 0.24 or absf(angle_difference(a, 0.0)) < 0.16:
			continue
		var g := ground(o.x + d.x * 13.0, o.z + d.z * 13.0)
		_barrel(g - Vector3.UP * 0.2, 0.62, 1.35)
		_barrel(g + d * 1.25 - Vector3.UP * 0.4, 0.60, 1.05)
		box(g + d * 0.6 - Vector3.UP * 0.6, d.cross(Vector3.UP), d, Vector3(2.5, 1.5, 1.2), Color(0.42, 0.31, 0.20))
		blocks.append([g.x + d.x * 0.5, g.z + d.z * 0.5, 1.2])
	for i in 12:
		box(o + Vector3.UP * (i * 0.26 - 0.3), Vector3.RIGHT, Vector3.BACK, Vector3(6.4 - 0.05 * float(i % 2), 0.26, 6.4 - 0.05 * float((i + 1) % 2)), LOG.darkened(0.04 * float(i % 3)))
	for i in 9:
		box(o + Vector3.UP * (2.8 + i * 0.26), Vector3.RIGHT, Vector3.BACK, Vector3(7.8 - 0.05 * float(i % 2), 0.26, 7.8 - 0.05 * float((i + 1) % 2)), LOG.lightened(0.03 * float(i % 3)))
	for q: Array in [[Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT]]:
		for s: float in [-1.0, 1.0]:
			for e: float in [-2.2, 0.0, 2.2]:
				box(o + q[1] * 3.92 * s + q[0] * e + Vector3.UP * 3.9, q[0], q[1], Vector3(0.5, 0.28, 0.05), DARK)
	_hip(o + Vector3.UP * 5.2, Vector3.RIGHT, Vector3.BACK, 8.6, 8.6, 2.4, Color(0.40, 0.31, 0.24))
	box(o - Vector3.RIGHT * 3.24 - Vector3.UP * 0.2, Vector3.BACK, Vector3.RIGHT, Vector3(1.1, 2.1, 0.06), DARK)
	for i in 5:
		for j in 5:
			blocks.append([o.x - 3.0 + i * 1.5, o.z - 3.0 + j * 1.5, 0.8])


## The ship that brought you, at anchor off the jetty
func _ship(o: Vector3) -> void:
	var hull := Color(0.17, 0.12, 0.09)
	var half_ := [[-19.0, 1.2, 4.6], [-15.0, 4.0, 4.0], [-6.0, 4.9, 3.2], [6.0, 4.9, 3.2], [14.0, 3.4, 3.9], [20.0, 0.3, 4.8]]
	for i in half_.size() - 1:
		var a: Array = half_[i]
		var b: Array = half_[i + 1]
		for s: float in [-1.0, 1.0]:
			for q: Array in [[-2.0, 0.55, 1.0, 1.0, hull], [1.0, 1.0, 1.9, 1.0, Color(0.74, 0.62, 0.34)], [1.9, 1.0, 9.0, 1.0, hull.lightened(0.05)]]:
				var y1a: float = minf(q[2], a[2])
				var y1b: float = minf(q[2], b[2])
				var p0 := o + Vector3(a[0], q[0], a[1] * q[1] * s)
				var p1 := o + Vector3(b[0], q[0], b[1] * q[1] * s)
				var p2 := o + Vector3(b[0], y1b, b[1] * q[3] * s)
				var p3 := o + Vector3(a[0], y1a, a[1] * q[3] * s)
				st.set_color(q[4])
				quad(p0, p1, p2, p3)
				quad(p3, p2, p1, p0)
		st.set_color(PLANK)
		quad(o + Vector3(a[0], a[2] - 0.8, a[1]), o + Vector3(b[0], b[2] - 0.8, b[1]), o + Vector3(b[0], b[2] - 0.8, -b[1]), o + Vector3(a[0], a[2] - 0.8, -a[1]))
		quad(o + Vector3(a[0], a[2] - 0.8, -a[1]), o + Vector3(b[0], b[2] - 0.8, -b[1]), o + Vector3(b[0], b[2] - 0.8, b[1]), o + Vector3(a[0], a[2] - 0.8, a[1]))
	for m: Array in [[-10.0, 21.0], [1.0, 25.0], [12.0, 20.0]]:
		beam(o + Vector3(m[0], 2.0, 0), o + Vector3(m[0], m[1], 0), 0.24, LOG)
		for k in 3:                                      # the yards, with the sails rolled up on them
			var y: float = m[1] * (0.45 + k * 0.22)
			var w := 6.4 - k * 1.5
			beam(o + Vector3(m[0], y, -w), o + Vector3(m[0], y, w), 0.13, LOG)
			beam(o + Vector3(m[0] + 0.1, y - 0.3, -w * 0.9), o + Vector3(m[0] + 0.1, y - 0.3, w * 0.9), 0.24, Color(0.84, 0.80, 0.70))
		for s: float in [-4.6, 4.6]:
			beam(o + Vector3(m[0] - 1.5, 3.2, s), o + Vector3(m[0], m[1] * 0.9, 0), 0.04, DARK)
	beam(o + Vector3(19.0, 4.4, 0), o + Vector3(28.0, 8.0, 0), 0.2, LOG)


## The cane: taller than a man, in rows. The field by the great house was burned: only black stubs there
func _cane() -> void:
	for burned: bool in [false, true]:
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var r := RandomNumberGenerator.new()
		r.seed = 3
		for i in 7 if not burned else 4:
			var a := r.randf() * TAU
			var at := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.05, 0.45)
			var tall := r.randf_range(2.1, 2.9) if not burned else r.randf_range(0.2, 0.7)
			var lean := Vector3(r.randf_range(-0.3, 0.3), 0, r.randf_range(-0.3, 0.3)) * tall * 0.3
			var side := Vector3(cos(a + 1.0), 0, sin(a + 1.0)) * 0.03
			var c := Color(0.46, 0.50, 0.20).darkened(r.randf() * 0.25) if not burned else CHAR
			for q: Vector3 in [side, Vector3(-side.z, 0, side.x)]:
				for p: Array in [[at - q, c.darkened(0.4)], [at + q, c.darkened(0.4)], [at + lean + q + Vector3.UP * tall, c], [at - q, c.darkened(0.4)], [at + lean + q + Vector3.UP * tall, c], [at + lean - q + Vector3.UP * tall, c]]:
					s.set_color(p[1])
					s.set_normal(Vector3.UP)
					s.add_vertex(p[0])
			for k in 5 if not burned else 0:               # long leaves, bending over
				var b := r.randf() * TAU
				var out_ := Vector3(cos(b), 0, sin(b))
				var w := Vector3(-out_.z, 0, out_.x) * 0.045
				var p0 := at + lean * 0.8 + Vector3.UP * tall * r.randf_range(0.45, 0.95)
				var p1 := p0 + out_ * 0.45 + Vector3.UP * 0.42
				var p2 := p0 + out_ * 1.05 + Vector3.UP * 0.05
				var g := Color(0.30, 0.44, 0.13).lightened(r.randf() * 0.15)
				for p: Vector3 in [p0 - w, p0 + w, p1 + w, p0 - w, p1 + w, p1 - w, p1 - w, p1 + w, p2]:
					s.set_color(g)
					s.set_normal(Vector3.UP)
					s.add_vertex(p)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.9
		var mesh := s.commit()
		mesh.surface_set_material(0, m)
		var spots: Array[Transform3D] = []
		var fields: Array = town.old["fields"]
		for i in fields.size():
			if (i == 0) != burned:
				continue
			var poly := PackedVector2Array()
			var box_ := Rect2(fields[i][0][0], fields[i][0][1], 0, 0)
			for p: Array in fields[i]:
				poly.append(Vector2(p[0], p[1]))
				box_ = box_.expand(Vector2(p[0], p[1]))
			var z := box_.position.y
			while z < box_.end.y:
				var x := box_.position.x
				while x < box_.end.x:
					var p := Vector2(x + r.randf_range(-0.2, 0.2), z + r.randf_range(-0.2, 0.2))
					if Geometry2D.is_point_in_polygon(p, poly) and town.pixel(0, p.x, p.y).b > 0.7:
						spots.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.85, 1.12)), ground(p.x, p.y)))
					x += 1.25
				z += 2.0
		town._many(mesh, spots, 30.0, 170.0)
