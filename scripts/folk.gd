extends Node3D
## Everybody in 1241: Mongols, the drowned, the castle's guards, townspeople, and horses. A handful of painted meshes
## for each kind (shared by everyone of that kind), moved by hand: walking, riding, striking, falling, cheering.

const Arms := preload("res://scripts/arms.gd")
const Pierogi := preload("res://scripts/pierogi.gd")
const Look := preload("res://scripts/battle/look.gd")
const Marks := preload("res://scripts/marks.gd")
const Face := preload("res://scripts/face.gd")
const SUITS := ["leader", "pmuk", "pmjp"]          # 2032: the President of the United States, the Prime Ministers of Britain and Japan
## What it's made of is in the colour's alpha (folk.gdshader): 1 cloth, 0.965 hair and fur, 0.90 skin, 0.85 leather, 0.75 bands and flags, 0.57 mail, 0.5 plate, 0.25 wet
const A_HAIR := 0.965
const A_SKIN := 0.90
const A_HIDE := 0.85
const SKIN := Color(0.78, 0.58, 0.46, A_SKIN)
const TAN := Color(0.70, 0.50, 0.36, A_SKIN)
const FUR := Color(0.34, 0.25, 0.17, A_HAIR)
const IRON := Color(0.50, 0.52, 0.55, 0.5)
const MAIL := Color(0.40, 0.42, 0.45, 0.57)
const GLOVE := Color(0.80, 0.06, 0.08, A_HIDE)
const BOOT := Color(0.18, 0.12, 0.08, A_HIDE)
## Everybody from 1683 to 1989: coat, trousers, how long the coat is, what's on the head, what's in the hand, what's on the arm
const UNI := {
	"janissary": {"coat": Color(0.60, 0.14, 0.12), "legs": Color(0.20, 0.28, 0.50), "hem": 0.34, "hat": "bork", "arm": "musket", "gun": true, "sash": Color(0.80, 0.62, 0.22), "skin": Color(0.68, 0.48, 0.35, A_SKIN), "beard": true},
	"akinji": {"coat": Color(0.26, 0.40, 0.36), "legs": Color(0.72, 0.66, 0.54), "hem": 0.52, "hat": "turban", "arm": "szabla", "sash": Color(0.72, 0.20, 0.14), "skin": Color(0.68, 0.48, 0.35, A_SKIN), "beard": true},
	"sipahi": {"coat": Color(0.52, 0.36, 0.14), "legs": Color(0.50, 0.12, 0.12), "hem": 0.50, "hat": "turban", "arm": "spear", "sash": Color(0.20, 0.34, 0.56), "skin": Color(0.68, 0.48, 0.35, A_SKIN), "beard": true},
	"pasha": {"coat": Color(0.14, 0.36, 0.24), "legs": Color(0.60, 0.12, 0.12), "hem": 0.16, "hat": "turban", "arm": "mace", "sash": Color(0.84, 0.66, 0.22), "cloak": Color(0.62, 0.10, 0.12), "plume": true, "skin": Color(0.68, 0.48, 0.35, A_SKIN), "beard": true},
	"king": {"coat": Color(0.60, 0.07, 0.10), "legs": Color(0.80, 0.66, 0.30), "hem": 0.20, "hat": "kolpak", "arm": "szabla", "sash": Color(0.88, 0.70, 0.26), "cuff": Color(0.86, 0.68, 0.26), "cloak": Color(0.36, 0.05, 0.12), "tash": true},          # Jan III Sobieski
	"hussar": {"coat": Color(0.62, 0.09, 0.11), "legs": Color(0.62, 0.09, 0.11), "hem": 0.62, "hat": "szyszak", "arm": "kopia", "plate": true, "cloak": Color(0.66, 0.50, 0.24)},
	"grenadier": {"gaiter": Color(0.10, 0.10, 0.10), "coat": Color(0.12, 0.33, 0.18), "legs": Color(0.82, 0.80, 0.74), "hem": 0.60, "hat": "mitre", "arm": "musket", "gun": true, "cross": Color(0.88, 0.87, 0.82), "cuff": Color(0.64, 0.12, 0.12)},
	"prussian": {"gaiter": Color(0.10, 0.10, 0.10), "coat": Color(0.08, 0.16, 0.44), "legs": Color(0.84, 0.82, 0.76), "hem": 0.58, "hat": "tricorne", "arm": "musket", "gun": true, "cross": Color(0.88, 0.87, 0.82), "cuff": Color(0.70, 0.14, 0.12)},
	"kosynier": {"coat": Color(0.86, 0.83, 0.75), "legs": Color(0.62, 0.16, 0.14), "hem": 0.42, "hat": "krakuska", "arm": "kosa", "sash": Color(0.66, 0.10, 0.12), "tash": true},
	"french": {"gaiter": Color(0.12, 0.12, 0.13), "tab": Color(0.08, 0.20, 0.60), "coat": Color(0.90, 0.88, 0.80), "legs": Color(0.88, 0.86, 0.79), "hem": 0.62, "hat": "bicorne", "arm": "charleville", "gun": true, "cross": Color(0.32, 0.22, 0.14), "cuff": Color(0.08, 0.20, 0.60)},
	"francais": {"gaiter": Color(0.12, 0.12, 0.13), "tab": Color(0.08, 0.20, 0.60), "coat": Color(0.90, 0.88, 0.80), "legs": Color(0.88, 0.86, 0.79), "hem": 0.62, "hat": "bicorne", "arm": "charleville", "gun": true, "cross": Color(0.32, 0.22, 0.14), "cuff": Color(0.08, 0.20, 0.60)},
	"frofficer": {"tab": Color(0.82, 0.64, 0.24), "coat": Color(0.90, 0.88, 0.80), "legs": Color(0.88, 0.86, 0.80), "hem": 0.50, "hat": "bicorne", "arm": "szabla", "sash": Color(0.70, 0.12, 0.14), "cuff": Color(0.80, 0.62, 0.22), "plume": true},
	"polonais": {"gaiter": Color(0.10, 0.10, 0.10), "coat": Color(0.13, 0.17, 0.38), "legs": Color(0.80, 0.78, 0.72), "hem": 0.62, "hat": "czapka", "arm": "charleville", "gun": true, "cross": Color(0.88, 0.87, 0.82), "cuff": Color(0.66, 0.10, 0.20), "tash": true},
	"indigene": {"coat": Color(0.13, 0.18, 0.40), "legs": Color(0.82, 0.79, 0.70), "hem": 0.64, "hat": "scarf", "arm": "charleville", "gun": true, "cuff": Color(0.68, 0.12, 0.12), "skin": Color(0.30, 0.19, 0.13, A_SKIN), "hair": Color(0.05, 0.045, 0.04, A_HAIR)},
	"maroon": {"coat": Color(0.82, 0.78, 0.68), "legs": Color(0.36, 0.32, 0.27), "hem": 0.66, "hat": "straw", "arm": "machete", "sash": Color(0.66, 0.12, 0.12), "skin": Color(0.30, 0.19, 0.13, A_SKIN), "hair": Color(0.05, 0.045, 0.04, A_HAIR)},
	"capois": {"coat": Color(0.10, 0.14, 0.36), "legs": Color(0.88, 0.86, 0.80), "hem": 0.50, "hat": "bicorne", "arm": "szabla", "sash": Color(0.70, 0.10, 0.12), "cuff": Color(0.82, 0.64, 0.24), "plume": true, "skin": Color(0.30, 0.19, 0.13, A_SKIN), "hair": Color(0.05, 0.045, 0.04, A_HAIR)},
	"hman": {"legs": Color(0.42, 0.38, 0.31), "coat": Color(0.76, 0.71, 0.60), "hem": 0.70, "hat": "straw", "arm": "", "skin": Color(0.30, 0.19, 0.13, A_SKIN), "hair": Color(0.05, 0.045, 0.04, A_HAIR)},
	"hwoman": {"legs": Color(0.42, 0.38, 0.31), "hem": 0.10, "hat": "wrap", "arm": "", "skin": Color(0.30, 0.19, 0.13, A_SKIN), "hair": Color(0.05, 0.045, 0.04, A_HAIR)},
	"bolshevik": {"tab": Color(0.74, 0.06, 0.08), "coat": Color(0.47, 0.39, 0.25), "legs": Color(0.30, 0.25, 0.17), "hem": 0.32, "hat": "budenovka", "arm": "wz29", "gun": true, "belt": true},
	"legion": {"tab": Color(0.90, 0.90, 0.87), "coat": Color(0.42, 0.52, 0.62), "legs": Color(0.36, 0.44, 0.54), "hem": 0.62, "hat": "rogatywka", "arm": "wz29", "gun": true, "belt": true, "tash": true},
	"freikorps": {"tab": Color(0.05, 0.05, 0.06), "coat": Color(0.44, 0.47, 0.43), "legs": Color(0.26, 0.27, 0.27), "hem": 0.62, "hat": "stahl", "arm": "wz29", "gun": true, "belt": true},
	"insurgent": {"legs": Color(0.22, 0.20, 0.19), "hem": 0.72, "hat": "cap", "arm": "wz29", "gun": true, "band": true, "belt": true},
	"wehr": {"tab": Color(0.05, 0.05, 0.06), "coat": Color(0.40, 0.45, 0.42), "legs": Color(0.25, 0.27, 0.27), "hem": 0.64, "hat": "stahl", "arm": "wz29", "gun": true, "belt": true},
	"soviet": {"tab": Color(0.74, 0.06, 0.08), "coat": Color(0.54, 0.46, 0.25), "legs": Color(0.40, 0.34, 0.20), "hem": 0.60, "hat": "pot", "arm": "wz29", "gun": true, "belt": true},
	"partisan": {"legs": Color(0.24, 0.22, 0.20), "hem": 0.66, "hat": "cap", "arm": "blyskawica", "gun": true, "band": true, "belt": true},
	"upa": {"coat": Color(0.33, 0.36, 0.28), "legs": Color(0.27, 0.25, 0.21), "hem": 0.68, "hat": "peaked", "arm": "wz29", "gun": true, "belt": true},
	"kruk": {"coat": Color(0.20, 0.17, 0.14), "legs": Color(0.24, 0.24, 0.20), "hem": 0.50, "hat": "peaked", "arm": "blyskawica", "gun": true, "belt": true, "tash": true},
	"zomo": {"coat": Color(0.27, 0.31, 0.38), "legs": Color(0.23, 0.26, 0.33), "hem": 0.78, "hat": "riot", "arm": "baton", "belt": true},
	"colonel": {"coat": Color(0.22, 0.26, 0.33), "legs": Color(0.20, 0.23, 0.30), "hem": 0.60, "hat": "officer", "arm": "baton", "belt": true, "cross": Color(0.90, 0.90, 0.87)},
	"pope": {"coat": Color(0.95, 0.94, 0.90), "legs": Color(0.95, 0.94, 0.90), "hem": 0.08, "hat": "zucchetto", "arm": "", "sash": Color(0.96, 0.95, 0.91), "hair": Color(0.80, 0.79, 0.76, A_HAIR), "gold": true},
	"witch": {"coat": Color(0.10, 0.08, 0.13), "legs": Color(0.09, 0.08, 0.10), "hem": 0.20, "hat": "witch", "arm": "", "sash": Color(0.34, 0.12, 0.40), "skin": Color(0.60, 0.66, 0.44, A_SKIN), "hair": Color(0.60, 0.58, 0.55, A_HAIR)},
	"babajaga": {"coat": Color(0.34, 0.22, 0.16), "legs": Color(0.24, 0.18, 0.14), "hem": 0.30, "hat": "babushka", "arm": "mace", "sash": Color(0.62, 0.20, 0.14), "skin": Color(0.72, 0.62, 0.48, A_SKIN), "hair": Color(0.74, 0.73, 0.70, A_HAIR)},
	"skrzat": {"coat": Color(0.20, 0.34, 0.18), "legs": Color(0.44, 0.30, 0.18), "hem": 0.62, "hat": "gnome", "arm": "", "belt": true, "skin": Color(0.80, 0.56, 0.42, A_SKIN), "hair": Color(0.86, 0.84, 0.80, A_HAIR), "beard": true, "grey": true},
	"brewer": {"coat": Color(0.88, 0.86, 0.80), "legs": Color(0.24, 0.22, 0.22), "hem": 0.70, "hat": "cap", "arm": "", "belt": true, "tash": true},
	"operator": {"coat": Color(0.25, 0.28, 0.21), "legs": Color(0.23, 0.26, 0.20), "hem": 0.84, "hat": "kevlar", "arm": "mp5", "gun": true, "belt": true},          # GROM, 1994 to 2013 (level_grom.gd)
	"seal": {"coat": Color(0.52, 0.45, 0.33), "legs": Color(0.48, 0.42, 0.31), "hem": 0.84, "hat": "kevlar", "arm": "carbine", "gun": true, "belt": true},
	"marine": {"coat": Color(0.40, 0.38, 0.27), "legs": Color(0.38, 0.36, 0.26), "hem": 0.84, "hat": "cap", "arm": "carbine", "gun": true, "belt": true},
	"guardsman": {"coat": Color(0.16, 0.17, 0.15), "legs": Color(0.15, 0.16, 0.14), "hem": 0.82, "hat": "peaked", "arm": "ak", "gun": true, "belt": true, "tash": true},
	"gunman": {"coat": Color(0.30, 0.24, 0.20), "legs": Color(0.20, 0.19, 0.18), "hem": 0.70, "hat": "cap", "arm": "ak", "gun": true, "belt": true},
	"kingpin": {"coat": Color(0.12, 0.11, 0.11), "legs": Color(0.14, 0.13, 0.13), "hem": 0.56, "hat": "peaked", "arm": "ak", "gun": true, "belt": true, "tash": true},
	"bodyguard": {"coat": Color(0.09, 0.09, 0.10), "legs": Color(0.09, 0.09, 0.10), "hem": 0.74, "hat": "", "arm": "vis", "gun": true},
	"striker": {"legs": Color(0.17, 0.20, 0.30), "hem": 0.80, "hat": "hard", "arm": "", "band": true},
}
const DEEL := [Color(0.20, 0.27, 0.42), Color(0.42, 0.20, 0.14), Color(0.36, 0.28, 0.18), Color(0.24, 0.32, 0.22), Color(0.46, 0.36, 0.18)]
const WOOL := [Color(0.45, 0.36, 0.26), Color(0.32, 0.36, 0.30), Color(0.50, 0.26, 0.20), Color(0.30, 0.34, 0.46), Color(0.56, 0.48, 0.34), Color(0.38, 0.28, 0.36)]

static var _made := {}
static var _paint: ShaderMaterial
static var _eagle: StandardMaterial3D

var kind := ""
var army := ""                   # a soldier of 2027 or 2032: "ru", "de" or "eu" (marks.gd)
var pace := 0.0                  # metres a second
var seated := false             # on a chair or a bench (put them HIP lower: `sit_at()`)
var state := ""                  # "", "cheer", "talk", "sit", "down"
var aim := 0.0                   # looking up or down
var riding := false
var horse: Node3D
var _body := Node3D.new()
var _torso: MeshInstance3D
var _head := Node3D.new()
var _arm: Array[Node3D] = []
var _leg: Array[Node3D] = []
var _shin: Array[Node3D] = []
var _hand := Node3D.new()
var _held: MeshInstance3D
var _parts: Array[MeshInstance3D] = []
var _step := 0.0
var _swing := 0.0
var _swing_len := 0.5
var _swing_kind := ""
var _left_now := false             # which fist it is this time
var _wind_k := 0.0                # part of the swing spent with the arm up
var _shove := 0.0
var _t := 0.0
var _n := 0
var _flash := 0.0
var _hlegs: Array[Node3D] = []
var _hshins: Array[Node3D] = []
var _hneck: Node3D
var _hbody: Node3D


func setup(k: String, n: int, army_ := "") -> void:
	kind = k
	army = army_
	_n = absi(n)
	_t = float(_n % 97) * 0.37
	var m := parts(k, _n, army)
	add_child(_body)
	_torso = _put(_body, m["torso"], Vector3.ZERO)
	_head.position = Vector3(0, 1.50, 0)
	_body.add_child(_head)
	_put(_head, m["head"], Vector3.ZERO)
	for s in 2:
		var a := Node3D.new()
		a.position = Vector3(0.205 if s == 0 else -0.205, 1.375, 0)
		_body.add_child(a)
		_put(a, m["arm" if s == 0 else "arm_l"], Vector3.ZERO)
		_arm.append(a)
		var l := Node3D.new()
		l.position = Vector3(0.095 if s == 0 else -0.095, 0.90, 0)
		_body.add_child(l)
		_put(l, m["thigh"], Vector3.ZERO)
		_leg.append(l)
		var h := Node3D.new()
		h.position = Vector3(0, -0.43, 0)
		l.add_child(h)
		_put(h, m["shin"], Vector3.ZERO)
		_shin.append(h)
	_hand.position = Vector3(0, -0.56, -0.13)
	_arm[0].add_child(_hand)
	match k:
		"raider", "cossack": hold("szabla")
		"archer", "bowman", "tatar": hold("bow")
		"musketeer", "hajduk": hold("musket")
		"ataman": hold("mace")
		"heavy", "chief": hold("mace")
		"rider": hold("spear" if _n % 2 == 0 else "szabla")
		"guard": hold("spear")
		"captain": hold("sword")
		"soldier": hold("ak")
		"trooper", "ally", "leader": hold("grot")
		"pmuk", "pmjp": hold("vis100")
		"hero": _wings()
		"poludnica": hold("kosa")
		_:
			if UNI.has(k) and UNI[k]["arm"] != "":
				hold(UNI[k]["arm"])
			if k == "hussar":
				_back_wings()
		"priest":
			hold("lantern")
			_held.position = Vector3(0, -0.05, -0.05)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.72, 0.38)
			l.omni_range = 9.0
			l.light_energy = 1.6
			l.shadow_enabled = false
			l.position = Vector3(0, -0.25, 0)
			_held.add_child(l)
	if k in ["heavy", "guard"] or (k == "raider" and _n % 3 == 0):
		shield(k == "guard")
	if k in ["rider", "chief", "tatar", "sipahi", "hussar"]:
		mount()
	scale = Vector3.ONE * (0.95 + 0.012 * float(_n % 9)) * (1.06 if k in ["heavy", "chief", "ataman"] else 1.0) * (0.56 if k == "skrzat" else 1.0)


