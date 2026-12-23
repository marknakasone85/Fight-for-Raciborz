extends RefCounted
## Faces and hands (asked, December 2026: they should look right from a metre away). Painted by vertex like everything on folk.gd's people: face() is a skull with a brow, sockets, a nose, lips and a chin, eyes with lids, ears;
## hand() a palm, four fingers and a thumb round what they hold. The numbers are metres from the bottom of the head; the front is -z.

const ROWS := [-0.045, 0.0, 0.020, 0.034, 0.044, 0.052, 0.060, 0.068, 0.074, 0.078, 0.081, 0.084, 0.0865, 0.089, 0.092, 0.095, 0.099, 0.104, 0.108, 0.112, 0.117, 0.123, 0.130, 0.138, 0.145, 0.151, 0.157, 0.163, 0.169, 0.175, 0.181, 0.188, 0.198, 0.211, 0.226, 0.243, 0.257, 0.267, 0.272]
const TURNS := [0.0, 3.0, 6.0, 9.0, 12.0, 15.5, 19.0, 23.0, 27.0, 32.0, 38.0, 45.0, 54.0, 66.0, 80.0, 97.0, 118.0, 140.0, 160.0]          # degrees from the front, to one side
## The plain head: how high, half its width, half its depth, how far back its middle is
const HEAD := [[-0.05, 0.060, 0.060, 0.004], [0.0, 0.055, 0.058, 0.000], [0.03, 0.057, 0.064, -0.010], [0.065, 0.068, 0.079, -0.017], [0.115, 0.079, 0.096, -0.010], [0.165, 0.084, 0.100, -0.004], [0.215, 0.080, 0.095, 0.0], [0.255, 0.053, 0.065, 0.0], [0.272, 0.010, 0.012, 0.0]]
const EYE := Vector3(0.0325, 0.1635, -0.0850)

static var _shapes := {}
static var _faces := {}           # whole faces and hands, painted: many people share one, and copying it is thirty times quicker than making it
static var _hands := {}


static func _hump(x: float, w: float) -> float:
	return exp(-(x / w) * (x / w))


static func _plain(y: float) -> Vector3:
	var i := 0
	while i < HEAD.size() - 2 and y > HEAD[i + 1][0]:
		i += 1
	var a: Array = HEAD[maxi(0, i - 1)]
	var b: Array = HEAD[i]
	var c: Array = HEAD[i + 1]
	var d: Array = HEAD[mini(HEAD.size() - 1, i + 2)]
	var t: float = clampf((y - b[0]) / (c[0] - b[0]), 0.0, 1.0)
	return Vector3(b[1], b[2], b[3]).cubic_interpolate(Vector3(c[1], c[2], c[3]), Vector3(a[1], a[2], a[3]), Vector3(d[1], d[2], d[3]), t)


## How far something stands out of the plain head there (x to the side)
static func _out(x: float, y: float, f: Dictionary) -> float:
	var u := absf(x)
	var o: float = 0.0050 * f["brow"] * _hump(y - 0.1815, 0.010) * smoothstep(0.066, 0.040, u) * (0.75 + 0.25 * smoothstep(0.004, 0.018, u))
	o -= 0.0105 * _hump(u - 0.0330, 0.0170) * _hump(y - 0.1630, 0.0120)
	var t := clampf((y - 0.112) / 0.066, 0.0, 1.0)                    # the nose: 0 at the tip, 1 between the eyes
	var high: float = lerpf(0.0225 * f["nose"], 0.0040, pow(t, 0.75)) * smoothstep(0.1035, 0.1125, y) * smoothstep(0.192, 0.174, y)
	o += high * _hump(u, lerpf(0.0125 * f["wide"], 0.0082, t))
	o += 0.0062 * _hump(u - 0.0125 * f["wide"], 0.0050) * _hump(y - 0.1125, 0.0055)          # its wings
	o += 0.0050 * f["cheek"] * _hump(u - 0.050, 0.020) * _hump(y - 0.136, 0.017)
	o -= 0.0030 * _hump(u - 0.052, 0.014) * _hump(y - 0.095, 0.016)
	o += 0.0050 * _hump(u, 0.030) * _hump(y - 0.088, 0.017)
	var m := smoothstep(0.0255, 0.0150, u)                            # the lips, the line between them, the dent under them
	o += (0.0034 * f["lips"] * _hump(y - 0.0915 + 0.10 * u, 0.0036) + 0.0044 * f["lips"] * _hump(y - 0.0812 - 0.06 * u, 0.0042)) * m
	o -= 0.0042 * _hump(y - 0.0865 - 0.03 * u, 0.0019) * smoothstep(0.0265, 0.0200, u)
	o -= 0.0030 * _hump(u, 0.022) * _hump(y - 0.0705, 0.0050)
	o += 0.0075 * f["chin"] * _hump(u, 0.022) * _hump(y - 0.0535, 0.0125)
	return o


