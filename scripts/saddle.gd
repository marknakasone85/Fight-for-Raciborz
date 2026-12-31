extends Node3D
## You on your horse, as you see it yourself (asked, 31 December 2026: "riding the horse... as realistic as possible"): a leather saddle under you, your own thighs and boots in the stirrups, your left hand on the reins, and how
## it all moves: a walk rolls you from side to side, a trot throws you up twice a stride, a gallop rocks you to and fro. walker.gd makes one in mount_up("horse"); what others see of you is folk.gd's.

const Smith := preload("res://scripts/gunsmith.gd")
const Hands := preload("res://scripts/hands.gd")
const HAND := Vector3(-0.075, 1.600, -0.480)                # where the reins come back to, over the withers

var walker: CharacterBody3D
var horse: Node3D                                           # a folk.gd, only its horse
var cart := false                                            # on a wagon's seat instead: longer reins, no saddle
var home := HAND
var _hand := Node3D.new()                                   # the left hand and its forearm
var _legs: Array[Node3D] = []
var _reins := MeshInstance3D.new()
var _strip := ImmediateMesh.new()
var _hide: Material
var _t := 0.0


## What your legs wear, by the age
static func _trousers(town: Node3D) -> Color:
	match int(town.year):
		1241: return Color(0.30, 0.24, 0.17)
		1648: return Color(0.20, 0.23, 0.34)
		1683: return Color(0.17, 0.20, 0.31)
		1794: return Color(0.55, 0.52, 0.46)
		1803: return Color(0.12, 0.15, 0.30)
		1920: return Color(0.36, 0.42, 0.48)
		1921, 1943, 1945: return Color(0.24, 0.22, 0.19)
	return Color(0.15, 0.20, 0.31)


func build() -> void:
	var on: Node3D = horse._hbody if not cart else horse
	var town: Node3D = walker.town
	var hide_ := Smith.steel("saddle", Color(0.20, 0.105, 0.055), Color(0.40, 0.25, 0.15), 0.48, 0.9, 0.0)
	var dark := Smith.steel("boot", Color(0.070, 0.050, 0.040), Color(0.22, 0.17, 0.13), 0.42, 0.8, 0.0)
	var s := Node3D.new()
	on.add_child(s)
	on.add_child(_hand)
	if cart:
		home = Vector3(-0.17, 1.80, 0.80)
		_sit(on, town)
	else:
		_leather(s, on, town, hide_, dark)
	_hide = dark
	_reins.mesh = _strip
	on.add_child(_reins)
	_left_hand(dark)
	_hand.position = home


