extends RefCounted
## Everything that drives, rolls, walks on two iron legs or flies on four rotors (asked, 28 December 2026: "some of the other things still look kind of blocky", after Hold the Line).
## Built out of plates, lathes and pipes by battle/models_mats.gd (MB) and models_ground.gd. make(kind, army): a new one; move(it, speed, turn, dt): wheels, tracks, legs and rotors go round;
## burnt(it): charred. Facing -Z, the origin on the ground. Everything's about as big as it was when it was made of boxes: what bullets hit and paths go round didn't change (fighter.gd).
const K := preload("res://scripts/battle/models_mats.gd")
const G := preload("res://scripts/battle/models_ground.gd")
const MB = K.MB
const Marks := preload("res://scripts/marks.gd")

const BRONZE := Color(0.56, 0.41, 0.19)
const IRON := Color(0.15, 0.15, 0.155)
const WOOD := Color(0.40, 0.29, 0.18)
const GREEN_WOOD := Color(0.27, 0.35, 0.27)
const RED := Color(0.80, 0.05, 0.07)

static var _kept := {}


static func make(kind: String, army := "") -> Node3D:
	var key := kind + "/" + army
	if not _kept.has(key):
		var n: Node3D
		var camo := "plain"
		match kind:
			"scout":
				n = _scout(army)
				camo = army if army in ["ru", "de", "eu"] else "ru"
			"armcar":
				n = _armcar(army)
				camo = "kaiser" if army == "kaiser" else "red"
			"tank":
				n = _tank()
				camo = "t34"
			"hydrant":
				n = _hydrant()
				camo = "zomo"
			"robot":
				n = _robot()
				camo = "eu"
			"drone":
				n = _drone()
				camo = "eu"
			"wagon":
				n = _wagon(float(army) if army != "" else 2.95)
				camo = "wood"
			"handcart":
				n = _handcart()
			"bruno_gun":
				n = _bruno_gun()
			"bruno_men":
				n = _bruno_men()
			"bruno_loco":
				n = _bruno_loco()
			"loco":
				n = _loco(float(army))
			"coach":
				n = _coach(float(army))
			_:
				n = _fieldgun()
				camo = "wood"
		_dress(n, camo)
		_own(n, n)
		var ps := PackedScene.new()
		ps.pack(n)
		n.free()
		_kept[key] = ps
	var m: Node3D = (_kept[key] as PackedScene).instantiate()
	_know(m, kind)
	return m


## Which come in which level: made while its town loads (folk.gd ahead()), so that none makes the game stand still when it first turns up
const OF := {"1794": ["fieldgun"], "haiti": ["fieldgun"], "1920": ["armcar/red"], "1921": ["armcar/kaiser", "bruno_gun", "bruno_men", "bruno_loco"], "1945": ["tank"], "1981": ["hydrant"], "1983": ["hydrant"], "fall": ["scout", "drone"], "allotment": ["scout"], "pocket": ["scout", "robot", "drone"]}
static func ahead(level: String, armies: Array) -> void:
	for q: String in OF.get(level, []):
		var p := q.split("/")
		for a: String in (armies if q == "scout" and not armies.is_empty() else [p[1] if p.size() > 1 else ""]):
			make(p[0], a).free()


static func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		_own(c, root)


static func _dress(n: Node, camo: String) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.visibility_range_end = 420.0
		var kinds: PackedStringArray = mi.mesh.get_meta("kinds", PackedStringArray()) if mi.mesh else PackedStringArray()
		for i in kinds.size():
			mi.set_surface_override_material(i, K.for_kind(kinds[i], camo, -1, "ground"))
	for c in n.get_children():
		_dress(c, camo)


## Flags and stars, on a mesh of their own in the colours people wear (they shine a little: marks.gd)
static func _marked(root: Node3D, draw: Callable) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	draw.call(st)
	st.generate_normals()
	var mi := K.mesh_node(root, "Marks", st.commit())
	mi.material_override = load("res://scripts/folk.gd").paint()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ------------------------------------------------------------------ moving
static func _know(m: Node3D, kind: String) -> void:
	var a := {"kind": kind, "t": 0.0, "burnt": false, "l": 0.0, "r": 0.0}
	var sk := m.get_node_or_null("Body") as Skeleton3D
	a["sk"] = sk
	if sk:
		var w: Array = []
		var i := 0
		while sk.find_bone("Wheel%d" % i) >= 0:
			var b := sk.find_bone("Wheel%d" % i)
			w.append([b, sk.get_bone_rest(b).origin])
			i += 1
		a["wheels"] = w
	if m.has_node("TrackL"):
		a["tl"] = m.get_node("TrackL")
		a["tr"] = m.get_node("TrackR")
		a["link"] = float((a["tl"] as MeshInstance3D).mesh.get_meta("link", 0.165))
		a["ends"] = [sk.find_bone("SprocketL"), sk.find_bone("IdlerL"), sk.find_bone("SprocketR"), sk.find_bone("IdlerR")]
	if kind == "robot":
		a["own"] = randf() * 3.4
		for q: String in ["Top/Head/Eye", "Top/EyeCracks"]:
			(m.get_node(q) as GeometryInstance3D).set_instance_shader_parameter("own", float(a["own"]) * 7.0)
	m.set_meta("go", a)


## speed in m/s (forwards), turn in radians a second (to the left)
static func move(m: Node3D, speed: float, turn: float, dt: float) -> void:
	var a: Dictionary = m.get_meta("go", {})
	if a.is_empty() or a["burnt"]:
		return
	a["t"] += dt
	match str(a["kind"]):
		"robot":
			_walk(m, a, speed, dt)
			return
		"drone":
			for i in 4:
				(m.get_node("Rotor%d" % i) as Node3D).rotation.y += dt * (43.0 if i % 2 == 0 else -43.0)
			return
	var sk: Skeleton3D = a["sk"]
	if sk == null or absf(speed) + absf(turn) < 0.01:
		return
	var tracks: bool = a.has("tl")
	var half := 1.15
	a["l"] = fposmod(a["l"] + (speed - (turn * half if tracks else 0.0)) * dt, 1000.0)
	a["r"] = fposmod(a["r"] + (speed + (turn * half if tracks else 0.0)) * dt, 1000.0)
	for q: Array in a["wheels"]:
		var o: Vector3 = q[1]
		var spin := Quaternion(Vector3.RIGHT, fmod(-float(a["l"] if o.x < 0.0 else a["r"]) / o.y, TAU))
		if not tracks and o.z < 0.0 and absf(speed) > 0.3:                      # the front ones steer
			spin = Quaternion(Vector3.UP, clampf(turn / maxf(1.5, absf(speed)) * 2.4, -0.5, 0.5)) * spin
		sk.set_bone_pose_rotation(q[0], spin)
	if tracks:
		(a["tl"] as GeometryInstance3D).set_instance_shader_parameter("scroll", float(a["l"]) / float(a["link"]))
		(a["tr"] as GeometryInstance3D).set_instance_shader_parameter("scroll", float(a["r"]) / float(a["link"]))
		for i in 4:
			sk.set_bone_pose_rotation(a["ends"][i], Quaternion(Vector3.RIGHT, fmod(-float(a["l"] if i < 2 else a["r"]) / 0.29, TAU)))


## One foot after the other: the thigh swings, the knee bends as the foot comes forward, the whole body sinks and leans over the leg it stands on
static func _walk(m: Node3D, a: Dictionary, speed: float, dt: float) -> void:
	a["k"] = lerpf(float(a.get("k", 0.0)), clampf(absf(speed) / 1.6, 0.0, 1.0), minf(1.0, dt * 5.0))
	var k: float = a["k"]
	a["l"] = fmod(float(a["l"]) + dt * (2.4 + absf(speed) * 1.25) * minf(1.0, k * 3.0), TAU)
	var f: float = a["l"]
	var top: Node3D = m.get_node("Top")
	for i in 2:
		var w := f + PI * i
		var hip: Node3D = m.get_node("Hip%d" % i)
		hip.rotation.x = sin(w) * 0.50 * k
		(hip.get_node("Knee") as Node3D).rotation.x = -maxf(0.0, cos(w)) * 0.75 * k
		(hip.get_node("Knee/Foot") as Node3D).rotation.x = -hip.rotation.x - (hip.get_node("Knee") as Node3D).rotation.x
	top.position.y = 1.66 - absf(sin(f)) * 0.09 * k + sin(a["t"] * 1.7) * 0.008
	top.rotation = Vector3(-0.05 * k, sin(f) * -0.08 * k, cos(f) * 0.045 * k)
	var tic := 0.0                                                     # something in it pulls: now and then its head jerks to one side, and it shudders
	if a.get("ill", 1.0) > 0.0:
		var when := fmod(float(a["t"]) + float(a.get("own", 0.0)), 3.4)
		if when < 0.55:
			tic = signf(sin(float(a.get("own", 0.0)) * 9.0)) * (1.0 if fmod(when, 0.16) < 0.09 else 0.35) * (1.0 - when / 0.55)
	(top.get_node("Head") as Node3D).rotation = Vector3(0, sin(a["t"] * 0.7) * 0.30 * (1.0 - k) + tic * 0.42, tic * 0.30)
	top.rotation.y += tic * 0.035
	(top.get_node("Claw") as Node3D).rotation.x = 0.15 - sin(f) * 0.28 * k
	if a.get("cook", 0.0) > 0.0:                                       # (harmonia.gd: pierogi)
		(top.get_node("Claw") as Node3D).rotation.x = -0.35 + 0.32 * sin(float(a["t"]) * 4.3 + float(a.get("own", 0.0)))
		top.rotation.x = -0.06 - 0.04 * sin(float(a["t"]) * 4.3 + float(a.get("own", 0.0)))


static func burnt(m: Node3D) -> void:
	var a: Dictionary = m.get_meta("go", {})
	if a.is_empty():
		return
	a["burnt"] = true
	_char(m)
	var sk: Skeleton3D = a["sk"]
	if sk and not a.has("tl"):
		for q: Array in a["wheels"]:
			sk.set_bone_pose_scale(q[0], Vector3(0.94, 0.86, 0.86))


