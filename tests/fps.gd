extends Node
## Frames a second in a level (tests/game.pl 60 --path . --resolution 1600x900 -- --test=fps --level=pocket --stage=3): after 10 s to settle, 6 s counted.
var town: Node3D
var t := 0.0
var frames := 0
var low := 999.0

func _process(dt: float) -> void:
	t += dt
	if t > 6.0 and Settings.has_arg("pic") and not has_meta("pic"):          # (and a picture of it into shots/)
		set_meta("pic", true)
		get_viewport().get_texture().get_image().save_jpg("%s/shots/play_%s_%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, Settings.arg("stage", "1")], 0.86)
	if t > 10.0:
		frames += 1
		low = minf(low, 1.0 / maxf(dt, 0.0001))
	if t > 16.0:
		print("FPS %s stage %s: %.0f on average, %.0f at worst, %d fighters" % [town.level_name, Settings.arg("stage", "1"), frames / 6.0, low, town.level.fighters.size() if town.level else 0])
		get_tree().quit()
