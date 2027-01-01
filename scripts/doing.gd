extends Node3D
## Your hands at work (asked: "there is no action and animation" while a task runs): the tool for it, a movement, a sound and a few sparks or crumbs with every stroke. Hangs on your camera, in place of
## the weapon. level.gd _seen() starts and stops it from view["work"] = [[who, words, seconds, x, z], ...], on every computer; others see folk.gd `working`.
## A new "F   ..." that takes time needs a line in HOW (tests/spotlist.py looks).

## what the screen says -> [the movement, the tool, the sound of a stroke, what flies off]
const HOW := {
	"Beat out the fire": ["beat", "sack", "hit", "steam"], "Hold the blade in the fire": ["hold", "blade", "hiss", "spark"], "Hammer it straight": ["hammer", "hammer", "anvil", "spark"],
	"Slip it under the baker's door": ["give", "leaflet", "", ""], "Slip it into the brewer's barrel": ["give", "leaflet", "", ""], "Slip it into the priest's hand": ["give", "leaflet", "", ""], "Give it to the smith": ["give", "leaflet", "", ""],
	"Under the wiper of the milk van": ["give", "leaflet", "", ""], "Into the hymn books": ["give", "leaflet", "", ""], "Through the school letter box": ["give", "leaflet", "", ""], "On the seat of the bus": ["give", "leaflet", "", ""],
	"Fix the wire": ["turn", "pliers", "tick", ""], "Plug it into the set": ["give", "plug", "tick", ""], "Plug Liberty into the mast": ["give", "plug", "tick", "spark"], "Pull out its drive": ["cut", "pliers", "scrap", "spark"], "Cut the wire": ["cut", "pliers", "tick", ""], "Cut the telephone": ["cut", "pliers", "tick", ""], "Cut the chain": ["cut", "cutters", "anvil", "spark"],
	"Tap out the false order": ["tap", "", "tick", ""], "Look under the operator's seat": ["search", "", "step_wood", ""], "Throw the points": ["heave", "lever", "anvil", ""], "Pull on the rope": ["rope", "rope", "step_wood", ""],
	"Put your shoulder to the wheel": ["push", "", "step_wood", ""], "All together: push!": ["push", "", "thunk", ""], "Roll it out from under the van": ["push", "", "step", ""], "Behind the hymn books. Really": ["push", "", "step", ""], "Behind the school": ["push", "", "step", ""],
	"Out of the fountain": ["search", "", "splash", "water"], "Get the gunners out": ["heave", "lever", "anvil", "spark"], "Open the boiler door": ["heave", "lever", "anvil", "steam"], "Uncouple the wagons": ["hammer", "hammer", "anvil", "spark"],
	"Knock on the shutter": ["knock", "", "thunk", ""], "Open the barn": ["push", "", "door", ""], "Open the cells": ["turn", "key", "tick", ""], "Open the old brewmaster's chest": ["turn", "key", "tick", ""], "Turn the handle": ["crank", "crank", "step_wood", "paper"],
	"Tighten the nuts": ["turn", "wrench", "anvil", ""], "Tighten the bolts": ["turn", "wrench", "anvil", ""], "Turn the lamp on": ["give", "", "tick", ""], "Look at the footprint": ["search", "", "step_grass", ""], "Look at the mill": ["search", "", "step_grass", ""],
	"Look into the hut": ["search", "", "step", ""], "Pick up the book in the ashes": ["search", "", "step_grass", "dust"], "Put the pot of pierogi down": ["give", "pot", "", ""], "Tip the pot over": ["heave", "lever", "thunk", "steam"],
	"Draw water from the castle's well": ["rope", "rope", "splash", ""], "Shoulder a sack of malt": ["lift", "sackfull", "thunk", ""], "Shoulder a sack of sulphur": ["lift", "sackfull", "thunk", "dust"], "Pick the hops": ["pick", "", "step_grass", "leaf"],
	"Take a comb of honey": ["give", "knife", "tick", ""], "Pour in the water and the malt": ["pour", "bucket", "pour", "water"], "Throw in the hops": ["pour", "bowl", "step_grass", "leaf"], "Stir in the honey": ["stir", "paddle", "splash", ""],
	"Come with me": ["give", "", "", ""], "Plant the oak": ["dig", "spade", "step_grass", "dirt"], "Shovel coal into the fire": ["dig", "spade", "scrap", "dirt"], "Raise our flag on the train": ["rope", "rope", "tick", ""], "Dig out the clay": ["dig", "spade", "splash", "dirt"], "Dig the first bed (stay with it)": ["dig", "spade", "step_grass", "dirt"],
	"Pour the salt": ["pour", "bowl", "step_snow", "salt"], "Stuff the sheepskin": ["push", "", "step_grass", "leaf"], "Sew it up": ["sew", "needle", "", ""], "Give it a face": ["sew", "needle", "", ""], "Put the sheep down": ["give", "", "thunk", ""],
	"Carry the crate of medicine": ["lift", "sackfull", "thunk", ""], "Start the generator": ["crank", "crank", "anvil", ""], "Open the water main": ["turn", "wrench", "anvil", "water"], "Hand out the pierogi": ["give", "bowl", "", ""],
	"Turn the signpost round": ["push", "", "step_wood", "dust"], "Cut the telephone wire": ["cut", "pliers", "tick", ""], "Let the air out of the tyre": ["turn", "pliers", "hiss", ""], "Open the car door": ["give", "", "anvil", ""],
	"Cut the wires on the charge": ["cut", "pliers", "tick", ""], "Boil the pierogi": ["stir", "paddle", "splash", "steam"], "Cut the padlock": ["cut", "cutters", "anvil", "spark"],
	"Hold the cup for him": ["give", "cup", "gulp", ""], "Spring the snare": ["heave", "lever", "twang", "leaf"], "Cut the ropes": ["saw", "knife", "step_grass", ""], "Pull the wires out and take the charge off": ["cut", "pliers", "tick", ""]}
