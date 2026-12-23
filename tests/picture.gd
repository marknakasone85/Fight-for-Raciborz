extends Node
## Another picture in the middle of a game, another size of window, and the step down when it's too slow (--test=picture --level=pocket --stage=1, a window): pictures into shots/picture_*.jpg.
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	var bad := 0
	var env: Environment = town._env.environment
	var w := get_tree().root
	var turn: Vector3 = town.sun.rotation
	for q: Array in [["low", 0], ["ultra", 2], ["high", 1]]:
		Settings.choose(q[0])
		await get_tree().create_timer(1.0).timeout
		var ok: bool = Settings.quality == q[1] and env.ssao_enabled == (q[1] >= 1) and env.ssil_enabled == (q[1] == 2) and town.sun.rotation.is_equal_approx(turn)
		bad += 0 if ok else 1
		print("%s %s: the light and the hour are right" % ["ok  " if ok else "BAD ", q[0]])
		get_viewport().get_texture().get_image().save_jpg("%s/shots/picture_%s.jpg" % [ProjectSettings.globalize_path("res://"), q[0]], 0.88)
	for s: Vector2i in [Vector2i(2400, 1500), Vector2i(1200, 700)]:
		w.size = s
		await get_tree().create_timer(0.6).timeout
		var lines := DisplayServer.window_get_size().y * w.scaling_3d_scale
		var want := minf(DisplayServer.window_get_size().y, Settings.PICTURES["high"]["lines"])
		var ok := absf(lines - want) < 3.0
		bad += 0 if ok else 1
		print("%s a window of %s: %d lines" % ["ok  " if ok else "BAD ", DisplayServer.window_get_size(), lines])
	Settings.choose("nonsense")
	bad += 0 if Settings.picture == "high" else 1
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d BAD" % bad))
	get_tree().quit()