static func _char(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var kinds: PackedStringArray = mi.mesh.get_meta("kinds", PackedStringArray()) if mi.mesh else PackedStringArray()
		if n.name.begins_with("Marks") or n.name.begins_with("Eye"):
			mi.visible = false
		for i in kinds.size():
			mi.set_surface_override_material(i, K.simple("char_skin" if kinds[i].ends_with("_skin") else "char"))
	for c in n.get_children():
		_char(c)


# ------------------------------------------------------------------ small things
static func _both(x: float, r: float, zs: Array) -> Array:
	var out := []
	for z: float in zs:
		out.append(Vector3(-x, r, z))
		out.append(Vector3(x, r, z))
	return out


## Wheels drawn by draw(h, left), each on its own bone
static func _wheels(h: MB, at: Array, draw: Callable) -> Array:
	var bones := [["Hull", -1, Transform3D.IDENTITY]]
	for i in at.size():
		h.bone = bones.size()
		bones.append(["Wheel%d" % i, 0, Transform3D(Basis.IDENTITY, at[i])])
		h.push_at(at[i])
		draw.call(h, (at[i] as Vector3).x < 0.0)
		h.pop()
	h.bone = 0
	return bones


## A wheel with spokes about the X axis: the rim, a tyre of iron or rubber, a turned hub
static func spoked(h: MB, r: float, w: float, spokes: int, wood: Color, tyre: Color, metal := 0.6) -> void:
	h.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	var hw := w * 0.5
	h.raw(wood, 0.75)
	h.lathe(PackedVector2Array([Vector2(r - 0.105, -hw * 0.8), Vector2(r - 0.02, -hw * 0.9), Vector2(r - 0.02, hw * 0.9), Vector2(r - 0.105, hw * 0.8), Vector2(r - 0.115, 0), Vector2(r - 0.105, -hw * 0.8)]), 28, true, 40.0)
	h.raw(tyre, 0.55, metal)
	h.lathe(PackedVector2Array([Vector2(r - 0.022, -hw), Vector2(r - 0.004, -hw), Vector2(r, -hw + 0.006), Vector2(r, hw - 0.006), Vector2(r - 0.004, hw), Vector2(r - 0.022, hw)]), 28, true, 40.0)
	h.raw(wood.darkened(0.12), 0.7)
	h.lathe(PackedVector2Array([Vector2(0, -hw * 1.6), Vector2(r * 0.10, -hw * 1.6), Vector2(r * 0.17, -hw * 0.7), Vector2(r * 0.17, hw * 0.7), Vector2(r * 0.12, hw * 1.8), Vector2(0, hw * 1.8)]), 14, true, 45.0)
	h.raw(tyre, 0.5, metal)
	for y: float in [-hw * 0.75, hw * 0.75]:
		h.cyl(Vector3(0, y - 0.012, 0), Vector3(0, y + 0.012, 0), r * 0.18, 14)
	h.cyl(Vector3(0, hw * 1.8, 0), Vector3(0, hw * 1.8 + 0.03, 0), r * 0.085, 10)
	h.raw(wood, 0.75)
	for i in spokes:
		var a := TAU * i / spokes
		var d := Vector3(cos(a), 0, sin(a))
		h.cyl(d * r * 0.14, d * (r - 0.09), r * 0.045, 7, false, r * 0.034)
	h.pop()


## A row of rivets from a to b, standing out along n
static func rivets(h: MB, a: Vector3, b: Vector3, n: Vector3, gap := 0.13, r := 0.014) -> void:
	var c := maxi(1, int(a.distance_to(b) / gap))
	for i in c + 1:
		var p := a.lerp(b, float(i) / c)
		h.cyl(p, p + n * r * 0.8, r, 6, true, r * 0.5)


static func pipe(h: MB, path: Array, r: float, n := 8, knees := true) -> void:
	for i in path.size() - 1:
		h.cyl(path[i], path[i + 1], r, n, knees and (i == 0 or i == path.size() - 2))
		if i > 0 and knees:
			h.sphere(path[i], r, n, 4)


## A mudguard over a wheel at (x, y, z)
static func guard(h: MB, x0: float, x1: float, y: float, z: float, r: float, from := 0.05, to := 0.95) -> void:
	var arc := PackedVector2Array()
	for k in 13:
		var a := PI * lerpf(from, to, k / 12.0)
		arc.append(Vector2(z + cos(a) * r, y + sin(a) * r))
	for k in 13:
		var a := PI * lerpf(to, from, k / 12.0)
		arc.append(Vector2(z + cos(a) * (r - 0.03), y + sin(a) * (r - 0.03)))
	h.stack_x(arc, [[x0, 0.0], [x1, 0.0]])


static func _oval(rx: float, rz: float, n: int, square := 0.72, back := 1.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		var c := cos(a)
		var s := sin(a)
		p.append(Vector2(signf(c) * pow(absf(c), square) * rx, signf(s) * pow(absf(s), square) * rz * (back if s > 0.0 else 1.0)))
	return p


# ------------------------------------------------------------------ 2027 and 2032: the soldiers' four-by-four, with whose it is on every side
static func _scout(army: String) -> Node3D:
	var root := G.jeep({"wheels": _both(0.95, 0.45, [-1.6, 1.6]), "wheel_r": 0.45, "turret_pos": Vector3(0, 1.95, 0.3), "gun_pos": Vector3(0, 0.25, -0.2), "gun_len": 1.6})
	if Marks.COLOURS.has(army):
		_marked(root, func(mk: SurfaceTool) -> void:
			for q: float in [-1.0, 1.0]:
				Marks.flag(mk, army, Vector3(1.072 * q, 1.16, 0.02), Vector3(0, 0, q), Vector3.UP, Vector3(q, 0, 0), 0.62, 0.34)
			Marks.flag(mk, army, Vector3(0, 1.258, -1.45), Vector3.RIGHT, Vector3(0, -0.073, -1).normalized(), Vector3(0, 1, -0.073).normalized(), 0.86, 0.54)
			Marks.flag(mk, army, Vector3(0, 1.19, 2.285), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.62, 0.30))
	return root


# ------------------------------------------------------------------ 1920, 1921: a lorry with boiler plate all round it and a turret with one machine gun
static func _armcar(army: String) -> Node3D:
	var root := Node3D.new()
	root.name = "armcar"
	var h := MB.new()
	h.skinned = true
	h.dirt_top = 1.7
	h.dark(0.07)                                                # the lorry underneath
	h.box(Vector3(0, 0.62, -0.1), Vector3(0.80, 0.14, 4.5))
	for z: float in [-1.75, 1.35]:
		h.cyl(Vector3(-0.85, 0.46, z), Vector3(0.85, 0.46, z), 0.055, 10)
		for s: float in [-1.0, 1.0]:                            # leaf springs
			for i in 3:
				h.box(Vector3(0.52 * s, 0.535 + i * 0.022, z), Vector3(0.07, 0.018, 0.90 - i * 0.22))
	h.paint()
	h.loft([G.sec6(-0.98, 0.66, 0.92, 1.72, 0.92, 0.80), G.sec6(-0.80, 0.66, 0.92, 1.80, 0.95, 0.84), G.sec6(1.75, 0.66, 0.92, 1.80, 0.95, 0.84), G.sec6(2.02, 0.66, 0.90, 1.52, 0.90, 0.78)])
	h.loft([G.sec6(-2.42, 0.62, 0.86, 1.22, 0.55, 0.44), G.sec6(-2.30, 0.60, 0.90, 1.30, 0.62, 0.50), G.sec6(-0.95, 0.60, 0.94, 1.42, 0.68, 0.54)])          # the bonnet
	h.paint(0.92)
	G.skin(h, [Vector3(-0.60, 1.40, -0.985), Vector3(-0.10, 1.40, -0.985), Vector3(-0.10, 1.64, -0.985), Vector3(-0.60, 1.64, -0.985)], 0.03, 0.005)          # flaps over the driver's slits
	G.skin(h, [Vector3(0.10, 1.40, -0.985), Vector3(0.60, 1.40, -0.985), Vector3(0.60, 1.64, -0.985), Vector3(0.10, 1.64, -0.985)], 0.03, 0.005)
	h.dark(0.015)
	for x: float in [-0.35, 0.35]:
		h.box(Vector3(x, 1.53, -1.022), Vector3(0.30, 0.035, 0.008))
	for i in 7:                                                 # the armoured shutters before the radiator
		h.paint(0.80 if i % 2 == 0 else 0.92)
		h.push_at(Vector3(0, 0.80 + i * 0.062, -2.425), Basis(Vector3.RIGHT, 0.5))
		h.box(Vector3.ZERO, Vector3(0.84 - i * 0.02, 0.055, 0.014))
		h.pop()
	for s: float in [-1.0, 1.0]:
		var n := Vector3(s, 0.13, 0).normalized()
		h.paint(0.86)
		for i in 6:                                             # louvres along the bonnet
			h.push_at(Vector3(s * (0.665), 1.06, -2.02 + i * 0.16), Basis(Vector3.UP, 0.35 * s) * Basis(Vector3.BACK, 0.22 * s))
			h.box(Vector3.ZERO, Vector3(0.02, 0.22, 0.05))
			h.pop()
		h.paint(0.94)                                           # the door, with hinges, a handle and a slit
		G.skin(h, [Vector3(s * 0.952, 0.94, -0.55), Vector3(s * 0.952, 0.94, 0.10), Vector3(s * 0.862, 1.66, 0.10), Vector3(s * 0.862, 1.66, -0.55)] if s > 0.0 else [Vector3(s * 0.952, 0.94, 0.10), Vector3(s * 0.952, 0.94, -0.55), Vector3(s * 0.862, 1.66, -0.55), Vector3(s * 0.862, 1.66, 0.10)], 0.022, 0.0)
		h.dark(0.02)
		for z: float in [-0.22]:
			h.push_at(Vector3(s * 0.893, 1.52, z), Basis(Vector3.BACK, 0.125 * s))
			h.box(Vector3.ZERO, Vector3(0.05, 0.030, 0.24))
			h.pop()
		h.dark(0.14)
		for y: float in [1.04, 1.52]:
			h.cyl(Vector3(s * (0.965 - (y - 0.94) * 0.125), y - 0.05, 0.12), Vector3(s * (0.965 - (y - 0.94) * 0.125), y + 0.05, 0.12), 0.018, 8)
		h.cyl(Vector3(s * 0.955, 1.22, -0.46), Vector3(s * 0.955, 1.22, -0.36), 0.012, 6)
		h.paint(0.80)                                           # rivets along every edge
		for y: float in [0.98, 1.74]:
			var x := s * (0.945 - (y - 0.92) * 0.125)
			rivets(h, Vector3(x, y, -0.74), Vector3(x, y, 1.72), n)
		for z: float in [-0.74, 0.22, 1.72]:
			rivets(h, Vector3(s * 0.938, 0.98, z), Vector3(s * 0.845, 1.74, z), n)
		rivets(h, Vector3(s * 0.632, 0.98, -2.22), Vector3(s * 0.67, 0.98, -1.02), n, 0.15)
		rivets(h, Vector3(s * 0.505, 1.295, -2.22), Vector3(s * 0.545, 1.41, -1.02), Vector3(s, 0.6, 0).normalized(), 0.15)
		h.paint(0.88)                                           # mudguards and the running board between
		guard(h, 0.70 * s, 1.03 * s, 0.46, -1.75, 0.60)
		guard(h, 0.96 * s, 1.03 * s, 0.46, 1.35, 0.60)
		h.bbox(Vector3(0.93 * s, 0.50, -0.30), Vector3(0.24, 0.035, 1.75), 0.01)
		h.raw(WOOD, 0.85)                                       # a plank and a box to get out of the mud with
		h.bbox(Vector3(0.95 * s, 0.57, -0.35), Vector3(0.17, 0.045, 1.35), 0.006)
		h.raw(Color(0.62, 0.50, 0.24), 0.32, 0.8)               # brass lamps
		h.lathe_on(Vector3(0.50 * s, 1.10, -2.50), Vector3(0, 0, -1), PackedVector2Array([Vector2(0, -0.10), Vector2(0.06, -0.09), Vector2(0.115, 0.02), Vector2(0.125, 0.06), Vector2(0.105, 0.07), Vector2(0.09, 0.035), Vector2(0, 0.03)]), 16)
		h.lamp(Color(0.86, 0.83, 0.70), 0.03)
		h.cyl(Vector3(0.50 * s, 1.10, -2.53), Vector3(0.50 * s, 1.10, -2.565), 0.098, 16)
		h.dark(0.1)
		h.cyl(Vector3(0.50 * s, 0.80, -2.44), Vector3(0.50 * s, 1.02, -2.48), 0.018, 6)
		h.steel(0.18)
		h.cyl(Vector3(0.40 * s, 0.62, -2.35), Vector3(0.40 * s, 0.62, -2.62), 0.035, 8)
	h.steel(0.2)
	h.bbox(Vector3(0, 0.62, -2.63), Vector3(1.35, 0.12, 0.05), 0.012)
	h.paint(0.9)
	h.bbox(Vector3(0, 1.10, 2.03), Vector3(0.80, 0.55, 0.05), 0.015)
	rivets(h, Vector3(-0.36, 1.34, 2.056), Vector3(0.36, 1.34, 2.056), Vector3.BACK)
	rivets(h, Vector3(-0.36, 0.88, 2.056), Vector3(0.36, 0.88, 2.056), Vector3.BACK)
	h.push_at(Vector3(0.0, 1.12, 2.13))                          # the spare wheel
	h.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	spoked(h, 0.40, 0.11, 10, GREEN_WOOD, Color(0.07, 0.07, 0.07), 0.0)
	h.pop()
	h.pop()
	h.dark(0.12)
	pipe(h, [Vector3(0.62, 0.60, 0.2), Vector3(0.80, 0.55, 1.6), Vector3(0.80, 0.55, 2.2)], 0.035)
	h.raw(Color(0.33, 0.30, 0.22), 0.92)                         # a tarpaulin rolled up on the deck
	h.cyl(Vector3(-0.55, 1.88, 1.55), Vector3(0.55, 1.88, 1.55), 0.095, 10)
	h.dark(0.1)
	for x: float in [-0.35, 0.35]:
		h.cyl(Vector3(x - 0.012, 1.88, 1.55), Vector3(x + 0.012, 1.88, 1.55), 0.10, 10)
	# the turret
	var o := Vector3(0, 1.80, 0.45)
	h.push_at(o)
	h.paint(0.96)
	h.lathe(PackedVector2Array([Vector2(0.66, 0.0), Vector2(0.66, 0.05), Vector2(0.62, 0.06), Vector2(0.59, 0.50), Vector2(0.56, 0.54), Vector2(0.20, 0.60), Vector2(0, 0.61)]), 28, true, 30.0)
	h.paint(0.80)
	for i in 24:
		var a := TAU * i / 24.0
		var d := Vector3(cos(a), 0, sin(a))
		for y: float in [0.11, 0.46]:
			var p := d * (0.625 - y * 0.068) + Vector3.UP * y
			h.cyl(p, p + d * 0.012, 0.014, 6, true, 0.007)
	G.hatch(h, Vector3(0, 0.585, 0.20), 0.21)
	h.dark(0.02)
	for a: float in [0.9, -0.9, 2.3, -2.3]:
		h.push_at(Vector3(sin(a) * 0.598, 0.38, -cos(a) * 0.598), Basis(Vector3.UP, -a))
		h.box(Vector3.ZERO, Vector3(0.16, 0.022, 0.012))
		h.pop()
	h.paint(0.88)
	h.bbox(Vector3(0, 0.28, -0.60), Vector3(0.36, 0.30, 0.10), 0.025)
	h.raw(Color(0.16, 0.17, 0.15), 0.5, 0.5)                     # the machine gun in its water jacket
	h.lathe_on(Vector3(0, 0.29, -0.62), Vector3.FORWARD, PackedVector2Array([Vector2(0, 0), Vector2(0.060, 0), Vector2(0.060, 0.56), Vector2(0.050, 0.58), Vector2(0.022, 0.585), Vector2(0.022, 0.68), Vector2(0.030, 0.69), Vector2(0.030, 0.74), Vector2(0.010, 0.74), Vector2(0, 0.70)]), 14, true, 40.0)
	h.pop()
	var tyre := Color(0.10, 0.10, 0.10)
	var bones := _wheels(h, _both(0.86, 0.46, [-1.75, 1.35]), func(b: MB, left: bool) -> void:
		b.push(Transform3D(Basis(Vector3.UP, PI if left else 0.0), Vector3.ZERO))
		spoked(b, 0.46, 0.13, 12, GREEN_WOOD if army != "kaiser" else Color(0.30, 0.31, 0.31), tyre, 0.0)
		b.pop())
	K.skinned_mesh(root, "Body", h.commit("armcar"), bones)
	_marked(root, func(mk: SurfaceTool) -> void:
		for q: float in [-1.0, 1.0]:
			var up := Vector3(-0.125 * q, 1, 0).normalized()
			var out := Vector3(q, 0.125, 0).normalized()
			if army == "kaiser":
				Marks.flag(mk, "kaiser", Vector3(0.905 * q, 1.34, 0.92) + out * 0.012, Vector3(0, 0, q), up, out, 0.86, 0.52)
			else:                                            # the red star, so you know whose it is
				Marks.star(mk, Vector3(0.905 * q, 1.34, 0.92) + out * 0.012, Vector3(0, 0, q), up, 0.37, Marks.WHITE)
				Marks.star(mk, Vector3(0.905 * q, 1.34, 0.92) + out * 0.016, Vector3(0, 0, q), up, 0.32, RED)
		if army == "kaiser":
			Marks.flag(mk, "kaiser", Vector3(0, 1.383, -1.55), Vector3.RIGHT, Vector3(0, -0.089, -1).normalized(), Vector3.UP, 0.62, 0.40)
		else:
			Marks.star(mk, Vector3(0, 1.383, -1.55), Vector3.RIGHT, Vector3(0, -0.089, -1).normalized(), 0.30, RED))
	return root


# ------------------------------------------------------------------ 1945: sloping armour, five big wheels a side, a round cast turret
static func _tank() -> Node3D:
	var root := Node3D.new()
	root.name = "tank"
	var h := MB.new()
	h.skinned = true
	h.dirt_top = 1.4
	h.paint(0.85)
	h.stack_x(PackedVector2Array([Vector2(-2.10, 0.42), Vector2(2.15, 0.42), Vector2(2.62, 0.74), Vector2(2.66, 0.98), Vector2(-2.72, 0.98), Vector2(-2.56, 0.72)]), [[-0.90, 0.0], [0.90, 0.0]])
	h.paint()
	h.loft([G.sec6(-2.74, 0.93, 0.96, 1.00, 1.36, 1.34), G.sec6(-1.86, 0.94, 0.98, 1.50, 1.40, 1.04), G.sec6(1.72, 0.94, 0.98, 1.50, 1.40, 1.04), G.sec6(2.66, 0.94, 0.98, 1.06, 1.38, 1.30)])
	h.paint(0.93)                                               # the plate where the two halves of the nose meet
	h.cyl(Vector3(-1.34, 0.965, -2.73), Vector3(1.34, 0.965, -2.73), 0.055, 10)
	var slope := Vector3(0, 0.52, 0.88).normalized()
	var out := Vector3(0, 0.88, -0.52).normalized()
	var lie := Basis(Vector3.RIGHT, out, Vector3.RIGHT.cross(out)).orthonormalized()
	var on := func(x: float, k: float, up := 0.0) -> Vector3: return Vector3(x, 1.0, -2.74) + slope * k + out * up
	h.push(Transform3D(lie, on.call(-0.40, 0.62, 0.03)))         # the driver's hatch with two periscopes
	h.bbox(Vector3.ZERO, Vector3(0.62, 0.08, 0.56), 0.03)
	h.paint(0.8)
	for x: float in [-0.14, 0.14]:
		h.bbox(Vector3(x, 0.06, -0.12), Vector3(0.18, 0.07, 0.10), 0.015)
	h.cyl(Vector3(-0.22, 0.05, 0.27), Vector3(0.22, 0.05, 0.27), 0.032, 8)
	h.pop()
	h.paint(0.9)                                                # the gunner's ball
	h.sphere(on.call(0.48, 0.60, 0.0), 0.20, 16, 8)
	h.dark(0.10)
	h.cyl(on.call(0.48, 0.60, 0.05) + Vector3(0, 0.02, -0.1), on.call(0.48, 0.60, 0.05) + Vector3(0, 0.03, -0.46), 0.030, 10)
	h.steel(0.22)                                               # spare track links across the nose, tow hooks, a lamp, a horn
	for i in 4:
		h.push(Transform3D(lie, on.call(-0.60 + i * 0.40, 0.17, 0.03)))
		h.bbox(Vector3.ZERO, Vector3(0.37, 0.045, 0.16), 0.012)
		h.box(Vector3(0, 0.035, 0), Vector3(0.05, 0.05, 0.05))
		h.pop()
	for x: float in [-0.95, 0.95]:
		G.tow_hook(h, Vector3(x, 0.84, -2.70))
		G.tow_hook(h, Vector3(x, 0.84, 2.68), true)
	h.paint(0.85)
	h.lathe_on(on.call(-0.92, 0.50, 0.09), Vector3.FORWARD, PackedVector2Array([Vector2(0, -0.10), Vector2(0.06, -0.07), Vector2(0.095, 0.02), Vector2(0.095, 0.05), Vector2(0.08, 0.05), Vector2(0.07, 0.02), Vector2(0, 0.015)]), 14)
	h.lamp(Color(0.86, 0.86, 0.80), 0.03)
	h.cyl(on.call(-0.92, 0.50, 0.09) + Vector3(0, 0, -0.018), on.call(-0.92, 0.50, 0.09) + Vector3(0, 0, -0.03), 0.074, 14)
	for s: float in [-1.0, 1.0]:
		h.paint(0.90)                                           # track guards, a little bent
		h.box(Vector3(1.19 * s, 1.005, 0.0), Vector3(0.50, 0.022, 5.5))
		h.push_at(Vector3(1.19 * s, 0.97, -2.86), Basis(Vector3.RIGHT, -0.5))
		h.box(Vector3.ZERO, Vector3(0.50, 0.02, 0.28))
		h.pop()
		h.paint(0.97)                                           # fuel drums on the sloping side, strapped down
		for z: float in [0.55, 1.50] if s < 0.0 else [1.50]:
			h.lathe_on(Vector3(1.265 * s, 1.27, z - 0.40), Vector3.BACK, PackedVector2Array([Vector2(0, 0.012), Vector2(0.15, 0.0), Vector2(0.175, 0.02), Vector2(0.175, 0.78), Vector2(0.15, 0.80), Vector2(0, 0.788)]), 16, true, 40.0)
			h.dark(0.12)
			for k: float in [-0.22, 0.22]:
				h.cyl(Vector3(1.265 * s, 1.27, z + k - 0.015), Vector3(1.265 * s, 1.27, z + k + 0.015), 0.181, 16)
			h.paint(0.97)
		h.paint(0.88)
		pipe(h, [Vector3(1.30 * s, 1.12, -1.30), Vector3(1.24 * s, 1.36, -1.30), Vector3(1.24 * s, 1.36, -0.55), Vector3(1.30 * s, 1.12, -0.55)], 0.014, 6)          # rails for those who ride on it
		h.steel(0.2)                                            # a tow rope along the side
		var rope: Array = []
		for k in 9:
			rope.append(Vector3((1.22 + 0.03 * sin(k * 1.3)) * s, 1.05 + 0.03 * sin(k * 0.8), -2.1 + k * 0.42 + (0.0 if s > 0.0 else -0.1)))
		pipe(h, rope, 0.017, 6)
	h.raw(WOOD, 0.85)                                           # a saw, a tool box, the crew's log
	h.bbox(Vector3(1.24, 1.13, 0.25), Vector3(0.26, 0.20, 0.85), 0.02)
	h.cyl(Vector3(-1.0, 1.16, 2.62), Vector3(1.0, 1.16, 2.62), 0.12, 12)
	h.raw(Color(0.62, 0.50, 0.36), 0.9)
	for x: float in [-1.0, 1.0]:
		h.cyl(Vector3(x, 1.16, 2.62), Vector3(x + 0.004 * signf(x), 1.16, 2.62), 0.112, 12)
	G.grille(h, Vector3(0, 1.505, 0.98), 1.45, 0.50, 7)
	h.paint(0.94)
	h.bbox(Vector3(0, 1.55, 1.48), Vector3(0.80, 0.10, 0.42), 0.03)
	h.cyl(Vector3(0, 1.32, 2.16), Vector3(0, 1.38, 2.21), 0.34, 20)          # the round lid over the gears
	for i in 10:
		var a := TAU * i / 10.0
		h.cyl(Vector3(cos(a) * 0.29, 1.37 - sin(a) * 0.13, 2.20 + sin(a) * 0.26), Vector3(cos(a) * 0.29, 1.395 - sin(a) * 0.13, 2.22 + sin(a) * 0.26), 0.018, 6)
	for x: float in [-0.62, 0.62]:                              # two exhausts, black at the end
		h.paint(0.75)
		h.lathe_on(Vector3(x, 1.18, 2.36), Vector3(0, -0.12, 1), PackedVector2Array([Vector2(0.15, -0.06), Vector2(0.12, 0.04), Vector2(0.095, 0.10), Vector2(0.095, 0.40), Vector2(0.07, 0.40)]), 14)
		h.dark(0.012)
		h.cyl(Vector3(x, 1.14, 2.66), Vector3(x, 1.135, 2.75), 0.07, 12)
	var wh := _both(1.17, 0.42, [-1.80, -0.90, 0.0, 0.92, 1.84])
	var gear := {"tw": 0.46, "t": 0.06, "spr": Vector3(2.42, 0.62, 0.27), "idl": Vector3(-2.42, 0.62, 0.24)}
	var bones := G.running_gear(root, {"wheels": wh, "wheel_r": 0.42}, gear, h)
	K.skinned_mesh(root, "Body", h.commit("tank"), bones)
	# the turret, cast in one piece
	var tu := K.node(root, "Turret", Vector3(0, 1.50, -0.42))
	var t := MB.new()
	t.ground = 1.5
	t.paint(0.95)
	var p := _oval(0.84, 1.12, 32, 0.74, 1.06)
	t.stack_y(p, [[-0.02, 0.10], [0.06, 0.05], [0.20, 0.0], [0.38, 0.035], [0.52, 0.11], [0.60, 0.20], [0.635, 0.34], [0.65, 0.60]], true, true, true)
	t.paint(0.92)
	t.lathe_on(Vector3(-0.36, 0.30, -0.98), Vector3.RIGHT, PackedVector2Array([Vector2(0, 0), Vector2(0.20, 0.0), Vector2(0.25, 0.04), Vector2(0.25, 0.68), Vector2(0.20, 0.72), Vector2(0, 0.72)]), 18, true, 50.0)
	t.lathe_on(Vector3(0, 0.30, -1.06), Vector3.FORWARD, PackedVector2Array([Vector2(0.24, 0), Vector2(0.21, 0.10), Vector2(0.15, 0.26), Vector2(0.13, 0.40), Vector2(0.085, 0.43), Vector2(0.080, 0.44), Vector2(0.066, 2.62), Vector2(0.072, 2.64), Vector2(0.072, 2.74), Vector2(0.050, 2.75), Vector2(0.044, 2.72), Vector2(0.044, 2.45)]), 20, true, 40.0)
	t.dark(0.012)
	t.cyl(Vector3(0, 0.30, -3.45), Vector3(0, 0.30, -3.50), 0.046, 12)
	t.cyl(Vector3(0.20, 0.36, -1.20), Vector3(0.20, 0.36, -1.32), 0.022, 8)
	t.paint(0.95)                                               # the commander's little tower with slits all round it, the loader's lid, two air vents
	t.lathe_on(Vector3(-0.32, 0.58, 0.18), Vector3.UP, PackedVector2Array([Vector2(0.33, 0), Vector2(0.31, 0.05), Vector2(0.30, 0.20), Vector2(0.27, 0.235), Vector2(0, 0.245)]), 20, true, 35.0)
	t.dark(0.012)
	for i in 5:
		var a := TAU * (i - 1.0) / 6.0
		t.push_at(Vector3(-0.32 + sin(a) * 0.303, 0.73, 0.18 - cos(a) * 0.303), Basis(Vector3.UP, -a))
		t.box(Vector3.ZERO, Vector3(0.13, 0.025, 0.012))
		t.pop()
	G.hatch(t, Vector3(-0.32, 0.815, 0.18), 0.20)
	G.hatch(t, Vector3(0.36, 0.605, 0.10), 0.24)
	t.paint(0.9)
	for x: float in [-0.16, 0.22]:
		t.sphere(Vector3(x, 0.60, 0.72), 0.13, 14, 6, Vector3(1, 0.7, 1))
	for s: float in [-1.0, 1.0]:
		pipe(t, [Vector3(0.80 * s, 0.30, 0.42), Vector3(0.88 * s, 0.34, 0.42), Vector3(0.80 * s, 0.34, 0.92), Vector3(0.70 * s, 0.30, 0.92)], 0.014, 6)
		t.sphere(Vector3(0.74 * s, 0.46, -0.55), 0.045, 10, 5)
	G.antenna(t, Vector3(0.52, 0.55, -0.35), 2.0)
	t.raw(Color(0.34, 0.32, 0.23), 0.93)                         # a canvas sheet rolled up behind
	t.cyl(Vector3(-0.46, 0.28, 1.27), Vector3(0.46, 0.28, 1.27), 0.11, 12)
	K.mesh_node(tu, "TurretMesh", t.commit("tank_turret"))
	_marked(tu, func(mk: SurfaceTool) -> void:
		for q: float in [-1.0, 1.0]:
			var up := Vector3(-0.12 * q, 1, 0).normalized()
			Marks.star(mk, Vector3(0.852 * q, 0.27, -0.06), Vector3(0, 0, q), up, 0.235, Marks.WHITE)
			Marks.star(mk, Vector3(0.856 * q, 0.27, -0.06), Vector3(0, 0, q), up, 0.205, RED))
	return root


# ------------------------------------------------------------------ 1981, 1983: the riot police's water cannon: a big lorry, a tank of water, two monitors on the roof
static func _hydrant() -> Node3D:
	var root := Node3D.new()
	root.name = "hydrant"
	var h := MB.new()
	h.skinned = true
	h.dirt_top = 1.9
	h.dark(0.06)
	h.box(Vector3(0, 0.78, 0.1), Vector3(0.95, 0.20, 5.5))
	for z: float in [-1.9, 0.75, 1.95]:
		h.cyl(Vector3(-0.9, 0.52, z), Vector3(0.9, 0.52, z), 0.08, 10)
		h.sphere(Vector3(0, 0.52, z), 0.19, 12, 6)
	h.base(1.0, 0.42)                                           # the cab: rounded, its screen leaning back, and a grid over the glass
	var side := func(z: float, lo: float, hi: float, w: float) -> PackedVector3Array:
		return PackedVector3Array([Vector3(-w + 0.06, lo, z), Vector3(w - 0.06, lo, z), Vector3(w, lo + 0.08, z), Vector3(w, 1.55, z), Vector3(w - 0.09, hi - 0.10, z), Vector3(w - 0.22, hi, z), Vector3(-w + 0.22, hi, z), Vector3(-w + 0.09, hi - 0.10, z), Vector3(-w, 1.55, z), Vector3(-w, lo + 0.08, z)])
	h.loft([side.call(-2.78, 0.88, 1.66, 1.04), side.call(-2.70, 0.80, 1.72, 1.10), side.call(-2.44, 0.78, 2.38, 1.12), side.call(-2.30, 0.78, 2.46, 1.12), side.call(-1.38, 0.78, 2.48, 1.12), side.call(-1.32, 0.80, 2.44, 1.10)])
	h.raw(Color(0.88, 0.88, 0.86), 0.45)                         # the white band
	for s: float in [-1.0, 1.0]:
		h.box(Vector3(1.122 * s, 1.22, -2.02), Vector3(0.012, 0.20, 1.30))
		h.box(Vector3(1.142 * s, 1.22, 0.92), Vector3(0.012, 0.20, 4.30))
	h.use("glass")
	G.skin(h, [Vector3(-0.90, 1.78, -2.675), Vector3(-0.05, 1.78, -2.675), Vector3(-0.05, 2.28, -2.485), Vector3(-0.86, 2.28, -2.485)], 0.012, 0.012)
	G.skin(h, [Vector3(0.05, 1.78, -2.675), Vector3(0.90, 1.78, -2.675), Vector3(0.86, 2.28, -2.485), Vector3(0.05, 2.28, -2.485)], 0.012, 0.012)
	for s: float in [-1.0, 1.0]:
		h.push_at(Vector3(1.095 * s, 1.93, -1.92), Basis(Vector3.BACK, 0.10 * s))
		h.box(Vector3.ZERO, Vector3(0.022, 0.50, 0.78))
		h.pop()
	h.use("paint")
	h.dark(0.10)
	for i in 11:                                                # the grid
		var x := -0.90 + i * 0.18
		h.cyl(Vector3(x, 1.76, -2.735), Vector3(x * 0.96, 2.30, -2.53), 0.009, 5)
	for i in 5:
		h.cyl(Vector3(-0.92, 1.78 + i * 0.125, -2.73 + i * 0.048), Vector3(0.92, 1.78 + i * 0.125, -2.73 + i * 0.048), 0.008, 5)
	h.dark(0.035)
	h.bbox(Vector3(0, 1.36, -2.795), Vector3(1.25, 0.30, 0.03), 0.01)
	h.raw(Color(0.55, 0.56, 0.57), 0.35, 0.7)
	for i in 5:
		h.box(Vector3(0, 1.25 + i * 0.055, -2.815), Vector3(1.20, 0.014, 0.014))
	h.dark(0.09)
	h.bbox(Vector3(0, 0.78, -2.86), Vector3(2.25, 0.32, 0.16), 0.03)
	h.bbox(Vector3(0, 0.60, -2.96), Vector3(2.35, 0.42, 0.05), 0.015)          # the blade for pushing barricades out of the way
	for s: float in [-1.0, 1.0]:
		h.raw(Color(0.62, 0.63, 0.63), 0.3, 0.7)
		h.cyl(Vector3(0.84 * s, 1.36, -2.77), Vector3(0.84 * s, 1.36, -2.83), 0.13, 16)
		h.lamp(Color(0.90, 0.88, 0.76), 0.05)
		h.cyl(Vector3(0.84 * s, 1.36, -2.83), Vector3(0.84 * s, 1.36, -2.84), 0.108, 16)
		h.lamp(Color(0.95, 0.52, 0.08), 0.05)
		h.bbox(Vector3(1.0 * s, 1.08, -2.76), Vector3(0.10, 0.09, 0.05), 0.01)
		h.dark(0.08)                                            # mirrors, handles, steps, guards over the wheels
		pipe(h, [Vector3(1.08 * s, 1.72, -2.58), Vector3(1.30 * s, 1.80, -2.72), Vector3(1.30 * s, 2.20, -2.72), Vector3(1.05 * s, 2.24, -2.48)], 0.012, 6)
		h.bbox(Vector3(1.30 * s, 2.0, -2.73), Vector3(0.17, 0.30, 0.035), 0.012)
		h.box(Vector3(1.125 * s, 1.50, -1.62), Vector3(0.025, 0.03, 0.14))
		h.box(Vector3(1.121 * s, 1.55, -1.48), Vector3(0.006, 1.30, 0.010))
		h.box(Vector3(1.121 * s, 1.55, -2.34), Vector3(0.006, 1.20, 0.010))
		h.bbox(Vector3(1.05 * s, 0.62, -1.30), Vector3(0.26, 0.03, 0.34), 0.008)
		for z: float in [-1.90, 0.75, 1.95]:
			guard(h, 0.78 * s, 1.15 * s, 0.52, z, 0.66, 0.04, 0.96)
		G.tail_light(h, Vector3(0.92 * s, 1.0, 3.10))
	h.base(0.98, 0.45)                                          # the tank: a rounded box with ribs, lockers under it
	var ro := PackedVector2Array()
	for q: Array in [[-1.13, 1.12, 0.10], [1.13, 1.12, 0.10], [1.13, 2.62, 0.26], [-1.13, 2.62, 0.26]]:
		var c := Vector2(q[0] - signf(q[0]) * q[2], q[1] + (q[2] if q[1] < 2.0 else -q[2]))
		var from := {Vector2(-1, -1): PI, Vector2(1, -1): PI * 1.5, Vector2(1, 1): 0.0, Vector2(-1, 1): PI * 0.5}[Vector2(signf(q[0]), -1.0 if q[1] < 2.0 else 1.0)] as float
		for i in 6:
			var a := from + PI * 0.5 * i / 5.0
			ro.append(c + Vector2(cos(a), sin(a)) * float(q[2]))
	h.stack_z(ro, [[-1.22, 0.06], [-1.16, 0.0], [3.0, 0.0], [3.07, 0.07]], true, true, false)
	h.base(0.88, 0.5)
	for z: float in [-0.60, 0.28, 1.16, 2.04, 2.86]:
		h.stack_z(ro, [[z - 0.03, -0.018], [z + 0.03, -0.018]], true, true)
	for s: float in [-1.0, 1.0]:
		h.base(0.95, 0.5)
		h.bbox(Vector3(0.98 * s, 0.94, -0.55), Vector3(0.32, 0.36, 1.0), 0.02)
		h.dark(0.1)
		h.box(Vector3(1.145 * s, 0.98, -0.55), Vector3(0.012, 0.03, 0.14))
		h.raw(Color(0.80, 0.14, 0.08), 0.5)                      # the hoses you're to pull off, and the valves they hang on
		h.lathe_on(Vector3(1.16 * s, 1.75, 2.45), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.26, 0.0), Vector2(0.28, 0.03), Vector2(0.28, 0.11), Vector2(0.26, 0.14), Vector2(0.10, 0.14)]), 20, true, 40.0)
		h.raw(Color(0.72, 0.68, 0.56), 0.9)
		for k in 3:
			h.cyl(Vector3((1.18 + 0.04 * k) * s, 1.75, 2.45), Vector3((1.21 + 0.04 * k) * s, 1.75, 2.45), 0.25, 18)
		h.raw(Color(0.62, 0.50, 0.24), 0.32, 0.8)
		h.cyl(Vector3(1.14 * s, 1.35, 1.55), Vector3(1.26 * s, 1.35, 1.55), 0.06, 12)
		h.cyl(Vector3(1.24 * s, 1.35, 1.55), Vector3(1.27 * s, 1.35, 1.55), 0.085, 8)
	h.dark(0.12)                                                # a ladder behind
	for x: float in [-0.24, 0.24]:
		h.cyl(Vector3(x, 0.80, 3.16), Vector3(x, 2.66, 3.13), 0.018, 6)
	for i in 6:
		h.cyl(Vector3(-0.24, 0.95 + i * 0.30, 3.155), Vector3(0.24, 0.95 + i * 0.30, 3.155), 0.014, 6)
	# two monitors that throw the water, and the blue lamps
	for q: Array in [[Vector3(0, 2.46, -1.85), 0.9], [Vector3(0, 2.62, 0.55), 1.1]]:
		h.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[1])), q[0]))
		h.base(0.85, 0.5)
		h.lathe(PackedVector2Array([Vector2(0.34, 0), Vector2(0.32, 0.05), Vector2(0.20, 0.09), Vector2(0.15, 0.24), Vector2(0, 0.26)]), 18, true, 40.0)
		h.sphere(Vector3(0, 0.30, 0), 0.15, 14, 8)
		h.raw(Color(0.40, 0.41, 0.42), 0.35, 0.7)
		h.lathe_on(Vector3(0, 0.32, -0.08), Vector3(0, 0.10, -1), PackedVector2Array([Vector2(0.085, 0), Vector2(0.075, 0.10), Vector2(0.062, 0.55), Vector2(0.045, 0.85), Vector2(0.055, 0.87), Vector2(0.055, 0.93), Vector2(0.030, 0.93), Vector2(0.028, 0.80)]), 14, true, 40.0)
		h.dark(0.02)
		h.cyl(Vector3(0, 0.40, -0.90), Vector3(0, 0.402, -0.92), 0.030, 10)
		h.pop()
	for x: float in [-0.72, 0.72]:
		h.dark(0.1)
		h.cyl(Vector3(x, 2.46, -2.12), Vector3(x, 2.50, -2.12), 0.10, 14)
		h.lamp(Color(0.05, 0.16, 0.85), 0.22)
		h.lathe_on(Vector3(x, 2.50, -2.12), Vector3.UP, PackedVector2Array([Vector2(0.085, 0), Vector2(0.080, 0.10), Vector2(0.05, 0.15), Vector2(0, 0.16)]), 14)
	var bones := _wheels(h, _both(0.97, 0.52, [-1.90, 0.75, 1.95]), func(b: MB, left: bool) -> void: G.tyre(b, 0.52, 0.32, 0.27, left, 16))
	K.skinned_mesh(root, "Body", h.commit("hydrant"), bones)
	for s: float in [-1.0, 1.0]:
		var l := Label3D.new()
		l.name = "MarksL" if s < 0.0 else "MarksR"
		l.text = "MILICJA"
		l.font_size = 96
		l.pixel_size = 0.0040
		l.outline_size = 0
		l.modulate = Color(0.90, 0.90, 0.88)
		l.position = Vector3(1.166 * s, 2.02, 0.72)
		l.rotation.y = PI * 0.5 * s
		l.shaded = true
		l.visibility_range_end = 120.0
		root.add_child(l)
	return root


