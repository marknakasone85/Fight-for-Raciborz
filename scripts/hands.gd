extends RefCounted
## Your own hands (asked, December 2026: "small details"): a palm, four fingers with their joints and nails, a thumb across them, a wrist and a sleeve with a cuff, instead of balls and a tube. arms.gd `_glove()` puts them on every
## weapon, doing.gd on every tool. Painted like people are (folk.gdshader), so there's skin and cloth to be seen from this near.

const Face := preload("res://scripts/face.gd")
static var _made := {}


## A fist round a handle that goes up along Y: the palm lies at +X, the fingers go round by the front (-Z; for s = -1, the other hand, by the back). thick: how thick the handle is
static func fist(s: float, skin: Color, thick := 0.017) -> Mesh:
	var key := "fist%d%s%.3f" % [int(s), skin.to_html(), thick]
	if _made.has(key):
		return _made[key]
	var F: GDScript = load("res://scripts/folk.gd")
	var st: SurfaceTool = F._new()
	var gloved := skin.a < 0.88 or skin.a > 0.95
	var on := func(deg: float, r: float, y: float) -> Vector3:
		var a := deg_to_rad(deg)
		return Vector3(cos(a) * r, y, -sin(a) * r * s)
	# the palm and the back of the hand
	var pr := thick + 0.0155
	for q: Array in [[-0.034, 0.0250], [-0.012, 0.0265], [0.012, 0.0265], [0.031, 0.0235]]:
		Face.tube(st, [on.call(-62.0, pr - 0.002, q[0] * 0.9 - 0.004), on.call(-30.0, pr, q[0] * 0.95), on.call(8.0, pr + 0.001, q[0]), on.call(42.0, pr - 0.001, q[0]), on.call(58.0, pr - 0.004, q[0])], [0.0125, 0.0165, 0.0165, 0.0140, 0.0105], skin, 10, 1.0, Vector3.UP)
	# fingers: over the knuckle, along the front, back under
	for i in 4:
		var y: float = [0.0320, 0.0110, -0.0105, -0.0305][i]
		var l: float = [0.95, 1.04, 1.0, 0.86][i]
		var fr: float = [0.0098, 0.0102, 0.0098, 0.0086][i] * (1.12 if gloved else 1.0)
		var r := thick + fr * 0.92
		Face.tube(st, [on.call(46.0, r + 0.0030, y), on.call(66.0, r + 0.0042, y + 0.0006), on.call(66.0 + 34.0 * l, r + 0.0005, y), on.call(66.0 + 62.0 * l, r + 0.0030, y - 0.0004), on.call(66.0 + 96.0 * l, r, y - 0.0008), on.call(66.0 + 120.0 * l, r + 0.0018, y - 0.0010), on.call(66.0 + 150.0 * l, r - 0.0004, y - 0.0012)],
			[fr * 1.10, fr * 1.20, fr * 0.98, fr * 1.07, fr * 0.92, fr * 0.96, fr * 0.80], skin, 10, 1.0, Vector3.UP)
		if not gloved:
			var n: Vector3 = on.call(66.0 + 147.0 * l, r + fr * 0.78, y - 0.0012)
			Face.ball(st, n, Vector3(0.0045, 0.0055, 0.0045), skin.lightened(0.22), 8, 5)
	# the thumb: from the heel of the hand, round the other way, over the first finger
	Face.tube(st, [on.call(-48.0, pr + 0.001, 0.006), on.call(-70.0, thick + 0.0165, 0.022), on.call(-100.0, thick + 0.0125, 0.037), on.call(-132.0, thick + 0.0110, 0.044), on.call(-160.0, thick + 0.0105, 0.045), on.call(-178.0, thick + 0.0095, 0.044)],
		[0.0150, 0.0150, 0.0122, 0.0118, 0.0106, 0.0088], skin, 10, 1.0, Vector3.UP)
	if not gloved:
		var tn: Vector3 = on.call(-172.0, thick + 0.0185, 0.047)
		Face.ball(st, tn, Vector3(0.0050, 0.0062, 0.0055), skin.lightened(0.20), 8, 5)
	else:                                                  # a strap round the wrist, a pad over the knuckles
		Face.tube(st, [on.call(40.0, pr + 0.0145, 0.036), on.call(40.0, pr + 0.0155, 0.0), on.call(40.0, pr + 0.0145, -0.034)], [0.0060, 0.0072, 0.0060], skin.darkened(0.45), 7, 1.0, Vector3.RIGHT)
	_made[key] = F._done(st)
	return _made[key]


