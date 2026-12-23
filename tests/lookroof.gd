extends Node
## The map's own triangles in a box (--test=lookroof --box=x0,z0,x1,z1 --headless): corners of walls and roofs, for building something by hand on them
var town: Node3D
func _ready() -> void:
	var c := Settings.arg("box", "66,-442,92,-422").split(",")
	var r := Rect2(float(c[0]), float(c[1]), float(c[2]) - float(c[0]), float(c[3]) - float(c[1]))
	for mi: MeshInstance3D in town.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D):
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var m := mi.mesh.surface_get_material(0) if mi.material_override == null else mi.material_override
		if not (m is ShaderMaterial) or m.shader == null or not (m.shader.resource_path.get_file() in ["walls.gdshader", "roofs.gdshader"]):
			continue
		var a := mi.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		if a[Mesh.ARRAY_INDEX] != null:
			continue
		for t in range(0, v.size(), 3):
			var q := [mi.position + v[t], mi.position + v[t + 1], mi.position + v[t + 2]]
			if q.all(func(p: Vector3) -> bool: return r.has_point(Vector2(p.x, p.z))):
				print("%s %s" % [m.shader.resource_path.get_file().left(4).to_upper(), " ".join(q.map(func(p: Vector3) -> String: return "(%.2f, %.2f, %.2f)" % [p.x, p.y, p.z]))])
	get_tree().quit()
