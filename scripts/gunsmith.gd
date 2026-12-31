extends RefCounted
## The weapons as you see them in your own hands (asked, 31 December 2026: "hands and weapons a second look... as realistic as possible"): rounded and bevelled parts, steel worn bright along its edges, walnut with its grain.
## fine(id, root) builds one, in the places arms.gd knows: the barrel along -Z, the grip at (0, -0.075, 0.03), sights as high as SIGHTS says. Everybody else's weapons, and those in the shops, stay arms.gd's simpler ones (`welded()`).
## The kit (loft, tube, bar, turned, barrel, the two shaders) comes from Cryptid Forest's gun_kit.gd (MIT, same owner); the weapons are drawn for this game, from the real ones' shapes. `--old-arms`: as it was.

const HARD := 0.80                                          # two faces further apart than this make a crisp edge
static var _meshes := {}
static var _mats := {}


static func _stuff(name: String, shader: String, set_: Dictionary) -> ShaderMaterial:
	if not _mats.has(name):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % shader)
		m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
		for k: String in set_:
			m.set_shader_parameter(k, set_[k])
		_mats[name] = m
	return _mats[name]


static func steel(name: String, base: Color, worn: Color, rough := 0.34, wear := 1.0, metal := 0.75) -> ShaderMaterial:
	return _stuff(name, "gun_steel", {"base": base, "worn": worn, "rough": rough, "wear": wear, "metal": metal})


static func blued() -> ShaderMaterial: return steel("blued", Color(0.115, 0.125, 0.155), Color(0.50, 0.51, 0.53), 0.30, 1.0, 0.6)
static func park() -> ShaderMaterial: return steel("park", Color(0.125, 0.13, 0.13), Color(0.40, 0.40, 0.41), 0.50, 0.8, 0.5)
static func bright() -> ShaderMaterial: return steel("bright", Color(0.50, 0.51, 0.53), Color(0.78, 0.79, 0.81), 0.28, 0.6, 0.65)
static func blade() -> ShaderMaterial: return steel("blade", Color(0.56, 0.57, 0.60), Color(0.90, 0.91, 0.93), 0.20, 0.7, 0.80)
static func iron() -> ShaderMaterial: return steel("iron", Color(0.20, 0.19, 0.185), Color(0.55, 0.54, 0.52), 0.55, 0.9, 0.6)
static func brass() -> ShaderMaterial: return steel("brass", Color(0.50, 0.35, 0.13), Color(0.86, 0.66, 0.32), 0.33, 0.8, 0.75)
static func polymer() -> ShaderMaterial: return steel("polymer", Color(0.085, 0.087, 0.090), Color(0.20, 0.20, 0.21), 0.62, 0.55, 0.0)
static func sand() -> ShaderMaterial: return steel("tan", Color(0.47, 0.41, 0.30), Color(0.62, 0.57, 0.46), 0.60, 0.5, 0.0)
static func olive() -> ShaderMaterial: return steel("olive", Color(0.24, 0.275, 0.155), Color(0.42, 0.44, 0.36), 0.55, 0.7, 0.1)
static func leather() -> ShaderMaterial: return steel("leather", Color(0.17, 0.10, 0.065), Color(0.34, 0.22, 0.14), 0.66, 0.8, 0.0)
static func cord() -> ShaderMaterial: return steel("cord", Color(0.72, 0.65, 0.50), Color(0.85, 0.80, 0.66), 0.90, 0.6, 0.0)
static func hole() -> ShaderMaterial: return steel("hole", Color(0.012, 0.012, 0.013), Color(0.02, 0.02, 0.02), 0.95, 0.0, 0.0)


static func wood(name: String, dark_c: Color, light_c: Color, rough := 0.5) -> ShaderMaterial:
	return _stuff(name, "gun_wood", {"dark_c": dark_c, "light_c": light_c, "rough": rough, "along_y": false})


static func walnut() -> ShaderMaterial: return wood("walnut", Color(0.165, 0.080, 0.038), Color(0.335, 0.172, 0.078), 0.42)
static func beech() -> ShaderMaterial: return wood("beech", Color(0.32, 0.125, 0.048), Color(0.50, 0.215, 0.084), 0.40)
static func ash() -> ShaderMaterial: return wood("ash", Color(0.44, 0.315, 0.185), Color(0.60, 0.455, 0.285), 0.62)


static func _sgnpow(v: float, p: float) -> float:
	return signf(v) * pow(absf(v), p)


## A straight part along the barrel: sections [z, y, half_width, half_height, (squareness)] from back to front.
## Squareness 2 is round, 6 a box with softened corners. Start and end with a zero-size section to close it;
## going back (+Z) again makes the inside of a hollow. Vertex colour r is wear (edges and corners).
static func loft(key: String, secs_in: Array, sides: int = 20, sq: float = 2.0) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	# long stretches get a ring just inside each end, so the wear on an edge stays a thin line
	var secs: Array = []
	for i in range(secs_in.size()):
		var a: Array = secs_in[i]
		var na := float(a[4]) if a.size() > 4 else sq
		var ra := [float(a[0]), float(a[1]), float(a[2]), float(a[3]), na]
		if i > 0:
			var p: Array = secs[secs.size() - 1]
			var dz := absf(ra[0] - p[0])
			if dz > 0.012:
				var k := 0.0035 / dz
				secs.append(_mix(p, ra, k))
				secs.append(_mix(p, ra, 1.0 - k))
		secs.append(ra)
	var cols := sides + 1
	var n := secs.size()
	var pos: Array = []   # rings of points
	var n2: Array = []    # rings of outward directions in the section's plane
	for s: Array in secs:
		var ring := PackedVector3Array()
		var dirs := PackedVector2Array()
		var e: float = 2.0 / s[4]
		for j in range(cols):
			var a := TAU * float(j % sides) / sides + PI / sides
			var c := cos(a)
			var d := sin(a)
			ring.append(Vector3(_sgnpow(c, e) * s[2], s[1] + _sgnpow(d, e) * s[3], s[0]))
			var w: float = maxf(s[2], 1e-4)
			var h: float = maxf(s[3], 1e-4)
			dirs.append(Vector2(_sgnpow(c, 2.0 - e) / w, _sgnpow(d, 2.0 - e) / h).normalized())
		pos.append(ring)
		n2.append(dirs)
	# each band's own normals, blended with the next band's unless the edge between them is crisp
	var bn: Array = []
	for i in range(n - 1):
		var r0 := PackedVector3Array()
		var r1 := PackedVector3Array()
		for j in range(cols):
			var t: Vector3 = pos[i + 1][j] - pos[i][j]
			for q in range(2):
				var d: Vector2 = n2[i + q][j]
				var v := Vector3(d.x * -t.z, d.y * -t.z, d.x * t.x + d.y * t.y)
				(r0 if q == 0 else r1).append(v.normalized() if v.length() > 1e-9 else Vector3(d.x, d.y, 0))
		bn.append([r0, r1])
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var uv := PackedVector2Array()
	var cl := PackedColorArray()
	var idx := PackedInt32Array()
	var along := 0.0
	for i in range(n - 1):
		var base := vs.size()
		var step := Vector2(secs[i + 1][0] - secs[i][0], maxf(secs[i + 1][2], secs[i + 1][3]) - maxf(secs[i][2], secs[i][3])).length()
		for q in range(2):
			var s: Array = secs[i + q]
			var per := PI * (float(s[2]) + float(s[3]))
			var boxy := clampf((float(s[4]) - 3.0) / 3.0, 0.0, 1.0)
			for j in range(cols):
				var nv: Vector3 = bn[i][q][j]
				var other := Vector3.ZERO
				if q == 0 and i > 0:
					other = bn[i - 1][1][j]
				elif q == 1 and i < n - 2:
					other = bn[i + 1][0][j]
				var wear := 0.0
				if other != Vector3.ZERO:
					if nv.dot(other) > HARD:
						nv = (nv + other).normalized()
					else:
						wear = 1.0
				var d: Vector2 = n2[i + q][j]
				wear = maxf(wear, absf(d.x * d.y) * 2.0 * boxy)
				vs.append(pos[i + q][j])
				ns.append(nv)
				uv.append(Vector2(per * float(j) / sides, along + step * q))
				cl.append(Color(wear, 0, 0))
		along += step
		for j in range(sides):
			_quad(idx, vs, ns, base + j, base + j + 1, base + cols + j, base + cols + j + 1)
	return _commit(key, vs, ns, uv, cl, idx)


static func _mix(a: Array, b: Array, k: float) -> Array:
	var out: Array = []
	for i in range(a.size()):
		out.append(lerpf(a[i], b[i], k))
	return out


static func _quad(idx: PackedInt32Array, vs: PackedVector3Array, ns: PackedVector3Array, a: int, b: int, c: int, d: int) -> void:
	# Godot's front faces turn clockwise seen from outside
	for t: Array in [[a, b, c], [b, d, c]]:
		var fn := (vs[t[2]] - vs[t[0]]).cross(vs[t[1]] - vs[t[0]])
		if fn.length_squared() < 1e-18:
			continue
		if fn.dot(ns[t[0]] + ns[t[1]] + ns[t[2]]) >= 0.0:
			idx.append_array([t[0], t[1], t[2]])
		else:
			idx.append_array([t[0], t[2], t[1]])


static func _commit(key: String, vs: PackedVector3Array, ns: PackedVector3Array, uv: PackedVector2Array, cl: PackedColorArray, idx: PackedInt32Array) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_COLOR] = cl
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if key != "":
		_meshes[key] = m
	return m


