extends RefCounted
## Real heads for people (asked, 27 December 2026: "the people in my cryptid forest have seen some improvements"): MakeHuman's free human (CC0), baked by tools/heads.gd into art/heads: one mesh, one picture,
## one shader each. Whose head somebody gets: pick(). Nobody is modelled on a real person. `--old-heads`: face.gd's and hair.gd's, as it was up to 0.9.17.
const DIR := "res://art/heads/"
const MEN := ["you0", "hank", "leo", "wade", "earl"]
const OLD_MEN := ["silas", "dell"]
const WOMEN := ["you1", "sheriff", "jo", "ruth", "maya"]
const DARK := ["ben", "you2"]
const NOT := ["utopek", "strzyga", "skrzat", "witch"]                     # not people
const BARE := ["woman", "guard", "bowman", "hwoman", "babajaga"]           # a cloth or mail over all of the hair
const OWN := {"pope": "silas", "babajaga": "nell", "king": "hank", "captain": "earl", "monk": "silas", "priest": "wade", "hero": "you0", "president": "you0", "clerk": "earl", "leader": "hank", "pmuk": "leo", "pmjp": "dell", "pasha": "earl", "ataman": "hank", "colonel": "wade"}

static var _mats := {}
static var _meshes := {}


static func on(k: String) -> bool:
	return not k in NOT and not Settings.has_arg("old-heads") and ResourceLoader.exists(DIR + "you0.res")


static func pick(k: String, v: int, she: bool, skin: Color) -> String:
	if OWN.has(k):
		return OWN[k]
	if skin.get_luminance() < 0.36:
		return DARK[v % DARK.size()] if not she else "jo"
	if she:
		return WOMEN[v % WOMEN.size()]
	if k in ["man", "smith", "insurgent", "townsman", "kosynier"] and v == 4:
		return OLD_MEN[0]
	return MEN[v % MEN.size()]


static func mesh(who: String) -> Mesh:
	if not _meshes.has(who):
		_meshes[who] = load(DIR + who + ".res")
	return _meshes[who]


static func paint(who: String) -> ShaderMaterial:
	if not _mats.has(who):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/head.gdshader")
		m.set_shader_parameter("pic", load(DIR + who + "_pic.res"))
		m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
		var s: Color = (mesh(who).get_meta("skin") as Color).srgb_to_linear()
		var h: Color = (mesh(who).get_meta("hair") as Color).srgb_to_linear()
		m.set_shader_parameter("skin_was", Vector3(s.r, s.g, s.b))
		m.set_shader_parameter("hair_was", Vector3(h.r, h.g, h.b))
		_mats[who] = m
	return _mats[who]


## q: {who, skin, hair, bald, hat (hair only below this), beard, mask}
static func put(on_: Node3D, q: Dictionary, n: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(q["who"])
	mi.material_override = paint(q["who"])
	mi.visibility_range_end = 340.0
	mi.layers = 4
	var skin: Color = q["skin"]
	skin.a = 1.0
	var hair: Color = q["hair"]
	hair.a = 0.0 if q["bald"] else 1.0
	mi.set_instance_shader_parameter("skin", skin)
	mi.set_instance_shader_parameter("hair", hair)
	mi.set_instance_shader_parameter("how", Vector4(float(n % 97) * 0.618, q["hat"], 0.0, q["mask"]))
	mi.set_instance_shader_parameter("beard", q["beard"] if not q["tash"] else -1.0 - float(q["beard"]))
	on_.add_child(mi)
	return mi
