extends "res://scripts/war_town.gd"
## Racibórz and round about in the autumn of 2026, in peace: where the beasts are hunted (level_beasts.gd, out east) and the first barrel is brewed (level_brewery.gd, in the castle).
## No war: only the hour, the castle's walls for the paths, and what the levels put down. Lives at /root/Town/Wilds.

const LIGHT: Dictionary = preload("res://scripts/era_1648.gd").SUMMER

var things := {}                   # what a level shows and hides: name -> [meshes] (thing())
var lamps: Array = []              # the lamps on the bridge: [where the light is, OmniLight3D, the glass]
var _lit_mat: StandardMaterial3D


func build() -> void:
	_begin()
	_snowfall()
	_snow.emitting = false
	st.clear()
	_begin()
	if town.map == "centre":
		blocks.append([-1.0, 3.5, 4.4])
		blocks.append_array(preload("res://scripts/rynek.gd").blocks(town.year))
		for i in 21:
			blocks.append([90.3, -413.0 + i * 1.5, 0.75])
			blocks.append([19.5, -412.0 + i * 1.9, 0.75])
		for i in 15:
			opens.append([83.0 + i * 1.45, -417.4, 1.7])
		blocks.append([99.0, -417.0, 0.3])                    # (a leaf of the gate, standing open)
		opens.append_array(town.Station.opens())
		opens.append_array(town.Rooms.brew_opens())
		blocks.append_array(town.Rooms.brew_blocks())
	var street := town.get_node_or_null("Street")            # today's parked cars, and the huts on the allotments
	if street:
		for p: Dictionary in street.parked:
			blocks.append([(p["t"] as Transform3D).origin.x, (p["t"] as Transform3D).origin.z, 1.4])
	for h: Array in town.head.get("huts", []):
		blocks.append([h[0], h[1], 1.6])
	set_hour(Settings.arg("hour", "day"))


func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = LIGHT.get(h, LIGHT["day"]).duplicate()
	if h == "day":                                          # low October sun
		to["elev"] = 27.0
		to["sun"] = 1.9
		to["sun_col"] = Color(1.0, 0.88, 0.70)
	elif h == "night":                                      # a moon, so that you can see what's coming
		to["ambient"] = 3.0
		to["sun"] = 1.15
		to["sky"] = 0.42
		to["fog"] = float(to["fog"]) * 1.6
	_slide(to, seconds)


func _slide(to: Dictionary, seconds: float) -> void:
	if _glide:
		_glide.kill()
	if seconds <= 0.0 or _now.is_empty():
		_paint_sky(to)
		return
	var from := _now.duplicate()
	_glide = create_tween()
	_glide.tween_method(func(k: float) -> void:
		var m := {}
		for key: String in to:
			m[key] = lerp(from[key], to[key], k)
		_paint_sky(m), 0.0, 1.0, seconds)


