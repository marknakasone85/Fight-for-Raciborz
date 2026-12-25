extends "res://scripts/old_town.gd"
## June 1648, east of Racibórz (phase 2). The cottages, tracks, fields and woods come from data/1648.bin (tools/old_east.py); this adds
## what the level stands among: the sutler's wagon by the bridge, the altars for Corpus Christi round Brzezie's church, the wagon fort on
## the hill above Brzezie, cooking fires, chimney smoke, summer light and thistledown in the air. Lives at /root/Town/Era1648.

const BRIDGE_W := Vector2(-548.0, -1262.0)       # the town's end of the long bridge over the old river (today the Ulga canal)
const BRIDGE_E := Vector2(-262.0, -1218.0)
const CARTS := Vector2(-150.0, -1268.0)          # where the milk carts were taken, at the edge of Obora
const SUTLER := Vector2(-578.0, -1282.0)         # the sutler's wagon and the farmer's wife with her basket
const CHURCH := Vector2(402.8, 806.9)            # Sts Matthew and Matthias
const DOOR := Vector2(378.0, 800.0)              # in front of it, where the procession sets out
const INN := Vector2(352.0, 790.0)               # the inn's table by the road
const ALTARS := [Vector2(339.0, 772.0), Vector2(452.0, 752.0), Vector2(392.0, 860.0)]
const FORT := Vector2(1288.0, 978.0)             # the wagon fort, on the hill above Brzezie
const FORT_R := 15.0
const BARROW := Vector2(1333.0, 976.0)           # the old mound beside it: whoever stands on top sees into the ring
const GAPS := [0.0, PI]                          # the two ways into the ring: east, towards the mound, and west
const LOOSE := [3, 5, 11, 13]                     # the wagons the last stage begins without: you push them in (roll)
const MANOR := Vector2(322.0, 806.0)             # the squire's house, looking at the church
const STORE := Vector2(1281.0, 984.0)            # the quartermaster's wagon, inside

## Summer: a high sun, a long gold evening, a short bright night (St John's is the shortest)
const SUMMER := {
	"day": {"zenith": Color(0.30, 0.50, 0.80), "horizon": Color(0.78, 0.85, 0.93), "haze": Color(0.80, 0.85, 0.90), "sky": 1.1, "ambient": 0.9, "sun": 2.4, "sun_col": Color(1.0, 0.96, 0.88), "elev": 52.0, "az": 150.0, "fog": 0.0004, "night": 0.0, "fire": 0.5},
	"dusk": {"zenith": Color(0.22, 0.28, 0.50), "horizon": Color(0.95, 0.62, 0.40), "haze": Color(0.72, 0.56, 0.50), "sky": 0.75, "ambient": 0.85, "sun": 1.4, "sun_col": Color(1.0, 0.62, 0.36), "elev": 6.0, "az": 62.0, "fog": 0.0008, "night": 0.5, "fire": 1.4},
	"night": {"zenith": Color(0.04, 0.06, 0.14), "horizon": Color(0.12, 0.14, 0.24), "haze": Color(0.10, 0.12, 0.20), "sky": 0.4, "ambient": 1.9, "sun": 0.6, "sun_col": Color(0.60, 0.72, 1.0), "elev": 40.0, "az": 200.0, "fog": 0.0012, "night": 1.0, "fire": 2.4},
	"mist": {"zenith": Color(0.42, 0.50, 0.62), "horizon": Color(0.74, 0.74, 0.76), "haze": Color(0.70, 0.71, 0.74), "sky": 0.7, "ambient": 1.1, "sun": 0.7, "sun_col": Color(1.0, 0.86, 0.72), "elev": 12.0, "az": -62.0, "fog": 0.022, "night": 0.3, "fire": 1.4},          # (before sunrise in the maze)
	"dawn": {"zenith": Color(0.26, 0.40, 0.66), "horizon": Color(1.0, 0.74, 0.50), "haze": Color(0.88, 0.72, 0.60), "sky": 0.9, "ambient": 0.85, "sun": 1.9, "sun_col": Color(1.0, 0.76, 0.50), "elev": 9.0, "az": -62.0, "fog": 0.0007, "night": 0.2, "fire": 1.0},
}