# ------------------------------------------------------------------ a bronze gun on its carriage, 1794 and 1803
static func _fieldgun() -> Node3D:
	var root := Node3D.new()
	root.name = "fieldgun"
	var h := MB.new()
	h.dirt_top = 0.9
	h.push_at(Vector3(0, 1.04, -0.42), Basis(Vector3.RIGHT, 0.055))
	h.raw(BRONZE, 0.36, 0.85)
	var L := 1.72
	h.lathe_on(Vector3(0, 0, 0.62), Vector3.FORWARD, PackedVector2Array([Vector2(0, -0.13), Vector2(0.035, -0.12), Vector2(0.05, -0.085), Vector2(0.035, -0.05), Vector2(0.045, -0.03), Vector2(0.12, -0.01), Vector2(0.155, 0.0), Vector2(0.155, 0.04), Vector2(0.142, 0.05), Vector2(0.138, 0.42),
		Vector2(0.150, 0.43), Vector2(0.150, 0.47), Vector2(0.128, 0.48), Vector2(0.120, 0.86), Vector2(0.130, 0.87), Vector2(0.130, 0.90), Vector2(0.112, 0.91), Vector2(0.092, L - 0.16), Vector2(0.104, L - 0.15), Vector2(0.104, L - 0.12), Vector2(0.096, L - 0.10), Vector2(0.122, L - 0.02), Vector2(0.122, L), Vector2(0.060, L), Vector2(0.058, L - 0.3)]), 24, true, 32.0)
	h.dark(0.01)
	h.cyl(Vector3(0, 0, 0.62 - L + 0.04), Vector3(0, 0, 0.62 - L + 0.02), 0.060, 14)
	h.raw(BRONZE, 0.36, 0.85)
	h.cyl(Vector3(-0.24, -0.02, -0.12), Vector3(0.24, -0.02, -0.12), 0.055, 12)          # trunnions, and the two dolphins it's lifted by
	for x: float in [-0.055, 0.055]:
		pipe(h, [Vector3(x, 0.115, 0.05), Vector3(x, 0.185, 0.0), Vector3(x, 0.185, -0.12), Vector3(x, 0.112, -0.18)], 0.016, 7)
	h.pop()
	for s: float in [-1.0, 1.0]:                                # two cheeks of oak that run back into a trail
		h.raw(GREEN_WOOD, 0.8)
		h.stack_x(PackedVector2Array([Vector2(-0.86, 0.74), Vector2(-0.50, 0.66), Vector2(0.30, 0.56), Vector2(1.95, 0.06), Vector2(2.12, 0.10), Vector2(2.08, 0.24), Vector2(0.62, 0.80), Vector2(0.20, 0.96), Vector2(-0.40, 1.02), Vector2(-0.80, 0.98)]), [[0.13 * s, 0.006], [0.14 * s, 0.0], [0.205 * s, 0.0], [0.215 * s, 0.006]])
		h.raw(IRON, 0.5, 0.7)                                    # iron straps and bolts
		h.box(Vector3(0.212 * s, 1.0, -0.55), Vector3(0.018, 0.10, 0.34))
		for q: Vector2 in [Vector2(-0.65, 0.88), Vector2(-0.2, 0.84), Vector2(0.35, 0.76), Vector2(0.95, 0.54), Vector2(1.6, 0.30)]:
			h.cyl(Vector3(0.21 * s, q.y, q.x), Vector3(0.228 * s, q.y, q.x), 0.026, 8)
	h.raw(GREEN_WOOD.darkened(0.1), 0.8)
	for q: Array in [[Vector3(0, 0.80, 0.42), Vector3(0.28, 0.14, 0.12)], [Vector3(0, 0.52, 1.1), Vector3(0.28, 0.12, 0.12)], [Vector3(0, 0.15, 1.98), Vector3(0.28, 0.12, 0.2)]]:
		h.bbox(q[0], q[1], 0.012)
	h.bbox(Vector3(0, 0.70, -0.35), Vector3(1.42, 0.15, 0.17), 0.02)
	h.raw(IRON, 0.5, 0.7)
	h.cyl(Vector3(-0.95, 0.68, -0.35), Vector3(0.95, 0.68, -0.35), 0.035, 10)
	h.cyl(Vector3(0, 0.80, 0.50), Vector3(0, 1.0, 0.36), 0.030, 10)          # the screw that lifts its tail
	h.lathe_on(Vector3(0, 0.28, 2.10), Vector3(0, 0.3, 1), PackedVector2Array([Vector2(0.07, 0), Vector2(0.09, 0.015), Vector2(0.07, 0.03), Vector2(0.05, 0.015), Vector2(0.07, 0)]), 14)
	h.raw(WOOD, 0.8)                                            # the rammer and the sponge, hung under it; a bucket
	h.cyl(Vector3(0.28, 0.60, -0.75), Vector3(0.28, 0.30, 1.55), 0.018, 8)
	h.cyl(Vector3(0.28, 0.62, -0.95), Vector3(0.28, 0.59, -0.72), 0.055, 12)
	h.lathe_on(Vector3(-0.48, 0.28, -0.62), Vector3.UP, PackedVector2Array([Vector2(0, 0), Vector2(0.10, 0), Vector2(0.13, 0.24), Vector2(0.115, 0.24), Vector2(0.09, 0.02), Vector2(0, 0.02)]), 14, true, 40.0)
	for s: float in [-1.0, 1.0]:
		h.push_at(Vector3(0.76 * s, 0.68, -0.35), Basis(Vector3.UP, 0.0 if s > 0.0 else PI))
		spoked(h, 0.68, 0.085, 12, GREEN_WOOD, IRON)
		h.pop()
	h.raw(Color(0.07, 0.07, 0.075), 0.42, 0.6)                   # a pile of shot
	h.dirt = 0.35
	for y in 3:
		for i in 3 - y:
			for j in 3 - y:
				h.sphere(Vector3(1.32 + (i + y * 0.5) * 0.19, 0.095 + y * 0.135, 0.45 + (j + y * 0.5) * 0.19), 0.095, 12, 7)
	K.mesh_node(root, "Gun", h.commit("fieldgun"))
	return root


