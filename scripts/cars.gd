extends RefCounted
## Today's cars (asked, 28 December 2026: they looked folded out of card): a rounded body drawn through ribs, a greenhouse of bent glass, wheel arches, doors you can see, lamps, tyres on alloy wheels.
## mesh(k): k as in street.gd BODIES (a hatchback, an estate, a van), the same size as before. Surfaces: 0 everything but the glass (shaders/car.gdshader), 1 the glass, 2 the number plates.
## Simpler versions for further off are inside the mesh (ImporterMesh.generate_lods).
const K := preload("res://scripts/battle/models_mats.gd")
const Machines := preload("res://scripts/machines.gd")
const MB = K.MB

## ribs: z, half as wide as it is, underneath, where it's widest, the top; cab: foot of the windscreen, its top, top of the back window, its foot
const SHAPE := [
	{"ribs": [[-1.99, 0.52, 0.40, 0.50, 0.57], [-1.955, 0.66, 0.30, 0.50, 0.625], [-1.86, 0.775, 0.235, 0.54, 0.70], [-1.60, 0.835, 0.21, 0.58, 0.79], [-0.95, 0.865, 0.20, 0.62, 0.90], [0.20, 0.875, 0.20, 0.64, 0.935], [1.35, 0.86, 0.21, 0.66, 0.955], [1.72, 0.825, 0.26, 0.67, 0.955], [1.90, 0.765, 0.32, 0.66, 0.93], [1.96, 0.66, 0.40, 0.64, 0.86]],
		"cab": [-1.06, -0.26, 1.36, 1.86], "tall": 1.455, "wheels": [-1.24, 1.22], "doors": [-0.86, 0.22, 1.10]},
	{"ribs": [[-2.29, 0.54, 0.40, 0.50, 0.57], [-2.25, 0.69, 0.30, 0.50, 0.62], [-2.14, 0.80, 0.235, 0.54, 0.69], [-1.85, 0.855, 0.21, 0.58, 0.78], [-1.05, 0.885, 0.20, 0.62, 0.89], [0.20, 0.895, 0.20, 0.64, 0.93], [1.70, 0.88, 0.21, 0.66, 0.955], [2.05, 0.845, 0.26, 0.67, 0.955], [2.23, 0.78, 0.32, 0.66, 0.93], [2.29, 0.67, 0.40, 0.64, 0.86]],
		"cab": [-1.14, -0.30, 1.72, 2.17], "tall": 1.47, "wheels": [-1.38, 1.36], "doors": [-0.92, 0.18, 1.14]},
	{"ribs": [[-2.56, 0.62, 0.42, 0.62, 0.78], [-2.52, 0.78, 0.32, 0.62, 0.86], [-2.42, 0.90, 0.25, 0.68, 0.96], [-2.15, 0.955, 0.225, 0.74, 1.08], [-1.75, 0.975, 0.22, 0.78, 1.17], [0.0, 0.98, 0.22, 0.80, 1.20], [2.20, 0.975, 0.23, 0.82, 1.21], [2.44, 0.965, 0.28, 0.82, 1.21], [2.51, 0.95, 0.34, 0.80, 1.21], [2.54, 0.92, 0.40, 0.78, 1.20]],
		"cab": [-1.90, -1.12, 2.42, 2.50], "tall": 2.0, "wheels": [-1.60, 1.50], "doors": [-1.52, -0.42], "van": true},
	# 3 an ambulance, 4 the round little van of the 1970s, 5 a round bus of that time (its near wheels are put on by hand: spotart.gd)
	{"ribs": [[-2.66, 0.64, 0.44, 0.66, 0.82], [-2.62, 0.80, 0.34, 0.66, 0.92], [-2.50, 0.92, 0.27, 0.72, 1.04], [-2.20, 0.965, 0.24, 0.80, 1.17], [-1.80, 0.98, 0.235, 0.84, 1.24], [0.0, 0.985, 0.235, 0.86, 1.26], [2.35, 0.98, 0.24, 0.88, 1.26], [2.55, 0.97, 0.30, 0.88, 1.26], [2.62, 0.955, 0.36, 0.86, 1.26], [2.65, 0.92, 0.42, 0.84, 1.25]],
		"cab": [-1.95, -1.15, 2.52, 2.60], "tall": 2.46, "wheels": [-1.75, 1.65], "doors": [-1.60, -0.45], "van": true, "stripe": Color(0.82, 0.10, 0.12)},
	{"ribs": [[-2.10, 0.42, 0.46, 0.66, 0.80], [-2.06, 0.60, 0.38, 0.66, 0.94], [-1.95, 0.75, 0.30, 0.68, 1.05], [-1.70, 0.84, 0.27, 0.70, 1.12], [-1.20, 0.870, 0.26, 0.72, 1.15], [0.0, 0.875, 0.26, 0.72, 1.16], [1.55, 0.86, 0.27, 0.72, 1.15], [1.85, 0.80, 0.31, 0.71, 1.12], [2.00, 0.70, 0.38, 0.70, 1.07], [2.06, 0.55, 0.46, 0.70, 1.00]],
		"cab": [-1.92, -1.50, 1.72, 1.96], "tall": 1.92, "wheels": [-1.30, 1.30], "doors": [-1.36, -0.55], "van": true, "upper": Color(0.90, 0.88, 0.82), "panes": [[-1.40, -0.62], [-0.48, 0.42], [0.54, 1.40]]},
	{"ribs": [[-4.32, 0.70, 0.52, 0.80, 1.00], [-4.27, 0.88, 0.42, 0.80, 1.15], [-4.12, 1.03, 0.36, 0.82, 1.28], [-3.80, 1.12, 0.34, 0.86, 1.37], [-3.10, 1.150, 0.33, 0.88, 1.40], [0.0, 1.155, 0.33, 0.88, 1.41], [3.40, 1.14, 0.33, 0.88, 1.40], [3.95, 1.06, 0.37, 0.86, 1.36], [4.20, 0.92, 0.44, 0.84, 1.28], [4.30, 0.72, 0.52, 0.82, 1.16]],
		"cab": [-4.20, -3.78, 3.72, 4.14], "tall": 2.50, "wheels": [-2.40, 2.60], "doors": [], "van": true, "wheel": 0.48, "upper": Color(0.92, 0.89, 0.78), "one_side": true,
		"panes": [[-3.62, -2.62], [-2.48, -1.40], [-1.26, -0.18], [-0.04, 1.04], [1.18, 2.26], [2.40, 3.40]]},
]
static var _made := {}
static var _paint: ShaderMaterial