func _put(to: Node3D, mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.visibility_range_end = 340.0
	to.add_child(mi)
	_parts.append(mi)
	return mi


func hold(id: String) -> void:
	if _held:
		_held.queue_free()
	_held = null
	if id == "":
		return
	_held = MeshInstance3D.new()
	_held.mesh = Arms.welded(id)
	_held.visibility_range_end = 160.0
	if id == "bow":
		_held.position = Vector3(0.10, 0.02, 0.38)
	_hand.add_child(_held)


## A giant pieróg in both hands, and eating it (pierogi.gd)
var _snack: MeshInstance3D
## Sit down on something this high, where you've been put
func sit_at(high: float) -> void:
	seated = true
	position.y += high + 0.09 - _leg[0].position.y


func snack() -> void:
	if _snack == null:
		_snack = MeshInstance3D.new()
		_snack.mesh = Pierogi.mesh(0)
		_snack.visibility_range_end = 120.0
		_body.add_child(_snack)
	state = "eat"


func shield(eagle: bool) -> void:
	var mi := MeshInstance3D.new()
	mi.visibility_range_end = 200.0
	if eagle:
		mi.mesh = eagle_shield()
		mi.material_override = eagle_paint()
	else:
		mi.mesh = parts("shield", 0)["round"]
	mi.position = Vector3(-0.06, -0.42, -0.17)
	mi.rotation = Vector3(-0.35, 0.35, 0)
	_arm[1].add_child(mi)


# ------------------------------------------------------------------ making the meshes
static func paint() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = preload("res://shaders/folk.gdshader")
		_paint.set_shader_parameter("noise_tex", Look.noise_texture())
	return _paint


static func _next(st: SurfaceTool) -> void:
	var g: int = st.get_meta("g", 0) + 1
	st.set_meta("g", g)
	st.set_smooth_group(g)


## A tube through rings: [middle, half axis, other half axis, colour]
static func _loft(st: SurfaceTool, rings: Array, sides := 10, cap := true, waves := 0.0) -> void:
	_next(st)
	var wave: float = 0.0
	if waves > 0.0:
		sides = 32
	var all := []                                          # a belt ends where it ends: no smear of colour from one ring to the next
	for i in rings.size():
		all.append(rings[i])
		if i < rings.size() - 1 and _apart(rings[i][3], rings[i + 1][3]):
			var m := [((rings[i][0] as Vector3) + rings[i + 1][0]) * 0.5, ((rings[i][1] as Vector3) + rings[i + 1][1]) * 0.5, ((rings[i][2] as Vector3) + rings[i + 1][2]) * 0.5]
			all.append(m + [rings[i][3]])
			all.append(m + [rings[i + 1][3]])
	for i in all.size() - 1:
		var p: Array = all[i]
		var q: Array = all[i + 1]
		if p[0] == q[0] and p[1] == q[1]:
			continue
		for k in sides:
			var a0 := TAU * k / sides
			var a1 := TAU * (k + 1) / sides
			var c := [[p, a0], [p, a1], [q, a1], [p, a0], [q, a1], [q, a0]]
			for v: Array in c:
				st.set_color(v[0][3])
				if waves > 0.0:                               # a skirt or a long coat falls in folds, deeper towards the hem
					wave = 1.0 + waves * clampf((0.95 - v[0][0].y) / 0.7, 0.0, 1.0) * (sin(v[1] * 8.0) + 0.5 * sin(v[1] * 5.0 + 1.3))
					st.add_vertex(v[0][0] + (v[0][1] * cos(v[1]) + v[0][2] * sin(v[1])) * wave)
				else:
					st.add_vertex(v[0][0] + v[0][1] * cos(v[1]) + v[0][2] * sin(v[1]))
	if cap:
		for e in 2:
			var r: Array = rings[0] if e == 0 else rings[-1]
			_next(st)
			st.set_color(r[3])
			for k in sides:
				var a0 := TAU * k / sides
				var a1 := TAU * (k + 1) / sides
				st.add_vertex(r[0])
				st.add_vertex(r[0] + r[1] * cos(a1 if e == 0 else a0) + r[2] * sin(a1 if e == 0 else a0))
				st.add_vertex(r[0] + r[1] * cos(a0 if e == 0 else a1) + r[2] * sin(a0 if e == 0 else a1))


## The same tube, rounder: rings in between on a curve. waves: folds going down it (how deep at each ring); creases: where it's crumpled, [how high, how far round there, how deep]
static func _smooth(rings: Array, times := 3, creases: Array = []) -> Array:
	var out := []
	for i in rings.size() - 1:
		var a: Array = rings[maxi(0, i - 1)]
		var b: Array = rings[i]
		var c: Array = rings[i + 1]
		var d: Array = rings[mini(rings.size() - 1, i + 2)]
		var sharp := _apart(b[3], c[3])
		for j in times:
			var t := float(j) / times
			var r := []
			for q in 3:
				var straight: Vector3 = (b[q] as Vector3).lerp(c[q], t)
				r.append(straight.lerp((b[q] as Vector3).cubic_interpolate(c[q], a[q], d[q], t), 0.75))
			r.append((b[3] as Color).lerp(c[3], t) if not sharp else (b[3] if t < 0.5 else c[3]))
			for q: Array in creases:
				var y: float = r[0].y
				var w: float = 1.0 + q[2] * sin((y - q[0]) * 175.0) * exp(-pow((y - q[0]) / q[1], 2.0))
				r[1] *= w
				r[2] *= w
			out.append(r)
	out.append(rings[-1])
	return out


static func _apart(p: Color, q: Color) -> bool:
	return absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.10 or absf(p.a - q.a) > 0.02


static func _y(y: float, rx: float, rz: float, c: Color, x := 0.0, z := 0.0) -> Array:
	return [Vector3(x, y, z), Vector3(rx, 0, 0), Vector3(0, 0, -rz), c]


static func _z(z: float, rx: float, ry: float, c: Color, y := 0.0, x := 0.0) -> Array:
	return [Vector3(x, y, z), Vector3(rx, 0, 0), Vector3(0, ry, 0), c]


static func _new() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _done(st: SurfaceTool, soft := true) -> Mesh:
	if soft:                                          # (what's made of boxes keeps its own sharp edges)
		st.generate_normals()
		var im := ImporterMesh.new()                      # and simpler ones for further off, by Godot itself
		st.index()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, paint())
		im.generate_lods(50.0, 60.0, [])
		return im.get_mesh()
	var m := st.commit()
	m.surface_set_material(0, paint())
	return m


## The same with a second layer for the flags and stars (what's made of boxes has numbered corners, and loose pieces in the same layer aren't drawn)
static func _done_marked(st: SurfaceTool, mk: SurfaceTool) -> Mesh:
	var m: ArrayMesh = _done(st, false)
	mk.generate_normals()
	mk.commit(m)
	for i in m.get_surface_count():
		m.surface_set_material(i, paint())
	return m


static func _ball(st: SurfaceTool, at: Vector3, r: Vector3, c: Color, sides := 10) -> void:
	var rings := []
	for i in 7:
		var a := -PI / 2 + PI * i / 6.0
		rings.append([at + Vector3(0, sin(a) * r.y, 0), Vector3(maxf(cos(a), 0.02) * r.x, 0, 0), Vector3(0, 0, -maxf(cos(a), 0.02) * r.z), c])
	_loft(st, rings, sides, false)


const KINDS := preload("res://scripts/data/kinds.gd")

static func _key(k: String, n: int, army_: String) -> String:
	return "%s%s%d%s" % [k, army_, n % 5, "" if k != "ally" else str(n % 3)]


## Everybody a level will need, made while the town loads: a wave of new faces made the game stutter (December 2026). One after another, on the main thread: made on several threads at once
## it was quicker, and once in fifty games it crashed (Godot 4.8 runs the same script on two threads badly the first time).
static func ahead(level_: String, armies: Array) -> void:
	for k: String in ["player"] + KINDS.OF.get(level_, []):
		for a: String in (armies if k == "soldier" and not armies.is_empty() else [""]):
			for n in (15 if k == "ally" else 5):
				parts(k, n + (n * 5 if k in ["today", "today_w"] else 0), a)


static func parts(k: String, n: int, army_ := "") -> Dictionary:
	var key := _key(k, n, army_)
	if not _made.has(key):
		_made[key] = _build(k, n, army_)
	return _made[key]


