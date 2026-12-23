extends Node
## The rocket launcher, the hint and the scouts' report:
##   tests/game.pl 60 --headless --path . -- --test=komar --level=fall --stage=4       (in a window with --hud: pictures shots/komar_1.jpg ...)
## How many shots each weapon takes for each machine, from 25 m, straight ahead; and that a rocket doesn't hurt whoever fired it.
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/komar_%s.jpg" % [ProjectSettings.globalize_path("res://"), n], 0.88)


func _ready() -> void:
	await get_tree().create_timer(3.0 if DisplayServer.get_name() == "headless" else 7.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	var Recon := preload("res://scripts/data/recon.gd")
	await snap("report")
	for q: Array in Recon.lines(lv, lv.view["stage"]):
		print("     %s | %s" % q)
	say(not Recon.lines(lv, lv.view["stage"]).is_empty() or lv.NAME in Recon.NONE, "the scouts have something to say")
	var gave := false
	for kind: String in ["scout", "robot", "armcar", "tank"]:
		for id: String in ["komar", "grot"]:
			for o: int in lv.fighters.keys():                # an empty street
				if lv.fighters[o].d["side"] == 1:
					lv.drop(o)
			lv._reserve.clear()
			var i: int = lv._index(id)
			if not lv.kit["arms"].has(i):
				lv.kit["arms"].append(i)
			lv._dress(i)
			w.arms.take(i)
			var dir := Vector2(0, -1)
			for a in 16:                                      # which way there's room
				var d := Vector2.from_angle(TAU * a / 16.0)
				var to := w.global_position + Vector3(d.x, 0, d.y) * 25.0
				to.y = town.floor_at(to.x, to.z) + 1.4
				if lv.sees(w.cam.global_position, to):
					dir = d
			var f: Node3D = lv._spawn(kind, Vector2(w.global_position.x, w.global_position.z) + dir * 22.0, 0.1)
			f.d = f.d.duplicate()
			f.d["dmg"] = 0
			f.d["speed"] = 0.0
			lv._tip_t = 0.0
			var n := 0
			var t := 0.0
			var said: int = lv.screen.log_.size()
			var hp: float = lv.hp
			while is_instance_valid(f) and not f.down and n < (6 if id == "komar" else 12) and t < 40.0:
				var to: Vector3 = f.heart() - w.cam.global_position
				w.rotation.y = atan2(-to.x, -to.z)
				w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
				await get_tree().physics_frame
				w.arms.busy = 0.0
				w.arms.use()
				n += 1
				if id == "komar" and n == 1 and kind == "scout":
					for k in 7:
						await get_tree().process_frame
					await snap("rocket")
				await get_tree().create_timer(0.7 if id == "komar" else 0.05).timeout
				t += 0.7
				if id == "komar" and n == 1:
					await snap("after_" + kind)
			var fell: bool = not is_instance_valid(f) or f.down
			if id == "komar":
				say(fell and n <= 3, "%s: %d rockets" % [kind, n])
				say(lv.hp >= hp - 1.0, "and nothing happens to whoever fired them")
			else:
				var told := ""
				for q: Array in lv.screen.log_.slice(-3):
					told = str(q[1]) if "bouncing" in str(q[1]) else told
				say(not fell and "bouncing" in told, "%s: a Grot bounces off, and it says: %s" % [kind, preload("res://scripts/data/words.gd").of(told)])
				if not gave:
					gave = true
					await get_tree().create_timer(0.6).timeout
					await snap("hint")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
