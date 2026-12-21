extends Node3D
## The parts of Racibórz built by hand from photos: the parapets and the yellow gateway on the Rynek, the sundial, the
## castle's gatehouse, gallery and well, the lamps, benches and planters, and the fountains in Park Roth.
## Lengths in metres. st = the mesh being built, coloured by vertex.

const Trees := preload("res://scripts/battle/props_trees.gd")
const CREAM := Color(0.86, 0.80, 0.69)
const WOOD := Color(0.36, 0.20, 0.12)
const TILE := Color(0.60, 0.33, 0.25)
const DARK := Color(0.055, 0.05, 0.05)
const BRICK := Color(0.60, 0.42, 0.33)

var town: Node3D
var st := SurfaceTool.new()


func build() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for p in town.head["parapets"]:
		_parapet(p)
	_gateway()
	_gatehouse()
	_wall_walk()
	_duke_gallery()
	_well()
	var solid := _finish(true)
	solid.name = "Handmade"
	_sundial()
	_lamps()
	_furniture()
	_fountains()


func _finish(collide: bool) -> MeshInstance3D:
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh := st.commit()
	mesh.surface_set_material(0, m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	if collide:
		mi.create_trimesh_collision()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return mi


# ------------------------------------------------------------------ simple shapes
func tri(a: Vector3, b: Vector3, c: Vector3) -> void:
	for p in [a, b, c]:
		st.add_vertex(p)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	tri(a, b, c)
	tri(a, c, d)


## o = the middle of its foot, x and z = its two level directions, size = along x, up, along z
func box(o: Vector3, x: Vector3, z: Vector3, size: Vector3, col: Color) -> void:
	st.set_color(col)
	var a := x * size.x * 0.5
	var b := z * size.z * 0.5
	var u := Vector3.UP * size.y
	var c := [o - a - b, o + a - b, o + a + b, o - a + b]
	quad(c[0] + u, c[1] + u, c[2] + u, c[3] + u)
	quad(c[3], c[2], c[1], c[0])
	for i in 4:
		quad(c[i], c[(i + 1) % 4], c[(i + 1) % 4] + u, c[i] + u)


func beam(a: Vector3, b: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	town._bar(st, a, b, r)


func spike(o: Vector3, x: Vector3, z: Vector3, w: float, h: float, col: Color, w2 := -1.0) -> void:
	st.set_color(col)
	var a := x * w * 0.5
	var b := z * (w if w2 < 0.0 else w2) * 0.5
	var t := o + Vector3.UP * h
	var c := [o - a - b, o + a - b, o + a + b, o - a + b]
	for i in 4:
		tri(c[i], c[(i + 1) % 4], t)


## A flat arch (a doorway or a blind arch) lying on a wall that faces n
func arch(o: Vector3, x: Vector3, n: Vector3, w: float, spring: float, col: Color, out := 0.04, tall := 1.0) -> void:
	st.set_color(col)
	var q := o + n * out
	var r := w * 0.5
	quad(q - x * r, q + x * r, q + x * r + Vector3.UP * spring, q - x * r + Vector3.UP * spring)
	var c := q + Vector3.UP * spring
	for i in 10:
		var a := PI * i / 10.0
		var b := PI * (i + 1) / 10.0
		tri(c, c + x * cos(a) * r + Vector3.UP * sin(a) * r * tall, c + x * cos(b) * r + Vector3.UP * sin(b) * r * tall)


func window(o: Vector3, x: Vector3, n: Vector3, w: float, h: float, frame := WOOD) -> void:
	st.set_color(frame)
	var a := x * w * 0.5
	var u := Vector3.UP * h
	quad(o - a + n * 0.05, o + a + n * 0.05, o + a + u + n * 0.05, o - a + u + n * 0.05)
	st.set_color(Color(0.10, 0.11, 0.13))
	for s: float in [-1.0, 1.0]:
		var m: Vector3 = o + a * 0.47 * s + n * 0.07 + Vector3.UP * h * 0.06
		var k := x * w * 0.19
		quad(m - k, m + k, m + k + u * 0.55, m - k + u * 0.55)
		var m2 := m + u * 0.62
		quad(m2 - k, m2 + k, m2 + k + u * 0.26, m2 - k + u * 0.26)


## A thick wall from a to b with a way through it. n = the side you see it from; the passage is `deep` long
func arch_wall(a: Vector3, b: Vector3, n: Vector3, top: float, deep: float, w: float, spring: float, col: Color, at := 0.5) -> void:
	var x := (b - a).normalized()
	var l := a.distance_to(b)
	var mid := l * at
	var r := w * 0.5
	var us: Array[float] = [0.0]
	for i in 13:
		us.append(mid - r * cos(PI * i / 12.0))
	us.append(l)
	var low := func(u: float) -> float: return spring + sqrt(maxf(0.0, r * r - (u - mid) * (u - mid))) if absf(u - mid) < r - 0.0001 else (spring if absf(absf(u - mid) - r) < 0.001 else 0.0)
	st.set_color(col)
	var up := Vector3.UP * top
	var back := -n * deep
	for off: Vector3 in [Vector3.ZERO, back]:
		quad(a + off, a + x * (mid - r) + off, a + x * (mid - r) + up + off, a + up + off)
		quad(a + x * (mid + r) + off, b + off, b + up + off, a + x * (mid + r) + up + off)
		for i in range(1, 13):
			var p0 := a + x * us[i] + off
			var p1 := a + x * us[i + 1] + off
			quad(p0 + Vector3.UP * float(low.call(us[i])), p1 + Vector3.UP * float(low.call(us[i + 1])), p1 + up, p0 + up)
	for i in range(1, 13):
		var p0 := a + x * us[i] + Vector3.UP * float(low.call(us[i]))
		var p1 := a + x * us[i + 1] + Vector3.UP * float(low.call(us[i + 1]))
		quad(p0, p1, p1 + back, p0 + back)
	for s: float in [mid - r, mid + r]:
		var p := a + x * s
		quad(p, p + back, p + back + Vector3.UP * spring, p + Vector3.UP * spring)
	quad(a, a + up, a + up + back, a + back)
	quad(b, b + back, b + back + up, b + up)
	quad(a + up, b + up, b + up + back, a + up + back)


# ------------------------------------------------------------------ the Rynek
func _parapet(p: Array) -> void:
	var a := Vector3(p[1], p[5] - town_low(), p[2])
	var b := Vector3(p[3], p[5] - town_low(), p[4])
	var n := Vector3(p[6], 0, p[7])
	var x := (b - a).normalized()
	var l := a.distance_to(b)
	var wall := Color(p[8], p[9], p[10])
	var trim := Color(p[11], p[12], p[13])
	var high: float = {"obelisks": 1.35, "rounds": 1.0, "arches": 2.1}[p[0]]
	var mid := (a + b) * 0.5 - n * 0.12
	box(mid, x, n, Vector3(l, high, 0.36), wall)
	box(mid - Vector3.UP * 0.12, x, n, Vector3(l + 0.1, 0.2, 0.7), trim)
	box(mid + Vector3.UP * high, x, n, Vector3(l + 0.1, 0.14, 0.56), trim)
	var step := 1.45 if p[0] == "arches" else 2.5
	var k := maxi(1, int(roundf(l / step)))
	for i in k + 1:
		var o := a + x * (l * i / k)
		if p[0] != "arches":
			box(o + n * 0.03, x, n, Vector3(0.42, high, 0.14), trim)
		if p[0] == "rounds":
			_cap(o - n * 0.12 + Vector3.UP * (high + 0.14), x, n, 0.3, trim)
		else:
			box(o - n * 0.12 + Vector3.UP * (high + 0.14), x, n, Vector3(0.34, 0.28, 0.34), trim)
			spike(o - n * 0.12 + Vector3.UP * (high + 0.42), x, n, 0.30, 0.62 if p[0] == "arches" else 1.15, wall.lerp(trim, 0.35))
		if i < k:
			var m := a + x * (l * (i + 0.5) / k)
			if p[0] == "arches":
				arch(m + Vector3.UP * 0.25, x, n, l / k * 0.66, 1.0, wall.darkened(0.55), 0.075)
			else:
				_cap(m - n * 0.12 + Vector3.UP * (high + 0.14), x, n, 0.62 if p[0] == "obelisks" else 0.92, wall.lerp(trim, 0.25))


func town_low() -> float:
	return 0.0


func _cap(o: Vector3, x: Vector3, n: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	for i in 8:
		var a := PI * i / 8.0
		var b := PI * (i + 1) / 8.0
		var p := o + x * cos(a) * r + Vector3.UP * sin(a) * r
		var q := o + x * cos(b) * r + Vector3.UP * sin(b) * r
		for s in [0.15, -0.15]:
			tri(o + n * s, p + n * s, q + n * s)
		quad(p + n * 0.15, q + n * 0.15, q - n * 0.15, p - n * 0.15)


func ground(x: float, z: float) -> Vector3:
	return Vector3(x, town.height(x, z), z)


## The yellow gateway between the dark house and the brown one
func _gateway() -> void:
	var a := ground(-28.7, -7.4)
	var b := ground(-27.05, -14.0)
	a.y = minf(a.y, b.y) - 0.25
	b.y = a.y
	var x := (b - a).normalized()
	var n := Vector3(-x.z, 0, x.x)
	if n.x < 0.0:
		n = -n
	arch_wall(a, b, n, 7.4, 5.0, 4.9, 2.55, Color(0.88, 0.73, 0.44))
	var m := (a + b) * 0.5 + Vector3.UP * 7.4 - n * 2.5
	st.set_color(TILE)
	var l := a.distance_to(b) * 0.5
	quad(m - x * l + n * 2.9, m + x * l + n * 2.9, m + x * l + Vector3.UP * 1.5, m - x * l + Vector3.UP * 1.5)
	quad(m + x * l - n * 2.9, m - x * l - n * 2.9, m - x * l + Vector3.UP * 1.5, m + x * l + Vector3.UP * 1.5)


## The mosaic sundial on the end of the mauve house, where ul. Długa meets the Rynek
func _sundial() -> void:
	for p in town.head["parapets"]:
		if p[0] != "obelisks" or p[6] < 0.8 or absf(p[2] - 28.0) > 9.0 or p[1] > -30.0:
			continue
		var im := Image.create(192, 240, false, Image.FORMAT_RGB8)
		var r := RandomNumberGenerator.new()
		r.seed = 1958
		for y in 240:
			for x in 192:
				var tx := x / 6 * 6
				var ty := y / 6 * 6
				var d := Vector2(tx - 96, (ty - 96) * 1.0)
				var a := atan2(d.y, d.x)
				var c := Color(0.80, 0.78, 0.68)
				var ray := 46.0 + 20.0 * absf(sin(a * 8.0))
				if d.length() < 26:
					c = Color(0.93, 0.76, 0.30)
				elif d.length() < ray:
					c = Color(0.88, 0.62, 0.20)
				elif ty < 130 and tx > 118 and Vector2(tx - 156, ty - 34).length() < 18 and Vector2(tx - 148, ty - 30).length() > 14:
					c = Color(0.90, 0.88, 0.70)
				elif ty > 168 and absf(tx - 96) < 62 and int(ty / 12) % 2 == 0:
					c = Color(0.36, 0.42, 0.40)
				if tx < 14 or tx > 176 or ty < 14 or ty > 224:
					c = Color(0.28, 0.47, 0.62) if (tx + ty) / 6 % 3 > 0 else Color(0.55, 0.70, 0.74)
				im.set_pixel(x, y, c * r.randf_range(0.94, 1.0) if x % 6 and y % 6 else c.darkened(0.25))
		im.generate_mipmaps()
		var q := QuadMesh.new()
		q.size = Vector2(3.6, 4.5)
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.roughness = 0.5
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = m
		var n := Vector3(p[6], 0, p[7])
		mi.position = Vector3((p[1] + p[3]) * 0.5, p[5] - 4.4, (p[2] + p[4]) * 0.5) + n * 0.07
		mi.basis = Basis(Vector3.UP.cross(n), Vector3.UP, n)
		add_child(mi)
		return


# ------------------------------------------------------------------ the castle
## The gatehouse: plaster walls, a tiled hip roof, and a passage you can really walk through
func _gatehouse() -> void:
	var y: float = town.height(82.0, -417.3)
	var a := Vector3(83.1, y - 0.4, -421.6)
	var b := Vector3(83.7, y - 0.4, -413.2)
	var n := Vector3(-1, 0, 0.07).normalized()
	var x := (b - a).normalized()
	var deep := 19.4
	arch_wall(a, b, n, 8.6, deep, 3.7, 2.5, CREAM, 0.48)
	for s: float in [0.13, 0.86]:                               # sloping buttresses either side of the arch
		var o := a.lerp(b, s) + n * 0.45
		box(o, x, n, Vector3(1.15, 3.9, 0.95), CREAM.lightened(0.05))
		st.set_color(Color(0.52, 0.47, 0.42))
		var c := o + Vector3.UP * 3.9
		quad(c - x * 0.65 + n * 0.55, c + x * 0.65 + n * 0.55, c + x * 0.65 - n * 0.5 + Vector3.UP * 0.8, c - x * 0.65 - n * 0.5 + Vector3.UP * 0.8)
	for side: float in [0.0, 1.0]:
		var o2 := n * 0.0 if side == 0.0 else -n * deep
		var nn := n if side == 0.0 else -n
		for s: float in [0.30, 0.68]:
			window(a.lerp(b, s) + o2 + Vector3.UP * 5.6, x, nn, 1.15, 1.55)
	var c0 := (a + b) * 0.5 - n * deep * 0.5 + Vector3.UP * 8.6
	var hx := x * 4.8
	var hz := n * (deep * 0.5 + 0.55)
	var r0 := c0 + n * 4.5 + Vector3.UP * 7.2
	var r1 := c0 - n * 4.5 + Vector3.UP * 7.2
	st.set_color(TILE)
	tri(c0 - hx + hz, c0 + hx + hz, r0)
	tri(c0 + hx - hz, c0 - hx - hz, r1)
	quad(c0 + hx + hz, c0 + hx - hz, r1, r0)
	quad(c0 - hx - hz, c0 - hx + hz, r0, r1)
	for s: float in [-1.0, 1.0]:                         # the two leaves of the gate, standing open
		var h := a.lerp(b, 0.48) - n * 3.0 + x * 1.78 * s + Vector3.UP * 0.35
		box(h - n * 0.95, n, x, Vector3(1.75, 3.6, 0.12), WOOD)
		for k in [0.6, 1.8, 3.0]:
			box(h - n * 0.95 - x * 0.08 * s + Vector3.UP * k, n, x, Vector3(1.7, 0.09, 0.06), DARK)


## South of the gate: the old wall with blind arches and a covered wooden walk on top
func _wall_walk() -> void:
	var a := ground(88.6, -412.8)
	var b := ground(86.4, -385.0)
	a.y = minf(a.y, b.y) - 0.3
	b.y = a.y
	var x := (b - a).normalized()
	var n := Vector3(-1, 0, 0) - x * (-x.x)
	n = n.normalized()
	var l := a.distance_to(b)
	var m := (a + b) * 0.5
	box(m - n * 0.5, x, n, Vector3(l, 7.0, 1.0), CREAM.lightened(0.08))
	box(m + n * 0.85 + Vector3.UP * 3.55, x, n, Vector3(l, 0.18, 1.75), WOOD)
	var k := 8
	for i in k + 1:
		var o := a + x * (l * i / k) + n * 1.62
		beam(o + Vector3.UP * (0.0 if i % 4 == 0 else 3.6), o + Vector3.UP * 6.4, 0.085, WOOD)
		beam(o + Vector3.UP * 3.5, o - n * 1.5 + Vector3.UP * 2.0, 0.07, WOOD)
		if i < k:
			var c := a + x * (l * (i + 0.5) / k)
			arch(c + Vector3.UP * 0.5, x, n, l / k * 0.62, 1.4, CREAM.darkened(0.22), 0.03)
			if i % 2 == 1:
				arch(c + Vector3.UP * 4.1, x, n, 1.2, 1.1, Color(0.16, 0.20, 0.13), 0.03)
			_railing(a + x * (l * i / k) + n * 1.62 + Vector3.UP * 3.72, a + x * (l * (i + 1) / k) + n * 1.62 + Vector3.UP * 3.72)
	st.set_color(TILE)
	quad(a + n * 2.1 + Vector3.UP * 6.35, b + n * 2.1 + Vector3.UP * 6.35, b - n * 1.1 + Vector3.UP * 7.9, a - n * 1.1 + Vector3.UP * 7.9)
	quad(b - n * 1.1 + Vector3.UP * 7.9, a - n * 1.1 + Vector3.UP * 7.9, a - n * 1.4 + Vector3.UP * 6.9, b - n * 1.4 + Vector3.UP * 6.9)


func _railing(p: Vector3, q: Vector3) -> void:
	for h in [0.12, 1.0]:
		beam(p + Vector3.UP * h, q + Vector3.UP * h, 0.05, WOOD)
	beam(p + Vector3.UP * 0.12, q + Vector3.UP * 1.0, 0.035, WOOD)
	beam(p + Vector3.UP * 1.0, q + Vector3.UP * 0.12, 0.035, WOOD)


## The duke's house, courtyard side: brick arches below, a wooden gallery above
func _duke_gallery() -> void:
	var a := ground(54.6, -462.6)
	var b := ground(68.2, -440.6)
	a.y = minf(a.y, b.y)
	b.y = a.y
	var x := (b - a).normalized()
	var n := Vector3(-x.z, 0, x.x)
	if n.x > 0.0:
		n = -n
	var l := a.distance_to(b)
	var m := (a + b) * 0.5
	box(m + n * 0.12, x, n, Vector3(l, 3.9, 0.24), BRICK)
	box(m + n * 1.0 + Vector3.UP * 3.9, x, n, Vector3(l, 0.2, 2.0), WOOD)
	var k := 7
	for i in k + 1:
		var o := a + x * (l * i / k) + n * 1.9
		beam(o + Vector3.UP * 4.0, o + Vector3.UP * 7.6, 0.09, WOOD)
		beam(o + Vector3.UP * 3.9, o - n * 1.7 + Vector3.UP * 2.6, 0.07, WOOD)
		if i < k:
			var c := a + x * (l * (i + 0.5) / k)
			arch(c, x, n, 2.35, 1.55, CREAM, 0.26)
			arch(c, x, n, 1.95, 1.55, DARK, 0.30)
			_railing(a + x * (l * i / k) + n * 1.9 + Vector3.UP * 4.1, a + x * (l * (i + 1) / k) + n * 1.9 + Vector3.UP * 4.1)
	st.set_color(TILE)
	quad(a + n * 2.4 + Vector3.UP * 7.5, b + n * 2.4 + Vector3.UP * 7.5, b + Vector3.UP * 8.7, a + Vector3.UP * 8.7)


func _well() -> void:
	var o := ground(47.0, -431.0)
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var b := TAU * (i + 1) / 6.0 + 0.3
		var p := o + Vector3(cos(a), 0, sin(a)) * 2.35
		var q := o + Vector3(cos(b), 0, sin(b)) * 2.35
		beam(p - Vector3.UP * 0.1, p + Vector3.UP * 3.0, 0.11, WOOD)
		beam(p + Vector3.UP * 2.9, q + Vector3.UP * 2.9, 0.10, WOOD)
		beam(p + Vector3.UP * 2.2, p.lerp(q, 0.22) + Vector3.UP * 2.9, 0.06, WOOD)
		beam(q + Vector3.UP * 2.2, q.lerp(p, 0.22) + Vector3.UP * 2.9, 0.06, WOOD)
		st.set_color(Color(0.25, 0.21, 0.18))
		tri(o + (p - o) * 1.4 + Vector3.UP * 2.75, o + (q - o) * 1.4 + Vector3.UP * 2.75, o + Vector3.UP * 5.0)
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		var d0 := Vector3(cos(a), 0, sin(a))
		var d1 := Vector3(cos(b), 0, sin(b))
		st.set_color(Color(0.66, 0.58, 0.45).darkened(0.12 * float(i % 3)))
		quad(o + d0 * 1.25, o + d1 * 1.25, o + d1 * 1.25 + Vector3.UP * 0.85, o + d0 * 1.25 + Vector3.UP * 0.85)
		quad(o + d0 * 1.25 + Vector3.UP * 0.85, o + d1 * 1.25 + Vector3.UP * 0.85, o + d1 * 0.92 + Vector3.UP * 0.85, o + d0 * 0.92 + Vector3.UP * 0.85)
		quad(o + d0 * 0.92, o + d1 * 0.92, o + d1 * 0.92 + Vector3.UP * 0.85, o + d0 * 0.92 + Vector3.UP * 0.85)
		st.set_color(Color(0.02, 0.03, 0.035))
		tri(o + Vector3.UP * 0.12, o + d0 * 0.92 + Vector3.UP * 0.12, o + d1 * 0.92 + Vector3.UP * 0.12)
	var chest := MeshInstance3D.new()                     # the big chestnut
	chest.mesh = Trees.tree_mesh("temperate", 0)
	chest.position = ground(56.5, -443.0)
	chest.scale = Vector3.ONE * 0.95
	add_child(chest)


# ------------------------------------------------------------------ lamps, benches, flowers, fountains
## The old town's lamps: a black post with two or three white globes. Elsewhere, a lantern.
func _lamps() -> void:
	var iron: StandardMaterial3D = town._paintbox(Color(0.05, 0.055, 0.05), 0.5, 0.4)
	var globe := StandardMaterial3D.new()
	globe.albedo_color = Color(0.92, 0.90, 0.83)
	globe.roughness = 0.25
	var g := SurfaceTool.new()
	g.begin(Mesh.PRIMITIVE_TRIANGLES)
	town._bar(g, Vector3(0, -0.3, 0), Vector3(0, 0.7, 0), 0.085)
	town._bar(g, Vector3(0, 0.7, 0), Vector3(0, 3.75, 0), 0.05)
	for k in 3:
		var d := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0))
		var last := Vector3(0, 3.0, 0)
		for i in range(1, 8):
			var a := PI * i / 7.0
			var p := Vector3(0, 3.0, 0) + d * (0.31 - 0.31 * cos(a)) - Vector3.UP * sin(a) * 0.26 + Vector3.UP * 0.42 * i / 7.0
			town._bar(g, last, p, 0.022)
			last = p
	g.generate_normals()
	var globes := g.commit()
	globes.surface_set_material(0, iron)
	g.clear()
	g.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var s := SphereMesh.new()
		s.radius = 0.21
		s.height = 0.42
		s.radial_segments = 16
		s.rings = 8
		g.append_from(s, 0, Transform3D(Basis(), Vector3(cos(TAU * k / 3.0) * 0.62, 3.62, sin(TAU * k / 3.0) * 0.62)))
	globes = g.commit(globes)
	globes.surface_set_material(1, globe)
	var l := SurfaceTool.new()
	l.begin(Mesh.PRIMITIVE_TRIANGLES)
	town._bar(l, Vector3(0, -0.3, 0), Vector3(0, 5.6, 0), 0.06)
	town._bar(l, Vector3(0, 5.55, 0), Vector3(1.1, 5.85, 0), 0.04)
	l.generate_normals()
	var plain := l.commit()
	plain.surface_set_material(0, town._paintbox(Color(0.35, 0.36, 0.36), 0.5, 0.5))
	l.clear()
	l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hd := BoxMesh.new()
	hd.size = Vector3(0.62, 0.11, 0.24)
	l.append_from(hd, 0, Transform3D(Basis(Vector3.BACK, 0.25), Vector3(1.35, 5.9, 0)))
	plain = l.commit(plain)
	plain.surface_set_material(1, town._paintbox(Color(0.30, 0.31, 0.32), 0.4, 0.3))
	var old_town: Array[Transform3D] = []
	var rest: Array[Transform3D] = []
	for nm in town.head["streets"]:
		for line in town.head["streets"][nm]:
			var side := 1.0
			var pts: Array[Vector3] = town._along(line, 26.0)
			for i in pts.size() - 1:
				var t := pts[i + 1] - pts[i]
				t.y = 0.0
				if t.length() < 8.0 or Vector2(pts[i].x, pts[i].z).length() > 800.0:
					continue
				side = -side
				var out := t.normalized().cross(Vector3.UP) * side
				var p := pts[i] + t * 0.5 + out * 4.6
				if town.paint(1, 0, p.x, p.z) > 0.6 and town.paint(0, 0, p.x, p.z) < 0.3 and town.paint(0, 1, p.x, p.z) < 0.3 and town.paint(3, 0, p.x, p.z) < 0.1:
					var at := Vector3(p.x, town.height(p.x, p.z), p.z)
					if Vector2(p.x + 20, p.z + 10).length() < 330.0:
						old_town.append(Transform3D(Basis(Vector3.UP, atan2(-out.z, out.x)), at))
					else:
						rest.append(Transform3D(Basis(Vector3.UP, atan2(out.z, -out.x)), at))
	for q in [[-17, 30], [14, 30], [-18, 2], [18, -8], [-14, -30], [16, -38], [-6, -62], [20, 10]]:
		old_town.append(Transform3D(Basis(), ground(q[0], q[1])))
	for q in [[40, -420], [78, -410], [38, -392]]:
		old_town.append(Transform3D(Basis(), ground(q[0], q[1])))
	town._many(globes, old_town, 200.0, 320.0)
	town._many(plain, rest, 200.0, 400.0)


func _furniture() -> void:
	# benches
	for z in [-0.18, -0.06, 0.06, 0.18]:
		box(Vector3(0, 0.44, z), Vector3.RIGHT, Vector3.BACK, Vector3(1.8, 0.045, 0.10), Color(0.45, 0.28, 0.16))
	for h in [0.62, 0.78]:
		box(Vector3(0, h, 0.27), Vector3.RIGHT, Vector3.BACK, Vector3(1.8, 0.10, 0.04), Color(0.45, 0.28, 0.16))
	for x in [-0.72, 0.72]:
		box(Vector3(x, 0, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.07, 0.44, 0.42), Color(0.10, 0.10, 0.10))
		box(Vector3(x, 0.44, 0.29), Vector3.RIGHT, Vector3.BACK, Vector3(0.05, 0.46, 0.04), Color(0.10, 0.10, 0.10))
	var bench := _take_mesh()
	var spots: Array[Transform3D] = []
	for q in [[-12, 14, 1.3], [-12, 32, 1.3], [12, 24, -1.3], [13, 40, -1.3], [-10, -22, 1.4], [14, -26, -1.4], [-4, 36, 3.1], [2, -14, 0.0]]:
		spots.append(Transform3D(Basis(Vector3.UP, q[2]), ground(q[0], q[1])))
	var pond: Dictionary = {}
	for w in town.head["water"]:
		if not w["river"] and w["level"] > 2.0:
			pond = w
	var wet := {}
	for c in pond.get("cells", []):
		wet[Vector2i(int(c[0]), int(c[1]))] = true
	var mid := Vector2.ZERO
	for c: Vector2i in wet:
		mid += Vector2(c.x, c.y) * town.cell - Vector2.ONE * town.half
	mid /= maxf(1.0, wet.size())
	for i in 10:                                         # round the pond, looking at the water
		var d := Vector2.from_angle(TAU * i / 10.0)
		for r in range(20, 110, 2):
			var p := mid + d * r
			var c := Vector2i(int((p.x + town.half) / town.cell), int((p.y + town.half) / town.cell))
			if not wet.has(c) and town.height(p.x, p.y) > pond["level"] + 0.35:
				p += d * 2.5
				spots.append(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), ground(p.x, p.y)))
				break
	town._many(bench, spots, 200.0, 180.0)
	# round stone planters with shrubs
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(b), 0, sin(b))
		st.set_color(Color(0.70, 0.67, 0.61))
		quad(p * 0.72, q * 0.72, q * 0.85 + Vector3.UP * 0.72, p * 0.85 + Vector3.UP * 0.72)
		st.set_color(Color(0.16, 0.11, 0.07))
		tri(Vector3.UP * 0.64, p * 0.82 + Vector3.UP * 0.66, q * 0.82 + Vector3.UP * 0.66)
	var pot := _take_mesh()
	var pots: Array[Transform3D] = []
	var shrubs: Array[Transform3D] = []
	for q in [[-15, 38], [15, 46], [-15, -4], [16, -16], [-13, -40], [10, -50], [-16, 22], [24, 2]]:
		var g := ground(q[0], q[1])
		pots.append(Transform3D(Basis(), g))
		shrubs.append(Transform3D(Basis(Vector3.UP, q[0]).scaled(Vector3.ONE * 0.62), g + Vector3.UP * 0.6))
	town._many(pot, pots, 200.0, 220.0)
	town._many(Trees.bush_mesh("temperate", 0), shrubs, 200.0, 220.0)
	var firs: Array[Transform3D] = []
	for q in [[4, -68, 0.55], [11, -72, 0.45], [-3, -74, 0.5]]:
		firs.append(Transform3D(Basis().scaled(Vector3.ONE * q[2]), ground(q[0], q[1])))
	town._many(Trees.tree_mesh("mountains", 0), firs, 200.0, 500.0)
	_jets(wet, pond)


