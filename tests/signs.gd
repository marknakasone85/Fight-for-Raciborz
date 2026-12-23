extends Node
## The green signs over those who sell things. Alone it lists every shop of the level and checks that it has a sign, that it's where the seller is, and that only today's shops show theirs:
##   tests/game.pl 40 --headless --path . -- --test=signs --level=1920 --stage=1        in a window with --hud: pictures shots/signs_<level>_1.jpg (from 9 m), _2 (25 m), _3 (the big map)
var town: Node3D

func _ready() -> void:
	await get_tree().create_timer(3.0 if DisplayServer.get_name() == "headless" else 8.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var bad := 0
	var s: int = lv.view["stage"]
	var one := ""
	for k: String in lv.SHOPS:
		var h: Dictionary = lv.SHOPS[k]
		var open: bool = s >= int(h["from"]) and s <= int(h["to"])
		var sells: Array = lv.Sign.sells(lv, k)
		var ok: bool = lv._signs.has(k) and lv._signs[k].visible == open and not sells.is_empty() and Vector2(lv._signs[k].position.x, lv._signs[k].position.z).distance_to(h["at"]) < 6.0
		bad += int(not ok)
		if open or not ok:
			print("%s %s %d %s: %s" % ["ok  " if ok else "BAD ", town.level_name, s, h["name"], sells])
		if open and h.has("who") and one == "":
			one = k
	if DisplayServer.get_name() != "headless" and one != "":
		lv.god = true
		lv.screen._scouts_t = 0.01
		var at: Vector3 = lv._signs[one].position
		for i in 2:
			var far: float = [7.0, 26.0][i]
			var best := Vector3.INF
			for a in 24:
				var p := at + Vector3(cos(TAU * a / 24.0), 0, sin(TAU * a / 24.0)) * far
				p = lv.paths.place(lv.paths.nearest(p))
				if best == Vector3.INF or (lv.sees(p + Vector3.UP * 1.6, at) and not lv.sees(best + Vector3.UP * 1.6, at)):
					best = p
			w.place(best + Vector3.UP * 0.1, 0.0)
			var to: Vector3 = at - w.cam.global_position
			w.rotation.y = atan2(-to.x, -to.z)
			await get_tree().create_timer(1.2).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/shots/signs_%s_%d.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name, i + 1], 0.88)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
