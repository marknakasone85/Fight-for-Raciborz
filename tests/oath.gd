extends Node
## Pictures of a level's oath (--test=oath --level=1241 --stage=1, a window): one of each picture, two thirds of the way through it: shots/oath_<level>_<stage>_1.jpg ... Without a window it only checks that there is one and that it plays.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.5).timeout
	var lv: Node = town.level
	lv.god = true
	var st := int(Settings.arg("stage", "1"))
	var l: Array = load("res://scripts/oath.gd").shots(lv, st)
	if l.is_empty():
		print("%s OATH %s %d: %s" % ["ok  " if (preload("res://scripts/data/oaths.gd").OF.get(town.level_name, {}).get("first" if st == 1 else "last", []) as Array).is_empty() else "BAD ", town.level_name, st, "nothing sworn"])
		get_tree().quit()
		return
	lv.cut.play(l)
	var head := DisplayServer.get_name() == "headless"
	var worst := 1e9
	for i in l.size():
		await get_tree().create_timer(float(l[i]["secs"]) * 0.64).timeout
		var c: Camera3D = lv.cut._cam
		worst = minf(worst, c.global_position.y - town.floor_at(c.global_position.x, c.global_position.z))
		if not head:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/shots/oath_%s_%d_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, st, i + 1], 0.9)
		lv.cut._next = true
		await get_tree().process_frame
		await get_tree().process_frame
	for i in 10:
		await get_tree().process_frame
	var ok: bool = not lv.cut.playing and town.walker.cam.current and worst > 0.1
	print("%s OATH %s %d: %d lines, the camera never lower than %.2f m, %s" % ["ok  " if ok else "BAD ", town.level_name, st, l.size(), worst, "over, and the game's back" if not lv.cut.playing else "still playing"])
	get_tree().quit()