## A forearm in its sleeve along Y: the elbow at -0.5, the wrist at +0.5, one long; put it between two places with `between()`
static func sleeve(cloth: Color, skin: Color) -> Mesh:
	var key := "sleeve%s%s" % [cloth.to_html(), skin.to_html()]
	if _made.has(key):
		return _made[key]
	var F: GDScript = load("res://scripts/folk.gd")
	var st: SurfaceTool = F._new()
	F._loft(st, F._smooth([F._y(-0.50, 0.066, 0.066, cloth), F._y(-0.30, 0.061, 0.063, cloth), F._y(-0.05, 0.054, 0.057, cloth), F._y(0.16, 0.047, 0.049, cloth), F._y(0.30, 0.043, 0.044, cloth), F._y(0.345, 0.041, 0.042, cloth)], 9, [[-0.12, 0.10, 0.030], [0.22, 0.08, 0.026]]), 22)
	var cuff := cloth.darkened(0.16)
	F._loft(st, F._smooth([F._y(0.285, 0.0455, 0.0465, cuff), F._y(0.300, 0.0475, 0.0485, cuff), F._y(0.365, 0.0455, 0.0465, cuff), F._y(0.378, 0.0410, 0.0420, cuff.darkened(0.3))], 3), 22, false)
	F._ball(st, Vector3(0.0455, 0.330, 0.012), Vector3(0.0035, 0.0075, 0.0060), cuff.darkened(0.5), 8)
	F._loft(st, F._smooth([F._y(0.34, 0.0300, 0.0250, skin), F._y(0.42, 0.0285, 0.0225, skin), F._y(0.50, 0.0290, 0.0215, skin), F._y(0.535, 0.0240, 0.0180, skin)], 3), 14)
	_made[key] = F._done(st)
	return _made[key]


## The same seen in a mirror (for the other hand at work): a new mesh, because a scale of -1 lights it from the inside
static func mirrored(m: Mesh, at: Transform3D) -> Mesh:
	var key := "mirror%d%s" % [m.get_instance_id(), at]
	if not _made.has(key):
		var a := m.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in v.size():
			var p := at * v[i]
			var q := at.basis * n[i]
			v[i] = Vector3(-p.x, p.y, p.z)
			n[i] = Vector3(-q.x, q.y, q.z)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i in range(0, ix.size() - 2, 3):
			var t := ix[i + 1]
			ix[i + 1] = ix[i + 2]
			ix[i + 2] = t
		a[Mesh.ARRAY_INDEX] = ix
		var o := ArrayMesh.new()
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		o.surface_set_material(0, m.surface_get_material(0))
		_made[key] = o
	return _made[key]


static func between(elbow: Vector3, wrist: Vector3) -> Transform3D:
	var y := wrist - elbow
	var x := y.cross(Vector3.BACK).normalized()
	return Transform3D(Basis(x, y, x.cross(y).normalized()), (elbow + wrist) * 0.5)


## What you're wearing: [the sleeve, the hand], by the level you're in
static func dressed(town: Node3D) -> Array:
	var F: GDScript = load("res://scripts/folk.gd")
	var skin: Color = F.SKIN
	var glove := Color(0.17, 0.165, 0.14)
	var year: int = town.year if town else 0
	var level: String = town.level_name if town else ""
	if level in ["fall", "allotment", "pocket", "teams"]:
		return [Color(0.31, 0.35, 0.22, F.A_CAMO), glove]
	match year:
		1241: return [Color(0.40, 0.30, 0.20), skin]
		1648, 1683: return [Color(0.46, 0.13, 0.12), skin]
		1794: return [Color(0.80, 0.77, 0.69), skin]
		1803: return [Color(0.13, 0.17, 0.38), skin]
		1920: return [Color(0.42, 0.52, 0.62), skin]
		1921, 1943, 1945: return [Color(0.38, 0.32, 0.25), skin]
		1981, 1983: return [Color(0.20, 0.25, 0.38), skin]
		2003: return [Color(0.33, 0.35, 0.26, F.A_CAMO), glove]
	return [Color(0.16, 0.22, 0.34, F.A_PLAID), skin]
