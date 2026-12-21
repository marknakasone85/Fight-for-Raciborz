extends Node
## For tests/kit.sh: everything you can buy, carry, eat, set or ride in 1241, tried one after another.

const Arms := preload("res://scripts/arms.gd")
var town: Node3D
var lv: Node
var w: CharacterBody3D
var bad := 0


## With --film: a picture of this moment, into shots/kit_<name>.jpg
func snap(name: String) -> void:
	if Settings.has_arg("film"):
		await get_tree().create_timer(0.25).timeout
		get_viewport().get_texture().get_image().save_jpg("%s/kit_%s.jpg" % [Settings.arg("film"), name], 0.88)


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


## A raider standing still in front of me, who won't hit back
func dummy(kind := "raider", far := 2.0) -> Node3D:
	var at := w.global_position - w.global_basis.z * far
	var f: Node3D = lv._make(lv._new_id(), kind, Vector3(at.x, town.floor_at(at.x, at.z), at.z), false)
	f.hunt = false
	f.post = f.global_position
	f.d = f.d.duplicate()
	f.d["dmg"] = 0
	f.d["how"] = "" if kind != "rider" else f.d["how"]
	return f


func aim(f: Node3D) -> void:
	var to: Vector3 = f.heart() - w.cam.global_position
	w.rotation.y = atan2(-to.x, -to.z)
	w.cam.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())


