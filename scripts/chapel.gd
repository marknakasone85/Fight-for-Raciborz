extends RefCounted
## The chapel of St Thomas in the castle's yard (asked: the owner sent the castle's own page): its front with the brick doorway, the two tall windows, the round one and the turret,
## and the inside: a blue vault with gold stars, the gallery on three arches, the arcade along the walls. Where it stands and how high comes from the government's map; what it looks
## like is from looking at photographs (nothing copied). The end with the altar isn't in any of them: that part is a guess.
## It's built with rooms.gd's own blocks (r): u goes in through the door, v to the right, y up from the floor.

const O := Vector2(71.9, -428.9)                 # under the front of the ridge
const X := Vector2(0.9450, -0.3271)              # the way in
const DOOR := Vector2(71.86, -428.87)            # where the map's own wall is cut
const ALONG := Vector2(-0.408, -0.913)           # that wall's direction
const LEFT := -3.1
const RIGHT := 3.7
const IN := 0.6                                  # the room, from here
const DEEP := 14.2                               # to here
const SPRING := 8.4
const HIGH := 12.9
const FRONT := -0.8                              # the new front stands this far before the map's

const WHITE := Color(0.90, 0.89, 0.85)
const CREAM := Color(0.88, 0.80, 0.66)
const BRICK := Color(0.64, 0.35, 0.25)
const SLATE := Color(0.13, 0.14, 0.17)
const SKY := Color(0.50, 0.66, 0.72)
const CLAY := Color(0.80, 0.53, 0.38)


static func stands(year: int) -> bool:
	return year != 1241                          # (it was built about fifty years later)


static func hole() -> Array:
	return [DOOR, ALONG, 1.9, 4.2]


static func holds(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z) - O
	var u := q.dot(X)
	var v := q.dot(Vector2(-X.y, X.x))
	return u > 0.1 and u < DEEP and v > LEFT and v < RIGHT


static func _stand(r: Node3D) -> void:
	r._x = Vector3(X.x, 0, X.y).normalized()
	r._z = Vector3(-r._x.z, 0, r._x.x)
	var y := -99.0
	for i in 12:
		for j in 6:
			var p: Vector3 = r._x * (DEEP * i / 11.0) + r._z * lerpf(LEFT, RIGHT, j / 5.0)
			y = maxf(y, r.town.height(O.x + p.x, O.y + p.z))
	r._o = Vector3(O.x, y + 0.04, O.y)


## How high a pointed arch is at x from its middle; half: half its width (each side is part of a circle round the other side's foot)
static func _arch(x: float, half: float) -> float:
	return sqrt(maxf(0.0, 4.0 * half * half - (half + absf(x)) * (half + absf(x))))


## A flat wall across the building at u, from v0 to v1, with openings: [middle, half, from, spring] pointed, or [middle, radius, "round", height of its middle]
static func _face(r: Node3D, u: float, v0: float, v1: float, foot: float, top: Callable, holes: Array, col: Color) -> void:
	var n := int(roundf((v1 - v0) / 0.1))
	for i in n:
		var a := lerpf(v0, v1, float(i) / n)
		var b := lerpf(v0, v1, float(i + 1) / n)
		var m := (a + b) * 0.5
		var gaps: Array = []
		for h: Array in holes:
			if absf(m - float(h[0])) >= float(h[1]):
				continue
			var row: Array = []
			for q: float in [a, b]:
				var x := clampf(q - float(h[0]), -float(h[1]), float(h[1]))
				if h[2] is String:
					var s := sqrt(maxf(0.0, float(h[1]) * float(h[1]) - x * x))
					row.append([float(h[3]) - s, float(h[3]) + s])
				else:
					row.append([float(h[2]), float(h[3]) + _arch(x, float(h[1]))])
			gaps.append(row)
		gaps.sort_custom(func(p: Array, q: Array) -> bool: return p[0][0] < q[0][0])
		var la := foot
		var lb := foot
		for g: Array in gaps:
			if float(g[0][0]) > la + 0.001 or float(g[1][0]) > lb + 0.001:
				r._quad(r.at(u, a, la), r.at(u, b, lb), r.at(u, b, g[1][0]), r.at(u, a, g[0][0]), col)
			la = g[0][1]
			lb = g[1][1]
		var ta := maxf(la, float(top.call(a)))
		var tb := maxf(lb, float(top.call(b)))
		r._quad(r.at(u, a, la), r.at(u, b, lb), r.at(u, b, tb), r.at(u, a, ta), col)


