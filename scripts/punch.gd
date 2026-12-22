extends RefCounted
## A blow you can see from across the square (asked: the leader punching robots and people): a burst with a word in it like in a comic, a ring running out from it, sparks and a flash.
const Words := preload("res://scripts/data/words.gd")
const SAYS := ["POW!", "BAM!", "WHACK!", "CRASH!"]


static func burst(town: Node3D, at: Vector3, dir: Vector3, big: bool) -> void:
	var n := Node3D.new()
	town.add_child(n)
	n.global_position = at
	var star := MeshInstance3D.new()                         # the jagged star, red round yellow, turned to whoever's looking
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Array in [[1.0, Color(0.86, 0.06, 0.12), 0.0], [0.80, Color(1.0, 0.86, 0.16), 0.01]]:
		st.set_color(l[1])
		for i in 24:
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			var ra: float = l[0] * (1.0 if i % 2 == 0 else 0.62) * (1.0 + 0.18 * sin(i * 2.7))
			var rb: float = l[0] * (1.0 if i % 2 == 1 else 0.62) * (1.0 + 0.18 * sin((i + 1 if i < 23 else 0) * 2.7))
			for v: Vector3 in [Vector3(0, 0, l[2]), Vector3(cos(a) * ra, sin(a) * ra * 0.72, l[2]), Vector3(cos(b) * rb, sin(b) * rb * 0.72, l[2])]:
				st.add_vertex(v)
	star.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	star.material_override = m
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(star)
	var word := Label3D.new()
	word.text = Words.of(SAYS[randi() % SAYS.size()])
	word.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	word.font_size = 96
	word.outline_size = 26
	word.modulate = Color(1, 1, 1)
	word.outline_modulate = Color(0.10, 0.02, 0.03)
	word.pixel_size = 0.0052
	word.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	word.shaded = false
	word.no_depth_test = true
	word.render_priority = 6
	n.add_child(word)
	var size := 1.35 if big else 0.85
	n.scale = Vector3.ONE * 0.05
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector3.ONE * size * 1.2, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "scale", Vector3.ONE * size, 0.08)
	t.parallel().tween_property(n, "global_position", at + Vector3.UP * 0.9 + dir * 0.5, 0.75).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.16)
	t.tween_callback(n.queue_free)
	var ring := MeshInstance3D.new()                         # the ring along the ground
	var tm := TorusMesh.new()
	tm.inner_radius = 0.86
	tm.outer_radius = 1.0
	tm.rings = 28
	tm.ring_segments = 6
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(1.0, 0.94, 0.80, 0.8)
	ring.material_override = rm
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	town.add_child(ring)
	ring.global_position = Vector3(at.x, town.floor_at(at.x, at.z) + 0.15, at.z)
	ring.scale = Vector3(0.3, 0.3, 0.3)
	var r := ring.create_tween().set_parallel()
	r.tween_property(ring, "scale", Vector3(1, 0.4, 1) * (5.0 if big else 3.0), 0.42).set_ease(Tween.EASE_OUT)
	r.tween_property(rm, "albedo_color:a", 0.0, 0.42)
	r.chain().tween_callback(ring.queue_free)
	var p := CPUParticles3D.new()                            # sparks, or bits
	p.one_shot = true
	p.emitting = true
	p.amount = 34 if big else 16
	p.lifetime = 0.8
	p.explosiveness = 1.0
	p.direction = dir + Vector3.UP * 0.5
	p.spread = 48.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 12.0
	p.gravity = Vector3(0, -14, 0)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.05, 0.05, 0.16) if big else Vector3.ONE * 0.05
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color(1.0, 0.72, 0.22)
	bm.material = pm
	p.mesh = bm
	town.add_child(p)
	p.global_position = at
	town.get_tree().create_timer(1.4, false).timeout.connect(p.queue_free)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.80, 0.42)
	l.omni_range = 9.0
	l.light_energy = 5.0
	town.add_child(l)
	l.global_position = at
	var lt := l.create_tween()
	lt.tween_property(l, "light_energy", 0.0, 0.3)
	lt.tween_callback(l.queue_free)
