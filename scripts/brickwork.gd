extends "res://scripts/landmarks.gd"
## Building by hand in a building's own directions, with real bricks and glass: s = along the front, d = in from the street, y = up (metres).
## station.gd and prison.gd are made with it. begin(), then slab() and bar(), then commit().
## Kinds: "paint", "soft" (nothing to bump into), "brick", "glass" (dark), "clear" (see-through), "glow" (lit).

var _s := {}                                              # kind -> SurfaceTool
var _shine: Array[StandardMaterial3D] = []                # the glass and the lamps, to light at night
var _from := Vector2.ZERO
var _along := Vector2.RIGHT
var _in := Vector2.DOWN
var tint := Color.WHITE                                  # over all the bricks


## Which way things lie from now on: where s and d are 0, along the front, into the building
func frame(from: Vector2, along: Vector2, inward: Vector2) -> void:
	_from = from
	_along = along
	_in = inward


func p3(s: float, d: float, y: float) -> Vector3:
	var p := _from + _along * s + _in * d
	return Vector3(p.x, y, p.y)


func begin() -> void:
	for k: String in ["paint", "soft", "brick", "glass", "clear", "glow"]:
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		t.set_smooth_group(-1)
		t.set_color(Color.WHITE)
		t.set_uv(Vector2.ZERO)                             # (every corner has one, the round bars' too)
		_s[k] = t


## A box from s0 to s1, d0 to d1, y0 to y1
func slab(what: String, s0: float, s1: float, d0: float, d1: float, y0: float, y1: float, col := Color.WHITE) -> void:
	var t: SurfaceTool = _s[what]
	t.set_color(col)
	var c := [p3(s0, d0, y0), p3(s1, d0, y0), p3(s1, d1, y0), p3(s0, d1, y0)]
	var u := Vector3.UP * (y1 - y0)
	var w := [s1 - s0, d1 - d0, s1 - s0, d1 - d0]
	var from := [s0, d0, s0, d0]
	for i in 4:
		var a: Vector3 = c[i]
		var b: Vector3 = c[(i + 1) % 4]
		_face(t, [a, b, b + u, a + u], from[i], y0, w[i], y1 - y0)
	_face(t, [c[0] + u, c[1] + u, c[2] + u, c[3] + u], s0, d0, s1 - s0, d1 - d0)
	_face(t, [c[3], c[2], c[1], c[0]], s0, d0, s1 - s0, d1 - d0)


func _face(t: SurfaceTool, q: Array, u: float, v: float, w: float, h: float) -> void:
	var uv := [Vector2(u, -v), Vector2(u + w, -v), Vector2(u + w, -v - h), Vector2(u, -v - h)]
	for i: int in [0, 2, 1, 0, 3, 2]:
		t.set_uv(uv[i])
		t.add_vertex(q[i])


func bar(what: String, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	_s[what].set_color(col)
	town._bar(_s[what], a, b, r)


static func _bricks() -> ImageTexture:
	var im := Image.create(128, 64, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for row in 8:
		for b in 4:
			var c := Color(0.36, 0.20, 0.155).lerp(Color(0.24, 0.135, 0.115), rng.randf()) * rng.randf_range(0.8, 1.2)
			for y in 7:
				for x in 31:
					im.set_pixel((b * 32 + x + (row % 2) * 16) % 128, row * 8 + y, c * rng.randf_range(0.92, 1.08))
			for x in 32:
				im.set_pixel((b * 32 + x + (row % 2) * 16) % 128, row * 8 + 7, Color(0.27, 0.25, 0.235))
			for y in 8:
				im.set_pixel((b * 32 + 31 + (row % 2) * 16) % 128, row * 8 + y, Color(0.27, 0.25, 0.235))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func commit() -> void:
	var solid := PackedVector3Array()
	for k: String in _s:
		var m := StandardMaterial3D.new()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.75
		match k:
			"paint", "soft":
				m.vertex_color_use_as_albedo = true
				m.vertex_color_is_srgb = true
				m.roughness = 0.6 if k == "paint" else 0.85
				m.metallic_specular = 0.25
			"brick":
				m.albedo_texture = _bricks()
				m.albedo_color = tint
				m.vertex_color_use_as_albedo = true
				m.vertex_color_is_srgb = true
				m.uv1_scale = Vector3(1.0, 1.0 / 0.6, 1.0)
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				m.roughness = 0.9
			"glass":
				m.albedo_color = Color(0.035, 0.045, 0.055)
				m.roughness = 0.06
				m.metallic_specular = 0.9
				m.emission_enabled = true
				m.emission = Color(1.0, 0.80, 0.52)
				m.emission_energy_multiplier = 0.0
				_shine.append(m)
			"clear":
				m.albedo_color = Color(0.55, 0.66, 0.70, 0.16)
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.roughness = 0.05
				m.metallic_specular = 0.9
			"glow":
				m.albedo_color = Color(0.95, 0.94, 0.90)
				m.emission_enabled = true
				m.emission = Color(1.0, 0.96, 0.88)
				m.emission_energy_multiplier = 0.9
				_shine.append(m)
		_s[k].generate_normals()
		var mesh: ArrayMesh = _s[k].commit()
		if mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, m)
		var mi := MeshInstance3D.new()
		mi.name = k.capitalize()
		mi.mesh = mesh
		if k in ["glow", "clear"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		if not k in ["soft", "glow"]:
			solid.append_array(mesh.get_faces())
	_s.clear()
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(solid)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	var body := StaticBody3D.new()
	body.add_child(cs)
	add_child(body)