## The saddle, your legs in the stirrups
func _leather(s: Node3D, on: Node3D, town: Node3D, hide_: Material, dark: Material) -> void:
	# the seat: a deep one, high in front and behind
	Smith.add(s, Smith.tube("sd_seat", [Vector3(0, 1.405, 0.430), Vector3(0, 1.350, 0.360), Vector3(0, 1.300, 0.240), Vector3(0, 1.285, 0.080), Vector3(0, 1.300, -0.070), Vector3(0, 1.360, -0.170), Vector3(0, 1.425, -0.215)],
		[Vector2(0.115, 0.018), Vector2(0.170, 0.030), Vector2(0.178, 0.040), Vector2(0.140, 0.042), Vector2(0.105, 0.042), Vector2(0.075, 0.034), Vector2(0.050, 0.024)], Vector3.RIGHT, 26, 7, 2.6), hide_)
	Smith.add(s, Smith.tube("sd_pom", [Vector3(-0.052, 1.415, -0.205), Vector3(0, 1.452, -0.228), Vector3(0.052, 1.415, -0.205)], [Vector2(0.014, 0.014), Vector2(0.020, 0.018), Vector2(0.014, 0.014)], Vector3.UP, 14, 6), dark)
	Smith.add(s, Smith.tube("sd_can", [Vector3(-0.150, 1.330, 0.365), Vector3(-0.090, 1.400, 0.425), Vector3(0, 1.425, 0.445), Vector3(0.090, 1.400, 0.425), Vector3(0.150, 1.330, 0.365)], [Vector2(0.012, 0.012), Vector2(0.014, 0.014), Vector2(0.015, 0.015), Vector2(0.014, 0.014), Vector2(0.012, 0.012)], Vector3.UP, 14, 6), dark)
	for q: float in [-1.0, 1.0]:                              # the flaps your knees lie on
		Smith.add(s, Smith.tube("sd_flap%d" % int(q), [Vector3(0.135 * q, 1.285, 0.060), Vector3(0.222 * q, 1.190, 0.030), Vector3(0.258 * q, 1.050, -0.010), Vector3(0.262 * q, 0.930, -0.030)], [Vector2(0.150, 0.010), Vector2(0.165, 0.011), Vector2(0.155, 0.010), Vector2(0.105, 0.008)], Vector3.BACK, 18, 6, 3.4), hide_)
	var cloth := Smith.steel("breeches%d" % town.year, _trousers(town).darkened(0.28), _trousers(town), 0.95, 0.3, 0.0)
	for q: float in [-1.0, 1.0]:
		var l := Node3D.new()
		on.add_child(l)
		_legs.append(l)
		Smith.add(l, Smith.tube("sd_thigh%d" % int(q), [Vector3(0.105 * q, 1.460, 0.260), Vector3(0.190 * q, 1.430, 0.100), Vector3(0.262 * q, 1.360, -0.060), Vector3(0.300 * q, 1.270, -0.170), Vector3(0.304 * q, 1.180, -0.165)],
			[Vector2(0.098, 0.092), Vector2(0.094, 0.090), Vector2(0.080, 0.078), Vector2(0.066, 0.068), Vector2(0.060, 0.062)], Vector3.RIGHT, 22, 7, 2.1), cloth)
		Smith.add(l, Smith.tube("sd_boot%d" % int(q), [Vector3(0.304 * q, 1.215, -0.170), Vector3(0.306 * q, 1.120, -0.140), Vector3(0.306 * q, 0.980, -0.095), Vector3(0.304 * q, 0.850, -0.070), Vector3(0.304 * q, 0.795, -0.075)],
			[Vector2(0.070, 0.074), Vector2(0.063, 0.070), Vector2(0.058, 0.064), Vector2(0.046, 0.052), Vector2(0.045, 0.056)], Vector3.RIGHT, 20, 6, 2.1), dark)
		Smith.add(l, Smith.tube("sd_foot%d" % int(q), [Vector3(0.304 * q, 0.790, -0.010), Vector3(0.304 * q, 0.790, -0.090), Vector3(0.308 * q, 0.775, -0.180), Vector3(0.312 * q, 0.768, -0.245)], [Vector2(0.036, 0.040), Vector2(0.041, 0.044), Vector2(0.046, 0.032), Vector2(0.034, 0.022)], Vector3.RIGHT, 18, 6, 2.4), dark)
		Smith.add(l, Smith.tube("sd_iron%d" % int(q), [Vector3(0.250 * q, 0.752, -0.150), Vector3(0.248 * q, 0.820, -0.145), Vector3(0.305 * q, 0.885, -0.140), Vector3(0.362 * q, 0.820, -0.145), Vector3(0.360 * q, 0.752, -0.150), Vector3(0.305 * q, 0.744, -0.150), Vector3(0.250 * q, 0.752, -0.150)], [Vector2(0.010, 0.006), Vector2(0.007, 0.006), Vector2(0.008, 0.006), Vector2(0.007, 0.006), Vector2(0.010, 0.006), Vector2(0.022, 0.006), Vector2(0.010, 0.006)], Vector3.BACK, 12, 6), Smith.iron())
		Smith.add(l, Smith.tube("sd_strap%d" % int(q), [Vector3(0.250 * q, 1.200, -0.040), Vector3(0.292 * q, 1.050, -0.090), Vector3(0.305 * q, 0.890, -0.140)], [Vector2(0.013, 0.003), Vector2(0.013, 0.003), Vector2(0.013, 0.003)], Vector3.BACK, 10, 5, 4.0), dark)


