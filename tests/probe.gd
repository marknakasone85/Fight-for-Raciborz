extends Node
## Scratch test: what costs the frames in a scene (tests/game.pl 60 --path . --resolution 1600x900 -- --test=probe --level=1648 --stage=1).
## Hides one kind of thing at a time and counts frames for 3 s each.
var town: Node3D
var t := 0.0
var frames := 0
var phase := -1
var names := ["everything", "no grass", "no near trees", "no far trees", "no trees, no grass", "no shadows"]
var hidden: Array = []

func _process(dt: float) -> void:
	t += dt
	if t < 8.0:
		return
	var p := int((t - 8.0) / 3.0)
	if p != phase:
		if phase >= 0:
			print("PROBE %s: %d fps" % [names[phase], frames / 3])
		for n: Node3D in hidden:
			n.visible = true
		hidden.clear()
		town.sun.shadow_enabled = true
		phase = p
		frames = 0
		if phase >= names.size():
			get_tree().quit()
			return
		match names[phase]:
			"no grass":
				var g := town.get_node_or_null("Grass")
				if g: hidden.append(g)
			"no water":
				for c in town.get_children():
					if c is MeshInstance3D and c.material_override != null and str(c.material_override.resource_name).contains("water"):
						hidden.append(c)
				for c in town.find_children("*", "MeshInstance3D", false, false):
					var m: Material = (c as MeshInstance3D).get_active_material(0)
					if m is ShaderMaterial and (m as ShaderMaterial).shader and str((m as ShaderMaterial).shader.resource_path).contains("water"):
						hidden.append(c)
			"no near trees":
				for c in town.find_children("*", "MultiMeshInstance3D", false, false):
					if (c as MultiMeshInstance3D).visibility_range_begin == 0.0:
						hidden.append(c)
			"no far trees":
				for c in town.find_children("*", "MultiMeshInstance3D", false, false):
					if (c as MultiMeshInstance3D).visibility_range_begin > 0.0:
						hidden.append(c)
			"no trees, no grass":
				for c in town.find_children("*", "MultiMeshInstance3D", true, false):
					hidden.append(c)
			"no shadows":
				town.sun.shadow_enabled = false
			"no houses":
				for c in town.find_children("*", "MeshInstance3D", false, false):
					var m: Material = (c as MeshInstance3D).get_active_material(0)
					if m == town._walls or m == town._roofs:
						hidden.append(c)
		for n: Node3D in hidden:
			n.visible = false
		print("PROBE   (%s: %d things hidden)" % [names[phase], hidden.size()])
	frames += 1