static func paint() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = load("res://shaders/car.gdshader")
	return _paint


## One of them on its own, in its own colour
static func one(k: int, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(k, null)
	var m: ShaderMaterial = paint().duplicate()
	m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	mi.set_surface_override_material(0, m)
	mi.visibility_range_end = 420.0
	return mi


## A rib at z, between the ones that are written down, smoothly
static func _rib(b: Dictionary, z: float) -> Array:
	var r: Array = b["ribs"]
	for i in r.size() - 1:
		if z <= r[i + 1][0]:
			var t: float = clampf((z - r[i][0]) / (r[i + 1][0] - r[i][0]), 0.0, 1.0)
			var out := [z]
			for k in range(1, 5):
				var p0: float = r[maxi(i - 1, 0)][k]
				var p1: float = r[i][k]
				var p2: float = r[i + 1][k]
				var p3: float = r[mini(i + 2, r.size() - 1)][k]
				var z0: float = r[maxi(i - 1, 0)][0]
				var z3: float = r[mini(i + 2, r.size() - 1)][0]
				var span: float = r[i + 1][0] - r[i][0]
				var m1: float = (p2 - p0) / maxf(0.001, r[i + 1][0] - z0) * span
				var m2: float = (p3 - p1) / maxf(0.001, z3 - r[i][0]) * span
				if (p2 - p1) * m1 <= 0.0:
					m1 = 0.0
				if (p2 - p1) * m2 <= 0.0:
					m2 = 0.0
				m1 = clampf(m1, -absf(p2 - p1) * 3.0, absf(p2 - p1) * 3.0)
				m2 = clampf(m2, -absf(p2 - p1) * 3.0, absf(p2 - p1) * 3.0)
				var t2 := t * t
				var t3 := t2 * t
				out.append(p1 * (2 * t3 - 3 * t2 + 1) + m1 * (t3 - 2 * t2 + t) + p2 * (3 * t2 - 2 * t3) + m2 * (t3 - t2))
			return out
	return r[-1]


## Half a rib: from under the middle round to the middle of the top. [x, y]
static func _half(q: Array) -> PackedVector2Array:
	var w: float = q[1]
	var lo: float = q[2]
	var mid: float = q[3]
	var hi: float = q[4]
	return PackedVector2Array([Vector2(0, lo), Vector2(w * 0.86, lo), Vector2(w * 0.955, lo + (mid - lo) * 0.16), Vector2(w * 0.985, lo + (mid - lo) * 0.55), Vector2(w, mid), Vector2(w * 0.992, mid + (hi - mid) * 0.42), Vector2(w * 0.965, mid + (hi - mid) * 0.80),
		Vector2(w * 0.90, hi - (hi - mid) * 0.03), Vector2(w * 0.60, hi + 0.018), Vector2(0, hi + 0.026)])


## How far out the side is at (z, y)
static func _side(b: Dictionary, z: float, y: float) -> float:
	var h := _half(_rib(b, z))
	for i in range(1, h.size() - 1):
		if y <= h[i + 1].y:
			return lerpf(h[i].x, h[i + 1].x, clampf((y - h[i].y) / maxf(0.001, h[i + 1].y - h[i].y), 0.0, 1.0))
	return h[-2].x


## A bent sheet: rows of points, with normals from its neighbours
static func _sheet(h: MB, rows: Array, out: Vector3) -> void:
	var nr := rows.size()
	var n: int = (rows[0] as PackedVector3Array).size()
	var nor: Array = []
	for r in nr:
		var l := PackedVector3Array()
		for i in n:
			var a: Vector3 = rows[r][mini(i + 1, n - 1)] - rows[r][maxi(i - 1, 0)]
			var c: Vector3 = rows[mini(r + 1, nr - 1)][i] - rows[maxi(r - 1, 0)][i]
			var v := a.cross(c).normalized()
			l.append(v if v.dot(out) >= 0.0 else -v)
		nor.append(l)
	for r in nr - 1:
		for i in n - 1:
			h.tri_s(rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], nor[r][i], nor[r][i + 1], nor[r + 1][i + 1])
			h.tri_s(rows[r][i], rows[r + 1][i + 1], rows[r + 1][i], nor[r][i], nor[r + 1][i + 1], nor[r + 1][i])


