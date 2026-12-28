extends RefCounted
## Parts of vehicles (wheels, tracks, lamps, hatches, machine guns) and the light four-by-four, borrowed from Hold the Line (MIT, same owner). scripts/machines.gd builds this game's own out of them.
## Metres, the origin on the ground under the middle, facing -Z, +X right. Meshes have no materials until machines.gd dresses them.

const K := preload("res://scripts/battle/models_mats.gd")
const MB = K.MB

const OLIVE := Color(0.29, 0.3, 0.2)        # canvas bags and tarps
const TAN := Color(0.48, 0.42, 0.31)
const BLACK := Color(0.045, 0.045, 0.045)
const LENS := Color(0.85, 0.85, 0.78)
const RED_LAMP := Color(0.8, 0.06, 0.03)
const AMBER := Color(0.95, 0.55, 0.08)


## Road wheels, sprockets and idlers are drawn into the (skinned) hull mesh, each on its own bone; Wheel0..N are
## plain Node3Ds exactly where the data puts them (animate_vehicle moves them and copies them to the bones).
## Return rollers are static. The two track belts are meshes "TrackL"/"TrackR" (moving-track material: instance
## uniforms scroll, offs_a, offs_b). Returns the bone list for K.skinned_mesh().
## g: tw track width, t track thickness, spr / idl Vector3(z, y, r), rr return roller z list, rr_r radius.
static func running_gear(root: Node3D, d: Dictionary, g: Dictionary, hull) -> Array:
	var wheels: Array = d["wheels"]
	var wr: float = d["wheel_r"]
	var t: float = g["t"]
	var tw: float = g["tw"]
	var rw := wr - t
	var spr: Vector3 = g["spr"]
	var idl: Vector3 = g["idl"]
	var rr_r: float = g.get("rr_r", 0.09)
	var bones := [["Hull", -1, Transform3D.IDENTITY]]
	for i in wheels.size():
		var p: Vector3 = wheels[i]
		K.node(root, "Wheel%d" % i, p)
		hull.bone = bones.size()
		bones.append(["Wheel%d" % i, 0, Transform3D(Basis.IDENTITY, p)])
		hull.push_at(p)
		road_wheel(hull, rw, tw * 0.9, p.x < 0.0, true)
		hull.pop()
	hull.bone = 0
	for side in [-1.0, 1.0]:
		var xs: float = absf((wheels[0] as Vector3).x) * side
		var zs: Array = []
		for p: Vector3 in wheels:
			if signf(p.x) == side:
				zs.append(p.z)
		zs.sort()
		var circles: Array = [Vector3(idl.x, idl.y, idl.z), Vector3(spr.x, spr.y, spr.z)]
		for z in zs:
			circles.append(Vector3(z, wr, rw))
		hull.steel(0.2)
		for z: float in g.get("rr", []):
			var f := (z - idl.x) / (spr.x - idl.x)
			var top := lerpf(idl.y + idl.z, spr.y + spr.z, f)
			circles.append(Vector3(z, top - rr_r, rr_r))
			hull.paint(0.8)
			hull.cyl(Vector3(xs - side * tw * 0.42, top - rr_r, z), Vector3(xs + side * tw * 0.2, top - rr_r, z), rr_r, 10)
			hull.dark(0.12)
			hull.cyl(Vector3(xs - side * tw * 0.65, top - rr_r, z), Vector3(xs - side * tw * 0.42, top - rr_r, z), rr_r * 0.4, 6)
		var lr := "L" if side < 0.0 else "R"
		var belt := belt_mesh(circles, xs - tw * 0.5, xs + tw * 0.5, t, zs, wr, rw)
		K.mesh_node(root, "Track" + lr, belt)
		for part in ["Sprocket", "Idler"]:
			var c: Vector3 = spr if part == "Sprocket" else idl
			hull.bone = bones.size()
			bones.append([part + lr, 0, Transform3D(Basis.IDENTITY, Vector3(xs, c.y, c.x))])
			hull.push_at(Vector3(xs, c.y, c.x))
			if part == "Sprocket":
				sprocket(hull, c.z, tw, side < 0.0)
			else:
				road_wheel(hull, c.z, tw * 0.85, side < 0.0, false)
			hull.pop()
		hull.bone = 0
		# final drive housing and idler arm (static, in the hull)
		hull.paint(0.75)
		hull.cyl(Vector3(xs - side * tw * 0.75, spr.y, spr.x), Vector3(xs - side * tw * 0.35, spr.y, spr.x), spr.z * 0.55, 12)
		hull.cyl(Vector3(xs - side * tw * 0.75, idl.y, idl.x), Vector3(xs - side * tw * 0.4, idl.y, idl.x), idl.z * 0.35, 10)
	return bones


