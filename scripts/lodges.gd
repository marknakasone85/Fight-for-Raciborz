extends Node3D
## Houses of our own that you can walk into, in every age and on every map (asked: an armoury like a shop front at the start of a phase, a pub, more places to go into). `town.lodges`, made by level.gd
## before the paths, from data/lodges.gd: level -> [[what, x, z, which way its door faces, first stage, last stage], ...] (found by tests/lodges.gd --bake: flat, empty, nobody's way through).
##   "arms": the armoury: real weapons on the racks with their prices, a counter      "inn": tables, a fire you can sit at (F: rest, once in a stage), a notice board (F: a true thing about that year, and where to search)
## Everything is measured from the middle of the floor: x to the right as you come out, z out of the door, y up.
const Soft := preload("res://scripts/soft.gd")
const Built := preload("res://scripts/landmarks.gd")
const Folk := preload("res://scripts/folk.gd")
const Arms := preload("res://scripts/arms.gd")
const Words := preload("res://scripts/data/words.gd")
const At := preload("res://scripts/data/lodges.gd")
const SIZE := {"arms": Vector3(7.4, 3.0, 5.8), "inn": Vector3(9.4, 3.1, 7.4)}
const RAMP := 2.0
const DOOR := 1.3                      # half as wide as the doorway: always open, wide enough for two
## How they built: [wall, frame, roof, floor, logs?]
const LOOKS := {
	"logs": [Color(0.44, 0.31, 0.19), Color(0.32, 0.21, 0.12), Color(0.46, 0.39, 0.25), Color(0.40, 0.27, 0.16), true],
	"frame": [Color(0.86, 0.80, 0.68), Color(0.28, 0.18, 0.11), Color(0.52, 0.22, 0.14), Color(0.40, 0.27, 0.16), false],
	"brick": [Color(0.55, 0.27, 0.20), Color(0.72, 0.66, 0.56), Color(0.34, 0.20, 0.17), Color(0.36, 0.25, 0.16), false],
	"island": [Color(0.36, 0.60, 0.66), Color(0.90, 0.88, 0.80), Color(0.56, 0.47, 0.28), Color(0.50, 0.38, 0.24), false],
	"army": [Color(0.30, 0.34, 0.24), Color(0.20, 0.23, 0.17), Color(0.24, 0.27, 0.20), Color(0.30, 0.29, 0.26), false]}
const LOOK := {"1241": "logs", "1648": "logs", "maze": "logs", "1943": "logs", "beasts": "logs", "dragon": "logs", "1683": "frame", "1794": "frame", "haiti": "island", "1920": "brick", "1921": "brick", "1945": "brick",
	"1981": "brick", "1983": "brick", "brewery": "brick", "grom": "army", "hunt": "army", "fall": "army", "allotment": "army", "pocket": "army"}
const OAK := Color(0.34, 0.22, 0.13)
const IRON := Color(0.16, 0.17, 0.18)

var town: Node3D
var level: Node
var houses: Array = []                 # {what, o, x, z, size, from, to, id}
var st := SurfaceTool.new()
var _h := {}
var _body: StaticBody3D


func build(lv: Node) -> void:
	level = lv
	town = lv.town
	var i := 0
	for q: Array in At.OF.get(lv.NAME, []):
		_house(q, i)
		i += 1


## The squares its walls and floor take, for the paths: people the computer moves go round it
func blocks() -> Array:
	var out: Array = []
	for h: Dictionary in houses:
		var s: Vector3 = h["size"]
		var nx := int(ceilf(s.x / 1.1))
		var nz := int(ceilf(s.z / 1.1))
		for i in nx + 1:
			for j in nz + 1:
				var p: Vector3 = h["o"] + h["x"] * (s.x * (float(i) / nx - 0.5)) + h["z"] * (s.z * (float(j) / nz - 0.5))
				out.append([p.x, p.z, 0.75])
	return out


func _local(h: Dictionary, p: Vector3) -> Vector2:
	var d: Vector3 = p - h["o"]
	return Vector2(d.dot(h["x"]), d.dot(h["z"]))