## The inside edge of a pointed opening, from u0 back to u1, and a moulding round it
static func _reveal(r: Node3D, u0: float, u1: float, mid: float, half: float, from: float, spring: float, col: Color, rim := -1.0, rim_col := WHITE) -> void:
	for s: float in [-1.0, 1.0]:
		r._quad(r.at(u0, mid + s * half, from), r.at(u1, mid + s * half, from), r.at(u1, mid + s * half, spring), r.at(u0, mid + s * half, spring), col)
		if rim > 0.0:
			r._bar(r.at(u0, mid + s * half, from), r.at(u0, mid + s * half, spring), rim, rim_col)
	for i in 14:
		var a := -half + 2.0 * half * i / 14.0
		var b := -half + 2.0 * half * (i + 1) / 14.0
		var ya := spring + _arch(a, half)
		var yb := spring + _arch(b, half)
		r._quad(r.at(u0, mid + a, ya), r.at(u1, mid + a, ya), r.at(u1, mid + b, yb), r.at(u0, mid + b, yb), col.darkened(0.1))
		if rim > 0.0:
			r._bar(r.at(u0, mid + a, ya), r.at(u0, mid + b, yb), rim, rim_col)
	if from > 0.5:
		r._quad(r.at(u0 - 0.06, mid - half, from - 0.05), r.at(u1, mid - half, from + 0.12), r.at(u1, mid + half, from + 0.12), r.at(u0 - 0.06, mid + half, from - 0.05), SLATE.lightened(0.25))


## A buttress in steps, each with a sloping top
static func _buttress(r: Node3D, v: float, wide: float, steps: Array) -> void:
	var y := -0.8
	for i in steps.size():
		var h: float = steps[i][0]
		var out: float = steps[i][1]
		r._box(FRONT - out * 0.5 + 0.15, v, y, out + 0.3, wide, h - y, WHITE.darkened(0.02 + 0.02 * float(i % 2)))
		var next: float = steps[i + 1][1] if i + 1 < steps.size() else 0.0
		r._quad(r.at(FRONT - out - 0.08, v - wide * 0.56, h - 0.04), r.at(FRONT - out - 0.08, v + wide * 0.56, h - 0.04), r.at(FRONT - next, v + wide * 0.56, h + (out - next) * 1.5), r.at(FRONT - next, v - wide * 0.56, h + (out - next) * 1.5), SLATE.lightened(0.2))
		for s: float in [-0.5, 0.5]:
			r._quad(r.at(FRONT - out, v + s * wide, h), r.at(FRONT - next, v + s * wide, h), r.at(FRONT - next, v + s * wide, h + (out - next) * 1.45), r.at(FRONT - out, v + s * wide, h), WHITE)
		y = h