# ------------------------------------------------------------------ what the levels put down
func prop(q: Array) -> void:
	var at: Vector2 = q[1]
	var o := Vector3(at.x, town.floor_at(at.x, at.y), at.y)
	var turn: float = q[2] if q.size() > 2 else 0.0
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	match q[0]:
		"lamp":                                       # a lamp post, dark until light() (level_beasts.gd)
			var iron := Color(0.12, 0.14, 0.13)
			beam(o - Vector3.UP * 0.2, o + Vector3.UP * 3.9, 0.06, iron)
			beam(o, o + Vector3.UP * 0.5, 0.11, iron)
			box(o + Vector3.UP * 0.9 + z * 0.13, x, z, Vector3(0.26, 0.42, 0.16), Color(0.55, 0.52, 0.18))          # its switch box
			box(o + Vector3.UP * 4.42, x, z, Vector3(0.52, 0.08, 0.52), iron)
			_finish(false)
			var glass := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.36, 0.50, 0.36)
			bm.material = town._paintbox(Color(0.30, 0.32, 0.33), 0.2)
			glass.mesh = bm
			glass.position = o + Vector3.UP * 4.15
			add_child(glass)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.84, 0.55)
			l.omni_range = 24.0
			l.light_energy = 0.0
			l.position = o + Vector3.UP * 4.1
			add_child(l)
			lamps.append([o + Vector3.UP * 4.1, l, glass])
		"print":                                      # a footprint, half a metre long, in the mud
			var mud := Color(0.10, 0.075, 0.05)
			var g := o + Vector3.UP * 0.03
			for i in 9:
				var a := TAU * i / 9.0
				box(g + x * cos(a) * 0.14 + z * sin(a) * 0.26, x, z, Vector3(0.14, 0.025, 0.16), mud.darkened(0.05 * float(i % 3)))
			for i in 5:
				box(g - z * (0.42 - 0.03 * absf(i - 1.5)) + x * (0.10 * (i - 2)), x, z, Vector3(0.075, 0.025, 0.10), mud.darkened(0.2))
			_finish(false)
		"cauldron":                                   # a black pot on three legs over a green fire
			for i in 3:
				var a := TAU * i / 3.0
				beam(o + Vector3(cos(a), 0, sin(a)) * 0.9, o + Vector3.UP * 2.1, 0.045, DARK)
			beam(o + Vector3.UP * 2.05, o + Vector3.UP * 1.25, 0.02, Color(0.15, 0.15, 0.16))
			var last := [0.20, 0.36]
			for r: Array in [[0.46, 0.50], [0.56, 0.78], [0.50, 1.06], [0.54, 1.12]]:
				for i in 16:
					var a := TAU * i / 16.0
					var b := TAU * (i + 1) / 16.0
					st.set_color(Color(0.09, 0.09, 0.10))
					quad(o + Vector3(cos(a) * float(last[0]), last[1], sin(a) * float(last[0])), o + Vector3(cos(b) * float(last[0]), last[1], sin(b) * float(last[0])), o + Vector3(cos(b) * float(r[0]), r[1], sin(b) * float(r[0])), o + Vector3(cos(a) * float(r[0]), r[1], sin(a) * float(r[0])))
				last = r
			_finish()
			blocks.append([at.x, at.y, 1.0])
			var brew := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.49
			cm.bottom_radius = 0.49
			cm.height = 0.03
			var gm := StandardMaterial3D.new()
			gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			gm.albedo_color = Color(0.35, 1.0, 0.25)
			cm.material = gm
			brew.mesh = cm
			brew.position = o + Vector3.UP * 1.04
			add_child(brew)
			var l := OmniLight3D.new()
			l.light_color = Color(0.40, 1.0, 0.30)
			l.omni_range = 9.0
			l.light_energy = 2.2
			l.position = o + Vector3.UP * 1.7
			add_child(l)
			_fire(o, false, 0.5)
		"hut":                                        # Baba Jaga's hut, on a hen's legs
			_hut(o, x, z)
			blocks.append([at.x, at.y, 3.2])
		"stones":                                     # a ring of old stones
			for i in 9:
				var a := TAU * i / 9.0 + turn
				var g := ground(at.x + cos(a) * 9.0, at.y + sin(a) * 9.0)
				var h := 1.3 + 0.25 * float(absi(hash([at, i])) % 5)
				box(g - Vector3.UP * 0.4, Vector3(cos(a + 0.2), 0, sin(a + 0.2)), Vector3(-sin(a + 0.2), 0, cos(a + 0.2)), Vector3(0.7, h + 0.4, 1.1), Color(0.42, 0.41, 0.39).darkened(0.05 * float(i % 4)))
				blocks.append([g.x, g.z, 0.9])
			_finish()
		"hops":                                       # hops, climbing their poles
			for i in 6:
				var g := ground(at.x + x.x * (i - 2.5) * 1.3, at.y + x.z * (i - 2.5) * 1.3)
				beam(g - Vector3.UP * 0.3, g + Vector3.UP * 4.6, 0.045, LOG)
				for k in 13:
					var h := absi(hash([i, k]))
					var a := k * 1.9
					var p := g + Vector3(cos(a) * 0.20, 0.4 + k * 0.32, sin(a) * 0.20)
					box(p, x.rotated(Vector3.UP, a), z.rotated(Vector3.UP, a), Vector3(0.34, 0.24, 0.30), Color(0.22, 0.38, 0.13).darkened(0.05 * float(h % 4)))
					if h % 2 == 0:
						box(p + Vector3(cos(a), -0.10, sin(a)) * 0.22, x, z, Vector3(0.09, 0.14, 0.09), Color(0.62, 0.70, 0.30))
			_finish(false)
		"stump":                                      # what's left of an old oak
			var ring := Color(0.66, 0.52, 0.34)
			for i in 14:
				var a := TAU * i / 14.0
				var b := TAU * (i + 1) / 14.0
				var p := Vector3(cos(a), 0, sin(a))
				var q2 := Vector3(cos(b), 0, sin(b))
				var r0 := 0.95 + 0.14 * float(absi(hash([at, i])) % 3)
				var r1 := 0.95 + 0.14 * float(absi(hash([at, (i + 1) % 14])) % 3)
				st.set_color(Color(0.24, 0.18, 0.12).darkened(0.08 * float(i % 3)))
				quad(o + p * r0 * 1.25 - Vector3.UP * 0.3, o + q2 * r1 * 1.25 - Vector3.UP * 0.3, o + q2 * 0.86 + Vector3.UP * 0.62, o + p * 0.86 + Vector3.UP * 0.62)
				for k in 5:
					st.set_color(ring.darkened(0.16 * float(k % 2)))
					quad(o + p * 0.86 * (k + 1) / 5.0 + Vector3.UP * 0.62, o + q2 * 0.86 * (k + 1) / 5.0 + Vector3.UP * 0.62, o + q2 * 0.86 * k / 5.0 + Vector3.UP * 0.63, o + p * 0.86 * k / 5.0 + Vector3.UP * 0.63)
			_finish()
			blocks.append([at.x, at.y, 1.1])
		"sapling":                                    # a young oak, tied to its stake
			beam(o - Vector3.UP * 0.2, o + Vector3.UP * 1.9, 0.022, Color(0.34, 0.27, 0.18))
			beam(o + x * 0.16 - Vector3.UP * 0.2, o + x * 0.16 + Vector3.UP * 1.3, 0.03, PLANK)
			for i in 26:
				var h := absi(hash([at, i]))
				var a := i * 2.4
				var r := 0.12 + 0.34 * float(h % 10) / 10.0
				box(o + Vector3(cos(a) * r, 1.15 + 0.9 * float((h / 10) % 10) / 10.0, sin(a) * r), x.rotated(Vector3.UP, a), z.rotated(Vector3.UP, a), Vector3(0.17, 0.03, 0.10), Color(0.36, 0.46, 0.14).lerp(Color(0.66, 0.42, 0.10), 0.12 * float(h % 6)))
			_keep_thing("sapling", _finish(false), false)
		"shrine":                                     # a wayside shrine: brick, whitewash, a little roof, a saint behind glass
			box(o - Vector3.UP * 0.3, x, z, Vector3(1.5, 0.6, 1.5), Color(0.50, 0.47, 0.42))
			box(o + Vector3.UP * 0.3, x, z, Vector3(1.15, 2.5, 1.15), Color(0.86, 0.83, 0.76))
			box(o + Vector3.UP * 2.8, x, z, Vector3(1.4, 0.14, 1.4), Color(0.72, 0.68, 0.60))
			box(o + Vector3.UP * 1.65 + z * 0.55, x, z, Vector3(0.62, 0.95, 0.10), Color(0.12, 0.16, 0.30))
			box(o + Vector3.UP * 1.70 + z * 0.60, x, z, Vector3(0.20, 0.55, 0.08), Color(0.24, 0.38, 0.68))
			box(o + Vector3.UP * 2.25 + z * 0.60, x, z, Vector3(0.14, 0.15, 0.08), Color(0.86, 0.68, 0.54))
			st.set_color(Color(0.45, 0.20, 0.14))
			var top := o + Vector3.UP * 4.0
			var c4 := [o + Vector3.UP * 2.9 - x * 0.85 - z * 0.85, o + Vector3.UP * 2.9 + x * 0.85 - z * 0.85, o + Vector3.UP * 2.9 + x * 0.85 + z * 0.85, o + Vector3.UP * 2.9 - x * 0.85 + z * 0.85]
			for i in 4:
				quad(c4[i], c4[(i + 1) % 4], top, top)
			beam(top - Vector3.UP * 0.1, top + Vector3.UP * 0.9, 0.035, DARK)
			beam(top + Vector3.UP * 0.6 - x * 0.24, top + Vector3.UP * 0.6 + x * 0.24, 0.035, DARK)
			_finish()
			blocks.append([at.x, at.y, 1.2])
			var c := OmniLight3D.new()                   # candles
			c.light_color = Color(1.0, 0.62, 0.25)
			c.omni_range = 13.0
			c.light_energy = 2.6
			c.position = o + z * 1.3 + Vector3.UP * 1.2
			add_child(c)
			for i in 5:
				box(o + z * 0.95 + x * (0.16 * (i - 2)) + Vector3.UP * 0.30, x, z, Vector3(0.07, 0.16, 0.07), [Color(0.75, 0.12, 0.10), Color(0.90, 0.85, 0.70)][i % 2])
			_finish(false)
		"sack":                                       # sulphur: yellow, and it stinks
			for q3: Array in [[Vector3.ZERO, 0.30, 0.62], [x * 0.55 + z * 0.1, 0.28, 0.55], [x * 0.28 + z * 0.05 + Vector3.UP * 0.42, 0.26, 0.50]]:
				var p: Vector3 = o + q3[0]
				for i in 10:
					var a := TAU * i / 10.0
					var b := TAU * (i + 1) / 10.0
					for k: Array in [[0.85, 0.0, 1.05, 0.35], [1.05, 0.35, 0.80, 0.80], [0.80, 0.80, 0.22, 1.0]]:
						st.set_color(Color(0.80, 0.70, 0.16).darkened(0.05 * float(i % 3)))
						quad(p + Vector3(cos(a), 0, sin(a)) * float(q3[1]) * float(k[0]) + Vector3.UP * float(q3[2]) * float(k[1]), p + Vector3(cos(b), 0, sin(b)) * float(q3[1]) * float(k[0]) + Vector3.UP * float(q3[2]) * float(k[1]),
							p + Vector3(cos(b), 0, sin(b)) * float(q3[1]) * float(k[2]) + Vector3.UP * float(q3[2]) * float(k[3]), p + Vector3(cos(a), 0, sin(a)) * float(q3[1]) * float(k[2]) + Vector3.UP * float(q3[2]) * float(k[3]))
			_keep_thing("sack", _finish(false), true)
		"sheep":                                      # a sheepskin full of sulphur, with a face somebody drew on it
			var wool := Color(0.88, 0.85, 0.76)
			for i in 46:
				var h := absi(hash([i, "wool"]))
				var a := TAU * float(h % 100) / 100.0
				var e := PI * (float((h / 100) % 100) / 100.0 - 0.5)
				box(o + Vector3.UP * 0.72 + x * cos(e) * cos(a) * 0.58 + z * cos(e) * sin(a) * 0.34 + Vector3.UP * sin(e) * 0.33 - Vector3.UP * 0.10, x.rotated(Vector3.UP, a), z.rotated(Vector3.UP, a), Vector3(0.24, 0.20, 0.24), wool.darkened(0.05 * float(h % 4)))
			for s: float in [-1.0, 1.0]:
				for t: float in [-1.0, 1.0]:
					beam(o + x * 0.34 * s + z * 0.18 * t, o + x * 0.34 * s + z * 0.18 * t + Vector3.UP * 0.5, 0.045, Color(0.16, 0.13, 0.11))
				box(o + x * 0.86 + z * 0.09 * s + Vector3.UP * 0.98, x, z, Vector3(0.03, 0.08, 0.08), Color(0.96, 0.96, 0.94))          # button eyes, not quite level
				box(o + x * 0.88 + z * 0.09 * s + Vector3.UP * (1.0 + 0.012 * s), x, z, Vector3(0.02, 0.04, 0.04), Color(0.05, 0.05, 0.06))
				box(o + x * 0.66 + z * 0.20 * s + Vector3.UP * 0.98, x, z, Vector3(0.10, 0.05, 0.18), Color(0.20, 0.16, 0.13))
			box(o + x * 0.72 + Vector3.UP * 0.80, x, z, Vector3(0.30, 0.32, 0.24), Color(0.22, 0.18, 0.15))
			box(o + x * 0.875 + Vector3.UP * 0.86, x, z, Vector3(0.02, 0.02, 0.14), Color(0.85, 0.15, 0.12))          # and a red smile, in wool
			_keep_thing("sheep", _finish(false), false)
		"trailer":                                    # a farmer's trailer with sheepskins on it
			box(o + Vector3.UP * 0.62, x, z, Vector3(3.0, 0.12, 1.7), PLANK)
			for s: float in [-1.0, 1.0]:
				box(o + z * 0.83 * s + Vector3.UP * 0.74, x, z, Vector3(3.0, 0.34, 0.05), PLANK.darkened(0.15))
				box(o + z * 0.92 * s + Vector3.UP * 0.02, x, z, Vector3(0.66, 0.66, 0.16), Color(0.07, 0.07, 0.07))
			for i in 7:
				box(o + x * (0.4 * (i - 3)) + z * 0.18 * float(i % 3 - 1) + Vector3.UP * 0.74, x.rotated(Vector3.UP, i * 0.4), z.rotated(Vector3.UP, i * 0.4), Vector3(0.85, 0.12 + 0.05 * float(i % 3), 0.62), Color(0.86, 0.82, 0.72).darkened(0.05 * float(i % 4)))
			_finish()
			blocks.append([at.x, at.y, 1.9])
		"bench":
			box(o + Vector3.UP * 0.42, x, z, Vector3(1.9, 0.07, 0.42), PLANK)
			for s: float in [-0.8, 0.8]:
				box(o + x * s, x, z, Vector3(0.08, 0.42, 0.36), LOG)
			_finish()
		_:
			super.prop(q)