const EVERY := {"beat": 0.75, "hammer": 0.68, "dig": 1.25, "cut": 0.70, "turn": 0.80, "saw": 0.42, "tap": 0.19, "knock": 0.30, "crank": 0.95, "rope": 0.85, "push": 0.95, "heave": 1.10, "pour": 1.30, "stir": 1.10, "give": 1.60, "search": 1.0, "lift": 2.0, "sew": 0.95, "hold": 1.40, "pick": 0.65}
const FLIES := {"steam": [Color(0.86, 0.86, 0.88), 0.07, 0.9], "spark": [Color(1.0, 0.72, 0.25), 0.012, -6.0], "dirt": [Color(0.26, 0.18, 0.11), 0.035, -8.0], "water": [Color(0.55, 0.72, 0.82), 0.022, -8.0], "leaf": [Color(0.42, 0.58, 0.22), 0.025, -3.0],
	"salt": [Color(0.97, 0.97, 0.98), 0.012, -8.0], "dust": [Color(0.55, 0.52, 0.42), 0.04, 0.3], "paper": [Color(0.66, 0.64, 0.57), 0.05, -3.0]}

var arms: Node3D
var words := ""                    # what's being done, or ""
var secs := 1.0
var t := 0.0
var _how: Array = []
var _strokes := 0
var _away := 0.0                   # you needed the weapon: the tool is down for a moment
var _out := 0.0                    # 0 out of sight, 1 up and working
var _right := Node3D.new()
var _left := Node3D.new()
var _tool: Node3D
var _sleeves: Array[MeshInstance3D] = []
var _light := OmniLight3D.new()


# since 31 December 2026: real hands (hands.gd real()). [how it holds, how thick or which way]: "round" a handle, along Y (it turns about it as the elbow wants), or open: "easy", "flat", "pinch", with where the fingers point and where the palm looks
const Hands := preload("res://scripts/hands.gd")
const OPEN_DOWN := [Vector3(-0.22, 0.42, -0.88), Vector3(-0.12, -0.88, -0.42)]
const HOLDS := {                      # movement or movement_tool -> [the right hand, the left hand]; the right one's ways are those of its tool, the left one's too when it hangs on the tool (ON)
	"beat": [["round", 0.017], ["round", 0.017]], "hammer": [["round", 0.017], ["easy", OPEN_DOWN]], "dig": [["round", 0.017], ["round", 0.017]], "cut": [["round", 0.021], ["pinch", [Vector3(0.40, 0.50, -0.80), Vector3(0.45, -0.80, -0.35)]]],
	"cut_cutters": [["round", 0.017], ["round", 0.017]], "turn": [["round", 0.017], ["easy", OPEN_DOWN]], "turn_pliers": [["round", 0.021], ["easy", OPEN_DOWN]], "turn_key": [["pinch", [Vector3(-0.25, 0.92, -0.30), Vector3(-0.85, -0.25, -0.1)]], ["easy", OPEN_DOWN]],
	"saw": [["round", 0.017], ["easy", OPEN_DOWN]], "tap": [["easy", OPEN_DOWN], ["easy", OPEN_DOWN]], "knock": [["round", 0.017], []], "crank": [["round", 0.017], ["easy", OPEN_DOWN]], "rope": [["round", 0.017], ["round", 0.017]],
	"push": [["flat", [Vector3(-0.10, 0.93, -0.36), Vector3(0.0, -0.36, -0.93)]], ["flat", [Vector3(0.10, 0.93, -0.36), Vector3(0.0, -0.36, -0.93)]]], "heave": [["round", 0.017], ["round", 0.017]],
	"pour": [["easy", [Vector3(0.0, 0.10, -1.0), Vector3(-1.0, 0.10, 0.0)]], ["easy", [Vector3(0.0, 0.10, -1.0), Vector3(1.0, 0.10, 0.0)]]], "stir": [["round", 0.017], ["round", 0.017]],
	"give": [["easy", [Vector3(-0.10, 0.45, -0.9), Vector3(-0.85, -0.50, -0.1)]], []], "give_cup": [["round", 0.036], []], "give_knife": [["round", 0.017], []], "give_plug": [["pinch", [Vector3(-0.30, 0.80, -0.55), Vector3(-0.80, -0.35, 0.0)]], []],
	"give_leaflet": [["pinch", [Vector3(-0.45, 0.70, -0.55), Vector3(-0.60, -0.65, -0.2)]], []], "give_bowl": [["easy", [Vector3(-0.15, 0.10, -1.0), Vector3(-0.80, 0.60, 0.0)]], ["easy", [Vector3(0.15, 0.10, -1.0), Vector3(0.80, 0.60, 0.0)]]],
	"give_pot": [["easy", [Vector3(-0.05, 0.10, -1.0), Vector3(-1.0, 0.15, 0.0)]], ["easy", [Vector3(0.05, 0.10, -1.0), Vector3(1.0, 0.15, 0.0)]]], "lift": [["easy", [Vector3(-0.40, 0.20, -0.9), Vector3(-0.85, 0.35, 0.3)]], ["easy", [Vector3(0.40, 0.20, -0.9), Vector3(0.85, 0.35, 0.3)]]],
	"sew": [["pinch", [Vector3(-0.60, 0.25, -0.75), Vector3(-0.40, -0.90, 0.0)]], ["pinch", [Vector3(0.60, 0.25, -0.75), Vector3(0.40, -0.90, 0.0)]]], "hold": [["round", 0.017], []],
	"pick": [["pinch", [Vector3(-0.35, 0.55, -0.75), Vector3(-0.70, -0.60, -0.2)]], ["pinch", [Vector3(0.35, 0.55, -0.75), Vector3(0.70, -0.60, -0.2)]]], "search": [["easy", OPEN_DOWN], ["easy", OPEN_DOWN]]}