# ------------------------------------------------------------------ the front
static func front(r: Node3D) -> void:
	_stand(r)
	var apex := 23.3
	var eaves := 15.4
	var l := -3.9
	var rr := 3.9
	var gable := func(v: float) -> float: return lerpf(apex, eaves, minf(1.0, absf(v) / 3.9))
	var windows: Array = [[-1.3, 0.6, 7.4, 11.6], [1.3, 0.6, 7.4, 11.6]]
	_face(r, FRONT, l, rr, -0.8, gable, [[0.0, 0.8, -0.8, 2.6], windows[0], windows[1], [0.0, 0.55, "round", 16.4]], WHITE)
	for q: Array in [[l, -0.8, eaves], [rr, -0.8, eaves]]:                      # its ends, back to the old wall
		r._quad(r.at(FRONT, q[0], q[1]), r.at(0.6, q[0], q[1]), r.at(0.6, q[0], q[2]), r.at(FRONT, q[0], q[2]), WHITE.darkened(0.04))
	for s: float in [-1.0, 1.0]:                                                # the gable's back, its thickness, and the coping on it
		r._quad(r.at(0.5, 0, 21.0), r.at(0.5, s * 3.9, 13.5), r.at(0.5, s * 3.9, eaves), r.at(0.5, 0, apex), WHITE.darkened(0.08))
		r._quad(r.at(FRONT - 0.12, 0, apex + 0.10), r.at(0.55, 0, apex + 0.10), r.at(0.55, s * 4.02, eaves - 0.08), r.at(FRONT - 0.12, s * 4.02, eaves - 0.08), SLATE.lightened(0.08))
		r._bar(r.at(FRONT - 0.10, 0, apex + 0.02), r.at(FRONT - 0.10, s * 4.0, eaves - 0.12), 0.13, WHITE)
		for i in 9:                                                              # a row of little arches climbing under it
			var v := s * (0.62 + i * 0.38)
			var y := float(gable.call(v)) - 0.62
			for t: float in [-1.0, 1.0]:
				r._bar(r.at(FRONT - 0.03, v + t * 0.17, y - 0.34 - t * s * 0.10), r.at(FRONT - 0.03, v + t * 0.17, y - 0.02 - t * s * 0.10), 0.05, WHITE.darkened(0.03))
				r._bar(r.at(FRONT - 0.03, v + t * 0.17, y - 0.02 - t * s * 0.10), r.at(FRONT - 0.03, v, y + 0.18), 0.05, WHITE.darkened(0.03))
	r._box(FRONT - 0.03, 0, 6.95, 0.22, 7.8, 0.16, WHITE.darkened(0.06))          # a ledge under the windows, a plinth at the foot
	for s: float in [-1.0, 1.0]:
		r._box(FRONT - 0.05, s * 2.9, -0.8, 0.26, 2.0, 1.45, WHITE.darkened(0.10))
	for w: Array in windows:                                                     # the tall windows: set back, with stone tracery
		_reveal(r, FRONT, FRONT + 0.42, w[0], w[1], w[2], w[3], WHITE.darkened(0.06), 0.07, CREAM)
		_glazing(r, FRONT + 0.40, w[0], w[1], w[2], w[3])
	for i in 20:                                                                  # the round one
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		var p := Vector2(cos(a), sin(a)) * 0.55
		var q := Vector2(cos(b), sin(b)) * 0.55
		r._quad(r.at(FRONT, p.x, 16.4 + p.y), r.at(FRONT + 0.35, p.x, 16.4 + p.y), r.at(FRONT + 0.35, q.x, 16.4 + q.y), r.at(FRONT, q.x, 16.4 + q.y), WHITE.darkened(0.1))
		r._quad(r.at(FRONT + 0.34, 0, 16.4), r.at(FRONT + 0.34, p.x, 16.4 + p.y), r.at(FRONT + 0.34, q.x, 16.4 + q.y), r.at(FRONT + 0.34, 0, 16.4), Color(0.09, 0.11, 0.15))
		r._bar(r.at(FRONT - 0.01, p.x * 1.08, 16.4 + p.y * 1.08), r.at(FRONT - 0.01, q.x * 1.08, 16.4 + q.y * 1.08), 0.07, WHITE.darkened(0.04))
	_buttress(r, -3.95, 0.95, [[5.6, 1.0], [10.6, 0.65], [13.6, 0.35]])
	_buttress(r, 4.55, 1.35, [[5.6, 1.0], [10.6, 0.65], [13.0, 0.35]])
	_portal(r)
	_turret(r, apex)


## Glass in a pointed window, dark from outside: two lights, and a trefoil and a ring over them
static func _glazing(r: Node3D, u: float, mid: float, half: float, from: float, spring: float) -> void:
	for i in 12:
		var a := -half + 2.0 * half * i / 12.0
		var b := -half + 2.0 * half * (i + 1) / 12.0
		r._quad(r.at(u, mid + a, from), r.at(u, mid + b, from), r.at(u, mid + b, spring + _arch(b, half)), r.at(u, mid + a, spring + _arch(a, half)), Color(0.12, 0.15, 0.20).lightened(0.04 * float(i % 3)))
	var f := u - 0.05
	r._bar(r.at(f, mid, from), r.at(f, mid, spring), 0.055, CREAM)
	for k in int((spring - from) / 0.55):                                         # lead across the glass
		r._bar(r.at(u - 0.015, mid - half, from + 0.55 * (k + 1)), r.at(u - 0.015, mid + half, from + 0.55 * (k + 1)), 0.014, SLATE)
	for s: float in [-0.5, 0.5]:
		for i in 6:
			var h := half * 0.5
			var a := -h + 2.0 * h * i / 6.0
			var b := -h + 2.0 * h * (i + 1) / 6.0
			r._bar(r.at(f, mid + s * half + a, spring - 0.45 + _arch(a, h)), r.at(f, mid + s * half + b, spring - 0.45 + _arch(b, h)), 0.05, CREAM)
	for q: Array in [[0.0, spring + 0.52, 0.22], [-0.27, spring + 0.13, 0.12], [0.27, spring + 0.13, 0.12]]:
		for i in 10:
			var a := TAU * i / 10.0
			var b := TAU * (i + 1) / 10.0
			r._bar(r.at(f, mid + float(q[0]) + cos(a) * float(q[2]), float(q[1]) + sin(a) * float(q[2])), r.at(f, mid + float(q[0]) + cos(b) * float(q[2]), float(q[1]) + sin(b) * float(q[2])), 0.04, CREAM)


