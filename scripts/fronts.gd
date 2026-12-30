extends "res://scripts/brickwork.gd"
## Houses on the Rynek the way the owner's own photographs and film show them (30 December 2026): the sandstone building north of St James's, newer than the map's measurements
## (its outline is in the topographic data of September 2026, its height and windows are read off the photographs); the grey corner house on the way south, with the big pierogi sign on its end wall;
## the front of St James's (white plaster with a stepped brick edge, one tall window and a round one); shop fronts under the flats on the east side.
## /root/Town/Fronts, wherever the map's own houses stand (from 1920 on: the gable; the rest whenever town.new_rynek()). What the signs say is made up: no real firm's name.

const NEW := [Vector2(12.3, -57.6), Vector2(32.2, -50.9), Vector2(43.5, -82.5), Vector2(30.0, -87.3), Vector2(26.6, -86.8)]          # the sandstone building: SW, SE, NE, NW...
const STONE := Color(0.80, 0.71, 0.54)
const PIERS := Color(0.62, 0.39, 0.30)
const SIGNS := "res://art/signs.jpg"


static func here(x: float, z: float, more := 0.0) -> bool:
	var p := Vector2(x, z)
	if Geometry2D.is_point_in_polygon(p, PackedVector2Array(NEW)):
		return true
	if more > 0.0:
		for i in NEW.size():
			if Geometry2D.get_closest_point_to_segment(p, NEW[i], NEW[(i + 1) % NEW.size()]).distance_to(p) < more:
				return true
	return false


## Into the picture of what's solid: for the paths, the small map and the ground
static func mark(town_: Node3D, pic: Image) -> void:
	var k: float = pic.get_width() / (2.0 * town_.half)
	for j in range(int((-88.0 + town_.half) * k), int((-50.0 + town_.half) * k) + 1):
		for i in range(int((12.0 + town_.half) * k), int((44.0 + town_.half) * k) + 1):
			if here((i + 0.5) / k - town_.half, (j + 0.5) / k - town_.half):
				pic.set_pixel(i, j, Color.WHITE)


## St James's in the map's own walls and roofs: only the gable is white, the piers are brick, and the big roof is dark metal. (Every age that uses the map's houses)
static func repaint(b: PackedByteArray, key: String, new_: bool) -> PackedByteArray:
	if not key.right(4) in ["_4_4", "_5_4", "_4_5", "_5_5", "_6_5", "_5_6", "_6_6"]:
		return b
	var c := b.size() / 56
	var v := b.slice(0, c * 12).to_vector3_array()
	var n := b.slice(c * 12, c * 24).to_vector3_array()
	var col := b.slice(c * 40, c * 56).to_color_array()
	var wall := key.begins_with("wall_")
	var any := false
	for t in range(0, c, 3):
		var p := v[t]
		var to := Color(0, 0, 0, 0)
		if p.x > 31.0 and p.x < 75.0 and p.z > -48.5 and p.z < -22.0:
			if wall:
				var gable := p.x > 33.5 and p.x < 35.5 and p.z < -30.9 and p.z > -44.1
				if n[t].x < -0.9 and col[t].r > 0.8 and not gable:                    # (the porch is brick too, white only round its door)
					to = PIERS
			elif absf(col[t].r - 0.62) < 0.02 and absf(col[t].g - 0.63) < 0.02:
				to = Color(0.30, 0.31, 0.305)
			elif absf(col[t].r - 0.53) < 0.02 and (v[t + 1] - p).cross(v[t + 2] - p).length() > 8.0:
				to = Color(0.30, 0.31, 0.305)
		elif new_ and wall and p.x > -42.0 and p.x < -13.0 and p.z > -66.5 and p.z < -45.5 and col[t].r > 0.6:          # the white house on the north-west corner
			to = Color(0.95, 0.95, 0.94)
		elif new_ and wall and p.x < -13.0 and p.x > -70.0 and absf(col[t].r - 0.485) < 0.025 and col[t].g < 0.44 and p.z > -60.0 and p.z < 40.0:          # the dark ones: grey, not brown
			to = Color(0.46, 0.45, 0.445)
		elif new_ and wall and p.x > 28.4 and p.x < 44.5 and p.z > -10.5 and p.z < 10.2 and col[t].r > 0.55:          # the flats with the jeweller's
			to = Color(0.80, 0.70, 0.60)
		if to.r > 0.0:
			any = true
			for i in 3:
				col[t + i] = Color(to.r, to.g, to.b, col[t].a)
	if not any:
		return b
	return b.slice(0, c * 40) + col.to_byte_array()


