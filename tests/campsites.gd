extends Node
## Open ground big enough for a camp (--test=campsites --level=pocket --stage=1 --w=64 --d=48): the emptiest places on the town's map, with how many trees stand in each and how far they are from the castle on foot.
var town: Node3D


func _ready() -> void:
	var w := int(Settings.arg("w", "64"))
	var d := int(Settings.arg("d", "48"))
	var P: RefCounted = town.level.paths.get_script().new()
	var box := Rect2(-900, -1000, 1700, 1900)
	P.setup(town, town.era.blocks, box, 2.0)
	P.add(town.era.opens, false)
	P.finish()
	P.join()
	var cw := int(w / 2.0) + 4
	var ch := int(d / 2.0) + 4
	var sum := PackedInt32Array()
	sum.resize((P.W + 1) * (P.H + 1))
	for j in P.H:
		for i in P.W:
			sum[(j + 1) * (P.W + 1) + i + 1] = sum[j * (P.W + 1) + i + 1] + sum[(j + 1) * (P.W + 1) + i] - sum[j * (P.W + 1) + i] + int(P.grid.is_point_solid(Vector2i(i, j)))
	var out: Array = []
	print("site size ", P.W, " x ", P.H, " shut ", sum[-1], " joined to the Rynek: ", P.joined(Vector3(60, 0, -405), Vector3(-6, 0, 44)), " to Ostróg: ", P.joined(Vector3(60, 0, -405), Vector3(300, 0, -550)))
	for j in range(0, P.H - ch, 3):
		for i in range(0, P.W - cw, 3):
			var bad: int = sum[(j + ch) * (P.W + 1) + i + cw] - sum[j * (P.W + 1) + i + cw] - sum[(j + ch) * (P.W + 1) + i] + sum[j * (P.W + 1) + i]
			if bad > 3:
				continue
			var c := Vector2(P.X0 + (i + cw * 0.5) * 2.0, P.Z0 + (j + ch * 0.5) * 2.0)
			var lo := 1e9
			var hi := -1e9
			for a: float in [-0.5, 0.0, 0.5]:
				for b: float in [-0.5, 0.0, 0.5]:
					var y: float = town.floor_at(c.x + a * w, c.y + b * d)
					lo = minf(lo, y)
					hi = maxf(hi, y)
			if hi - lo > 3.0 or not P.joined(Vector3(60, 0, -405), Vector3(c.x, 0, c.y)):
				continue
			out.append([c, bad, hi - lo, 0])
	for t: Array in town.head["trees"]:
		for q: Array in out:
			if absf(t[0] - q[0].x) < w * 0.5 + 2.0 and absf(t[1] - q[0].y) < d * 0.5 + 2.0:
				q[3] += 1
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[3] + a[1] * 2 + a[2] * 2 < b[3] + b[1] * 2 + b[2] * 2)
	var kept: Array = []
	for q: Array in out:
		if q[3] < 14 and not kept.any(func(k: Array) -> bool: return k[0].distance_to(q[0]) < 90.0):
			kept.append(q)
	kept.sort_custom(func(a: Array, b: Array) -> bool: return a[0].distance_to(Vector2(60, -405)) < b[0].distance_to(Vector2(60, -405)))
	for q: Array in kept:
		var way: PackedVector3Array = P.find(Vector3(60, 0, -405), Vector3(q[0].x, 0, q[0].y))
		var l := 0.0
		for i in range(1, way.size()):
			l += way[i].distance_to(way[i - 1])
		if l < 1150.0:
			print("site %5d %5d  trees %2d  shut %d  slope %.1f  on foot %4d m  %s" % [q[0].x, q[0].y, q[3], q[1], q[2], l, town.hud.near_name(q[0]) if town.hud.has_method("near_name") else ""])
	get_tree().quit()
