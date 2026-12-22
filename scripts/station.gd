extends "res://scripts/landmarks.gd"
## The railway station as it is since October 2024, from the railway's own photographs: three blocks in dark frames, brick piers and slits of glass in the two wings, an open
## terrace between them behind slanting posts (you walk onto it from the platform), the clock and the town's name above it, a wall of plants on the southern end, and a car
## park where the old annex was. You can walk into the hall from the street. Today, 2027 and 2032 only (town.new_rynek()): the map's own station is the one from 1979.
## /root/Town/Station. Its own directions: s = along the front, southwards; d = in from the street; y = up. Sizes read off the photos.

const A := Vector2(438.7, 187.3)
const S := Vector2(-0.4513, 0.8924)
const D := Vector2(0.8924, 0.4513)
const LOW := 4.75                                         # the street, and the hall's floor
const HIGH := 8.45                                        # the platform, and the terrace's floor
const NORTH := -36.0
const SOUTH := 50.3
const MID := [-12.0, 24.0]                                # the middle block, from and to
const DEEP := 14.2
const HALL := [-6.0, 12.0, 8.0]                          # from, to, how deep
const DOOR := [0.8, 4.0]
const FRAME := Color(0.165, 0.18, 0.195)
const PLATE := Color(0.56, 0.57, 0.57)
const RUST := Color(0.27, 0.13, 0.08)
const POST := Color(0.34, 0.20, 0.14)
const PALE := Color(0.66, 0.66, 0.63)

var _s := {}                                              # "paint", "soft" (nothing to bump into), "brick", "glass", "clear", "glow" -> SurfaceTool
var _shine: Array[StandardMaterial3D] = []
var _wait := 0.0


## Is this place where the station of 1979 stood? (its walls and roofs are left out, and the ground there is made level)
static func here(x: float, z: float, more := 0.0) -> bool:
	var p := Vector2(x, z) - A
	var s := p.dot(S)
	var d := p.dot(D)
	return s > -41.0 - more and s < 66.6 + more and d > -4.5 - more and d < 15.5 + more


## The ground under it was a slope from the street to the platform: level now, for the hall and the car park
static func level_ground(town_: Node3D) -> void:
	for j in range(int((140.0 + 1200.0) / town_.cell), int((262.0 + 1200.0) / town_.cell)):
		for i in range(int((400.0 + 1200.0) / town_.cell), int((475.0 + 1200.0) / town_.cell)):
			var p := Vector2(i * town_.cell - town_.half, j * town_.cell - town_.half) - A
			var s := p.dot(S)
			var d := p.dot(D)
			if s > -36.5 and s < 64.5 and d > -0.5 and d < 11.6:
				town_.hgt[j * town_.n + i] = LOW - 0.03


## A piece of the map's walls or roofs without the old station: [from, to] corners to leave out
static func old_one(b: PackedByteArray, key: String) -> Array:
	var c := b.size() / 56
	var v := b.slice(0, c * 12).to_vector3_array()
	var col := b.slice(c * 40, c * 56).to_color_array()
	var out: Array = []
	for t in range(0, c, 3):
		if key.begins_with("wall_") and absf(col[t].a - 10.0 / 16.0) > 0.01:
			continue
		if here(v[t].x, v[t].z) and here(v[t + 1].x, v[t + 1].z) and here(v[t + 2].x, v[t + 2].z):
			if not out.is_empty() and out[-1][1] == t:
				out[-1][1] = t + 3
			else:
				out.append([t, t + 3])
	return out


## The car park, for the paths: [x, z, how wide]
static func opens() -> Array:
	var out: Array = []
	for s: float in [52.5, 55.5, 58.5, 61.5]:
		for d: float in [-1.0, 1.0, 3.0, 5.0]:
			var p := A + S * s + D * d
			out.append([p.x, p.y, 0.9])
	return out


static func at(s: float, d: float, y: float) -> Vector3:
	var p := A + S * s + D * d
	return Vector3(p.x, y, p.y)