func build() -> void:
	begin()
	for k: String in ["tile", "render"]:
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		t.set_smooth_group(-1)
		_s[k] = t
	_gable()
	if town.new_rynek():
		_sandstone()
		_grey_corner()
		_shops()
	commit()
	if not town.new_rynek():
		return
	var tile := StandardMaterial3D.new()
	tile.albedo_texture = _slabs()
	tile.uv1_scale = Vector3(1.0 / 7.2, 1.0 / 4.8, 1.0)
	tile.roughness = 0.72
	tile.vertex_color_use_as_albedo = true
	tile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	(get_node("Tile") as MeshInstance3D).mesh.surface_set_material(0, tile)
	var rough := StandardMaterial3D.new()                    # thrown-on plaster, coarse and grey
	rough.albedo_texture = _coarse()
	rough.uv1_scale = Vector3(0.5, 0.5, 1.0)
	rough.roughness = 1.0
	rough.vertex_color_use_as_albedo = true
	rough.vertex_color_is_srgb = true
	rough.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	(get_node("Render") as MeshInstance3D).mesh.surface_set_material(0, rough)


## Slabs of sandstone, each a little different: 12 by 8 of them, 60 by 60 cm
static func _slabs() -> ImageTexture:
	var im := Image.create(384, 256, false, Image.FORMAT_RGB8)
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for j in 8:
		for i in 12:
			var c := STONE.lerp(Color(0.70, 0.57, 0.37), pow(r.randf(), 1.8) * 0.75) * r.randf_range(0.92, 1.05)
			for y in 32:
				var streak := r.randf_range(0.97, 1.03)
				for x in 32:
					im.set_pixel(i * 32 + x, j * 32 + y, c.darkened(0.30) if x == 0 or y == 0 else c * streak * r.randf_range(0.97, 1.03))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func _coarse() -> ImageTexture:
	var r := FastNoiseLite.new()
	r.seed = 4
	r.frequency = 0.09
	r.fractal_octaves = 4
	var im := Image.create(256, 256, false, Image.FORMAT_RGB8)
	for y in 256:
		for x in 256:
			var u := x / 256.0
			var w := y / 256.0
			var a := r.get_noise_2d(x, y) * (1.0 - u) + r.get_noise_2d(x - 256, y) * u          # (so that it repeats without a seam)
			var b := r.get_noise_2d(x, y - 256) * (1.0 - u) + r.get_noise_2d(x - 256, y - 256) * u
			var g := clampf(0.80 + (a * (1.0 - w) + b * w) * 0.75, 0.35, 1.0)
			im.set_pixel(x, y, Color(g, g, g * 0.985))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


## A wall from s0 to s1, d0 to d1 (thick), y0 to y1, with holes in it: [s0, s1, y0, y1]
func holed(what: String, s0: float, s1: float, d0: float, d1: float, y0: float, y1: float, holes: Array, col := Color.WHITE) -> void:
	var ys := [y0, y1]
	for h: Array in holes:
		ys.append_array([clampf(h[2], y0, y1), clampf(h[3], y0, y1)])
	ys.sort()
	for i in ys.size() - 1:
		if ys[i + 1] - ys[i] < 0.01:
			continue
		var mid: float = (ys[i] + ys[i + 1]) * 0.5
		var cut := []
		for h: Array in holes:
			if mid > h[2] and mid < h[3]:
				cut.append(h)
		cut.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var at := s0
		for h: Array in cut:
			if h[0] > at + 0.005:
				slab(what, at, h[0], d0, d1, ys[i], ys[i + 1], col)
			at = maxf(at, h[1])
		if at < s1 - 0.005:
			slab(what, at, s1, d0, d1, ys[i], ys[i + 1], col)


## A flat shape on the front: corners as (s, y), going round
func shape(what: String, d: float, pts: PackedVector2Array, col := Color.WHITE) -> void:
	var t: SurfaceTool = _s[what]
	t.set_color(col)
	var ix := Geometry2D.triangulate_polygon(pts)
	for i in range(0, ix.size(), 3):
		var q := [pts[ix[i]], pts[ix[i + 1]], pts[ix[i + 2]]]
		if (q[1] - q[0]).cross(q[2] - q[0]) < 0.0:          # (all of them facing the street)
			q = [q[0], q[2], q[1]]
		for p: Vector2 in q:
			t.set_uv(Vector2(p.x, -p.y))
			t.add_vertex(p3(p.x, d, p.y))


