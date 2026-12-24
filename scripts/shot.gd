extends Node3D
## A bullet you can see: a flash at the muzzle, a glowing streak that flies to where it goes, and there dust, sparks and a mark on the wall.
## Shot.fire(town, from, to, {...}) on every computer. It only shows; who's hit is settled elsewhere.
##   "col": the streak's colour   "hit": is something solid there   "normal": which way it faces   "body": it went into somebody   "water": a jet of water

const SPEED := 240.0
const ROCKET := 85.0              # "rocket": slower, fatter, with smoke behind it

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _o := {}
var _t := 0.0
var _long := 0.0
var _streak := MeshInstance3D.new()
var _flash: MeshInstance3D
var _light := OmniLight3D.new()
static var _box: BoxMesh
static var _mats := {}
static var _star: QuadMesh
static var _marks: Array[Node3D] = []


static func fire(town: Node3D, from: Vector3, to: Vector3, o := {}) -> void:
	var lv: Node = town.level if "level" in town else null
	if lv != null and "replay" in lv and lv.replay != null and not o.has("again"):          # (how you went down: replay.gd)
		if lv.replay.playing and lv.replay._ui.visible:
			return
		lv.replay.shot(from, to, o)
	var s: Node3D = load("res://scripts/shot.gd").new()
	s._from = from
	s._to = to
	s._o = o
	town.add_child(s)


static func _mat(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = c
		m.disable_fog = true
		_mats[c] = m
	return _mats[c]


func _ready() -> void:
	if _box == null:
		_box = BoxMesh.new()
		_star = QuadMesh.new()
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 0.9, 1), Color(1.0, 0.72, 0.25, 0.8), Color(1.0, 0.35, 0.05, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.28, 1.0])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.albedo_texture = t
		m.disable_fog = true
		_star.material = m
	_long = maxf(0.1, _from.distance_to(_to))
	_streak.mesh = _box
	_streak.material_override = _mat(_o.get("col", Color(1.0, 0.86, 0.45)))
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streak)
	if not _o.get("water", false):
		_flash = MeshInstance3D.new()
		_flash.mesh = _star
		_flash.scale = Vector3.ONE * float(_o.get("flash", 0.5)) * randf_range(0.8, 1.2)
		_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_flash)
		_flash.global_position = _from
		_light.light_color = Color(1.0, 0.72, 0.38)
		_light.omni_range = 9.0
		_light.light_energy = 1.6
		add_child(_light)
		_light.global_position = _from
	if _o.has("rocket"):
		_trail()
	_process(0.0)


func _process(dt: float) -> void:
	_t += dt
	var fast := ROCKET if _o.has("rocket") else SPEED
	var head := minf(_long, _t * fast + (0.4 if _o.has("rocket") else 3.0))                   # (never too short to see, even in the first frame)
	var tail := maxf(0.0, _t * fast - (1.2 if _o.has("rocket") else 4.5))
	if _flash and _t > 0.06:
		_flash.queue_free()
		_flash = null
		_light.visible = false
	if tail >= _long:
		set_process(false)
		_streak.visible = false
		_arrive()
		return
	var d := (_to - _from) / _long
	var mid := _from + d * (head + tail) * 0.5
	var cam := get_viewport().get_camera_3d()
	var far := cam.global_position.distance_to(mid) if cam else 10.0
	var wide := (0.012 + far * 0.0015) * (3.0 if _o.get("water", false) else (4.0 if _o.has("rocket") else 1.0))          # (as wide on the screen near as far)
	_streak.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT).scaled_local(Vector3(wide, wide, maxf(0.05, head - tail))), mid)


## The smoke a rocket leaves in the air, a puff every couple of metres, as it passes
func _trail() -> void:
	var p := CPUParticles3D.new()
	p.amount = clampi(int(_long / 1.5), 4, 60)
	p.lifetime = 1.6
	p.one_shot = true
	p.explosiveness = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.05, 0.05, _long * 0.5)
	p.gravity = Vector3(0, 0.35, 0)
	p.initial_velocity_max = 0.3
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.5
	var b := BoxMesh.new()
	b.size = Vector3.ONE * 0.10
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.72, 0.72, 0.70)
	b.material = m
	p.mesh = b
	add_child(p)
	var d := (_to - _from) / _long
	p.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT), (_from + _to) * 0.5)
	p.emitting = true


func _arrive() -> void:
	if _o.get("hit", false):
		var n: Vector3 = _o.get("normal", Vector3.UP)
		_burst(n, Color(0.62, 0.58, 0.52), 10, 2.6, 0.05)
		if not _o.get("body", false) and not _o.get("water", false):
			_burst(n, Color(1.0, 0.75, 0.30), 7, 5.0, 0.022, true)
			_hole(n)
	get_tree().create_timer(1.7 if _o.has("rocket") else 0.8, false).timeout.connect(queue_free)


func _burst(n: Vector3, c: Color, many: int, fast: float, size: float, glow := false) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = many
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.direction = n
	p.spread = 45.0
	p.initial_velocity_min = fast * 0.4
	p.initial_velocity_max = fast
	p.gravity = Vector3(0, -7, 0)
	var b := BoxMesh.new()
	b.size = Vector3.ONE * size
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.material = m
	p.mesh = b
	add_child(p)
	p.global_position = _to
	p.emitting = true


## A mark where it struck; the oldest go when there are too many
func _hole(n: Vector3) -> void:
	var h := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.035
	c.bottom_radius = 0.05
	c.height = 0.008
	c.radial_segments = 8
	c.rings = 1
	h.mesh = c
	if not _mats.has("hole"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.05, 0.045, 0.04)
		_mats["hole"] = m
	h.material_override = _mats["hole"]
	h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(h)
	h.global_position = _to + n * 0.006
	if absf(n.y) < 0.98:
		h.global_basis = Basis(Quaternion(Vector3.UP, n))
	_marks = _marks.filter(func(q: Variant) -> bool: return is_instance_valid(q))
	_marks.append(h)
	if _marks.size() > 80:
		_marks.pop_front().queue_free()
