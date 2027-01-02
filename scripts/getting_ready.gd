extends Control
## The first time on a computer, the graphics card's own compiler has to build every kind of material the towns are made of, about two seconds each. Left to the first town, everything
## stood still for a minute, and the Wi-Fi with it: whoever hosted first couldn't be joined (22 December 2026, on two real Macs). So each kind is drawn once here, one after another,
## behind a page that says so. tests/kinds.gd lists the kinds a level needs; put new ones in KINDS. Profile.data["ready"] remembers; --warm does it again.

signal done
const Words := preload("res://scripts/data/words.gd")
const GD := preload("res://scripts/data/game_data.gd")
const Look := preload("res://scripts/battle/look.gd")
const Made := preload("res://scripts/data/made.gd")
const OWN := ["ground", "walls", "roofs", "folk", "foliage_leaves", "foliage_bark", "foliage_grass", "water_surface", "ground_1241", "ground_1648", "terrain_ground", "built", "weapon", "gun_steel", "gun_wood", "corrupt"]
const FRONT := 2                  # (cull_mode: both sides are drawn)
const KINDS := [
	{}, {"cull_mode": FRONT}, {"tex": true}, {"cull_mode": FRONT, "tex": true}, {"vertex_color_use_as_albedo": true}, {"cull_mode": FRONT, "vertex_color_use_as_albedo": true},
	{"cull_mode": FRONT, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true}, {"cull_mode": FRONT, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true, "texture_filter": 5, "tex": true},
	{"cull_mode": FRONT, "emission_enabled": true}, {"cull_mode": FRONT, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true, "clearcoat_enabled": true}, {"cull_mode": FRONT, "transparency": 1},
	{"transparency": 1, "shading_mode": 2, "vertex_color_use_as_albedo": true, "billboard_mode": 3, "tex": true}, {"transparency": 1, "blend_mode": 1, "shading_mode": 0, "vertex_color_use_as_albedo": true, "billboard_mode": 3, "tex": true},
	{"cull_mode": FRONT, "shading_mode": 0, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true}, {"cull_mode": FRONT, "transparency": 1, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true},
	{"transparency": 1, "shading_mode": 0, "vertex_color_use_as_albedo": true, "billboard_mode": 3, "tex": true}, {"shading_mode": 0, "vertex_color_use_as_albedo": true},          # (the dragon's fire; eyes that glow)
	{"transparency": 1, "blend_mode": 1, "shading_mode": 0, "billboard_mode": 1, "billboard_keep_scale": true, "disable_fog": true, "tex": true},                                        # (a marksman's glass)
	{"uv1_triplanar": true, "tex": true}, {"cull_mode": FRONT, "uv1_triplanar": true, "tex": true}, {"vertex_color_use_as_albedo": true, "texture_filter": 5, "tex": true}, {"vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true, "texture_filter": 5, "tex": true},          # (the column; the Rynek's newer houses)
	{"emission_enabled": true}, {"emission_enabled": true, "emission_operator": 1, "emap": true, "texture_filter": 0}, {"cull_mode": FRONT, "emission_enabled": true, "emap": true, "tex": true},          # (Harmonia: harmonia.gd)
	{"shading_mode": 0}, {"transparency": 1, "shading_mode": 0}, {"shading_mode": 0, "vertex_color_use_as_albedo": true, "vertex_color_is_srgb": true, "billboard_mode": 1, "billboard_keep_scale": true, "cull_mode": FRONT},
]
var _k := 0.0
var _bar := Control.new()
var _world := Node3D.new()


static func _key() -> String:
	return "%s, %s, %s, %s" % [GD.GAME_VERSION, "low" if Settings.quality == 0 else "high", Engine.get_version_info()["string"], RenderingServer.get_video_adapter_name()]


static func needed() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	return Settings.has_arg("warm") or (str(Profile.data["ready"]) != _key() and not Settings.has_arg("probe") and not Settings.has_arg("menu-shot"))


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color(0.05, 0.045, 0.05)
	back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(back)
	var y := -110.0
	for q: Array in [["Getting the game ready on this computer", 38, Color.WHITE], ["Only the first time: a minute or two. It may stand still for a moment now and then; that's all right.", 20, Color(1, 1, 1, 0.8)]]:
		var l := Label.new()
		l.text = q[0]
		l.add_theme_font_size_override("font_size", q[1])
		l.modulate = q[2]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.set_anchors_and_offsets_preset(PRESET_HCENTER_WIDE)
		l.anchor_top = 0.5
		l.anchor_bottom = 0.5
		l.offset_top = y
		l.offset_bottom = y + 50
		add_child(l)
		y += 64.0
	_bar.set_anchors_and_offsets_preset(PRESET_CENTER)
	_bar.offset_left = -300
	_bar.offset_right = 300
	_bar.offset_top = 40
	_bar.offset_bottom = 58
	_bar.draw.connect(func() -> void:
		_bar.draw_rect(Rect2(0, 0, 600, 18), Color(0, 0, 0, 0.7))
		_bar.draw_rect(Rect2(2, 2, 596.0 * _k, 7), Color(0.95, 0.95, 0.94))
		_bar.draw_rect(Rect2(2, 9, 596.0 * _k, 7), Color(0.80, 0.06, 0.14)))
	add_child(_bar)
	_go.call_deferred()


func _go() -> void:
	var t0 := Time.get_ticks_msec()
	Net.getting_ready = true
	for i in 3:
		await get_tree().process_frame
	get_tree().root.add_child(_world)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 5.0)
	_world.add_child(cam)
	cam.current = true
	var mat_of := func(sh: Shader) -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = sh
		return m
	var steps: Array[Callable] = [func() -> void: _put(StandardMaterial3D.new())]
	steps.append(func() -> void:                         # the sun, the sky, the haze
		Look.sky_override = {}
		var we := WorldEnvironment.new()
		we.environment = Look.make_environment("temperate", Settings.quality)
		we.environment.ssr_enabled = false
		_world.add_child(we)
		var sun := DirectionalLight3D.new()
		_world.add_child(sun)
		Look.setup_sun(sun, "temperate", Settings.quality))
	for n: String in OWN:
		steps.append(func() -> void: _put(mat_of.call(load("res://shaders/%s.gdshader" % n)), n.begins_with("foliage") or n == "folk"))
	var pic := ImageTexture.create_from_image(Image.create_empty(4, 4, true, Image.FORMAT_RGBA8))
	for k: Dictionary in KINDS:
		steps.append(func() -> void:
			var m := StandardMaterial3D.new()
			for p: String in k:
				if p == "tex":
					m.albedo_texture = pic
				elif p == "emap":
					m.emission_texture = pic
				else:
					m.set(p, k[p])
			_put(m, true))
	for n: String in Made.CODES:
		steps.append(func() -> void: _put(mat_of.call(Made.shader(n))))
	steps.append(func() -> void:                         # a name over somebody's head
		var tag := preload("res://scripts/nametag.gd").new()
		_world.add_child(tag)
		tag.setup("leader", false)
		tag.position = Vector3(0, 0.6, 0))
	steps.append(func() -> void:                         # a real head (heads.gd)
		var h := Node3D.new()
		_world.add_child(h)
		preload("res://scripts/heads.gd").put(h, {"who": "you0", "skin": Color(0.8, 0.6, 0.5), "hair": Color(0.2, 0.15, 0.1), "bald": false, "hat": 9.0, "beard": 0.4, "tash": false, "mask": -9.0}, 1))
	for q: Array in [["tank", false], ["robot", false], ["drone", false], ["tank", true]]:
		steps.append(func() -> void:                     # machines: paint, moving tracks, glass, and burnt (machines.gd)
			var Machines := preload("res://scripts/machines.gd")
			var m: Node3D = Machines.make(q[0])
			_world.add_child(m)
			m.position = Vector3(0, -1.0, -6.0)
			if q[1]:
				Machines.burnt(m))
	steps.append(func() -> void:                         # parked cars: a crowd of them, and one alone
		var car: Mesh = preload("res://scripts/cars.gd").mesh(0, StandardMaterial3D.new())
		preload("res://scripts/cars.gd")._made.clear()
		var one := MeshInstance3D.new()
		one.mesh = car
		one.position = Vector3(1.5, -1.0, -4.0)
		_world.add_child(one)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = car
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis(), Vector3(-1.5, -1.0, -4.0)))
		mm.set_instance_custom_data(0, Color(0.5, 0.1, 0.1))
		var crowd := MultiMeshInstance3D.new()
		crowd.multimesh = mm
		_world.add_child(crowd))
	steps.append(func() -> void:                         # a flag on its pole
		var pole: Node3D = load("res://scripts/level.gd").pole("pl")
		_world.add_child(pole)
		pole.position = Vector3(0, -2.0, 0))
	steps.append(func() -> void:                         # an explosion, a shot, sparks and a hole in the wall (fx.gd)
		var fx := preload("res://scripts/fx.gd").new()
		_world.add_child(fx)
		fx.explosion(Vector3(0, -0.5, -1.0), Vector3.UP, 0.8, "he", "dirt")
		fx.shoot(Vector3(-1.5, 0.5, 0), Vector3(3.0, 1.0, -3.0), {"flash": 0.6})
		fx.impact(Vector3(0.6, 0.4, 0), Vector3.BACK, "metal", 0.5)
		fx.wreck_fire(Vector3(-0.8, -0.5, 0), 0.8, 2.0)
		fx._bullet_hole(Vector3(0, 0, 0), Vector3.BACK))
	steps.append(func() -> void: pass)
	var worst := 0
	for i in steps.size():
		var t := Time.get_ticks_msec()
		steps[i].call()
		for f in 3:
			await get_tree().process_frame
		worst = maxi(worst, Time.get_ticks_msec() - t)
		_k = float(i + 1) / steps.size()
		_bar.queue_redraw()
	Net.getting_ready = false
	Net.note("Got the game ready on this computer: %.0f s, the longest standstill %.1f s." % [(Time.get_ticks_msec() - t0) / 1000.0, worst / 1000.0])
	_world.queue_free()
	Profile.data["ready"] = _key()
	Profile.save()
	done.emit()
	queue_free()


## One thing with this material on it, seen by the camera and by the sun; and, for what comes in crowds, a crowd of it
func _put(m: Material, many := false) -> void:
	var st := SurfaceTool.new()                              # (a mesh with everything ours have: colours, two sets of picture places)
	var b := BoxMesh.new()
	b.size = Vector3.ONE * 0.4
	st.create_from(b, 0)
	var a: Array = st.commit_to_arrays()
	var n: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var cols := PackedColorArray()
	cols.resize(n)
	cols.fill(Color(0.6, 0.6, 0.6))
	a[Mesh.ARRAY_COLOR] = cols
	a[Mesh.ARRAY_TEX_UV2] = a[Mesh.ARRAY_TEX_UV]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var at := Vector3(randf_range(-1.6, 1.6), randf_range(0.2, 1.8), randf_range(-1.0, 1.0))
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	_world.add_child(mi)
	if many:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = 2
		for i in 2:
			mm.set_instance_transform(i, Transform3D(Basis(), Vector3(i * 0.5, 0.3, 0)))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = m
		mmi.position = at
		_world.add_child(mmi)