## Where the skin is, in front: to put brows, moustaches and glasses on
static func front(x: float, y: float, v := 0, woman := false) -> float:
	var p := _plain(y)
	return p.z - p.y * sqrt(maxf(0.0, 1.0 - pow(x / p.x, 2.0))) - _out(x, y, _who(v, woman))


static func _who(v: int, woman: bool) -> Dictionary:
	var f := {"brow": [1.0, 1.25, 0.8, 1.1, 1.3][v], "nose": [1.0, 1.18, 0.88, 1.08, 1.12][v], "wide": [1.0, 0.92, 1.12, 1.05, 0.98][v], "cheek": [1.0, 0.7, 1.2, 0.9, 1.35][v], "chin": [1.0, 1.25, 0.85, 1.1, 0.95][v], "lips": [1.0, 0.8, 1.15, 0.9, 0.8][v]}
	if woman:
		f = {"brow": 0.35, "nose": 0.80 + 0.04 * v, "wide": 0.86, "cheek": 1.15, "chin": 0.65, "lips": 1.45}
	return f


## paint: "stubble" 0 to 1, "mask" (a dark mask: only the eyes show, in this colour)
static func face(st: SurfaceTool, skin: Color, v: int, woman: bool, brow: Color, paint := {}) -> void:
	var key := "%s %d %s %s %s" % [skin.to_html(), v, woman, brow.to_html(), paint]
	if not _faces.has(key):
		var own := SurfaceTool.new()
		own.begin(Mesh.PRIMITIVE_TRIANGLES)
		_face(own, skin, v, woman, brow, paint)
		own.generate_normals()
		_faces[key] = own.commit()
	st.append_from(_faces[key], 0, Transform3D())


static func _face(st: SurfaceTool, skin: Color, v: int, woman: bool, brow: Color, paint: Dictionary) -> void:
	var f := _who(v, woman)
	var key := "%d%s" % [v, woman]
	if not _shapes.has(key):                              # (the shape once; the colours each time)
		var rows: Array = []
		for y: float in ROWS:
			var p := _plain(y)
			var row := PackedVector3Array()
			for side: int in [1, -1]:
				for i in TURNS.size():
					if side < 0 and i == TURNS.size() - 1:
						row.append(Vector3(0, y, p.z + p.y))          # (the back of the head)
					var k: int = i if side > 0 else TURNS.size() - 1 - i
					if side < 0 and k == 0:
						continue
					var a := deg_to_rad(TURNS[k])
					var x: float = p.x * sin(a) * side
					row.append(Vector3(x, y, p.z - p.y * cos(a) - (_out(x, y, f) if a < PI / 2 else 0.0)))
			rows.append(_round(row))
		_shapes[key] = rows
	var shape: Array = _shapes[key]
	var stubble: float = paint.get("stubble", 0.0)
	var mask: bool = paint.has("mask")
	var tint: Array = []
	for row: PackedVector3Array in shape:
		var line := PackedColorArray()
		for q in row:
			line.append(_colour(q, skin, stubble, f["lips"]) if not mask else (paint["mask"] if q.z < 0.0 and q.y > 0.146 and q.y < 0.184 else skin))
		tint.append(line)
	st.set_smooth_group(7001)
	var n: int = shape[0].size()
	for r in shape.size() - 1:
		for i in n:
			var j := (i + 1) % n
			for q: Array in [[r, i], [r + 1, i], [r + 1, j], [r, i], [r + 1, j], [r, j]]:
				st.set_color(tint[q[0]][q[1]])
				st.add_vertex(shape[q[0]][q[1]])
	for s: float in [-1.0, 1.0]:
		_eye(st, s, skin if not mask else (paint["mask"] as Color), v, woman)
		var c := brow
		var last := []
		for i in 6:                                        # an eyebrow: thick in the middle, thin outside
			var t := i / 5.0
			var x := lerpf(0.0125, 0.0530, t) * s
			var y := 0.1795 + 0.0060 * sin(PI * minf(1.0, t * 0.80 + 0.12)) - 0.0035 * t
			if not woman:                                  # (a man who means it: drawn down in the middle)
				y += lerpf(-0.0042, 0.0022, minf(1.0, t * 1.4))
			var h: float = lerpf(0.0052, 0.0020, t) * (1.0 if not woman else 0.55)
			var z := front(x, y, v, woman)
			var now := [Vector3(x, y - h, front(x, y - h, v, woman) - 0.0004), Vector3(x, y, z - 0.0024), Vector3(x, y + h, front(x, y + h, v, woman) - 0.0004)]
			if i > 0:
				st.set_smooth_group(7010)
				st.set_color(c)
				for k in 2:
					for p: Vector3 in [last[k], now[k], now[k + 1], last[k], now[k + 1], last[k + 1]]:
						st.add_vertex(p)
			last = now
		if paint.get("ears", true):
			_ear(st, s, skin)