func _say(text: String, s: float, y: float, d: float, tall: float, col: Color, glow := false) -> void:
	var l := Label3D.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 96
	l.pixel_size = tall / 70.0
	l.modulate = col
	l.outline_size = 0
	l.shaded = not glow
	l.double_sided = false
	l.position = p3(s, d, y)
	l.rotation.y = atan2(-_in.x, -_in.y)
	l.visibility_range_end = 160.0
	add_child(l)


## Turned to look at the front that runs from a to b, with the street on the right hand of somebody walking from b to a
func _turn(a: Vector2, b: Vector2) -> float:
	var d := (b - a).normalized()
	frame(a, d, Vector2(d.y, -d.x))
	return a.distance_to(b)


# ------------------------------------------------------------------ the sandstone building by St James's
func _sandstone() -> void:
	var g: float = INF
	var hi := -INF
	for p: Vector2 in NEW:
		g = minf(g, town.height(p.x, p.y))
		hi = maxf(hi, town.height(p.x, p.y))
	var top := hi + 14.2
	var white := Color(0.88, 0.87, 0.84)
	var frame_ := Color(0.16, 0.16, 0.17)
	var ends := [[NEW[0], NEW[1]], [NEW[1], NEW[2]], [NEW[2], NEW[3]], [NEW[3], NEW[4]], [NEW[4], NEW[0]]]
	for w in 5:
		var long := _turn(ends[w][0], ends[w][1])
		var g0: float = town.height(ends[w][0].x, ends[w][0].y)
		var g1: float = town.height(ends[w][1].x, ends[w][1].y)
		var foot := maxf(g0, g1)
		var holes := []
		if w == 0:                                              # the front: five across; loggias on top, curtains below, shops on the street
			for i in 5:
				var s: float = [1.45, 4.95, 8.45, 11.95, 15.95][i]
				var e := s + (2.25 if i < 4 else 2.0)
				holes.append([s, e, foot + 5.0, foot + 7.75])
				holes.append([s, e, foot + 8.85, foot + 11.75])
				if i == 4:                                          # the last ones are white panels: a lawyer's and a dentist's
					for y: float in [5.0, 8.85]:
						slab("paint", s, e, 0.12, 0.25, foot + y, foot + y + 1.7, white)
						slab("glass", s, e, 0.16, 0.25, foot + y + 1.7, foot + y + 2.95)
						_say("KANCELARIA" if y > 6.0 else "GABINET", s + 1.0, foot + y + 1.1, 0.11, 0.20, Color(0.25, 0.27, 0.30))
						_say("ADWOKACKA" if y > 6.0 else "DENTYSTYCZNY", s + 1.0, foot + y + 0.75, 0.11, 0.20, Color(0.25, 0.27, 0.30))
				else:
					slab("glass", s, e, 0.55, 0.62, foot + 5.0, foot + 7.75)
					slab("paint", s, e, 0.10, 0.18, foot + 5.0, foot + 5.75, white)
					for side: float in [0.0, 1.0]:                    # curtains, drawn aside
						var a := lerpf(s, e, side)
						var m := lerpf(s, e, 0.5)
						shape("soft", 0.42, [Vector2(a, foot + 7.75), Vector2(m, foot + 7.75), Vector2(lerpf(a, m, 0.38), foot + 6.6), Vector2(lerpf(a, m, 0.22), foot + 5.75), Vector2(a, foot + 5.75)], Color(0.86, 0.80, 0.76))
					slab("tile", s - 0.1, e + 0.1, 1.7, 1.8, foot + 8.6, foot + 12.0, Color(0.75, 0.75, 0.75))          # the loggia: set back, a glass door, a glass rail
					slab("glass", s + 0.3, e - 0.7, 1.64, 1.7, foot + 8.95, foot + 11.3)
					slab("paint", s - 0.1, e + 0.1, 0.0, 1.8, foot + 8.70, foot + 8.85, white)
					slab("clear", s, e, 0.08, 0.10, foot + 8.85, foot + 9.85)
					slab("soft", s, e, 0.06, 0.12, foot + 9.85, foot + 9.90, frame_)
				for y: Array in [[5.0, 7.75], [8.85, 11.75]]:         # thin dark frames
					for f: Array in [[s, s + 0.06, y[0], y[1]], [e - 0.06, e, y[0], y[1]], [s, e, y[1] - 0.06, y[1]]]:
						slab("soft", f[0], f[1], 0.04, 0.12, foot + f[2], foot + f[3], frame_)
			for q: Array in [[0.9, 8.6], [9.6, 14.6], [15.7, 20.2]]:
				holes.append([q[0], q[1], g - 1.0, foot + 3.9])
				slab("glass", q[0], q[1], 0.45, 0.55, g - 1.0, foot + 3.9)
				for i in int((q[1] - q[0]) / 1.25) + 1:
					slab("soft", q[0] + i * 1.25, q[0] + i * 1.25 + 0.06, 0.36, 0.45, g - 1.0, foot + 3.9, frame_)
				slab("soft", q[0], q[1], 0.36, 0.45, foot + 2.35, foot + 2.43, frame_)
			slab("paint", 0.9, 8.6, 0.05, 0.36, foot + 2.95, foot + 3.9, Color(0.10, 0.24, 0.62))
			_say("DOMOWNIK", 4.7, foot + 3.42, 0.03, 0.62, Color(0.95, 0.96, 1.0), true)
			slab("paint", 9.6, 14.6, 0.05, 0.36, foot + 2.95, foot + 3.9, white)
			_say("apteka  ·  gabinety", 12.1, foot + 3.42, 0.03, 0.34, Color(0.22, 0.24, 0.28))
			slab("paint", 15.7, 20.2, 0.05, 0.36, foot + 2.95, foot + 3.9, Color(0.16, 0.38, 0.26))
			_say("KWIATY", 17.95, foot + 3.42, 0.03, 0.52, Color(0.97, 0.95, 0.88), true)
		else:                                                   # the other sides: tall windows, three rows
			var many := int((long - 1.2) / 3.5)
			for i in many:
				var s := (long - many * 3.5) * 0.5 + i * 3.5 + 0.65
				for y: Array in [[0.9, 3.4], [5.0, 7.75], [8.85, 11.75]]:
					holes.append([s, s + 2.2, foot + y[0], foot + y[1]])
					slab("glass", s, s + 2.2, 0.22, 0.30, foot + y[0], foot + y[1])
					for f: Array in [[s, s + 0.06, y[0], y[1]], [s + 2.14, s + 2.2, y[0], y[1]], [s + 1.07, s + 1.13, y[0], y[1]], [s, s + 2.2, y[1] - 0.06, y[1]]]:
						slab("soft", f[0], f[1], 0.14, 0.22, foot + f[2], foot + f[3], frame_)
		holed("tile", 0.0, long, 0.0, 0.5, g - 1.0, top, holes)
		slab("soft", -0.03, long + 0.03, -0.04, 0.55, top, top + 0.07, Color(0.55, 0.52, 0.46))
	frame(Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN)          # the flat roof, behind the parapet, and what stands on it
	var roof := PackedVector2Array(NEW)
	var ix := Geometry2D.triangulate_polygon(roof)
	var t: SurfaceTool = _s["paint"]
	t.set_color(Color(0.36, 0.36, 0.37))
	for i: int in ix:
		t.set_uv(Vector2.ZERO)
		t.add_vertex(Vector3(roof[i].x, top - 0.9, roof[i].y))
	for q: Array in [[24.0, -64.0, 2.2, 1.1], [30.0, -72.0, 1.6, 1.4], [33.5, -79.0, 2.6, 1.0]]:
		slab("paint", q[0] - q[2] * 0.5, q[0] + q[2] * 0.5, q[1] - 0.8, q[1] + 0.8, top - 0.9, top - 0.9 + q[3], Color(0.72, 0.73, 0.74))