## The doorway of red brick: three steps inwards, a steep little gable over it, a pinnacle either side
static func _portal(r: Node3D) -> void:
	var u0 := FRONT - 0.62
	var u1 := FRONT - 0.30
	var peak := func(v: float) -> float: return 6.75 - absf(v) * 1.95 if absf(v) < 1.55 else 4.3
	_face(r, u0, -1.95, 1.95, -0.8, peak, [[0.0, 1.25, -0.8, 2.6]], BRICK)
	_reveal(r, u0, u1, 0.0, 1.25, -0.8, 2.6, BRICK.darkened(0.15), 0.08, CREAM)
	_face(r, u1, -1.25, 1.25, -0.8, func(v: float) -> float: return 2.6 + _arch(v, 1.25), [[0.0, 1.0, -0.8, 2.6]], BRICK.lightened(0.05))
	_reveal(r, u1, FRONT, 0.0, 1.0, -0.8, 2.6, BRICK.darkened(0.2), 0.07, BRICK.lightened(0.12))
	_reveal(r, FRONT, r.PASSAGE, 0.0, 0.8, -0.8, 2.6, BRICK.darkened(0.25), 0.06, CREAM)
	for s: float in [-1.0, 1.0]:
		r._quad(r.at(u0, s * 1.95, -0.8), r.at(FRONT, s * 1.95, -0.8), r.at(FRONT, s * 1.95, 4.3), r.at(u0, s * 1.95, 4.3), BRICK.darkened(0.1))
		r._quad(r.at(u0 - 0.06, 0, 6.83), r.at(FRONT, 0, 6.83), r.at(FRONT, s * 1.62, 3.68), r.at(u0 - 0.06, s * 1.62, 3.68), CREAM.darkened(0.12))
		r._bar(r.at(u0 - 0.05, 0, 6.78), r.at(u0 - 0.05, s * 1.6, 3.66), 0.085, CREAM)
		for i in 5:                                                               # leaves up the edge
			r._ball(u0 - 0.05, s * (0.28 + 0.27 * i), 6.78 - (0.28 + 0.27 * i) * 1.95 + 0.14, 0.09, CREAM.lightened(0.05))
		r._box(u0 + 0.02, s * 1.76, -0.8, 0.30, 0.46, 5.0, BRICK.lightened(0.03))             # the pinnacles
		r._box(u0 + 0.02, s * 1.76, 4.2, 0.38, 0.54, 0.10, CREAM)
		r._round(u0 + 0.02, s * 1.76, 4.3, 0.24, 1.25, CREAM.darkened(0.08), "stone", 4, 0.02)
		r._ball(u0 + 0.02, s * 1.76, 5.56, 0.09, CREAM)
		for y: float in [0.7, 2.5]:                                               # bands of pale stone
			r._box(u0 - 0.01, s * 1.60, y, 0.10, 0.70, 0.09, CREAM.darkened(0.05))
	r._round(u0, 0, 6.8, 0.09, 0.45, CREAM, "stone", 6, 0.05)
	r._box(u0, 0, 7.2, 0.12, 0.48, 0.12, CREAM)
	r._box(u0, 0, 7.05, 0.12, 0.13, 0.62, CREAM)
	for i in 8:                                                                   # a pale ring in the little gable
		r._ball(u0 - 0.02, cos(TAU * i / 8.0) * 0.20, 5.42 + sin(TAU * i / 8.0) * 0.20, 0.06, CREAM)
	for i in 12:                                                                  # the carved stone over the door
		var a := -0.8 + 1.6 * i / 12.0
		var b := -0.8 + 1.6 * (i + 1) / 12.0
		r._quad(r.at(-0.42, a, 2.55), r.at(-0.42, b, 2.55), r.at(-0.42, b, 2.6 + _arch(b, 0.8)), r.at(-0.42, a, 2.6 + _arch(a, 0.8)), CREAM.darkened(0.06))
	r._ball(-0.46, 0.0, 3.32, 0.13, CREAM.lightened(0.08))                         # Our Lady and the Child, small
	r._round(-0.46, 0.0, 2.65, 0.20, 0.60, CREAM.lightened(0.05), "stone", 8, 0.10)
	r._ball(-0.52, 0.13, 3.12, 0.08, CREAM.lightened(0.10))