func _ready() -> void:
	lv = town.level
	w = town.walker
	await get_tree().create_timer(0.5).timeout
	for id: int in lv.fighters.keys():               # an empty market to try things in
		if lv.fighters[id].kind in ["guard", "captain", "man", "woman"]:
			lv.fighters[id].queue_free()
			lv.fighters.erase(id)
	# ---- the goods belong to 1241, and cost what ERAS.md says
	var eras := {"spear": 15, "bow": 25, "mace": 35, "sword": 40, "hat": 25, "shield": 30, "mail": 80}
	for k: String in eras:
		say(int(lv.GOODS[k][1]) == eras[k], "%s costs %d, as in ERAS.md" % [lv.GOODS[k][0], eras[k]])
	for k: String in lv.SHOPS:
		for item: String in lv.SHOPS[k]["goods"]:
			var i: int = lv._index(item)
			if i >= 0:
				say(int(Arms.LIST[i]["year"]) <= 1241, "%s sells the %s, which belongs to %d" % [lv.SHOPS[k]["name"], Arms.LIST[i]["name"], Arms.LIST[i]["year"]])
	say(w.arms.owned == [8], "I start with only the axe")
	w.arms.change(1)
	say(w.arms.now == 8, "and the wheel doesn't give me a Grot from 2027")
	# ---- every weapon of 1241 really hurts
	w.place(Vector3(-4, town.height(-4, 30), 30), 0.0)
	await get_tree().create_timer(0.3).timeout
	for arm: int in [8, 0, 9, 10, 11, 1]:
		lv.kit["arms"] = [arm]
		lv._dress(arm)
		lv.bolts = 3
		var far := 1.6 if Arms.LIST[arm]["kind"] != "bolt" else 12.0
		var f := dummy("raider", far)
		f.hp = 1000.0
		await get_tree().create_timer(0.6).timeout
		aim(f)
		w.arms.busy = 0.0
		w.arms.use()
		await until(func() -> bool: return f.hp < 1000.0, 3.0)
		say(f.hp < 1000.0, "the %s takes %d off a raider" % [Arms.LIST[arm]["name"], int(1000.0 - f.hp)])
		f.queue_free()
		lv.fighters.erase(f.id)
	# ---- iron: a sword hardly dents a man in armour; a mace and a crossbow go through
	var got := {}
	for arm: int in [0, 10, 1]:
		var f := dummy("heavy", 12.0 if arm == 1 else 1.6)
		f.hp = 1000.0
		lv._strike(1, f.id, arm, Vector3.FORWARD, false)
		got[arm] = 1000.0 - f.hp
		f.queue_free()
		lv.fighters.erase(f.id)
	say(got[10] > got[0] * 1.5 and got[1] > got[0] * 1.5, "against iron: sword %d, mace %d, crossbow %d" % [got[0], got[10], got[1]])
	# ---- armour and a shield
	lv.god = false
	var harm := func(setup: Dictionary, block: bool) -> float:
		lv.kit.merge(setup, true)
		lv.bot_block = block
		lv.blocking = block
		lv.hp = 100.0
		lv.hurt_me(20.0, w.global_position - w.global_basis.z * 2.0, "cut")
		lv.bot_block = false
		return 100.0 - lv.hp
	var bare: float = harm.call({"hat": false, "mail": false, "shield": false}, false)
	var hat: float = harm.call({"hat": true}, false)
	var mail: float = harm.call({"hat": false, "mail": true}, false)
	var shield: float = harm.call({"mail": false, "shield": true}, true)
	say(bare > hat and hat > mail and mail > shield, "a blow of 20: bare %.0f, kettle hat %.0f, mail %.1f, behind the shield %.1f" % [bare, hat, mail, shield])
	lv.hp = 100.0
	# ---- food: hunger drains, every food does something, and starving hurts
	lv.hunger = 50.0
	var before: float = lv.hunger
	await get_tree().create_timer(2.0).timeout
	say(lv.hunger < before, "hunger goes down as time passes (%.2f in 2 s)" % (before - lv.hunger))
	for f: String in lv.FOOD:
		lv.kit["food"] = {f: 1}
		lv.hunger = 40.0
		lv.hp = 30.0
		lv.eat()
		say(int(lv.kit["food"][f]) == 0 and (lv.hunger > 40.0 or lv.hp > 30.0), "%s: food %.0f, health %.0f" % [lv.GOODS[f][0], lv.hunger, lv.hp])
	lv.kit["food"] = {}
	lv.hunger = 0.0
	lv.hp = 60.0
	await get_tree().create_timer(2.0).timeout
	say(lv.hp < 60.0 and lv.weary(), "starving: health drains (%.1f) and you can't run" % lv.hp)
	lv.hunger = 90.0
	lv.hp = 100.0
	# ---- traps
	for k: String in lv.TRAPS:
		lv.kit["traps"] = {k: 1}
		lv.trap_pick = k
		var at := w.global_position
		var f: Node3D = null
		if k == "fence":
			lv.set_trap()
			w.cam.rotation.x = -0.35
			await snap("fence")
			say(lv._traps.size() > 0 and not lv.paths.open(lv._traps.values()[-1]["at"]), "the stake fence stands, and nobody can walk through it")
			continue
		f = dummy("raider", 2.4 if k == "garlic" else 9.0)
		f.hp = 200.0
		if k == "pitch":
			aim(f)
			w.cam.rotation.x -= 0.15
		lv.set_trap()
		f.global_position = lv._traps.values()[-1]["at"]          # (wherever it fell, he's standing in it)
		await until(func() -> bool: return f.hp < 200.0, 4.0)
		if k == "pitch":
			await get_tree().create_timer(0.8).timeout
		w.cam.rotation.x = -0.3
		await snap(k)
		say(f.hp < 200.0, "%s hurts a raider who stands in it (%d)%s" % [lv.GOODS[k][0], int(200.0 - f.hp), ", and slows him" if f.slow > 0.0 else ""])
		f.queue_free()
		lv.fighters.erase(f.id)
	lv._clear_traps()
	# ---- a horse: up, gallop, a raider ridden down, and off again
	var h: Node3D = null
	for f: Node3D in lv.fighters.values():
		if f.kind == "horse":
			h = f
	say(h != null, "a horse waits in the market")
	if h:
		w.place(h.global_position + Vector3(1.2, 0.3, 0), 0.0)
		await get_tree().create_timer(0.3).timeout
		lv.interact()
		say(await until(func() -> bool: return w.ride == "horse", 3.0), "F puts me on the horse")
		var start := w.global_position
		w.rotation.y = atan2(-(0.0 - start.x), -(80.0 - start.z))
		w.auto = Vector2(0, 1)
		await get_tree().create_timer(1.6).timeout
		await snap("horse")
		await get_tree().create_timer(1.4).timeout
		say(w.global_position.distance_to(start) > 14.0, "the horse covers %.0f m in 3 s" % w.global_position.distance_to(start))
		var f := dummy("raider", 6.0)
		f.hp = 30.0
		await until(func() -> bool: return f.down or not is_instance_valid(f), 3.0)
		say(not is_instance_valid(f) or f.down, "and rides a raider down")
		w.auto = Vector2.INF
		await get_tree().create_timer(1.0).timeout
		lv.interact()
		await get_tree().create_timer(0.3).timeout
		var left := false
		for g: Node3D in lv.fighters.values():
			left = left or (g.kind == "horse" and g.global_position.distance_to(w.global_position) < 5.0)
		say(w.ride == "" and left, "F gets me down, and the horse stays")
	# ---- the wagon, in stage 2, with people climbing in
	lv._begin(2)
	await get_tree().create_timer(1.0).timeout
	var c: Node3D = null
	for f: Node3D in lv.fighters.values():
		if f.kind == "cart":
			c = f
	say(c != null, "a wagon waits at the start of the bridge stage")
	if c:
		w.place(c.global_position + Vector3(1.5, 0.3, 0), 0.0)
		await get_tree().create_timer(0.3).timeout
		lv.interact()
		say(await until(func() -> bool: return w.ride == "cart", 3.0), "F puts me on the wagon")
		var folk: Array = lv.fighters.values().filter(func(f: Node3D) -> bool: return f.d["how"] == "" and not f.kind in ["horse", "cart"])
		for i in mini(3, folk.size()):
			folk[i].global_position = w.global_position + w.global_basis * Vector3(0, 0, 2.6)
		await get_tree().create_timer(0.5).timeout
		var aboard: int = lv.fighters.values().filter(func(f: Node3D) -> bool: return f.has_meta("aboard")).size()
		say(aboard >= 2, "%d people climbed in the back" % aboard)
		var start := w.global_position
		w.auto = Vector2(0, 1)
		await get_tree().create_timer(1.5).timeout
		w.cam.rotation.y = 2.6
		w.cam.rotation.x = -0.25
		await snap("wagon")
		w.cam.rotation = Vector3.ZERO
		await get_tree().create_timer(1.5).timeout
		w.auto = Vector2.INF
		var with_me: int = lv.fighters.values().filter(func(f: Node3D) -> bool: return f.has_meta("aboard") and f.global_position.distance_to(w.global_position) < 5.0).size()
		say(w.global_position.distance_to(start) > 6.0 and with_me == aboard, "the wagon went %.0f m and took them with it" % w.global_position.distance_to(start))
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
