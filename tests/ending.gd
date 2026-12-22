extends Node
## Pictures of a level's ending (--test=ending --cuts --level=pocket --stage=3, a window): one every --every seconds into shots/end_<level>_NN.jpg. Without a window it only checks that it plays to the end.
var town: Node3D
var t := 0.0
var n := 0
var began := false
var worst := 0.0
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var lv: Node = town.level
	while lv.cut.playing:
		lv.cut._stop = true
		await get_tree().process_frame
	lv._clear(false)
	lv._show({"party": true, "rebuilt": true, "goal": "", "mark": null, "end": {"saved": 1, "killed": 1, "secs": 100, "bank": 10}})
	began = true
	for i in int(Settings.arg("skip", "0")):               # (straight to a later scene)
		await get_tree().process_frame
		await get_tree().process_frame
		lv.cut._next = true

func _process(dt: float) -> void:
	if not began:
		return
	t += dt
	if t > 1.0:
		worst = maxf(worst, dt)
	if DisplayServer.get_name() != "headless" and t > n * float(Settings.arg("every", "2.5")) + 1.0:
		get_viewport().get_texture().get_image().save_jpg("res://shots/end_%s_%02d.jpg" % [town.level_name, n], 0.88)
		n += 1
	if not town.level.cut.playing or t > 260.0:
		print("ENDING %s: %d s, %d pictures, slowest frame %d ms, %s" % [town.level_name, int(t), n, int(worst * 1000), "it played and ended" if t < 260.0 and t > 5.0 else "BAD"])
		get_tree().quit()