const ON := {"beat": Vector3(-0.115, 0.03, -0.01), "dig": Vector3(0, 0.36, 0), "heave": Vector3(-0.01, -0.17, 0), "stir": Vector3(0, 0.26, 0), "give_pot": Vector3(-0.300, 0.0, -0.08), "give_bowl": Vector3(-0.235, 0.0, -0.05), "pour_bucket": Vector3(-0.245, 0.02, -0.05), "pour": Vector3(-0.235, 0.0, -0.05), "lift": Vector3(-0.375, 0.02, -0.10)}          # where the left hand is on the same tool
var _real := false
var _mesh: Array[MeshInstance3D] = []
var _hold: Array = [[], []]
var _about := [INF, INF]               # how far each hand has gone round its handle


## The hand on what it holds, its wrist towards the elbow: gives where the wrist is, in the camera's space
func _fit(i: int, h: Node3D, elbow: Vector3, dt: float) -> Vector3:
	var q: Array = _hold[i]
	var s := 1.0 if i == 0 else -1.0
	var m := _mesh[i]
	var to := h.basis.inverse() * (elbow - h.position)
	var which: String = q[0]
	if which == "round":
		which = Hands.pose(q[1])
		var a := Hands.arm(which, s)
		var want := atan2(-to.z, to.x) - atan2(-a.z, a.x)                # round the handle, until the forearm's under it
		if Vector2(to.x, to.z).length() > 0.25 * to.length() or _about[i] == INF:
			_about[i] = want if _about[i] == INF else lerp_angle(_about[i], want, minf(1.0, dt * 9.0))
		m.basis = Basis(Vector3.UP, _about[i])
	else:
		var way: Array = q[1]
		if way == OPEN_DOWN and i == 1:                                # (the left one: seen in a mirror)
			way = [way[0] * Vector3(-1, 1, 1), way[1] * Vector3(-1, 1, 1)]
		var x: Vector3 = -(way[1] as Vector3)
		var z: Vector3 = -(way[0] as Vector3).normalized() * s
		x = (x - z * x.dot(z)).normalized()
		m.basis = Basis(x, z.cross(x), z)
		if which != "pinch" or _how[1] == "":                          # (open hands keep their own way, however the tool tips)
			m.basis = h.basis.inverse() * Basis.from_euler(h.rotation * 0.12) * m.basis
	var w := Hands.wrist(which, s)
	var arm := (m.basis.inverse() * to - w).normalized().snappedf(0.08)          # (in small steps: each one's a mesh, kept)
	m.mesh = Hands.real(which, s, arms._worn()[1], arm)
	return h.transform * (m.transform * w)


