extends Node3D
## Everybody in 1241: Mongols, the drowned, the castle's guards, townspeople, and horses. A handful of painted meshes
## for each kind (shared by everyone of that kind), moved by hand: walking, riding, striking, falling, cheering.

const Arms := preload("res://scripts/arms.gd")
const Pierogi := preload("res://scripts/pierogi.gd")
const Look := preload("res://scripts/battle/look.gd")
const Marks := preload("res://scripts/marks.gd")
const Face := preload("res://scripts/face.gd")
const Heads := preload("res://scripts/heads.gd")
const Limbs := preload("res://scripts/limbs.gd")
const Hair := preload("res://scripts/hair.gd")
const CAMO := ["soldier", "trooper", "ally", "operator", "seal", "marine"]          # who wears camouflage
const SUITS := ["leader", "pmuk", "pmjp"]          # 2032: the President of the United States, the Prime Ministers of Britain and Japan
## What it's made of is in the colour's alpha (folk.gdshader): 1 cloth, 0.965 hair and fur, 0.90 skin, 0.85 leather, 0.75 bands and flags, 0.57 mail, 0.5 plate, 0.25 wet
const A_HAIR := 0.965
const A_CAMO := 253.3 / 255.0     # blotches of three colours (253, 254 and 252 once they are bytes)
const A_PLAID := 254.3 / 255.0
const A_KNIT := 252.3 / 255.0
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
	"townsman": {"legs": Color(0.22, 0.20, 0.19), "hem": 0.74, "hat": "cap", "arm": ""},          # a "man" of 1900 to 1989: in_year()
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
var _real: MeshInstance3D         # a real head (heads.gd), or null: the painted one
var _arm: Array[Node3D] = []
var _leg: Array[Node3D] = []
var _shin: Array[Node3D] = []
var _elbow: Array[Node3D] = []
var _foot: Array[Node3D] = []
var _bent: Array[MeshInstance3D] = []          # the arms, the forearms, the shins: the parts that bend at a joint (folk.gdshader `bend`)
var _side := 1.0                 # which leg he stands on
var _down_t := 0.0
var _wide := 0.2
var _rest := 0.0                 # how much he's only standing about
var _weight := 0.0
var low := false                 # down on one knee
var _low := 0.0
var _grip := ""                  # how he carries what he holds (limbs.gd hold())
var _grip_l := 0.0               # where the other hand goes on it
var _raise := 0.0                # the gun: carried (0) or up at the shoulder (1)
var _raise_t := 0.0
var _kick := 0.0
var _gait := 0.0
var _go := 0.0
var _longest := 0.36             # half a stride at most (less in a long skirt)
var _way := Vector2(0, -1)       # which way he's going, as he sees it
var _was := Vector3.INF
var _late := 0.0
var _still := 0.0
var _gun := Transform3D()
var _coat := false
var _shielded := false
var _snap := true                # (the first time: straight into place)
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
	_head.position = Vector3(0, 1.488, 0)
	_body.add_child(_head)
	_put(_head, m["head"], Vector3.ZERO)
	if m.has("real"):
		_real = Heads.put(_head, m["real"], _n)
		_parts.append(_real)
	var wide: float = m.get("wide", 0.205)
	_wide = wide
	_longest = m.get("stride", 0.36)
	_coat = m.get("cloth", false)
	for s in 2:
		var a := Node3D.new()
		a.position = Vector3(wide if s == 0 else -wide, 1.375, 0)
		_body.add_child(a)
		var am := _put(a, m["arm" if s == 0 else "arm_l"], Vector3.ZERO)
		am.set_instance_shader_parameter("bend_at", Vector3(0.0, 0.028, -0.115))
		_arm.append(a)
		var e := Node3D.new()                             # (made where it hangs, so its mesh goes back by as much)
		e.position = Limbs.ELBOW
		a.add_child(e)
		var fm := _put(e, m["fore" if s == 0 else "fore_l"], -Limbs.ELBOW)
		fm.set_instance_shader_parameter("bend_at", Vector3(Limbs.ELBOW.y, -0.225, -0.358))
		_elbow.append(e)
		var l := Node3D.new()
		l.position = Vector3(0.095 if s == 0 else -0.095, Limbs.HIP, 0)
		_body.add_child(l)
		_put(l, m["thigh"], Vector3.ZERO)
		_leg.append(l)
		var h := Node3D.new()
		h.position = Limbs.KNEE
		l.add_child(h)
		var sm := _put(h, m["shin"], Vector3.ZERO)
		sm.set_instance_shader_parameter("bend_at", Vector3(0.0, 0.072, -0.066))
		if not Settings.has_arg("old-bodies"):
			_bent.append_array([am, fm, sm])
		_side = 1.0 if _n % 2 == 0 else -1.0
		_shin.append(h)
		var f := Node3D.new()
		f.position = Limbs.ANKLE
		h.add_child(f)
		_put(f, m["foot"], -Limbs.ANKLE)
		_foot.append(f)
	_hand.position = Limbs.FIST - Limbs.ELBOW
	_elbow[0].add_child(_hand)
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
	mi.layers = 4                                         # (holes and scorch marks are for walls: effects.gd DECAL_CULL)
	to.add_child(mi)
	_parts.append(mi)
	return mi


func hold(id: String) -> void:
	if _held:
		_held.queue_free()
	_held = null
	_grip = Limbs.hold(id) if id != "lantern" else "lamp"
	_grip_l = Limbs.LONG.get(id, -0.34)
	if id == "":
		return
	_held = MeshInstance3D.new()
	_held.mesh = Arms.welded(id)
	_held.visibility_range_end = 160.0
	_held.layers = 4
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
	if _held:                                             # (both hands full)
		_held.visible = false
	state = "eat"


func shield(eagle: bool) -> void:
	_shielded = true
	var mi := MeshInstance3D.new()
	mi.visibility_range_end = 200.0
	if eagle:
		mi.mesh = eagle_shield()
		mi.material_override = eagle_paint()
	else:
		mi.mesh = parts("shield", 0)["round"]
	mi.position = Vector3(-0.06, -0.42, -0.17) - Limbs.ELBOW
	mi.rotation = Vector3(-0.35, 0.35, 0)
	_elbow[1].add_child(mi)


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
static var _sq := 2.0            # 2: round; more: squarer (a chest isn't a pipe)
static var _on_body := false      # what goes round the body (22 corners) is as square as the body is
static var _cloth := false       # a coat or a skirt: it goes with the legs (UV.y, and the knees from _legs())
static var _mud := Vector3.ZERO  # from how high up, down to where, how much: mud on boots and hems (the shader has it in UV.x)
static func _loft(st: SurfaceTool, rings: Array, sides := 10, cap := true, waves := 0.0) -> void:
	_next(st)
	var sq := maxf(_sq, 2.45 if _on_body and sides == 22 else 2.0)
	var p2 := 2.0 / sq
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
	# every ring's points once (they were worked out six times over: half the time a level took to load its people)
	var ca := PackedFloat32Array()
	var sa := PackedFloat32Array()
	for k in sides + 1:
		var x := cos(TAU * k / sides)
		var z := sin(TAU * k / sides)
		ca.append(x if sq <= 2.0 else signf(x) * pow(absf(x), p2))
		sa.append(z if sq <= 2.0 else signf(z) * pow(absf(z), p2))
	var fold := PackedFloat32Array()
	if waves > 0.0:                                       # a skirt or a long coat falls in folds, deeper towards the hem
		for k in sides + 1:
			var a := TAU * k / sides
			fold.append(sin(a * 8.0) + 0.5 * sin(a * 5.0 + 1.3))
	var marked := _mud.z > 0.0 or _cloth
	var last := PackedVector3Array()
	for i in all.size():
		var r: Array = all[i]
		var o: Vector3 = r[0]
		var u: Vector3 = r[1]
		var w: Vector3 = r[2]
		var now := PackedVector3Array()
		now.resize(sides + 1)
		if waves > 0.0:
			wave = waves * clampf((0.95 - o.y) / 0.7, 0.0, 1.0)
			for k in sides + 1:
				now[k] = o + (u * ca[k] + w * sa[k]) * (1.0 + wave * fold[k])
		else:
			for k in sides + 1:
				now[k] = o + u * ca[k] + w * sa[k]
		if i > 0:
			var p: Array = all[i - 1]
			if not (p[0] == o and p[1] == u):
				var c0: Color = p[3]
				var c1: Color = r[3]
				var m0 := Vector2.ZERO
				var m1 := Vector2.ZERO
				if marked:
					var y0: float = p[0].y
					m0 = Vector2(clampf((_mud.x - y0) / maxf(_mud.x - _mud.y, 0.001), 0.0, 1.0) * _mud.z, smoothstep(0.94, 0.50, y0) if _cloth else 0.0)
					m1 = Vector2(clampf((_mud.x - o.y) / maxf(_mud.x - _mud.y, 0.001), 0.0, 1.0) * _mud.z, smoothstep(0.94, 0.50, o.y) if _cloth else 0.0)
				for k in sides:
					var a := last[k]
					var d := now[k + 1]
					if marked:
						st.set_uv(m0)
					st.set_color(c0)
					st.add_vertex(a)
					st.add_vertex(last[k + 1])
					if marked:
						st.set_uv(m1)
					st.set_color(c1)
					st.add_vertex(d)
					if marked:
						st.set_uv(m0)
					st.set_color(c0)
					st.add_vertex(a)
					if marked:
						st.set_uv(m1)
					st.set_color(c1)
					st.add_vertex(d)
					st.add_vertex(now[k])
		last = now
	if cap:
		for e in 2:
			var r: Array = rings[0] if e == 0 else rings[-1]
			_next(st)
			st.set_color(r[3])
			if _cloth:
				st.set_uv(Vector2(0.0, smoothstep(0.94, 0.50, r[0].y)))
			for k in sides:
				var a0 := TAU * k / sides
				var a1 := TAU * (k + 1) / sides
				st.add_vertex(r[0])
				st.add_vertex(r[0] + r[1] * cos(a1 if e == 0 else a0) + r[2] * sin(a1 if e == 0 else a0))
				st.add_vertex(r[0] + r[1] * cos(a0 if e == 0 else a1) + r[2] * sin(a0 if e == 0 else a1))
	if _cloth or _mud.z > 0.0:
		st.set_uv(Vector2.ZERO)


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
	return absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.10 or absf(p.a - q.a) > 0.003


static func _y(y: float, rx: float, rz: float, c: Color, x := 0.0, z := 0.0) -> Array:
	return [Vector3(x, y, z), Vector3(rx, 0, 0), Vector3(0, 0, -rz), c]


## A ring higher in front than behind
static func _tip(ring: Array, by: float) -> Array:
	ring[2] += Vector3(0, by, 0)
	return ring


static func _z(z: float, rx: float, ry: float, c: Color, y := 0.0, x := 0.0) -> Array:
	return [Vector3(x, y, z), Vector3(rx, 0, 0), Vector3(0, ry, 0), c]


static func _new() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2.ZERO)
	return st


## A body as people have them (December 2026): narrower across the shoulders and ribs than the drum it's made as, the chest forward and the upper back round, and everybody a little different.
## Done to the finished thing, so that whatever is sewn or hung on it comes along.
static func _grown(st: SurfaceTool, k: String, v: int, she: bool) -> SurfaceTool:
	var a := st.commit_to_arrays()
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var stout: float = [0.0, 0.045, -0.035, 0.02, 0.06][v]
	var belly: float = [0.0, 0.012, 0.0, 0.004, 0.026][v] if not she else 0.0
	if k in CAMO or UNI.has(k) and UNI[k].get("gun", false):          # (soldiers eat less)
		stout *= 0.5
		belly = 0.0
	for i in p.size():
		var q := p[i]
		var ribs := smoothstep(1.02, 1.17, q.y) * (1.0 - smoothstep(1.41, 1.475, q.y))
		q.x *= (1.0 - 0.085 * ribs) * (1.0 + stout * smoothstep(1.47, 1.36, q.y) * smoothstep(0.55, 0.85, q.y))
		q.z *= 1.0 + stout * 0.8 * smoothstep(1.47, 1.36, q.y) * smoothstep(0.55, 0.85, q.y)
		var d := (q.y - 1.06) / 0.15
		if q.z < 0.0:
			q.z -= belly * exp(-d * d)
		var back := (q.y - 1.36) / 0.13
		var small := (q.y - 1.05) / 0.12
		q.z += 0.011 * exp(-back * back) - 0.009 * exp(-small * small)
		p[i] = q
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_NORMAL] = null
	var out := SurfaceTool.new()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	out.create_from(m, 0)
	return out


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


## What a "man" and a "woman" wear depends on the year (27 December 2026: on the platform in 2027 they stood in tunics of 1241)
static var year := 1241
static func in_year(k: String) -> String:
	if k == "man" or k == "woman":
		if year == 0 or year >= 1990:
			return "today" if k == "man" else "today_w"
		if year >= 1900 and k == "man":
			return "townsman"
	return k