## Wheels of a wheeled vehicle drawn into its skinned hull (one bone each); Wheel0..N are plain Node3Ds.
static func wheel_set(root: Node3D, d: Dictionary, h, width: float, rim: float, lugs: int) -> Array:
	var wheels: Array = d["wheels"]
	var wr: float = d["wheel_r"]
	var bones := [["Hull", -1, Transform3D.IDENTITY]]
	for i in wheels.size():
		var p: Vector3 = wheels[i]
		K.node(root, "Wheel%d" % i, p)
		h.bone = bones.size()
		bones.append(["Wheel%d" % i, 0, Transform3D(Basis.IDENTITY, p)])
		h.push_at(p)
		tyre(h, wr, width, rim, p.x < 0.0, lugs)
		h.pop()
	h.bone = 0
	return bones


## A dual road wheel (two rubber-tyred discs with a gap for the track's guide horns) about the X axis,
## hub facing outwards (-X for the left side). tyred = false: a steel idler.
static func road_wheel(b, r: float, w: float, left: bool, tyred: bool) -> void:
	var st: Array = b.state()
	b.base(0.92)
	var hw := w * 0.5
	var g := w * 0.1
	var prof := PackedVector2Array([
		Vector2(0, g * 0.5 + 0.02), Vector2(r * 0.55, g * 0.5), Vector2(r - 0.055, g * 0.5), Vector2(r - 0.02, g * 0.5 + 0.012),
		Vector2(r, g * 0.5 + 0.03), Vector2(r, hw - 0.03), Vector2(r - 0.02, hw - 0.012), Vector2(r - 0.055, hw),
		Vector2(r * 0.84, hw - 0.012), Vector2(r * 0.64, hw - 0.045), Vector2(r * 0.38, hw - 0.03), Vector2(r * 0.27, hw + 0.015),
		Vector2(r * 0.17, hw + 0.03), Vector2(0, hw + 0.03)])
	var rub := [Color(0.06, 0.06, 0.06, 0.0), Color(0.86, 0.0, 0.0, 0.0)]
	var stl := [Color(0.34, 0.33, 0.31, 0.0), Color(0.38, 0.85, 0.0, 0.0)]
	var rim := rub if tyred else stl
	var mats := [null, null, rim, rim, rim, rim, rim, null, null, null, null, null, null]
	# the inner disc is hidden behind the outer one: a plainer profile
	var inner := PackedVector2Array([Vector2(r - 0.055, -hw), Vector2(r, -hw + 0.03), Vector2(r, -g * 0.5 - 0.03),
		Vector2(r - 0.055, -g * 0.5), Vector2(r * 0.5, -g * 0.5 - 0.01), Vector2(0, -g * 0.5 - 0.02)])
	var imats := [rim, rim, rim, null, null]
	b.dirt = 0.45
	if left:
		b.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
	b.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	b.lathe(prof, 16, true, 38.0, mats)
	b.lathe(inner, 16, true, 38.0, imats)
	b.pop()
	# hub bolts
	b.dark(0.2)
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(hw + 0.02, cos(a) * r * 0.22, sin(a) * r * 0.22)
		b.cyl(p, p + Vector3(0.025, 0, 0), 0.013, 5, true, -1.0, true)
	if left:
		b.pop()
	b.restore(st)


## Drive sprocket: two toothed rings on a dished hub, about the X axis.
static func sprocket(b, r: float, w: float, left: bool) -> void:
	var st: Array = b.state()
	var teeth := 11
	var poly := PackedVector2Array()
	var pitch := TAU / teeth
	for i in teeth:
		var a := pitch * i
		for f: Vector2 in [Vector2(0.0, r - 0.035), Vector2(0.12, r + 0.035), Vector2(0.36, r + 0.035), Vector2(0.5, r - 0.035)]:
			var aa := a + f.x * pitch
			poly.append(Vector2(cos(aa) * f.y, sin(aa) * f.y))
	if left:
		b.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
	b.base(0.85, 0.5)
	for xx: float in [-w * 0.3, w * 0.18]:
		b.stack_x(poly, [[xx, 0.0], [xx + w * 0.11, 0.0]])
	b.base(0.8)
	b.cyl(Vector3(-w * 0.2, 0, 0), Vector3(w * 0.2, 0, 0), r * 0.82, 16)
	b.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	b.lathe(PackedVector2Array([Vector2(r * 0.8, w * 0.29), Vector2(r * 0.5, w * 0.33), Vector2(r * 0.3, w * 0.42), Vector2(r * 0.12, w * 0.46), Vector2(0, w * 0.46)]), 16)
	b.pop()
	b.dark(0.18)
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(w * 0.37, cos(a) * r * 0.42, sin(a) * r * 0.42)
		b.cyl(p, p + Vector3(0.03, 0, 0), 0.018, 6, true, -1.0, true)
	if left:
		b.pop()
	b.restore(st)