## Its floor and the ramp at its door, or -99
func floor_in(x: float, z: float) -> float:
	for h: Dictionary in houses:
		var q := _local(h, Vector3(x, 0, z))
		var s: Vector3 = h["size"]
		if absf(q.x) < s.x * 0.5 and absf(q.y) < s.z * 0.5:
			return h["o"].y
		if absf(q.x) < DOOR + 0.35 and q.y >= s.z * 0.5 and q.y < s.z * 0.5 + RAMP:
			return lerpf(h["o"].y, h["foot"], (q.y - s.z * 0.5) / RAMP)
	return -99.0


## Which house you're in, or -1
func inside(p: Vector3) -> int:
	for i in houses.size():
		var h: Dictionary = houses[i]
		var q := _local(h, p)
		if absf(q.x) < h["size"].x * 0.5 and absf(q.y) < h["size"].z * 0.5 and p.y > h["o"].y - 0.6 and p.y < h["o"].y + 3.2:
			return i
	return -1


func covers(x: float, z: float) -> bool:       # (no grass through the floor)
	for h: Dictionary in houses:
		var q := _local(h, Vector3(x, 0, z))
		if absf(q.x) < h["size"].x * 0.5 + 0.3 and q.y > -h["size"].z * 0.5 - 0.3 and q.y < h["size"].z * 0.5 + RAMP:
			return true
	return false


# ------------------------------------------------------------------ building
func P(x: float, y: float, z: float) -> Vector3:
	return _h["o"] + _h["x"] * x + _h["z"] * z + Vector3.UP * y


func box(x: float, y: float, z: float, wide: float, tall: float, deep: float, c: Color, solid := false) -> void:
	st.set_color(c)
	var a: Vector3 = _h["x"] * wide * 0.5
	var b: Vector3 = _h["z"] * deep * 0.5
	var u := Vector3.UP * tall
	var o := P(x, y, z)
	var soft := Soft.box(o, a, b, u)
	for p in soft:
		st.add_vertex(p)
	var q := [o - a + b, o + a + b, o + a - b, o - a - b]
	if soft.is_empty():
		_quad(q[0] + u, q[1] + u, q[2] + u, q[3] + u)
		_quad(q[3], q[2], q[1], q[0])
		for i in 4:
			_quad(q[i], q[(i + 1) % 4], q[(i + 1) % 4] + u, q[i] + u)
	if solid:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(wide, tall, deep)
		cs.shape = sh
		cs.transform = Transform3D(Basis(_h["x"], Vector3.UP, _h["z"]), o + u * 0.5)
		_body.add_child(cs)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p: Vector3 in [a, c, b, a, d, c]:
		st.add_vertex(p)


func bar(a: Vector3, b: Vector3, r: float, c: Color) -> void:
	st.set_color(c)
	town._bar(st, a, b, r)


func label(text: String, p: Vector3, px: float, c: Color, back := false) -> void:
	var l := Label3D.new()
	l.text = Words.of(text)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = c
	l.outline_size = 8
	l.outline_modulate = Color(0.05, 0.04, 0.03, 0.8)
	l.shaded = false
	l.position = p
	var z: Vector3 = _h["z"] * (-1.0 if back else 1.0)
	l.rotation.y = atan2(z.x, z.z)
	l.visibility_range_end = 70.0
	add_child(l)


func lamp(x: float, y: float, z: float, far: float, much: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.80, 0.52)
	l.omni_range = far
	l.light_energy = much
	l.position = P(x, y, z)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 50.0
	l.distance_fade_length = 15.0
	add_child(l)


func person(kind: String, x: float, z: float, turn: float) -> Node3D:
	var f := Folk.new()
	f.setup(kind, 3 + absi(hash([_h["id"], x, z])) % 90)
	f.hold("")
	add_child(f)
	f.position = P(x, 0.02, z)
	f.rotation.y = atan2(-_h["z"].x, -_h["z"].z) + turn          # (0: looks out of the door)
	return f


