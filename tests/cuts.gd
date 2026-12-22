extends Node
## Pictures of a level's cut-scenes (tests/game.pl ... -- --test=cuts --cuts --year=2027 --stage=4): one every 3 s into shots/.
var town: Node3D
var t := 0.0
var n := 0
var seen := false

func _process(dt: float) -> void:
	t += dt
	var c: Node = town.level.cut
	seen = seen or c.playing
	if c.playing and t > 1.0 + n * 3.0:
		n += 1
		get_viewport().get_texture().get_image().save_jpg("%s/shots/cut%s_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, Settings.arg("stage", "1"), n], 0.85)
	if (seen and not c.playing) or t > 95.0:
		print("CUTS: %d pictures, it %s" % [n, "played and ended" if seen and not c.playing else "didn't play"])
		get_tree().quit()
