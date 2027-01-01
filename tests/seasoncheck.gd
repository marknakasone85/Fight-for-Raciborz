extends Node
## Has each stage its own season from its first second? (--test=seasoncheck --level=X --stage=N): 2032 began in summer instead of snow from 0.9.23 to 0.9.30, because the town set its own season after the level had set its
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var want := str(town.level.view.get("season", "summer"))
	var ok: bool = town.season == want or town.old_book != ""
	print("%s SEASON %s stage %d: %s, the level wants %s" % ["ok  " if ok else "BAD ", Settings.arg("level"), int(town.level.view["stage"]), town.season, want])
	get_tree().quit()
