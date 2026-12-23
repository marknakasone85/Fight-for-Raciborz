extends Node
## What enemies leave behind:   tests/game.pl 60 --headless --path . -- --test=loot --level=1920 --stage=3 --foe=bolshevik     (in a window with --hud: shots/loot_<level>.jpg)
## Forty of them fall: how many leave something, and what; then each kind of thing is picked up with F, and good ammunition is tried on something in armour.
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func take(lv: Node, what: String) -> bool:
	var w: CharacterBody3D = town.walker
	lv._show({"found": []})
	lv._leave_food(w.global_position, what)
	if lv.view["found"].is_empty():
		return false
	var q: Array = lv.view["found"][0]
	w.place(Vector3(q[2] + 0.6, town.floor_at(q[2] + 0.6, q[3]) + 0.1, q[3]), 0.0)
	for i in 6:
		await get_tree().physics_frame
	var o: Array = lv.offer()
	if o.is_empty() or not str(o[0]).begins_with("find:"):
		print("     F says: %s" % str(o))
		return false
	print("     %s" % preload("res://scripts/data/words.gd").of(o[1]))
	lv.interact()
	for i in 4:
		await get_tree().physics_frame
	return lv.view["found"].is_empty() and lv._find_nodes.is_empty()


func _ready() -> void:
	await get_tree().create_timer(2.0 if DisplayServer.get_name() == "headless" else 7.0).timeout
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	await get_tree().create_timer(3.0).timeout                # (the food that lies about is put down first)
	var foe := Settings.arg("foe", "bolshevik")
	lv._show({"found": []})
	var gun: int = lv._index(Settings.arg("gun", "blyskawica"))
	lv.kit["arms"].append(gun)
	var got := {}
	var spot: Vector3 = lv.paths.place(lv.paths.nearest(w.global_position + Vector3(9, 0, 9)))
	var n := 0
	for i in 40:
		var f: Node3D = lv._spawn(foe, Vector2(spot.x, spot.z), 3.0)
		var had: int = lv.view["found"].size()
		lv._take(f.id, 9999.0, Vector3.RIGHT, 1)
		if lv.view["found"].size() > had:
			n += 1
			var k: String = lv.view["found"][-1][1]
			got[k] = int(got.get(k, 0)) + 1
		if lv.view["found"].size() > 9 and i < 39:
			lv._show({"found": []})
	say(n >= 9 and n <= 32, "%d of 40 left something: %s" % [n, got])
	if DisplayServer.get_name() != "headless":
		var i := 0
		lv._show({"found": []})
		for k: String in ["arm:" + str(lv.Finds.CARRIED[foe][0]), "ammo", "trap:" + str(lv.TRAPS[0]), "arm:" + str(lv.Finds.CARRIED[foe][-1]), "bread"]:
			var l: Array = lv.view["found"].duplicate()
			l.append([900 + i, k, w.global_position.x - 1.6 + 0.8 * i, w.global_position.z - 2.2])
			lv._show({"found": l})
			i += 1
		w.rotation.y = 0.0
		w.cam.rotation.x = -0.45
		await get_tree().create_timer(1.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/shots/loot_%s.jpg" % [ProjectSettings.globalize_path("res://"), town.level_name], 0.88)
	for f: int in lv.fighters.keys():
		if lv.fighters[f].d["side"] == 1:
			lv.drop(f)
	for id: String in lv.Finds.CARRIED[foe]:
		var i: int = lv._index(id)
		lv.kit["arms"].erase(i)
		var took: bool = await take(lv, "arm:" + id)
		say(took and lv.kit["arms"].has(i) and w.arms.now == i, "his %s is mine, and in my hands" % id)
	for t: String in lv.TRAPS:
		if t in ["grenade", "pitch", "garlic"]:
			var had := int(lv.kit.get("traps", {}).get(t, 0))
			say(await take(lv, "trap:" + t) and int(lv.kit["traps"][t]) == had + 2, "two %s" % t)
	var car: Node3D = lv._spawn("armcar", Vector2(spot.x, spot.z), 0.5)
	car.hunt = false
	var hp: float = car.hp
	lv._strike(1, car.id, gun, Vector3.RIGHT, false)
	var plain: float = hp - car.hp
	say(await take(lv, "ammo") and int(lv.kit["good"]) == lv.GOOD, "a box of ammunition")
	hp = car.hp
	lv._strike(1, car.id, gun, Vector3.RIGHT, false)
	say(hp - car.hp > plain * 3.0 and int(lv.kit["good"]) == lv.GOOD - 1, "an armoured car: %.0f a hit before, %.0f with it, %d left" % [plain, hp - car.hp, lv.kit["good"]])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