func _house(q: Array, i: int) -> void:
	var s: Vector3 = SIZE[q[0]]
	var turn: float = q[3]
	var z := Vector3(sin(turn), 0, cos(turn))
	var x := Vector3.UP.cross(z)
	var top := -99.0
	for a in 9:                               # it stands on the highest bit of ground under it
		for b in 8:
			var p: Vector3 = Vector3(q[1], 0, q[2]) + x * (s.x * (a / 8.0 - 0.5)) + z * (s.z * (b / 7.0 - 0.5))
			top = maxf(top, town.height(p.x, p.z))
	var d: Vector3 = Vector3(q[1], 0, q[2]) + z * (s.z * 0.5 + RAMP)
	_h = {"what": q[0], "o": Vector3(q[1], top + 0.05, q[2]), "x": x, "z": z, "size": s, "from": q[4], "to": q[5], "id": i, "foot": town.height(d.x, d.z) + 0.02}
	houses.append(_h)
	_body = StaticBody3D.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	_shell(LOOKS[LOOK.get(level.NAME, "brick")])
	if q[0] == "arms":
		_armoury()
	else:
		_inn()
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, Built.built())
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	st = SurfaceTool.new()
	add_child(_body)


func _shell(k: Array) -> void:
	var s: Vector3 = _h["size"]
	var hw := s.x * 0.5
	var hd := s.z * 0.5
	var t := 0.18
	var low: float = -1.6
	box(0, low, 0, s.x + 0.1, -low, s.z + 0.1, Color(0.46, 0.44, 0.40), true)                          # what it stands on, and the floor
	for i in int(s.z / 0.3):
		box(0, 0.0, -hd + 0.15 + i * 0.3, s.x - 0.1, 0.012, 0.29, (k[3] as Color).darkened(0.05 * float(absi(hash(i)) % 4)))
	var drop: float = _h["o"].y - _h["foot"]                                                            # the ramp
	for i in 8:
		box(0, -drop * (i + 1) / 8.0 - 0.10, hd + RAMP * (i + 0.5) / 8.0, DOOR * 2.0 + 0.5, 0.12, RAMP / 8.0 + 0.02, OAK.darkened(0.06 * (i % 2)))
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(DOOR * 2.0 + 0.7, 0.2, Vector2(RAMP, drop).length() + 0.1)
	cs.shape = sh
	var tilt := atan2(drop, RAMP)
	var b := Basis(_h["x"], Vector3.UP, _h["z"]).rotated(_h["x"], tilt)
	cs.transform = Transform3D(b, P(0, -drop * 0.5, hd + RAMP * 0.5) - b.y * 0.1)
	_body.add_child(cs)
	var wall := func(x: float, z: float, wide: float, deep: float, y0: float, y1: float, solid: bool) -> void:
		if k[4]:                              # logs, one on another
			var n := int(roundf((y1 - y0) / 0.24))
			for j in n:
				box(x, y0 + j * (y1 - y0) / n, z, wide + (0.0 if wide < deep else 0.16), (y1 - y0) / n - 0.012, deep + (0.16 if wide < deep else 0.0), (k[0] as Color).darkened(0.05 * float(absi(hash([x, z, j])) % 4)))
			if solid:
				var c2 := CollisionShape3D.new()
				var s2 := BoxShape3D.new()
				s2.size = Vector3(wide, y1 - y0, deep)
				c2.shape = s2
				c2.transform = Transform3D(Basis(_h["x"], Vector3.UP, _h["z"]), P(x, (y0 + y1) * 0.5, z))
				_body.add_child(c2)
		else:
			box(x, y0, z, wide, y1 - y0, deep, k[0], solid)
	wall.call(0.0, -hd + t * 0.5, s.x, t, 0.0, s.y, true)
	for e: float in [-1.0, 1.0]:
		wall.call(e * (hw - t * 0.5), 0.0, t, s.z - t * 2.0, 0.0, s.y, true)
		var mid := e * (DOOR + hw) * 0.5                                                                # the front: a low wall and a big window each side of the way in
		var span := hw - DOOR
		wall.call(mid, hd - t * 0.5, span, t, 0.0, 0.85, true)
		wall.call(mid, hd - t * 0.5, span, t, 2.35, s.y, false)
		box(mid, 0.85, hd - t * 0.5, span + 0.08, 0.07, t + 0.16, k[1])
		for w in 4:
			box(e * (DOOR + 0.05 + (span - 0.1) * w / 3.0), 0.85, hd - t * 0.5, 0.09, 1.5, t + 0.02, k[1])
		var glass := CollisionShape3D.new()                                                             # (a window you can see through, not climb through)
		var gs := BoxShape3D.new()
		gs.size = Vector3(span, 1.6, 0.06)
		glass.shape = gs
		glass.transform = Transform3D(Basis(_h["x"], Vector3.UP, _h["z"]), P(mid, 1.6, hd - t * 0.5))
		_body.add_child(glass)
		box(e * (DOOR + 0.06), 0.0, hd - t * 0.5, 0.14, 2.45, t + 0.08, k[1])
		box(e * (DOOR + 0.62), 0.05, hd + 0.05, 1.1, 2.2, 0.06, OAK.darkened(0.1))                       # the door's two leaves, folded back against the front
		if not k[4]:                          # a timber frame, or corner stones
			for z: float in [-hd, hd]:
				box(e * hw, 0.0, z, 0.24, s.y, 0.24, k[1])
	box(0, 2.45, hd - t * 0.5, DOOR * 2.0 + 0.3, s.y - 2.45, t, k[0])
	box(0, 2.40, hd - t * 0.5, DOOR * 2.0 + 0.3, 0.12, t + 0.10, k[1])
	# the roof: two slopes, the ridge along the front, and boards under it
	var up := 1.9
	var over := 0.55
	for e: float in [-1.0, 1.0]:
		var n := 9
		for i in n:
			var a := float(i) / n
			var c := float(i + 1) / n
			st.set_color((k[2] as Color).darkened(0.05 * float(i % 3)))
			var p0 := P(-hw - over, s.y + up * (1.0 - a) - 0.12, e * (hd + over) * a)
			var p1 := P(hw + over, s.y + up * (1.0 - a) - 0.12, e * (hd + over) * a)
			var p2 := P(hw + over, s.y + up * (1.0 - c) - 0.20, e * (hd + over) * c)
			var p3 := P(-hw - over, s.y + up * (1.0 - c) - 0.20, e * (hd + over) * c)
			if e > 0.0:
				_quad(p3, p2, p1, p0)
				_quad(p0 - Vector3.UP * 0.1, p1 - Vector3.UP * 0.1, p2 - Vector3.UP * 0.1, p3 - Vector3.UP * 0.1)
			else:
				_quad(p0, p1, p2, p3)
				_quad(p3 - Vector3.UP * 0.1, p2 - Vector3.UP * 0.1, p1 - Vector3.UP * 0.1, p0 - Vector3.UP * 0.1)
	for e: float in [-1.0, 1.0]:              # the gables
		for j in 7:
			var y := s.y + j * up / 7.0
			box(e * (hw - t * 0.5), y, 0, t, up / 7.0 + 0.01, (s.z + 0.2) * (1.0 - (j + 0.5) / 7.0), (k[0] as Color).darkened(0.04 * (j % 2)))
	box(0, s.y - 0.04, 0, s.x - 0.1, 0.05, s.z - 0.1, OAK.lightened(0.04))                                # the ceiling and its beams
	for i in 4:
		box(-hw + s.x * (i + 0.5) / 4.0, s.y - 0.20, 0, 0.16, 0.18, s.z - 0.2, OAK)
	box(0, s.y - 0.12, hd + 0.62, 4.6, 0.86, 0.09, Color(0.12, 0.09, 0.07))                               # its name: a board along the edge of the roof, lit from both sides
	box(0, s.y - 0.17, hd + 0.62, 4.75, 0.06, 0.13, k[1])
	box(0, s.y + 0.73, hd + 0.62, 4.75, 0.06, 0.13, k[1])
	label({"arms": "ARMOURY", "inn": "INN" if level.NAME != "grom" else "MESS"}[_h["what"]], P(0, s.y + 0.31, hd + 0.68), 0.0092, Color(1.0, 0.86, 0.46))
	if not k[4]:                              # plaster inside: only logs look the same from both sides
		var pl := Color(0.84, 0.78, 0.66) if _h["what"] == "inn" else Color(0.70, 0.68, 0.60)
		box(0, 0.0, -hd + t + 0.01, s.x - t * 2.0, s.y, 0.02, pl)
		for e: float in [-1.0, 1.0]:
			box(e * (hw - t - 0.01), 0.0, 0, 0.02, s.y, s.z - t * 2.0, pl)
			box(e * (DOOR + hw) * 0.5, 0.0, hd - t - 0.01, hw - DOOR - t, 0.85, 0.02, pl)
			box(e * (DOOR + hw) * 0.5, 2.42, hd - t - 0.01, hw - DOOR - t, s.y - 2.42, 0.02, pl)
			box(e * (hw - t - 0.03), 0.0, 0, 0.03, 0.95, s.z - t * 2.0, OAK.lightened(0.02))
		box(0, 0.0, -hd + t + 0.03, s.x - t * 2.0, 0.95, 0.03, OAK.lightened(0.02))
	for e: float in [-1.0, 1.0]:
		bar(P(e * 1.9, 2.35, hd), P(e * 1.9, 2.35, hd + 0.4), 0.02, IRON)
		box(e * 1.9, 2.02, hd + 0.4, 0.16, 0.24, 0.16, Color(1.0, 0.84, 0.48))
	lamp(0, 2.2, hd + 1.0, 9.0, 1.2)
	lamp(0, 2.35, -0.4, 8.5, 1.5)


