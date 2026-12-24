extends Node3D
## Something you can look into (asked: more to interact with, places to search): a chest, a barrel, a haystack, a crate ... shut, and then open. level.gd puts them by the walls along your way
## (`_hide_things()`, view["search"]); F searches one, with your hands (doing.gd). No collision: nobody gets stuck on them.
const Built := preload("res://scripts/landmarks.gd")
const OAK := Color(0.42, 0.28, 0.16)
const IRON := Color(0.17, 0.18, 0.19)
## What there is to search in each age, and what it's called
const OLD := ["chest", "barrel", "haystack", "sacks"]
const NEW := ["crate", "bin", "suitcase", "cupboard"]
const NAMES := {"chest": "F   Search the chest", "barrel": "F   Look into the barrel", "haystack": "F   Search the haystack", "sacks": "F   Search the sacks", "crate": "F   Open the crate", "bin": "F   Look into the bin",
	"relic": "F   Open the iron casket", "suitcase": "F   Open the suitcase", "cupboard": "F   Search the cupboard"}

var town: Node3D
var kind := "chest"
var _shut: Node3D
var _open: Node3D
var _glint: Light3D
var st := SurfaceTool.new()


static func kinds(year: int) -> Array:
	return OLD if year > 0 and year < 1900 else NEW


func _ready() -> void:
	_shut = _make(false)
	_open = _make(true)
	_open.visible = false


func empty() -> void:
	_shut.visible = false
	_open.visible = true
	if _glint:
		_glint.queue_free()
		_glint = null


func box(x: float, y: float, z: float, w: float, h: float, d: float, c: Color, lean := 0.0, turn := 0.0) -> void:
	st.set_color(c)
	var b := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, lean)
	var o := Vector3(x, y, z)
	var a := b.x * w * 0.5
	var e := b.z * d * 0.5
	var u := b.y * h
	var q := [o - a + e, o + a + e, o + a - e, o - a - e]
	_quad(q[0] + u, q[1] + u, q[2] + u, q[3] + u)
	_quad(q[3], q[2], q[1], q[0])
	for i in 4:
		_quad(q[i], q[(i + 1) % 4], q[(i + 1) % 4] + u, q[i] + u)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p: Vector3 in [a, c, b, a, d, c]:
		st.add_vertex(p)


func tub(x: float, z: float, rings: Array, c: Color, lid: bool) -> void:
	for i in rings.size() - 1:
		for k in 14:
			var a := TAU * k / 14.0
			var b := TAU * (k + 1) / 14.0
			st.set_color(c.darkened(0.07 * float(k % 2)))
			_quad(Vector3(x + cos(b) * rings[i][0], rings[i][1], z + sin(b) * rings[i][0]), Vector3(x + cos(a) * rings[i][0], rings[i][1], z + sin(a) * rings[i][0]),
				Vector3(x + cos(a) * rings[i + 1][0], rings[i + 1][1], z + sin(a) * rings[i + 1][0]), Vector3(x + cos(b) * rings[i + 1][0], rings[i + 1][1], z + sin(b) * rings[i + 1][0]))
	if lid:
		st.set_color(c.lightened(0.05))
		for k in 14:
			var a := TAU * k / 14.0
			var b := TAU * (k + 1) / 14.0
			for p: Vector3 in [Vector3(x, rings[-1][1], z), Vector3(x + cos(a) * rings[-1][0], rings[-1][1], z + sin(a) * rings[-1][0]), Vector3(x + cos(b) * rings[-1][0], rings[-1][1], z + sin(b) * rings[-1][0])]:
				st.add_vertex(p)