## A curved part through the points `c`: radii `r` are Vector2(half-width along `wide`, half-depth). `sq` as in
## loft. Rounded ends. Vertex colour g marks `check` (chequering cut into the wood).
static func tube(key: String, c: Array, r: Array, wide: Vector3 = Vector3.RIGHT, sides: int = 12, steps: int = 4, sq: float = 2.0, check: float = 0.0) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var pts: Array = []
	var rad: Array = []
	var n := c.size()
	for i in range(n - 1):
		for s in range(steps):
			var k := float(s) / steps
			pts.append(_cr3(c[maxi(i - 1, 0)], c[i], c[i + 1], c[mini(i + 2, n - 1)], k))
			rad.append(_cr2(r[maxi(i - 1, 0)], r[i], r[i + 1], r[mini(i + 2, n - 1)], k).max(Vector2(0.0005, 0.0005)))
	pts.append(c[n - 1])
	rad.append(r[n - 1])
	var tan: Array = []
	for i in range(pts.size()):
		tan.append(((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized())
	var rings: Array = []
	var ends := [0.0, 0.55, 0.83, 0.96]
	var ln0 := minf(rad[0].x, rad[0].y)
	for k: float in ends:
		rings.append([pts[0] - tan[0] * sqrt(1.0 - k * k) * ln0, tan[0], rad[0] * k])
	for i in range(pts.size()):
		rings.append([pts[i], tan[i], rad[i]])
	var last := pts.size() - 1
	var ln1 := minf(rad[last].x, rad[last].y)
	for q in range(ends.size() - 1, -1, -1):
		var k: float = ends[q]
		rings.append([pts[last] + tan[last] * sqrt(1.0 - k * k) * ln1, tan[last], rad[last] * k])
	var cols := sides + 1
	var vs := PackedVector3Array()
	var uv := PackedVector2Array()
	var cl := PackedColorArray()
	var along := 0.0
	var e := 2.0 / sq
	for i in range(rings.size()):
		var tg: Vector3 = rings[i][1]
		var side := (wide - tg * tg.dot(wide)).normalized()
		var dep := tg.cross(side).normalized()
		var rr: Vector2 = rings[i][2]
		if i > 0:
			along += (rings[i][0] as Vector3).distance_to(rings[i - 1][0])
		var per := PI * (rr.x + rr.y)
		for j in range(cols):
			var a := TAU * float(j % sides) / sides
			vs.append((rings[i][0] as Vector3) + side * _sgnpow(cos(a), e) * rr.x + dep * _sgnpow(sin(a), e) * rr.y)
			uv.append(Vector2(per * float(j) / sides, along))
			cl.append(Color(0, check * smoothstep(0.55, 0.8, absf(cos(a))) * (1.0 if i > 5 and i < rings.size() - 6 else 0.0), 0))
	var ns := PackedVector3Array()
	ns.resize(vs.size())
	var nr := rings.size()
	for i in range(nr):
		for j in range(cols):
			var jj := j % sides
			var u := vs[i * cols + (jj + 1) % sides] - vs[i * cols + (jj - 1 + sides) % sides]
			var w := vs[mini(i + 1, nr - 1) * cols + jj] - vs[maxi(i - 1, 0) * cols + jj]
			var nv := u.cross(w)
			var out: Vector3 = vs[i * cols + jj] - (rings[i][0] as Vector3)
			if nv.length_squared() < 1e-16:
				nv = (rings[i][1] as Vector3) * (-1.0 if i < nr / 2 else 1.0)
			elif nv.dot(out) < 0.0:
				nv = -nv
			ns[i * cols + j] = nv.normalized()
	var idx := PackedInt32Array()
	for i in range(nr - 1):
		for j in range(sides):
			_quad(idx, vs, ns, i * cols + j, i * cols + j + 1, (i + 1) * cols + j, (i + 1) * cols + j + 1)
	return _commit(key, vs, ns, uv, cl, idx)


static func add(parent: Node3D, mesh: Mesh, mat: Material, at: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.rotation = rot
	parent.add_child(mi)
	return mi


## A bar with softened corners and bevelled ends from z0 (back) to z1 (front).
static func bar(parent: Node3D, key: String, z0: float, z1: float, y: float, hw: float, hh: float, mat: Material, sq: float = 7.0, bev: float = 0.002, sides: int = 20) -> MeshInstance3D:
	var b := minf(bev, minf(hw, hh) * 0.6)
	return add(parent, loft(key, [[z0, y, 0, 0], [z0, y, hw - b, hh - b], [z0 - b, y, hw, hh], [z1 + b, y, hw, hh], [z1, y, hw - b, hh - b], [z1, y, 0, 0]], sides, sq), mat)


## A turned part: a profile of [z, radius] from back to front, on the line x 0, height y.
static func turned(parent: Node3D, key: String, prof: Array, y: float, mat: Material, sides: int = 20) -> MeshInstance3D:
	var secs: Array = [[prof[0][0], y, 0, 0]]
	for p: Array in prof:
		secs.append([p[0], y, p[1], p[1]])
	secs.append([prof[prof.size() - 1][0], y, 0, 0])
	return add(parent, loft(key, secs, sides, 2.0), mat)


## A barrel: tapering from r0 to r1, with a crowned muzzle and a dark bore you can see into.
static func barrel(parent: Node3D, key: String, z0: float, z1: float, y: float, r0: float, r1: float, bore: float, mat: Material) -> void:
	turned(parent, key, [[z0, r0], [z0 - (z0 - z1) * 0.18, lerpf(r0, r1, 0.45)], [z1 + 0.002, r1], [z1, r1 - 0.0015],
		[z1, bore + 0.001], [z1 + 0.0015, bore], [z1 + 0.05, bore]], y, mat)
	turned(parent, key + "b", [[z1 + 0.03, bore * 0.99], [z1 + 0.028, bore * 0.99]], y, hole())


# ---------------------------------------------------------------- materials
const NOISE := """
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
vec3 bump(vec3 n, vec3 v, float h, float s) {
	vec3 dx = dFdx(v), dy = dFdy(v);
	vec3 r1 = cross(dy, n), r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	return normalize(abs(det) * n - s * g);
}
"""


static func _cr3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


static func _cr2(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


## A flat part cut out of a plate: its outline as [z, y] going round, its half thickness, its edges taken off
static func plate(parent: Node3D, key: String, outline: Array, hw: float, mat: Material, x := 0.0, bev := 0.0022) -> MeshInstance3D:
	if not _meshes.has(key):
		var p := PackedVector2Array()
		for q: Array in outline:
			p.append(Vector2(q[0], q[1]))
		if not Geometry2D.is_polygon_clockwise(p):
			p.reverse()
		var n := p.size()
		var inset := func(by: float) -> PackedVector2Array:
			var out := PackedVector2Array()
			for i in n:
				var a := (p[i] - p[(i + n - 1) % n]).normalized()
				var b := (p[(i + 1) % n] - p[i]).normalized()
				var m := (a.orthogonal() + b.orthogonal())
				m = m.normalized() / maxf(0.42, sqrt((1.0 + a.dot(b)) * 0.5)) if m.length() > 0.01 else a.orthogonal()
				out.append(p[i] - m * by)
			return out
		if Geometry2D.is_point_in_polygon(p[0] + ((inset.call(-0.0005) as PackedVector2Array)[0] - p[0]), p):          # (towards the inside, whichever way round it was drawn)
			var was := inset
			inset = func(by: float) -> PackedVector2Array: return was.call(-by)
		var vs := PackedVector3Array()
		var ns := PackedVector3Array()
		var uv := PackedVector2Array()
		var cl := PackedColorArray()
		var idx := PackedInt32Array()
		var b := minf(bev, hw * 0.6)
		var rings := [[p, hw - b, 0.0], [inset.call(b), hw, 1.0], [inset.call(b + 0.0030), hw, 0.0]]
		var quad := func(a: Vector3, c: Vector3, d: Vector3, e: Vector3, wa: float, wd: float) -> void:
			var nn := (c - a).cross(d - a).normalized()
			var mid := (a + c + d + e) * 0.25
			var out := Vector3(signf(mid.x) if absf(mid.x) > hw * 0.5 else 0.0, 0, 0)
			if out == Vector3.ZERO or absf(nn.x) < 0.3:                # (a wall: away from the middle of the outline's own edge)
				var t := Vector2((a.z + c.z) * 0.5, (a.y + c.y) * 0.5)
				var f := Vector2(nn.z, nn.y).normalized() * 0.0006
				out = -nn if Geometry2D.is_point_in_polygon(t + f, p) else nn
			if nn.dot(out) < 0.0:
				nn = -nn
			var at := vs.size()
			for q: Array in [[a, wa], [c, wa], [d, wd], [e, wd]]:
				vs.append(q[0])
				ns.append(nn)
				uv.append(Vector2(q[0].z + q[0].x, q[0].y))
				cl.append(Color(q[1], 0, 0))
			_quad(idx, vs, ns, at, at + 1, at + 3, at + 2)
		for i in n:
			var j := (i + 1) % n
			quad.call(Vector3(-hw + b, p[i].y, p[i].x), Vector3(-hw + b, p[j].y, p[j].x), Vector3(hw - b, p[j].y, p[j].x), Vector3(hw - b, p[i].y, p[i].x), 0.75, 0.75)
			for s: float in [-1.0, 1.0]:
				for k in 2:
					var r0: PackedVector2Array = rings[k][0]
					var r1: PackedVector2Array = rings[k + 1][0]
					quad.call(Vector3(float(rings[k][1]) * s, r0[i].y, r0[i].x), Vector3(float(rings[k][1]) * s, r0[j].y, r0[j].x), Vector3(float(rings[k + 1][1]) * s, r1[j].y, r1[j].x), Vector3(float(rings[k + 1][1]) * s, r1[i].y, r1[i].x), maxf(float(rings[k][2]), 0.75 if k == 0 else 0.0), rings[k + 1][2])
		var f: PackedVector2Array = rings[2][0]
		var tri := Geometry2D.triangulate_polygon(f)
		for s: float in [-1.0, 1.0]:
			var at := vs.size()
			for q in f:
				vs.append(Vector3(hw * s, q.y, q.x))
				ns.append(Vector3(s, 0, 0))
				uv.append(Vector2(q.x, q.y))
				cl.append(Color(0, 0, 0))
			for i in range(0, tri.size(), 3):
				var t := [at + tri[i], at + tri[i + 1], at + tri[i + 2]]
				if (vs[t[2]] - vs[t[0]]).cross(vs[t[1]] - vs[t[0]]).x * s < 0.0:
					t = [t[0], t[2], t[1]]
				idx.append_array(t)
		_commit(key, vs, ns, uv, cl, idx)
	return add(parent, _meshes[key], mat, Vector3(x, 0, 0))


## Many small blocks in one mesh: [[middle, size]...]
static func blocks(parent: Node3D, key: String, list: Array, mat: Material) -> MeshInstance3D:
	if not _meshes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var A: GDScript = load("res://scripts/arms.gd")
		for q: Array in list:
			st.append_from(A.bevelled(q[1]), 0, Transform3D(Basis(), q[0]))
		_meshes[key] = st.commit()
	return add(parent, _meshes[key], mat)


static func rail(parent: Node3D, key: String, z0: float, z1: float, y: float, mat: Material) -> void:
	bar(parent, key, z0, z1, y, 0.0085, 0.0035, mat, 6.0, 0.001, 12)
	var l := []
	var z := z0 - 0.005
	while z > z1 + 0.004:
		l.append([Vector3(0, y + 0.0045, z), Vector3(0.0212, 0.0048, 0.0052)])
		z -= 0.0100
	blocks(parent, key + "t", l, mat)


static func ball(parent: Node3D, r: float, at: Vector3, mat: Material, flat := Vector3.ONE) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 18
	s.rings = 9
	var mi := add(parent, s, mat, at)
	mi.scale = flat


static func pin(parent: Node3D, r: float, long: float, at: Vector3, mat: Material, turn := Vector3(0, 0, PI / 2)) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = long
	c.radial_segments = 14
	c.rings = 1
	add(parent, c, mat, at, turn)


static func guard(parent: Node3D, key: String, z0: float, z1: float, y: float, drop: float, mat: Material, trig: float) -> void:
	add(parent, tube(key + "_g", [Vector3(0, y, z0), Vector3(0, y - drop * 0.75, z0 - 0.004), Vector3(0, y - drop, (z0 + z1) * 0.5 + 0.008), Vector3(0, y - drop * 0.9, z1 + 0.012), Vector3(0, y - 0.001, z1)], [Vector2(0.0050, 0.0016), Vector2(0.0050, 0.0015), Vector2(0.0055, 0.0015), Vector2(0.0050, 0.0015), Vector2(0.0050, 0.0016)], Vector3.RIGHT, 10, 5, 4.0), mat)
	add(parent, tube(key + "_t", [Vector3(0, y + 0.004, trig), Vector3(0, y - drop * 0.40, trig - 0.001), Vector3(0, y - drop * 0.80, trig - 0.0075)], [Vector2(0.0032, 0.0026), Vector2(0.0034, 0.0021), Vector2(0.0030, 0.0016)], Vector3.RIGHT, 10, 5, 3.0), mat)


## The stock behind the action of an old long gun: its wrist where your hand goes, then the butt, and a plate on its end
static func stock(parent: Node3D, key: String, w: Material, end: Material, z: float, drop := 0.0, fat := 1.0) -> void:
	add(parent, tube(key, [Vector3(0, -0.004, 0.012), Vector3(0, -0.022, 0.050), Vector3(0, -0.047, 0.098), Vector3(0, -0.068 - drop * 0.4, 0.160), Vector3(0, -0.082 - drop * 0.8, z - 0.05), Vector3(0, -0.086 - drop, z)],
		[Vector2(0.0205, 0.0245), Vector2(0.0185, 0.0205), Vector2(0.0180, 0.0215), Vector2(0.0205, 0.036 * fat), Vector2(0.0220, 0.050 * fat), Vector2(0.0215, 0.056 * fat)], Vector3.RIGHT, 20, 6, 2.6), w)
	plate(parent, key + "p", [[z - 0.004, -0.030 - drop], [z + 0.010, -0.030 - drop], [z + 0.013, -0.085 - drop], [z + 0.010, -0.142 - drop], [z - 0.004, -0.142 - drop], [z - 0.001, -0.085 - drop]], 0.0205, end)


## A post at the front and a notch at the back, on feet that stand on something. top: how high the line of sight is
static func sights(parent: Node3D, key: String, top: float, front: float, back: float, foot_f: float, foot_b: float, mat: Material, eye := 0.30) -> void:
	var far := absf(front - eye)
	var near := absf(back - eye)
	plate(parent, key + "f", [[front + 0.012, foot_f - 0.003], [front - 0.010, foot_f - 0.003], [front - 0.003, top], [front + 0.003, top]], 0.0034 * far, mat, 0.0, 0.0008)
	blocks(parent, key + "w", [[Vector3(0, top - 0.0018 * far, front + 0.0035), Vector3(0.0054 * far, 0.0034 * far, 0.0014)]], steel("dot", Color(0.92, 0.92, 0.88), Color(1, 1, 1), 0.7, 0.0, 0.0))
	var gap_ := 0.0052 * near * 1.55
	blocks(parent, key + "b", [[Vector3(-gap_ - 0.003, (top + foot_b) * 0.5, back), Vector3(0.0060, top - foot_b + 0.003, 0.0055)], [Vector3(gap_ + 0.003, (top + foot_b) * 0.5, back), Vector3(0.0060, top - foot_b + 0.003, 0.0055)],
		[Vector3(0, foot_b + (top - foot_b) * 0.28, back), Vector3(gap_ * 2.0 + 0.012, (top - foot_b) * 0.56 + 0.003, 0.0055)]], mat)



const FINE := ["bow", "hornbow", "ak", "grot", "carbine", "mp5", "wz29", "hunting", "musket", "charleville", "vis", "vis100", "revolver", "pistol", "blyskawica", "ukm", "wz28", "ur", "crossbow", "komar", "sword", "szabla", "koncerz", "machete", "mace", "nadziak", "axe", "fireaxe", "spear"]


static func has(id: String) -> bool:
	return id in FINE and not Settings.has_arg("old-arms")


static func fine(id: String, m: Node3D) -> void:
	match id:
		"bow": _bow(m, false)
		"hornbow": _bow(m, true)
		"ak": _ak(m)
		"grot": _grot(m)
		"carbine": _carbine(m)
		"mp5": _mp5(m)
		"wz29": _mauser(m, false)
		"hunting": _mauser(m, true)
		"musket": _flint(m, false)
		"charleville": _flint(m, true)
		"vis": _vis(m)
		"vis100": _vis100(m)
		"revolver": _nagant(m)
		"pistol": _horse_pistol(m)
		"blyskawica": _blyskawica(m)
		"ukm": _ukm(m)
		"wz28": _bar(m)
		"ur": _ur(m)
		"crossbow": _crossbow(m)
		"komar": _komar(m)
		"sword": _sword(m)
		"szabla": _szabla(m)
		"koncerz": _koncerz(m)
		"machete": _machete(m)
		"mace": _mace(m)
		"nadziak": _nadziak(m)
		"axe": _axe(m, false)
		"fireaxe": _axe(m, true)
		"spear": _spear(m)


# ------------------------------------------------------------------ rifles of today and yesterday
static func _ak(m: Node3D) -> void:
	var st := blued()
	plate(m, "ak_rec", [[0.100, 0.026], [0.100, -0.010], [0.040, -0.019], [-0.082, -0.019], [-0.160, -0.010], [-0.172, 0.004], [-0.172, 0.030]], 0.0165, st)
	add(m, loft("ak_cover", [[0.098, 0.028, 0, 0], [0.098, 0.028, 0.0145, 0.015], [0.090, 0.030, 0.0165, 0.0175], [-0.100, 0.030, 0.0165, 0.0175], [-0.104, 0.029, 0.0150, 0.0155], [-0.104, 0.029, 0, 0]], 20, 2.5), st)
	for i in 4:                                              # ribs pressed into the cover
		bar(m, "ak_rib%d" % i, 0.070 - i * 0.034, 0.060 - i * 0.034, 0.0305, 0.0171, 0.0181, st, 2.5, 0.002, 20)
	bar(m, "ak_rsb", -0.108, -0.166, 0.038, 0.0135, 0.0135, st, 4.0, 0.003)
	turned(m, "ak_gas", [[-0.166, 0.0105], [-0.196, 0.0105], [-0.198, 0.0092], [-0.385, 0.0092], [-0.387, 0.0115], [-0.398, 0.0115]], 0.0500, st, 18)
	add(m, loft("ak_up", [[-0.200, 0.050, 0, 0], [-0.200, 0.050, 0.0150, 0.0120], [-0.206, 0.050, 0.0175, 0.0142], [-0.326, 0.050, 0.0170, 0.0138], [-0.332, 0.050, 0.0145, 0.0115], [-0.332, 0.050, 0, 0]], 20, 2.6), beech())
	add(m, loft("ak_low", [[-0.170, 0.012, 0, 0], [-0.170, 0.012, 0.0195, 0.0205], [-0.180, 0.010, 0.0220, 0.0235], [-0.250, 0.008, 0.0252, 0.0250], [-0.325, 0.011, 0.0220, 0.0210], [-0.334, 0.012, 0.0190, 0.0185], [-0.334, 0.012, 0, 0]], 22, 3.0), beech())
	bar(m, "ak_cap", -0.332, -0.342, 0.018, 0.0190, 0.0215, st, 3.0, 0.003)
	barrel(m, "ak_brl", -0.160, -0.715, 0.0235, 0.0098, 0.0078, 0.0040, st)
	turned(m, "ak_mz", [[-0.690, 0.0098], [-0.692, 0.0118], [-0.728, 0.0118], [-0.744, 0.0100]], 0.0235, st, 18)
	plate(m, "ak_gb", [[-0.382, 0.060], [-0.382, 0.012], [-0.406, 0.012], [-0.418, 0.060]], 0.0095, st)
	plate(m, "ak_fsb", [[-0.672, 0.014], [-0.690, 0.056], [-0.712, 0.056], [-0.706, 0.014]], 0.0085, st)
	for s: float in [-1.0, 1.0]:                             # the ears round the front sight
		plate(m, "ak_ear%d" % int(s), [[-0.688, 0.050], [-0.690, 0.074], [-0.700, 0.079], [-0.711, 0.072], [-0.712, 0.050]], 0.0016, st, 0.0092 * s, 0.0006)
	sights(m, "ak_s", 0.075, -0.700, -0.128, 0.050, 0.050, st)
	add(m, tube("ak_mag", [Vector3(0, -0.012, -0.120), Vector3(0, -0.068, -0.124), Vector3(0, -0.124, -0.140), Vector3(0, -0.176, -0.170), Vector3(0, -0.196, -0.186)], [Vector2(0.0118, 0.0320), Vector2(0.0122, 0.0330), Vector2(0.0122, 0.0330), Vector2(0.0122, 0.0325), Vector2(0.0128, 0.0320)], Vector3.RIGHT, 20, 6, 6.5), park())
	for i in 3:
		add(m, tube("ak_mr%d" % i, [Vector3(0, -0.040, -0.137 + i * 0.015), Vector3(0, -0.090, -0.143 + i * 0.015), Vector3(0, -0.140, -0.162 + i * 0.014), Vector3(0, -0.182, -0.188 + i * 0.013)], [Vector2(0.0136, 0.0018), Vector2(0.0136, 0.0018), Vector2(0.0136, 0.0018), Vector2(0.0136, 0.0018)], Vector3.RIGHT, 10, 5, 3.0), park())
	add(m, tube("ak_grip", [Vector3(0, -0.010, 0.022), Vector3(0, -0.045, 0.026), Vector3(0, -0.088, 0.038), Vector3(0, -0.118, 0.052)], [Vector2(0.0135, 0.0200), Vector2(0.0142, 0.0175), Vector2(0.0150, 0.0195), Vector2(0.0150, 0.0215)], Vector3.RIGHT, 20, 6, 3.2, 1.0), polymer())
	guard(m, "ak", 0.010, -0.072, -0.018, 0.026, st, -0.026)
	add(m, tube("ak_stock", [Vector3(0, 0.010, 0.094), Vector3(0, 0.004, 0.130), Vector3(0, -0.016, 0.220), Vector3(0, -0.036, 0.325)], [Vector2(0.0150, 0.0185), Vector2(0.0170, 0.0210), Vector2(0.0190, 0.0390), Vector2(0.0195, 0.0600)], Vector3.RIGHT, 22, 6, 3.4), beech())
	plate(m, "ak_but", [[0.326, 0.028], [0.337, 0.026], [0.341, -0.036], [0.336, -0.098], [0.326, -0.098]], 0.0185, st)
	plate(m, "ak_safe", [[0.060, 0.012], [0.056, 0.004], [-0.050, 0.000], [-0.078, 0.010], [-0.076, 0.016], [-0.046, 0.009]], 0.0013, st, 0.0182, 0.0006)
	pin(m, 0.0048, 0.028, Vector3(0.0290, 0.034, -0.052), st)
	blocks(m, "ak_port", [[Vector3(0.0158, 0.030, -0.080), Vector3(0.0050, 0.013, 0.060)]], hole())
	for q: Vector3 in [Vector3(0, 0.004, 0.030), Vector3(0, 0.000, -0.012), Vector3(0, 0.008, 0.084)]:
		pin(m, 0.0026, 0.0348, q, bright())


static func _dot(m: Node3D, y: float, z: float) -> void:
	add(m, loft("dot_body", [[z + 0.034, y, 0.0150, 0.0150], [z + 0.036, y, 0.0172, 0.0172], [z + 0.026, y, 0.0185, 0.0185], [z - 0.026, y, 0.0185, 0.0185], [z - 0.036, y, 0.0172, 0.0172], [z - 0.034, y, 0.0150, 0.0150]], 26, 2.0), polymer())
	turned(m, "dot_in", [[z + 0.030, 0.0149], [z - 0.030, 0.0149]], y, _glass(), 24)
	pin(m, 0.0078, 0.012, Vector3(0.0220, y + 0.002, z), polymer())
	pin(m, 0.0070, 0.010, Vector3(0, y + 0.0205, z - 0.006), polymer(), Vector3.ZERO)
	plate(m, "dot_foot", [[z + 0.022, y - 0.012], [z + 0.026, y - 0.034], [z - 0.026, y - 0.034], [z - 0.022, y - 0.012]], 0.0110, polymer())


static func _glass() -> StandardMaterial3D:
	if not _mats.has("glass"):
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.030, 0.045, 0.060)
		g.metallic = 0.5
		g.roughness = 0.04
		g.emission_enabled = true
		g.emission = Color(0.10, 0.03, 0.05)
		g.emission_energy_multiplier = 0.25
		_mats["glass"] = g
	return _mats["glass"]


static func _curved_mag(m: Node3D, key: String, top: Vector3, long: float, bend: float, mat: Material, deep := 0.031, wide := 0.0118) -> void:
	add(m, tube(key, [top, top + Vector3(0, -long * 0.36, -bend * 0.10), top + Vector3(0, -long * 0.70, -bend * 0.45), top + Vector3(0, -long, -bend)], [Vector2(wide, deep), Vector2(wide, deep), Vector2(wide, deep), Vector2(wide * 1.08, deep * 1.02)], Vector3.RIGHT, 20, 6, 7.0), mat)
	for i in 3:
		add(m, tube("%s%d" % [key, i], [top + Vector3(0, -long * 0.42, -bend * 0.14 - 0.014 + i * 0.014), top + Vector3(0, -long * 0.70, -bend * 0.45 - 0.014 + i * 0.014), top + Vector3(0, -long * 0.95, -bend * 0.92 - 0.014 + i * 0.014)], [Vector2(wide * 1.12, 0.0020), Vector2(wide * 1.12, 0.0020), Vector2(wide * 1.12, 0.0020)], Vector3.RIGHT, 10, 5, 3.0), mat)


static func _pistol_grip(m: Node3D, key: String, mat: Material, z := 0.022) -> void:
	add(m, tube(key, [Vector3(0, -0.006, z), Vector3(0, -0.042, z + 0.006), Vector3(0, -0.084, z + 0.017), Vector3(0, -0.116, z + 0.030)], [Vector2(0.0145, 0.0215), Vector2(0.0150, 0.0190), Vector2(0.0158, 0.0215), Vector2(0.0155, 0.0235)], Vector3.RIGHT, 20, 6, 3.0, 1.0), mat)


static func _grot(m: Node3D) -> void:
	var t := sand()
	var p := polymer()
	add(m, loft("gr_up", [[0.090, 0.030, 0, 0], [0.090, 0.030, 0.0185, 0.0235], [0.084, 0.030, 0.0208, 0.0258], [-0.290, 0.030, 0.0208, 0.0258], [-0.296, 0.030, 0.0190, 0.0240], [-0.296, 0.030, 0, 0]], 24, 5.0), t)
	add(m, loft("gr_hg", [[-0.298, 0.029, 0, 0], [-0.298, 0.029, 0.0210, 0.0250], [-0.306, 0.028, 0.0238, 0.0275], [-0.488, 0.029, 0.0230, 0.0260], [-0.498, 0.030, 0.0195, 0.0225], [-0.498, 0.030, 0, 0]], 24, 3.6), t)
	var slots := []
	for i in 5:
		for s: float in [-1.0, 1.0]:
			slots.append([Vector3(0.0230 * s, 0.028, -0.330 - i * 0.033), Vector3(0.0040, 0.0080, 0.022)])
	blocks(m, "gr_slots", slots, hole())
	rail(m, "gr_rail", 0.086, -0.494, 0.0585, p)
	plate(m, "gr_low", [[0.086, 0.010], [0.086, -0.008], [0.030, -0.016], [-0.092, -0.016], [-0.104, -0.052], [-0.180, -0.052], [-0.184, 0.010]], 0.0175, t)
	_curved_mag(m, "gr_mag", Vector3(0, -0.040, -0.142), 0.150, 0.026, p)
	_pistol_grip(m, "gr_grip", p)
	guard(m, "gr", 0.006, -0.090, -0.015, 0.029, t, -0.030)
	plate(m, "gr_stk", [[0.088, 0.052], [0.088, 0.010], [0.150, 0.004], [0.215, -0.030], [0.262, -0.072], [0.288, -0.074], [0.288, 0.048], [0.270, 0.054]], 0.0185, t)
	plate(m, "gr_chk", [[0.130, 0.056], [0.130, 0.044], [0.250, 0.044], [0.250, 0.060], [0.150, 0.062]], 0.0205, t)
	plate(m, "gr_pad", [[0.286, 0.048], [0.300, 0.046], [0.304, -0.012], [0.300, -0.074], [0.286, -0.074]], 0.0180, p)
	barrel(m, "gr_brl", -0.490, -0.700, 0.0275, 0.0098, 0.0086, 0.0040, blued())
	turned(m, "gr_mz", [[-0.690, 0.0100], [-0.692, 0.0126], [-0.738, 0.0126], [-0.742, 0.0112]], 0.0275, blued(), 18)
	var cuts := []
	for i in 4:
		cuts.append([Vector3(0, 0.0275, -0.704 - i * 0.0085), Vector3(0.0262, 0.0050, 0.0040)])
	blocks(m, "gr_cuts", cuts, hole())
	blocks(m, "gr_port", [[Vector3(0.0196, 0.032, -0.070), Vector3(0.0036, 0.018, 0.070)]], hole())
	bar(m, "gr_bolt", -0.040, -0.100, 0.032, 0.0208, 0.0062, bright(), 6.0, 0.001)
	pin(m, 0.0060, 0.050, Vector3(0, 0.046, -0.205), p)
	for q: Vector3 in [Vector3(0, -0.004, 0.020), Vector3(0, -0.004, -0.024), Vector3(0, 0.002, 0.072)]:
		pin(m, 0.0034, 0.0366, q, blued())
	_dot(m, 0.100, -0.110)


static func _carbine(m: Node3D) -> void:
	var p := park()
	var y := 0.022
	add(m, loft("cb_up", [[0.076, y, 0, 0], [0.076, y, 0.0165, 0.0190], [0.070, y, 0.0182, 0.0212], [-0.195, y, 0.0182, 0.0212], [-0.200, y, 0.0165, 0.0195], [-0.200, y, 0, 0]], 24, 4.0), p)
	plate(m, "cb_low", [[0.080, 0.010], [0.082, -0.004], [0.040, -0.016], [-0.078, -0.016], [-0.086, -0.050], [-0.160, -0.054], [-0.166, 0.010]], 0.0160, p)
	_curved_mag(m, "cb_mag", Vector3(0, -0.040, -0.124), 0.140, 0.028, sand(), 0.030)
	_pistol_grip(m, "cb_grip", polymer())
	guard(m, "cb", 0.004, -0.080, -0.015, 0.028, p, -0.028)
	add(m, loft("cb_hg", [[-0.200, y, 0, 0], [-0.200, y, 0.0205, 0.0205], [-0.206, y, 0.0228, 0.0228], [-0.470, y, 0.0228, 0.0228], [-0.478, y, 0.0200, 0.0200], [-0.478, y, 0, 0]], 24, 3.0), sand())
	rail(m, "cb_rail", 0.070, -0.474, 0.0460, p)
	var side := []
	for i in 22:
		for s: float in [-1.0, 1.0]:
			side.append([Vector3(0.0240 * s, y, -0.222 - i * 0.0110), Vector3(0.0046, 0.0190, 0.0055)])
		side.append([Vector3(0, y - 0.0240, -0.222 - i * 0.0110), Vector3(0.0190, 0.0046, 0.0055)])
	blocks(m, "cb_side", side, p)
	barrel(m, "cb_brl", -0.470, -0.640, y, 0.0092, 0.0084, 0.0040, blued())
	turned(m, "cb_mz", [[-0.622, 0.0105], [-0.624, 0.0128], [-0.660, 0.0128], [-0.664, 0.0115]], y, blued(), 18)
	turned(m, "cb_buf", [[0.074, 0.0150], [0.080, 0.0168], [0.088, 0.0150], [0.250, 0.0150]], 0.018, p, 20)
	plate(m, "cb_stk", [[0.150, 0.040], [0.150, 0.000], [0.205, -0.014], [0.236, -0.086], [0.262, -0.092], [0.264, 0.038], [0.250, 0.044]], 0.0175, sand())
	plate(m, "cb_pad", [[0.262, 0.038], [0.274, 0.036], [0.278, -0.026], [0.274, -0.092], [0.262, -0.092]], 0.0172, polymer())
	blocks(m, "cb_port", [[Vector3(0.0170, 0.024, -0.052), Vector3(0.0036, 0.017, 0.062)]], hole())
	bar(m, "cb_ch", 0.092, 0.060, 0.0415, 0.0190, 0.0035, p, 5.0, 0.001)
	pin(m, 0.0070, 0.012, Vector3(0.0210, 0.014, 0.012), p)
	for q: Vector3 in [Vector3(0, -0.004, 0.018), Vector3(0, -0.004, -0.018), Vector3(0, 0.000, 0.066)]:
		pin(m, 0.0032, 0.0338, q, blued())
	_dot(m, 0.100, -0.080)


static func _mp5(m: Node3D) -> void:
	var p := park()
	add(m, loft("mp_rec", [[0.060, 0.020, 0, 0], [0.060, 0.020, 0.0170, 0.0205], [0.054, 0.020, 0.0190, 0.0225], [-0.260, 0.020, 0.0190, 0.0225], [-0.265, 0.020, 0.0165, 0.0200], [-0.265, 0.020, 0, 0]], 24, 3.2), p)
	for s: float in [-1.0, 1.0]:
		bar(m, "mp_rib%d" % int(s), 0.050, -0.255, 0.012, 0.0205, 0.0022, p, 3.0, 0.001)
	turned(m, "mp_ct", [[-0.180, 0.0088], [-0.400, 0.0088], [-0.404, 0.0105], [-0.414, 0.0105]], 0.0470, p, 18)
	add(m, loft("mp_hg", [[-0.262, 0.012, 0, 0], [-0.262, 0.012, 0.0200, 0.0210], [-0.272, 0.010, 0.0222, 0.0238], [-0.330, 0.009, 0.0232, 0.0246], [-0.392, 0.013, 0.0205, 0.0200], [-0.400, 0.014, 0.0170, 0.0165], [-0.400, 0.014, 0, 0]], 22, 2.7), polymer())
	barrel(m, "mp_brl", -0.395, -0.500, 0.0180, 0.0100, 0.0088, 0.0046, blued())
	turned(m, "mp_lug", [[-0.462, 0.0095], [-0.464, 0.0112], [-0.474, 0.0112], [-0.476, 0.0095]], 0.0180, blued(), 16)
	turned(m, "mp_fs", [[-0.392, 0.0145], [-0.394, 0.0160], [-0.406, 0.0160], [-0.408, 0.0145]], 0.0640, p, 24)
	turned(m, "mp_fsi", [[-0.391, 0.0132], [-0.409, 0.0132]], 0.0640, hole(), 24)
	plate(m, "mp_fsf", [[-0.388, 0.020], [-0.392, 0.050], [-0.408, 0.050], [-0.412, 0.020]], 0.0080, p)
	pin(m, 0.0120, 0.0165, Vector3(0, 0.054, 0.030), p)
	blocks(m, "mp_rs", [[Vector3(0, 0.046, 0.030), Vector3(0.022, 0.012, 0.034)]], p)
	sights(m, "mp_s", 0.072, -0.400, 0.030, 0.050, 0.060, p)
	plate(m, "mp_low", [[0.056, 0.004], [0.056, -0.012], [0.030, -0.020], [-0.076, -0.020], [-0.080, 0.004]], 0.0170, polymer())
	plate(m, "mp_well", [[-0.120, 0.004], [-0.124, -0.040], [-0.178, -0.044], [-0.182, 0.004]], 0.0165, p)
	_curved_mag(m, "mp_mag", Vector3(0, -0.032, -0.151), 0.170, 0.042, p, 0.0190, 0.0112)
	_pistol_grip(m, "mp_grip", polymer())
	guard(m, "mp", 0.004, -0.074, -0.019, 0.026, polymer(), -0.030)
	for s: float in [-1.0, 1.0]:
		add(m, tube("mp_st%d" % int(s), [Vector3(0.0150 * s, 0.018, 0.050), Vector3(0.0150 * s, 0.018, 0.150), Vector3(0.0140 * s, 0.014, 0.244)], [Vector2(0.0032, 0.0062), Vector2(0.0032, 0.0062), Vector2(0.0032, 0.0062)], Vector3.RIGHT, 12, 4, 3.0), p)
	plate(m, "mp_but", [[0.240, 0.040], [0.252, 0.038], [0.256, -0.012], [0.250, -0.064], [0.238, -0.064]], 0.0185, polymer())
	pin(m, 0.0045, 0.030, Vector3(-0.018, 0.052, -0.330), p, Vector3(0, 0, PI / 2 + 0.5))
	blocks(m, "mp_port", [[Vector3(0.0178, 0.026, -0.110), Vector3(0.0044, 0.014, 0.046)]], hole())


# ------------------------------------------------------------------ bolt rifles, flintlocks
static func _bolt(on: Node3D, at_y: float) -> void:
	var m := Node3D.new()                                    # (it turns about its own middle: arms.gd _work_bolt())
	m.name = "action"
	m.position.y = at_y
	on.add_child(m)
	var y := 0.0
	turned(m, "bt_body", [[0.066, 0.0055], [0.062, 0.0100], [0.036, 0.0104], [0.034, 0.0084], [-0.085, 0.0084]], y, bright(), 18)
	plate(m, "bt_wing", [[0.060, y + 0.006], [0.060, y + 0.022], [0.052, y + 0.023], [0.050, y + 0.006]], 0.0065, blued())
	add(m, tube("bt_arm", [Vector3(0.005, y - 0.001, 0.014), Vector3(0.022, y - 0.004, 0.013), Vector3(0.036, y - 0.016, 0.011), Vector3(0.044, y - 0.034, 0.010)], [Vector2(0.0056, 0.0052), Vector2(0.0048, 0.0044), Vector2(0.0042, 0.0038), Vector2(0.0044, 0.0040)], Vector3.BACK, 12, 5), bright())
	ball(m, 0.0098, Vector3(0.0465, y - 0.042, 0.010), bright())


static func _mauser(m: Node3D, hunt: bool) -> void:
	var st := blued()
	var y := 0.0235
	bar(m, "ms_rec", 0.030, -0.120, y, 0.0158, 0.0158, st, 2.6, 0.004)
	blocks(m, "ms_port", [[Vector3(0.004, y + 0.0110, -0.040), Vector3(0.0220, 0.0110, 0.072)]], hole())
	_bolt(m, y + 0.001)
	if hunt:
		barrel(m, "hu_brl", -0.115, -0.860, y, 0.0146, 0.0085, 0.0042, st)
		add(m, loft("hu_fore", [[0.040, -0.004, 0, 0], [0.040, -0.004, 0.0170, 0.0200], [0.020, -0.004, 0.0208, 0.0220], [-0.150, -0.003, 0.0215, 0.0225], [-0.260, 0.001, 0.0215, 0.0195], [-0.390, 0.006, 0.0190, 0.0150], [-0.448, 0.008, 0.0165, 0.0125], [-0.448, 0.008, 0, 0]], 24, 2.7), walnut())
		add(m, loft("hu_tip", [[-0.446, 0.008, 0.0163, 0.0123], [-0.470, 0.0095, 0.0145, 0.0105], [-0.482, 0.011, 0.0090, 0.0060], [-0.483, 0.011, 0, 0]], 20, 2.5), polymer())
		stock(m, "hu_stk", walnut(), polymer(), 0.330, -0.018)
		var sy := 0.072
		turned(m, "hu_sc", [[0.108, 0.0150], [0.112, 0.0168], [0.108, 0.0190], [0.082, 0.0190], [0.070, 0.0127], [-0.028, 0.0127], [-0.032, 0.0165], [-0.066, 0.0165], [-0.070, 0.0127], [-0.170, 0.0127], [-0.204, 0.0212], [-0.250, 0.0222], [-0.252, 0.0205]], sy, park(), 28)
		for q: Array in [[Vector3(0, sy + 0.021, -0.049), Vector3.ZERO], [Vector3(0.021, sy, -0.049), Vector3(0, 0, PI / 2)]]:
			pin(m, 0.0085, 0.014, q[0], park(), q[1])
		for z: float in [0.028, -0.120]:
			turned(m, "hu_ring%d" % int(z * 1000), [[z + 0.007, 0.0156], [z - 0.007, 0.0156]], sy, st, 22)
			blocks(m, "hu_rf%d" % int(z * 1000), [[Vector3(0, 0.048, z), Vector3(0.012, 0.026, 0.014)]], st)
		ball(m, 0.0200, Vector3(0, sy, -0.2440), _glass(), Vector3(1, 1, 0.18))
		ball(m, 0.0152, Vector3(0, sy, 0.1060), _glass(), Vector3(1, 1, 0.14))
		guard(m, "hu", 0.024, -0.060, -0.024, 0.027, st, -0.018)
		add(m, tube("hu_sling", [Vector3(0, -0.012, -0.400), Vector3(0.004, -0.060, -0.260), Vector3(0.007, -0.100, -0.080), Vector3(0.007, -0.142, 0.110), Vector3(0, -0.130, 0.270)], [Vector2(0.012, 0.0014), Vector2(0.013, 0.0014), Vector2(0.013, 0.0014), Vector2(0.013, 0.0014), Vector2(0.012, 0.0014)], Vector3.RIGHT, 8, 7, 4.0), leather())
		return
	turned(m, "ms_b1", [[-0.115, 0.0150], [-0.165, 0.0142], [-0.172, 0.0118], [-0.420, 0.0112], [-0.428, 0.0096]], y, st, 20)
	barrel(m, "ms_brl", -0.420, -0.880, y, 0.0096, 0.0080, 0.0042, st)
	add(m, loft("ms_fore", [[0.040, -0.004, 0, 0], [0.040, -0.004, 0.0170, 0.0205], [0.020, -0.004, 0.0212, 0.0230], [-0.140, -0.003, 0.0218, 0.0235], [-0.300, 0.000, 0.0212, 0.0205], [-0.560, 0.004, 0.0178, 0.0160], [-0.720, 0.007, 0.0158, 0.0135], [-0.720, 0.007, 0, 0]], 24, 2.6), walnut())
	add(m, loft("ms_up", [[-0.190, 0.032, 0, 0], [-0.190, 0.032, 0.0150, 0.0085], [-0.200, 0.032, 0.0168, 0.0100], [-0.480, 0.030, 0.0150, 0.0090], [-0.486, 0.030, 0.0130, 0.0075], [-0.486, 0.030, 0, 0]], 20, 2.3), walnut())
	for z: float in [-0.470, -0.690]:
		add(m, loft("ms_band%d" % int(z * 1000), [[z + 0.009, 0.013, 0.0186, 0.0236], [z + 0.008, 0.013, 0.0200, 0.0250], [z - 0.008, 0.013, 0.0196, 0.0246], [z - 0.009, 0.013, 0.0182, 0.0232]], 22, 2.4), st)
	pin(m, 0.0026, 0.120, Vector3(0, -0.002, -0.760), bright(), Vector3(PI / 2, 0, 0))
	stock(m, "ms_stk", walnut(), bright(), 0.330)
	pin(m, 0.0125, 0.0462, Vector3(0, -0.080, 0.235), bright())
	guard(m, "ms", 0.024, -0.070, -0.024, 0.027, st, -0.018)
	plate(m, "ms_mag", [[-0.004, -0.022], [-0.006, -0.036], [-0.096, -0.036], [-0.104, -0.022]], 0.0130, st)
	turned(m, "ms_fsr", [[-0.828, 0.0082], [-0.830, 0.0104], [-0.858, 0.0104], [-0.860, 0.0082]], y, st, 18)
	plate(m, "ms_leaf", [[-0.110, 0.037], [-0.110, 0.045], [-0.180, 0.041], [-0.180, 0.036]], 0.0085, st)
	sights(m, "ms_s", 0.054, -0.844, -0.120, 0.032, 0.042, st, 0.26)
	add(m, tube("ms_sling", [Vector3(0, -0.010, -0.470), Vector3(-0.006, -0.062, -0.300), Vector3(-0.010, -0.104, -0.080), Vector3(-0.012, -0.146, 0.110), Vector3(-0.018, -0.112, 0.255)], [Vector2(0.012, 0.0014), Vector2(0.013, 0.0014), Vector2(0.013, 0.0014), Vector2(0.013, 0.0014), Vector2(0.012, 0.0014)], Vector3.RIGHT, 8, 7, 4.0), leather())


## The lock of a flintlock: plate, cock with its flint, pan, frizzen and spring
static func _lock(m: Node3D, key: String, x: float, y: float, z: float, k := 1.0) -> void:
	plate(m, key + "_p", [[z + 0.052 * k, y - 0.002], [z + 0.044 * k, y + 0.010 * k], [z - 0.050 * k, y + 0.011 * k], [z - 0.060 * k, y + 0.002], [z - 0.048 * k, y - 0.011 * k], [z + 0.036 * k, y - 0.011 * k]], 0.0026, bright(), x, 0.0008)
	add(m, tube(key + "_c", [Vector3(x + 0.005, y - 0.002, z + 0.018 * k), Vector3(x + 0.006, y + 0.016 * k, z + 0.028 * k), Vector3(x + 0.005, y + 0.030 * k, z + 0.022 * k), Vector3(x + 0.004, y + 0.036 * k, z + 0.006 * k)], [Vector2(0.0030, 0.0062) * k, Vector2(0.0028, 0.0052) * k, Vector2(0.0030, 0.0048) * k, Vector2(0.0040, 0.0044) * k], Vector3.RIGHT, 12, 6, 2.6), bright())
	blocks(m, key + "_f", [[Vector3(x + 0.002, y + 0.036 * k, z - 0.001), Vector3(0.012, 0.0050, 0.013) * k]], steel("flint", Color(0.32, 0.30, 0.28), Color(0.5, 0.48, 0.45), 0.5, 0.6, 0.0))
	pin(m, 0.0050 * k, 0.012, Vector3(x + 0.005, y - 0.002, z + 0.018 * k), bright())
	plate(m, key + "_z", [[z - 0.012 * k, y + 0.010 * k], [z - 0.018 * k, y + 0.036 * k], [z - 0.022 * k, y + 0.036 * k], [z - 0.022 * k, y + 0.012 * k], [z - 0.040 * k, y + 0.010 * k]], 0.0065 * k, iron(), x + 0.003, 0.0010)
	blocks(m, key + "_n", [[Vector3(x + 0.004, y + 0.008 * k, z - 0.012 * k), Vector3(0.014, 0.0065, 0.022) * k]], brass())


static func _flint(m: Node3D, french: bool) -> void:
	var y := 0.0250
	var w := walnut()
	var met := bright() if french else iron()
	barrel(m, "fl_brl%s" % french, 0.030, -0.940, y, 0.0142, 0.0104, 0.0085, met)
	add(m, loft("fl_fore", [[0.042, -0.006, 0, 0], [0.042, -0.006, 0.0180, 0.0225], [0.020, -0.004, 0.0222, 0.0250], [-0.110, -0.003, 0.0224, 0.0240], [-0.260, 0.002, 0.0205, 0.0195], [-0.600, 0.006, 0.0168, 0.0150], [-0.860, 0.009, 0.0145, 0.0122], [-0.860, 0.009, 0, 0]], 24, 2.5), w)
	stock(m, "fl_stk", w, brass(), 0.335, 0.012)
	var rod := Node3D.new()                                   # the ramrod: arms.gd _ram()
	rod.name = "rod"
	rod.position = Vector3(0, -0.012, -0.560)
	m.add_child(rod)
	pin(rod, 0.0042, 0.700, Vector3.ZERO, ash() if not french else bright(), Vector3(PI / 2, 0, 0))
	m.set_meta("bore", y)
	for z: float in [-0.330, -0.590, -0.840]:
		var k := 1.0 + (z + 0.330) * 0.35
		add(m, loft("fl_band%d" % int(z * 1000), [[z + 0.011, 0.008, 0.0192 * k, 0.0282 * k], [z + 0.010, 0.008, 0.0206 * k, 0.0296 * k], [z - 0.010, 0.008, 0.0203 * k, 0.0292 * k], [z - 0.011, 0.008, 0.0188 * k, 0.0278 * k]], 22, 2.3), brass())
	_lock(m, "fl_lock", 0.0238, 0.004, 0.000)
	plate(m, "fl_side", [[0.044, -0.002], [0.030, 0.006], [-0.040, 0.006], [-0.052, 0.000], [-0.036, -0.008], [0.030, -0.009]], 0.0016, brass(), -0.0232, 0.0006)
	guard(m, "fl", 0.030, -0.070, -0.027, 0.027, brass(), -0.012)
	sights(m, "fl_s", 0.047, -0.900 if not french else -0.850, -0.100, 0.034, 0.037, met, 0.26)
	if french:
		turned(m, "fl_sock", [[-0.880, 0.0128], [-0.882, 0.0142], [-0.945, 0.0136], [-0.947, 0.0120]], y, met, 20)
		add(m, tube("fl_neck", [Vector3(0.010, y, -0.930), Vector3(0.026, y, -0.950), Vector3(0.028, y, -0.985)], [Vector2(0.0050, 0.0050), Vector2(0.0046, 0.0046), Vector2(0.0050, 0.0060)], Vector3.UP, 12, 5), met)
		add(m, loft("fl_bay", [[-0.980, y, 0.0040, 0.0040], [-1.000, y, 0.0048, 0.0120], [-1.250, y, 0.0040, 0.0090], [-1.380, y, 0.0012, 0.0020], [-1.386, y, 0, 0]], 12, 1.35), blade(), Vector3(0.028, 0, 0))


static func _horse_pistol(m: Node3D) -> void:
	var y := 0.0250
	barrel(m, "hp_brl", 0.010, -0.360, y, 0.0135, 0.0105, 0.0078, bright())
	add(m, tube("hp_stk", [Vector3(0, 0.010, -0.320), Vector3(0, 0.006, -0.180), Vector3(0, 0.000, -0.030), Vector3(0, -0.018, 0.016), Vector3(0, -0.056, 0.036), Vector3(0, -0.106, 0.056)], [Vector2(0.0120, 0.0110), Vector2(0.0150, 0.0145), Vector2(0.0180, 0.0200), Vector2(0.0170, 0.0210), Vector2(0.0145, 0.0180), Vector2(0.0150, 0.0180)], Vector3.RIGHT, 20, 6, 2.5), walnut())
	ball(m, 0.0235, Vector3(0, -0.120, 0.062), brass(), Vector3(0.95, 0.85, 1.0))
	pin(m, 0.0036, 0.260, Vector3(0, -0.006, -0.210), ash(), Vector3(PI / 2 - 0.03, 0, 0))
	for z: float in [-0.120, -0.300]:
		add(m, loft("hp_band%d" % int(z * 1000), [[z + 0.007, 0.016, 0.0170, 0.0230], [z - 0.007, 0.016, 0.0166, 0.0226]], 20, 2.3), brass())
	_lock(m, "hp_lock", 0.0195, 0.004, -0.018, 0.85)
	guard(m, "hp", 0.010, -0.070, -0.018, 0.026, brass(), -0.026)
	sights(m, "hp_s", 0.048, -0.340, 0.000, 0.034, 0.037, bright(), 0.42)


# ------------------------------------------------------------------ pistols
static func _slide(m: Node3D, key: String, z0: float, z1: float, y: float, hw: float, hh: float, mat: Material, sq: float, cuts: int) -> void:
	add(m, loft(key, [[z0, y, 0, 0], [z0, y, hw - 0.0015, hh - 0.0015], [z0 - 0.0015, y, hw, hh], [z1 + 0.004, y, hw, hh], [z1, y, hw - 0.003, hh - 0.003], [z1, y, 0, 0]], 24, sq), mat)
	var l := []
	for i in cuts:
		for s: float in [-1.0, 1.0]:
			l.append([Vector3(hw * s, y - 0.001, z0 - 0.007 - i * 0.0042), Vector3(0.0014, hh * 1.45, 0.0018)])
	blocks(m, key + "c", l, hole())


static func _vis(m: Node3D) -> void:
	var st := blued()
	_slide(m, "vi_sl", 0.028, -0.184, 0.0300, 0.0128, 0.0158, st, 3.0, 7)
	plate(m, "vi_fr", [[0.030, 0.016], [0.034, 0.004], [0.030, -0.014], [0.010, -0.020], [-0.026, -0.012], [-0.080, -0.010], [-0.160, -0.004], [-0.166, 0.016]], 0.0115, st)
	plate(m, "vi_gf", [[0.022, -0.006], [0.040, -0.050], [0.052, -0.112], [0.006, -0.116], [-0.006, -0.060], [-0.018, -0.010]], 0.0110, st)
	for s: float in [-1.0, 1.0]:                             # chequered grips
		plate(m, "vi_pl%d" % int(s), [[0.018, -0.022], [0.034, -0.054], [0.045, -0.104], [0.010, -0.107], [0.001, -0.060], [-0.008, -0.024]], 0.0032, steel("bakelite", Color(0.16, 0.075, 0.035), Color(0.30, 0.16, 0.08), 0.38, 0.8, 0.0), 0.0132 * s, 0.0012)
		pin(m, 0.0034, 0.0080, Vector3(0.0136 * s, -0.030, 0.006), bright())
		pin(m, 0.0034, 0.0080, Vector3(0.0136 * s, -0.100, 0.029), bright())
	barrel(m, "vi_brl", -0.180, -0.194, 0.0310, 0.0078, 0.0076, 0.0046, bright())
	add(m, tube("vi_ham", [Vector3(0, 0.018, 0.026), Vector3(0, 0.034, 0.040), Vector3(0, 0.042, 0.050)], [Vector2(0.0040, 0.0060), Vector2(0.0040, 0.0050), Vector2(0.0050, 0.0034)], Vector3.RIGHT, 12, 5, 3.0), st)
	guard(m, "vi", 0.000, -0.066, -0.010, 0.027, st, -0.020)
	blocks(m, "vi_port", [[Vector3(0.0116, 0.038, -0.070), Vector3(0.0050, 0.010, 0.036)]], bright())
	sights(m, "vi_s", 0.057, -0.170, 0.010, 0.043, 0.045, st, 0.44)
	_marks(m, "vi_lev", [[Vector3(-0.0126, 0.010, 0.012), Vector3(0.003, 0.006, 0.026)], [Vector3(-0.0126, 0.008, -0.050), Vector3(0.003, 0.005, 0.040)]], st)


static func _marks(m: Node3D, key: String, l: Array, mat: Material) -> void:
	blocks(m, key, l, mat)


static func _vis100(m: Node3D) -> void:
	var st := park()
	_slide(m, "v1_sl", 0.026, -0.172, 0.0320, 0.0138, 0.0155, st, 4.5, 6)
	plate(m, "v1_fr", [[0.032, 0.018], [0.036, 0.006], [0.028, -0.012], [-0.030, -0.012], [-0.080, -0.008], [-0.156, -0.004], [-0.162, 0.018]], 0.0135, polymer())
	add(m, tube("v1_grip", [Vector3(0, -0.004, 0.006), Vector3(0, -0.044, 0.012), Vector3(0, -0.082, 0.024), Vector3(0, -0.114, 0.034)], [Vector2(0.0140, 0.0255), Vector2(0.0150, 0.0235), Vector2(0.0152, 0.0245), Vector2(0.0150, 0.0265)], Vector3.RIGHT, 22, 6, 3.4, 1.0), polymer())
	plate(m, "v1_mag", [[0.066, -0.112], [0.064, -0.124], [0.006, -0.124], [0.004, -0.114]], 0.0150, polymer())
	barrel(m, "v1_brl", -0.168, -0.180, 0.0330, 0.0075, 0.0074, 0.0046, bright())
	guard(m, "v1", 0.000, -0.070, -0.010, 0.029, polymer(), -0.022)
	blocks(m, "v1_port", [[Vector3(0.0120, 0.040, -0.062), Vector3(0.0050, 0.011, 0.038)]], bright())
	add(m, tube("v1_ham", [Vector3(0, 0.020, 0.024), Vector3(0, 0.032, 0.036), Vector3(0, 0.038, 0.042)], [Vector2(0.0040, 0.0055), Vector2(0.0040, 0.0048), Vector2(0.0045, 0.0034)], Vector3.RIGHT, 12, 5, 3.0), st)
	var rl := []
	for i in 3:
		rl.append([Vector3(0, -0.0100, -0.108 - i * 0.012), Vector3(0.021, 0.005, 0.006)])
	blocks(m, "v1_rail", rl, polymer())
	sights(m, "v1_s", 0.057, -0.160, 0.008, 0.045, 0.047, st, 0.44)


static func _nagant(m: Node3D) -> void:
	var st := blued()
	turned(m, "ng_brl", [[-0.060, 0.0110], [-0.064, 0.0096], [-0.215, 0.0076], [-0.217, 0.0068], [-0.217, 0.0045], [-0.190, 0.0045]], 0.0340, st, 20)
	turned(m, "ng_cyl", [[-0.010, 0.0170], [-0.012, 0.0188], [-0.052, 0.0188], [-0.056, 0.0165]], 0.0230, st, 28)
	var fl := []
	for i in 7:
		var a := TAU * i / 7.0
		fl.append([Vector3(cos(a) * 0.0185, 0.0230 + sin(a) * 0.0185, -0.038), Vector3(0.0050, 0.0050, 0.026)])
	blocks(m, "ng_fl", fl, hole())
	plate(m, "ng_fr", [[0.026, 0.036], [0.032, 0.016], [0.020, -0.012], [-0.060, -0.010], [-0.070, 0.004], [-0.072, 0.044], [-0.056, 0.046], [-0.010, 0.0445], [0.010, 0.044]], 0.0085, st)
	add(m, tube("ng_grip", [Vector3(0, -0.004, 0.018), Vector3(0, -0.040, 0.026), Vector3(0, -0.080, 0.042), Vector3(0, -0.108, 0.050)], [Vector2(0.0115, 0.0165), Vector2(0.0130, 0.0165), Vector2(0.0145, 0.0195), Vector2(0.0140, 0.0200)], Vector3.RIGHT, 20, 6, 2.6, 1.0), walnut())
	pin(m, 0.0030, 0.090, Vector3(0.0115, 0.018, -0.105), st, Vector3(PI / 2, 0, 0))
	add(m, tube("ng_ham", [Vector3(0, 0.022, 0.022), Vector3(0, 0.038, 0.032), Vector3(0, 0.046, 0.044)], [Vector2(0.0040, 0.0060), Vector2(0.0040, 0.0048), Vector2(0.0050, 0.0030)], Vector3.RIGHT, 12, 5, 3.0), st)
	guard(m, "ng", 0.008, -0.060, -0.010, 0.027, st, -0.022)
	ball(m, 0.0060, Vector3(0, -0.128, 0.056), st)
	sights(m, "ng_s", 0.054, -0.206, 0.010, 0.040, 0.043, st, 0.44)


# ------------------------------------------------------------------ submachine gun, machine guns, the anti-tank rifle, the rocket
static func _blyskawica(m: Node3D) -> void:
	var st := park()
	var y := 0.0200
	turned(m, "bl_rec", [[0.106, 0.0200], [0.104, 0.0220], [0.088, 0.0220], [0.086, 0.0205], [-0.330, 0.0205], [-0.334, 0.0225], [-0.350, 0.0225]], y, st, 26)
	turned(m, "bl_jac", [[-0.348, 0.0195], [-0.505, 0.0195], [-0.512, 0.0170], [-0.512, 0.0110]], y, st, 26)
	var hs := []
	for i in 4:
		for k in 6:
			var a := TAU * k / 6.0 + (0.52 if i % 2 == 0 else 0.0)
			hs.append([Vector3(cos(a) * 0.0186, y + sin(a) * 0.0186, -0.374 - i * 0.034), Vector3(0.0075, 0.0075, 0.013)])
	blocks(m, "bl_holes", hs, hole())
	barrel(m, "bl_brl", -0.500, -0.575, y, 0.0092, 0.0085, 0.0046, blued())
	plate(m, "bl_well", [[-0.196, 0.006], [-0.200, -0.030], [-0.262, -0.030], [-0.266, 0.006]], 0.0165, st)
	add(m, tube("bl_mag", [Vector3(0, -0.016, -0.232), Vector3(0, -0.110, -0.234), Vector3(0, -0.212, -0.238)], [Vector2(0.0118, 0.0190), Vector2(0.0118, 0.0190), Vector2(0.0122, 0.0196)], Vector3.RIGHT, 18, 5, 6.0), blued())
	plate(m, "bl_low", [[0.070, 0.006], [0.070, -0.012], [0.040, -0.020], [-0.074, -0.020], [-0.080, 0.006]], 0.0145, st)
	add(m, tube("bl_grip", [Vector3(0, -0.010, 0.024), Vector3(0, -0.046, 0.030), Vector3(0, -0.086, 0.042), Vector3(0, -0.112, 0.050)], [Vector2(0.0135, 0.0190), Vector2(0.0145, 0.0180), Vector2(0.0150, 0.0195), Vector2(0.0145, 0.0205)], Vector3.RIGHT, 20, 6, 3.0), walnut())
	guard(m, "bl", 0.008, -0.074, -0.019, 0.026, st, -0.028)
	for s: float in [-1.0, 1.0]:                             # the folding stock
		add(m, tube("bl_st%d" % int(s), [Vector3(0.0205 * s, 0.004, 0.086), Vector3(0.0205 * s, -0.008, 0.220), Vector3(0.0190 * s, -0.018, 0.350)], [Vector2(0.0024, 0.0068), Vector2(0.0024, 0.0062), Vector2(0.0024, 0.0058)], Vector3.RIGHT, 12, 5, 4.0), st)
	plate(m, "bl_but", [[0.346, 0.024], [0.352, 0.024], [0.358, -0.022], [0.350, -0.072], [0.344, -0.072], [0.350, -0.022]], 0.0225, st)
	pin(m, 0.0055, 0.034, Vector3(-0.034, y + 0.006, -0.130), bright())
	blocks(m, "bl_port", [[Vector3(0.0180, y + 0.004, -0.160), Vector3(0.0064, 0.014, 0.060)]], hole())
	turned(m, "bl_fsr", [[-0.478, 0.0200], [-0.480, 0.0222], [-0.500, 0.0222], [-0.502, 0.0200]], y, st, 24)
	sights(m, "bl_s", 0.066, -0.490, 0.050, 0.040, 0.041, st)


static func _bipod(m: Node3D, key: String, z: float, y: float, long: float) -> void:
	blocks(m, key + "_h", [[Vector3(0, y - 0.004, z), Vector3(0.034, 0.018, 0.022)]], park())
	for s: float in [-1.0, 1.0]:                             # folded back along the barrel
		add(m, tube(key + "_l%d" % int(s), [Vector3(0.016 * s, y - 0.012, z), Vector3(0.022 * s, y - 0.026, z + long * 0.5), Vector3(0.024 * s, y - 0.032, z + long)], [Vector2(0.0050, 0.0050), Vector2(0.0046, 0.0046), Vector2(0.0050, 0.0050)], Vector3.RIGHT, 12, 5), park())
		blocks(m, key + "_f%d" % int(s), [[Vector3(0.024 * s, y - 0.036, z + long), Vector3(0.018, 0.010, 0.024)]], park())


static func _ukm(m: Node3D) -> void:
	var st := park()
	plate(m, "uk_rec", [[0.074, 0.054], [0.078, -0.010], [0.040, -0.022], [-0.250, -0.022], [-0.300, -0.006], [-0.300, 0.054]], 0.0230, st)
	add(m, loft("uk_top", [[0.074, 0.056, 0, 0], [0.074, 0.056, 0.0260, 0.0110], [0.060, 0.058, 0.0285, 0.0145], [-0.190, 0.058, 0.0285, 0.0145], [-0.204, 0.056, 0.0250, 0.0105], [-0.204, 0.056, 0, 0]], 22, 4.0), st)
	for i in 3:
		bar(m, "uk_rb%d" % i, 0.036 - i * 0.070, 0.020 - i * 0.070, 0.0585, 0.0294, 0.0154, st, 4.0, 0.002)
	turned(m, "uk_brl", [[-0.296, 0.0190], [-0.330, 0.0190], [-0.340, 0.0145], [-0.560, 0.0140], [-0.800, 0.0118], [-0.804, 0.0150], [-0.822, 0.0150], [-0.826, 0.0118], [-0.880, 0.0118]], 0.0320, blued(), 24)
	var fl := []
	for i in 8:
		var a := TAU * i / 8.0
		fl.append([Vector3(cos(a) * 0.0142, 0.0320 + sin(a) * 0.0142, -0.450), Vector3(0.0036, 0.0036, 0.190)])
	blocks(m, "uk_fl", fl, hole())
	turned(m, "uk_mz", [[-0.876, 0.0120], [-0.880, 0.0165], [-0.940, 0.0190], [-0.940, 0.0150], [-0.900, 0.0110]], 0.0320, st, 22)
	turned(m, "uk_gas", [[-0.300, 0.0095], [-0.620, 0.0095], [-0.624, 0.0125], [-0.650, 0.0125]], 0.0020, st, 18)
	add(m, loft("uk_hg", [[-0.300, -0.004, 0, 0], [-0.300, -0.004, 0.0215, 0.0190], [-0.310, -0.006, 0.0240, 0.0215], [-0.480, -0.004, 0.0225, 0.0190], [-0.490, -0.002, 0.0190, 0.0160], [-0.490, -0.002, 0, 0]], 22, 3.0), polymer())
	add(m, tube("uk_h", [Vector3(-0.012, 0.046, -0.330), Vector3(-0.030, 0.074, -0.330), Vector3(-0.034, 0.084, -0.300), Vector3(-0.034, 0.084, -0.215)], [Vector2(0.0050, 0.0050), Vector2(0.0050, 0.0050), Vector2(0.0080, 0.0080), Vector2(0.0095, 0.0095)], Vector3.UP, 14, 6), polymer())
	plate(m, "uk_box", [[-0.040, -0.024], [-0.040, -0.130], [-0.176, -0.130], [-0.176, -0.024]], 0.0420, olive(), -0.010)
	var belt := []
	for i in 7:                                              # the belt comes out of its box
		var a := i / 6.0
		belt.append([Vector3(0.062 - 0.026 * a - 0.012 * sin(a * PI) * -1.0, -0.040 + 0.076 * a, -0.108), Vector3(0.0105, 0.0105, 0.062)])
	blocks(m, "uk_belt", belt, brass())
	_pistol_grip(m, "uk_grip", polymer())
	guard(m, "uk", 0.006, -0.078, -0.021, 0.027, st, -0.028)
	plate(m, "uk_stk", [[0.076, 0.044], [0.076, 0.000], [0.150, -0.016], [0.210, -0.088], [0.300, -0.102], [0.306, 0.036], [0.250, 0.046]], 0.0190, polymer())
	plate(m, "uk_hol", [[0.176, 0.010], [0.226, -0.056], [0.272, -0.066], [0.274, 0.008]], 0.0194, hole())
	plate(m, "uk_pad", [[0.304, 0.036], [0.316, 0.034], [0.320, -0.034], [0.314, -0.102], [0.302, -0.102]], 0.0185, polymer())
	_bipod(m, "uk_bp", -0.690, 0.010, 0.240)
	plate(m, "uk_fsb", [[-0.800, 0.040], [-0.812, 0.074], [-0.830, 0.074], [-0.836, 0.040]], 0.0080, st)
	sights(m, "uk_s", 0.100, -0.820, -0.150, 0.070, 0.070, st)
	pin(m, 0.0060, 0.040, Vector3(0.038, 0.016, -0.060), st)


static func _bar(m: Node3D) -> void:
	var st := blued()
	plate(m, "br_rec", [[0.070, 0.040], [0.074, -0.020], [0.030, -0.034], [-0.200, -0.034], [-0.262, -0.024], [-0.262, 0.032], [-0.200, 0.040]], 0.0190, st)
	turned(m, "br_brl", [[-0.258, 0.0150], [-0.300, 0.0130], [-0.560, 0.0110], [-0.880, 0.0088]], 0.0200, st, 22)
	turned(m, "br_mz", [[-0.876, 0.0090], [-0.880, 0.0125], [-0.950, 0.0125], [-0.952, 0.0105], [-0.930, 0.0070]], 0.0200, st, 20)
	turned(m, "br_gas", [[-0.262, 0.0100], [-0.700, 0.0100], [-0.704, 0.0125], [-0.730, 0.0125]], -0.0060, st, 18)
	add(m, loft("br_fore", [[-0.262, -0.002, 0, 0], [-0.262, -0.002, 0.0240, 0.0290], [-0.272, -0.004, 0.0262, 0.0315], [-0.470, -0.002, 0.0245, 0.0275], [-0.482, 0.000, 0.0205, 0.0235], [-0.482, 0.000, 0, 0]], 24, 2.8), walnut())
	add(m, tube("br_stk", [Vector3(0, 0.004, 0.066), Vector3(0, -0.012, 0.100), Vector3(0, -0.036, 0.180), Vector3(0, -0.052, 0.335)], [Vector2(0.0180, 0.0260), Vector2(0.0180, 0.0230), Vector2(0.0200, 0.0400), Vector2(0.0210, 0.0600)], Vector3.RIGHT, 22, 6, 2.8), walnut())
	plate(m, "br_but", [[0.334, 0.010], [0.345, 0.008], [0.349, -0.052], [0.344, -0.114], [0.333, -0.114]], 0.0200, st)
	_pistol_grip(m, "br_grip", walnut())
	guard(m, "br", 0.006, -0.066, -0.033, 0.020, st, -0.022)
	plate(m, "br_mag", [[-0.078, -0.030], [-0.082, -0.176], [-0.150, -0.180], [-0.152, -0.030]], 0.0130, park())
	_bipod(m, "br_bp", -0.800, 0.006, 0.260)
	blocks(m, "br_port", [[Vector3(0.0180, 0.016, -0.110), Vector3(0.0050, 0.020, 0.070)]], hole())
	plate(m, "br_leaf", [[0.050, 0.038], [0.050, 0.048], [-0.010, 0.046], [-0.010, 0.038]], 0.0095, st)
	turned(m, "br_fsr", [[-0.866, 0.0092], [-0.868, 0.0116], [-0.892, 0.0116], [-0.894, 0.0092]], 0.0200, st, 18)
	sights(m, "br_s", 0.066, -0.880, 0.020, 0.030, 0.045, st)
	pin(m, 0.0060, 0.026, Vector3(-0.030, 0.008, -0.060), st)


static func _ur(m: Node3D) -> void:
	var st := blued()
	var y := 0.0250
	bar(m, "ur_rec", 0.030, -0.150, y, 0.0185, 0.0180, st, 2.6, 0.004)
	blocks(m, "ur_port", [[Vector3(0.004, y + 0.0130, -0.060), Vector3(0.0250, 0.0120, 0.100)]], hole())
	_bolt(m, y + 0.001)
	turned(m, "ur_brl", [[-0.145, 0.0175], [-0.230, 0.0150], [-0.600, 0.0128], [-1.310, 0.0100]], y, st, 24)
	turned(m, "ur_mz", [[-1.300, 0.0110], [-1.306, 0.0180], [-1.372, 0.0180], [-1.376, 0.0160], [-1.376, 0.0070], [-1.350, 0.0070]], y, st, 24)
	var cuts := []
	for i in 4:
		cuts.append([Vector3(0, y, -1.318 - i * 0.013), Vector3(0.0372, 0.0060, 0.0060)])
	blocks(m, "ur_cuts", cuts, hole())
	add(m, loft("ur_fore", [[0.042, -0.005, 0, 0], [0.042, -0.005, 0.0180, 0.0225], [0.020, -0.005, 0.0228, 0.0250], [-0.200, -0.003, 0.0232, 0.0245], [-0.420, 0.001, 0.0205, 0.0195], [-0.470, 0.004, 0.0165, 0.0150], [-0.470, 0.004, 0, 0]], 24, 2.6), walnut())
	stock(m, "ur_stk", walnut(), st, 0.335, 0.004, 1.06)
	plate(m, "ur_mag", [[-0.040, -0.024], [-0.044, -0.084], [-0.128, -0.088], [-0.132, -0.024]], 0.0150, st)
	guard(m, "ur", 0.024, -0.036, -0.026, 0.026, st, -0.006)
	_bipod(m, "ur_bp", -0.560, 0.012, 0.250)
	turned(m, "ur_fsr", [[-1.246, 0.0102], [-1.248, 0.0128], [-1.276, 0.0128], [-1.278, 0.0102]], y, st, 18)
	sights(m, "ur_s", 0.056, -1.260, -0.120, 0.035, 0.041, st, 0.26)


static func _komar(m: Node3D) -> void:
	var o := olive()
	turned(m, "ko_tube", [[0.270, 0.0265], [0.268, 0.0285], [0.250, 0.0285], [0.246, 0.0245], [-0.110, 0.0245], [-0.112, 0.0262], [-0.130, 0.0262], [-0.132, 0.0245], [-0.440, 0.0245], [-0.442, 0.0275], [-0.466, 0.0275], [-0.466, 0.0235], [-0.400, 0.0235]], 0.0, o, 28)
	bar(m, "ko_box", 0.036, -0.070, -0.030, 0.0110, 0.0120, park(), 5.0, 0.002)
	_pistol_grip(m, "ko_grip", polymer(), 0.018)
	guard(m, "ko", 0.004, -0.066, -0.041, 0.024, park(), -0.028)
	for s: float in [-1.0, 1.0]:                             # the wire stock, folded out behind
		add(m, tube("ko_w%d" % int(s), [Vector3(0.0190 * s, -0.018, 0.240), Vector3(0.0200 * s, -0.034, 0.340), Vector3(0.0190 * s, -0.048, 0.478)], [Vector2(0.0036, 0.0036), Vector2(0.0036, 0.0036), Vector2(0.0036, 0.0036)], Vector3.RIGHT, 10, 5), park())
	plate(m, "ko_but", [[0.474, -0.010], [0.484, -0.010], [0.488, -0.056], [0.482, -0.106], [0.472, -0.106]], 0.0220, polymer())
	# the sights fold up out of the tube: a frame at each end, on a foot
	for q: Array in [[-0.340, "f"], [0.040, "b"]]:
		var z: float = q[0]
		blocks(m, "ko_ft" + str(q[1]), [[Vector3(0, 0.0275, z), Vector3(0.022, 0.0090, 0.030)]], park())
		for s: float in [-1.0, 1.0]:
			plate(m, "ko_a%s%d" % [q[1], int(s)], [[z + 0.004, 0.028], [z + 0.003, 0.100], [z - 0.003, 0.100], [z - 0.004, 0.028]], 0.0014, park(), 0.0115 * s, 0.0005)
	sights(m, "ko_s", 0.098, -0.340, 0.040, 0.030, 0.082, park())
	bar(m, "ko_brg", 0.043, 0.037, 0.0830, 0.0115, 0.0022, park(), 5.0, 0.0008)
	var h := Node3D.new()                                    # the rocket's fat head, in front of the tube
	h.name = "head"
	m.add_child(h)
	turned(h, "ko_head", [[-0.468, 0.0190], [-0.484, 0.0205], [-0.500, 0.0330], [-0.640, 0.0340], [-0.720, 0.0190], [-0.746, 0.0110], [-0.768, 0.0090]], 0.0, o, 28)
	turned(h, "ko_ring", [[-0.590, 0.0345], [-0.600, 0.0350], [-0.606, 0.0345]], 0.0, brass(), 28)


# ------------------------------------------------------------------ the crossbow
static func _crossbow(m: Node3D) -> void:
	add(m, tube("xb_till", [Vector3(0, 0.004, -0.665), Vector3(0, 0.002, -0.420), Vector3(0, -0.002, -0.180), Vector3(0, -0.010, 0.000), Vector3(0, -0.036, 0.080), Vector3(0, -0.060, 0.200), Vector3(0, -0.072, 0.330)], [Vector2(0.0190, 0.0190), Vector2(0.0200, 0.0215), Vector2(0.0225, 0.0265), Vector2(0.0205, 0.0250), Vector2(0.0180, 0.0210), Vector2(0.0185, 0.0270), Vector2(0.0190, 0.0330)], Vector3.RIGHT, 22, 6, 3.4), walnut())
	bar(m, "xb_groove", -0.240, -0.660, 0.0225, 0.0052, 0.0016, steel("bone", Color(0.70, 0.64, 0.50), Color(0.88, 0.84, 0.72), 0.45, 0.8, 0.0), 3.0, 0.0008)
	pin(m, 0.0165, 0.0250, Vector3(0, 0.012, -0.205), steel("bone", Color(0.70, 0.64, 0.50), Color(0.88, 0.84, 0.72), 0.45, 0.8, 0.0))
	for s: float in [-1.0, 1.0]:
		plate(m, "xb_pl%d" % int(s), [[-0.150, 0.014], [-0.150, -0.012], [-0.250, -0.012], [-0.250, 0.014]], 0.0016, iron(), 0.0232 * s, 0.0006)
	add(m, tube("xb_lev", [Vector3(0, -0.026, -0.180), Vector3(0, -0.044, -0.120), Vector3(0, -0.058, -0.040), Vector3(0, -0.090, 0.060), Vector3(0, -0.112, 0.140)], [Vector2(0.0040, 0.0060), Vector2(0.0045, 0.0050), Vector2(0.0055, 0.0045), Vector2(0.0060, 0.0040), Vector2(0.0070, 0.0036)], Vector3.RIGHT, 12, 6, 3.0), iron())
	var c := [Vector3(-0.412, 0.004, -0.500), Vector3(-0.300, 0.004, -0.566), Vector3(-0.150, 0.004, -0.618), Vector3(0, 0.004, -0.634), Vector3(0.150, 0.004, -0.618), Vector3(0.300, 0.004, -0.566), Vector3(0.412, 0.004, -0.500)]
	add(m, tube("xb_prod", c, [Vector2(0.0075, 0.0050), Vector2(0.0105, 0.0070), Vector2(0.0145, 0.0095), Vector2(0.0165, 0.0115), Vector2(0.0145, 0.0095), Vector2(0.0105, 0.0070), Vector2(0.0075, 0.0050)], Vector3.UP, 16, 7, 3.0), ash())
	for s: float in [-1.0, 1.0]:                             # the string, drawn back to the nut
		add(m, tube("xb_str%d" % int(s), [Vector3(0.408 * s, 0.008, -0.496), Vector3(0.200 * s, 0.018, -0.350), Vector3(0.0, 0.026, -0.208)], [Vector2(0.0030, 0.0030), Vector2(0.0030, 0.0030), Vector2(0.0034, 0.0034)], Vector3.UP, 10, 4), cord())
	var w := []
	for i in 5:                                              # the prod is lashed on with cord
		w.append([Vector3(0, 0.004, -0.612 - i * 0.0088), Vector3(0.0440, 0.0470, 0.0070)])
	blocks(m, "xb_lash", w, cord())
	add(m, tube("xb_stir", [Vector3(-0.018, 0.0, -0.664), Vector3(-0.044, 0.0, -0.700), Vector3(-0.040, 0.0, -0.748), Vector3(0.0, 0.0, -0.762), Vector3(0.040, 0.0, -0.748), Vector3(0.044, 0.0, -0.700), Vector3(0.018, 0.0, -0.664)], [Vector2(0.0040, 0.0045), Vector2(0.0040, 0.0045), Vector2(0.0045, 0.0050), Vector2(0.0050, 0.0060), Vector2(0.0045, 0.0050), Vector2(0.0040, 0.0045), Vector2(0.0040, 0.0045)], Vector3.UP, 12, 6), iron())
	var b := Node3D.new()
	b.name = "bolt"
	m.add_child(b)
	turned(b, "xb_shaft", [[-0.222, 0.0052], [-0.228, 0.0062], [-0.440, 0.0066], [-0.610, 0.0056]], 0.0310, ash(), 14)
	add(b, loft("xb_head", [[-0.602, 0.031, 0.0060, 0.0060], [-0.622, 0.031, 0.0066, 0.0066], [-0.640, 0.031, 0.0100, 0.0100], [-0.690, 0.031, 0.0010, 0.0010], [-0.691, 0.031, 0, 0]], 12, 1.3), iron())
	for s: float in [-1.0, 1.0]:
		plate(b, "xb_fl%d" % int(s), [[-0.232, 0.0300], [-0.238, 0.0325], [-0.320, 0.0318], [-0.320, 0.0304]], 0.0085, leather(), 0.0125 * s, 0.0004)


# ------------------------------------------------------------------ bows: the string is drawn (arms.gd _draw_bow())
static func _bow(m: Node3D, horn: bool) -> void:
	var t := Node3D.new()                          # held across, a little tilted
	t.position = Vector3(-0.10, 0.02, -0.42)
	t.rotation = Vector3(0, 0, -0.35)
	t.name = "stave"
	m.add_child(t)
	var yew := wood("yew", Color(0.36, 0.185, 0.075), Color(0.64, 0.42, 0.20), 0.45)
	var sinew := steel("sinew", Color(0.26, 0.135, 0.065), Color(0.52, 0.36, 0.20), 0.50, 0.8, 0.0)
	var bone := steel("bone", Color(0.70, 0.64, 0.50), Color(0.88, 0.84, 0.72), 0.45, 0.8, 0.0)
	var k := "hb" if horn else "yb"
	add(t, tube(k + "_grip", [Vector3(0, -0.085, 0.004), Vector3(0, -0.050, -0.001), Vector3(0, 0, -0.003), Vector3(0, 0.050, -0.001), Vector3(0, 0.085, 0.004)], [Vector2(0.0150, 0.0130), Vector2(0.0158, 0.0155), Vector2(0.0150, 0.0170), Vector2(0.0158, 0.0155), Vector2(0.0150, 0.0130)], Vector3.RIGHT, 18, 8, 2.4), yew if not horn else sinew)
	var w := []
	for i in 19:                                              # wound with a leather thong
		w.append(Vector3(0, -0.046 + i * 0.0051, 0))
	for v: Vector3 in w:
		add(t, tube(k + "_wind", [Vector3(0, -0.0026, 0), Vector3(0, 0, 0), Vector3(0, 0.0026, 0)], [Vector2(0.0158, 0.0166), Vector2(0.0172, 0.0182), Vector2(0.0158, 0.0166)], Vector3.RIGHT, 16, 3), leather(), v, Vector3(0.05, 0, 0.06))
	var tip := Vector3.ZERO
	for s: float in [1.0, -1.0]:
		var l := Node3D.new()
		l.name = "limb%d" % int(s)
		l.position = Vector3(0, 0.075 * s, 0.002)
		t.add_child(l)
		var p := Vector3.ZERO
		var c := [Vector3(0, -0.012 * s, 0), p]
		var r := [Vector2(0.0150, 0.0128), Vector2(0.0155, 0.0128)]
		var n := 9 if not horn else 8
		var a := 0.07 if not horn else -0.22
		for i in n:
			p += Vector3(0, cos(a) * s, sin(a)) * (0.078 if not horn else 0.066)
			c.append(p)
			var q := (i + 1.0) / n
			if horn:                                          # flat and wide in the middle, then the stiff ends turn away from you
				r.append(Vector2(lerpf(0.0165, 0.0070, smoothstep(0.35, 0.85, q)), lerpf(0.0078, 0.0085, q)))
				a += 0.17 if i < 5 else -0.52
			else:
				r.append(Vector2(lerpf(0.0150, 0.0062, q), lerpf(0.0125, 0.0062, q)))
				a += 0.030
		add(l, tube("%s_limb%d" % [k, int(s)], c, r, Vector3.RIGHT, 18, 6, 2.6 if horn else 2.0), sinew if horn else yew)
		if horn:                                              # the belly's horn, and birch bark round it where it bends
			var c2 := []
			var r2 := []
			for i in range(1, 7):
				c2.append(c[i] + Vector3(0, 0, 0.0062))
				r2.append(Vector2((r[i] as Vector2).x * 0.90, 0.0030))
			add(l, tube("hb_horn%d" % int(s), c2, r2, Vector3.RIGHT, 14, 6, 3.0), steel("horn", Color(0.10, 0.085, 0.07), Color(0.40, 0.34, 0.26), 0.25, 0.7, 0.0))
			for i: int in [2, 6]:
				add(l, tube("hb_ring%d%d" % [i, int(s)], [c[i] - Vector3(0, 0.010 * s, 0), c[i] + Vector3(0, 0.010 * s, 0)], [r[i] * 1.12 + Vector2(0, 0.003), r[i] * 1.10 + Vector2(0, 0.003)], Vector3.RIGHT, 14, 3, 2.6), steel("bark", Color(0.42, 0.13, 0.09), Color(0.60, 0.34, 0.22), 0.6, 0.6, 0.0))
		add(l, tube("%s_tip%d" % [k, int(s)], [p - Vector3(0, 0.030 * s, 0.0), p, p + Vector3(0, 0.014 * s, -0.003)], [Vector2(0.0074, 0.0078), Vector2(0.0078, 0.0082), Vector2(0.0030, 0.0030)], Vector3.RIGHT, 12, 4), bone)
		tip = p + Vector3(0, -0.006 * s, 0.007)
		if s > 0.0:
			m.set_meta("tip", tip)
		var q := MeshInstance3D.new()                          # half the string, stretched between two places
		q.name = "string%d" % int(s)
		var cy := CylinderMesh.new()
		cy.top_radius = 0.0016
		cy.bottom_radius = 0.0016
		cy.height = 1.0
		cy.radial_segments = 6
		q.mesh = cy
		q.material_override = cord()
		t.add_child(q)
	m.set_meta("bow", [0.165 if not horn else 0.150, 0.42 if not horn else 0.38])          # where the string is, at rest and drawn
	var b := Node3D.new()                                      # the arrow: its end at 0
	b.name = "bolt"
	m.add_child(b)
	turned(b, k + "_shaft", [[0.006, 0.0030], [0.004, 0.0044], [-0.030, 0.0046], [-0.400, 0.0050], [-0.720, 0.0046]], 0.0, ash(), 12)
	add(b, loft(k + "_head", [[-0.712, 0, 0.0052, 0.0052], [-0.732, 0, 0.0058, 0.0058], [-0.744, 0, 0.0110, 0.0026], [-0.790, 0, 0.0008, 0.0008], [-0.791, 0, 0, 0]], 12, 1.5), iron())
	for i in 3:                                               # three grey goose feathers
		var h := Node3D.new()
		h.rotation.z = TAU * i / 3.0 + (PI / 2.0)
		b.add_child(h)
		plate(h, k + "_quill", [[-0.022, 0.0040], [-0.030, 0.0140], [-0.060, 0.0150], [-0.125, 0.0046]], 0.0005, steel("quill", Color(0.50, 0.49, 0.46), Color(0.80, 0.79, 0.76), 0.9, 0.7, 0.0), 0.0, 0.0002)
	draw(m, 0.45)


## The string this far back (0 at rest, 1 drawn): the limbs bend so that it stays as long as it is. Gives where the arrow's end is, in the weapon's own space
static func draw(m: Node3D, d: float) -> Vector3:
	var q: Array = m.get_meta("bow")
	var t: Node3D = m.get_node("stave")
	var tip: Vector3 = m.get_meta("tip")
	var nock := Vector3(0, 0, lerpf(q[0], q[1], d))
	var root := Vector3(0, 0.075, 0.002)
	var long := (root + tip).distance_to(Vector3(0, 0, q[0]))
	var lo := 0.0
	var hi := 0.9
	for i in 10:
		var a := (lo + hi) * 0.5
		if (root + tip.rotated(Vector3.RIGHT, a)).distance_to(nock) > long:
			lo = a
		else:
			hi = a
	for s: float in [1.0, -1.0]:
		var l: Node3D = t.get_node("limb%d" % int(s))
		l.rotation.x = lo * s
		var e := l.position + (tip * Vector3(1, s, 1)).rotated(Vector3.RIGHT, lo * s)
		var c: Node3D = t.get_node("string%d" % int(s))
		var y := e - nock
		var x := y.cross(Vector3.BACK).normalized()
		c.transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (e + nock) * 0.5)
	var at := t.transform * nock
	m.get_node("bolt").position = at + Vector3(-0.016, 0.004, 0)
	return at


# ------------------------------------------------------------------ blades and heads
static func _haft(t: Node3D, key: String, z0: float, z1: float, r0: float, r1: float, mat: Material) -> void:
	var p := []
	for i in 13:                                             # (made by hand: never quite straight, never quite round)
		var k := i / 12.0
		p.append([lerpf(z0, z1, k), 0.0010 * sin(i * 1.7), lerpf(r0, r1, k) * (1.0 + 0.03 * sin(i * 2.3)), lerpf(r0, r1, k) * (1.0 + 0.03 * cos(i * 1.9)), 2.3])
	add(t, loft(key, [[z0, 0, 0, 0]] + p + [[z1, 0, 0, 0]], 18, 2.3), mat)


## A grip wound with leather over cord: ridges all along it
static func _wound(t: Node3D, key: String, z0: float, z1: float, r: float, belly := 1.12) -> void:
	var p := []
	var n := int((z0 - z1) / 0.0021)
	for i in n + 1:
		var k := float(i) / n
		p.append([lerpf(z0, z1, k), (r + 0.0009 * absf(sin(i * PI / 2.0))) * lerpf(1.0, belly, sin(k * PI))])
	turned(t, key, p, 0.0, leather(), 20)


static func _hilted(m: Node3D, turn: Vector3) -> Node3D:
	var t := Node3D.new()
	t.rotation = turn
	m.add_child(t)
	return t


static func _sword(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.95, 0.12, 0.10))
	_wound(t, "sw_grip", 0.104, -0.060, 0.0140)
	add(t, loft("sw_pom", [[0.106, 0, 0.0120, 0.0120], [0.112, 0, 0.0270, 0.0270], [0.120, 0, 0.0300, 0.0300], [0.136, 0, 0.0300, 0.0300], [0.144, 0, 0.0265, 0.0265], [0.150, 0, 0.0080, 0.0080], [0.152, 0, 0, 0]], 26, 2.0), iron())
	add(t, tube("sw_guard", [Vector3(-0.118, 0, -0.074), Vector3(-0.060, 0, -0.072), Vector3(0, 0, -0.070), Vector3(0.060, 0, -0.072), Vector3(0.118, 0, -0.074)], [Vector2(0.0105, 0.0090), Vector2(0.0080, 0.0075), Vector2(0.0125, 0.0110), Vector2(0.0080, 0.0075), Vector2(0.0105, 0.0090)], Vector3.UP, 16, 7, 3.2), iron())
	add(t, loft("sw_blade", [[-0.076, 0, 0.0255, 0.0040], [-0.300, 0, 0.0240, 0.0036], [-0.640, 0, 0.0205, 0.0030], [-0.790, 0, 0.0165, 0.0026], [-0.840, 0, 0.0085, 0.0020], [-0.862, 0, 0.0010, 0.0008], [-0.864, 0, 0, 0]], 16, 1.18), blade())
	for s: float in [-1.0, 1.0]:                             # the fuller
		add(t, loft("sw_full%d" % int(s), [[-0.080, 0.0030 * s, 0.0068, 0.0010], [-0.500, 0.0025 * s, 0.0058, 0.0009], [-0.560, 0.0024 * s, 0.0010, 0.0006]], 12, 2.4), steel("fuller", Color(0.34, 0.35, 0.37), Color(0.5, 0.5, 0.52), 0.32, 0.3, 0.75))


static func _curve(t: Node3D, key: String, z0: float, long: float, sag: float, wide0: float, wide1: float, thick: float, back := 1.0) -> void:
	var c := []
	var r := []
	for i in 12:
		var k := i / 11.0
		c.append(Vector3(0, sag * back * (k * k * 1.0 - 0.10 * k), z0 - long * k))
		r.append(Vector2(lerpf(thick, thick * 0.45, k), lerpf(wide0, wide1, k) * (1.0 if k < 0.90 else lerpf(1.0, 0.15, (k - 0.90) / 0.10))))
	add(t, tube(key, c, r, Vector3.RIGHT, 14, 4, 1.22), blade())
	var f := []
	var rf := []
	for i in 8:
		var k := 0.02 + 0.70 * i / 7.0
		f.append(Vector3(0, sag * back * (k * k - 0.10 * k) + lerpf(wide0, wide1, k) * 0.32, z0 - long * k))
		rf.append(Vector2(lerpf(thick, thick * 0.6, k) * 0.86, lerpf(wide0, wide1, k) * 0.20))
	add(t, tube(key + "f", f, rf, Vector3.RIGHT, 12, 4, 2.2), steel("fuller", Color(0.34, 0.35, 0.37), Color(0.5, 0.5, 0.52), 0.32, 0.3, 0.75))


static func _szabla(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.95, 0.12, 0.10))
	_wound(t, "sz_grip", 0.090, -0.054, 0.0140, 1.08)
	add(t, tube("sz_cap", [Vector3(0, 0.002, -0.050), Vector3(0, 0.0135, 0.000), Vector3(0, 0.0125, 0.060), Vector3(0, 0.002, 0.098), Vector3(0, -0.018, 0.112)], [Vector2(0.0090, 0.0030), Vector2(0.0100, 0.0030), Vector2(0.0110, 0.0040), Vector2(0.0150, 0.0110), Vector2(0.0130, 0.0100)], Vector3.RIGHT, 14, 6, 2.4), brass())
	add(t, tube("sz_guard", [Vector3(0, 0.066, -0.066), Vector3(0, 0.030, -0.064), Vector3(0, 0, -0.062), Vector3(0, -0.032, -0.064), Vector3(0, -0.056, -0.054), Vector3(0, -0.062, -0.020), Vector3(0, -0.056, 0.050), Vector3(0, -0.030, 0.104)], [Vector2(0.0095, 0.0055), Vector2(0.0070, 0.0045), Vector2(0.0120, 0.0070), Vector2(0.0080, 0.0045), Vector2(0.0070, 0.0040), Vector2(0.0070, 0.0034), Vector2(0.0070, 0.0032), Vector2(0.0060, 0.0030)], Vector3.RIGHT, 14, 7, 3.0), brass())
	add(t, tube("sz_ring", [Vector3(-0.010, -0.004, -0.060), Vector3(-0.036, -0.004, -0.050), Vector3(-0.040, -0.004, -0.026), Vector3(-0.016, -0.004, -0.018)], [Vector2(0.0036, 0.0030), Vector2(0.0040, 0.0030), Vector2(0.0040, 0.0030), Vector2(0.0036, 0.0030)], Vector3.UP, 12, 6), brass())
	_curve(t, "sz_blade", -0.064, 0.800, 0.128, 0.0170, 0.0125, 0.0042)


