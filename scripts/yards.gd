extends "res://scripts/brickwork.gd"
## What lies between the houses today (asked, 31 December 2026: "more map work"): playgrounds, sports pitches, tennis courts, the stadium with its running track, pools, cemeteries, petrol stations, greenhouses,
## the graduation tower in Ostróg, monuments and wayside crosses, power lines. Where each one is, its outline and the monuments' names come from the government's topographic data (tools/new_houses.py puts
## them into data/<map>_2026.bin: "yards", "marks", "wires"); what stands on them is made up, except the playground in Park Roth (after photographs). /root/Town/Yards, from 2026 on.

const Folk := preload("res://scripts/folk.gd")
const TIMBER := Color(0.47, 0.29, 0.18)
const LOG := Color(0.58, 0.47, 0.34)
const STEEL := Color(0.66, 0.68, 0.70)
const PAINTS := [Color(0.80, 0.16, 0.13), Color(0.95, 0.74, 0.14), Color(0.13, 0.36, 0.70), Color(0.20, 0.55, 0.28)]
const SAYS := {"Eichendorff": "Joseph von Eichendorff\n1788–1857", "Moniuszki": "Stanisław Moniuszko\n1819–1872", "Gawliny": "Abp Józef Gawlina\n1892–1964", "Bożka": "Arka Bożek\n1899–1954", "Matki Polki": "Matka Polka",
	"Wyklętych": "Żołnierzom Wyklętym", "Powstańców": "Powstańcom Śląskim", "Zgody": "Pomnik Zgody"}

var _r := RandomNumberGenerator.new()
var _surf: SurfaceTool                                      # everything flat: painted ground
var _lines: SurfaceTool
var _took := {}                                             # how long each kind took to make (--clock)


## Yards where no tree of the map may stand, and no tuft of grass: painted into the ground's first picture (blue: bare earth) before the ground is built
static func mark(town_: Node3D) -> void:
	var pic: Image = town_._pics[0]
	var k: float = pic.get_width() / (2.0 * town_.half)
	for y: Dictionary in town_.fresh.get("yards", []):
		if y["k"] in ["graves", "roof", "glass", "fuel", "stadium"] or y["p"].size() < 3:
			continue
		var p := outline(y)
		var r := Rect2(p[0], Vector2.ZERO)
		for q in p:
			r = r.expand(q)
		for j in range(maxi(0, int((r.position.y + town_.half) * k)), mini(pic.get_height(), int((r.end.y + town_.half) * k) + 1)):
			for i in range(maxi(0, int((r.position.x + town_.half) * k)), mini(pic.get_width(), int((r.end.x + town_.half) * k) + 1)):
				if Geometry2D.is_point_in_polygon(Vector2((i + 0.5) / k - town_.half, (j + 0.5) / k - town_.half), p):
					var c := pic.get_pixel(i, j)
					c.b = maxf(c.b, 0.9)
					pic.set_pixel(i, j, c)


static func outline(y: Dictionary) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in y["p"]:
		p.append(Vector2(q[0], q[1]))
	return p