static func _turret(r: Node3D, apex: float) -> void:
	var u := FRONT + 0.72
	r._box(u, 0, apex - 1.9, 1.45, 1.45, 3.0, WHITE)
	r._box(u, 0, apex + 1.1, 1.66, 1.66, 0.14, WHITE.darkened(0.08))
	r._round(u, 0, apex + 1.24, 1.05, 0.40, SLATE, "stone", 8, 0.70)
	r._round(u, 0, apex + 1.55, 0.62, 2.7, WHITE, "stone", 8)
	for i in 8:                                                                   # a slit in every side
		var a := TAU * (i + 0.5) / 8.0
		r._bar(r.at(u + cos(a) * 0.575, sin(a) * 0.575, apex + 2.2), r.at(u + cos(a) * 0.575, sin(a) * 0.575, apex + 3.6), 0.075, Color(0.10, 0.11, 0.13))
		r._bar(r.at(u + cos(a - PI / 8) * 0.63, sin(a - PI / 8) * 0.63, apex + 1.6), r.at(u + cos(a - PI / 8) * 0.63, sin(a - PI / 8) * 0.63, apex + 4.2), 0.045, WHITE.darkened(0.05))
	r._round(u, 0, apex + 4.2, 0.80, 0.16, WHITE.darkened(0.08), "stone", 8)
	r._round(u, 0, apex + 4.36, 0.78, 3.7, SLATE, "stone", 8, 0.05)
	r._ball(u, 0, apex + 8.15, 0.16, r.GOLD, "gold")
	r._bar(r.at(u, 0, apex + 8.2), r.at(u, 0, apex + 9.5), 0.045, r.GOLD, "gold")
	r._bar(r.at(u, -0.32, apex + 9.05), r.at(u, 0.32, apex + 9.05), 0.045, r.GOLD, "gold")


