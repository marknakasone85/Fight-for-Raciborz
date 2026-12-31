extends Node3D
## The parts of Racibórz built by hand from photos: the parapets and the yellow gateway on the Rynek, the sundial, the
## castle's gatehouse, gallery and well, the lamps, benches and planters, and the fountains in Park Roth.
## Lengths in metres. st = the mesh being built, coloured by vertex.

const Soft := preload("res://scripts/soft.gd")
const Trees := preload("res://scripts/battle/props_trees.gd")
const CREAM := Color(0.86, 0.80, 0.69)
const WOOD := Color(0.36, 0.20, 0.12)
const TILE := Color(0.60, 0.33, 0.25)
const DARK := Color(0.055, 0.05, 0.05)
const BRICK := Color(0.60, 0.42, 0.33)

var town: Node3D
var st := SurfaceTool.new()
var roof := TILE                  # (snow in 1241)


func build() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	if town.old_book in ["1241", "1700"]:  # only the castle's own old parts
		if town.year == 1241:
			roof = Color(0.80, 0.83, 0.88)
		_gatehouse()
		_wall_walk()
		_west_wall()
		_duke_gallery()
		_well()
		_finish(true)
		return
	if town.old_book != "":              # (1648: nothing of today's town out east)
		return
	for p in town.head["parapets"]:
		_parapet(p)
	if town.map != "centre":              # another part of the county: only what comes from its own map, no hand-made town
		if (town.head["parapets"] as Array).size() > 0:
			_finish(true)
		_lamps()
		roofs()
		return
	_gateway()
	_gatehouse()
	_wall_walk()
	_west_wall()
	_duke_gallery()
	_well()
	_prison_tower()
	_court()
	_post()
	_water_tower()
	var jail: Node3D = load("res://scripts/prison.gd").new()          # (it extends this one, so not by its name)
	jail.name = "Prison"
	jail.town = town
	town.add_child(jail)
	jail.build()
	_park()
	_old_theatre()
	_halinka()
	var solid := _finish(true)
	solid.name = "Handmade"
	_sundial()
	_lamps()
	_furniture()
	_fountains()
	roofs()


const LookTex := preload("res://scripts/battle/look.gd")
static var _built: ShaderMaterial
static func built() -> ShaderMaterial:
	if _built == null:                                    # (its grain close to: shaders/built.gdshader)
		_built = ShaderMaterial.new()
		_built.shader = preload("res://shaders/built.gdshader")
		_built.set_shader_parameter("noise_tex", LookTex.noise_texture())
		_built.set_shader_parameter("normal_tex", LookTex.normal_texture())
	return _built


func _finish(collide: bool) -> MeshInstance3D:
	st.generate_normals()
	var m := built()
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
	var soft := Soft.box(o, a, b, u, 0.07)
	if not soft.is_empty():
		for p in soft:
			st.add_vertex(p)
		return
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
	if p[0] == "bands":
		_bands(p)
		return
	if p[0] == "merlons":
		_merlons(p)
		return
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
		if p[0] != "obelisks" or p[7] < 0.9 or p[2] < 25.0 or p[1] > -30.0:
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
		var e := Vector3(maxf(p[1], p[3]), 0, p[4] if p[3] > p[1] else p[2])          # near the corner of the Rynek
		mi.position = e - Vector3.UP.cross(n) * 2.6 + Vector3.UP * (p[5] - 4.3) + n * 0.07
		mi.basis = Basis(Vector3.UP.cross(n), Vector3.UP, n)
		add_child(mi)
		return


## Coloured pilasters from the ground to the eaves, and a cornice
func _bands(p: Array) -> void:
	var a := Vector3(p[1], p[5], p[2])
	var b := Vector3(p[3], p[5], p[4])
	var n := Vector3(p[6], 0, p[7])
	var x := (b - a).normalized()
	var l := a.distance_to(b)
	var trim := Color(p[11], p[12], p[13])
	var k := maxi(1, int(roundf(l / 5.2)))
	for i in k + 1:
		var o := a + x * clampf(l * i / k, 0.4, l - 0.4)
		var foot := ground(o.x, o.z).y + 4.1
		box(Vector3(o.x, foot, o.z) + n * 0.06, x, n, Vector3(0.72, p[5] - foot, 0.14), trim)
	for y in [p[5] - 0.45, ground(a.x, a.z).y + 3.95]:
		box(Vector3(0, y, 0) + Vector3((a.x + b.x) * 0.5, 0, (a.z + b.z) * 0.5) + n * 0.1, x, n, Vector3(l, 0.34, 0.3), trim)


## Battlements: the prison has them on nearly every wall
func _merlons(p: Array) -> void:
	var a := Vector3(p[1], p[5], p[2])
	var b := Vector3(p[3], p[5], p[4])
	var n := Vector3(p[6], 0, p[7])
	var x := (b - a).normalized()
	var l := a.distance_to(b)
	var brick := Color(p[8], p[9], p[10])
	box((a + b) * 0.5 - n * 0.14 - Vector3.UP * 0.35, x, n, Vector3(l + 0.3, 0.3, 0.62), brick.darkened(0.15))
	box((a + b) * 0.5 - n * 0.16, x, n, Vector3(l, 0.45, 0.42), brick)
	var k := maxi(1, int(roundf(l / 1.7)))
	for i in k + 1:
		var o := a + x * clampf(l * i / k, 0.42, maxf(l - 0.42, 0.42)) - n * 0.16 + Vector3.UP * 0.45
		box(o, x, n, Vector3(0.84, 0.75, 0.42), brick)
		box(o + Vector3.UP * 0.75, x, n, Vector3(0.94, 0.1, 0.52), brick.lightened(0.12))


