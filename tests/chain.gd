extends Node
## The whole story in one sitting: every phase loads after the one before it, its last stage starts, the feast begins, and F goes on.
## tests/chain.sh (about 40 s, no window). It lives under the root, so it's still there when the next phase loads.
var town: Node3D


func _ready() -> void:
	await get_tree().process_frame
	reparent(get_tree().root)
	Settings.args.erase("test")
	var bad := 0
	var order: Array = town.level.STORY.duplicate()
	for i in order.size():
		var lv: Node = town.level
		var fine: bool = lv != null and lv.NAME == order[i]
		if fine:
			lv.god = true
			await get_tree().create_timer(0.6).timeout
			if lv.cut.playing:
				lv.cut._stop = true
			lv._begin(lv.SPAWN_STAGE)
			await get_tree().create_timer(1.0).timeout
			if lv.cut.playing:
				lv.cut._stop = true
			if lv.has_method("_party"):
				lv._party()
			else:
				lv._show({"party": true, "end": {"saved": 1, "killed": 1, "secs": 100, "bank": 1, "fair": 1}})
			for k in 20:
				await get_tree().create_timer(0.25).timeout
				if lv.cut.playing:
					lv.cut._stop = true
				elif k > 4:
					break
			town.walker.global_position += Vector3(0, 0.2, 0)
			var o: Array = lv.offer()
			fine = i == order.size() - 1 or (o.size() > 0 and o[0] == "next")
			print("%s %s: %d people, at the feast F says %s; words %d" % ["ok  " if fine else "BAD ", order[i], lv.fighters.size(), o, str(lv.end_words(lv.view["end"])).length()])
		else:
			print("BAD  %s didn't load" % order[i])
		bad += int(not fine)
		if i == order.size() - 1 or town.level == null:
			break
		lv._go_on()
		var was: Node = town
		for k in 200:
			await get_tree().create_timer(0.1).timeout
			var s: Node = get_tree().current_scene
			if is_instance_valid(s) and s != was and s.get("level") != null and s.level._ready_:
				town = s
				break
	print("RESULT %s, %d MB in use" % ["ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad, OS.get_static_memory_usage() / 1000000])
	get_tree().quit()