static func _round(row: PackedVector3Array) -> PackedVector3Array:          # once round, by its angle
	var l := Array(row)
	l.sort_custom(func(a: Vector3, b: Vector3) -> bool: return atan2(a.x, -a.z + 0.0) < atan2(b.x, -b.z + 0.0))
	return PackedVector3Array(l)


static func _colour(q: Vector3, skin: Color, stubble: float, lips: float) -> Color:
	var c := skin
	if q.z > 0.02:
		return c
	var u := absf(q.x)
	var warm := 0.55 * _hump(u - 0.046, 0.020) * _hump(q.y - 0.128, 0.018) + 0.65 * _hump(u, 0.012) * _hump(q.y - 0.117, 0.010)
	c = c.lerp(Color(minf(1.0, skin.r * 1.06), skin.g * 0.78, skin.b * 0.74, skin.a), warm)
	c = c.lerp(skin.darkened(0.30), 0.50 * _hump(u - 0.030, 0.016) * _hump(q.y - 0.1610, 0.0100))          # the sockets
	if stubble > 0.0:
		var where_ := smoothstep(0.112, 0.096, q.y) * smoothstep(0.026, 0.048, q.y) + 0.8 * _hump(u, 0.026) * _hump(q.y - 0.0995, 0.0055)
		c = c.lerp(Color(skin.r * 0.52, skin.g * 0.54, skin.b * 0.58, skin.a), clampf(where_, 0.0, 1.0) * stubble)
	var top := 0.0945 - 0.10 * u + 0.0010 * _hump(u - 0.006, 0.004)
	var low := 0.0772 + 0.14 * maxf(0.0, u - 0.006)
	var on := smoothstep(low - 0.0012, low + 0.0016, q.y) * smoothstep(top + 0.0012, top - 0.0016, q.y) * smoothstep(0.0265, 0.0225, u)
	c = c.lerp(Color(skin.r * 0.86, skin.g * 0.56, skin.b * 0.56, skin.a), on * minf(1.0, 0.62 * lips))
	c = c.lerp(Color(skin.r * 0.34, skin.g * 0.20, skin.b * 0.20, skin.a), 0.85 * _hump(q.y - 0.0865 - 0.03 * u, 0.0016) * smoothstep(0.0275, 0.0230, u))
	c = c.lerp(Color(skin.r * 0.30, skin.g * 0.20, skin.b * 0.18, skin.a), 0.8 * _hump(u - 0.0068, 0.0036) * _hump(q.y - 0.1050, 0.0026))          # nostrils
	return c