static func _build(k: String, n: int, army_: String) -> Dictionary:
	var v := n % 5
	var key := _key(k, n, army_)
	var mark := Marks.of(k, army_)
	var mongol := k in ["raider", "archer", "heavy", "rider", "chief", "tatar"]
	var cossack := k in ["cossack", "musketeer", "ataman"]
	var dead := k in ["utopek", "strzyga"]
	var skin: Color = TAN if mongol else SKIN
	if dead:
		skin = [Color(0.42, 0.50, 0.42, 0.25), Color(0.38, 0.46, 0.44, 0.25), Color(0.46, 0.50, 0.40, 0.25)][v % 3]
		if k == "strzyga":                                # grey-white, as if she'd never seen the sun
			skin = Color(0.78, 0.78, 0.76, 0.25)
	var coat: Color = DEEL[v] if mongol else WOOL[(v + (2 if k == "woman" else 0)) % WOOL.size()]
	var legs := Color(0.26, 0.21, 0.16)
	var now_ := k in ["today", "today_w"]
	if now_:                                              # people of today: jackets and coats, jeans
		coat = [Color(0.10, 0.12, 0.18), Color(0.55, 0.12, 0.10), Color(0.30, 0.31, 0.33), Color(0.62, 0.52, 0.38), Color(0.14, 0.26, 0.22), Color(0.07, 0.07, 0.08), Color(0.48, 0.20, 0.32)][(n / 5) % 7]
		legs = [Color(0.20, 0.26, 0.40), Color(0.13, 0.13, 0.15), Color(0.32, 0.30, 0.27)][(n / 3) % 3]
	if cossack:                                           # a żupan of red, blue, green or brown; wide trousers
		coat = [Color(0.55, 0.11, 0.10), Color(0.20, 0.26, 0.50), Color(0.28, 0.34, 0.20), Color(0.50, 0.32, 0.15), Color(0.42, 0.13, 0.22)][(v + n / 5) % 5]
		legs = [Color(0.18, 0.24, 0.48), Color(0.58, 0.14, 0.12), Color(0.22, 0.20, 0.18)][n % 3]
		if k == "ataman":
			coat = Color(0.58, 0.08, 0.09)
			legs = Color(0.16, 0.20, 0.42)
	elif k == "hajduk":                                   # the Polish foot soldier's blue
		coat = Color(0.22, 0.30, 0.54).darkened(0.03 * v)
		legs = Color(0.25, 0.30, 0.46)
	if UNI.has(k):
		var u: Dictionary = UNI[k]
		coat = (u["coat"] as Color).darkened(0.025 * v) if u.has("coat") else WOOL[v]
		legs = u.get("legs", coat.darkened(0.12))
		if u.has("skin"):
			skin = (u["skin"] as Color).lightened(0.05 * float(v % 3))
	var out := {}
	if k == "shield":
		var s := _new()
		_loft(s, [_z(0.02, 0.36, 0.36, FUR), _z(-0.02, 0.35, 0.35, Color(0.42, 0.16, 0.12)), _z(-0.05, 0.26, 0.26, Color(0.50, 0.20, 0.13)), _z(-0.07, 0.11, 0.11, IRON), _z(-0.12, 0.05, 0.05, IRON)], 16)
		out["round"] = _done(s)
		return out
	if k == "horse":
		return _horse(key, v)
	if dead:
		coat = Color(0.25, 0.25, 0.20, 0.25).lerp(coat, 0.25)
		coat.a = 0.25
		legs = Color(0.17, 0.18, 0.15, 0.25)
	if k in ["guard", "captain"]:
		legs = MAIL.darkened(0.2)
	if k == "monk":
		coat = Color(0.30, 0.22, 0.15)
	if k == "smith":
		coat = Color(0.52, 0.44, 0.34)
	if k == "bowman":
		coat = Color(0.40, 0.42, 0.26)
	var war := k in ["soldier", "trooper", "ally"]
	if k == "soldier":                                    # each army its own colour (asked), faces covered
		coat = (Marks.ARMY[army_][0] if Marks.ARMY.has(army_) else Color(0.27, 0.29, 0.25)).darkened(0.03 * v)
		legs = coat.darkened(0.08)
		skin = Color(0.11, 0.11, 0.115)
	elif k == "trooper":                                  # the Polish army's green
		coat = Color(0.31, 0.35, 0.22).lerp(Color(0.36, 0.33, 0.24), 0.15 * v)
		legs = coat.darkened(0.05)
	elif k == "priest":
		coat = Color(0.055, 0.055, 0.065)
		legs = coat
	elif k == "ally":                                     # American, British, Japanese: by who they are (n % 3)
		coat = [Color(0.52, 0.47, 0.36), Color(0.40, 0.38, 0.28), Color(0.29, 0.35, 0.25)][n % 3]
		legs = coat.darkened(0.06)
	elif k == "poludnica":                                # the noon lady: white, to the ground
		coat = Color(0.94, 0.93, 0.88)
		legs = coat
		skin = Color(0.90, 0.86, 0.80, A_SKIN)
	elif k == "hero" or k in SUITS:                      # suits: his is a white shirt with the sleeves rolled up, he's got work to do; navy, midnight blue and charcoal
		coat = {"hero": Color(0.90, 0.90, 0.88), "leader": Color(0.10, 0.14, 0.27), "pmuk": Color(0.07, 0.09, 0.19), "pmjp": Color(0.25, 0.25, 0.27)}[k]
		legs = {"hero": Color(0.07, 0.08, 0.12)}.get(k, coat.darkened(0.08))
		if k == "leader":
			skin = Color(0.62, 0.43, 0.30, A_SKIN)
		elif k == "pmjp":
			skin = Color(0.82, 0.65, 0.50, A_SKIN)
	if k == "player":
		coat = [Color(0.23, 0.30, 0.46), Color(0.46, 0.18, 0.15), Color(0.26, 0.38, 0.22), Color(0.48, 0.38, 0.20), Color(0.35, 0.25, 0.4)][v]
	# ---- the body
	var t := _new()
	var belt := Color(0.22, 0.13, 0.08, A_HIDE)
	if cossack or k == "hajduk":                          # a sash of coloured silk
		belt = [Color(0.78, 0.60, 0.20), Color(0.28, 0.46, 0.30), Color(0.70, 0.12, 0.12)][v % 3]
	var hem: float = {"woman": 0.10, "monk": 0.12, "priest": 0.08, "poludnica": 0.04, "strzyga": 0.30, "guard": 0.52, "captain": 0.48, "heavy": 0.42, "today": 0.84, "today_w": 0.50, "soldier": 0.82, "trooper": 0.82,
		"ally": 0.82, "hero": 0.90, "leader": 0.74, "pmuk": 0.76, "pmjp": 0.78, "hajduk": 0.55, "ataman": 0.40}.get(k, UNI[k]["hem"] if UNI.has(k) else (0.50 if mongol else 0.60))
	var flare := 0.30 if k in ["woman", "monk", "hwoman"] else 0.22 if k == "pope" else (0.19 if k in ["today", "soldier", "trooper", "ally", "hero", "leader", "pmuk", "pmjp"] else (0.24 if k == "priest" else 0.225))
	var chest: Color = coat
	var skirt: Color = coat.darkened(0.08)
	if k == "guard":
		chest = Color(0.16, 0.27, 0.52)
		skirt = Color(0.15, 0.25, 0.48)
	elif k == "captain":
		chest = MAIL
		skirt = MAIL
	elif k in ["heavy", "chief"]:
		chest = IRON.darkened(0.15)
		skirt = IRON.darkened(0.28)
	var folds := 0.0 if mongol or k in ["guard", "captain", "chief", "heavy"] or hem > 0.75 else (0.040 if hem < 0.35 else 0.022)          # (what has a trim or a mail skirt under it stays smooth)
	_loft(t, _smooth([_y(hem, flare, flare * 0.86, skirt), _y(0.80, 0.197 + maxf(0.0, flare - 0.225) * 0.42, 0.152 + maxf(0.0, flare - 0.225) * 0.40, skirt), _y(0.91, 0.192, 0.143, skirt), _y(0.985, 0.170, 0.127, chest), _y(1.02, 0.170, 0.128, belt), _y(1.06, 0.170, 0.128, belt), _y(1.10, 0.178, 0.132, chest),
		_y(1.24, 0.200, 0.142, chest), _y(1.36, 0.204, 0.128, chest), _y(1.41, 0.180, 0.110, chest), _y(1.448, 0.125, 0.088, chest), _y(1.49, 0.068, 0.066, skin)], 3, [[1.13, 0.06, 0.010]]), 22, true, folds)
	if not k in ["heavy", "chief", "captain", "guard"]:   # the round of the shoulder, so that the arms grow out of him
		for s: float in [-1.0, 1.0]:
			_ball(t, Vector3(0.172 * s, 1.374, 0.0), Vector3(0.072, 0.062, 0.066), chest, 14)
	if k == "guard":                                      # mail under the blue, and a gold cross of trim
		_loft(t, [_y(0.40, 0.215, 0.185, MAIL), _y(0.60, 0.205, 0.175, MAIL)], 22, false)
		_loft(t, [_y(1.33, 0.212, 0.134, MAIL), _y(1.42, 0.165, 0.112, MAIL), _y(1.50, 0.085, 0.082, MAIL)], 22, false)
		_loft(t, [_y(0.525, 0.229, 0.197, Color(0.86, 0.66, 0.20)), _y(0.56, 0.224, 0.192, Color(0.86, 0.66, 0.20))], 22, false)
	if k in ["heavy", "chief"]:                           # rows of small plates, laced
		for i in 9:
			var y := 0.46 + i * 0.105
			var w := 0.232 - 0.06 * smoothstep(0.45, 1.0, y) + 0.045 * smoothstep(1.02, 1.25, y)
			_loft(t, [_y(y, w, w * 0.74, IRON.darkened(0.25)), _y(y + 0.085, w - 0.014, w * 0.70, IRON)], 22, false)
	if k in ["captain", "chief", "ataman"]:               # a cloak
		var cl := Color(0.16, 0.27, 0.52) if k == "captain" else (Color(0.45, 0.10, 0.08) if k == "chief" else Color(0.20, 0.10, 0.30))
		_loft(t, [_y(0.30, 0.30, 0.10, cl.darkened(0.1), 0, 0.20), _y(0.9, 0.25, 0.07, cl, 0, 0.17), _y(1.36, 0.22, 0.07, cl, 0, 0.09), _y(1.46, 0.12, 0.06, FUR if k != "captain" else cl, 0, 0.03)], 12)
	if mongol and k != "heavy":                           # the coat folds over to one side; a fur edge below
		_loft(t, [_y(hem - 0.01, flare + 0.012, flare * 0.86 + 0.012, FUR), _y(hem + 0.045, flare + 0.004, flare * 0.86 + 0.004, FUR)], 22, false)
		_loft(t, [[Vector3(0.10, 1.40, -0.105), Vector3(0.028, 0, 0), Vector3(0, 0, -0.02), belt.lightened(0.25)], [Vector3(-0.09, 1.10, -0.132), Vector3(0.028, 0, 0), Vector3(0, 0, -0.02), belt.lightened(0.25)]], 6)
	if k in ["archer", "bowman", "rider", "tatar"]:       # a quiver
		_loft(t, [[Vector3(-0.14, 0.86, 0.15), Vector3(0.05, 0.02, 0), Vector3(0, 0, 0.04), belt], [Vector3(0.06, 1.34, 0.16), Vector3(0.06, 0.02, 0), Vector3(0, 0, 0.05), belt.lightened(0.1)]], 8)
		for i in 5:
			_loft(t, [[Vector3(0.03 + 0.015 * i, 1.34, 0.14 + 0.01 * i), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), Color(0.8, 0.78, 0.7)], [Vector3(0.07 + 0.018 * i, 1.47, 0.15 + 0.01 * i), Vector3(0.016, 0, 0), Vector3(0, 0, 0.016), Color(0.62, 0.16, 0.12)]], 5)
	if war:                                               # a vest of plates and pouches
		var vc := coat.darkened(0.22)
		_loft(t, [_y(0.98, 0.190, 0.150, vc), _y(1.06, 0.196, 0.156, vc), _y(1.30, 0.212, 0.150, vc), _y(1.38, 0.190, 0.130, vc)], 22, false)
		for s: float in [-0.09, 0.0, 0.09]:
			_loft(t, [[Vector3(s, 1.02, -0.165), Vector3(0.036, 0, 0), Vector3(0, 0, -0.03), vc.darkened(0.15)], [Vector3(s, 1.14, -0.168), Vector3(0.036, 0, 0), Vector3(0, 0, -0.03), vc.darkened(0.1)]], 6)
		var pk := vc.darkened(0.10)                      # a pack on the back, its lid, two pouches and the straps over the shoulders
		_loft(t, [_y(0.99, 0.135, 0.065, pk, 0, 0.215), _y(1.02, 0.150, 0.080, pk, 0, 0.215), _y(1.34, 0.145, 0.080, pk, 0, 0.210), _y(1.39, 0.110, 0.055, pk.lightened(0.06), 0, 0.200)], 8)
		for s: float in [-1.0, 1.0]:
			_loft(t, [_y(1.00, 0.030, 0.045, pk.darkened(0.12), 0.165 * s, 0.200), _y(1.17, 0.030, 0.045, pk.darkened(0.12), 0.165 * s, 0.200)], 6)
			_loft(t, [[Vector3(0.105 * s, 1.05, -0.158), Vector3(0.018, 0, 0), Vector3(0, 0, -0.01), pk.darkened(0.2)], [Vector3(0.115 * s, 1.30, -0.150), Vector3(0.018, 0, 0), Vector3(0, 0, -0.01), pk.darkened(0.2)],
				[Vector3(0.120 * s, 1.435, -0.02), Vector3(0.018, 0, 0), Vector3(0, 0.01, -0.01), pk.darkened(0.2)], [Vector3(0.115 * s, 1.36, 0.150), Vector3(0.018, 0, 0), Vector3(0, 0, 0.01), pk.darkened(0.2)]], 6)
		_loft(t, [_y(1.20, 0.020, 0.016, Color(0.05, 0.05, 0.05), 0.155, -0.120), _y(1.33, 0.020, 0.016, Color(0.05, 0.05, 0.05), 0.158, -0.105), _y(1.335, 0.004, 0.004, Color(0.05, 0.05, 0.05), 0.158, -0.105), _y(1.56, 0.003, 0.003, Color(0.05, 0.05, 0.05), 0.170, -0.090)], 6)
		_loft(t, [_y(0.72, 0.030, 0.050, Color(0.06, 0.06, 0.06), 0.190, -0.01), _y(0.88, 0.034, 0.045, Color(0.06, 0.06, 0.06), 0.195, -0.01)], 6)          # a holster
		_loft(t, [_y(0.79, 0.150, 0.105, legs), _y(0.93, 0.172, 0.130, legs)], 12)          # the seat of his trousers
		if mark != "":
			var own: String = mark if k != "ally" else ["us", "gb", "jp"][n % 3]          # (the allies: white and red on the arm, their own flag on the chest and back)
			Marks.flag(t, own, Vector3(-0.075, 1.265, -0.172), Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 0.115, 0.080)
			Marks.flag(t, own, Vector3(0, 1.20, 0.298), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.230, 0.155)
	if k == "hero" or k in SUITS:                         # shirt, collar and tie; lapels, buttons and a flag pin on the suits; braces and the sash on him
		var shirt := Color(0.94, 0.94, 0.92)
		var tie: Color = {"hero": Color(0.74, 0.05, 0.10), "leader": Color(0.70, 0.08, 0.12), "pmuk": Color(0.62, 0.07, 0.14), "pmjp": Color(0.20, 0.26, 0.46)}[k]
		_loft(t, [_y(1.12, 0.020, 0.010, shirt, 0, -0.140), _y(1.30, 0.052, 0.018, shirt, 0, -0.136), _y(1.44, 0.070, 0.022, shirt, 0, -0.100)], 8)
		_loft(t, [_y(1.435, 0.088, 0.078, shirt), _y(1.475, 0.074, 0.070, shirt)], 12, false)
		_loft(t, [_y(1.07, 0.006, 0.008, tie, 0, -0.158), _y(1.13, 0.030, 0.010, tie, 0, -0.160), _y(1.36, 0.018, 0.010, tie, 0, -0.145), _y(1.40, 0.026, 0.014, tie, 0, -0.128), _y(1.425, 0.018, 0.012, tie, 0, -0.112)], 6)
		if k == "hero":
			for s: float in [-1.0, 1.0]:
				_loft(t, [[Vector3(0.095 * s, 1.04, -0.140), Vector3(0.014, 0, 0), Vector3(0, 0, -0.006), Color(0.07, 0.07, 0.09)], [Vector3(0.105 * s, 1.27, -0.148), Vector3(0.014, 0, 0), Vector3(0, 0, -0.006), Color(0.07, 0.07, 0.09)], [Vector3(0.108 * s, 1.37, -0.126), Vector3(0.014, 0, 0), Vector3(0, 0.003, -0.006), Color(0.07, 0.07, 0.09)], [Vector3(0.112 * s, 1.445, -0.050), Vector3(0.014, 0, 0), Vector3(0, 0.006, -0.004), Color(0.07, 0.07, 0.09)], [Vector3(0.112 * s, 1.450, 0.030), Vector3(0.014, 0, 0), Vector3(0, 0.006, 0.002), Color(0.07, 0.07, 0.09)]], 5)
			for w: Array in [[0.040, Marks.WHITE, 0.0], [0.040, Marks.RED, -0.056]]:          # the sash: a white stripe and a red one, side by side
				_loft(t, [[Vector3(0.175, 1.40 + w[2], -0.105), Vector3(0.02, w[0], 0), Vector3(0, 0, -0.012), w[1]], [Vector3(0.02, 1.235 + w[2], -0.170), Vector3(0.012, w[0], 0), Vector3(0, 0, -0.012), w[1]], [Vector3(-0.165, 1.05 + w[2], -0.128), Vector3(0.02, w[0], 0), Vector3(0, 0, -0.012), w[1]]], 6)
			_loft(t, [_y(0.86, 0.158, 0.118, legs), _y(0.99, 0.174, 0.132, legs)], 22, false)
		else:
			var lap := coat.lightened(0.10)
			for s: float in [-1.0, 1.0]:
				_loft(t, [[Vector3(0.030 * s, 1.12, -0.154), Vector3(0.010, 0, 0), Vector3(0, 0, -0.008), lap], [Vector3(0.088 * s, 1.30, -0.150), Vector3(0.034, 0, 0), Vector3(0, 0, -0.008), lap], [Vector3(0.092 * s, 1.40, -0.112), Vector3(0.026, 0, 0), Vector3(0, 0, -0.008), lap]], 5)
				_loft(t, [_y(0.90, 0.046, 0.010, coat.darkened(0.18), 0.115 * s, -0.142), _y(0.925, 0.046, 0.010, coat.darkened(0.18), 0.115 * s, -0.142)], 5)
			for i in 2:
				_ball(t, Vector3(0.012, 1.00 + 0.07 * i, -0.158), Vector3(0.009, 0.009, 0.005), Color(0.05, 0.05, 0.05), 6)
			Marks.flag(t, mark, Vector3(-0.112, 1.285, -0.165), Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 0.066, 0.043)
			_loft(t, [_y(1.22, 0.034, 0.010, shirt, 0.108, -0.158), _y(1.245, 0.034, 0.010, shirt, 0.108, -0.158)], 5)          # a handkerchief
	if k == "priest":                                     # the white collar
		_loft(t, [_y(1.44, 0.150, 0.100, Color(0.92, 0.92, 0.90)), _y(1.47, 0.110, 0.090, Color(0.92, 0.92, 0.90))], 12, false)
	if k == "smith":
		_loft(t, [_y(0.50, 0.17, 0.03, Color(0.24, 0.15, 0.09), 0, -0.185), _y(1.28, 0.12, 0.03, Color(0.27, 0.17, 0.10), 0, -0.13)], 8)
	if dead:                                              # weed from the river
		for i in 6:
			var a := 1.05 * i + v
			_loft(t, [[Vector3(cos(a) * 0.19, 1.38, sin(a) * 0.12), Vector3(0.018, 0, 0), Vector3(0, 0, 0.012), Color(0.16, 0.24, 0.10, 0.25)], [Vector3(cos(a) * 0.24, 0.85 - 0.06 * float(i % 3), sin(a) * 0.19), Vector3(0.012, 0, 0), Vector3(0, 0, 0.010), Color(0.13, 0.20, 0.09, 0.25)]], 4)
	if UNI.has(k):
		_uni_body(t, k, coat)
	out["torso"] = _done(t)
	# ---- the head: chin, cheeks, brow; nose, eyes, ears, hair
	var h := _new()
	var she := k in ["woman", "today_w", "hwoman", "poludnica", "witch", "babajaga"]
	var eye := Color(0.85, 0.88, 0.70, 0.25) if k != "strzyga" else Color(0.9, 0.05, 0.03, 0.25)
	if dead:
		_loft(h, [_y(-0.03, 0.058, 0.060, skin), _y(0.03, 0.055, 0.062, skin, 0, -0.012), _y(0.065, 0.066, 0.080, skin, 0, -0.018), _y(0.115, 0.080, 0.096, skin, 0, -0.010), _y(0.165, 0.084, 0.100, skin, 0, -0.004), _y(0.215, 0.078, 0.094, skin), _y(0.255, 0.052, 0.064, skin), _y(0.272, 0.012, 0.014, skin)], 14)
		_loft(h, [[Vector3(0, 0.170, -0.100), Vector3(0.010, 0, 0), Vector3(0, 0.004, -0.006), skin], [Vector3(0, 0.122, -0.112), Vector3(0.017, 0, 0), Vector3(0, 0.006, -0.018), skin.darkened(0.06)]], 6)
		for s: float in [-1.0, 1.0]:
			_ball(h, Vector3(0.033 * s, 0.163, -0.094), Vector3(0.011, 0.008, 0.008), eye, 6)
			_loft(h, [[Vector3(0.018 * s, 0.183, -0.101), Vector3(0, 0.005, 0), Vector3(0, 0, -0.006), FUR.darkened(0.3)], [Vector3(0.052 * s, 0.182, -0.090), Vector3(0, 0.004, 0), Vector3(0, 0, -0.006), FUR.darkened(0.3)]], 4)
			_ball(h, Vector3(0.086 * s, 0.145, 0.005), Vector3(0.010, 0.026, 0.016), skin.darkened(0.05), 6)
		_loft(h, [[Vector3(-0.024, 0.088, -0.094), Vector3(0, 0.004, 0), Vector3(0, 0, -0.005), Color(0.45, 0.24, 0.20)], [Vector3(0.024, 0.088, -0.094), Vector3(0, 0.004, 0), Vector3(0, 0, -0.005), Color(0.45, 0.24, 0.20)]], 4)
	var hair: Color = [Color(0.22, 0.14, 0.08), Color(0.36, 0.24, 0.12), Color(0.12, 0.09, 0.07), Color(0.55, 0.42, 0.24), Color(0.45, 0.43, 0.40)][v]
	if mongol:
		hair = Color(0.07, 0.06, 0.06)
	if UNI.has(k) and UNI[k].has("hair"):
		hair = UNI[k]["hair"]
	if k == "hero" or k in SUITS:
		hair = {"hero": Color(0.20, 0.16, 0.13), "leader": Color(0.13, 0.11, 0.10), "pmuk": Color(0.15, 0.10, 0.07), "pmjp": Color(0.34, 0.34, 0.35)}[k]
	hair.a = A_HAIR
	if not dead:
		var how := {"stubble": 0.0 if she or k in ["pope", "priest", "hero", "pmjp"] else [0.35, 0.10, 0.55, 0.0, 0.45][v]}
		if k == "soldier":
			how["mask"] = SKIN
		if k in ["woman", "guard", "bowman", "babajaga"]:                # (under the scarf, under the mail)
			how["ears"] = false
		Face.face(h, skin, v if not k in SUITS and k != "hero" else {"hero": 1, "leader": 2, "pmuk": 3, "pmjp": 0}[k], she, hair.darkened(0.25) if hair.get_luminance() < 0.5 else hair.darkened(0.4), how)
	if dead:
		hair = Color(0.12, 0.13, 0.09, 0.25)
	if cossack or k == "hajduk":                          # the long moustache, hanging down past the chin
		var mc: Color = hair if k != "ataman" else Color(0.52, 0.50, 0.47, A_HAIR)
		for s: float in [-1.0, 1.0]:
			_loft(h, [[Vector3(0.004 * s, 0.104, -0.108), Vector3(0, 0.007, 0), Vector3(0, 0, -0.006), mc], [Vector3(0.046 * s, 0.086, -0.094), Vector3(0, 0.006, 0), Vector3(0, 0, -0.005), mc],
				[Vector3(0.056 * s, 0.030, -0.084), Vector3(0, 0.003, 0), Vector3(0, 0, -0.003), mc]], 5)
	if cossack:                                           # the head shaved but for the topknot, curled down over the left ear
		_loft(h, [[Vector3(0, 0.272, 0.0), Vector3(0.017, 0, 0), Vector3(0, 0, 0.017), hair], [Vector3(0.05, 0.266, 0.0), Vector3(0, 0.014, 0), Vector3(0, 0, 0.014), hair],
			[Vector3(0.092, 0.20, 0.012), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), hair], [Vector3(0.098, 0.115, 0.02), Vector3(0.006, 0, 0), Vector3(0, 0, 0.006), hair]], 6)
	elif mongol:                                          # moustache; the plait behind the ear
		for s: float in [-1.0, 1.0]:
			_loft(h, [[Vector3(0.004 * s, 0.104, -0.106), Vector3(0, 0.006, 0), Vector3(0, 0, -0.005), hair], [Vector3(0.042 * s, 0.080, -0.090), Vector3(0, 0.004, 0), Vector3(0, 0, -0.004), hair]], 5)
			_loft(h, [[Vector3(0.080 * s, 0.13, 0.03), Vector3(0.014, 0, 0), Vector3(0, 0, 0.014), hair], [Vector3(0.105 * s, -0.10, 0.02), Vector3(0.010, 0, 0), Vector3(0, 0, 0.010), hair]], 6)
	elif k == "today_w":                                 # long hair
		_loft(h, _smooth([_y(0.10, 0.082, 0.070, hair, 0, 0.040), _y(0.17, 0.094, 0.094, hair, 0, 0.022), _y(0.235, 0.088, 0.098, hair, 0, 0.010), _y(0.282, 0.050, 0.060, hair, 0, 0.006), _y(0.292, 0.010, 0.012, hair)], 2), 24)
		_loft(h, [_y(0.20, 0.090, 0.050, hair, 0, 0.060), _y(0.02, 0.095, 0.050, hair, 0, 0.075), _y(-0.14, 0.080, 0.040, hair, 0, 0.070)], 10)
	elif not (k in ["woman", "guard", "soldier"]) and not cossack:
		_loft(h, _smooth([_y(0.10, 0.082, 0.070, hair, 0, 0.040), _y(0.17, 0.092, 0.092, hair, 0, 0.024), _y(0.235, 0.086, 0.096, hair, 0, 0.010), _y(0.278, 0.050, 0.060, hair, 0, 0.006), _y(0.290, 0.010, 0.012, hair)], 2), 24)
		if k == "today" and v % 3 == 0:                  # a woolly hat
			var c := coat.lightened(0.25)
			_loft(h, _smooth([_y(0.17, 0.094, 0.104, c), _y(0.25, 0.088, 0.098, c), _y(0.30, 0.050, 0.058, c), _y(0.315, 0.012, 0.012, c)], 2), 24)
		if k in ["captain", "smith", "monk", "leader"] or (k in ["man", "bowman", "player"] and v % 2 == 0):       # a beard
			var bc: Color = Color(0.55, 0.53, 0.50, A_HAIR) if k == "captain" else hair
			_loft(h, [_y(0.150, 0.071, 0.040, bc, 0, -0.040), _y(0.122, 0.0745, 0.047, bc, 0, -0.046), _y(0.100, 0.074, 0.050, bc, 0, -0.050), _y(0.055, 0.066, 0.052, bc, 0, -0.048), _y(0.005, 0.040, 0.032, bc, 0, -0.062), _y(-0.030, 0.012, 0.012, bc, 0, -0.066)], 10)
	if k == "pmjp":                                      # glasses
		for s: float in [-1.0, 1.0]:
			for i in 10:
				var a0 := TAU * i / 10.0
				var a1 := TAU * (i + 1) / 10.0
				_loft(h, [[Vector3(0.036 * s + cos(a0) * 0.024, 0.163 + sin(a0) * 0.017, -0.108), Vector3(0, 0.003, 0), Vector3(0, 0, 0.003), Color(0.04, 0.04, 0.04)], [Vector3(0.036 * s + cos(a1) * 0.024, 0.163 + sin(a1) * 0.017, -0.108), Vector3(0, 0.003, 0), Vector3(0, 0, 0.003), Color(0.04, 0.04, 0.04)]], 4)
			_loft(h, [[Vector3(0.060 * s, 0.166, -0.104), Vector3(0, 0.003, 0), Vector3(0.003, 0, 0), Color(0.04, 0.04, 0.04)], [Vector3(0.090 * s, 0.162, 0.0), Vector3(0, 0.003, 0), Vector3(0.003, 0, 0), Color(0.04, 0.04, 0.04)]], 4)
	match k:
		"raider", "archer", "rider", "tatar":             # a felt hat with a fur brim
			var c := coat.lerp(Color(0.50, 0.16, 0.12), 0.45)
			_loft(h, _smooth([_y(0.185, 0.118, 0.128, FUR), _y(0.215, 0.128, 0.138, FUR.lightened(0.08)), _y(0.250, 0.112, 0.122, FUR)], 2), 24)
			_loft(h, _smooth([_y(0.24, 0.096, 0.106, c), _y(0.31, 0.066, 0.074, c), _y(0.40, 0.014, 0.014, c.lightened(0.1)), _y(0.43, 0.010, 0.010, Color(0.7, 0.1, 0.08))], 2), 24)
			for s: float in [-1.0, 1.0]:
				_loft(h, [[Vector3(0.096 * s, 0.20, 0.0), Vector3(0.014, 0, 0), Vector3(0, 0, 0.055), FUR], [Vector3(0.090 * s, 0.07, -0.005), Vector3(0.010, 0, 0), Vector3(0, 0, 0.035), FUR.darkened(0.1)]], 8)
		"heavy", "chief":                                 # a pointed iron helmet with plates hanging round the neck
			var g := IRON if k == "heavy" else Color(0.72, 0.56, 0.24, 0.5)
			_loft(h, _smooth([_y(0.180, 0.104, 0.116, g.darkened(0.2)), _y(0.215, 0.104, 0.116, g), _y(0.275, 0.078, 0.088, g), _y(0.335, 0.034, 0.038, g), _y(0.42, 0.006, 0.006, g)], 2), 24)
			_loft(h, _smooth([_y(0.190, 0.108, 0.108, IRON.darkened(0.3), 0, 0.022), _y(0.06, 0.128, 0.118, IRON.darkened(0.2), 0, 0.034), _y(-0.03, 0.150, 0.130, IRON.darkened(0.3), 0, 0.036)], 2), 24, false)
			if k == "chief":
				_loft(h, [_y(0.42, 0.012, 0.012, Color(0.75, 0.1, 0.08)), _y(0.55, 0.035, 0.035, Color(0.75, 0.1, 0.08), 0, 0.03), _y(0.52, 0.02, 0.02, Color(0.6, 0.07, 0.06), 0, 0.12)], 8)
		"cossack", "musketeer", "ataman":                 # a fur kołpak with a cloth top falling to one side (not every Cossack wears one)
			if k != "cossack" or v % 3 != 0:
				var top: Color = coat.lightened(0.12) if k != "ataman" else Color(0.62, 0.06, 0.08)
				var fur: Color = Color(0.12, 0.10, 0.09) if (v % 2 == 0 or k == "ataman") else FUR
				_loft(h, _smooth([_y(0.17, 0.106, 0.116, fur), _y(0.22, 0.114, 0.124, fur.lightened(0.05)), _y(0.30, 0.106, 0.116, fur), _y(0.335, 0.098, 0.108, fur.darkened(0.1))], 2), 24)
				_loft(h, [_y(0.33, 0.092, 0.102, top), _y(0.37, 0.060, 0.064, top, 0.03, 0.01), _y(0.35, 0.034, 0.034, top, 0.11, 0.02), _y(0.26, 0.018, 0.018, top.darkened(0.1), 0.15, 0.03)], 8)
				if k == "ataman":                            # a heron's plume, pinned with a brooch
					_loft(h, [_y(0.30, 0.012, 0.012, Color(0.80, 0.62, 0.20), 0, -0.10), _y(0.52, 0.022, 0.010, Color(0.95, 0.95, 0.92), 0, -0.06), _y(0.62, 0.006, 0.006, Color(0.95, 0.95, 0.92), 0, 0.02)], 6)
		"hajduk":                                         # a tall red felt cap with a dark brim
			var cap := Color(0.62, 0.10, 0.10)
			_loft(h, _smooth([_y(0.17, 0.110, 0.120, Color(0.10, 0.09, 0.08)), _y(0.225, 0.116, 0.126, Color(0.12, 0.10, 0.09)), _y(0.25, 0.100, 0.110, cap), _y(0.36, 0.080, 0.088, cap, 0, 0.012), _y(0.40, 0.030, 0.034, cap, 0, 0.02)], 2), 24)
		"guard", "bowman":                                # the kettle hat, over mail
			_loft(h, _smooth([_y(-0.05, 0.110, 0.108, MAIL, 0, 0.008), _y(0.06, 0.088, 0.086, MAIL, 0, 0.022), _y(0.20, 0.098, 0.098, MAIL, 0, 0.018)], 2), 24, false)
			_loft(h, _smooth([_y(0.185, 0.172, 0.182, IRON.darkened(0.1)), _y(0.205, 0.108, 0.118, IRON), _y(0.260, 0.092, 0.102, IRON), _y(0.300, 0.044, 0.050, IRON), _y(0.312, 0.006, 0.006, IRON)], 2), 24)
		"woman":                                          # a white cloth over the hair
			var w := Color(0.86, 0.83, 0.76)
			_loft(h, _smooth([_y(-0.04, 0.115, 0.110, w, 0, 0.03), _y(0.05, 0.088, 0.082, w, 0, 0.038), _y(0.16, 0.098, 0.092, w, 0, 0.024), _y(0.24, 0.088, 0.096, w, 0, 0.010), _y(0.285, 0.045, 0.055, w, 0, 0.008), _y(0.295, 0.008, 0.010, w)], 2), 24)
		"man", "player":                                  # a hood thrown back, or a wool cap
			if v % 2 == 1:
				_loft(h, _smooth([_y(0.205, 0.100, 0.112, coat.darkened(0.25)), _y(0.240, 0.098, 0.108, coat.darkened(0.2)), _y(0.290, 0.060, 0.070, coat.darkened(0.15)), _y(0.305, 0.010, 0.012, coat)], 2), 24)
			_loft(h, _smooth([_y(-0.09, 0.150, 0.125, coat.darkened(0.15), 0, 0.01), _y(-0.03, 0.115, 0.100, coat.darkened(0.12), 0, 0.02), _y(0.02, 0.085, 0.070, coat.darkened(0.2), 0, 0.045)], 2), 24)
		"soldier", "trooper", "ally":                    # a helmet with a cover
			var hc: Color = (Marks.ARMY[army_][1] if Marks.ARMY.has(army_) else Color(0.25, 0.27, 0.22)) if k == "soldier" else (Color(0.30, 0.33, 0.21) if k == "trooper" else coat.darkened(0.05))
			_loft(h, _smooth([_y(0.172, 0.118, 0.128, hc.darkened(0.1)), _y(0.197, 0.116, 0.126, hc), _y(0.282, 0.108, 0.118, hc), _y(0.342, 0.080, 0.088, hc), _y(0.377, 0.030, 0.034, hc), _y(0.384, 0.004, 0.004, hc)], 2), 24)
			if mark != "":                               # its colours round the helmet
				Marks.ring(h, mark, 0.200, 0.254, Vector2(0.1195, 0.1295), Vector2(0.1165, 0.1265))
			for s: float in [-1.0, 1.0]:                 # ear covers, and the chin strap
				_ball(h, Vector3(0.104 * s, 0.150, 0.010), Vector3(0.018, 0.040, 0.032), hc.darkened(0.3), 7)
				_loft(h, [[Vector3(0.096 * s, 0.13, -0.01), Vector3(0, 0, 0.008), Vector3(0.004, 0, 0), Color(0.06, 0.06, 0.06)], [Vector3(0.050 * s, 0.022, -0.070), Vector3(0, 0, 0.008), Vector3(0.004, 0, 0), Color(0.06, 0.06, 0.06)]], 4)
			if k == "soldier":                           # goggles on the front
				_loft(h, [[Vector3(-0.06, 0.300, -0.104), Vector3(0, 0.016, 0), Vector3(0, 0, -0.012), Color(0.05, 0.05, 0.05)], [Vector3(0.06, 0.300, -0.104), Vector3(0, 0.016, 0), Vector3(0, 0, -0.012), Color(0.05, 0.05, 0.05)]], 6)
		_ when UNI.has(k):
			_uni_hat(h, k, coat, hair)
		"monk":
			_loft(h, _smooth([_y(-0.10, 0.170, 0.140, coat, 0, 0.01), _y(-0.02, 0.125, 0.115, coat, 0, 0.03), _y(0.05, 0.080, 0.070, coat.darkened(0.2), 0, 0.065)], 2), 24)
	if dead:                                              # long wet hair over the face
		for i in 9:
			var a := PI * 0.10 + i * 0.36
			_loft(h, [[Vector3(cos(a) * 0.070, 0.25, 0.010 + sin(a) * 0.075), Vector3(0.016, 0, 0), Vector3(0, 0, 0.012), hair], [Vector3(cos(a) * 0.112, -0.02 - 0.05 * float(i % 3), sin(a) * 0.105), Vector3(0.013, 0, 0), Vector3(0, 0, 0.010), hair]], 5)
	out["head"] = _done(h)
	# ---- an arm, a little bent; a thigh; a shin and its boot
	var sl: Color = {"guard": MAIL, "captain": MAIL, "heavy": coat, "chief": coat}.get(k, coat)
	var cuff := sl.darkened(0.12)
	if k == "smith":
		sl = Color(0.62, 0.56, 0.46)
		cuff = skin
	var glove: Color = Color(0.09, 0.09, 0.09, A_HIDE) if war or k in ["zomo", "colonel"] else skin
	for side: float in [1.0, -1.0]:                       # (the right one, and the left)
		var ar := _new()
		_loft(ar, _smooth([_y(0.054, 0.018, 0.024, sl, -0.022 * side), _y(0.038, 0.044, 0.048, sl, -0.012 * side), _y(0.0, 0.060, 0.065, sl, -0.003 * side), _y(-0.05, 0.063, 0.067, sl), _y(-0.10, 0.060, 0.064, sl), _y(-0.27, 0.050, 0.054, sl), _y(-0.32, 0.048, 0.052, sl, 0, -0.012), _y(-0.44, 0.044, 0.046, cuff, 0, -0.060), _y(-0.50, 0.040 if k != "monk" else 0.075, 0.042, cuff, 0, -0.092)], 5, [[-0.30, 0.10, 0.028], [-0.43, 0.05, 0.022]]), 14)
		Face.hand(ar, side, glove)
		_loft(ar, [_y(-0.445, 0.049, 0.051, cuff.darkened(0.1), 0, -0.062), _y(-0.480, 0.046, 0.048, cuff.darkened(0.1), 0, -0.078)], 10, false)          # the edge of the sleeve
		if k == "hero":                                      # sleeves rolled over the elbow, bare forearms, and red boxing gloves with white cuffs
			_loft(ar, [_y(-0.265, 0.058, 0.062, sl.darkened(0.06)), _y(-0.325, 0.056, 0.060, sl.darkened(0.06), 0, -0.012)], 10, false)
			_loft(ar, [_y(-0.32, 0.050, 0.054, skin, 0, -0.012), _y(-0.46, 0.046, 0.048, skin, 0, -0.068)], 10, false)
			_loft(ar, [_y(-0.455, 0.056, 0.060, Marks.WHITE, 0, -0.066), _y(-0.515, 0.062, 0.066, Marks.WHITE, 0, -0.096)], 12)
			Face.ball(ar, Vector3(0, -0.590, -0.132), Vector3(0.086, 0.098, 0.096), GLOVE, 20, 14)
			for s: float in [-1.0, 1.0]:
				if s * side < 0.0:
					Face.ball(ar, Vector3(0.066 * s, -0.565, -0.165), Vector3(0.034, 0.056, 0.038), GLOVE, 14, 10)
		if war:                                               # an elbow pad
			_ball(ar, Vector3(0, -0.30, 0.040), Vector3(0.036, 0.050, 0.022), Color(0.08, 0.08, 0.08), 7)
		if k in ["heavy", "chief"]:
			for i in 3:
				_loft(ar, [_y(-0.02 - i * 0.075, 0.098 - i * 0.006, 0.100 - i * 0.006, IRON.darkened(0.2)), _y(0.05 - i * 0.075, 0.080 - i * 0.006, 0.084 - i * 0.006, IRON)], 10, false)
		if mark != "" and k != "hero":                         # who he belongs to (marks.gd)
			Marks.band(ar, mark, 1.0 if k not in ["heavy", "chief"] else 1.38)
		out["arm" if side > 0.0 else "arm_l"] = _done(ar)
	var th := _new()
	_loft(th, _smooth([_y(0.02, 0.080, 0.092, legs), _y(-0.16, 0.084, 0.090, legs), _y(-0.43, 0.058, 0.062, legs), _y(-0.47, 0.050, 0.054, legs)], 7, [[-0.40, 0.07, 0.022], [-0.06, 0.06, 0.012]]), 14)
	if war:                                               # a pocket on the side, a pad on the knee
		for s: float in [-1.0, 1.0]:
			_loft(th, [_y(-0.13, 0.020, 0.040, legs.darkened(0.14), 0.082 * s, 0.0), _y(-0.27, 0.020, 0.038, legs.darkened(0.14), 0.074 * s, 0.0)], 6)
		_ball(th, Vector3(0, -0.42, -0.052), Vector3(0.044, 0.058, 0.026), Color(0.08, 0.08, 0.08), 8)
	out["thigh"] = _done(th)
	var sh := _new()
	var bt: Color = legs if dead or war or now_ or k in SUITS or k == "hero" else (MAIL.darkened(0.2) if k in ["guard", "captain"] else BOOT)          # (today trousers go over the boots)
	_loft(sh, _smooth([_y(0.03, 0.055, 0.058, legs), _y(-0.06, 0.062, 0.068, bt, 0, 0.012), _y(-0.18, 0.060, 0.066, bt, 0, 0.014), _y(-0.36, 0.042, 0.048, bt, 0, 0.004), _y(-0.42, 0.045, 0.056, BOOT if not dead else skin)], 5, [[-0.05, 0.06, 0.018], [-0.36, 0.06, 0.030]]), 14)
	var shoe: Color = skin if dead else (Color(0.07, 0.065, 0.06, A_HIDE) if war or k in SUITS or k in ["hero", "zomo", "colonel"] else BOOT)
	if war:                                               # laced boots over the ankle
		_loft(sh, [_y(-0.27, 0.054, 0.060, shoe, 0, 0.008), _y(-0.36, 0.048, 0.054, shoe, 0, 0.004), _y(-0.425, 0.049, 0.062, shoe)], 10, false)
	_loft(sh, [_z(0.065, 0.034, 0.030, shoe, -0.440), _z(0.0, 0.046, 0.044, shoe, -0.428), _z(-0.10, 0.050, 0.034, shoe, -0.438), _z(-0.17, 0.036, 0.022, shoe, -0.448), _z(-0.205, 0.012, 0.014, shoe, -0.436 if mongol else -0.452)], 10)
	_loft(sh, [_z(0.070, 0.040, 0.008, shoe.darkened(0.45), -0.468), _z(-0.10, 0.054, 0.008, shoe.darkened(0.45), -0.470), _z(-0.200, 0.022, 0.008, shoe.darkened(0.45), -0.468)], 8)          # a sole
	if UNI.has(k) and UNI[k].has("gaiter"):               # gaiters to the knee, buttoned up the side
		var ga: Color = UNI[k]["gaiter"]
		_loft(sh, [_y(0.015, 0.064, 0.070, ga, 0, 0.004), _y(-0.18, 0.064, 0.070, ga, 0, 0.012), _y(-0.36, 0.048, 0.054, ga, 0, 0.004), _y(-0.415, 0.052, 0.066, ga, 0, -0.012)], 10, false)
		for s: float in [-1.0, 1.0]:
			for i in 5:
				_ball(sh, Vector3((0.064 - 0.003 * i) * s, -0.04 - 0.075 * i, 0.008), Vector3(0.006, 0.006, 0.006), Color(0.80, 0.62, 0.24, 0.5), 5)
	out["shin"] = _done(sh)
	return out


