extends Node3D
## The buildings you can go into (asked): St James's on the Rynek and the Church of the Assumption, in every age they stand in, and the shops round the Rynek (SHOPS).
## /root/Town/Rooms. The map's houses are empty shells: cut() makes a doorway in the wall (town.gd _houses), and this builds what's behind it.
##   inside(p) -> "church_james", "church_farny", "shop_..." or ""
## A room has its own directions: u goes in from the door, v to the right of it as you go in, y up from its floor.

const Soft := preload("res://scripts/soft.gd")
const Folk := preload("res://scripts/folk.gd")
const Words := preload("res://scripts/data/words.gd")
const Chapel := preload("res://scripts/chapel.gd")          # the castle's chapel of St Thomas
const PASSAGE := 0.6                                       # (how far in its doorway goes)
## o: the middle of the front wall inside, x: straight in. nave: [how long, left, right, how high]; choir: [from, to, left, right, how high]; door: [where in the outer wall, wide, high]
const CHURCHES := {
	"church_james": {"name": "St James's church", "o": Vector2(34.75, -37.55), "x": Vector2(0.991, 0.134), "nave": [30.6, -7.6, 7.3, 14.6], "choir": [35.0, 58.0, -4.3, 5.7, 15.5],
		"door": [Vector2(32.55, -37.7), 2.3, 3.7], "porch": [-2.25, -2.0, 2.1], "pillars": false, "wall": Color(0.86, 0.81, 0.71), "rib": Color(0.60, 0.36, 0.27), "bays": 5},
	"church_farny": {"name": "The Church of the Assumption", "o": Vector2(28.35, 104.15), "x": Vector2(0.981, 0.196), "nave": [39.6, -9.3, 7.5, 14.8], "choir": [41.2, 62.2, -5.6, 3.3, 11.0],
		"door": [Vector2(27.93, 104.1), 2.3, 3.7], "porch": [-0.5, -1.4, 1.4], "pillars": true, "wall": Color(0.90, 0.87, 0.80), "rib": Color(0.66, 0.44, 0.33), "bays": 6},
}
## wall: the house's front from end to end; arches: the first of its two; door: 0 the first of them, 1 the second
const SHOPS := {
	"bakery": {"name": "The bakery", "sign": "PIEKARNIA", "wall": [Vector2(-33.96, 11.15), Vector2(-28.68, -7.28)], "arches": 0, "door": 0, "tiles": true, "wall_col": Color(0.90, 0.80, 0.62), "wood": Color(0.46, 0.27, 0.13), "awning": Color(0.72, 0.36, 0.14),
		"goods": ["bread", "tea"], "price": 1, "say": "Still warm. The kołocz is from my grandmother's recipe, and no, you can't have it.", "treat": "Kołocz śląski, still warm: Silesian cake with poppy seed, sweet cheese and crumble on top."},
	"milkbar": {"name": "The milk bar", "sign": "BAR MLECZNY", "wall": [Vector2(-33.96, 11.15), Vector2(-28.68, -7.28)], "arches": 3, "door": 0, "tiles": true, "wall_col": Color(0.70, 0.84, 0.80), "wood": Color(0.80, 0.78, 0.72), "awning": Color(0.20, 0.52, 0.50),
		"goods": ["pierogi", "soup", "bigos", "tea", "bread"], "price": 2, "say": "Tray, cutlery, ticket. Pierogi are at the end. Next!", "treat": "Pierogi ruskie: potato and white cheese, with fried onion. Nobody has ever left any."},
	"pharmacy": {"name": "The pharmacy", "sign": "APTEKA", "wall": [Vector2(-27.02, -14.06), Vector2(-22.07, -31.47)], "arches": 0, "door": 1, "tiles": true, "wall_col": Color(0.88, 0.92, 0.88), "wood": Color(0.24, 0.40, 0.30), "awning": Color(0.16, 0.50, 0.30),
		"goods": ["aid"], "price": 1, "say": "Where does it hurt? Everywhere. I see. Sit down.", "treat": "Raspberry syrup and lime-flower tea. The chemist says it cures everything."},
	"deli": {"name": "The delicatessen", "sign": "DELIKATESY", "wall": [Vector2(-27.02, -14.06), Vector2(-22.07, -31.47)], "arches": 2, "door": 1, "tiles": false, "wall_col": Color(0.86, 0.80, 0.70), "wood": Color(0.34, 0.20, 0.11), "awning": Color(0.62, 0.12, 0.12),
		"goods": ["kabanosy", "bread", "bigos", "tea"], "price": 2, "say": "Kabanosy, kiełbasa, gherkins from the barrel. Try before you buy. Everybody does.", "treat": "Kabanosy: thin, dry, smoked, and gone before you're out of the door."},
	"books": {"name": "The bookshop", "sign": "KSIĘGARNIA", "wall": [Vector2(-37.54, 23.35), Vector2(-33.96, 11.15)], "arches": 0, "door": 1, "tiles": false, "wall_col": Color(0.78, 0.72, 0.60), "wood": Color(0.28, 0.16, 0.09), "awning": Color(0.14, 0.24, 0.42),
		"goods": [], "price": 0, "say": "", "treat": ""},
	"army": {"name": "The army surplus shop", "sign": "MILITARIA", "wall": [Vector2(-22.07, -31.47), Vector2(-17.70, -46.85)], "arches": 1, "door": 0, "tiles": false, "wall_col": Color(0.66, 0.66, 0.56), "wood": Color(0.26, 0.24, 0.18), "awning": Color(0.28, 0.32, 0.18),
		"goods": ["hat", "mail", "shield", "garlic", "fence", "pitch"], "price": 1, "say": "Everything in here has been to more places than you have.", "treat": "An army mess tin with a dent in it. The dent has a story. Everybody in here has a story."},
	# (asked: a pub and a restaurant; on the south side of the Rynek. Both made up: neither has the name of a real one)
	"pub": {"name": "The pub", "sign": "PIWIARNIA", "wall": [Vector2(-4.5, 63.5), Vector2(-16.6, 60.4)], "arches": 0, "door": 1, "deep": 10.4, "tiles": false, "wall_col": Color(0.62, 0.52, 0.38), "wood": Color(0.24, 0.13, 0.07), "awning": Color(0.12, 0.26, 0.16),
		"goods": ["beer", "honeybeer", "pierogi", "bigos", "bread"], "price": 3, "say": "First one to talk politics buys a round. So: what's new?", "treat": "A half-litre with a finger of foam, and a plate of bread and dripping with gherkins. That's supper."},
	"restaurant": {"name": "The restaurant", "sign": "RESTAURACJA", "wall": [Vector2(-16.6, 60.4), Vector2(-27.9, 57.3)], "arches": 0, "door": 0, "deep": 10.4, "tiles": false, "wall_col": Color(0.60, 0.20, 0.16), "wood": Color(0.34, 0.19, 0.10), "awning": Color(0.55, 0.10, 0.12),
		"goods": ["pierogi", "soup", "bigos", "tea", "bread", "aid"], "price": 5, "say": "A table by the window? They're all by the window till somebody shoots it out.", "treat": "Silesian roulade with dumplings and red cabbage: Sunday dinner, whatever day it is."},
	# (asked: a house of your own that fills up with every age you finish: _my_house(). The front's real, the rest is yours)
	"home": {"name": "Your house", "sign": "MÓJ DOM", "wall": [Vector2(-39.6, 33.5), Vector2(-37.5, 23.4)], "arches": 0, "door": 1, "deep": 10.4, "tiles": false, "wall_col": Color(0.80, 0.74, 0.60), "wood": Color(0.32, 0.19, 0.11), "awning": Color(0.52, 0.12, 0.14),
		"goods": [], "price": 0, "say": "", "treat": ""},
}
## The castle brewery (asked): in the castle's north wing, where it really is. On record since 1567, rebuilt as a steam brewery after the fire of 1858, its cellars deep in the castle hill. The door and the hall
## behind it are made up; the copper kettles, the open vats and the oak barrels are how it was done there.
const BREWERY := {"name": "The castle brewery", "sign": "BROWAR ZAMKOWY", "a": Vector2(30.9, -450.2), "b": Vector2(53.3, -463.3), "half": 9.0, "deep": 12.7, "high": 6.2,
	"goods": ["beer", "honeybeer", "bread"], "price": 2, "say": "Beer's bread you can drink. My grandfather said that, and he lived to ninety-four.",
	"treat": "A half-litre of honey beer, brewed here in the castle: gold, cold, and a little sweet at the end."}
## What the books in the bookshop say
const FACTS := [
	"Racibórz was the seat of its own dukes from the 1200s. The castle is older than the town's charter.",
	"The chapel of St Thomas in the castle was built around 1290. They call it the pearl of Silesian Gothic.",
	"The poet Joseph von Eichendorff was born in 1788 at Łubowice, a few kilometres down the river.",
	"The column on the Rynek, with Our Lady at the top of it, was carved in the 1720s.",
	"After the war most of the middle of the town was rubble. People came from everywhere to build it again.",
	"The Oder begins to be a river for boats here. For centuries everything heavy came and went by water.",
]
const GOLD := Color(0.86, 0.64, 0.22)
const OAK := Color(0.30, 0.185, 0.105)
const STONE := Color(0.60, 0.57, 0.52)
const GLASS := [Color(0.85, 0.16, 0.12), Color(0.14, 0.26, 0.80), Color(0.95, 0.70, 0.15), Color(0.12, 0.55, 0.28), Color(0.55, 0.20, 0.62), Color(0.35, 0.65, 0.90)]

var town: Node3D
var _st := {}                        # "stone", "gold", "glow", "glass" -> SurfaceTool
var _o := Vector3.ZERO
var _x := Vector3.RIGHT
var _z := Vector3.BACK
var _here := ""
var _doors: Array = []               # [body, left leaf, right leaf, middle, open 0..1]
var _glass_mat := ShaderMaterial.new()
var _dim: Environment
var _lights: Array[Light3D] = []
var _t := 0.0
var _page := -1


# ------------------------------------------------------------------ doorways
## The doorways: [where, along the wall, how wide, how high above the ground]
static func holes(year: int) -> Array:
	var out: Array = []
	for k: String in CHURCHES:
		var c: Dictionary = CHURCHES[k]
		out.append([c["door"][0], Vector2(-c["x"].y, c["x"].x), c["door"][1], c["door"][2]])
	if Chapel.stands(year):
		out.append(Chapel.hole())
	if shops_open(year):
		for k: String in SHOPS:
			var c := shop_plan(k)
			for w: String in ["door", "window"]:
				out.append([c[w], c["al"], 2.5, 3.24])
		var b := brew_plan()
		out.append([b["door"], b["al"], 2.8, 3.4])
	return out


## The brewery's hall: its own directions, like a shop's
static func brew_plan() -> Dictionary:
	var a: Vector2 = BREWERY["a"]
	var b: Vector2 = BREWERY["b"]
	var al := (b - a).normalized()
	return {"o": (a + b) * 0.5, "al": al, "x": Vector2(al.y, -al.x), "door": (a + b) * 0.5}


## For the paths: the hall's floor, open, and what stands on it: [x, z, how wide]
static func brew_opens() -> Array:
	var p := brew_plan()
	var out: Array = []
	for i in 9:
		for j in 11:
			var q: Vector2 = p["o"] + p["x"] * (-1.4 + i * 1.6) + p["al"] * ((j - 5) * 1.5 if i > 1 else 0.0)
			out.append([q.x, q.y, 0.8])
	return out


static func brew_blocks() -> Array:
	var p := brew_plan()
	var out: Array = []
	for q: Array in [[9.4, -4.9, 2.2], [9.4, 4.9, 2.2], [3.0, -6.6, 1.5], [6.0, -7.6, 1.2], [3.4, 4.6, 0.7], [3.4, 6.0, 0.7], [3.4, 7.4, 0.7], [8.0, 8.2, 0.9], [11.0, 8.2, 0.9], [11.6, -8.2, 0.9]]:
		var c: Vector2 = p["o"] + p["x"] * q[0] + p["al"] * q[1]
		out.append([c.x, c.y, q[2]])
	return out


var _brew_y := -99.0
## How high its floor is there, or -99
func floor_in(x: float, z: float) -> float:
	if _brew_y < -90.0:
		return -99.0
	var p := brew_plan()
	var q: Vector2 = Vector2(x, z) - p["o"]
	var u: float = q.dot(p["x"])
	return _brew_y if u > 0.0 and u < float(BREWERY["deep"]) and absf(q.dot(p["al"])) < float(BREWERY["half"]) else -99.0


## A piece of the map's walls (corners, normals, uv, uv2, colours, one after another) with the doorways cut out of it
static func cut(b: PackedByteArray, key: String, doors: Array, town_: Node3D) -> PackedByteArray:
	var bits := key.split("_")
	var near: Array = []
	for d: Array in doors:
		var p: Vector2 = d[0]
		if absf((p.x + 1200.0) / 240.0 - 0.5 - int(bits[1])) < 1.3 and absf((p.y + 1200.0) / 240.0 - 0.5 - int(bits[2])) < 1.3:
			near.append(d)
	if near.is_empty():
		return b
	var c := b.size() / 56
	var v := b.slice(0, c * 12).to_float32_array()
	var gone := {}                                          # triangle -> true
	var more: Array = []                                    # new corners, 14 numbers each
	var f := b.to_float32_array()
	var at := func(i: int) -> PackedFloat32Array:             # everything about corner i
		var out := PackedFloat32Array()
		for part: Array in [[0, 3], [3, 3], [6, 2], [8, 2], [10, 4]]:
			for k in part[1]:
				out.append(f[c * part[0] + i * part[1] + k])
		return out
	for d: Array in near:
		var p: Vector2 = d[0]
		var todo: Array = []                                # the map's own triangles here, and what earlier doorways left of them
		for t in range(0, c, 3):
			if not gone.has(t) and absf(v[t * 3] - p.x) < 60.0 and absf(v[t * 3 + 2] - p.y) < 60.0:
				var q := [Vector3(v[t * 3], v[t * 3 + 1], v[t * 3 + 2]), Vector3(v[t * 3 + 3], v[t * 3 + 4], v[t * 3 + 5]), Vector3(v[t * 3 + 6], v[t * 3 + 7], v[t * 3 + 8])]
				if _in_way(q, d, town_):
					gone[t] = true
					todo.append([at.call(t), at.call(t + 1), at.call(t + 2)])
		var left: Array = []
		for i in range(0, more.size(), 3):
			var tri := [more[i], more[i + 1], more[i + 2]]
			if _in_way(tri.map(func(q: PackedFloat32Array) -> Vector3: return Vector3(q[0], q[1], q[2])), d, town_):
				todo.append(tri)
			else:
				left.append_array(tri)
		more = left
		var half: float = float(d[2]) * 0.5
		var top: float = town_.height(p.x, p.y) + float(d[3])
		var al: Vector2 = d[1]
		var s := func(q: PackedFloat32Array) -> float: return (Vector2(q[0], q[2]) - p).dot(al)
		for tri: Array in todo:
			for piece: Array in [_clip(tri, func(q: PackedFloat32Array) -> float: return -half - s.call(q)), _clip(tri, func(q: PackedFloat32Array) -> float: return s.call(q) - half),
					_clip(_clip(_clip(tri, func(q: PackedFloat32Array) -> float: return s.call(q) + half), func(q: PackedFloat32Array) -> float: return half - s.call(q)), func(q: PackedFloat32Array) -> float: return q[1] - top)]:
				for i in range(1, piece.size() - 1):
					more.append_array([piece[0], piece[i], piece[i + 1]])
	if gone.is_empty():
		return b
	var out := PackedByteArray()
	var col := 0
	for part: Array in [[0, 3], [3, 3], [6, 2], [8, 2], [10, 4]]:
		var w: int = part[1]
		var row := PackedFloat32Array()
		var from := 0
		var list: Array = gone.keys()
		list.sort()
		for t: int in list:
			row.append_array(f.slice(c * part[0] + from * w, c * part[0] + t * w))
			from = t + 3
		row.append_array(f.slice(c * part[0] + from * w, c * part[0] + c * w))
		for q: PackedFloat32Array in more:
			row.append_array(q.slice(col, col + w))
		col += w
		out.append_array(row.to_byte_array())
	return out


