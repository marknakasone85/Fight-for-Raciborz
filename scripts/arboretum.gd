extends "res://scripts/old_town.gd"
## The Arboretum Bramy Morawskiej in the Obora wood, on the eastern map: the hedge maze and its viewing platform, the wood itself, the way to the
## Shady Pond (Staw Cienisty), the wooden toboggan run, and today the little zoo, the flower beds and the signs. The arboretum's outline, its ponds, paths and heights
## are the real ones from the map; the maze stands in the garden clearing next to where it's listed, and its plan is made up. Lives at /root/Town/Arboretum.

const MIDDLE := Vector2(500.0, -1916.0)        # the maze
const N := 13                                    # cells along a side
const CELL := 3.6
const POND := Vector2(465.0, -1699.0)            # Staw Cienisty
const GLADE := Vector2(392.0, -1652.0)           # the clearing by it: today the zoo, in 1648 the hunters' camp
const TOWER := Vector2(531.0, -1916.0)
const RUN := [Vector2(372, -1652), Vector2(360, -1646), Vector2(350, -1636), Vector2(345, -1624), Vector2(337, -1613), Vector2(326, -1606), Vector2(314, -1602), Vector2(300, -1600)]          # the toboggan run, from the glade down to the meadow
const WOOD := Rect2(235, -1978, 640, 640)        # the part of the wood that's planted thickly
const LEAFY := preload("res://scripts/battle/props_trees.gd")

static var _plan := {}


## Step on at the top of the toboggan run and down you go: about nine seconds, faster as it gets steeper. Everybody slides on their own computer
var known := false                 # you've been up on the platform: the maze is on your map from now on
var _slid := -1.0
var _fast := 0.0
var _rest := 0.0
var _line := PackedVector2Array()
func _process(dt: float) -> void:
	var w: CharacterBody3D = town.walker
	if not known and Vector2(w.global_position.x, w.global_position.z).distance_to(TOWER) < 3.2 and w.global_position.y > town.height(TOWER.x, TOWER.y) + 3.5:
		known = true
		Sfx.near("coin")
		if town.level:
			town.level.screen.say("", "Now you can see how it goes. The maze is on your map (M).")
	_rest -= dt
	if _line.is_empty():
		_line = run_line()
	if _slid < 0.0:
		if _rest <= 0.0 and w.ride == "" and not w.flying and Vector2(w.global_position.x, w.global_position.z).distance_to(_line[1]) < 1.3 and absf(w.global_position.y - town.height(_line[1].x, _line[1].y)) < 2.0:
			_slid = 1.0
			_fast = 3.0
			Sfx.near("swing")
		return
	var i := int(_slid)
	if i >= _line.size() - 2 or (town.level and town.level.down):
		_slid = -1.0
		_rest = 3.0
		return
	var a := ground(_line[i].x, _line[i].y)
	var b := ground(_line[i + 1].x, _line[i + 1].y)
	_fast = clampf(_fast + ((a.y - b.y) * 9.0 - 0.6) * dt * 1.6 + dt * 1.5, 3.0, 16.0)
	_slid = minf(_slid + _fast * dt / maxf(0.2, a.distance_to(b)), _line.size() - 1.5)
	var p := a.lerp(b, clampf(_slid - i, 0.0, 1.0)) + Vector3.UP * 0.25
	w.place(p, w.rotation.y)