## The court: eight flat columns, a gable over them, steps and a doorway
func _court() -> void:
	var a := Vector3(-56.4, 0, 301.1)
	var b := Vector3(-67.9, 0, 323.2)
	var x := (b - a).normalized()
	var n := Vector3(-x.z, 0, x.x)
	if n.x < 0.0:
		n = -n
	var l := a.distance_to(b)
	var low := 9.1
	var top := low + 18.95
	var cream := Color(0.93, 0.91, 0.86)
	for i in 8:
		var o := a + x * (0.55 + (l - 1.1) * i / 7.0) + n * 0.12
		o.y = low + 5.95
		box(o, x, n, Vector3(1.25, 0.45, 0.42), cream)
		box(o + Vector3.UP * 0.45, x, n, Vector3(0.95, 10.9, 0.32), cream)
		box(o + Vector3.UP * 11.35, x, n, Vector3(1.3, 0.5, 0.46), cream.lightened(0.2))
	var mid := (a + b) * 0.5
	mid.y = top
	box(mid + n * 0.1 - Vector3.UP * 0.9, x, n, Vector3(l + 0.5, 0.9, 0.7), cream)
	box(mid + n * 0.1, x, n, Vector3(l + 1.3, 0.28, 1.5), cream.lightened(0.2))
	var p := mid + n * 0.35 + Vector3.UP * 0.28
	var peak := 3.0
	st.set_color(cream)
	tri(p - x * (l * 0.5 + 0.3), p + x * (l * 0.5 + 0.3), p + Vector3.UP * peak)
	for s: float in [-1.0, 1.0]:                             # the sloping edges, and the roof behind them
		var q := p + x * (l * 0.5 + 0.65) * s + n * 0.45
		var t := p + Vector3.UP * (peak + 0.12) + n * 0.45
		st.set_color(cream.lightened(0.2))
		quad(q, t, t + Vector3.UP * 0.32, q + Vector3.UP * 0.32)
		quad(q, t, t - n * 0.5, q - n * 0.5)
		st.set_color(Color(0.55, 0.57, 0.57))
		quad(q + Vector3.UP * 0.32, t + Vector3.UP * 0.32, t + Vector3.UP * 0.32 - n * 9.0, q + Vector3.UP * 0.32 - n * 9.0)
	_disc(p + Vector3.UP * peak * 0.40 + n * 0.05, x, n, 0.75, cream.darkened(0.18))
	var door := mid
	door.y = town.height(mid.x + n.x, mid.z + n.z)
	for i in 6:
		box(door + n * (0.5 + 0.32 * (5 - i)) - Vector3.UP * 0.35, x, n, Vector3(5.2 + 0.5 * (5 - i), 0.35 + 0.16 * (i + 1), 0.7), Color(0.55, 0.53, 0.49))
	for s: float in [-1.0, 1.0]:
		box(door + x * 1.75 * s + n * 0.55 + Vector3.UP * 0.8, x, n, Vector3(0.6, 3.5, 0.7), cream)
	box(door + n * 0.6 + Vector3.UP * 4.3, x, n, Vector3(4.8, 0.5, 1.0), cream.lightened(0.15))
	box(door + n * 0.12 + Vector3.UP * 0.8, x, n, Vector3(2.7, 3.4, 0.1), Color(0.24, 0.13, 0.08))
	box(door + n * 0.15 + Vector3.UP * 0.8, x, n, Vector3(0.08, 3.4, 0.12), Color(0.12, 0.06, 0.04))


## The post office: pale stone round its two gables and up its corners
func _post() -> void:
	var stone := Color(0.76, 0.71, 0.60)
	var low := 3.7
	var n := Vector3(-0.451, 0, -0.893)
	var x := Vector3(0.893, 0, -0.451)
	for g: Array in [[394.5, 13.2, 146.7, 396.7, 16.4, 145.6, 399.6, 12.2, 144.2], [414.6, 12.6, 136.6, 416.9, 16.4, 135.45, 419.5, 12.3, 134.2]]:
		var a := Vector3(g[0], low + g[1], g[2])
		var t := Vector3(g[3], low + g[4], g[5])
		var b := Vector3(g[6], low + g[7], g[8])
		for e: Array in [[a, t], [t, b]]:                     # steps of stone up both sides of the gable
			for i in 5:
				var q: Vector3 = e[0].lerp(e[1], (i + 0.5) / 5.0)
				box(q + n * 0.08 - Vector3.UP * 0.35, x, n, Vector3(0.78, 0.95, 0.5), stone.darkened(0.04 * (i % 2)))
		box(t + n * 0.08 + Vector3.UP * 0.5, x, n, Vector3(0.7, 0.7, 0.5), stone)
		_cap(t + n * 0.08 + Vector3.UP * 1.2, x, n, 0.42, stone)
		var m := (a + b) * 0.5
		m.y = low + 11.4
		box(m + n * 0.1 - Vector3.UP * 0.25, x, n, Vector3(3.1, 0.22, 0.4), stone)
		for s: float in [-0.72, 0.72]:
			box(m + x * s + n * 0.05, x, n, Vector3(1.3, 2.1, 0.12), stone)
			window(m + x * s + n * 0.10 + Vector3.UP * 0.2, x, n, 0.95, 1.7, Color(0.86, 0.85, 0.80))
		for c: Vector3 in [a, b]:                                # corner stones
			for i in 22:
				var y: float = town.height(c.x, c.z) + 0.2 + i * 0.5
				if y < low + 11.8:
					box(Vector3(c.x, y, c.z) + n * 0.05, x, n, Vector3(0.95 if i % 2 == 0 else 0.6, 0.46, 0.22), stone.darkened(0.03 * (i % 3)))