static func parts(k: String, n: int, army_ := "") -> Dictionary:
	k = in_year(k)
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
	var war := k in CAMO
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
	if war:
		coat.a = A_CAMO
		legs.a = A_CAMO
	if now_ and k == "today" and v in [1, 3]:              # a checked shirt; a knitted jumper
		coat.a = A_PLAID if v == 1 else A_KNIT
	if k == "player":
		coat = [Color(0.23, 0.30, 0.46), Color(0.46, 0.18, 0.15), Color(0.26, 0.38, 0.22), Color(0.48, 0.38, 0.20), Color(0.35, 0.25, 0.4)][v]
	# ---- the body
	var t := _new()
	var belt := Color(0.22, 0.13, 0.08, A_HIDE)
	if cossack or k == "hajduk":                          # a sash of coloured silk
		belt = [Color(0.78, 0.60, 0.20), Color(0.28, 0.46, 0.30), Color(0.70, 0.12, 0.12)][v % 3]
	if now_ or war or k in SUITS:
		belt = coat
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
	if k == "hero":
		skirt = legs
	var stiff := Settings.has_arg("old-bodies")
	if hem > 0.78 and not now_ and not stiff:             # (a jacket that ends at the hips hangs straight)
		flare = minf(flare, 0.206)
	var folds := 0.0 if mongol or k in ["guard", "captain", "chief", "heavy"] or hem > 0.75 else (0.040 if hem < 0.35 else 0.022)          # (what has a trim or a mail skirt under it stays smooth)
	var real := Heads.on(k)
	var she := k in ["woman", "today_w", "hwoman", "poludnica", "witch", "babajaga"]
	var nar := 0.90 if she else 1.0                          # (a woman: narrower shoulders and waist, hips and a bust)
	out["wide"] = (0.186 if she else 0.205) if stiff else (0.163 if she else 0.181)
	out["stride"] = 0.16 if hem < 0.14 else (0.24 if hem < 0.36 else (0.31 if hem < 0.56 else 0.36))
	var body := _smooth([_y(hem, flare, flare * 0.86, skirt), _y(maxf(0.80, hem + 0.022), (0.197 if not she else 0.196) + maxf(0.0, flare - 0.225) * 0.42, 0.152 + maxf(0.0, flare - 0.225) * 0.40, skirt), _y(0.91, 0.190 if not she else 0.188, 0.143, skirt), _y(0.985, 0.170 * nar, 0.127, chest), _y(1.02, 0.169 * nar, 0.127 * nar, belt), _y(1.06, 0.169 * nar, 0.127 * nar, belt), _y(1.10, 0.176 * nar, 0.131 * nar, chest),
		_y(1.17, 0.184 * nar, 0.137 * nar, chest, 0, -0.002), _y(1.25, 0.194 * nar, (0.141 if not she else 0.150), chest, 0, -0.003 if not she else -0.012), _y(1.32, 0.196 * nar, 0.134 if not she else 0.137, chest, 0, 0.0 if not she else -0.006), _y(1.375, 0.187 * nar, 0.116, chest, 0, 0.004), _y(1.415, 0.160 * nar, 0.097, chest, 0, 0.007), _y(1.445, 0.118 * nar, 0.080, chest, 0, 0.009), _y(1.468, 0.083, 0.070, chest, 0, 0.007), _y(1.492, 0.062, 0.062, skin, 0, 0.004)], 3, [[1.13, 0.06, 0.012], [0.96, 0.04, 0.008]])
	_front_of = body
	_front_folds = folds
	_on_body = true
	_sq = 2.45 if not she else 2.2
	if hem < 0.7:
		_mud = Vector3(hem + 0.22, hem, 0.45)
	_cloth = hem < 0.76
	out["cloth"] = _cloth
	_loft(t, body, 28, true, folds)
	_mud = Vector3.ZERO
	_sq = 2.0
	if not k in ["heavy", "chief", "captain", "guard"]:   # the round of the shoulder, so that the arms grow out of him
		for s: float in [-1.0, 1.0]:
			_ball(t, Vector3(0.158 * s * nar, 1.366, 0.004), Vector3(0.082, 0.056, 0.068) if stiff else (Vector3(0.074, 0.050, 0.060) if not she else Vector3(0.058, 0.034, 0.050)), chest, 14)
	if hem > 0.55:                                        # the seat of the trousers, so there's no daylight between the legs
		_sq = 2.3
		_loft(t, _smooth([_y(0.735, 0.030, 0.060, legs), _y(0.765, 0.095, 0.088, legs), _y(0.81, 0.158, 0.112, legs), _y(0.93, 0.172, 0.128, legs)], 2), 20)
		_sq = 2.0
	_dress(t, k, v, coat, chest, legs, hem, she)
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
		vc.a = 1.0
		_sq = 2.6
		_loft(t, _smooth([_y(0.985, 0.178, 0.138, vc.darkened(0.2)), _y(0.995, 0.188, 0.150, vc), _y(1.08, 0.194, 0.156, vc), _y(1.30, 0.206, 0.153, vc), _y(1.365, 0.184, 0.134, vc), _y(1.378, 0.172, 0.118, vc.darkened(0.2))], 2), 28, false)
		for q in 5:                                      # rows of webbing
			var wy := 1.075 + 0.055 * q
			_loft(t, [_y(wy, 0.1965 + 0.0022 * q, 0.1575 - 0.0004 * q, vc.darkened(0.16)), _y(wy + 0.022, 0.1970 + 0.0022 * q, 0.1575 - 0.0004 * q, vc.darkened(0.16))], 28, false)
		_sq = 2.0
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
		_loft(t, _smooth([_y(1.445, 0.100, 0.082, coat, 0, 0.007), _y(1.478, 0.078, 0.073, coat, 0, 0.006), _y(1.490, 0.0745, 0.0715, coat, 0, 0.007)], 2), 20, false)
		_loft(t, [_y(1.478, 0.0750, 0.0710, Color(0.94, 0.94, 0.92), 0, 0.006), _y(1.503, 0.0715, 0.0695, Color(0.94, 0.94, 0.92), 0, 0.007)], 20, false)
		_buttons(t, 0.50, 1.40, 14, Color(0.10, 0.10, 0.11), 0.0, 0.006)
	if k == "smith":
		_loft(t, [_y(0.50, 0.17, 0.03, Color(0.24, 0.15, 0.09), 0, -0.185), _y(1.28, 0.12, 0.03, Color(0.27, 0.17, 0.10), 0, -0.13)], 8)
	if dead:                                              # weed from the river
		for i in 6:
			var a := 1.05 * i + v
			_loft(t, [[Vector3(cos(a) * 0.19, 1.38, sin(a) * 0.12), Vector3(0.018, 0, 0), Vector3(0, 0, 0.012), Color(0.16, 0.24, 0.10, 0.25)], [Vector3(cos(a) * 0.24, 0.85 - 0.06 * float(i % 3), sin(a) * 0.19), Vector3(0.012, 0, 0), Vector3(0, 0, 0.010), Color(0.13, 0.20, 0.09, 0.25)]], 4)
	if UNI.has(k):
		_uni_body(t, k, coat)
	_cloth = false
	_on_body = false
	out["torso"] = _done(t) if stiff else _done(_grown(t, k, v, she))
	# ---- the head: chin, cheeks, brow; nose, eyes, ears, hair
	var h := _new()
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
		if real:
			var cover: bool = (UNI.has(k) and UNI[k]["hat"] != "") or mongol or k in ["cossack", "musketeer", "ataman", "hajduk", "bowman", "guard", "woman", "soldier", "trooper", "ally"] or (k in ["man", "player"] and v % 2 == 1) or (k == "today" and v % 3 == 0)
			var full: bool = k in ["captain", "smith", "monk", "leader"] or (k in ["man", "bowman", "player"] and v % 2 == 0) or (UNI.has(k) and UNI[k].get("beard", false))
			out["real"] = {"who": Heads.pick(k, v, she, skin if k != "soldier" else SKIN), "skin": skin if k != "soldier" else SKIN, "hair": Color(0.55, 0.53, 0.50) if k == "captain" else (Color(0.10, 0.08, 0.07) if UNI.has(k) and UNI[k].get("beard", false) and not UNI[k].get("grey", false) else hair), "bald": k in Heads.BARE or cossack, "hat": 0.225 if k == "pope" else (0.178 if cover else 9.0),
				"beard": 1.0 if full else float(how["stubble"]) * 0.7, "tash": UNI.has(k) and UNI[k].get("tash", false), "mask": 0.132 if k == "soldier" else -9.0}
		else:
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
	elif real:
		if k == "today" and v % 3 == 0:                  # a woolly hat
			var c := coat.lightened(0.25)
			_loft(h, _smooth([_y(0.17, 0.096, 0.108, c), _y(0.25, 0.092, 0.103, c), _y(0.30, 0.054, 0.062, c), _y(0.317, 0.012, 0.012, c)], 2), 24)
	elif k in ["today_w", "poludnica", "witch"]:           # long hair, or put up
		Hair.grow(h, "bun" if k == "today_w" and v in [1, 4] else "long", hair, 0.013, v, k == "witch")
	elif not (k in ["woman", "guard", "soldier"]) and not cossack:
		var hat: bool = (UNI.has(k) and UNI[k]["hat"] != "") or war or k in ["hajduk", "bowman"] or (k in ["man", "player"] and v % 2 == 1) or (k == "today" and v % 3 == 0)
		var how: String = {"hero": "short", "leader": "short", "pmuk": "back", "pmjp": "thin", "monk": "thin", "captain": "back", "pope": "thin"}.get(k, ["short", "short", "back", "short", "thin"][v])
		Hair.grow(h, how, hair, 0.0065 if hat else (0.0125 if v != 1 or k in SUITS else 0.0055), v if k != "hero" else 0, hat)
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
	out["head"] = _done(h) if h.commit_to_arrays()[Mesh.ARRAY_VERTEX] != null else ArrayMesh.new()          # (bareheaded, with a real head: nothing to add)
	# ---- an arm, a little bent; a thigh; a shin and its boot
	var sl: Color = {"guard": MAIL, "captain": MAIL, "heavy": coat, "chief": coat}.get(k, coat)
	var cuff := sl.darkened(0.12)
	if k == "smith":
		sl = Color(0.62, 0.56, 0.46)
		cuff = skin
	var glove: Color = Color(0.09, 0.09, 0.09, A_HIDE) if war or k in ["zomo", "colonel"] else skin
	for side: float in [1.0, -1.0]:                       # (the right one, and the left)
		var ar := _new()
		var fo := _new()                                      # (the forearm: an own mesh, made where it hangs, a little bent)
		if stiff:
			_loft(ar, _smooth([_y(0.044, 0.016, 0.022, sl, -0.026 * side), _y(0.030, 0.041, 0.046, sl, -0.016 * side), _y(-0.006, 0.058, 0.063, sl, -0.005 * side), _y(-0.05, 0.062, 0.066, sl), _y(-0.10, 0.060, 0.064, sl), _y(-0.19, 0.054, 0.058, sl), _y(-0.26, 0.050, 0.054, sl, 0, -0.002), _y(-0.305, 0.046, 0.050, sl, 0, -0.005), _y(-0.336, 0.031, 0.034, sl, 0, -0.006), _y(-0.348, 0.008, 0.009, sl, 0, -0.006)], 4, [[-0.245, 0.055, 0.045], [-0.09, 0.05, 0.012]]), 16)
			_loft(fo, _smooth([_y(-0.250, 0.008, 0.009, sl, 0, -0.004), _y(-0.263, 0.030, 0.033, sl, 0, -0.005), _y(-0.295, 0.0465, 0.050, sl, 0, -0.007), _y(-0.335, 0.049, 0.052, sl, 0, -0.018), _y(-0.44, 0.043, 0.045, cuff, 0, -0.063), _y(-0.50, 0.038 if k != "monk" else 0.075, 0.040, cuff, 0, -0.092)], 5, [[-0.335, 0.05, 0.040], [-0.45, 0.04, 0.026]]), 16)
		else:                                                # the upper arm grows out of the shoulder; the sleeve goes over the elbow in one piece
			var slim := 0.90 if she else 1.0
			_loft(ar, _smooth([_y(0.056 if not she else 0.030, 0.012, 0.018, sl, -0.050 * side), _y(0.047 if not she else 0.024, 0.040 if not she else 0.030, 0.046 if not she else 0.036, sl, (-0.036 if not she else -0.040) * side), _y(0.018 if not she else 0.004, 0.0575 * slim, 0.062 * slim, sl, -0.013 * side), _y(-0.030, 0.0620 * slim, 0.0665 * slim, sl, -0.001 * side), _y(-0.085, 0.0600 * slim, 0.0650 * slim, sl, 0.001 * side), _y(-0.150, 0.0545 * slim, 0.0600 * slim, sl, 0, -0.001), _y(-0.172, 0.0525 * slim, 0.0580 * slim, sl, 0, -0.001), _y(-0.200, 0.040, 0.045, sl, 0, -0.001), _y(-0.225, 0.008, 0.009, sl, 0, -0.003)], 4, [[-0.09, 0.05, 0.012]]), 18)
			_loft(fo, _smooth([_y(-0.158, 0.0541 * slim, 0.0596 * slim, sl, 0, -0.001), _y(-0.190, 0.0515 * lerpf(1.0, slim, 0.6), 0.0565 * lerpf(1.0, slim, 0.6), sl, 0, -0.001), _y(-0.235, 0.0495, 0.0540, sl, 0, -0.003), _y(-0.290, 0.0470, 0.0510, sl, 0, -0.005), _y(-0.330, 0.0480, 0.0515, sl, 0, -0.016), _y(-0.385, 0.0465, 0.0490, sl, 0, -0.038), _y(-0.44, 0.0420, 0.0445, cuff, 0, -0.063), _y(-0.50, 0.0375 if k != "monk" else 0.075, 0.0395, cuff, 0, -0.092)], 5, [[-0.310, 0.06, 0.045], [-0.45, 0.04, 0.026]]), 18, false)
		Face.hand(fo, side, glove)
		_loft(fo, [_y(-0.445, 0.048, 0.050, cuff.darkened(0.1), 0, -0.064), _y(-0.480, 0.045, 0.047, cuff.darkened(0.1), 0, -0.080)], 14, false)          # the edge of the sleeve
		if k in ["today", "wehr", "soviet", "legion", "freikorps", "bolshevik", "partisan", "insurgent", "townsman", "upa", "kruk", "leader", "pmuk", "pmjp"]:          # a button on the cuff
			for q in 2:
				_ball(fo, Vector3(0.046 * side, -0.455 - 0.020 * q, -0.060 - 0.010 * q), Vector3(0.005, 0.006, 0.006), Color(0.10, 0.09, 0.08), 6)
		if k == "hero":                                      # sleeves rolled over the elbow, bare forearms, and red boxing gloves with white cuffs
			_loft(ar, [_y(-0.225, 0.060, 0.064, sl.darkened(0.06)), _y(-0.285, 0.058, 0.062, sl.darkened(0.06), 0, -0.004)], 14, false)
			_loft(fo, [_y(-0.32, 0.050, 0.054, skin, 0, -0.012), _y(-0.46, 0.046, 0.048, skin, 0, -0.068)], 10, false)
			_loft(fo, [_y(-0.455, 0.056, 0.060, Marks.WHITE, 0, -0.066), _y(-0.515, 0.062, 0.066, Marks.WHITE, 0, -0.096)], 12)
			Face.ball(fo, Vector3(0, -0.590, -0.132), Vector3(0.086, 0.098, 0.096), GLOVE, 20, 14)
			for s: float in [-1.0, 1.0]:
				if s * side < 0.0:
					Face.ball(fo, Vector3(0.066 * s, -0.565, -0.165), Vector3(0.034, 0.056, 0.038), GLOVE, 14, 10)
		if war:                                               # an elbow pad
			_ball(fo, Vector3(0, -0.30, 0.040), Vector3(0.036, 0.050, 0.022), Color(0.08, 0.08, 0.08), 7)
		if k in ["heavy", "chief"]:
			for i in 3:
				_loft(ar, [_y(-0.02 - i * 0.075, 0.098 - i * 0.006, 0.100 - i * 0.006, IRON.darkened(0.2)), _y(0.05 - i * 0.075, 0.080 - i * 0.006, 0.084 - i * 0.006, IRON)], 10, false)
		if mark != "" and k != "hero":                         # who he belongs to (marks.gd)
			Marks.band(ar, mark, 1.0 if k not in ["heavy", "chief"] else 1.38)
		if k in CAMO:                                         # a pocket on the sleeve, under the band
			_loft(ar, [_y(-0.075, 0.012, 0.030, sl.darkened(0.10), 0.062 * side, 0), _y(-0.090, 0.013, 0.032, sl.darkened(0.10), 0.062 * side, 0)], 6)
		out["arm" if side > 0.0 else "arm_l"] = _done(ar)
		out["fore" if side > 0.0 else "fore_l"] = _done(fo)
	var th := _new()
	var sl_ := 0.70 if hem < 0.66 and not dead else 1.0          # (what a coat hides is thinner, so that it doesn't come through when he runs)
	var sm := sl_ if hem < 0.56 else 1.0
	if stiff:
		_loft(th, _smooth([_y(0.02, 0.080 * sl_, 0.092 * sl_, legs), _y(-0.10, 0.086 * sl_, 0.094 * sl_, legs), _y(-0.20, 0.081 * sl_, 0.088 * sl_, legs), _y(-0.34, 0.066 * lerpf(1.0, sm, 0.6), 0.071 * lerpf(1.0, sm, 0.6), legs, 0, -0.002), _y(-0.43, 0.058, 0.062, legs, 0, -0.003), _y(-0.468, 0.040, 0.043, legs, 0, -0.002), _y(-0.482, 0.010, 0.011, legs)], 5, [[-0.39, 0.06, 0.034], [-0.05, 0.05, 0.016]]), 18)
	else:
		_loft(th, _smooth([_y(0.02, 0.080 * sl_, 0.092 * sl_, legs), _y(-0.10, 0.086 * sl_, 0.094 * sl_, legs), _y(-0.20, 0.081 * sl_, 0.088 * sl_, legs), _y(-0.305, 0.070 * lerpf(1.0, sm, 0.6), 0.0755 * lerpf(1.0, sm, 0.6), legs, 0, -0.002), _y(-0.325, 0.066 * lerpf(1.0, sm, 0.6), 0.071 * lerpf(1.0, sm, 0.6), legs, 0, -0.002), _y(-0.360, 0.046, 0.050, legs, 0, -0.002), _y(-0.385, 0.010, 0.011, legs)], 4, [[-0.05, 0.05, 0.016]]), 18)
	if war:                                  # a pocket on the side, a pad on the knee
		for s: float in [-1.0, 1.0]:
			_loft(th, [_y(-0.13, 0.020, 0.040, legs.darkened(0.14), 0.082 * s, 0.0), _y(-0.27, 0.020, 0.038, legs.darkened(0.14), 0.074 * s, 0.0)], 6)
		_ball(th, Vector3(0, -0.42, -0.052), Vector3(0.044, 0.058, 0.026), Color(0.08, 0.08, 0.08), 8)
	out["thigh"] = _done(th)
	var sh := _new()
	var knee := lerpf(1.0, sm, 0.6)                      # (the shin begins above the knee, over the thigh)
	var bt: Color = legs if dead or war or now_ or k in SUITS or k == "hero" else (MAIL.darkened(0.2) if k in ["guard", "captain"] else BOOT)          # (today trousers go over the boots)
	var shoe: Color = skin if dead else (Color(0.07, 0.065, 0.06, A_HIDE) if (war and not k in ["seal", "marine"]) or k in SUITS or k in ["hero", "zomo", "colonel"] else (Color(0.30, 0.23, 0.15, A_HIDE) if war else ([Color(0.10, 0.09, 0.09, A_HIDE), Color(0.34, 0.22, 0.13, A_HIDE), Color(0.80, 0.79, 0.76, A_HIDE), Color(0.13, 0.14, 0.17, A_HIDE), Color(0.24, 0.15, 0.10, A_HIDE)][v] if now_ else BOOT)))
	var over := bt == legs                    # (trousers over the boot, or tucked into it)
	_mud = Vector3(-0.14, -0.475, 0.62)
	_loft(sh, _smooth((([_y(0.046, 0.012, 0.013, legs), _y(0.034, 0.040, 0.043, legs)] if stiff else [_y(0.128, 0.0706 * knee, 0.0761 * knee, legs, 0, -0.002), _y(0.090, 0.0672 * knee, 0.0725 * knee, legs, 0, -0.002), _y(0.045, 0.0620 * lerpf(1.0, knee, 0.5), 0.0670 * lerpf(1.0, knee, 0.5), legs, 0, -0.003)]) as Array) + [_y(0.0, 0.058, 0.062, legs, 0, 0.001), _y(-0.06, 0.060, 0.066, bt, 0, 0.010), _y(-0.16, 0.060, 0.068, bt, 0, 0.015), _y(-0.28, 0.050, 0.056, bt, 0, 0.009), _y(-0.36, 0.044 if not over else 0.051, 0.050 if not over else 0.057, bt, 0, 0.004), _y(-0.405, 0.045 if not over else 0.054, 0.052 if not over else 0.060, bt, 0, 0.0), _y(-0.425, 0.038, 0.044, shoe, 0, -0.002)], 4, [[-0.05, 0.05, 0.022], [-0.365, 0.05, 0.050 if over else 0.030]]), 18, stiff)
	if war:                                  # boots laced over the ankle, the trousers tucked in and hanging over them a little
		_loft(sh, _smooth([_y(-0.275, 0.056, 0.063, legs, 0, 0.008), _y(-0.300, 0.064, 0.071, legs, 0, 0.007), _y(-0.320, 0.056, 0.063, legs, 0, 0.006)], 2), 16, false)
		_loft(sh, _smooth([_y(-0.300, 0.054, 0.060, shoe, 0, 0.007), _y(-0.36, 0.0500, 0.0560, shoe, 0, 0.004), _y(-0.425, 0.0480, 0.0580, shoe, 0, 0.0)], 2), 16, false)
	var ft := _new()                                      # the foot has its own joint (limbs.gd ANKLE), and a sole you can see
	var toe := 0.012 if mongol else 0.0
	_loft(ft, _smooth([_y(-0.372, 0.030, 0.036, shoe, 0, 0.002), _y(-0.392, 0.045, 0.053, shoe, 0, 0.001), _y(-0.425, 0.046, 0.056, shoe, 0, -0.001), _y(-0.452, 0.043, 0.058, shoe, 0, 0.002)], 2), 16)
	_loft(ft, _smooth([_z(0.066, 0.022, 0.018, shoe, -0.446), _z(0.058, 0.034, 0.030, shoe, -0.440), _z(0.015, 0.042, 0.043, shoe, -0.430), _z(-0.035, 0.044, 0.043, shoe, -0.431), _z(-0.085, 0.048, 0.034, shoe, -0.440), _z(-0.135, 0.051, 0.027, shoe, -0.446), _z(-0.175, 0.046, 0.024, shoe, -0.448 + toe * 0.5), _z(-0.200, 0.033, 0.019, shoe, -0.450 + toe), _z(-0.212, 0.014, 0.010, shoe, -0.452 + toe * 2.0)], 3), 14)
	if not dead:
		var under := shoe.darkened(0.50)
		_loft(ft, _smooth([_z(0.070, 0.024, 0.0075, under, -0.4670), _z(0.050, 0.040, 0.0075, under, -0.4670), _z(-0.03, 0.043, 0.0070, under, -0.4675), _z(-0.12, 0.055, 0.0065, under, -0.4680), _z(-0.175, 0.049, 0.0065, under, -0.4680 + toe * 0.4), _z(-0.216, 0.018, 0.0060, under, -0.4675 + toe)], 3), 12)
		_loft(ft, [_z(0.071, 0.030, 0.006, under, -0.4755), _z(0.058, 0.040, 0.006, under, -0.4755), _z(0.012, 0.041, 0.006, under, -0.4755)], 10)          # the heel
	if war or now_ or k in SUITS:            # laces
		for q in 4:
			_loft(ft, [[Vector3(-0.020, -0.392 - q * 0.011, -0.055 - q * 0.013), Vector3(0, 0.0028, 0), Vector3(0, 0, 0.0028), Color(0.03, 0.03, 0.03)], [Vector3(0.020, -0.392 - q * 0.011, -0.055 - q * 0.013), Vector3(0, 0.0028, 0), Vector3(0, 0, 0.0028), Color(0.03, 0.03, 0.03)]], 5)
	_mud = Vector3.ZERO
	out["foot"] = _done(ft)
	if UNI.has(k) and UNI[k].has("gaiter"):               # gaiters to the knee, buttoned up the side
		var ga: Color = UNI[k]["gaiter"]
		_loft(sh, [_y(0.020, 0.0690, 0.0745, ga, 0, 0.001), _y(-0.06, 0.0665, 0.0730, ga, 0, 0.009), _y(-0.18, 0.0660, 0.0745, ga, 0, 0.014), _y(-0.28, 0.0570, 0.0635, ga, 0, 0.009), _y(-0.36, 0.0530, 0.0590, ga, 0, 0.004), _y(-0.415, 0.052, 0.066, ga, 0, -0.012)], 10, false)
		for s: float in [-1.0, 1.0]:
			for i in 5:
				_ball(sh, Vector3((0.064 - 0.003 * i) * s, -0.04 - 0.075 * i, 0.008), Vector3(0.006, 0.006, 0.006), Color(0.80, 0.62, 0.24, 0.5), 5)
	out["shin"] = _done(sh)
	return out