## A patch lying on the side of the body
static func _patch(h: MB, b: Dictionary, s: float, z0: float, z1: float, y0: float, y1: float, off: float, nz := 1, ny := 4) -> void:
	var rows := []
	for j in ny + 1:
		var l := PackedVector3Array()
		var y := lerpf(y0, y1, float(j) / ny)
		for i in nz + 1:
			var z := lerpf(z0, z1, float(i) / nz)
			l.append(Vector3(s * (_side(b, z, y) + off), y, z))
		rows.append(l)
	_sheet(h, rows, Vector3(s, 0, 0))


static func _wheel(h: MB, o: Vector3, s: float, r: float) -> void:
	h.push(Transform3D(Basis(Vector3(0, s, 0), Vector3(s, 0, 0), Vector3(0, 0, -1)) if s > 0.0 else Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)), o))          # (+Y looks out of the car)
	h.dirt = 0.55
	h.raw(Color(0.045, 0.045, 0.048), 0.86)                      # (there are two thousand cars: every triangle here counts eight thousand times)
	h.lathe(PackedVector2Array([Vector2(r * 0.93, -0.175), Vector2(r, -0.14), Vector2(r, -0.03), Vector2(r * 0.90, 0.006), Vector2(r * 0.665, 0.0)]), 20, true, 60.0)
	h.raw(Color(0.025, 0.025, 0.027), 0.8)
	h.lathe(PackedVector2Array([Vector2(0, -0.075), Vector2(r * 0.66, -0.075)]), 14)
	h.raw(Color(0.56, 0.57, 0.59), 0.32, 0.75)
	h.lathe(PackedVector2Array([Vector2(r * 0.60, -0.07), Vector2(r * 0.63, -0.012), Vector2(r * 0.68, 0.0)]), 20, true, 60.0)
	for i in 5:                                                 # five spokes, broad at the rim, a ridge down the middle
		var a := TAU * i / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		var e := d.cross(Vector3.UP)
		var p := [d * r * 0.12 - e * r * 0.075, d * r * 0.63 - e * r * 0.125, d * r * 0.63 + e * r * 0.125, d * r * 0.12 + e * r * 0.075]
		var q := [d * r * 0.12 + Vector3.UP * 0.004, d * r * 0.63 - Vector3.UP * 0.008]
		var low := Vector3.DOWN * 0.03
		h.quad(p[0] + low, p[1] + low, q[1], q[0], Vector3.UP - e * 0.5)
		h.quad(q[0], q[1], p[2] + low, p[3] + low, Vector3.UP + e * 0.5)
	h.lathe(PackedVector2Array([Vector2(r * 0.19, -0.03), Vector2(r * 0.17, 0.002), Vector2(0, 0.007)]), 10, true, 50.0)
	h.pop()


## Corners that are the same become one, so that generate_lods() has something to join
static func _indexed(a: Array) -> Array:
	var seen := {}
	var index := PackedInt32Array()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var t := PackedVector2Array()
	var x := PackedByteArray()
	for i in (a[0] as PackedVector3Array).size():
		var key := [(a[0][i] as Vector3).snappedf(0.0002), (a[1][i] as Vector3).snappedf(0.01), a[2][i], a[3][i], a[4][i * 4], a[4][i * 4 + 3]]
		if not seen.has(key):
			seen[key] = v.size()
			v.append(a[0][i])
			n.append(a[1][i])
			c.append(a[2][i])
			t.append(a[3][i])
			for j in 4:
				x.append(a[4][i * 4 + j])
		index.append(seen[key])
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v
	out[Mesh.ARRAY_NORMAL] = n
	out[Mesh.ARRAY_COLOR] = c
	out[Mesh.ARRAY_TEX_UV] = t
	out[Mesh.ARRAY_CUSTOM0] = x
	out[Mesh.ARRAY_INDEX] = index
	return out


