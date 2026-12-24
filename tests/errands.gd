extends Node
## The weapon you bring, the side jobs and the hidden casket, in one level:  tests/game.pl 90 --headless --path . -- --test=errands --level=1648 --stage=1 --profile=t_home --bring
## (tests/home.sh writes that profile). In a window with --hud: shots/errand_*.jpg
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
		await get_tree().create_timer(0.05).timeout
	return false


func snap(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://shots/errand_%s.jpg" % n), 0.88)


func stand(at: Vector2, off := 1.0) -> void:
	var w: CharacterBody3D = town.walker
	var p := Vector3(at.x + off, 0, at.y)
	w.place(Vector3(p.x, town.floor_at(p.x, p.z) + 0.15, p.z), atan2(off, 0.0001))
	await get_tree().create_timer(0.35).timeout


func _ready() -> void:
	await get_tree().create_timer(3.5 if DisplayServer.get_name() == "headless" else 8.0).timeout
	var lv: Node = town.level
	var e: Node3D = lv.extras
	lv.god = true
	var want: Array = e.bring(town.year, lv.NAME, lv.STORY)
	if want.is_empty():
		say(not lv.kit.has("kept"), "nothing to bring here, and nothing brought")
	else:
		var i: int = e.index(want[0])
		say(lv.kit["arms"].any(func(a: Variant) -> bool: return int(a) == i) and lv.made(i, lv.kit) >= 1, "I brought my %s, as good as I'd made it (%d)" % [want[0], lv.made(i, lv.kit)])
		say(int(preload("res://scripts/arms.gd").LIST[i]["year"]) <= maxi(town.year, 1) or town.year == 0, "and it belongs in %d" % town.year)
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	for k: String in e.JOBS:
		await stand(Vector2(lv._home().x, lv._home().z), 0.0)
		e._done = false
		e._new_job(1, k)
		var j: Dictionary = lv.view.get("job", {})
		if j.is_empty():
			say(false, "%s: no place for it" % k)
			continue
		var at := Vector2(j["at"][0], j["at"][1])
		say(e._thing != null and lv.screen.targets().any(func(m: Array) -> bool: return m[2] == e.BLUE), "%s: it's there, %d m off, and the blue diamond shows where" % [k, at.distance_to(Vector2(lv._home().x, lv._home().z))])
		await stand(at, 1.4)
		await snap(k)
		var o: Array = lv.offer()
		var gold: int = town.gold
		lv.interact()
		say(o.size() == 2 and o[0] == "job", "   F: %s" % [o])
		if k != "letter":
			await stand(at + Vector2(3.0, 0.0), 0.0)
			await get_tree().create_timer(1.0).timeout
			var d: float = e._thing.global_position.distance_to(town.walker.global_position) if e._thing else 99.0
			say(int(e._job.get("step", 0)) == 2 and d < 2.6, "   it comes along (%.1f m behind me)" % d)
			await stand(Vector2(j["to"][0], j["to"][1]), 1.0)
		say(await until(func() -> bool: return town.gold > gold and (lv.view["job"] as Dictionary).is_empty() and e._thing == null, 4.0), "   paid %d, and it's over" % (town.gold - gold))
	e._new_job(1)
	say((lv.view["job"] as Dictionary).is_empty(), "one job in a stage is enough")
	var rel: Array = lv.view["search"].filter(func(q: Array) -> bool: return q[1] == "relic")
	var has: bool = e.Relics.OF.has(lv.NAME)
	say(rel.size() == int(has), "%d casket hidden" % rel.size())
	if rel.size() == 1:
		(Profile.data["relics"] as Dictionary).erase(lv.NAME)
		await stand(Vector2(rel[0][2], rel[0][3]), 1.5)
		await snap("casket")
		var o: Array = lv.offer()
		lv.interact()
		say(o.size() == 2 and str(o[0]).begins_with("search:"), "   F: %s" % [o])
		say(await until(func() -> bool: return Profile.data["relics"].has(lv.NAME), 5.0), "   it's mine now")
		await snap("card")
		lv._hide_things()
		say(not lv.view["search"].any(func(q: Array) -> bool: return q[1] == "relic"), "   and it isn't hidden a second time")
	Profile.data["kept"] = {}
	lv._show({"party": true})
	await get_tree().create_timer(0.6).timeout
	var q: Array = e.keeping()
	var fists: bool = str(preload("res://scripts/arms.gd").LIST[town.walker.arms.now]["id"]) == "fists"
	say((Profile.data["kept"].has(lv.NAME) and Profile.data["kept"][lv.NAME]["id"] == q[2]) if not q.is_empty() else fists or (lv.kit["arms"] as Array).is_empty(), "at the feast I keep what's in my hand: %s" % [Profile.data["kept"].get(lv.NAME, "nothing")])
	if town.walker.arms.owned.size() > 1 and not q.is_empty():
		lv.number(1)
		await get_tree().create_timer(0.5).timeout
		say(Profile.data["kept"][lv.NAME]["id"] == preload("res://scripts/arms.gd").LIST[town.walker.arms.owned[0]]["id"], "   1: another one instead (%s)" % Profile.data["kept"][lv.NAME]["id"])
	await snap("keep")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