# ------------------------------------------------------------------ what makes clothes clothes: a front, a collar, pockets, buttons, laces (December 2026)
static var _front_of: Array = []          # the body that's being dressed

static var _front_folds := 0.0

## Where the cloth is in front, at so far to the side and so high
static func _front(x: float, y: float) -> float:
	for i in _front_of.size() - 1:
		if y <= _front_of[i + 1][0].y or i == _front_of.size() - 2:
			var a: Array = _front_of[i]
			var b: Array = _front_of[i + 1]
			var k := clampf((y - a[0].y) / maxf(b[0].y - a[0].y, 0.0001), 0.0, 1.0)
			var u := clampf(x / lerpf(a[1].x, b[1].x, k), -1.0, 1.0)
			var rz := lerpf(-a[2].z, -b[2].z, k)
			var out_ := pow(maxf(0.0, 1.0 - pow(absf(u), 2.45)), 1.0 / 2.45)
			if _front_folds > 0.0:
				var at := acos(clampf(signf(u) * pow(absf(u), 1.225), -1.0, 1.0))
				out_ *= 1.0 + _front_folds * clampf((0.95 - y) / 0.7, 0.0, 1.0) * (sin(at * 8.0) + 0.5 * sin(at * 5.0 + 1.3))
			return lerpf(a[0].z, b[0].z, k) - rz * out_
	return -0.14