static func mesh(k: int, plate: Material) -> Mesh:
	var key := k if plate != null else k + 100
	if _made.has(key):
		return _made[key]
	var b: Dictionary = SHAPE[k]
	var van: bool = b.has("van")
	var h := MB.new()
	h.dirt_top = 0.75
	var r: Array = b["ribs"]
	var z0: float = r[0][0]
	var z1: float = r[-1][0]
	# the body
	var zs: Array = []
	for i in r.size() - 1:
		var n := 2 if i < 4 or i > r.size() - 5 else 4
		for j in n:
			zs.append(lerpf(r[i][0], r[i + 1][0], float(j) / n))
	zs.append(z1)
	var rings := []
	for z: float in zs:
		var p := _half(_rib(b, z))
		var ring := PackedVector3Array()
		for i in p.size():
			ring.append(Vector3(p[i].x, p[i].y, z))
		for i in range(p.size() - 2, 0, -1):
			ring.append(Vector3(-p[i].x, p[i].y, z))
		rings.append(ring)
	h.paint(1.0, 0.30, 0.25)
	h.loft(rings, true, true, true)
	# the greenhouse: rings of glass from the belt to the roof, bent in front and behind
	var c: Array = b["cab"]
	var y0: float = _rib(b, c[0])[4] - 0.015
	var y1: float = b["tall"]
	var w0: float = _rib(b, 0.0)[1] * 0.925
	var w1: float = w0 * (0.93 if van else 0.80)
	var ring_at := func(t: float, off: float) -> PackedVector3Array:          # t: 0 at the belt, 1 at the roof
		var out := PackedVector3Array()
		var y := lerpf(y0, y1, t)
		var w := lerpf(w0, w1, pow(t, 1.35)) + off
		var f := lerpf(c[0], c[1], t) - off
		var e := lerpf(c[3], c[2], pow(t, 1.15)) + off
		var bow := 0.10 if not van else 0.07
		for i in 9:                                          # across the front
			var x := lerpf(-1.0, 1.0, i / 8.0)
			out.append(Vector3(w * x * 0.985, y, f + bow * x * x))
		for i in range(1, 6):                                # down the right side
			out.append(Vector3(w, y, lerpf(f + bow, e - bow * 0.7, i / 6.0)))
		for i in 7:                                          # across the back
			var x := lerpf(1.0, -1.0, i / 6.0)
			out.append(Vector3(w * x * 0.985, y, e - bow * 0.7 * x * x))
		for i in range(1, 6):
			out.append(Vector3(-w, y, lerpf(e - bow * 0.7, f + bow, i / 6.0)))
		return out
	var from := func(i0: int, i1: int, t0: float, t1: float, off: float, out: Vector3) -> void:          # a sheet of it, between two of the ring's points
		var rows := []
		for j in 5:
			var ring: PackedVector3Array = ring_at.call(lerpf(t0, t1, j / 4.0), off)
			var l := PackedVector3Array()
			for i in range(i0, i1 + 1):
				l.append(ring[i % ring.size()])
			rows.append(l)
		_sheet(h, rows, out)
	if van:
		h.paint(1.0, 0.30, 0.25)
		if b.has("upper"):
			h.raw(b["upper"], 0.35, 0.1)
		var body := []
		for j in 6:
			body.append(ring_at.call(j / 5.0, 0.0))
		h.loft(body, false, false, true)
	h.use("glass")
	h.raw(Color(0.02, 0.022, 0.025), 0.08)
	if van:
		from.call(0, 8, 0.05, 0.93, 0.008, Vector3.FORWARD)
		for s: float in [-1.0, 1.0]:
			for q: Array in b.get("panes", [[INF, -0.50]]):
				var l0 := []
				for j in 4:
					var t := lerpf(0.10, 0.80, j / 3.0)
					var w := lerpf(w0, w1, pow(t, 1.35)) + 0.008
					l0.append(PackedVector3Array([Vector3(s * w, lerpf(y0, y1, t), lerpf(c[0], c[1], t) + 0.20 if is_inf(q[0]) else float(q[0])), Vector3(s * w, lerpf(y0, y1, t), q[1])]))
				_sheet(h, l0, Vector3(s, 0, 0))
			from.call(14 if s > 0.0 else 17, 17 if s > 0.0 else 20, 0.18, 0.82, 0.008, Vector3.BACK)
	else:
		from.call(0, 8, 0.0, 1.0, 0.0, Vector3.FORWARD)
		from.call(8, 14, 0.0, 1.0, 0.0, Vector3.RIGHT)
		from.call(14, 20, 0.0, 1.0, 0.0, Vector3.BACK)
		from.call(20, 26, 0.0, 1.0, 0.0, Vector3.LEFT)
	h.use("paint")
	h.paint(1.0, 0.30, 0.25)
	if b.has("upper"):
		h.raw(b["upper"], 0.35, 0.1)
	var roof := []                                              # the roof, its edge rounded over
	for q: Array in [[-0.012, 0.016], [0.012, 0.016], [0.034, 0.0], [0.048, -0.05], [0.058, -0.20], [0.063, -0.40]]:
		var ring: PackedVector3Array = ring_at.call(1.0, 0.0)
		var mid := Vector3(0, y1, (float(c[1]) + float(c[2])) * 0.5)
		var l := PackedVector3Array()
		for p in ring:
			var d := p - mid
			var k2 := 1.0 + float(q[1]) / maxf(0.2, Vector2(d.x, d.z).length())
			l.append(Vector3(mid.x + d.x * k2, y1 + float(q[0]), mid.z + d.z * k2))
		roof.append(l)
	h.loft(roof, true, true, true)
	if not van:                                                 # pillars: in front, between the doors, behind
		var lo: PackedVector3Array = ring_at.call(0.0, 0.004)
		var md: PackedVector3Array = ring_at.call(0.5, 0.006)
		var hi: PackedVector3Array = ring_at.call(1.0, 0.002)
		for q: Array in [[0, 0.034], [8, 0.034], [14, 0.050], [20, 0.050]]:
			Machines.pipe(h, [lo[q[0]], md[q[0]], hi[q[0]]], q[1], 7, false)
		h.raw(Color(0.03, 0.03, 0.032), 0.35)
		for s: float in [-1.0, 1.0]:
			for z: float in [float(b["doors"][1]), float(b["doors"][2]) + 0.10]:
				var l0 := []
				for j in 4:
					var t := j / 3.0
					var w := lerpf(w0, w1, pow(t, 1.35)) + 0.006
					l0.append(PackedVector3Array([Vector3(s * w, lerpf(y0, y1, t), z - 0.035 - 0.05 * t), Vector3(s * w, lerpf(y0, y1, t), z + 0.035 - 0.05 * t)]))
				_sheet(h, l0, Vector3(s, 0, 0))
			var strip := []                                     # rubber along the foot of the windows
			for t: float in [-0.02, 0.045]:
				var w := lerpf(w0, w1, pow(maxf(t, 0.0), 1.35)) + 0.016
				strip.append(PackedVector3Array([Vector3(s * w, lerpf(y0, y1, t), float(c[0]) + 0.16), Vector3(s * w, lerpf(y0, y1, t), 0.2), Vector3(s * w, lerpf(y0, y1, t), float(c[3]) - 0.10)]))
			_sheet(h, strip, Vector3(s, 0, 0))
	# doors, handles, sills, arches, mirrors
	var dark := Color(0.022, 0.022, 0.024)
	for s: float in [-1.0, 1.0]:
		var top: float = _rib(b, 0.0)[4] - 0.05
		h.raw(dark, 0.6)
		for z: float in b["doors"]:
			_patch(h, b, s, z - 0.006, z + 0.006, 0.30, top, 0.006, 1, 8)
		if b["doors"].size() > 0:
			_patch(h, b, s, b["doors"][0], b["doors"][-1], 0.300, 0.312, 0.006, 6, 1)
		if b.has("stripe"):
			h.raw(b["stripe"], 0.4)
			_patch(h, b, s, -2.10, 2.50, 0.92, 1.10, 0.004, 8, 2)
			h.raw(dark, 0.6)
		if k == 2:                                              # the sliding door's rail
			_patch(h, b, s, -0.30, 2.20, 0.93, 0.955, 0.003, 4, 1)
		h.raw(Color(0.05, 0.05, 0.053), 0.75)
		_patch(h, b, s, float(b["wheels"][0]) + 0.46, float(b["wheels"][1]) - 0.46, float(_rib(b, 0.0)[2]) + 0.005, float(_rib(b, 0.0)[2]) + 0.075, 0.006, 4, 2)
		h.paint(0.92, 0.32, 0.25)
		for i in b["doors"].size() - 1:
			var z: float = b["doors"][i + 1] - 0.14
			h.bbox(Vector3(s * (_side(b, z, top - 0.10) + 0.012), top - 0.10, z), Vector3(0.022, 0.026, 0.15), 0.008)
		for z: float in b["wheels"]:
			var rr: float = b.get("wheel", 0.315)
			var x := _side(b, z, rr + 0.205)
			h.raw(Color(0.012, 0.012, 0.013), 0.95)
			var fan := PackedVector3Array()
			for i in 13:
				var a := PI * lerpf(-0.10, 1.10, i / 12.0)
				fan.append(Vector3(s * (_side(b, z + cos(a) * (rr + 0.057), clampf(rr + 0.015 + sin(a) * (rr + 0.057), 0.22, 0.95)) + 0.004), maxf(0.20, rr + 0.015 + sin(a) * (rr + 0.057)), z + cos(a) * (rr + 0.057)))
			for i in 12:
				h.tri(Vector3(s * (x + 0.004), rr + 0.015, z), fan[i], fan[i + 1], Vector3(s, 0, 0))
			h.paint(1.0, 0.30, 0.25)
			var lip: Array = []
			for i in 13:
				var a := PI * lerpf(-0.08, 1.08, i / 12.0)
				lip.append(Vector3(s * (_side(b, z + cos(a) * (rr + 0.065), clampf(rr + 0.015 + sin(a) * (rr + 0.065), 0.22, 0.75)) - 0.004), rr + 0.015 + sin(a) * (rr + 0.065), z + cos(a) * (rr + 0.065)))
			Machines.pipe(h, lip, 0.022, 5, false)
			var r0: float = b.get("wheel", 0.315)
			if not (b.has("one_side") and s > 0.0):
				_wheel(h, Vector3(s * (x + 0.040), r0, z), s, r0)
			h.dirt = 1.0
		h.paint(1.0, 0.30, 0.25)
		var mz: float = float(c[0]) + 0.34
		h.push_at(Vector3(s * (w0 + 0.13), y0 + 0.085, mz), Basis(Vector3.UP, -0.10 * s))
		h.stack_x(PackedVector2Array([Vector2(-0.05, -0.05), Vector2(0.045, -0.06), Vector2(0.055, 0.055), Vector2(-0.02, 0.06), Vector2(-0.065, 0.02)]), [[-0.085, 0.012], [-0.06, 0.0], [0.05, 0.0], [0.085, 0.022]])
		h.use("glass")
		h.box(Vector3(0, 0.0, 0.056), Vector3(0.14, 0.085, 0.004))
		h.use("paint")
		h.pop()
		h.raw(dark, 0.6)
		h.cyl(Vector3(s * (w0 - 0.01), y0 + 0.03, mz), Vector3(s * (w0 + 0.08), y0 + 0.05, mz), 0.020, 7)
		# lamps
		var fw: float = r[1][1]
		h.raw(Color(0.04, 0.04, 0.045), 0.25, 0.2)
		h.push_at(Vector3(s * fw * 0.835, r[1][4] - 0.050, r[1][0] + 0.035), Basis(Vector3.UP, -0.42 * s) * Basis(Vector3.RIGHT, -0.18))
		h.bbox(Vector3.ZERO, Vector3(0.38, 0.125, 0.16), 0.035)
		h.raw(Color(0.66, 0.69, 0.71), 0.10, 0.35)
		h.bbox(Vector3(0.05 * s, 0.004, -0.012), Vector3(0.24, 0.092, 0.15), 0.028)
		h.lamp(Color(0.92, 0.50, 0.08), 0.02)
		h.bbox(Vector3(-0.125 * s * -1.0, -0.004, -0.008), Vector3(0.07, 0.075, 0.15), 0.02)
		h.pop()
		var ty: float = r[-2][3] + (0.12 if not van else 0.20)
		var tw: float = r[-2][1]
		h.push_at(Vector3(s * tw * (0.945 if not van else 0.965), ty, r[-2][0] - 0.02), Basis(Vector3.UP, 0.42 * s if not van else 0.12 * s))
		h.lamp(Color(0.50, 0.015, 0.02), 0.03)
		h.bbox(Vector3.ZERO, Vector3(0.21 if not van else 0.10, 0.20 if not van else 0.44, 0.13), 0.03)
		h.lamp(Color(0.80, 0.76, 0.74), 0.0)
		h.bbox(Vector3(0, -0.035, 0.004), Vector3(0.15 if not van else 0.075, 0.035, 0.13), 0.01)
		h.pop()
	# the nose: a grille, an air intake, a dark lip under it; behind: the lid's edges, a dark bumper, an exhaust, wipers
	var ny: float = r[1][3]
	h.raw(dark, 0.45, 0.2)
	h.bbox(Vector3(0, ny + 0.055, z0 + 0.012), Vector3(float(r[0][1]) * 1.05, 0.055, 0.05), 0.015)
	h.bbox(Vector3(0, ny - 0.13, z0 + 0.035), Vector3(float(r[1][1]) * 1.45, 0.11, 0.10), 0.03)
	h.raw(Color(0.62, 0.63, 0.64), 0.25, 0.85)
	h.cyl(Vector3(0, ny + 0.058, z0 - 0.010), Vector3(0, ny + 0.058, z0 - 0.020), 0.036, 14)
	h.box(Vector3(0, ny + 0.055, z0 - 0.014), Vector3(float(r[0][1]) * 0.98, 0.008, 0.006))
	h.raw(Color(0.05, 0.05, 0.053), 0.75)
	h.bbox(Vector3(0, float(r[-1][2]) + 0.04, z1 - 0.02), Vector3(float(r[-1][1]) * 2.0, 0.15, 0.10), 0.035)
	h.raw(dark, 0.6)
	if van:
		h.box(Vector3(0, 1.25, z1 + 0.004), Vector3(0.012, 1.35, 0.006))
	h.raw(Color(0.40, 0.40, 0.41), 0.35, 0.8)
	h.cyl(Vector3(-0.42, 0.24, z1 - 0.16), Vector3(-0.42, 0.235, z1 + 0.02), 0.030, 10)
	h.raw(dark, 0.6)
	for x: float in [-0.32, 0.22]:
		var g: PackedVector3Array = ring_at.call(0.03, 0.014)
		var g2: PackedVector3Array = ring_at.call(0.20, 0.014)
		var i0 := 4 if x > 0.0 else 1
		h.cyl(g[i0], g2[i0 + 3], 0.007, 5)
	# number plates
	h.use("plate")
	h.raw(Color.WHITE)
	for e: Array in [[z0 - 0.012, -1.0, ny - 0.035], [z1 + (0.034 if not van else 0.02), 1.0, float(r[-1][3]) - (0.10 if not van else 0.02)]]:
		var x: float = 0.26 * e[1]
		var v := [Vector3(-x, e[2] - 0.0575, e[0]), Vector3(x, e[2] - 0.0575, e[0]), Vector3(x, e[2] + 0.0575, e[0]), Vector3(-x, e[2] + 0.0575, e[0])]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		var no := Vector3(0, 0, e[1])
		h.quad_raw(v, [no, no, no, no], uv, [Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK], no)
	h.commit("car%d" % k)
	var im := ImporterMesh.new()
	var fmt := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.018, 0.021, 0.024)
	glass.roughness = 0.10
	glass.metallic_specular = 0.8
	if plate == null:                                       # (nobody can read what an army's or a stranger's says)
		var p := StandardMaterial3D.new()
		p.albedo_color = Color(0.80, 0.80, 0.78)
		plate = p
	var mats := {"paint": paint(), "glass": glass, "plate": plate}
	for what: String in ["paint", "glass", "plate"]:
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, _indexed(h._store[what]), [], {}, mats[what], what, fmt)
	im.generate_lods(60.0, 25.0, [])
	_made[key] = im.get_mesh()
	if Settings.has_arg("list"):
		print("ms  car %d: %d triangles, simpler ones: %s" % [k, im.get_surface_arrays(0)[Mesh.ARRAY_INDEX].size() / 3, range(im.get_surface_lod_count(0)).map(func(l: int) -> String: return "%d from %.3f" % [im.get_surface_lod_indices(0, l).size() / 3, im.get_surface_lod_size(0, l)])])
	return _made[key]