func _ready() -> void:
	add_child(_right)
	add_child(_left)
	_real = Hands.there()
	if _real:
		for h: Node3D in [_right, _left]:
			var m := MeshInstance3D.new()
			h.add_child(m)
			_mesh.append(m)
			var s := MeshInstance3D.new()
			s.mesh = Hands.sleeve(arms._worn()[0], arms._worn()[1], false)
			add_child(s)
			_sleeves.append(s)
		_lamp()
		return
	arms._glove(_right, "fists")
	var l := Node3D.new()
	_left.add_child(l)
	arms._glove(l, "fists")
	for n: Node3D in [_right, l]:                      # without the sleeve that's fixed to the fist: a forearm comes from below, whichever way the hand turns
		var worn: Node = n.get_child(n.get_child_count() - 1)
		n.remove_child(worn)
		worn.free()
	for m: MeshInstance3D in l.get_children():         # (the left one: the right one in a mirror)
		m.mesh = preload("res://scripts/hands.gd").mirrored(m.mesh, m.transform)
		m.transform = Transform3D()
	for i in 2:
		var s := MeshInstance3D.new()
		s.mesh = preload("res://scripts/hands.gd").sleeve(arms._worn()[0], arms._worn()[1])
		add_child(s)
		_sleeves.append(s)
	_lamp()


func _lamp() -> void:
	_light.omni_range = 1.6                            # (by night too you see what your hands are doing)
	_light.light_energy = 0.35
	_light.shadow_enabled = false
	_light.position = Vector3(0, 0.1, -0.2)
	add_child(_light)
	visible = false


func start(what: String, seconds: float) -> void:
	what = what.trim_prefix("F   ")
	words = what
	secs = maxf(0.1, seconds)
	t = 0.0
	_strokes = 0
	_away = 0.0
	_how = HOW.get(what, ["search", "", "", ""])
	if _tool:
		_tool.queue_free()
	_tool = Node3D.new()
	(_right if not _how[1] in ["rope", "crank"] else self).add_child(_tool)
	if _how[1] != "":
		call("_t_" + _how[1], _tool)
	_about = [INF, INF]
	_hold = HOLDS.get("%s_%s" % [_how[0], _how[1]], HOLDS.get(_how[0], HOLDS["search"]))


func stop() -> void:
	words = ""


## The fire button while you work: the weapon comes up at once, and the tool again when it's quiet
func interrupt() -> void:
	if words != "":
		_away = 1.6


## 0 to 1, for the ring on the screen; below 0: nothing's being done
func progress() -> float:
	return clampf(t / secs, 0.0, 1.0) if words != "" else -1.0


func working() -> bool:
	return _out > 0.02


func _process(dt: float) -> void:
	if words != "":
		t += dt
	_away = maxf(0.0, _away - dt)
	_out = move_toward(_out, 1.0 if words != "" and _away <= 0.0 else 0.0, dt * 5.0)
	visible = _out > 0.02
	if not visible or _how.is_empty():
		return
	var every: float = EVERY[_how[0]]
	var n := t / every
	var p := fposmod(n, 1.0)
	_pose(_how[0], p, t)
	if _real:
		_both(p)
	for i in 2:                                        # from the elbow, out of sight below, to the wrist
		var h := _right if i == 0 else _left
		_sleeves[i].visible = h.visible
		var elbow := Vector3(0.36 if i == 0 else -0.36, -0.74, -0.06)
		var wrist := h.position + (elbow - h.position).normalized() * 0.03
		if _real:
			if not h.visible:
				continue
			wrist = _fit(i, h, elbow, dt)
			wrist -= (elbow - wrist).normalized() * 0.036             # (so that the cuff covers where the skin ends)
		var y := wrist - elbow
		var x := y.cross(Vector3.BACK).normalized()
		_sleeves[i].transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (elbow + wrist) * 0.5)
	position = Vector3(0, (smoothstep(0.0, 1.0, _out) - 1.0) * 0.55, 0)
	var hits: float = {"beat": 0.45, "hammer": 0.45, "dig": 0.35, "knock": 0.5, "heave": 0.5, "give": 0.45, "lift": 0.3}.get(_how[0], 0.5)
	if int(n + 1.0 - hits) > _strokes and words != "" and _away <= 0.0:
		_strokes = int(n + 1.0 - hits)
		if _how[2] != "":
			Sfx.near(_how[2], -5.0)
		if _how[3] != "":
			_fly(_how[3])


# ------------------------------------------------------------------ how it moves: p goes 0 to 1 with each stroke
const R := Vector3(0.20, -0.24, -0.50)
const L := Vector3(-0.20, -0.26, -0.50)

