extends Node
## One half of tests/wifistory.sh: hosts 1794, watches a friend use one of the story's spots, wins the last stage, and takes them on to Haiti.
## (It lives under the root, so it's still there when the next phase loads.)

var town: Node3D
var bad := 0


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s host story: %s" % ["ok  " if ok else "BAD ", what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	await get_tree().process_frame
	reparent(get_tree().root)
	var lv: Node = town.level
	var t: Node = town.together
	say(await until(func() -> bool: return t.people.size() == 1, 40), "a friend arrived")
	say(await until(func() -> bool: return lv._kits.size() == 2, 20), "their level is ready")
	lv._begin(2)
	await get_tree().create_timer(1.0).timeout
	say(await until(func() -> bool: return lv._left.size() == 1, 30), "they heated a blade at the forge, one spot of two done")
	lv._begin(4)                              # over the river, the guns taken and turned round
	await get_tree().create_timer(1.5).timeout
	for id: int in lv.fighters.keys():
		if lv.battery._theirs(lv.fighters[id]):          # (the men round the guns)
			lv.drop(id)
	lv._i = 3
	lv._next_step()
	say(lv.view["guns"].size() == 2 and lv.battery.gun(0) != null, "the two guns on the bank are ours")
	say(await until(func() -> bool: return lv.battery.fired >= 1, 40), "my friend fired one of them")
	say(await until(func() -> bool: return lv.battery.fired >= 2, 20), "and then grapeshot")
	await get_tree().create_timer(3.0).timeout
	lv._begin(3)
	await get_tree().create_timer(1.5).timeout
	lv._party()
	say(lv.view["party"] and lv.offer().size() > 0 and lv.offer()[0] == "next", "at the end F would take us on (%s)" % str(lv.offer()))
	await get_tree().create_timer(3.0).timeout
	Settings.args.erase("test")               # (the next phase would start this test again)
	lv.interact()
	say(await until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get("year") == 1803 and get_tree().current_scene.get("level") != null, 25), "we're in Haiti, 1803")
	town = get_tree().current_scene
	var saw: Array[String] = []                # (how it went, for when it goes wrong)
	var t0 := Time.get_ticks_msec()
	var came := await until(func() -> bool:
		var now := "%d here, %d seen, %d kits" % [town.together._here.size(), town.together.people.size(), town.level._kits.size()]
		if saw.is_empty() or not saw[-1].ends_with(now):
			saw.append("%.1f s: %s" % [(Time.get_ticks_msec() - t0) / 1000.0, now])
		return town.together.people.size() == 1 and town.level._kits.size() == 2, 25)
	say(came, "and my friend came too")
	if not came:
		print("     ", saw)
	await until(func() -> bool: return town.together._here.is_empty(), 40)          # (until the friend has seen everything and gone: three seconds weren't always enough on a bad line)
	print("RESULT host story: %d BAD" % bad)
	get_tree().quit()