static func _koncerz(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.55, 0.08, 0.10))
	_wound(t, "kn_grip", 0.092, -0.058, 0.0138)
	turned(t, "kn_pom", [[0.092, 0.0120], [0.100, 0.0230], [0.114, 0.0255], [0.126, 0.0200], [0.132, 0.0060]], 0.0, brass(), 24)
	add(t, tube("kn_guard", [Vector3(-0.088, 0, -0.082), Vector3(-0.044, 0, -0.072), Vector3(0, 0, -0.068), Vector3(0.044, 0, -0.072), Vector3(0.088, 0, -0.082)], [Vector2(0.0085, 0.0085), Vector2(0.0065, 0.0065), Vector2(0.0110, 0.0100), Vector2(0.0065, 0.0065), Vector2(0.0085, 0.0085)], Vector3.UP, 16, 7, 2.6), brass())
	add(t, loft("kn_blade", [[-0.072, 0, 0.0125, 0.0100], [-0.500, 0, 0.0100, 0.0080], [-1.100, 0, 0.0065, 0.0052], [-1.320, 0, 0.0012, 0.0010], [-1.324, 0, 0, 0]], 12, 1.30), blade())


static func _machete(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.95, 0.1, 0.25))
	plate(t, "mc_grip", [[0.092, -0.012], [0.096, 0.004], [0.084, 0.018], [0.050, 0.013], [0.000, 0.015], [-0.052, 0.017], [-0.056, -0.012], [-0.010, -0.014], [0.040, -0.010], [0.070, -0.016]], 0.0125, walnut(), 0.0, 0.0050)
	for z: float in [0.056, 0.006, -0.036]:
		pin(t, 0.0040, 0.0262, Vector3(0, 0.001, z), brass())
	plate(t, "mc_blade", [[-0.050, 0.014], [-0.300, 0.020], [-0.500, 0.026], [-0.560, 0.022], [-0.596, 0.004], [-0.590, -0.030], [-0.540, -0.044], [-0.400, -0.036], [-0.200, -0.022], [-0.050, -0.014]], 0.0020, blade(), 0.0, 0.0012)