## With real hands both have to be where the tool is
func _both(p: float) -> void:
	var key := "%s_%s" % [_how[0], _how[1]]
	_left.visible = not (_hold[1] as Array).is_empty()
	match key:
		"crank_crank":                                                   # on the red handle, which goes round with it
			_put(_right, _tool.transform * Vector3(0.105, 0.10, 0), Vector3(0, 0, PI * 0.5))
		"rope_rope":
			for h: Node3D in [_right, _left]:
				h.position = Vector3(0.01, h.position.y, -0.55)
		"cut_cutters":                                                   # one handle each
			var s := smoothstep(0.1, 0.5, p) - smoothstep(0.6, 0.95, p)
			_put(_right, Vector3(0.045 + 0.055 * (1.0 - s), -0.24, -0.52), Vector3(-1.05, 0, 0.30 - 0.22 * s))
			_put(_left, Vector3(-0.045 - 0.055 * (1.0 - s), -0.24, -0.52), Vector3(-1.05, 0, -0.30 + 0.22 * s))
			_tool.transform = _right.transform.affine_inverse() * Transform3D(Basis.from_euler(Vector3(-1.05, 0, 0)), Vector3(0, -0.24, -0.52))
			_tool.get_node("jaw").rotation.z = -0.30 + 0.22 * s
			_tool.get_node("still").rotation.z = 0.30 - 0.22 * s
		_:
			var on: Vector3 = ON.get(key, ON.get(_how[0], Vector3.ZERO))
			if on != Vector3.ZERO and _left.visible:
				_left.transform = _right.transform * Transform3D(Basis(), on)


func _put(n: Node3D, at: Vector3, turn := Vector3.ZERO) -> void:
	n.position = at
	n.rotation = turn