## Something sewn on the front, going round with it: from y0 up to y1, this far to the side, half as wide as that, this thick. foot: how much of its width is left at the bottom
static func _sewn(t: SurfaceTool, x: float, y0: float, y1: float, half: float, thick: float, c: Color, slant := 0.0, foot := 1.0) -> void:
	var across := clampi(int(half / 0.011) + 2, 2, 14)
	var tall := clampi(int((y1 - y0) / 0.035) + 2, 2, 24)
	var edge := minf(0.0035, half * 0.45)
	_next(t)
	var rows: Array = []
	for j in tall + 1:
		var y := lerpf(y0, y1, float(j) / tall)
		var w := half * lerpf(foot, 1.0, float(j) / tall)
		var o := x + slant * (float(j) / tall - 0.5)
		var row := PackedVector3Array()
		row.append(Vector3(o - w, y, _front(o - w, y) + 0.001))
		for i in across + 1:
			var px := o + lerpf(-w + minf(edge, w * 0.5), w - minf(edge, w * 0.5), float(i) / across)
			row.append(Vector3(px, y, _front(px, y) - thick))
		row.append(Vector3(o + w, y, _front(o + w, y) + 0.001))
		rows.append(row)
	var low: PackedVector3Array = rows[0].duplicate()
	var top: PackedVector3Array = rows[-1].duplicate()
	for i in low.size():
		low[i] = Vector3(low[i].x, low[i].y - edge * 0.5, _front(low[i].x, low[i].y) + 0.001)
		top[i] = Vector3(top[i].x, top[i].y + edge * 0.5, _front(top[i].x, top[i].y) + 0.001)
	rows.insert(0, low)
	rows.append(top)
	t.set_color(c)
	for j in rows.size() - 1:
		for i in rows[0].size() - 1:
			for q: Vector3 in [rows[j][i], rows[j + 1][i], rows[j + 1][i + 1], rows[j][i], rows[j + 1][i + 1], rows[j][i + 1]]:
				if _cloth or _mud.z > 0.0:
					t.set_uv(Vector2(clampf((_mud.x - q.y) / maxf(_mud.x - _mud.y, 0.001), 0.0, 1.0) * _mud.z, smoothstep(0.94, 0.50, q.y) if _cloth else 0.0))
				t.add_vertex(q)
	t.set_uv(Vector2.ZERO)


static func _pocket(t: SurfaceTool, x: float, y: float, half: float, tall: float, c: Color, flap := true) -> void:
	_sewn(t, x, y - tall, y, half, 0.0055, c.darkened(0.06))
	if flap:
		_sewn(t, x, y - tall * 0.30, y + 0.004, half + 0.003, 0.0085, c.darkened(0.12))
		_ball(t, Vector3(x, y - tall * 0.24, _front(x, y - tall * 0.24) - 0.0095), Vector3(0.0055, 0.0055, 0.003), c.darkened(0.45), 6)


static func _buttons(t: SurfaceTool, from: float, to: float, many: int, c: Color, x := 0.0, r := 0.0065) -> void:
	for i in many:
		var y := lerpf(from, to, float(i) / maxf(1.0, many - 1.0))
		_ball(t, Vector3(x, y, _front(x, y) - 0.0055), Vector3(r, r, 0.0030), c, 7)


## A collar that stands up behind and lies down in front
static func _collar(t: SurfaceTool, c: Color, big := 1.0) -> void:
	_loft(t, _smooth([_y(1.445, 0.098, 0.082, c, 0, 0.007), _y(1.478, 0.078, 0.073, c, 0, 0.006), _y(1.502, 0.0735, 0.071, c, 0, 0.007)], 2), 20, false)
	_loft(t, _smooth([_y(1.505, 0.0740, 0.0715, c, 0, 0.007), _y(1.490, 0.084 * big, 0.079 * big, c, 0, 0.008), _y(1.462, 0.107 * big, 0.090 * big, c.darkened(0.05), 0, 0.012)], 2), 20, false)
	for s: float in [-1.0, 1.0]:                           # its two points
		_loft(t, [[Vector3(0.012 * s, 1.476, -0.070), Vector3(0.012, 0.006 * s, 0), Vector3(0, 0, -0.005), c], [Vector3(0.036 * s, 1.456, -0.082), Vector3(0.022, 0.012 * s, 0), Vector3(0, 0, -0.005), c], [Vector3(0.050 * s, 1.420 - 0.010 * big, -0.100), Vector3(0.006, 0.003, 0), Vector3(0, 0, -0.004), c.darkened(0.05)]], 6)


