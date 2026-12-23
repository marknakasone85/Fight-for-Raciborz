extends "res://tests/play_story.gd"
## Like play_story, and it says at once when somebody the computer moves gets into a square that's shut (a house, a wall): who, where, and what they were doing
var _where := {}
func _physics_process(dt: float) -> void:
	super(dt)
	if lv == null or lv.paths == null:
		return
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if f.down or f.has_meta("perch") or f.kind in ["drone", "horse", "cart"] or f.kind in f.FLYERS:
			continue
		var ok: bool = lv.paths.open(f.global_position)
		if not ok and _where.get(id, true):
			print("INWALL %.1f s %s %d at %s (was %s), going to %s, target %s, post %s, held %.2f wind %.2f round %s cover %s stuck %.1f" % [t, f.kind, id, f.global_position.snappedf(0.1), f._last.snappedf(0.1), f._path_to.snappedf(0.1) if f._path_to != Vector3.INF else "-", f.target, f.post.snappedf(0.1) if f.post != Vector3.INF else "-", f._held, f._wind, f._round != Vector3.INF, f._cover != Vector3.INF, f._stuck])
		if ok and not _where.get(id, true):
			print("OUTWALL %.1f s %d" % [t, id])
		_where[id] = ok