static func _deform(p: Vector2, zs: Array, axle_y: float, rw: float) -> Color:
	var low := clampf((axle_y - p.y) / (rw * 0.85), 0.0, 1.0)
	if low <= 0.0:
		return Color(0, 0, 0, 0)
	var n := zs.size()
	var z := p.x
	if z <= zs[0]:
		return Color(0, 0, 0, low * clampf(1.0 - (zs[0] - z) / 0.7, 0.0, 1.0))
	if z >= zs[n - 1]:
		var k := (n - 1) / 15.0
		return Color(k, k, 0, low * clampf(1.0 - (z - zs[n - 1]) / 0.7, 0.0, 1.0))
	for i in n - 1:
		if z <= zs[i + 1]:
			var w: float = (z - zs[i]) / (zs[i + 1] - zs[i])
			return Color(i / 15.0, (i + 1) / 15.0, w, low)
	return Color(0, 0, 0, 0)


## The track belt: wraps the convex outline of the circles (Vector3(z, y, r): idler, sprocket, road wheels,
## return rollers) with a band of thickness t from x0 to x1. UV.x counts links along the loop, UV.y says which
## face (0..1 ground side across, 2..3 inner side, 5 the edges). CUSTOM0 says which road wheels the bottom run
## follows (the shader lifts it by their suspension offsets). Mesh meta "link" = metres per link.
static func belt_mesh(circles: Array, x0: float, x1: float, t: float, zs: Array, axle_y: float, rw: float) -> ArrayMesh:
	var pts := PackedVector2Array()
	for c: Vector3 in circles:
		for i in 56:
			var a := TAU * i / 56.0
			pts.append(Vector2(c.x + cos(a) * c.z, c.y + sin(a) * c.z))
	var hull := Geometry2D.convex_hull(pts)
	if hull.size() > 2 and hull[0].is_equal_approx(hull[hull.size() - 1]):
		hull.remove_at(hull.size() - 1)
	var area := 0.0
	var nh := hull.size()
	for i in nh:
		var a := hull[i]
		var bb := hull[(i + 1) % nh]
		area += a.x * bb.y - bb.x * a.y
	if area < 0.0:
		hull.reverse()
	var cum := PackedFloat32Array([0.0])
	for i in nh:
		cum.append(cum[i] + hull[i].distance_to(hull[(i + 1) % nh]))
	var L := cum[nh]
	var links := maxi(int(round(L / 0.165)), 8)
	var m := int(ceil(L / 0.085))
	var path := PackedVector2Array()
	var seg := 0
	for k in m:
		var s := L * k / m
		while seg < nh - 1 and cum[seg + 1] < s:
			seg += 1
		var f := (s - cum[seg]) / maxf(cum[seg + 1] - cum[seg], 1e-6)
		path.append(hull[seg].lerp(hull[(seg + 1) % nh], f))
	var nrm := PackedVector2Array()
	for k in m:
		var tg := path[(k + 1) % m] - path[(k - 1 + m) % m]
		nrm.append(Vector2(tg.y, -tg.x).normalized())
	var b := MB.new()
	b.use("track")
	b.raw(Color(1, 1, 1))
	for k in m:
		var k1 := (k + 1) % m
		var u0 := float(k) * links / m
		var u1 := float(k + 1) * links / m
		var i0 := path[k]
		var i1 := path[k1]
		var o0 := i0 + nrm[k] * t
		var o1 := i1 + nrm[k1] * t
		var c0 := _deform(i0, zs, axle_y, rw)
		var c1 := _deform(i1, zs, axle_y, rw)
		var n0 := Vector3(0, nrm[k].y, nrm[k].x)
		var n1 := Vector3(0, nrm[k1].y, nrm[k1].x)
		var cc := [c0, c0, c1, c1]
		b.quad_raw([Vector3(x0, o0.y, o0.x), Vector3(x1, o0.y, o0.x), Vector3(x1, o1.y, o1.x), Vector3(x0, o1.y, o1.x)],
			[n0, n0, n1, n1], [Vector2(u0, 0.0), Vector2(u0, 1.0), Vector2(u1, 1.0), Vector2(u1, 0.0)], cc, n0 + n1)
		b.quad_raw([Vector3(x0, i0.y, i0.x), Vector3(x1, i0.y, i0.x), Vector3(x1, i1.y, i1.x), Vector3(x0, i1.y, i1.x)],
			[-n0, -n0, -n1, -n1], [Vector2(u0, 2.0), Vector2(u0, 3.0), Vector2(u1, 3.0), Vector2(u1, 2.0)], cc, -(n0 + n1))
		for sx: float in [x0, x1]:
			var sn := Vector3(signf(sx - (x0 + x1) * 0.5), 0, 0)
			b.quad_raw([Vector3(sx, i0.y, i0.x), Vector3(sx, o0.y, o0.x), Vector3(sx, o1.y, o1.x), Vector3(sx, i1.y, i1.x)],
				[sn, sn, sn, sn], [Vector2(u0, 5.0), Vector2(u0, 5.0), Vector2(u1, 5.0), Vector2(u1, 5.0)], [c0, c0, c1, c1], sn)
	var mesh := b.commit("track")
	mesh.set_meta("link", L / links)
	var aabb := mesh.get_aabb()
	mesh.custom_aabb = aabb.grow(0.4)
	return mesh