func build() -> void:
	_begin()
	_cart(SUTLER + Vector2(-2.6, 2.0), 0.4, Color(0.42, 0.36, 0.26))
	_stall(SUTLER, 0.15, Color(0.55, 0.12, 0.10), [[Color(0.33, 0.19, 0.10), 0.7, 0.06, 0.12], [Color(0.50, 0.52, 0.55), 0.55, 0.05, 0.18], [Color(0.62, 0.40, 0.20), 0.30, 0.14, 0.20]])
	_stall(INN, -1.2, Color(0.25, 0.36, 0.20), [[Color(0.62, 0.40, 0.20), 0.30, 0.14, 0.20], [Color(0.86, 0.76, 0.48), 0.24, 0.12, 0.24], [Color(0.42, 0.24, 0.15), 0.18, 0.24, 0.18]])
	for a: Vector2 in ALTARS:
		_altar(a)
	_cart(CARTS + Vector2(3.0, 2.5), 1.3, Color(0.86, 0.86, 0.82))          # the milk carts, their horses gone
	_cart(CARTS + Vector2(-2.5, 4.5), 2.2, Color(0.86, 0.86, 0.82))
	_manor()
	_fort()
	_finish()
	for k in LOOSE.size():
		var a := TAU * float(LOOSE[k]) / WAGONS
		_wagon(FORT + Vector2(cos(a), sin(a)) * FORT_R, a + PI / 2)
		_loose.append(_finish())
	_village_things()
	banner(ground(FORT.x - 2.0, FORT.y - 3.0), 7.0)
	for f: Array in [[SUTLER.x + 5.0, SUTLER.y - 3.0, 0], [INN.x - 6.0, INN.y + 5.0, 0], [FORT.x - 4.0, FORT.y + 3.0, 0]]:
		_fire(Vector3(f[0], town.floor_at(f[0], f[1]), f[1]), f[2] == 0, 0.8)
	_smoke()
	_snowfall()
	set_hour(Settings.arg("hour", "day"))


## A Corpus Christi altar by the road: a table with a white cloth, a cross, candles, and birch boughs either side (as they still do)
func _altar(at: Vector2) -> void:
	var o := ground(at.x, at.y)
	var turn := (CHURCH - at).angle()
	var x := Vector3(cos(turn), 0, sin(turn)).cross(Vector3.UP)
	var z := Vector3(cos(turn), 0, sin(turn))
	blocks.append([at.x, at.y, 1.4])
	box(o, x, z, Vector3(2.2, 0.95, 0.9), Color(0.92, 0.92, 0.88))
	box(o + Vector3.UP * 0.95 + z * 0.2, x, z, Vector3(1.0, 0.18, 0.35), Color(0.80, 0.62, 0.24))
	beam(o + Vector3.UP * 1.1 + z * 0.25, o + Vector3.UP * 1.95 + z * 0.25, 0.025, Color(0.78, 0.60, 0.22))
	beam(o + Vector3.UP * 1.72 + z * 0.25 - x * 0.18, o + Vector3.UP * 1.72 + z * 0.25 + x * 0.18, 0.022, Color(0.78, 0.60, 0.22))
	for s: float in [-1.0, 1.0]:
		beam(o + Vector3.UP * 0.95 + x * 0.7 * s, o + Vector3.UP * 1.3 + x * 0.7 * s, 0.02, Color(0.95, 0.93, 0.85))
		for i in 3:                                       # a young birch, cut and stood up
			var b := o + x * (1.5 + 0.35 * i) * s + z * (0.25 * float(i - 1))
			beam(b, b + Vector3.UP * (2.6 + 0.3 * i), 0.04, Color(0.88, 0.87, 0.82))
			for j in 5:
				var l := b + Vector3.UP * (1.4 + 0.3 * j)
				box(l + Vector3(0, -0.25, 0), x.rotated(Vector3.UP, j), z.rotated(Vector3.UP, j), Vector3(0.7 - 0.08 * j, 0.5, 0.7 - 0.08 * j), Color(0.22, 0.38, 0.10).darkened(0.05 * float(j % 3)))


## The wagon fort, the tabor: farm wagons in a ring, wheels chained, boards up on the outside, straw bales in between, two ways in
const WAGONS := 16
var _loose: Array[MeshInstance3D] = []
func _fort() -> void:
	var n := WAGONS
	for i in n:
		var a := TAU * i / n
		if GAPS.any(func(g: float) -> bool: return absf(angle_difference(a, g)) < 0.1):
			continue
		var c := FORT + Vector2(cos(a), sin(a)) * FORT_R
		if not i in LOOSE:
			_wagon(c, a + PI / 2)
		var b := a + TAU / n * 0.5                          # a straw bale between this one and the next
		if not GAPS.any(func(g: float) -> bool: return absf(angle_difference(a + TAU / n, g)) < 0.1):
			var q := FORT + Vector2(cos(b), sin(b)) * (FORT_R + 0.3)
			var o := ground(q.x, q.y)
			box(o, Vector3(cos(b), 0, sin(b)), Vector3(-sin(b), 0, cos(b)), Vector3(1.1, 1.1, 1.7), Color(0.72, 0.62, 0.36))
			box(o + Vector3.UP * 1.1, Vector3(cos(b), 0, sin(b)), Vector3(-sin(b), 0, cos(b)), Vector3(1.0, 0.7, 1.5), Color(0.68, 0.58, 0.33))
			blocks.append([q.x, q.y, 1.0])
	_cart(STORE, 0.9, Color(0.50, 0.40, 0.26))
	for i in 4:
		_barrel(ground(STORE.x + 2.2 + 0.8 * i, STORE.y - 1.8), 0.34, 0.9)