func _pose(how: String, p: float, all: float) -> void:
	var down := smoothstep(0.22, 0.45, p) - smoothstep(0.55, 1.0, p)          # up, a blow, back
	var in_out := sin(PI * p)
	var go := sin(TAU * p)
	_right.visible = true
	_left.visible = true
	match how:
		"beat":
			_put(_right, R + Vector3(-0.08, 0.14 - 0.24 * down, -0.18 - 0.12 * down), Vector3(0.10 - 1.30 * down, 0, 0.10))
			_put(_left, L + Vector3(0.16, 0.14 - 0.26 * down, -0.12 - 0.12 * down), Vector3(0.6 - 1.4 * down, 0, 0))
		"hammer":
			_put(_right, R + Vector3(-0.05, 0.18 - 0.22 * down, -0.10), Vector3(0.70 - 1.75 * down, 0, 0.12))
			_put(_left, L + Vector3(0.06, -0.02, -0.14), Vector3(-1.2, 0, 0.3))
		"dig":
			var dig := smoothstep(0.10, 0.35, p) - smoothstep(0.45, 0.70, p)
			var toss := smoothstep(0.50, 0.70, p) - smoothstep(0.80, 1.0, p)
			_put(_right, R + Vector3(-0.10 + (0.06 if _real else 0.16) * toss, 0.10 - 0.16 * dig + 0.10 * toss, -0.12 - 0.10 * dig), Vector3(PI - 0.55 + 0.25 * dig - (0.35 if _real else 0.75) * toss, 0.25 * toss, 0.15))
			_put(_left, L + Vector3(0.20 + 0.16 * toss, -0.10 - 0.14 * dig + 0.14 * toss, -0.22 - 0.10 * dig), Vector3(-0.6, 0, 0.2))
		"cut":
			var s := smoothstep(0.1, 0.5, p) - smoothstep(0.6, 0.95, p)
			_put(_right, R + Vector3(-0.13, 0.05, -0.12 - 0.03 * s), Vector3(-1.15, 0.10 * s, 0.25))
			_put(_left, L + Vector3(0.10 + 0.03 * s, 0.04, -0.14), Vector3(-1.1, 0, -0.2))
			if _tool.has_node("jaw"):
				_tool.get_node("jaw").rotation.z = 0.42 * (1.0 - s)
		"turn":
			var w := smoothstep(0.05, 0.55, p) - smoothstep(0.62, 0.98, p)
			_put(_right, R + Vector3(-0.10 - 0.08 * w, 0.06 - 0.10 * w, -0.14), Vector3(-1.1, 0.0, 0.7 - 1.5 * w))
			_put(_left, L + Vector3(0.08, 0.0, -0.12), Vector3(-1.0, 0, 0.2))
		"saw":
			_put(_right, R + Vector3(-0.12, 0.02, -0.12 + 0.07 * go), Vector3(-1.25, 0.35, 0.3))
			_put(_left, L + Vector3(0.10, 0.02, -0.16), Vector3(-0.8, 0, 0.1))
		"tap":
			_put(_right, R + Vector3(-0.10, -0.02 - 0.018 * maxf(0.0, go), -0.12), Vector3(-1.0, 0, 0))
			_put(_left, L + Vector3(0.02, -0.04, -0.06), Vector3(-1.0, 0, 0))
		"knock":
			var on := 1.0 if fposmod(all, 1.5) < 0.95 else 0.0              # three knocks, and listen
			_put(_right, R + Vector3(-0.12, 0.17, -0.06 - 0.13 * maxf(0.0, go) * on), Vector3(0.25, 0, 0.1))
			_left.visible = false
		"crank":
			var a := TAU * p
			_put(_right, Vector3(0.10 + 0.02 * sin(a), -0.20 + 0.10 * cos(a), -0.56 + 0.10 * sin(a)), Vector3(-0.3, 0, PI * 0.5))
			_put(_left, L + Vector3(0.0, 0.0, -0.08), Vector3(-1.1, 0, 0.1))
			_put(_tool, Vector3(-0.02, -0.20, -0.56), Vector3(-a, 0, 0))
		"rope":
			var h := p if int(all / float(EVERY["rope"])) % 2 == 0 else 1.0 - p
			var u := smoothstep(0.0, 1.0, h)
			_put(_right, Vector3(0.05, lerpf(-0.30, 0.10, u), -0.52), Vector3.ZERO)
			_put(_left, Vector3(-0.03, lerpf(0.10, -0.30, u), -0.52), Vector3.ZERO)
			_put(_tool, Vector3(0.01, 0.0, -0.55))
		"push":
			var f := smoothstep(0.0, 0.5, p) - smoothstep(0.6, 1.0, p)
			var shake := 0.004 * sin(all * 41.0) * f
			_put(_right, R + Vector3(-0.02 + shake, 0.10, -0.06 - 0.12 * f), Vector3(-0.35, 0, 0.12))
			_put(_left, L + Vector3(0.02 + shake, 0.10, -0.06 - 0.12 * f), Vector3(-0.35, 0, -0.12))
		"heave":
			var f := smoothstep(0.05, 0.60, p) - smoothstep(0.75, 1.0, p)
			_put(_right, R + Vector3(-0.14, 0.14 - 0.18 * f, -0.18 + 0.12 * f), Vector3(-0.75 + 0.85 * f, 0, 0))
			_put(_left, L + Vector3(0.22, 0.02 - 0.18 * f, -0.16 + 0.12 * f), Vector3(-0.75 + 0.85 * f, 0, 0))
		"pour":
			_put(_right, R + Vector3(-0.10, 0.12 + 0.02 * go, -0.10), Vector3(-0.25 - 1.15 * smoothstep(0.0, 0.5, all) - 0.12 * go, 0, 0.15))
			_put(_left, L + Vector3(0.16, 0.08, -0.12), Vector3(-0.8, 0, -0.1))
		"stir":
			_put(_right, R + Vector3(-0.14 + 0.09 * go, 0.12, -0.16 + 0.09 * cos(TAU * p)), Vector3(PI - 0.35 + 0.12 * cos(TAU * p), 0, 0.15 * go))
			_put(_left, L + Vector3(0.12 + 0.05 * go, -0.02, -0.18 + 0.05 * cos(TAU * p)), Vector3(-0.3, 0, 0.1))
		"give":                                                          # one long reach, held till it's done
			var f := smoothstep(0.0, 0.45, t / secs) - smoothstep(0.92, 1.0, t / secs)
			_put(_right, R + Vector3(-0.12, 0.06 + 0.006 * go, 0.08 - 0.26 * f), Vector3(-0.45, 0, 0.1))
			_left.visible = false
		"lift":
			var f := smoothstep(0.15, 0.9, t / secs)
			_put(_right, R + Vector3(-0.06, -0.12 + 0.34 * f, -0.10), Vector3(0.2 * f, 0, 0.1))
			_put(_left, L + Vector3(0.14, -0.14 + 0.30 * f, -0.10), Vector3(0.1, 0, -0.1))
		"sew":
			_put(_right, R + Vector3(-0.14 + 0.05 * go, 0.05 + 0.09 * in_out, -0.10 + 0.05 * in_out), Vector3(-0.8, 0, 0.4 * go))
			_put(_left, L + Vector3(0.13, 0.02, -0.13), Vector3(-1.0, 0, 0))
		"hold":
			_put(_right, R + Vector3(-0.08, 0.02, -0.14 + 0.02 * go), Vector3(-1.35, 0.0, 0.10 + 0.14 * go))
			_left.visible = false
		"pick":
			_put(_right, R + Vector3(-0.08 + 0.04 * go, 0.14 - 0.12 * p, -0.12 - 0.06 * in_out), Vector3(-0.2, 0, 0.2))
			_put(_left, L + Vector3(0.08 - 0.04 * go, 0.02 + 0.12 * p, -0.12 - 0.06 * (1.0 - in_out)), Vector3(-0.2, 0, -0.2))
		_:                                                               # "search": parting the grass, turning things over
			_put(_right, R + Vector3(-0.04 + 0.08 * go, 0.0, -0.14 - 0.05 * in_out), Vector3(-1.05, 0.2 * go, 0.2))
			_put(_left, L + Vector3(0.04 + 0.07 * sin(TAU * p + 1.9), 0.0, -0.14 - 0.04 * (1.0 - in_out)), Vector3(-1.05, 0.2 * go, -0.2))