## Is this triangle part of the wall a doorway goes through?
static func _in_way(tri: Array, d: Array, town_: Node3D) -> bool:
	var p: Vector2 = d[0]
	var al: Vector2 = d[1]
	var n := Vector2(-al.y, al.x)
	var lo := 1e9
	var hi := -1e9
	var low := 1e9
	for q3: Vector3 in tri:
		var q := Vector2(q3.x, q3.z) - p
		if absf(q.dot(n)) > 0.45:
			return false
		lo = minf(lo, q.dot(al))
		hi = maxf(hi, q.dot(al))
		low = minf(low, q3.y)
	return hi > -float(d[2]) * 0.5 and lo < float(d[2]) * 0.5 and low < town_.height(p.x, p.y) + float(d[3])


## The part of a flat shape where how() is above nought
static func _clip(shape: Array, how: Callable) -> Array:
	var out: Array = []
	for i in shape.size():
		var a: PackedFloat32Array = shape[i]
		var b: PackedFloat32Array = shape[(i + 1) % shape.size()]
		var da: float = how.call(a)
		var db: float = how.call(b)
		if da >= 0.0:
			out.append(a)
		if (da > 0.0 and db < 0.0) or (da < 0.0 and db > 0.0):
			var k := da / (da - db)
			var m := PackedFloat32Array()
			for j in a.size():
				m.append(lerpf(a[j], b[j], k))
			out.append(m)
	return out


# ------------------------------------------------------------------ where you are
func inside(p: Vector3) -> String:
	for k: String in CHURCHES:
		var c: Dictionary = CHURCHES[k]
		var q: Vector2 = Vector2(p.x, p.z) - c["o"]
		var u: float = q.dot(c["x"])
		var v: float = q.dot(Vector2(-c["x"].y, c["x"].x))
		if (u > -0.2 and u < float(c["nave"][0]) + 0.6 and v > c["nave"][1] and v < c["nave"][2]) or (u > float(c["nave"][0]) and u < c["choir"][1] and v > c["choir"][2] and v < c["choir"][3]):
			return k
	if Chapel.stands(town.year) and Chapel.holds(p):
		return "church_thomas"
	if shops_open(town.year):
		for k: String in SHOPS:
			var c := shop_plan(k)
			var q: Vector2 = Vector2(p.x, p.z) - c["o"]
			if absf(q.dot(c["al"])) < float(c["step"]) - 0.2 and q.dot(c["x"]) > 0.0 and q.dot(c["x"]) < float(c["deep"]):
				return "shop_" + k
		if floor_in(p.x, p.z) > -90.0:
			return "shop_brewery"
	return ""


func name_of(k: String) -> String:
	if k == "church_thomas":
		return "The chapel of St Thomas"
	return str(BREWERY["name"]) if k == "shop_brewery" else str(CHURCHES[k]["name"]) if CHURCHES.has(k) else (str(SHOPS[k.substr(5)]["name"]) if k.begins_with("shop_") else "")


## Under a roof it's darker, and lit by its own lamps; doors stand open unless there's fighting about
func _process(dt: float) -> void:
	var cam: Camera3D = town.walker.cam
	var room := inside(cam.global_position)
	if room != _here:
		_here = room
		if room != "":
			_dim = (town.get_world_3d().environment as Environment).duplicate()
			_dim.ambient_light_color = Color(1.0, 0.90, 0.76)
			cam.environment = _dim
	if _dim != null and cam.environment == _dim:
		var full: float = (town.get_world_3d().environment as Environment).ambient_light_energy
		var to := full * ({"c": 0.34, "s": 0.55}.get(room.left(1), 1.0) as float)
		_dim.ambient_light_energy = move_toward(_dim.ambient_light_energy, to, full * dt * 1.2)
		_dim.ambient_light_sky_contribution = move_toward(_dim.ambient_light_sky_contribution, 0.35 if room != "" else (town.get_world_3d().environment as Environment).ambient_light_sky_contribution, dt)
		if room == "" and absf(_dim.ambient_light_energy - full) < 0.01:
			cam.environment = null
			_dim = null
	_t -= dt
	if _t <= 0.0:
		_t = 0.5
		var h: String = str(town.level.view["hour"]) if town.level != null else "day"
		_glass_mat.set_shader_parameter("day", {"night": 0.04, "dusk": 0.45, "dawn": 0.55, "mist": 0.4}.get(h, 1.0))
		for l in _lights:                                # (only the ones near you burn: each costs)
			l.visible = l.global_position.distance_to(cam.global_position) < 75.0
	for d: Array in _doors:
		var shut: bool = room == "" and _danger(d[3])
		var was: float = d[4]
		d[4] = move_toward(was, 0.0 if shut else 1.0, dt * 1.4)
		if d[4] != was:
			if was in [0.0, 1.0]:
				Sfx.at("door", d[3])
			d[1].rotation.y = -1.75 * d[4]
			d[2].rotation.y = 1.75 * d[4]
			(d[0] as StaticBody3D).collision_layer = 1 if d[4] < 0.3 else 0


func _danger(at: Vector3) -> bool:
	if town.level == null or town.level.view["party"]:
		return false
	for id: int in town.level.fighters:
		var f: Node3D = town.level.fighters[id]
		if not f.down and int(f.d["side"]) == 1 and not f.has_meta("calm") and f.global_position.distance_to(at) < 45.0:
			return true
	return false


# ------------------------------------------------------------------ building blocks
func at(u: float, v: float, y: float) -> Vector3:
	return _o + _x * u + _z * v + Vector3.UP * y


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, what := "stone") -> void:
	var s: SurfaceTool = _st[what]
	s.set_color(col)
	for p: Vector3 in [a, b, c, a, c, d]:
		s.add_vertex(p)


## o: the middle of its foot; su, sv: how big along u and v; h: how high
func _box(u: float, v: float, y: float, su: float, sv: float, h: float, col: Color, what := "stone", turn := 0.0) -> void:
	var a := _x.rotated(Vector3.UP, turn) * su * 0.5
	var b := _z.rotated(Vector3.UP, turn) * sv * 0.5
	var o := at(u, v, y)
	var c := [o - a - b, o + a - b, o + a + b, o - a + b]
	var w := Vector3.UP * h
	var soft := Soft.box(o, a, b, w, 0.07)
	if not soft.is_empty():
		var s: SurfaceTool = _st[what]
		s.set_color(col)
		for p in soft:
			s.add_vertex(p)
		return
	_quad(c[0] + w, c[1] + w, c[2] + w, c[3] + w, col, what)
	_quad(c[3], c[2], c[1], c[0], col.darkened(0.3), what)
	for i in 4:
		_quad(c[i], c[(i + 1) % 4], c[(i + 1) % 4] + w, c[i] + w, col.darkened(0.05 * float(i % 2)), what)


func _round(u: float, v: float, y: float, r: float, h: float, col: Color, what := "stone", n := 8, r2 := -1.0) -> void:
	var o := at(u, v, y)
	var top := r if r2 < 0.0 else r2
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(b), 0, sin(b))
		_quad(o + p * r, o + q * r, o + q * top + Vector3.UP * h, o + p * top + Vector3.UP * h, col, what)
		_quad(o + Vector3.UP * h, o + p * top + Vector3.UP * h, o + q * top + Vector3.UP * h, o + Vector3.UP * h, col, what)


func _bar(a: Vector3, b: Vector3, r: float, col: Color, what := "stone") -> void:
	_st[what].set_color(col)
	town._bar(_st[what], a, b, r)


## A wall from one place to another in slabs, darker at the foot and under the vault
func _wall(a: Vector2, b: Vector2, h: float, col: Color, from := 0.0) -> void:
	var n := maxi(1, int(a.distance_to(b) / 1.6))
	var m := maxi(1, int((h - from) / 1.6))
	for i in n:
		for j in m:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			var y0 := lerpf(from, h, float(j) / m)
			var y1 := lerpf(from, h, float(j + 1) / m)
			var k := 0.05 * float(absi(hash([i, j])) % 3) * 0.4 + (0.10 if y0 < 1.0 else 0.0)
			_quad(at(p.x, p.y, y0), at(q.x, q.y, y0), at(q.x, q.y, y1), at(p.x, p.y, y1), col.darkened(k))


## A tall pointed window of coloured glass in a wall; n: which way it looks (into the room)
func _window(u: float, v: float, n: Vector2, y: float, wide: float, high: float, seed_: int) -> void:
	var al := Vector2(-n.y, n.x)
	var o := Vector2(u, v) + n * 0.06
	var arch := func(s: float) -> float:                       # how high the glass goes at s, -1 to 1 across
		return high - wide * 0.9 + wide * 0.9 * sqrt(maxf(0.0, 1.0 - absf(s))) * (0.6 + 0.4 * (1.0 - absf(s)))
	var cols := 8
	var robe: Color = GLASS[absi(seed_) % 3]
	var rim: Color = GLASS[(absi(seed_) / 7 + 1) % 6]
	for i in cols:
		var s0 := -1.0 + 2.0 * i / cols
		var s1 := -1.0 + 2.0 * (i + 1) / cols
		var top0: float = arch.call(s0)
		var top1: float = arch.call(s1)
		var rows := int(high / 0.27) + 1
		for j in rows:
			var y0 := j * 0.27
			var y1 := y0 + 0.27
			if y0 >= maxf(top0, top1):
				break
			var h := absi(hash([seed_, mini(i, cols - 1 - i), j]))
			var k := y0 / high
			var c := Color(0.93, 0.91, 0.80).darkened(0.05 * float(h % 4))            # pale glass, a coloured rim, and a saint standing in it
			var from_mid := absi(2 * i - cols + 1) / 2                                      # 0 in the middle, 3 at the edge
			if from_mid == 3:
				c = rim if j % 2 == 0 else rim.lerp(Color(0.95, 0.70, 0.15), 0.7)
			elif k < 0.10:
				c = Color(0.12, 0.50, 0.26).darkened(0.08 * float(h % 3))
			elif k < 0.46 and from_mid <= (1 if k < 0.38 else 0):
				c = robe.lightened(0.07 * float(h % 4)) if from_mid == 0 else robe.darkened(0.15 + 0.05 * float(h % 3))
			elif k < 0.53 and from_mid == 0:
				c = Color(0.93, 0.74, 0.58)
			elif k < 0.57 and from_mid <= 1:
				c = Color(1.0, 0.82, 0.25)
			elif k > 0.66 and from_mid <= 1:
				c = GLASS[(h + j) % 6].lightened(0.1)
			elif h % 5 == 0:
				c = Color(0.55, 0.72, 0.90)
			var p := o + al * s0 * wide * 0.5
			var q := o + al * s1 * wide * 0.5
			_quad(at(p.x, p.y, y + y0 + 0.02), at(q.x, q.y, y + y0 + 0.02), at(q.x, q.y, y + minf(y1, top1)), at(p.x, p.y, y + minf(y1, top0)), c, "glass")
		var e := o + n * 0.04
		var p0 := e + al * s0 * wide * 0.54
		var p1 := e + al * s1 * wide * 0.54
		_bar(at(p0.x, p0.y, y + top0 + 0.05), at(p1.x, p1.y, y + top1 + 0.05), 0.09, STONE)
	for s: float in [-1.0, -0.334, 0.334, 1.0]:
		var p := o + n * 0.04 + al * s * wide * 0.52
		_bar(at(p.x, p.y, y), at(p.x, p.y, y + float(arch.call(s))), 0.09 if absf(s) == 1.0 else 0.035, STONE)
	var w0 := o + al * wide * 0.6
	var w1 := o - al * wide * 0.6
	_bar(at(w0.x, w0.y, y - 0.06), at(w1.x, w1.y, y - 0.06), 0.12, STONE)


## A ribbed vault over one bay: from u0 to u1, v0 to v1, springing at y0 and y1 at its highest
func _vault(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float, col: Color, rib: Color) -> void:
	var n := 10
	var f := func(i: int, j: int) -> Vector3:
		var a := 2.0 * i / n - 1.0
		var b := 2.0 * j / n - 1.0
		var h := maxf(pow(maxf(0.0, 1.0 - pow(absf(a), 1.7)), 0.62), pow(maxf(0.0, 1.0 - pow(absf(b), 1.7)), 0.62))
		return at(lerpf(u0, u1, float(i) / n), lerpf(v0, v1, float(j) / n), lerpf(y0, y1, h))
	for i in n:
		for j in n:
			var a: Vector3 = f.call(i, j)
			var b: Vector3 = f.call(i + 1, j)
			var c: Vector3 = f.call(i + 1, j + 1)
			var d: Vector3 = f.call(i, j + 1)
			_quad(a, b, c, d, col.darkened(0.10 + 0.05 * float((i + j) % 2)))
	for i in n:
		for q: Array in [[i, i, i + 1, i + 1], [i, n - i, i + 1, n - i - 1], [0, i, 0, i + 1], [n, i, n, i + 1]]:
			var a: Vector3 = f.call(q[0], q[1])
			var b: Vector3 = f.call(q[2], q[3])
			_bar(a - Vector3.UP * 0.05, b - Vector3.UP * 0.05, 0.13, rib)
	_round((u0 + u1) * 0.5, (v0 + v1) * 0.5, y1 - 0.25, 0.32, 0.2, GOLD, "gold")


func _candle(u: float, v: float, y: float, h := 0.42) -> void:
	_round(u, v, y, 0.035, h, Color(0.93, 0.90, 0.80), "stone", 6)
	_round(u, v, y + h, 0.022, 0.09, Color(1.0, 0.72, 0.28), "glow", 5, 0.002)


