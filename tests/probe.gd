extends Node
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var lv: Node = town.level
	var g: Object = lv.paths
	print("river ", town.river)
	for z in range(-450, -130, 8):
		var l := ""
		for x in range(20, 370, 5):
			var c := "?"
			var i := Vector2i(int((x - g.X0) / g.CELL), int((z - g.Z0) / g.CELL))
			var y: float = town.floor_at(x, z)
			var h: float = town.height(x, z)
			if y > h + 0.6: c = "="
			elif h < town.river + 0.55: c = "~"
			elif g.grid.is_in_boundsv(i) and g.grid.is_point_solid(i): c = "#"
			else: c = str(clampi(int((h - town.river) ), 0, 9))
			l += c
		print("MAP %5d %s" % [z, l])
	get_tree().quit()