## The brick water tower on ul. 1 Maja: eight sides, tall blind arches, a wider drum with round windows
func _water_tower() -> void:
	var o := Vector3(-5.4, 7.1, 1197.0)
	var brick := Color(0.50, 0.31, 0.23)
	var ring := func(y0: float, r0: float, y1: float, r1: float, col: Color) -> void:
		st.set_color(col)
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var b := TAU * (i + 1.5) / 8.0
			var p := Vector3(cos(a), 0, sin(a))
			var q := Vector3(cos(b), 0, sin(b))
			quad(o + p * r0 + Vector3.UP * y0, o + q * r0 + Vector3.UP * y0, o + q * r1 + Vector3.UP * y1, o + p * r1 + Vector3.UP * y1)
	ring.call(-12.0, 6.9, 2.2, 6.9, brick.darkened(0.12))
	ring.call(2.2, 6.9, 2.6, 6.3, brick.lightened(0.1))
	ring.call(2.6, 6.3, 21.5, 6.2, brick)
	ring.call(21.5, 6.2, 23.2, 7.0, brick.darkened(0.08))
	ring.call(23.2, 7.15, 23.7, 7.15, brick.lightened(0.12))
	ring.call(23.7, 6.95, 30.6, 6.95, brick)
	ring.call(30.6, 6.95, 31.4, 7.45, brick.darkened(0.1))
	ring.call(31.4, 7.45, 32.5, 7.45, brick.lightened(0.05))
	ring.call(32.5, 7.45, 33.2, 0.1, Color(0.30, 0.30, 0.31))
	for i in 8:
		var a := TAU * (i + 1.0) / 8.0
		var n := Vector3(cos(a), 0, sin(a))
		var x := Vector3(-n.z, 0, n.x)
		var f := o + n * 6.2 * cos(PI / 8.0)
		arch(f + Vector3.UP * 3.4, x, n, 3.3, 14.2, brick.darkened(0.22), 0.10)
		arch(f + Vector3.UP * 3.7, x, n, 2.7, 13.9, brick.darkened(0.05), 0.13)
		for y: float in [6.0, 10.5, 15.0]:
			arch(f + Vector3.UP * y, x, n, 1.25, 1.2, Color(0.62, 0.45, 0.35), 0.16)
			arch(f + Vector3.UP * (y + 0.15), x, n, 0.85, 1.1, DARK, 0.19)
		var d := o + n * 6.95 * cos(PI / 8.0) + Vector3.UP * 27.2
		_disc(d + n * 0.05, x, n, 1.05, Color(0.70, 0.62, 0.50))
		_disc(d + n * 0.08, x, n, 0.80, DARK)
		for k in 6:
			_disc(d + n * 0.11 + x * cos(TAU * k / 6.0) * 0.48 + Vector3.UP * sin(TAU * k / 6.0) * 0.48, x, n, 0.17, Color(0.70, 0.62, 0.50))
		var c := TAU * (i + 0.5) / 8.0
		var q := Vector3(cos(c), 0, sin(c))
		box(o + q * 6.95 + Vector3.UP * 23.7, q, Vector3(-q.z, 0, q.x), Vector3(0.6, 8.6, 0.9), brick.darkened(0.08))
		box(o + q * 7.3 + Vector3.UP * 32.3, q, Vector3(-q.z, 0, q.x), Vector3(0.7, 1.1, 0.9), brick)


## The wall round the prison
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
	st.set_color(roof)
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
	var a := ground(90.0, -412.8)
	var b := ground(90.6, -383.0)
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
	st.set_color(roof)
	quad(a + n * 2.1 + Vector3.UP * 6.35, b + n * 2.1 + Vector3.UP * 6.35, b - n * 1.1 + Vector3.UP * 7.9, a - n * 1.1 + Vector3.UP * 7.9)
	quad(b - n * 1.1 + Vector3.UP * 7.9, a - n * 1.1 + Vector3.UP * 7.9, a - n * 1.4 + Vector3.UP * 6.9, b - n * 1.4 + Vector3.UP * 6.9)


## The other old wall, on the river side of the courtyard
func _west_wall() -> void:
	var a := Vector3(18, 0, -412)
	var b := Vector3(21, 0, -374)
	var x := (b - a).normalized()
	var n := Vector3(x.z, 0, -x.x)
	for i in 12:
		var p := a.lerp(b, (i + 0.5) / 12.0)
		var g := ground(p.x, p.z)
		var h: float = 3.2 + 0.5 * sin(i * 2.1) - 0.09 * i
		box(g - Vector3.UP * 0.5, x, n, Vector3(3.2, h + 0.5, 1.0), BRICK.darkened(0.08 + 0.05 * float(i % 3)))
		box(g + Vector3.UP * h, x, n, Vector3(3.22, 0.14, 1.2), roof.darkened(0.1))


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
	st.set_color(roof)
	quad(a + n * 2.4 + Vector3.UP * 7.5, b + n * 2.4 + Vector3.UP * 7.5, b + Vector3.UP * 8.7, a + Vector3.UP * 8.7)


## The prison tower (1574) with its four turrets, and a stretch of the old town wall
func _prison_tower() -> void:
	var x := Vector3(0.979, 0, 0.203)
	var z := Vector3(-0.203, 0, 0.979)
	var o := ground(8.8, 310.1)
	o.y -= 0.4
	var white := Color(0.91, 0.89, 0.83)
	box(o, x, z, Vector3(8.6, 10.6, 8.6), white)
	box(o + Vector3.UP * 10.6, x, z, Vector3(9.3, 0.22, 9.3), TILE)
	box(o + Vector3.UP * 10.8, x, z, Vector3(8.7, 3.3, 8.7), white)
	box(o + Vector3.UP * 14.1, x, z, Vector3(9.4, 0.25, 9.4), white.darkened(0.1))
	var top := o + Vector3.UP * 14.3
	st.set_color(TILE)
	var c := [top - x * 4.7 - z * 4.7, top + x * 4.7 - z * 4.7, top + x * 4.7 + z * 4.7, top - x * 4.7 + z * 4.7]
	for i in 4:
		tri(c[i], c[(i + 1) % 4], top + Vector3.UP * 2.7)
	for d: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var t := top + x * d.x * 3.95 + z * d.y * 3.95 - Vector3.UP * 0.2
		box(t, x, z, Vector3(1.5, 1.3, 1.5), white)
		box(t + Vector3.UP * 1.3, x, z, Vector3(1.75, 0.14, 1.75), Color(0.25, 0.2, 0.18))
		box(t + Vector3.UP * 1.44, x, z, Vector3(1.3, 1.5, 1.3), white)
		for q: Array in [[x, z], [z, x]]:
			for s: float in [-1.0, 1.0]:
				window(t + Vector3.UP * 1.95 + q[1] * 0.65 * s, q[0], q[1] * s, 0.36, 0.5, DARK)
		spike(t + Vector3.UP * 2.9, x, z, 1.75, 2.5, Color(0.17, 0.16, 0.17))
	for q: Array in [[x, z], [z, x]]:                       # the frieze: little niches under a scalloped edge
		for s: float in [-1.0, 1.0]:
			for i in 7:
				var m: Vector3 = o + Vector3.UP * 11.3 + q[0] * (i - 3) * 1.18 + q[1] * 4.35 * s
				arch(m, q[0], q[1] * s, 0.86, 1.5, white.darkened(0.12), 0.03)
			arch(o + Vector3.UP * 8.0 + q[1] * 4.3 * s, q[0], q[1] * s, 0.8, 1.0, white.darkened(0.18), 0.03)
	var w := o + x * 4.3
	for i in 10:                                            # the wall steps down as it leaves the tower
		var h: float = [7.6, 7.6, 5.6, 5.4, 5.3, 5.3, 5.1, 5.0, 4.2, 3.4][i]
		var g := ground(w.x + x.x * (i * 3.0 + 1.5), w.z + x.z * (i * 3.0 + 1.5))
		box(g - Vector3.UP * 0.4, x, z, Vector3(3.02, h, 1.1), Color(0.60, 0.40, 0.30).darkened(0.06 * float(i % 3)))
		box(g + Vector3.UP * (h - 0.4), x, z, Vector3(3.02, 0.16, 1.4), TILE)
		if i % 2 == 1:
			box(g + Vector3.UP * (h - 2.4), x, z, Vector3(0.22, 0.8, 1.14), DARK)


