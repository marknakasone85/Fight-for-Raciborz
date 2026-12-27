extends SceneTree
## Makes art/heads/*.res out of the people of Cryptid Forest (art/people there: MakeHuman's free human, CC0; art/heads/LICENSE.md):
##   godot --headless --path . --script tools/heads.gd -- /path/to/cryptid-forest [hank mae ...]
## One mesh and one picture for a whole head (skin, brows, lashes, hair, eyes), so it's drawn in one go. How it blinks and opens its mouth is in CUSTOM0 and CUSTOM1 (shaders/head.gdshader does it), COLOR says what's what:
## red 0 skin, 0.25 brow, 0.5 lash, 0.75 hair, 1 eye; green where a beard grows. Metres from the bottom of the head like face.gd's, the eyes in the same place.
const EYE := Vector3(0.0, 0.1635, -0.0850)
const LOW := -0.115
const SIZE := 1024
const OUT := "res://art/heads"
## Whose hair: those who wear a cap over there have theirs cut off under it, so they borrow somebody's who hasn't
const HAIR := {"you0": "danny", "hank": "leo", "wade": "danny", "earl": "leo", "silas": "danny", "dell": "leo", "you2": "ben", "you1": "ruth", "sheriff": "opal", "jo": "maya", "you3": "maya"}

var _dir := ""
var _beard := PackedFloat32Array()


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0].path_join("art/people/")
	DirAccess.make_dir_recursive_absolute(OUT)
	var who: Array = Array(args.slice(1))
	if who.is_empty():
		for f in DirAccess.get_files_at(_dir):
			if f.begins_with("pp_") and f.ends_with("_face.res") and f != "pp_danny_face.res":
				who.append(f.trim_prefix("pp_").trim_suffix("_face.res"))
	_beard = _where_beards_grow()
	for w: String in who:
		_head(w)
	quit()


## Every head is the same net of corners pulled into another shape, so the beard drawn on one of them fits them all
func _where_beards_grow() -> PackedFloat32Array:
	var m: ArrayMesh = load(_dir + "pp_hank_face.res")
	var skin: Array = m.surface_get_arrays(0)
	var out := PackedFloat32Array()
	out.resize(skin[0].size())
	for s in m.get_surface_count():
		if m.surface_get_name(s) == "beard":
			var a: Array = m.surface_get_arrays(s)
			var near := {}
			for i in a[0].size():
				near[(a[0][i] as Vector3).snappedf(0.0005)] = (a[Mesh.ARRAY_COLOR][i] as Color).r
			for i in skin[0].size():
				out[i] = near.get((skin[0][i] as Vector3).snappedf(0.0005), 0.0)
	return out


func _pic(n: String) -> Image:
	var im: Image = (load(_dir + n + ".res") as Texture2D).get_image()
	if im.is_compressed():
		im.decompress()
	im.clear_mipmaps()
	im.convert(Image.FORMAT_RGBA8)
	return im


