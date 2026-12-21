extends Node
## For tests/loads.sh: a second of play, then out.

var town: Node3D


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	print("LOADED, year %d" % town.year)
	get_tree().quit()