static func _dress(t: SurfaceTool, k: String, v: int, coat: Color, chest: Color, legs: Color, hem: float, she: bool) -> void:
	var dark := coat.darkened(0.30)
	var bone := Color(0.80, 0.76, 0.66)
	if k == "today":
		match v:
			0, 4:                                         # a jacket: a zip, a collar, slanting pockets, something warm under it
				var under := Color(0.72, 0.70, 0.66) if v == 0 else Color(0.34, 0.12, 0.13)
				_sewn(t, 0.0, 1.29, 1.445, 0.052, 0.0025, under, 0.0, 0.08)
				_sewn(t, 0.0, hem + 0.01, 1.33, 0.012, 0.004, dark)
				_sewn(t, 0.0, hem + 0.01, 1.33, 0.0035, 0.006, Color(0.55, 0.55, 0.56, 0.5))
				_collar(t, coat.darkened(0.10), 1.12)
				for s: float in [-1.0, 1.0]:
					_sewn(t, 0.115 * s, 0.93, 1.02, 0.006, 0.005, dark, -0.030 * s)
				_sq = 2.45
				_loft(t, [_y(hem - 0.004, 0.1935, 0.1555, dark), _y(hem + 0.035, 0.1955, 0.1545, dark)], 28, false)
				_sq = 2.0
			1:                                            # a checked shirt, buttoned, two pockets
				_sewn(t, 0.0, hem + 0.01, 1.44, 0.016, 0.0035, coat.darkened(0.08))
				_buttons(t, 0.90, 1.42, 7, bone)
				_pocket(t, 0.082, 1.325, 0.040, 0.095, coat)
				_pocket(t, -0.082, 1.325, 0.040, 0.095, coat)
				_collar(t, coat.darkened(0.05))
			2:                                            # a hooded top
				_sewn(t, 0.0, 0.90, 1.05, 0.098, 0.009, coat.darkened(0.07))
				_loft(t, _smooth([_y(1.420, 0.125, 0.098, coat.darkened(0.06), 0, 0.022), _y(1.462, 0.112, 0.104, coat, 0, 0.026), _y(1.500, 0.092, 0.092, coat.darkened(0.08), 0, 0.024)], 3), 22, false)
				_loft(t, _smooth([[Vector3(-0.085, 1.455, 0.075), Vector3(0, 0.030, 0), Vector3(0, 0, 0.026), coat], [Vector3(0, 1.415, 0.128), Vector3(0, 0.052, 0), Vector3(0, 0, 0.034), coat.darkened(0.06)], [Vector3(0.085, 1.455, 0.075), Vector3(0, 0.030, 0), Vector3(0, 0, 0.026), coat]], 4), 12)
				for s: float in [-1.0, 1.0]:
					_sewn(t, 0.030 * s, 1.27, 1.43, 0.0035, 0.004, Color(0.86, 0.85, 0.80))
			3:                                            # a jumper with a shirt collar over it
				_collar(t, Color(0.86, 0.87, 0.90))
				_loft(t, _smooth([_y(1.440, 0.118, 0.086, coat.darkened(0.08), 0, 0.008), _y(1.456, 0.106, 0.084, coat, 0, 0.007)], 2), 22, false)
	elif k == "today_w":
		if v % 2 == 0:                                     # a coat to the knee, big buttons, a scarf
			_sewn(t, 0.022, hem + 0.02, 1.38, 0.0025, 0.004, dark)
			_buttons(t, 0.86, 1.32, 5, dark.darkened(0.3), 0.045, 0.012)
			for s: float in [-1.0, 1.0]:
				_pocket(t, 0.105 * s, 0.90, 0.042, 0.10, coat)
		else:
			_sewn(t, 0.0, 0.62, 1.42, 0.0035, 0.004, Color(0.55, 0.55, 0.56, 0.5))
			for s: float in [-1.0, 1.0]:
				_sewn(t, 0.110 * s, 0.88, 0.97, 0.005, 0.005, dark, -0.030 * s)
		var scarf: Color = [Color(0.72, 0.16, 0.16), Color(0.86, 0.80, 0.66), Color(0.22, 0.38, 0.46), Color(0.80, 0.55, 0.18), Color(0.50, 0.28, 0.46)][v]
		scarf.a = A_KNIT
		_loft(t, _smooth([_y(1.432, 0.112, 0.094, scarf.darkened(0.10), 0, 0.004), _y(1.455, 0.106, 0.100, scarf, 0, 0.0), _y(1.486, 0.090, 0.090, scarf, 0, 0.0), _y(1.505, 0.070, 0.070, scarf.darkened(0.15), 0, 0.003)], 3), 22)
		_sewn(t, 0.030, 1.20, 1.44, 0.030, 0.014, scarf.darkened(0.05), -0.02)
	elif k in CAMO:
		_collar(t, coat.darkened(0.08))
	elif k in ["man", "player", "smith", "bowman", "woman"]:          # laced at the neck, a buckle on the belt; an apron
		_loft(t, _smooth([_y(1.442, 0.114, 0.082, coat.darkened(0.22), 0, 0.009), _y(1.462, 0.092, 0.076, coat.darkened(0.22), 0, 0.008), _y(1.474, 0.080, 0.072, coat.darkened(0.30), 0, 0.007)], 2), 20, false)
		if k != "woman":
			_sewn(t, 0.0, 1.30, 1.445, 0.010, 0.003, Color(0.70, 0.64, 0.52))
			for i in 4:
				var y := 1.32 + 0.030 * i
				_sewn(t, 0.0, y, y + 0.006, 0.020, 0.006, Color(0.24, 0.16, 0.10, A_HIDE))
			_sewn(t, 0.0, 1.022, 1.058, 0.022, 0.009, Color(0.62, 0.50, 0.26, 0.5))
			_sewn(t, 0.0, 1.030, 1.050, 0.013, 0.011, Color(0.20, 0.12, 0.07, A_HIDE))
			# a flat leather pouch on the hip, its flap buttoned
			_loft(t, _smooth([_y(0.925, 0.018, 0.040, Color(0.30, 0.19, 0.11, A_HIDE), 0.178, -0.020), _y(0.940, 0.024, 0.048, Color(0.33, 0.21, 0.12, A_HIDE), 0.180, -0.020), _y(1.010, 0.022, 0.046, Color(0.33, 0.21, 0.12, A_HIDE), 0.178, -0.020), _y(1.030, 0.014, 0.042, Color(0.26, 0.16, 0.10, A_HIDE), 0.172, -0.020)], 2), 12)
			_loft(t, [_y(0.965, 0.005, 0.044, Color(0.24, 0.15, 0.09, A_HIDE), 0.203, -0.020), _y(1.020, 0.007, 0.046, Color(0.24, 0.15, 0.09, A_HIDE), 0.198, -0.020)], 10)
		elif v % 2 == 0:
			var ap := Color(0.84, 0.81, 0.73)
			var was := _mud
			_mud = Vector3(0.6, 0.3, 0.3)
			_sewn(t, 0.0, 0.26, 1.03, 0.110, 0.024, ap)
			_mud = was
	elif UNI.has(k) and k in ["wehr", "soviet", "legion", "freikorps", "bolshevik", "upa", "kruk", "guardsman", "gunman", "kingpin", "zomo", "colonel"]:          # a field tunic: four pockets with flaps
		for s: float in [-1.0, 1.0]:
			_pocket(t, 0.092 * s, 1.335, 0.042, 0.095, coat)
			if hem < 0.80:
				_pocket(t, 0.112 * s, 0.945, 0.050, 0.115, coat)
		_sewn(t, 0.016, hem + 0.02, 1.43, 0.0022, 0.0035, dark)
		if not k in ["bolshevik", "soviet", "wehr", "freikorps", "legion"]:
			_collar(t, coat.darkened(0.10))
	elif k in ["insurgent", "townsman", "partisan", "striker", "brewer"]:          # a working man's jacket over a shirt with no collar
		_sewn(t, 0.0, 1.27, 1.445, 0.052, 0.0025, Color(0.78, 0.75, 0.68), 0.0, 0.08)
		_sewn(t, 0.014, hem + 0.02, 1.28, 0.0022, 0.0035, dark)
		_buttons(t, 1.10, 1.26, 3, Color(0.14, 0.11, 0.09), 0.0, 0.0085)
		_collar(t, coat.darkened(0.12), 1.15)
		for s: float in [-1.0, 1.0]:
			_pocket(t, 0.108 * s, 0.945, 0.048, 0.100, coat, k != "brewer")
	elif k == "bodyguard":
		_sewn(t, 0.0, 1.16, 1.445, 0.055, 0.0025, Color(0.90, 0.90, 0.88), 0.0, 0.08)
		_sewn(t, 0.0, 1.14, 1.43, 0.013, 0.008, Color(0.05, 0.05, 0.06))
		_collar(t, coat.lightened(0.05), 1.2)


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
					_feather(st, Transform3D(turn, root), (float(layer[1]) + float(layer[2]) * k) * 1.15, float(layer[3]), Color(0.97, 0.96, 0.93).darkened(0.05 * float(i % 3)), Vector3.RIGHT, Vector3.UP)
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
	c.a = A_HAIR
	dk.a = A_HAIR
	var tack := Color(0.20, 0.11, 0.06, A_HIDE)
	var b := _new()                                       # small and stocky, as the steppe horses are; the chest and the haunches round
	_loft(b, _smooth([_z(0.725, 0.03, 0.05, c, 1.10), _z(0.69, 0.125, 0.150, c, 1.085), _z(0.56, 0.205, 0.245, c, 1.055), _z(0.40, 0.232, 0.272, c, 1.03), _z(0.12, 0.226, 0.268, c, 0.985), _z(-0.18, 0.228, 0.282, c, 0.985), _z(-0.42, 0.212, 0.278, c, 1.02), _z(-0.58, 0.160, 0.225, c, 1.055), _z(-0.67, 0.085, 0.130, c, 1.08), _z(-0.70, 0.02, 0.03, c, 1.09)], 3), 20)
	for s: float in [-1.0, 1.0]:                           # haunch and shoulder, over the legs
		_ball(b, Vector3(0.125 * s, 0.965, 0.470), Vector3(0.108, 0.215, 0.185), c, 16)
		_ball(b, Vector3(0.115 * s, 0.965, -0.430), Vector3(0.100, 0.205, 0.140), c, 16)
	_loft(b, _smooth([_z(0.37, 0.238, 0.115, Color(0.50, 0.14, 0.11), 1.165), _z(0.10, 0.238, 0.115, Color(0.50, 0.14, 0.11), 1.155), _z(-0.23, 0.236, 0.115, Color(0.50, 0.14, 0.11), 1.165)], 3), 18)       # cloth and saddle
	_loft(b, _smooth([_z(0.25, 0.12, 0.09, tack, 1.285), _z(0.20, 0.155, 0.07, tack.lightened(0.05), 1.265), _z(0.05, 0.150, 0.050, tack.lightened(0.08), 1.255), _z(-0.09, 0.135, 0.055, tack.lightened(0.05), 1.262), _z(-0.16, 0.075, 0.110, tack, 1.285)], 3), 14)
	_loft(b, [_z(-0.12, 0.234, 0.288, tack, 0.985), _z(-0.17, 0.234, 0.290, tack, 0.985)], 20, false)          # the girth, and stirrup leathers
	for s: float in [-1.0, 1.0]:
		_loft(b, [_y(1.16, 0.006, 0.018, tack, 0.236 * s, -0.02), _y(0.78, 0.006, 0.018, tack, 0.250 * s, -0.10)], 6)
		_loft(b, [_y(0.775, 0.030, 0.050, Color(0.45, 0.45, 0.47, 0.5), 0.250 * s, -0.10), _y(0.765, 0.034, 0.054, Color(0.45, 0.45, 0.47, 0.5), 0.250 * s, -0.10)], 10)
	for i in 9:                                           # the tail, in locks
		var a := TAU * i / 9.0
		var o := Vector3(cos(a) * 0.036, 0, sin(a) * 0.030)
		_loft(b, _smooth([[Vector3(0, 1.19, 0.69) + o * 0.5, Vector3(0.022, 0, 0), Vector3(0, 0.02, 0.02), dk], [Vector3(0, 1.08, 0.83) + o, Vector3(0.030, 0, 0), Vector3(0, 0.02, 0.028), dk], [Vector3(0, 0.72, 0.87) + o * 1.5, Vector3(0.028, 0, 0), Vector3(0, 0, 0.026), dk.lightened(0.04 * float(i % 3))], [Vector3(0, 0.36 - 0.035 * float(i % 4), 0.85) + o * 1.3, Vector3(0.005, 0, 0), Vector3(0, 0, 0.005), dk]], 3), 7)
	out["body"] = _done(b)
	var k := _new()                                       # the neck and head, turning about the shoulders
	_loft(k, _smooth([[Vector3(0, -0.16, 0.12), Vector3(0.150, 0, 0), Vector3(0, 0.21, 0.12), c], [Vector3(0, 0.02, -0.05), Vector3(0.118, 0, 0), Vector3(0, 0.175, 0.14), c], [Vector3(0, 0.22, -0.20), Vector3(0.088, 0, 0), Vector3(0, 0.115, 0.135), c], [Vector3(0, 0.40, -0.315), Vector3(0.071, 0, 0), Vector3(0, 0.080, 0.115), c], [Vector3(0, 0.52, -0.385), Vector3(0.060, 0, 0), Vector3(0, 0.065, 0.085), c]], 4), 18)
	_loft(k, _smooth([[Vector3(0, 0.565, -0.335), Vector3(0.030, 0, 0), Vector3(0, 0.040, 0.026), c], [Vector3(0, 0.545, -0.385), Vector3(0.068, 0, 0), Vector3(0, 0.082, 0.055), c], [Vector3(0, 0.495, -0.475), Vector3(0.080, 0, 0), Vector3(0, 0.108, 0.060), c], [Vector3(0, 0.430, -0.575), Vector3(0.066, 0, 0), Vector3(0, 0.086, 0.052), c], [Vector3(0, 0.355, -0.685), Vector3(0.048, 0, 0), Vector3(0, 0.060, 0.038), c], [Vector3(0, 0.300, -0.765), Vector3(0.048, 0, 0), Vector3(0, 0.055, 0.036), c.darkened(0.25)], [Vector3(0, 0.268, -0.812), Vector3(0.043, 0, 0), Vector3(0, 0.044, 0.030), c.darkened(0.45)], [Vector3(0, 0.255, -0.832), Vector3(0.015, 0, 0), Vector3(0, 0.016, 0.010), c.darkened(0.5)]], 4), 16)
	for s: float in [-1.0, 1.0]:
		_loft(k, _smooth([[Vector3(0.040 * s, 0.590, -0.370), Vector3(0.020, 0, 0), Vector3(0, 0.004, 0.016), c], [Vector3(0.050 * s, 0.645, -0.372), Vector3(0.024, 0, 0), Vector3(0, 0.003, 0.014), c], [Vector3(0.050 * s, 0.725, -0.390), Vector3(0.004, 0, 0), Vector3(0, 0, 0.004), c.darkened(0.3)]], 3), 9)
		_ball(k, Vector3(0.067 * s, 0.520, -0.500), Vector3(0.016, 0.018, 0.021), Color(0.03, 0.02, 0.02, 0.25), 10)
		_ball(k, Vector3(0.068 * s, 0.538, -0.496), Vector3(0.016, 0.010, 0.026), c.darkened(0.12), 8)          # the brow over it
		_ball(k, Vector3(0.036 * s, 0.290, -0.806), Vector3(0.011, 0.014, 0.012), Color(0.05, 0.03, 0.03), 8)
		# bridle and reins
		_loft(k, [[Vector3(0.076 * s, 0.560, -0.400), Vector3(0.003 * s, 0, 0), Vector3(0, 0.004, 0.008), tack], [Vector3(0.058 * s, 0.370, -0.665), Vector3(0.003 * s, 0, 0), Vector3(0, 0.004, 0.008), tack]], 5)
		_loft(k, _smooth([[Vector3(0.056 * s, 0.330, -0.705), Vector3(0.003, 0, 0), Vector3(0, 0.009, 0), tack], [Vector3(0.115 * s, 0.200, -0.330), Vector3(0.003, 0, 0), Vector3(0, 0.009, 0), tack], [Vector3(0.050 * s, 0.245, 0.200), Vector3(0.003, 0, 0), Vector3(0, 0.009, 0), tack]], 4), 5)
	_loft(k, [[Vector3(0, 0.378, -0.650), Vector3(0.057, 0, 0), Vector3(0, 0.072, 0.043), tack], [Vector3(0, 0.364, -0.670), Vector3(0.055, 0, 0), Vector3(0, 0.069, 0.042), tack]], 16, false)
	for i in 22:                                          # the mane falls over to one side, lock by lock; the first ones over the forehead
		var f := i / 21.0
		var p := Vector3(0, 0.605, -0.385).lerp(Vector3(0, 0.155, 0.075), f) + Vector3(0, 0.035 * sin(PI * f), 0.030 * sin(PI * f))
		var long := 0.12 + 0.10 * sin(PI * minf(1.0, f * 1.3)) + 0.018 * float(i % 3)
		var out_ := 0.075 + 0.045 * f
		if i < 3:
			_loft(k, _smooth([[p, Vector3(0.018, 0, 0), Vector3(0, 0.012, 0.012), dk], [p + Vector3(0.016 * (i - 1), 0.010, -0.055), Vector3(0.016, 0, 0), Vector3(0, 0.010, 0.006), dk], [p + Vector3(0.026 * (i - 1), -0.105, -0.115), Vector3(0.004, 0, 0), Vector3(0, 0.003, 0.003), dk]], 3), 6)
			continue
		_loft(k, _smooth([[p + Vector3(-0.022, -0.004, 0), Vector3(0.010, 0, 0), Vector3(0, 0.022, 0.018), dk], [p + Vector3(0.018, 0.020, 0), Vector3(0.012, 0.008, 0), Vector3(0, 0.020, 0.020), dk.lightened(0.05 * float(i % 3))], [p + Vector3(out_, -0.045, -0.006), Vector3(0.010, 0.004, 0), Vector3(0, 0.014, 0.022), dk.lightened(0.05 * float((i + 1) % 3))], [p + Vector3(out_ + 0.012, -0.045 - long, -0.015), Vector3(0.003, 0, 0), Vector3(0, 0.003, 0.004), dk]], 3), 7)
	out["neck"] = _done(k)
	var l := _new()
	_loft(l, _smooth([_y(0.12, 0.060, 0.090, c), _y(0.04, 0.088, 0.128, c), _y(-0.10, 0.072, 0.098, c), _y(-0.24, 0.052, 0.066, c), _y(-0.36, 0.044, 0.053, c), _y(-0.415, 0.047, 0.055, c.darkened(0.15)), _y(-0.450, 0.030, 0.036, c.darkened(0.2))], 3), 14)
	out["upper"] = _done(l)
	var f := _new()
	_loft(f, _smooth([_y(0.035, 0.030, 0.034, c.darkened(0.15)), _y(0.0, 0.046, 0.053, c.darkened(0.2)), _y(-0.07, 0.034, 0.040, c.darkened(0.35)), _y(-0.22, 0.027, 0.032, dk.lightened(0.05)), _y(-0.315, 0.036, 0.042, dk), _y(-0.355, 0.031, 0.037, dk, 0, -0.008), _y(-0.385, 0.042, 0.050, dk, 0, -0.014)], 3), 12)
	_loft(f, [_y(-0.383, 0.043, 0.052, Color(0.20, 0.17, 0.14, A_HIDE), 0, -0.016), _y(-0.440, 0.054, 0.066, Color(0.13, 0.11, 0.09, A_HIDE), 0, -0.022)], 14)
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
	if how in ["shot", "auto"]:
		how = "gun"
	if how == "bow" and _grip == "long":                    # (a crossbow's held like a gun)
		how = "gun"
	_swing = secs
	_swing_len = secs
	_swing_kind = how
	if how == "punch":
		_left_now = not _left_now
	if how in ["gun", "mg"]:
		ready_up(2.8)
		_kick = 1.0
	elif _grip in ["pole", "bow"]:
		ready_up(secs + 1.2)
	_wind_k = clampf(wind / maxf(secs, 0.01), 0.0, 0.85)