func _head(who: String) -> void:
	var face: ArrayMesh = load(_dir + "pp_%s_face.res" % who)
	var body: ArrayMesh = load(_dir + "pp_%s_body.res" % who)
	var eyes: ArrayMesh = load(_dir + "pp_%s_eyes.res" % who)
	var info: Dictionary = body.get_meta("info")
	var el := Vector3(info["eyes"]["l"][0], info["eyes"]["l"][1], info["eyes"]["l"][2])
	var er := Vector3(info["eyes"]["r"][0], info["eyes"]["r"][1], info["eyes"]["r"][2])
	var move := EYE - (el + er) * 0.5
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var B := PackedFloat32Array()          # shut eyes
	var O := PackedFloat32Array()          # open mouth
	var I := PackedInt32Array()
	var atlas := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var hair_avg := Color(0.3, 0.2, 0.1)
	var skin_avg := Color(0.8, 0.6, 0.5)
	var list: Array = []
	for s in face.get_surface_count():
		if face.surface_get_name(s) != "beard":
			list.append([face, s, face.surface_get_name(s), Vector3.ZERO])
	for s in body.get_surface_count():
		if body.surface_get_name(s) == "hair" and not HAIR.has(who):
			list.append([body, s, "hair", Vector3.ZERO])
	var lent: Dictionary = {}
	if HAIR.has(who):
		var b2: ArrayMesh = load(_dir + "pp_%s_body.res" % HAIR[who])
		lent = b2.get_meta("info")
		for s in b2.get_surface_count():
			if b2.surface_get_name(s) == "hair":
				list.append([b2, s, "hair", Vector3.ZERO])
	for s in 2:
		list.append([eyes, s, "eye", el if s == 0 else er])
	for q: Array in list:
		var m: ArrayMesh = q[0]
		var part: String = q[2]
		var a: Array = m.surface_get_arrays(q[1])
		if part == "hair" and not lent.is_empty():
			a[0] = _fit(a[0], load(_dir + "pp_%s_face.res" % HAIR[who]), face)
		var shapes: Array = m.surface_get_blend_shape_arrays(q[1]) if m == face else []
		var tex: Image = _pic(str((lent if part == "hair" and not lent.is_empty() else info)["tex"][{"eye": "eye_l"}.get(part, part)]))
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var ok := true
			for k in 3:
				if (a[0][idx[t + k]] as Vector3).y + move.y + (q[3] as Vector3).y < (LOW if part == "skin" else -0.30):
					ok = false
			if ok and part == "eye":                                 # (the clear shell over the iris would be drawn solid: black eyes from close by, 27 December 2026)
				var see := 0.0
				for k in 3:
					var uv: Vector2 = (a[Mesh.ARRAY_TEX_UV][idx[t + k]] as Vector2).clamp(Vector2.ZERO, Vector2.ONE)
					see = maxf(see, tex.get_pixelv(Vector2i(uv * Vector2(tex.get_size() - Vector2i.ONE))).a)
				ok = see > 0.5
			if ok:
				keep.append_array(idx.slice(t, t + 3))
		var at: PackedVector2Array
		match part:
			"skin":
				at = _islands(a, keep, tex, atlas, move)
				skin_avg = _average(a, keep, tex, move)
			"hair":
				at = _cell(a, tex, atlas, Rect2i(0, 0, 512, 512))
				hair_avg = _mean(tex)
			"brow": at = _cell(a, tex, atlas, Rect2i(512, 0, 256, 256))
			"lash": at = _cell(a, tex, atlas, Rect2i(768, 0, 256, 256))
			"eye": at = _cell(a, tex, atlas, Rect2i(512, 256, 256, 256))
		var code: float = {"skin": 0.0, "brow": 0.25, "lash": 0.5, "hair": 0.75, "eye": 1.0}[part]
		var to := {}
		for i: int in keep:
			if not to.has(i):
				to[i] = V.size()
				var v: Vector3 = a[0][i] + q[3] + move
				if part == "skin" and v.y < 0.05 and (v.z > -0.045 or v.y < -0.02):                       # the neck goes down into the collar and no wider
					var r := Vector2(v.x, v.z - 0.012)
					var most := lerpf(0.076, 0.054, clampf((0.05 - v.y) / 0.07, 0.0, 1.0))
					if r.length() > most:
						r = r.normalized() * most
						v = Vector3(r.x, v.y, r.y + 0.012)
				V.append(v)
				N.append(a[1][i])
				U.append(at[i])
				C.append(Color(code, _beard[i] if part == "skin" and a[0].size() == _beard.size() else 0.0, 0.0, 1.0))
				var b := Vector3.ZERO
				var o := Vector3.ZERO
				if shapes.size() > 1:
					b = shapes[0][0][i]
					o = shapes[1][0][i]
				B.append_array([b.x, b.y, b.z, 0.0])
				O.append_array([o.x, o.y, o.z, 0.0])
			I.append(to[i])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_CUSTOM0] = B
	arr[Mesh.ARRAY_CUSTOM1] = O
	arr[Mesh.ARRAY_INDEX] = I
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, null, "", (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	im.generate_lods(50.0, 60.0, [])
	var mesh := im.get_mesh()
	mesh.set_meta("skin", skin_avg)
	mesh.set_meta("hair", hair_avg)
	mesh.set_meta("girl", bool(info.get("girl", false)))
	mesh.set_meta("age", float(info.get("age", 30.0)))
	ResourceSaver.save(mesh, "%s/%s.res" % [OUT, who], ResourceSaver.FLAG_COMPRESS)
	atlas.generate_mipmaps()
	var tx := PortableCompressedTexture2D.new()
	tx.keep_compressed_buffer = true
	tx.create_from_image(atlas, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY, false, 0.86)
	ResourceSaver.save(tx, "%s/%s_pic.res" % [OUT, who])
	atlas.save_png("/tmp/atlas_%s.png" % who) if OS.has_environment("SHOW") else null
	print("%-8s %d corners, %d triangles, %d steps further off, skin %s hair %s" % [who, V.size(), I.size() / 3, im.get_surface_lod_count(0), skin_avg.to_html(false), hair_avg.to_html(false)])


## Hair from one head onto another: every corner stays as far from the skin under it (the same place in the skin's picture is the same place on every head)
func _fit(hair: PackedVector3Array, from: ArrayMesh, to: ArrayMesh) -> PackedVector3Array:
	var a: Array = from.surface_get_arrays(0)
	var b: Array = to.surface_get_arrays(0)
	var there := {}
	for i in b[0].size():
		there[(b[Mesh.ARRAY_TEX_UV][i] as Vector2).snappedf(0.0005)] = b[0][i]
	var src := PackedVector3Array()
	var dst := PackedVector3Array()
	var top := -9.0
	for v: Vector3 in a[0]:
		top = maxf(top, v.y)
	for i in a[0].size():
		var k := (a[Mesh.ARRAY_TEX_UV][i] as Vector2).snappedf(0.0005)
		if there.has(k) and a[0][i].y > top - 0.30:
			src.append(a[0][i])
			dst.append(there[k])
	var out := PackedVector3Array()
	for v: Vector3 in hair:
		var best := [[9.0, 0], [9.0, 0], [9.0, 0], [9.0, 0], [9.0, 0], [9.0, 0]]
		for i in src.size():
			var d := v.distance_squared_to(src[i])
			if d < best[5][0]:
				best[5] = [d, i]
				best.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		var move := Vector3.ZERO
		var sum := 0.0
		for q: Array in best:
			var w: float = 1.0 / (sqrt(q[0]) + 0.004)
			move += (dst[q[1]] - src[q[1]]) * w
			sum += w
		out.append(v + move / sum)
	return out


func _cell(a: Array, tex: Image, atlas: Image, r: Rect2i) -> PackedVector2Array:
	var im := tex.duplicate() as Image
	if im.get_size() != r.size:
		im.resize(r.size.x, r.size.y, Image.INTERPOLATE_LANCZOS)
	im.fix_alpha_edges()
	atlas.blit_rect(im, Rect2i(Vector2i.ZERO, r.size), r.position)
	var out := PackedVector2Array()
	for u: Vector2 in a[Mesh.ARRAY_TEX_UV]:
		out.append((Vector2(r.position) + Vector2(clampf(u.x, 0.004, 0.996), clampf(u.y, 0.004, 0.996)) * Vector2(r.size)) / SIZE)
	return out


func _mean(tex: Image) -> Color:
	var sum := Vector3.ZERO
	var n := 0.0
	for y in range(0, tex.get_height(), 7):
		for x in range(0, tex.get_width(), 7):
			var c := tex.get_pixel(x, y)
			if c.a > 0.5:
				sum += Vector3(c.r, c.g, c.b)
				n += 1.0
	sum /= maxf(n, 1.0)
	return Color(sum.x, sum.y, sum.z)


## The colour of the cheeks: what the hands are made to match
func _average(a: Array, keep: PackedInt32Array, tex: Image, move: Vector3) -> Color:
	var sum := Vector3.ZERO
	var n := 0.0
	for i: int in keep:
		var v: Vector3 = a[0][i] + move
		if v.y > 0.09 and v.y < 0.14 and v.z < -0.05 and absf(v.x) > 0.03 and a[1][i].z < -0.2:
			var c := tex.get_pixelv(Vector2i((a[Mesh.ARRAY_TEX_UV][i] as Vector2) * Vector2(tex.get_size() - Vector2i.ONE)))
			sum += Vector3(c.r, c.g, c.b)
			n += 1.0
	sum /= maxf(n, 1.0)
	return Color(sum.x, sum.y, sum.z)


## The skin's picture is of a whole body: only the pieces a head needs go in, the face as large as it was, the inside of the mouth small
func _islands(a: Array, keep: PackedInt32Array, tex: Image, atlas: Image, move: Vector3) -> PackedVector2Array:
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var up := PackedInt32Array(range(uv.size()))
	var root := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for t in range(0, keep.size(), 3):
		up[root.call(keep[t])] = root.call(keep[t + 1])
		up[root.call(keep[t + 1])] = root.call(keep[t + 2])
	var box := {}
	for i: int in keep:
		var r: int = root.call(i)
		box[r] = (box[r] as Rect2).expand(uv[i]) if box.has(r) else Rect2(uv[i], Vector2.ZERO)
	var size := Vector2(tex.get_size())
	var big := -1
	for r: int in box:
		if big < 0 or (box[r] as Rect2).get_area() > (box[big] as Rect2).get_area():
			big = r
	var order: Array = box.keys()
	order.sort_custom(func(p: int, q: int) -> bool: return (box[p] as Rect2).get_area() > (box[q] as Rect2).get_area())
	# the face lies on its side in that picture: turned upright it fills the lower half, and the small pieces (ears, the inside of the mouth) go in the free corner
	var out := PackedVector2Array()
	out.resize(uv.size())
	var x := 772
	var y := 260
	var row := 0
	var k := 1.0
	for r: int in order:
		var b: Rect2 = box[r]
		var from := Rect2i(Vector2i((b.position * size).floor()), Vector2i((b.size * size).ceil()) + Vector2i.ONE)
		var w: Vector2i
		var at: Vector2i
		if r == big:
			k = minf((SIZE - 8.0) / from.size.y, 504.0 / from.size.x)
			w = Vector2i(int(from.size.y * k), int(from.size.x * k))
			at = Vector2i(4, 516)
		else:
			w = Vector2i((Vector2(from.size) * 0.5).ceil())
			if x + w.x + 4 > SIZE:
				x = 772
				y += row + 8
				row = 0
			at = Vector2i(x, y)
			x += w.x + 8
			row = maxi(row, w.y)
			if y + w.y > 510:
				printerr("no room for a piece of %s" % str(w))
		var pad := 4
		var cut := Image.create(from.size.x + pad * 2, from.size.y + pad * 2, false, Image.FORMAT_RGBA8)
		for v in cut.get_height():
			for u in cut.get_width():
				var c := tex.get_pixel(clampi(from.position.x - pad + u, 0, int(size.x) - 1), clampi(from.position.y - pad + v, 0, int(size.y) - 1))
				c.a = 1.0
				cut.set_pixel(u, v, c)
		var g := Vector2(w) / (Vector2(from.size) if r != big else Vector2(from.size.y, from.size.x))
		if r == big:
			cut.rotate_90(CLOCKWISE)
		var edge := Vector2i((Vector2(pad, pad) * g).round())
		cut.resize(w.x + edge.x * 2, w.y + edge.y * 2, Image.INTERPOLATE_LANCZOS)
		atlas.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()), at - edge)
		for i: int in keep:
			if root.call(i) == r:
				var q := (uv[i] * size - Vector2(from.position)) / Vector2(from.size)
				if r == big:
					q = Vector2(1.0 - q.y, q.x)
				out[i] = (Vector2(at) + q * Vector2(w)) / SIZE
	print("   %d pieces, the face at %.2f of its size" % [order.size(), k])
	return out