## Park Roth: the round square on the shore, the wooded islet, the concert shell
func _park() -> void:
	var k: Dictionary = town.head["park"]
	var y: float = maxf(k["level"] + 0.55, town.height(k["square"][0], k["square"][1]) + 0.05)
	var o := Vector3(k["square"][0], y, k["square"][1])
	for i in 40:
		var a := Vector3(cos(TAU * i / 40.0), 0, sin(TAU * i / 40.0))
		var b := Vector3(cos(TAU * (i + 1) / 40.0), 0, sin(TAU * (i + 1) / 40.0))
		var rings := [[0.0, 1.2, Color(0.30, 0.30, 0.31)], [1.2, 3.4, Color(0.55, 0.54, 0.51)], [3.4, 3.9, Color(0.26, 0.26, 0.27)], [3.9, 12.4, Color(0.66, 0.66, 0.65)], [12.4, 13.0, Color(0.50, 0.49, 0.47)]]
		for r in rings:
			st.set_color((r[2] as Color).darkened(0.05 * float(i % 2)))
			quad(o + a * r[0], o + b * r[0], o + b * r[1], o + a * r[1])
		st.set_color(Color(0.45, 0.42, 0.38))
		quad(o + a * 13.0, o + b * 13.0, o + b * 13.0 - Vector3.UP * 3.0, o + a * 13.0 - Vector3.UP * 3.0)
	var c := Vector3(k["isle"][0], k["level"], k["isle"][1])
	for i in 24:
		var a := Vector3(cos(TAU * i / 24.0) * (6.0 + sin(i * 1.7) * 0.7), 0, sin(TAU * i / 24.0) * (4.6 + cos(i * 2.3) * 0.5))
		var j := (i + 1) % 24
		var b := Vector3(cos(TAU * j / 24.0) * (6.0 + sin(j * 1.7) * 0.7), 0, sin(TAU * j / 24.0) * (4.6 + cos(j * 2.3) * 0.5))
		st.set_color(Color(0.27, 0.36, 0.15))
		tri(c + Vector3.UP * 0.62, c + a * 0.82 + Vector3.UP * 0.42, c + b * 0.82 + Vector3.UP * 0.42)
		st.set_color(Color(0.33, 0.27, 0.19))
		quad(c + a * 0.82 + Vector3.UP * 0.42, c + b * 0.82 + Vector3.UP * 0.42, c + b - Vector3.UP * 0.5, c + a - Vector3.UP * 0.5)
	for q in [[-2.4, 0.4, 0.42, 1], [1.7, -0.9, 0.5, 0], [2.6, 1.4, 0.34, 2]]:
		var t := MeshInstance3D.new()
		t.mesh = Trees.tree_mesh("temperate", q[3])
		town.seasonal.append([t, q[3]])
		t.position = c + Vector3(q[0], 0.45, q[1])
		t.scale = Vector3.ONE * q[2]
		add_child(t)
	_twin_towns(o)
	_concert_shell(k["shell"], o)


## The coats of arms of Racibórz's twin towns let into the round square (that's what the town's own plan of the park says it is; which ones lie where is a guess): plain shields in their colours
func _twin_towns(o: Vector3) -> void:
	var arms := [[Color(0.82, 0.10, 0.12), Color(0.95, 0.94, 0.90)], [Color(0.10, 0.24, 0.58), Color(0.95, 0.76, 0.16)], [Color(0.95, 0.76, 0.16), Color(0.07, 0.07, 0.08)], [Color(0.95, 0.94, 0.90), Color(0.10, 0.42, 0.22)],
		[Color(0.10, 0.24, 0.58), Color(0.82, 0.10, 0.12)], [Color(0.07, 0.07, 0.08), Color(0.95, 0.76, 0.16)], [Color(0.82, 0.10, 0.12), Color(0.10, 0.24, 0.58)]]
	for i in arms.size():
		var a := TAU * (i + 0.5) / arms.size()
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var c := o + out * 8.3 + Vector3.UP * 0.012
		st.set_color(Color(0.36, 0.35, 0.34))
		for q in 20:
			tri(c, c + (out * cos(TAU * q / 20.0) + side * sin(TAU * q / 20.0)) * 1.45, c + (out * cos(TAU * (q + 1) / 20.0) + side * sin(TAU * (q + 1) / 20.0)) * 1.45)
		var u := Vector3.UP * 0.010
		for half: float in [-1.0, 1.0]:                       # a shield, parted down the middle
			st.set_color(arms[i][0 if half < 0.0 else 1])
			quad(c + u + out * 0.95, c + u + out * 0.95 + side * 0.80 * half, c + u - out * 0.20 + side * 0.80 * half, c + u - out * 0.20)
			tri(c + u - out * 0.20, c + u - out * 0.20 + side * 0.80 * half, c + u - out * 1.10)


