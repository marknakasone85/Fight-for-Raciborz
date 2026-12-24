extends RefCounted
## Food left lying about a town at war (asked): what it looks like. Where it lies and who takes it: level.gd _scatter(), _take_find().
const Pierogi := preload("res://scripts/pierogi.gd")
const WOOD := Color(0.40, 0.27, 0.15)
const Arms := preload("res://scripts/arms.gd")

## What somebody who falls was holding, if it's any use to you (asked: to pick things up from them): kind -> weapons, one of them. The last ones here are rare
const CARRIED := {"raider": ["szabla"], "archer": ["bow"], "heavy": ["mace"], "rider": ["spear", "szabla"], "cossack": ["szabla"], "musketeer": ["musket"], "tatar": ["hornbow"], "ataman": ["nadziak"],
	"janissary": ["musket"], "akinji": ["szabla"], "sipahi": ["spear"], "pasha": ["koncerz"], "grenadier": ["musket"], "prussian": ["musket"], "french": ["charleville"], "frofficer": ["szabla"],
	"bolshevik": ["wz29", "revolver"], "freikorps": ["wz29", "revolver"], "wehr": ["wz29", "vis"], "soviet": ["wz29", "revolver"], "soldier": ["ak"], "guardsman": ["ak"], "gunman": ["ak"], "bodyguard": ["vis"], "kingpin": ["ak"]}


