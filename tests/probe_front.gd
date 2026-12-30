extends Node
## The corners of every triangle of the map's walls and roofs in a box (--box=x0,z0,x1,z1), with normal and colour
var town: Node3D
func _ready() -> void:
	var c := Settings.arg("box").split_floats(",")
	var r := Rect2(c[0], c[1], c[2] - c[0], c[3] - c[1])
	town._open(town.map)
	for key: String in town.head["toc"]:
		if not (key.begins_with("wall_") or key.begins_with("roof_")):
			continue
		var b: PackedByteArray = town._part(key, town.map)
		var n := b.size() / 56
		var v := b.slice(0, n * 12).to_vector3_array()
		var nn := b.slice(n * 12, n * 24).to_vector3_array()
		var col := b.slice(n * 40, n * 56).to_color_array()
		for t in range(0, n, 3):
			if r.has_point(Vector2(v[t].x, v[t].z)) and r.has_point(Vector2(v[t + 1].x, v[t + 1].z)) and r.has_point(Vector2(v[t + 2].x, v[t + 2].z)):
				print("TRI %s n(%.2f %.2f %.2f) (%.1f %.1f %.1f) (%.1f %.1f %.1f) (%.1f %.1f %.1f) c(%.2f %.2f %.2f %.3f)" % [key, nn[t].x, nn[t].y, nn[t].z, v[t].x, v[t].y, v[t].z, v[t + 1].x, v[t + 1].y, v[t + 1].z, v[t + 2].x, v[t + 2].y, v[t + 2].z, col[t].r, col[t].g, col[t].b, col[t].a])
	get_tree().quit()