## Is this somebody's pitch or playground?
static func taken(town_: Node3D, x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for q: Array in _places(town_):
		if (q[0] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, q[1]):
			return true
	return false


static var _kept := []                                      # [whose, [box, outline]...]
static func _places(town_: Node3D) -> Array:
	if _kept.is_empty() or _kept[0] != town_.get_instance_id():
		var out := []
		for y: Dictionary in town_.fresh.get("yards", []):
			if y["k"] in ["graves", "roof", "stadium"] or y["p"].size() < 3:
				continue
			var p := outline(y)
			var r := Rect2(p[0], Vector2.ZERO)
			for q in p:
				r = r.expand(q)
			out.append([r, p])
		for m: Array in town_.fresh.get("marks", []):               # (and no tree right in front of a monument)
			var c := Vector2(m[2], m[3])
			var w := 7.0 if m[0] == "pumps" else 2.6
			out.append([Rect2(c - Vector2.ONE * w, Vector2.ONE * w * 2.0), PackedVector2Array([c + Vector2(-w, -w), c + Vector2(w, -w), c + Vector2(w, w), c + Vector2(-w, w)])])
		_kept = [town_.get_instance_id(), out]
	return _kept[1]


func build() -> void:
	_surf = _new()
	_lines = _new()
	for y: Dictionary in town.fresh.get("yards", []):
		var b: Array = y["b"]
		_r.seed = hash(Vector2(b[0], b[1]))
		var c := Vector2(b[0], b[1])
		var u := Vector2(b[2], b[3]).normalized()
		var v := Vector2(-u.y, u.x)
		var p := outline(y)
		begin()
		var t := Time.get_ticks_usec()
		match y["k"]:
			"play": _play(p, c, u, v, b[4], b[5])
			"pitch": _pitch(p, c, u, v, b[4], b[5])
			"tennis": _tennis(p, c, u, v, b[4], b[5])
			"pool": _pool(p)
			"stadium": pass
			"track": _track(p, c, u, v, b[4], b[5])
			"graves": _graves(p, c, u, v, b[4], b[5])
			"glass": _greenhouse(c, u, v, b[4], b[5])
			"roof": _shelter(c, u, v, b[4], b[5])
			"salt": _tower_of_salt(p, c)
		_took[y["k"]] = _took.get(y["k"], 0) + Time.get_ticks_usec() - t
		_end(220.0 if y["k"] in ["play", "graves"] else 420.0)
	if town.year == 0 and town.level_name == "" and town.walk_season() in ["summer", "autumn"]:
		_children()
	for m: Array in town.fresh.get("marks", []):
		var p := Vector2(m[2], m[3])
		if town.pixel(3, p.x, p.y).r > 0.3 or not town.height(p.x, p.y) > town.river:
			continue
		_r.seed = hash(p)
		begin()
		var t := Time.get_ticks_usec()
		match m[0]:
			"pumps": _pumps(p)
			"monument": _monument(p, str(m[1]))
			"cross": _cross(p)
			"pylon", "mast": _pylon(p, m[0] == "mast")
		_took[m[0]] = _took.get(m[0], 0) + Time.get_ticks_usec() - t
		_end(1400.0 if m[0] in ["pylon", "mast"] else 260.0)
	var t0 := Time.get_ticks_usec()
	begin()
	_wires()
	_end(1600.0)
	_took["wires"] = Time.get_ticks_usec() - t0
	t0 = Time.get_ticks_usec()
	for q: Array in [[_surf, 0.95], [_lines, 0.8]]:
		var st: SurfaceTool = q[0]
		var mesh := st.commit()
		if mesh.get_surface_count() == 0:
			continue
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = q[1]
		if st == _surf:
			m.albedo_texture = preload("res://scripts/fronts.gd")._coarse()          # (a little grain)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE * 0.35
		mesh.surface_set_material(0, m)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_flat.append(mi)
	season(town.season)
	_took["ground"] = Time.get_ticks_usec() - t0
	if Settings.has_arg("clock"):
		print("     yards, in thousandths: ", _took.keys().map(func(k: String) -> String: return "%s %d" % [k, _took[k] / 1000]))


## In winter the snow lies on the pitches too (what's painted on the ground isn't seen, and the ground's own snow is)
var _flat: Array[MeshInstance3D] = []
func season(s: String) -> void:
	for mi in _flat:
		mi.visible = s != "winter"


static func _new() -> SurfaceTool:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	t.set_smooth_group(-1)
	t.set_normal(Vector3.UP)
	return t


## What one place has been given: its meshes, seen only from near enough
func _end(far: float) -> void:
	var from := get_child_count()
	var t := Time.get_ticks_usec()
	commit()
	_took["commit"] = _took.get("commit", 0) + Time.get_ticks_usec() - t
	for i in range(from, get_child_count()):
		if get_child(i) is MeshInstance3D:
			(get_child(i) as MeshInstance3D).visibility_range_end = far


func _y(p: Vector2) -> float:
	return town.height(p.x, p.y)


# ------------------------------------------------------------------ ground
## Painted ground: follows the land (cut along the map's own squares)
func _ground(p: PackedVector2Array, col: Color, up := 0.055) -> void:
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p:
		r = r.expand(q)
	var s: float = town.cell
	for j in range(int(floor((r.position.y + town.half) / s)), int(floor((r.end.y + town.half) / s)) + 1):
		for i in range(int(floor((r.position.x + town.half) / s)), int(floor((r.end.x + town.half) / s)) + 1):
			var o := Vector2(i * s - town.half, j * s - town.half)
			for half_: PackedVector2Array in [PackedVector2Array([o, o + Vector2(s, 0), o + Vector2(0, s)]), PackedVector2Array([o + Vector2(s, 0), o + Vector2(s, s), o + Vector2(0, s)])]:
				if p.size() == 4 and Geometry2D.is_point_in_polygon(half_[0], p) and Geometry2D.is_point_in_polygon(half_[1], p) and Geometry2D.is_point_in_polygon(half_[2], p):          # (wholly inside: no need to cut)
					_surf.set_color(col)
					for q in half_:
						_surf.add_vertex(Vector3(q.x, _y(q) + up, q.y))
					continue
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(p, half_):
					var ix := Geometry2D.triangulate_polygon(piece)
					for k: int in ix:
						var q := piece[k]
						_surf.set_color(col)
						_surf.add_vertex(Vector3(q.x, _y(q) + up, q.y))


## A painted line
func _line(a: Vector2, b: Vector2, col := Color(0.93, 0.93, 0.92), wide := 0.05) -> void:
	var n := maxi(1, int(a.distance_to(b) / 1.5))
	var side := (b - a).normalized().orthogonal() * wide
	_lines.set_color(col)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var v := [p - side, q - side, q + side, p + side]
		for k: int in [0, 1, 2, 0, 2, 3]:
			var w: Vector2 = v[k]
			_lines.add_vertex(Vector3(w.x, _y(w) + 0.085, w.y))


func _ring(c: Vector2, r: float, from := 0.0, to := TAU, col := Color(0.93, 0.93, 0.92)) -> void:
	for i in 24:
		var a := lerpf(from, to, i / 24.0)
		var b := lerpf(from, to, (i + 1) / 24.0)
		_line(c + Vector2.from_angle(a) * r, c + Vector2.from_angle(b) * r, col)


func _rect(c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> PackedVector2Array:
	return PackedVector2Array([c - u * a - v * b, c + u * a - v * b, c + u * a + v * b, c - u * a + v * b])


func _box_lines(c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var p := _rect(c, u, v, a, b)
	for i in 4:
		_line(p[i], p[(i + 1) % 4])


## A net on posts, for balls: from a to b, so high. Solid (thin), so leave ways round it
func _net(a: Vector2, b: Vector2, tall: float, col := Color(0.12, 0.28, 0.18)) -> void:
	var n := maxi(1, int(a.distance_to(b) / 3.0))
	var d := (b - a) / n
	for i in n + 1:
		var p := a + d * i
		var o := Vector3(p.x, _y(p), p.y)
		bar("paint", o - Vector3.UP * 0.3, o + Vector3.UP * tall, 0.035, col)
		if i < n:
			var q := a + d * (i + 1)
			var e := Vector3(q.x, _y(q), q.y)
			for k in 7:
				var h := tall * (k + 0.15) / 6.3
				bar("soft", o + Vector3.UP * h, e + Vector3.UP * h, 0.008, col)
			for k in range(1, 6):
				var g := o.lerp(e, k / 6.0)
				bar("soft", g, g + Vector3.UP * tall, 0.007, col)
			frame(p, d.normalized(), d.normalized().orthogonal())
			slab("clear", 0.0, d.length(), -0.01, 0.01, _y(p) + 0.1, _y(p) + tall)


# ------------------------------------------------------------------ pitches
func _pitch(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var area := a * b * 4.0
	if area > 6000.0:                                        # (the big ones lie inside a running track)
		return
	if area > 1000.0:
		_football(c, u, v, a - 1.2, b - 1.0, area > 1700.0)
		_striped(p, c, u, v, a, b, Color(0.20, 0.38, 0.13), Color(0.25, 0.44, 0.16), 4.0)
	elif area > 330.0:                                       # for everything: football, basketball, volleyball
		var base: Color = [Color(0.56, 0.25, 0.17), Color(0.17, 0.40, 0.26), Color(0.20, 0.34, 0.52)][_r.randi() % 3]
		_ground(p, base)
		_box_lines(c, u, v, a - 1.0, b - 1.0)
		_line(c - v * (b - 1.0), c + v * (b - 1.0))
		_ring(c, 1.8)
		for s: float in [-1.0, 1.0]:
			_goal(c + u * s * (a - 0.7), u * s, v, 1.5, 2.0)
			_hoop(c + u * s * (a - 0.35), -u * s)
			_ring(c + u * s * (a - 1.0), minf(6.0, b - 1.5), (-u * s).angle() - PI / 2, (-u * s).angle() + PI / 2, Color(0.95, 0.80, 0.25))
			_net(c + u * s * (a + 0.8) - v * b * 0.9, c + u * s * (a + 0.8) + v * b * 0.9, 4.0)
	else:                                                    # a small one, asphalt and a hoop; some of them are for going round on wheels
		_ground(p, Color(0.34, 0.34, 0.35))
		_hoop(c + u * (a - 0.5), -u)
		_ring(c + u * (a - 1.0), minf(4.5, b - 0.6), (-u).angle() - PI / 2, (-u).angle() + PI / 2)


## Mown up and down: stripes across it, light and dark
func _striped(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float, x: Color, y: Color, wide: float) -> void:
	var n := int(ceil(a * 2.4 / wide))
	for i in n:
		var m := c + u * (i - n * 0.5 + 0.5) * wide
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(p, _rect(m, u, v, wide * 0.5, b * 1.3)):
			_ground(piece, x if i % 2 == 0 else y, 0.05)


func _football(c: Vector2, u: Vector2, v: Vector2, a: float, b: float, big: bool) -> void:
	_box_lines(c, u, v, a, b)
	_line(c - v * b, c + v * b)
	_ring(c, minf(9.15, b * 0.28))
	for s: float in [-1.0, 1.0]:
		var g := c + u * s * a
		var w := minf(20.0, b * 0.6)
		var d := minf(16.5, a * 0.24)
		for q: Array in [[g - v * w, g - v * w - u * s * d], [g + v * w, g + v * w - u * s * d], [g - v * w - u * s * d, g + v * w - u * s * d]]:
			_line(q[0], q[1])
		_goal(g, u * s, v, 3.66 if a > 40.0 else (2.5 if big else 1.5), 2.44 if a > 40.0 else 2.0)
		if a < 40.0:
			_net(g + u * s * 2.4 - v * b * 0.8, g + u * s * 2.4 + v * b * 0.8, 4.0)


func _goal(g: Vector2, out: Vector2, v: Vector2, half_: float, tall: float) -> void:
	var white := Color(0.92, 0.92, 0.92)
	var deep := out * tall * 0.55
	var y := _y(g)
	var at := func(q: Vector2, h: float) -> Vector3: return Vector3(q.x, y + h, q.y)
	for s: float in [-1.0, 1.0]:
		var post := g + v * half_ * s
		bar("paint", at.call(post, -0.2), at.call(post, tall), 0.05, white)
		bar("soft", at.call(post, tall), at.call(post + deep, 0.05), 0.02, white)
		bar("soft", at.call(post, 0.05), at.call(post + deep, 0.05), 0.02, white)
	bar("paint", at.call(g - v * half_, tall), at.call(g + v * half_, tall), 0.05, white)
	var n := int(half_ * 5.0)
	for i in n + 1:
		var q := g + v * lerpf(-half_, half_, float(i) / n)
		bar("soft", at.call(q, tall), at.call(q + deep, 0.05), 0.005, Color(0.85, 0.85, 0.85))
	for i in 8:
		var k := i / 7.0
		bar("soft", at.call(g - v * half_ + deep * k, lerpf(tall, 0.05, k)), at.call(g + v * half_ + deep * k, lerpf(tall, 0.05, k)), 0.005, Color(0.85, 0.85, 0.85))


func _hoop(p: Vector2, look: Vector2) -> void:
	var y := _y(p)
	var o := Vector3(p.x, y, p.y)
	var f := Vector3(look.x, 0, look.y)
	bar("paint", o - Vector3.UP * 0.3, o + Vector3.UP * 3.3, 0.07, Color(0.25, 0.27, 0.30))
	bar("soft", o + Vector3.UP * 3.3, o + f * 1.0 + Vector3.UP * 3.45, 0.05, Color(0.25, 0.27, 0.30))
	frame(p + look * 1.0, look.orthogonal(), look)
	slab("soft", -0.9, 0.9, -0.02, 0.02, y + 2.9, y + 3.95, Color(0.93, 0.93, 0.92))
	slab("soft", -0.3, 0.3, 0.02, 0.03, y + 3.1, y + 3.55, Color(0.80, 0.15, 0.12))
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var m := o + f * 1.27 + Vector3.UP * 3.05
		bar("soft", m + Vector3(cos(a), 0, sin(a)) * 0.23, m + Vector3(cos(b), 0, sin(b)) * 0.23, 0.012, Color(0.90, 0.35, 0.10))
		bar("soft", m + Vector3(cos(a), 0, sin(a)) * 0.23, m + Vector3(cos(b) * 0.13, -0.4, sin(b) * 0.13), 0.004, Color(0.9, 0.9, 0.9))


func _tennis(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	_ground(p, Color(0.60, 0.29, 0.18))
	var n := maxi(1, int(a * 2.0 / 36.0)) if a > 30.0 else 1          # (several side by side)
	for i in n:
		var m := c + u * ((i + 0.5) / n - 0.5) * a * 2.0
		var x := u if n == 1 else v
		var z := v if n == 1 else u
		if n > 1 and b < 11.0:
			x = u
			z = v
		_box_lines(m, x, z, 11.9, minf(5.5, b - 1.0))
		_box_lines(m, x, z, 6.4, minf(4.1, b - 2.0))
		_line(m - x * 6.4, m + x * 6.4)
		var net_a := m - z * 6.0
		var net_b := m + z * 6.0
		var ya := Vector3(net_a.x, _y(net_a), net_a.y)
		var yb := Vector3(net_b.x, _y(net_b), net_b.y)
		for q: Vector3 in [ya, yb]:
			bar("soft", q, q + Vector3.UP * 1.07, 0.04, Color(0.15, 0.25, 0.18))
		for k in 7:
			bar("soft", ya + Vector3.UP * (0.12 + k * 0.14), yb + Vector3.UP * (0.12 + k * 0.14), 0.012 if k == 6 else 0.005, Color(0.95, 0.95, 0.95) if k == 6 else Color(0.12, 0.13, 0.12))
		for k in 40:
			var q := ya.lerp(yb, k / 39.0)
			bar("soft", q + Vector3.UP * 0.1, q + Vector3.UP * 0.96, 0.004, Color(0.12, 0.13, 0.12))
	for s: float in [-1.0, 1.0]:
		_net(c + u * s * (a - 0.4) - v * (b - 1.5), c + u * s * (a - 0.4) + v * (b - 1.5), 3.2)


func _pool(p: PackedVector2Array) -> void:
	var m := Vector2.ZERO
	for q in p:
		m += q / p.size()
	var y := -INF
	for q in p:
		y = maxf(y, _y(q))
	_ground(p, Color(0.30, 0.62, 0.72), 0.04)
	var t: SurfaceTool = _s["clear"]
	for i in Geometry2D.triangulate_polygon(p):
		t.set_uv(Vector2.ZERO)
		t.add_vertex(Vector3(p[i].x, y + 0.16, p[i].y))
	for i in p.size():                                       # a white rim you can step over
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		frame(a, (b - a).normalized(), (m - a).normalized())
		slab("paint", -0.2, a.distance_to(b) + 0.2, -0.45, 0.05, y - 0.6, y + 0.24, Color(0.86, 0.88, 0.88))


## The running track, and the big pitch inside it
func _track(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var red := Color(0.58, 0.24, 0.17)
	if p.size() < 6:                                          # just a straight for sprinting
		var d := (p[p.size() - 1] - p[0]).normalized()
		var w := d.orthogonal() * 2.0
		_ground(PackedVector2Array([p[0] - w, p[p.size() - 1] - w, p[p.size() - 1] + w, p[0] + w]), red)
		for s: float in [-1.0, -0.33, 0.33, 1.0]:
			_line(p[0] + w * s, p[p.size() - 1] + w * s)
		return
	var lanes := 4.0 if b > 33.0 else 2.6
	var outer := Geometry2D.offset_polygon(p, lanes, Geometry2D.JOIN_ROUND)
	var inner := Geometry2D.offset_polygon(p, -lanes, Geometry2D.JOIN_ROUND)
	if outer.is_empty() or inner.is_empty():
		return
	for i in p.size():                                        # a piece for every side
		var x := p[i]
		var z := p[(i + 1) % p.size()]
		var o := (x - p[(i - 1 + p.size()) % p.size()]).normalized()
		var d := (z - x).normalized()
		var e := (p[(i + 2) % p.size()] - z).normalized()
		var w0 := (o + d).normalized().orthogonal() * lanes
		var w1 := (d + e).normalized().orthogonal() * lanes
		_ground(PackedVector2Array([x - w0, z - w1, z + w1, x + w0]), red)
		for k in 5:
			var s := lerpf(-1.0, 1.0, k / 4.0)
			_line(x + w0 * s, z + w1 * s, Color(0.93, 0.90, 0.88), 0.035)
	var in_: PackedVector2Array = inner[0]
	_striped(in_, c, u, v, a, b, Color(0.17, 0.36, 0.11), Color(0.23, 0.43, 0.14), 6.0)
	_football(c, u, v, minf(52.5, a * 0.60), minf(34.0, b - lanes - 7.0), true)
	if b > 34.0:                                              # two rows of benches and the masts with the lamps
		for s: float in [-1.0, 1.0]:
			for row in 3:
				var q := c + v * s * (b + 8.0 + row * 0.9)
				if town.pixel(3, q.x, q.y).r > 0.02:
					continue
				for k in 12:
					var m := q + u * (k - 5.5) * 4.0
					if town.pixel(3, m.x, m.y).r > 0.02:
						continue
					frame(m, u, v * s)
					slab("paint", -1.9, 1.9, 0.0, 0.32, _y(m) - 0.3, _y(m) + 0.40 + row * 0.34, Color(0.62, 0.62, 0.61))
					slab("soft", -1.9, 1.9, -0.02, 0.34, _y(m) + 0.40 + row * 0.34, _y(m) + 0.45 + row * 0.34, PAINTS[(k + row) % 4])
			for k: float in [-0.8, 0.8]:
				var m := c + v * s * (b + 7.0) + u * a * k
				var o3 := Vector3(m.x, _y(m), m.y)
				bar("paint", o3 - Vector3.UP * 0.4, o3 + Vector3.UP * 19.0, 0.16, Color(0.62, 0.64, 0.66))
				frame(m, u, -v * s)
				slab("soft", -1.6, 1.6, -0.1, 0.12, o3.y + 18.4, o3.y + 19.7, Color(0.80, 0.81, 0.82))


# ------------------------------------------------------------------ playgrounds
func _play(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var roth: bool = town.map == "centre" and c.distance_to(Vector2(-253, 672)) < 12.0
	var sand := Color(0.60, 0.51, 0.36)
	_ground(p, sand if roth or _r.randf() < 0.55 else ([Color(0.52, 0.24, 0.17), Color(0.22, 0.44, 0.28)][_r.randi() % 2]))
	if roth:
		_roth(p, c, u, v, a, b)
		return
	var things := ["tower", "swing", "seesaw", "spring", "sandpit", "climb", "bench", "spring", "swing", "roundabout", "bench"]
	var at := _r.randi() % 3
	var step := 6.6
	var nu := maxi(1, int(a * 2.0 / step))
	var nv := maxi(1, int(b * 2.0 / step))
	var made := 0
	for i in nu:
		for j in nv:
			var q := c + u * ((i + 0.5) / nu - 0.5) * a * 2.0 + v * ((j + 0.5) / nv - 0.5) * b * 2.0
			if made > 14 or not _well_inside(p, q, 2.3):
				continue
			_thing(things[(made + at) % things.size()] if made > 0 else "tower", q, u if (i + j) % 2 == 0 else v)
			made += 1


func _well_inside(p: PackedVector2Array, q: Vector2, more: float) -> bool:
	if not Geometry2D.is_point_in_polygon(q, p) or town.pixel(3, q.x, q.y).r > 0.02:
		return false
	for i in p.size():
		if Geometry2D.get_closest_point_to_segment(q, p[i], p[(i + 1) % p.size()]).distance_to(q) < more:
			return false
	return true


func _thing(what: String, q: Vector2, u: Vector2) -> void:
	var y := _y(q)
	var o := Vector3(q.x, y, q.y)
	var f := Vector3(u.x, 0, u.y)
	var w := Vector3(-u.y, 0, u.x)
	var c0: Color = PAINTS[_r.randi() % 4]
	var c1: Color = PAINTS[_r.randi() % 4]
	frame(q, u, Vector2(-u.y, u.x))
	match what:
		"swing":
			for s: float in [-1.9, 1.9]:
				for k: float in [-0.9, 0.9]:
					bar("paint", o + f * s + w * k - Vector3.UP * 0.2, o + f * s + Vector3.UP * 2.35, 0.05, c0)
			bar("paint", o - f * 2.0 + Vector3.UP * 2.35, o + f * 2.0 + Vector3.UP * 2.35, 0.055, c0)
			for s: float in [-0.85, 0.85]:
				for k: float in [-0.22, 0.22]:
					bar("soft", o + f * (s + k) + Vector3.UP * 2.3, o + f * (s + k) + Vector3.UP * 0.50, 0.010, STEEL)
				slab("soft", s - 0.26, s + 0.26, -0.10, 0.10, y + 0.46, y + 0.50, Color(0.10, 0.10, 0.11))
		"seesaw":
			bar("paint", o, o + Vector3.UP * 0.5, 0.09, c1)
			bar("soft", o - f * 1.7 + Vector3.UP * 0.22, o + f * 1.7 + Vector3.UP * 0.85, 0.06, c0)
			for s: float in [-1.45, 1.45]:
				var h := 0.535 + s * 0.185
				slab("soft", s - 0.18, s + 0.18, -0.14, 0.14, y + h + 0.05, y + h + 0.09, Color(0.12, 0.12, 0.13))
				bar("soft", o + f * s * 0.78 - w * 0.2 + Vector3.UP * (h + 0.30), o + f * s * 0.78 + w * 0.2 + Vector3.UP * (h + 0.30), 0.016, STEEL)
		"spring":
			for k in 9:
				var a0 := k * 1.4
				var a1 := (k + 1) * 1.4
				bar("soft", o + Vector3(cos(a0) * 0.09, 0.03 + k * 0.04, sin(a0) * 0.09), o + Vector3(cos(a1) * 0.09, 0.07 + k * 0.04, sin(a1) * 0.09), 0.013, STEEL)
			slab("soft", -0.42, 0.30, -0.10, 0.10, y + 0.42, y + 0.68, c0)
			slab("soft", 0.24, 0.50, -0.08, 0.08, y + 0.55, y + 0.98, c0)
			bar("soft", o + f * 0.26 - w * 0.25 + Vector3.UP * 0.82, o + f * 0.26 + w * 0.25 + Vector3.UP * 0.82, 0.018, c1)
		"sandpit":
			for i in 6:
				var a0 := TAU * i / 6.0
				var a1 := TAU * (i + 1) / 6.0
				bar("soft", o + Vector3(cos(a0) * 1.7, 0.12, sin(a0) * 1.7), o + Vector3(cos(a1) * 1.7, 0.12, sin(a1) * 1.7), 0.13, LOG)
			_ground(_circle(q, 1.6, 6), Color(0.68, 0.58, 0.40), 0.10)
		"climb":                                              # a dome of bars
			var top := o + Vector3.UP * 1.75
			for i in 8:
				var a0 := TAU * i / 8.0
				var a1 := TAU * (i + 1) / 8.0
				var low := o + Vector3(cos(a0) * 1.65, 0.0, sin(a0) * 1.65)
				var low1 := o + Vector3(cos(a1) * 1.65, 0.0, sin(a1) * 1.65)
				var mid := o + Vector3(cos(a0) * 1.20, 1.10, sin(a0) * 1.20)
				var mid1 := o + Vector3(cos(a1) * 1.20, 1.10, sin(a1) * 1.20)
				for e: Array in [[low, mid], [mid, top], [mid, mid1], [low, mid1], [low1, mid]]:
					bar("soft", e[0], e[1], 0.022, c0 if i % 2 == 0 else c1)
			bar("paint", o, o + Vector3.UP * 1.6, 0.05, STEEL)
		"roundabout":
			for i in 12:
				var a0 := TAU * i / 12.0
				var a1 := TAU * (i + 1) / 12.0
				for v3: Vector3 in [Vector3.ZERO, Vector3(cos(a0), 0, sin(a0)) * 0.95, Vector3(cos(a1), 0, sin(a1)) * 0.95]:
					_s["paint"].set_color(c0)
					_s["paint"].add_vertex(o + v3 + Vector3.UP * 0.22)
				if i % 3 == 0:
					bar("soft", o + Vector3(cos(a0), 0, sin(a0)) * 0.85 + Vector3.UP * 0.22, o + Vector3(cos(a0), 0, sin(a0)) * 0.30 + Vector3.UP * 0.95, 0.022, c1)
			bar("paint", o, o + Vector3.UP * 0.95, 0.05, c1)
		"bench":
			_bench(q, u)
		"tower":
			_slide_tower(q, u, c0, c1)


## Children and somebody who's with them, on Park Roth's playground and the two nearest the Rynek
func _children() -> void:
	for want: Vector2 in ([Vector2(-253, 672), Vector2(59, 27), Vector2(-38, -160)] if town.map == "centre" else []):
		for y: Dictionary in town.fresh["yards"]:
			var c := Vector2(y["b"][0], y["b"][1])
			if y["k"] != "play" or c.distance_to(want) > 25.0:
				continue
			_r.seed = hash(want)
			for i in 7:
				var q := c + Vector2.from_angle(_r.randf() * TAU) * _r.randf_range(1.5, minf(y["b"][4], y["b"][5]) - 1.5)
				if not _well_inside(outline(y), q, 1.0):
					continue
				var f := Folk.new()
				f.setup("today" if _r.randf() < 0.5 else "today_w", _r.randi() % 900)
				f.position = Vector3(q.x, _y(q), q.y)
				f.rotation.y = _r.randf() * TAU
				if i < 5:
					f.scale = Vector3.ONE * _r.randf_range(0.56, 0.70)
					f.state = ["cheer", "", "talk"][i % 3]
				else:
					f.state = "talk"
				add_child(f)
			break


static func _circle(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		p.append(c + Vector2.from_angle(TAU * i / n) * r)
	return p


func _bench(q: Vector2, u: Vector2) -> void:
	var y := _y(q)
	frame(q, u, Vector2(-u.y, u.x))
	for k in 3:
		slab("paint" if k == 1 else "soft", -0.85, 0.85, -0.22 + k * 0.15, -0.10 + k * 0.15, y + 0.42, y + 0.46, TIMBER)
	for k in 2:
		slab("soft", -0.85, 0.85, 0.25 + k * 0.03, 0.28 + k * 0.03, y + 0.58 + k * 0.18, y + 0.71 + k * 0.18, TIMBER)
	for s: float in [-0.65, 0.65]:
		slab("soft", s - 0.03, s + 0.03, -0.2, 0.28, y - 0.1, y + 0.42, Color(0.15, 0.15, 0.16))


## A platform on four posts under a little roof, with steps on one side and a slide on the other
func _slide_tower(q: Vector2, u: Vector2, c0: Color, c1: Color, timber := false) -> void:
	var y := _y(q)
	var o := Vector3(q.x, y, q.y)
	var f := Vector3(u.x, 0, u.y)
	var w := Vector3(-u.y, 0, u.x)
	frame(q, u, Vector2(-u.y, u.x))
	var post := TIMBER if timber else c0
	for a: float in [-0.7, 0.7]:
		for b: float in [-0.7, 0.7]:
			bar("paint", o + f * a + w * b - Vector3.UP * 0.3, o + f * a + w * b + Vector3.UP * 2.85, 0.065, post)
	slab("paint", -0.75, 0.75, -0.75, 0.75, y + 1.32, y + 1.40, TIMBER)
	for s: float in [-0.72, 0.72]:
		slab("paint", -0.7, 0.7, s - 0.03, s + 0.03, y + 1.45, y + 2.05, TIMBER if timber else c1)
	var t: SurfaceTool = _s["soft"]                          # the roof
	for e: Array in [[f, w], [w, -f], [-f, -w], [-w, f]]:
		t.set_color(Color(0.50, 0.20, 0.14) if timber else c1.darkened(0.15))
		for v3: Vector3 in [o + (e[0] + e[1]) * 0.95 + Vector3.UP * 2.75, o + (e[0] - e[1]) * 0.95 + Vector3.UP * 2.75, o + Vector3.UP * 3.65]:
			t.add_vertex(v3)
	for k in 5:                                              # steps (low enough to walk up)
		slab("paint", -0.95 - (4 - k) * 0.30, -0.65 - (4 - k) * 0.30, -0.45, 0.45, y - 0.2, y + 0.27 * (k + 1), LOG if timber else c0.lightened(0.2))
	for k in 6:                                              # the slide
		var a := k / 6.0
		var b := (k + 1) / 6.0
		var ya := 1.38 * (1.0 - a) * (1.0 - a * 0.25) + 0.16 * a
		var yb := 1.38 * (1.0 - b) * (1.0 - b * 0.25) + 0.16 * b
		var pa := o + f * (0.75 + a * 2.7)
		var pb := o + f * (0.75 + b * 2.7)
		var sl: SurfaceTool = _s["paint"]
		sl.set_color(STEEL)
		sl.set_uv(Vector2.ZERO)
		town._quad(sl, pa - w * 0.28 + Vector3.UP * ya, pb - w * 0.28 + Vector3.UP * yb, pb + w * 0.28 + Vector3.UP * yb, pa + w * 0.28 + Vector3.UP * ya)
		for s: float in [-0.30, 0.30]:
			bar("soft", pa + w * s + Vector3.UP * (ya + 0.12), pb + w * s + Vector3.UP * (yb + 0.12), 0.035, c1 if not timber else STEEL)


## Park Roth: sand, islands ringed with short logs, brown timber towers with a hanging bridge between them, a steel slide, a seesaw, half-buried tyres, a dark green fence, benches under big trees
func _roth(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var green := Color(0.07, 0.20, 0.13)
	for i in p.size():                                       # the fence, with a wide gap in the middle of every side but the long ones
		var x := p[i]
		var z := p[(i + 1) % p.size()]
		var l := x.distance_to(z)
		var d := (z - x) / l
		var s := 0.0
		while s < l - 0.1:
			var e := minf(s + 2.0, l)
			if absf((s + e) * 0.5 - l * 0.5) > 2.6:
				var g := x + d * s
				var h := x + d * e
				var o := Vector3(g.x, _y(g), g.y)
				var q := Vector3(h.x, _y(h), h.y)
				bar("paint", o - Vector3.UP * 0.2, o + Vector3.UP * 1.15, 0.03, green)
				for k in 5:
					bar("soft", o + Vector3.UP * (0.12 + k * 0.25), q + Vector3.UP * (0.12 + k * 0.25), 0.010, green)
				for k in range(1, 12):
					var m := o.lerp(q, k / 12.0)
					bar("soft", m + Vector3.UP * 0.1, m + Vector3.UP * 1.12, 0.006, green)
				frame(g, d, d.orthogonal())
				slab("clear", 0.0, g.distance_to(h), -0.01, 0.01, o.y, o.y + 1.1)
			s = e
	_slide_tower(c - u * 6.5 + v * 1.5, -u, TIMBER, TIMBER, true)
	var t1 := c - u * 6.5 + v * 1.5
	var t2 := c - u * 6.5 - v * 4.0
	_slide_tower(t2, -u, TIMBER, TIMBER, true)
	var y := maxf(_y(t1), _y(t2)) + 1.36                      # the hanging bridge
	for k in 14:
		var s := k / 13.0
		var m := (t1 - v * 0.75).lerp(t2 + v * 0.75, s)
		var sag := -0.22 * sin(s * PI)
		frame(m, u, v)
		slab("paint", -0.40, 0.40, -0.12, 0.12, y + sag - 0.04, y + sag, LOG)
		if k < 13:
			var n := (t1 - v * 0.75).lerp(t2 + v * 0.75, (k + 1) / 13.0)
			var sag1 := -0.22 * sin((k + 1) / 13.0 * PI)
			for e: float in [-0.45, 0.45]:
				bar("soft", Vector3(m.x + u.x * e, y + sag + 0.75, m.y + u.y * e), Vector3(n.x + u.x * e, y + sag1 + 0.75, n.y + u.y * e), 0.018, Color(0.75, 0.68, 0.52))
				bar("soft", Vector3(m.x + u.x * e, y + sag, m.y + u.y * e), Vector3(m.x + u.x * e, y + sag + 0.75, m.y + u.y * e), 0.010, Color(0.75, 0.68, 0.52))
	_thing("seesaw", c + u * 3.0 + v * 4.5, u)
	_thing("swing", c + u * 5.5 - v * 5.0, u)
	_thing("sandpit", c + u * 10.0 + v * 1.0, u)
	for q: Array in [[c + u * 1.5 - v * 0.5, 2.3], [c + u * 9.5 + v * 5.5, 1.7]]:          # islands of grass behind a ring of logs
		var n := int(float(q[1]) * TAU / 0.24)
		_ground(_circle(q[0], float(q[1]), 18), Color(0.20, 0.32, 0.12), 0.16)
		for i in n:
			var g: Vector2 = q[0] + Vector2.from_angle(TAU * i / n) * float(q[1])
			var o := Vector3(g.x, _y(g), g.y)
			bar("soft", o - Vector3.UP * 0.1, o + Vector3.UP * (0.26 + 0.07 * float((i * 5) % 3)), 0.11, LOG)
	for i in 5:                                              # tyres, half in the sand
		var g := c - u * (0.5 - i * 0.9) + v * 7.4
		var o := Vector3(g.x, _y(g), g.y)
		for k in 8:
			var a0 := PI * k / 8.0
			var a1 := PI * (k + 1) / 8.0
			bar("soft", o + Vector3(v.x, 0, v.y) * cos(a0) * 0.34 + Vector3.UP * sin(a0) * 0.34, o + Vector3(v.x, 0, v.y) * cos(a1) * 0.34 + Vector3.UP * sin(a1) * 0.34, 0.10, Color(0.09, 0.09, 0.10))
	for q: Vector2 in [c + u * 12.5 - v * 6.0, c - u * 12.5 + v * 7.0, c + u * 2.0 - v * 8.2]:
		if _well_inside(p, q, 0.6):
			_bench(q, u)


# ------------------------------------------------------------------ cemeteries
func _graves(p: PackedVector2Array, c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var slabs: Array[Transform3D] = []
	var stones: Array[Transform3D] = []
	var crosses: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	var cols := PackedColorArray()
	var cols2 := PackedColorArray()
	var x := -a + 2.0
	var row := 0
	while x < a - 2.0:
		var z := -b + 2.0
		var k := 0
		while z < b - 2.0:
			var q := c + u * x + v * z
			if k % 14 < 12 and row % 9 < 8 and _r.randf() < 0.93 and _well_inside(p, q, 1.6) and town.paint(0, 0, q.x, q.y) < 0.3 and town.paint(0, 2, q.x, q.y) < 0.4 and town.paint(1, 0, q.x, q.y) < 0.4:
				var basis := Basis(Vector3.UP, atan2(-u.y, u.x) + _r.randf_range(-0.02, 0.02))
				var o := Vector3(q.x, _y(q), q.y)
				var g := _r.randf()
				var col := Color(0.16, 0.16, 0.17).lerp(Color(0.62, 0.60, 0.57), g * g)
				if _r.randf() < 0.18:
					col = Color(0.30, 0.15, 0.13)
				slabs.append(Transform3D(basis, o))
				cols.append(col.srgb_to_linear())
				if _r.randf() < 0.62:
					stones.append(Transform3D(basis.scaled(Vector3(1, _r.randf_range(0.8, 1.2), _r.randf_range(0.7, 1.05))), o))
					cols2.append(col.lightened(0.05).srgb_to_linear())
				else:
					crosses.append(Transform3D(basis, o))
				if _r.randf() < 0.5:
					lights.append(Transform3D(Basis(), o + basis * Vector3(_r.randf_range(-0.2, 0.7), 0.30, _r.randf_range(-0.3, 0.3))))
			z += 1.55
			k += 1
		x += 2.75
		row += 1
	var made := func(boxes: Array, col: Color, tint_: bool, glow := 0.0) -> Mesh:
		var st := _new()
		for q: Array in boxes:
			var m := BoxMesh.new()
			m.size = q[1]
			st.append_from(m, 0, Transform3D(Basis(), q[0]))
		var mat: StandardMaterial3D = town._paintbox(col, 0.35 if tint_ else 0.6)
		mat.vertex_color_use_as_albedo = tint_
		if glow > 0.0:
			mat.emission_enabled = true
			mat.emission = col
			mat.emission_energy_multiplier = glow
		var out := st.commit()
		out.surface_set_material(0, mat)
		return out
	if slabs.is_empty():
		return
	town._many(made.call([[Vector3(0, 0.10, 0), Vector3(1.95, 0.34, 0.95)], [Vector3(0.02, 0.30, 0), Vector3(1.70, 0.06, 0.78)]], Color.WHITE, true), slabs, 120.0, 190.0, cols)
	town._many(made.call([[Vector3(-0.90, 0.62, 0), Vector3(0.13, 0.95, 0.80)]], Color.WHITE, true), stones, 120.0, 230.0, cols2)
	if not crosses.is_empty():
		town._many(made.call([[Vector3(-0.90, 0.75, 0), Vector3(0.09, 1.30, 0.10)], [Vector3(-0.90, 1.05, 0), Vector3(0.09, 0.10, 0.56)]], Color(0.30, 0.28, 0.27), false), crosses, 120.0, 230.0)
	if not lights.is_empty():
		town._many(made.call([[Vector3(0, 0.09, 0), Vector3(0.10, 0.20, 0.10)]], Color(0.75, 0.10, 0.07), false, 0.9), lights, 120.0, 90.0)
	var o := Vector3(c.x, _y(c), c.y)                          # a tall cross in the middle
	if town.pixel(3, c.x, c.y).r < 0.02:
		bar("paint", o - Vector3.UP * 0.4, o + Vector3.UP * 5.2, 0.13, TIMBER.darkened(0.3))
		var side := Vector3(v.x, 0, v.y)
		bar("paint", o - side * 1.15 + Vector3.UP * 4.0, o + side * 1.15 + Vector3.UP * 4.0, 0.11, TIMBER.darkened(0.3))


# ------------------------------------------------------------------ petrol, glass, salt
func _pumps(p: Vector2) -> void:
	var u := Vector2.RIGHT
	var best := INF
	for y: Dictionary in town.fresh["yards"]:
		if y["k"] == "fuel" and p.distance_to(Vector2(y["b"][0], y["b"][1])) < best:
			best = p.distance_to(Vector2(y["b"][0], y["b"][1]))
			u = Vector2(y["b"][2], y["b"][3]).normalized()
	var v := Vector2(-u.y, u.x)
	for q in _rect(p, u, v, 6.0, 3.6):                           # (not through a house)
		if town.pixel(3, q.x, q.y).r > 0.02:
			var w := u
			u = v
			v = w
			break
	var y := _y(p)
	_ground(_rect(p, u, v, 11.0, 8.5), Color(0.40, 0.40, 0.39))
	frame(p, u, v)
	var red := Color(0.78, 0.12, 0.10)
	slab("paint", -7.0, 7.0, -4.2, 4.2, y + 4.7, y + 5.5, Color(0.93, 0.93, 0.92))
	slab("soft", -7.03, 7.03, -4.23, 4.23, y + 4.95, y + 5.25, red)
	slab("glow", -4.0, -2.6, -1.0, 1.0, y + 4.66, y + 4.71)
	slab("glow", 2.6, 4.0, -1.0, 1.0, y + 4.66, y + 4.71)
	for s: float in [-3.3, 3.3]:
		slab("paint", s - 1.9, s + 1.9, -0.55, 0.55, y - 0.3, y + 0.16, Color(0.74, 0.74, 0.72))
		for k: float in [-1.6, 1.6]:
			slab("paint", s + k - 0.12, s + k + 0.12, -0.12, 0.12, y + 0.16, y + 4.7, Color(0.86, 0.86, 0.86))
		slab("paint", s - 0.45, s + 0.45, -0.27, 0.27, y + 0.16, y + 1.75, Color(0.92, 0.92, 0.91))
		slab("soft", s - 0.46, s + 0.46, -0.28, 0.28, y + 1.50, y + 1.76, red)
		for e: float in [-0.285, 0.285]:
			slab("glow", s - 0.25, s + 0.25, minf(e, e * 0.98), maxf(e, e * 0.98), y + 1.15, y + 1.40)
			for k in 3:
				bar("soft", p3(s - 0.25 + k * 0.25, e, y + 0.95), p3(s - 0.25 + k * 0.25, e * 1.5, y + 0.45), 0.018, [Color(0.1, 0.1, 0.1), Color(0.12, 0.42, 0.20), Color(0.1, 0.1, 0.1)][k])
	var m := p + u * 9.5 + v * 5.0                              # the prices
	if town.pixel(3, m.x, m.y).r < 0.02:
		frame(m, u, v)
		var g := _y(m)
		slab("paint", -0.8, 0.8, -0.12, 0.12, g - 0.3, g + 4.6, Color(0.93, 0.93, 0.92))
		slab("soft", -0.81, 0.81, -0.13, 0.13, g + 3.7, g + 4.6, red)
		for e: float in [-1.0, 1.0]:
			_write("PALIWA", m, v * e, 0.15, g + 4.15, 0.36, Color(1, 1, 1))
			_write("95  6,29\n98  6,99\nON  6,49", m, v * e, 0.15, g + 2.75, 0.30, Color(0.12, 0.13, 0.15))


func _write(text: String, p: Vector2, look: Vector2, out: float, y: float, tall: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = tall / 47.0
	l.modulate = col
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = Vector3(p.x + look.x * out, y, p.y + look.y * out)
	l.rotation.y = atan2(look.x, look.y)
	l.visibility_range_end = 60.0
	add_child(l)


func _greenhouse(c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	var y := _y(c)
	frame(c, u, v)
	var white := Color(0.88, 0.89, 0.88)
	slab("paint", -a, a, -b, b, y - 0.6, y + 0.35, Color(0.62, 0.61, 0.58))
	slab("clear", -a, a, -b, b, y + 0.35, y + 2.3)
	var t: SurfaceTool = _s["clear"]
	for s: float in [-1.0, 1.0]:
		town._quad(t, p3(-a, b * s, y + 2.3), p3(a, b * s, y + 2.3), p3(a, 0, y + 2.3 + b * 0.5), p3(-a, 0, y + 2.3 + b * 0.5))
	var n := maxi(2, int(a))
	for i in n + 1:
		var s := lerpf(-a, a, float(i) / n)
		for e: float in [-1.0, 1.0]:
			bar("soft", p3(s, b * e, y + 0.35), p3(s, b * e, y + 2.3), 0.025, white)
			bar("soft", p3(s, b * e, y + 2.3), p3(s, 0, y + 2.3 + b * 0.5), 0.022, white)
	bar("soft", p3(-a, 0, y + 2.3 + b * 0.5), p3(a, 0, y + 2.3 + b * 0.5), 0.035, white)
	for k in int(b):                                            # something green in rows
		slab("soft", -a + 0.5, a - 0.5, -b + 0.7 + k * 2.0, -b + 1.5 + k * 2.0, y + 0.35, y + 0.95, Color(0.14, 0.34, 0.12))


## A roof on posts: the bus station's, the market's
func _shelter(c: Vector2, u: Vector2, v: Vector2, a: float, b: float) -> void:
	frame(c, u, v)
	var y := _y(c)
	var b1 := minf(b, 5.0)
	slab("paint", -a, a, -b1, b1, y + 3.6, y + 3.85, Color(0.80, 0.81, 0.82))
	slab("soft", -a - 0.05, a + 0.05, -b1 - 0.05, b1 + 0.05, y + 3.62, y + 3.78, Color(0.20, 0.36, 0.58))
	var n := maxi(2, int(a / 3.0))
	for i in n + 1:
		var q := c + u * lerpf(-a + 0.6, a - 0.6, float(i) / n)
		if town.pixel(3, q.x, q.y).r < 0.02:
			var o := Vector3(q.x, _y(q), q.y)
			bar("paint", o - Vector3.UP * 0.3, Vector3(q.x, y + 3.65, q.y), 0.09, Color(0.45, 0.47, 0.50))


## The graduation tower: walls of blackthorn in a ring of timber, brine trickling down them. You can walk in
func _tower_of_salt(p: PackedVector2Array, c: Vector2) -> void:
	var y := -INF
	for q in p:
		y = maxf(y, _y(q))
	_ground(p, Color(0.62, 0.60, 0.55))
	var n := p.size()
	for i in n:
		if i % 10 == 4:                                         # (three ways in)
			continue
		var a := c + (p[i] - c) * 0.80
		var b := c + (p[(i + 1) % n] - c) * 0.80
		var l := a.distance_to(b)
		frame(a, (b - a) / l, (c - a).normalized())
		slab("paint", 0.0, l, 0.0, 0.9, y - 0.5, y + 0.35, Color(0.55, 0.53, 0.49))
		slab("paint", 0.05, l - 0.05, 0.12, 0.78, y + 0.35, y + 4.2, Color(0.36, 0.29, 0.23))
		for k in int(l * 34.0):                                  # twigs
			var s := _r.randf() * l
			var h := _r.randf_range(0.4, 4.1)
			var d := 0.10 if k % 2 == 0 else 0.80
			bar("soft", p3(s, d, y + h), p3(s + _r.randf_range(-0.25, 0.25), d + (-0.06 if d < 0.5 else 0.06), y + h + _r.randf_range(-0.12, 0.10)), 0.010, Color(0.50, 0.41, 0.32).darkened(_r.randf() * 0.5))
		bar("paint", p3(0.0, 0.45, y), p3(0.0, 0.45, y + 4.9), 0.10, TIMBER)
		slab("paint", -0.1, l + 0.1, -0.15, 1.05, y + 4.2, y + 4.38, TIMBER)
	for i in 5:
		var q := c + Vector2.from_angle(TAU * i / 5.0) * 4.0
		_bench(q, Vector2.from_angle(TAU * i / 5.0 + PI / 2))


# ------------------------------------------------------------------ monuments, crosses, pylons
func _figure(kind: String, n: int, at: Vector3, look: float, tall: float, mat: Material) -> void:
	var f := Folk.new()
	f.setup(kind, n)
	add_child(f)
	f.position = at
	f.rotation.y = look
	f.scale = Vector3.ONE * tall / 1.8
	f._process(0.4)
	f._process(0.4)
	f.set_process(false)
	for mi: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = mat
		mi.visibility_range_end = 260.0
		mi.layers = 1


func _monument(p: Vector2, called: String) -> void:
	if called.contains("Maryjna"):                             # (column.gd)
		return
	var says := ""
	for k: String in SAYS:
		if called.contains(k):
			says = SAYS[k]
	var y := _y(p)
	var look := _open_side(p)
	var turn := atan2(-look.x, -look.y)
	frame(p, look.orthogonal(), -look)
	var grey := Color(0.60, 0.58, 0.55)
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.25, 0.22, 0.16)
	bronze.metallic = 0.6
	bronze.roughness = 0.45
	if called.contains("Lokomotywa"):
		_engine(p, look.orthogonal())
		return
	slab("paint", -1.6, 1.6, -1.6, 1.6, y - 0.4, y + 0.18, grey.darkened(0.1))
	if called.contains("Eichendorff") or called.contains("Moniuszki") or called.contains("Bożka") or called.contains("Gawliny") or called.contains("Matki"):
		slab("paint", -0.62, 0.62, -0.62, 0.62, y + 0.18, y + 1.95, grey)
		slab("paint", -0.74, 0.74, -0.74, 0.74, y + 1.95, y + 2.1, grey.lightened(0.08))
		_figure("monk" if called.contains("Matki") else ("priest" if called.contains("Gawliny") else "townsman"), hash(called) % 90, Vector3(p.x, y + 2.1, p.y), turn, 2.15, bronze)
		_write(says, p, look, 0.64, y + 1.25, 0.095, Color(0.20, 0.17, 0.10))
	else:                                                      # a tall stone, a cross or an eagle on it
		slab("paint", -0.85, 0.85, -0.45, 0.45, y + 0.18, y + 1.0, grey)
		slab("paint", -0.55, 0.55, -0.32, 0.32, y + 1.0, y + 4.3, grey.lightened(0.06))
		slab("paint", -0.65, 0.65, -0.40, 0.40, y + 4.3, y + 4.45, grey)
		if called.contains("orłem"):
			_figure("monk", 4, Vector3(p.x, y + 4.45, p.y), turn, 1.2, bronze)
		elif called.contains("Wyklętych") or called.contains("Powstańców"):
			bar("soft", p3(0, 0, y + 4.45), p3(0, 0, y + 5.7), 0.06, Color(0.22, 0.20, 0.16))
			bar("soft", p3(-0.36, 0, y + 5.3), p3(0.36, 0, y + 5.3), 0.06, Color(0.22, 0.20, 0.16))
		if says != "":
			_write(says, p, look, 0.34, y + 2.9, 0.085, Color(0.18, 0.16, 0.12))
	for k in 6:                                                # flowers and candles at its foot
		slab("soft", -0.7 + k * 0.26, -0.58 + k * 0.26, -1.25, -1.13, y + 0.18, y + 0.38, [Color(0.75, 0.10, 0.08), Color(0.92, 0.92, 0.90)][k % 2])


## Which way there's most room to stand and look
func _open_side(p: Vector2) -> Vector2:
	var best := Vector2(0, 1)
	var far := -1.0
	for i in 12:
		var d := Vector2.from_angle(TAU * i / 12.0)
		var s := 0.0
		for k in range(1, 16):
			var q := p + d * k * 2.0
			if town.pixel(3, q.x, q.y).r > 0.02:
				break
			s += 1.0 + 0.6 * float(town.paint(1, 0, q.x, q.y) > 0.4 or town.paint(0, 1, q.x, q.y) > 0.4 or town.paint(0, 0, q.x, q.y) > 0.4)
		if s > far + 0.5:
			far = s
			best = d
	return best


## The little steam engine on the station square, on a piece of track
func _engine(p: Vector2, along: Vector2) -> void:
	var y := _y(p)
	frame(p, along, Vector2(-along.y, along.x))
	var black := Color(0.09, 0.09, 0.10)
	var red := Color(0.62, 0.12, 0.09)
	slab("paint", -4.6, 4.6, -1.2, 1.2, y - 0.4, y + 0.10, Color(0.48, 0.46, 0.43))
	for k in 15:
		slab("soft", -4.3 + k * 0.6, -4.08 + k * 0.6, -0.8, 0.8, y + 0.10, y + 0.17, Color(0.24, 0.17, 0.12))
	for s: float in [-0.40, 0.40]:
		slab("soft", -4.5, 4.5, s - 0.03, s + 0.03, y + 0.17, y + 0.28, Color(0.35, 0.30, 0.27))
		for k in 3:                                             # wheels
			var o := p3(-1.0 + k * 1.0, s * 1.25, y + 0.65)
			for i in 16:
				var a := TAU * i / 16.0
				var b := TAU * (i + 1) / 16.0
				bar("soft", o + p3(cos(a) * 0.36, 0, sin(a) * 0.36) - p3(0, 0, 0), o + p3(cos(b) * 0.36, 0, sin(b) * 0.36) - p3(0, 0, 0), 0.045, red)
				if i % 2 == 0:
					bar("soft", o, o + p3(cos(a) * 0.36, 0, sin(a) * 0.36) - p3(0, 0, 0), 0.02, red)
		bar("soft", p3(-1.1, s * 1.55, y + 0.65), p3(1.1, s * 1.55, y + 0.65), 0.035, STEEL)
	slab("paint", -2.9, 2.9, -0.62, 0.62, y + 1.0, y + 1.2, red)
	bar("paint", p3(-0.6, 0, y + 1.85), p3(2.7, 0, y + 1.85), 0.58, black)
	bar("paint", p3(2.2, 0, y + 2.3), p3(2.2, 0, y + 3.35), 0.17, black)
	bar("soft", p3(2.2, 0, y + 3.35), p3(2.2, 0, y + 3.50), 0.24, black)
	bar("soft", p3(0.9, 0, y + 2.3), p3(0.9, 0, y + 2.75), 0.24, Color(0.60, 0.46, 0.20))
	slab("paint", -2.7, -0.7, -0.85, 0.85, y + 1.2, y + 2.0, black)
	slab("paint", -2.7, -0.7, -0.95, 0.95, y + 3.0, y + 3.12, black)
	for s: float in [-0.82, 0.82]:
		for k: float in [-2.65, -0.75]:
			slab("soft", k - 0.05, k + 0.05, s - 0.04, s + 0.04, y + 2.0, y + 3.0, black)
	for s: float in [-0.35, 0.35]:
		bar("soft", p3(2.85, s, y + 2.55), p3(3.0, s, y + 2.55), 0.11, Color(0.90, 0.86, 0.66))


## A wayside cross, or a saint on a pillar with a little roof over him
func _cross(p: Vector2) -> void:
	var y := _y(p)
	var look := _open_side(p)
	var o := Vector3(p.x, y, p.y)
	frame(p, look.orthogonal(), -look)
	slab("paint", -0.55, 0.55, -0.55, 0.55, y - 0.4, y + 0.35, Color(0.70, 0.68, 0.64))
	if _r.randf() < 0.6:
		var c := TIMBER.darkened(0.25)
		bar("paint", o, o + Vector3.UP * 3.9, 0.085, c)
		bar("soft", p3(-0.85, 0, y + 3.0), p3(0.85, 0, y + 3.0), 0.075, c)
		for s: float in [-1.0, 1.0]:
			bar("soft", p3(0.0, 0, y + 4.0), p3(0.80 * s, 0, y + 3.35), 0.03, Color(0.30, 0.20, 0.14))
		slab("soft", -0.05, 0.05, -0.13, -0.08, y + 2.35, y + 3.12, Color(0.72, 0.60, 0.36))
		slab("soft", -0.42, 0.42, -0.13, -0.09, y + 2.96, y + 3.04, Color(0.72, 0.60, 0.36))
	else:
		slab("paint", -0.36, 0.36, -0.36, 0.36, y + 0.35, y + 1.7, Color(0.86, 0.84, 0.79))
		slab("paint", -0.46, 0.46, -0.46, 0.46, y + 1.7, y + 1.82, Color(0.78, 0.76, 0.71))
		var stone: StandardMaterial3D = town._paintbox(Color(0.72, 0.68, 0.60), 0.95)
		_figure("monk", _r.randi() % 40, Vector3(p.x, y + 1.82, p.y), atan2(-look.x, -look.y), 1.35, stone)
	for k in 4:
		slab("soft", -0.42 + k * 0.24, -0.30 + k * 0.24, -0.50, -0.38, y + 0.35, y + 0.52, [Color(0.75, 0.10, 0.08), Color(0.95, 0.85, 0.30)][k % 2])


func _pylon(p: Vector2, mast: bool) -> void:
	var y := _y(p)
	var tall := 38.0 if mast else 27.0
	var d := Vector2.RIGHT
	for w: Array in town.fresh.get("wires", []):                # (its arms lie across the wires)
		for i in w.size() - 1:
			var a := Vector2(w[i][0], w[i][1])
			var b := Vector2(w[i + 1][0], w[i + 1][1])
			if minf(a.distance_to(p), b.distance_to(p)) < 6.0:
				d = (b - a).normalized()
	frame(p, d, d.orthogonal())
	var iron := Color(0.52, 0.55, 0.56)
	var wide := func(h: float) -> float: return lerpf(2.1 if not mast else 1.3, 0.35, minf(1.0, h / (tall * 0.8)))
	var n := 9
	for i in n:
		var h0 := tall * i / n
		var h1 := tall * (i + 1) / n
		var w0: float = wide.call(h0)
		var w1: float = wide.call(h1)
		for k: Array in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]:
			var kind := "paint" if i == 0 else "soft"
			bar(kind, p3(k[0] * w0, k[1] * w0, y + h0 - (0.5 if i == 0 else 0.0)), p3(k[0] * w1, k[1] * w1, y + h1), 0.07, iron)
			bar("soft", p3(k[0] * w0, k[1] * w0, y + h0), p3(k[2] * w1, k[3] * w1, y + h1), 0.035, iron)
			bar("soft", p3(k[0] * w1, k[1] * w1, y + h1), p3(k[2] * w1, k[3] * w1, y + h1), 0.035, iron)
	if not mast:
		for q: Array in [[0.72, 5.0], [0.84, 3.8], [0.96, 2.8]]:
			var h := y + tall * float(q[0])
			for s: float in [-1.0, 1.0]:
				bar("soft", p3(0, 0, h + 0.9), p3(0, s * float(q[1]), h), 0.05, iron)
				bar("soft", p3(0, 0, h), p3(0, s * float(q[1]), h), 0.05, iron)
				bar("soft", p3(0, s * float(q[1]), h), p3(0, s * float(q[1]), h - 1.3), 0.06, Color(0.35, 0.22, 0.16))
	else:
		for k in 6:
			var a := TAU * k / 6.0
			bar("soft", p3(cos(a) * 0.9, sin(a) * 0.9, y + tall - 4.5), p3(cos(a) * 0.9, sin(a) * 0.9, y + tall - 2.2), 0.13, Color(0.88, 0.88, 0.88))


func _wires() -> void:
	for w: Array in town.fresh.get("wires", []):
		var line := PackedVector2Array()                          # the pylons along it, in order
		for i in w.size() - 1:
			var a := Vector2(w[i][0], w[i][1])
			var b := Vector2(w[i + 1][0], w[i + 1][1])
			var on := []
			for m: Array in town.fresh.get("marks", []):
				var p := Vector2(m[2], m[3])
				if m[0] == "pylon" and Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < 6.0:
					on.append(p)
			on.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.distance_to(a) < y.distance_to(a))
			for p: Vector2 in on:
				if line.is_empty() or line[line.size() - 1].distance_to(p) > 5.0:
					line.append(p)
		for i in line.size() - 1:
			var a := line[i]
			var b := line[i + 1]
			var l := a.distance_to(b)
			if l > 700.0:
				continue
			var side := (b - a).normalized().orthogonal()
			for q: Array in [[0.72, 5.0], [0.84, 3.8], [0.96, 2.8]]:
				for s: float in [-1.0, 1.0]:
					var last := Vector3.ZERO
					for k in 13:
						var t := k / 12.0
						var p := a.lerp(b, t) + side * s * float(q[1])
						var h := lerpf(_y(a), _y(b), t) + 27.0 * float(q[0]) - 1.3 - 4.0 * t * (1.0 - t) * l * 0.022
						var at := Vector3(p.x, h, p.y)
						if k > 0:
							bar("soft", last, at, 0.022, Color(0.12, 0.12, 0.13))
						last = at