func _take_mesh() -> Mesh:
	var mi := _finish(false)
	var m := mi.mesh
	mi.queue_free()
	return m


var _jet_at: Array[Vector3] = []


## Three jets in the pond, twelve metres high
func _jets(wet: Dictionary, pond: Dictionary) -> void:
	var best: Array[Vector2i] = []
	for r in [11, 9, 7, 5]:
		for c: Vector2i in wet:
			if best.size() >= 3:
				break
			var ok := true
			for d in [Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r)]:
				ok = ok and wet.has(c + d)
			for b in best:
				ok = ok and (b - c).length() > 6.0
			if ok:
				best.append(c)
	for c in best:
		_jet_at.append(Vector3(c.x * town.cell - town.half, pond["level"], c.y * town.cell - town.half))


func _fountains() -> void:
	for i in _jet_at.size():
		var p := GPUParticles3D.new()
		var m := ParticleProcessMaterial.new()
		var v: float = [15.0, 12.0, 13.2][i % 3]
		m.direction = Vector3.UP
		m.spread = 2.6
		m.initial_velocity_min = v * 0.86
		m.initial_velocity_max = v
		m.gravity = Vector3(0.3, -9.8, 0.1)
		m.scale_min = 0.5
		m.scale_max = 1.5
		var c := Curve.new()
		c.add_point(Vector2(0, 0.35))
		c.add_point(Vector2(1, 1.0))
		var ct := CurveTexture.new()
		ct.curve = c
		m.scale_curve = ct
		p.process_material = m
		p.amount = 1500
		p.lifetime = v * 2.0 / 9.8
		p.preprocess = 3.0
		p.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 15, 8))
		p.visibility_range_end = 420.0
		var q := QuadMesh.new()
		q.size = Vector2(0.30, 0.85)
		var w := StandardMaterial3D.new()
		w.albedo_color = Color(0.95, 0.97, 1.0, 0.5)
		w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		w.billboard_keep_scale = true
		w.roughness = 0.4
		w.albedo_texture = _drop()
		q.material = w
		p.draw_pass_1 = q
		p.position = _jet_at[i] + Vector3.UP * 0.05
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)


func _drop() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t
