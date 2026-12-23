extends Node
## Every church and castle the map knows, how high, and whether this year has it (--test=spires --headless [--level=1683 --stage=1])
var town: Node3D
func _ready() -> void:
	print("SPIRES year ", town.year, " book ", town.old_book, " houses ", town.house_book)
	for p: Variant in town.head.get("places", []):
		print("SPIRE ", p)
	if town.old is Dictionary:
		print("KEPT ", str(town.old.keys()).left(300))
		for k: String in ["kept", "places", "churches"]:
			if town.old.has(k):
				print(k, " ", str(town.old[k]).left(900))
	get_tree().quit()