## Where one of the loose wagons waits, inside the ring
func waiting(k: int) -> Vector2:
	var a := TAU * float(LOOSE[k]) / WAGONS
	return FORT + Vector2(cos(a), sin(a)) * (FORT_R - 5.0)


## A loose wagon to its place in the ring (or back inside, waiting)
func roll(k: int, home: bool, at_once := false) -> void:
	var a := TAU * float(LOOSE[k]) / WAGONS
	var c := FORT + Vector2(cos(a), sin(a)) * FORT_R
	var w := waiting(k)
	var to := Vector3.ZERO if home else Vector3(w.x - c.x, town.floor_at(w.x, w.y) - town.floor_at(c.x, c.y), w.y - c.y)
	var mi := _loose[k]
	if mi.position.is_equal_approx(to):
		return
	if at_once:
		mi.position = to
		return
	var solid: CollisionShape3D = mi.get_child(0).get_child(0)
	solid.set_deferred("disabled", true)                    # (not solid while it rolls: it would push people into the straw)
	var t := create_tween()
	t.tween_property(mi, "position", to, 1.3).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		var me: Vector3 = town.walker.global_position
		if Vector2(me.x, me.z).distance_to(c) < 3.4 and home:            # whoever's standing in the hole is inside now
			var q := c + (FORT - c).normalized() * 4.2
			town.walker.place(Vector3(q.x, town.floor_at(q.x, q.y) + 0.2, q.y), town.walker.rotation.y)
		solid.set_deferred("disabled", false))


## A farm wagon on its side of the ring: the bed, four wheels, ladder sides, and planks stood up against the outside
func _wagon(at: Vector2, turn: float) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, sin(turn))                  # along the wagon
	var out := x.cross(Vector3.UP).normalized()
	if out.dot(Vector3(at.x - FORT.x, 0, at.y - FORT.y)) < 0.0:
		out = -out
	box(o + Vector3.UP * 0.80, x, out, Vector3(4.4, 0.12, 1.4), PLANK)
	for s: float in [-1.0, 1.0]:
		beam(o + out * 0.7 * s + x * -2.2 + Vector3.UP * 1.45, o + out * 0.7 * s + x * 2.2 + Vector3.UP * 1.45, 0.045, LOG)
		for i in 7:
			beam(o + out * 0.7 * s + x * (-2.1 + 0.7 * i) + Vector3.UP * 0.86, o + out * 0.75 * s + x * (-2.1 + 0.7 * i) + Vector3.UP * 1.45, 0.025, LOG.lightened(0.05))
		for e: float in [-1.6, 1.6]:
			var hub := o + out * 0.82 * s + x * e + Vector3.UP * 0.55
			for k in 12:
				var p0 := hub + (x * cos(TAU * k / 12.0) + Vector3.UP * sin(TAU * k / 12.0)) * 0.55
				var p1 := hub + (x * cos(TAU * (k + 1) / 12.0) + Vector3.UP * sin(TAU * (k + 1) / 12.0)) * 0.55
				beam(p0, p1, 0.05, LOG.darkened(0.3))
				if k % 2 == 0:
					beam(hub, p0, 0.025, LOG)
	for i in 9:                                            # the boards, outside, to stand behind
		var p := o + out * 1.0 + x * (-2.2 + 0.55 * i) + Vector3.UP * -0.2
		box(p, x, out, Vector3(0.5, 2.05 + 0.1 * float(i % 3), 0.07), PLANK.darkened(0.05 * float(i % 4)))
	beam(o + x * 2.2 + Vector3.UP * 0.7, o + x * 3.8 + Vector3.UP * 0.3, 0.05, LOG)
	for i in 4:
		blocks.append([at.x + x.x * (-1.65 + 1.1 * i), at.y + x.z * (-1.65 + 1.1 * i), 1.3])


