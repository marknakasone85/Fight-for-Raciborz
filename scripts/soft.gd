extends RefCounted
## Boxes whose edges aren't knives (asked, 28 December 2026: "some of the other things still look kind of blocky"): a narrow slanting strip along every edge and a small one at every corner, so
## that crates, benches, shelves and stalls catch the light as sawn wood and dressed stone do. For the box() of landmarks, old_town, spotart, caches, lodges and rooms.
## o: the middle of its foot; a, b: half its width and half its depth; u: all of its height. The corners go round the way they do on top: -a-b, +a-b, +a+b, -a+b.
const BIG := 3.2                          # walls, floors and long beams stay as they are (their ends meet others)
static var many := 0                      # (tests: how many there are)
static var _order := PackedInt32Array()


## The corners of it, three to a triangle, or nothing if it's too thin or too big for that
## thin: thinner than that isn't worth it (whole towns and rooms are one mesh each, drawn from everywhere: they leave out the slats and the legs)
static func box(o: Vector3, a: Vector3, b: Vector3, u: Vector3, thin := 0.018) -> PackedVector3Array:
	var la := a.length() * 2.0
	var lb := b.length() * 2.0
	var lu := u.length()
	var least := minf(la, minf(lb, lu))
	if least < thin or maxf(la, maxf(lb, lu)) > BIG:
		return PackedVector3Array()
	many += 1
	var w := clampf(least * 0.13, 0.003, 0.020)
	if _order.is_empty():
		_make_order()
	var mid := o + u * 0.5
	var h := u * 0.5
	var ia := a * (1.0 - w * 2.0 / la)
	var ib := b * (1.0 - w * 2.0 / lb)
	var ih := h * (1.0 - w * 2.0 / lu)
	var p := PackedVector3Array()
	p.resize(24)
	for i in 8:
		var sa := 1.0 if i & 1 else -1.0
		var sb := 1.0 if i & 2 else -1.0
		var sh := 1.0 if i & 4 else -1.0
		p[i * 3] = mid + a * sa + ib * sb + ih * sh
		p[i * 3 + 1] = mid + ia * sa + b * sb + ih * sh
		p[i * 3 + 2] = mid + ia * sa + ib * sb + h * sh
	var out := PackedVector3Array()
	out.resize(_order.size())
	for i in _order.size():
		out[i] = p[_order[i]]
	return out


## Which corner after which, worked out once on a box of its own
static func _make_order() -> void:
	var at := func(k: int) -> Vector3:
		var i := k / 3
		var s := Vector3(1.0 if i & 1 else -1.0, 1.0 if i & 4 else -1.0, 1.0 if i & 2 else -1.0)
		var q := s * 0.8
		var ax: int = [0, 2, 1][k % 3]
		q[ax] = s[ax]
		return q
	var add := func(q: Array) -> void:
		var pts: Array = q.map(at)
		var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0])
		var c: Vector3 = pts.reduce(func(x: Vector3, y: Vector3) -> Vector3: return x + y, Vector3.ZERO)
		if n.dot(c) > 0.0:                                   # (as on the top: -a-b, +a-b, +a+b goes round the other way from the outside)
			q.reverse()
		for i in range(1, q.size() - 1):
			for k: int in [q[0], q[i], q[i + 1]]:
				_order.append(k)
	for ax in 3:                                            # six faces
		var bit: int = [1, 2, 4][ax]
		var o1: int = [2, 4, 1][ax]
		var o2: int = [4, 1, 2][ax]
		for s: int in [0, bit]:
			add.call([s * 3 + ax, (s | o1) * 3 + ax, (s | o1 | o2) * 3 + ax, (s | o2) * 3 + ax])
	for ax in 3:                                            # twelve edges: along the third way
		var bx := (ax + 1) % 3
		var along: int = [1, 2, 4][(ax + 2) % 3]
		var b1: int = [1, 2, 4][ax]
		var b2: int = [1, 2, 4][bx]
		for s: int in [0, b1, b2, b1 | b2]:
			add.call([s * 3 + ax, (s | along) * 3 + ax, (s | along) * 3 + bx, s * 3 + bx])
	for i in 8:                                             # eight corners
		add.call([i * 3, i * 3 + 1, i * 3 + 2])