## A rubber tyre on a steel rim about the X axis, hub outwards (+X, or -X when left). Chunky staggered lugs.
static func tyre(b, R: float, W: float, rim_r: float, left: bool, lugs := 18) -> void:
	var st: Array = b.state()
	b.dirt = 0.8
	var hw := W * 0.5
	var prof := PackedVector2Array([
		Vector2(0, -hw * 0.35), Vector2(rim_r * 0.9, -hw * 0.4), Vector2(rim_r, -hw + 0.03), Vector2(rim_r + 0.025, -hw),
		Vector2(R - 0.08, -hw - 0.012), Vector2(R - 0.025, -hw * 0.86), Vector2(R - 0.012, -hw * 0.7), Vector2(R - 0.012, hw * 0.7),
		Vector2(R - 0.025, hw * 0.86), Vector2(R - 0.08, hw + 0.012), Vector2(rim_r + 0.025, hw), Vector2(rim_r, hw - 0.03),
		Vector2(rim_r * 0.92, hw - 0.09), Vector2(rim_r * 0.62, hw - 0.08), Vector2(rim_r * 0.4, hw - 0.04), Vector2(rim_r * 0.3, hw + 0.01),
		Vector2(rim_r * 0.16, hw + 0.03), Vector2(0, hw + 0.03)])
	var rub := [Color(0.055, 0.055, 0.055, 0.0), Color(0.9, 0.0, 0.0, 0.0)]
	var mats := [null, null, rub, rub, rub, rub, rub, rub, rub, rub, null, null, null, null, null, null, null]
	if left:
		b.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
	b.base(0.9, 0.55)
	b.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	b.lathe(prof, 22, true, 40.0, mats)
	b.pop()
	# tread lugs: two staggered rows, slanted like a chevron
	b.rubber()
	var lug_h := 0.028
	for row in 2:
		var hx := (-1.0 if row == 0 else 1.0) * hw * 0.36
		for i in lugs:
			var a := TAU * (i + row * 0.5) / lugs
			b.push(Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO))
			b.push(Transform3D(Basis(Vector3.UP, 0.32 * (1.0 if row == 0 else -1.0)), Vector3(hx, R - 0.012 + lug_h * 0.5, 0)))
			b.box(Vector3.ZERO, Vector3(hw * 0.62, lug_h, TAU * R / lugs * 0.46))
			b.pop()
			b.pop()
	# hub nuts
	b.steel(0.3)
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(hw + 0.005, cos(a) * rim_r * 0.34, sin(a) * rim_r * 0.34)
		b.cyl(p, p + Vector3(0.025, 0, 0), 0.014, 6, true, -1.0, true)
	b.base(0.7)
	b.cyl(Vector3(hw + 0.02, 0, 0), Vector3(hw + 0.06, 0, 0), rim_r * 0.14, 10, true, rim_r * 0.1)
	if left:
		b.pop()
	b.restore(st)


## Smoke grenade launchers: n tubes in two rows, firing forward-up and out to `side`.
static func smoke_launchers(b, pos: Vector3, side: float, n := 4, yaw := 0.45) -> void:
	var s: Array = b.state()
	b.push_at(pos, Basis(Vector3.UP, -side * yaw) * Basis(Vector3.RIGHT, 0.5))
	b.paint(0.75)
	var per_row := (n + 1) >> 1
	b.bbox(Vector3(0, -0.02, 0.06), Vector3(0.09 * per_row + 0.06, 0.1, 0.12), 0.015)
	for i in n:
		var col_i := i % per_row
		var row := 1 if i >= per_row else 0
		var x := (col_i - (per_row - 1) * 0.5) * 0.09
		var y := row * 0.085
		b.paint(0.8)
		b.cyl(Vector3(x, y, 0.02), Vector3(x, y, -0.2), 0.036, 8)
		b.dark(0.05)
		b.cyl(Vector3(x, y, -0.2), Vector3(x, y, -0.202), 0.028, 8)
	b.pop()
	b.restore(s)