func build() -> void:
	for k: String in ["paint", "soft", "brick", "glass", "clear", "glow"]:
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		t.set_smooth_group(-1)
		t.set_color(Color.WHITE)
		t.set_uv(Vector2.ZERO)                             # (every corner has one, the round bars' too)
		_s[k] = t
	_wing(NORTH, MID[0], false)
	_wing(MID[1], SOUTH, true)
	_middle()
	_ground_floor()
	_hall()
	_terrace()
	_plants()
	_car_park()
	_commit()


## A box from s0 to s1, d0 to d1, y0 to y1
func slab(what: String, s0: float, s1: float, d0: float, d1: float, y0: float, y1: float, col := Color.WHITE) -> void:
	var t: SurfaceTool = _s[what]
	t.set_color(col)
	var c := [at(s0, d0, y0), at(s1, d0, y0), at(s1, d1, y0), at(s0, d1, y0)]
	var u := Vector3.UP * (y1 - y0)
	var w := [s1 - s0, d1 - d0, s1 - s0, d1 - d0]
	var from := [s0, d0, s0, d0]
	for i in 4:
		var a: Vector3 = c[i]
		var b: Vector3 = c[(i + 1) % 4]
		_face(t, [a, b, b + u, a + u], from[i], y0, w[i], y1 - y0)
	_face(t, [c[0] + u, c[1] + u, c[2] + u, c[3] + u], s0, d0, s1 - s0, d1 - d0)
	_face(t, [c[3], c[2], c[1], c[0]], s0, d0, s1 - s0, d1 - d0)


func _face(t: SurfaceTool, q: Array, u: float, v: float, w: float, h: float) -> void:
	var uv := [Vector2(u, -v), Vector2(u + w, -v), Vector2(u + w, -v - h), Vector2(u, -v - h)]
	for i: int in [0, 2, 1, 0, 3, 2]:
		t.set_uv(uv[i])
		t.add_vertex(q[i])


