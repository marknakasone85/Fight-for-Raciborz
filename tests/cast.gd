extends Node
## The people of the story (data/cast.gd) for one stage (--test=cast --level=1920 --stage=1): is everybody there, near where you begin, with room round them, and can the camera of the cut-scene see their face?
var town: Node3D
func _ready() -> void:
	for i in 40:
		await get_tree().physics_frame
	var lv: Node = town.level
	var st: int = lv.view["stage"]
	var want: Array = lv.Cast.here(lv.NAME, st)
	var bad := 0
	if lv._cast.size() != want.size():
		bad += 1
		print("BAD  %s %d: %d of %d people found a place" % [lv.NAME, st, lv._cast.size(), want.size()])
	var space := town.get_world_3d().direct_space_state
	for q: Array in lv._cast:
		var f: Node3D = q[1]
		var face := f.global_position + Vector3.UP * 1.55
		var fwd := -Basis(Vector3.UP, f.rotation.y).z
		var side := fwd.cross(Vector3.UP)
		var seen := 0
		for c: Vector3 in [f.global_position + fwd * 3.3 + side * 1.7 + Vector3.UP * 1.35, f.global_position + fwd * 2.3 - side * 0.55 + Vector3.UP * 1.72]:
			var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(c, face, 1, [town.walker.get_rid()]))
			seen += int(r.is_empty())
			if not r.is_empty():
				print("     in the way: ", r["collider"].get_path(), " at ", (r["position"] as Vector3).snappedf(0.1), ", ", q[0][0], " at ", f.global_position.snappedf(0.1), " looks ", fwd.snappedf(0.01), " camera ", c.snappedf(0.1))
		var at: Vector3 = lv._cast_at(st)
		var d := Vector2(f.position.x - at.x, f.position.z - at.z).length()
		var ok := seen == 2 and d < 14.0
		bad += int(not ok)
		print("%s  %s %d: %s, %.0f m away, seen from %d of 2" % ["ok " if ok else "BAD", lv.NAME, st, q[0][0], d, seen])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