## The concert shell of 2010, on the edge of the round square: a front wall like a gate that follows the square's circle, a half-round wall behind it, a wooden stage with steps, and a light glass roof
## (from the town's description; 25 m2). Its colours, and the rows of seats facing it, are guesses.
func _concert_shell(k: Array, o: Vector3) -> void:
	var c := Vector3(k[0], o.y, k[1])
	var f := Vector3(sin(k[2]), 0, cos(k[2]))                   # towards the middle of the square
	var s := Vector3(f.z, 0, -f.x)
	var wall := Color(0.80, 0.72, 0.60)
	var dark := Color(0.52, 0.42, 0.34)
	var from := o                                               # the circle the front wall follows
	var r := Vector2(c.x - o.x, c.z - o.z).length()
	var ring := func(a: float, rr: float) -> Vector3:
		var d := -f * cos(a) + s * sin(a)
		return from + d * rr
	var wide := 4.6 / r                                         # half as wide as the wall is long, as an angle
	var along: Array[float] = []                                   # along the wall, in metres from its middle: closer together over the opening, so that the arch is round
	for i in 4:
		along.append(lerpf(-4.6, -3.1, i / 3.0))
	for i in range(1, 25):
		along.append(-3.1 * cos(PI * i / 24.0))
	for i in range(1, 4):
		along.append(lerpf(3.1, 4.6, i / 3.0))
	var over := func(m: float) -> float: return 3.35 + 0.95 * sqrt(maxf(0.0, 1.0 - pow(m / 3.1, 2.0)))
	var high := func(m: float) -> float: return 5.3 + 0.5 * cos(m / 4.6 * PI * 0.5)
	for i in along.size() - 1:
		var m0 := along[i]
		var m1 := along[i + 1]
		var a0 := m0 / r
		var a1 := m1 / r
		var open := absf((m0 + m1) * 0.5) < 3.1
		var u0: float = over.call(m0) if open else -0.4
		var u1: float = over.call(m1) if open else -0.4
		var t0: float = high.call(m0)
		var t1: float = high.call(m1)
		for rr: float in [r - 0.22, r + 0.22]:
			st.set_color(wall)
			quad(ring.call(a0, rr) + Vector3.UP * u0, ring.call(a1, rr) + Vector3.UP * u1, ring.call(a1, rr) + Vector3.UP * t1, ring.call(a0, rr) + Vector3.UP * t0)
		st.set_color(dark)
		quad(ring.call(a0, r - 0.30) + Vector3.UP * t0, ring.call(a1, r - 0.30) + Vector3.UP * t1, ring.call(a1, r + 0.30) + Vector3.UP * t1, ring.call(a0, r + 0.30) + Vector3.UP * t0)
		if open:
			quad(ring.call(a0, r - 0.22) + Vector3.UP * u0, ring.call(a1, r - 0.22) + Vector3.UP * u1, ring.call(a1, r + 0.22) + Vector3.UP * u1, ring.call(a0, r + 0.22) + Vector3.UP * u0)
	for e: float in [-1.0, 1.0]:                                # the ends of the wall, and the sides of the opening
		for a: float in [wide * e, 3.1 / r * e]:
			st.set_color(dark)
			quad(ring.call(a, r - 0.22), ring.call(a, r + 0.22), ring.call(a, r + 0.22) + Vector3.UP * 5.3, ring.call(a, r - 0.22) + Vector3.UP * (5.3 if absf(a) > 3.3 / r else 3.6))
	var h := 0.72                                               # the stage: boards, on a low wall, with three steps in front
	var back := func(a: float, rr: float) -> Vector3: return c - f * 0.2 + (s * cos(a) - f * sin(a)) * rr
	for i in 16:
		var a0 := PI * i / 16.0
		var a1 := PI * (i + 1) / 16.0
		st.set_color(Color(0.55, 0.37, 0.22) if i % 2 == 0 else Color(0.50, 0.33, 0.19))
		tri(c - f * 0.2 + Vector3.UP * h, back.call(a0, 3.7) + Vector3.UP * h, back.call(a1, 3.7) + Vector3.UP * h)
		for rr: float in [3.7, 3.95]:                           # the half-round wall behind, plastered in and out
			st.set_color(wall.lightened(0.08) if rr < 3.8 else wall)
			quad(back.call(a0, rr) - Vector3.UP * 0.4, back.call(a1, rr) - Vector3.UP * 0.4, back.call(a1, rr) + Vector3.UP * 4.4, back.call(a0, rr) + Vector3.UP * 4.4)
		st.set_color(dark)
		quad(back.call(a0, 3.62) + Vector3.UP * 4.4, back.call(a1, 3.62) + Vector3.UP * 4.4, back.call(a1, 4.03) + Vector3.UP * 4.4, back.call(a0, 4.03) + Vector3.UP * 4.4)
		st.set_color(Color(0.62, 0.76, 0.82))                      # the glass roof, on steel ribs, sloping back
		if i > 0 and i < 15:
			quad(c + f * 0.1 + s * cos(a0) * 3.6 + Vector3.UP * 4.95, c + f * 0.1 + s * cos(a1) * 3.6 + Vector3.UP * 4.95, back.call(a1, 3.9) + Vector3.UP * 4.5, back.call(a0, 3.9) + Vector3.UP * 4.5)
		beam_(c + f * 0.1 + s * cos(a0) * 3.6 + Vector3.UP * 4.98, back.call(a0, 3.9) + Vector3.UP * 4.53, 0.05, Color(0.30, 0.31, 0.33))
	box(c - f * 0.1 - Vector3.UP * 0.4, s, f, Vector3(7.3, h + 0.39, 0.9), Color(0.56, 0.54, 0.50))
	for i in 3:
		box(c + f * (0.55 + 0.34 * i) - Vector3.UP * 0.4, s, f, Vector3(5.6 - 0.2 * i, h + 0.22 - 0.2 * i, 0.36), Color(0.62, 0.60, 0.56).darkened(0.05 * i))
	for row in 3:                                               # seats in three bows across the square, facing the stage
		var rr := 7.6 + row * 1.9
		for i in 7:
			var a := lerpf(-0.62, 0.62, i / 6.0)
			if i == 3:
				continue                                         # (a way through the middle)
			var d := f * cos(a) + s * sin(a)
			var side := Vector3(-d.z, 0, d.x)
			var at := c + d * rr
			if Vector2(at.x - o.x, at.z - o.z).length() > 12.2:
				continue                                         # (off the paving)
			box(at + Vector3.UP * 0.40, side, d, Vector3(1.42, 0.07, 0.42), Color(0.52, 0.34, 0.20))
			for e: float in [-0.5, 0.5]:
				box(at + side * e, side, d, Vector3(0.10, 0.40, 0.36), Color(0.62, 0.61, 0.58))