## The end of the barrel, in the world; Vector3.INF if it isn't pointing where he's shooting yet
func tip() -> Vector3:
	if _raise < 0.85 or not _grip in ["long", "short"] or _held == null or not _held.is_visible_in_tree():
		return Vector3.INF
	return _held.global_transform * Vector3(0, 0.024, _held.mesh.get_aabb().position.z)


## The gun up to the shoulder, or the spear down, for so many seconds
func ready_up(secs: float) -> void:
	_raise_t = maxf(_raise_t, secs)


func flinch() -> void:
	_flash = 1.0
	_shove = 0.35


## Down: every one of them a little differently (which way: from who he is and where it came from)
func fall(dir: Vector3) -> void:
	state = "down"
	_mouth(-1.0)
	pace = 0.0
	var d := (global_basis.inverse() * dir).normalized()
	var t := create_tween().set_parallel()
	if _held and _held.visible:                              # what he held drops beside him
		var g := _held.global_transform
		_held.get_parent().remove_child(_held)
		add_child(_held)
		_held.global_transform = g
		var flat := Transform3D(Basis.from_euler(Vector3(0.0, 0.7 + 0.9 * float(_n % 4), PI * 0.5)), Vector3(0.38 if _n % 2 == 0 else -0.30, 0.05, -0.30 - 0.12 * float(_n % 3)))
		t.tween_method(func(k: float) -> void:
			if is_instance_valid(_held):
				_held.transform = _dropped(_from, flat, k), 0.0, 1.0, 0.55).set_delay(0.12)
		_from = _held.transform
	if riding:                                # the rider comes off; the horse is left standing (a new one, there to be taken)
		horse.visible = false
		_body.position = Vector3(0, 0.95, 0)
		t.tween_property(_body, "position", Vector3(0.9, 0.12, 0.2), 0.45).set_ease(Tween.EASE_IN)
		t.tween_property(_body, "rotation", Vector3(0.3, 0.4, -PI * 0.49), 0.5)
		_limp(t, 0.0, 0.5, 0)
		return
	var how := (_n + int(absf(dir.x + dir.z) * 7.0)) % 4
	if Vector2(d.x, d.z).length() < 0.1:
		d = Vector3(0, 0, 1)
	d = Vector3(d.x, 0, d.z).normalized()
	var over := Vector3(d.z, 0, -d.x)                    # (what he turns about to go down that way)
	var from := _body.transform
	var spin: float = [0.0, 0.9, -0.7, 0.0][how]
	if how == 3 and dir.length() < 1.5:                  # to his knees first, and then on his face
		for i in 2:
			t.tween_property(_leg[i], "rotation", Vector3(0.12, 0, 0.10 - 0.20 * i), 0.34)
			t.tween_property(_shin[i], "rotation", Vector3(-1.62, 0, 0), 0.34)
			t.tween_property(_foot[i], "rotation", Vector3(-0.7, 0, 0), 0.34)
			t.tween_property(_leg[i], "rotation", Vector3(-0.06, 0, 0.10 - 0.24 * i), 0.45).set_delay(0.62)
			t.tween_property(_shin[i], "rotation", Vector3(-0.35 + 0.25 * i, 0, 0), 0.45).set_delay(0.66)
		t.tween_method(func(k: float) -> void:
			var down_ := smoothstep(0.0, 0.40, k)
			var tip := pow(smoothstep(0.55, 1.0, k), 1.6)
			var b := Basis(Vector3.RIGHT, -PI * 0.49 * tip - 0.18 * down_ * (1.0 - tip))
			_drape()
			_body.transform = Transform3D(from.basis.slerp(b, smoothstep(0.0, 0.3, k)), Vector3(0, lerpf(from.origin.y, -0.42, down_) * (1.0 - tip) + 0.13 * tip, 0.30 * tip)), 0.0, 1.0, 1.05)
		_limp(t, 0.05, 0.55, 1)
		return
	for i in 2:                                          # the knees give way as he goes over
		t.tween_property(_leg[i], "rotation", Vector3(0.45 if i == how % 2 else 0.12, 0, 0.12 - 0.26 * i), 0.5)
		t.tween_property(_shin[i], "rotation", Vector3(-0.85 if i == how % 2 else -0.22, 0, 0), 0.5)
		t.tween_property(_foot[i], "rotation", Vector3(-0.45, 0, 0), 0.5)
	t.tween_method(func(k: float) -> void:
		var tip := k * k * (1.0 + 0.10 * sin(PI * k))
		if k > 0.86:                                     # (he comes down, and gives a little)
			tip = 1.0 - 0.035 * sin(PI * (k - 0.86) / 0.14)
		var b := Basis(over, PI * 0.485 * tip) * Basis(Vector3.UP, spin * smoothstep(0.0, 0.9, k))
		_drape()
		_body.transform = Transform3D(from.basis.slerp(b, smoothstep(0.0, 0.25, k)), Vector3(0, lerpf(from.origin.y - 0.10 * sin(PI * minf(1.0, k * 1.5)), 0.14, tip), 0)), 0.0, 1.0, 0.72)
	_limp(t, 0.0, 0.6, how)


var _from := Transform3D()
static func _dropped(a: Transform3D, b: Transform3D, k: float) -> Transform3D:
	var t := a.interpolate_with(b, k)
	t.origin.y = lerpf(a.origin.y, b.origin.y, k * k)
	return t


## Arms and head let go
func _limp(t: Tween, wait: float, secs: float, how: int) -> void:
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		t.tween_property(_arm[i], "rotation", Vector3([0.35, 2.75, -0.15, 0.60][(how + i) % 4], 0, s * [0.9, 0.5, 0.7, 1.1][(how + i) % 4]), secs).set_delay(wait)
		t.tween_property(_elbow[i], "rotation", Vector3([0.55, 0.25, 0.10, 0.75][(how + i * 2) % 4], 0, 0), secs).set_delay(wait)
	t.tween_property(_head, "rotation", Vector3(0.15, 0.5 if how % 2 == 0 else -0.6, 0.12), secs).set_delay(wait)


## 1 talking, 0 quiet, -1 eyes shut
func _mouth(x: float) -> void:
	if _real and _real.get_meta("mouth", 0.0) != x:
		_real.set_meta("mouth", x)
		var h: Vector4 = _real.get_instance_shader_parameter("how")
		h.z = x
		_real.set_instance_shader_parameter("how", h)


func _process(dt: float) -> void:
	_t += dt
	if _real and state != "down":
		_mouth(1.0 if state == "talk" else 0.0)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 6.0)
		for p in _parts:
			p.set_instance_shader_parameter("flash", _flash)
	if state == "down":
		_snap = true
		_down_t += dt
		if _down_t < 3.0:
			_bends()
		return
	_down_t = 0.0
	if _held and _held.get_parent() != _hand:               # (up again: he's picked it up)
		_held.reparent(_hand, false)
	_late += dt                                             # who's far away, or behind you, moves in fewer steps
	var cam := get_viewport().get_camera_3d()
	if cam and not _snap:
		var d := cam.global_position.distance_squared_to(global_position)
		var seen := d < 25.0 or cam.is_position_in_frustum(global_position + Vector3.UP)
		if _late < ((0.0 if d < 900.0 else (0.030 if d < 4900.0 else 0.060)) if seen else 0.20):
			return
	dt = _late
	_late = 0.0
	_pose(dt)
	_bends()
	_snap = false


## Every half of an arm or a leg is told how it has turned against the one above it, so that the cloth over the joint can go round with both
func _bends() -> void:
	for i in _bent.size():
		var b: Basis = (_arm[i / 3] if i % 3 == 0 else (_elbow[i / 3] if i % 3 == 1 else _shin[i / 3])).basis
		if i % 3 == 0 and not (_grip == "long" and _held and _held.visible):          # (an arm that goes up takes the shoulder with it)
			var lift := smoothstep(-0.35, 0.95, -b.y.y)
			var s := 1.0 if i == 0 else -1.0
			_arm[i / 3].position = Vector3(s * (_wide - 0.022 * lift), 1.375 + 0.052 * lift, 0)
		var q := b.get_rotation_quaternion()
		if q.w < 0.0:
			q = -q
		_bent[i].set_instance_shader_parameter("bend", Vector4(q.x, q.y, q.z, q.w))


func _pose(dt: float) -> void:
	var dead := kind == "utopek"
	_step += dt * pace * (3.1 if not dead else 4.2)
	_kick = maxf(0.0, _kick - dt * 7.0)
	_raise_t -= dt
	_shove = maxf(0.0, _shove - dt * 2.2)
	if _swing > 0.0:
		_swing -= dt
	if riding:
		_ride(dt)
		for i in 2:
			_leg[i].rotation = Vector3(1.05, 0, 0.42 if i == 0 else -0.42)
			_shin[i].rotation = Vector3(-1.15, 0, 0)
			_foot[i].rotation = Vector3(0.10, 0, 0)
		if _snap:
			_drape()
		_body.rotation.x += _shove * 0.9
		_raise = move_toward(_raise, 1.0 if _raise_t > 0.0 else 0.0, dt * 6.0)
		_head.rotation = Vector3(aim, 0, 0)
		_arms(dt, 0.0, 1.0 - clampf(_swing / _swing_len, 0.0, 1.0) if _swing > 0.0 else 0.0, _body.basis)
		return
	var speed := pace / maxf(scale.y, 0.4)
	_look_where(dt)
	_go = move_toward(_go, 1.0 if speed > 0.15 else 0.0, dt * 6.0)
	_still = _still + dt if speed < 0.15 else 0.0
	var g := Limbs.gait(maxf(speed, 0.6), _longest)
	var run := g[4] * _go
	if _go > 0.0:
		_gait = fposmod(_gait + dt * g[0], 1.0)
	_raise = move_toward(_raise, 1.0 if _raise_t > 0.0 and run < 0.7 else 0.0, dt * (9.0 if _raise_t > 0.0 else 2.6))
	var kneel := low or (_raise > 0.9 and _grip == "long" and _still > 0.5 and _n % 3 == 0 and state == "" and working == "")          # (some of them shoot from the knee)
	_low = move_toward(_low, 1.0 if kneel and _go < 0.3 else 0.0, dt * 3.6)
	# ---- the body: up and down, leaning into it, round to the side behind a gun
	var beat := cos(4.0 * PI * (_gait - g[1] * 0.5)) * _go
	var up := beat * lerpf(0.014, -0.032, g[4]) - 0.022 * _go - 0.028 * run - 0.045 * _raise * (1.0 - _go) - 0.36 * _low
	var lean := 0.035 * _go + 0.15 * run + 0.16 * _low + 0.05 * _raise
	var turn := 0.0
	if _grip == "long":
		turn = -0.50 * _raise - 0.10 * (1.0 - _raise)
	elif _grip == "short":
		turn = -0.12 * _raise
	elif _grip == "pole" or _grip == "bow":
		turn = -0.55 * _raise
	turn += 0.10 * _go * sin(TAU * (_gait + 0.1)) * (1.0 - _raise)
	var rot := Vector3(lean * _way.y, turn, -lean * _way.x * 0.6)
	var on := 0.0                                            # (forward, for a blow)
	_rest = (1.0 - _go) * (1.0 - _raise) * (1.0 - _low) if not dead and not seated and working == "" and state != "cheer" and not _bent.is_empty() else 0.0
	if _rest > 0.0:                                         # his weight on one leg, the hip out on that side, the shoulders level again; now and then he shifts it
		var shift := _side * smoothstep(-0.25, 0.25, sin(_t * 0.17 + float(_n % 7)))  if _n % 3 == 0 else _side
		_weight = lerpf(_weight, shift, 1.0 if _snap else minf(1.0, dt * 1.6))
		rot.z += _weight * 0.030 * _rest
		up -= 0.010 * _rest
	if dead:                                                # stooped, arms out, head on one side
		rot += Vector3(-0.22 + sin(_t * 1.3) * 0.03, sin(_step) * 0.13 * _go, sin(_t * 0.9) * 0.05 + sin(_step) * 0.07 * _go)
	elif state == "cheer":
		up += absf(sin(_t * 5.0)) * 0.10
	if working != "" and pace < 0.4:
		rot.x = -0.42 - 0.05 * sin(_t * 5.0) if working in ["beat", "hammer", "dig", "search", "cut", "turn", "sew", "stir", "pour"] else -0.14
	var f := 0.0                                            # how far into a blow
	if _swing > 0.0:
		f = 1.0 - clampf(_swing / _swing_len, 0.0, 1.0)
		if _wind_k > 0.0:                 # up, hold, and down when the blow lands
			f = 0.42 * smoothstep(0.0, 0.35, f / _wind_k) if f < _wind_k else 0.42 + 0.58 * (f - _wind_k) / (1.0 - _wind_k)
		match _swing_kind:
			"stab":
				rot.x -= 0.24 * sin(PI * f)
				on = 0.12 * sin(PI * f)
			"punch":
				var out := smoothstep(0.16, 0.36, f) - smoothstep(0.62, 1.0, f)
				rot.y += (0.75 if not _left_now else -0.75) * (out - 0.25)
				rot.x -= 0.34 * out
				on = 0.42 * out
			"claw":
				rot.x -= 0.3 * sin(PI * f)
			"gun", "mg", "bow":
				pass
			_:
				rot.y += lerpf(0.40, -0.45, smoothstep(0.3, 0.75, f)) * (1.0 - smoothstep(0.85, 1.0, f))
				rot.x += (0.10 * smoothstep(0.0, 0.4, f) - 0.34 * smoothstep(0.42, 0.62, f)) * (1.0 - smoothstep(0.75, 1.0, f))
	rot.x += _shove * 0.9
	if seated:
		up = 0.0
		rot = Vector3(rot.x * 0.3, 0, 0)
	var turned := Basis.from_euler(rot)
	var hip := Vector3(0, Limbs.HIP, 0)
	_body.transform = Transform3D(turned, hip + Vector3(_weight * 0.026 * _rest, up, -on) - turned * hip)
	# ---- legs
	if seated:                                            # knees bent, feet under the table; whatever the hands are doing
		for i in 2:
			_leg[i].rotation = Vector3(1.48, 0, 0.10 - 0.20 * i)
			_shin[i].rotation = Vector3(-1.44, 0, 0)
			_foot[i].rotation = Vector3.ZERO
	else:
		_legs(g)
	_drape()
	# ---- the head looks where he's looking, whatever the body does
	var look := Vector3(aim, sin(_t * 0.5) * 0.18 * (1.0 - _go) * (1.0 - _raise), 0)
	if dead:
		look = Vector3(0.25, sin(_t * 0.7) * 0.25, 0.28)
	elif state == "eat" and _snack != null:
		look = _eating()
	elif state == "talk":
		look = Vector3(aim + sin(_t * 1.9) * 0.05, sin(_t * 0.8) * 0.12, sin(_t * 1.1) * 0.03)
	elif _grip == "long":
		look += Vector3(-0.10, 0.0, -0.16) * _raise            # (the cheek on the stock)
	if working != "" and pace < 0.4:
		look = Vector3(-0.35, 0, 0)
	_head.basis = turned.transposed() * Basis.from_euler(look)
	_arms(dt, run, f, turned)
	if kind == "hero":                                    # the wings: half open, beating when he moves or strikes
		var fast := pace > 2.0 or _swing > 0.0
		var flap := sin(_t * (9.0 if fast else 1.6)) * (0.35 if fast else 0.06)
		for s: float in [-1.0, 1.0]:
			var wg := _body.get_node_or_null("wing_l" if s < 0.0 else "wing_r")
			if wg:
				wg.rotation = Vector3(0, s * (0.35 + flap), s * flap * 0.6)