func bar(what: String, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	_s[what].set_color(col)
	town._bar(_s[what], a, b, r)


## A wing: brick piers and slits of glass set back in a dark frame; on the platform's side, brick and big windows under an overhanging roof
func _wing(s0: float, s1: float, plants: bool) -> void:
	var top := 13.7
	slab("paint", s0, s1, 0.0, DEEP, 8.15, HIGH, FRAME)                   # the floor between, and its edge
	slab("paint", s0, s1, 0.0, 0.5, HIGH, 9.0, FRAME)
	slab("paint", s0, s1, -0.02, DEEP + 1.1, 12.9, top, FRAME)            # the roof
	for s: float in [s0, s1 - 0.55]:
		slab("paint", s, s + 0.55, 0.0, 1.2, 9.0, 12.9, FRAME)
	slab("paint", s0 + 0.3, s1 - 0.3, 1.0, 1.3, 9.0, 12.9, FRAME.darkened(0.4))
	var n := int((s1 - s0 - 1.1) / 3.0)
	var w := (s1 - s0 - 1.1) / n
	for i in n:
		var a := s0 + 0.55 + i * w
		slab("glass", a + 0.05, a + 0.95, 0.92, 1.0, 9.0, 12.9)
		slab("paint", a + 0.02, a + 0.09, 0.80, 1.0, 9.0, 12.9, FRAME)
		slab("paint", a + 0.91, a + 0.98, 0.80, 1.0, 9.0, 12.9, FRAME)
		slab("paint", a + 0.05, a + 0.95, 0.84, 1.0, 10.6, 10.68, FRAME)
		slab("brick", a + 0.98, a + w, 0.72, 1.0, 9.0, 12.9)
	# the platform's side
	n = int((s1 - s0) / 5.2)
	w = (s1 - s0) / n
	for i in n:
		var a := s0 + i * w
		slab("brick", a, a + w - 2.7, DEEP - 0.35, DEEP, HIGH - 0.4, 12.9)
		slab("glass", a + w - 2.7, a + w, DEEP - 0.22, DEEP - 0.12, HIGH + 0.25, 12.5)
		slab("paint", a + w - 2.7, a + w, DEEP - 0.35, DEEP - 0.02, HIGH - 0.4, HIGH + 0.25, FRAME)
		slab("paint", a + w - 2.7, a + w, DEEP - 0.35, DEEP - 0.02, 12.45, 12.9, FRAME)
		for k: float in [w - 2.7, w - 1.38, w - 0.06]:
			slab("paint", a + k, a + k + 0.07, DEEP - 0.27, DEEP - 0.06, HIGH, 12.9, FRAME)
	# the two ends
	var out := s1 if plants else s0
	var k := 1.0 if plants else -1.0
	if plants:
		slab("paint", out - 0.45, out - 0.12, 0.5, DEEP, 9.0, 12.9, Color(0.10, 0.14, 0.07))
		slab("paint", out - 0.5, out, 0.0, DEEP, HIGH, 9.0, FRAME)
		slab("paint", out - 0.5, out, 0.0, 0.95, 9.0, 12.9, FRAME)
		slab("paint", out - 0.5, out, DEEP - 0.6, DEEP, 9.0, 12.9, FRAME)
	else:
		slab("brick", out, out + 0.35, 0.9, DEEP, HIGH, 12.9)
		slab("paint", out - 0.02, out + 0.4, 0.0, DEEP, 8.15, HIGH, FRAME)
	slab("brick", (s0 if plants else s1) - 0.18 * k, (s0 if plants else s1) + 0.18 * k, 1.0, DEEP, HIGH, 12.9)        # towards the terrace
	slab("paint", s0 + 0.2, s1 - 0.2, 0.3, DEEP + 0.8, top, top + 0.06, Color(0.36, 0.37, 0.38))
	for i in 3:                                                            # what stands on a flat roof
		var a := lerpf(s0 + 4.0, s1 - 5.0, i / 2.0)
		slab("paint", a, a + 1.8, 6.0, 7.4, top, top + 0.9, PALE.darkened(0.15))


## The middle: the open terrace's roof, the clock and the name
func _middle() -> void:
	var a: float = MID[0]
	var b: float = MID[1]
	slab("paint", a, b, -0.8, DEEP, 8.15, HIGH, FRAME)
	slab("paint", a, b, -0.8, -0.45, HIGH, 8.95, FRAME)
	slab("paint", a, b, -0.45, DEEP, HIGH, HIGH + 0.012, Color(0.44, 0.43, 0.41))
	slab("paint", a, b, -0.82, DEEP + 1.4, 13.0, 14.75, FRAME)
	for s: float in [a, b - 0.5]:
		slab("paint", s, s + 0.5, -0.8, 1.0, HIGH, 13.0, FRAME)
	slab("paint", a + 0.5, b - 0.5, -0.3, DEEP + 1.2, 12.94, 13.0, Color(0.60, 0.60, 0.58))      # its ceiling, of metal sheets
	var i := a + 3.0
	while i < b:                                                           # the joints between the plates
		slab("soft", i, i + 0.025, -0.835, -0.8, 13.0, 14.75, FRAME.darkened(0.5))
		slab("soft", i, i + 0.025, -0.815, -0.8, 8.15, 8.95, FRAME.darkened(0.5))
		i += 3.0
	for side: float in [-1.0, 1.0]:                                        # the name, to the street and to the trains
		var l := Label3D.new()
		l.text = "Racibórz"
		l.font_size = 200
		l.pixel_size = 0.0068
		l.outline_size = 12
		l.outline_modulate = Color(0.93, 0.94, 0.96)
		l.modulate = Color(0.95, 0.96, 0.98)
		l.shaded = false
		l.position = at(9.0, -0.86, 13.87) if side < 0.0 else at(7.0, DEEP + 1.44, 13.87)
		var n := D * side
		l.rotation.y = atan2(n.x, n.y)
		l.visibility_range_end = 400.0
		add_child(l)
	var c := at(-4.0, -0.88, 13.87)                                        # the clock: twelve marks and two hands
	var x := Vector3(S.x, 0, S.y)
	for h in 12:
		var r := x * sin(TAU * h / 12.0) + Vector3.UP * cos(TAU * h / 12.0)
		bar("glow", c + r * 0.52, c + r * 0.74, 0.055 if h % 3 == 0 else 0.035, Color.WHITE)
	bar("glow", c, c + (x * sin(1.05) + Vector3.UP * cos(1.05)) * 0.40, 0.04, Color.WHITE)
	bar("glow", c, c + (x * sin(-1.0) + Vector3.UP * cos(-1.0)) * 0.60, 0.03, Color.WHITE)


## Set back under the overhang: glass in dark bars, a doorway in a dark frame, plates with holes in them at the southern end
func _ground_floor() -> void:
	var y1 := 8.15
	var s := NORTH
	while s < SOUTH - 0.1:
		var e := minf(s + 1.6, SOUTH)
		if s >= 40.0 or s < NORTH + 6.0:
			slab("paint", s, e - 0.02, 1.98, 2.2, LOW - 0.6, y1, PLATE)
			slab("soft", s, e - 0.02, 1.95, 1.98, LOW - 0.1, LOW + 0.45, FRAME)
		elif e <= DOOR[0] + 0.01 or s >= DOOR[1] - 0.01:
			var hall := s >= HALL[0] - 0.01 and e <= HALL[1] + 0.01
			slab("clear" if hall else "glass", s, e, 2.05, 2.1, LOW, y1)
		if s < DOOR[0] + 0.1 or s > DOOR[1] - 0.1:
			slab("soft", s - 0.04, s + 0.04, 1.96, 2.16, LOW, y1, FRAME)
		s = e
	slab("paint", NORTH, DOOR[0], 1.95, 2.2, LOW - 0.6, LOW + 0.12, FRAME)
	slab("paint", DOOR[1], SOUTH, 1.95, 2.2, LOW - 0.6, LOW + 0.12, FRAME)
	slab("paint", DOOR[0], DOOR[1], 1.95, 2.2, LOW + 2.7, y1, FRAME)
	for q: float in [DOOR[0] - 0.8, DOOR[1] + 0.4]:                        # the frame round the way in, out to the street
		slab("paint", q, q + 0.4, -1.6, 2.0, LOW - 0.6, LOW + 3.0, FRAME)
	slab("paint", DOOR[0] - 0.8, DOOR[1] + 0.8, -1.6, 2.0, LOW + 3.0, LOW + 3.35, FRAME)
	for q: float in [-24.0, -12.0, 13.0, 24.0, 33.0, 40.0]:                # what holds the upper floor up
		slab("paint", q - 0.35, q + 0.35, 0.3, 1.0, LOW - 0.6, y1, PLATE.darkened(0.25))
	slab("paint", NORTH, NORTH + 0.3, 2.0, DEEP, LOW - 0.6, y1, PLATE)
	slab("paint", SOUTH - 0.3, SOUTH, 2.0, DEEP, LOW - 0.6, y1, PLATE)
	slab("soft", SOUTH - 0.32, SOUTH + 0.03, 2.0, DEEP, LOW - 0.1, LOW + 0.45, FRAME)
	for i in 5:
		slab("glow", lerpf(-30.0, 46.0, i / 4.0) - 0.5, lerpf(-30.0, 46.0, i / 4.0) + 0.5, 0.9, 1.05, 8.12, 8.15)


## The hall: pale tiles, a wall of rusty steel with the ticket windows, the boards, rows of seats
func _hall() -> void:
	var a: float = HALL[0]
	var b: float = HALL[1]
	var e: float = HALL[2]
	var top := 8.05
	slab("paint", a, b, 0.6, e, LOW - 0.3, LOW + 0.02, Color(0.62, 0.60, 0.56))
	slab("paint", a - 0.2, a, 2.1, e, LOW, top, Color(0.86, 0.86, 0.85))
	slab("paint", b, b + 0.2, 2.1, e, LOW, top, RUST)
	slab("paint", a, b, e, e + 0.2, LOW, top, Color(0.84, 0.84, 0.83))
	slab("paint", a, b, 2.1, e, top - 0.35, top - 0.3, Color(0.88, 0.88, 0.87))
	for i in 4:
		slab("glow", a + 2.0 + i * 4.4, a + 3.4 + i * 4.4, 3.9, 4.3, top - 0.37, top - 0.35)
		slab("glow", a + 2.0 + i * 4.4, a + 3.4 + i * 4.4, 6.4, 6.8, top - 0.37, top - 0.35)
	for i in 2:                                                            # the ticket windows
		var d := 3.0 + i * 2.6
		slab("glass", b - 0.03, b + 0.02, d, d + 2.0, LOW + 1.0, LOW + 2.4)
		slab("paint", b - 0.35, b, d - 0.1, d + 2.1, LOW + 0.88, LOW + 1.0, FRAME)
		_sign("KASA %d" % (i + 1), at(b - 0.06, d + 1.0, LOW + 2.65), Vector2(-S.x, -S.y), 60, Color.WHITE)
	for i in 2:                                                            # what leaves, what comes
		var s := 0.6 + i * 3.6
		slab("paint", s, s + 3.0, e - 0.12, e, LOW + 1.85, LOW + 2.95, Color(0.04, 0.05, 0.08))
		_sign(["ODJAZDY", "PRZYJAZDY"][i], at(s + 1.5, e - 0.15, LOW + 2.72), -D, 40, Color(1.0, 0.85, 0.35))
		_sign([" 7:42   Katowice      1\n 8:05   Rybnik          2\n 8:31   Chałupki       1\n 9:10   Wrocław      2", " 7:38   Chałupki       2\n 8:02   Katowice      1\n 8:55   Wrocław      1\n 9:06   Rybnik          2"][i],
			at(s + 1.5, e - 0.15, LOW + 2.24), -D, 25, Color(0.95, 0.97, 1.0))
	for r in 2:
		for i in 4:                                                        # black seats on steel
			var s := -3.6 + i * 0.62
			var d := 4.6 + r * 0.75
			slab("soft", s, s + 0.55, d, d + 0.5, LOW + 0.42, LOW + 0.47, Color(0.05, 0.05, 0.055))
			slab("soft", s, s + 0.55, d + (0.46 if r == 0 else -0.02), d + (0.52 if r == 0 else 0.04), LOW + 0.45, LOW + 0.95, Color(0.05, 0.05, 0.055))
		slab("soft", -3.6, -1.2, 4.8 + r * 0.75, 4.88 + r * 0.75, LOW + 0.34, LOW + 0.42, PALE)
	slab("paint", -3.5, -1.3, 4.75, 5.7, LOW, LOW + 0.34, Color(0.10, 0.10, 0.105))
	for i in 3:                                                            # paper, plastic, glass
		slab("paint", a + 0.1, a + 0.6, 3.2 + i * 0.55, 3.7 + i * 0.55, LOW, LOW + 1.0, [Color(0.20, 0.36, 0.62), Color(0.72, 0.60, 0.12), Color(0.18, 0.46, 0.24)][i])
	var o := OmniLight3D.new()
	o.position = at(3.0, 5.0, LOW + 2.4)
	o.omni_range = 13.0
	o.light_energy = 2.6
	o.light_color = Color(1.0, 0.95, 0.86)
	o.distance_fade_enabled = true
	o.distance_fade_begin = 60.0
	add_child(o)


func _sign(text: String, p: Vector3, n: Vector2, size: int, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0052
	l.modulate = col
	l.outline_size = 0
	l.shaded = false
	l.position = p
	l.rotation.y = atan2(n.x, n.y)
	l.visibility_range_end = 45.0
	add_child(l)


## The summer waiting room upstairs, open to the platform: brick pillars, slanting posts, tubs, benches, lamps with six sides
func _terrace() -> void:
	var a: float = MID[0]
	var b: float = MID[1]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	for i in 5:
		var s := lerpf(a + 2.6, b - 2.6, i / 4.0)
		slab("brick", s - 0.7, s + 0.7, 0.2, 1.6, HIGH, 12.94)
		if i in [1, 2, 3]:
			slab("brick", s - 0.7, s + 0.7, 11.4, 12.8, HIGH, 12.94)
	var s_ := a + 0.8
	while s_ < b - 0.8:                                                    # the posts lean this way and that, and some of them cross
		var lean := rng.randf_range(-0.75, 0.75)
		bar("soft", at(s_, -0.35, HIGH), at(s_ + lean, -0.35, 13.0), 0.065, POST)
		if rng.randf() < 0.3:
			bar("soft", at(s_ + lean * 0.9, -0.22, HIGH), at(s_ - lean * 0.4, -0.22, 13.0), 0.065, POST)
		s_ += rng.randf_range(0.65, 1.15)
	slab("clear", a + 0.5, b - 0.5, -0.08, -0.05, HIGH, HIGH + 1.15)
	for i in 14:                                                           # tubs of pale concrete along the glass
		var s := lerpf(a + 1.0, b - 2.0, i / 13.0)
		if absf(fposmod(s - a - 2.6 + 3.85, 7.7) - 3.85) > 1.7:
			slab("paint", s, s + 1.0, 0.1, 0.7, HIGH, HIGH + 0.62, PALE)
			_bush(rng, s + 0.5, 0.4, HIGH + 0.6, 0.42, 14)
	slab("paint", 2.0, 11.0, 5.6, 8.0, HIGH, HIGH + 0.5, PALE)             # the long bed in the middle
	for i in 9:
		_bush(rng, 2.6 + i * 0.98, 6.8, HIGH + 0.5, 0.7, 26)
	for q: Array in [[-6.0, 6.4], [15.5, 6.4], [-6.0, 9.4], [15.5, 9.4]]:
		slab("paint", q[0], q[0] + 1.9, q[1], q[1] + 0.5, HIGH + 0.40, HIGH + 0.46, Color(0.09, 0.09, 0.095))
		slab("soft", q[0], q[0] + 1.9, q[1] + 0.46, q[1] + 0.52, HIGH + 0.44, HIGH + 0.92, Color(0.09, 0.09, 0.095))
		for k: float in [0.1, 1.74]:
			slab("soft", q[0] + k, q[0] + k + 0.06, q[1], q[1] + 0.5, HIGH, HIGH + 0.42, FRAME)
	for i in 6:
		var c := at(a + 4.0 + (i % 3) * 14.0, 4.4 if i < 3 else 9.6, 12.88)
		for k in 6:
			var p := c + Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0)) * 1.15
			var q := c + Vector3(cos(TAU * (k + 1) / 6.0), 0, sin(TAU * (k + 1) / 6.0)) * 1.15
			bar("glow", p, q, 0.045, Color.WHITE)


