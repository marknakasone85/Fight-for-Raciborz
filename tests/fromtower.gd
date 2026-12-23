extends Node
## You're up the tower and they come (--test=fromtower --level=1945 --stage=3 --kind=wehr --headless --fixed-fps 60): do they find places from which they see you, and shoot back? And blades: do they keep out of sight?
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var lv: Node = town.level
	lv.paths.finish()
	var w: CharacterBody3D = town.walker
	var i := int(Settings.arg("tower", "0"))
	var f: Vector2 = town.high.LOOKOUTS[i]["foot"]
	w.place(Vector3(f.x, town.floor_at(f.x, f.y) + 0.2, f.y), 0.0)
	await get_tree().physics_frame
	town.high.use()
	if not Settings.has_arg("back"):
		w.place(town.high.rail(w.global_position) + Vector3.UP * 0.12, w.rotation.y)          # (at the railing, where you shoot from)
	lv._clear(true)
	await get_tree().process_frame
	var c: Vector3 = town.high.deck(i)
	var from := Vector2(c.x, c.z) + Vector2(float(Settings.arg("dx", "-60")), float(Settings.arg("dz", "-70")))
	lv._wave({str(Settings.arg("kind", "wehr")): 6}, from, 7.0)
	var full: float = lv.hp
	var lost := 0.0
	for s in 8:
		var before: float = lv.hp
		await get_tree().create_timer(5.0).timeout
		lost += maxf(0.0, before - lv.hp)
		lv.hp = full
		var see := 0
		var n := 0
		var near := 0
		for id: int in lv.fighters:
			var e: Node3D = lv.fighters[id]
			if not e.down and e.d["side"] == 1:
				n += 1
				see += int(lv.sees(e.heart(), w.global_position + Vector3.UP * 1.2))
				near += int(Vector2(e.global_position.x - c.x, e.global_position.z - c.z).length() < 14.0)
		print("TOWER %2d s: %d of them, %d see me, %d right underneath, I've lost %d health; still up %s" % [(s + 1) * 5, n, see, near, int(lost), town.high.up(w.global_position)])
	get_tree().quit()
