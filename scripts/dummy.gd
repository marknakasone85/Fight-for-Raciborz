extends StaticBody3D
## A straw man to practise on. Knock it down for a gold złoty; it gets up again.

var hp := 100.0
var town: Node3D
var n := 0                 # which one this is
var down := false
var _tilt := Node3D.new()


func _ready() -> void:
	add_to_group("target")
	add_child(_tilt)
	var straw := StandardMaterial3D.new()
	straw.albedo_color = Color(0.74, 0.58, 0.28)
	straw.roughness = 1.0
	straw.albedo_texture = _straw()
	straw.uv1_scale = Vector3(3, 2, 1)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.19, 0.11)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.62, 0.08, 0.08)
	red.roughness = 0.95
	for q in [["c", 0.045, 1.9, 0.045, Vector3(0, 0.95, 0), Vector3.ZERO, wood], ["c", 0.035, 1.35, 0.035, Vector3(0, 1.38, 0), Vector3(0, 0, PI / 2), wood],
			["c", 0.20, 0.72, 0.25, Vector3(0, 1.10, 0), Vector3.ZERO, straw], ["c", 0.095, 0.48, 0.075, Vector3(0.40, 1.38, 0), Vector3(0, 0, -PI / 2), straw],
			["c", 0.095, 0.48, 0.075, Vector3(-0.40, 1.38, 0), Vector3(0, 0, PI / 2), straw], ["b", 0.155, 0.36, 0, Vector3(0, 1.72, 0), Vector3.ZERO, straw],
			["c", 0.212, 0.07, 0.212, Vector3(0, 0.84, 0), Vector3.ZERO, red], ["c", 0.255, 0.05, 0.255, Vector3(0, 1.30, 0), Vector3.ZERO, red]]:
		var mi := MeshInstance3D.new()
		if q[0] == "c":
			var c := CylinderMesh.new()
			c.bottom_radius = q[1]
			c.height = q[2]
			c.top_radius = q[3]
			c.radial_segments = 14
			mi.mesh = c
		else:
			var s := SphereMesh.new()
			s.radius = q[1]
			s.height = q[2]
			mi.mesh = s
		mi.position = q[4]
		mi.rotation = q[5]
		mi.material_override = q[6]
		_tilt.add_child(mi)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.9
	cs.shape = cap
	cs.position.y = 0.95
	add_child(cs)


static var _tex: ImageTexture
static func _straw() -> ImageTexture:
	if _tex == null:
		var im := Image.create(64, 64, false, Image.FORMAT_RGB8)
		var r := RandomNumberGenerator.new()
		r.seed = 7
		for x in 64:
			var v := r.randf_range(0.55, 1.0)
			for y in 64:
				if r.randf() < 0.08:
					v = r.randf_range(0.5, 1.05)
				im.set_pixel(x, y, Color(v, v, v))
		im.generate_mipmaps()
		_tex = ImageTexture.create_from_image(im)
	return _tex


## Somebody on this computer has hit it: the host decides what comes of that
func hit(arm: int, from: Vector3, _at := Vector3.ZERO) -> void:
	if not down:
		town.together.strike(n, arm, from)


## What everybody sees
func show_hit(left: float, from: Vector3) -> void:
	if down:
		return
	hp = left
	var push := (global_basis.inverse() * from).normalized()
	var t := create_tween()
	if hp > 0.0:
		t.tween_property(_tilt, "rotation", Vector3(push.z, 0, -push.x) * 0.22, 0.05)
		t.tween_property(_tilt, "rotation", Vector3.ZERO, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		return
	down = true
	t.tween_property(_tilt, "rotation", Vector3(push.z, 0, -push.x) * 1.5, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_interval(3.0)
	t.tween_property(_tilt, "rotation", Vector3.ZERO, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(_up)


func _up() -> void:
	hp = 100.0
	down = false
