extends Node
## The five camps of 2032 (--test=camps --level=pocket --stage=1; the last one: --stage=4): walk up, the guards fall, the chain's cut, and everybody inside has to get out, by themselves.
## In a window (--hud if you like) pictures: shots/camp_<which>_<n>.jpg. --only=1: one of them. --siege (with --stage=3): the siege instead, seen from the lookout.
var town: Node3D
var bad := 0
var pics := DisplayServer.get_name() != "headless"


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func snap(nm: String) -> void:
	if pics:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/camp_%s.jpg" % nm, 0.9)


func wait(secs: float) -> void:
	await get_tree().create_timer(secs).timeout


func _ready() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	town.hud.visible = Settings.has_arg("hud")
	lv.screen.visible = Settings.has_arg("hud")
	await wait(1.0)
	if Settings.has_arg("siege"):
		await _siege(lv, w)
	else:
		for i in lv.CAMPS.size():
			if lv.CAMPS[i]["stage"] == int(lv.view["stage"]) and Settings.arg("only", str(i)) == str(i):
				await _one(lv, w, i)
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d BAD" % bad))
	get_tree().quit()


func _one(lv: Node, w: CharacterBody3D, i: int) -> void:
	if lv._posts.is_empty() or not lv._posts.any(func(q: Array) -> bool: return q.size() > 4 and q[4] == i):
		lv._step = 3
		lv._camps_begin([i])
	var c: Dictionary = lv.CAMPS[i]
	var b: Dictionary = lv._built[i]
	var out: Vector2 = b["out"]
	var eye: Vector2 = b["gate"] + out * 24.0 + Vector2(9, 0)
	var at: Vector3 = lv.paths.place(lv.paths.nearest(Vector3(eye.x, 0, eye.y)))
	w.place(at + Vector3.UP * 0.1, 0.0 if out.y > 0.0 else PI)
	w.rotation.y = atan2(at.x - b["gate"].x, at.z - b["gate"].y)
	await wait(1.6)
	var q: Dictionary = lv._camps[i]
	say(q["people"].size() == int(c["people"]) and q["guards"].size() >= 10, "%s: %d people, %d guards" % [c["name"], q["people"].size(), q["guards"].size()])
	var out_of := 0
	for id: int in q["people"]:
		var p: Vector3 = lv.fighters[id].global_position
		out_of += int(absf(p.x - c["at"].x) > c["w"] * 0.5 or absf(p.z - c["at"].y) > c["d"] * 0.5)
	say(out_of == 0, "%s: %d of them outside the wire before it's open" % [c["name"], out_of])
	await snap("%d_0" % i)
	for id: int in q["guards"].duplicate():
		if lv.fighters.has(id):
			lv._fell(id, Vector3(out.x, 0, out.y))
	await wait(1.6)
	say(lv._cleared(i), "%s: no guards left, the chain can be cut" % c["name"])
	w.place(lv.paths.place(lv.paths.nearest(Vector3(b["gate"].x, 0, b["gate"].y + out.y * 2.5))) + Vector3.UP * 0.1, w.rotation.y)
	await wait(0.4)
	lv.interact()
	await wait(0.3)
	say(lv._opened(i), "%s: F, and it's open" % c["name"])
	w.place(at + Vector3.UP * 0.1, w.rotation.y)
	var saved: int = lv._saved
	for k in 6:
		await wait(1.5)
		await snap("%d_%d" % [i, k + 1])
	var t := 0.0
	while int(q["st"]) == 3 and t < 50.0:
		await wait(1.0)
		t += 1.0
	say(lv._saved - saved >= int(c["people"]) - 1, "%s: %d of %d got out, %.0f s after the gate opened" % [c["name"], lv._saved - saved, c["people"], q["t"]])
	for id: int in lv.fighters.keys():
		if lv.fighters.has(id) and lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	lv._reserve.clear()


func _siege(lv: Node, w: CharacterBody3D) -> void:
	var up: Dictionary = town.high.LOOKOUTS[1]
	w.place(Vector3(up["at"].x, town.floor_at(up["at"].x, up["at"].y) + float(up["up"]) + 0.2, up["at"].y), -PI * 0.5)
	lv._step = 10 + 2 * int(Settings.arg("wave", "4"))
	var most := 0
	for k in 8:
		await wait(4.0)
		most = maxi(most, lv._enemies())
		w.rotation.y = -PI * 0.5 + [0.0, 0.5, -0.4, 0.2, 0.7, -0.6, 0.0, 0.4][k]
		w.cam.rotation.x = -0.16
		await wait(0.1)
		await snap("siege_%d" % k)
	say(most >= 15, "%d of them at once" % most)