static func _mace(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.95, 0.12, 0.10))
	_haft(t, "mx_haft", 0.130, -0.560, 0.0150, 0.0145, ash())
	_wound(t, "mx_grip", 0.090, -0.070, 0.0160, 1.0)
	turned(t, "mx_core", [[-0.520, 0.0165], [-0.530, 0.0230], [-0.560, 0.0270], [-0.640, 0.0270], [-0.668, 0.0200], [-0.690, 0.0070]], 0.0, iron(), 22)
	for i in 6:                                              # six flanges
		var f := Node3D.new()
		f.rotation.z = TAU * i / 6.0
		t.add_child(f)
		plate(f, "mx_fl", [[-0.534, 0.018], [-0.548, 0.040], [-0.590, 0.058], [-0.630, 0.046], [-0.660, 0.018]], 0.0036, iron(), 0.0, 0.0016)


static func _nadziak(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.95, 0.12, 0.10))
	_haft(t, "nd_haft", 0.150, -0.640, 0.0145, 0.0140, ash())
	_wound(t, "nd_grip", 0.090, -0.080, 0.0155, 1.0)
	bar(t, "nd_eye", -0.596, -0.648, 0.0, 0.0175, 0.0185, iron(), 4.0, 0.003)
	add(t, tube("nd_ham", [Vector3(0, -0.012, -0.622), Vector3(0, -0.044, -0.622), Vector3(0, -0.062, -0.622)], [Vector2(0.0110, 0.0110), Vector2(0.0130, 0.0130), Vector2(0.0170, 0.0170)], Vector3.RIGHT, 18, 5, 5.0), iron())
	add(t, tube("nd_beak", [Vector3(0, 0.012, -0.622), Vector3(0, 0.062, -0.626), Vector3(0, 0.120, -0.612), Vector3(0, 0.168, -0.580)], [Vector2(0.0110, 0.0130), Vector2(0.0085, 0.0105), Vector2(0.0055, 0.0070), Vector2(0.0010, 0.0012)], Vector3.RIGHT, 14, 7, 1.5), blade())
	turned(t, "nd_cap", [[-0.646, 0.0120], [-0.652, 0.0130], [-0.664, 0.0060]], 0.0, brass(), 18)