# ------------------------------------------------------------------ the maze
## The same maze every time: {"walls": [[from, to], ...], "ends": [cells that go nowhere]}. Two ways in, west and east; an open middle, three cells by three.
static func plan() -> Dictionary:
	if not _plan.is_empty():
		return _plan
	var r := RandomNumberGenerator.new()
	r.seed = 1794
	var open := {}                                     # "x,y>x,y": no hedge between these two
	var seen := {}
	var free := func(c: Vector2i) -> bool: return absi(c.x - N / 2) <= 1 and absi(c.y - N / 2) <= 1
	var link := func(a: Vector2i, b: Vector2i) -> void:
		open[[a, b]] = true
		open[[b, a]] = true
	for x in range(N / 2 - 1, N / 2 + 2):
		for y in range(N / 2 - 1, N / 2 + 2):
			seen[Vector2i(x, y)] = true
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				if free.call(Vector2i(x, y) + d):
					link.call(Vector2i(x, y), Vector2i(x, y) + d)
	var todo: Array[Vector2i] = [Vector2i(0, N / 2)]
	seen[todo[0]] = true
	while todo.size() > 0:
		var c: Vector2i = todo[-1]
		var ways: Array[Vector2i] = []
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := c + d
			if q.x >= 0 and q.y >= 0 and q.x < N and q.y < N and not seen.has(q):
				ways.append(q)
		if ways.is_empty():
			todo.pop_back()
			continue
		var q := ways[r.randi() % ways.size()]
		seen[q] = true
		link.call(c, q)
		todo.append(q)
	for q: Array in [[Vector2i(N / 2 - 2, N / 2), Vector2i(N / 2 - 1, N / 2)], [Vector2i(N / 2 + 1, N / 2), Vector2i(N / 2 + 2, N / 2)], [Vector2i(N / 2, N / 2 + 1), Vector2i(N / 2, N / 2 + 2)]]:
		link.call(q[0], q[1])                           # three ways into the middle
	for i in 16:                                       # and some gaps, so that there's more than one way round
		var c := Vector2i(r.randi() % (N - 1), r.randi() % (N - 1))
		link.call(c, c + (Vector2i.RIGHT if i % 2 == 0 else Vector2i.DOWN))
	var walls: Array = []
	var o := MIDDLE - Vector2.ONE * N * CELL * 0.5
	for x in N + 1:
		for y in N:
			var way_in := y == N / 2 and (x == 0 or x == N)
			if not way_in and not open.has([Vector2i(x - 1, y), Vector2i(x, y)]):
				walls.append([o + Vector2(x, y) * CELL, o + Vector2(x, y + 1) * CELL])
	for y in N + 1:
		for x in N:
			if not open.has([Vector2i(x, y - 1), Vector2i(x, y)]):
				walls.append([o + Vector2(x, y) * CELL, o + Vector2(x + 1, y) * CELL])
	var ends: Array = []
	for x in N:
		for y in N:
			var c := Vector2i(x, y)
			var n := 0
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				n += int(open.has([c, c + d]))
			if n == 1 and c != Vector2i(0, N / 2) and c != Vector2i(N - 1, N / 2):
				ends.append(c)
	_plan = {"walls": walls, "ends": ends}
	return _plan


## The middle of a cell of the maze
static func cell(x: int, y: int) -> Vector2:
	return MIDDLE + (Vector2(x, y) - Vector2.ONE * (N - 1) * 0.5) * CELL


## Dead ends far from one another: the first as far from the way in as it can be
static func far_ends(n: int) -> Array:
	var ends: Array = plan()["ends"].map(func(c: Vector2i) -> Vector2: return cell(c.x, c.y))
	var out: Array = [cell(0, N / 2)]
	while out.size() <= n and ends.size() > 0:
		ends.sort_custom(func(a: Vector2, b: Vector2) -> bool: return out.map(func(q: Vector2) -> float: return q.distance_to(a)).min() > out.map(func(q: Vector2) -> float: return q.distance_to(b)).min())
		out.append(ends.pop_front())
	return out.slice(1)


## One length of clipped hedge: a dark heart, and leaves all over it
func _hedge_mesh() -> Mesh:
	var l := CELL + 0.75
	var h := 2.45
	var w := 0.42
	var core := BoxMesh.new()
	core.size = Vector3(l - 0.12, h - 0.08, w * 2.0 - 0.14)
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.10, 0.19, 0.06)
	var ns := FastNoiseLite.new()                       # (mottled, like leaves in shadow)
	ns.frequency = 0.09
	var nt := NoiseTexture2D.new()
	nt.noise = ns
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(0.35, 0.40, 0.30), Color(1.5, 1.6, 1.3)])
	nt.color_ramp = gr
	cm.albedo_texture = nt
	cm.uv1_triplanar = true
	cm.uv1_scale = Vector3.ONE * 0.9
	cm.roughness = 1.0
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, core.get_mesh_arrays())
	mesh.surface_set_material(0, cm)
	var m := LEAFY._leaf_mb()
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 190:
		var side := 1.0 if i % 2 == 0 else -1.0
		var top := i >= 156
		var p := Vector3((fposmod(i * 0.618034, 1.0) - 0.5) * l, (fposmod(i * 0.754878, 1.0) - 0.5) * (h - 0.2), (w - 0.03) * side)          # (spread evenly: no bare places)
		if top:
			p = Vector3(r.randf_range(-l * 0.5, l * 0.5), h * 0.5, r.randf_range(-w, w) * 0.8)
		var out_ := Vector3.UP if top else Vector3(0, 0.12, side)
		var rt := Vector3.RIGHT.rotated(out_.normalized(), r.randf() * TAU) if top else Vector3(1, r.randf_range(-0.35, 0.35), r.randf_range(-0.2, 0.2)).normalized()
		var up := out_.cross(rt).normalized()
		var s := r.randf_range(0.34, 0.48)
		LEAFY.card(m, p, rt * s, up * s, p - out_ * 2.0, 60.0, lerpf(0.55, 1.0, (p.y + h * 0.5) / h), r.randf_range(0.3, 0.9), Rect2(0, 0, 1, 1), 0.9, 0.12)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.arrays(), [], {}, m.flags())
	mesh.surface_set_material(1, LEAFY.leaf_material("broad", Color(0.62, 0.86, 0.52), 0.0, 0.3, 0.2))
	return mesh