static func headlight(b, pos: Vector3, guard := true, w := 0.2) -> void:
	var s: Array = b.state()
	b.paint(0.85)
	b.bbox(pos, Vector3(w, 0.13, 0.13), 0.02)
	b.lamp(LENS, 0.04)
	b.cyl(pos + Vector3(-w * 0.22, 0, -0.06), pos + Vector3(-w * 0.22, 0, -0.072), 0.045, 10)
	b.lamp(AMBER, 0.08)
	b.cyl(pos + Vector3(w * 0.27, 0, -0.06), pos + Vector3(w * 0.27, 0, -0.072), 0.025, 8)
	if guard:
		b.paint(0.7)
		for x: float in [-w * 0.5, w * 0.5]:
			b.box(pos + Vector3(x, 0.02, -0.1), Vector3(0.015, 0.015, 0.1))
		b.box(pos + Vector3(0, 0.075, -0.14), Vector3(w + 0.015, 0.015, 0.015))
		b.box(pos + Vector3(0, -0.03, -0.14), Vector3(w + 0.015, 0.015, 0.015))
	b.restore(s)


static func tail_light(b, pos: Vector3) -> void:
	var s: Array = b.state()
	b.paint(0.8)
	b.bbox(pos, Vector3(0.16, 0.1, 0.06), 0.015)
	b.lamp(RED_LAMP, 0.15)
	b.box(pos + Vector3(-0.035, 0, 0.032), Vector3(0.05, 0.05, 0.008))
	b.lamp(AMBER, 0.08)
	b.box(pos + Vector3(0.04, 0, 0.032), Vector3(0.04, 0.04, 0.008))
	b.restore(s)


## A periscope / vision block: armoured head with a glass face looking along `dir` (horizontal).
static func periscope(b, pos: Vector3, yaw := 0.0, w := 0.16) -> void:
	var s: Array = b.state()
	b.push_at(pos, Basis(Vector3.UP, yaw))
	b.paint(0.85)
	b.bbox(Vector3(0, 0.045, 0), Vector3(w, 0.09, 0.1), 0.012)
	b.use("glass")
	b.box(Vector3(0, 0.05, -0.051), Vector3(w * 0.8, 0.05, 0.004))
	b.pop()
	b.restore(s)


static func antenna(b, pos: Vector3, h := 2.2, r := 0.006) -> void:
	var s: Array = b.state()
	b.dark(0.1)
	b.cyl(pos, pos + Vector3(0, 0.12, 0), 0.035, 8)
	b.cyl(pos + Vector3(0, 0.12, 0), pos + Vector3(0, 0.2, 0), 0.02, 6)
	b.cyl(pos + Vector3(0, 0.2, 0), pos + Vector3(0, h, 0), r * 1.4, 4, true, r * 0.6)
	b.restore(s)


## A grille: dark opening with n slats running along x (size: x, z) on top of a deck at height y.
static func grille(b, c: Vector3, sx: float, sz: float, n: int, across := true) -> void:
	var s: Array = b.state()
	b.dark(0.05)
	b.box(c + Vector3(0, 0.005, 0), Vector3(sx, 0.01, sz))
	b.paint(0.8)
	b.bbox(c + Vector3(-sx * 0.5 - 0.02, 0.02, 0), Vector3(0.04, 0.04, sz + 0.04), 0.008)
	b.bbox(c + Vector3(sx * 0.5 + 0.02, 0.02, 0), Vector3(0.04, 0.04, sz + 0.04), 0.008)
	b.bbox(c + Vector3(0, 0.02, -sz * 0.5 - 0.02), Vector3(sx, 0.04, 0.04), 0.008)
	b.bbox(c + Vector3(0, 0.02, sz * 0.5 + 0.02), Vector3(sx, 0.04, 0.04), 0.008)
	for i in n:
		if across:
			var z := -sz * 0.5 + sz * (i + 0.5) / n
			b.box(c + Vector3(0, 0.022, z), Vector3(sx, 0.012, sz / n * 0.45))
		else:
			var x := -sx * 0.5 + sx * (i + 0.5) / n
			b.box(c + Vector3(x, 0.022, 0), Vector3(sx / n * 0.45, 0.012, sz))
	b.restore(s)