static func _dome(st: SurfaceTool, o: Vector3, r: float, from: float, to: float, wide: float, rim: Color, c: Color) -> void:          # part of a ball round the eye, from one height to another (degrees up from straight ahead)
	st.set_smooth_group(7020)
	var pt := func(e: float, a: float) -> Vector3: return o + Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * r
	for i in 4:
		var e0 := deg_to_rad(lerpf(from, to, i / 4.0))
		var e1 := deg_to_rad(lerpf(from, to, (i + 1) / 4.0))
		for k in 8:
			var a0 := deg_to_rad(lerpf(-wide, wide, k / 8.0))
			var a1 := deg_to_rad(lerpf(-wide, wide, (k + 1) / 8.0))
			var bend := func(a: float) -> float: return 1.0 - 0.85 * pow(absf(a) / deg_to_rad(wide), 2.0) if i == 0 else 1.0          # (the lids meet at the corners)
			var bend1 := func(_a: float) -> float: return 1.0
			for q: Array in [[e0 * bend.call(a0), a0, i], [e1 * bend1.call(a0), a0, i + 1], [e1 * bend1.call(a1), a1, i + 1], [e0 * bend.call(a0), a0, i], [e1 * bend1.call(a1), a1, i + 1], [e0 * bend.call(a1), a1, i]]:
				st.set_color(rim if q[2] == 0 else c)
				st.add_vertex(pt.call(q[0], q[1]))


static func ball(st: SurfaceTool, at: Vector3, r: Vector3, c: Color, sides := 10, rings := 6) -> void:
	st.set_smooth_group(7030)
	st.set_color(c)
	var pt := func(i: int, k: int) -> Vector3:
		var e := -PI / 2 + PI * i / rings
		var a := TAU * k / sides
		return at + Vector3(cos(e) * cos(a) * r.x, sin(e) * r.y, cos(e) * sin(a) * r.z)
	for i in rings:
		for k in sides:
			for q: Array in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]:
				st.add_vertex(pt.call(q[0], q[1]))


static func _eye(st: SurfaceTool, s: float, skin: Color, v: int, woman: bool) -> void:
	var o := Vector3(EYE.x * s, EYE.y, EYE.z)
	ball(st, o, Vector3.ONE * 0.0122, Color(0.86, 0.84, 0.81, 0.25), 12, 8)
	var iris: Color = [Color(0.22, 0.36, 0.48, 0.25), Color(0.26, 0.15, 0.08, 0.25), Color(0.24, 0.34, 0.20, 0.25), Color(0.30, 0.38, 0.44, 0.25), Color(0.20, 0.12, 0.07, 0.25)][v % 5]
	ball(st, o + Vector3(-0.0006 * s, 0, -0.0088), Vector3(0.0059, 0.0059, 0.0038), iris, 12, 6)
	ball(st, o + Vector3(-0.0006 * s, 0, -0.0106), Vector3(0.0028, 0.0028, 0.0025), Color(0.02, 0.02, 0.02, 0.25), 8, 4)
	_dome(st, o, 0.0137, 17.0 if not woman else 22.0, 100.0, 78.0, Color(0.10, 0.07, 0.06), skin.darkened(0.09))
	_dome(st, o, 0.0134, -21.0, -95.0, 78.0, skin.darkened(0.24), skin.darkened(0.05))


static func _ear(st: SurfaceTool, s: float, skin: Color) -> void:
	st.set_smooth_group(7040)
	var o := Vector3(0.0835 * s, 0.1470, 0.0060)
	var last := []
	for i in 13:                                            # the rim: a bent little sausage from the top round the back to the lobe
		var a := lerpf(-0.35, PI + 0.55, i / 12.0)
		var r := Vector2(0.0125, 0.0270 if a < PI * 0.6 else 0.0255)
		var c := o + Vector3((0.0075 + 0.0050 * sin(a)) * s, cos(a) * r.y, sin(a) * r.x)
		var now := []
		for k in 5:
			var b := TAU * k / 5.0
			now.append(c + Vector3(cos(b) * s, sin(b) * cos(a), sin(b) * sin(a)) * (0.0046 if i < 10 else 0.0056))
		if i > 0:
			for k in 5:
				var l := (k + 1) % 5
				st.set_color(skin.lerp(Color(skin.r, skin.g * 0.86, skin.b * 0.84, skin.a), 0.5))
				for p: Vector3 in [last[k], now[k], now[l], last[k], now[l], last[l]]:
					st.add_vertex(p)
		last = now
	ball(st, o + Vector3(0.0035 * s, 0, 0.0040), Vector3(0.0060, 0.0225, 0.0115), skin.darkened(0.22), 8, 6)


