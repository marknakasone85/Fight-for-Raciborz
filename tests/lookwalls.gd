extends Node
## Walls round a place (--test=lookwalls --box=x0,z0,x1,z1 --headless): every wall of the map that touches it, end to end, how high, and the ground at its foot
var town: Node3D
func _ready() -> void:
	var c := Settings.arg("box", "0,-500,80,-420").split(",")
	var r := Rect2(float(c[0]), float(c[1]), float(c[2]) - float(c[0]), float(c[3]) - float(c[1]))
	var seen := {}
	for mi: MeshInstance3D in town.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D):
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var m := mi.mesh.surface_get_material(0) if mi.material_override == null else mi.material_override
		if not (m is ShaderMaterial) or m.shader == null or not m.shader.resource_path.ends_with("walls.gdshader"):
			continue
		var a := mi.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
		var ix: Variant = a[Mesh.ARRAY_INDEX]
		var n: int = (ix as PackedInt32Array).size() if ix != null else v.size()
		for t in range(0, n, 3):
			var q := [v[ix[t]] if ix != null else v[t], v[ix[t + 1]] if ix != null else v[t + 1], v[ix[t + 2]] if ix != null else v[t + 2]]
			var uv: Vector2 = u[ix[t]] if ix != null else u[t]
			for i in 3:
				var p: Vector3 = mi.position + q[i]
				var s: Vector3 = mi.position + q[(i + 1) % 3]
				if absf(p.y - s.y) < 0.6 and Vector2(p.x - s.x, p.z - s.z).length() > 1.5 and p.y < town.height(p.x, p.z) + 2.5 and (r.has_point(Vector2(p.x, p.z)) or r.has_point(Vector2(s.x, s.z))):
					var k := "%.1f,%.1f %.1f,%.1f" % [minf(p.x, s.x), p.z if p.x < s.x else s.z, maxf(p.x, s.x), s.z if p.x < s.x else p.z]
					if not seen.has(k):
						seen[k] = true
						print("WALL (%.1f, %.1f) to (%.1f, %.1f)  %.1f m long, eaves %.1f, foot %.1f, ground %.1f" % [p.x, p.z, s.x, s.z, Vector2(p.x - s.x, p.z - s.z).length(), uv.y, p.y, town.height(p.x, p.z)])
	for s: Variant in town.head.get("stacks", []):
		if s is Array and r.grow(30).has_point(Vector2(s[0], s[1])):
			print("STACK ", s)
	get_tree().quit()