## A machine gun along -Z: receiver at pos, muzzle at pos + (0, 0, -len). heavy: a .50 with a ribbed barrel.
static func mg(b, pos: Vector3, length := 1.1, heavy := false) -> void:
	var s: Array = b.state()
	var gm := Color(0.11, 0.11, 0.105)
	b.raw(gm, 0.45, 0.6)
	var rs := 1.4 if heavy else 1.0
	b.bbox(pos + Vector3(0, 0, 0.18 * rs), Vector3(0.09 * rs, 0.11 * rs, 0.42 * rs), 0.012)
	b.bbox(pos + Vector3(0, -0.02, 0.45 * rs), Vector3(0.06, 0.09, 0.16 * rs), 0.01)      # back plate / grips
	b.cyl(pos + Vector3(0, 0.01, 0.0), pos + Vector3(0, 0.01, -length * 0.55), 0.03 * rs, 10)
	b.cyl(pos + Vector3(0, 0.01, -length * 0.55), pos + Vector3(0, 0.01, -length), 0.016 * rs, 8)
	if heavy:
		b.cyl(pos + Vector3(0, 0.01, -length + 0.06), pos + Vector3(0, 0.01, -length), 0.028, 8)
		b.bbox(pos + Vector3(0, 0.08, 0.02), Vector3(0.06, 0.04, 0.12), 0.008)
	b.raw(OLIVE.darkened(0.25), 0.8)
	b.bbox(pos + Vector3(-0.12 * rs, -0.06, 0.15), Vector3(0.13 * rs, 0.16 * rs, 0.26 * rs), 0.015)   # ammo can
	b.restore(s)


static func tow_hook(b, pos: Vector3, back := false) -> void:
	var s: Array = b.state()
	var dz := 0.06 if back else -0.06
	b.paint(0.7)
	b.bbox(pos, Vector3(0.12, 0.16, 0.1), 0.02)
	b.steel(0.25)
	b.cyl(pos + Vector3(-0.05, 0, dz), pos + Vector3(0.05, 0, dz), 0.03, 8)
	b.restore(s)


## Bags, rolls and boxes stowed on a vehicle (raw canvas colours), between corners a and b.
static func stowage(b, c: Vector3, size: Vector3, seed_i: int) -> void:
	var s: Array = b.state()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var x := -size.x * 0.5
	while x < size.x * 0.5 - 0.15:
		var w := minf(rng.randf_range(0.25, 0.6), size.x * 0.5 - x)
		var h := rng.randf_range(0.5, 1.0) * size.y
		var cols := [OLIVE, TAN, OLIVE.darkened(0.2), Color(0.25, 0.27, 0.2)]
		b.raw(cols[rng.randi() % cols.size()], 0.92)
		if rng.randf() < 0.35:
			b.cyl(c + Vector3(x, -size.y * 0.5 + h * 0.5, -size.z * 0.45), c + Vector3(x, -size.y * 0.5 + h * 0.5, size.z * 0.45), h * 0.5, 8)
			x += h
		else:
			b.bbox(c + Vector3(x + w * 0.5, -size.y * 0.5 + h * 0.5, rng.randf_range(-0.05, 0.05)), Vector3(w * 0.95, h, size.z * rng.randf_range(0.7, 0.95)), minf(0.06, h * 0.3))
			x += w
	b.restore(s)


## A six-corner hull section at z: flat bottom (half width wb at yb), vertical side up to ym, sloped to (wt, yt).
static func sec6(z: float, yb: float, ym: float, yt: float, wb: float, wt: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(-wb, yb, z), Vector3(wb, yb, z), Vector3(wb, ym, z), Vector3(wt, yt, z), Vector3(-wt, yt, z), Vector3(-wb, ym, z)])


## A V-shaped belly section at z: bottom (wb at yb), knuckle (wk at yk), straight up to yt.
static func vsec(z: float, yb: float, yk: float, yt: float, wb: float, wk: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(-wb, yb, z), Vector3(wb, yb, z), Vector3(wk, yk, z), Vector3(wk, yt, z), Vector3(-wk, yt, z), Vector3(-wk, yk, z)])


## A plate lying on a plane through the 4 corners (given in order), lifted by `lift` along its normal.
static func skin(b, pts: Array, thick: float, lift := 0.0) -> void:
	var ring := PackedVector3Array(pts)
	var n: Vector3 = MB.newell(ring).normalized()
	var out := PackedVector3Array()
	for p in ring:
		out.append(p + n * (lift + thick * 0.5))
	b.plate(out, thick)


## Hatch: a low round lid with a hinge.
static func hatch(b, pos: Vector3, r: float) -> void:
	var s: Array = b.state()
	b.paint(0.95)
	b.cyl(pos, pos + Vector3(0, 0.06, 0), r, 14)
	b.cyl(pos + Vector3(0, 0.06, 0), pos + Vector3(0, 0.075, 0), r * 0.8, 14)
	b.paint(0.7)
	b.bbox(pos + Vector3(r * 0.5, 0.085, 0), Vector3(r * 0.5, 0.025, 0.05), 0.008)
	b.cyl(pos + Vector3(-r * 0.3, 0.06, r * 0.95), pos + Vector3(r * 0.3, 0.06, r * 0.95), 0.03, 8)
	b.restore(s)