## The President of Poland's wings (asked): two great white wings, an eagle's, on his back
func _wings() -> void:
	for s: float in [-1.0, 1.0]:
		var w := Node3D.new()
		w.name = "wing_l" if s < 0.0 else "wing_r"
		w.position = Vector3(0.08 * s, 1.36, 0.16)
		w.scale = Vector3.ONE * 1.12
		_body.add_child(w)
		var key := "wing%d" % int(s)
		if not _made.has(key):
			var st := _new()
			for layer: Array in [[12, 0.56, 0.115, 0.185, 0.180, 0.0], [11, 0.34, 0.052, 0.165, 0.215, 0.022], [10, 0.19, 0.020, 0.140, 0.245, 0.040]]:          # the long feathers, and two rows of shorter ones over them
				for i in int(layer[0]):
					var k := i * 6.4 / (float(layer[0]) - 1.0)          # (longer to the tip)
					var turn := Basis.from_euler(Vector3(0.95 - k * 0.08, 0, s * (0.35 + k * 0.05)))
					var root := Vector3(s * (0.10 + k * 0.178), float(layer[4]) - k * 0.07 + float(layer[5]), 0.02 + k * 0.03)
					_feather(st, Transform3D(turn, root), (float(layer[1]) + float(layer[2]) * k) * 1.15, float(layer[3]), Color(0.95, 0.94, 0.90, A_HAIR).darkened(0.05 * float(i % 3)), Vector3.RIGHT, Vector3.UP)
			_made[key] = {"wing": _done(st)}
		_put(w, _made[key]["wing"], Vector3.ZERO)
		w.rotation = Vector3(0, s * 0.35, 0)


## One feather: from its root along z, as wide as that, bending down a little, with its quill
static func _feather(st: SurfaceTool, at: Transform3D, l: float, wide: float, c: Color, across: Vector3, up: Vector3) -> void:
	_next(st)
	var last := []
	for i in 9:
		var t := i / 8.0
		var w: float = wide * 0.5 * smoothstep(-0.10, 0.16, t) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.62) / 0.385, 2.0)))
		var o := Vector3(0, 0, l * t) - up * l * 0.07 * t * t
		var now := [at * (o - across * w - up * w * 0.16), at * (o + up * 0.004), at * (o + across * w - up * w * 0.16)]
		if i > 0:
			for k in 2:
				for q: Array in [[last, k], [now, k], [now, k + 1], [last, k], [now, k + 1], [last, k + 1]]:
					st.set_color(c.darkened(0.14) if q[1] == 1 else c)
					st.add_vertex(q[0][q[1]])
		last = now


## A walking machine: a box on two legs with a gun for an arm
static func robot() -> Node3D:
	if not _made.has("robot"):
		var st := _new()
		var mk := _new()
		var blue: Color = Marks.ARMY["eu"][0].lerp(Marks.NAVY, 0.45)
		var steel := Color(0.33, 0.35, 0.38)
		var dk := Color(0.07, 0.07, 0.08)
		var bx := func(o: Vector3, s: Vector3, c: Color, turn := Vector3.ZERO) -> void:
			var a := BoxMesh.new()
			a.size = s
			_paint_in(st, a, c, Transform3D(Basis.from_euler(turn), o))
		var tube := func(o: Vector3, r: float, l: float, c: Color, turn := Vector3.ZERO) -> void:
			var a := CylinderMesh.new()
			a.top_radius = r
			a.bottom_radius = r
			a.height = l
			a.radial_segments = 14
			_paint_in(st, a, c, Transform3D(Basis.from_euler(turn), o))
		for s: float in [-1.0, 1.0]:                       # legs: a hip, a thigh leaning forward, a knee, a shin leaning back, a wide foot with toes; a piston beside each
			tube.call(Vector3(0.40 * s, 1.62, 0.02), 0.20, 0.34, dk, Vector3(0, 0, PI / 2))
			bx.call(Vector3(0.46 * s, 1.30, -0.12), Vector3(0.32, 0.72, 0.40), blue, Vector3(0.32, 0, 0))
			tube.call(Vector3(0.46 * s, 0.98, -0.26), 0.17, 0.42, dk, Vector3(0, 0, PI / 2))
			bx.call(Vector3(0.46 * s, 0.98, -0.40), Vector3(0.30, 0.30, 0.12), Marks.GOLD.darkened(0.12), Vector3(0.1, 0, 0))
			bx.call(Vector3(0.46 * s, 0.56, -0.12), Vector3(0.28, 0.78, 0.34), steel, Vector3(-0.28, 0, 0))
			tube.call(Vector3(0.64 * s, 0.62, 0.02), 0.045, 0.80, Color(0.62, 0.64, 0.66, 0.5), Vector3(-0.20, 0, 0))
			bx.call(Vector3(0.46 * s, 0.10, -0.10), Vector3(0.46, 0.20, 0.72), dk)
			for t: float in [-0.14, 0.14]:
				bx.call(Vector3(0.46 * s + t, 0.09, -0.54), Vector3(0.17, 0.16, 0.26), steel, Vector3(0.12, 0, 0))
		bx.call(Vector3(0, 1.72, 0.02), Vector3(0.86, 0.30, 0.62), dk)                       # the waist
		bx.call(Vector3(0, 2.32, 0.06), Vector3(1.34, 0.98, 0.86), steel)                    # the body
		bx.call(Vector3(0, 2.36, 0.58), Vector3(1.02, 0.80, 0.30), dk)                       # its engine behind, two exhausts
		for s: float in [-0.34, 0.34]:
			tube.call(Vector3(s, 2.92, 0.62), 0.07, 0.42, Color(0.40, 0.38, 0.36, 0.5))
		# the chest plate (asked: big, and the EU's): blue, a gold edge, and the ring of twelve stars, leaning back a little so that it catches the light
		var tilt := 0.13
		bx.call(Vector3(0, 2.34, -0.46), Vector3(1.52, 1.12, 0.16), Marks.GOLD.darkened(0.10), Vector3(tilt, 0, 0))
		bx.call(Vector3(0, 2.34, -0.485), Vector3(1.42, 1.02, 0.16), Marks.NAVY, Vector3(tilt, 0, 0))
		bx.call(Vector3(0, 1.80, -0.36), Vector3(0.80, 0.26, 0.16), blue, Vector3(-0.35, 0, 0))
		var b := Basis.from_euler(Vector3(tilt, 0, 0))
		var o := Vector3(0, 2.34, -0.485) + b * Vector3(0, 0, -0.088)
		for i in 12:
			var a := TAU * i / 12.0
			Marks.star(mk, o + b * Vector3(-cos(a) * 0.37, sin(a) * 0.37, 0), b * Vector3.LEFT, b * Vector3.UP, 0.088, Marks.GOLD)
		for s: float in [-1.0, 1.0]:                       # shoulders, with a flag on each
			tube.call(Vector3(0.80 * s, 2.52, 0.02), 0.19, 0.36, dk, Vector3(0, 0, PI / 2))
			bx.call(Vector3(0.94 * s, 2.66, 0.02), Vector3(0.46, 0.40, 0.72), blue, Vector3(0, 0, -0.22 * s))
			Marks.flag(mk, "eu", Vector3(1.185 * s, 2.62, 0.02), Vector3(0, 0, s), Vector3(-0.22 * s, 1, 0).normalized(), Vector3(s, 0.22, 0).normalized(), 0.50, 0.30)
		Marks.flag(mk, "eu", Vector3(0, 2.36, 0.742), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.78, 0.52)
		# the right arm is a gun with three barrels, the left a claw
		bx.call(Vector3(0.96, 2.16, -0.12), Vector3(0.26, 0.56, 0.30), steel, Vector3(0.25, 0, 0))
		bx.call(Vector3(0.96, 1.92, -0.52), Vector3(0.34, 0.34, 0.80), dk)
		for i in 3:
			var a := TAU * i / 3.0
			tube.call(Vector3(0.96 + cos(a) * 0.075, 1.92 + sin(a) * 0.075, -1.22), 0.042, 0.80, Color(0.30, 0.31, 0.33, 0.5), Vector3(PI / 2, 0, 0))
		tube.call(Vector3(0.96, 1.92, -1.55), 0.13, 0.08, steel, Vector3(PI / 2, 0, 0))
		bx.call(Vector3(0.96, 1.66, -0.40), Vector3(0.30, 0.26, 0.34), Color(0.30, 0.33, 0.24))
		bx.call(Vector3(-0.96, 2.12, -0.10), Vector3(0.26, 0.62, 0.30), steel, Vector3(0.2, 0, 0))
		bx.call(Vector3(-0.96, 1.74, -0.36), Vector3(0.28, 0.30, 0.62), blue, Vector3(-0.2, 0, 0))
		for t: float in [-0.10, 0.10]:
			bx.call(Vector3(-0.96 + t, 1.70, -0.78), Vector3(0.07, 0.10, 0.34), dk, Vector3(0, -t * 3.0, 0))
		# the head: small, set low between the shoulders, one red slit of an eye, a mast
		tube.call(Vector3(0, 2.86, -0.04), 0.20, 0.14, dk)
		bx.call(Vector3(0, 3.06, -0.08), Vector3(0.52, 0.34, 0.54), blue)
		bx.call(Vector3(0, 3.24, -0.04), Vector3(0.40, 0.08, 0.42), steel)
		bx.call(Vector3(0, 3.06, -0.36), Vector3(0.44, 0.13, 0.03), dk)
		bx.call(Vector3(0, 3.06, -0.378), Vector3(0.36, 0.055, 0.02), Color(1.0, 0.10, 0.05))
		tube.call(Vector3(0.20, 3.44, 0.10), 0.012, 0.42, dk)
		_made["robot"] = _done_marked(st, mk)
	var mi := MeshInstance3D.new()
	mi.mesh = _made["robot"]
	mi.visibility_range_end = 420.0
	var n := Node3D.new()
	n.add_child(mi)
	var eye := MeshInstance3D.new()                          # its eye burns, so you see it in the dark
	var em := BoxMesh.new()
	em.size = Vector3(0.36, 0.05, 0.012)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.16, 0.08)
	em.material = m
	eye.mesh = em
	eye.position = Vector3(0, 3.06, -0.395)
	eye.visibility_range_end = 200.0
	n.add_child(eye)
	return n