func _maze() -> void:
	var spots: Array[Transform3D] = []
	var body := StaticBody3D.new()
	for w: Array in plan()["walls"]:
		var a: Vector2 = w[0]
		var b: Vector2 = w[1]
		var ha: float = town.height(a.x, a.y)
		var hb: float = town.height(b.x, b.y)
		var x := Vector3(b.x - a.x, hb - ha, b.y - a.y).normalized()
		var z := x.cross(Vector3.UP).normalized()
		var basis_ := Basis(x, Vector3.UP, z)
		var at := Vector3((a.x + b.x) * 0.5, (ha + hb) * 0.5 + 1.18, (a.y + b.y) * 0.5)
		spots.append(Transform3D(basis_, at))
		var bx := BoxShape3D.new()
		bx.size = Vector3(CELL + 0.7, 2.9, 0.8)
		var cs := CollisionShape3D.new()
		cs.shape = bx
		cs.transform = Transform3D(Basis(Vector3(x.x, 0, x.z).normalized(), Vector3.UP, z), at)
		body.add_child(cs)
		for i in 5:
			var p := a.lerp(b, i / 4.0)
			blocks.append([p.x, p.y, 0.25])
	add_child(body)
	town._many(_hedge_mesh(), spots, 24.0, 420.0)
	# the stone in the middle, and a bench
	var o := ground(MIDDLE.x, MIDDLE.y)
	box(o - Vector3.UP * 0.2, Vector3.RIGHT, Vector3.BACK, Vector3(0.9, 1.2, 0.9), Color(0.56, 0.54, 0.50))
	box(o + Vector3.UP * 1.0, Vector3.RIGHT, Vector3.BACK, Vector3(1.1, 0.12, 1.1), Color(0.62, 0.60, 0.55))
	blocks.append([MIDDLE.x, MIDDLE.y, 0.8])


## The viewing platform on the uphill side: up the ramp, and you can see how it goes
func _tower() -> void:
	var o := ground(TOWER.x, TOWER.y)
	var up := 4.3
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		beam(o + Vector3(s.x * 1.8, -1.0, s.y * 2.4), o + Vector3(s.x * 1.8, up + 1.1, s.y * 2.4), 0.12, LOG)
	box(o + Vector3.UP * (up - 0.14), Vector3.RIGHT, Vector3.BACK, Vector3(4.0, 0.14, 5.2), PLANK)
	for q: Array in [[Vector3(-1.9, 0, -2.5), Vector3(-1.9, 0, 2.5)], [Vector3(-1.9, 0, -2.5), Vector3(1.9, 0, -2.5)], [Vector3(1.9, 0, -2.5), Vector3(1.9, 0, 2.5)]]:
		for h: float in [0.5, 1.05]:
			beam(o + q[0] + Vector3.UP * (up + h), o + q[1] + Vector3.UP * (up + h), 0.05, LOG)
	var foot := Vector3(o.x, 0, o.z + 2.6 + up * 1.75)              # the ramp, on the south side
	foot.y = town.height(foot.x, foot.z) + 0.02
	var head_ := o + Vector3(0, up, 2.6)
	st.set_color(PLANK.darkened(0.12))
	quad(foot + Vector3(-1.0, 0, 0), foot + Vector3(1.0, 0, 0), head_ + Vector3(1.0, 0, 0), head_ + Vector3(-1.0, 0, 0))
	quad(head_ + Vector3(-1.0, -0.12, 0), head_ + Vector3(1.0, -0.12, 0), foot + Vector3(1.0, -0.12, 0), foot + Vector3(-1.0, -0.12, 0))
	for s: float in [-1.0, 1.0]:
		beam(foot + Vector3(s, 0.9, 0), head_ + Vector3(s, 0.9, 0), 0.05, LOG)
		for i in 5:
			var p := foot.lerp(head_, i / 4.0) + Vector3(s, 0, 0)
			beam(p, p + Vector3.UP * 0.9, 0.04, LOG)
	for i in 8:
		blocks.append([TOWER.x, TOWER.y - 2.0 + i * 1.5, 1.5])