func _hut(o: Vector3, x: Vector3, z: Vector3) -> void:
	var hen := Color(0.86, 0.62, 0.16)
	for s: float in [-1.0, 1.0]:                          # the legs, one lifted
		var k := o + x * 0.95 * s
		var up := 0.55 if s > 0.0 else 0.0
		beam(k + Vector3.UP * (up + 0.12) + z * 0.2, k + Vector3.UP * (1.5 + up * 0.5) - z * 0.5, 0.13, hen)
		beam(k + Vector3.UP * (1.5 + up * 0.5) - z * 0.5, k + Vector3.UP * 3.0, 0.24, hen.darkened(0.12))
		for t: Vector2 in [Vector2(-0.5, 0.9), Vector2(0, 1.15), Vector2(0.5, 0.9), Vector2(0, -0.6)]:
			beam(k + Vector3.UP * (up + 0.14) + z * 0.2, k + Vector3.UP * (up + 0.05) + z * (0.2 + t.y * 0.8) + x * t.x * 0.8, 0.075, hen)
			beam(k + Vector3.UP * (up + 0.05) + z * (0.2 + t.y * 0.8) + x * t.x * 0.8, k + Vector3.UP * (up - 0.03) + z * (0.2 + t.y) + x * t.x, 0.035, Color(0.12, 0.10, 0.08))
	var f := o + Vector3.UP * 3.0
	box(f, x, z, Vector3(4.2, 0.22, 3.8), DARK)
	for i in 9:                                             # logs
		var y := 0.22 + i * 0.27
		for s: float in [-1.0, 1.0]:
			beam(f + Vector3.UP * (y + 0.13) + z * 1.75 * s - x * 2.15, f + Vector3.UP * (y + 0.13) + z * 1.75 * s + x * 2.15, 0.145, LOG.darkened(0.06 * float(i % 3)))
			beam(f + Vector3.UP * (y + 0.13) + x * 1.95 * s - z * 1.95, f + Vector3.UP * (y + 0.13) + x * 1.95 * s + z * 1.95, 0.145, LOG.darkened(0.06 * float((i + 1) % 3)))
	var top := f + Vector3.UP * 2.65
	st.set_color(Color(0.46, 0.38, 0.20))
	for s: float in [-1.0, 1.0]:                          # a thatched roof, crooked
		quad(top - x * 2.7 + z * 2.6 * s - Vector3.UP * 0.35, top + x * 2.7 + z * 2.6 * s - Vector3.UP * 0.25, top + x * 2.3 + Vector3.UP * 2.1, top - x * 2.5 + Vector3.UP * 2.4)
		for p: Vector3 in [top + x * 2.0 * s + z * 1.9, top + x * 2.0 * s - z * 1.9, top + x * 2.0 * s + Vector3.UP * 1.95]:
			st.set_color(PLANK.darkened(0.3))
			st.add_vertex(p)
		st.set_color(Color(0.46, 0.38, 0.20))
	box(f + z * 1.92 + Vector3.UP * 0.25 - x * 0.7, x, z, Vector3(1.0, 1.85, 0.12), DARK)
	box(f + z * 1.92 + Vector3.UP * 1.0 + x * 0.95, x, z, Vector3(0.85, 0.75, 0.10), Color(1.0, 0.72, 0.28))          # somebody's in
	box(f + z * 1.98 + Vector3.UP * 1.0 + x * 0.95, x, z, Vector3(0.06, 0.75, 0.06), DARK)
	box(f + z * 1.98 + Vector3.UP * 1.34 + x * 0.95, x, z, Vector3(0.85, 0.06, 0.06), DARK)
	box(top + x * 1.2 + Vector3.UP * 0.7, x, z, Vector3(0.55, 2.4, 0.55), Color(0.36, 0.30, 0.28))
	_finish()
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.66, 0.28)
	l.omni_range = 9.0
	l.light_energy = 1.8
	l.position = f + z * 3.0 + Vector3.UP * 1.3 + x * 0.9
	add_child(l)


func _keep_thing(nm: String, m: Node3D, on: bool) -> void:
	if not things.has(nm):
		things[nm] = []
	things[nm].append(m)
	m.visible = on


## Show the i-th of something a level put down, or take it away
func thing(nm: String, i: int, on: bool) -> void:
	if things.has(nm) and i < (things[nm] as Array).size():
		(things[nm][i] as Node3D).visible = on


## A lamp on the bridge, on or off
func light(i: int, on: bool) -> void:
	if i < 0 or i >= lamps.size():
		return
	(lamps[i][1] as OmniLight3D).light_energy = 6.5 if on else 0.0
	if _lit_mat == null:
		_lit_mat = StandardMaterial3D.new()
		_lit_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_lit_mat.albedo_color = Color(1.0, 0.88, 0.62)
	(lamps[i][2] as MeshInstance3D).material_override = _lit_mat if on else null
	if on:
		Sfx.at("thunk", lamps[i][0])


func feast() -> void:
	pass