# ------------------------------------------------------------------ 2032: the walking machine
static func _robot() -> Node3D:
	var root := Node3D.new()
	root.name = "robot"
	var gun := Color(0.30, 0.32, 0.35)
	var dk := Color(0.05, 0.05, 0.055)
	for i in 2:                                                 # legs: a round hip, a plated thigh, a gold knee, a shin with its piston, a foot with toes
		var s := -1.0 if i == 0 else 1.0
		var hip := K.node(root, "Hip%d" % i, Vector3(0.44 * s, 1.62, 0.0))
		var a := MB.new()
		a.ground = 1.62
		a.raw(dk, 0.45, 0.6)
		a.lathe_on(Vector3(-0.20, 0, 0), Vector3.RIGHT, PackedVector2Array([Vector2(0, 0), Vector2(0.19, 0), Vector2(0.21, 0.03), Vector2(0.21, 0.35), Vector2(0.16, 0.40), Vector2(0, 0.40)]), 22, true, 40.0)
		a.raw(gun, 0.4, 0.7)
		a.cyl(Vector3(0.18 * s, 0, 0), Vector3(0.23 * s, 0, 0), 0.10, 14)
		a.push_at(Vector3(0, -0.33, -0.13), Basis(Vector3.RIGHT, 0.34))
		a.raw(gun, 0.45, 0.6)
		a.cyl(Vector3(0, 0.30, 0), Vector3(0, -0.34, 0), 0.105, 14)
		a.paint(1.0, 0.5)
		a.stack_y(PackedVector2Array([Vector2(-0.15, -0.21), Vector2(0.15, -0.21), Vector2(0.185, -0.12), Vector2(0.185, 0.10), Vector2(0.12, 0.17), Vector2(-0.12, 0.17), Vector2(-0.185, 0.10), Vector2(-0.185, -0.12)]), [[-0.30, 0.05], [-0.26, 0.015], [0.16, 0.0], [0.25, 0.05]])
		a.raw(Color(0.62, 0.64, 0.66), 0.2, 0.9)
		a.cyl(Vector3(0.0, 0.24, 0.19), Vector3(0.0, -0.32, 0.17), 0.028, 10)
		a.raw(dk, 0.5, 0.5)
		a.cyl(Vector3(0.0, 0.24, 0.19), Vector3(0.0, -0.02, 0.18), 0.045, 10)
		a.pop()
		K.mesh_node(hip, "Thigh", a.commit("thigh"))
		var knee := K.node(hip, "Knee", Vector3(0, -0.66, -0.25))
		var b := MB.new()
		b.ground = 0.96
		b.dirt = 0.55
		b.raw(dk, 0.45, 0.6)
		b.cyl(Vector3(-0.19, 0, 0), Vector3(0.19, 0, 0), 0.15, 20)
		b.raw(gun, 0.4, 0.7)
		for x: float in [-0.21, 0.21]:
			b.cyl(Vector3(x - 0.02, 0, 0), Vector3(x + 0.02, 0, 0), 0.10, 14)
		b.raw(Marks.GOLD.darkened(0.14), 0.42, 0.3)
		b.push_at(Vector3(0, 0.0, -0.15), Basis(Vector3.RIGHT, 0.10))
		b.stack_z(PackedVector2Array([Vector2(-0.10, -0.17), Vector2(0.10, -0.17), Vector2(0.16, -0.06), Vector2(0.14, 0.12), Vector2(0.06, 0.17), Vector2(-0.06, 0.17), Vector2(-0.14, 0.12), Vector2(-0.16, -0.06)]), [[-0.06, 0.05], [-0.03, 0.01], [0.05, 0.0]])
		b.pop()
		b.push_at(Vector3(0, -0.42, 0.14), Basis(Vector3.RIGHT, -0.30))
		b.raw(gun, 0.42, 0.65)
		b.stack_y(PackedVector2Array([Vector2(-0.12, -0.17), Vector2(0.12, -0.17), Vector2(0.155, -0.09), Vector2(0.155, 0.09), Vector2(0.09, 0.16), Vector2(-0.09, 0.16), Vector2(-0.155, 0.09), Vector2(-0.155, -0.09)]), [[-0.40, 0.06], [-0.30, 0.035], [0.12, 0.0], [0.26, 0.015], [0.34, 0.06]])
		b.paint(1.0, 0.5)
		b.bbox(Vector3(0, 0.06, -0.175), Vector3(0.24, 0.42, 0.045), 0.02)
		b.raw(dk, 0.5, 0.5)
		for y: float in [-0.10, 0.0, 0.10]:
			b.box(Vector3(0, y + 0.04, -0.20), Vector3(0.15, 0.022, 0.012))
		for x: float in [-0.19, 0.19]:
			b.raw(dk, 0.5, 0.5)
			b.cyl(Vector3(x, 0.26, 0.05), Vector3(x, -0.02, 0.05), 0.040, 10)
			b.raw(Color(0.62, 0.64, 0.66), 0.2, 0.9)
			b.cyl(Vector3(x, 0.0, 0.05), Vector3(x * 0.9, -0.40, 0.02), 0.022, 8)
		b.pop()
		K.mesh_node(knee, "Shin", b.commit("shin"))
		var foot := K.node(knee, "Foot", Vector3(0, -0.80, 0.24))
		var c := MB.new()
		c.ground = 0.16
		c.dirt = 0.55
		c.raw(dk, 0.45, 0.6)
		c.cyl(Vector3(-0.13, 0, 0), Vector3(0.13, 0, 0), 0.10, 16)
		c.raw(Color(0.13, 0.13, 0.14), 0.6, 0.4)
		c.stack_y(PackedVector2Array([Vector2(-0.20, -0.36), Vector2(0.20, -0.36), Vector2(0.235, -0.28), Vector2(0.215, 0.26), Vector2(0.13, 0.33), Vector2(-0.13, 0.33), Vector2(-0.215, 0.26), Vector2(-0.235, -0.28)]), [[-0.16, 0.0], [-0.09, 0.0], [-0.02, 0.07]])
		for x: float in [-0.15, 0.0, 0.15]:                    # toes
			c.raw(gun, 0.45, 0.6)
			c.push_at(Vector3(x, -0.095, -0.42), Basis(Vector3.RIGHT, 0.16))
			c.bbox(Vector3.ZERO, Vector3(0.125, 0.10, 0.26), 0.03)
			c.pop()
		c.paint(1.0, 0.5)
		c.push_at(Vector3(0, 0.02, -0.16), Basis(Vector3.RIGHT, 0.42))
		c.bbox(Vector3.ZERO, Vector3(0.28, 0.05, 0.34), 0.02)
		c.pop()
		K.mesh_node(foot, "Sole", c.commit("foot"))
	var top := K.node(root, "Top", Vector3(0, 1.66, 0))
	var t := MB.new()
	t.ground = 1.66
	t.dirt = 0.3
	t.raw(dk, 0.5, 0.5)                                         # the waist
	t.lathe(PackedVector2Array([Vector2(0, -0.12), Vector2(0.26, -0.12), Vector2(0.30, -0.06), Vector2(0.30, 0.04), Vector2(0.24, 0.10), Vector2(0.24, 0.22), Vector2(0, 0.22)]), 22, true, 38.0)
	t.raw(gun, 0.42, 0.65)
	t.bbox(Vector3(0, -0.04, 0), Vector3(0.62, 0.17, 0.36), 0.05)
	var hull := PackedVector2Array([Vector2(-0.52, -0.40), Vector2(0.52, -0.40), Vector2(0.67, -0.22), Vector2(0.67, 0.26), Vector2(0.50, 0.46), Vector2(-0.50, 0.46), Vector2(-0.67, 0.26), Vector2(-0.67, -0.22)])
	t.stack_y(hull, [[0.18, 0.20], [0.30, 0.05], [0.46, 0.0], [0.98, 0.0], [1.12, 0.07], [1.17, 0.20]])
	t.raw(dk, 0.5, 0.4)                                         # seams
	for y: float in [0.44, 0.94]:
		t.stack_y(hull, [[y, -0.004], [y + 0.018, -0.004]], false, false)
	t.raw(Color(0.12, 0.12, 0.13), 0.5, 0.5)                     # the engine on its back: grilles and two exhausts
	t.bbox(Vector3(0, 0.70, 0.56), Vector3(1.0, 0.78, 0.30), 0.07)
	t.raw(gun.darkened(0.2), 0.4, 0.7)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			t.box(Vector3(0.44 * s, 0.46 + i * 0.055, 0.718), Vector3(0.16, 0.022, 0.02))
		t.raw(Color(0.38, 0.33, 0.28), 0.42, 0.7)
		t.lathe_on(Vector3(0.34 * s, 1.02, 0.60), Vector3(0, 1, 0.12), PackedVector2Array([Vector2(0.085, 0), Vector2(0.085, 0.05), Vector2(0.065, 0.07), Vector2(0.065, 0.34), Vector2(0.08, 0.36), Vector2(0.08, 0.42), Vector2(0.06, 0.42), Vector2(0.055, 0.25)]), 16, true, 40.0)
		t.raw(gun.darkened(0.2), 0.4, 0.7)
	var tilt := 0.13                                            # the chest plate (asked: big, and the EU's), leaning back a little so that it catches the light
	t.push_at(Vector3(0, 0.68, -0.44), Basis(Vector3.RIGHT, tilt))
	var plate := PackedVector2Array([Vector2(-0.52, -0.56), Vector2(0.52, -0.56), Vector2(0.76, -0.30), Vector2(0.76, 0.40), Vector2(0.60, 0.56), Vector2(-0.60, 0.56), Vector2(-0.76, 0.40), Vector2(-0.76, -0.30)])
	t.raw(Marks.GOLD.darkened(0.12), 0.35, 0.45)
	t.stack_z(plate, [[0.08, 0.02], [-0.03, 0.0], [-0.055, 0.02]])
	t.raw(Marks.NAVY, 0.40, 0.15)
	t.stack_z(plate, [[-0.05, 0.045], [-0.085, 0.05], [-0.10, 0.075]])
	t.raw(Marks.GOLD.darkened(0.2), 0.35, 0.5)
	for q: Vector2 in [Vector2(-0.62, 0.36), Vector2(0.62, 0.36), Vector2(-0.62, -0.26), Vector2(0.62, -0.26), Vector2(-0.44, -0.46), Vector2(0.44, -0.46), Vector2(-0.52, 0.46), Vector2(0.52, 0.46)]:
		t.cyl(Vector3(q.x, q.y, -0.095), Vector3(q.x, q.y, -0.115), 0.028, 8)
	t.pop()
	t.paint(1.0, 0.5)
	t.push_at(Vector3(0, 0.14, -0.36), Basis(Vector3.RIGHT, -0.35))
	t.bbox(Vector3.ZERO, Vector3(0.72, 0.24, 0.12), 0.05)
	t.pop()
	for s: float in [-1.0, 1.0]:                                # shoulders: a ball in a socket under a big plate
		t.raw(dk, 0.42, 0.6)
		t.sphere(Vector3(0.78 * s, 0.86, 0.02), 0.23, 18, 10)
		t.push_at(Vector3(0.93 * s, 1.0, 0.02), Basis(Vector3.BACK, -0.22 * s))
		t.paint(1.0, 0.5)
		t.stack_z(PackedVector2Array([Vector2(-0.24, -0.16), Vector2(0.18 * 1.0, -0.22), Vector2(0.25, -0.12), Vector2(0.23, 0.10), Vector2(0.10, 0.21), Vector2(-0.14, 0.21), Vector2(-0.25, 0.12)]) if s > 0.0 else PackedVector2Array([Vector2(-0.25, -0.12), Vector2(-0.18, -0.22), Vector2(0.24, -0.16), Vector2(0.25, 0.12), Vector2(0.14, 0.21), Vector2(-0.10, 0.21), Vector2(-0.23, 0.10)]), [[-0.38, 0.06], [-0.32, 0.0], [0.32, 0.0], [0.38, 0.06]])
		t.raw(Marks.GOLD.darkened(0.14), 0.4, 0.4)
		t.bbox(Vector3(0, -0.185, 0), Vector3(0.44, 0.035, 0.68), 0.012)
		t.pop()
	# the right arm is a gun with six barrels
	t.push_at(Vector3(0.96, 0.50, -0.10), Basis(Vector3.RIGHT, 0.25))
	t.raw(gun, 0.42, 0.65)
	t.cyl(Vector3(0, 0.30, 0), Vector3(0, -0.24, 0), 0.115, 16)
	t.paint(1.0, 0.5)
	t.bbox(Vector3(0.02, 0.05, 0), Vector3(0.29, 0.34, 0.31), 0.06)
	t.pop()
	t.raw(Color(0.13, 0.13, 0.14), 0.45, 0.5)
	t.bbox(Vector3(0.96, 0.26, -0.50), Vector3(0.36, 0.36, 0.72), 0.07)
	t.raw(gun, 0.40, 0.7)
	t.lathe_on(Vector3(0.96, 0.26, -0.84), Vector3.FORWARD, PackedVector2Array([Vector2(0.15, 0), Vector2(0.15, 0.08), Vector2(0.12, 0.11), Vector2(0.05, 0.11), Vector2(0.05, 0.70), Vector2(0, 0.70)]), 18, true, 40.0)
	for i in 6:
		var a := TAU * i / 6.0
		var o := Vector3(0.96 + cos(a) * 0.085, 0.26 + sin(a) * 0.085, 0)
		t.raw(Color(0.20, 0.21, 0.22), 0.35, 0.8)
		t.cyl(o + Vector3(0, 0, -0.92), o + Vector3(0, 0, -1.66), 0.030, 10)
		t.dark(0.01)
		t.cyl(o + Vector3(0, 0, -1.66), o + Vector3(0, 0, -1.662), 0.018, 8)
	t.raw(gun, 0.40, 0.7)
	for z: float in [-1.20, -1.56]:
		t.lathe_on(Vector3(0.96, 0.26, z), Vector3.FORWARD, PackedVector2Array([Vector2(0.05, 0), Vector2(0.125, 0), Vector2(0.125, 0.045), Vector2(0.05, 0.045)]), 18, true, 40.0)
	t.raw(Color(0.27, 0.30, 0.21), 0.6)                          # its drum of ammunition and the belt that feeds it
	t.lathe_on(Vector3(0.80, -0.02, -0.36), Vector3.RIGHT, PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.185, 0.02), Vector2(0.185, 0.28), Vector2(0.17, 0.30), Vector2(0, 0.30)]), 20, true, 40.0)
	t.raw(Color(0.66, 0.50, 0.22), 0.3, 0.8)
	for i in 7:
		var a := PI * i / 7.0
		t.cyl(Vector3(1.15 + sin(a) * 0.05, -0.02 + 0.30 * i / 7.0, -0.36 - 0.03 * i), Vector3(1.15 + sin(a) * 0.05, -0.02 + 0.30 * i / 7.0, -0.46 - 0.03 * i), 0.018, 6)
	K.mesh_node(top, "Body", t.commit("robot_top"))
	# the left a claw
	var claw := K.node(top, "Claw", Vector3(-0.96, 0.76, 0.0))
	var c := MB.new()
	c.ground = 2.4
	c.dirt = 0.2
	c.raw(gun, 0.42, 0.65)
	c.cyl(Vector3(0, 0.05, 0), Vector3(0, -0.56, -0.06), 0.105, 16)
	c.paint(1.0, 0.5)
	c.bbox(Vector3(-0.02, -0.24, -0.02), Vector3(0.28, 0.34, 0.31), 0.06)
	c.raw(dk, 0.42, 0.6)
	c.cyl(Vector3(-0.15, -0.56, -0.06), Vector3(0.15, -0.56, -0.06), 0.13, 18)
	c.push_at(Vector3(0, -0.64, -0.34), Basis(Vector3.RIGHT, -0.18))
	c.paint(1.0, 0.5)
	c.stack_z(PackedVector2Array([Vector2(-0.10, -0.16), Vector2(0.10, -0.16), Vector2(0.16, -0.09), Vector2(0.16, 0.09), Vector2(0.10, 0.16), Vector2(-0.10, 0.16), Vector2(-0.16, 0.09), Vector2(-0.16, -0.09)]), [[0.30, 0.04], [0.24, 0.0], [-0.14, 0.0], [-0.22, 0.03]])
	c.raw(gun, 0.4, 0.7)
	c.cyl(Vector3(0, 0, -0.20), Vector3(0, 0, -0.28), 0.12, 16)
	for i in 3:                                                # three fingers, each in two pieces
		var a := TAU * i / 3.0 + PI * 0.5
		var d := Vector3(cos(a), sin(a), 0)
		var p0 := d * 0.085 + Vector3(0, 0, -0.27)
		var p1 := d * 0.17 + Vector3(0, 0, -0.44)
		var p2 := d * 0.075 + Vector3(0, 0, -0.62)
		c.raw(gun, 0.4, 0.7)
		c.cyl(p0, p1, 0.038, 9, true, 0.032)
		c.raw(dk, 0.42, 0.6)
		c.sphere(p1, 0.044, 10, 6)
		c.raw(gun.lightened(0.15), 0.3, 0.8)
		c.cyl(p1, p2, 0.034, 9, true, 0.008)
	c.pop()
	K.mesh_node(claw, "Arm", c.commit("robot_claw"))
	# the head: small, set low between the shoulders, two red eyes in a dark visor, a mast
	var head := K.node(top, "Head", Vector3(0, 1.18, -0.06))
	var hd := MB.new()
	hd.ground = 2.8
	hd.dirt = 0.0
	hd.raw(dk, 0.45, 0.6)
	hd.lathe(PackedVector2Array([Vector2(0.20, -0.06), Vector2(0.18, 0.0), Vector2(0.15, 0.04), Vector2(0.15, 0.10)]), 18, true, 40.0)
	hd.paint(1.0, 0.45)
	var hp := PackedVector2Array([Vector2(-0.16, -0.31), Vector2(0.16, -0.31), Vector2(0.26, -0.18), Vector2(0.26, 0.14), Vector2(0.17, 0.27), Vector2(-0.17, 0.27), Vector2(-0.26, 0.14), Vector2(-0.26, -0.18)])
	hd.stack_y(hp, [[0.05, 0.08], [0.11, 0.02], [0.22, 0.0], [0.34, 0.015], [0.40, 0.06], [0.42, 0.13]])
	hd.raw(dk, 0.3, 0.6)                                        # the visor it looks through
	hd.stack_y(hp, [[0.165, -0.010], [0.275, -0.008]], true, true)
	hd.paint(1.0, 0.45)
	hd.bbox(Vector3(0, 0.30, -0.27), Vector3(0.40, 0.045, 0.14), 0.018)
	hd.raw(gun, 0.4, 0.7)
	hd.bbox(Vector3(0, 0.09, -0.29), Vector3(0.26, 0.08, 0.10), 0.03)
	hd.raw(dk, 0.5, 0.5)
	for x: float in [-0.08, -0.027, 0.027, 0.08]:
		hd.box(Vector3(x, 0.09, -0.342), Vector3(0.022, 0.05, 0.006))
	for s: float in [-1.0, 1.0]:
		hd.raw(gun, 0.4, 0.7)
		hd.cyl(Vector3(0.24 * s, 0.22, 0.03), Vector3(0.32 * s, 0.22, 0.03), 0.085, 16)
		hd.raw(Marks.GOLD.darkened(0.14), 0.4, 0.4)
		hd.cyl(Vector3(0.32 * s, 0.22, 0.03), Vector3(0.335 * s, 0.22, 0.03), 0.05, 12)
	G.antenna(hd, Vector3(0.20, 0.36, 0.14), 0.62)
	K.mesh_node(head, "Skull", hd.commit("robot_head"))
	var ey := SurfaceTool.new()                                  # its eyes burn, so you see them in the dark and from across the square (asked, 2 January 2027: red eyes)
	ey.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: float in [-1.0, 1.0]:
		_blot(ey, Vector3(0.100 * s, 0.222, -0.322), Vector2(0.066, 0.048), -0.38 * s, 2.3)
		_blot(ey, Vector3(0.100 * s, 0.222, -0.327), Vector2(0.15, 0.12), 0.0, 0.16)          # (the shine round it)
	_burn(ey, PackedVector2Array([Vector2(-0.16, 0), Vector2(0.0, -0.006), Vector2(0.16, 0)]), 0.010, 0.10, Transform3D(Basis.IDENTITY, Vector3(0, 0.222, -0.320)), 0.0)
	var eye := K.mesh_node(head, "Eye", ey.commit())
	eye.material_override = corrupt()
	eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marked(top, func(mk: SurfaceTool) -> void:
		var b := Basis.from_euler(Vector3(tilt, 0, 0))
		var o := Vector3(0, 0.68, -0.44) + b * Vector3(0, 0, -0.106)
		for i in 12:                                           # the Union's stars, one hanging loose
			var a := TAU * i / 12.0
			var turn := 0.5 if i == 7 else 0.0
			Marks.star(mk, o + b * Vector3(-cos(a) * 0.37, sin(a) * 0.37 - turn * 0.09, 0), (b * Vector3.LEFT).rotated(b.z, turn), (b * Vector3.UP).rotated(b.z, turn), 0.088, Marks.GOLD)
		for s: float in [-1.0, 1.0]:
			var up := Vector3(-0.10 * s, 1, 0).normalized()
			Marks.flag(mk, "eu", Vector3(1.195 * s, 0.95, 0.02), Vector3(0, 0, s), up, Vector3(s, 0.10, 0).normalized(), 0.44, 0.24)
		Marks.flag(mk, "eu", Vector3(0, 0.84, 0.722), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.58, 0.38))
	_marked(top, func(mk: SurfaceTool) -> void:                  # what Harmonia has done to it: burnt through from the inside, black at the edges, and two of the stars with it (mood() hides it)
		var b := Basis.from_euler(Vector3(tilt, 0, 0))
		var o := Vector3(0, 0.68, -0.44) + b * Vector3(0, 0, -0.108)
		for i: int in [4, 5]:
			var a := TAU * i / 12.0
			Marks.star(mk, o + b * Vector3(-cos(a) * 0.37, sin(a) * 0.37, 0), b * Vector3.LEFT, b * Vector3.UP, 0.096, Color(0.10, 0.075, 0.07))
		for q: Array in CRACKS:
			_char_line(mk, q[0], q[1] * 2.3, Transform3D(b, o + b * Vector3(0, 0, -0.001)))).name = "MarksBurnt"
	var cr := SurfaceTool.new()                                  # and red in the middle
	cr.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pb := Basis.from_euler(Vector3(tilt, 0, 0))
	for q: Array in CRACKS:
		_burn(cr, q[0], q[1], 1.5, Transform3D(pb, Vector3(0, 0.68, -0.44) + pb * Vector3(0, 0, -0.1105)), 1.0)
	_blot(cr, Vector3(0.235, 0.84, -0.585), Vector2(0.20, 0.17), 0.3, 0.13, 1.0)
	for s: float in [-1.0, 1.0]:                                 # the seams of its back glow too
		_burn(cr, PackedVector2Array([Vector2(-0.10, 0), Vector2(0.10, 0)]), 0.012, 1.1, Transform3D(Basis(Vector3.UP, PI), Vector3(0.44 * s, 0.77, 0.733)), 1.0)
	var cm := K.mesh_node(top, "EyeCracks", cr.commit())
	cm.material_override = corrupt()
	cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cm.visibility_range_end = 150.0
	return root