func _lamp(u: float, v: float, y: float, col: Color, energy: float, far: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = far
	l.omni_attenuation = 1.2
	l.position = at(u, v, y)
	add_child(l)
	_lights.append(l)


## Somebody or something that doesn't move, for the look of the place
func _sits(kind: String, u: float, v: float, turn: float, seat: float) -> Node3D:
	var f := _person(kind, u, v, turn)
	f.sit_at(seat)
	return f


func _person(kind: String, u: float, v: float, turn: float, y := 0.0) -> Node3D:
	var f := Folk.new()
	f.setup(kind, absi(hash([u, v])))
	f.hold("")
	f.state = "sit" if kind != "priest" else ""
	add_child(f)
	f.position = at(u, v, y)
	if y < 0.0:                                             # (outside, on the ground)
		f.position.y = town.height(f.position.x, f.position.z)
	f.rotation.y = atan2(_x.x, _x.z) + PI + turn
	return f


# ------------------------------------------------------------------ a church
## An altar of 1241: a stone table, a painted board, a tall cross
func _altar_old(u: float, v: float, wide: float) -> void:
	_box(u - 1.9, v, 0, 3.6, wide + 1.0, 0.16, STONE)
	_box(u - 1.5, v, 0.16, 1.0, wide * 0.6, 1.0, STONE.lightened(0.12))
	_box(u - 1.5, v, 1.16, 1.08, wide * 0.64, 0.04, Color(0.94, 0.92, 0.86))
	_box(u - 0.95, v, 1.2, 0.08, wide * 0.6, 1.1, GOLD.darkened(0.2), "gold")
	for i in 5:
		var w := (i - 2) * wide * 0.115
		_box(u - 1.0, v + w, 1.28, 0.04, wide * 0.10, 0.9, Color(0.36, 0.20, 0.12))
		_round(u - 1.03, v + w, 1.3, wide * 0.030, 0.6, GLASS[i % 3].darkened(0.2), "stone", 6, wide * 0.014)
		_ball(u - 1.04, v + w, 1.98, wide * 0.017, Color(0.80, 0.62, 0.48))
	_box(u - 0.5, v, 1.2, 0.16, 0.2, 4.4, OAK)
	_box(u - 0.5, v, 4.3, 0.16, 2.2, 0.2, OAK)
	for s: float in [-1.0, 1.0]:
		_round(u - 1.4, v + s * wide * 0.25, 1.2, 0.05, 0.3, GOLD, "gold", 6, 0.03)
		_candle(u - 1.4, v + s * wide * 0.25, 1.5)
	_lamp(u - 2.6, v, 3.2, Color(1.0, 0.70, 0.38), 2.2, 12.0)


func _altar(u: float, v: float, wide: float, high: float, turn: float, main: bool) -> void:
	if town.year == 1241:
		_altar_old(u, v, wide)
		return
	var was := [_o, _x, _z]                                  # (work from the middle of its back wall, u towards the people)
	_o = at(u, v, 0.0)
	_x = _x.rotated(Vector3.UP, PI + turn)
	_z = Vector3(-_x.z, 0, _x.x)
	var black := Color(0.13, 0.10, 0.09)
	var steps := 3 if main else 1
	for i in steps:
		_box(1.9 - i * 0.15, 0, i * 0.15, 3.8 - i * 0.7, wide + 1.6 - i * 0.6, 0.15, STONE.darkened(0.08 * i))
	var y := steps * 0.15
	_box(1.5, 0, y, 0.9, wide * 0.55, 1.0, Color(0.55, 0.50, 0.46))                   # the altar table, its cloth, its front
	_box(1.5, 0, y + 1.0, 1.0, wide * 0.6, 0.05, Color(0.96, 0.95, 0.92))
	_box(1.96, 0, y + 0.15, 0.03, wide * 0.4, 0.7, GOLD, "gold")
	_box(0.45, 0, y, 0.8, wide, 1.5, black)                                        # what stands behind it: black and gold, two storeys
	_box(0.35, 0, y + 1.5, 0.5, wide * 0.62, high * 0.52, black.lightened(0.04))
	_box(0.62, 0, y + 1.75, 0.06, wide * 0.44, high * 0.45, GOLD, "gold")                # the frame, and the picture in it: Our Lady in blue, on gold
	_box(0.66, 0, y + 1.9, 0.04, wide * 0.38, high * 0.45 - 0.3, Color(0.30, 0.16, 0.10) if not main else Color(0.62, 0.44, 0.16))
	var ph := high * 0.45 - 0.3
	_round(0.70, 0, y + 1.95, wide * 0.13, ph * 0.62, Color(0.12, 0.20, 0.48) if main else Color(0.45, 0.10, 0.10), "stone", 8, wide * 0.05)
	_ball(0.76, 0, y + 1.95 + ph * 0.70, ph * 0.075, Color(0.80, 0.62, 0.48))
	_ball(0.84, wide * 0.05, y + 1.95 + ph * 0.46, ph * 0.05, Color(0.82, 0.64, 0.50))
	for i in 12:
		var a := TAU * i / 12.0
		var c := at(0.73, 0, y + 1.95 + ph * 0.72)
		_bar(c + _z * cos(a) * ph * 0.10 + Vector3.UP * sin(a) * ph * 0.10, c + _z * cos(a) * ph * 0.16 + Vector3.UP * sin(a) * ph * 0.16, 0.012, GOLD, "gold")
	for s: float in [-1.0, 1.0]:
		for k: float in ([0.27, 0.40] if main else [0.27]):                              # twisted columns with gold on them
			for i in 14:
				var h0 := y + 1.5 + high * 0.5 * i / 14.0
				var h1 := y + 1.5 + high * 0.5 * (i + 1) / 14.0
				var thick := 0.04 + wide * 0.014
				var w0 := Vector2(cos(i * 1.1), sin(i * 1.1)) * wide * 0.012
				var w1 := Vector2(cos((i + 1) * 1.1), sin((i + 1) * 1.1)) * wide * 0.012
				_bar(at(0.75 + w0.x, s * wide * k + w0.y, h0), at(0.75 + w1.x, s * wide * k + w1.y, h1), thick, GOLD if i % 4 == 0 else black.lightened(0.08), "gold" if i % 4 == 0 else "stone")
			_box(0.75, s * wide * k, y + 1.5 + high * 0.5, 0.2 + wide * 0.04, 0.2 + wide * 0.04, 0.22, GOLD, "gold")
		_round(0.6, s * wide * 0.47, y + 1.5, 0.22, 1.15, Color(0.90, 0.88, 0.84), "stone", 8, 0.10)        # a saint on each side
		_ball(0.6, s * wide * 0.47, y + 2.78, 0.14, Color(0.90, 0.88, 0.84))
	_box(0.5, 0, y + 1.72 + high * 0.5, 0.75, wide * 0.95, 0.3, GOLD.darkened(0.1), "gold")
	_box(0.4, 0, y + 2.0 + high * 0.5, 0.5, wide * 0.5, high * 0.22, black)
	_box(0.68, 0, y + 2.06 + high * 0.5, 0.05, wide * 0.36, high * 0.19, GOLD.darkened(0.1), "gold")
	_box(0.71, 0, y + 2.10 + high * 0.5, 0.04, wide * 0.30, high * 0.19 - 0.08, Color(0.32, 0.20, 0.13))
	_round(0.74, 0, y + 2.12 + high * 0.5, wide * 0.05, high * 0.11, Color(0.50, 0.14, 0.12), "stone", 8, wide * 0.025)
	_ball(0.76, 0, y + 2.13 + high * 0.63, high * 0.014, Color(0.80, 0.62, 0.48))
	var sun := at(0.6, 0, y + 2.3 + high * 0.78)                                    # the sunburst at the top
	for i in 20:
		var a := TAU * i / 20.0
		_bar(sun, sun + _z * cos(a) * high * (0.10 if i % 2 == 0 else 0.07) + Vector3.UP * sin(a) * high * (0.10 if i % 2 == 0 else 0.07), 0.025, GOLD, "gold")
	_ball(0.62, 0, y + 2.3 + high * 0.78, high * 0.03, Color(1.0, 0.92, 0.70), "glow")
	if main:
		_box(1.15, 0, y + 1.05, 0.5, 0.7, 0.85, GOLD, "gold")                               # the tabernacle
		_box(1.15, 0, y + 1.9, 0.06, 0.06, 0.5, GOLD, "gold")
		_box(1.15, 0, y + 2.18, 0.06, 0.30, 0.06, GOLD, "gold")
	for i in (6 if main else 2):
		var w := (float(i) - (2.5 if main else 0.5)) * wide * (0.095 if main else 0.42)
		if main and absf(w) < 0.4:
			w = signf(w) * 0.5
		_round(1.3, w, y + 1.05, 0.05, 0.4, GOLD, "gold", 6, 0.03)
		_candle(1.3, w, y + 1.45)
	_flowers(1.7, -wide * 0.24, y + 1.05)
	_flowers(1.7, wide * 0.24, y + 1.05)
	_lamp(2.6, 0, y + 3.4, Color(1.0, 0.76, 0.44), 2.6 if main else 0.9, 13.0 if main else 6.0)
	_o = was[0]
	_x = was[1]
	_z = was[2]


func _ball(u: float, v: float, y: float, r: float, col: Color, what := "stone") -> void:
	for j in 4:
		var a := -PI * 0.5 + PI * j / 4.0
		var b := -PI * 0.5 + PI * (j + 1) / 4.0
		_ring(at(u, v, y), r, a, b, col, what)


func _ring(o: Vector3, r: float, a: float, b: float, col: Color, what: String) -> void:
	for i in 8:
		var p := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
		var q := Vector3(cos(TAU * (i + 1) / 8.0), 0, sin(TAU * (i + 1) / 8.0))
		_quad(o + p * r * cos(a) + Vector3.UP * r * sin(a), o + q * r * cos(a) + Vector3.UP * r * sin(a), o + q * r * cos(b) + Vector3.UP * r * sin(b), o + p * r * cos(b) + Vector3.UP * r * sin(b), col, what)


func _flowers(u: float, v: float, y: float) -> void:
	_round(u, v, y, 0.06, 0.22, Color(0.75, 0.78, 0.80), "stone", 6, 0.08)
	for i in 9:
		var a := TAU * i / 9.0
		_ball(u + cos(a) * 0.12, v + sin(a) * 0.12, y + 0.32 + 0.07 * float(i % 3), 0.055, Color(0.93, 0.92, 0.90) if i % 2 == 0 else Color(0.78, 0.12, 0.14))


func _church(k: String) -> void:
	var c: Dictionary = CHURCHES[k]
	var o2: Vector2 = c["o"]
	_x = Vector3(c["x"].x, 0, c["x"].y)
	_z = Vector3(-_x.z, 0, _x.x)
	var long: float = c["nave"][0]
	var l: float = c["nave"][1]
	var r: float = c["nave"][2]
	var high: float = c["nave"][3]
	var c0: float = c["choir"][0]
	var c1: float = c["choir"][1]
	var cl: float = c["choir"][2]
	var cr: float = c["choir"][3]
	var ch: float = c["choir"][4]
	var y := -99.0                                         # the floor: just above the highest ground under it
	for i in 14:
		for j in 7:
			var p: Vector2 = o2 + c["x"] * (c1 * i / 13.0) + Vector2(_z.x, _z.z) * lerpf(l, r, j / 6.0)
			y = maxf(y, town.height(p.x, p.y))
	y += 0.04
	_o = Vector3(o2.x, y, o2.y)
	var d2: Vector2 = c["door"][0]
	var out: float = (d2 - o2).dot(c["x"])                     # where the door is, on the way in (below nought)
	var dv: float = (d2 - o2).dot(Vector2(_z.x, _z.z))
	var wall: Color = c["wall"]
	var rib: Color = c["rib"]
	var mid := (l + r) * 0.5
	var cm := (cl + cr) * 0.5
	# floors: grey and red-brown slabs; a red carpet up the middle
	var slab := 0.7
	for area: Array in [[0.0, long + 0.4, l, r], [long + 0.4, c1 + 0.6, cl, cr]]:
		var nu := int(ceilf((area[1] - area[0]) / slab))
		var nv := int(ceilf((area[3] - area[2]) / slab))
		for i in nu:
			for j in nv:
				var u0: float = area[0] + i * (area[1] - area[0]) / nu
				var u1: float = area[0] + (i + 1) * (area[1] - area[0]) / nu
				var v0: float = area[2] + j * (area[3] - area[2]) / nv
				var v1: float = area[2] + (j + 1) * (area[3] - area[2]) / nv
				var col := Color(0.56, 0.51, 0.44) if (i + j) % 2 == 0 else Color(0.43, 0.29, 0.22)
				_quad(at(u0, v0, 0), at(u1, v0, 0), at(u1, v1, 0), at(u0, v1, 0), col.darkened(0.03 * float(absi(hash([i, j])) % 4)))
	_box((1.0 + c0 + 8.0) * 0.5, dv * 0.5 + (mid if c["pillars"] else cm) * 0.5, 0.0, c0 + 6.0, 1.5, 0.012, Color(0.48, 0.07, 0.08))
	# the way in: one gentle ramp from the ground outside to the floor
	var far := minf(out - 1.2, -2.6)
	var g0: float = minf(town.height(o2.x + _x.x * far + _z.x * dv, o2.y + _x.z * far + _z.z * dv) - y, 0.0)
	var g := g0 * out / far                                     # how high it is at the door (below nought: under the floor)
	_quad(at(far, dv - 1.12, g0 - 0.02), at(out, dv - 1.12, g), at(out, dv + 1.12, g), at(far, dv + 1.12, g0 - 0.02), STONE)
	_quad(at(out, dv - 1.75, g), at(0.0, dv - 1.75, 0.0), at(0.0, dv + 1.75, 0.0), at(out, dv + 1.75, g), STONE.darkened(0.1))
	for s: float in [-1.12, 1.12]:
		_quad(at(far, dv + s, g0 - 0.3), at(out, dv + s, g0 - 0.3), at(out, dv + s, g), at(far, dv + s, g0 - 0.02), STONE.darkened(0.15))
	for s: float in [-1.0, 1.0]:                               # the porch's own walls and roof
		_wall(Vector2(out + 0.12, dv + s * 1.75), Vector2(0.0, dv + s * 1.75), 4.6, wall.darkened(0.12), -0.6)
		_wall(Vector2(out + 0.12, dv + s * 1.75), Vector2(out + 0.12, dv + s * 1.15), 4.6, wall.darkened(0.12), -0.6)
	_quad(at(out + 0.12, dv - 1.75, 4.55), at(0.0, dv - 1.75, 4.55), at(0.0, dv + 1.75, 4.55), at(out + 0.12, dv + 1.75, 4.55), wall.darkened(0.2))
	# the walls
	_wall(Vector2(0, l), Vector2(0, dv - 1.7), high, wall)
	_wall(Vector2(0, dv + 1.7), Vector2(0, r), high, wall)
	_wall(Vector2(0, dv - 1.7), Vector2(0, dv + 1.7), high, wall, 4.5)
	_wall(Vector2(0, l), Vector2(long, l), high, wall)
	_wall(Vector2(0, r), Vector2(long, r), high, wall)
	_wall(Vector2(long, l), Vector2(long, cl), high, wall)
	_wall(Vector2(long, cr), Vector2(long, r), high, wall)
	if high > ch - 0.8:
		_wall(Vector2(long, cl), Vector2(long, cr), high, wall, ch - 0.9)                      # over the arch
	var ends := [Vector2(long, cl), Vector2(c1 - 2.8, cl), Vector2(c1, cl + (cr - cl) * 0.30), Vector2(c1, cr - (cr - cl) * 0.30), Vector2(c1 - 2.8, cr), Vector2(long, cr)]
	for i in 5:
		_wall(ends[i], ends[i + 1], ch, wall.lightened(0.02))
	for s: float in [cl, cr]:                                  # the arch between the people and the choir
		_box(long + 0.2, s, 0, 0.9, 0.7, ch - 2.4, rib)
	for i in 12:
		var a := PI * i / 12.0
		var b := PI * (i + 1) / 12.0
		var w := (cr - cl) * 0.5
		_bar(at(long + 0.2, cm - cos(a) * w, ch - 2.5 + sin(a) * 1.9), at(long + 0.2, cm - cos(b) * w, ch - 2.5 + sin(b) * 1.9), 0.32, rib)
	# vaults, pillars, windows
	var bays: int = c["bays"]
	var spring := high * 0.60
	var spans: Array = [[l, r]]
	var pv := (r - l) * 0.24
	if c["pillars"]:
		spans = [[l, mid - pv], [mid - pv, mid + pv], [mid + pv, r]]
	for i in bays:
		var u0 := long * i / bays
		var u1 := long * (i + 1) / bays
		for sp: Array in spans:
			_vault(u0, u1, sp[0], sp[1], spring, high - 0.15, wall.lightened(0.03), rib)
		for s: float in [l, r]:
			var n := Vector2(0, 1 if s == l else -1)
			_window((u0 + u1) * 0.5, s, n, 4.6, 1.9, 6.6 if not c["pillars"] else 6.2, hash([k, i, s]))
			if i > 0:
				_box(u0, s + n.y * 0.22, 0, 0.75, 0.45, spring, rib)                     # half-pillars on the walls
				_box(u0, s + n.y * 0.26, spring - 0.25, 0.95, 0.6, 0.25, STONE)
			var pu := u0 + (u1 - u0) * 0.5                                        # the stations of the cross, under the windows
			_box(pu, s + n.y * 0.06, 2.3, 0.85, 0.08, 1.15, GOLD.darkened(0.25), "gold")
			_box(pu, s + n.y * 0.10, 2.4, 0.68, 0.06, 0.95, [Color(0.40, 0.30, 0.22), Color(0.34, 0.26, 0.30), Color(0.44, 0.34, 0.20)][i % 3])
			_box(pu, s + n.y * 0.13, 2.45, 0.07, 0.05, 0.8, Color(0.22, 0.13, 0.08))
			_box(pu, s + n.y * 0.13, 2.95, 0.42, 0.05, 0.07, Color(0.22, 0.13, 0.08))
		if c["pillars"] and i > 0:
			for s: float in [mid - pv, mid + pv]:
				_round(u0, s, 0, 0.75, 0.5, STONE.darkened(0.1))
				_round(u0, s, 0.5, 0.55, spring - 0.9, wall.darkened(0.03))
				_round(u0, s, spring - 0.45, 0.55, 0.45, STONE, "stone", 8, 0.82)
	var nb := maxi(2, int((c1 - long) / 6.5))
	for i in nb:
		var u0 := long + (c1 - long) * i / nb
		var u1 := long + (c1 - long) * (i + 1) / nb
		_vault(u0, u1, cl, cr, ch * 0.62, ch - 0.1, wall.lightened(0.05), rib)
		if i < nb - 1:
			_window((u0 + u1) * 0.5, cl, Vector2(0, 1), 4.2, 1.7, ch * 0.42, hash([k, i, "c"]))
			_window((u0 + u1) * 0.5, cr, Vector2(0, -1), 4.2, 1.7, ch * 0.42, hash([k, i, "d"]))
			for s: float in [cl + 0.5, cr - 0.5]:                                 # the choir stalls
				_box((u0 + u1) * 0.5, s, 0.15, u1 - u0 - 1.6, 0.6, 0.45, OAK)
				_box((u0 + u1) * 0.5, s + (-0.28 if s < cm else 0.28), 0.15, u1 - u0 - 1.6, 0.08, 1.9, OAK.darkened(0.15))
	for q: Array in [[ends[1], ends[2]], [ends[3], ends[4]]]:
		var m: Vector2 = (q[0] + q[1]) * 0.5
		_window(m.x, m.y, (Vector2(c1 - 5.0, cm) - m).normalized(), 4.4, 1.5, ch * 0.42, hash([k, m]))
	# altars
	_altar(c1 - 0.15, cm, 5.4, ch * 0.66, 0.0, true)
	if cl - l > 2.0:
		_altar(long - 0.15, (l + cl) * 0.5, minf(2.6, cl - l), 5.2, 0.0, false)
	if r - cr > 1.5:
		_altar(long - 0.15, (r + cr) * 0.5, minf(2.6, r - cr), 5.2, 0.0, false)
	for i in 11:                                              # the rail before the choir, open in the middle
		var v := lerpf(cl + 0.4, cr - 0.4, i / 10.0)
		if absf(v - cm) > 1.0:
			_round(long + 0.9, v, 0, 0.07, 0.75, Color(0.80, 0.78, 0.74), "stone", 6)
	for s: Array in [[cl + 0.3, cm - 1.0], [cm + 1.0, cr - 0.3]]:
		_box(long + 0.9, (s[0] + s[1]) * 0.5, 0.75, 0.3, s[1] - s[0], 0.09, Color(0.84, 0.82, 0.78))
	_bar(at(c0 + 6.0, cm, ch - 0.4), at(c0 + 6.0, cm, 4.4), 0.012, GOLD, "gold")                    # the red lamp that's never out
	_round(c0 + 6.0, cm, 4.05, 0.10, 0.32, Color(1.0, 0.10, 0.06), "glow", 8, 0.13)
	_lamp(c0 + 6.0, cm, 4.0, Color(1.0, 0.25, 0.15), 0.5, 5.0)
	if town.year != 1241:
		_furniture(c)
	# chandeliers, with bulbs or candles
	var way := cm if not c["pillars"] else mid
	for i in range(1, bays):
		var u := long * i / bays
		var yy := 5.6
		_bar(at(u, way, high - 0.5), at(u, way, yy + 0.7), 0.015, GOLD, "gold")
		_round(u, way, yy + 0.25, 0.10, 0.5, GOLD, "gold", 8, 0.04)
		for q in 8:
			var a := TAU * q / 8.0
			_bar(at(u, way, yy + 0.35), at(u + cos(a) * 0.75, way + sin(a) * 0.75, yy + 0.15), 0.018, GOLD, "gold")
			_round(u + cos(a) * 0.75, way + sin(a) * 0.75, yy + 0.15, 0.05, 0.12, GOLD, "gold", 6)
			_round(u + cos(a) * 0.75, way + sin(a) * 0.75, yy + 0.27, 0.028, 0.11, Color(1.0, 0.80, 0.45), "glow", 6, 0.01)
		_lamp(u, way, yy - 0.4, Color(1.0, 0.80, 0.52), 1.5, 13.0)
	if town.year == 0 or town.year >= 1918:                      # the colours, by the choir
		for s: float in [-1.0, 1.0]:
			var v := cm + s * ((cr - cl) * 0.5 - 0.35)
			_bar(at(long - 0.7, v, 0), at(long - 0.7, v, 3.6), 0.025, OAK.lightened(0.2))
			_box(long - 0.72, v - s * 0.0, 2.75, 0.55, 0.02, 0.75, Color(0.94, 0.93, 0.92))
			_box(long - 0.72, v - s * 0.0, 2.0, 0.55, 0.02, 0.75, Color(0.80, 0.09, 0.15))
	_build_door(at(out, dv, 0), float(c["door"][1]), float(c["door"][2]), g)
	if town.level_name == "" or not town.level_name in ["1241", "1683", "1794"]:
		_person("priest", c1 - 5.0, cm - 1.6, PI)
	if town.year == 0:                                         # today: a few people, and somebody practising upstairs
		for q: Array in [["today_w", 7.6, -2.4], ["today", 11.8, 2.6], ["today_w", 14.95, -3.0], ["today_w", 14.95, -2.1]]:
			_person(q[0], float(q[1]) - 0.05, way + float(q[2]), 0.0)
	var lo := 5.2
	if Sfx.on:
		var box := Node3D.new()
		add_child(box)
		box.position = at(1.6, mid, lo + 3.0)
		if town.level_name == "":
			Sfx.prepare()
			Sfx.burn(box, "organ", 60.0, -5.0)


## What came later than 1241: the pulpit, the pews, the organ, a confessional
func _furniture(c: Dictionary) -> void:
	var long: float = c["nave"][0]
	var l: float = c["nave"][1]
	var r: float = c["nave"][2]
	var high: float = c["nave"][3]
	var cl: float = c["choir"][2]
	var cr: float = c["choir"][3]
	var mid := (l + r) * 0.5
	var cm := (cl + cr) * 0.5
	var pv := (r - l) * 0.24
	# the pulpit, on the left at the front
	var pu := long - 3.4
	var pw := cl - 0.4 if not c["pillars"] else mid - pv + 1.0
	_round(pu, pw, 0, 0.16, 1.9, OAK, "stone", 8)
	_round(pu, pw, 1.9, 0.35, 0.3, GOLD, "gold", 8, 0.8)
	_round(pu, pw, 2.2, 0.8, 1.0, OAK.lightened(0.05))
	_round(pu, pw, 3.2, 0.86, 0.08, GOLD, "gold")
	_round(pu, pw, 5.0, 1.05, 0.14, OAK)
	_round(pu, pw, 5.14, 0.8, 0.9, GOLD, "gold", 8, 0.05)
	# pews: two blocks, and the way between them
	var way := cm if not c["pillars"] else mid
	for i in int((long - 12.0) / 1.05):
		var u := 6.5 + i * 1.05
		for s: float in [-1.0, 1.0]:
			var reach := (pv - 0.75) if c["pillars"] else minf(way - l, r - way) - 1.7
			var w := reach - 1.3
			var v := way + s * (1.3 + w * 0.5)
			_box(u, v, 0.40, 0.42, w, 0.05, OAK.lightened(0.06))
			_box(u - 0.24, v, 0.0, 0.06, w, 0.95, OAK)
			_box(u + 0.32, v, 0.12, 0.14, w, 0.05, OAK.darkened(0.2))
			for e: float in [-0.5, 0.5]:
				_box(u, v + e * w, 0.0, 0.55, 0.07, 1.02, OAK.darkened(0.1))
	# the organ, over the door
	var lo := 5.2
	_box(1.7, mid, lo, 3.4, r - l - 0.3, 0.25, OAK.darkened(0.1))
	_box(3.35, mid, lo + 0.25, 0.12, r - l - 0.3, 1.0, OAK.lightened(0.04))
	for i in 9:
		_box(3.42, lerpf(l + 1.0, r - 1.0, i / 8.0), lo + 0.4, 0.05, (r - l) / 12.0, 0.7, GOLD.darkened(0.1), "gold")
	for s: float in [l + 1.6, mid - 3.2, mid + 3.2, r - 1.6]:
		_round(3.1, s, 0, 0.13, lo, OAK, "stone", 8)
	_box(1.0, mid, lo + 0.25, 1.3, 7.0, 2.2, OAK)
	for i in 25:
		var s := (i - 12) / 12.0
		var tall := 3.4 + 1.5 * absf(sin(s * PI * 1.5)) + (1.2 if absf(s) < 0.2 or absf(s) > 0.8 else 0.0)
		tall = minf(tall, high - lo - 3.6)
		_round(1.55, mid + s * 3.3, lo + 2.0, 0.06, 0.5, Color(0.78, 0.79, 0.80), "gold", 6, 0.11)
		_round(1.55, mid + s * 3.3, lo + 2.5, 0.11, tall - 0.5, Color(0.80, 0.81, 0.82), "gold", 8)
	for s: float in [-1.0, 0.0, 1.0]:
		_box(1.3, mid + s * 3.35, lo + 2.2, 0.8, 0.3, 5.0 if high > 14.0 else 3.6, OAK.darkened(0.1))
	# a rack of little candles, a font of holy water, a confessional
	for i in 24:
		var lit := absi(hash([long, i])) % 3 != 0
		_round(3.0 + (i % 8) * 0.13, l + 1.1 + (i / 8) * 0.16, 0.75 + (i / 8) * 0.13, 0.03, 0.06, Color(0.75, 0.14, 0.10), "stone", 6)
		if lit:
			_round(3.0 + (i % 8) * 0.13, l + 1.1 + (i / 8) * 0.16, 0.82 + (i / 8) * 0.13, 0.016, 0.05, Color(1.0, 0.72, 0.28), "glow", 5, 0.002)
	_box(3.45, l + 1.25, 0.0, 1.2, 0.6, 0.7, Color(0.10, 0.10, 0.10))
	_lamp(3.4, l + 1.4, 1.5, Color(1.0, 0.62, 0.30), 0.8, 5.0)
	_round(1.2, mid + 2.6, 0, 0.16, 0.8, STONE)
	_round(1.2, mid + 2.6, 0.8, 0.16, 0.3, STONE.lightened(0.1), "stone", 8, 0.42)
	_box(long * 0.55, r - 0.75, 0, 2.6, 1.1, 2.5, OAK.darkened(0.05))
	_box(long * 0.55, r - 1.32, 0.3, 0.8, 0.05, 1.8, Color(0.34, 0.08, 0.10))
	_box(long * 0.55, r - 0.75, 2.5, 2.8, 1.3, 0.18, OAK.lightened(0.05))


## Two leaves in the doorway, hung on its sides, and a pointed stone frame outside
func _build_door(o: Vector3, wide: float, high: float, foot: float, frame := true) -> void:
	var h := high - 0.05
	var y := foot
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.3, high, wide)
	cs.shape = bx
	body.add_child(cs)
	body.transform = Transform3D(Basis(_x, Vector3.UP, _z), o + Vector3.UP * (y + high * 0.5))
	body.collision_layer = 0
	add_child(body)
	var leaves: Array = []
	for s: float in [-1.0, 1.0]:
		var piv := Node3D.new()
		piv.transform = Transform3D(Basis(_x, Vector3.UP, _z), o + _z * s * wide * 0.5 + Vector3.UP * y)
		add_child(piv)
		var hold := Node3D.new()
		piv.add_child(hold)
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.09, h, wide * 0.5 - 0.02)
		b.material = town._paintbox(OAK, 0.8)
		m.mesh = b
		m.position = Vector3(0, h * 0.5, -s * wide * 0.25)
		hold.add_child(m)
		for k in 3:
			var i := MeshInstance3D.new()
			var ib := BoxMesh.new()
			ib.size = Vector3(0.12, 0.07, wide * 0.44)
			ib.material = town._paintbox(Color(0.08, 0.08, 0.08), 0.5, 0.5)
			i.mesh = ib
			i.position = Vector3(0, h * (0.18 + 0.32 * k), -s * wide * 0.24)
			hold.add_child(i)
		hold.rotation.y = -1.75 if s < 0.0 else 1.75
		leaves.append(hold)
	_doors.append([body, leaves[0], leaves[1], o + Vector3.UP * 1.2, 1.0])
	if not frame:
		return
	for s: float in [-1.0, 1.0]:                                # the frame
		for k in 3:
			var p := o - _x * (0.10 + 0.12 * k) + _z * s * (wide * 0.5 + 0.12 + 0.16 * k)
			_bar(p + Vector3.UP * (y - 0.2), p + Vector3.UP * (y + high), 0.10, STONE.lightened(0.08 * k))
	for k in 3:
		var w := wide * 0.5 + 0.12 + 0.16 * k
		for i in 12:
			var q := func(t: float) -> Vector3:
				var s := -1.0 + 2.0 * t
				return o - _x * (0.10 + 0.12 * k) + _z * s * w + Vector3.UP * (y + high + (w * 1.25) * pow(maxf(0.0, 1.0 - pow(absf(s), 1.6)), 0.6))
			_bar(q.call(i / 12.0), q.call((i + 1) / 12.0), 0.10, STONE.lightened(0.08 * k))
	for i in 12:                                               # what's between the frame and the door: a carved panel
		var s0 := -1.0 + 2.0 * i / 12.0
		var s1 := -1.0 + 2.0 * (i + 1) / 12.0
		var w := wide * 0.5 + 0.1
		var t0 := (w * 1.2) * pow(maxf(0.0, 1.0 - pow(absf(s0), 1.6)), 0.6)
		var t1 := (w * 1.2) * pow(maxf(0.0, 1.0 - pow(absf(s1), 1.6)), 0.6)
		var b := o - _x * 0.09 + Vector3.UP * (y + high)
		_quad(b + _z * s0 * w, b + _z * s1 * w, b + _z * s1 * w + Vector3.UP * t1, b + _z * s0 * w + Vector3.UP * t0, STONE.darkened(0.12))
	var cr := o - _x * 0.16 + Vector3.UP * (y + high + 0.25)
	_bar(cr, cr + Vector3.UP * 0.9, 0.05, GOLD, "gold")
	_bar(cr + Vector3.UP * 0.6 - _z * 0.28, cr + Vector3.UP * 0.6 + _z * 0.28, 0.05, GOLD, "gold")