## The soldiers' scout car, in their army's colour with its flag on the doors, the bonnet and behind: a low four-by-four with a machine gun on a ring
static func scout_car(army_ := "") -> Node3D:
	var key := "scout" + army_
	if not _made.has(key):
		var st := _new()
		var mk := _new()
		var g: Color = Marks.ARMY[army_][0] if Marks.ARMY.has(army_) else Color(0.26, 0.28, 0.25)
		var dk := Color(0.06, 0.06, 0.07)
		var bx := func(o: Vector3, s: Vector3, c: Color) -> void:
			var a := BoxMesh.new()
			a.size = s
			var arr := a.get_mesh_arrays()
			var cols := PackedColorArray()
			cols.resize((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
			cols.fill(c)
			arr[Mesh.ARRAY_COLOR] = cols
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			st.append_from(m, 0, Transform3D(Basis(), o))
		bx.call(Vector3(0, 0.95, 0), Vector3(2.0, 0.75, 4.6), g)                    # the body
		bx.call(Vector3(0, 1.55, 0.35), Vector3(1.85, 0.55, 2.4), g.darkened(0.05))   # the cabin
		bx.call(Vector3(0, 1.58, -0.86), Vector3(1.6, 0.40, 0.04), dk)                # the windscreen
		for s: float in [-1.0, 1.0]:
			bx.call(Vector3(0.93 * s, 1.58, 0.35), Vector3(0.04, 0.36, 1.9), dk)
		bx.call(Vector3(0, 0.70, -2.32), Vector3(1.9, 0.28, 0.12), dk)               # the bumper
		bx.call(Vector3(0, 1.92, 0.15), Vector3(0.9, 0.10, 0.9), dk)                  # the ring
		bx.call(Vector3(0, 2.08, -0.10), Vector3(0.62, 0.30, 0.5), g.darkened(0.12))   # its shield
		bx.call(Vector3(0, 2.15, -0.75), Vector3(0.08, 0.08, 1.2), dk)                # the gun
		bx.call(Vector3(0, 2.08, 0.05), Vector3(0.16, 0.18, 0.42), dk)
		for x: float in [-0.92, 0.92]:
			for z: float in [-1.45, 1.45]:
				var w := CylinderMesh.new()
				w.top_radius = 0.42
				w.bottom_radius = 0.42
				w.height = 0.34
				w.radial_segments = 14
				var arr := w.get_mesh_arrays()
				var cols := PackedColorArray()
				cols.resize((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
				cols.fill(dk)
				arr[Mesh.ARRAY_COLOR] = cols
				var m := ArrayMesh.new()
				m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				st.append_from(m, 0, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x, 0.42, z)))
		if Marks.COLOURS.has(army_):
			for q: float in [-1.0, 1.0]:
				Marks.flag(mk, army_, Vector3(1.012 * q, 0.98, 0.35), Vector3(0, 0, q), Vector3.UP, Vector3(q, 0, 0), 0.95, 0.56)
			Marks.flag(mk, army_, Vector3(0, 1.342, -1.60), Vector3.RIGHT, Vector3.FORWARD, Vector3.UP, 0.95, 0.60)
			Marks.flag(mk, army_, Vector3(0, 0.98, 2.312), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.80, 0.48)
		_made[key] = _done_marked(st, mk) if Marks.COLOURS.has(army_) else _done(st, false)
	var mi := MeshInstance3D.new()
	mi.mesh = _made[key]
	mi.visibility_range_end = 420.0
	mi.material_override = paint()
	var n := Node3D.new()
	n.add_child(mi)
	return n


static func _horse(key: String, v: int) -> Dictionary:
	var c: Color = [Color(0.36, 0.22, 0.13), Color(0.52, 0.38, 0.22), Color(0.24, 0.17, 0.13), Color(0.58, 0.54, 0.48), Color(0.42, 0.26, 0.15)][v]
	var dk := Color(0.10, 0.08, 0.07)
	var out := {}
	var b := _new()                                       # small and stocky, as the steppe horses are
	_loft(b, [_z(0.72, 0.06, 0.08, c, 1.10), _z(0.66, 0.17, 0.20, c, 1.06), _z(0.45, 0.225, 0.265, c, 1.03), _z(0.12, 0.235, 0.275, c, 0.98), _z(-0.20, 0.225, 0.275, c, 0.99), _z(-0.46, 0.200, 0.265, c, 1.03), _z(-0.62, 0.130, 0.190, c, 1.08), _z(-0.70, 0.05, 0.09, c, 1.10)], 14)
	_loft(b, [_z(0.36, 0.245, 0.10, Color(0.50, 0.14, 0.11), 1.17), _z(-0.22, 0.240, 0.10, Color(0.50, 0.14, 0.11), 1.18)], 14)       # cloth and saddle
	_loft(b, [_z(0.24, 0.15, 0.10, Color(0.25, 0.15, 0.09), 1.27), _z(0.18, 0.15, 0.06, Color(0.30, 0.18, 0.10), 1.26), _z(-0.08, 0.14, 0.055, Color(0.30, 0.18, 0.10), 1.26), _z(-0.15, 0.09, 0.12, Color(0.25, 0.15, 0.09), 1.28)], 10)
	_loft(b, [[Vector3(0, 1.20, 0.70), Vector3(0.05, 0, 0), Vector3(0, 0.02, 0.05), dk], [Vector3(0, 1.02, 0.88), Vector3(0.07, 0, 0), Vector3(0, 0.03, 0.06), dk], [Vector3(0, 0.52, 0.90), Vector3(0.05, 0, 0), Vector3(0, 0, 0.05), dk], [Vector3(0, 0.36, 0.88), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), dk]], 8)
	out["body"] = _done(b)
	var k := _new()                                       # the neck and head, turning about the shoulders
	_loft(k, [[Vector3(0, -0.12, 0.10), Vector3(0.13, 0, 0), Vector3(0, 0.19, 0.12), c], [Vector3(0, 0.10, -0.12), Vector3(0.105, 0, 0), Vector3(0, 0.14, 0.13), c], [Vector3(0, 0.36, -0.30), Vector3(0.078, 0, 0), Vector3(0, 0.08, 0.13), c], [Vector3(0, 0.50, -0.38), Vector3(0.066, 0, 0), Vector3(0, 0.07, 0.10), c]], 12)
	_loft(k, [[Vector3(0, 0.54, -0.34), Vector3(0.070, 0, 0), Vector3(0, 0.09, 0.06), c], [Vector3(0, 0.50, -0.50), Vector3(0.082, 0, 0), Vector3(0, 0.10, 0.05), c], [Vector3(0, 0.37, -0.68), Vector3(0.058, 0, 0), Vector3(0, 0.065, 0.04), c], [Vector3(0, 0.27, -0.80), Vector3(0.052, 0, 0), Vector3(0, 0.050, 0.04), c.darkened(0.35)], [Vector3(0, 0.24, -0.84), Vector3(0.030, 0, 0), Vector3(0, 0.028, 0.02), c.darkened(0.45)]], 12)
	for s: float in [-1.0, 1.0]:
		_loft(k, [[Vector3(0.045 * s, 0.60, -0.36), Vector3(0.022, 0, 0), Vector3(0, 0, 0.014), c], [Vector3(0.060 * s, 0.72, -0.37), Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), c.darkened(0.2)]], 6)
		_ball(k, Vector3(0.070 * s, 0.515, -0.52), Vector3(0.012, 0.016, 0.016), Color(0.03, 0.02, 0.02), 6)
	for i in 9:                                           # the mane stands up in tufts
		var f := i / 8.0
		var p := Vector3(0, 0.16, 0.10).lerp(Vector3(0, 0.62, -0.30), f)
		_loft(k, [[p, Vector3(0.026, 0, 0), Vector3(0, 0.07, 0.07), dk], [p + Vector3(0.02 * float(i % 3 - 1), 0.085, 0.07), Vector3(0.012, 0, 0), Vector3(0, 0.055, 0.05), dk]], 6)
	_loft(k, [[Vector3(0, 0.39, -0.655), Vector3(0.066, 0, 0), Vector3(0, 0.072, 0.045), Color(0.2, 0.1, 0.06)], [Vector3(0, 0.375, -0.675), Vector3(0.066, 0, 0), Vector3(0, 0.071, 0.045), Color(0.2, 0.1, 0.06)]], 12, false)
	out["neck"] = _done(k)
	var l := _new()
	_loft(l, [_y(0.10, 0.085, 0.125, c), _y(-0.10, 0.070, 0.095, c), _y(-0.36, 0.045, 0.055, c), _y(-0.42, 0.045, 0.050, c.darkened(0.2))], 10)
	out["upper"] = _done(l)
	var f := _new()
	_loft(f, [_y(0.02, 0.043, 0.048, c.darkened(0.2)), _y(-0.24, 0.028, 0.032, dk.lightened(0.04)), _y(-0.33, 0.036, 0.042, dk), _y(-0.38, 0.044, 0.056, dk, 0, -0.012), _y(-0.44, 0.052, 0.064, Color(0.16, 0.13, 0.11), 0, -0.018)], 10)
	out["lower"] = _done(f)
	_made[key] = out
	return out


# ------------------------------------------------------------------ the Silesian eagle: gold on blue
static func eagle_picture() -> Image:
	const K := 3.0                                         # (three times as fine as it was drawn: it's looked at from very near now)
	var im := Image.create(int(128 * K), int(160 * K), false, Image.FORMAT_RGB8)
	im.fill(Color(0.07, 0.17, 0.42))
	var gold := Color(0.93, 0.72, 0.16)
	var blob := func(x: float, y: float, rx: float, ry: float, turn: float) -> void:
		x *= K
		y *= K
		rx *= K
		ry *= K
		for j in range(int(y - rx - ry), int(y + rx + ry) + 1):
			for i in range(int(x - rx - ry), int(x + rx + ry) + 1):
				if i >= 0 and j >= 0 and i < im.get_width() and j < im.get_height():
					var d := Vector2(i - x, j - y).rotated(-turn)
					if (d.x / rx) * (d.x / rx) + (d.y / ry) * (d.y / ry) < 1.0:
						im.set_pixel(i, j, gold)
	blob.call(64, 74, 13, 27, 0.0)                         # body, neck, head and beak
	blob.call(64, 42, 7, 14, 0.12)
	blob.call(61, 30, 8, 7, 0.0)
	blob.call(51, 32, 6, 2.6, 0.25)
	for s: float in [-1.0, 1.0]:
		blob.call(64 + s * 22, 52, 18, 7, s * -0.55)       # the wings, and their long feathers
		blob.call(64 + s * 39, 40, 7, 7, 0.0)
		for i in 6:
			blob.call(64 + s * (17 + i * 6.4), 74 + 3.0 * float(i % 2) - i * 2.2, 3.2, 23 - i * 1.6, s * -0.10 - s * i * 0.05)
		blob.call(64 + s * 12, 106, 3.5, 12, s * -0.7)     # legs and claws
		for i in 3:
			blob.call(64 + s * (21 + i * 3), 117 - i * 3, 1.8, 5.5, s * (-0.4 - i * 0.5))
		blob.call(64 + s * 6, 122, 4, 19, s * -0.20)       # the tail
	blob.call(64, 124, 4, 21, 0.0)
	im.generate_mipmaps()
	return im


static func eagle_paint() -> StandardMaterial3D:
	if _eagle == null:
		_eagle = StandardMaterial3D.new()
		_eagle.albedo_texture = ImageTexture.create_from_image(eagle_picture())
		_eagle.roughness = 0.75
		_eagle.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _eagle


static var _shield_mesh: Mesh
static func eagle_shield() -> Mesh:
	if _shield_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var at := func(u: float, v: float) -> Array:       # flat at the top, a point below, bent round the arm
			var half := 0.29 * (1.0 if v < 0.45 else sqrt(maxf(0.0, 1.0 - pow((v - 0.45) / 0.55, 2.0))))
			var x := (u - 0.5) * 2.0 * half
			return [Vector3(x, 0.32 - v * 0.78, -0.10 + x * x * 1.1), Vector2(0.5 + x / 0.58, v)]
		for j in 14:
			for i in 8:
				var q := [at.call(i / 8.0, j / 14.0), at.call((i + 1) / 8.0, j / 14.0), at.call((i + 1) / 8.0, (j + 1) / 14.0), at.call(i / 8.0, (j + 1) / 14.0)]
				for k in [0, 1, 2, 0, 2, 3]:
					st.set_uv(q[k][1])
					st.add_vertex(q[k][0])
		st.generate_normals()
		_shield_mesh = st.commit()
	return _shield_mesh


# ------------------------------------------------------------------ the horse
func mount() -> void:
	riding = true
	horse = Node3D.new()
	add_child(horse)
	_hbody = Node3D.new()
	horse.add_child(_hbody)
	var m := parts("horse", _n)
	_put(_hbody, m["body"], Vector3.ZERO)
	_hneck = Node3D.new()
	_hneck.position = Vector3(0, 1.10, -0.52)
	_hbody.add_child(_hneck)
	_put(_hneck, m["neck"], Vector3.ZERO)
	for q: Array in [[0.12, -0.44], [-0.12, -0.44], [0.13, 0.48], [-0.13, 0.48]]:
		var l := Node3D.new()
		l.position = Vector3(q[0], 0.86, q[1])
		_hbody.add_child(l)
		_put(l, m["upper"], Vector3.ZERO)
		_hlegs.append(l)
		var s := Node3D.new()
		s.position = Vector3(0, -0.42, 0)
		l.add_child(s)
		_put(s, m["lower"], Vector3.ZERO)
		_hshins.append(s)
	_body.position = Vector3(0, 0.40, 0.04)


## A horse with nobody on it (the body is there, hidden, so the same code moves it)
func only_horse() -> void:
	if not riding:
		mount()
	hold("")
	_body.visible = false


func unmount() -> void:
	if horse:
		horse.queue_free()
	horse = null
	riding = false
	_hlegs.clear()
	_hshins.clear()
	_body.position = Vector3.ZERO
	_body.rotation = Vector3.ZERO
	_body.visible = true


## A wagon behind the horse, for a friend driving one or for one standing in the street
func add_wagon(load_col: Color) -> void:
	var w: Node3D = load("res://scripts/folk.gd").wagon(load_col)
	w.name = "Wagon"
	add_child(w)


static var _wagon_mesh: Mesh
static func wagon(load_col: Color) -> Node3D:
	if _wagon_mesh == null:
		var st := _new()
		var wood := Color(0.46, 0.36, 0.25)
		var dark := Color(0.30, 0.22, 0.16)
		var bx := func(at: Vector3, size: Vector3, c: Color) -> void:
			_loft(st, [_y(at.y - size.y * 0.5, size.x * 0.5, size.z * 0.5, c, at.x, at.z), _y(at.y + size.y * 0.5, size.x * 0.5, size.z * 0.5, c, at.x, at.z)], 4)
		bx.call(Vector3(0, 0.80, 2.6), Vector3(1.45, 0.10, 2.9), wood)                  # the bed, the sides, the seat
		for s: float in [-1.0, 1.0]:
			bx.call(Vector3(0.74 * s, 1.05, 2.6), Vector3(0.07, 0.45, 2.9), wood.darkened(0.1))
			_loft(st, [[Vector3(0.36 * s, 0.95, 1.2), Vector3(0.035, 0, 0), Vector3(0, 0.035, 0), dark], [Vector3(0.34 * s, 1.05, -0.35), Vector3(0.03, 0, 0), Vector3(0, 0.03, 0), dark]], 6)
			for z: float in [1.6, 3.6]:
				var c := Vector3(0.86 * s, 0.56, z)
				for i in 12:
					var a := TAU * i / 12.0
					var b := TAU * (i + 1) / 12.0
					_loft(st, [[c + Vector3(0, sin(a), cos(a)) * 0.56, Vector3(0.04, 0, 0), Vector3(0, 0.04, 0), dark], [c + Vector3(0, sin(b), cos(b)) * 0.56, Vector3(0.04, 0, 0), Vector3(0, 0.04, 0), dark]], 4, false)
					if i % 3 == 0:
						_loft(st, [[c, Vector3(0.025, 0, 0), Vector3(0, 0.025, 0), wood], [c + Vector3(0, sin(a), cos(a)) * 0.54, Vector3(0.02, 0, 0), Vector3(0, 0.02, 0), wood]], 4, false)
		bx.call(Vector3(0, 1.22, 1.35), Vector3(1.4, 0.10, 0.45), wood.lightened(0.05))
		for i in 6:
			_ball(st, Vector3(0.38 * (float(i % 3) - 1.0), 1.02, 2.6 + 0.5 * float(i / 3) + 0.4), Vector3(0.30, 0.22, 0.28), load_col.darkened(0.06 * float(i % 4)), 8)
		_wagon_mesh = _done(st)
	var mi := MeshInstance3D.new()
	mi.mesh = _wagon_mesh
	mi.visibility_range_end = 340.0
	return mi


# ------------------------------------------------------------------ moving
## wind: the arm goes up and waits this long before the blow lands, so you can see it coming
## What somebody's working at (doing.gd: a movement's name), or "": the weapon's put away meanwhile
var working := "":
	set(w):
		working = w
		if _held:
			_held.visible = w == ""


func strike(how := "cut", secs := 0.55, wind := 0.0) -> void:
	_swing = secs
	_swing_len = secs
	_swing_kind = how
	if how == "punch":
		_left_now = not _left_now
	_wind_k = clampf(wind / maxf(secs, 0.01), 0.0, 0.85)


func flinch() -> void:
	_flash = 1.0
	_shove = 0.35