# ------------------------------------------------------------------ the wood
func _wood() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var by: Array = [[], [], []]
	var line := run_line()
	for i in 4200:
		var p := Vector2(r.randf_range(WOOD.position.x, WOOD.end.x), r.randf_range(WOOD.position.y, WOOD.end.y))
		var c0: Color = town.pixel(0, p.x, p.y)
		var wood := c0.a if town.old_book != "" else float(town.pixel(1, p.x, p.y).b)
		var road := c0.r if town.old_book != "" else c0.r + c0.g + c0.b
		if wood < 0.6 or road > 0.12 or p.distance_to(MIDDLE) < 38.0 or p.distance_to(TOWER) < 16.0 or p.distance_to(POND) < 24.0:
			continue
		if p.x < 380.0 and Array(line).any(func(q: Vector2) -> bool: return q.distance_to(p) < 3.2):
			continue
		var s := r.randf_range(0.75, 1.35)
		var k: int = [0, 0, 1, 1, 2][r.randi() % 5]
		by[k].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(0.95, 1.15), s)), Vector3(p.x, town.height(p.x, p.y) - 0.08, p.y)))
	var trunks := StaticBody3D.new()                     # (thick trunks: something to stand behind)
	for k in 3:
		var spots: Array[Transform3D] = []
		spots.assign(by[k])
		town._many(LEAFY.tree_mesh("temperate", k), spots, 50.0, 42.0)
		var far := {}
		for q: Array in town._many(town._far_tree(k), spots, 50.0, 700.0):
			far[q[0]] = true
		for mi: MultiMeshInstance3D in far:
			mi.visibility_range_begin = 77.0              # (where the whole ones stop: 42 and 0.7 of a square)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for t: Transform3D in spots:
			if k < 2:
				var cy := CylinderShape3D.new()
				cy.radius = 0.32 * t.basis.get_scale().x
				cy.height = 5.0
				var cs := CollisionShape3D.new()
				cs.shape = cy
				cs.position = t.origin + Vector3.UP * 2.2
				trunks.add_child(cs)
				blocks.append([t.origin.x, t.origin.z, 0.35])
	add_child(trunks)
	# ferns and scrub under them, near the ways through
	var scrub: Array[Transform3D] = []
	for i in 1000:
		var p := Vector2(r.randf_range(WOOD.position.x, WOOD.end.x), r.randf_range(WOOD.position.y, WOOD.end.y))
		var c0: Color = town.pixel(0, p.x, p.y)
		var wood := c0.a if town.old_book != "" else float(town.pixel(1, p.x, p.y).b)
		if wood > 0.6 and p.distance_to(MIDDLE) > 36.0:
			scrub.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.6, 1.2)), Vector3(p.x, town.height(p.x, p.y) - 0.03, p.y)))
	town._many(LEAFY.grass_mesh("temperate"), scrub, 40.0, 30.0)


# ------------------------------------------------------------------ the toboggan run
## Where the run goes, smoothed: points about a metre apart, on the ground
static func run_line() -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in RUN.size() - 1:
		var a: Vector2 = RUN[maxi(0, i - 1)]
		var b: Vector2 = RUN[i]
		var c: Vector2 = RUN[i + 1]
		var d: Vector2 = RUN[mini(RUN.size() - 1, i + 2)]
		var n := int(b.distance_to(c))
		for k in n:
			out.append(b.cubic_interpolate(c, a, d, float(k) / n))
	out.append(RUN[-1])
	return out


func _toboggan() -> void:
	var l := run_line()
	for i in l.size() - 1:
		var a := ground(l[i].x, l[i].y) + Vector3.UP * 0.12
		var b := ground(l[i + 1].x, l[i + 1].y) + Vector3.UP * 0.12
		var x := (b - a).normalized()
		var s := x.cross(Vector3.UP).normalized()
		var c := PLANK.lightened(0.10).darkened(0.05 * float(i % 3))
		st.set_color(c)
		quad(a - s * 0.55, b - s * 0.55, b + s * 0.55, a + s * 0.55)
		st.set_color(c.darkened(0.15))
		for e: float in [-1.0, 1.0]:                       # banked sides
			# (across a slope the lower side stood 80 cm over the ground, and you bumped into it: it's never higher than a step now, 27 December 2026)
			var top := func(p: Vector3) -> Vector3:
				var q := p + s * 1.0 * e
				return Vector3(q.x, minf(ground(q.x, q.z).y + 0.13, p.y + 0.36), q.z)
			quad(a + s * 0.55 * e, b + s * 0.55 * e, top.call(b), top.call(a))
		if i % 4 == 0:
			for e: float in [-1.0, 1.0]:
				var q := a + s * 1.05 * e
				q.y = minf(ground(q.x, q.z).y + 0.13, a.y + 0.36)
				beam(q - Vector3.UP * 0.8, q + Vector3.UP * 0.02, 0.06, LOG)