static func node(kind: String, town: Node3D) -> Node3D:
	var n := Node3D.new()
	var put := func(mesh: Mesh, at: Vector3, col: Color, turn := Vector3.ZERO, shine := 0.7) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = at
		mi.rotation = turn
		mi.material_override = town._paintbox(col, shine)
		mi.visibility_range_end = 90.0
		n.add_child(mi)
	var box := func(size: Vector3) -> BoxMesh:
		var b := BoxMesh.new()
		b.size = size
		return b
	var can := func(r: float, h: float, top := -1.0) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.bottom_radius = r
		c.top_radius = r if top < 0.0 else top
		c.height = h
		c.radial_segments = 14
		return c
	var ball := func(r: float) -> SphereMesh:          # (used for the glint too)
		var s := SphereMesh.new()
		s.radius = r
		s.height = r * 2.0
		s.radial_segments = 14
		s.rings = 7
		return s
	var dropped := kind.begins_with("arm:") or kind.begins_with("trap:") or kind == "ammo"
	if kind.begins_with("arm:"):                              # a weapon, lying where it fell
		var mi := MeshInstance3D.new()
		mi.mesh = Arms.welded(kind.substr(4))
		mi.position.y = 0.07
		mi.rotation = Vector3(0, 0, PI * 0.5)
		mi.visibility_range_end = 90.0
		n.add_child(mi)
	elif kind == "ammo":                                      # a tin box, open, and what's in it
		put.call(box.call(Vector3(0.30, 0.16, 0.18)), Vector3(0, 0.08, 0), Color(0.24, 0.27, 0.17))
		put.call(box.call(Vector3(0.30, 0.02, 0.18)), Vector3(0, 0.21, -0.12), Color(0.24, 0.27, 0.17), Vector3(1.1, 0, 0))
		for i in 6:
			put.call(can.call(0.013, 0.09, 0.006), Vector3(-0.105 + 0.042 * i, 0.19, 0.02), Color(0.80, 0.58, 0.24), Vector3.ZERO, 0.3)
	elif dropped:                                             # two of them, on a bit of cloth
		put.call(box.call(Vector3(0.42, 0.015, 0.34)), Vector3(0, 0.008, 0), Color(0.42, 0.38, 0.28))
		for s: float in [-0.08, 0.08]:
			put.call(can.call(0.045, 0.15, 0.04) if kind != "trap:garlic" else ball.call(0.05), Vector3(s, 0.09, s * 0.5), Color(0.26, 0.29, 0.20) if kind != "trap:pitch" else Color(0.30, 0.42, 0.26), Vector3.ZERO, 0.35)
			put.call(can.call(0.018, 0.06), Vector3(s, 0.19, s * 0.5), Color(0.62, 0.60, 0.55) if kind != "trap:pitch" else Color(0.80, 0.74, 0.60))
	if not dropped:
		put.call(box.call(Vector3(0.62, 0.30, 0.44)), Vector3(0, 0.15, 0), WOOD)                    # a box somebody left on the ground
	for y: float in ([0.08, 0.22] if not dropped else []):
		put.call(box.call(Vector3(0.65, 0.07, 0.47)), Vector3(0, y, 0), WOOD.lightened(0.14))
	match kind if not dropped else "nothing":
		"nothing":
			pass
		"pierogi", "kluski":
			put.call(can.call(0.20, 0.03, 0.27), Vector3(0, 0.325, 0), Color(0.88, 0.87, 0.83), Vector3.ZERO, 0.3)
			for i in 5:
				var mi := MeshInstance3D.new()
				mi.mesh = Pierogi.mesh(0)
				mi.scale = Vector3.ONE * 0.42
				var a := TAU * i / 4.0
				mi.position = Vector3(cos(a) * 0.12, 0.36, sin(a) * 0.12) if i < 4 else Vector3(0, 0.43, 0)
				mi.rotation.y = a * 1.3
				mi.visibility_range_end = 90.0
				n.add_child(mi)
		"kielbasa", "kabanosy", "griot":
			for i in 4:
				put.call(can.call(0.028, 0.44), Vector3(-0.09 + 0.06 * i, 0.335, 0), Color(0.45, 0.13, 0.08), Vector3(PI / 2, 0.12 * (i - 1.5), 0), 0.35)
		"honey", "herbs", "vinegar":
			for i in 2:
				put.call(can.call(0.075, 0.17), Vector3(-0.1 + 0.2 * i, 0.385, 0.02), {"honey": Color(0.85, 0.52, 0.10), "herbs": Color(0.25, 0.36, 0.16)}.get(kind, Color(0.75, 0.75, 0.60)), Vector3.ZERO, 0.2)
				put.call(can.call(0.08, 0.03), Vector3(-0.1 + 0.2 * i, 0.48, 0.02), Color(0.86, 0.80, 0.66))
		"beer", "mead", "tea", "milk", "soup", "bigos":
			put.call(can.call(0.13, 0.24, 0.12), Vector3(-0.06, 0.42, 0), {"milk": Color(0.90, 0.90, 0.86), "beer": Color(0.45, 0.28, 0.12), "mead": Color(0.45, 0.28, 0.12)}.get(kind, Color(0.42, 0.45, 0.47)), Vector3.ZERO, 0.35)
			put.call(can.call(0.05, 0.09), Vector3(0.18, 0.345, 0.05), Color(0.80, 0.78, 0.72), Vector3.ZERO, 0.4)
		"apple", "mango", "berries", "cassava":
			for i in 9:
				var a := i * 2.4
				put.call(ball.call(0.055), Vector3(cos(a) * 0.03 * i * 0.9, 0.35, sin(a) * 0.02 * i * 0.9), {"apple": Color(0.72, 0.12, 0.08), "mango": Color(0.90, 0.55, 0.12), "berries": Color(0.22, 0.12, 0.35)}.get(kind, Color(0.55, 0.40, 0.26)).lightened(0.06 * (i % 3)), Vector3.ZERO, 0.35)
		"aid":
			put.call(box.call(Vector3(0.36, 0.20, 0.24)), Vector3(0, 0.40, 0), Color(0.92, 0.92, 0.90))
			for q: Vector3 in [Vector3(0.14, 0.012, 0.045), Vector3(0.045, 0.012, 0.14)]:
				put.call(box.call(q), Vector3(0, 0.505, 0), Color(0.80, 0.08, 0.08))
		_:                                                    # bread, cheese
			for i in 2:
				var mi := MeshInstance3D.new()
				mi.mesh = ball.call(0.15)
				mi.scale = Vector3(1.15, 0.62, 0.85)
				mi.position = Vector3(-0.13 + 0.26 * i, 0.38, 0.02)
				mi.material_override = town._paintbox(Color(0.62, 0.37, 0.16) if kind != "cheese" else Color(0.88, 0.68, 0.25), 0.85)
				mi.visibility_range_end = 90.0
				n.add_child(mi)
	var glint := MeshInstance3D.new()                         # a little light over it, so you see it from across the street
	var g: SphereMesh = ball.call(0.07)
	g.radial_segments = 4
	g.rings = 1
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.88, 0.62) if not dropped else Color(0.86, 0.50, 1.0)          # (what an enemy dropped: violet)
	g.material = m
	glint.mesh = g
	glint.position.y = 1.0 if not dropped else 0.75
	glint.visibility_range_end = 45.0
	glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(glint)
	return n
