extends "res://scripts/brickwork.gd"
## The prison on ul. Eichendorffa (1851), from photographs on Wikimedia Commons: the dark brick front with its blue gate, the clock tower with a clock on every side, and the
## high wall with its piers. Today the gate looks straight out at the street; for 1945 and 1983 the yard in front of it has a wall round it, as those stages are played (made up).
## /root/Town/Prison, on the town's own map since 1900. The map has the houses themselves; this is what stands on them.

const FRONT := Vector2(-411.35, 1080.99)                  # the front's left end, as you look at it
const ALONG := Vector2(0.9215, 0.3883)
const INWARD := Vector2(-0.3883, 0.9215)
const TOWER := Vector2(-425.05, 1151.05)
const TALL := 28.4
const DARK_BRICK := Color(0.80, 0.70, 0.66)               # (over the bricks' own colour)
const STONE_ := Color(0.50, 0.47, 0.43)
const BLUE := Color(0.075, 0.09, 0.15)
const IRON := Color(0.10, 0.10, 0.11)


## The pieces of wall there are: today none between the gate and the street
static func walls(town_: Node3D) -> Array:
	var all: Array = town_.head["jail"]
	if not town_.new_rynek():
		return all
	var out := all.filter(func(w: Array) -> bool: return not (float(w[0]) > -487.0 and float(w[1]) < 1101.0 and float(w[3]) < 1101.0))
	for q: Array in [[Vector2(-368.0, 1081.5), Vector2(-335.5, 1108.0)], [Vector2(-307.0, 1110.0), Vector2(-299.61, 1111.62)], [Vector2(-486.6, 1034.6), Vector2(-478.9, 1039.6)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var n := maxi(1, int(a.distance_to(b) / 4.0))
		for i in n:
			var c := a.lerp(b, float(i) / n)
			var e := a.lerp(b, float(i + 1) / n)
			out.append([c.x, c.y, e.x, e.y])
	return out


## Is it in the yard in front of the gate? (no trees there: town.gd)
static func yard(x: float, z: float, more := 0.0) -> bool:
	var p := Vector2(x, z) - FRONT
	var s := p.dot(ALONG)
	var d := p.dot(INWARD)
	return s > 0.2 - more and s < TALL - 0.2 + more and d > -23.5 - more and d < 0.2 + more


## The yard is paved, from the road that comes straight at the gate: painted into the picture of the streets (red: asphalt, green: cobbles)
static func pave(town_: Node3D, pic: Image) -> void:
	var k: float = pic.get_width() / (2.0 * town_.half)
	var c := Color(1, 0, 0) if town_.year == 0 or town_.year >= 1981 else Color(0, 1, 0)
	for j in range(int((1050.0 + town_.half) * k), int((1096.0 + town_.half) * k)):
		for i in range(int((-415.0 + town_.half) * k), int((-370.0 + town_.half) * k)):
			if yard((i + 0.5) / k - town_.half, (j + 0.5) / k - town_.half):
				pic.set_pixel(i, j, c)


func build() -> void:
	tint = Color(1.35, 1.5, 1.5)                     # (redder than the station's)
	begin()
	for w: Array in walls(town):
		_wall(Vector2(w[0], w[1]), Vector2(w[2], w[3]))
	_front()
	_tower()
	if town.new_rynek():
		_street_side()
	commit()


## Four metres of wall: brick on a stone foot, a pier, a coping; wire along the top since the war
func _wall(a: Vector2, b: Vector2) -> void:
	var x := (b - a).normalized()
	var l := a.distance_to(b)
	frame(a, x, x.orthogonal())
	var mid := (a + b) * 0.5
	var g: float = town.height(mid.x, mid.y)
	var shade := Color(1, 1, 1).darkened(0.06 * float(int(absf(a.x)) % 4))
	slab("brick", 0.0, l + 0.05, -0.25, 0.25, g - 0.8, g + 4.8, shade)
	slab("paint", 0.0, l + 0.05, -0.31, 0.31, g - 0.8, g + 0.5, Color(0.36, 0.33, 0.29))
	slab("brick", -0.3, 0.3, -0.42, 0.42, g - 0.8, g + 4.4, shade.darkened(0.15))
	slab("paint", 0.0, l + 0.05, -0.36, 0.36, g + 4.8, g + 4.95, Color(0.30, 0.28, 0.26))
	if town.year == 0 or town.year >= 1945:
		bar("soft", p3(0, 0, g + 4.9), p3(0, 0, g + 5.7), 0.03, IRON)
		for h: float in [5.15, 5.4, 5.65]:
			bar("soft", p3(0, 0, g + h), p3(l, 0, g + h), 0.012, IRON.lightened(0.2))


## A window in the front: two tall panes, a stone sill, an arch of darker brick
func _pane(s: float, y: float, w: float, h: float, bars: bool) -> void:
	slab("soft", s - w * 0.5 - 0.12, s + w * 0.5 + 0.12, -0.20, -0.16, y - 0.05, y + h + 0.30, Color(0.17, 0.115, 0.10))
	slab("glass", s - w * 0.5, s + w * 0.5, -0.23, -0.20, y, y + h)
	for k: float in [-0.5, 0.0, 0.5]:
		slab("soft", s + w * k - 0.05, s + w * k + 0.05, -0.27, -0.2, y, y + h, IRON)
	slab("soft", s - w * 0.5, s + w * 0.5, -0.27, -0.2, y + h * 0.62, y + h * 0.62 + 0.07, IRON)
	slab("soft", s - w * 0.5 - 0.2, s + w * 0.5 + 0.2, -0.36, -0.14, y - 0.14, y, STONE_)
	if bars:
		var i := s - w * 0.5 + 0.12
		while i < s + w * 0.5:
			bar("soft", p3(i, -0.31, y), p3(i, -0.31, y + h), 0.014, IRON)
			i += 0.16


func _front() -> void:
	frame(FRONT, ALONG, INWARD)
	var g: float = town.height(p3(13, -2, 0).x, p3(13, -2, 0).z)
	var top := 17.4
	slab("brick", 0.05, TALL, -0.16, 0.1, g - 1.0, top, DARK_BRICK)
	slab("paint", 0.05, TALL, -0.24, 0.1, g - 1.0, g + 0.55, STONE_.darkened(0.15))
	for y: float in [g + 5.0, top - 0.55]:                                # courses of brick that stand out
		slab("brick", 0.05, TALL, -0.24, 0.0, y, y + 0.22, DARK_BRICK.darkened(0.2))
	slab("paint", 0.0, TALL, -0.34, 0.5, top, top + 0.14, Color(0.33, 0.32, 0.31))
	for i in 8:                                                            # little lamps on arms along the top
		var s := 1.8 + i * 3.6
		slab("soft", s - 0.05, s + 0.05, -0.75, -0.2, top + 0.02, top + 0.08, Color(0.6, 0.6, 0.6))
		slab("glow", s - 0.1, s + 0.1, -0.85, -0.65, top - 0.28, top - 0.05)
	for s: float in [3.0, 8.0, 13.2, 18.4, 23.6]:
		_pane(s, g + 6.4, 2.1, 2.1, false)
	for s: float in [3.2, 7.9]:
		_pane(s, g + 1.6, 1.35, 1.9, true)
	_pane(25.6, g + 1.5, 1.35, 1.9, true)
	slab("paint", 10.75, 15.65, -0.30, -0.1, g + 4.75, g + 5.0, STONE_)    # the gate: big enough for a van
	for s: float in [10.75, 15.35]:
		slab("brick", s, s + 0.3, -0.32, -0.1, g - 0.5, g + 4.75, DARK_BRICK.darkened(0.3))
	slab("paint", 11.05, 15.35, -0.22, -0.14, g - 0.5, g + 4.75, BLUE)
	for i in 9:
		slab("soft", 11.05, 15.35, -0.245, -0.22, g + 0.25 + i * 0.52, g + 0.29 + i * 0.52, BLUE.lightened(0.12))
	slab("paint", 16.2, 21.2, -1.5, -0.1, g + 3.2, g + 3.65, Color(0.24, 0.12, 0.09))      # the way in for people, under a roof
	slab("paint", 16.4, 17.7, -0.5, -0.1, g - 0.5, g + 1.2, Color(0.42, 0.15, 0.10))
	slab("glass", 16.4, 17.7, -0.44, -0.2, g + 1.2, g + 3.2)
	slab("glass", 17.8, 19.3, -0.26, -0.18, g, g + 3.0)
	slab("paint", 19.45, 20.7, -0.26, -0.16, g - 0.3, g + 2.5, Color(0.10, 0.085, 0.08))
	slab("glow", 18.0, 19.4, -0.9, -0.7, g + 3.17, g + 3.2)
	if town.year == 0 or town.year >= 1981:
		slab("soft", 21.3, 22.0, -0.22, -0.16, g + 2.2, g + 2.7, Color(0.10, 0.20, 0.45))
		slab("soft", 5.0, 6.1, -0.22, -0.16, g + 1.2, g + 2.4, Color(0.80, 0.78, 0.70))
	if town.year == 1983 or town.new_rynek():
		_say("ZAKŁAD KARNY\nw Raciborzu", p3(21.65, -0.24, g + 2.45), 26)


func _say(text: String, p: Vector3, size: int) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0034
	l.outline_size = 0
	l.position = p
	l.rotation.y = atan2(-_in.x, -_in.y)
	l.visibility_range_end = 40.0
	add_child(l)


## The clock tower: a white-rimmed clock on each side, two narrow windows under it, and a crown that stands out on brackets
func _tower() -> void:
	var u := Vector2(0.9245, 0.3812)
	for k in 4:
		var n := u.rotated(PI * 0.5 * k)                   # out of this side
		frame(TOWER + n * 3.0, n.orthogonal(), -n)
		var c := 35.2
		for i in 24:                                       # the rim
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			bar("soft", p3(sin(a) * 1.15, -0.12, c + cos(a) * 1.15), p3(sin(b) * 1.15, -0.12, c + cos(b) * 1.15), 0.17, Color(0.80, 0.79, 0.74))
			_tri("soft", p3(0, -0.10, c), p3(sin(a) * 1.1, -0.10, c + cos(a) * 1.1), p3(sin(b) * 1.1, -0.10, c + cos(b) * 1.1), Color(0.11, 0.10, 0.10))
		for i in 12:
			var a := TAU * i / 12.0
			bar("soft", p3(sin(a) * 0.70, -0.14, c + cos(a) * 0.70), p3(sin(a) * 0.98, -0.14, c + cos(a) * 0.98), 0.05, Color(0.74, 0.73, 0.68))
		bar("soft", p3(0, -0.17, c), p3(sin(0.9) * 0.6, -0.17, c + cos(0.9) * 0.6), 0.06, Color(0.86, 0.85, 0.80))
		bar("soft", p3(0, -0.18, c), p3(sin(-1.1) * 0.9, -0.18, c + cos(-1.1) * 0.9), 0.045, Color(0.86, 0.85, 0.80))
		for s: float in [-0.45, 0.45]:
			slab("glass", s - 0.27, s + 0.27, -0.06, 0.05, 30.0, 32.0)
		slab("paint", -1.0, 1.0, -0.14, 0.05, 32.05, 32.3, STONE_.darkened(0.2))
		slab("brick", -3.4, 3.4, -0.4, 0.1, 40.0, 42.9)
		for i in 9:                                        # the brackets
			slab("brick", -3.3 + i * 0.77, -2.95 + i * 0.77, -0.36, 0.1, 39.2, 40.0, Color(0.7, 0.7, 0.7))
		for i in 5:
			slab("brick", -3.4 + i * 1.5, -2.6 + i * 1.5, -0.4, 0.0, 42.9, 43.7)


func _tri(what: String, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	_s[what].set_color(col)
	for q: Vector3 in [a, b, c]:
		_s[what].add_vertex(q)


## Today: the barrier across the drive, with its red box
func _street_side() -> void:
	frame(FRONT, ALONG, INWARD)
	var d := -27.0
	var g: float = town.height(p3(14.4, d, 0).x, p3(14.4, d, 0).z)
	slab("paint", 10.6, 11.2, d - 0.25, d + 0.25, g - 0.3, g + 1.15, Color(0.62, 0.14, 0.09))
	for i in 8:
		slab("soft", 11.2 + i * 0.82, 12.02 + i * 0.82, d - 0.05, d + 0.05, g + 0.92, g + 1.04, Color(0.70, 0.13, 0.10) if i % 2 == 0 else Color(0.86, 0.86, 0.84))
	slab("soft", 17.7, 17.85, d - 0.07, d + 0.07, g - 0.3, g + 0.95, IRON)