func fall(dir: Vector3) -> void:
	state = "down"
	pace = 0.0
	var d := (global_basis.inverse() * dir).normalized()
	var t := create_tween().set_parallel()
	if riding:                                # the rider comes off; the horse is left standing (a new one, there to be taken)
		horse.visible = false
		_body.position = Vector3(0, 0.95, 0)
		t.tween_property(_body, "position", Vector3(0.9, 0.12, 0.2), 0.45).set_ease(Tween.EASE_IN)
		t.tween_property(_body, "rotation", Vector3(0.3, 0.4, -PI * 0.49), 0.5)
	else:
		t.tween_property(_body, "rotation", Vector3(d.z, 0, -d.x).normalized() * PI * 0.48, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(_body, "position", Vector3(0, 0.14, 0), 0.55)
	for i in 2:
		t.tween_property(_arm[i], "rotation", Vector3(0.6 + 0.5 * i, 0, (0.9 if i == 0 else -1.1)), 0.5)
		t.tween_property(_leg[i], "rotation", Vector3(0.25 - 0.5 * i, 0, 0), 0.5)


func _process(dt: float) -> void:
	_t += dt
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 6.0)
		for p in _parts:
			p.set_instance_shader_parameter("flash", _flash)
	if state == "down":
		return
	var dead := kind == "utopek"
	_step += dt * (pace * (3.1 if not dead else 4.2) + (0.0 if pace > 0.05 else 0.0))
	var k := clampf(pace / 3.2, 0.0, 1.0)
	var breathe := sin(_t * 1.7) * 0.012
	var right := Vector3(0.18 + breathe, 0, 0.07)
	var left := Vector3(0.12 - breathe, 0, -0.07)
	if riding:
		_ride(dt)
		for i in 2:
			_leg[i].rotation = Vector3(1.05, 0, 0.42 if i == 0 else -0.42)
			_shin[i].rotation = Vector3(-1.15, 0, 0)
		right = Vector3(0.55, 0, 0.12)
		left = Vector3(0.85, 0, 0.12)
	else:
		for i in 2:
			var a := _step + PI * i
			_leg[i].rotation = Vector3(sin(a) * (0.62 if not dead else 0.42) * k, 0, 0)
			_shin[i].rotation = Vector3(-maxf(0.0, cos(a)) * 0.95 * k - 0.04, 0, 0)
		right += Vector3(-sin(_step) * 0.45 * k, 0, 0)
		left += Vector3(sin(_step) * 0.55 * k, 0, 0)
		_body.position.y = absf(cos(_step)) * 0.035 * k
		_body.rotation = Vector3(-0.07 * k, 0, sin(_step) * 0.02 * k)
	if seated:                                            # knees bent, feet under the table; whatever the hands are doing
		for i in 2:
			_leg[i].rotation = Vector3(1.48, 0, 0.10 - 0.20 * i)
			_shin[i].rotation = Vector3(-1.44, 0, 0)
		_body.position.y = 0.0
	if dead:                                              # stooped, arms out, head on one side
		_body.rotation = Vector3(-0.22 + sin(_t * 1.3) * 0.03, sin(_step) * 0.13 * k, sin(_t * 0.9) * 0.05 + sin(_step) * 0.07 * k)
		right = Vector3(1.25 + sin(_t * 1.1) * 0.12, 0.15, 0.05)
		left = Vector3(1.05 + sin(_t * 1.4 + 1.0) * 0.16, -0.15, -0.05)
		_head.rotation = Vector3(0.25, sin(_t * 0.7) * 0.25, 0.28)
	elif state == "cheer":
		right = Vector3(2.7 + sin(_t * 9.0) * 0.25, 0, 0.25)
		left = Vector3(2.5 + sin(_t * 9.0 + 1.5) * 0.3, 0, -0.3)
		_body.position.y = absf(sin(_t * 5.0)) * 0.10
	elif state == "eat" and _snack != null:                   # up to the mouth, a bite, chew; when it's gone there's always another
		var c := _t * 0.42 + float(_n % 13) * 0.31
		var turn := int(c)
		var part := c - turn
		var show_off := turn % 5 == 4                          # now and then one goes up in the air: na zdrowie!
		var up := smoothstep(0.05, 0.30, part) - smoothstep(0.55, 0.80, part)
		_snack.mesh = Pierogi.mesh(clampi(turn % 5 - (1 if part < 0.42 else 0), 0, 3) if not show_off else 0)
		if show_off:
			right = Vector3(lerpf(1.35, 2.75, up), 0.0, -0.12)
			left = Vector3(lerpf(1.35, 2.75, up), 0.0, 0.12)
			_snack.position = Vector3(0, lerpf(1.27, 2.02, up), lerpf(-0.62, -0.30, up))
			_snack.rotation = Vector3(lerpf(0.35, 1.2, up), 0, 0)
			_body.position.y = absf(sin(_t * 5.0)) * 0.06 * up
			_head.rotation = Vector3(0.35 * up, 0, 0)
		else:
			right = Vector3(lerpf(1.35, 1.80, up), 0.0, -0.12)
			left = Vector3(lerpf(1.35, 1.80, up), 0.0, 0.12)
			_snack.position = Vector3(0.05 * up, lerpf(1.27, 1.55, up), lerpf(-0.62, -0.42, up))
			_snack.rotation = Vector3(lerpf(0.35, 0.10, up), 0, 0)
			_head.rotation = Vector3(-0.10 * up + (sin(_t * 11.0) * 0.045 if part > 0.7 or part < 0.05 else 0.0), sin(_t * 0.6) * 0.2 * (1.0 - up), 0)
	elif state == "talk":
		right = Vector3(0.75 + sin(_t * 2.6) * 0.25, 0, 0.2)
		_head.rotation = Vector3(aim, sin(_t * 0.8) * 0.12, 0)
	else:
		_head.rotation = Vector3(aim, sin(_t * 0.5) * 0.18 * (1.0 - k), 0)
	if working != "" and pace < 0.4:                      # a friend at a task: bent over it, both arms busy (the tools are only in their own hands)
		var s := sin(_t * (7.0 if working in ["beat", "hammer", "knock", "saw", "tap"] else 4.2))
		_body.rotation.x = -0.30 - 0.05 * s if working in ["beat", "hammer", "dig", "search", "cut", "turn", "sew", "stir", "pour"] else -0.12
		_head.rotation = Vector3(-0.30, 0.0, 0.0)
		if working in ["beat", "hammer", "dig", "heave", "crank"]:
			right = Vector3(1.55 + 0.85 * s, 0, 0.08)
			left = Vector3(1.45 + 0.75 * s, 0, -0.08)
		elif working in ["rope", "pick"]:
			right = Vector3(1.9 + 0.55 * s, 0, 0.05)
			left = Vector3(1.9 - 0.55 * s, 0, -0.05)
		elif working in ["push", "lift"]:
			right = Vector3(1.5 + 0.08 * s, 0, 0.05)
			left = Vector3(1.5 - 0.08 * s, 0, -0.05)
		else:
			right = Vector3(1.25 + 0.22 * s, 0, 0.12)
			left = Vector3(1.15 - 0.22 * s, 0, -0.12)
	elif kind in ["archer", "bowman", "tatar"]:
		right = Vector3(0.5 - sin(_step) * 0.2 * k, 0, 0.1)
	elif kind in ["soldier", "trooper", "ally", "leader", "musketeer", "hajduk"] or (UNI.has(kind) and UNI[kind].get("gun", false)):          # the rifle across the body, both hands on it
		right = Vector3(0.95 - sin(_step) * 0.08 * k, 0.15, 0.12)
		left = Vector3(1.10, 0.75, 0.42)
	elif kind == "hero" and state == "":                 # fists up
		right = Vector3(1.25 + sin(_t * 3.1) * 0.06, 0.0, 0.30)
		left = Vector3(1.40 + sin(_t * 3.1 + 1.0) * 0.06, 0.0, -0.34)
	elif kind in ["pmuk", "pmjp"]:                        # a pistol, held low
		right = Vector3(0.55, 0.0, 0.05)
	elif kind == "priest":                                # the lantern held out
		right = Vector3(0.9, 0, 0.12)
	if _swing > 0.0:
		_swing -= dt
		var f := 1.0 - clampf(_swing / _swing_len, 0.0, 1.0)
		if _wind_k > 0.0:                 # up, hold, and down when the blow lands
			f = 0.42 * smoothstep(0.0, 0.35, f / _wind_k) if f < _wind_k else 0.42 + 0.58 * (f - _wind_k) / (1.0 - _wind_k)
		match _swing_kind:
			"stab":
				right = Vector3(lerpf(0.4, 1.75, smoothstep(0.35, 0.6, f)) if f < 0.75 else lerpf(1.75, 0.4, (f - 0.75) * 4.0), 0, 0)
				_body.rotation.x += -0.22 * sin(PI * f)
			"bow":
				right = Vector3(1.5 + aim, 0, 0.0)
				left = Vector3(1.45 + aim, 0.55, 0.35 - 0.35 * smoothstep(0.0, 0.7, f))
			"gun", "mg":
				right = Vector3(1.45 + aim, 0.12, 0.05)
				left = Vector3(1.55 + aim, 0.7, 0.38)
			"punch":                                      # one fist guards his chin, the other goes straight out with all of him behind it; then the other one
				var out := smoothstep(0.16, 0.36, f) - smoothstep(0.62, 1.0, f)
				var hit := Vector3(lerpf(1.05, 1.62 + aim, out), 0.0, lerpf(0.35, -0.10, out))
				var guard := Vector3(1.75, 0.0, 0.42)
				right = hit if not _left_now else guard
				left = Vector3(hit.x, 0, -hit.z) if _left_now else Vector3(guard.x, 0, -guard.z)
				_body.rotation.y = (0.75 if not _left_now else -0.75) * (out - 0.25)
				_body.rotation.x += -0.34 * out
				_body.position.z = -0.42 * out
			"claw":
				right = Vector3(1.3 + sin(PI * f) * 1.0, 0.2, 0)
				left = Vector3(1.2 + sin(PI * f) * 0.9, -0.2, 0)
				_body.rotation.x += -0.3 * sin(PI * f)
			_:
				right = Vector3(lerpf(0.3, 2.7, smoothstep(0.0, 0.45, f)) if f < 0.5 else lerpf(2.7, 0.5, smoothstep(0.5, 0.72, f)), 0, lerpf(0.5, -0.4, f))
				_body.rotation.y = lerpf(0.35, -0.35, smoothstep(0.3, 0.75, f)) * (1.0 - smoothstep(0.85, 1.0, f))
	if _shove > 0.0:                    # thrown back by a blow
		_shove = maxf(0.0, _shove - dt * 2.2)
		_body.rotation.x += _shove * 0.9
	if kind == "hero":                                    # the wings: half open, beating when he moves or strikes
		var beat := sin(_t * (9.0 if pace > 2.0 or _swing > 0.0 else 1.6)) * (0.35 if pace > 2.0 or _swing > 0.0 else 0.06)
		for s: float in [-1.0, 1.0]:
			var wg := _body.get_node_or_null("wing_l" if s < 0.0 else "wing_r")
			if wg:
				wg.rotation = Vector3(0, s * (0.35 + beat), s * beat * 0.6)
	var w := minf(1.0, dt * (22.0 if _swing > 0.0 else 11.0))
	_arm[0].rotation = _arm[0].rotation.lerp(right, w)
	_arm[1].rotation = _arm[1].rotation.lerp(left, w)
	if _held and (kind in ["soldier", "trooper", "ally", "leader", "musketeer", "hajduk"] or (UNI.has(kind) and UNI[kind].get("gun", false))):          # a rifle points where they look, whatever the arm's doing
		_held.rotation = Vector3(-_arm[0].rotation.x + aim + (0.55 if _swing > 0.0 else -0.12), -_arm[0].rotation.y, -_arm[0].rotation.z)


func _ride(_dt: float) -> void:
	var g := clampf(pace / 6.0, 0.0, 1.0)
	var a := _step * 0.62
	for i in 4:
		var ph: float = a + [0.0, 0.7, PI, PI + 0.7][i]
		_hlegs[i].rotation.x = sin(ph) * 0.75 * g
		_hshins[i].rotation.x = (-maxf(0.0, cos(ph)) * 1.25 if i < 2 else maxf(0.0, cos(ph)) * 0.9) * g
	_hbody.position.y = absf(sin(a)) * 0.10 * g
	_hbody.rotation.x = sin(a + 0.6) * 0.07 * g
	_hneck.rotation.x = sin(a + 0.3) * 0.12 * g + sin(_t * 0.6) * 0.05 * (1.0 - g)
	_body.position.y = 0.40 + _hbody.position.y
	_body.rotation = Vector3(-0.16 * g, 0, 0)


# ------------------------------------------------------------------ 1683 to 1989 (UNI): sashes, belts, armbands, plates, and hats
static func _uni_body(t: SurfaceTool, k: String, coat: Color) -> void:
	var u: Dictionary = UNI[k]
	if u.has("sash"):
		_loft(t, [_y(0.99, 0.176, 0.134, u["sash"]), _y(1.03, 0.184, 0.142, u["sash"]), _y(1.09, 0.188, 0.145, u["sash"]), _y(1.125, 0.187, 0.144, u["sash"])], 22, false)
	if u.get("belt", false):
		var lb := Color(0.20, 0.12, 0.07, A_HIDE)
		_loft(t, [_y(1.015, 0.178, 0.138, lb), _y(1.065, 0.178, 0.138, lb)], 22, false)
		for s: float in [-0.085, 0.085]:                    # ammunition pouches
			_loft(t, [[Vector3(s, 0.99, -0.150), Vector3(0.036, 0, 0), Vector3(0, 0, -0.03), lb], [Vector3(s, 1.075, -0.150), Vector3(0.036, 0, 0), Vector3(0, 0, -0.03), lb.lightened(0.05)]], 6)
	if u.get("gold", false):                                # a gold cross on a chain
		_loft(t, [[Vector3(0, 1.13, -0.150), Vector3(0.010, 0, 0), Vector3(0, 0, 0.006), Color(0.80, 0.62, 0.22)], [Vector3(0, 1.25, -0.152), Vector3(0.010, 0, 0), Vector3(0, 0, 0.006), Color(0.80, 0.62, 0.22)]], 6)
		_ball(t, Vector3(0, 1.21, -0.154), Vector3(0.034, 0.010, 0.006), Color(0.80, 0.62, 0.22), 6)
	if u.has("cross"):                                      # white straps crossed on the chest
		for s: float in [-1.0, 1.0]:
			_loft(t, [[Vector3(0.15 * s, 1.40, -0.112), Vector3(0.024, 0.01, 0), Vector3(0, 0, -0.012), u["cross"]], [Vector3(0.0, 1.24, -0.150), Vector3(0.024, 0.01, 0), Vector3(0, 0, -0.012), u["cross"]], [Vector3(-0.15 * s, 1.04, -0.132), Vector3(0.024, 0.01, 0), Vector3(0, 0, -0.012), u["cross"]]], 6)
	if u.has("cuff"):                                       # the facings down the front
		_loft(t, [_y(1.12, 0.05, 0.02, u["cuff"], 0, -0.130), _y(1.40, 0.075, 0.02, u["cuff"], 0, -0.112)], 6)
	if u.get("plate", false):                               # the hussar's breastplate: steel, a brass edge and a brass cross
		_loft(t, [_y(1.04, 0.192, 0.150, IRON), _y(1.14, 0.206, 0.166, IRON), _y(1.30, 0.218, 0.164, IRON.lightened(0.08)), _y(1.41, 0.170, 0.118, IRON)], 22, false)
		_loft(t, [_y(1.02, 0.197, 0.155, Color(0.80, 0.60, 0.22, 0.5)), _y(1.045, 0.197, 0.155, Color(0.80, 0.60, 0.22, 0.5))], 22, false)
		_loft(t, [_y(1.20, 0.010, 0.008, Color(0.82, 0.62, 0.22, 0.5), 0, -0.172), _y(1.33, 0.010, 0.008, Color(0.82, 0.62, 0.22, 0.5), 0, -0.160)], 6)
		_loft(t, [_y(1.275, 0.042, 0.008, Color(0.82, 0.62, 0.22, 0.5), 0, -0.168), _y(1.292, 0.042, 0.008, Color(0.82, 0.62, 0.22, 0.5), 0, -0.166)], 6)
	if u.has("tab"):                                        # collar patches and shoulder boards in the army's own colour
		for s: float in [-1.0, 1.0]:
			_loft(t, [[Vector3(0.028 * s, 1.445, -0.086), Vector3(0.014, 0.004, 0), Vector3(0, 0, -0.006), u["tab"]], [Vector3(0.046 * s, 1.475, -0.066), Vector3(0.014, 0.004, 0), Vector3(0, 0, -0.006), u["tab"]]], 5)
			_loft(t, [[Vector3(0.095 * s, 1.462, 0.0), Vector3(0, 0, 0.030), Vector3(0, 0.007, 0), u["tab"]], [Vector3(0.205 * s, 1.418, 0.0), Vector3(0, 0, 0.034), Vector3(0, 0.007, 0), u["tab"]]], 6)
	if u.get("gun", false) and not u.has("sash") and u.has("coat"):          # a row of buttons
		for i in 5:
			_ball(t, Vector3(0, 1.13 + 0.062 * i, [-0.138, -0.142, -0.145, -0.140, -0.122][i] - (0.012 if u.has("cuff") else 0.0)), Vector3(0.009, 0.009, 0.006), Color(0.82, 0.64, 0.26, 0.5), 6)
	if u.get("belt", false) and u.get("gun", false):         # a bread bag, a flask and a rolled blanket behind
		_loft(t, [_y(0.86, 0.075, 0.030, Color(0.36, 0.33, 0.24), -0.07, 0.165), _y(1.02, 0.080, 0.034, Color(0.36, 0.33, 0.24), -0.07, 0.160)], 6)
		_loft(t, [_y(0.86, 0.040, 0.030, coat.darkened(0.25), 0.09, 0.170), _y(0.98, 0.044, 0.034, coat.darkened(0.25), 0.09, 0.165), _y(1.02, 0.014, 0.014, Color(0.2, 0.2, 0.2, 0.5), 0.09, 0.165)], 8)
		_loft(t, [[Vector3(-0.17, 1.16, 0.170), Vector3(0, 0.045, 0), Vector3(0, 0, 0.045), Color(0.40, 0.38, 0.32)], [Vector3(0.17, 1.16, 0.170), Vector3(0, 0.045, 0), Vector3(0, 0, 0.045), Color(0.40, 0.38, 0.32)]], 8)
	if u.has("cloak"):
		var cl: Color = u["cloak"]
		_loft(t, [_y(0.42, 0.29, 0.09, cl.darkened(0.1), 0, 0.20), _y(0.9, 0.25, 0.07, cl, 0, 0.17), _y(1.36, 0.22, 0.07, cl, 0, 0.09), _y(1.46, 0.12, 0.06, FUR, 0, 0.03)], 12)
	if k in ["bolshevik", "soviet", "wehr", "freikorps", "legion"]:             # a collar, and a roll over the shoulder for the Reds
		_loft(t, [_y(1.42, 0.092, 0.080, coat.darkened(0.1)), _y(1.475, 0.078, 0.072, coat.darkened(0.1))], 12, false)


## The band on the left arm: white over red
static func _uni_band(ar: SurfaceTool) -> void:
	_loft(ar, [_y(-0.17, 0.066, 0.070, Color(0.90, 0.90, 0.87)), _y(-0.205, 0.064, 0.068, Color(0.90, 0.90, 0.87))], 10, false)
	_loft(ar, [_y(-0.206, 0.064, 0.068, Color(0.74, 0.07, 0.10)), _y(-0.245, 0.062, 0.066, Color(0.74, 0.07, 0.10))], 10, false)