## One weapon or piece of armour on the wall with its price under it
func _show(id: String, x: float, y: float, z: float, big := 1.0) -> void:
	var i: int = level._index(id)
	if i < 0:
		return
	var mesh: Mesh = Arms.welded(id)
	var b := mesh.get_aabb()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var long := maxf(b.size.x, maxf(b.size.y, b.size.z))
	var k := clampf(1.75 / maxf(long, 0.1), 0.6, 1.9) * big                                                    # (a lance is longer than the wall)
	var flat := Basis(_h["z"], Vector3.UP, -_h["x"]) if b.size.z >= b.size.y else Basis(_h["z"], _h["x"], -Vector3.UP).orthonormalized()          # its length along the wall
	mi.transform = Transform3D(flat.scaled(Vector3.ONE * k), P(x, y, z) - flat * (b.get_center() * k))
	mi.visibility_range_end = 40.0
	add_child(mi)
	label("%d zł" % int(level.GOODS[id][1]) if level.GOODS.has(id) else "", P(x, y - 0.33, z + 0.06), 0.0034, Color(0.30, 0.10, 0.04))


func _armoury() -> void:
	var s: Vector3 = _h["size"]
	var hw := s.x * 0.5
	var hd := s.z * 0.5
	var goods: Array = level.armoury_goods()
	var arms: Array = goods.filter(func(g: String) -> bool: return level._index(g) >= 0)
	box(0.6, 0.0, -0.55, s.x - 2.6, 0.95, 0.62, OAK, true)                                               # the counter, a way round it on the left
	box(0.6, 0.95, -0.55, s.x - 2.45, 0.06, 0.74, OAK.lightened(0.14))
	box(0, 0.98, -hd + 0.22, s.x - 0.6, 1.86, 0.04, Color(0.74, 0.66, 0.50))                             # the racks along the back: pale boards, so that what hangs on them is easy to see, and a light over them
	for x: float in [-1.0, -0.34, 0.34, 1.0]:
		box(x * (hw - 0.35), 0.94, -hd + 0.26, 0.07, 1.92, 0.07, OAK)
	box(0, 0.60, -hd + 0.32, s.x - 0.6, 0.04, 0.26, OAK.lightened(0.08))
	lamp(-1.7, 2.55, -hd + 1.15, 3.6, 1.5)
	lamp(1.7, 2.55, -hd + 1.15, 3.6, 1.5)
	for i in arms.size():
		_show(arms[i], (float(i % 3) - 1.0) * (hw - 0.35) * 0.67, (2.45 if i < 3 else 1.68) if arms.size() > 3 else 2.05, -hd + 0.34)
	for i in 8:                                                                                         # helmets, belts, boxes on the shelves
		var x := -hw + 0.7 + i * (s.x - 1.4) / 7.0
		if i % 3 == 0:
			box(x, 0.64, -hd + 0.32, 0.42, 0.24, 0.20, Color(0.30, 0.33, 0.20).darkened(0.05 * (i % 2)))
		else:
			_round(x, 0.64, -hd + 0.32, 0.12, 0.16, IRON.lightened(0.12))
	for e: float in [-1.0, 1.0]:                                                                         # crates and barrels by the windows
		_round(e * (hw - 0.62), 0.0, hd - 0.75, 0.30, 0.85, OAK.lightened(0.05), true)
		if e < 0.0 and level.NAME == "1921":                                                             # (no inn anywhere in this story: the notice board hangs here)
			box(-hw + 0.22, 1.05, hd - 2.0, 0.05, 1.05, 1.3, OAK.lightened(0.22))
			for i in 6:
				box(-hw + 0.255, 1.15 + 0.46 * float(i / 3), hd - 2.42 + 0.42 * float(i % 3), 0.012, 0.36, 0.28, Color(0.93, 0.90, 0.80).darkened(0.06 * float(i % 3)))
			_h["board"] = P(-hw + 0.95, 0, hd - 2.0)
			continue
		box(e * (hw - 0.60), 0.0, hd - 1.75, 0.75, 0.55, 0.6, OAK.lightened(0.10), true)
		for i in 5:                                                                                      # spears, staves, rifles stood in the barrel
			bar(P(e * (hw - 0.62) + 0.08 * (i - 2), 0.5, hd - 0.75), P(e * (hw - 0.62) + 0.16 * (i - 2), 2.0 + 0.1 * (i % 3), hd - 0.70 + 0.05 * (i % 2)), 0.018, OAK.lightened(0.2))
	_round(1.6, 1.01, -0.5, 0.05, 0.10, Color(1.0, 0.84, 0.42))                                          # a scale's weights, a ledger, a lamp
	box(0.2, 1.01, -0.5, 0.42, 0.05, 0.30, Color(0.90, 0.86, 0.74))