func beam_(a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var d := (b - a).normalized()
	var u := d.cross(Vector3.UP).normalized() * w * 0.5
	var v := u.cross(d).normalized() * w * 0.5
	st.set_color(col)
	for q: Array in [[u + v, u - v], [u - v, -u - v], [-u - v, -u + v], [-u + v, u + v]]:
		quad(a + q[0], b + q[0], b + q[1], a + q[1])


## The little open-air theatre by the Oder, north of the town: the government's map has it as an amphitheatre, out of use. Four low rows in a bow, grown over, round a stage (its look is a guess)
func _old_theatre() -> void:
	var c := Vector2(-29.6, -356.6)
	var f := Vector2(-0.97, 0.26).normalized()
	for row in 4:
		var rr := 3.4 + row * 1.15
		var n := 9 + row * 2
		for i in n:
			var a := lerpf(-1.25, 1.25, (i + 0.5) / n)
			var d := f.rotated(a) * -1.0
			var p := c - f * 2.0 + d * rr
			var g := ground(p.x, p.y)
			var out := Vector3(d.x, 0, d.y)
			var tone := Color(0.50, 0.49, 0.45).lerp(Color(0.32, 0.38, 0.22), 0.18 * float(absi(hash([row, i])) % 4))
			box(g - Vector3.UP * 0.5, Vector3(-out.z, 0, out.x), out, Vector3(2.5 * rr / n + 0.04, 0.62 + 0.30 * row, 1.0), tone)
	var st_ := c + f * 2.6
	box(ground(st_.x, st_.y) - Vector3.UP * 0.5, Vector3(-f.y, 0, f.x), Vector3(f.x, 0, f.y), Vector3(6.4, 0.78, 3.4), Color(0.54, 0.52, 0.48))


## "Halinka", the green tank engine that stands on the grass in front of the station
func _halinka() -> void:
	var at := Vector2(392, 196)
	for r in range(0, 60, 2):                                   # the nearest piece of open grass big enough for her
		var found := false
		for i in 16:
			var p := at + Vector2.from_angle(TAU * i / 16.0) * r
			var free := true
			for q in [Vector2.ZERO, Vector2(4.5, 0), Vector2(-4.5, 0), Vector2(0, 4.5), Vector2(0, -4.5), Vector2(3, 3), Vector2(-3, -3), Vector2(3, -3), Vector2(-3, 3)]:
				var a: Color = town.pixel(0, p.x + q.x, p.y + q.y)
				var b: Color = town.pixel(1, p.x + q.x, p.y + q.y)
				free = free and a.r + a.g + a.b + b.r < 0.35 and town.pixel(3, p.x + q.x, p.y + q.y).r < 0.05
			if free:
				at = p
				found = true
				break
		if found:
			break
	town.halinka = at
	var f := Vector3(0.80, 0, -0.60)                             # the way she faces
	var s := Vector3(-f.z, 0, f.x)
	var o := ground(at.x, at.y) + Vector3.UP * 0.12
	var green := Color(0.27, 0.50, 0.25)
	var black := Color(0.09, 0.09, 0.10)
	var red := Color(0.55, 0.14, 0.10)
	for k in [0.75, -0.75]:
		box(o + s * k, f, s, Vector3(12.5, 0.16, 0.12), Color(0.30, 0.22, 0.17))
	for i in 14:
		box(o + f * (i * 0.9 - 5.9) - Vector3.UP * 0.12, s, f, Vector3(2.5, 0.14, 0.24), Color(0.25, 0.20, 0.16))
	var u := o + Vector3.UP * 0.16
	for i in 5:
		for k in [0.78, -0.78]:
			_disc(u + f * (i * 1.32 - 2.5) + s * k + Vector3.UP * 0.56, f, s * signf(k), 0.56, red)
	box(u + Vector3.UP * 1.0, f, s, Vector3(9.6, 0.22, 2.7), red.darkened(0.25))
	for k in [1.42, -1.42]:                                     # rods, and the cylinders in front
		box(u + f * 0.1 + s * k * 0.68 + Vector3.UP * 0.5, f, s, Vector3(5.4, 0.12, 0.07), Color(0.6, 0.6, 0.6))
		box(u + f * 3.75 + s * k * 0.80 + Vector3.UP * 0.35, f, s, Vector3(1.3, 0.85, 0.75), black)
		box(u + f * 1.0 + s * k * 0.70 + Vector3.UP * 1.2, f, s, Vector3(5.6, 1.35, 0.72), green)
	_tube(u + Vector3.UP * 2.25 - f * 1.9, u + Vector3.UP * 2.25 + f * 4.7, 0.86, black)
	_disc(u + Vector3.UP * 2.25 + f * 4.72, s, f, 0.86, black.lightened(0.08))
	_disc(u + Vector3.UP * 2.25 + f * 4.76, s, f, 0.62, Color(0.16, 0.16, 0.17))
	_tube(u + Vector3.UP * 3.0 + f * 3.9, u + Vector3.UP * 4.0 + f * 3.9, 0.30, black)
	for q in [[1.9, 0.42], [0.2, 0.46]]:
		_tube(u + Vector3.UP * 2.9 + f * q[0], u + Vector3.UP * 3.45 + f * q[0], q[1], black)
	box(u + Vector3.UP * 1.2 - f * 3.3, f, s, Vector3(2.7, 2.35, 2.75), green)        # the cab
	box(u + Vector3.UP * 3.55 - f * 3.3, f, s, Vector3(3.1, 0.14, 3.0), black)
	for k in [1.39, -1.39]:
		for e in [-3.85, -2.75]:
			box(u + Vector3.UP * 2.45 + f * e + s * k, f, s, Vector3(0.72, 0.75, 0.03), Color(0.04, 0.05, 0.06))
	box(u + Vector3.UP * 0.75 + f * 5.0, s, f, Vector3(2.7, 0.42, 0.18), red)
	for k in [0.88, -0.88]:                                     # buffers and lamps
		_tube(u + Vector3.UP * 0.95 + f * 5.0 + s * k, u + Vector3.UP * 0.95 + f * 5.55 + s * k, 0.12, black)
		_disc(u + Vector3.UP * 0.95 + f * 5.57 + s * k, s, f, 0.24, Color(0.8, 0.8, 0.78))
		_tube(u + Vector3.UP * 1.55 + f * 4.75 + s * k, u + Vector3.UP * 1.55 + f * 5.0 + s * k, 0.21, green)
		_disc(u + Vector3.UP * 1.55 + f * 5.02 + s * k, s, f, 0.18, Color(0.85, 0.87, 0.85))
	_tube(u + Vector3.UP * 3.35 + f * 4.7, u + Vector3.UP * 3.35 + f * 4.95, 0.22, green)
	_disc(u + Vector3.UP * 3.35 + f * 4.97, s, f, 0.19, Color(0.85, 0.87, 0.85))


func _disc(o: Vector3, x: Vector3, n: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	var y := n.cross(x).normalized()
	for i in 18:
		var a := TAU * i / 18.0
		var b := TAU * (i + 1) / 18.0
		tri(o, o + (x * cos(a) + y * sin(a)) * r, o + (x * cos(b) + y * sin(b)) * r)


func _tube(a: Vector3, b: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	var t := (b - a).normalized()
	var x := t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := t.cross(x)
	for i in 18:
		var p := (x * cos(TAU * i / 18.0) + y * sin(TAU * i / 18.0)) * r
		var q := (x * cos(TAU * (i + 1) / 18.0) + y * sin(TAU * (i + 1) / 18.0)) * r
		quad(a + p, a + q, b + q, b + p)
		tri(b, b + p, b + q)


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
	town.seasonal.append([chest, 0])
	chest.position = ground(56.5, -443.0)
	chest.scale = Vector3.ONE * 0.95
	add_child(chest)


# ------------------------------------------------------------------ lamps, benches, flowers, fountains
## The old town's lamps: a black post with two or three white globes. Elsewhere, a lantern.
func _lamps() -> void:
	var gas: bool = town.house_book != ""                  # 1920 to 1945: cast-iron gas lamps in the old town, plain iron ones on brackets elsewhere
	var iron: StandardMaterial3D = town._paintbox(Color(0.05, 0.055, 0.05), 0.5, 0.4)
	var globe := StandardMaterial3D.new()
	globe.albedo_color = Color(0.92, 0.90, 0.83)
	globe.roughness = 0.25
	town.lamp_glass = globe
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
					if town.new_rynek() and preload("res://scripts/fronts.gd").here(at.x, at.z, 0.8) or town.built_since(at.x, at.z, 0.8) or (not town.fresh.is_empty() and preload("res://scripts/yards.gd").taken(town, at.x, at.z)):
						continue
					if town.map == "centre" and Vector2(p.x + 20, p.z + 10).length() < 330.0:
						old_town.append(Transform3D(Basis(Vector3.UP, atan2(-out.z, out.x)), at))
					else:
						rest.append(Transform3D(Basis(Vector3.UP, atan2(out.z, -out.x)), at))
	for q in [[-17, 30], [14, 30], [-18, 2], [18, -8], [-14, -30], [16, -38], [-6, -62], [20, 10], [40, -420], [78, -410], [38, -392]] if town.map == "centre" else []:
		old_town.append(Transform3D(Basis(), ground(q[0], q[1])))
	town._many(_gas_lamp() if gas else globes, old_town, 200.0, 320.0)
	town._many(_gas_lamp(false) if gas else plain, rest, 200.0, 400.0)


## A gas lamp of about 1900: a fluted cast-iron post with a ladder bar, and a six-sided glass lantern with a little roof. `fine` has a stone foot and rings
func _gas_lamp(fine := true) -> ArrayMesh:
	var iron: StandardMaterial3D = town._paintbox(Color(0.045, 0.055, 0.048), 0.5, 0.4)
	var g := SurfaceTool.new()
	g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := 3.3 if fine else 3.6
	if fine:
		town._bar(g, Vector3(0, -0.3, 0), Vector3(0, 0.18, 0), 0.19)
		town._bar(g, Vector3(0, 0.18, 0), Vector3(0, 0.85, 0), 0.10)
		for y: float in [0.85, 1.6, top - 0.35]:
			town._bar(g, Vector3(0, y, 0), Vector3(0, y + 0.07, 0), 0.085)
	town._bar(g, Vector3(0, -0.3, 0), Vector3(0, top, 0), 0.05)
	town._bar(g, Vector3(-0.32, top - 0.22, 0), Vector3(0.32, top - 0.22, 0), 0.018)          # (the lamplighter leans the ladder on it)
	for i in 6:
		var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
		var b := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0))
		var foot := Vector3(0, top + 0.06, 0)
		var head := Vector3(0, top + 0.56, 0)
		town._bar(g, Vector3(0, top, 0), foot + a * 0.13, 0.014)
		town._bar(g, foot + a * 0.13, head + a * 0.23, 0.014)
		town._bar(g, head + a * 0.23, head + b * 0.23, 0.02)
		town._bar(g, foot + a * 0.13, foot + b * 0.13, 0.014)
		for q: Array in [[a * 0.28, b * 0.28, Vector3(0, 0.24, 0)], [b * 0.28, a * 0.28, Vector3(0, 0.0, 0)]]:          # (the roof, and under it)
			for v: Vector3 in q:
				g.add_vertex(head + v)
	town._bar(g, Vector3(0, top + 0.78, 0), Vector3(0, top + 0.95, 0), 0.03)
	g.generate_normals()
	var m := g.commit()
	iron.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0, iron)
	g.clear()
	g.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
		var b := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0))
		var lo := Vector3(0, top + 0.06, 0)
		var hi := Vector3(0, top + 0.56, 0)
		for v: Vector3 in [lo + a * 0.125, hi + b * 0.225, lo + b * 0.125, lo + a * 0.125, hi + a * 0.225, hi + b * 0.225]:
			g.add_vertex(v)
	g.generate_normals()
	m = g.commit(m)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.86, 0.82, 0.66)
	glass.roughness = 0.2
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(1, glass)
	return m


