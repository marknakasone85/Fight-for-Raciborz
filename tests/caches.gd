extends Node
## Places to search. In a window: a picture of all eight, shut and open (shots/caches.jpg). Then, in any level: walks to each one there is, presses F, and says what turned up.
##   tests/game.pl 60 --headless --path . -- --test=caches --level=1241 --stage=1
var town: Node3D
const Caches := preload("res://scripts/caches.gd")


func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var bad := 0
	if DisplayServer.get_name() != "headless":
		var o := Vector3(-6, 0, 20)
		for i in 8:
			for j in 2:
				var c := Caches.new()
				c.town = town
				c.kind = Caches.NAMES.keys()[i]
				var p := o + Vector3((i - 3.5) * 1.75, 0, -float(j) * 2.6)
				town.add_child(c)
				c.position = Vector3(p.x, town.height(p.x, p.z), p.z)
				if j == 1:
					c.empty()
		w.place(Vector3(o.x, town.height(o.x, o.z + 6.5) + 0.2, o.z + 6.5), 0.0)
		w._pitch = -0.17
		w.cam.rotation.x = -0.17
		w.arms.visible = false
		await get_tree().create_timer(4.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/caches.jpg"), 0.9)
		get_tree().quit()
		return
	lv.god = true
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	var l: Array = lv.view.get("search", [])
	var far := 0.0
	print("%d places, gold %d" % [l.size(), town.gold])
	for q: Array in l:
		var at := Vector3(q[2], town.floor_at(q[2], q[3]), q[3])
		var way: PackedVector3Array = lv.paths.find(lv._home(), at)
		w.place(at + Vector3(0.9, 0.1, 0), 0.0)
		await get_tree().create_timer(0.25).timeout
		var f: Array = lv.offer()
		lv.screen._said.clear() if "_said" in lv.screen else null
		lv.interact()
		await get_tree().create_timer(0.6).timeout
		var hands: String = w.arms.doing.words if w.arms.doing != null else ""
		await get_tree().create_timer(1.6).timeout
		var now: Array = lv.view["search"].filter(func(r: Array) -> bool: return int(r[0]) == int(q[0]))
		var ok: bool = way.size() > 0 and f.size() > 0 and str(f[0]) == "search:%d" % q[0] and hands != "" and int(now[0][4]) == 1
		bad += int(not ok)
		print("%s %s  F: %s  hands: %s  open: %s   gold %d" % ["ok  " if ok else "BAD ", q[1], f, hands, now[0][4], town.gold])
	print("RESULT ", "ALL GOOD" if bad == 0 and l.size() >= 4 else "%d PROBLEMS" % bad)
	get_tree().quit()
