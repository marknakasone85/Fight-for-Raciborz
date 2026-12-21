extends Node
## For tests/loads.sh: a second of play, then out.

var town: Node3D


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	print("LOADED, year %d, level %s" % [town.year, town.level_name if town.level_name != "" else "none"])
	get_tree().quit()