func _round(x: float, y: float, z: float, r: float, h: float, c: Color, solid := false) -> void:
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		st.set_color(c.darkened(0.06 * float(i % 2)))
		_quad(P(x + cos(b) * r, y, z + sin(b) * r), P(x + cos(a) * r, y, z + sin(a) * r), P(x + cos(a) * r, y + h, z + sin(a) * r), P(x + cos(b) * r, y + h, z + sin(b) * r))
		for p: Vector3 in [P(x, y + h, z), P(x + cos(a) * r, y + h, z + sin(a) * r), P(x + cos(b) * r, y + h, z + sin(b) * r)]:
			st.add_vertex(p)
	if solid:
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		cs.shape = sh
		cs.position = P(x, y + h * 0.5, z)
		_body.add_child(cs)


func _inn() -> void:
	var s: Vector3 = _h["size"]
	var hw := s.x * 0.5
	var hd := s.z * 0.5
	box(-1.4, 0.0, -hd + 1.55, 4.4, 1.05, 0.55, OAK, true)                                               # the bar, casks behind it
	box(-1.4, 1.05, -hd + 1.55, 4.6, 0.06, 0.70, OAK.lightened(0.15))
	for i in 4:
		_round(-3.2 + i * 1.1, 1.02, -hd + 0.42, 0.24, 0.55, OAK.lightened(0.10))
	box(-1.5, 0.92, -hd + 0.42, 4.6, 0.09, 0.55, OAK)
	for y: float in [1.75, 2.15]:
		box(-1.5, y, -hd + 0.30, 4.4, 0.04, 0.24, OAK.lightened(0.1))
		for i in 15:
			_round(-3.5 + i * 0.29, y + 0.04, -hd + 0.30, 0.045, 0.14 + 0.03 * (i % 3), [Color(0.72, 0.66, 0.54), Color(0.40, 0.24, 0.14), Color(0.62, 0.30, 0.16)][i % 3])
	for i in 3:
		_round(-2.6 + i * 1.2, 1.11, -hd + 1.55, 0.055, 0.13, Color(0.84, 0.70, 0.34))
	# the fire: brick, a hood, logs
	var fx := hw - 0.65
	box(fx + 0.30, 0.0, -hd + 1.6, 0.5, 2.9, 1.9, Color(0.50, 0.27, 0.20), true)
	box(fx - 0.12, 0.0, -hd + 1.6, 0.55, 0.22, 1.7, Color(0.44, 0.42, 0.39))
	box(fx, 1.45, -hd + 1.6, 0.75, 0.22, 1.9, Color(0.42, 0.22, 0.16))
	for i in 4:
		bar(P(fx - 0.10, 0.30 + 0.05 * (i % 2), -hd + 1.25 + 0.2 * i), P(fx + 0.02, 0.34, -hd + 1.45 + 0.18 * i), 0.055, Color(0.10, 0.07, 0.05))
	if town.era and town.era.has_method("_puff"):
		var a: Node3D = preload("res://scripts/spotart.gd").new()
		a.town = town
		var n := Node3D.new()
		add_child(n)
		a.flames(n, P(fx - 0.10, 0.42, -hd + 1.6), 0.5)
		a.free()
		Sfx.burn(n, "fire", 12.0, -12.0)
	_h["fire"] = P(fx - 1.2, 0, -hd + 1.7)
	# tables, benches, people
	var today: bool = LOOK.get(level.NAME, "") in ["army"] or level.NAME in ["1981", "1983", "beasts", "dragon"]
	var who := ["hman", "hwoman"] if level.NAME == "haiti" else (["today", "today_w"] if today else ["man", "woman"])
	var k := 0
	for q: Vector2 in [Vector2(-3.1, 0.9), Vector2(-3.1, -0.9), Vector2(2.9, 1.3)]:
		box(q.x, 0.72, q.y, 1.7, 0.06, 0.75, OAK.lightened(0.16), true)
		for e: float in [-0.7, 0.7]:
			box(q.x + e, 0.0, q.y, 0.10, 0.72, 0.55, OAK)
		for e: float in [-0.68, 0.68]:
			box(q.x, 0.42, q.y + e, 1.6, 0.05, 0.26, OAK.lightened(0.05))
			for f: float in [-0.6, 0.6]:
				box(q.x + f, 0.0, q.y + e, 0.08, 0.42, 0.22, OAK)
		_round(q.x + 0.4, 0.78, q.y, 0.055, 0.14, Color(0.84, 0.70, 0.34))
		_round(q.x - 0.35, 0.78, q.y + 0.1, 0.13, 0.03, Color(0.90, 0.88, 0.82))
		if k < 2 and level.NAME != "1943":
			var f := person(who[k % 2], q.x - 0.3, q.y - 0.70, 0.0)
			f.sit_at(0.47)
			f.snack()
			person(who[(k + 1) % 2], q.x + 0.35, q.y + 0.70, PI).sit_at(0.47)
		k += 1
	# the notice board, by the way in
	box(hw - 0.22, 1.05, hd - 1.55, 0.05, 1.05, 1.5, OAK.lightened(0.22))
	for i in 6:
		box(hw - 0.255, 1.15 + 0.46 * float(i / 3), hd - 2.05 + 0.48 * float(i % 3), 0.012, 0.36, 0.30, Color(0.93, 0.90, 0.80).darkened(0.06 * float(i % 3)))
	_h["board"] = P(hw - 1.0, 0, hd - 1.55)


# ------------------------------------------------------------------ what F does in here: [what, words] or []
func offer(p: Vector3) -> Array:
	var i := inside(p)
	if i < 0 or not houses[i].has("board"):
		return []
	var h: Dictionary = houses[i]
	if p.distance_to(h["board"]) < (1.7 if h["what"] == "inn" else 1.1):
		return ["board", "F   Read the notice board"]
	if h.has("fire") and p.distance_to(h["fire"]) < 1.8 and level.hp < level.full - 1.0:
		return ["rest", "F   Warm yourself by the fire"]
	return []