static func _axe(m: Node3D, fire: bool) -> void:
	var t := _hilted(m, Vector3(0.95, 0.12, 0.10))
	var head := steel("fired", Color(0.50, 0.035, 0.040), Color(0.62, 0.62, 0.63), 0.40, 1.0, 0.15) if fire else iron()
	_haft(t, "ax_haft%s" % fire, 0.160 if fire else 0.120, -0.720 if fire else -0.620, 0.0165, 0.0155, ash())
	var z := -0.660 if fire else -0.560
	plate(t, "ax_eye%s" % fire, [[z + 0.034, -0.026], [z + 0.030, 0.030], [z - 0.030, 0.030], [z - 0.034, -0.026]], 0.0185, head, 0.0, 0.0040)
	add(t, loft_y("ax_bit%s" % fire, z, [[0.026, 0.0170, 0.030], [0.056, 0.0110, 0.034], [0.090, 0.0070, 0.050], [0.122, 0.0040, 0.076], [0.134, 0.0006, 0.080]]), head)
	add(t, loft_y("ax_edge%s" % fire, z, [[0.116, 0.0046, 0.0715], [0.126, 0.0030, 0.0785], [0.1365, 0.0005, 0.0825]]), blade())
	if fire:
		add(t, tube("ax_pick", [Vector3(0, -0.022, z), Vector3(0, -0.070, z + 0.004), Vector3(0, -0.124, z + 0.022)], [Vector2(0.0110, 0.0190), Vector2(0.0070, 0.0110), Vector2(0.0010, 0.0014)], Vector3.RIGHT, 14, 7, 4.0), head)