# ------------------------------------------------------------------ today: signs, flowers, the little zoo
func _sign(at: Vector2, turn: float, text: String) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	for s: float in [-0.75, 0.75]:
		beam(o + x * s - Vector3.UP * 0.4, o + x * s + Vector3.UP * 2.0, 0.07, LOG)
	box(o + Vector3.UP * 1.3, x, z, Vector3(1.9, 0.62, 0.08), PLANK)
	for f: float in [1.0, -1.0]:
		var l := Label3D.new()
		l.text = text
		l.font_size = 54
		l.pixel_size = 0.0034
		l.modulate = Color(0.10, 0.07, 0.04)
		l.outline_size = 0
		l.position = o + Vector3.UP * 1.61 + z * 0.06 * f
		l.rotation.y = turn + (0.0 if f > 0.0 else PI)
		add_child(l)
	blocks.append([at.x, at.y, 0.9])


func _today() -> void:
	_sign(Vector2(471.0, -1921.5), -PI / 2, "Labirynt")
	_sign(Vector2(318.0, -1590.0), 0.6, "Arboretum\\nBramy Morawskiej".c_unescape())
	_sign(Vector2(446.0, -1684.0), 0.4, "Staw Cienisty")
	_sign(Vector2(398.0, -1634.0), 0.2, "Mini zoo")
	for i in 14:                                         # the flower beds: rings of colour in the grass below the maze
		var a := i * 2.4
		var c := MIDDLE + Vector2(-8.0, 44.0) + Vector2(cos(a), sin(a)) * (2.0 + i * 0.95)
		var o := ground(c.x, c.y)
		box(o - Vector3.UP * 0.12, Vector3.RIGHT.rotated(Vector3.UP, a), Vector3.BACK.rotated(Vector3.UP, a), Vector3(2.4, 0.2, 1.4), Color(0.22, 0.15, 0.09))
		for k in 16:
			var h := absi(hash([i, k]))
			var p := o + Vector3(float(h % 20) / 10.0 - 1.0, 0.08, float((h / 20) % 12) / 10.0 - 0.6).rotated(Vector3.UP, a)
			box(p, Vector3.RIGHT, Vector3.BACK, Vector3(0.05, 0.22 + 0.02 * float(h % 6), 0.05), Color(0.20, 0.36, 0.12))
			box(p + Vector3.UP * (0.20 + 0.02 * float(h % 6)), Vector3.RIGHT.rotated(Vector3.UP, h % 3), Vector3.BACK.rotated(Vector3.UP, h % 3), Vector3(0.17, 0.09, 0.17), [Color(0.80, 0.16, 0.22), Color(0.95, 0.78, 0.20), Color(0.60, 0.30, 0.72), Color(0.95, 0.93, 0.90)][(i + k / 6) % 4])
	for q: Array in [[Vector2(385, -1662), "deer", 5], [Vector2(403, -1660), "goat", 4]]:          # two pens
		var o: Vector2 = q[0]
		var cs := [o + Vector2(-8, -6), o + Vector2(8, -6), o + Vector2(8, 6), o + Vector2(-8, 6)]
		for i in 4:
			var a: Vector2 = cs[i]
			var b: Vector2 = cs[(i + 1) % 4]
			for k in 7:
				var p := a.lerp(b, k / 6.0)
				var g := ground(p.x, p.y)
				beam(g - Vector3.UP * 0.3, g + Vector3.UP * 1.3, 0.06, LOG)
				if k < 6:
					var p2 := a.lerp(b, (k + 1) / 6.0)
					for h: float in [0.5, 0.95, 1.25]:
						beam(g + Vector3.UP * h, ground(p2.x, p2.y) + Vector3.UP * h, 0.04, LOG.lightened(0.05))
		for i in int(q[2]):
			_beast(q[1], o + Vector2(-5.0 + i * 2.6, -2.5 + (i % 3) * 2.4), i * 1.9)
	_beast("goat", Vector2(474.0, -1912.0), 1.2)          # one of them has got out, as usual


func _beast(kind: String, at: Vector2, turn: float) -> void:
	var b: Node3D = preload("res://scripts/folk.gd").beast(kind)
	add_child(b)
	b.position = ground(at.x, at.y)
	b.rotation.y = turn


func build() -> void:
	_begin()
	_maze()
	_tower()
	_toboggan()
	if town.old_book == "":
		_today()
	_finish()
	_wood()
