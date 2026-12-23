extends Node
## What each part of the picture costs the graphics card (--test=cost --level=pocket --stage=3, a window, --disable-vsync before the --, nothing else running): each is switched off by itself for a second.
var town: Node3D
func _init() -> void:
	process_mode = PROCESS_MODE_ALWAYS


func _ready() -> void:
	var vp := get_viewport()
	var rid := vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	await get_tree().create_timer(6.0).timeout
	get_tree().paused = true                                 # (the same picture all the time)
	var env: Environment = town._env.environment
	var sun: DirectionalLight3D = town.sun
	var ms := func() -> float:
		for i in 8:
			await get_tree().process_frame
		var sum := 0.0
		for i in 16:
			await get_tree().process_frame
			sum += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		return sum / 16.0
	var info := func() -> String:
		var out := ""
		for k: int in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
			out += "%s %.2f M triangles in %d calls  " % ["seen" if k == 0 else "shadow", RenderingServer.viewport_get_render_info(rid, k, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6,
				RenderingServer.viewport_get_render_info(rid, k, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)]
		return out
	print("COST %s, window %s, drawn at %.2f (way %d), quality %d" % [town.level_name, DisplayServer.window_get_size(), vp.scaling_3d_scale, vp.scaling_3d_mode, Settings.quality])
	var tries: Array = [
		["bounced light (SSIL)", env, "ssil_enabled", false], ["corners (SSAO)", env, "ssao_enabled", false], ["haze (volumetric fog)", env, "volumetric_fog_enabled", false],
		["glow", env, "glow_enabled", false], ["MSAA off", vp, "msaa_3d", 0], ["SMAA for FXAA", vp, "screen_space_aa", Viewport.SCREEN_SPACE_AA_SMAA], ["no FXAA", vp, "screen_space_aa", 0],
		["no sun shadows", sun, "shadow_enabled", false], ["2 shadow steps", sun, "directional_shadow_mode", DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS], ["shadows to 250 m", sun, "directional_shadow_max_distance", 250.0],
		["trees cast no shadow", town._tree_groups.reduce(func(a: Array, b: Array) -> Array: return a + b, []), "cast_shadow", 0], ["trees gone", town._tree_groups.reduce(func(a: Array, b: Array) -> Array: return a + b, []), "layers", 0],
		["no blending of shadow steps", sun, "directional_shadow_blend_splits", false], ["way 0 (plain)", vp, "scaling_3d_mode", 0], ["way 1 (FSR 1)", vp, "scaling_3d_mode", 1],
		["scale 0.5", vp, "scaling_3d_scale", 0.5], ["nothing at all", vp, "disable_3d", true]]
	if Settings.has_arg("add"):                              # (--add: one after another, and they stay off)
		var grass: Array = town.get_node("Grass").get_children().filter(func(n: Node) -> bool: return n is GeometryInstance3D)
		tries = [["MSAA off", vp, "msaa_3d", 0], ["FXAA for SMAA", vp, "screen_space_aa", 1], ["4x for 16x", vp, "anisotropic_filtering_level", 2], ["haze", env, "volumetric_fog_enabled", false], ["SSAO", env, "ssao_enabled", false],
			["glow", env, "glow_enabled", false], ["plain scaling", vp, "scaling_3d_mode", 0], ["blending of shadow steps", sun, "directional_shadow_blend_splits", false], ["shadows to 250 m", sun, "directional_shadow_max_distance", 250.0],
			["grass", grass, "layers", 0], ["trees", town._tree_groups.reduce(func(a: Array, b: Array) -> Array: return a + b, []), "layers", 0], ["shadows", sun, "shadow_enabled", false],
			["the sky", env, "background_mode", Environment.BG_COLOR], ["the level's people", town.level, "visible", false], ["scale 0.4", vp, "scaling_3d_scale", 0.4]]
	if Settings.has_arg("parts"):                            # (--parts: the things in the town instead, by what they're made of)
		tries = _parts()
	var base: float = await ms.call()
	print("  everything: %.1f ms  %s" % [base, info.call()])
	for q: Array in tries:
		var list: Array = q[1] if q[1] is Array else [q[1]]
		var was: Variant = list[0].get(q[2])
		for o: Object in list:
			o.set(q[2], q[3])
		var got: float = await ms.call()
		var tris := info.call() as String
		if not Settings.has_arg("add"):
			for o: Object in list:
				o.set(q[2], was)
		print("  %-44s %5.1f ms  (%+.1f)  %s" % [q[0], got, got - base, tris])
	print("  everything again: %.1f ms" % await ms.call())
	for k: int in 3:
		RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][k])
		print("  shadow edges %d: %.1f ms" % [k, await ms.call()])
	get_tree().quit()


## Everything you can see, in groups: whose it is (the child of the town it hangs under) and the shader or kind of material it has
func _parts() -> Array:
	var g := {}
	for n: Node in town.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var own: Node = n
		while own.get_parent() != town:
			own = own.get_parent()
		var mat: Material = gi.material_override
		var mesh: Mesh = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
		if mat == null and mesh and mesh.get_surface_count() > 0:
			mat = mesh.surface_get_material(0)
		var what := "plain"
		if mat is ShaderMaterial and mat.shader:
			what = mat.shader.resource_path.get_file().get_basename()
		var name_ := "town" if str(own.name).begins_with("@") else str(own.name)
		var k := "%s: %s%s" % [name_, what, " (many)" if n is MultiMeshInstance3D else ""]
		if not g.has(k):
			g[k] = []
		g[k].append(gi)
	var out := []
	for k: String in g:
		if g[k].size() > 0:
			out.append(["%s x%d" % [k, g[k].size()], g[k], "layers", 0])
	return out
