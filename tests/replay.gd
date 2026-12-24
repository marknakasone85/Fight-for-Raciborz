extends Node
## How you went down, shown again (scripts/replay.gd): shot from far off, an arrow or a blade, an explosion, and from a roof if there's somebody on one.
##   tests/game.pl 90 --headless --path . -- --test=replay --replay --level=1920 --stage=1        in a window with --hud: shots/replay_<how>_<n>.jpg
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().process_frame
	return false


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/replay_%s.jpg" % n), 0.88)


func _ready() -> void:
	await get_tree().create_timer(3.0 if DisplayServer.get_name() == "headless" else 8.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var r: Node3D = lv.replay
	var old: bool = town.year > 0 and town.year < 1700
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1 or lv.fighters[id].d["how"] != "":          # (nor any of ours, who'd shoot him first)
			lv.drop(id)
	for q: Array in [["bow" if old else "gun", "archer" if town.year == 1241 else ("tatar" if old else {"1920": "bolshevik", "1945": "wehr", "haiti": "french"}.get(lv.NAME, "soldier")), 24.0],
			["cut", "raider" if town.year == 1241 else ("cossack" if old else {"1920": "bolshevik", "1945": "wehr", "haiti": "french"}.get(lv.NAME, "soldier")), 1.6], ["blast", "", 3.0]]:
		if lv.down:
			lv.get_up(lv._home() + Vector3.UP * 0.2, 100.0)
			lv._downs.clear()
		lv.hp = 60.0
		lv._helped = 0
		var home: Vector3 = lv._home()
		w.place(home + Vector3.UP * 0.1, 0.0)
		var f: Node3D = null
		var at := home
		if q[1] != "":
			for i in 40:                                       # in the open, this far off
				var a := TAU * i / 40.0
				var p: Vector3 = lv.paths.place(lv.paths.nearest(home + Vector3(cos(a), 0, sin(a)) * q[2]))
				if absf(p.distance_to(home) - q[2]) < 3.0 and lv.sees(p + Vector3.UP * 1.5, home + Vector3.UP * 1.5):
					at = p
					break
			f = lv._make(lv._new_id(), q[1], at, false)
			f.set_physics_process(false)
			f.yaw = atan2(at.x - home.x, at.z - home.z)
		w.auto = Vector2(0, 0.6)                                   # walking: so that there's something to see
		await get_tree().create_timer(3.4).timeout
		w.auto = Vector2.INF
		var from: Vector3 = f.global_position if f else w.global_position + Vector3(q[2], 0, 0)
		if q[0] == "gun":
			lv._tracer(f.muzzle(), w.global_position + Vector3.UP * 1.4, "rifle")
		elif q[0] == "bow":
			lv._fly(f.heart(), w.global_position + Vector3.UP * 1.2, 0.6)
			await get_tree().create_timer(0.6).timeout
		elif q[0] == "cut":
			f.global_position = w.global_position + Vector3(1.2, 0, 1.0)
			f.act("cut")
			await get_tree().create_timer(0.4).timeout
			from = f.global_position
		else:
			lv._boom(from)
		lv.hurt_me(400.0, from, q[0])
		say(lv.down and r.playing, "%s: down, and it's shown again: \"%s | %s\"" % [q[0], r.words[0], str(r.words[1]).replace("\n", " / ")])
		say(await until(func() -> bool: return r._ui.visible and r._cam.current, 3.0), "   the camera's behind it")
		if f:
			say(r._ghosts.has(f.id) and not f.visible, "   he's in it, and the real one isn't to be seen")
		for i in 6:
			if not r.playing:
				break
			await snap("%s_%d" % [q[0], i])
			await get_tree().create_timer(0.85).timeout
		say(await until(func() -> bool: return not r.playing, 12.0) and w.cam.current and (f == null or f.visible) and town.hud.visible and r._ghosts.is_empty(), "   and it's over: everything's as it was")
		var t0 := Time.get_ticks_msec()
		say(await until(func() -> bool: return not lv.down, 9.0), "   and I get up again (%.1f s later)" % ((Time.get_ticks_msec() - t0) * 0.001))
		if f:
			lv.drop(f.id)
	w.place(lv._home() + Vector3.UP * 0.1, 0.0)                         # Space ends it at once
	await get_tree().create_timer(1.5).timeout
	lv.hp = 10.0
	lv.hurt_me(400.0, w.global_position + Vector3(4, 0, 0), "blast")
	await until(func() -> bool: return r._ui.visible, 3.0)
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.pressed = true
	Input.parse_input_event(e)
	say(await until(func() -> bool: return not r.playing and w.cam.current, 1.0), "Space skips it")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