## A muzzle brake (two baffles) on a barrel ending at z = -L.
static func muzzle_brake(g, L: float, r: float, len: float) -> void:
	var s: Array = g.state()
	g.paint(0.85)
	g.cyl(Vector3(0, 0, -(L - len)), Vector3(0, 0, -L), r, 14)
	g.dark(0.04)
	g.cyl(Vector3(0, 0, -L), Vector3(0, 0, -L - 0.002), r * 0.5, 12)
	for k in 2:
		var z := -(L - len * (0.3 + 0.38 * k))
		for sx: float in [-1.0, 1.0]:
			g.box(Vector3(sx * r * 0.92, 0, z), Vector3(r * 0.2, r * 1.3, len * 0.18))
	g.restore(s)


static func jeep(d: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "jeep"
	var h := MB.new()
	h.skinned = true
	h.paint()
	h.dirt_top = 1.3
	# chassis tub between the wheels
	h.stack_x(PackedVector2Array([Vector2(-2.0, 0.6), Vector2(2.05, 0.6), Vector2(2.2, 0.75), Vector2(2.2, 1.0), Vector2(-2.25, 1.0), Vector2(-2.25, 0.8)]), [[-0.78, 0.0], [0.78, 0.0]])
	# hood
	h.loft([sec6(-2.3, 0.98, 1.06, 1.12, 1.0, 0.9), sec6(-2.12, 0.98, 1.12, 1.2, 1.05, 0.96), sec6(-0.75, 0.98, 1.2, 1.3, 1.05, 0.96)])
	# cabin with a sloped windscreen and the roof
	h.loft([sec6(-0.75, 0.98, 1.3, 1.36, 1.05, 1.0), sec6(-0.5, 0.98, 1.36, 1.88, 1.05, 0.92), sec6(1.0, 0.98, 1.36, 1.88, 1.05, 0.92), sec6(1.06, 0.98, 1.36, 1.84, 1.04, 0.9)])
	# rear bed: floor and low sides, tailgate
	h.box(Vector3(0, 1.02, 1.65), Vector3(2.08, 0.08, 1.2))
	for sx: float in [-1.0, 1.0]:
		h.bbox(Vector3(sx * 1.01, 1.18, 1.65), Vector3(0.06, 0.36, 1.2), 0.012)
	h.bbox(Vector3(0, 1.18, 2.24), Vector3(2.08, 0.36, 0.06), 0.012)
	stowage(h, Vector3(0, 1.22, 1.6), Vector3(1.6, 0.36, 0.7), 41)
	# windscreen (two panes), side windows
	h.use("glass")
	for sx: float in [-1.0, 1.0]:
		var x0 := sx * 0.08
		var x1 := sx * 0.88
		skin(h, [Vector3(x0, 1.42, -0.7), Vector3(x1, 1.42, -0.7), Vector3(x1, 1.82, -0.54), Vector3(x0, 1.82, -0.54)], 0.01, 0.003)
		for zz: Array in [[-0.42, 0.22], [0.32, 0.9]]:
			var xa := sx * (1.05 - 0.13 * (1.44 - 1.36) / 0.52)
			var xb := sx * (1.05 - 0.13 * (1.8 - 1.36) / 0.52)
			skin(h, [Vector3(xa, 1.44, zz[0]), Vector3(xa, 1.44, zz[1]), Vector3(xb, 1.8, zz[1]), Vector3(xb, 1.8, zz[0])], 0.01, 0.003)
	h.use("paint")
	h.paint(0.85)
	h.box(Vector3(0, 1.62, -0.625), Vector3(0.12, 0.42, 0.05))
	# gunner's ring on the roof
	h.paint(0.8)
	h.cyl(Vector3(0, 1.87, 0.3), Vector3(0, 1.95, 0.3), 0.5, 18)
	# grille, headlights, bumper with winch, brush guard
	h.dark(0.04)
	h.box(Vector3(0, 1.04, -2.305), Vector3(1.3, 0.12, 0.02))
	h.paint(0.9)
	for k in 7:
		h.box(Vector3((k - 3) * 0.17, 1.04, -2.32), Vector3(0.05, 0.14, 0.03))
	for sx: float in [-1.0, 1.0]:
		h.paint(0.85)
		h.cyl(Vector3(sx * 0.82, 1.04, -2.3), Vector3(sx * 0.82, 1.04, -2.34), 0.08, 12)
		h.lamp(LENS, 0.05)
		h.cyl(Vector3(sx * 0.82, 1.04, -2.34), Vector3(sx * 0.82, 1.04, -2.345), 0.06, 12)
		tail_light(h, Vector3(sx * 0.9, 1.15, 2.28))
		# fender flares over the wheels (half rings)
		h.rubber()
		for z: float in [-1.6, 1.6]:
			var arc := PackedVector2Array()
			for k in 9:
				var a := PI * k / 8.0
				arc.append(Vector2(z + cos(a) * 0.58, 0.45 + sin(a) * 0.58))
			for k in 9:
				var a := PI * (8 - k) / 8.0
				arc.append(Vector2(z + cos(a) * 0.52, 0.45 + sin(a) * 0.52))
			h.stack_x(arc, [[sx * 0.8, 0.0], [sx * 1.08, 0.0]])
		# mirrors on arms
		h.dark(0.12)
		h.box(Vector3(sx * 1.14, 1.42, -0.62), Vector3(0.18, 0.02, 0.02))
		h.bbox(Vector3(sx * 1.24, 1.5, -0.62), Vector3(0.04, 0.18, 0.12), 0.01)
		antenna(h, Vector3(sx * 0.95, 1.3, 2.15), 2.0)
		# door handles and seams
		h.dark(0.15)
		h.box(Vector3(sx * 1.055, 1.3, -0.05), Vector3(0.01, 0.03, 0.12))
		h.box(Vector3(sx * 1.055, 1.3, 0.7), Vector3(0.01, 0.03, 0.12))
		h.box(Vector3(sx * 1.052, 1.15, 0.27), Vector3(0.006, 0.36, 0.01))
	h.steel(0.2)
	h.bbox(Vector3(0, 0.82, -2.38), Vector3(2.0, 0.18, 0.14), 0.02)
	h.bbox(Vector3(0, 0.82, -2.46), Vector3(0.4, 0.14, 0.14), 0.02)
	for sx: float in [-0.65, 0.65]:
		h.box(Vector3(sx, 1.05, -2.44), Vector3(0.05, 0.32, 0.05))
	h.box(Vector3(0, 1.2, -2.44), Vector3(1.35, 0.05, 0.05))
	h.bbox(Vector3(0, 0.78, 2.28), Vector3(1.8, 0.14, 0.1), 0.02)
	var bones := wheel_set(root, d, h, 0.34, 0.25, 15)
	K.skinned_mesh(root, "Body", h.commit("jeep_body"), bones)
	# gunner's turret: ring, three-sided shield with a window, the .50 on a cradle
	var tpos: Vector3 = d["turret_pos"]
	var turret := K.node(root, "Turret", tpos)
	var t := MB.new()
	t.ground = tpos.y
	t.paint(0.9)
	t.cyl(Vector3(0, -0.02, 0), Vector3(0, 0.06, 0), 0.47, 18)
	t.cyl(Vector3(0, 0.06, -0.1), Vector3(0, 0.22, -0.1), 0.04, 8)
	# shield: a front plate with a notch for the gun and a bullet-proof window, angled wings at the sides
	t.paint()
	t.push_at(Vector3(0, 0.3, -0.46), Basis(Vector3.RIGHT, 0.1))
	t.bbox(Vector3(0, -0.05, 0), Vector3(0.78, 0.26, 0.025), 0.008)
	for sx: float in [-1.0, 1.0]:
		t.bbox(Vector3(sx * 0.26, 0.14, 0), Vector3(0.26, 0.16, 0.025), 0.008)
	t.use("glass")
	t.box(Vector3(-0.26, 0.15, -0.014), Vector3(0.18, 0.1, 0.006))
	t.use("paint")
	t.pop()
	t.paint()
	for sx: float in [-1.0, 1.0]:
		t.push_at(Vector3(sx * 0.5, 0.3, -0.36), Basis(Vector3.UP, -sx * 0.65))
		t.bbox(Vector3.ZERO, Vector3(0.26, 0.3, 0.025), 0.008)
		t.pop()
	K.mesh_node(turret, "TurretMesh", t.commit("jeep_turret"))
	var gpos: Vector3 = d["gun_pos"]
	var glen: float = d["gun_len"]
	var gun := K.node(turret, "Gun", gpos)
	var g := MB.new()
	g.ground = tpos.y + gpos.y
	g.dirt = 0.1
	mg(g, Vector3(0, 0, 0), glen, true)
	g.raw(Color(0.11, 0.11, 0.105), 0.5, 0.5)
	for sx: float in [-0.06, 0.06]:
		g.cyl(Vector3(sx, -0.02, 0.62), Vector3(sx, -0.02, 0.72), 0.015, 6)
	K.mesh_node(gun, "GunMesh", g.commit("jeep_gun"))
	return root
