extends "res://scripts/era_haiti.gd"
## The four places of the GROM chapter (LEVEL-GROM.md): a harbour town in Haiti, a farm road in Slavonia, an oil terminal in the Gulf, a valley in the mountains of Afghanistan.
## Where everything stands comes from data/grom.bin (tools/grom.py: made up). Lives at /root/Town/EraGrom.

const STEEL := Color(0.42, 0.44, 0.45)
const RUST := Color(0.46, 0.27, 0.18)
const YELLOW := Color(0.84, 0.64, 0.16)
const MUD := Color(0.56, 0.45, 0.32)
const TILE := Color(0.56, 0.26, 0.18)
const WHITE_ := Color(0.88, 0.87, 0.83)
const CAR := Vector2(330, -333)                  # where the black car will have to stop (level_grom.gd)


func build() -> void:
	_begin()
	for h: Array in town.old["houses"]:
		var turn := deg_to_rad(h[5])
		var o := ground(h[1], h[2])
		var x := Vector3(cos(turn), 0, -sin(turn))
		var z := Vector3(sin(turn), 0, cos(turn))
		match h[0]:
			"store", "house": _wooden(o, x, z, h[3], h[4], h[0] == "store")
			"hut": _hut(o, x, z, h[3], h[4])
			"hospital": _hospital(o, x, z, h[3], h[4])
			"home": _home(o, x, z, h[3], h[4])
			"shed": _shed(o, x, z, h[3], h[4])
			"control": _control(o, x, z, h[3], h[4])
			"tank": _tank(o, 5.0)
			"mud": _mud(o, x, z, h[3], h[4])
	_finish()
	_begin()
	_harbour()
	_slavonia()
	_finish()
	_begin()
	_terminal()
	_finish()
	_begin()
	_compound()
	_helicopter(Vector2(236, 430), 0.6)
	_finish()
	flag(ground(-268.0, -352.0), 8.0, [Color(0.10, 0.18, 0.50), Color(0.76, 0.08, 0.12)])
	flag(ground(-452.0, -322.0), 7.0, [Color(0.95, 0.95, 0.93), Color(0.80, 0.10, 0.16)])
	flag(ground(222.0, 412.0), 7.0, [Color(0.95, 0.95, 0.93), Color(0.80, 0.10, 0.16)])
	_fire(ground(-212.0, -478.0), true, 0.9)
	_fire(ground(252.0, 414.0), true, 0.9)
	_fire(ground(350.0, 300.0), true, 0.8)
	set_hour(Settings.arg("hour", "day"))