# ------------------------------------------------------------------ the grey corner house, and its signs
const S_CORNER := Vector2(-8.1, 93.2)
const N_CORNER := Vector2(-3.5, 66.8)
const W_END := Vector2(-14.6, 92.1)

func _grey_corner() -> void:
	var grey := Color(0.60, 0.595, 0.575)
	var pale := Color(0.74, 0.735, 0.72)
	var long := _turn(S_CORNER, N_CORNER)
	var g := minf(town.height(-8.1, 93.2), town.height(-3.5, 66.8))
	var foot := maxf(town.height(-8.1, 93.2), town.height(-3.5, 66.8))
	var top := 25.4
	var holes := []
	var red := Color(0.56, 0.32, 0.25)
	var n := 13
	var step := (long - 5.9) / n
	for y: Array in [[4.5, 6.45], [8.5, 10.4]]:
		for i in n:
			var s := 5.5 + i * step
			holes.append([s, s + step * 0.56, foot + y[0], foot + y[1]])
			slab("glass", s, s + step * 0.56, -0.05, -0.02, foot + y[0], foot + y[1])
			for f: Array in [[s, s + 0.09, y[0], y[1]], [s + step * 0.56 - 0.09, s + step * 0.56, y[0], y[1]], [s, s + step * 0.56, y[1] - 0.09, y[1]], [s, s + step * 0.56, y[0], y[0] + 0.09], [s, s + step * 0.56, y[1] - 0.55, y[1] - 0.49]]:
				slab("soft", f[0], f[1], -0.10, -0.04, foot + f[2], foot + f[3], Color(0.92, 0.92, 0.90))
			slab("brick", s + step * 0.56, s + step, -0.21, -0.17, foot + y[0], foot + y[1], Color(1.7, 1.45, 1.35))
		slab("soft", 5.4, long - 0.35, -0.27, -0.10, foot + y[0] - 0.10, foot + y[0], pale)          # the sill, all along
	holes.append([1.75, 2.10, foot + 3.5, foot + 11.6])         # the stairs' tall slit of a window
	slab("glass", 1.75, 2.10, -0.06, -0.02, foot + 3.5, foot + 11.6)
	slab("soft", 1.70, 1.78, -0.24, -0.05, foot + 3.5, foot + 11.6, pale)
	holed("render", 4.9, long + 0.18, -0.18, 0.0, foot + 3.35, top, holes, grey)
	holed("render", -0.18, 4.9, -0.42, 0.0, foot + 2.55, top + 0.95, [[1.75, 2.10, foot + 3.5, foot + 11.6]], grey)
	var shops := [[0.55, 1.95, g - 0.6, foot + 2.3]]
	for i in 6:
		var s := 6.2 + i * 3.45
		shops.append([s, s + 2.0, foot + 0.55, foot + 2.85])
		slab("glass", s, s + 2.0, -0.05, -0.02, foot + 0.55, foot + 2.85)
		slab("paint", s, s + 2.0, -0.09, -0.05, foot + 2.2, foot + 2.85, Color(0.70, 0.10, 0.11))
		_say("OKAZJA!", s + 1.0, foot + 2.52, -0.10, 0.24, Color(1, 1, 1))
		for f: Array in [[s, s + 0.07], [s + 0.97, s + 1.03], [s + 1.93, s + 2.0]]:
			slab("soft", f[0], f[1], -0.12, -0.05, foot + 0.55, foot + 2.2, Color(0.90, 0.89, 0.86))
	slab("glass", 0.55, 1.95, -0.06, -0.02, g - 0.6, foot + 2.3)
	holed("paint", -0.14, long + 0.14, -0.14, 0.0, g - 0.6, foot + 3.35, shops, pale)
	slab("paint", 4.9, long + 0.20, -0.26, 0.0, foot + 3.25, foot + 3.40, Color(0.80, 0.79, 0.77))
	slab("paint", 0.2, 2.6, -1.1, 0.0, foot + 2.45, foot + 2.58, Color(0.45, 0.45, 0.45))          # a little roof over the stairs' door
	for y: Array in [[top, 4.9, long + 0.6, -0.55], [top + 0.95, -0.55, 5.0, -0.75]]:                   # eaves
		slab("paint", y[1], y[2], y[3], 0.1, y[0], float(y[0]) + 0.16, Color(0.66, 0.65, 0.62))
	bar("soft", p3(4.75, -0.50, top + 0.8), p3(4.75, -0.50, foot + 3.4), 0.055, Color(0.33, 0.17, 0.13))          # the downpipe
	bar("soft", p3(long - 1.2, -0.3, top), p3(long - 1.2, -0.3, top + 5.0), 0.035, Color(0.5, 0.5, 0.5))          # a flagpole
	_say("DELIKATESY", long - 4.6, foot + 3.95, -0.34, 0.95, Color(0.62, 0.82, 1.0), true)
	slab("soft", long - 8.2, long - 1.0, -0.29, -0.24, foot + 3.60, foot + 3.68, Color(0.4, 0.42, 0.45))
	# the end wall: three big signs one over the other
	long = _turn(W_END, S_CORNER)
	foot = maxf(town.height(-8.1, 93.2), town.height(-14.6, 92.1))
	slab("render", 0.0, long + 0.18, -0.18, 0.0, foot + 1.55, top + 0.95, grey)
	slab("paint", 0.0, long + 0.22, -0.22, 0.0, g - 0.6, foot + 1.55, pale)
	slab("paint", -0.3, long + 0.55, -0.6, 0.1, top + 0.95, top + 1.06, Color(0.66, 0.65, 0.62))
	var pic: Texture2D = load(SIGNS) if ResourceLoader.exists(SIGNS) else null
	var at := 0.0
	for q: Array in [[1.8, 5.0, 0.0, 0.5], [7.15, 2.5, 0.5, 0.75], [9.95, 2.5, 0.75, 1.0]]:          # how high, how tall, which part of the picture
		var y0: float = foot + q[0]
		var y1: float = y0 + q[1]
		slab("paint", 0.65, 5.85, -0.29, -0.18, y0, y1, Color(0.80, 0.80, 0.80))
		if pic:
			var m := StandardMaterial3D.new()
			m.albedo_texture = pic
			m.roughness = 0.45
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_normal(Vector3(-_in.x, 0, -_in.y))
			for c: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
				st.set_uv(Vector2(c.x, lerpf(q[3], q[2], c.y)))
				st.add_vertex(p3(0.71 + c.x * 5.08, -0.31, lerpf(y0 + 0.06, y1 - 0.06, c.y)))
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.mesh.surface_set_material(0, m)
			add_child(mi)
		at += 1.0