static func _uni_hat(h: SurfaceTool, k: String, coat: Color, hair: Color) -> void:
	var u: Dictionary = UNI[k]
	var white := Color(0.90, 0.88, 0.82)
	if u.get("beard", false):
		var bc := Color(0.10, 0.08, 0.07, A_HAIR) if not u.get("grey", false) else hair
		_loft(h, [_y(0.150, 0.071, 0.040, bc, 0, -0.040), _y(0.122, 0.0745, 0.047, bc, 0, -0.046), _y(0.100, 0.076, 0.050, bc, 0, -0.050), _y(0.055, 0.068, 0.053, bc, 0, -0.048), _y(0.010, 0.040, 0.032, bc, 0, -0.062), _y(-0.015, 0.012, 0.012, bc, 0, -0.066)], 10)
	if u.get("tash", false):
		for s: float in [-1.0, 1.0]:
			_loft(h, [[Vector3(0.004 * s, 0.104, -0.108), Vector3(0, 0.007, 0), Vector3(0, 0, -0.006), hair], [Vector3(0.048 * s, 0.092, -0.092), Vector3(0, 0.004, 0), Vector3(0, 0, -0.004), hair]], 5)
	match u["hat"]:
		"bork":                                          # the janissaries' tall white felt, folded down behind
			_loft(h, _smooth([_y(0.175, 0.104, 0.114, Color(0.80, 0.62, 0.22)), _y(0.215, 0.106, 0.116, Color(0.80, 0.62, 0.22)), _y(0.22, 0.100, 0.110, white), _y(0.46, 0.088, 0.092, white, 0, 0.01), _y(0.50, 0.070, 0.070, white, 0, 0.05)], 2), 24)
			_loft(h, [_y(0.49, 0.085, 0.030, white, 0, 0.07), _y(0.30, 0.092, 0.020, white, 0, 0.145), _y(0.10, 0.096, 0.016, white, 0, 0.155)], 10)
		"turban":
			var c := white if not u.get("plume", false) else Color(0.94, 0.92, 0.88)
			_loft(h, _smooth([_y(0.165, 0.108, 0.118, c.darkened(0.06)), _y(0.205, 0.142, 0.150, c), _y(0.255, 0.146, 0.154, c.darkened(0.04)), _y(0.300, 0.118, 0.126, c), _y(0.325, 0.070, 0.074, Color(0.62, 0.12, 0.12)), _y(0.375, 0.020, 0.022, Color(0.62, 0.12, 0.12))], 2), 24)
			if u.get("plume", false):
				_loft(h, [_y(0.24, 0.018, 0.012, Color(0.84, 0.66, 0.22), 0, -0.150), _y(0.46, 0.028, 0.010, Color(0.92, 0.92, 0.90), 0, -0.110), _y(0.56, 0.006, 0.006, Color(0.92, 0.92, 0.90), 0, -0.05)], 6)
		"szyszak":                                       # the lobster-tail helmet: a ridged bowl, a peak, the tail down the neck
			_loft(h, _smooth([_y(0.170, 0.106, 0.118, IRON), _y(0.225, 0.104, 0.116, IRON.lightened(0.06)), _y(0.290, 0.070, 0.080, IRON), _y(0.325, 0.020, 0.022, Color(0.80, 0.60, 0.22, 0.5)), _y(0.365, 0.006, 0.006, Color(0.80, 0.60, 0.22, 0.5))], 2), 24)
			_loft(h, [[Vector3(0, 0.190, -0.105), Vector3(0.095, 0, 0), Vector3(0, 0.006, 0.01), IRON], [Vector3(0, 0.180, -0.170), Vector3(0.060, 0, 0), Vector3(0, 0.005, 0.01), IRON]], 8)
			for i in 4:
				_loft(h, [_y(0.15 - i * 0.045, 0.098 + i * 0.008, 0.030, IRON.darkened(0.05 * float(i % 2)), 0, 0.100 + i * 0.010), _y(0.105 - i * 0.045, 0.102 + i * 0.008, 0.030, IRON.darkened(0.12), 0, 0.106 + i * 0.010)], 10)
		"mitre":                                         # a grenadier's cap with a brass front
			_loft(h, _smooth([_y(0.170, 0.104, 0.114, Color(0.62, 0.12, 0.12)), _y(0.225, 0.104, 0.114, Color(0.62, 0.12, 0.12)), _y(0.36, 0.062, 0.066, Color(0.13, 0.27, 0.17)), _y(0.46, 0.012, 0.014, white)], 2), 24)
			_loft(h, [[Vector3(0, 0.18, -0.118), Vector3(0.092, 0, 0), Vector3(0, 0, -0.008), Color(0.82, 0.64, 0.26, 0.5)], [Vector3(0, 0.34, -0.092), Vector3(0.066, 0, 0), Vector3(0, 0, -0.008), Color(0.82, 0.64, 0.26, 0.5)], [Vector3(0, 0.46, -0.048), Vector3(0.012, 0, 0), Vector3(0, 0, -0.008), Color(0.82, 0.64, 0.26, 0.5)]], 8)
		"kolpak":                                        # the King's: a broad band of dark fur, a crimson top, a heron's feather in a jewel
			var c := Color(0.62, 0.08, 0.11)
			_loft(h, _smooth([_y(0.165, 0.112, 0.122, FUR.darkened(0.35)), _y(0.200, 0.130, 0.140, FUR.darkened(0.2)), _y(0.255, 0.128, 0.138, FUR.darkened(0.25)), _y(0.275, 0.104, 0.112, FUR.darkened(0.35))], 2), 24)
			_loft(h, _smooth([_y(0.265, 0.104, 0.112, c), _y(0.325, 0.088, 0.096, c), _y(0.345, 0.016, 0.018, c.darkened(0.1))], 2), 24)
			_ball(h, Vector3(0.0, 0.245, -0.142), Vector3(0.020, 0.024, 0.010), Color(0.92, 0.74, 0.28, 0.5), 8)
			_loft(h, [_y(0.25, 0.008, 0.006, white, 0.0, -0.140), _y(0.40, 0.030, 0.010, white, 0.02, -0.130), _y(0.50, 0.005, 0.004, white, 0.05, -0.110)], 7)
		"bicorne":                                       # Napoleon's soldiers': worn across, a cockade; an officer's has a plume
			var b := Color(0.07, 0.07, 0.08)
			_loft(h, _smooth([_y(0.190, 0.106, 0.116, b), _y(0.260, 0.096, 0.104, b), _y(0.290, 0.030, 0.034, b)], 2), 24)
			for s: float in [-1.0, 1.0]:                    # the brim, turned up before and behind
				_loft(h, [[Vector3(-0.215, 0.205, 0.02 * s), Vector3(0, 0.020, 0), Vector3(0, 0, 0.012), b], [Vector3(-0.10, 0.255, 0.098 * s), Vector3(0, 0.070, 0), Vector3(0, 0, 0.010), b], [Vector3(0.0, 0.275, 0.118 * s), Vector3(0, 0.090, 0), Vector3(0, 0, 0.010), b],
					[Vector3(0.10, 0.255, 0.098 * s), Vector3(0, 0.070, 0), Vector3(0, 0, 0.010), b], [Vector3(0.215, 0.205, 0.02 * s), Vector3(0, 0.020, 0), Vector3(0, 0, 0.012), b]], 8)
			_ball(h, Vector3(0.045, 0.315, -0.128), Vector3(0.022, 0.022, 0.008), Color(0.80, 0.12, 0.12), 8)
			if u.get("plume", false):
				_loft(h, [_y(0.33, 0.014, 0.012, Color(0.80, 0.10, 0.12), 0.045, -0.12), _y(0.46, 0.030, 0.024, Color(0.84, 0.12, 0.14), 0.045, -0.11), _y(0.55, 0.006, 0.006, Color(0.88, 0.16, 0.16), 0.045, -0.09)], 7)
		"czapka":                                        # the Polish Legions': four-cornered, crimson on a black band, a white plume
			_loft(h, _smooth([_y(0.175, 0.108, 0.118, Color(0.07, 0.07, 0.08)), _y(0.235, 0.108, 0.118, Color(0.07, 0.07, 0.08))], 2), 24)
			_loft(h, [_y(0.235, 0.104, 0.112, Color(0.66, 0.10, 0.20)), _y(0.360, 0.158, 0.158, Color(0.66, 0.10, 0.20)), _y(0.372, 0.012, 0.012, Color(0.58, 0.08, 0.17))], 4)
			_loft(h, [_y(0.34, 0.012, 0.010, white, -0.085, -0.075), _y(0.48, 0.026, 0.020, white, -0.095, -0.075), _y(0.56, 0.005, 0.005, white, -0.10, -0.07)], 7)
		"witch":                                         # a wide brim, and a tall point that's been sat on
			var b := Color(0.08, 0.07, 0.10)
			_loft(h, _smooth([_y(0.10, 0.092, 0.080, hair, 0, 0.040), _y(-0.06, 0.110, 0.070, hair, 0, 0.060), _y(-0.20, 0.085, 0.045, hair, 0, 0.075)], 2), 16)
			_loft(h, [_y(0.200, 0.225, 0.235, b), _y(0.214, 0.215, 0.225, b.lightened(0.05)), _y(0.222, 0.104, 0.114, Color(0.40, 0.14, 0.46))], 26)
			_loft(h, _smooth([_y(0.222, 0.104, 0.114, Color(0.40, 0.14, 0.46)), _y(0.255, 0.098, 0.106, Color(0.40, 0.14, 0.46)), _y(0.262, 0.096, 0.104, b), _y(0.40, 0.058, 0.062, b, 0.01, 0.02), _y(0.52, 0.030, 0.032, b, 0.05, 0.05), _y(0.58, 0.006, 0.006, b, 0.12, 0.06)], 2), 18)
		"babushka":                                      # a flowered scarf tied under the chin, and a nose you could hang it on
			var c := Color(0.62, 0.12, 0.14)
			_loft(h, _smooth([_y(-0.05, 0.112, 0.105, c, 0, 0.03), _y(0.05, 0.092, 0.086, c, 0, 0.036), _y(0.16, 0.100, 0.096, c, 0, 0.022), _y(0.24, 0.091, 0.100, c, 0, 0.008), _y(0.29, 0.045, 0.055, c, 0, 0.008), _y(0.302, 0.008, 0.010, c)], 2), 22)
			for i in 26:
				var a := PI * 0.15 + PI * 1.7 * float(absi(hash(i)) % 100) / 100.0
				var yy := 0.02 + 0.24 * float((absi(hash(i)) / 100) % 100) / 100.0
				_ball(h, Vector3(sin(a) * 0.104, yy, 0.022 + absf(cos(a)) * 0.098), Vector3(0.010, 0.010, 0.006), [Color(0.95, 0.90, 0.75), Color(0.95, 0.70, 0.15), Color(0.25, 0.45, 0.20)][i % 3], 6)
			_loft(h, _smooth([[Vector3(0, 0.150, -0.110), Vector3(0.012, 0, 0), Vector3(0, 0.012, -0.006), u["skin"]], [Vector3(0, 0.125, -0.150), Vector3(0.016, 0, 0), Vector3(0, 0.014, -0.010), u["skin"]], [Vector3(0, 0.090, -0.172), Vector3(0.012, 0, 0), Vector3(0, 0.010, -0.010), u["skin"]], [Vector3(0, 0.075, -0.168), Vector3(0.003, 0, 0), Vector3(0, 0.003, -0.003), u["skin"]]], 2), 10)
		"gnome":                                         # a tall red cap that flops over
			var c := Color(0.74, 0.09, 0.08)
			_loft(h, _smooth([_y(0.170, 0.108, 0.118, c.darkened(0.12)), _y(0.230, 0.106, 0.116, c), _y(0.36, 0.070, 0.076, c, 0.01, 0.02), _y(0.48, 0.040, 0.042, c, 0.05, 0.06), _y(0.50, 0.020, 0.020, c, 0.13, 0.08), _y(0.45, 0.006, 0.006, c, 0.17, 0.09)], 2), 20)
			_ball(h, Vector3(0.175, 0.440, 0.090), Vector3(0.026, 0.026, 0.026), Color(0.92, 0.90, 0.84), 8)
			_ball(h, Vector3(0, 0.115, -0.128), Vector3(0.026, 0.022, 0.024), Color(0.86, 0.42, 0.34, A_SKIN), 10)
			_loft(h, _smooth([_y(0.085, 0.074, 0.050, hair, 0, -0.054), _y(0.02, 0.080, 0.055, hair, 0, -0.066), _y(-0.10, 0.062, 0.040, hair, 0, -0.090), _y(-0.22, 0.012, 0.012, hair, 0, -0.105)], 2), 14)
		"scarf":                                         # a red cloth tied round the head, the ends behind
			var c := Color(0.70, 0.10, 0.11)
			_loft(h, _smooth([_y(0.180, 0.099, 0.110, c.darkened(0.1)), _y(0.225, 0.101, 0.112, c), _y(0.280, 0.072, 0.080, c), _y(0.302, 0.014, 0.016, c)], 2), 24)
			_loft(h, [[Vector3(0.01, 0.195, 0.110), Vector3(0.028, 0, 0), Vector3(0, 0, 0.012), c], [Vector3(0.03, 0.06, 0.150), Vector3(0.022, 0, 0), Vector3(0, 0, 0.006), c.darkened(0.1)]], 6)
		"straw":
			var c := Color(0.78, 0.66, 0.38)
			_loft(h, _smooth([_y(0.200, 0.215, 0.225, c.darkened(0.12)), _y(0.216, 0.205, 0.215, c), _y(0.222, 0.108, 0.118, c), _y(0.300, 0.086, 0.094, c), _y(0.316, 0.012, 0.012, c)], 2), 24)
		"wrap":                                          # a bright cloth, knotted in front
			var c: Color = [Color(0.86, 0.80, 0.68), Color(0.80, 0.34, 0.14), Color(0.86, 0.66, 0.20), Color(0.24, 0.42, 0.56), Color(0.66, 0.14, 0.18)][absi(hash(coat)) % 5]
			_loft(h, _smooth([_y(0.165, 0.099, 0.108, c.darkened(0.08), 0, 0.004), _y(0.235, 0.110, 0.120, c, 0, 0.012), _y(0.310, 0.092, 0.098, c, 0, 0.022), _y(0.345, 0.020, 0.022, c.darkened(0.06), 0, 0.024)], 2), 24)
			for s: float in [-1.0, 1.0]:
				_ball(h, Vector3(0.028 * s, 0.262, -0.112), Vector3(0.030, 0.020, 0.016), c.lightened(0.06), 7)
		"tricorne":
			var b := Color(0.07, 0.07, 0.08)
			_loft(h, _smooth([_y(0.195, 0.104, 0.114, b), _y(0.270, 0.088, 0.096, b), _y(0.290, 0.020, 0.022, b)], 2), 24)
			for i in 3:
				var a := -PI / 2 + TAU * i / 3.0 + PI
				var d := Vector3(cos(a), 0, sin(a))
				var side := Vector3(-d.z, 0, d.x)
				_loft(h, [[d * 0.095 + Vector3.UP * 0.20, side * 0.150, d * 0.012, b], [d * 0.120 + Vector3.UP * 0.285, side * 0.120, d * 0.010, white]], 6)
		"krakuska":                                      # the four-cornered red cap with a lambskin band and a peacock feather
			_loft(h, _smooth([_y(0.175, 0.108, 0.118, Color(0.14, 0.12, 0.11)), _y(0.225, 0.110, 0.120, Color(0.16, 0.14, 0.12))], 2), 24)
			_loft(h, [_y(0.225, 0.110, 0.120, Color(0.70, 0.08, 0.10)), _y(0.290, 0.150, 0.150, Color(0.70, 0.08, 0.10)), _y(0.305, 0.010, 0.010, Color(0.62, 0.07, 0.09))], 4)
			_loft(h, [_y(0.24, 0.008, 0.006, Color(0.14, 0.36, 0.30), 0.095, -0.03), _y(0.42, 0.024, 0.006, Color(0.12, 0.42, 0.40), 0.12, 0.01), _y(0.46, 0.004, 0.004, Color(0.2, 0.3, 0.5), 0.12, 0.02)], 6)
		"budenovka":                                     # the pointed cloth helmet
			_loft(h, _smooth([_y(0.160, 0.104, 0.114, coat), _y(0.230, 0.098, 0.108, coat), _y(0.310, 0.052, 0.058, coat), _y(0.385, 0.012, 0.012, coat.lightened(0.05))], 2), 24)
			_loft(h, [_y(0.15, 0.102, 0.040, coat.darkened(0.08), 0, 0.06), _y(0.02, 0.092, 0.040, coat.darkened(0.08), 0, 0.075)], 10)
			Marks.star(h, Vector3(0, 0.225, -0.113), Vector3.LEFT, Vector3.UP, 0.046, Color(0.84, 0.05, 0.07))          # the big red star
		"rogatywka":                                     # the Polish four-cornered cap, with the eagle and a peak
			_loft(h, _smooth([_y(0.185, 0.100, 0.112, coat.darkened(0.08)), _y(0.225, 0.102, 0.114, coat.darkened(0.08))], 2), 24)
			_loft(h, [_y(0.225, 0.110, 0.118, coat), _y(0.285, 0.140, 0.140, coat), _y(0.298, 0.010, 0.010, coat.darkened(0.05))], 4)
			_loft(h, [[Vector3(0, 0.190, -0.098), Vector3(0.076, 0, 0), Vector3(0, 0.005, 0.01), Color(0.10, 0.08, 0.06)], [Vector3(0, 0.168, -0.158), Vector3(0.054, 0, 0), Vector3(0, 0.004, 0.01), Color(0.10, 0.08, 0.06)]], 8)
			_loft(h, [[Vector3(0, 0.236, -0.116), Vector3(0.017, 0, 0), Vector3(0, 0.017, 0), Color(0.86, 0.86, 0.84, 0.5)], [Vector3(0, 0.236, -0.120), Vector3(0.012, 0, 0), Vector3(0, 0.012, 0), Color(0.86, 0.86, 0.84, 0.5)]], 6)
		"stahl":                                         # a steel helmet, flared over the ears and neck
			var g := Color(0.23, 0.26, 0.24)
			_loft(h, _smooth([_y(0.105, 0.128, 0.140, g, 0, 0.014), _y(0.165, 0.112, 0.124, g, 0, 0.006), _y(0.240, 0.104, 0.116, g), _y(0.295, 0.078, 0.088, g), _y(0.325, 0.030, 0.034, g), _y(0.332, 0.004, 0.004, g)], 2), 24)
			_loft(h, [[Vector3(0, 0.180, -0.112), Vector3(0.092, 0, 0), Vector3(0, 0.006, 0.01), g], [Vector3(0, 0.168, -0.146), Vector3(0.070, 0, 0), Vector3(0, 0.005, 0.01), g]], 8)
		"pot":                                           # a round one with a red star
			var g := Color(0.33, 0.35, 0.18)
			_loft(h, _smooth([_y(0.150, 0.118, 0.130, g), _y(0.215, 0.110, 0.122, g), _y(0.285, 0.082, 0.092, g), _y(0.322, 0.030, 0.034, g), _y(0.330, 0.004, 0.004, g)], 2), 24)
			Marks.star(h, Vector3(0, 0.222, -0.128), Vector3.LEFT, Vector3.UP, 0.034, Color(0.84, 0.05, 0.07))
		"kevlar":                                        # a modern helmet with a cloth cover, down over the ears; goggles pushed up on it (GROM and the SEALs)
			var g := coat.darkened(0.08)
			_loft(h, _smooth([_y(0.182, 0.120, 0.130, g, 0, 0.010), _y(0.228, 0.121, 0.134, g, 0, 0.004), _y(0.290, 0.098, 0.112, g), _y(0.330, 0.050, 0.058, g), _y(0.340, 0.004, 0.004, g)], 2), 24)
			_loft(h, _smooth([_y(0.236, 0.123, 0.137, Color(0.07, 0.07, 0.07), 0, 0.003), _y(0.254, 0.119, 0.133, Color(0.07, 0.07, 0.07), 0, 0.002)], 2), 24)
			for s: float in [-1.0, 1.0]:
				_ball(h, Vector3(0.038 * s, 0.258, -0.120), Vector3(0.036, 0.024, 0.016), Color(0.10, 0.13, 0.15), 8)
		"cap":                                           # a flat cloth cap
			var c := coat.darkened(0.30)
			_loft(h, _smooth([_y(0.195, 0.100, 0.112, c), _y(0.235, 0.122, 0.136, c, 0, -0.008), _y(0.272, 0.096, 0.108, c, 0, -0.004), _y(0.282, 0.010, 0.012, c)], 2), 24)
			_loft(h, [[Vector3(0, 0.200, -0.100), Vector3(0.078, 0, 0), Vector3(0, 0.005, 0.01), c.darkened(0.1)], [Vector3(0, 0.186, -0.150), Vector3(0.056, 0, 0), Vector3(0, 0.004, 0.01), c.darkened(0.1)]], 8)
		"peaked":                                        # a soft field cap, higher in front, notched
			var c := coat.darkened(0.18)
			_loft(h, _smooth([_y(0.185, 0.102, 0.114, c), _y(0.250, 0.104, 0.116, c), _y(0.285, 0.090, 0.102, c.lightened(0.04)), _y(0.292, 0.010, 0.012, c)], 2), 24)
			for s: float in [-1.0, 1.0]:
				_ball(h, Vector3(0.032 * s, 0.285, -0.075), Vector3(0.034, 0.030, 0.030), c.lightened(0.04), 7)
			_loft(h, [[Vector3(0, 0.196, -0.104), Vector3(0.080, 0, 0), Vector3(0, 0.005, 0.01), c.darkened(0.2)], [Vector3(0, 0.180, -0.158), Vector3(0.058, 0, 0), Vector3(0, 0.004, 0.01), c.darkened(0.2)]], 8)
		"zucchetto":                                     # white hair, and a small white cap on the back of the head
			_loft(h, _smooth([_y(0.215, 0.086, 0.094, white, 0, 0.018), _y(0.268, 0.070, 0.076, white, 0, 0.022), _y(0.290, 0.012, 0.014, white, 0, 0.022)], 2), 24)
		"officer":                                       # a peaked cap with a band
			var c := coat.darkened(0.12)
			_loft(h, _smooth([_y(0.190, 0.101, 0.113, c.darkened(0.4)), _y(0.228, 0.103, 0.115, c.darkened(0.4)), _y(0.262, 0.142, 0.150, c), _y(0.286, 0.128, 0.136, c), _y(0.294, 0.012, 0.014, c)], 2), 24)
			_ball(h, Vector3(0, 0.236, -0.122), Vector3(0.018, 0.018, 0.008), Color(0.80, 0.80, 0.80), 7)
			_loft(h, [[Vector3(0, 0.198, -0.104), Vector3(0.084, 0, 0), Vector3(0, 0.005, 0.01), Color(0.05, 0.05, 0.06)], [Vector3(0, 0.176, -0.164), Vector3(0.060, 0, 0), Vector3(0, 0.004, 0.01), Color(0.05, 0.05, 0.06)]], 8)
		"riot":                                          # a white riot helmet, its visor down
			_loft(h, _smooth([_y(0.090, 0.112, 0.122, white, 0, 0.012), _y(0.170, 0.118, 0.128, white), _y(0.250, 0.108, 0.118, white), _y(0.310, 0.070, 0.078, white), _y(0.335, 0.006, 0.006, white)], 2), 24)
			_loft(h, [[Vector3(0, 0.215, -0.125), Vector3(0.086, 0, 0), Vector3(0, 0, -0.012), Color(0.16, 0.18, 0.22, 0.5)], [Vector3(0, 0.080, -0.132), Vector3(0.080, 0, 0), Vector3(0, 0, -0.012), Color(0.16, 0.18, 0.22, 0.5)]], 8)
		"hard":                                          # a miner's or a builder's helmet
			var c: Color = [Color(0.86, 0.70, 0.18), Color(0.86, 0.86, 0.84), Color(0.72, 0.20, 0.12)][absi(hash(coat)) % 3]
			_loft(h, _smooth([_y(0.180, 0.128, 0.142, c), _y(0.200, 0.112, 0.124, c), _y(0.265, 0.096, 0.106, c), _y(0.310, 0.050, 0.056, c), _y(0.322, 0.006, 0.006, c)], 2), 24)