## White walls on a stone foot, shutters or curtains, a hipped roof of red tiles
func _home(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var h := absi(hash(o.snapped(Vector3.ONE)))
	var c: Color = [WHITE_, Color(0.84, 0.76, 0.58), Color(0.72, 0.78, 0.74), Color(0.80, 0.66, 0.56)][h % 4]
	box(o - Vector3.UP * 0.6, x, z, Vector3(w + 0.2, 1.0, d + 0.2), STONE)
	box(o + Vector3.UP * 0.4, x, z, Vector3(w, 3.1, d), c)
	for s: float in [-1.0, 1.0]:
		for i in int(w / 3.0):
			var p := o + x * (-w * 0.5 + 1.7 + i * 3.0) + z * (d * 0.5 + 0.02) * s
			if i == 1 and s > 0.0:
				box(p + Vector3.UP * 0.4, x, z, Vector3(1.0, 2.1, 0.08), Color(0.30, 0.20, 0.13))
				box(p + z * 0.7 - Vector3.UP * 0.3, x, z, Vector3(1.6, 0.6, 1.2), STONE)
			else:
				box(p + Vector3.UP * 1.25, x, z, Vector3(1.3, 1.35, 0.08), WHITE_)
				box(p + Vector3.UP * 1.32, x, z, Vector3(1.1, 1.2, 0.12), Color(0.14, 0.18, 0.22))
				box(p + Vector3.UP * 1.32, x, z, Vector3(0.05, 1.2, 0.15), WHITE_)
	_hip(o + Vector3.UP * 3.5, x, z, w + 1.2, d + 1.2, 2.7, TILE.darkened(0.05 * float(h % 4)))
	box(o + x * w * 0.2 + Vector3.UP * 4.3, x, z, Vector3(0.6, 1.9, 0.6), Color(0.52, 0.30, 0.22))


func _shed(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	box(o - Vector3.UP * 0.4, x, z, Vector3(w, 4.2, d), Color(0.45, 0.36, 0.26))
	for s: float in [-1.0, 1.0]:
		for i in int(w / 0.8):
			box(o + x * (-w * 0.5 + 0.4 + i * 0.8) + z * (d * 0.5 + 0.02) * s, x, z, Vector3(0.74, 3.7, 0.06), Color(0.42, 0.31, 0.21).darkened(0.05 * float(i * 7 % 4)))
	box(o + z * (d * 0.5 + 0.06), x, z, Vector3(4.2, 3.3, 0.08), Color(0.34, 0.24, 0.16))
	_hip(o + Vector3.UP * 3.8, x, z, w + 1.0, d + 1.0, 3.0, TILE.darkened(0.12))


## The hospital: long, white, a gallery, a red cross
func _hospital(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	box(o - Vector3.UP * 0.6, x, z, Vector3(w + 0.3, 1.0, d + 0.3), STONE)
	box(o + Vector3.UP * 0.4, x, z, Vector3(w, 6.2, d), WHITE_)
	for f in 2:
		for i in int(w / 3.2):
			for s: float in [-1.0, 1.0]:
				var p := o + x * (-w * 0.5 + 1.9 + i * 3.2) + z * (d * 0.5 + 0.02) * s + Vector3.UP * (1.3 + f * 3.1)
				if f == 0 and s > 0.0 and i == int(w / 6.4):
					box(p - Vector3.UP * 0.9, x, z, Vector3(2.0, 2.5, 0.10), Color(0.16, 0.34, 0.42))
				else:
					box(p, x, z, Vector3(1.3, 1.5, 0.08), Color(0.24, 0.44, 0.50))
	box(o + z * (d * 0.5 + 0.10) + x * 5.0 + Vector3.UP * 4.2, x, z, Vector3(2.4, 2.4, 0.10), Color(0.95, 0.95, 0.94))
	box(o + z * (d * 0.5 + 0.17) + x * 5.0 + Vector3.UP * 5.1, x, z, Vector3(1.8, 0.6, 0.06), Color(0.80, 0.08, 0.10))
	box(o + z * (d * 0.5 + 0.17) + x * 5.0 + Vector3.UP * 4.5, x, z, Vector3(0.6, 1.8, 0.06), Color(0.80, 0.08, 0.10))
	_hip(o + Vector3.UP * 6.6, x, z, w + 1.4, d + 1.4, 2.4, Color(0.50, 0.30, 0.24))
	box(o + z * (d * 0.5 + 1.5) - Vector3.UP * 0.5, x, z, Vector3(8.0, 0.8, 3.0), STONE)


func _car(at: Vector2, turn: float, c: Color, van := false) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	var long := 4.5 if not van else 5.6
	box(o + Vector3.UP * 0.32, x, z, Vector3(long, 0.62 if not van else 1.1, 1.8), c)
	box(o - x * (0.25 if not van else -0.1) + Vector3.UP * (0.94 if not van else 1.42), x, z, Vector3(2.4 if not van else 5.0, 0.56 if not van else 1.0, 1.62), c.darkened(0.08) if van else Color(0.10, 0.13, 0.16))
	if van:
		box(o + x * 2.42 + Vector3.UP * 1.5, x, z, Vector3(0.10, 0.8, 1.5), Color(0.10, 0.13, 0.16))
	else:
		box(o - x * 0.25 + Vector3.UP * 1.48, x, z, Vector3(1.9, 0.06, 1.5), c)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			beam(o + x * long * 0.31 * e + z * 0.80 * s + Vector3.UP * 0.34, o + x * long * 0.31 * e + z * 0.95 * s + Vector3.UP * 0.34, 0.33, Color(0.06, 0.06, 0.06))
		box(o + x * (long * 0.5 + 0.01) + z * 0.6 * s + Vector3.UP * 0.62, x, z, Vector3(0.05, 0.18, 0.32), Color(0.95, 0.92, 0.80))
		box(o - x * (long * 0.5 + 0.01) + z * 0.65 * s + Vector3.UP * 0.62, x, z, Vector3(0.05, 0.16, 0.26), Color(0.62, 0.08, 0.08))
	for i in 3:
		blocks.append([at.x + x.x * (i - 1) * 1.5, at.y + x.z * (i - 1) * 1.5, 1.2])


func _palm(at: Vector2, tall: float) -> void:
	var g := ground(at.x, at.y)
	var h := absi(hash(at))
	var lean := Vector3(0.10 * sin(h), 1.0, 0.10 * cos(h)).normalized()
	for i in 6:
		beam(g + lean * tall * i / 6.0, g + lean * tall * (i + 1) / 6.0, 0.20 - 0.018 * i, Color(0.48, 0.40, 0.30).darkened(0.08 * float(i % 2)))
	var top := g + lean * tall
	for i in 11:
		var a := Vector3(cos(TAU * i / 11.0 + h), 0.35, sin(TAU * i / 11.0 + h))
		var p := top
		for k in 4:
			var q := p + (a + Vector3.DOWN * 0.38 * k).normalized() * 0.95
			var side := a.cross(Vector3.UP).normalized() * (0.34 - 0.07 * k)
			st.set_color(Color(0.18, 0.36, 0.12).darkened(0.06 * float((i + k) % 3)))
			quad(p - side, p + side, q + side * 0.8, q - side * 0.8)
			quad(q - side * 0.8, q + side * 0.8, p + side, p - side)
			p = q
	blocks.append([at.x, at.y, 0.6])


func _harbour() -> void:
	for i in 9:                                               # the quay: stone, bollards
		box(ground(-464.0, -358.0 + i * 7.0) - Vector3.UP * 5.0, Vector3.RIGHT, Vector3.BACK, Vector3(4.0, 5.3, 7.1), STONE.darkened(0.04 * float(i % 3)))
		beam(ground(-463.0, -358.0 + i * 7.0), ground(-463.0, -358.0 + i * 7.0) + Vector3.UP * 0.9, 0.22, DARK)
	_boat(Vector3(-482.0, 2.0, -338.0), PI * 0.5, Color(0.42, 0.45, 0.46), 24.0)
	_boat(Vector3(-479.0, 2.0, -368.0), PI * 0.5, Color(0.22, 0.44, 0.56), 9.0)
	_boat(Vector3(-479.0, 2.0, -304.0), PI * 0.45, Color(0.70, 0.30, 0.20), 9.0)
	for q: Array in [[-446, -346, 0.2], [-442, -348, 0.0], [-440, -344, 0.6], [-447, -315, 0.1]]:
		var o := ground(q[0], q[1])
		box(o, Vector3.RIGHT.rotated(Vector3.UP, q[2]), Vector3.BACK.rotated(Vector3.UP, q[2]), Vector3(1.6, 1.2, 1.2), Color(0.60, 0.48, 0.30))
		blocks.append([q[0], q[1], 1.1])
	_car(Vector2(-428, -326), 0.1, Color(0.70, 0.72, 0.70), true)
	_car(Vector2(-356, -333), 3.0, Color(0.72, 0.30, 0.18), true)
	_car(Vector2(-288, -322), 0.3, Color(0.30, 0.42, 0.52))
	for q: Vector2 in [Vector2(-452, -368), Vector2(-450, -296), Vector2(-392, -322), Vector2(-374, -340), Vector2(-326, -340), Vector2(-288, -342), Vector2(-396, -262), Vector2(-330, -262), Vector2(-268, -318), Vector2(-440, -262), Vector2(-352, -290), Vector2(-220, -324)]:
		_palm(q, 6.5 + float(absi(hash(q)) % 30) * 0.1)
	for i in 7:                                               # a market along the back street
		_stall(Vector2(-384.0 + i * 9.0, -262.0 + 1.6 * i), 0.2, [Color(0.72, 0.20, 0.16), Color(0.86, 0.66, 0.18), Color(0.18, 0.44, 0.52)][i % 3], [[Color(0.90, 0.62, 0.14), 0.16, 0.14, 0.16], [Color(0.42, 0.60, 0.20), 0.20, 0.08, 0.10], [Color(0.76, 0.24, 0.16), 0.13, 0.12, 0.13]])


## A hull, a cabin; the big one's a grey landing ship
func _boat(o: Vector3, turn: float, c: Color, long: float) -> void:
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	var w := long * 0.24
	box(o - Vector3.UP * 1.0, x, z, Vector3(long * 0.8, 1.0 + long * 0.10, w), c)
	for s: float in [-1.0, 1.0]:
		st.set_color(c.lightened(0.04))
		var bow := o + x * long * 0.54 + Vector3.UP * long * 0.13
		var a := o + x * long * 0.4 + z * w * 0.5 * s
		quad(a - Vector3.UP, a + Vector3.UP * long * 0.10, bow, o + x * long * 0.46 - Vector3.UP)
		quad(o + x * long * 0.46 - Vector3.UP, bow, a + Vector3.UP * long * 0.10, a - Vector3.UP)
	box(o - x * long * 0.18 + Vector3.UP * long * 0.10, x, z, Vector3(long * 0.24, long * 0.12, w * 0.7), WHITE_ if long < 15.0 else c.lightened(0.10))
	box(o - x * long * 0.12 + Vector3.UP * long * 0.17, x, z, Vector3(long * 0.13, long * 0.035, w * 0.72), Color(0.10, 0.13, 0.16))
	beam(o - x * long * 0.2 + Vector3.UP * long * 0.2, o - x * long * 0.2 + Vector3.UP * long * 0.36, 0.07, DARK)


func _slavonia() -> void:
	_car(Vector2(210, -323.5), 0.0, WHITE_, true)                      # the United Nations' own
	var u := ground(210, -323.5)
	for s: float in [-1.0, 1.0]:
		box(u + Vector3(0.2, 1.5, 0.93 * s), Vector3.RIGHT, Vector3.BACK, Vector3(1.6, 0.6, 0.03), Color(0.16, 0.40, 0.70))
	_car(Vector2(402, -347), 1.2, Color(0.60, 0.14, 0.12))
	_car(Vector2(252, -309), 2.9, Color(0.34, 0.40, 0.30))
	var t := ground(300, -270)                                          # a tractor
	box(t + Vector3.UP * 0.7, Vector3.RIGHT, Vector3.BACK, Vector3(2.6, 0.9, 1.0), Color(0.18, 0.40, 0.24))
	box(t + Vector3(-0.7, 1.6, 0), Vector3.RIGHT, Vector3.BACK, Vector3(1.2, 1.3, 1.2), Color(0.14, 0.18, 0.20))
	for q: Array in [[-0.8, 0.75], [1.0, 0.42]]:
		for s: float in [-1.0, 1.0]:
			beam(t + Vector3(q[0], q[1], 0.62 * s), t + Vector3(q[0], q[1], 0.95 * s), q[1], Color(0.06, 0.06, 0.06))
	blocks.append([300.0, -270.0, 1.9])
	for i in 9:                                                        # bales
		var o := ground(420.0 + (i % 3) * 14.0, -240.0 + float(i / 3) * 16.0)
		beam(o + Vector3(-0.7, 0.75, 0), o + Vector3(0.7, 0.75, 0), 0.78, Color(0.78, 0.66, 0.34))
		blocks.append([o.x, o.z, 1.2])
	for i in 12:                                                       # telegraph poles
		var o := ground(130.0 + i * 38.0, -341.0)
		beam(o, o + Vector3.UP * 7.0, 0.12, LOG)
		beam(o + Vector3(0, 6.4, -0.9), o + Vector3(0, 6.4, 0.9), 0.06, LOG)
		if i < 11:
			var n := ground(168.0 + i * 38.0, -341.0)
			for s: float in [-0.8, 0.8]:
				beam(o + Vector3(0, 6.5, s), n + Vector3(0, 6.5, s), 0.015, DARK)
		blocks.append([o.x, o.z, 0.5])


## The terminal: steel plates over the made ground, a skirt down into the sea, pipes, cranes, railings
var _net := StaticBody3D.new()
func _terminal() -> void:
	_net.collision_layer = 16
	_net.collision_mask = 0
	for q: Array in town.old["deck"]:
		var a := Vector3(q[0], 9.0, q[1])
		var b := Vector3(q[2], 9.0, q[3])
		var along := (b - a).normalized()
		var out := along.cross(Vector3.UP)
		var long := a.distance_to(b)
		var half: float = q[4]
		for i in int(long / 6.0):
			for s: float in [-0.5, 0.5]:
				box(a + along * (3.0 + i * 6.0) + out * half * s - Vector3.UP * 0.02, along, out, Vector3(5.94, 0.05, half - 0.05), STEEL.darkened(0.05 * float((i + int(s * 2.0)) % 3)))
		for s: float in [-1.0, 1.0]:
			for i in int(long / 8.0) + 1:
				var p := a + along * minf(i * 8.0, long) + out * (half + 0.4) * s
				beam(p - Vector3.UP * 15.0, p, 0.55, RUST.darkened(0.06 * float(i % 3)))
			box((a + b) * 0.5 + out * (half + 1.6) * s - Vector3.UP * 13.0, along, out, Vector3(long + 4.0, 12.9, 0.4), Color(0.16, 0.17, 0.18))
			box((a + b) * 0.5 + along * (long * 0.5 + 2.0) * s - Vector3.UP * 13.0, out, along, Vector3(half * 2.0 + 3.4, 12.9, 0.4), Color(0.16, 0.17, 0.18))
	for q: Array in [[-476, 322, -456, 322], [-424, 322, -371, 322], [-339, 322, -278, 322], [-246, 322, -234, 322], [-476, 338, -456, 338], [-424, 338, -371, 338], [-339, 338, -278, 338], [-246, 338, -234, 338]]:          # railings where you'd fall in
		_rail(Vector3(q[0], 9.0, 330.0 + (9.4 if q[1] > 330 else -9.4)), Vector3(q[2], 9.0, 330.0 + (9.4 if q[1] > 330 else -9.4)))
	for q: Array in [[-440, 282, 378, 10.4], [-355, 290, 370, 9.4], [-262, 284, 376, 10.4]]:
		for s: float in [-1.0, 1.0]:
			_rail(Vector3(q[0] + q[3] * s, 9.0, q[1]), Vector3(q[0] + q[3] * s, 9.0, 319.0))
			_rail(Vector3(q[0] + q[3] * s, 9.0, 341.0), Vector3(q[0] + q[3] * s, 9.0, q[2]))
		_rail(Vector3(q[0] - q[3], 9.0, q[1]), Vector3(q[0] + q[3], 9.0, q[1]))
		_rail(Vector3(q[0] - q[3], 9.0, q[2]), Vector3(q[0] + q[3], 9.0, q[2]))
	for x: float in [-479.0, -231.0]:                                   # the ends
		_rail(Vector3(x, 9.0, 320.6), Vector3(x, 9.0, 339.4))
	for q: Array in [[-476, -479, 322], [-234, -231, 322], [-476, -479, 338], [-234, -231, 338]]:
		_rail(Vector3(q[0], 9.0, 330.0 + (9.4 if q[2] > 330 else -9.4)), Vector3(q[1], 9.0, 330.0 + (9.4 if q[2] > 330 else -9.4)))
	for e: Array in [[-456.0, -450.4], [-424.0, -429.6], [-371.0, -364.4], [-339.0, -345.6], [-278.0, -272.4], [-246.0, -251.6]]:          # and the corners
		for z: float in [320.6, 339.4]:
			_rail(Vector3(e[0], 9.0, z), Vector3(e[1], 9.0, z))
	add_child(_net)
	for k in 4:                                                        # the pipes, along the middle
		for i in 3:
			var x0: float = [-420.0, -336.0, -243.0][i]
			var x1: float = [-374.0, -282.0, -238.0][i]
			beam(Vector3(x0, 9.5, 328.2 + k * 0.62), Vector3(x1, 9.5, 328.2 + k * 0.62), 0.24, [YELLOW, STEEL, RUST, STEEL.lightened(0.2)][k])
	for x: float in [-404.0, -390.0, -320.0, -300.0]:                    # and what holds them
		box(Vector3(x, 9.0, 329.1), Vector3.RIGHT, Vector3.BACK, Vector3(0.5, 0.35, 3.2), DARK)
	for x0: float in [-420.0, -336.0]:
		for i in 12:
			blocks.append([x0 + i * 4.2, 329.1, 1.6])
	for q: Vector2 in [Vector2(-440, 366), Vector2(-262, 294)]:            # loading arms, like tall red birds
		var o := Vector3(q.x, 9.0, q.y)
		box(o, Vector3.RIGHT, Vector3.BACK, Vector3(2.2, 1.0, 2.2), DARK)
		beam(o + Vector3.UP, o + Vector3.UP * 13.0, 0.4, YELLOW)
		beam(o + Vector3.UP * 13.0, o + Vector3(0, 17.0, 9.0 if q.y > 330 else -9.0), 0.28, YELLOW)
		beam(o + Vector3(0, 17.0, 9.0 if q.y > 330 else -9.0), o + Vector3(0, 8.0, 15.0 if q.y > 330 else -15.0), 0.2, RUST)
		blocks.append([q.x, q.y, 1.6])
	for q: Array in [[-464, 325, 0.0, 0], [-466, 335, 0.1, 1], [-374, 343, 1.5, 2], [-340, 317, 1.6, 0], [-272, 343, 0.0, 1], [-250, 318, 1.5, 2], [-432, 304, 0.0, 1], [-449, 354, 1.57, 0], [-268, 350, 1.57, 2], [-254, 302, 0.2, 0]]:          # containers, crates: something to be behind
		var x := Vector3.RIGHT.rotated(Vector3.UP, q[2])
		var z := Vector3.BACK.rotated(Vector3.UP, q[2])
		var o := Vector3(q[0], 9.0, q[1])
		box(o, x, z, Vector3(4.6, 2.3, 2.2), [Color(0.18, 0.36, 0.46), RUST, Color(0.30, 0.40, 0.28)][q[3]])
		for i in 8:
			for s: float in [-1.0, 1.0]:
				box(o + x * (-2.0 + i * 0.57) + z * 1.12 * s + Vector3.UP * 0.1, x, z, Vector3(0.24, 2.1, 0.06), [Color(0.16, 0.32, 0.42), RUST.darkened(0.1), Color(0.27, 0.36, 0.25)][q[3]])
		for i in 3:
			blocks.append([q[0] + x.x * (i - 1) * 1.7, q[1] + x.z * (i - 1) * 1.7, 1.4])
	for q: Vector2 in [Vector2(-474, 330), Vector2(-397, 337), Vector2(-318, 323), Vector2(-236, 336), Vector2(-440, 316), Vector2(-262, 344)]:          # lamps
		var o := Vector3(q.x, 9.0, q.y)
		beam(o, o + Vector3.UP * 6.0, 0.09, STEEL)
		box(o + Vector3.UP * 5.9, Vector3.RIGHT, Vector3.BACK, Vector3(0.9, 0.2, 0.4), Color(1.0, 0.92, 0.70))
		var glow := MeshInstance3D.new()
		var gb := BoxMesh.new()
		gb.size = Vector3(0.8, 0.10, 0.34)
		var gm := StandardMaterial3D.new()
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.albedo_color = Color(2.2, 1.9, 1.3)
		gb.material = gm
		glow.mesh = gb
		glow.position = o + Vector3.UP * 5.85
		add_child(glow)
		blocks.append([q.x, q.y, 0.5])
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.86, 0.62)
		l.omni_range = 30.0
		l.light_energy = 9.0
		l.omni_attenuation = 0.9
		l.position = o + Vector3.UP * 5.6
		l.light_specular = 0.2
		add_child(l)
	_boat(Vector3(-486.0, 2.0, 318.0), 1.5, Color(0.13, 0.15, 0.17), 10.0)          # what you came in
	_boat(Vector3(-488.0, 2.0, 336.0), 1.6, Color(0.13, 0.15, 0.17), 10.0)
	_boat(Vector3(-350.0, 2.0, 424.0), 0.05, Color(0.36, 0.20, 0.16), 74.0)         # a tanker, waiting


func _rail(a: Vector3, b: Vector3) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2.4))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		beam(p, p + Vector3.UP * 1.1, 0.035, YELLOW.darkened(0.1))
	for y: float in [0.55, 1.1]:
		beam(a + Vector3.UP * y, b + Vector3.UP * y, 0.03, YELLOW.darkened(0.1))
	var cs := CollisionShape3D.new()                            # and a net you can't see, so that nobody goes over it into the sea (layer 16: only walkers feel it, as on the towers)
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.3, 7.0, a.distance_to(b) + 0.4)
	cs.shape = sh
	cs.transform = Transform3D(Basis.looking_at(b - a), (a + b) * 0.5 + Vector3.UP * 3.0)
	_net.add_child(cs)