func _bush(rng: RandomNumberGenerator, s: float, d: float, y: float, r: float, n: int) -> void:
	for i in n:
		var p := at(s + rng.randf_range(-r, r), d + rng.randf_range(-r, r) * 0.55, y + rng.randf_range(0.0, r * 0.9))
		_leaf(rng, p, Vector3(rng.randf_range(-1, 1), rng.randf_range(0.2, 1), rng.randf_range(-1, 1)).normalized(), 0.13, Color(0.15, 0.27, 0.10).lerp(Color(0.32, 0.42, 0.17), rng.randf()))


func _leaf(rng: RandomNumberGenerator, p: Vector3, n: Vector3, r: float, col: Color) -> void:
	var x := n.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized() * r
	var z := n.cross(x)
	_s["soft"].set_color(col)
	_face(_s["soft"], [p - x, p - z * 0.6, p + x, p + z * 0.6], 0, 0, 1, 1)


## The southern end: about sixty square metres of plants, in slanting bands of green, ochre and red
func _plants() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 500
	var n := Vector3(S.x, 0, S.y)
	for i in 4200:
		var d := rng.randf_range(0.98, DEEP - 0.62)
		var y := rng.randf_range(9.03, 12.88)
		var k := d - (y - 9.0) * 0.55 + rng.randf_range(-0.25, 0.25)          # which band: they lean
		var col := Color(0.38, 0.46, 0.12)
		if k > 5.6 and k < 7.6:
			col = Color(0.50, 0.34, 0.13)
		elif k >= 7.6 and k < 8.3 or k > 9.2 and k < 9.6:
			col = Color(0.58, 0.12, 0.12)
		elif k >= 8.3 and k < 10.6:
			col = Color(0.42, 0.38, 0.14)
		_leaf(rng, at(SOUTH - 0.12 + rng.randf_range(0.0, 0.14), d, y), (n + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.2, 0.9), rng.randf_range(-0.6, 0.6))).normalized(), rng.randf_range(0.09, 0.17), col * rng.randf_range(0.7, 1.2))