# ------------------------------------------------------------------ all of it
func _begin() -> void:
	for k: String in ["stone", "gold", "glow", "glass", "pane"]:
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		s.set_smooth_group(-1)
		_st[k] = s


func _finish(nm: String, far := 160.0) -> void:
	for k: String in _st:
		var s: SurfaceTool = _st[k]
		s.generate_normals()
		var mesh := s.commit()
		if mesh.get_surface_count() == 0:
			continue
		if k == "glass":
			mesh.surface_set_material(0, _glass_mat)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.85
		match k:
			"gold":
				m.metallic = 0.75
				m.roughness = 0.34
			"pane":
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.roughness = 0.05
				m.metallic_specular = 0.8
			"glow":
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(2.2, 2.2, 2.2)
		if k == "stone":
			mesh.surface_set_material(0, preload("res://scripts/landmarks.gd").built())          # (its grain close to)
		elif k != "glass":
			mesh.surface_set_material(0, m)
		var mi := MeshInstance3D.new()
		mi.name = "%s_%s" % [nm, k]
		mi.mesh = mesh
		mi.visibility_range_end = far
		add_child(mi)
		if k in ["stone", "pane"]:
			var body := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var sh := mesh.create_trimesh_shape()
			sh.backface_collision = true
			cs.shape = sh
			body.add_child(cs)
			add_child(body)


