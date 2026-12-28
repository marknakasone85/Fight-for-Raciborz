extends Node
## Your money goes with you (tests/purse.sh): --test=purse --profile=t_purse --part=1|2|3|shot
var town: Node3D
var bad := 0
func say(ok: bool, what: String) -> void:
	print("ok   " if ok else "BAD  ", what)
	bad += int(not ok)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	var lv: Node = town.level
	var part := Settings.arg("part")
	await wait(3.0)
	lv.god = true
	match part:
		"1", "shot":
			if part == "1":
				say(town.gold == int(lv.START_GOLD), "somebody new begins with %d" % town.gold)
			town.set_gold(214)
			var own: Array = (lv.kit["arms"] as Array).duplicate()
			for id: String in ["musket", "pistol"]:
				lv.kit["arms"].append(lv._index(id))
			lv.kit["up"] = {lv._index("musket"): 1}
			lv.kit["hat"] = 1
			lv.kit["traps"] = {lv.TRAPS.keys().filter(func(q: String) -> bool: return lv.GOODS.has(q))[0] if typeof(lv.TRAPS) == TYPE_DICTIONARY else (lv.TRAPS as Array).filter(func(q: String) -> bool: return lv.GOODS.has(q))[0]: 2}
			lv._dress(lv._index("pistol"))
			await wait(0.3)
			var all: int = lv.purse.total()
			say(all > 214 and lv.purse.sold().size() == 4, "leaving now I'd get %d: %s" % [all, lv.purse.sold()])
			say(not lv.purse.sold().any(func(q: Array) -> bool: return own.any(func(i: Variant) -> bool: return q[0] == lv.Arms.LIST[int(i)]["name"])), "what I began with isn't sold")
			lv._party()
			for i in 60:
				await wait(0.5)
				if lv.view["party"] and lv.screen._end.visible:
					break
			await wait(4.5)
			var gone: Array = lv.purse.sold().map(func(q: Array) -> String: return q[0])
			say(not str(lv.extras.keeping()[0]) in gone and gone.size() == 3, "the weapon that goes home isn't sold (%s; sold: %s)" % [lv.extras.keeping()[0], gone])
			say(is_instance_valid(lv.purse._card), "the money changer's slip is there")
			say(int(Profile.data["bank"]) == lv.purse.total() and lv.purse.total() > 214, "%d goes with me" % lv.purse.total())
			print("CARRY %d" % lv.purse.total())
			if part == "shot":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("res://shots/purse_%s.jpg" % town.level_name, 0.92)
		"2":
			say(town.gold == int(Settings.arg("want")), "in the next age I have %d (want %s)" % [town.gold, Settings.arg("want")])
			town.set_gold(town.gold + 11)
			lv._begin(2)
			await wait(1.0)
			say(int(Profile.data["bank"]) >= int(Settings.arg("want")) + 11, "written down as the next part begins: %d" % int(Profile.data["bank"]))
			town.set_gold(5)
			lv.kit["arms"] = []
			lv.kit["traps"] = {}
			lv.purse.keep()
			print("CARRY 5")
		"3":
			say(town.gold == int(lv.START_GOLD), "with nothing left you still begin with %d" % town.gold)
	print("RESULT: %d BAD" % bad)
	get_tree().quit()