## Where the old annex was: paving, bays, and the concrete wall that holds the platform up
func _car_park() -> void:
	slab("paint", SOUTH, 65.3, 8.2, 14.6, LOW - 0.6, HIGH + 0.02, Color(0.55, 0.55, 0.54))
	slab("soft", SOUTH, 65.3, 8.15, 8.2, HIGH - 0.35, HIGH + 0.06, FRAME)
	for i in 5:                                                            # the lines between the cars
		slab("soft", 52.0 + i * 2.6, 52.12 + i * 2.6, 3.2, 8.1, LOW - 0.05, LOW + 0.012, Color(0.82, 0.82, 0.80))
	var s := SOUTH
	while s < 65.2:                                                        # railings along the top
		bar("soft", at(s, 8.3, HIGH), at(s, 8.3, HIGH + 1.1), 0.02, FRAME)
		s += 0.16
	slab("paint", SOUTH, 65.3, 8.26, 8.34, HIGH + 1.05, HIGH + 1.12, FRAME)
	slab("clear", SOUTH, 65.3, 8.29, 8.31, HIGH, HIGH + 1.05)


static func _bricks() -> ImageTexture:
	var im := Image.create(128, 64, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for row in 8:
		for b in 4:
			var c := Color(0.36, 0.20, 0.155).lerp(Color(0.24, 0.135, 0.115), rng.randf()) * rng.randf_range(0.8, 1.2)
			for y in 7:
				for x in 31:
					im.set_pixel((b * 32 + x + (row % 2) * 16) % 128, row * 8 + y, c * rng.randf_range(0.92, 1.08))
			for x in 32:
				im.set_pixel((b * 32 + x + (row % 2) * 16) % 128, row * 8 + 7, Color(0.27, 0.25, 0.235))
			for y in 8:
				im.set_pixel((b * 32 + 31 + (row % 2) * 16) % 128, row * 8 + y, Color(0.27, 0.25, 0.235))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _commit() -> void:
	var solid := PackedVector3Array()
	for k: String in _s:
		var m := StandardMaterial3D.new()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.75
		match k:
			"paint", "soft":
				m.vertex_color_use_as_albedo = true
				m.vertex_color_is_srgb = true
				m.roughness = 0.6 if k == "paint" else 0.85
				m.metallic_specular = 0.25
			"brick":
				m.albedo_texture = _bricks()
				m.uv1_scale = Vector3(1.0, 1.0 / 0.6, 1.0)
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				m.roughness = 0.9
			"glass":
				m.albedo_color = Color(0.035, 0.045, 0.055)
				m.roughness = 0.06
				m.metallic_specular = 0.9
				m.emission_enabled = true
				m.emission = Color(1.0, 0.80, 0.52)
				m.emission_energy_multiplier = 0.0
				_shine.append(m)
			"clear":
				m.albedo_color = Color(0.55, 0.66, 0.70, 0.16)
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.roughness = 0.05
				m.metallic_specular = 0.9
			"glow":
				m.albedo_color = Color(0.95, 0.94, 0.90)
				m.emission_enabled = true
				m.emission = Color(1.0, 0.96, 0.88)
				m.emission_energy_multiplier = 0.9
				_shine.append(m)
		_s[k].generate_normals()
		var mesh: ArrayMesh = _s[k].commit()
		mesh.surface_set_material(0, m)
		var mi := MeshInstance3D.new()
		mi.name = k.capitalize()
		mi.mesh = mesh
		if k in ["glow", "clear"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		if not k in ["soft", "glow"]:
			solid.append_array(mesh.get_faces())
	_s.clear()
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(solid)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	var body := StaticBody3D.new()
	body.add_child(cs)
	add_child(body)


## Lit at night, dark when the town's lights go out (the town's windows know which: town._walls "night")
func _process(dt: float) -> void:
	_wait -= dt
	if _wait > 0.0:
		return
	_wait = 0.4
	var v: Variant = town._walls.get_shader_parameter("night")
	var night: float = v if v != null else 0.0
	_shine[0].emission_energy_multiplier = night * 0.35
	_shine[1].emission_energy_multiplier = 0.9 + night * 1.6