# ------------------------------------------------------------------ the front of St James's
func _gable() -> void:
	var long := _turn(Vector2(33.6, -31.0), Vector2(35.4, -44.0))          # (from the south corner: looking at it, the north is on the left)
	frame(Vector2(35.4, -44.0), (Vector2(33.6, -31.0) - Vector2(35.4, -44.0)).normalized(), Vector2(0.990, 0.137))
	var a := Vector2(0.0, 27.1)
	var top := Vector2(6.95, 38.35)
	var b := Vector2(long, 28.0)
	var white := Color(0.90, 0.88, 0.83)
	var d := -0.09
	shape("paint", d, [Vector2(0.02, 15.6), Vector2(long - 0.02, 15.6), b, top, a], white)
	slab("paint", 0.02, 3.9, d, 0.0, 11.2, 15.6, white)
	slab("paint", 9.25, long - 0.02, d, 0.0, 11.2, 15.6, white)
	var red := Color(1.75, 1.45, 1.35)
	for q: Array in [[a, top], [b, top]]:                      # brick up both slopes: a broad band, and steps along its inner edge
		var from: Vector2 = q[0]
		var to: Vector2 = q[1]
		var along := (to - from).normalized()
		var inward := Vector2(-along.y, along.x)
		if inward.y > 0.0:
			inward = -inward
		shape("brick", d - 0.10, [from + inward * -0.05, to, to + Vector2(0, -1.5), from + Vector2(0, -1.5)], red)
		var n := int(absf(to.x - from.x) / 0.62)
		for i in n:
			var x := lerpf(from.x, to.x, (i + 0.5) / n)
			var y := lerpf(from.y, to.y, (i + 0.5) / n) - 1.45
			slab("brick", x - 0.16, x + 0.16, d - 0.11, d, y - 0.62, y + 0.3, red)
		for k in 14:                                             # the coping, stone
			var p := from.lerp(to, k / 14.0)
			var e := from.lerp(to, (k + 1) / 14.0)
			bar("soft", p3(p.x, -0.12, p.y + 0.06), p3(e.x, -0.12, e.y + 0.06), 0.17, Color(0.66, 0.63, 0.56))
	slab("paint", top.x - 0.45, top.x + 0.45, -0.30, 0.35, 37.2, 39.4, Color(0.66, 0.63, 0.56))
	bar("soft", p3(top.x, 0.0, 39.4), p3(top.x, 0.0, 41.3), 0.035, Color(0.12, 0.12, 0.12))
	bar("soft", p3(top.x - 0.42, 0.0, 40.75), p3(top.x + 0.42, 0.0, 40.75), 0.035, Color(0.12, 0.12, 0.12))
	bar("soft", p3(top.x - 0.27, 0.0, 41.02), p3(top.x + 0.27, 0.0, 41.02), 0.03, Color(0.12, 0.12, 0.12))
	var ring := func(r: float, c: Vector2) -> PackedVector2Array:
		var p := PackedVector2Array()
		for i in 28:
			p.append(c + Vector2(cos(TAU * i / 28.0), sin(TAU * i / 28.0)) * r)
		return p
	var c := Vector2(top.x, 31.7)
	shape("brick", d - 0.05, ring.call(1.32, c), red)
	shape("soft", d - 0.08, ring.call(0.86, c), Color(0.50, 0.44, 0.34))
	shape("glass", d - 0.10, ring.call(0.72, c))
	for i in 6:
		var o := Vector2(cos(TAU * i / 6.0), sin(TAU * i / 6.0))
		bar("soft", p3(c.x, d - 0.12, c.y), p3(c.x + o.x * 0.74, d - 0.12, c.y + o.y * 0.74), 0.035, Color(0.50, 0.44, 0.34))
	var arch := func(w: float, y0: float, y1: float) -> PackedVector2Array:          # a pointed window
		var p := PackedVector2Array([Vector2(top.x - w, y0), Vector2(top.x + w, y0)])
		for i in 9:
			var k := i / 8.0
			p.append(Vector2(top.x + w * (1.0 - k * k), y1 - 1.7 * w + 1.7 * w * sin(k * PI / 2)))
		for i in range(7, -1, -1):
			var k := i / 8.0
			p.append(Vector2(top.x - w * (1.0 - k * k), y1 - 1.7 * w + 1.7 * w * sin(k * PI / 2)))
		return p
	shape("brick", d - 0.05, arch.call(1.35, 19.2, 29.6), red)
	shape("soft", d - 0.08, arch.call(0.82, 19.5, 28.9), Color(0.50, 0.44, 0.34))
	shape("glass", d - 0.10, arch.call(0.66, 19.7, 28.6))
	bar("soft", p3(top.x, d - 0.12, 19.6), p3(top.x, d - 0.12, 27.7), 0.05, Color(0.50, 0.44, 0.34))
	for i in 7:
		bar("soft", p3(top.x - 0.66, d - 0.11, 20.6 + i * 1.0), p3(top.x + 0.66, d - 0.11, 20.6 + i * 1.0), 0.018, Color(0.10, 0.10, 0.10))