func build() -> void:
	# coloured glass lit from behind: the colours are the corners', the light is the day's
	_glass_mat.shader = preload("res://scripts/data/made.gd").shader("glass")
	for k: String in CHURCHES:
		_begin()
		_church(k)
		_finish(k)
	if Chapel.stands(town.year):
		_begin()
		Chapel.inside(self)
		_build_door(at(-0.30, 0.0, 0.0), 1.56, 2.56, 0.0, false)
		_finish("chapel")
		_begin()
		Chapel.front(self)
		_finish("chapel_front", 1200.0)                       # (you see its spire from the bridge)
	if shops_open(town.year):
		_begin()
		for k: String in SHOPS:
			_shop(k)
		_finish("shops")
		_begin()
		_brewhouse()
		_finish("brewery")


func _brewhouse() -> void:
	var c := brew_plan()
	var o2: Vector2 = c["o"]
	_x = Vector3(c["x"].x, 0, c["x"].y)
	_z = Vector3(c["al"].x, 0, c["al"].y)
	var half: float = BREWERY["half"]
	var deep: float = BREWERY["deep"]
	var high: float = BREWERY["high"]
	var y := -99.0
	for i in 8:
		for j in 9:
			var p: Vector3 = _x * (0.2 + i * 1.8) + _z * lerpf(-half, half, j / 8.0)
			y = maxf(y, town.height(o2.x + p.x, o2.y + p.z))
	_brew_y = y + 0.03
	_o = Vector3(o2.x, _brew_y, o2.y)
	var copper := Color(0.80, 0.42, 0.22)
	var brick := Color(0.56, 0.29, 0.20)
	var white := Color(0.86, 0.83, 0.75)
	var iron := Color(0.16, 0.17, 0.18)
	for i in 13:                                             # red and cream tiles, with a gutter down the middle
		for j in 18:
			var u0 := deep * i / 13.0
			var v0 := lerpf(-half, half, j / 18.0)
			_quad(at(u0, v0, 0), at(u0 + deep / 13.0, v0, 0), at(u0 + deep / 13.0, v0 + 1.0, 0), at(u0, v0 + 1.0, 0), (Color(0.46, 0.20, 0.14) if (i + j) % 2 == 0 else Color(0.74, 0.68, 0.56)).darkened(0.04 * float(absi(hash([i, j])) % 4)))
	for q: Array in [[Vector2(0.3, -half), Vector2(deep, -half)], [Vector2(0.3, half), Vector2(deep, half)], [Vector2(deep, -half), Vector2(deep, half)], [Vector2(0.34, -half), Vector2(0.34, -1.4)], [Vector2(0.34, 1.4), Vector2(0.34, half)]]:
		_wall(q[0], q[1], 1.7, Color(0.62, 0.72, 0.68))        # tiles to shoulder height, and whitewash over them
		_wall(q[0], q[1], high + 0.5, white, 1.7)
	_wall(Vector2(0.34, -1.4), Vector2(0.34, 1.4), high, white, 3.4)
	for k in 4:                                              # flat brick vaults on iron beams
		var u0 := deep * k / 4.0
		for i in 6:
			var a := float(i) / 6.0
			var b := float(i + 1) / 6.0
			_quad(at(u0 + deep * a / 4.0, -half, high + 0.45 * sin(PI * a)), at(u0 + deep * b / 4.0, -half, high + 0.45 * sin(PI * b)), at(u0 + deep * b / 4.0, half, high + 0.45 * sin(PI * b)), at(u0 + deep * a / 4.0, half, high + 0.45 * sin(PI * a)), brick.darkened(0.06 * float(i % 2)))
		if k > 0:
			_box(u0, 0, high - 0.16, 0.18, half * 2.0, 0.2, iron)
			for v: float in [-2.6, 2.6]:
				_round(u0, v, 0.0, 0.11, high - 0.16, iron, "stone", 10)
				_round(u0, v, high - 0.5, 0.11, 0.34, iron, "stone", 10, 0.26)
	for s: float in [-1.0, 1.0]:                             # the thickness of the wall, and two oak leaves standing open
		_quad(at(0.0, s * 1.4, -0.6), at(0.34, s * 1.4, -0.6), at(0.34, s * 1.4, 3.4), at(0.0, s * 1.4, 3.4), white.darkened(0.15))
		_box(1.05, s * 1.37, 0.03, 1.3, 0.09, 3.2, OAK)
		for yy: float in [0.5, 1.7, 2.8]:
			_box(1.05, s * 1.30, yy, 1.25, 0.03, 0.09, iron)
	_quad(at(0.0, -1.4, 3.4), at(0.34, -1.4, 3.4), at(0.34, 1.4, 3.4), at(0.0, 1.4, 3.4), white.darkened(0.2))
	var d: Vector2 = c["door"]
	var g: float = town.height(d.x - _x.x * 1.6, d.y - _x.z * 1.6) - _o.y + 0.02
	_quad(at(-2.4, -1.5, g - 0.03), at(0.05, -1.5, 0.0), at(0.05, 1.5, 0.0), at(-2.4, 1.5, g - 0.03), STONE)
	# outside: the sign, with a copper lamp either side
	_box(-0.10, 0, 3.75, 0.12, 6.4, 0.78, Color(0.10, 0.16, 0.12))
	for q: Array in [[3.72, 0.06], [4.50, 0.06]]:
		_box(-0.13, 0, q[0], 0.12, 6.5, q[1], GOLD, "gold")
	_label(BREWERY["sign"], at(-0.18, -0.35, 4.13), 0.0082, Color(1.0, 0.86, 0.50), 64)
	_label("1567", at(-0.18, 2.75, 4.13), 0.0050, Color(0.95, 0.90, 0.76), 64)
	for s: float in [-1.0, 1.0]:
		_bar(at(0.0, s * 2.0, 2.9), at(-0.45, s * 2.0, 3.0), 0.025, iron)
		_round(-0.45, s * 2.0, 2.52, 0.10, 0.30, copper, "gold", 8, 0.14)
		_round(-0.45, s * 2.0, 2.42, 0.07, 0.12, Color(1.0, 0.80, 0.46), "glow", 8)
		for i in 3:                                          # barrels by the door
			_cask(-0.75 - 0.05 * i, s * (2.7 + 0.8 * i), g - 0.05, 0.36, 0.95)
	# two copper kettles on brick, their necks going up through the vault
	for s: float in [-1.0, 1.0]:
		var u := 9.4
		var v := 4.9 * s
		_round(u, v, 0.0, 1.95, 0.85, brick, "stone", 20)
		_round(u, v, 0.85, 1.98, 0.08, STONE, "stone", 20)
		var last := [1.60, 0.93]
		for q: Array in [[1.86, 1.35], [1.95, 1.80], [1.88, 2.25], [1.55, 2.75], [0.98, 3.15], [0.50, 3.45], [0.34, 3.80], [0.30, 6.5]]:
			_round(u, v, last[1], last[0], float(q[1]) - float(last[1]), copper.lightened(0.05 * float(int(q[1] * 10.0) % 3)), "gold", 24, q[0])
			last = q
		for yy: float in [1.36, 2.26]:                       # riveted bands
			_ring(at(u, v, yy), 1.92, 0.0, TAU, copper.darkened(0.25), "gold")
		_box(u - 1.72, v, 1.75, 0.30, 0.72, 0.72, copper.darkened(0.15), "gold", 0.0)          # a little door to look in by, and the glow
		_box(u - 1.90, v, 1.86, 0.03, 0.46, 0.48, Color(1.0, 0.62, 0.22), "glow")
		_box(u - 2.02, v - 0.55, 0.0, 0.05, 0.05, 1.5, iron)                                       # and the thermometer
		_round(u - 2.02, v - 0.55, 1.5, 0.12, 0.05, GOLD, "gold", 10)
		_lamp(u - 2.6, v, 2.2, Color(1.0, 0.62, 0.30), 1.5, 6.0)
	_bar(at(9.4, -3.1, 2.4), at(9.4, 3.1, 2.4), 0.09, copper, "gold")                        # pipes from one to the other, and off to the vats
	_bar(at(11.0, -4.9, 2.9), at(12.5, -4.9, 3.6), 0.08, copper, "gold")
	_bar(at(12.4, -8.8, 3.6), at(12.4, 8.8, 3.6), 0.08, copper, "gold")
	_bar(at(7.6, -5.4, 1.3), at(3.6, -6.4, 1.3), 0.07, copper, "gold")
	for i in 5:
		_round(12.35, -3.6 + i * 1.8, 3.7, 0.16, 0.03, Color(0.70, 0.10, 0.08), "stone", 10)          # taps like little wheels
	# open vats, with the foam standing on them
	for q: Array in [[3.0, -6.6, 1.35], [6.0, -7.6, 1.05]]:
		_round(q[0], q[1], 0.0, q[2], 1.15, OAK.lightened(0.12), "stone", 18, float(q[2]) * 0.96)
		for yy: float in [0.2, 0.85]:
			_round(q[0], q[1], yy, float(q[2]) + 0.02, 0.07, iron, "stone", 18)
		_round(q[0], q[1], 1.10, float(q[2]) * 0.90, 0.09, Color(0.95, 0.91, 0.78), "stone", 14, float(q[2]) * 0.6)
		for i in 9:
			var a := TAU * i / 9.0
			_ball(float(q[0]) + cos(a) * float(q[2]) * 0.55, float(q[1]) + sin(a) * float(q[2]) * 0.55, 1.20, 0.16 + 0.05 * float(i % 3), Color(0.96, 0.93, 0.82))
	# the bar: oak, brass taps, glasses
	_box(3.4, 6.0, 0.0, 0.75, 4.2, 1.02, OAK)
	_box(3.4, 6.0, 1.02, 0.95, 4.4, 0.07, OAK.lightened(0.18))
	for i in 5:
		_box(3.01, 4.35 + i * 0.83, 0.16, 0.03, 0.62, 0.7, OAK.lightened(0.08))
	for i in 3:
		_round(3.5, 5.2 + i * 0.45, 1.09, 0.045, 0.36, GOLD, "gold", 8)
		_box(3.36, 5.2 + i * 0.45, 1.36, 0.22, 0.04, 0.04, GOLD, "gold")
		_box(3.5, 5.2 + i * 0.45, 1.45, 0.05, 0.05, 0.20, [Color(0.75, 0.10, 0.08), Color(0.90, 0.88, 0.80), Color(0.86, 0.60, 0.14)][i])
	for i in 7:                                              # some are full
		_round(3.25 + 0.2 * float(i % 2), 7.0 + 0.16 * i, 1.09, 0.042, 0.16, Color(0.88, 0.56, 0.12) if i % 3 != 2 else Color(0.80, 0.86, 0.88), "stone", 8, 0.050)
		if i % 3 != 2:
			_round(3.25 + 0.2 * float(i % 2), 7.0 + 0.16 * i, 1.25, 0.050, 0.035, Color(0.97, 0.95, 0.90), "stone", 8)
	for b in 3:                                              # shelves of bottles on the wall behind
		_box(4.9, half - 0.18, 1.2 + b * 0.5, 2.4, 0.26, 0.04, OAK.lightened(0.1))
		for i in 13:
			_round(3.85 + i * 0.175, half - 0.2, 1.24 + b * 0.5, 0.035, 0.18, [Color(0.28, 0.16, 0.06), Color(0.16, 0.26, 0.12)][(i + b) % 2], "stone", 7, 0.032)
			_round(3.85 + i * 0.175, half - 0.2, 1.42 + b * 0.5, 0.030, 0.08, [Color(0.28, 0.16, 0.06), Color(0.16, 0.26, 0.12)][(i + b) % 2], "stone", 7, 0.013)
	_person("brewer", 4.4, 5.6, PI)
	for q: Array in [[8.0, 8.2, 2], [11.0, 8.2, 2], [11.6, -8.2, 3]]:          # oak barrels, one on another
		for i in 2:
			for j in int(q[2]):
				_cask(float(q[0]) + (i - 0.5) * 0.85, q[1], j * 0.98, 0.38, 0.96)
	# the way down: an old door in the back wall
	_box(deep - 0.12, 0, 0.0, 0.2, 2.3, 3.0, STONE)
	_box(deep - 0.24, 0, 0.0, 0.1, 1.7, 2.6, OAK.darkened(0.25))
	for yy: float in [0.45, 1.3, 2.15]:
		_box(deep - 0.31, 0, yy, 0.04, 1.6, 0.11, iron)
	_round(deep - 0.33, 0.6, 1.15, 0.07, 0.05, GOLD, "gold", 8)
	_label("PIWNICA", at(deep - 0.30, 0, 3.25), 0.0042, Color(0.90, 0.86, 0.74), 64)
	for q: Array in [[4.0, 5.6, 4.0, 1.7, 9.0], [4.0, -5.0, 4.4, 1.4, 9.0], [9.4, 0.0, 4.6, 1.5, 9.0]]:
		_bar(at(q[0], q[1], high), at(q[0], q[1], q[2]), 0.015, iron)
		_round(q[0], q[1], float(q[2]) - 0.1, 0.30, 0.22, Color(0.12, 0.26, 0.20), "stone", 14, 0.05)
		_round(q[0], q[1], float(q[2]) - 0.18, 0.09, 0.10, Color(1.0, 0.85, 0.58), "glow", 8)
		_lamp(q[0], q[1], float(q[2]) - 0.4, Color(1.0, 0.80, 0.52), q[3], q[4])


## A barrel standing up: staves, a belly, hoops
func _cask(u: float, v: float, y: float, r: float, h: float) -> void:
	_round(u, v, y, r * 0.84, h * 0.5, OAK.lightened(0.10), "stone", 14, r)
	_round(u, v, y + h * 0.5, r, h * 0.5, OAK.lightened(0.14), "stone", 14, r * 0.84)
	for k: float in [0.10, 0.34, 0.62, 0.86]:
		_round(u, v, y + h * k, lerpf(r * 0.84, r, 1.0 - absf(k - 0.48) * 1.9) + 0.015, 0.045, Color(0.17, 0.17, 0.18), "stone", 14)


# ------------------------------------------------------------------ the shops
## Where a shop is, from its house's front: the arches are where walls.gdshader draws them (3.7 m or a bit more each)
static func shop_plan(k: String) -> Dictionary:
	var h: Dictionary = SHOPS[k]
	var a: Vector2 = h["wall"][0]
	var b: Vector2 = h["wall"][1]
	var al := (b - a).normalized()
	var step := a.distance_to(b) / maxf(1.0, floorf(a.distance_to(b) / 3.7))
	var i: int = h["arches"]
	return {"deep": float(h.get("deep", 7.3)), "o": a + al * step * (i + 1), "al": al, "x": Vector2(al.y, -al.x), "step": step, "door": a + al * step * (i + 0.5 + float(h["door"])), "window": a + al * step * (i + 1.5 - float(h["door"]))}


static func shops_open(year: int) -> bool:
	return year in [0, 1981, 1983, 2026, 2027, 2032]


