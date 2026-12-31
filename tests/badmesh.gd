extends Node
## Meshes the graphics card can't draw (--test=badmesh --level=pocket --stage=1, a window or not): triangles whose corners don't come in threes. They're simply not there on the screen.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(float(Settings.arg("wait", "2"))).timeout
	var bad := 0
	var n := 0
	var seen := {}
	var stack: Array[Node] = [get_tree().root]
	while stack.size() > 0:
		var o: Node = stack.pop_back()
		stack.append_array(o.get_children())
		var m: Mesh = o.mesh if o is MeshInstance3D else (o.multimesh.mesh if o is MultiMeshInstance3D and o.multimesh else (o.mesh if o is CPUParticles3D else null))
		if m == null or seen.has(m):
			continue
		seen[m] = true
		for s in m.get_surface_count():
			n += 1
			var a := m.surface_get_arrays(s)
			var prim: int = m.surface_get_primitive_type(s) if m is ArrayMesh else Mesh.PRIMITIVE_TRIANGLES
			var c: int = a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null and a[Mesh.ARRAY_INDEX].size() > 0 else a[Mesh.ARRAY_VERTEX].size()
			if prim == Mesh.PRIMITIVE_TRIANGLES and c % 3 != 0:
				bad += 1
				var mt: Material = o.material_override if o is GeometryInstance3D and o.material_override else m.surface_get_material(s)
				print("BAD  %s, surface %d: %d corners, %s, from %s to %s" % [o.get_path(), s, c, mt.shader.resource_path if mt is ShaderMaterial and mt.shader else mt, m.get_aabb().position.round(), m.get_aabb().end.round()])
	print("RESULT %s (%d meshes)" % ["ALL GOOD" if bad == 0 else "%d BAD" % bad, n])
	get_tree().quit()