## Harmonia in a robot: the cracks in its chest plate, seen from in front (x to its left, y up, from the middle of the plate), and how wide
const CRACKS := [
	[[Vector2(0.235, 0.16), Vector2(0.17, 0.10), Vector2(0.15, 0.02), Vector2(0.06, -0.03), Vector2(0.05, -0.13), Vector2(-0.06, -0.20), Vector2(-0.07, -0.31), Vector2(-0.16, -0.44)], 0.015],
	[[Vector2(0.235, 0.16), Vector2(0.33, 0.20), Vector2(0.39, 0.15), Vector2(0.52, 0.19), Vector2(0.63, 0.13)], 0.013],
	[[Vector2(0.235, 0.16), Vector2(0.21, 0.27), Vector2(0.26, 0.34), Vector2(0.22, 0.45)], 0.012],
	[[Vector2(0.235, 0.16), Vector2(0.28, 0.04), Vector2(0.37, -0.03), Vector2(0.36, -0.16), Vector2(0.47, -0.25)], 0.012],
	[[Vector2(0.15, 0.02), Vector2(0.03, 0.08), Vector2(-0.07, 0.05), Vector2(-0.18, 0.11)], 0.009],
	[[Vector2(0.05, -0.13), Vector2(0.14, -0.20), Vector2(0.16, -0.31)], 0.008],
]
static var _corrupt: ShaderMaterial
static func corrupt() -> ShaderMaterial:
	if _corrupt == null:
		_corrupt = ShaderMaterial.new()
		_corrupt.shader = load("res://shaders/corrupt.gdshader")
	return _corrupt


## An oval that shines from its middle outwards: where, how wide and high, how far tipped, how bright
static func _blot(st: SurfaceTool, at: Vector3, r: Vector2, turn: float, how: float, crack := 0.0) -> void:
	var b := Basis(Vector3.BACK, turn)
	for i in 14:
		for q: Vector3 in [Vector3.ZERO, Vector3(cos(TAU * i / 14.0) * r.x, sin(TAU * i / 14.0) * r.y, 0), Vector3(cos(TAU * (i + 1) / 14.0) * r.x, sin(TAU * (i + 1) / 14.0) * r.y, 0)]:
			st.set_color(Color(how, crack, 0))
			st.set_uv(Vector2(0.0 if q == Vector3.ZERO else 1.0, 0.0))
			st.add_vertex(at + b * q)


## A jagged line that glows: brightest along its middle, thinner towards its end
static func _burn(st: SurfaceTool, pts: PackedVector2Array, w: float, how: float, t: Transform3D, crack: float) -> void:
	for i in pts.size() - 1:
		var side := (pts[i + 1] - pts[i]).orthogonal().normalized()
		var w0 := w * (1.0 - 0.6 * i / pts.size())
		var w1 := w * (1.0 - 0.6 * (i + 1) / pts.size())
		for s: float in [-1.0, 1.0]:
			for q: Array in [[pts[i], 0.0, i], [pts[i + 1], 0.0, i + 1], [pts[i + 1] + side * w1 * s, 1.0, i + 1], [pts[i], 0.0, i], [pts[i + 1] + side * w1 * s, 1.0, i + 1], [pts[i] + side * w0 * s, 1.0, i]]:
				st.set_color(Color(how, crack, 0))
				st.set_uv(Vector2(q[1], 0.11 * q[2]))
				st.add_vertex(t * Vector3(q[0].x, q[0].y, 0))


static func _char_line(st: SurfaceTool, pts: PackedVector2Array, w: float, t: Transform3D) -> void:
	st.set_smooth_group(-1)
	st.set_color(Color(0.022, 0.018, 0.018))
	for i in pts.size() - 1:
		var on := (pts[i + 1] - pts[i]).normalized() * w * 0.4
		var side := on.orthogonal().normalized()
		var a := side * w * (1.0 - 0.6 * i / pts.size())
		var b := side * w * (1.0 - 0.6 * (i + 1) / pts.size())
		for q: Vector2 in [pts[i] - on - a, pts[i + 1] + on + b, pts[i] - on + a, pts[i] - on - a, pts[i + 1] + on - b, pts[i + 1] + on + b]:
			st.add_vertex(t * Vector3(q.x, q.y, 0))


## Whose it is: 0 as it left the factory (blue eyes, nothing burnt), 1 Harmonia's; -1 switched off
static func mood(m: Node3D, k: float) -> void:
	for q: String in ["Top/Head/Eye", "Top/EyeCracks"]:
		var n := m.get_node_or_null(q) as GeometryInstance3D
		if n:
			n.visible = k >= 0.0 and (k > 0.0 or q.ends_with("Eye"))
			n.set_instance_shader_parameter("hue", Color(1.0, 0.035, 0.012, k) if k > 0.0 else Color(0.10, 0.45, 1.0, 0.0))
	(m.get_node("Top/MarksBurnt") as Node3D).visible = k != 0.0


# ------------------------------------------------------------------ a drone: a shell, four arms with a ring round each rotor, a camera that looks down
static func _drone() -> Node3D:
	var root := Node3D.new()
	root.name = "drone"
	var h := MB.new()
	h.ground = 50.0
	h.paint(1.0, 0.4)
	h.stack_y(_oval(0.19, 0.32, 20, 0.75), [[-0.02, 0.06], [0.02, 0.0], [0.08, 0.0], [0.13, 0.045], [0.15, 0.10]], true, true, true)
	h.raw(Marks.GOLD.darkened(0.08), 0.4, 0.2)
	h.stack_y(_oval(0.19, 0.32, 20, 0.75), [[0.035, -0.006], [0.062, -0.006]], true, true)
	h.dark(0.05)
	h.bbox(Vector3(0, -0.05, 0.05), Vector3(0.20, 0.08, 0.34), 0.03)
	h.sphere(Vector3(0, -0.07, -0.24), 0.075, 14, 8)
	h.lamp(Color(0.9, 0.05, 0.03), 0.5)
	h.cyl(Vector3(0, -0.085, -0.30), Vector3(0, -0.09, -0.318), 0.030, 12)
	for s: float in [-1.0, 1.0]:                                # legs, and the little gun slung under it
		h.dark(0.07)
		pipe(h, [Vector3(0.10 * s, -0.04, -0.10), Vector3(0.20 * s, -0.22, -0.10), Vector3(0.20 * s, -0.22, 0.16), Vector3(0.10 * s, -0.04, 0.16)], 0.010, 6)
	h.cyl(Vector3(0, -0.11, 0.10), Vector3(0, -0.11, -0.34), 0.018, 8)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var c := Vector3(cos(a) * 0.54, 0.06, sin(a) * 0.54)
		h.dark(0.08)
		h.cyl(Vector3(cos(a) * 0.15, 0.05, sin(a) * 0.15), c, 0.024, 8, false, 0.018)
		h.cyl(c + Vector3(0, -0.05, 0), c + Vector3(0, 0.05, 0), 0.040, 12)
		h.push_at(c)
		h.lathe(PackedVector2Array([Vector2(0.255, -0.035), Vector2(0.270, -0.030), Vector2(0.274, 0.02), Vector2(0.262, 0.045), Vector2(0.250, 0.035), Vector2(0.250, -0.030), Vector2(0.255, -0.035)]), 24, true, 60.0)
		for k in 3:
			var b := TAU * k / 3.0 + a
			h.cyl(Vector3.ZERO, Vector3(cos(b), 0, sin(b)) * 0.255, 0.006, 5, false)
		h.pop()
	K.mesh_node(root, "Shell", h.commit("drone"))
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var r := K.node(root, "Rotor%d" % i, Vector3(cos(a) * 0.54, 0.115, sin(a) * 0.54))
		var b := MB.new()
		b.ground = 50.0
		b.dark(0.05)
		b.cyl(Vector3(0, -0.02, 0), Vector3(0, 0.015, 0), 0.026, 10)
		for k in 3:
			b.push(Transform3D(Basis(Vector3.UP, TAU * k / 3.0) * Basis(Vector3.RIGHT, 0.22), Vector3.ZERO))
			b.box(Vector3(0.125, 0, 0), Vector3(0.22, 0.006, 0.040))
			b.pop()
		K.mesh_node(r, "Blades", b.commit("rotor"))
	return root