# ------------------------------------------------------------------ shop fronts under the flats on the east side
func _shops() -> void:
	var a := Vector2(33.4, -10.3)
	var b := Vector2(28.7, 6.5)
	var long := _turn(b, a)                                  # (looking at it from the square: from the right to the left)
	frame(a, (b - a).normalized(), Vector2(0.963, 0.269))
	var foot := maxf(town.height(a.x, a.y), town.height(b.x, b.y))
	var g := minf(town.height(a.x, a.y), town.height(b.x, b.y)) - 0.3
	for q: Array in [[0.35, 4.9, "GWIAZDA", Color(0.42, 0.45, 0.36), Color(0.90, 0.84, 0.62)], [5.1, 12.4, "JUBILER", Color(0.035, 0.12, 0.09), Color(0.96, 0.95, 0.90)], [12.6, 17.1, "OPTYK", Color(0.78, 0.76, 0.72), Color(0.12, 0.22, 0.42)]]:
		var s0: float = q[0]
		var s1: float = q[1]
		slab("glass", s0 + 0.1, s1 - 0.1, -0.10, -0.03, g, foot + 2.55)
		slab("paint", s0, s1, -0.22, 0.0, foot + 2.55, foot + 3.35, q[3])
		slab("paint", s0, s1, -0.16, 0.0, g, foot + 0.42, q[3])
		var n := int((s1 - s0) / 1.5)
		for i in n + 1:
			var s := lerpf(s0, s1 - 0.12, float(i) / n)
			slab("paint", s, s + 0.12, -0.16, 0.0, g, foot + 2.55, q[3])
		_say(q[2], (s0 + s1) * 0.5, foot + 2.95, -0.24, 0.52, q[4], true)
	slab("paint", 0.2, 17.2, -0.55, 0.0, foot + 3.35, foot + 3.47, Color(0.70, 0.69, 0.66))