func _shop(k: String) -> void:
	var h: Dictionary = SHOPS[k]
	var c := shop_plan(k)
	_x = Vector3(c["x"].x, 0, c["x"].y)
	_z = Vector3(-_x.z, 0, _x.x)
	var o2: Vector2 = c["o"]
	var half: float = float(c["step"]) - (0.75 if k in ["pharmacy", "restaurant"] else 0.2)          # (the pharmacy's house gets narrower at the back)
	var sign_ := 1.0 if (c["door"] - o2).dot(Vector2(_z.x, _z.z)) > 0.0 else -1.0
	var dv: float = sign_ * float(c["step"]) * 0.5                 # the door's arch, and the window's
	var y := -99.0
	for i in 6:
		for j in 5:
			var p: Vector3 = _x * (0.2 + i * (float(c["deep"]) - 0.3) * 0.2) + _z * lerpf(-half, half, j / 4.0)
			y = maxf(y, town.height(o2.x + p.x, o2.y + p.z))
	_o = Vector3(o2.x, y + 0.03, o2.y)
	var bare: bool = town.year == 1981                        # martial law: the shelves are empty, but for vinegar
	var high := 3.55
	var deep: float = c["deep"]
	var wall: Color = h["wall_col"]
	var wood: Color = h["wood"]
	var plaster := Color(0.80, 0.74, 0.62)
	# floor, ceiling, walls
	var tiles: bool = h["tiles"]
	for i in 12:
		for j in (12 if tiles else 24):
			var n := 12.0 if tiles else 24.0
			var col := (Color(0.80, 0.78, 0.72) if (i + j) % 2 == 0 else Color(0.36, 0.38, 0.40)) if tiles else Color(0.42, 0.27, 0.15).darkened(0.05 * float(absi(hash([i / 3, j])) % 5))
			_quad(at(deep * i / 12.0, lerpf(-half, half, j / n), 0), at(deep * (i + 1) / 12.0, lerpf(-half, half, j / n), 0), at(deep * (i + 1) / 12.0, lerpf(-half, half, (j + 1) / n), 0), at(deep * i / 12.0, lerpf(-half, half, (j + 1) / n), 0), col)
	_quad(at(0.1, -half, high), at(deep, -half, high), at(deep, half, high), at(0.1, half, high), Color(0.90, 0.88, 0.84))
	_wall(Vector2(0.3, -half), Vector2(deep, -half), high, wall)
	_wall(Vector2(0.3, half), Vector2(deep, half), high, wall)
	_wall(Vector2(deep, -half), Vector2(deep, half), high, wall)
	var gap := 1.27
	var a0 := minf(dv, -dv)
	for q: Array in [[-half, a0 - gap], [a0 + gap, -a0 - gap], [-a0 + gap, half]]:
		_wall(Vector2(0.34, q[0]), Vector2(0.34, q[1]), high, wall)
	for v: float in [dv, -dv]:
		_wall(Vector2(0.34, v - gap), Vector2(0.34, v + gap), high, wall, 3.24)
		for s: float in [-1.0, 1.0]:                             # the thickness of the wall
			_quad(at(0.0, v + s * gap, -0.6), at(0.34, v + s * gap, -0.6), at(0.34, v + s * gap, 3.24), at(0.0, v + s * gap, 3.24), plaster.darkened(0.15))
		_quad(at(0.0, v - gap, 3.24), at(0.34, v - gap, 3.24), at(0.34, v + gap, 3.24), at(0.0, v + gap, 3.24), plaster.darkened(0.2))
		for i in 12:                                             # what's left of the wall round the arch, and its edge
			var p0 := at(-0.02, v - cos(PI * i / 12.0) * gap, 1.95 + sin(PI * i / 12.0) * 1.27)
			var p1 := at(-0.02, v - cos(PI * (i + 1) / 12.0) * gap, 1.95 + sin(PI * (i + 1) / 12.0) * 1.27)
			_quad(p0, p1, Vector3(p1.x, _o.y + 3.36, p1.z), Vector3(p0.x, _o.y + 3.36, p0.z), plaster)
			_bar(p0, p1, 0.06, plaster.lightened(0.15))
		for s: float in [-1.0, 1.0]:
			_bar(at(-0.02, v + s * gap, -0.4), at(-0.02, v + s * gap, 1.95), 0.06, plaster.lightened(0.15))
	# the way in, and the open door
	var d: Vector2 = c["door"]
	var g: float = town.height(d.x - _x.x * 0.7, d.y - _x.z * 0.7) - _o.y + 0.02
	_quad(at(-1.2, dv - 1.2, g - 0.03), at(0.05, dv - 1.2, 0.0), at(0.05, dv + 1.2, 0.0), at(-1.2, dv + 1.2, g - 0.03), STONE)
	var hinge := dv + sign_ * (gap - 0.03)
	for q: Array in [[0.02, 0.12], [2.2, 0.12], [0.8, 0.06]]:
		_box(0.95, hinge, q[0], 1.2, 0.05, q[1], wood)
	for u: float in [0.38, 1.52]:
		_box(u, hinge, 0.02, 0.1, 0.05, 2.3, wood)
	_quad(at(0.38, hinge, 0.1), at(1.5, hinge, 0.1), at(1.5, hinge, 2.25), at(0.38, hinge, 2.25), Color(0.7, 0.85, 0.9, 0.16), "pane")
	_box(0.18, dv, 2.32, 0.06, gap * 2.0, 0.08, wood)                    # over the door: a bar and glass
	_quad(at(0.18, dv - gap, 2.4), at(0.18, dv + gap, 2.4), at(0.18, dv + gap, 3.24), at(0.18, dv - gap, 3.24), Color(0.7, 0.85, 0.9, 0.16), "pane")
	# the window
	_quad(at(0.0, -dv - gap, -0.6), at(0.0, -dv + gap, -0.6), at(0.0, -dv + gap, 0.62), at(0.0, -dv - gap, 0.62), plaster.darkened(0.08))
	_box(0.55, -dv, 0.0, 1.0, gap * 2.0, 0.62, wood)
	_quad(at(0.12, -dv - gap, 0.62), at(0.12, -dv + gap, 0.62), at(0.12, -dv + gap, 3.24), at(0.12, -dv - gap, 3.24), Color(0.7, 0.85, 0.9, 0.14), "pane")
	for s: float in [-0.45, 0.45]:
		_box(0.12, -dv + s * gap, 0.62, 0.06, 0.06, 2.6, wood)
	_box(0.12, -dv, 2.25, 0.06, gap * 2.0, 0.06, wood)
	for i in 9:
		if not bare or i % 4 == 1:
			_ware("vinegar" if bare else k, 0.42 + 0.3 * float(i % 2), -dv + (i - 4) * 0.27, 0.62, i)
	# its name, over the arches; and a striped awning over the window
	_box(-0.09, 0, 3.38, 0.10, float(c["step"]) * 1.5, 0.50, (h["awning"] as Color).darkened(0.55))
	_label(h["sign"], at(-0.16, 0, 3.63), 0.0062, Color(1.0, 0.88, 0.55), 64)
	if town.year != 1981 and k != "home":
		for i in 10:
			var v0 := -dv + (i - 5) * 0.29
			_quad(at(-0.05, v0, 3.2), at(-0.05, v0 + 0.29, 3.2), at(-1.05, v0 + 0.29, 2.62), at(-1.05, v0, 2.62), h["awning"] if i % 2 == 0 else Color(0.94, 0.92, 0.88))
			_quad(at(-1.05, v0, 2.62), at(-1.05, v0 + 0.29, 2.62), at(-1.05, v0 + 0.29, 2.44), at(-1.05, v0, 2.44), h["awning"] if i % 2 == 0 else Color(0.94, 0.92, 0.88))
	if k == "home":
		_my_house(sign_, half, deep, dv, high, wood)
		return
	# the counter, with somebody behind it
	var cu := deep - 2.4
	_box(cu, sign_ * 0.45, 0.0, 0.7, half * 2.0 - 0.95, 0.95, wood)
	_box(cu, sign_ * 0.45, 0.95, 0.82, half * 2.0 - 0.85, 0.06, wood.lightened(0.18))
	for i in 6:
		_box(cu - 0.36, sign_ * 0.45 + (i - 2.5) * (half * 2.0 - 1.1) / 6.0, 0.12, 0.03, (half * 2.0 - 1.1) / 6.0 - 0.14, 0.7, wood.lightened(0.07))
	_box(cu, dv, 1.01, 0.36, 0.42, 0.24, Color(0.20, 0.20, 0.22))                  # the till
	_box(cu + 0.1, dv, 1.25, 0.05, 0.34, 0.2, Color(0.12, 0.13, 0.14))
	for i in 7:
		if not bare:
			_ware(k, cu, -dv + (i - 3) * 0.33, 1.01, i + 40)
	_person("today_w" if k in ["bakery", "milkbar", "pharmacy", "restaurant"] else "today", cu + 1.0, 0.2 * sign_, PI)
	# shelves behind the counter
	for b in 4:
		var yy := 0.75 + b * 0.62
		_box(deep - 0.22, 0, yy, 0.42, half * 1.8, 0.04, wood.lightened(0.1))
		var n := int(half * 1.8 / 0.26)
		for i in n:
			if absi(hash([k, b, i])) % (9 if not bare else 5) != 0 and (not bare or i % 3 == 0):
				_ware("vinegar" if bare else k, deep - 0.24, (i - n * 0.5 + 0.5) * 0.26, yy + 0.04, i + b * 31)
	for s: float in [-1.0, 0.0, 1.0]:
		_box(deep - 0.22, s * half * 0.9, 0.0, 0.42, 0.05, 2.9, wood)
	var side := -sign_ * (half - 0.2)                              # and along the wall by the window
	if k == "milkbar":
		_box(deep - 0.5, dv * 0.9, 1.75, 0.05, 1.9, 1.6, Color(0.10, 0.17, 0.15))
		_label("PIEROGI RUSKIE\nŻUREK Z JAJKIEM\nBIGOS\nKLUSKI ŚLĄSKIE\nKOMPOT" if not bare else "HERBATA\nOCET", at(deep - 0.56, dv * 0.9, 2.55), 0.0036, Color(0.95, 0.95, 0.90), 48, 0.0)
		for q: Array in [[2.0, -dv * 1.15], [3.5, -dv * 1.15], [2.9, dv * 0.35]]:
			_round(q[0], q[1], 0.0, 0.05, 0.72, Color(0.25, 0.25, 0.27))
			_round(q[0], q[1], 0.72, 0.40, 0.04, Color(0.85, 0.83, 0.78), "stone", 12)
			_box(q[0], q[1], 0.755, 0.42, 0.42, 0.008, Color(0.75, 0.15, 0.15))
			if not bare:
				_ware(k, q[0], q[1], 0.765, 3)
			for e: float in [-0.62, 0.62]:
				_round(q[0], q[1] + e, 0.0, 0.03, 0.44, Color(0.25, 0.25, 0.27))
				_round(q[0], q[1] + e, 0.44, 0.17, 0.05, wood.lightened(0.2))
		if town.year == 0:
			_sits("today_w", 2.0, -dv * 1.15 + 0.64, PI * 0.5, 0.49).snack()
			_sits("today", 2.0, -dv * 1.15 - 0.64, -PI * 0.5, 0.49).snack()
			_sits("today_w", 3.5, -dv * 1.15 + 0.64, PI * 0.5, 0.49).snack()
			_sits("today", 2.9, dv * 0.35 - 0.64, -PI * 0.5, 0.49).snack()
			for i in 12:                                       # and those who couldn't get a table, out on the square
				_person("today" if i % 2 == 0 else "today_w", -2.6 - 1.15 * float(i % 3), -dv * 0.4 + (i - 5.5) * 0.62, PI * 0.5 * float(i % 4) + 0.4, -1.0).snack()
	elif k in ["pub", "restaurant"]:
		_tavern(k, sign_, half, deep, dv, wood, bare)
	else:
		for b in 4:
			var yy := 0.35 + b * 0.62
			_box(2.7, side, yy, 2.8, 0.38, 0.04, wood.lightened(0.1))
			for i in 10:
				if absi(hash([k, b, i, 7])) % (9 if not bare else 4) != 0 and (not bare or i % 3 == 0):
					_ware("vinegar" if bare else k, 1.45 + i * 0.275, side, yy + 0.04, i + b * 17 + 5, true)
		for u: float in [1.3, 2.7, 4.1]:
			_box(u, side, 0.0, 0.05, 0.38, 2.55, wood)
	if k == "deli" and not bare:                                 # sausages on a rail
		_bar(at(deep - 0.75, -half * 0.8, 2.75), at(deep - 0.75, half * 0.8, 2.75), 0.018, Color(0.6, 0.6, 0.62), "gold")
		for i in 22:
			var v := lerpf(-half * 0.78, half * 0.78, i / 21.0)
			var l := 0.35 + 0.25 * float(absi(hash([i, 3])) % 3) * 0.5
			_bar(at(deep - 0.75, v, 2.75), at(deep - 0.75, v, 2.75 - l), 0.028 if i % 3 != 0 else 0.05, Color(0.42, 0.13, 0.09) if i % 3 != 0 else Color(0.52, 0.22, 0.15))
	if k == "army" and not bare:                                 # coats on a rail, the red and white over the counter
		_bar(at(1.4, side + sign_ * 0.62, 1.75), at(3.9, side + sign_ * 0.62, 1.75), 0.02, Color(0.3, 0.3, 0.32), "gold")
		for u: float in [1.4, 3.9]:
			_bar(at(u, side + sign_ * 0.62, 0.0), at(u, side + sign_ * 0.62, 1.75), 0.02, Color(0.3, 0.3, 0.32), "gold")
		for i in 9:
			_round(1.65 + i * 0.25, side + sign_ * 0.62, 0.75, 0.13, 0.95, [Color(0.27, 0.30, 0.18), Color(0.34, 0.32, 0.22), Color(0.22, 0.24, 0.20)][i % 3], "stone", 6, 0.08)
	for v: float in [-half * 0.5, half * 0.5] if not k in ["pub", "restaurant"] else []:
		_round(2.9, v, high - 0.55, 0.22, 0.18, Color(0.95, 0.93, 0.88), "stone", 10, 0.06)
		_bar(at(2.9, v, high - 0.4), at(2.9, v, high), 0.012, Color(0.1, 0.1, 0.1))
		_ball(2.9, v, high - 0.58, 0.07, Color(1.0, 0.86, 0.60), "glow")
	_lamp(3.4, 0, high - 0.8, Color(1.0, 0.86, 0.66), 1.7, 8.0)
	if deep > 8.0:
		_lamp(7.6, 0, high - 0.8, Color(1.0, 0.82, 0.58), 1.7, 8.0)


# ------------------------------------------------------------------ your house
const Relics := preload("res://scripts/data/relics.gd")
const Extras := preload("res://scripts/extras.gd")
const Arms := preload("res://scripts/arms.gd")
var _bays := {}                       # level -> in front of its place on the wall
var _with_mark: Label3D
var _bay_mark := {}