func _make(o: bool) -> Node3D:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	match kind:
		"chest":
			box(0, 0, 0, 0.95, 0.42, 0.55, OAK)
			for x: float in [-0.36, 0.0, 0.36]:
				box(x, 0, 0, 0.06, 0.43, 0.57, IRON)
			if o:
				box(0, 0.42, -0.02, 0.86, 0.01, 0.46, Color(0.05, 0.04, 0.03))
				box(0, 0.40, -0.30, 0.97, 0.52, 0.12, OAK.darkened(0.1), -0.30)
			else:
				box(0, 0.42, 0, 0.97, 0.15, 0.57, OAK.darkened(0.1))
				box(0, 0.36, 0.29, 0.12, 0.14, 0.03, Color(0.76, 0.58, 0.24))
		"barrel":
			tub(0, 0, [[0.28, 0.0], [0.35, 0.28], [0.35, 0.58], [0.29, 0.86]], OAK, not o)
			tub(0, 0, [[0.345, 0.16], [0.345, 0.21]], IRON, false)
			tub(0, 0, [[0.345, 0.66], [0.345, 0.71]], IRON, false)
			if o:
				tub(0, 0, [[0.27, 0.40], [0.27, 0.41]], Color(0.06, 0.05, 0.04), true)
				tub(0.55, 0.25, [[0.29, 0.0], [0.29, 0.04]], OAK.darkened(0.1), true)
		"haystack":
			var c := Color(0.74, 0.62, 0.30)
			tub(0, 0, [[0.95, 0.0], [1.0, 0.35], [0.75, 0.85], [0.35, 1.25], [0.08, 1.45]] if not o else [[1.15, 0.0], [0.95, 0.25], [0.55, 0.50], [0.15, 0.62]], c, true)
			for i in 26:
				var a := i * 2.4
				var r := 0.55 + 0.45 * float(i % 5) / 4.0
				box(cos(a) * r * (1.4 if o else 1.0), 0.0 if o else 0.1 + 0.05 * (i % 7), sin(a) * r * (1.4 if o else 1.0), 0.035, 0.30, 0.02, c.lightened(0.10 * float(i % 3)), 0.9, a)
		"sacks":
			for i in 3:
				box(-0.42 + 0.42 * i, 0, 0.10 * (i % 2), 0.40, 0.55 if not (o and i == 1) else 0.20, 0.36, Color(0.72, 0.63, 0.45).darkened(0.06 * i), 0.0, 0.3 * i)
				if not (o and i == 1):
					box(-0.42 + 0.42 * i, 0.55, 0.10 * (i % 2), 0.15, 0.12, 0.13, Color(0.62, 0.53, 0.37), 0.0, 0.3 * i)
		"crate":
			var g := Color(0.33, 0.37, 0.24)
			box(0, 0, 0, 1.0, 0.46, 0.58, g)
			for x: float in [-0.42, 0.42]:
				box(x, 0, 0, 0.08, 0.47, 0.60, g.darkened(0.2))
			box(0, 0.16, 0.295, 0.46, 0.12, 0.01, Color(0.88, 0.86, 0.72))
			if o:
				box(0, 0.46, 0, 0.88, 0.01, 0.48, Color(0.05, 0.05, 0.04))
				box(0.35, 0.0, 0.62, 1.0, 0.05, 0.58, g.darkened(0.1), 0.0, 0.4)
			else:
				box(0, 0.46, 0, 1.04, 0.06, 0.62, g.lightened(0.05))
		"bin":
			var g := Color(0.40, 0.43, 0.44)
			tub(0, 0, [[0.25, 0.0], [0.30, 0.80]], g, false)
			tub(0, 0, [[0.24, 0.55 if o else 0.78], [0.24, 0.56 if o else 0.79]], Color(0.10, 0.10, 0.09), true)
			if o:
				tub(0.50, 0.15, [[0.32, 0.0], [0.30, 0.06], [0.05, 0.12]], g.darkened(0.15), true)
			else:
				tub(0, 0, [[0.32, 0.80], [0.30, 0.86], [0.05, 0.92]], g.darkened(0.15), true)
		"relic":                                              # an iron casket with gold bands: something that belongs to Racibórz (extras.gd)
			box(0, 0, 0, 0.95, 0.16, 0.70, Color(0.58, 0.56, 0.52))                       # on a flat stone, out of the grass
			box(0, 0.16, 0, 0.62, 0.30, 0.42, IRON.lightened(0.06))
			for x: float in [-0.24, 0.0, 0.24]:
				box(x, 0.16, 0, 0.05, 0.31, 0.44, Color(0.86, 0.66, 0.26))
			if o:
				box(0, 0.46, 0, 0.54, 0.01, 0.34, Color(0.45, 0.08, 0.10))
				box(0, 0.45, -0.22, 0.64, 0.42, 0.10, IRON.lightened(0.06), -0.30)
			else:
				box(0, 0.46, 0, 0.64, 0.10, 0.44, IRON.lightened(0.10))
				box(0, 0.4, 0.22, 0.10, 0.12, 0.03, Color(0.86, 0.66, 0.26))
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.80, 0.36)
				l.light_energy = 1.1
				l.omni_range = 3.2
				l.position.y = 0.9
				l.distance_fade_enabled = true
				l.distance_fade_begin = 40.0
				add_child(l)
				_glint = l
		"suitcase":
			var b := Color(0.36, 0.20, 0.12)
			box(0, 0, 0, 0.78, 0.13 if o else 0.24, 0.52, b)
			for x: float in [-0.24, 0.24]:
				box(x, 0, 0, 0.05, 0.135 if o else 0.245, 0.53, b.darkened(0.35))
			if o:
				box(0, 0.13, 0, 0.72, 0.01, 0.46, Color(0.60, 0.52, 0.44))
				box(0, 0.12, -0.26, 0.78, 0.50, 0.11, b, -0.35)
				box(0.1, 0.14, 0.05, 0.30, 0.06, 0.22, Color(0.30, 0.36, 0.46), 0.0, 0.4)
			else:
				box(0, 0.24, 0.18, 0.22, 0.05, 0.04, b.darkened(0.4))
		"cupboard":
			var b := Color(0.46, 0.33, 0.21)
			box(0, 0, -0.05, 1.05, 1.75, 0.45, b)
			box(0, 1.75, -0.05, 1.15, 0.08, 0.55, b.darkened(0.2))
			if o:
				box(0, 0.08, 0.18, 0.92, 1.58, 0.01, Color(0.05, 0.045, 0.04))
				for y: float in [0.55, 1.05]:
					box(0, y, 0.19, 0.92, 0.04, 0.02, b.darkened(0.1))
				for e: float in [-1.0, 1.0]:
					box(e * 0.62, 0.06, 0.38, 0.48, 1.62, 0.04, b.lightened(0.06), 0.0, e * 1.2)
			else:
				for e: float in [-1.0, 1.0]:
					box(e * 0.25, 0.06, 0.185, 0.47, 1.62, 0.03, b.lightened(0.06))
					box(e * 0.06, 0.85, 0.21, 0.03, 0.10, 0.03, Color(0.76, 0.58, 0.24))
	st.generate_normals()
	var m := st.commit()
	m.surface_set_material(0, Built.built())
	st = SurfaceTool.new()
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.visibility_range_end = 140.0
	add_child(mi)
	return mi
