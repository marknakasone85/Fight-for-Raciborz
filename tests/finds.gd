extends Node
## Food to find, armour that gets better, gold and loyalty for each invader (--test=finds --level=X --stage=N): is there enough of it, can you get to all of it, does F take it and is it then gone?
var town: Node3D
func _ready() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	var bad := 0
	lv.god = true
	await get_tree().create_timer(2.6).timeout
	var l: Array = lv.view["found"]
	var kinds := {}
	var walled := 0
	for q: Array in l:
		kinds[q[1]] = int(kinds.get(q[1], 0)) + 1
		var at: Vector3 = lv.paths.place(lv.paths.cell(Vector3(q[2], 0, q[3])))
		walled += int(not lv.paths.joined(at, lv._home()) or not w.fits(at))
	var most: float = l.reduce(func(m: float, q: Array) -> float: return maxf(m, Vector2(q[2], q[3]).distance_to(Vector2(lv._home().x, lv._home().z))), 0.0)
	var say := func(ok: bool, s: String) -> void:
		if not ok:
			print("BAD  ", s)
	var ok: bool = l.size() >= mini(lv.FINDS, 5) and walled == 0
	bad += int(not ok)
	say.call(ok, "only %d, %d can't be got at" % [l.size(), walled])
	if l.size() > 0:
		var q: Array = l[0]
		var had := int(lv.kit["food"].get(q[1], 0))
		w.place(Vector3(q[2], town.floor_at(q[2], q[3]) + 0.2, q[3]), 0.0)
		await get_tree().create_timer(0.2).timeout
		var o: Array = lv.offer()
		if o.size() > 0 and str(o[0]).begins_with("find:"):
			lv.interact()
			ok = int(lv.kit["food"].get(q[1], 0)) == had + 1 and lv.view["found"].size() == l.size() - 1 and not lv._find_nodes.has(int(q[0]))
			bad += int(not ok)
			say.call(ok, "F didn't take it")
		else:
			print("     (something else here first: %s)" % str(o))
	# armour: twice, then no more
	var hurt := func() -> float:
		lv.hp = 100.0
		lv.god = false
		lv.hurt_me(20.0, w.global_position + w.global_basis.z * 3.0, "cut")
		lv.god = true
		return 100.0 - lv.hp
	for item: String in ["hat", "mail"]:
		if not lv.GOODS.has(item):
			continue
		var took: Array = []
		for n in 3:
			lv.kit[item] = n
			took.append(snappedf(hurt.call(), 0.01))
		lv.kit[item] = 0
		ok = took[1] < took[0] and took[2] < took[1] and lv.ware(item, {"hat": 2, "mail": 2, "shield": false, "arms": []})[3] and not lv.ware(item, {"hat": 1, "mail": 1, "shield": false, "arms": []})[3]
		bad += int(not ok)
		say.call(ok, "%s: %s" % [item, took])
	# a weapon made better: three times, paid for, and it hits that much harder; a fourth time isn't sold
	for k: String in lv.SHOPS:
		if not lv.smithy(k) or int(lv.view["stage"]) < lv.SHOPS[k]["from"] or int(lv.view["stage"]) > lv.SHOPS[k]["to"]:
			continue
		var arm: int = lv.kit["arms"][0] if lv.kit["arms"].size() > 0 and int(lv.kit["arms"][0]) != 26 else 2
		if not lv.kit["arms"].has(arm):
			lv.kit["arms"].append(arm)
		lv._dress(arm)
		w.place(Vector3(lv.SHOPS[k]["at"].x, town.floor_at(lv.SHOPS[k]["at"].x, lv.SHOPS[k]["at"].y) + 0.2, lv.SHOPS[k]["at"].y), 0.0)
		town.set_gold(40)
		lv.shop = k
		var hits: Array = []
		for n in 5:
			var f: Node3D = lv._make(lv._new_id(), "soldier", w.global_position + Vector3(0, 0, -2.0), false)
			f.hp = 5000.0
			lv.rage = 0.0
			lv._strike(1, f.id, arm, Vector3.FORWARD, false)
			hits.append(snappedf(5000.0 - f.hp, 0.1))
			lv.fighters.erase(f.id)
			f.queue_free()
			if n == 1:
				town.set_gold(1000)
			lv.improve()
		ok = hits[1] > hits[0] * 1.1 and hits[2] == hits[1] * 1.0 and hits[3] > hits[2] * 1.1 and hits[4] > hits[3] * 1.1 and lv.made(arm, lv.kit) == 3 and town.gold == 1000 - 55 - 90 and w.arms.visible
		ok = ok if hits[2] == hits[1] else (hits[2] > hits[1] * 1.1 and hits[3] > hits[2] * 1.1 and hits[4] == hits[3] and lv.made(arm, lv.kit) == 3 and town.gold == 1000 - 55 - 90)
		bad += int(not ok)
		say.call(ok, "made better at %s: hits %s, gold %d, %d times" % [k, hits, town.gold, lv.made(arm, lv.kit)])
		lv.shop = ""
		print("     made better: %s hits for %s" % [w.arms.LIST[arm]["id"], hits])
		break
	# easy, normal, hard: hunger, healing, blows and gold
	var felt := {}
	for how: String in ["easy", "normal", "hard"]:
		Net.cfg["difficulty"] = how
		lv.hunger = 90.0
		lv.view["stage"] = maxi(1, int(lv.view["stage"]))
		for n in 100:
			lv._hunger(0.5)
		var f: Node3D = lv._make(lv._new_id(), "soldier", w.global_position + Vector3(0, 0, -3.0), false)
		felt[how] = [lv.hunger, lv.worth(f), float(lv._hard()["hurt"]), float(lv._hard()["heal"])]
		lv.fighters.erase(f.id)
		f.queue_free()
	Net.cfg["difficulty"] = "normal"
	ok = felt["easy"][0] == 100.0 and felt["normal"][0] < 90.0 and felt["hard"][0] < felt["normal"][0] and felt["easy"][1] > felt["normal"][1] and felt["normal"][1] > felt["hard"][1]
	bad += int(not ok)
	say.call(ok, "easy, normal, hard: %s" % felt)
	var was := int(Profile.data["loyalty"])
	var full: float = lv.full
	Profile.data["loyalty"] = 24
	lv._loyal(1)
	ok = lv.full == 110.0
	bad += int(not ok)
	say.call(ok, "a new rank is worth %.0f health" % (lv.full - 100.0))
	Profile.data["loyalty"] = was
	print("%s %s %s: %d to find, up to %d m away: %s" % ["ok  " if bad == 0 else "BAD ", town.level_name, Settings.arg("stage", "1"), l.size(), int(most), kinds])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