# ------------------------------------------------------------------ the inside
static func inside(r: Node3D) -> void:
	_stand(r)
	var mid := (LEFT + RIGHT) * 0.5
	var town: Node3D = r.town
	for i in 18:                                                                  # pale marble
		for j in 9:
			var u0 := lerpf(IN, DEEP, i / 18.0)
			var u1 := lerpf(IN, DEEP, (i + 1) / 18.0)
			var v0 := lerpf(LEFT, RIGHT, j / 9.0)
			var v1 := lerpf(LEFT, RIGHT, (j + 1) / 9.0)
			r._quad(r.at(u0, v0, 0), r.at(u1, v0, 0), r.at(u1, v1, 0), r.at(u0, v1, 0), Color(0.72, 0.69, 0.63).darkened(0.035 * float(absi(hash([i, j])) % 4)))
	var far := FRONT - 2.4                                                         # the way in, up from the yard
	var g: float = minf(0.0, town.height(O.x + r._x.x * far, O.y + r._x.z * far) - r._o.y)
	r._quad(r.at(far, -1.5, g - 0.02), r.at(FRONT - 0.7, -1.5, 0), r.at(FRONT - 0.7, 1.5, 0), r.at(far, 1.5, g - 0.02), r.STONE)
	r._quad(r.at(FRONT - 0.7, -1.5, 0), r.at(IN, -1.5, 0), r.at(IN, 1.5, 0), r.at(FRONT - 0.7, 1.5, 0), r.STONE.lightened(0.05))
	for s: float in [-1.5, 1.5]:
		r._quad(r.at(far, s, g - 0.4), r.at(FRONT - 0.7, s, g - 0.4), r.at(FRONT - 0.7, s, 0), r.at(far, s, g - 0.02), r.STONE.darkened(0.15))
	# the walls
	_face(r, IN, LEFT, RIGHT, 0.0, func(_v: float) -> float: return HIGH, [[0.0, 0.8, 0.0, 2.6]], WHITE)
	for q: Array in [[IN, LEFT, DEEP, LEFT], [IN, RIGHT, DEEP, RIGHT], [DEEP, LEFT, DEEP, RIGHT]]:
		r._quad(r.at(q[0], q[1], 0), r.at(q[2], q[3], 0), r.at(q[2], q[3], HIGH), r.at(q[0], q[1], HIGH), WHITE)
	# three bays: a blue vault with gold stars
	var bays: Array = [[IN, 4.2], [4.2, 9.2], [9.2, DEEP]]
	for b: Array in bays:
		var u0: float = b[0]
		var u1: float = b[1]
		r._vault(u0, u1, LEFT, RIGHT, SPRING, HIGH - 0.1, SKY, CREAM.darkened(0.12))
		for i in 26:
			var a := -0.86 + 1.72 * float(absi(hash([u0, i])) % 100) / 99.0
			var c := -0.86 + 1.72 * float(absi(hash([i, u1, 3])) % 100) / 99.0
			if absf(absf(a) - absf(c)) < 0.14:
				continue
			var h := maxf(pow(1.0 - pow(absf(a), 1.7), 0.62), pow(1.0 - pow(absf(c), 1.7), 0.62))
			r._ball(lerpf(u0, u1, a * 0.5 + 0.5), lerpf(LEFT, RIGHT, c * 0.5 + 0.5), lerpf(SPRING, HIGH - 0.1, h) - 0.09, 0.045, r.GOLD.lightened(0.2), "glow" if i % 9 == 0 else "gold")
		for s: float in [LEFT, RIGHT]:
			var n := Vector2(0, 1.0 if s == LEFT else -1.0)
			if u0 > 1.0:
				_arcade(r, u0 + 0.35, u1 - 0.35, s, n.y)
				for k: float in [0.30, 0.70]:
					r._window(lerpf(u0, u1, k), s, n, 7.1, 1.0, 3.9, hash([u0, s, k]))
			if u0 > 1.0:                                                         # three slender shafts on a carved foot
				for t: float in [-0.13, 0.0, 0.13]:
					r._bar(r.at(u0 + t, s + n.y * (0.16 if t == 0.0 else 0.08), 3.5), r.at(u0 + t, s + n.y * (0.16 if t == 0.0 else 0.08), SPRING), 0.075, CREAM)
				r._round(u0, s + n.y * 0.10, 2.95, 0.05, 0.55, CREAM.darkened(0.08), "stone", 8, 0.32)
				r._round(u0, s + n.y * 0.10, SPRING - 0.35, 0.20, 0.40, r.GOLD.lerp(CREAM, 0.5), "stone", 8, 0.36)
	_gallery(r, mid)
	# the altar's end
	for k: float in [-2.0, 0.0, 2.0]:
		r._window(DEEP, mid + k, Vector2(-1, 0), 6.2 if k == 0.0 else 6.6, 1.15, 5.0 if k == 0.0 else 4.2, hash([k, "east"]))
	r._box(12.7, mid, 0.0, 2.9, RIGHT - LEFT, 0.17, Color(0.66, 0.62, 0.56))
	r._box(13.0, mid, 0.17, 0.85, 2.3, 0.88, CREAM)
	r._box(13.0, mid, 1.05, 1.0, 2.5, 0.10, CREAM.lightened(0.1))
	r._box(13.0, mid, 1.15, 0.6, 2.52, 0.015, Color(0.95, 0.94, 0.90))
	for k in 5:
		r._box(12.56, mid - 0.9 + k * 0.45, 0.32, 0.05, 0.30, 0.55, CLAY)
	r._bar(r.at(DEEP - 0.12, mid, 2.3), r.at(DEEP - 0.12, mid, 5.5), 0.085, r.OAK)
	r._bar(r.at(DEEP - 0.12, mid - 0.85, 4.65), r.at(DEEP - 0.12, mid + 0.85, 4.65), 0.085, r.OAK)
	r._bar(r.at(DEEP - 0.24, mid, 3.3), r.at(DEEP - 0.24, mid, 4.55), 0.09, Color(0.84, 0.72, 0.58))
	r._bar(r.at(DEEP - 0.24, mid - 0.7, 4.72), r.at(DEEP - 0.24, mid, 4.42), 0.05, Color(0.84, 0.72, 0.58))
	r._bar(r.at(DEEP - 0.24, mid + 0.7, 4.72), r.at(DEEP - 0.24, mid, 4.42), 0.05, Color(0.84, 0.72, 0.58))
	r._ball(DEEP - 0.27, mid, 4.72, 0.12, Color(0.80, 0.66, 0.52))
	for s: float in [-1.0, 1.0]:
		r._candle(13.1, mid + s * 0.95, 1.15)
		r._candle(13.1, mid + s * 0.70, 1.15, 0.32)
		r._flowers(12.5, mid + s * 1.75, 0.17)
	r._lamp(12.0, mid, 3.4, Color(1.0, 0.86, 0.66), 1.2, 7.5)
	# pews with pierced fronts, as they are today
	for i in 5:
		for s: float in [-1.0, 1.0]:
			var u := 5.3 + i * 1.05
			var v := mid + s * 1.75
			r._box(u, v, 0.42, 0.42, 1.9, 0.05, r.OAK.lightened(0.06))
			r._box(u - 0.24, v, 0.0, 0.06, 1.9, 0.98, r.OAK)
			for e: float in [-0.95, 0.95]:
				r._box(u, v + e, 0.0, 0.58, 0.07, 1.04, r.OAK.darkened(0.1))
			if i == 4:
				r._box(u + 0.62, v, 0.0, 0.07, 1.9, 0.92, r.OAK)
				for k in 12:
					r._ball(u + 0.66, v - 0.75 + (k % 6) * 0.30, 0.34 + (k / 6) * 0.30, 0.10, r.OAK.darkened(0.35))
	# an iron ring of lights on a chain
	var cu := 7.4
	r._bar(r.at(cu, mid, 6.4), r.at(cu, mid, HIGH - 0.5), 0.02, SLATE)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		r._bar(r.at(cu + cos(a) * 0.85, mid + sin(a) * 0.85, 5.3), r.at(cu + cos(b) * 0.85, mid + sin(b) * 0.85, 5.3), 0.035, SLATE)
		if i % 3 == 0:
			r._bar(r.at(cu + cos(a) * 0.85, mid + sin(a) * 0.85, 5.3), r.at(cu, mid, 6.4), 0.02, SLATE)
		r._round(cu + cos(a) * 0.85, mid + sin(a) * 0.85, 5.33, 0.05, 0.14, SLATE, "gold", 6)
		r._round(cu + cos(a) * 0.85, mid + sin(a) * 0.85, 5.47, 0.032, 0.13, Color(1.0, 0.82, 0.50), "glow", 6, 0.01)
	r._lamp(cu, mid, 4.9, Color(1.0, 0.84, 0.60), 1.6, 11.0)
	if not town.level_name in ["1683", "1794"]:
		r._person("priest", 11.6, mid - 1.3, PI)
	if town.year == 0:
		r._person("today_w", 6.30, mid + 1.5, 0.0)