## On a wagon: your thighs on the board, your boots against the front of it
func _sit(on: Node3D, town: Node3D) -> void:
	var cloth := Smith.steel("breeches%d" % town.year, _trousers(town).darkened(0.28), _trousers(town), 0.95, 0.3, 0.0)
	var dark := Smith.steel("boot", Color(0.070, 0.050, 0.040), Color(0.22, 0.17, 0.13), 0.42, 0.8, 0.0)
	for q: float in [-1.0, 1.0]:
		var l := Node3D.new()
		on.add_child(l)
		_legs.append(l)
		Smith.add(l, Smith.tube("sc_thigh%d" % int(q), [Vector3(0.11 * q, 1.56, 1.42), Vector3(0.14 * q, 1.57, 1.22), Vector3(0.17 * q, 1.565, 1.02), Vector3(0.18 * q, 1.50, 0.92), Vector3(0.18 * q, 1.40, 0.89)], [Vector2(0.098, 0.090), Vector2(0.092, 0.086), Vector2(0.074, 0.074), Vector2(0.066, 0.068), Vector2(0.060, 0.060)], Vector3.RIGHT, 22, 7, 2.1), cloth)
		Smith.add(l, Smith.tube("sc_boot%d" % int(q), [Vector3(0.18 * q, 1.43, 0.895), Vector3(0.18 * q, 1.30, 0.875), Vector3(0.18 * q, 1.14, 0.855), Vector3(0.18 * q, 1.08, 0.850)], [Vector2(0.069, 0.070), Vector2(0.062, 0.066), Vector2(0.050, 0.054), Vector2(0.046, 0.058)], Vector3.RIGHT, 20, 6, 2.1), dark)
		Smith.add(l, Smith.tube("sc_foot%d" % int(q), [Vector3(0.18 * q, 1.07, 0.90), Vector3(0.18 * q, 1.07, 0.82), Vector3(0.185 * q, 1.06, 0.73), Vector3(0.19 * q, 1.055, 0.67)], [Vector2(0.036, 0.040), Vector2(0.041, 0.044), Vector2(0.046, 0.032), Vector2(0.034, 0.022)], Vector3.RIGHT, 18, 6, 2.4), dark)


## The left hand: upright, the thumb on top, the reins through the fist
func _left_hand(dark: Material) -> void:
	var wear: Array = walker.arms._worn()
	if Hands.there():
		var palm := Vector3(-0.94, 0.0, 0.34).normalized()
		var up := Vector3(0.10, 0.86, -0.50)
		up = (up - palm * palm.dot(up)).normalized()
		var f := MeshInstance3D.new()
		f.transform = Transform3D(Basis(palm, up, palm.cross(up)), Vector3.ZERO)
		var wrist := f.transform * Hands.wrist("fist017", -1.0)
		var elbow := Vector3(-0.255, 0.020, 0.560)
		f.mesh = Hands.real("fist017", -1.0, wear[1], f.transform.basis.inverse() * (elbow - wrist))
		_hand.add_child(f)
		var a := MeshInstance3D.new()
		a.mesh = Hands.sleeve(wear[0], wear[1], false)
		a.transform = Hands.between(elbow, wrist)
		_hand.add_child(a)
		var u := MeshInstance3D.new()                          # the upper arm, up to a shoulder just under your chin
		u.mesh = Hands.upper(wear[0])
		u.transform = Hands.between(Vector3(-0.170, 0.330, 0.800), elbow + Vector3(0.004, -0.012, 0.012))
		_hand.add_child(u)
		Smith.add(_hand, Smith.tube("sd_rein", [Vector3(0.012, -0.012, -0.075), Vector3(0.004, -0.006, -0.030), Vector3(0, 0.004, 0.0), Vector3(-0.004, 0.030, 0.012), Vector3(0.010, 0.046, -0.014)], [Vector2(0.009, 0.0036), Vector2(0.009, 0.0048), Vector2(0.0085, 0.0085), Vector2(0.009, 0.0036), Vector2(0.007, 0.0030)], Vector3.RIGHT, 10, 5, 4.0), dark)
		Smith.add(_hand, Smith.tube("sd_tail", [Vector3(0, -0.030, 0.004), Vector3(0.012, -0.090, 0.020), Vector3(0.060, -0.150, 0.040), Vector3(0.120, -0.200, 0.050)], [Vector2(0.008, 0.0030), Vector2(0.008, 0.0026), Vector2(0.008, 0.0026), Vector2(0.007, 0.0024)], Vector3.BACK, 10, 6, 4.0), dark)