## What you see from the driver's seat: a padded dashboard with two dials that glow, a steering wheel. It covers the bonnet's end inside. eye: where your eyes are
static func inside(k: int, eye: Vector3) -> Node3D:
	var c: Array = SHAPE[k]["cab"]
	var top: float = _rib(SHAPE[k], c[0])[4] + 0.05
	var z0: float = float(c[0]) + 0.12
	var z1: float = eye.z - 0.62
	var w: float = SHAPE[k]["ribs"][4][1] * 0.90
	var h := MB.new()
	h.dirt = 0.0
	h.raw(Color(0.055, 0.055, 0.06), 0.9)
	h.stack_x(PackedVector2Array([Vector2(z0, top - 0.05), Vector2(z1 - 0.10, top + 0.015), Vector2(z1 - 0.02, top), Vector2(z1 + 0.02, top - 0.05), Vector2(z1 + 0.04, top - 0.34), Vector2(z1 - 0.10, top - 0.50), Vector2(z0, top - 0.50)]), [[-w, 0.02], [-w + 0.03, 0.0], [w - 0.03, 0.0], [w, 0.02]])
	h.raw(Color(0.075, 0.075, 0.08), 0.95)                       # a dark tub to sit in: the floor, the doors, the seats beside and behind you
	var back: float = float(c[3]) - 0.15
	h.quad(Vector3(-w, 0.30, z0), Vector3(w, 0.30, z0), Vector3(w, 0.30, back), Vector3(-w, 0.30, back), Vector3.UP)
	for s: float in [-1.0, 1.0]:
		h.quad(Vector3(s * w, 0.30, z0), Vector3(s * w, 0.30, back), Vector3(s * w, top - 0.03, back), Vector3(s * w, top - 0.03, z0), Vector3(-s, 0, 0))
		h.bbox(Vector3(s * (w - 0.03), top - 0.06, (z1 + back) * 0.5), Vector3(0.10, 0.07, back - z1), 0.025)
	h.quad(Vector3(-w, 0.30, back), Vector3(w, 0.30, back), Vector3(w, top, back), Vector3(-w, top, back), Vector3.FORWARD)
	h.raw(Color(0.12, 0.125, 0.14), 0.95)
	h.bbox(Vector3(-eye.x, 0.50, eye.z - 0.10), Vector3(0.50, 0.16, 0.52), 0.06)
	h.push_at(Vector3(-eye.x, 0.80, eye.z + 0.22), Basis(Vector3.RIGHT, 0.20))
	h.bbox(Vector3.ZERO, Vector3(0.48, 0.62, 0.13), 0.05)
	h.bbox(Vector3(0, 0.40, 0), Vector3(0.26, 0.15, 0.09), 0.035)
	h.pop()
	h.raw(Color(0.055, 0.055, 0.06), 0.9)
	h.bbox(Vector3(eye.x, top + 0.030, z1 - 0.03), Vector3(0.40, 0.075, 0.17), 0.03)          # the hood over the dials
	h.raw(Color(0.02, 0.02, 0.022), 0.5)
	h.push_at(Vector3(eye.x, top + 0.0, z1 + 0.045), Basis(Vector3.RIGHT, -0.25))
	h.bbox(Vector3.ZERO, Vector3(0.36, 0.095, 0.03), 0.012)
	for x: float in [-0.085, 0.085]:
		h.raw(Color(0.75, 0.80, 0.85), 0.5, 0.0, 0.05)
		for i in 9:
			var a := PI * lerpf(1.15, -0.15, i / 8.0)
			h.box(Vector3(x + cos(a) * 0.034, sin(a) * 0.034, 0.017), Vector3(0.004, 0.004, 0.002))
		h.raw(Color(0.95, 0.20, 0.10), 0.5, 0.0, 0.12)
		h.cyl(Vector3(x, 0, 0.018), Vector3(x + (0.026 if x > 0.0 else -0.020), 0.016, 0.018), 0.0018, 4)
	h.pop()
	h.raw(Color(0.10, 0.10, 0.11), 0.7)                          # air vents, and a radio in the middle
	for x: float in [-w + 0.14, w - 0.14]:
		h.bbox(Vector3(x, top - 0.09, z1 + 0.028), Vector3(0.16, 0.075, 0.02), 0.01)
	h.bbox(Vector3(0.0, top - 0.15, z1 + 0.035), Vector3(0.24, 0.13, 0.03), 0.01)
	h.raw(Color(0.25, 0.65, 0.95), 0.4, 0.0, 0.06)
	h.box(Vector3(0.0, top - 0.125, z1 + 0.052), Vector3(0.15, 0.03, 0.004))
	var n := MeshInstance3D.new()
	n.mesh = h.commit("inside")
	n.set_surface_override_material(0, paint())
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h = MB.new()                                                  # the steering wheel: it turns, with your hands on it (wheel.gd)
	h.dirt = 0.0
	h.raw(Color(0.045, 0.045, 0.05), 0.75)
	var rim: Array = []
	for i in 25:
		rim.append(Vector3(cos(TAU * i / 24.0) * 0.185, sin(TAU * i / 24.0) * 0.185, 0))
	Machines.pipe(h, rim, 0.0155, 8, false)
	for a: float in [0.12, PI - 0.12, -PI * 0.5]:
		h.cyl(Vector3(cos(a) * 0.05, sin(a) * 0.05, -0.02), Vector3(cos(a) * 0.18, sin(a) * 0.18, 0), 0.015, 7)
	h.lathe_on(Vector3(0, 0, -0.06), Vector3.BACK, PackedVector2Array([Vector2(0.05, 0), Vector2(0.075, 0.03), Vector2(0.07, 0.055), Vector2(0, 0.062)]), 16)
	var t := MeshInstance3D.new()
	t.name = "Steer"
	t.mesh = h.commit("steer")
	t.set_surface_override_material(0, paint())
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.transform = Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(eye.x, top - 0.075, z1 + 0.17))
	n.add_child(t)
	return n