## The painted arcade along a wall: clay-red panels under pointed arches, with gold flowers over them
static func _arcade(r: Node3D, u0: float, u1: float, v: float, n: float) -> void:
	var many := int((u1 - u0) / 0.72)
	var w := (u1 - u0) / many
	r._box((u0 + u1) * 0.5, v + n * 0.06, 3.62, u1 - u0, 0.16, 0.10, CREAM)
	r._box((u0 + u1) * 0.5, v + n * 0.06, 6.62, u1 - u0, 0.16, 0.12, CREAM)
	r._box((u0 + u1) * 0.5, v + n * 0.02, 5.2, u1 - u0, 0.03, 1.42, Color(0.72, 0.74, 0.70))
	for i in many:
		var m := u0 + w * (i + 0.5)
		var h := w * 0.5 - 0.05
		for k in 6:
			var a := -h + 2.0 * h * k / 6.0
			var b := -h + 2.0 * h * (k + 1) / 6.0
			var ya := 5.05 + _arch(a, h)
			var yb := 5.05 + _arch(b, h)
			r._quad(r.at(m + a, v + n * 0.05, 3.72), r.at(m + b, v + n * 0.05, 3.72), r.at(m + b, v + n * 0.05, yb), r.at(m + a, v + n * 0.05, ya), CLAY.lightened(0.05 * float((i + k) % 2)))
			r._bar(r.at(m + a, v + n * 0.08, ya), r.at(m + b, v + n * 0.08, yb), 0.05, CREAM)
		r._bar(r.at(m - w * 0.5, v + n * 0.10, 3.72), r.at(m - w * 0.5, v + n * 0.10, 5.08), 0.045, CREAM)
		r._bar(r.at(m, v + n * 0.08, 5.05 + _arch(0.0, h)), r.at(m, v + n * 0.08, 6.1), 0.025, r.GOLD, "gold")
		for q: Array in [[0.0, 6.22], [-0.11, 6.08], [0.11, 6.08]]:
			r._ball(m + float(q[0]), v + n * 0.08, q[1], 0.06, r.GOLD, "gold")
	r._bar(r.at(u1, v + n * 0.10, 3.72), r.at(u1, v + n * 0.10, 5.08), 0.045, CREAM)