# ------------------------------------------------------------------ a farmer's wagon: ladders for sides, turned wheels, two shafts (it stands 2.6 m behind the horse: folk.gd)
static func _wagon(long := 2.95) -> Node3D:
	var a := 2.6 - long * 0.5                                    # where its bed begins and ends
	var e := 2.6 + long * 0.5
	var root := Node3D.new()
	root.name = "wagon"
	var h := MB.new()
	h.skinned = true
	h.dirt_top = 1.1
	var dark := Color(0.27, 0.19, 0.12)
	for i in 5:                                                 # the floor, plank by plank
		h.paint(0.86 + 0.07 * (i % 3), 0.85)
		h.bbox(Vector3(-0.52 + i * 0.26, 0.78, 2.6), Vector3(0.248, 0.05, long), 0.008)
	h.raw(dark, 0.85)
	for z: float in [a + 0.22, 2.6, e - 0.22]:
		h.bbox(Vector3(0, 0.72, z), Vector3(1.42, 0.07, 0.09), 0.01)
	for s: float in [-1.0, 1.0]:                                # the ladders lean outwards
		var foot := Vector3(0.60 * s, 0.82, 0)
		var top := Vector3(0.80 * s, 1.30, 0)
		h.paint(0.95, 0.8)
		h.cyl(foot + Vector3(0, 0, a), foot + Vector3(0, 0, e), 0.040, 9)
		h.cyl(top + Vector3(0, 0, a - 0.12), top + Vector3(0, 0, e + 0.12), 0.042, 9)
		h.cyl(foot.lerp(top, 0.52) + Vector3(0, 0, a), foot.lerp(top, 0.52) + Vector3(0, 0, e), 0.022, 7)
		for i in int(long / 0.235):
			h.paint(0.88 + 0.06 * (i % 3), 0.8)
			h.cyl(foot + Vector3(0, 0, a + 0.08 + i * 0.235), top + Vector3(0, 0, a + 0.08 + i * 0.235), 0.017, 6)
		h.raw(dark, 0.85)
		for z: float in [a + 0.475, e - 0.475]:                           # the stakes that hold them up
			h.cyl(Vector3(0.66 * s, 0.58, z), Vector3(0.90 * s, 1.36, z), 0.028, 7)
		pipe(h, [Vector3(0.50 * s, 0.62, a + 0.42), Vector3(0.40 * s, 0.86, a - 0.18), Vector3(0.36 * s, 1.04, a - 0.93), Vector3(0.34 * s, 1.06, a - 1.55)], 0.030, 8)
		h.raw(IRON, 0.5, 0.7)
		h.cyl(Vector3(0.35 * s, 1.05, a - 1.15), Vector3(0.35 * s, 1.05, a - 1.10), 0.040, 10)
	h.raw(dark, 0.85)
	for z: float in [a + 0.475, e - 0.475]:
		h.bbox(Vector3(0, 0.60, z), Vector3(1.40, 0.13, 0.13), 0.02)
		h.raw(IRON, 0.5, 0.7)
		h.cyl(Vector3(-0.95, 0.56, z), Vector3(0.95, 0.56, z), 0.030, 9)
		h.raw(dark, 0.85)
	h.bbox(Vector3(0, 0.60, 2.6), Vector3(0.10, 0.10, long - 0.65), 0.015)
	h.paint(1.0, 0.8)                                           # the seat, on two boards
	h.bbox(Vector3(0, 1.235, a + 0.21), Vector3(1.40, 0.05, 0.36), 0.012)
	h.bbox(Vector3(0, 1.44, a + 0.42), Vector3(1.36, 0.18, 0.035), 0.012)
	for s: float in [-1.0, 1.0]:
		h.bbox(Vector3(0.48 * s, 1.02, a + 0.23), Vector3(0.05, 0.42, 0.30), 0.01)
	for i in 7:                                                 # sacks, tied at the neck, and straw
		var o := Vector3([-0.33, 0.30, -0.02, -0.34, 0.32, 0.0, 0.10][i], 0.99 if i < 6 else 1.22, [2.0, 2.05, 2.55, 3.0, 3.1, 3.55, 2.75][i])
		h.push_at(o, Basis(Vector3.UP, i * 1.3) * Basis(Vector3.BACK, 0.12 * sin(i * 2.0)))
		h.raw(Color(0.60, 0.52, 0.38).darkened(0.07 * (i % 4)), 0.95)
		h.sphere(Vector3.ZERO, 0.30, 14, 9, Vector3(1.0, 0.64, 0.82))
		h.cyl(Vector3(0.26, 0.03, 0), Vector3(0.34, 0.06, 0), 0.055, 9, true, 0.075)
		h.raw(dark, 0.9)
		h.cyl(Vector3(0.258, 0.03, 0), Vector3(0.275, 0.036, 0), 0.060, 9)
		h.pop()
	h.raw(Color(0.72, 0.60, 0.32), 0.95)
	for i in 46:
		var g := absi(hash(i * 7 + 3))
		var o := Vector3(-0.55 + 1.1 * (g % 97) / 97.0, 0.83 + 0.06 * (g % 7) / 7.0, 1.35 + 2.6 * (g % 89) / 89.0)
		var w := TAU * (g % 61) / 61.0
		h.cyl(o, o + Vector3(cos(w) * 0.22, 0.03, sin(w) * 0.22), 0.006, 3, false)
	var bones := _wheels(h, _both(0.86, 0.56, [a + 0.475, e - 0.475]), func(b: MB, left: bool) -> void:
		b.push(Transform3D(Basis(Vector3.UP, PI if left else 0.0), Vector3.ZERO))
		spoked(b, 0.56, 0.075, 10, Color(0.36, 0.26, 0.17), IRON)
		b.pop())
	K.skinned_mesh(root, "Body", h.commit("wagon"), bones)
	return root


# ------------------------------------------------------------------ a builder's handcart: a pressed steel tray on two wheels, handles behind. What's on it: war_town.gd load_cart()
static func _handcart() -> Node3D:
	var root := Node3D.new()
	root.name = "handcart"
	var h := MB.new()
	h.skinned = true
	h.dirt_top = 0.9
	var blue := Color(0.20, 0.33, 0.48)
	h.raw(blue, 0.45, 0.2)
	var tray := PackedVector2Array([Vector2(-0.47, -0.62), Vector2(-0.43, -0.66), Vector2(0.43, -0.66), Vector2(0.47, -0.62), Vector2(0.47, 0.62), Vector2(0.43, 0.66), Vector2(-0.43, 0.66), Vector2(-0.47, 0.62)])
	h.stack_y(tray, [[0.575, 0.075], [0.60, 0.05]], true, true)
	h.stack_y(tray, [[0.595, 0.055], [0.90, 0.0]], false, false)          # its outside, and its inside
	h.raw(blue.darkened(0.25), 0.55, 0.2)
	var inn := []
	for q: Array in [[0.90, 0.012], [0.605, 0.066]]:
		var l := PackedVector3Array()
		for p in MB.inset(tray, q[1]):
			l.append(Vector3(p.x, q[0], p.y))
		inn.append(l)
	for i in 8:
		var j := (i + 1) % 8
		h.quad(inn[0][i], inn[0][j], inn[1][j], inn[1][i], Vector3(-inn[0][i].x - inn[0][j].x, 0.3, -inn[0][i].z - inn[0][j].z))
	h.raw(blue.lightened(0.1), 0.4, 0.3)                         # a rolled rim
	var rim: Array = []
	for p in tray:
		rim.append(Vector3(p.x, 0.90, p.y))
	rim.append(rim[0])
	pipe(h, rim, 0.017, 7)
	h.raw(Color(0.13, 0.13, 0.14), 0.45, 0.6)
	for s: float in [-1.0, 1.0]:                                # the frame of pipe, legs, rubber grips
		pipe(h, [Vector3(0.33 * s, 0.56, -0.55), Vector3(0.33 * s, 0.56, 0.60), Vector3(0.35 * s, 0.74, 1.05), Vector3(0.35 * s, 0.76, 1.52)], 0.019, 8)
		pipe(h, [Vector3(0.33 * s, 0.56, 0.52), Vector3(0.33 * s, 0.02, 0.60)], 0.017, 7)
		h.cyl(Vector3(0.33 * s, 0.54, 0.10), Vector3(0.33 * s, 0.33, 0.10), 0.022, 8)
		h.raw(Color(0.04, 0.04, 0.045), 0.9)
		h.cyl(Vector3(0.35 * s, 0.757, 1.50), Vector3(0.35 * s, 0.762, 1.66), 0.026, 9)
		h.raw(Color(0.13, 0.13, 0.14), 0.45, 0.6)
	h.cyl(Vector3(-0.58, 0.33, 0.10), Vector3(0.58, 0.33, 0.10), 0.018, 9)
	h.cyl(Vector3(-0.35, 0.755, 1.44), Vector3(0.35, 0.755, 1.44), 0.015, 7)
	var bones := _wheels(h, [Vector3(-0.55, 0.33, 0.1), Vector3(0.55, 0.33, 0.1)], func(b: MB, left: bool) -> void: G.tyre(b, 0.33, 0.10, 0.20, left, 14))
	K.skinned_mesh(root, "Body", h.commit("handcart"), bones)
	var held := Node3D.new()
	held.name = "load"
	root.add_child(held)
	return root


# ------------------------------------------------------------------ the last train of 2027: an engine and its coaches, on their bogies. long: how many metres. The rails' top is at 0, it runs along z
static func _shell(w: float, lo: float, hi: float) -> PackedVector2Array:          # a coach's cross-section: straight sides, a round roof
	var p := PackedVector2Array([Vector2(-w + 0.06, lo), Vector2(w - 0.06, lo), Vector2(w, lo + 0.08), Vector2(w, hi - 0.62)])
	for i in 9:
		var a := PI * i / 8.0
		p.append(Vector2(cos(a) * (w - 0.03), hi - 0.55 + sin(a) * 0.55))
	p.append(Vector2(-w, hi - 0.62))
	p.append(Vector2(-w, lo + 0.08))
	return p


static func _bogie(h: MB, z: float) -> void:
	h.dirt = 0.6
	h.raw(Color(0.085, 0.085, 0.09), 0.7, 0.3)
	for s: float in [-1.0, 1.0]:
		h.stack_x(PackedVector2Array([Vector2(z - 1.45, 0.42), Vector2(z - 1.25, 0.34), Vector2(z - 0.45, 0.34), Vector2(z - 0.30, 0.22), Vector2(z + 0.30, 0.22), Vector2(z + 0.45, 0.34), Vector2(z + 1.25, 0.34), Vector2(z + 1.45, 0.42), Vector2(z + 1.45, 0.62), Vector2(z - 1.45, 0.62)]), [[0.98 * s, 0.0], [1.10 * s, 0.0]])
		for k: float in [-0.95, 0.95]:
			h.cyl(Vector3(1.08 * s, 0.46, z + k), Vector3(1.20 * s, 0.46, z + k), 0.13, 12)
			for i in 5:                                         # springs
				h.cyl(Vector3(1.06 * s, 0.50 + i * 0.05, z + k * 0.55), Vector3(1.06 * s, 0.525 + i * 0.05, z + k * 0.55), 0.085, 10)
	h.box(Vector3(0, 0.52, z), Vector3(1.9, 0.20, 0.5))
	for k: float in [-0.95, 0.95]:
		h.raw(Color(0.11, 0.10, 0.10), 0.5, 0.7)
		h.cyl(Vector3(-0.9, 0.46, z + k), Vector3(0.9, 0.46, z + k), 0.08, 10)
		for s: float in [-1.0, 1.0]:
			h.raw(Color(0.16, 0.13, 0.11), 0.6, 0.6)
			h.lathe_on(Vector3(0.70 * s, 0.46, z + k), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.09, 0), Vector2(0.48, 0), Vector2(0.48, 0.03), Vector2(0.46, 0.035), Vector2(0.455, 0.13), Vector2(0.39, 0.13), Vector2(0.36, 0.06), Vector2(0.14, 0.06), Vector2(0.12, 0.15), Vector2(0, 0.15)]), 24, true, 40.0)
	h.dirt = 0.5


static func _buffers(h: MB, long: float) -> void:
	for e: float in [-1.0, 1.0]:
		h.raw(Color(0.12, 0.12, 0.125), 0.55, 0.5)
		h.bbox(Vector3(0, 0.98, e * long * 0.5), Vector3(2.6, 0.34, 0.12), 0.02)
		for s: float in [-1.0, 1.0]:
			h.lathe_on(Vector3(0.88 * s, 0.98, e * (long * 0.5 + 0.05)), Vector3(0, 0, e), PackedVector2Array([Vector2(0.13, 0), Vector2(0.11, 0.05), Vector2(0.10, 0.24), Vector2(0.06, 0.25), Vector2(0.06, 0.42), Vector2(0.22, 0.43), Vector2(0.23, 0.47), Vector2(0, 0.49)]), 16, true, 40.0)
		h.bbox(Vector3(0, 0.88, e * (long * 0.5 + 0.18)), Vector3(0.10, 0.16, 0.26), 0.03)
		pipe(h, [Vector3(0.35, 0.95, e * (long * 0.5 + 0.06)), Vector3(0.40, 0.60, e * (long * 0.5 + 0.20)), Vector3(0.30, 0.52, e * (long * 0.5 + 0.34))], 0.028, 7)


static func _coach(long: float) -> Node3D:
	var root := Node3D.new()
	root.name = "coach"
	var h := MB.new()
	h.dirt_top = 2.6
	h.dirt = 0.5
	var green := Color(0.13, 0.24, 0.16)
	var l := long * 0.5
	var sec := _shell(1.45, 1.12, 4.05)
	h.raw(green, 0.42, 0.1)
	h.stack_z(sec, [[-l, 0.05], [-l + 0.05, 0.0], [l - 0.05, 0.0], [l, 0.05]])
	h.raw(Color(0.24, 0.25, 0.25), 0.75)                         # the roof is grey, with ribs and vents
	for i in int(long / 1.1):
		var z := -l + 0.5 + i * 1.1
		var arc: Array = []
		for k in 9:
			var a := PI * k / 8.0
			arc.append(Vector3(cos(a) * 1.425, 3.505 + sin(a) * 0.555, z))
		pipe(h, arc, 0.020, 5)
	for i in int(long / 3.0):
		h.bbox(Vector3(0, 4.12, -l + 1.8 + i * 3.0), Vector3(0.42, 0.16, 0.60), 0.05)
	h.raw(Color(0.72, 0.60, 0.26), 0.5)                          # a yellow line above the windows of the good seats
	for s: float in [-1.0, 1.0]:
		h.box(Vector3(1.453 * s, 3.34, 0), Vector3(0.010, 0.045, long - 0.3))
		h.raw(green.darkened(0.25), 0.5)
		for y: float in [1.42, 1.62, 1.82]:
			h.cyl(Vector3(1.452 * s, y, -l + 1.6), Vector3(1.452 * s, y, l - 1.6), 0.018, 5)
		var n := int((long - 3.4) / 1.75)
		for i in n:                                             # windows: a frame, warm light, a pane let down here and there, and heads in them
			var z := -l + 1.7 + (long - 3.4) * (i + 0.5) / n
			h.raw(Color(0.34, 0.35, 0.35), 0.35, 0.7)
			for q: Array in [[0.0, 0.44, 1.24, 0.05], [0.0, -0.44, 1.24, 0.05]]:
				h.bbox(Vector3(1.462 * s, 2.68 + q[1], z + q[0]), Vector3(0.05, q[3], q[2]), 0.012)
			for k: float in [-0.60, 0.60]:
				h.bbox(Vector3(1.462 * s, 2.68, z + k), Vector3(0.05, 0.92, 0.05), 0.012)
			h.bbox(Vector3(1.462 * s, 2.90, z), Vector3(0.035, 0.03, 1.16), 0.008)
			h.lamp(Color(0.80, 0.62, 0.34), 0.055)
			h.box(Vector3(1.450 * s, 2.68, z), Vector3(0.012, 0.84, 1.16))
			h.raw(Color(0.055, 0.045, 0.040), 0.9)
			for k in 3:
				var g := absi(hash([i, k, s]))
				if g % 4 == 0:
					continue
				var x := z - 0.38 + 0.38 * k + 0.07 * (g % 5) / 5.0
				var y := 2.56 + 0.08 * (g % 7) / 7.0
				h.sphere(Vector3(1.455 * s, y, x), 0.105, 10, 6, Vector3(0.12, 1.2, 1.0))
				h.sphere(Vector3(1.455 * s, y - 0.20, x), 0.17, 10, 6, Vector3(0.07, 0.58, 1.0))
		for e: float in [-1.0, 1.0]:                            # doors with a window, a handrail, steps
			var z := e * (l - 0.85)
			h.raw(green.darkened(0.12), 0.45, 0.1)
			h.bbox(Vector3(1.455 * s, 2.24, z), Vector3(0.05, 2.10, 0.86), 0.02)
			h.raw(Color(0.05, 0.06, 0.065), 0.1, 0.3)
			h.bbox(Vector3(1.475 * s, 2.76, z), Vector3(0.03, 0.70, 0.52), 0.03)
			h.raw(Color(0.55, 0.56, 0.56), 0.3, 0.8)
			for k: float in [-0.50, 0.50]:
				h.cyl(Vector3(1.52 * s, 1.60, z + k), Vector3(1.52 * s, 2.55, z + k), 0.018, 7)
			h.cyl(Vector3(1.49 * s, 2.12, z + 0.30), Vector3(1.49 * s, 2.12, z + 0.40), 0.018, 7)
			h.raw(Color(0.10, 0.10, 0.105), 0.7, 0.4)
			for y: float in [0.55, 0.85]:
				h.bbox(Vector3(1.34 * s, y, z), Vector3(0.30, 0.035, 0.80), 0.008)
			for k: float in [-0.38, 0.38]:
				h.box(Vector3(1.46 * s, 0.82, z + k), Vector3(0.03, 0.60, 0.03))
	h.raw(Color(0.08, 0.08, 0.085), 0.7, 0.3)                    # boxes and an air tank under the floor; the gangways
	h.bbox(Vector3(0.75, 0.86, 0.4), Vector3(0.80, 0.46, 1.8), 0.04)
	h.bbox(Vector3(-0.80, 0.86, -1.2), Vector3(0.70, 0.42, 1.3), 0.04)
	h.cyl(Vector3(-0.75, 0.82, 0.4), Vector3(-0.75, 0.82, 2.0), 0.20, 14)
	h.box(Vector3(0, 1.06, 0), Vector3(2.5, 0.14, long - 0.2))
	for e: float in [-1.0, 1.0]:
		for i in 4:
			h.raw(Color(0.07, 0.07, 0.075), 0.9)
			h.bbox(Vector3(0, 2.24, e * (l + 0.06 + i * 0.09)), Vector3(1.12 - 0.08 * (i % 2), 2.16 - 0.08 * (i % 2), 0.07), 0.03)
		h.lamp(Color(0.60, 0.03, 0.02), 0.25)
		for s: float in [-1.0, 1.0]:
			h.cyl(Vector3(1.05 * s, 1.75, e * (l - 0.01)), Vector3(1.05 * s, 1.75, e * (l + 0.04)), 0.075, 12)
	_buffers(h, long)
	_bogie(h, -l + 2.6)
	_bogie(h, l - 2.6)
	K.mesh_node(root, "Coach", h.commit("coach"))
	return root