## Sixteen places along the walls, one for each age of the story: the thing you found there under glass, the weapon you brought home over it. The more ages you've finished, the more of a home it is
func _my_house(sign_: float, half: float, deep: float, dv: float, high: float, wood: Color) -> void:
	var ages: Array = Relics.OF.keys()
	var won: int = ages.filter(func(k: String) -> bool: return (Profile.data["levels"].get(k, {}) as Dictionary).has("won")).size()
	var cream := Color(0.93, 0.90, 0.82)
	for v: float in [-half + 0.03, half - 0.03]:
		_box(deep * 0.5 + 0.2, v, 0.0, deep - 0.6, 0.05, 1.05, wood)
	_box(deep - 0.03, 0, 0.0, 0.05, half * 2.0, 1.05, wood)
	for i in 5:
		_box(0.9 + i * 2.1, 0, 3.32, 0.20, half * 2.0, 0.22, wood)
	for i in ages.size():
		var k: String = ages[i]
		var u := 2.20 + 1.45 * float(i % 5)                       # five down one side, five along the back, five up the other
		var v := (half - 0.42) * sign_ * (1.0 if i < 5 else -1.0)
		var out := Vector2(0, -signf(v))                          # which way the place looks: [into the room, along u; along v]
		if i >= 5 and i < 11:
			u = deep - 0.42
			v = (half - 1.95) * sign_ * (1.0 - 0.4 * float(i - 5))
			out = Vector2(-1, 0)
		elif i >= 11:
			u = 2.20 + 1.45 * float(15 - i)
		var back := out * -0.36
		var year: String = str(town.LEVELS[k][0]) if town.LEVELS.has(k) else ""
		var got: bool = Relics.found().has(k)
		var done: bool = (Profile.data["levels"].get(k, {}) as Dictionary).has("won")
		_box(u, v, 0.0, 0.50, 0.50, 0.90, wood.lightened(0.10))
		_box(u, v, 0.90, 0.58, 0.58, 0.05, wood.lightened(0.24) if got else wood)
		_box(u + back.x, v + back.y, 1.62, 0.05 if out.x != 0.0 else 1.30, 1.10 if out.x != 0.0 else 0.05, 0.92, Color(0.52, 0.12, 0.13) if done else Color(0.42, 0.37, 0.30))          # a board on the wall: red cloth once you've been there and won
		var turn := atan2(-_x.x * out.x - _z.x * out.y, -_x.z * out.x - _z.z * out.y) + PI
		var l := _sign_at(year, at(u + back.x + out.x * 0.05, v + back.y + out.y * 0.05, 2.38), 0.0034, Color(1.0, 0.86, 0.50) if done else Color(0.75, 0.70, 0.62), turn)
		l.outline_size = 6
		if got:
			var m: Node3D = preload("res://scripts/relics.gd").model(k)
			add_child(m)
			m.position = at(u, v, 0.955)
			m.rotation.y = turn
			for s: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:                     # under glass
				var a := s * 0.27
				var b := Vector2(-s.y, s.x) * 0.27
				_quad(at(u + a.x - b.x, v + a.y - b.y, 0.95), at(u + a.x + b.x, v + a.y + b.y, 0.95), at(u + a.x + b.x, v + a.y + b.y, 1.45), at(u + a.x - b.x, v + a.y - b.y, 1.45), Color(0.75, 0.88, 0.92, 0.10), "pane")
		var kept: Variant = Profile.data["kept"].get(k)
		if typeof(kept) == TYPE_DICTIONARY and Extras.index(str(kept.get("id", ""))) >= 0:
			_hang(str(kept["id"]), at(u + back.x + out.x * 0.10, v + back.y + out.y * 0.10, 1.98), (_x * out.y - _z * out.x) * -1.0, _x * out.x + _z * out.y)
			var mark := _sign_at(Words.of("GOES WITH YOU"), at(u + back.x + out.x * 0.12, v + back.y + out.y * 0.12, 1.70), 0.0022, Color(1.0, 0.92, 0.62), turn)
			mark.outline_size = 8
			mark.visible = str(Profile.data["with"]) == k
			_bay_mark[k] = mark
		if got or typeof(kept) == TYPE_DICTIONARY:
			_bays[k] = at(u + out.x * 0.95, v + out.y * 0.95, 0.0)
	for i in 3:                                                   # lamps along the middle
		var u := 2.4 + i * 3.0
		_round(u, 0, high - 0.72, 0.26, 0.20, Color(0.86, 0.70, 0.42), "stone", 10, 0.07)
		_bar(at(u, 0, high - 0.55), at(u, 0, high), 0.012, Color(0.1, 0.1, 0.1))
		_ball(u, 0, high - 0.72, 0.07, Color(1.0, 0.86, 0.60), "glow")
	_lamp(3.0, 0, high - 0.85, Color(1.0, 0.87, 0.68), 1.7, 8.5)
	_lamp(7.6, 0, high - 0.85, Color(1.0, 0.87, 0.68), 1.7, 8.5)
	# and in the middle, as you go on
	var pu := 5.4
	if won >= 1:                                                  # a rug
		_box(pu, 0, 0.0, 4.2, 2.6, 0.012, Color(0.50, 0.10, 0.12))
		_box(pu, 0, 0.012, 3.8, 2.2, 0.004, Color(0.82, 0.70, 0.46))
		_box(pu, 0, 0.016, 3.6, 2.0, 0.004, Color(0.36, 0.09, 0.13))
	if won >= 2:                                                  # a table, chairs, supper
		_box(pu, 0, 0.72, 2.2, 0.95, 0.06, wood.lightened(0.2))
		for q: Vector2 in [Vector2(-0.95, -0.36), Vector2(0.95, -0.36), Vector2(-0.95, 0.36), Vector2(0.95, 0.36)]:
			_box(pu + q.x, q.y, 0.0, 0.08, 0.08, 0.72, wood)
		for q: Vector2 in [Vector2(-0.55, -0.85), Vector2(0.55, -0.85), Vector2(-0.55, 0.85), Vector2(0.55, 0.85)]:
			_box(pu + q.x, q.y, 0.42, 0.42, 0.42, 0.05, wood.lightened(0.1))
			_box(pu + q.x, q.y + signf(q.y) * 0.20, 0.47, 0.42, 0.05, 0.55, wood.lightened(0.05))
			for f: Vector2 in [Vector2(-0.17, -0.17), Vector2(0.17, -0.17), Vector2(-0.17, 0.17), Vector2(0.17, 0.17)]:
				_box(pu + q.x + f.x, q.y + f.y, 0.0, 0.05, 0.05, 0.42, wood)
		_round(pu - 0.5, 0, 0.78, 0.13, 0.08, Color(0.62, 0.36, 0.15), "stone", 10, 0.09)
	if won >= 4:                                                  # pierogi, candles, mugs
		for i in 2:
			_round(pu + 0.15 + 0.5 * i, 0, 0.78, 0.045, 0.03, GOLD, "gold", 8)
			_round(pu + 0.15 + 0.5 * i, 0, 0.81, 0.018, 0.22, cream, "stone", 6)
			_ball(pu + 0.15 + 0.5 * i, 0, 1.055, 0.022, Color(1.0, 0.80, 0.42), "glow")
			_mug(pu - 0.9 + 1.7 * i, 0.28, 0.78)
		_round(pu + 0.40, 0.25, 0.78, 0.20, 0.02, Color(0.95, 0.95, 0.93), "stone", 12, 0.23)
		for q in 7:
			_ball(pu + 0.40 + cos(q * 0.9) * 0.11, 0.25 + sin(q * 0.9) * 0.11, 0.825, 0.05, Color(0.93, 0.87, 0.70))
	if won >= 6:                                                  # company
		_sits("today_w", pu - 0.55, 0.83, PI * 0.5, 0.47).snack()
		_sits("today", pu + 0.55, -0.83, -PI * 0.5, 0.47)
	if won >= 8:                                                  # flowers by the window, a flag by the door
		_box(1.0, -dv, 0.62, 0.7, 1.7, 0.10, Color(0.45, 0.28, 0.17))
		for i in 6:
			_flowers(0.9 + 0.15 * float(i % 2), -dv - 0.65 + 0.26 * i, 0.72)
		_bar(at(0.62, 0.0, 0.0), at(0.62, 0.0, 2.9), 0.022, GOLD, "gold")
		_box(1.05, 0.0, 2.40, 0.80, 0.02, 0.24, Color(0.96, 0.96, 0.95))
		_box(1.05, 0.0, 2.16, 0.80, 0.02, 0.24, Color(0.80, 0.08, 0.15))
	if won >= 11:                                                 # more company
		_sits("today", pu + 0.55, 0.83, PI * 0.5, 0.47).snack()
		_sits("today_w", pu - 0.55, -0.83, -PI * 0.5, 0.47).snack()
	if won >= ages.size():                                        # all of it: gold round the back wall, and a wreath over the middle
		_box(deep - 0.05, 0, 2.62, 0.05, half * 1.9, 0.07, GOLD, "gold")
		for i in 16:
			_ball(deep - 0.12, cos(TAU * i / 16.0) * 0.24, 2.96 + sin(TAU * i / 16.0) * 0.24, 0.055, GOLD if i % 2 == 0 else Color(0.20, 0.40, 0.18), "gold" if i % 2 == 0 else "stone")


func _sign_at(text: String, p: Vector3, px: float, col: Color, turn: float) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_modulate = Color(0.05, 0.03, 0.02, 0.85)
	l.shaded = false
	l.position = p
	l.rotation.y = turn
	l.visibility_range_end = 30.0
	add_child(l)
	return l


## A weapon flat on the wall: its length goes along the wall
func _hang(id: String, p: Vector3, along: Vector3, out: Vector3) -> void:
	var mesh: Mesh = Arms.welded(id)
	var b := mesh.get_aabb()
	var k := clampf(1.15 / maxf(maxf(b.size.x, maxf(b.size.y, b.size.z)), 0.1), 0.3, 1.9)
	var up := Vector3.UP
	var flat := Basis(out, up, along) if b.size.z >= b.size.y else Basis(up.cross(along) * -1.0, along, up)
	if flat.determinant() < 0.0:
		flat = Basis(-flat.x, flat.y, flat.z)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = Transform3D(flat.scaled(Vector3.ONE * k), p - flat * (b.get_center() * k))
	mi.visibility_range_end = 40.0
	add_child(mi)


## By which age's place somebody's standing ("" by none)
func _bay(p: Vector3) -> String:
	var best := ""
	var far := 0.85
	for k: String in _bays:
		var d := Vector2(p.x - _bays[k].x, p.z - _bays[k].z).length()
		if d < far:
			far = d
			best = k
	return best


func _home_words(k: String) -> String:
	var kept: Variant = Profile.data["kept"].get(k)
	if typeof(kept) == TYPE_DICTIONARY and str(Profile.data["with"]) != k:
		return Words.of("Take it with you: %s" % str(Arms.LIST[Extras.index(str(kept["id"]))]["name"]))
	return Words.of(Relics.OF[k][0]) if Relics.found().has(k) else ""


## F in your house: the weapon over it goes with you into the next age, and the thing under the glass has a story. What to say
func at_home(k: String) -> String:
	var out := ""
	var kept: Variant = Profile.data["kept"].get(k)
	if typeof(kept) == TYPE_DICTIONARY and str(Profile.data["with"]) != k:
		Profile.data["with"] = k
		Profile.save()
		for q: String in _bay_mark:
			_bay_mark[q].visible = q == k
		Sfx.near("coin")
		out = Words.of("%s goes with you into the next age that knows it." % str(Arms.LIST[Extras.index(str(kept["id"]))]["name"]))
	elif Relics.found().has(k):
		Extras.card(self, k, false)
	return out


var _fires: Array[Vector3] = []       # by the fire in the pub, and in the restaurant
var _boards: Array[Vector3] = []      # in front of the notice boards

## Inside the pub and the restaurant: tables, people, a fire, the notice board
func _tavern(k: String, sign_: float, half: float, deep: float, dv: float, wood: Color, bare: bool) -> void:
	var pub := k == "pub"
	var cream := Color(0.93, 0.90, 0.82)
	var wall := sign_ * (half - 0.03)                             # the wall on the door's side: the board, then the fire
	for v: float in [-half + 0.03, half - 0.03]:                  # panels half way up
		_box(deep * 0.5 + 0.2, v, 0.0, deep - 0.6, 0.05, 1.15, wood)
		_box(deep * 0.5 + 0.2, v, 1.15, deep - 0.6, 0.09, 0.06, wood.lightened(0.15))
	for i in 5:                                                   # beams
		_box(0.9 + i * 2.1, 0, 3.32, 0.20, half * 2.0, 0.22, wood)
	_box(2.75, wall - sign_ * 0.05, 1.22, 1.5, 0.05, 1.05, OAK.lightened(0.22))
	for i in 6:
		_box(2.27 + 0.48 * float(i % 3), wall - sign_ * 0.09, 1.32 + 0.46 * float(i / 3), 0.30, 0.012, 0.36, cream.darkened(0.06 * float(i % 3)))
	_boards.append(at(2.75, wall - sign_ * 0.8, 0))
	# the fire: brick, a hood, logs
	var fu := 5.6
	_box(fu, wall - sign_ * 0.20, 0.0, 1.9, 0.44, 3.32, Color(0.50, 0.27, 0.20))
	_box(fu, wall - sign_ * 0.60, 0.0, 1.7, 0.42, 0.22, Color(0.44, 0.42, 0.39))
	_box(fu, wall - sign_ * 0.45, 1.45, 1.9, 0.72, 0.22, Color(0.42, 0.22, 0.16))
	for i in 4:
		_bar(at(fu - 0.5 + 0.2 * i, wall - sign_ * 0.72, 0.28 + 0.05 * (i % 2)), at(fu - 0.2 + 0.2 * i, wall - sign_ * 0.52, 0.32), 0.055, Color(0.10, 0.07, 0.05))
	var art: Node3D = preload("res://scripts/spotart.gd").new()
	art.town = town
	var n := Node3D.new()
	add_child(n)
	art.flames(n, at(fu, wall - sign_ * 0.62, 0.36), 0.45)
	art.free()
	Sfx.burn(n, "fire", 10.0, -14.0)
	_fires.append(at(fu, wall - sign_ * 1.6, 0))
	# tables down the window's side
	var tv := -sign_ * (half - 1.75)
	for t in 3:
		var u := 2.35 + t * 1.95
		if pub:
			_box(u, tv, 0.72, 1.0, 1.9, 0.06, wood.lightened(0.18))
			for e: float in [-0.75, 0.75]:
				_box(u, tv + e, 0.0, 0.7, 0.10, 0.72, wood)
			for e: float in [-0.70, 0.70]:
				_box(u + e, tv, 0.42, 0.28, 1.8, 0.05, wood.lightened(0.08))
				for f: float in [-0.7, 0.7]:
					_box(u + e, tv + f, 0.0, 0.24, 0.08, 0.42, wood)
			for i in 4 if not bare else 1:
				_mug(u - 0.25 + 0.5 * float(i % 2), tv - 0.6 + 0.36 * i, 0.78)
		else:
			_round(u, tv, 0.0, 0.07, 0.72, Color(0.20, 0.18, 0.17))
			_round(u, tv, 0.30, 0.78, 0.44, cream, "stone", 16, 0.66)
			_round(u, tv, 0.735, 0.67, 0.012, Color(0.98, 0.97, 0.94), "stone", 16)
			_round(u, tv, 0.75, 0.045, 0.03, GOLD, "gold", 8)
			_round(u, tv, 0.78, 0.018, 0.20, cream, "stone", 6)
			_ball(u, tv, 1.0, 0.022, Color(1.0, 0.80, 0.42), "glow")
			for e: float in [-1.0, 1.0]:
				_round(u, tv + e * 0.42, 0.75, 0.13, 0.018, Color(0.96, 0.96, 0.95), "stone", 12, 0.15)
				_box(u - 0.20, tv + e * 0.42, 0.75, 0.02, 0.18, 0.006, Color(0.78, 0.78, 0.80), "gold")
				_box(u + 0.20, tv + e * 0.42, 0.75, 0.02, 0.18, 0.006, Color(0.78, 0.78, 0.80), "gold")
				_round(u + 0.24, tv + e * 0.24, 0.75, 0.032, 0.14, Color(0.55, 0.10, 0.14), "stone", 8)
				if not bare:                                      # a roulade, dumplings, red cabbage
					_bar(at(u - 0.05, tv + e * 0.42, 0.80), at(u + 0.05, tv + e * 0.44, 0.80), 0.035, Color(0.34, 0.17, 0.09))
					for q in 3:
						_ball(u - 0.05 + 0.05 * q, tv + e * 0.35, 0.785, 0.026, Color(0.95, 0.92, 0.80))
					_ball(u + 0.0, tv + e * 0.50, 0.78, 0.04, Color(0.42, 0.10, 0.32))
				_box(u, tv + e * 1.10, 0.42, 0.42, 0.42, 0.05, wood.lightened(0.1))
				_box(u, tv + e * 1.30, 0.47, 0.42, 0.05, 0.55, wood.lightened(0.05))
				for f: Vector2 in [Vector2(-0.17, -0.17), Vector2(0.17, -0.17), Vector2(-0.17, 0.17), Vector2(0.17, 0.17)]:
					_box(u + f.x, tv + e * 1.10 + f.y, 0.0, 0.05, 0.05, 0.42, wood)
		if town.year != 1981 and t < 2:
			if pub:
				_sits("today" if t == 0 else "today_w", u - 0.72, tv + 0.35, 0.0, 0.47).snack()
				_sits("today_w" if t == 0 else "today", u + 0.72, tv - 0.35, PI, 0.47)
			else:
				_sits("today_w" if t == 0 else "today", u, tv + 1.10, PI * 0.5, 0.47).snack()
				_sits("today" if t == 0 else "today_w", u, tv - 1.10, -PI * 0.5, 0.47)
		_round(u, tv, 2.45, 0.24, 0.20, Color(0.14, 0.28, 0.18) if pub else Color(0.86, 0.70, 0.42), "stone", 10, 0.07)
		_bar(at(u, tv, 2.6), at(u, tv, 3.4), 0.012, Color(0.1, 0.1, 0.1))
		_ball(u, tv, 2.46, 0.07, Color(1.0, 0.84, 0.56), "glow")
	var cu := deep - 2.4
	if pub:
		for i in 3:                                               # the taps
			var v := -dv * 0.4 + (i - 1) * 0.26
			_round(cu + 0.05, v, 1.01, 0.035, 0.34, GOLD, "gold", 8)
			_bar(at(cu + 0.05, v, 1.30), at(cu - 0.14, v, 1.27), 0.018, GOLD, "gold")
			_bar(at(cu + 0.05, v, 1.35), at(cu + 0.02, v, 1.55), 0.022, [Color(0.75, 0.10, 0.10), Color(0.10, 0.30, 0.14), cream][i])
		for i in 4:
			_round(cu - 0.85, -dv + (i - 1.5) * 0.75, 0.0, 0.035, 0.70, Color(0.2, 0.2, 0.22), "stone", 8)
			_round(cu - 0.85, -dv + (i - 1.5) * 0.75, 0.0, 0.17, 0.03, Color(0.2, 0.2, 0.22), "stone", 10)
			_round(cu - 0.85, -dv + (i - 1.5) * 0.75, 0.70, 0.18, 0.07, Color(0.42, 0.10, 0.08), "stone", 12)
		for i in 3:                                               # a dartboard, rings one on another, on the wall over the tables
			_disc(at(7.4, -sign_ * (half - 0.05 - 0.012 * i), 1.75), _z * sign_, 0.26 - 0.08 * i, [Color(0.08, 0.08, 0.08), Color(0.90, 0.86, 0.72), Color(0.70, 0.10, 0.10)][i])
		_box(4.2, -sign_ * (half - 0.05), 1.55, 1.6, 0.03, 0.34, Color(0.95, 0.95, 0.93))            # a football scarf, white over red
		_box(4.2, -sign_ * (half - 0.05), 1.38, 1.6, 0.03, 0.17, Color(0.78, 0.08, 0.14))
	else:
		for i in 3:                                               # pictures in gold frames: hills, a river, a red roof
			var u := 2.35 + i * 1.95
			_box(u, -sign_ * (half - 0.05), 1.50, 1.0, 0.05, 0.72, GOLD, "gold")
			_box(u, -sign_ * (half - 0.085), 1.56, 0.88, 0.02, 0.60, Color(0.62, 0.74, 0.84))
			_box(u, -sign_ * (half - 0.10), 1.56, 0.88, 0.02, 0.26, Color(0.34, 0.46, 0.24).darkened(0.1 * i))
			_box(u + 0.1 * (i - 1), -sign_ * (half - 0.115), 1.70, 0.14, 0.02, 0.20, [Color(0.75, 0.30, 0.18), Color(0.45, 0.62, 0.76), Color(0.88, 0.82, 0.70)][i])
	_box(deep - 0.5, dv * 0.9, 1.80, 0.05, 1.8, 1.45, Color(0.10, 0.13, 0.11))
	_label(("PIWO JASNE\nPIWO MIODOWE\nPIEROGI\nCHLEB ZE SMALCEM" if pub else "ROLADA Z KLUSKAMI\nŻUREK\nPIEROGI\nSZARLOTKA") if not bare else "HERBATA", at(deep - 0.56, dv * 0.9, 2.52), 0.0036 if pub else 0.0028, Color(0.95, 0.95, 0.90), 48, 0.0)


