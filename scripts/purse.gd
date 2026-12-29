extends Node
## Your money goes with you from age to age (asked: "otherwise you're starting over with zero every time"). /root/Town/Level/Purse, on every computer, for its own player.
## At the feast the money changer counts what's in your purse and buys what you can't take along, for half of what it costs in the shops: weapons, armour, things to throw.
## The weapon you take home (extras.gd) isn't sold, nor is the one you brought or began with. All of it is there when the next age begins, and never less than that level's START_GOLD.
## Profile "bank" is what you'd have if you stopped now: written every half a minute, as a stage begins and as you leave.
const Arms := preload("res://scripts/arms.gd")
const Words := preload("res://scripts/data/words.gd")
const Coins := preload("res://scripts/data/coins.gd")
const Pages := preload("res://scripts/pages.gd")
const NOWHERE := ["teams", "ages"]            # no money comes in, none goes out
const MOST := 99999
const HALF := 0.5

var level: Node
var town: Node3D
var brought := -1                             # the weapon out of your house: it's yours, not for sale
var _t := 0.0
var _said := false
var _card: CanvasLayer
var _lines: Array = []
var _shown := ""


static func _saves() -> bool:
	return not Settings.has_arg("test") or Settings.has_arg("profile")


## What this player comes with
static func saved() -> int:
	if Settings.has_arg("test") and not Settings.arg("profile") in ["t_purse", "t_purse2", "t_ferr"]:          # (the Wi-Fi tests count their gold, and play again and again with the same profile)
		return 0
	return clampi(int(float(Profile.data.get("bank", 0.0))), 0, MOST) if _saves() else 0


## What somebody who comes with that much begins with
func begin_with(n: int) -> int:
	return int(level.START_GOLD) if level.NAME in NOWHERE else maxi(int(level.START_GOLD), clampi(n, 0, MOST))


## Nothing's known about my gold before the host has said it
func _known() -> bool:
	return level._ready_ and not level.NAME in NOWHERE and int(level.view["stage"]) > 0 and (level._host() or (level._let_in and town.together._welcomed))


func _price(item: String) -> int:
	return int(level.GOODS[item][1]) if level.GOODS.has(item) else int(level.PRICE.get(item, 0))


## What the money changer gives for everything you leave behind: [[what, how much], ...]
func sold() -> Array:
	var k: Dictionary = level.kit
	var out: Array = []
	var home: Array = level.extras.keeping()
	for a: Variant in k.get("arms", []):
		var i := int(a)
		if i < 0 or i >= Arms.LIST.size() or i == brought or (level.START_KIT["arms"] as Array).has(i) or (home.size() > 0 and str(home[2]) == str(Arms.LIST[i]["id"])):
			continue
		var n := _price(str(Arms.LIST[i]["id"]))
		for u in level.made(i, k):
			n += int(level.BETTER_COST[u])
		if n > 0:
			out.append([str(Arms.LIST[i]["name"]), ceili(n * HALF)])
	for g: String in ["hat", "mail", "shield"]:
		var have := int(k.get(g, 0)) - int(level.START_KIT.get(g, 0))
		var n := 0.0
		for j in have:
			n += _price(g) * (1.6 if j + int(level.START_KIT.get(g, 0)) > 0 else 1.0)
		if n > 0.0:
			out.append([str(level.GOODS[g][0]), ceili(n * HALF)])
	var things := 0
	for g: String in k.get("traps", {}):
		things += int(k["traps"][g]) * _price(g)
	if things > 0:
		out.append(["Things to throw", ceili(things * HALF)])
	return out


func total() -> int:
	var n: int = town.gold
	for q: Array in sold():
		n += int(q[1])
	return clampi(n, 0, MOST)


func keep() -> void:
	if not _known() or not _saves():
		return
	var n := total()
	if n != int(float(Profile.data["bank"])):
		Profile.data["bank"] = float(n)
		Profile.save()


func _exit_tree() -> void:
	if is_instance_valid(Profile) and is_instance_valid(town) and is_instance_valid(town.together):
		keep()
	if is_instance_valid(_card):
		_card.queue_free()


func _process(dt: float) -> void:
	_t += dt
	if _t > 30.0:
		_t = 0.0
		keep()
	if not _known():
		return
	if not _said and _t > 7.0 and not level.cut.playing:
		_said = true
		if Coins.OF.has(level.NAME) and town.gold > int(level.START_GOLD) and saved() > int(level.START_GOLD):
			level.screen.say("", "Your purse came with you.")
			level.screen.say("", Coins.OF[level.NAME])
	if level.view["party"] and level.screen._end.visible:
		var now := "%d %s" % [town.gold, sold()]
		if now != _shown:
			var first := _shown == ""
			_shown = now
			keep()
			_count(first)
	if is_instance_valid(_card):
		_card.visible = level.screen.visible and not level.cut.playing and not get_tree().paused


## The money changer's slip, on the left while everybody eats
func _count(first: bool) -> void:
	if is_instance_valid(_card):
		_card.queue_free()
	_card = CanvasLayer.new()
	_card.layer = 3
	add_child(_card)
	var p := Pages.panel()
	p.get_child(0).custom_minimum_size = Vector2(400, 0)
	_card.add_child(p)
	p.position = Vector2(24, 96)
	p.reset_size.call_deferred()
	var v := Pages._column(5)
	p.get_child(0).add_child(v)
	v.add_child(Pages.text("THE MONEY CHANGER", 16, Pages.GOLD, 400))
	var rows: Array = [[Words.of("In your purse"), town.gold]]
	for q: Array in sold():
		rows.append([Words.of("Sold: %s") % Words.of(str(q[0])), q[1]])
	_lines.clear()
	for q: Array in rows:
		_lines.append(_row(v, str(q[0]), int(q[1]), 18, Color.WHITE))
	var line := ColorRect.new()
	line.color = Color(1, 1, 1, 0.35)
	line.custom_minimum_size = Vector2(400, 2)
	v.add_child(line)
	_lines.append(line)
	_lines.append(_row(v, Words.of("Goes with you"), total(), 24, Pages.GOLD))
	var say := Pages.text("It's all in your purse when the next age begins.", 15, Color(1, 1, 1, 0.65), 400)
	v.add_child(say)
	_lines.append(say)
	if not first:
		return
	for i in _lines.size():                            # one after another, with a coin for each
		_lines[i].modulate.a = 0.0
		var t := create_tween()
		t.tween_interval(0.5 + 0.45 * i)
		t.tween_property(_lines[i], "modulate:a", 1.0, 0.15)
		if _lines[i] is HBoxContainer:
			t.parallel().tween_callback(func() -> void: Sfx.near("coin", -4.0))


func _row(v: Control, what: String, n: int, size: int, c: Color) -> HBoxContainer:
	var h := HBoxContainer.new()
	v.add_child(h)
	for q: Array in [[what, HORIZONTAL_ALIGNMENT_LEFT], [str(n), HORIZONTAL_ALIGNMENT_RIGHT]]:
		var l := Label.new()
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.text = q[0]
		l.horizontal_alignment = q[1]
		l.add_theme_font_size_override("font_size", size)
		l.add_theme_color_override("font_color", c)
		if q[1] == HORIZONTAL_ALIGNMENT_LEFT:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.clip_text = true
		h.add_child(l)
	return h
