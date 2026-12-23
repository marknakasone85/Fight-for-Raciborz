extends Node
## How far a wall stands from a line, at several heights (--test=scan --at="x,z" --to="x,z" --wide=8 --heights=10,20,30 --headless): from `at` looking to `to`, stepping sideways. For hanging something on a tower
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	for job: String in str(Settings.arg("jobs", "")).split(";", false):
		var p := job.split(",")
		var a := Vector3(float(p[0]), 0, float(p[1]))
		var b := Vector3(float(p[2]), 0, float(p[3]))
		var d := (b - a).normalized()
		var s := d.cross(Vector3.UP)
		var g: float = town.height(b.x, b.z)
		print("SCAN from (%.1f, %.1f) to (%.1f, %.1f), ground %.1f" % [a.x, a.z, b.x, b.z, g])
		for h: String in str(Settings.arg("heights", "10,20,30")).split(","):
			var row := ""
			for i in range(-7, 8):
				var o := a + s * i + Vector3.UP * (g + float(h))
				var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 60.0, 1))
				row += "  .   " if r.is_empty() else "%5.1f " % o.distance_to(r["position"])
			print("SCAN %5s m: %s" % [h, row])
	get_tree().quit()