## Both hands on the weapon: the reins lie on the neck meanwhile
func _both() -> bool:
	return walker.arms.visible and walker.arms.two_handed()


## From the bit on both sides back to your fist (or lying on the neck, when you need both hands): two straps that hang a little
func _draw_reins() -> void:
	_strip.clear_surfaces()
	_strip.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _hide)
	var neck: Node3D = horse._hneck
	var to: Transform3D = _reins.global_transform.affine_inverse() * neck.global_transform
	for s: float in [-1.0, 1.0]:
		var a: Vector3 = to * Vector3(0.060 * s, 0.330, -0.705)
		var b: Vector3 = _hand.position + Vector3(0.006 * s, -0.022, -0.030) if _hand.visible else (to * Vector3(0.075 * s, 0.300, 0.060) if not cart else Vector3(0.12 * s, 1.62, 0.95))
		var out := Vector3(0.105 * s, 0, 0)
		var last := []
		for i in 15:
			var k := i / 14.0
			var bow := 4.0 * k * (1.0 - k)
			var p := a.lerp(b, k) + out * bow * (1.0 - 0.45 * k) - Vector3.UP * bow * (0.10 if cart else 0.050 if _hand.visible else 0.085)
			var w := Vector3(0.0016 * s, 0.0095, 0)
			var now := [p - w, p + w]
			if i > 0:
				for q: Array in [[last[0], last[1], now[1]], [last[0], now[1], now[0]], [last[0], now[1], last[1]], [last[0], now[0], now[1]]]:
					for v: Vector3 in q:
						_strip.surface_set_normal(Vector3(s * 0.75, 0.66, 0))
						_strip.surface_set_color(Color(0.1, 0, 0))
						_strip.surface_set_uv(Vector2(k * 0.8, v.y - p.y))
						_strip.surface_add_vertex(v)
			last = now
	_strip.surface_end()


## Every frame while you ride: gives how your head moves (added to where the eyes are), in metres
func move(dt: float, speed: float) -> Vector3:
	_t += dt
	var v := absf(speed)
	var a: float = horse._step * 0.62                          # the same stride the legs go by (folk.gd _ride())
	var walk := smoothstep(0.2, 1.2, v) * (1.0 - smoothstep(2.2, 3.4, v))
	var trot := smoothstep(2.2, 3.4, v) * (1.0 - smoothstep(6.4, 7.6, v))
	var run := smoothstep(6.4, 7.6, v)
	_hand.visible = not _both() and not walker.lying
	var pull := sin(a + 0.3) * (0.012 * walk + 0.014 * trot + 0.050 * run)
	_hand.position = home + Vector3(0.002 * sin(_t * 0.9), 0.3 * pull, -0.7 * pull)
	_hand.rotation = Vector3(pull * 1.2, 0, sin(_t * 0.7) * 0.02)
	_draw_reins()
	for i in 2:                                               # legs give with it
		_legs[i].position = Vector3(0, -0.012 * trot * absf(sin(a)) - 0.010 * run * sin(a), 0)
	horse._hneck.rotation.x += sin(a + 0.3) * (0.05 * walk + 0.10 * run) - 0.10 * run          # it stretches its neck when it runs
	if cart:                                                  # the wheels go over every stone
		return Vector3(0.006 * sin(_t * 5.3), 0.009 * sin(_t * 11.0) + 0.006 * sin(_t * 17.3), 0) * clampf(v / 4.0, 0.0, 1.0)
	var up := 0.012 * walk * sin(a * 2.0) + 0.045 * trot * (absf(sin(a)) - 0.5) + 0.060 * run * sin(a)
	return Vector3((0.022 * walk + 0.008 * trot) * sin(a), up, 0.040 * run * cos(a) + 0.008 * trot * cos(a * 2.0))