func _fly(what: String) -> void:
	var q: Array = FLIES[what]
	var c := CPUParticles3D.new()
	c.one_shot = true
	c.amount = 12 if what != "steam" else 7
	c.lifetime = 0.55 if what != "steam" else 1.1
	c.explosiveness = 0.9
	c.direction = Vector3(0, 1, -0.4)
	c.spread = 50.0
	c.initial_velocity_min = 0.5
	c.initial_velocity_max = 1.7 if what != "steam" else 0.7
	c.gravity = Vector3(0, q[2], 0)
	var b := BoxMesh.new()
	b.size = Vector3.ONE * float(q[1])
	var m := StandardMaterial3D.new()
	m.albedo_color = q[0]
	if what == "spark":
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.material = m
	c.mesh = b
	if what in ["dirt", "water", "salt", "dust"]:                      # crumbs and drops, not cubes
		var o := SphereMesh.new()
		o.radius = float(q[1]) * 0.62
		o.height = float(q[1]) * (1.0 if what == "dirt" else 1.4)
		o.radial_segments = 7
		o.rings = 3
		o.material = m
		c.mesh = o
		c.scale_amount_min = 0.35
		c.scale_amount_max = 1.1
		c.angle_max = 180.0
	elif what == "leaf":
		b.size = Vector3(float(q[1]) * 1.6, float(q[1]) * 0.9, 0.001)
		c.angle_max = 360.0
		c.angular_velocity_max = 500.0
		c.scale_amount_min = 0.5
	if what == "paper":
		b.size = Vector3(0.10, 0.003, 0.14)
	if what == "steam" and arms.town.get("era") and arms.town.era.has_method("_puff"):          # soft, not in cubes
		c.mesh = arms.town.era._puff(0.42, false)
		c.anim_offset_max = 1.0
		c.angle_min = -180.0
		c.angle_max = 180.0
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.92, 0.92, 0.93, 0.0), Color(0.90, 0.90, 0.92, 0.55), Color(0.90, 0.90, 0.92, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
		c.color_ramp = g
	arms.town.add_child(c)
	c.global_position = global_transform * Vector3(0.0, -0.22, -0.95)
	c.emitting = true
	get_tree().create_timer(1.5).timeout.connect(c.queue_free)


# ------------------------------------------------------------------ the tools: along y, held at 0
func _p(n: Node3D, shape: String, size: Vector3, at: Vector3, turn: Vector3, mat: String) -> void:
	arms._part(n, shape, size, at, turn, mat)


func _t_sack(n: Node3D) -> void:                # a wet sack, swung by one end
	for i in 6:
		_p(n, "box", Vector3(0.15 + 0.010 * i, 0.070, 0.022), Vector3(-0.05 + 0.010 * (i % 2), 0.09 + i * 0.062, -0.012 * i * i * 0.4), Vector3(-0.07 * i, 0.06 * (i % 2), 0), "tan")


func _t_sackfull(n: Node3D) -> void:
	_p(n, "ball", Vector3(0.20, 0.27, 0.17), Vector3(-0.17, 0.10, -0.12), Vector3(0, 0, 0.15), "cord")
	_p(n, "cyl", Vector3(0.05, 0.10, 0.075), Vector3(-0.13, 0.36, -0.12), Vector3.ZERO, "cord")


func _t_blade(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.013, 0.30, 0.013), Vector3(0, 0.05, 0), Vector3.ZERO, "dark")
	for i in 7:
		_p(n, "box", Vector3(0.045 - 0.004 * i, 0.10, 0.006), Vector3(-0.012 * i * i * 0.35, 0.22 + i * 0.085, 0), Vector3(0, 0, 0.09 * i), "steel" if i < 2 else "trace")


func _t_hammer(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.014, 0.40, 0.016), Vector3(0, 0.13, 0), Vector3.ZERO, "ash")
	_p(n, "box", Vector3(0.048, 0.055, 0.15), Vector3(0, 0.33, -0.01), Vector3.ZERO, "steel")


func _t_leaflet(n: Node3D) -> void:
	for i in 3:
		_p(n, "box", Vector3(0.13, 0.18, 0.002), Vector3(-0.03 + 0.004 * i, 0.11, -0.014 - 0.003 * i), Vector3(-0.35, 0, 0.05 * i), "paper")
	for i in 5:
		_p(n, "box", Vector3(0.09, 0.006, 0.002), Vector3(-0.026, 0.07 + 0.024 * i, -0.004 - 0.009 * i), Vector3(-0.35, 0, 0), "dark")


func _t_plug(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.018, 0.09, 0.014), Vector3(0, 0.07, 0), Vector3.ZERO, "dark")
	_p(n, "cyl", Vector3(0.006, 0.06, 0.004), Vector3(0, 0.14, 0), Vector3.ZERO, "brass")
	_p(n, "cyl", Vector3(0.006, 0.40, 0.006), Vector3(0.0, -0.20, 0.03), Vector3(0.2, 0, 0), "dark")