## Chimneys along the ridges and dormer windows in the old town's roofs
func roofs() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	box(Vector3.ZERO, Vector3.RIGHT, Vector3.BACK, Vector3(0.95, 1.0, 0.62), Color(0.55, 0.36, 0.28))
	box(Vector3.UP, Vector3.RIGHT, Vector3.BACK, Vector3(1.08, 0.12, 0.75), Color(0.50, 0.48, 0.45))
	for x in [-0.25, 0.25]:
		box(Vector3(x, 1.1, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.24, 0.16, 0.24), Color(0.42, 0.25, 0.19))
	var stack := _take_mesh()
	var spots: Array[Transform3D] = []
	for q in town.head["stacks"]:
		if town.pulled_down(q[0], q[2]):
			continue
		spots.append(Transform3D(Basis(Vector3.UP, -q[3]) * Basis().scaled(Vector3(1, 0.7 + q[4], 1)), Vector3(q[0], q[1], q[2])))
	town._many(stack, spots, 240.0, 900.0)
	var front := Color(1, 1, 1)
	st.set_color(front)
	quad(Vector3(-0.72, -0.4, 0.62), Vector3(0.72, -0.4, 0.62), Vector3(0.72, 1.35, 0.62), Vector3(-0.72, 1.35, 0.62))
	tri(Vector3(-0.72, 1.35, 0.62), Vector3(0.72, 1.35, 0.62), Vector3(0, 1.95, 0.62))
	for x in [-0.72, 0.72]:
		quad(Vector3(x, -0.4, 0.62), Vector3(x, 1.35, 0.62), Vector3(x, 1.35, -1.9), Vector3(x, -0.4, -1.9))
	window(Vector3(0, 0.12, 0.62), Vector3.RIGHT, Vector3.BACK, 0.92, 1.12, Color(0.9, 0.9, 0.88))
	var body := _take_mesh()
	st.set_color(front)
	for s: float in [-1.0, 1.0]:
		quad(Vector3(0.92 * s, 1.22, 0.85), Vector3(0, 2.06, 0.85), Vector3(0, 2.06, -3.0), Vector3(0.92 * s, 1.22, -2.2))
	var cap := _take_mesh()
	var at: Array[Transform3D] = []
	var walls := PackedColorArray()
	var tiles := PackedColorArray()
	for q in town.head["dormers"]:
		if town.pulled_down(q[0], q[2]):
			continue
		if town.new_rynek() and q[0] > -16.0 and q[0] < -3.0 and q[2] > 64.0 and q[2] < 94.0:          # (the grey corner house has none: fronts.gd)
			continue
		at.append(Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2])))
		walls.append(Color(q[4], q[5], q[6]).lightened(0.15).srgb_to_linear())
		tiles.append(Color(q[7], q[8], q[9]).srgb_to_linear())
	town._many(body, at, 240.0, 500.0, walls)
	town._many(cap, at, 240.0, 500.0, tiles)


