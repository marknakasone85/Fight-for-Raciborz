extends RefCounted
## Arms and legs that bend (asked, December 2026: "the way people look"): where a hand or a foot has to be -> how the shoulder and the elbow, the hip and the knee turn. And how feet go when somebody walks or runs:
## the one on the ground stays where it is while the body goes over it, so nobody skates. folk.gd uses both; `hold` says how each weapon is carried.

const ELBOW := Vector3(0, -0.300, -0.006)          # in the arm's own space, hanging down (folk.gd _build)
const FIST := Vector3(0, -0.560, -0.130)
const KNEE := Vector3(0, -0.430, 0)
const ANKLE := Vector3(0, -0.420, 0)               # from the knee
const HIP := 0.90
const SOLE := 0.050                                # the ankle's this high above the ground

## An arm or a leg as numbers: [how long above, how long below, the angle of the upper half, the bend it's made with, which way it folds]
static var ARM := _kind(ELBOW, FIST - ELBOW, 1.0)
static var LEG := _kind(KNEE, ANKLE, -1.0)

## Weapons: how they're carried, and where the other hand goes on them (as in arms.gd `_glove()`: along the barrel)
const LONG := {"blyskawica": -0.34, "grot": -0.36, "hunting": -0.36, "ukm": -0.36, "musket": -0.40, "charleville": -0.40, "wz29": -0.38, "wz28": -0.38, "komar": -0.30, "ak": -0.36, "mp5": -0.32, "carbine": -0.34, "ur": -0.38, "crossbow": -0.38}
const SHORT := ["vis", "vis100", "pistol", "revolver"]
const POLE := ["spear", "kosa", "kopia", "lanca"]
const BOWS := ["bow", "hornbow"]


static func hold(id: String) -> String:
	return "long" if LONG.has(id) else ("short" if id in SHORT else ("pole" if id in POLE else ("bow" if id in BOWS else ("blade" if id != "" else ""))))


static func _kind(a: Vector3, b: Vector3, way: float) -> PackedFloat32Array:
	var aa := atan2(a.z, a.y)
	return PackedFloat32Array([a.length(), b.length(), aa, wrapf(atan2(b.z, b.y) - aa, -PI, PI), way])


## to: where the hand or foot goes, seen from the shoulder or hip; pole: which way the elbow or knee sticks out. Gives how the upper half turns; `joint` is the elbow's or knee's own bend, about x.
static var joint := 0.0
static func bend(l: PackedFloat32Array, to: Vector3, pole: Vector3) -> Basis:
	var a := l[0]
	var b := l[1]
	var way := l[4]
	var far := to.length()
	var t := to / maxf(far, 0.0001)
	far = clampf(far, absf(a - b) + 0.05, (a + b) * 0.998)
	joint = way * acos(clampf((far * far - a * a - b * b) / (2.0 * a * b), -1.0, 1.0)) - l[3]
	var h := l[2] + way * acos(clampf((a * a + far * far - b * b) / (2.0 * a * far), -1.0, 1.0))
	var p := pole - t * pole.dot(t)
	if p.length_squared() < 0.0001:
		p = Vector3.UP - t * t.y
	var q := p.normalized() * -way
	var c := cos(h)
	var s := sin(h)
	return Basis(t.cross(q), t * c - q * s, t * s + q * c)


## One foot in the round of a step: at: 0 to 1; duty: how much of it is spent on the ground; half: how far before and behind; lift: how high it swings. Gives how far along, how high, how the foot's tipped (toes up is more)
static func foot(at: float, duty: float, half: float, lift: float, run: float) -> Vector3:
	if at < duty:
		var u := at / duty
		var off := smoothstep(0.60, 1.0, u)             # the heel comes up first
		return Vector3(half * (1.0 - 2.0 * u), 0.075 * off, 0.30 * (1.0 - run) * smoothstep(0.22, 0.0, u) - 0.62 * off)
	var u := (at - duty) / (1.0 - duty)
	var up := sin(PI * pow(u, 0.80))
	return Vector3(lerpf(-half, half, u * u * (3.0 - 2.0 * u)), 0.075 * (1.0 - u) + lift * up, lerpf(-0.62 - 0.65 * run * up, 0.30 * (1.0 - run), smoothstep(0.1, 0.95, u)))


## How a step goes at this speed: [steps' rounds a second, duty, half a stride, lift, how much of a run it is]
static func gait(speed: float, longest: float) -> PackedFloat32Array:
	var run := smoothstep(2.0, 3.4, speed)
	var duty := lerpf(0.63, 0.37, run) - 0.10 * smoothstep(3.4, 7.0, speed)
	var often := maxf(0.72 + 0.20 * speed, speed * duty / (2.0 * longest))
	return PackedFloat32Array([often, duty, speed * duty / often * 0.5, lerpf(0.06, 0.20, run), run])