## The winged hussars' wings: two bent wooden frames rising from the back, set with eagle feathers
func _back_wings() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.50, 0.12, 0.12)
	var _feathers: SurfaceTool = null if _made.has("back") else _new()
	for s: float in [-1.0, 1.0]:
		var p := Vector3(0.11 * s, 1.05, 0.16)
		var a := 0.0
		for i in 9:
			var d := Vector3(0.03 * s, cos(a), -sin(a) * 0.9 + 0.12).normalized()
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.025, 0.155, 0.035)
			bm.material = wood
			b.mesh = bm
			b.position = p + d * 0.07
			b.rotation.x = -a + 0.1
			_body.add_child(b)
			if i > 1 and _feathers:
				for n in 2:
					_feather(_feathers, Transform3D(Basis(Vector3.RIGHT, 0.35 - a * 0.75), p + Vector3(0.012 * s, 0.015 + 0.072 * n, 0.015)), 0.36, 0.085, Color(0.93, 0.92, 0.88, A_HAIR).darkened(0.06 * float((i + n) % 2)), Vector3.UP, Vector3.RIGHT * s)
			p += d * 0.145
			a += 0.0 if i < 4 else 0.24
	if _feathers:
		_made["back"] = {"wing": _done(_feathers)}
	_put(_body, _made["back"]["wing"], Vector3.ZERO)


# ------------------------------------------------------------------ machines of 1794 to 1981, made of boxes and wheels
static func machine(k: String) -> Node3D:
	if not _made.has(k):
		var st := _new()
		var mk := _new()
		var dk := Color(0.06, 0.06, 0.07)
		var bx := func(o: Vector3, s: Vector3, c: Color, turn := Vector3.ZERO) -> void:
			var a := BoxMesh.new()
			a.size = s
			_paint_in(st, a, c, Transform3D(Basis.from_euler(turn), o))
		var wheel := func(o: Vector3, r: float, w: float, c: Color) -> void:
			var a := CylinderMesh.new()
			a.top_radius = r
			a.bottom_radius = r
			a.height = w
			a.radial_segments = 14
			_paint_in(st, a, c, Transform3D(Basis(Vector3.BACK, PI / 2), o))
		var tube := func(o: Vector3, r: float, l: float, c: Color, up := 0.0) -> void:
			var a := CylinderMesh.new()
			a.top_radius = r
			a.bottom_radius = r * 1.15
			a.height = l
			a.radial_segments = 12
			_paint_in(st, a, c, Transform3D(Basis(Vector3.RIGHT, -PI / 2 + up), o))
		match k:
			"armcar":                                      # 1920: a lorry with boiler plate all round it and a turret
				var g := Color(0.38, 0.38, 0.27)
				bx.call(Vector3(0, 1.10, 0.5), Vector3(1.9, 1.3, 3.0), g)
				bx.call(Vector3(0, 0.95, -1.65), Vector3(1.3, 0.85, 1.4), g.darkened(0.05))
				bx.call(Vector3(0, 1.55, -1.02), Vector3(1.5, 0.14, 0.06), dk)
				var tw := CylinderMesh.new()
				tw.top_radius = 0.62
				tw.bottom_radius = 0.70
				tw.height = 0.65
				_paint_in(st, tw, g.darkened(0.08), Transform3D(Basis(), Vector3(0, 2.05, 0.5)))
				tube.call(Vector3(0, 2.05, -0.45), 0.06, 1.0, dk)
				for x: float in [-0.86, 0.86]:
					for z: float in [-1.75, 1.35]:
						wheel.call(Vector3(x, 0.45, z), 0.45, 0.20, dk)
				bx.call(Vector3(0, 1.35, -0.98), Vector3(1.6, 0.8, 0.05), Color(0.62, 0.10, 0.08))
				for q: float in [-1.0, 1.0]:                # the red star, so you know whose it is
					Marks.star(mk, Vector3(0.965 * q, 1.25, 0.5), Vector3(0, 0, q), Vector3.UP, 0.42, Color(0.82, 0.05, 0.07))
				Marks.star(mk, Vector3(0, 1.36, -1.012), Vector3.LEFT, Vector3.UP, 0.32, Marks.GOLD)
			"tank":                                        # 1945
				var g := Color(0.27, 0.33, 0.20)
				bx.call(Vector3(0, 1.0, 0), Vector3(1.9, 0.75, 5.0), g)
				bx.call(Vector3(0, 1.0, -2.5), Vector3(1.9, 0.62, 0.9), g, Vector3(0.75, 0, 0))
				bx.call(Vector3(0, 1.72, -0.35), Vector3(1.5, 0.68, 2.0), g.darkened(0.05))
				tube.call(Vector3(0, 1.78, -2.5), 0.075, 2.9, g.darkened(0.15))
				for q: float in [-1.0, 1.0]:
					Marks.star(mk, Vector3(0.762 * q, 1.74, -0.35), Vector3(0, 0, q), Vector3.UP, 0.27, Color(0.84, 0.05, 0.07))
				Marks.star(mk, Vector3(0, 1.74, 0.662), Vector3.RIGHT, Vector3.UP, 0.27, Color(0.84, 0.05, 0.07))
				for x: float in [-1.15, 1.15]:
					bx.call(Vector3(x, 0.52, 0), Vector3(0.48, 0.95, 5.2), dk)
					for i in 5:
						wheel.call(Vector3(x * 1.02, 0.46, -1.9 + i * 0.95), 0.42, 0.50, g.darkened(0.2))
			"hydrant":                                     # 1981: the riot police's water cannon
				var g := Color(0.26, 0.36, 0.55)
				bx.call(Vector3(0, 1.75, 0.7), Vector3(2.2, 1.6, 4.0), g)
				bx.call(Vector3(0, 1.55, -2.0), Vector3(2.15, 1.3, 1.3), g.lightened(0.05))
				bx.call(Vector3(0, 1.85, -2.67), Vector3(1.9, 0.55, 0.05), dk)
				bx.call(Vector3(0, 1.05, 0.7), Vector3(2.22, 0.22, 4.02), Color(0.86, 0.86, 0.84))
				bx.call(Vector3(0, 2.75, -0.2), Vector3(0.9, 0.35, 0.9), g.darkened(0.1))
				tube.call(Vector3(0, 2.85, -1.0), 0.07, 1.2, dk, 0.1)
				bx.call(Vector3(0, 2.32, -2.0), Vector3(1.4, 0.14, 0.24), Color(0.12, 0.22, 0.62))
				bx.call(Vector3(0, 0.75, -2.75), Vector3(2.3, 0.5, 0.12), dk)
				for x: float in [-0.95, 0.95]:
					for z: float in [-1.9, 0.6, 1.9]:
						wheel.call(Vector3(x, 0.52, z), 0.52, 0.32, dk)
			_:                                             # a bronze field gun on its carriage
				var wd := Color(0.34, 0.42, 0.34)
				tube.call(Vector3(0, 1.02, -0.7), 0.12, 1.9, Color(0.62, 0.48, 0.24, 0.5), 0.06)
				bx.call(Vector3(0, 0.62, 0.9), Vector3(0.34, 0.24, 2.6), wd, Vector3(0.22, 0, 0))
				bx.call(Vector3(0, 0.78, -0.35), Vector3(1.5, 0.16, 0.16), wd.darkened(0.2))
				for x: float in [-0.75, 0.75]:
					wheel.call(Vector3(x, 0.68, -0.35), 0.68, 0.09, Color(0.30, 0.22, 0.14))
					wheel.call(Vector3(x * 1.04, 0.68, -0.35), 0.14, 0.14, Color(0.18, 0.16, 0.14))
				for i in 5:
					var a := SphereMesh.new()
					a.radius = 0.11
					a.height = 0.22
					_paint_in(st, a, dk, Transform3D(Basis(), Vector3(1.4 + 0.22 * float(i % 3), 0.11 + 0.18 * float(i / 3), 0.6)))
		_made[k] = _done_marked(st, mk) if k in ["armcar", "tank"] else _done(st, false)
	var mi := MeshInstance3D.new()
	mi.mesh = _made[k]
	mi.visibility_range_end = 420.0
	mi.material_override = paint()
	return mi


## A deer or a goat, standing
## A witch's broom, with her sitting across it; and Baba Jaga's mortar, big enough to stand in (what the old stories say she flies about in)
static func broom() -> Node3D:
	if not _made.has("broom"):
		var st := _new()
		var stick := Color(0.42, 0.28, 0.15)
		_loft(st, [_z(-1.15, 0.018, 0.018, stick, 0.80), _z(0.70, 0.022, 0.022, stick, 0.74)], 8)
		_loft(st, _smooth([_z(0.62, 0.030, 0.030, Color(0.60, 0.46, 0.22, A_HAIR), 0.745), _z(0.80, 0.10, 0.09, Color(0.60, 0.46, 0.22, A_HAIR), 0.74), _z(1.35, 0.17, 0.12, Color(0.54, 0.40, 0.19, A_HAIR), 0.71), _z(1.40, 0.02, 0.02, Color(0.40, 0.30, 0.15, A_HAIR), 0.71)], 3), 16)
		for z: float in [0.68, 0.76]:
			_loft(st, [_z(z, 0.075, 0.070, Color(0.36, 0.12, 0.10), 0.742), _z(z + 0.03, 0.082, 0.076, Color(0.36, 0.12, 0.10), 0.742)], 12)
		_made["broom"] = _done(st)
	var mi := MeshInstance3D.new()
	mi.mesh = _made["broom"]
	mi.visibility_range_end = 260.0
	var lamp := MeshInstance3D.new()                       # and a green lantern hanging from the front of it, or nobody would see her against the night
	var sm := SphereMesh.new()
	sm.radius = 0.085
	sm.height = 0.19
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(0.9, 3.0, 0.8)
	sm.material = gm
	lamp.mesh = sm
	lamp.position = Vector3(0, 0.62, -1.08)
	mi.add_child(lamp)
	var l := OmniLight3D.new()
	l.light_color = Color(0.45, 1.0, 0.35)
	l.omni_range = 5.0
	l.light_energy = 2.4
	l.position = Vector3(0, 0.75, -0.95)
	mi.add_child(l)
	return mi


static func mortar() -> Node3D:
	if not _made.has("mortar"):
		var st := _new()
		var wood := Color(0.46, 0.30, 0.17)
		_loft(st, _smooth([_y(-0.22, 0.30, 0.30, wood.darkened(0.2)), _y(-0.10, 0.34, 0.34, wood), _y(0.05, 0.26, 0.26, wood.darkened(0.1)), _y(0.30, 0.44, 0.44, wood), _y(0.78, 0.54, 0.54, wood.lightened(0.06)), _y(0.86, 0.57, 0.57, wood.lightened(0.10))], 3), 26, false)
		_loft(st, [_y(0.86, 0.57, 0.57, wood.lightened(0.1)), _y(0.86, 0.48, 0.48, wood.darkened(0.3)), _y(0.55, 0.42, 0.42, wood.darkened(0.55))], 26, false)
		for yy: float in [0.36, 0.70]:
			_loft(st, [_y(yy, 0.475 + (yy - 0.36) * 0.17, 0.475 + (yy - 0.36) * 0.17, IRON.darkened(0.3)), _y(yy + 0.05, 0.482 + (yy - 0.36) * 0.17, 0.482 + (yy - 0.36) * 0.17, IRON.darkened(0.3))], 26, false)
		_made["mortar"] = _done(st)
	var mi := MeshInstance3D.new()
	mi.mesh = _made["mortar"]
	mi.visibility_range_end = 260.0
	return mi


static func beast(k: String) -> Node3D:
	if not _made.has(k):
		var st := _new()
		var deer := k == "deer"
		var fur := Color(0.50, 0.32, 0.18) if deer else Color(0.84, 0.81, 0.74)
		var dark := fur.darkened(0.45)
		var up := 0.86 if deer else 0.60
		_loft(st, [_z(0.52, 0.05, 0.06, fur, up + 0.02), _z(0.42, 0.15, 0.17, fur.lightened(0.12) if deer else fur, up), _z(0.10, 0.17, 0.20, fur, up - 0.02), _z(-0.28, 0.17, 0.21, fur, up), _z(-0.45, 0.10, 0.13, fur, up + 0.06)], 12)          # the body
		_loft(st, [[Vector3(0, up + 0.05, -0.36), Vector3(0.09, 0, 0), Vector3(0, 0.05, 0.12), fur], [Vector3(0, up + 0.30, -0.52), Vector3(0.065, 0, 0), Vector3(0, 0.04, 0.08), fur], [Vector3(0, up + 0.46, -0.58), Vector3(0.06, 0, 0), Vector3(0, 0.02, 0.07), fur]], 10)          # the neck
		_loft(st, [_z(-0.50, 0.050, 0.060, fur, up + 0.50), _z(-0.60, 0.065, 0.070, fur, up + 0.50), _z(-0.74, 0.040, 0.042, fur, up + 0.45), _z(-0.82, 0.024, 0.024, dark, up + 0.43)], 10)          # the head
		for s: float in [-1.0, 1.0]:
			_ball(st, Vector3(0.056 * s, up + 0.53, -0.64), Vector3(0.012, 0.012, 0.012), Color(0.04, 0.03, 0.03), 6)
			_loft(st, [[Vector3(0.05 * s, up + 0.55, -0.54), Vector3(0.012, 0, 0.012), Vector3(0, 0, 0.02), fur], [Vector3(0.15 * s, up + 0.60, -0.52), Vector3(0.004, 0, 0.004), Vector3(0, 0, 0.012), dark]], 5)
			if deer:                                       # antlers
				_loft(st, [[Vector3(0.03 * s, up + 0.56, -0.55), Vector3(0.013, 0, 0), Vector3(0, 0, 0.013), Color(0.62, 0.52, 0.38)], [Vector3(0.17 * s, up + 0.78, -0.46), Vector3(0.011, 0, 0), Vector3(0, 0, 0.011), Color(0.62, 0.52, 0.38)], [Vector3(0.20 * s, up + 1.02, -0.54), Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), Color(0.72, 0.62, 0.48)]], 6)
				_loft(st, [[Vector3(0.15 * s, up + 0.76, -0.47), Vector3(0.010, 0, 0), Vector3(0, 0, 0.010), Color(0.62, 0.52, 0.38)], [Vector3(0.12 * s, up + 0.90, -0.66), Vector3(0.003, 0, 0), Vector3(0, 0, 0.003), Color(0.72, 0.62, 0.48)]], 5)
			else:                                          # horns, swept back
				_loft(st, [[Vector3(0.03 * s, up + 0.56, -0.57), Vector3(0.017, 0, 0), Vector3(0, 0, 0.017), Color(0.34, 0.30, 0.26)], [Vector3(0.05 * s, up + 0.72, -0.50), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), Color(0.34, 0.30, 0.26)], [Vector3(0.08 * s, up + 0.74, -0.36), Vector3(0.003, 0, 0), Vector3(0, 0, 0.003), Color(0.34, 0.30, 0.26)]], 6)
			for z: float in [-0.32, 0.36]:                # legs
				_loft(st, [_y(up - 0.05, 0.055, 0.075, fur, 0.09 * s, z), _y(up * 0.48, 0.030, 0.036, fur, 0.09 * s, z + 0.02), _y(0.06, 0.022, 0.026, dark, 0.09 * s, z), _y(0.0, 0.028, 0.034, Color(0.08, 0.06, 0.05), 0.09 * s, z - 0.01)], 7)
		_loft(st, [[Vector3(0, up + 0.05, 0.50), Vector3(0.035, 0, 0), Vector3(0, 0.02, 0.02), Color(0.94, 0.92, 0.88)], [Vector3(0, up - 0.10, 0.58), Vector3(0.012, 0, 0), Vector3(0, 0.01, 0.01), Color(0.94, 0.92, 0.88)]], 6)
		if not deer:                                       # the beard
			_loft(st, [_y(up + 0.42, 0.018, 0.014, fur.darkened(0.1), 0, -0.74), _y(up + 0.28, 0.004, 0.004, fur.darkened(0.1), 0, -0.73)], 5)
		_made[k] = _done(st)
	var mi := MeshInstance3D.new()
	mi.mesh = _made[k]
	mi.visibility_range_end = 200.0
	mi.material_override = paint()
	return mi


static func _paint_in(st: SurfaceTool, mesh: PrimitiveMesh, c: Color, at: Transform3D) -> void:
	var arr := mesh.get_mesh_arrays()
	var cols := PackedColorArray()
	cols.resize((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	cols.fill(c)
	arr[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	st.append_from(m, 0, at)