static func _loco(long: float) -> Node3D:
	var root := Node3D.new()
	root.name = "loco"
	var h := MB.new()
	h.dirt_top = 2.6
	h.dirt = 0.5
	var blue := Color(0.09, 0.19, 0.38)
	var cream := Color(0.80, 0.74, 0.56)
	var l := long * 0.5
	h.raw(blue, 0.38, 0.15)                                     # the side view, pulled across: a nose that leans back at either end
	var prof := PackedVector2Array([Vector2(-l + 0.10, 1.10), Vector2(l - 0.10, 1.10), Vector2(l, 1.24), Vector2(l - 0.02, 2.28), Vector2(l - 0.55, 3.40), Vector2(l - 0.80, 3.62), Vector2(-l + 0.80, 3.62), Vector2(-l + 0.55, 3.40), Vector2(-l + 0.02, 2.28), Vector2(-l, 1.24)])
	h.stack_x(prof, [[-1.46, 0.10], [-1.40, 0.0], [1.40, 0.0], [1.46, 0.10]])
	h.raw(cream, 0.42)
	for s: float in [-1.0, 1.0]:
		h.box(Vector3(1.463 * s, 2.02, 0), Vector3(0.010, 0.30, long - 0.5))
	for e: float in [-1.0, 1.0]:
		h.box(Vector3(0, 2.02, e * (l - 0.004)), Vector3(2.76, 0.30, 0.03))
	h.raw(Color(0.20, 0.20, 0.205), 0.75, 0.2)                   # the roof, with fans, resistances, insulators
	h.bbox(Vector3(0, 3.66, 0), Vector3(2.5, 0.16, long - 1.9), 0.05)
	h.bbox(Vector3(0, 3.84, 1.6), Vector3(1.5, 0.26, 3.2), 0.06)
	for i in 4:
		h.raw(Color(0.10, 0.10, 0.105), 0.7, 0.4)
		h.cyl(Vector3(0, 3.97, 0.5 + i * 0.75), Vector3(0, 4.0, 0.5 + i * 0.75), 0.30, 18)
	h.raw(Color(0.42, 0.24, 0.16), 0.35)
	for x: float in [-0.62, 0.62]:
		for z: float in [-l + 2.3, -l + 3.7]:
			for i in 4:
				h.cyl(Vector3(x, 3.74 + i * 0.06, z), Vector3(x, 3.77 + i * 0.06, z), 0.075 - 0.02 * (i % 2), 12)
	h.raw(Color(0.42, 0.13, 0.10), 0.5, 0.4)                     # the pantograph, up
	var pz := -l + 3.0
	for x: float in [-0.55, 0.55]:
		pipe(h, [Vector3(x, 4.0, pz - 0.7), Vector3(x, 4.0, pz + 0.7)], 0.025, 7)
		pipe(h, [Vector3(x, 4.02, pz + 0.55), Vector3(x * 0.85, 4.75, pz - 0.75), Vector3(x * 0.75, 5.45, pz + 0.15)], 0.022, 7)
	h.cyl(Vector3(-0.47, 4.75, pz - 0.75), Vector3(0.47, 4.75, pz - 0.75), 0.018, 7)
	h.raw(Color(0.20, 0.20, 0.20), 0.4, 0.7)
	for z: float in [0.05, 0.27]:
		pipe(h, [Vector3(-0.95, 5.34, pz + z), Vector3(-0.72, 5.48, pz + z), Vector3(0.72, 5.48, pz + z), Vector3(0.95, 5.34, pz + z)], 0.022, 7)
	for s: float in [-1.0, 1.0]:
		var n := int((long - 5.2) / 1.5)
		for i in n:                                             # louvres and round windows along its sides
			var z := -(long - 5.2) * 0.5 + (long - 5.2) * (i + 0.5) / n
			h.raw(blue.darkened(0.35), 0.6, 0.2)
			for k in 7:
				h.push_at(Vector3(1.47 * s, 2.52 + k * 0.10, z), Basis(Vector3.BACK, -0.5 * s))
				h.box(Vector3.ZERO, Vector3(0.05, 0.015, 1.05))
				h.pop()
			h.raw(blue.darkened(0.5), 0.6)
			h.box(Vector3(1.462 * s, 1.55, z), Vector3(0.008, 0.50, 1.05))
		for e: float in [-1.0, 1.0]:                            # the drivers' doors, windows, rails and steps
			var z := e * (l - 1.55)
			h.raw(blue.darkened(0.10), 0.42, 0.15)
			h.bbox(Vector3(1.462 * s, 2.22, z), Vector3(0.05, 2.06, 0.74), 0.02)
			h.use("glass")
			h.box(Vector3(1.490 * s, 2.86, z), Vector3(0.012, 0.50, 0.48))
			h.box(Vector3(1.466 * s, 2.86, z + e * 0.72), Vector3(0.012, 0.50, 0.50))
			h.use("paint")
			h.raw(Color(0.62, 0.63, 0.63), 0.3, 0.8)
			for k: float in [-0.44, 0.44]:
				h.cyl(Vector3(1.53 * s, 1.35, z + k), Vector3(1.53 * s, 2.55, z + k), 0.018, 7)
			h.raw(Color(0.10, 0.10, 0.105), 0.7, 0.4)
			for y: float in [0.50, 0.82]:
				h.bbox(Vector3(1.36 * s, y, z), Vector3(0.28, 0.035, 0.55), 0.008)
	for e: float in [-1.0, 1.0]:                                # windscreens, three lamps, a snow plough, wipers
		var up := Vector3(0, 1.12, -0.53 * e).normalized()
		var out := Vector3(0, 0.53, 1.12 * e).normalized()
		for s: float in [-1.0, 1.0]:
			h.push(Transform3D(Basis(Vector3.RIGHT, up, Vector3.RIGHT.cross(up)), Vector3(0.66 * s, 2.86, e * (l - 0.285)) + out * 0.012))
			h.raw(Color(0.05, 0.05, 0.055), 0.6)
			h.bbox(Vector3.ZERO, Vector3(1.16, 0.80, 0.03), 0.02)
			h.use("glass")
			h.bbox(Vector3.ZERO, Vector3(1.06, 0.70, 0.045), 0.02)
			h.use("paint")
			h.raw(Color(0.04, 0.04, 0.045), 0.6)
			h.cyl(Vector3(0.10, -0.34, 0.03 * e * signf(Vector3.RIGHT.cross(up).z)), Vector3(-0.22, 0.20, 0.03 * e * signf(Vector3.RIGHT.cross(up).z)), 0.010, 5)
			h.pop()
			h.raw(Color(0.55, 0.56, 0.56), 0.3, 0.8)
			h.cyl(Vector3(1.05 * s, 1.55, e * (l - 0.02)), Vector3(1.05 * s, 1.55, e * (l + 0.07)), 0.15, 16)
			h.lamp(Color(0.95, 0.90, 0.74), 0.5 if e < 0.0 else 0.02)
			h.cyl(Vector3(1.05 * s, 1.55, e * (l + 0.07)), Vector3(1.05 * s, 1.55, e * (l + 0.08)), 0.12, 16)
		h.lamp(Color(0.95, 0.90, 0.74), 0.5 if e < 0.0 else 0.02)
		h.cyl(Vector3(0, 3.50, e * (l - 0.62)), Vector3(0, 3.50, e * (l - 0.50)), 0.13, 16)
		h.raw(Color(0.12, 0.12, 0.125), 0.6, 0.4)
		h.stack_x(PackedVector2Array([Vector2(e * (l + 0.10), 0.18), Vector2(e * (l + 0.02), 0.80), Vector2(e * (l - 0.10), 0.80), Vector2(e * (l - 0.02), 0.18)]), [[-1.30, 0.0], [1.30, 0.0]])
	h.raw(Color(0.08, 0.08, 0.085), 0.7, 0.3)
	h.bbox(Vector3(0, 0.82, 0), Vector3(2.5, 0.52, long - 8.2), 0.05)
	_buffers(h, long)
	_bogie(h, -l + 2.7)
	_bogie(h, l - 2.7)
	K.mesh_node(root, "Loco", h.commit("loco"))
	return root


# ------------------------------------------------------------------ 1921: Bruno, the armoured train (scripts/bruno.gd puts it together and moves it). Riveted plate; the rails' top is at 0, it runs along z, the platform's on +x
const PLATE_ := Color(0.235, 0.262, 0.235)
const BRUNO_LONG := {"bruno_gun": 9.4, "bruno_men": 9.4, "bruno_loco": 12.6}

## The hull of a wagon: plates with their seams and rivets
static func _plated(h: MB, sec: PackedVector2Array, z0: float, z1: float, col: Color, every := 1.55) -> void:
	h.raw(col, 0.58, 0.25)
	h.stack_z(sec, [[z0, 0.14], [z0 + 0.14, 0.0], [z1 - 0.14, 0.0], [z1, 0.14]])
	var n := maxi(1, roundi((z1 - z0) / every))
	for i in sec.size():                                        # along every edge of the section, and down every seam
		var a := sec[i]
		var b := sec[(i + 1) % sec.size()]
		var out := Vector2(b.y - a.y, a.x - b.x).normalized()
		if out.y < -0.5 or a.distance_to(b) < 0.16:
			continue
		var o3 := Vector3(out.x, out.y, 0)
		var t := (b - a).normalized()
		var a1 := a + t * 0.07 + out * 0.002
		var b1 := b - t * 0.07 + out * 0.002
		h.raw(col.lightened(0.05), 0.5, 0.35)
		for q: Vector2 in [a1, b1]:
			rivets(h, Vector3(q.x, q.y, z0 + 0.2), Vector3(q.x, q.y, z1 - 0.2), o3, 0.24, 0.017)
		for k in range(1, n):
			var z := lerpf(z0, z1, float(k) / n)
			h.raw(col.darkened(0.30), 0.7, 0.2)
			var c := (a1 + b1) * 0.5
			h.push(Transform3D(Basis(o3, Vector3(t.x, t.y, 0), o3.cross(Vector3(t.x, t.y, 0))), Vector3(c.x, c.y, z)))
			h.box(Vector3.ZERO, Vector3(0.012, a1.distance_to(b1), 0.016))
			h.pop()
			h.raw(col.lightened(0.05), 0.5, 0.35)
			for e: float in [-0.055, 0.055]:
				rivets(h, Vector3(a1.x, a1.y, z + e), Vector3(b1.x, b1.y, z + e), o3, 0.24, 0.015)


## A slit to shoot through, with its shutter propped up over it
static func _slit(h: MB, s: float, x: float, y: float, z: float, col: Color, open := true) -> void:
	h.raw(col.darkened(0.12), 0.55, 0.3)
	h.bbox(Vector3((x + 0.012) * s, y, z), Vector3(0.05, 0.30, 0.66), 0.012)
	h.raw(Color(0.012, 0.012, 0.012), 0.95)
	h.box(Vector3((x + 0.038) * s, y - 0.02, z), Vector3(0.012, 0.085, 0.50))
	h.raw(col.lightened(0.06), 0.5, 0.35)
	h.push_at(Vector3((x + 0.04) * s, y + 0.10, z), Basis(Vector3.BACK, (1.05 if open else 0.12) * s))
	h.bbox(Vector3(0.0, -0.09, 0.0), Vector3(0.018, 0.18, 0.60), 0.006)
	h.pop()


## The way in: a frame, the dark behind it, a rail to hold and steps. The door itself is a node of its own ("Door"), so that it can swing
static func _doorway(root: Node3D, h: MB, s: float, x: float, y0: float, y1: float, z: float, col: Color, swings: bool) -> void:
	h.raw(Color(0.016, 0.015, 0.014), 0.95)
	h.box(Vector3((x - 0.002) * s, (y0 + y1) * 0.5, z), Vector3(0.02, y1 - y0, 0.78))
	h.raw(col.lightened(0.04), 0.5, 0.35)
	for k: float in [-0.43, 0.43]:
		h.bbox(Vector3((x + 0.015) * s, (y0 + y1) * 0.5, z + k), Vector3(0.06, y1 - y0 + 0.12, 0.08), 0.012)
	h.bbox(Vector3((x + 0.015) * s, y1 + 0.03, z), Vector3(0.06, 0.08, 0.94), 0.012)
	h.raw(Color(0.42, 0.42, 0.41), 0.4, 0.8)
	for k: float in [-0.56, 0.56]:
		h.cyl(Vector3((x + 0.09) * s, y0 + 0.15, z + k), Vector3((x + 0.09) * s, y1 - 0.2, z + k), 0.018, 7)
	h.raw(IRON, 0.6, 0.5)
	for i in 3:
		h.bbox(Vector3((x + 0.10 + 0.05 * (2 - i)) * s, 0.30 + i * 0.30, z), Vector3(0.28, 0.035, 0.66), 0.008)
		for k: float in [-0.31, 0.31]:
			h.box(Vector3((x + 0.05) * s, 0.45 + i * 0.30, z + k), Vector3(0.03, 0.32, 0.03))
	if not swings:
		h.raw(col, 0.55, 0.3)
		h.bbox(Vector3((x + 0.012) * s, (y0 + y1) * 0.5, z), Vector3(0.05, y1 - y0 - 0.02, 0.76), 0.012)
		return
	var d := MB.new()
	d.dirt_top = 2.4
	d.dirt = 0.5
	d.raw(col.lightened(0.03), 0.55, 0.3)
	d.bbox(Vector3(0.0, 0.0, 0.39), Vector3(0.05, y1 - y0 - 0.03, 0.77), 0.012)
	d.raw(col.lightened(0.10), 0.5, 0.4)
	for y: float in [-0.45, 0.45]:
		d.bbox(Vector3(0.032 * s, y, 0.30), Vector3(0.022, 0.07, 0.56), 0.006)
	rivets(d, Vector3(0.026 * s, -0.60, 0.70), Vector3(0.026 * s, 0.60, 0.70), Vector3(s, 0, 0), 0.15, 0.015)
	d.raw(Color(0.45, 0.45, 0.44), 0.35, 0.8)
	d.cyl(Vector3(0.03 * s, 0.05, 0.62), Vector3(0.09 * s, 0.05, 0.62), 0.025, 8)
	d.cyl(Vector3(0.09 * s, 0.13, 0.62), Vector3(0.09 * s, -0.10, 0.62), 0.018, 8)
	K.mesh_node(root, "Door", d.commit("bruno_door"), Vector3((x + 0.03) * s, (y0 + y1) * 0.5, z - 0.39))


static func _bruno_under(h: MB, long: float) -> void:
	var l := long * 0.5
	h.raw(Color(0.10, 0.10, 0.105), 0.65, 0.4)
	h.bbox(Vector3(0, 0.96, 0), Vector3(2.55, 0.20, long - 0.15), 0.02)
	_buffers(h, long)
	_bogie(h, -l + 2.0)
	_bogie(h, l - 2.0)
	for s: float in [-1.0, 1.0]:                                # plates hung in front of the wheels
		h.raw(PLATE_.darkened(0.10), 0.6, 0.3)
		h.bbox(Vector3(1.40 * s, 0.78, 0), Vector3(0.035, 0.42, long - 7.4), 0.008)
		for z: float in [-l + 2.0, l - 2.0]:
			h.bbox(Vector3(1.40 * s, 0.86, z), Vector3(0.035, 0.26, 3.2), 0.008)
			rivets(h, Vector3(1.418 * s, 0.94, z - 1.5), Vector3(1.418 * s, 0.94, z + 1.5), Vector3(s, 0, 0), 0.25, 0.016)


static func _bruno_gun() -> Node3D:                               # the turret's at the -z end
	var root := Node3D.new()
	root.name = "bruno_gun"
	var long: float = BRUNO_LONG["bruno_gun"]
	var l := long * 0.5
	var h := MB.new()
	h.dirt_top = 2.4
	h.dirt = 0.55
	_bruno_under(h, long)
	var sec := PackedVector2Array([Vector2(-1.38, 1.04), Vector2(1.38, 1.04), Vector2(1.45, 1.14), Vector2(1.45, 2.40), Vector2(1.12, 2.86), Vector2(-1.12, 2.86), Vector2(-1.45, 2.40), Vector2(-1.45, 1.14)])
	_plated(h, sec, -l, l, PLATE_)
	for s: float in [-1.0, 1.0]:
		for z: float in [-3.6, -2.2, -0.8, 0.6]:
			_slit(h, s, 1.45, 1.92, z, PLATE_, int(z * 10.0) % 4 != 0)
		_doorway(root, h, s, 1.45, 1.18, 2.34, 2.55, PLATE_, s > 0.0)
	h.raw(PLATE_.darkened(0.2), 0.55, 0.4)                       # what the turret turns on
	h.cyl(Vector3(0, 2.84, -2.0), Vector3(0, 2.94, -2.0), 1.05, 36)
	h.raw(PLATE_, 0.55, 0.3)                                    # a look-out with slits, a stovepipe, a ladder of irons, a box
	h.lathe_on(Vector3(0, 2.86, 1.6), Vector3.UP, PackedVector2Array([Vector2(0.44, 0), Vector2(0.44, 0.38), Vector2(0.36, 0.46), Vector2(0, 0.50)]), 20, true, 30.0)
	h.raw(Color(0.012, 0.012, 0.012), 0.95)
	for i in 6:
		var a := TAU * i / 6.0
		h.push_at(Vector3(cos(a) * 0.443, 3.10, 1.6 + sin(a) * 0.443), Basis(Vector3.UP, -a))
		h.box(Vector3.ZERO, Vector3(0.012, 0.05, 0.24))
		h.pop()
	h.raw(IRON, 0.7, 0.4)
	h.cyl(Vector3(-0.6, 2.8, 3.4), Vector3(-0.6, 3.5, 3.4), 0.07, 12)
	h.lathe_on(Vector3(-0.6, 3.5, 3.4), Vector3.UP, PackedVector2Array([Vector2(0.13, 0), Vector2(0.02, 0.12), Vector2(0, 0.12)]), 12)
	h.raw(WOOD, 0.8)
	h.bbox(Vector3(0.45, 3.02, 3.5), Vector3(0.62, 0.30, 0.95), 0.02)
	for i in 7:                                                 # sandbags along the edge of the roof
		h.raw(Color(0.46, 0.40, 0.29).darkened(0.05 * (i % 3)), 0.95)
		h.sphere(Vector3(0.92, 2.96, 0.35 + 0.42 * i) if i < 1 else Vector3(-0.92, 2.96, 0.35 + 0.42 * i), 0.25, 10, 6, Vector3(0.75, 0.48, 1.0))
	K.mesh_node(root, "Hull", h.commit("bruno_gun"))
	var t := MB.new()
	t.dirt = 0.10
	t.dirt_top = 0.4
	t.raw(PLATE_.lightened(0.02), 0.52, 0.32)
	t.lathe(PackedVector2Array([Vector2(1.02, 0.0), Vector2(1.02, 0.62), Vector2(0.94, 0.78), Vector2(0.60, 0.90), Vector2(0.0, 0.93)]), 36, true, 24.0)
	t.raw(PLATE_.lightened(0.10), 0.5, 0.4)
	for i in 30:
		var a := TAU * i / 30.0
		var d := Vector3(cos(a), 0, sin(a))
		for y: float in [0.07, 0.55]:
			t.cyl(d * 1.018 + Vector3.UP * y, d * 1.034 + Vector3.UP * y, 0.018, 6, true, 0.010)
	t.raw(PLATE_.darkened(0.12), 0.5, 0.4)
	t.bbox(Vector3(0, 0.40, -1.00), Vector3(0.66, 0.50, 0.26), 0.05)
	t.lathe_on(Vector3(0, 0.42, -1.10), Vector3(0, 0.03, -1).normalized(), PackedVector2Array([Vector2(0.17, 0), Vector2(0.17, 0.35), Vector2(0.115, 0.40), Vector2(0.090, 1.95), Vector2(0.115, 1.98), Vector2(0.115, 2.16), Vector2(0.050, 2.16), Vector2(0.048, 1.9)]), 20, true, 32.0)
	t.raw(IRON, 0.45, 0.6)                                      # the lid, open: that's where you look out
	t.cyl(Vector3(0.0, 0.90, 0.25), Vector3(0.0, 0.97, 0.25), 0.36, 22)
	t.raw(Color(0.015, 0.015, 0.015), 0.95)
	t.cyl(Vector3(0.0, 0.965, 0.25), Vector3(0.0, 0.975, 0.25), 0.29, 22)
	t.raw(PLATE_.lightened(0.02), 0.5, 0.35)
	t.push_at(Vector3(0.0, 1.0, 0.62), Basis(Vector3.RIGHT, 1.15))
	t.cyl(Vector3(0, 0, 0.32), Vector3(0, 0.035, 0.32), 0.33, 22)
	t.pop()
	K.mesh_node(root, "Turret", t.commit("bruno_turret"), Vector3(0, 2.94, -2.0))
	return root