## A bent tube through points, thinner towards the end, round at the tip
static func tube(st: SurfaceTool, pts: Array, radii: Array, c: Color, sides := 7, flat := 1.0, across := Vector3.RIGHT) -> void:
	st.set_smooth_group(7100 + hash(pts[0]) % 800)
	st.set_color(c)
	var rings: Array = []
	var n := pts.size()
	for i in n + 1:
		var tip := i == n
		var j := mini(i, n - 1)
		var d: Vector3 = (pts[mini(j + 1, n - 1)] - pts[maxi(j - 1, 0)]).normalized()
		var a := (across - d * across.dot(d)).normalized()
		var b := d.cross(a)
		var o: Vector3 = pts[j] + (d * radii[j] * 0.75 if tip else Vector3.ZERO)
		var r: float = radii[j] * (0.45 if tip else 1.0)
		var ring := []
		for k in sides:
			var t := TAU * k / sides
			ring.append(o + a * cos(t) * r * flat + b * sin(t) * r)
		rings.append(ring)
	for i in n:
		for k in sides:
			var l := (k + 1) % sides
			for p: Vector3 in [rings[i][k], rings[i + 1][k], rings[i + 1][l], rings[i][k], rings[i + 1][l], rings[i][l]]:
				st.add_vertex(p)
	for k in range(1, sides - 1):
		for p: Vector3 in [rings[n][0], rings[n][k], rings[n][k + 1]]:
			st.add_vertex(p)


## A hand at the end of an arm that hangs a little forward (folk.gd), closed round something that points ahead. s: 1 the right hand, -1 the left.
static func hand(st: SurfaceTool, s: float, c: Color) -> void:
	var key := "%s %d" % [c.to_html(), int(s)]
	if not _hands.has(key):
		var own := SurfaceTool.new()
		own.begin(Mesh.PRIMITIVE_TRIANGLES)
		_hand(own, s, c)
		own.generate_normals()
		_hands[key] = own.commit()
	st.append_from(_hands[key], 0, Transform3D())


static func _hand(st: SurfaceTool, s: float, c: Color) -> void:
	var down := Vector3(0, -0.895, -0.446)
	var ahead := Vector3(0, 0.446, -0.895)
	var into := Vector3(-s, 0, 0)
	var wrist := Vector3(0.002 * s, -0.488, -0.086)
	tube(st, [wrist - down * 0.030, wrist, wrist + down * 0.030, wrist + down * 0.066, wrist + down * 0.090], [0.0270, 0.0275, 0.0370, 0.0405, 0.0365], c, 12, 0.40, Vector3.RIGHT)
	var knuckles := wrist + down * 0.086 - into * 0.002
	for i in 4:
		var o: Vector3 = knuckles + ahead * (0.0285 - 0.0190 * i) - down * [0.004, 0.0, 0.002, 0.008][i]
		var l: float = [0.95, 1.05, 1.0, 0.80][i]
		var p1: Vector3 = o + (down * 0.86 + into * 0.35).normalized() * 0.031 * l
		var p2: Vector3 = p1 + (down * 0.30 + into * 0.95).normalized() * 0.021 * l
		var p3: Vector3 = p2 + (into * 0.62 - down * 0.80).normalized() * 0.016 * l
		tube(st, [o - down * 0.012, o, o.lerp(p1, 0.55), p1, p2, p3], [0.0088, 0.0104, 0.0090, 0.0094, 0.0084, 0.0074], c, 7, 1.0, ahead)
	var t0 := wrist + down * 0.022 + ahead * 0.026 + into * 0.006
	var t1 := t0 + (down * 0.62 + ahead * 0.50 + into * 0.55).normalized() * 0.034
	var t2 := t1 + (down * 0.80 + ahead * 0.10 + into * 0.60).normalized() * 0.026
	tube(st, [t0 - down * 0.010, t0, t1, t1.lerp(t2, 0.5), t2], [0.0120, 0.0135, 0.0110, 0.0104, 0.0088], c, 8, 1.0, into)