## Which way he's really going (he can walk backwards, or sideways, with his gun on you)
func _look_where(dt: float) -> void:
	var here := global_position
	if _was != Vector3.INF:
		var v := (here - _was) / maxf(dt, 0.001)
		v.y = 0.0
		var far := v.length()
		var to := Vector2(0, -1)
		if far > 0.4 and far < 14.0:
			var b := global_basis
			to = Vector2(v.dot(b.x), v.dot(b.z)).normalized()
		_way = _way.lerp(to, minf(1.0, dt * 9.0))
		if _way.length_squared() < 0.05:
			_way = to
	_was = here


## The coat goes where the knees go (folk.gdshader `knees`: how far forward and up the right one is, and the left)
func _drape() -> void:
	if _coat:
		var a := _leg[0].basis * Limbs.KNEE - Limbs.KNEE
		var b := _leg[1].basis * Limbs.KNEE - Limbs.KNEE
		_torso.set_instance_shader_parameter("knees", Vector4(a.z, a.y, b.z, b.y))


func _legs(g: PackedFloat32Array) -> void:
	var b := _body.transform
	var back := b.basis.transposed()
	var lift := g[3] if kind != "utopek" else 0.03
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var at := Vector3(s * (0.105 + 0.03 * _raise + 0.03 * _low), Limbs.SOLE, s * (0.13 * _raise * (1.0 - _low) + 0.24 * _low))          # standing: the left foot forward behind a gun
		var tip := 0.0 if _low < 0.01 or i == 1 else -0.95 * _low
		at.y += 0.075 * _low if i == 0 else 0.0
		var easy := maxf(0.0, -_weight * s) * _rest              # the leg he isn't standing on: a little forward, the knee loose, the foot turned out
		at += Vector3(0.030 * s, 0, -0.085) * easy
		if _go > 0.0:
			var q := Limbs.foot(fposmod(_gait + 0.5 * i, 1.0), g[1], g[2], lift, g[4])
			at = at.lerp(Vector3(s * lerpf(0.090, 0.060, g[4]) + _way.x * q.x, Limbs.SOLE + q.y, _way.y * q.x), _go)
			tip = lerpf(tip, q.z * clampf(-_way.y * 1.4, -0.5, 1.0), _go)
		var u := Limbs.bend(Limbs.LEG, back * (at - b.origin) - _leg[i].position, back * Vector3(s * (0.16 if _low < 0.5 else 0.30), 0.0, -1.0))
		_leg[i].basis = u
		var k := Basis(Vector3.RIGHT, Limbs.joint)
		_shin[i].basis = k
		_foot[i].basis = (b.basis * u * k).transposed() * Basis.from_euler(Vector3(tip, -s * (0.13 + 0.16 * easy), 0))


## Arms: hung and swung, or a hand put where it has to be (limbs.gd). run: how much of a run it is; f: how far into a blow; turned: how the body's turned
func _arms(dt: float, run: float, f: float, turned: Basis) -> void:
	var breathe := sin(_t * 1.7) * 0.012
	var ease := 1.0 if _snap else minf(1.0, dt * (22.0 if _swing > 0.0 else 11.0))
	# how both arms hang: [how the shoulder turns, how far the elbow bends]
	var step := sin(TAU * _gait) * _go
	var r := Vector3(0.02 + step * lerpf(0.36, 0.72, run) + 0.12 * run, 0, 0.10 + breathe)
	var l := Vector3(0.02 - step * lerpf(0.36, 0.72, run) + 0.12 * run, 0, -0.10 - breathe)
	var re := lerpf(0.02, 1.15, run) + 0.10 * _go
	var le := re
	var armed := _held != null and _held.visible
	var free := state == "" or (state in ["talk", "sit"] and _grip == "long")          # (his hands do what the weapon wants)
	if working != "" and pace < 0.4:                      # a friend at a task: bent over it, both arms busy (the tools are only in their own hands)
		var s := sin(_t * (7.0 if working in ["beat", "hammer", "knock", "saw", "tap"] else 4.2))
		re = 0.55 + 0.25 * s
		le = 0.55 - 0.25 * s
		free = false
		if working in ["beat", "hammer", "dig", "heave", "crank"]:
			r = Vector3(1.35 + 0.70 * s, 0, -0.10)
			l = Vector3(1.25 + 0.60 * s, 0, 0.10)
			le = re
		elif working in ["rope", "pick"]:
			r = Vector3(1.7 + 0.55 * s, 0, -0.05)
			l = Vector3(1.7 - 0.55 * s, 0, 0.05)
		elif working in ["push", "lift"]:
			r = Vector3(1.3 + 0.08 * s, 0, 0.05)
			l = Vector3(1.3 - 0.08 * s, 0, -0.05)
		else:
			r = Vector3(1.0 + 0.22 * s, 0, -0.12)
			l = Vector3(0.95 - 0.22 * s, 0, 0.12)
	elif kind == "utopek":
		r = Vector3(1.25 + sin(_t * 1.1) * 0.12, 0.15, 0.05)
		l = Vector3(1.05 + sin(_t * 1.4 + 1.0) * 0.16, -0.15, -0.05)
		re = 0.15 + 0.2 * sin(_t * 0.9)
		le = 0.30 + 0.2 * sin(_t * 1.2)
	elif state == "cheer":
		r = Vector3(2.55 + sin(_t * 9.0) * 0.22, 0, 0.20)
		l = Vector3(2.45 + sin(_t * 9.0 + 1.5) * 0.25, 0, -0.26)
		re = 0.35 - 0.45 * sin(_t * 9.0)
		le = 0.35 - 0.45 * sin(_t * 9.0 + 1.5)
	elif state == "talk" and _grip != "long":
		r = Vector3(0.45 + sin(_t * 2.6) * 0.20, 0.2, 0.12)
		re = 1.05 + 0.40 * sin(_t * 2.6 + 0.8)
	elif seated:                                          # hands in his lap
		r = Vector3(0.42, 0, -0.16)
		l = Vector3(0.42, 0, 0.16)
		re = 0.42
		le = 0.42
	elif riding:                                          # one hand on the reins
		r = Vector3(0.25, 0, 0.14)
		l = Vector3(0.45, 0, 0.12)
		re = 0.70 + 0.05 * sin(_step)
		le = 0.85 + 0.08 * sin(_step)
	elif kind == "hero":                                  # fists up
		r = Vector3(0.70 + sin(_t * 3.1) * 0.05, 0.0, -0.05)
		l = Vector3(0.85 + sin(_t * 3.1 + 1.0) * 0.05, 0.0, 0.02)
		re = 1.35
		le = 1.30
	elif _grip == "lamp":
		r = Vector3(0.62 + 0.06 * step, 0, 0.12)
		re = 0.55
	elif armed and _grip == "blade":                      # the blade's up in front of him, ready
		r = Vector3(0.10 + step * 0.22, 0, 0.12)
		re = 0.62 + 0.35 * run
	if _swing > 0.0 and free:
		match _swing_kind:
			"stab":
				var out := smoothstep(0.35, 0.58, f) * (1.0 - smoothstep(0.70, 1.0, f))
				r = Vector3(lerpf(0.05, 1.42, out), 0, lerpf(0.15, -0.08, out))
				re = lerpf(1.35, -0.32, out)
				l = Vector3(lerpf(0.5, -0.3, out), 0, -0.35)
				le = 0.8
			"punch":                                      # one fist guards his chin, the other goes straight out with all of him behind it; then the other one
				var out := smoothstep(0.16, 0.36, f) - smoothstep(0.62, 1.0, f)
				var hit := Vector3(lerpf(0.55, 1.55 + aim, out), 0.0, lerpf(0.10, -0.12, out))
				var guard := Vector3(0.85, 0.0, 0.0)
				r = hit if not _left_now else guard
				l = Vector3(hit.x, 0, -hit.z) if _left_now else guard
				re = lerpf(1.7, -0.40, out) if not _left_now else 1.55
				le = lerpf(1.7, -0.40, out) if _left_now else 1.55
			"claw":
				r = Vector3(1.2 + sin(PI * f) * 1.0, 0.2, 0)
				l = Vector3(1.1 + sin(PI * f) * 0.9, -0.2, 0)
				re = 0.6 - 0.7 * sin(PI * f)
				le = re
			"gun", "mg", "bow":
				pass
			_:                                            # up behind the head, and down across
				var top := smoothstep(0.0, 0.42, f)
				var down_ := smoothstep(0.44, 0.66, f)
				r = Vector3(lerpf(lerpf(0.3, 2.35, top), 0.55, down_), 0, lerpf(lerpf(0.12, 0.30, top), -0.38, down_))
				re = lerpf(lerpf(0.6, 1.25, top), -0.15, down_) + 0.75 * smoothstep(0.75, 1.0, f)
				l = Vector3(0.45 - 0.5 * down_, 0, -0.30)
				le = 0.9
	if kind == "hero" and _held == null and _swing <= 0.0 and run > 0.2:
		r = Vector3(-0.35, 0, 0.35)                       # (gliding: arms back)
		l = Vector3(-0.35, 0, -0.35)
		re = 0.1
		le = 0.1
	if state == "eat" and _snack != null:                 # both hands on it, wherever it is
		_reach(0, _snack.position + Vector3(0.150, -0.030, 0.045), Vector3(0.6, -1.0, 0.1), ease)
		_reach(1, _snack.position + Vector3(-0.150, -0.030, 0.045), Vector3(-0.6, -1.0, 0.1), ease)
		return
	if armed and free and (_grip in ["long", "short", "pole", "bow"]) and not (riding and _grip == "pole"):
		_carry(dt, run, f, turned, l, le, ease)
		return
	_hang(0, r, re, ease)
	_hang(1, l, le, ease)
	if _held:
		var fore := _arm[0].basis * _elbow[0].basis
		_held.position = Vector3.ZERO
		if _grip == "lamp":
			_held.basis = (turned * fore).transposed()
		elif riding and _grip == "pole":                  # the lance level under his arm
			_held.basis = fore.transposed() * Basis.from_euler(Vector3(0.10 + 0.04 * sin(_step * 0.62), 0, 0))
			_held.position = Vector3(0, 0, 0.10)
		elif _grip in ["long", "short", "pole", "bow"]:   # waved in the air
			_held.basis = fore.transposed() * Basis.from_euler(Vector3(1.25 + 0.10 * sin(_t * 9.0), 0.2, 0))
		else:
			_held.basis = Basis.IDENTITY


