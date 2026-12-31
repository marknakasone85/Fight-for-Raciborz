extends Node3D
## Your hands on the steering wheel (31 December 2026): they hold it at ten to two and go round with it. walker.gd makes one in mount_up("car"); the wheel is cars.gd inside()'s "Steer"

const Hands := preload("res://scripts/hands.gd")
const RIM := 0.185
const LOCK := 1.05                                          # how far the wheel turns (the hands never let go)

var walker: CharacterBody3D
var wheel: Node3D
var _hands: Array[MeshInstance3D] = []
var _arms: Array[MeshInstance3D] = []
var _elbow: Array[Vector3] = []
var _wrist: Array[Vector3] = []
var _turn := 0.0
var _flat: Basis


func build() -> void:
	_flat = wheel.basis
	var wear: Array = walker.arms._worn()
	for s: float in [1.0, -1.0]:
		var a := 0.42 if s > 0.0 else PI - 0.42
		var up := Vector3(-sin(a), cos(a), 0) * s                # along the rim, the thumb's end up
		var at := Vector3(cos(a), sin(a), 0) * RIM
		var elbow := Vector3(0.27 * s, -0.20, 0.42)
		var m := MeshInstance3D.new()
		var x := Vector3(s, 0, 0)
		x = (x - up * x.dot(up)).normalized()
		var b := Basis(x, up, x.cross(up))
		var to := b.inverse() * (elbow - at)
		var way := Hands.arm("fist017", s)
		b = b * Basis(Vector3.UP, atan2(-to.z, to.x) - atan2(-way.z, way.x))
		m.transform = Transform3D(b, at)
		var w := m.transform * Hands.wrist("fist017", s)
		m.mesh = Hands.real("fist017", s, wear[1], b.inverse() * (elbow - w))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wheel.add_child(m)
		_hands.append(m)
		_wrist.append(w)
		_elbow.append(wheel.transform * elbow)
		var v := MeshInstance3D.new()
		v.mesh = Hands.sleeve(wear[0], wear[1], false)
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(v)
		_arms.append(v)
	steer(0.0, 0.0, 1.0)


## Every physics frame: steer is 1 to the left, -1 to the right
func steer(to: float, speed: float, dt: float) -> void:
	_turn = lerpf(_turn, to * lerpf(LOCK, 0.45, clampf(absf(speed) / 20.0, 0.0, 1.0)), minf(1.0, dt * 6.0))
	wheel.basis = _flat * Basis(Vector3.BACK, _turn)
	for i in _arms.size():
		var w := wheel.transform * _wrist[i]
		var e := _elbow[i]
		_arms[i].transform = Hands.between(e, w - (e - w).normalized() * 0.034)