func _mug(u: float, v: float, y: float) -> void:
	_round(u, v, y, 0.048, 0.13, Color(0.86, 0.60, 0.16), "stone", 9)
	_round(u, v, y + 0.13, 0.052, 0.035, Color(0.97, 0.95, 0.88), "stone", 9, 0.045)
	_box(u, v + 0.07, y + 0.03, 0.02, 0.05, 0.08, Color(0.85, 0.80, 0.62))


func _disc(p: Vector3, out: Vector3, r: float, col: Color) -> void:
	var a := out.cross(Vector3.UP).normalized() * r
	for i in 9:
		var b := TAU * i / 18.0 * 2.0
		var c := TAU * (i + 1) / 18.0 * 2.0
		var d := (b + c) * 0.5
		_quad(p, p + a * cos(b) + Vector3.UP * r * sin(b), p + a * cos(d) + Vector3.UP * r * sin(d), p + a * cos(c) + Vector3.UP * r * sin(c), col)


## In a level: what F does by the fire or the notice board, like an inn's (lodges.gd offer())
func comfort(p: Vector3, tired: bool) -> Array:
	var mine := _bay(p)
	if mine != "" and _home_words(mine) != "":
		return ["home:" + mine, "F   " + _home_words(mine)]
	for b in _boards:
		if p.distance_to(b) < 1.5:
			return ["board", "F   Read the notice board"]
	for f in _fires:
		if tired and p.distance_to(f) < 1.8:
			return ["rest", "F   Warm yourself by the fire"]
	return []


func _label(text: String, p: Vector3, px: float, col: Color, size: int, turn := 0.0) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.shaded = false
	l.position = p
	l.rotation.y = atan2(-_x.x, -_x.z) + turn                 # (read from the front)
	l.visibility_range_end = 90.0
	add_child(l)


## One thing for sale, standing on a shelf
func _ware(k: String, u: float, v: float, y: float, i: int, sideways := false) -> void:
	var r := absi(hash([k, i]))
	match k:
		"bakery":
			var crust := Color(0.62, 0.36, 0.15).darkened(0.06 * float(r % 4))
			if r % 3 == 0:
				_round(u, v, y, 0.11, 0.09, crust, "stone", 8, 0.06)
			elif r % 3 == 1:
				_box(u, v, y, 0.24, 0.12, 0.07, crust)
				_box(u, v, y + 0.07, 0.20, 0.08, 0.03, crust.lightened(0.12))
			else:                                               # kołocz śląski: a flat cake with crumbs on it
				_box(u, v, y, 0.20, 0.18, 0.05, Color(0.80, 0.58, 0.28))
				_box(u, v, y + 0.05, 0.19, 0.17, 0.02, Color(0.93, 0.80, 0.52))
		"milkbar":
			_round(u, v, y, 0.11, 0.02, Color(0.95, 0.95, 0.93), "stone", 10, 0.13)
			for q in 5:
				_ball(u + cos(q * 1.26) * 0.06, v + sin(q * 1.26) * 0.06, y + 0.035, 0.030, Color(0.93, 0.87, 0.70))
		"pharmacy":
			if r % 3 == 0:
				_round(u, v, y, 0.045, 0.14, Color(0.32, 0.16, 0.06), "stone", 7)
				_round(u, v, y + 0.14, 0.025, 0.04, Color(0.92, 0.92, 0.90), "stone", 6)
			else:
				_box(u, v, y, 0.12, 0.17, 0.09 + 0.03 * float(r % 4), [Color(0.95, 0.95, 0.95), Color(0.25, 0.62, 0.42), Color(0.30, 0.50, 0.78), Color(0.95, 0.80, 0.35)][r % 4])
				_box(u - 0.055, v, y + 0.03, 0.02, 0.12, 0.03, Color(0.80, 0.15, 0.15))
		"deli":
			if r % 3 == 0:
				_box(u, v, y, 0.12, 0.16, 0.20, GLASS[r % 6].lightened(0.15))
			else:
				_round(u, v, y, 0.06, 0.15, [Color(0.60, 0.12, 0.10), Color(0.36, 0.46, 0.16), Color(0.75, 0.48, 0.12), Color(0.35, 0.08, 0.22)][r % 4], "stone", 8)
				_round(u, v, y + 0.15, 0.062, 0.03, GOLD, "gold", 8)
		"pub":
			if r % 3 == 0:
				_mug(u, v, y)
			else:
				_round(u, v, y, 0.038, 0.17, [Color(0.36, 0.18, 0.06), Color(0.12, 0.30, 0.14), Color(0.80, 0.82, 0.80), Color(0.52, 0.30, 0.10)][r % 4], "stone", 8)
				_round(u, v, y + 0.17, 0.015, 0.08, [Color(0.36, 0.18, 0.06), Color(0.12, 0.30, 0.14), Color(0.80, 0.82, 0.80), Color(0.52, 0.30, 0.10)][r % 4], "stone", 6)
		"restaurant":
			if r % 3 == 0:
				_round(u, v, y, 0.10, 0.02, Color(0.96, 0.96, 0.95), "stone", 10, 0.12)
				_round(u, v, y + 0.02, 0.10, 0.02, Color(0.96, 0.96, 0.95), "stone", 10, 0.12)
			elif r % 3 == 1:
				_round(u, v, y, 0.038, 0.19, Color(0.10, 0.17, 0.10), "stone", 8)
				_round(u, v, y + 0.19, 0.014, 0.09, Color(0.45, 0.08, 0.12), "stone", 6)
			else:
				_round(u, v, y, 0.008, 0.10, Color(0.85, 0.90, 0.92), "stone", 5)
				_round(u, v, y + 0.10, 0.028, 0.08, Color(0.85, 0.90, 0.92), "stone", 8, 0.040)
		"books":
			var at_ := -0.12
			while at_ < 0.12:
				var q := absi(hash([r, int(at_ * 1000.0)]))
				var w := 0.03 + 0.008 * float(q % 4)
				var col: Color = [Color(0.42, 0.10, 0.10), Color(0.12, 0.20, 0.36), Color(0.14, 0.32, 0.20), Color(0.62, 0.50, 0.30), Color(0.85, 0.82, 0.74), Color(0.18, 0.16, 0.15), Color(0.72, 0.36, 0.12)][q % 7]
				var hh := 0.22 + 0.02 * float(q % 6)
				if sideways:
					_box(u + at_ + w * 0.5, v, y, w - 0.004, 0.18, hh, col)
				else:
					_box(u, v + at_ + w * 0.5, y, 0.18, w - 0.004, hh, col)
				at_ += w
		"army":
			match r % 4:
				0:
					_round(u, v, y, 0.14, 0.09, Color(0.22, 0.26, 0.15), "stone", 9, 0.12)
					_round(u, v, y + 0.09, 0.12, 0.06, Color(0.22, 0.26, 0.15), "stone", 9, 0.05)
				1:
					_box(u, v, y, 0.16, 0.22, 0.16, Color(0.26, 0.29, 0.17))
				2:
					_round(u, v, y, 0.06, 0.20, Color(0.36, 0.38, 0.28), "stone", 7)
				_:
					_box(u, v, y, 0.20, 0.20, 0.24, Color(0.40, 0.36, 0.24))
		"vinegar":
			_round(u, v, y, 0.035, 0.17, Color(0.78, 0.80, 0.70), "stone", 7)
			_round(u, v, y + 0.17, 0.015, 0.06, Color(0.78, 0.80, 0.70), "stone", 6)
			_box(u - 0.036, v, y + 0.05, 0.004, 0.05, 0.06, Color(0.92, 0.88, 0.60))


## A level's shops round the Rynek sell what that level sells (level.gd, before its keepers are set up)
func stock(level: Node) -> void:
	if not shops_open(town.year):
		return
	if town.year != 1981:                                      # beer from the castle, wherever a level can be played near it (in December 1981 there's none to be had)
		for q: Array in [["beer", ["Castle beer", 4, "+10 food, and courage for a minute"], [10.0, 12.0]], ["honeybeer", ["Honey beer", 7, "the castle's own: +15 food, +35 health, and courage"], [15.0, 35.0]]]:
			if not level.GOODS.has(q[0]):
				level.GOODS[q[0]] = q[1]
			if not level.FOOD.has(q[0]):
				level.FOOD[q[0]] = q[2]
	for k: String in SHOPS:
		var goods: Array = []
		for g: String in (SHOPS[k]["goods"] if town.year != 1981 else ["vinegar"]):
			if level.GOODS.has(g):
				goods.append(g)
		if goods.is_empty() or (town.year == 1981 and k in ["books", "pharmacy", "pub", "restaurant"]):
			continue
		var p := _counter(k)
		level.SHOPS["in_" + k] = {"name": SHOPS[k]["name"], "at": Vector2(p.x, p.z), "say": SHOPS[k]["say"] if town.year != 1981 else "There's vinegar. There's always vinegar. Next, please.", "goods": goods, "from": 1, "to": 99}
	if town.year != 1981:
		var p := _counter("brewery")
		level.SHOPS["in_brewery"] = {"name": BREWERY["name"], "at": Vector2(p.x, p.z), "say": BREWERY["say"], "goods": (BREWERY["goods"] as Array).filter(func(g: String) -> bool: return level.GOODS.has(g)), "from": 1, "to": 99}


## In front of the counter
func _counter(k: String) -> Vector3:
	if k == "brewery":
		var b := brew_plan()
		var q: Vector2 = b["o"] + b["x"] * 2.1 + b["al"] * 5.6
		return Vector3(q.x, town.height(q.x, q.y), q.y)
	var c := shop_plan(k)
	var p: Vector2 = c["o"] + c["x"] * (float(c["deep"]) - 3.4)
	return Vector3(p.x, town.height(p.x, p.y), p.y)


## On the free walk: what F does here ("" for nothing)
func offer() -> String:
	if town.level != null or not shops_open(town.year):
		return ""
	var room := inside(town.walker.global_position)
	if room.begins_with("shop_"):                              # anywhere along the counter
		var k := room.substr(5)
		if k == "brewery":
			return k if town.walker.global_position.distance_to(_counter(k)) < 3.6 else ""
		var c := shop_plan(k)
		var p: Vector3 = town.walker.global_position
		if k == "home":
			return "home" if _bay(p) != "" and _home_words(_bay(p)) != "" else ""
		if not comfort(p, false).is_empty():
			return "books"
		if (Vector2(p.x, p.z) - c["o"]).dot(c["x"]) > float(c["deep"]) - 5.0:
			return k
	return ""


func hint() -> String:
	var k := offer()
	if k == "":
		return ""
	if k == "home":
		return "F  " + _home_words(_bay(town.walker.global_position))
	return "F  " + (Words.of(what(k)["name"]) if k != "books" else Words.of("open a book" if inside(town.walker.global_position) == "shop_books" else "Read the notice board")) + ("" if k == "books" else "  (%d zł)" % what(k)["price"])


func use() -> void:
	var k := offer()
	if k == "home":
		var said := at_home(_bay(town.walker.global_position))
		if said != "":
			town.hud.tell(said)
	elif k == "books":
		_page = (_page + 1) % FACTS.size()
		town.hud.tell(FACTS[_page])
	elif k != "":
		town.together.treat(k)


static func what(k: String) -> Dictionary:
	return BREWERY if k == "brewery" else SHOPS.get(k, {})


## You've paid: here it is
func served(k: String, paid: bool) -> void:
	town.hud.tell(what(k)["treat"] if paid else "You need gold for that: knock down the straw men on the Rynek.")
	if paid and k == "brewery":
		Sfx.near("pour")
	if paid and k == "milkbar":
		town.walker.arms.bite()
	if paid:
		Sfx.near("coin")
