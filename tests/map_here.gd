extends Node
## What's open on the paths round a place (--test=map_here --level=pocket --at=10,30 --half=60): one letter for every 3 m; north is up.
var town: Node3D
func _ready() -> void:
	var c: PackedStringArray = str(Settings.arg("at", "0,0")).split(",")
	var h := int(Settings.arg("half", "60"))
	for z in range(-h, h + 1, 3):
		var row := "%5d " % (int(c[1]) + z)
		for x in range(-h, h + 1, 3):
			row += "." if town.level.paths.open(Vector3(int(c[0]) + x, 0, int(c[1]) + z)) else "#"
		print(row)
	get_tree().quit()