## Sections up along Y instead of along the barrel: [y, half thick, half long]
static func loft_y(key: String, z: float, secs: Array) -> ArrayMesh:
	if not _meshes.has(key):
		var vs := PackedVector3Array()
		var ns := PackedVector3Array()
		var uv := PackedVector2Array()
		var cl := PackedColorArray()
		var idx := PackedInt32Array()
		for i in secs.size() - 1:
			var a: Array = secs[i]
			var b: Array = secs[i + 1]
			for q: Array in [[[-1, -1], [-1, 1]], [[1, 1], [1, -1]], [[-1, 1], [1, 1]], [[1, -1], [-1, -1]]]:
				var at := vs.size()
				var p := []
				for s: Array in [a, b]:
					for e: Array in q:
						p.append(Vector3(float(s[1]) * e[0], s[0], z + float(s[2]) * e[1]))
				var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
				var mid: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25 - Vector3(0, (float(a[0]) + float(b[0])) * 0.5, z)
				if n.dot(mid) < 0.0:
					n = -n
				for k in 4:
					vs.append(p[k])
					ns.append(n)
					uv.append(Vector2(p[k].z, p[k].y))
					cl.append(Color(0.55 if k >= 2 and i == secs.size() - 2 else 0.0, 0, 0))
				_quad(idx, vs, ns, at, at + 1, at + 2, at + 3)
		_commit(key, vs, ns, uv, cl, idx)
	return _meshes[key]


static func _spear(m: Node3D) -> void:
	var t := _hilted(m, Vector3(0.06, 0.06, 0))
	_haft(t, "sp_haft", 0.700, -1.560, 0.0165, 0.0135, ash())
	turned(t, "sp_sock", [[-1.480, 0.0140], [-1.484, 0.0162], [-1.560, 0.0145], [-1.610, 0.0085]], 0.0, iron(), 20)
	add(t, loft("sp_head", [[-1.596, 0, 0.0080, 0.0065], [-1.640, 0, 0.0260, 0.0070], [-1.700, 0, 0.0285, 0.0060], [-1.800, 0, 0.0170, 0.0045], [-1.880, 0, 0.0012, 0.0010], [-1.884, 0, 0, 0]], 14, 1.20), blade())
	for z: float in [-1.500, -1.530]:
		pin(t, 0.0030, 0.0340, Vector3(0, 0, z), bright())