## The gallery over the door, on three arches
static func _gallery(r: Node3D, mid: float) -> void:
	var u := 3.75
	var half := (RIGHT - LEFT) / 6.0 - 0.13
	var holes: Array = []
	for k in 3:
		holes.append([mid + (k - 1) * (RIGHT - LEFT) / 3.0, half, 0.0, 2.75])
	for f: float in [u, u - 0.28]:
		_face(r, f, LEFT, RIGHT, 2.75, func(_v: float) -> float: return 4.85, holes, WHITE.darkened(0.02))
	for h: Array in holes:
		for i in 14:
			var a := -half + 2.0 * half * i / 14.0
			var b := -half + 2.0 * half * (i + 1) / 14.0
			var m: float = h[0]
			r._quad(r.at(u, m + a, 2.75 + _arch(a, half)), r.at(u - 0.28, m + a, 2.75 + _arch(a, half)), r.at(u - 0.28, m + b, 2.75 + _arch(b, half)), r.at(u, m + b, 2.75 + _arch(b, half)), CREAM)
			r._bar(r.at(u + 0.02, m + a, 2.75 + _arch(a, half)), r.at(u + 0.02, m + b, 2.75 + _arch(b, half)), 0.05, CREAM)
	for k in 4:
		var v := clampf(LEFT + k * (RIGHT - LEFT) / 3.0, LEFT + 0.14, RIGHT - 0.14)
		r._round(u - 0.14, v, 0.0, 0.24, 0.22, CREAM.darkened(0.1), "stone", 8, 0.17)
		r._round(u - 0.14, v, 0.22, 0.14, 2.12, CREAM, "stone", 10)
		r._round(u - 0.14, v, 2.34, 0.15, 0.36, CREAM.darkened(0.05), "stone", 8, 0.28)
		for i in 8:
			r._ball(u - 0.14 + cos(TAU * i / 8.0) * 0.21, v + sin(TAU * i / 8.0) * 0.21, 2.56, 0.055, CREAM.lightened(0.05))
	r._box((IN + u) * 0.5, mid, 4.72, u - IN, RIGHT - LEFT, 0.14, CREAM.darkened(0.05))
	r._box(u - 0.02, mid, 4.86, 0.20, RIGHT - LEFT, 0.10, CREAM)
	r._box(u - 0.02, mid, 5.82, 0.24, RIGHT - LEFT, 0.10, CREAM)
	var many := 9
	var w := (RIGHT - LEFT) / many
	for i in many:                                                                # clay panels with a four-leaved flower in each
		var v := LEFT + w * (i + 0.5)
		r._box(u - 0.04, v, 4.96, 0.10, w - 0.08, 0.86, CLAY)
		r._box(u, v - w * 0.5, 4.96, 0.16, 0.09, 0.86, CREAM)
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			r._ball(u + 0.02, v + cos(a) * 0.13, 5.39 + sin(a) * 0.13, 0.12, CREAM.darkened(0.28))
		r._ball(u + 0.05, v, 5.39, 0.07, r.GOLD, "gold")
	for k: float in [-1.0, 1.0]:                                                   # the tall windows of the front, seen from in here
		r._window(IN, 1.3 * k, Vector2(1, 0), 7.35, 1.2, 4.9, hash([k, "west"]))
	r._lamp(2.1, mid, 3.6, Color(1.0, 0.78, 0.44), 1.0, 5.0)
	r._round(1.3, RIGHT - 0.8, 0.0, 0.15, 0.8, r.STONE)
	r._round(1.3, RIGHT - 0.8, 0.8, 0.15, 0.28, r.STONE.lightened(0.1), "stone", 8, 0.38)