func _nips(n: Node3D, long: float, wide: float) -> void:
	for s: float in [-1.0, 1.0]:
		var half := Node3D.new()
		half.name = "jaw" if s > 0.0 else "still"
		half.position.y = long
		n.add_child(half)
		_p(half, "box", Vector3(wide, long * 0.9, wide), Vector3(0.012 * s, -long * 0.45, 0), Vector3(0, 0, 0.05 * s), "red")
		_p(half, "box", Vector3(wide * 1.3, long * 0.36, wide * 0.8), Vector3(-0.007 * s, long * 0.17, 0), Vector3(0, 0, 0.10 * s), "steel")


func _t_pliers(n: Node3D) -> void:
	_nips(n, 0.13, 0.018)


func _t_cutters(n: Node3D) -> void:
	_nips(n, 0.34, 0.026)


func _t_lever(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.014, 0.85, 0.014), Vector3(-0.02, 0.18, 0), Vector3(0, 0, 0.04), "dark")


func _t_rope(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.011, 2.2, 0.011), Vector3(0, 0.2, 0), Vector3.ZERO, "cord")


func _t_crank(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.012, 0.10, 0.012), Vector3(0.0, 0.05, 0), Vector3.ZERO, "steel")
	_p(n, "cyl", Vector3(0.016, 0.13, 0.016), Vector3(0.09, 0.10, 0), Vector3(0, 0, PI * 0.5), "red")
	_p(n, "cyl", Vector3(0.05, 0.03, 0.05), Vector3(-0.03, 0, 0), Vector3(0, 0, PI * 0.5), "dark")


func _t_key(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.006, 0.13, 0.006), Vector3(0, 0.060, 0), Vector3.ZERO, "brass")
	_p(n, "box", Vector3(0.030, 0.035, 0.006), Vector3(0.016, 0.105, 0), Vector3.ZERO, "brass")
	for i in 4:                                     # the rest of the bunch
		_p(n, "cyl", Vector3(0.005, 0.09, 0.005), Vector3(0.02 + 0.012 * i, -0.07, 0.02), Vector3(0.2 * i, 0, 0.3), "steel")


func _t_wrench(n: Node3D) -> void:
	_p(n, "box", Vector3(0.022, 0.30, 0.012), Vector3(0, 0.10, 0), Vector3.ZERO, "steel")
	for s: float in [-1.0, 1.0]:
		_p(n, "box", Vector3(0.018, 0.055, 0.014), Vector3(0.020 * s, 0.27, 0), Vector3(0, 0, -0.2 * s), "steel")


func _t_pot(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.13, 0.16, 0.15), Vector3(-0.15, 0.02, -0.08), Vector3.ZERO, "dark")
	for i in 5:
		_p(n, "ball", Vector3(0.045, 0.025, 0.03), Vector3(-0.15 + 0.07 * cos(i * 1.3), 0.105, -0.08 + 0.07 * sin(i * 1.3)), Vector3(0, i, 0), "cord")


func _t_bucket(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.10, 0.22, 0.13), Vector3(-0.12, 0.06, -0.05), Vector3.ZERO, "wood")
	for y: float in [-0.01, 0.12]:
		_p(n, "cyl", Vector3(0.118, 0.02, 0.122), Vector3(-0.12, y, -0.05), Vector3.ZERO, "dark")


func _t_bowl(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.06, 0.08, 0.12), Vector3(-0.11, 0.06, -0.05), Vector3.ZERO, "ash")
	_p(n, "ball", Vector3(0.10, 0.03, 0.10), Vector3(-0.11, 0.10, -0.05), Vector3.ZERO, "white")


func _t_paddle(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.014, 0.75, 0.014), Vector3(0, 0.18, 0), Vector3.ZERO, "ash")
	_p(n, "box", Vector3(0.09, 0.20, 0.016), Vector3(0, 0.62, 0), Vector3.ZERO, "ash")


func _t_spade(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.015, 0.72, 0.015), Vector3(0, 0.20, 0), Vector3.ZERO, "ash")
	_p(n, "cyl", Vector3(0.013, 0.13, 0.013), Vector3(0, -0.16, 0), Vector3(0, 0, PI * 0.5), "ash")
	_p(n, "box", Vector3(0.17, 0.22, 0.010), Vector3(0, 0.66, 0), Vector3(0.08, 0, 0), "steel")


func _t_needle(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.0035, 0.12, 0.001), Vector3(0, 0.09, 0), Vector3(0, 0, 0.5), "steel")
	_p(n, "cyl", Vector3(0.002, 0.32, 0.002), Vector3(-0.06, -0.06, 0), Vector3(0, 0, -0.5), "white")


func _t_cup(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.034, 0.10, 0.036), Vector3(0, 0.012, 0), Vector3.ZERO, "steel")


func _t_knife(n: Node3D) -> void:
	_p(n, "cyl", Vector3(0.014, 0.11, 0.013), Vector3(0, 0.02, 0), Vector3.ZERO, "wood")
	_p(n, "box", Vector3(0.026, 0.19, 0.004), Vector3(0, 0.17, 0), Vector3(0, 0, 0.03), "steel")
