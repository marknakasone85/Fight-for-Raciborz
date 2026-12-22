extends Node
## How many different shaders a level needs (--test=kinds): every one costs a new computer about two seconds of standing still, the first time.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var kinds := {}
	var see := func(m: Material, who: String) -> void:
		if m == null:
			return
		var k := ""
		if m is ShaderMaterial:
			k = "own: " + str(m.shader.resource_path.get_file() if m.shader and m.shader.resource_path != "" else "made in code %d" % (m.shader.get_instance_id() if m.shader else 0))
		elif m is BaseMaterial3D:
			var f := []
			for p: Dictionary in m.get_property_list():
				if p["name"] in ["transparency", "blend_mode", "cull_mode", "shading_mode", "diffuse_mode", "specular_mode", "vertex_color_use_as_albedo", "vertex_color_is_srgb", "billboard_mode", "no_depth_test", "emission_enabled", "normal_enabled", "rim_enabled", "clearcoat_enabled", "disable_receive_shadows", "depth_draw_mode", "texture_filter", "uv1_triplanar", "grow", "proximity_fade_enabled", "distance_fade_mode", "backlight_enabled", "subsurf_scatter_enabled", "particles_anim_h_frames", "roughness_texture_channel", "disable_ambient_light", "disable_fog", "alpha_antialiasing_mode", "shadow_to_opacity"]:
					var v: Variant = m.get(p["name"])
					var d: Variant = ClassDB.class_get_property_default_value("StandardMaterial3D", p["name"])
					if v != d:
						f.append("%s=%s" % [p["name"], v])
			for t in ["albedo_texture", "normal_texture", "roughness_texture", "emission_texture", "metallic_texture"]:
				if m.get(t) != null:
					f.append(t)
			k = "standard: " + ", ".join(f)
		else:
			k = m.get_class()
		if not kinds.has(k):
			kinds[k] = {}
		kinds[k][who] = true
	for n in get_tree().root.find_children("*", "", true, false):
		if n is GeometryInstance3D:
			see.call(n.material_override, n.get_class())
			see.call(n.material_overlay, n.get_class())
		if n is MeshInstance3D and n.mesh:
			for i in n.mesh.get_surface_count():
				see.call(n.get_active_material(i), "Mesh")
		if n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			for i in n.multimesh.mesh.get_surface_count():
				see.call(n.multimesh.mesh.surface_get_material(i), "Multi")
		if n is CPUParticles3D and n.mesh:
			see.call(n.mesh.surface_get_material(0), "Particles")
	print("KINDS %s: %d" % [town.level_name, kinds.size()])
	for k: String in kinds:
		print("   ", k.left(170), "   ", kinds[k].keys())
	get_tree().quit()