func _hang(i: int, turn: Vector3, elbow: float, ease: float) -> void:
	_arm[i].quaternion = _arm[i].quaternion.slerp(Quaternion.from_euler(turn), ease)
	_elbow[i].basis = Basis(Vector3.RIGHT, lerpf(_elbow[i].rotation.x, elbow, ease))


## A hand put somewhere, as the body sees it
func _reach(i: int, to: Vector3, pole: Vector3, ease := 1.0) -> void:
	var u := Limbs.bend(Limbs.ARM, to - _arm[i].position, pole)
	var e := Limbs.joint
	if ease < 1.0:
		_arm[i].quaternion = _arm[i].quaternion.slerp(u.get_rotation_quaternion(), ease)
		_elbow[i].basis = Basis(Vector3.RIGHT, lerpf(_elbow[i].rotation.x, e, ease))
	else:
		_arm[i].basis = u
		_elbow[i].basis = Basis(Vector3.RIGHT, e)


## Where the weapon is, and then both hands to it. l, le: what the left arm does when it isn't needed.
func _carry(dt: float, run: float, f: float, turned: Basis, l: Vector3, le: float, ease: float) -> void:
	var up := smoothstep(0.0, 1.0, _raise)
	var sway := sin(TAU * _gait) * _go
	var at := Vector3.ZERO                                 # seen from him, standing straight
	var way := Vector3.ZERO
	var left := Vector3.ZERO                              # the other hand, along the weapon
	var two := true
	var fist := Vector3(0, -0.070, 0.030)                 # the hand's below the barrel
	match _grip:
		"long":
			at = Vector3(0.085, 1.150, -0.225).lerp(Vector3(0.115 + 0.02 * sway, 1.200, -0.205), run).lerp(Vector3(0.095, 1.455, -0.225), up)
			way = Vector3(-0.55, 0.72, 0.18).lerp(Vector3(0.48 + 0.08 * sway, 0.98, -0.15), run).lerp(Vector3(aim, 0.0, 0.0), up)
			at.z += 0.050 * _kick
			way.x += 0.055 * _kick
			left = Vector3(-0.012, -0.050, _grip_l + 0.05 * (1.0 - up))
		"short":
			at = Vector3(0.20, 1.02, -0.24).lerp(Vector3(0.215, 1.15 + 0.05 * sway, -0.26), run).lerp(Vector3(0.055, 1.470, -0.470), up)
			way = Vector3(-0.75, 0.20, 0.0).lerp(Vector3(0.5, 0.3, 0.0), run).lerp(Vector3(aim, 0.0, 0.0), up)
			at.z += 0.035 * _kick
			way.x += 0.20 * _kick
			left = Vector3(-0.030, -0.085, 0.020)
			two = up > 0.05
		"pole":
			var tilt := 0.50 if _held and _held.mesh == Arms.welded("kosa") else 0.0          # (it's made tipped up)
			fist = Vector3.ZERO
			at = Vector3(0.235, 1.03, -0.20).lerp(Vector3(0.22, 1.06, -0.14), run).lerp(Vector3(0.190, 1.080, -0.060), up)
			way = Vector3(1.36 - tilt, 0, -0.05).lerp(Vector3(0.90 - tilt, 0.25, 0), run).lerp(Vector3(0.05 + aim - tilt, 0.10, 0), up)
			if _swing > 0.0:
				if _swing_kind == "stab":
					at += Vector3(-0.03, 0.10, -0.34) * (smoothstep(0.35, 0.58, f) - smoothstep(0.70, 1.0, f)) + Vector3(0, 0, 0.12) * (smoothstep(0.0, 0.3, f) - smoothstep(0.35, 0.5, f))
				else:
					way.x = lerpf(lerpf(way.x, 1.7 - tilt, smoothstep(0.0, 0.42, f)), -0.35 - tilt, smoothstep(0.44, 0.66, f))
					at += Vector3(-0.08, lerpf(0.28, 0.0, smoothstep(0.44, 0.66, f)) * smoothstep(0.0, 0.42, f), -0.16 * smoothstep(0.3, 0.6, f))
			left = Vector3(0, 0, -0.40).lerp(Vector3(0, 0, -0.34), up)
			if tilt > 0.0:
				left = Basis.from_euler(Vector3(0.50, 0.30, 0)) * left
			two = up > 0.05 or run > 0.4
		"bow":                                            # the bow in the right hand, the left draws the string back to his cheek
			fist = Vector3(-0.10, 0.02, -0.42)
			way = Vector3(-0.95, 0.25, 0.15).lerp(Vector3(aim, 0.0, 0.15), up)
			at = Vector3(0.25, 0.90, -0.15).lerp(Vector3(0.07, 1.42, -0.50), up) - Basis.from_euler(way) * fist
			left = Vector3(-0.09, 0.03, lerpf(-0.22, 0.10, smoothstep(0.05, 0.65, f) - smoothstep(0.70, 0.76, f)))
			two = _swing > 0.0
	var tall := Vector3(0, 1.375, 0)                       # it goes where the shoulders go
	at += _body.position + turned * tall - tall
	var want := Transform3D(Basis.from_euler(way), at)
	if _snap or dt <= 0.0:
		_gun = want
	else:
		_gun = _gun.interpolate_with(want, minf(1.0, dt * (24.0 if _swing > 0.0 or _raise_t > 0.0 else 12.0)))
	var back := turned.transposed()
	var g := Transform3D(back * _gun.basis, back * (_gun.origin - _body.position))          # as the body sees it
	_reach(0, g * fist, back * Vector3(0.85, -1.0, 0.25) if _grip != "bow" else Vector3(1.0, -0.4, 0.0))
	var fore := (_arm[0].basis * _elbow[0].basis).transposed()
	var hand := _arm[0].position + _arm[0].basis * (Limbs.ELBOW + _elbow[0].basis * _hand.position)
	_held.transform = Transform3D(fore * g.basis, fore * (g.origin - hand))
	if _shielded:                                          # the shield in front of him
		_reach(1, back * (Vector3(-0.23, 1.06, -0.26).lerp(Vector3(-0.13, 1.18, -0.37), maxf(up, run))), Vector3(-0.6, -1.0, 0.1), ease)
	elif two:
		_reach(1, g * left, back * Vector3(-0.55, -1.0, 0.0) if _grip != "bow" else Vector3(-1.0, 0.1, 0.4), 1.0 if _raise > 0.95 else maxf(ease, 0.6))
	else:
		_hang(1, l, le, ease)


## A giant pieróg: up to the mouth, a bite, chew; when it's gone there's always another. Gives where he's looking.
func _eating() -> Vector3:
	var c := _t * 0.42 + float(_n % 13) * 0.31
	var turn := int(c)
	var part := c - turn
	var show_off := turn % 5 == 4                          # now and then one goes up in the air: na zdrowie!
	var up := smoothstep(0.05, 0.30, part) - smoothstep(0.55, 0.80, part)
	_snack.mesh = Pierogi.mesh(clampi(turn % 5 - (1 if part < 0.42 else 0), 0, 3) if not show_off else 0)
	if show_off:
		_snack.position = Vector3(0, lerpf(1.22, 1.88, up), lerpf(-0.42, -0.26, up))
		_snack.rotation = Vector3(lerpf(0.35, 1.2, up), 0, 0)
		return Vector3(0.35 * up, 0, 0)
	_snack.position = Vector3(0.05 * up, lerpf(1.22, 1.55, up), lerpf(-0.42, -0.36, up))
	_snack.rotation = Vector3(lerpf(0.35, 0.10, up), 0, 0)
	return Vector3(-0.10 * up + (sin(_t * 11.0) * 0.045 if part > 0.7 or part < 0.05 else 0.0), sin(_t * 0.6) * 0.2 * (1.0 - up), 0)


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
	if u.get("belt", false) and not k in CAMO:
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
	if u.get("gun", false) and not u.has("sash") and u.has("coat") and not k in CAMO and k != "bodyguard":          # a row of buttons
		for i in 5:
			_ball(t, Vector3(0, 1.13 + 0.062 * i, [-0.138, -0.142, -0.145, -0.140, -0.122][i] - (0.012 if u.has("cuff") else 0.0)), Vector3(0.009, 0.009, 0.006), Color(0.82, 0.64, 0.26, 0.5), 6)
	if u.get("belt", false) and u.get("gun", false) and not k in CAMO:         # a bread bag, a flask and a rolled blanket behind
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
	if u.get("beard", false) and not Heads.on(k):
		var bc := Color(0.10, 0.08, 0.07, A_HAIR) if not u.get("grey", false) else hair
		_loft(h, [_y(0.150, 0.071, 0.040, bc, 0, -0.040), _y(0.122, 0.0745, 0.047, bc, 0, -0.046), _y(0.100, 0.076, 0.050, bc, 0, -0.050), _y(0.055, 0.068, 0.053, bc, 0, -0.048), _y(0.010, 0.040, 0.032, bc, 0, -0.062), _y(-0.015, 0.012, 0.012, bc, 0, -0.066)], 10)
	if u.get("tash", false) and not Heads.on(k):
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
			_loft(h, _smooth([_tip(_y(0.176, 0.104, 0.114, coat), 0.010), _y(0.236, 0.098, 0.108, coat), _y(0.310, 0.052, 0.058, coat), _y(0.385, 0.012, 0.012, coat.lightened(0.05))], 2), 24)
			_loft(h, [_y(0.15, 0.102, 0.040, coat.darkened(0.08), 0, 0.06), _y(0.02, 0.092, 0.040, coat.darkened(0.08), 0, 0.075)], 10)
			Marks.star(h, Vector3(0, 0.225, -0.113), Vector3.LEFT, Vector3.UP, 0.046, Color(0.84, 0.05, 0.07))          # the big red star
		"rogatywka":                                     # the Polish four-cornered cap, with the eagle and a peak
			_loft(h, _smooth([_y(0.185, 0.100, 0.112, coat.darkened(0.08)), _y(0.225, 0.102, 0.114, coat.darkened(0.08))], 2), 24)
			_loft(h, [_y(0.225, 0.110, 0.118, coat), _y(0.285, 0.140, 0.140, coat), _y(0.298, 0.010, 0.010, coat.darkened(0.05))], 4)
			_loft(h, [[Vector3(0, 0.190, -0.098), Vector3(0.076, 0, 0), Vector3(0, 0.005, 0.01), Color(0.10, 0.08, 0.06)], [Vector3(0, 0.168, -0.158), Vector3(0.054, 0, 0), Vector3(0, 0.004, 0.01), Color(0.10, 0.08, 0.06)]], 8)
			_loft(h, [[Vector3(0, 0.236, -0.116), Vector3(0.017, 0, 0), Vector3(0, 0.017, 0), Color(0.86, 0.86, 0.84, 0.5)], [Vector3(0, 0.236, -0.120), Vector3(0.012, 0, 0), Vector3(0, 0.012, 0), Color(0.86, 0.86, 0.84, 0.5)]], 6)
		"stahl":                                         # a steel helmet, flared over the ears and neck
			var g := Color(0.23, 0.26, 0.24)
			_loft(h, _smooth([_tip(_y(0.142, 0.126, 0.138, g, 0, 0.012), 0.042), _tip(_y(0.186, 0.112, 0.124, g, 0, 0.005), 0.020), _y(0.245, 0.104, 0.116, g), _y(0.295, 0.078, 0.088, g), _y(0.325, 0.030, 0.034, g), _y(0.332, 0.004, 0.004, g)], 2), 24)
			_loft(h, [[Vector3(0, 0.180, -0.112), Vector3(0.092, 0, 0), Vector3(0, 0.006, 0.01), g], [Vector3(0, 0.168, -0.146), Vector3(0.070, 0, 0), Vector3(0, 0.005, 0.01), g]], 8)
		"pot":                                           # a round one with a red star
			var g := Color(0.33, 0.35, 0.18)
			_loft(h, _smooth([_tip(_y(0.165, 0.118, 0.130, g), 0.018), _y(0.220, 0.110, 0.122, g), _y(0.285, 0.082, 0.092, g), _y(0.322, 0.030, 0.034, g), _y(0.330, 0.004, 0.004, g)], 2), 24)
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
					_feather(_feathers, Transform3D(Basis(Vector3.RIGHT, 0.35 - a * 0.75), p + Vector3(0.012 * s, 0.015 + 0.072 * n, 0.015)), 0.36, 0.085, Color(0.95, 0.94, 0.90).darkened(0.06 * float((i + n) % 2)), Vector3.UP, Vector3.RIGHT * s)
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