func _control(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	box(o, x, z, Vector3(w, 3.2, d), Color(0.72, 0.72, 0.68))
	box(o + Vector3.UP * 3.2, x, z, Vector3(w + 0.8, 0.2, d + 0.8), STEEL)
	box(o + Vector3.UP * 3.4, x, z, Vector3(w * 0.55, 2.7, d * 0.7), Color(0.76, 0.75, 0.70))
	box(o + Vector3.UP * 6.1, x, z, Vector3(w * 0.62, 0.2, d * 0.8), STEEL)
	for s: float in [-1.0, 1.0]:
		box(o + z * (d * 0.35 + 0.02) * s + Vector3.UP * 4.3, x, z, Vector3(w * 0.5, 1.1, 0.08), Color(0.16, 0.26, 0.30))
		for i in 3:
			box(o + z * (d * 0.5 + 0.02) * s + x * (-w * 0.3 + i * w * 0.3) + Vector3.UP * (1.3 if i != 1 else 0.0), x, z, Vector3(1.4 if i != 1 else 1.0, 1.0 if i != 1 else 2.1, 0.08), Color(0.16, 0.24, 0.28) if i != 1 else YELLOW.darkened(0.25))
	beam(o + x * w * 0.4 + Vector3.UP * 3.4, o + x * w * 0.4 + Vector3.UP * 9.5, 0.07, DARK)


func _tank(o: Vector3, r: float) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		var p := o + Vector3(cos(a), 0, sin(a)) * r
		var q := o + Vector3(cos(b), 0, sin(b)) * r
		st.set_color(Color(0.80, 0.80, 0.76).darkened(0.05 * float(i % 3)))
		quad(q, p, p + Vector3.UP * 6.0, q + Vector3.UP * 6.0)
		quad(q + Vector3.UP * 6.0, p + Vector3.UP * 6.0, o + Vector3.UP * 7.0, o + Vector3.UP * 7.0)
	for i in 14:
		beam(o + Vector3(r + 0.1, i * 0.45, -0.25), o + Vector3(r + 0.1, i * 0.45, 0.25), 0.025, DARK)


## Mud bricks, a flat roof with beam ends, small windows
func _mud(o: Vector3, x: Vector3, z: Vector3, w: float, d: float) -> void:
	var h := absi(hash(o.snapped(Vector3.ONE)))
	var c := MUD.darkened(0.04 * float(h % 4))
	var tall := 3.3 + 0.3 * float(h % 3)
	box(o - Vector3.UP * 0.6, x, z, Vector3(w, tall + 0.6, d), c)
	box(o + Vector3.UP * tall, x, z, Vector3(w + 0.3, 0.35, d + 0.3), c.lightened(0.05))
	for s: float in [-1.0, 1.0]:
		for i in int(w / 1.2):
			beam(o + x * (-w * 0.5 + 0.6 + i * 1.2) + z * (d * 0.5 - 0.1) * s + Vector3.UP * (tall - 0.35), o + x * (-w * 0.5 + 0.6 + i * 1.2) + z * (d * 0.5 + 0.45) * s + Vector3.UP * (tall - 0.35), 0.07, LOG)
		for i in 2:
			box(o + x * w * (0.28 if i == 0 else -0.28) + z * (d * 0.5 + 0.01) * s + Vector3.UP * 1.5, x, z, Vector3(0.7, 0.8, 0.08), DARK)
	box(o + z * (d * 0.5 + 0.02), x, z, Vector3(1.1, 2.1, 0.08), Color(0.20, 0.34, 0.42))


func _compound() -> void:
	var y: Array = town.old["yard"]
	var c := Vector2(y[0], y[1])
	for q: Array in [[-1, -1, 1, -1], [1, -1, 1, 1], [-1, -1, -1, 1]]:
		_mud_wall(c + Vector2(q[0] * y[2], q[1] * y[3]), c + Vector2(q[2] * y[2], q[3] * y[3]))
	_mud_wall(c + Vector2(-y[2], y[3]), c + Vector2(-4.5, y[3]))
	_mud_wall(c + Vector2(4.5, y[3]), c + Vector2(y[2], y[3]))
	for s: float in [-1.0, 1.0]:
		var o := ground(c.x + 5.2 * s, c.y + y[3])
		box(o - Vector3.UP * 0.5, Vector3.RIGHT, Vector3.BACK, Vector3(1.6, 4.4, 1.6), MUD.lightened(0.05))
		for k in 2:
			var t := ground(c.x + (y[2] - 1.5) * s, c.y + (y[3] - 1.5) * (1.0 if k == 0 else -1.0))
			box(t - Vector3.UP * 0.5, Vector3.RIGHT, Vector3.BACK, Vector3(3.4, 5.4, 3.4), MUD.darkened(0.05))
			box(t + Vector3.UP * 4.9, Vector3.RIGHT, Vector3.BACK, Vector3(3.8, 0.4, 3.8), MUD.lightened(0.04))
	_car(Vector2(338, 312), 0.5, Color(0.80, 0.78, 0.70), true)
	_car(Vector2(362, 306), 2.0, Color(0.42, 0.44, 0.38))
	for q: Vector2 in [Vector2(344, 288), Vector2(347, 290), Vector2(368, 296), Vector2(330, 292)]:
		box(ground(q.x, q.y), Vector3.RIGHT, Vector3.BACK, Vector3(1.2, 1.0, 0.9), Color(0.44, 0.36, 0.24))
		blocks.append([q.x, q.y, 0.9])
	for i in 26:                                                       # boulders in the valley: something to be behind
		var h := absi(hash([i, "rock"]))
		var k := float(h % 100) / 100.0
		var p := Vector2(190, 462).lerp(Vector2(446, 256), k) + Vector2(1, 1).normalized() * (float((h / 100) % 90) - 45.0)
		if p.distance_to(Vector2(236, 430)) < 40.0 or (absf(p.x - y[0]) < y[2] + 6.0 and absf(p.y - y[1]) < y[3] + 6.0) or town.pixel(0, p.x, p.y).r > 0.1:
			continue
		var g := ground(p.x, p.y)
		var big := 0.9 + 0.12 * float(h % 9)
		for j in 4:
			var a := float(j) * 1.3 + h
			box(g + Vector3(cos(a), 0, sin(a)) * big * 0.4 - Vector3.UP * 0.5, Vector3(cos(a), 0.1, sin(a)).normalized(), Vector3(-sin(a), 0.2, cos(a)).normalized(), Vector3(big * 1.3, big * (1.4 - 0.2 * j), big * 1.1), Color(0.50, 0.44, 0.36).darkened(0.05 * float(j)))
		blocks.append([p.x, p.y, big * 1.1])


func _mud_wall(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, int(a.distance_to(b) / 3.0))
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		var o := ground(p.x, p.y)
		var along := Vector3(b.x - a.x, 0, b.y - a.y).normalized()
		box(o - Vector3.UP * 0.8, along, along.cross(Vector3.UP), Vector3(a.distance_to(b) / n + 0.05, 3.7 + 0.12 * float(i % 3), 0.7), MUD.darkened(0.03 * float(i % 4)))


## Dark, two engines, a red and white square on its side
func _helicopter(at: Vector2, turn: float) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, -sin(turn))
	var z := Vector3(sin(turn), 0, cos(turn))
	var c := Color(0.24, 0.27, 0.20)
	var glass := Color(0.08, 0.11, 0.14)
	var rings := [[5.4, 0.35, 0.40, 1.65], [4.9, 0.95, 0.85, 1.75], [3.9, 1.22, 1.15, 1.9], [-2.6, 1.25, 1.2, 1.95], [-4.2, 0.85, 0.8, 2.3], [-9.6, 0.24, 0.28, 3.0]]
	for i in rings.size() - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in 12:
			var u0 := TAU * k / 12.0
			var u1 := TAU * (k + 1) / 12.0
			var p := func(r: Array, u: float) -> Vector3: return o + x * float(r[0]) + z * cos(u) * float(r[1]) + Vector3.UP * (float(r[3]) + sin(u) * float(r[2]))
			var up := sin((u0 + u1) * 0.5)
			st.set_color(glass if i == 1 and up > -0.2 and up < 0.8 else (c.darkened(0.25) if up < -0.4 else (c if (i + k) % 5 != 0 else c.lightened(0.08))))
			quad(p.call(a, u0), p.call(a, u1), p.call(b, u1), p.call(b, u0))
			quad(p.call(b, u0), p.call(b, u1), p.call(a, u1), p.call(a, u0))
	for s: float in [-1.0, 1.0]:
		box(o + x * 0.6 + z * 1.25 * s + Vector3.UP * 1.2, x, z, Vector3(1.7, 1.6, 0.06), glass)
		box(o + x * -3.4 + z * 1.02 * s + Vector3.UP * 2.2, x, z, Vector3(0.34, 0.34, 0.05), Color(0.94, 0.94, 0.92))
		box(o + x * -3.06 + z * 1.05 * s + Vector3.UP * 2.2, x, z, Vector3(0.34, 0.34, 0.05), Color(0.80, 0.08, 0.14))
		box(o + x * 0.4 + z * 0.45 * s + Vector3.UP * 2.9, x, z, Vector3(3.2, 0.75, 0.7), c.darkened(0.1))
		beam(o + x * -1.4 + z * 0.9 * s + Vector3.UP * 1.1, o + x * -1.6 + z * 1.7 * s + Vector3.UP * 0.45, 0.07, DARK)
		box(o + x * -1.6 + z * 1.7 * s, x, z, Vector3(0.9, 0.8, 0.25), DARK)
	box(o + x * 3.6, x, z, Vector3(0.7, 0.6, 0.5), DARK)
	beam(o + x * 0.6 + Vector3.UP * 3.6, o + x * 0.6 + Vector3.UP * 4.25, 0.14, DARK)
	for i in 5:
		var d := x.rotated(Vector3.UP, TAU * i / 5.0 + 0.3)
		beam(o + x * 0.6 + Vector3.UP * 4.2, o + x * 0.6 + d * 8.4 + Vector3.UP * 3.8, 0.07, DARK)
	box(o + x * -9.6 + Vector3.UP * 2.9, x, z, Vector3(1.0, 2.0, 0.14), c)
	for i in 10:
		var p := at + Vector2(x.x, x.z) * (4.8 - i * 1.5)
		blocks.append([p.x, p.y, 1.7 if i < 7 else 0.8])


func feast() -> void:
	pass


## The table: white and red for us, and theirs beside it
func banner(at: Vector3, tall: float) -> void:
	flag(at, tall, [Color(0.95, 0.95, 0.93), Color(0.80, 0.10, 0.16)])


func prop(q: Array) -> void:
	match q[0]:
		"car":                                                  # where, which way, colour: the black one with the curtains
			_begin()
			_car(q[1], q[2], q[3])
			_finish()
		"block":                                                # planks and a sign across a road
			_begin()
			var o := ground(q[1].x, q[1].y)
			for i in 2:
				beam(o + Vector3(0, 0, -2.6 + i * 5.2), o + Vector3(0, 1.2, -2.6 + i * 5.2), 0.08, LOG)
			for i in 7:
				blocks.append([q[1].x, q[1].y - 2.55 + i * 0.85, 0.9])
				box(o + Vector3(0, 0.75, -2.55 + i * 0.85), Vector3.BACK, Vector3.RIGHT, Vector3(0.84, 0.28, 0.06), Color(0.82, 0.10, 0.12) if i % 2 == 0 else WHITE_)
			_finish()
		_:
			super.prop(q)
