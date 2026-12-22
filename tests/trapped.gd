extends Node
## Can anybody end up inside a building? (--test=trapped --level=X --stage=N; tests/trapped.sh does every stage.) Gets up again fifty times where the stage does, gets off a horse beside walls
## facing every way, is thrown at walls, and then is put inside a house on purpose: F has to bring you out to where people walk. "before": how often the old way of getting up went through a wall.
var town: Node3D
func _ready() -> void:
	for i in 3:
		await get_tree().physics_frame
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var p: RefCounted = lv.paths
	p.finish()
	lv.god = true
	lv.set_physics_process(false)
	w.set_physics_process(false)
	var home: Vector3 = lv._home()
	var bad := 0
	var many := int(Settings.arg("many", "1"))          # (--many=20: twenty times as many houses, and where it went wrong)
	var before := 0
	var up := 0
	var fine := func() -> bool: return p.open(w.global_position) and p.joined(w.global_position, home) and w.fits(w.global_position) and not w.shut_in()
	for i in 50:
		var o := home + Vector3(randf_range(-1.5, 1.5), 0.3, randf_range(-1.5, 1.5))
		before += int(w._wall_between(home + Vector3.UP * 0.9, o + Vector3.UP * 0.6) or not w.fits(o))
		lv._raise(1, 100.0)
		up += int(not fine.call())
	bad += int(up > 0)
	# squares right beside a wall, all over the stage
	var edge: Array[Vector3] = []
	var solid: Array[Vector3] = []
	for k in 60000:
		var c := Vector2i(randi_range(2, p.W - 3), randi_range(2, p.H - 3))
		if p.grid.is_point_solid(c):
			if solid.size() < 400 * many:
				solid.append(p.place(c))
			continue
		var by := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			by = by or p.grid.is_point_solid(c + d)
		if by and edge.size() < 150 and p.joined(p.place(c), home):
			edge.append(p.place(c))
	var off := 0
	var thrown := 0
	for q in edge:
		w.place(q + Vector3.UP * 0.1, randf() * TAU)
		w.step_down(1.4, 1.8)
		var a := w.global_position + Vector3.UP * 0.9
		off += int(w._wall_between(q + Vector3.UP * 1.0, a) or not w.fits(w.global_position))
		w.place(q + Vector3.UP * 0.1, 0.0)            # thrown at whatever's there, 0.3 m at a time, whether it fits or not
		w._keep_out()
		var dir := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		for i in 12:
			w.global_position += dir * 0.3
			w._keep_out()
		thrown += int(w._wall_between(q + Vector3.UP * 1.0, w.global_position + Vector3.UP * 0.9) and w.global_position.distance_to(q) > 0.4 and w.shut_in())
	bad += int(off > 0) + int(thrown > 0)
	# inside a house
	var shut := 0
	var out := 0
	for q in solid:
		w.place(q + Vector3.UP * 0.1, 0.0)
		if not w.shut_in() or shut >= 25 * many:
			continue
		shut += 1
		var was := w.global_position
		w.get_out()
		var ok: bool = fine.call()
		out += int(ok)
		if not ok:
			var at := w.global_position
			print("     from %s to %s: open %s, joined %s, room %s (on the ground %s), shut in %s" % [was, at, p.open(at), p.joined(at, home), w.fits(at), w.fits(at - Vector3.UP * 0.2), w.shut_in()])
	bad += int(out < shut)
	print("%s  %s %s: got up in a bad place %d of 50 (before: %d), got off through a wall %d of %d, thrown through %d, shut in a house and out again %d of %d" % ["ok " if bad == 0 else "BAD", town.level_name, Settings.arg("stage", "1"), up, before, off, edge.size(), thrown, out, shut])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
