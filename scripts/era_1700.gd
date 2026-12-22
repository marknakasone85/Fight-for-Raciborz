extends "res://scripts/old_town.gd"
## Racibórz inside its brick wall, 1683 and 1794: the houses come from data/1700.bin (tools/later_towns.py); here the wall and its gate
## towers, the bridge, the market, the castle's yard and gate (as in 1241, in brick), summer or autumn light. Lives at /root/Town/Era1700.

const SUMMER: Dictionary = preload("res://scripts/era_1648.gd").SUMMER
const BRICK := Color(0.47, 0.25, 0.19)


func build() -> void:
	_begin()
	_walls()
	_gate_towers()
	_bridge_posts()
	_stalls()
	_castle_yard()
	_finish()
	banner(ground(123.0, -423.6), 7.4)
	banner(ground(58.0, -396.0), 6.0)
	_castle_gate()
	for f: Array in [[-31.0, 31.5], [40.0, -8.0], [181.0, -262.0], [196.5, -346.0], [126.0, -411.5], [126.0, -426.5], [100.0, -428.0], [73.0, -424.0], [92.0, -192.0]]:
		_fire(Vector3(f[0], town.floor_at(f[0], f[1]), f[1]), false)
	if town.year > 1727:                 # (the column of Our Lady was put up in 1727)
		town._column(Vector3(-1.0, town.height(-1.0, 3.5), 3.5))
	_smoke()
	_snowfall()
	blocks.append([-1.0, 3.5, 3.6 if town.year > 1727 else 1.6])
	for i in 21:
		blocks.append([90.3, -413.0 + i * 1.5, 0.75])
		blocks.append([19.5, -412.0 + i * 1.9, 0.75])
	for i in 14:
		blocks.append([83.6 + i * 1.5, -420.9, 0.7])
		blocks.append([83.6 + i * 1.5, -414.0, 0.7])
	set_hour(Settings.arg("hour", "day"))


## The town wall, brick on a stone foot, with a walk of merlons: where 1241's palisade stood
func _walls() -> void:
	var k := 0
	for w: Array in town.old["pale"]:
		var a := Vector3(w[0], 0, w[1])
		var b := Vector3(w[2], 0, w[3])
		var m := (a + b) * 0.5
		var x := (b - a).normalized()
		var z := Vector3(-x.z, 0, x.x)
		m.y = minf(town.height(a.x, a.z), town.height(b.x, b.z)) - 1.0
		var l := a.distance_to(b) + 0.12
		box(m, x, z, Vector3(l, 1.7, 1.0), Color(0.46, 0.43, 0.39).darkened(0.05 * float(k % 3)))
		box(m + Vector3.UP * 1.7, x, z, Vector3(l, 3.9, 0.8), BRICK.darkened(0.03 * float(k % 4)))
		if k % 2 == 0:
			box(m + Vector3.UP * 5.6, x, z, Vector3(l * 0.6, 0.8, 0.8), BRICK.darkened(0.05))
		k += 1


func _gate_towers() -> void:
	for g: Array in town.old["gates"]:
		if g[0] == "castle":
			continue
		var f := Vector3(sin(g[3]), 0, cos(g[3]))
		var x := Vector3(f.z, 0, -f.x)
		var o := ground(g[1], g[2])
		for s: float in [-1.0, 1.0]:
			box(o + x * 3.7 * s - Vector3.UP, x, f, Vector3(1.9, 6.0, 4.2), BRICK)
			box(o + x * 2.66 * s + f * 1.9 * s, f, x, Vector3(2.6, 3.4, 0.14), PLANK.darkened(0.3))
		box(o + Vector3.UP * 4.6, x, f, Vector3(9.3, 4.4, 4.2), BRICK.darkened(0.04))
		for s: float in [-1.0, 1.0]:
			box(o + x * 1.8 * s + f * 2.12 + Vector3.UP * 6.3, x, f, Vector3(0.5, 1.2, 0.05), DARK)
			box(o + x * 1.8 * s - f * 2.12 + Vector3.UP * 6.3, x, f, Vector3(0.5, 1.2, 0.05), DARK)
		var top := o + Vector3.UP * 12.6
		var c := [o + x * 5.0 + f * 2.5 + Vector3.UP * 9.0, o - x * 5.0 + f * 2.5 + Vector3.UP * 9.0, o - x * 5.0 - f * 2.5 + Vector3.UP * 9.0, o + x * 5.0 - f * 2.5 + Vector3.UP * 9.0]
		st.set_color(Color(0.48, 0.24, 0.17))
		for i in 4:
			for p: Vector3 in [c[i], c[(i + 1) % 4], top]:
				st.add_vertex(p)


## No snow: seeds in the air in August, leaves in October
func _snowfall() -> void:
	super._snowfall()
	_snow.amount = 70
	_snow.lifetime = 9.0
	_snow.preprocess = 9.0
	_snow.direction = Vector3(0.6, -0.2, 0.2)
	_snow.spread = 40.0
	_snow.gravity = Vector3(0.15, -0.05, 0.05)
	_snow.initial_velocity_min = 0.3
	_snow.initial_velocity_max = 0.9
	_snow.scale_amount_min = 0.3
	_snow.scale_amount_max = 0.7
	_snow.color = Color(0.95, 0.95, 0.90, 0.5) if town.year < 1700 else Color(0.62, 0.40, 0.12, 0.8)


func set_hour(h: String, seconds := 0.0) -> void:
	var to: Dictionary = SUMMER.get(h, SUMMER["day"]).duplicate()
	if town.year == 1794 and h == "day":          # October: the sun lower, the light softer
		to["elev"] = 28.0
		to["sun"] = 1.9
		to["sun_col"] = Color(1.0, 0.88, 0.70)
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