func _furniture() -> void:
	# benches (1920 to 1945: white slats on curled iron legs, with a high back)
	var then: bool = town.house_book != ""
	var wood := Color(0.45, 0.28, 0.16) if not then else Color(0.66, 0.65, 0.58)
	if then:
		for h in [0.94, 1.02]:
			box(Vector3(0, h, 0.33), Vector3.RIGHT, Vector3.BACK, Vector3(1.8, 0.05, 0.03), wood)
		st.set_color(Color(0.06, 0.065, 0.06))
		for x in [-0.72, 0.72]:
			for i in 8:
				var a := PI * i / 8.0
				var b := PI * (i + 1) / 8.0
				town._bar(st, Vector3(x, 0.58 + sin(a) * 0.12, -0.02 - cos(a) * 0.22), Vector3(x, 0.58 + sin(b) * 0.12, -0.02 - cos(b) * 0.22), 0.018)
	for z in [-0.18, -0.06, 0.06, 0.18]:
		box(Vector3(0, 0.44, z), Vector3.RIGHT, Vector3.BACK, Vector3(1.8, 0.045, 0.10), wood)
	for h in [0.62, 0.78]:
		box(Vector3(0, h, 0.27), Vector3.RIGHT, Vector3.BACK, Vector3(1.8, 0.10, 0.04), wood)
	for x in [-0.72, 0.72]:
		box(Vector3(x, 0, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.07, 0.44, 0.42), Color(0.10, 0.10, 0.10))
		box(Vector3(x, 0.44, 0.29), Vector3.RIGHT, Vector3.BACK, Vector3(0.05, 0.46, 0.04), Color(0.10, 0.10, 0.10))
	var bench := _take_mesh()
	var spots: Array[Transform3D] = []
	for q in [] if town.new_rynek() else [[-12, 14, 1.3], [-12, 32, 1.3], [12, 24, -1.3], [13, 40, -1.3], [-10, -22, 1.4], [14, -26, -1.4], [-4, 36, 3.1], [2, -14, 0.0]]:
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
	if town.house_book == "" and not town.new_rynek():    # (1920 to 1945: no planters yet; since 2026: rynek.gd)
		town._many(pot, pots, 200.0, 220.0)
		town._many(Trees.bush_mesh("temperate", 0), shrubs, 200.0, 220.0)
	var firs: Array[Transform3D] = []
	for q in [[4, -68, 0.55], [11, -72, 0.45], [-3, -74, 0.5]]:
		firs.append(Transform3D(Basis().scaled(Vector3.ONE * q[2]), ground(q[0], q[1])))
	town._many(Trees.tree_mesh("mountains", 0), firs, 200.0, 500.0)
	if town.house_book == "":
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
		if Vector2(c.x * town.cell - town.half - town.head["park"]["isle"][0], c.y * town.cell - town.half - town.head["park"]["isle"][1]).length() < 12.0:
			continue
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