## The two ways into the ring, as [where, which way is out]
func gaps() -> Array:
	return GAPS.map(func(g: float) -> Array: return [FORT + Vector2(cos(g), sin(g)) * FORT_R, Vector2(cos(g), sin(g))])


## Inside the ring
func in_fort(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(FORT) < FORT_R - 0.8


## Chimney smoke from the cottages near where the level is played
func _smoke() -> void:
	var k := 0
	for h in town.old["houses"]:
		var p := Vector2(h[0], h[1])
		if absi(hash(h[0])) % 4 != 0 or k >= 36 or (p.distance_to(CHURCH) > 260.0 and p.distance_to(CARTS) > 220.0):
			continue
		k += 1
		var q := CPUParticles3D.new()
		q.amount = 12
		q.lifetime = 9.0
		q.preprocess = 9.0
		q.direction = Vector3(0.35, 1, 0.1)
		q.spread = 7.0
		q.gravity = Vector3(0.10, 0.03, 0.03)
		q.initial_velocity_min = 0.7
		q.initial_velocity_max = 1.1
		q.scale_amount_min = 0.7
		q.scale_amount_max = 1.4
		var c := Curve.new()
		c.add_point(Vector2(0, 0.25))
		c.add_point(Vector2(1, 1.0))
		q.scale_amount_curve = c
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.60, 0.60, 0.62, 0.0), Color(0.60, 0.60, 0.62, 0.22), Color(0.70, 0.71, 0.74, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
		q.color_ramp = g
		q.mesh = _puff(2.4, false)
		q.anim_offset_max = 1.0
		q.angle_min = -180.0
		q.angle_max = 180.0
		q.position = Vector3(h[0], float(h[5]) + float(h[6]) + float(h[2]) * 0.62, h[1])
		q.visibility_range_end = 420.0
		add_child(q)


## No snow in June: thistledown and seeds drifting in the warm air
func _snowfall() -> void:
	super._snowfall()
	_snow.amount = 90
	_snow.lifetime = 9.0
	_snow.preprocess = 9.0
	_snow.direction = Vector3(0.6, -0.15, 0.2)
	_snow.spread = 40.0
	_snow.gravity = Vector3(0.15, -0.03, 0.05)
	_snow.initial_velocity_min = 0.3
	_snow.initial_velocity_max = 0.9
	_snow.scale_amount_min = 0.25
	_snow.scale_amount_max = 0.55
	_snow.color = Color(0.95, 0.95, 0.90, 0.55)


func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = SUMMER.get(h, SUMMER["day"])
	if _glide:
		_glide.kill()
	if seconds <= 0.0 or _now.is_empty():
		_paint_sky(to)
		return
	var from := _now.duplicate()
	_glide = create_tween()
	_glide.tween_method(func(k: float) -> void:
		var m := {}
		for key: String in to:
			m[key] = lerp(from[key], to[key], k)
		_paint_sky(m), 0.0, 1.0, seconds)


## No gate out here
func shut_gate(_shut: bool, _at_once := false) -> void:
	pass


func shake_gate() -> void:
	pass


func break_gate() -> void:
	pass


## St John's Night in the ring: a great bonfire, a long table, pierogi and new honey, and the banner
func feast() -> void:
	var o := ground(FORT.x + 4.0, FORT.y - 5.0)
	box(o + Vector3.UP * 0.74, Vector3.RIGHT, Vector3.BACK, Vector3(12.0, 0.08, 1.1), PLANK)
	for i in 5:
		for s: float in [-0.4, 0.4]:
			beam(o + Vector3(-5.6 + i * 2.8, 0, s), o + Vector3(-5.6 + i * 2.8, 0.74, s), 0.05, LOG)
	for s: float in [-1.15, 1.15]:
		box(o + Vector3(0, 0.40, s), Vector3.RIGHT, Vector3.BACK, Vector3(12.0, 0.07, 0.34), PLANK.darkened(0.1))
	for i in 28:
		var h := absi(hash([i, 1648]))
		var p := o + Vector3(-5.6 + i * 0.41, 0.82, -0.35 + 0.1 * float(h % 8))
		var q: Array = [[Color(0.62, 0.40, 0.20), Vector3(0.32, 0.15, 0.22)], [Color(0.92, 0.86, 0.66), Vector3(0.16, 0.06, 0.10)], [Color(0.42, 0.24, 0.15), Vector3(0.13, 0.20, 0.13)], [Color(0.80, 0.50, 0.10), Vector3(0.14, 0.14, 0.14)], [Color(0.30, 0.18, 0.40), Vector3(0.12, 0.05, 0.12)]][h % 5]
		box(p, Vector3.RIGHT.rotated(Vector3.UP, h % 6), Vector3.BACK.rotated(Vector3.UP, h % 6), q[1], (q[0] as Color).darkened(0.03 * float(h % 4)))
	_finish()
	for d: Vector2 in [Vector2(-3.0, 4.0), Vector2(-4.2, 4.6), Vector2(-2.4, 5.4)]:
		_fire(Vector3(FORT.x + d.x, town.floor_at(FORT.x + d.x, FORT.y + d.y), FORT.y + d.y), true, 1.6)
	banner(ground(FORT.x + 6.0, FORT.y + 4.0), 6.5)


# ------------------------------------------------------------------ the villages: sweep wells, haystacks, wayside shrines
const SHRINES := [Vector2(-246.0, -1232.0), Vector2(-128.0, -1214.0), Vector2(318.0, 742.0), Vector2(430.0, 905.0), Vector2(1218.0, 1012.0)]

## Near where the level is played (to keep it light): a sweep well by every few cottages, haystacks in the fields, shrines by the tracks
func _village_things() -> void:
	var spots: Array[Vector2] = [CARTS, BRIDGE_E, CHURCH, FORT]
	var k := 0
	for h in town.old["houses"]:
		var p := Vector2(h[0], h[1])
		if str(h[7]) != "house" or absi(hash([h[0], h[1]])) % 5 != 0 or spots.all(func(q: Vector2) -> bool: return p.distance_to(q) > 320.0):
			continue
		var a: float = h[4]
		var at := p + Vector2(cos(a), -sin(a)) * (float(h[2]) * 0.5 + 4.0) + Vector2(sin(a), cos(a)) * 3.0          # beside the gable end, in the yard
		if town.paint(0, 0, at.x, at.y) > 0.3:                                  # (not on the track)
			continue
		_sweep_well(at, a + 0.6 * float(k % 3))
		k += 1
	var gardens := 0
	for h in town.old["houses"]:
		var p := Vector2(h[0], h[1])
		if str(h[7]) != "house" or float(h[3]) < 10.0 or absi(hash([h[1], h[0]])) % 5 > 2 or (p.distance_to(CHURCH) > 190.0 and p.distance_to(CARTS) > 160.0):
			continue
		var a: float = h[4]
		var gc := p - Vector2(cos(a), -sin(a)) * (float(h[2]) * 0.5 + 2.6)
		var free := ALTARS.all(func(q: Vector2) -> bool: return gc.distance_to(q) > 9.0) and SHRINES.all(func(q: Vector2) -> bool: return gc.distance_to(q) > 7.0) and gc.distance_to(INN) > 12.0 and gc.distance_to(MANOR) > 18.0 and gc.distance_to(CARTS) > 14.0
		for i in 5:                                        # (nothing in the way, and room to walk round it: no track, no other house)
			for j in 7:
				var q := gc - Vector2(cos(a), -sin(a)) * (float(i) * 1.3 - 1.0) + Vector2(sin(a), cos(a)) * (float(j) * 1.9 - 5.7)
				free = free and town.paint(0, 0, q.x, q.y) < 0.2 and town.solid_picture().get_pixel(int((q.x + town.half) * 0.5), int((q.y + town.half) * 0.5)).r < 0.5
		for t in town.old["trees"]:
			free = free and gc.distance_squared_to(Vector2(t[0], t[1])) > 30.0
		for b: Array in blocks:
			free = free and gc.distance_to(Vector2(b[0], b[1])) > float(b[2]) + 6.0
		if free:
			_garden(p, h[2], a, gardens)
			if Settings.has_arg("clock"):
				print("     clock: a garden at %s" % gc.round())
			gardens += 1
	var r := RandomNumberGenerator.new()
	r.seed = 1648
	var stacks := 0
	for i in 900:
		var c: Vector2 = spots[i % spots.size()]
		var p := c + Vector2(r.randf_range(-300, 300), r.randf_range(-300, 300))
		var px: Color = town.pixel(0, p.x, p.y)
		if px.b < 0.6 or px.r > 0.2 or px.g > 0.2 or stacks >= 70 or p.distance_to(MANOR) < 22.0:
			continue
		_haystack(p, r.randf_range(0.8, 1.15))
		stacks += 1
	for q: Vector2 in SHRINES:
		_shrine(q)
	_finish()
	if Settings.has_arg("clock"):
		print("     clock: %d sweep wells, %d gardens, %d haystacks, %d shrines" % [k, gardens, stacks, SHRINES.size()])


## A kitchen garden against a cottage's gable side: a wattle fence round it, cabbages and hollyhocks in it. Nobody walks in: the paths go round
func _garden(p: Vector2, w: float, a: float, seed_: int) -> void:
	var x := Vector3(cos(a), 0, -sin(a))
	var z := Vector3(sin(a), 0, cos(a))
	var c := p - Vector2(x.x, x.z) * (w * 0.5 + 2.6)
	var o := ground(c.x, c.y)
	for q: Array in [[-1.0, -1.0, 1.0, -1.0], [-1.0, -1.0, -1.0, 1.0], [-1.0, 1.0, 1.0, 1.0]]:
		var from: Vector3 = o + x * 2.6 * q[0] + z * 3.6 * q[1]
		var to: Vector3 = o + x * 2.6 * q[2] + z * 3.6 * q[3]
		from.y = town.floor_at(from.x, from.z)
		to.y = town.floor_at(to.x, to.z)
		var n := int(from.distance_to(to) / 0.65)
		for i in n + 1:
			var s := from.lerp(to, float(i) / n)
			beam(s + Vector3.DOWN * 0.2, s + Vector3.UP * (1.12 + 0.07 * float((i + seed_) % 3)), 0.03, LOG.lightened(0.05))
		for h in 6:                                    # woven between them
			beam(from + Vector3.UP * (0.12 + 0.16 * h), to + Vector3.UP * (0.12 + 0.16 * h), 0.045, Color(0.40, 0.31, 0.20).darkened(0.08 * float((h + seed_) % 3)))
	for i in 4:
		for j in 6:
			var s := o + x * (-1.8 + 1.1 * i) + z * (-2.9 + 1.15 * j)
			s.y = town.floor_at(s.x, s.z)
			if i == 0:                                  # hollyhocks along the fence
				beam(s, s + Vector3.UP * 1.5, 0.025, Color(0.25, 0.36, 0.14))
				for k in 4:
					box(s + Vector3.UP * (0.7 + 0.2 * k), x.rotated(Vector3.UP, k), z.rotated(Vector3.UP, k), Vector3(0.17, 0.12, 0.17), [Color(0.78, 0.30, 0.42), Color(0.90, 0.80, 0.82), Color(0.62, 0.12, 0.22)][(j + seed_) % 3])
			else:
				box(s, x.rotated(Vector3.UP, i + j), z.rotated(Vector3.UP, i + j), Vector3(0.46, 0.26, 0.46), Color(0.36, 0.52, 0.28).darkened(0.05 * float((i * j) % 4)))
				box(s + Vector3.UP * 0.16, x, z, Vector3(0.24, 0.2, 0.24), Color(0.52, 0.66, 0.40))
	for i in 3:
		for j in 4:
			var s := o + x * (-1.9 + 1.9 * i) + z * (-2.9 + 1.93 * j)
			blocks.append([s.x, s.z, 1.3])


## The squire's manor in Brzezie: lime-washed, a "broken" Polish roof of shingles, a porch on four columns, two white chimneys (made up, like hundreds that stood)
func _manor() -> void:
	var o := ground(MANOR.x, MANOR.y)
	var way := (CHURCH - MANOR).normalized()
	var z := Vector3(way.x, 0, way.y)                       # out of the front door
	var x := Vector3.UP.cross(z).normalized()
	for q: Array in [[-9.0, 5.0], [9.0, 5.0], [-9.0, -5.0], [9.0, -5.0]]:
		o.y = maxf(o.y, town.floor_at((o + x * q[0] + z * q[1]).x, (o + x * q[0] + z * q[1]).z))
	var lime := Color(0.90, 0.88, 0.82)
	var wood := Color(0.27, 0.20, 0.14)
	var L := 17.0
	var W := 9.4
	box(o + Vector3.DOWN * 1.6, x, z, Vector3(L + 0.3, 2.0, W + 0.3), Color(0.52, 0.49, 0.44))
	box(o + Vector3.UP * 0.3, x, z, Vector3(L, 3.2, W), lime)
	for s: float in [-1.0, 1.0]:                             # windows with shutters, front and back, and one at each end
		for wx: float in [-6.6, -3.9, 3.9, 6.6] + ([0.0] if s < 0.0 else []):
			_manor_window(o + x * wx + z * (W * 0.5) * s, x, z * s)
		for wz: float in [-2.2, 2.2]:
			_manor_window(o + x * (L * 0.5) * s + z * wz, z, x * s)
	var tiles := Color(0.30, 0.23, 0.17)
	var up := Vector3.UP
	var tiers := [[3.5, L * 0.5 + 0.7, W * 0.5 + 0.7, 5.6, L * 0.5 - 1.0, W * 0.5 - 1.5], [5.95, L * 0.5 - 0.6, W * 0.5 - 1.1, 8.2, L * 0.5 - 3.6, 0.0]]          # lower and upper roof, [height, half length, half width] twice
	for t: Array in tiers:
		for s: float in [-1.0, 1.0]:
			st.set_color(tiles.lightened(0.04 * (s + 1.0)))
			quad(o + up * t[0] - x * t[1] + z * t[2] * s, o + up * t[0] + x * t[1] + z * t[2] * s, o + up * t[3] + x * t[4] + z * t[5] * s, o + up * t[3] - x * t[4] + z * t[5] * s)
			st.set_color(tiles)
			quad(o + up * t[0] + x * t[1] * s - z * t[2], o + up * t[0] + x * t[1] * s + z * t[2], o + up * t[3] + x * t[4] * s + z * t[5], o + up * t[3] + x * t[4] * s - z * t[5])
		box(o + up * (float(t[0]) - 0.12), x, z, Vector3(t[1] * 2.0, 0.14, t[2] * 2.0), wood)
	box(o + up * 5.5, x, z, Vector3((L * 0.5 - 1.1) * 2.0, 0.5, (W * 0.5 - 1.6) * 2.0), lime.darkened(0.06))          # the break between them
	for s: float in [-1.0, 1.0]:
		box(o + up * 6.4 + x * 3.6 * s, x, z, Vector3(0.9, 2.5, 0.7), lime)
		box(o + up * 8.9 + x * 3.6 * s, x, z, Vector3(1.1, 0.16, 0.9), Color(0.5, 0.3, 0.22))
	# the porch
	var f := o + z * (W * 0.5)
	box(f + z * 1.3 + Vector3.DOWN * 1.6, x, z, Vector3(5.2, 1.9, 2.7), Color(0.58, 0.55, 0.50))
	box(f + z * 2.95 + Vector3.DOWN * 1.6, x, z, Vector3(3.4, 1.74, 0.7), Color(0.55, 0.52, 0.47))
	for s: float in [-2.2, -0.85, 0.85, 2.2]:
		beam(f + z * 2.3 + x * s + up * 0.3, f + z * 2.3 + x * s + up * 3.3, 0.17, lime.lightened(0.2))
		box(f + z * 2.3 + x * s + up * 0.3, x, z, Vector3(0.46, 0.16, 0.46), lime)
		box(f + z * 2.3 + x * s + up * 3.15, x, z, Vector3(0.46, 0.16, 0.46), lime)
	box(f + z * 1.3 + up * 3.3, x, z, Vector3(5.4, 0.35, 2.7), lime)
	st.set_color(lime)
	for d: float in [2.6, 0.0]:
		quad(f + z * d + x * -2.7 + up * 3.65, f + z * d + x * 2.7 + up * 3.65, f + z * d + up * 5.3, f + z * d + up * 5.3)
	for s: float in [-1.0, 1.0]:
		st.set_color(tiles)
		quad(f + z * 2.9 + x * 3.0 * s + up * 3.5, f + z * -2.4 + x * 3.0 * s + up * 3.5, f + z * -2.4 + up * 5.4, f + z * 2.9 + up * 5.4)
	box(f + z * 0.05 + up * 0.3, x, z, Vector3(1.5, 2.5, 0.12), wood)
	for s: float in [-0.35, 0.35]:
		box(f + z * 0.12 + x * s + up * 0.5, x, z, Vector3(0.55, 2.1, 0.06), wood.lightened(0.10))
	for i in 13:
		for j in 9:
			var p := o + x * (-9.0 + 1.5 * i) + z * (-5.2 + 1.5 * j)
			if j < 7 or absf(-9.0 + 1.5 * i) < 3.4:
				blocks.append([p.x, p.z, 1.1])


func _manor_window(at: Vector3, x: Vector3, out: Vector3) -> void:
	var g := at + Vector3.UP * 1.35
	box(g + out * 0.02, x, out, Vector3(1.15, 1.5, 0.08), Color(0.93, 0.92, 0.88))
	box(g + Vector3.UP * 0.1 + out * 0.05, x, out, Vector3(0.95, 1.3, 0.06), Color(0.10, 0.12, 0.14))
	box(g + Vector3.UP * 0.1 + out * 0.07, x, out, Vector3(0.06, 1.3, 0.06), Color(0.93, 0.92, 0.88))
	box(g + Vector3.UP * 0.85 + out * 0.07, x, out, Vector3(0.95, 0.06, 0.06), Color(0.93, 0.92, 0.88))
	for s: float in [-0.86, 0.86]:
		box(g + x * s + out * 0.03, x, out, Vector3(0.52, 1.5, 0.06), Color(0.20, 0.32, 0.22))


## A sweep well (żuraw): a forked post, a long pole on it with a weight at one end and the bucket's pole at the other, over a box of planks
func _sweep_well(at: Vector2, turn: float) -> void:
	var o := ground(at.x, at.y)
	var x := Vector3(cos(turn), 0, sin(turn))
	var z := x.cross(Vector3.UP)
	blocks.append([at.x, at.y, 1.0])
	for i in 4:                                            # the box round the well
		var side := x if i % 2 == 0 else z
		var acr := z if i % 2 == 0 else x
		box(o + side * 0.6 * (1.0 if i < 2 else -1.0), acr, side, Vector3(1.3, 0.8, 0.12), PLANK.darkened(0.1 * float(i % 2)))
	var post := o + x * -3.2
	beam(post, post + Vector3.UP * 4.4, 0.11, LOG)
	for s: float in [-1.0, 1.0]:
		beam(post + Vector3.UP * 4.2, post + Vector3.UP * 4.9 + z * 0.18 * s, 0.05, LOG)
	var pivot := post + Vector3.UP * 4.5
	var tip := pivot + (x * 0.92 + Vector3.UP * 0.39).normalized() * 6.2          # over the well
	var tail := pivot - (x * 0.92 + Vector3.UP * 0.39).normalized() * 3.0
	beam(tail, tip, 0.06, LOG.lightened(0.05))
	box(tail + Vector3.DOWN * 0.35, x, z, Vector3(0.5, 0.45, 0.45), Color(0.45, 0.43, 0.40))          # a stone for a weight
	var over := Vector3(o.x, tip.y, o.z)
	beam(tip, over + Vector3.DOWN * (tip.y - o.y - 1.6), 0.025, LOG)
	box(over + Vector3.DOWN * (tip.y - o.y - 1.6) + Vector3.DOWN * 0.4, x, z, Vector3(0.3, 0.38, 0.3), PLANK.darkened(0.2))


## A haystack round its pole
func _haystack(at: Vector2, size: float) -> void:
	var o := ground(at.x, at.y)
	var hay := Color(0.62, 0.53, 0.30)
	var n := 9
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		for ring: Array in [[0.0, 1.45, 1.2, 1.25], [1.2, 1.25, 2.6, 0.75], [2.6, 0.75, 3.4, 0.0]]:
			st.set_color(hay.darkened(0.06 * float(i % 3)).lightened(0.05 * float(ring[0] > 1.0)))
			var p0 := o + Vector3(cos(a0) * ring[1], ring[0], sin(a0) * ring[1]) * size
			var p1 := o + Vector3(cos(a1) * ring[1], ring[0], sin(a1) * ring[1]) * size
			var p2 := o + Vector3(cos(a1) * ring[3], ring[2], sin(a1) * ring[3]) * size
			var p3 := o + Vector3(cos(a0) * ring[3], ring[2], sin(a0) * ring[3]) * size
			quad(p0, p1, p2, p3)
	beam(o + Vector3.UP * 3.2 * size, o + Vector3.UP * 4.1 * size, 0.04, LOG)
	blocks.append([at.x, at.y, 1.5 * size])


## A wayside shrine: a white pillar with a little roof, a niche, and a cross on top
func _shrine(at: Vector2) -> void:
	var o := ground(at.x, at.y)
	blocks.append([at.x, at.y, 0.9])
	box(o + Vector3.DOWN * 0.3, Vector3.RIGHT, Vector3.BACK, Vector3(1.0, 2.6, 1.0), Color(0.90, 0.89, 0.84))
	box(o + Vector3.UP * 1.5 + Vector3.BACK * 0.42, Vector3.RIGHT, Vector3.BACK, Vector3(0.5, 0.6, 0.2), Color(0.20, 0.28, 0.52))
	box(o + Vector3.UP * 2.3, Vector3.RIGHT, Vector3.BACK, Vector3(1.25, 0.12, 1.25), Color(0.36, 0.22, 0.16))
	for s: float in [-1.0, 1.0]:
		quad(o + Vector3(-0.65, 2.42, 0.65 * s), o + Vector3(0.65, 2.42, 0.65 * s), o + Vector3(0.65, 2.95, 0), o + Vector3(-0.65, 2.95, 0))
	beam(o + Vector3.UP * 2.9, o + Vector3.UP * 3.6, 0.03, Color(0.25, 0.22, 0.20))
	beam(o + Vector3(-0.18, 3.35, 0), o + Vector3(0.18, 3.35, 0), 0.025, Color(0.25, 0.22, 0.20))