static func _bruno_men() -> Node3D:
	var root := Node3D.new()
	root.name = "bruno_men"
	var long: float = BRUNO_LONG["bruno_men"]
	var l := long * 0.5
	var h := MB.new()
	h.dirt_top = 2.4
	h.dirt = 0.55
	var col := PLATE_.lerp(Color(0.30, 0.27, 0.21), 0.35)          # another workshop, another pot of paint
	_bruno_under(h, long)
	var sec := PackedVector2Array([Vector2(-1.38, 1.04), Vector2(1.38, 1.04), Vector2(1.45, 1.14), Vector2(1.45, 2.92), Vector2(0.85, 3.34), Vector2(-0.85, 3.34), Vector2(-1.45, 2.92), Vector2(-1.45, 1.14)])
	_plated(h, sec, -l, l, col)
	for s: float in [-1.0, 1.0]:
		for z: float in [-3.7, -2.5, -1.3, 1.3, 2.5, 3.7]:
			_slit(h, s, 1.45, 2.28, z, col, int(absf(z) * 10.0) % 3 != 1)
			if absf(z) > 2.0 and absf(z) < 3.0:
				_slit(h, s, 1.45, 1.55, z, col, false)
		_doorway(root, h, s, 1.45, 1.18, 2.78, 0.0, col, s > 0.0)
	h.raw(col.darkened(0.15), 0.55, 0.35)                        # two machine-gun cupolas and air vents
	for z: float in [-2.9, 2.9]:
		h.lathe_on(Vector3(0, 3.34, z), Vector3.UP, PackedVector2Array([Vector2(0.52, 0), Vector2(0.52, 0.40), Vector2(0.44, 0.50), Vector2(0, 0.54)]), 22, true, 30.0)
		h.raw(IRON, 0.4, 0.7)
		var way := signf(z)
		h.cyl(Vector3(0.12, 3.58, z + 0.45 * way), Vector3(0.12, 3.62, z + 1.25 * way), 0.055, 12)
		h.cyl(Vector3(0.12, 3.62, z + 1.25 * way), Vector3(0.12, 3.63, z + 1.42 * way), 0.020, 8)
		h.raw(col.darkened(0.15), 0.55, 0.35)
	for z: float in [-1.2, 0.0, 1.2]:
		h.bbox(Vector3(0, 3.40, z), Vector3(0.36, 0.14, 0.50), 0.04)
	h.raw(Color(0.46, 0.40, 0.29), 0.95)
	for i in 9:
		h.sphere(Vector3(0.62 * (1.0 if i % 2 == 0 else -1.0), 3.44, -1.75 + 0.43 * i), 0.24, 10, 6, Vector3(0.75, 0.48, 1.0))
	K.mesh_node(root, "Hull", h.commit("bruno_men"))
	return root


## The engine: a boiler and its fittings under plate, the wheels showing below, a cab you can look into, and the tender with its coal. It goes +z
static func _bruno_loco() -> Node3D:
	var root := Node3D.new()
	root.name = "bruno_loco"
	var long: float = BRUNO_LONG["bruno_loco"]
	var l := long * 0.5
	var h := MB.new()
	h.dirt_top = 2.4
	h.dirt = 0.6
	var col := PLATE_.darkened(0.06)
	h.raw(Color(0.10, 0.10, 0.105), 0.65, 0.4)
	h.bbox(Vector3(0, 0.98, 0), Vector3(2.30, 0.20, long - 0.15), 0.02)
	_buffers(h, long)
	var round_ := PackedVector2Array([Vector2(-1.22, 1.08), Vector2(1.22, 1.08), Vector2(1.26, 1.16), Vector2(1.26, 2.20)])          # over the boiler
	for i in 9:
		var a := PI * i / 8.0
		round_.append(Vector2(cos(a) * 1.02, 2.42 + sin(a) * 0.72))
	round_.append(Vector2(-1.26, 2.20))
	round_.append(Vector2(-1.26, 1.16))
	_plated(h, round_, -0.10, l - 0.25, col, 1.5)
	h.raw(Color(0.07, 0.07, 0.075), 0.7, 0.3)                    # the smokebox door, its hinges and handle; the lamp
	h.lathe_on(Vector3(0, 2.12, l - 0.27), Vector3.BACK, PackedVector2Array([Vector2(0.80, 0), Vector2(0.80, 0.05), Vector2(0.70, 0.10), Vector2(0.35, 0.17), Vector2(0, 0.19)]), 30, true, 30.0)
	h.raw(Color(0.40, 0.40, 0.39), 0.4, 0.8)
	h.cyl(Vector3(0, 2.12, l - 0.10), Vector3(0, 2.12, l - 0.02), 0.05, 10)
	h.cyl(Vector3(-0.18, 2.12, l - 0.03), Vector3(0.18, 2.12, l - 0.03), 0.018, 7)
	for s: float in [-1.0, 1.0]:
		h.raw(Color(0.09, 0.09, 0.095), 0.5, 0.5)
		h.cyl(Vector3(0.85 * s, 1.36, l - 0.15), Vector3(0.85 * s, 1.36, l + 0.08), 0.13, 16)
		h.lamp(Color(0.95, 0.88, 0.66), 0.35)
		h.cyl(Vector3(0.85 * s, 1.36, l + 0.08), Vector3(0.85 * s, 1.36, l + 0.09), 0.10, 16)
	h.raw(Color(0.055, 0.055, 0.06), 0.8, 0.2)                   # chimney, dome, whistle
	h.lathe_on(Vector3(0, 3.06, l - 1.25), Vector3.UP, PackedVector2Array([Vector2(0.36, 0), Vector2(0.26, 0.12), Vector2(0.23, 0.62), Vector2(0.30, 0.70), Vector2(0.30, 0.78), Vector2(0.20, 0.78), Vector2(0.18, 0.3)]), 24, true, 32.0)
	h.raw(col.lightened(0.04), 0.5, 0.35)
	h.lathe_on(Vector3(0, 3.08, l - 3.2), Vector3.UP, PackedVector2Array([Vector2(0.48, 0), Vector2(0.42, 0.10), Vector2(0.40, 0.34), Vector2(0.26, 0.50), Vector2(0, 0.55)]), 24, true, 32.0)
	h.raw(Color(0.62, 0.47, 0.20), 0.3, 0.9)
	h.cyl(Vector3(0.28, 3.1, 0.35), Vector3(0.28, 3.48, 0.35), 0.035, 10)
	h.cyl(Vector3(0.28, 3.36, 0.35), Vector3(0.28, 3.48, 0.35), 0.060, 12)
	for s: float in [-1.0, 1.0]:                                # pipes and handrails along it, the cylinder with its rod, the brake's air pump
		h.raw(Color(0.42, 0.42, 0.41), 0.4, 0.8)
		pipe(h, [Vector3(1.30 * s, 2.30, 0.2), Vector3(1.30 * s, 2.30, l - 0.6)], 0.020, 7)
		h.raw(Color(0.11, 0.11, 0.115), 0.55, 0.5)
		h.cyl(Vector3(1.28 * s, 0.72, l - 1.9), Vector3(1.28 * s, 0.72, l - 0.95), 0.27, 20)
		h.cyl(Vector3(1.28 * s, 0.72, l - 1.96), Vector3(1.28 * s, 0.72, l - 0.89), 0.20, 16)
		h.raw(Color(0.50, 0.50, 0.49), 0.3, 0.9)
		h.cyl(Vector3(1.28 * s, 0.72, l - 2.7), Vector3(1.28 * s, 0.72, l - 1.9), 0.035, 8)
		h.raw(col.darkened(0.05), 0.6, 0.3)
		h.bbox(Vector3(1.27 * s, 1.20, 2.4), Vector3(0.05, 0.22, 6.4), 0.01)
		rivets(h, Vector3(1.297 * s, 1.24, -0.5), Vector3(1.297 * s, 1.24, 5.4), Vector3(s, 0, 0), 0.24, 0.016)
	for z: float in [3.95]:                                      # a pair of small wheels in front
		_axle(h, z, 0.42, Color(0.32, 0.07, 0.055))
	# the cab: walls of plate with a doorway on each side, so that you can see the fire
	var c0 := -2.35
	var c1 := -0.12
	for s: float in [-1.0, 1.0]:
		h.raw(col, 0.58, 0.25)
		h.bbox(Vector3(1.43 * s, 2.36, c1 - 0.34), Vector3(0.07, 2.64, 0.68), 0.012)
		h.bbox(Vector3(1.43 * s, 2.36, c0 + 0.24), Vector3(0.07, 2.64, 0.48), 0.012)
		h.bbox(Vector3(1.43 * s, 3.38, (c0 + c1) * 0.5), Vector3(0.07, 0.60, c1 - c0), 0.012)
		h.bbox(Vector3(1.43 * s, 1.34, (c0 + c1) * 0.5), Vector3(0.07, 0.62, c1 - c0), 0.012)
		h.raw(col.lightened(0.08), 0.5, 0.35)
		rivets(h, Vector3(1.468 * s, 3.62, c0 + 0.1), Vector3(1.468 * s, 3.62, c1 - 0.1), Vector3(s, 0, 0), 0.20, 0.016)
		rivets(h, Vector3(1.468 * s, 1.12, c0 + 0.1), Vector3(1.468 * s, 1.12, c1 - 0.1), Vector3(s, 0, 0), 0.20, 0.016)
		_slit(h, s, 1.46, 2.72, c1 - 0.36, col)
		h.raw(IRON, 0.6, 0.5)
		for i in 3:
			h.bbox(Vector3(1.46 * s, 0.32 + i * 0.32, -1.28), Vector3(0.28, 0.035, 0.62), 0.008)
			for k: float in [-0.29, 0.29]:
				h.box(Vector3(1.42 * s, 0.48 + i * 0.32, -1.28 + k), Vector3(0.03, 0.34, 0.03))
		h.raw(Color(0.42, 0.42, 0.41), 0.4, 0.8)
		for z: float in [-0.80, -1.88]:
			h.cyl(Vector3(1.52 * s, 1.55, z), Vector3(1.52 * s, 2.95, z), 0.018, 7)
	h.raw(col, 0.58, 0.25)
	h.stack_z(PackedVector2Array([Vector2(-1.54, 3.62), Vector2(1.54, 3.62), Vector2(1.54, 3.70), Vector2(0.9, 3.90), Vector2(-0.9, 3.90), Vector2(-1.54, 3.70)]), [[c0 - 0.30, 0.0], [c1 + 0.25, 0.0]])
	h.bbox(Vector3(0, 2.36, c1), Vector3(2.80, 2.64, 0.07), 0.012)
	h.raw(Color(0.06, 0.055, 0.05), 0.8, 0.2)                    # the floor and the back of the boiler, with its brass
	h.bbox(Vector3(0, 1.20, (c0 + c1) * 0.5), Vector3(2.72, 0.10, c1 - c0), 0.01)
	h.lathe_on(Vector3(0, 2.18, c1 - 0.02), Vector3.FORWARD, PackedVector2Array([Vector2(0.92, 0), Vector2(0.92, 0.30), Vector2(0.84, 0.38), Vector2(0, 0.40)]), 30, true, 30.0)
	h.raw(Color(0.62, 0.47, 0.20), 0.3, 0.9)
	for q: Vector2 in [Vector2(-0.42, 2.78), Vector2(0.0, 2.88), Vector2(0.42, 2.78)]:
		h.cyl(Vector3(q.x, q.y, c1 - 0.40), Vector3(q.x, q.y, c1 - 0.48), 0.095, 18)
		h.raw(Color(0.88, 0.87, 0.80), 0.5)
		h.cyl(Vector3(q.x, q.y, c1 - 0.48), Vector3(q.x, q.y, c1 - 0.485), 0.078, 18)
		h.raw(Color(0.62, 0.47, 0.20), 0.3, 0.9)
	pipe(h, [Vector3(-0.60, 2.95, c1 - 0.45), Vector3(-0.68, 2.40, c1 - 0.48), Vector3(-0.62, 1.60, c1 - 0.46)], 0.022, 7)
	pipe(h, [Vector3(0.60, 2.95, c1 - 0.45), Vector3(0.70, 2.30, c1 - 0.48), Vector3(0.62, 1.60, c1 - 0.46)], 0.022, 7)
	h.raw(Color(0.45, 0.45, 0.44), 0.35, 0.8)
	h.cyl(Vector3(0.0, 2.55, c1 - 0.42), Vector3(0.0, 2.55, c1 - 0.55), 0.03, 8)
	h.cyl(Vector3(0.02, 2.55, c1 - 0.54), Vector3(0.40, 2.62, c1 - 0.56), 0.020, 8)          # the regulator
	# the tender: water below, coal on top
	_plated(h, PackedVector2Array([Vector2(-1.38, 1.08), Vector2(1.38, 1.08), Vector2(1.42, 1.16), Vector2(1.42, 2.70), Vector2(-1.42, 2.70), Vector2(-1.42, 1.16)]), -l + 0.12, c0 - 0.42, col.lerp(Color(0.20, 0.20, 0.19), 0.3), 1.6)
	var g := RandomNumberGenerator.new()
	g.seed = 1921
	for i in 150:
		var p := Vector3(g.randf_range(-1.15, 1.15), 0, g.randf_range(-l + 0.45, c0 - 0.75))
		p.y = 2.66 + 0.42 * (1.0 - pow(absf(p.x) / 1.3, 2.0)) * (0.6 + 0.4 * sin(p.z * 1.3)) * g.randf_range(0.5, 1.0)
		h.raw(Color(0.028, 0.028, 0.031).lightened(g.randf() * 0.05), 0.35, 0.1)
		h.push_at(p, Basis(Vector3(g.randf() - 0.5, g.randf(), g.randf() - 0.5).normalized(), g.randf() * 6.0))
		h.bbox(Vector3.ZERO, Vector3(g.randf_range(0.16, 0.34), g.randf_range(0.13, 0.26), g.randf_range(0.16, 0.34)), 0.05)
		h.pop()
	_bogie(h, -l + 1.85)
	K.mesh_node(root, "Hull", h.commit("bruno_loco"))
	for i in 3:                                                 # the big wheels turn, and the rod goes round with them
		var w := MB.new()
		w.dirt = 0.5
		_axle(w, 0.0, 0.62, Color(0.38, 0.08, 0.06), 12)
		K.mesh_node(root, "Wheel%d" % i, w.commit("bruno_wheel"), Vector3(0, 0.62, -0.10 + i * 1.42))
	var r := MB.new()
	r.dirt = 0.15
	r.raw(Color(0.50, 0.50, 0.49), 0.3, 0.9)
	for s: float in [-1.0, 1.0]:
		r.bbox(Vector3(1.06 * s, 0, 1.32), Vector3(0.05, 0.10, 3.10), 0.01)
		for i in 3:
			r.cyl(Vector3(0.96 * s, 0, -0.10 + i * 1.42), Vector3(1.10 * s, 0, -0.10 + i * 1.42), 0.075, 12)
	K.mesh_node(root, "Rod", r.commit("bruno_rod"), Vector3(0, 0.62, 0))
	var f := MB.new()                                           # the fire's own door
	f.raw(Color(0.05, 0.045, 0.04), 0.7, 0.4)
	f.cyl(Vector3(-0.27, 0, 0.0), Vector3(-0.27, 0, -0.05), 0.27, 22)
	f.raw(Color(0.40, 0.40, 0.39), 0.4, 0.8)
	f.cyl(Vector3(-0.46, 0.0, -0.05), Vector3(-0.46, 0.0, -0.13), 0.02, 7)
	K.mesh_node(root, "FireDoor", f.commit("bruno_firedoor"), Vector3(0.27, 1.92, c1 - 0.43))
	return root


## Two spoked wheels on their axle
static func _axle(h: MB, z: float, r: float, col: Color, spokes := 9) -> void:
	h.raw(Color(0.12, 0.11, 0.11), 0.5, 0.6)
	var y := 0.0 if z == 0.0 else r
	h.cyl(Vector3(-0.85, y, z), Vector3(0.85, y, z), 0.07, 10)
	for s: float in [-1.0, 1.0]:
		h.raw(Color(0.42, 0.40, 0.38), 0.35, 0.85)
		h.lathe_on(Vector3(0.70 * s, y, z), Vector3(s, 0, 0), PackedVector2Array([Vector2(r - 0.07, 0.0), Vector2(r + 0.035, 0.0), Vector2(r + 0.035, 0.03), Vector2(r, 0.035), Vector2(r - 0.004, 0.14), Vector2(r - 0.07, 0.14), Vector2(r - 0.07, 0.0)]), 30, true, 40.0)
		h.raw(col, 0.5, 0.2)
		h.lathe_on(Vector3(0.71 * s, y, z), Vector3(s, 0, 0), PackedVector2Array([Vector2(r - 0.13, 0.02), Vector2(r - 0.07, 0.02), Vector2(r - 0.07, 0.12), Vector2(r - 0.13, 0.12), Vector2(r - 0.13, 0.02)]), 30, true, 40.0)
		h.cyl(Vector3(0.70 * s, y, z), Vector3(0.87 * s, y, z), 0.13, 14)
		for i in spokes:
			var a := TAU * i / spokes
			var d := Vector3(0, cos(a), sin(a))
			h.cyl(Vector3(0.77 * s, y, z) + d * 0.10, Vector3(0.77 * s, y, z) + d * (r - 0.10), 0.030, 6, false, 0.022)
		h.stack_x(PackedVector2Array([Vector2(z - r * 0.60, y - r * 0.30), Vector2(z - r * 0.30, y - r * 0.72), Vector2(z + r * 0.30, y - r * 0.72), Vector2(z + r * 0.60, y - r * 0.30)]), [[0.75 * s, 0.0], [0.83 * s, 0.0]])
