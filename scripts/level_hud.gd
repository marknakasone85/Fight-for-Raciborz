extends CanvasLayer
## What a level puts on the screen: health, what you carry, what to do next and which way, who's talking, the shop,
## the gate, and the last page.

const Words := preload("res://scripts/data/words.gd")

var level: Node
var _goal := Label.new()
var _note := Label.new()
var _title := Label.new()
var _under := Label.new()
var _who := Label.new()
var _text := Label.new()
var _hint := Label.new()
var _bag := Label.new()
var _mark := Label.new()
var _shop := Label.new()
var _shop_back := ColorRect.new()
var _red := ColorRect.new()
var _health := ColorRect.new()
var _food := ColorRect.new()
var _food_name := Label.new()
var _rage := ColorRect.new()
var _rage_back := ColorRect.new()
var _rage_name := Label.new()
var _gate := ColorRect.new()
var _gate_back := ColorRect.new()
var _gate_name := Label.new()
var _end := PanelContainer.new()
var _end_text := Label.new()
var _say_t := 0.0
var _queue: Array = []
var _title_t := 0.0
var _tick := 0.0
var _marks := Control.new()
var _mark_k := 0.0
var _mark_red := false
var _gain := Label.new()
var _gain_k := 0.0
var _edges := {}
var _shown := 0.0                # how long the buttons have been on the screen


func _ready() -> void:
	layer = 2
	_red.color = Color(0.5, 0.0, 0.0, 0.0)
	_red.set_anchors_preset(Control.PRESET_FULL_RECT)
	_red.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_red)
	for e: String in ["left", "right", "front", "behind"]:          # where a blow came from (as Goat War Front shows it)
		var g := TextureRect.new()
		g.texture = _edge_tex(e)
		g.stretch_mode = TextureRect.STRETCH_SCALE
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.set_anchors_preset({"left": Control.PRESET_LEFT_WIDE, "right": Control.PRESET_RIGHT_WIDE, "front": Control.PRESET_TOP_WIDE, "behind": Control.PRESET_BOTTOM_WIDE}[e])
		if e in ["left", "right"]:
			g.custom_minimum_size.x = 170
			if e == "right":
				g.offset_left = -170
			else:
				g.offset_right = 170
		else:
			g.custom_minimum_size.y = 130
			if e == "behind":
				g.offset_top = -130
			else:
				g.offset_bottom = 130
		g.modulate.a = 0.0
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(g)
		_edges[e] = g
	_marks.set_anchors_preset(Control.PRESET_CENTER)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	add_child(_marks)
	_label(_gain, 24, Control.PRESET_CENTER, Vector2(30, -60), Vector2(200, 30))
	_gain.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_gain.add_theme_color_override("font_color", Color(1.0, 0.82, 0.32))
	_label(_goal, 25, Control.PRESET_CENTER_TOP, Vector2(-600, 26), Vector2(1200, 34))
	_label(_note, 19, Control.PRESET_CENTER_TOP, Vector2(-600, 62), Vector2(1200, 28))
	_note.modulate = Color(1, 0.86, 0.55)
	_label(_title, 62, Control.PRESET_CENTER, Vector2(-800, -210), Vector2(1600, 80))
	_label(_under, 25, Control.PRESET_CENTER, Vector2(-800, -128), Vector2(1600, 40))
	_label(_who, 18, Control.PRESET_CENTER_BOTTOM, Vector2(-600, -232), Vector2(1200, 26))
	_who.modulate = Color(1, 0.86, 0.55)
	_label(_text, 25, Control.PRESET_CENTER_BOTTOM, Vector2(-520, -206), Vector2(1040, 74))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(_hint, 22, Control.PRESET_CENTER, Vector2(-500, 60), Vector2(1000, 30))
	_label(_bag, 18, Control.PRESET_BOTTOM_LEFT, Vector2(38, -62), Vector2(1000, 26))
	_bag.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label(_mark, 19, Control.PRESET_TOP_LEFT, Vector2.ZERO, Vector2(300, 50))
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.55)
	_place(back, Control.PRESET_BOTTOM_LEFT, Vector2(36, -34), Vector2(304, 16))
	_health.color = Color(0.72, 0.10, 0.10)
	_place(_health, Control.PRESET_BOTTOM_LEFT, Vector2(38, -32), Vector2(300, 12))
	var back2 := ColorRect.new()
	back2.color = Color(0, 0, 0, 0.55)
	_place(back2, Control.PRESET_BOTTOM_LEFT, Vector2(36, -16), Vector2(304, 9))
	_food.color = Color(0.82, 0.62, 0.22)
	_place(_food, Control.PRESET_BOTTOM_LEFT, Vector2(38, -15), Vector2(300, 6))
	_label(_food_name, 14, Control.PRESET_BOTTOM_LEFT, Vector2(346, -22), Vector2(200, 20))
	_food_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_rage_back.color = Color(0, 0, 0, 0.55)
	_place(_rage_back, Control.PRESET_BOTTOM_LEFT, Vector2(36, -45), Vector2(304, 9))
	_rage.color = Color(0.95, 0.22, 0.05)
	_place(_rage, Control.PRESET_BOTTOM_LEFT, Vector2(38, -44), Vector2(300, 6))
	_label(_rage_name, 14, Control.PRESET_BOTTOM_LEFT, Vector2(346, -51), Vector2(300, 20))
	_rage_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_gate_back.color = Color(0, 0, 0, 0.55)
	_place(_gate_back, Control.PRESET_CENTER_TOP, Vector2(-162, 98), Vector2(324, 12))
	_gate.color = Color(0.72, 0.52, 0.26)
	_place(_gate, Control.PRESET_CENTER_TOP, Vector2(-160, 100), Vector2(320, 8))
	_label(_gate_name, 15, Control.PRESET_CENTER_TOP, Vector2(-160, 110), Vector2(320, 22))
	_gate_name.text = "The gate"
	_shop_back.color = Color(0.05, 0.04, 0.03, 0.82)
	_place(_shop_back, Control.PRESET_CENTER, Vector2(150, -190), Vector2(560, 380))
	_label(_shop, 21, Control.PRESET_CENTER, Vector2(178, -170), Vector2(510, 340))
	_shop.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_end.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.04, 0.03, 0.80)
	st.set_content_margin_all(30)
	_end.add_theme_stylebox_override("panel", st)
	_end.add_child(_end_text)
	_end_text.add_theme_font_size_override("font_size", 20)
	_end_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_place(_end, Control.PRESET_CENTER_RIGHT, Vector2(-600, -280), Vector2(560, 480))


func _place(c: Control, preset: int, at: Vector2, size_: Vector2) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = at.x
	c.offset_top = at.y
	c.offset_right = at.x + size_.x
	c.offset_bottom = at.y + size_.y
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


func _label(l: Label, size_: int, preset: int, at: Vector2, box: Vector2) -> void:
	l.add_theme_font_size_override("font_size", size_)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(l, preset, at, box)


func title(big: String, small: String) -> void:
	_title.text = Words.of(big)
	_under.text = Words.of(small)
	_title_t = 6.0


## One after another, long enough to read
func say(who: String, text: String) -> void:
	if _queue.size() > 0 and _queue[-1][1] == text:
		return
	_queue.append([who, text])
	if _queue.size() > 4:
		_queue.pop_front()


func flash(k: float, side := "") -> void:
	_red.color.a = maxf(_red.color.a, k * 0.25)
	if _edges.has(side):
		_edges[side].modulate.a = maxf(_edges[side].modulate.a, 0.45 + k * 0.55)


## You landed one: four little ticks round the middle (red when they go down), and the gold it's worth
func hit(kill: bool, gold := 0) -> void:
	_mark_k = 1.0
	_mark_red = kill
	_marks.queue_redraw()
	if kill and gold > 0:
		_gain.text = "+%d złoty" % gold
		_gain_k = 1.6


func _draw_marks() -> void:
	if _mark_k <= 0.0:
		return
	var c := Color(1.0, 0.25, 0.2, _mark_k) if _mark_red else Color(1, 1, 1, _mark_k)
	var r := 9.0 + (1.0 - _mark_k) * 6.0
	for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		_marks.draw_line(d.normalized() * r, d.normalized() * (r + 9.0), c, 2.5, true)


static func _edge_tex(e: String) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.75, 0.0, 0.0, 0.8), Color(0.75, 0.0, 0.0, 0.0)])
	t.gradient = g
	t.fill_from = {"left": Vector2(0, 0.5), "right": Vector2(1, 0.5), "front": Vector2(0.5, 0), "behind": Vector2(0.5, 1)}[e]
	t.fill_to = {"left": Vector2(1, 0.5), "right": Vector2(0, 0.5), "front": Vector2(0.5, 1), "behind": Vector2(0.5, 0)}[e]
	return t


func _process(dt: float) -> void:
	var v: Dictionary = level.view
	if _mark_k > 0.0:
		_mark_k = maxf(0.0, _mark_k - dt * 4.0)
		_marks.queue_redraw()
	_gain_k = maxf(0.0, _gain_k - dt)
	_gain.modulate.a = clampf(_gain_k, 0.0, 1.0)
	_gain.scale = Vector2.ONE * (1.0 + maxf(0.0, _gain_k - 1.3) * 1.5)
	for g: TextureRect in _edges.values():
		g.modulate.a = maxf(0.0, g.modulate.a - dt * 1.4)
	_red.color.a = maxf(0.0 if level.hp > 25.0 else 0.12, _red.color.a - dt * 0.8)
	_goal.text = Words.of(v["goal"])
	_note.text = Words.of(v["note"])
	_title_t -= dt
	for l: Label in [_title, _under]:
		l.modulate.a = clampf(_title_t, 0.0, 1.0) if not level.down else 1.0
	_say_t -= dt
	if _say_t <= 0.0:
		if _queue.size() > 0:
			var q: Array = _queue.pop_front()
			_who.text = Words.of(q[0])
			_text.text = Words.of(q[1])
			_say_t = 2.2 + str(q[1]).length() * 0.045
		else:
			_who.text = ""
			_text.text = ""
	_health.size.x = 300.0 * clampf(level.hp / 100.0, 0.0, 1.0)
	_food.size.x = 300.0 * clampf(level.hunger / 100.0, 0.0, 1.0)
	_rage.size.x = 300.0 * clampf(level.rage / 100.0, 0.0, 1.0)
	_rage_back.visible = level.rage > 0.5
	_rage.visible = _rage_back.visible
	_rage_name.text = "" if level.rage < 0.5 else Words.of("RAGE: you hit %d%% harder" % roundi(level.rage * 0.5))
	_rage_name.modulate = Color(1.0, 0.45, 0.3)
	_food.color = Color(0.82, 0.62, 0.22) if level.hunger > 25.0 else Color(0.95, 0.35, 0.15).lerp(Color(0.82, 0.62, 0.22), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006))
	_food_name.text = Words.of("hungry" if level.hunger < 25.0 and level.hunger > 0.0 else ("starving: you can't run" if level.hunger <= 0.0 else ""))
	_health.color = Color(0.80, 0.56, 0.12) if level.courage > 0.0 else Color(0.72, 0.10, 0.10)
	var g: float = v["gate"]
	for c: Control in [_gate, _gate_back, _gate_name]:
		c.visible = g >= 0.0
	_gate.size.x = 320.0 * clampf(g, 0.0, 1.0)
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.2
		_words()
		if randf() < 0.25:
			level.cheer()
	_shown += dt
	if _shown > 50.0 and _shown < 900.0:          # by now you know the buttons; H brings them back
		_shown = 1000.0
		level.town.hud._help.visible = false
	_pointer(v["mark"])


func v_goal() -> String:
	return level.view["goal"]


func _words() -> void:
	var k: Dictionary = level.kit
	var s := PackedStringArray()
	var named := func(id: String) -> String: return Words.of(level.GOODS[id][0]).to_lower() if level.GOODS.has(id) else Words.of(id)
	for q: String in ["mail", "hat", "shield"]:
		if k[q]:
			s.append(named.call(q) + (Words.of("  (right button)") if q == "shield" else ""))
	var food := PackedStringArray()
	for f: String in k["food"]:
		if int(k["food"][f]) > 0:
			food.append("%s %d" % [named.call(f), int(k["food"][f])])
	if food.size() > 0:
		s.append(", ".join(food) + Words.of("  (R to eat)"))
	if k["arms"].has(1):
		s.append(Words.of("%d bolts" % level.bolts))
	var traps := PackedStringArray()
	for t: String in level.TRAPS:
		if int(k.get("traps", {}).get(t, 0)) > 0:
			traps.append("%s%s %d" % ["» " if t == level.trap_pick else "", named.call(t), int(k["traps"][t])])
	if traps.size() > 0:
		s.append(", ".join(traps) + Words.of("  (G to use, T for another)"))
	_bag.text = "   ·   ".join(s)
	var o: Array = level.offer()
	_hint.text = Words.of(o[1]) if o.size() > 0 and level.shop == "" else ""
	_shop.visible = level.shop != ""
	_shop_back.visible = _shop.visible
	if _shop.visible:
		var shop: Dictionary = level.SHOPS[level.shop]
		var t: String = Words.of(shop["name"]) + "\n" + Words.of("You have %d gold złoty" % level.town.gold) + "\n"
		for i in shop["goods"].size():
			var id: String = shop["goods"][i]
			var item: Array = level.GOODS[id]
			var mine: bool = (id in ["hat", "shield", "mail"] and k[id]) or k["arms"].has(level._index(id))
			t += "\n%d   %s,  %s" % [i + 1, Words.of(item[0]), Words.of("yours" if mine else "%d gold" % item[1])]
			t += "\n       %s" % Words.of(item[2])
		_shop.text = t + "\n\n" + Words.of("Press the number to buy   ·   F to go")
		_shop_back.offset_bottom = _shop_back.offset_top + 130 + shop["goods"].size() * 60
	if not level.view["end"].is_empty() and not _end.visible and _title_t < 0.0:
		var e: Dictionary = level.view["end"]
		_end.visible = true
		_end_text.text = level.end_words(e) if level.end_words(e) != "" else (Words.of("%d people of Racibórz got to the castle alive.\n%d Mongols and drowned didn't.\nIt took you %s.\n\nYour %d gold złoty are in the castle well. They'll still be there in 1648.\n\n" % [e["saved"], e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0), level.town.gold])
			+ Words.of("WHAT'S TRUE\nIn January 1241 a Mongol army came to Racibórz, and the castle didn't fall. In April they beat the Polish knights at Legnica, and the next year they went home. The story of the single arrow, the hunter with Lasota, and the stone head that looks at the well is an old legend of this town.\n\n")
			+ Words.of("Stay and eat as long as you like. Esc to leave."))


## The way to go; or, when there's fighting to do, the way to the nearest of them if they aren't close
func _pointer(at: Variant) -> void:
	var foe := false
	if at == null and (str(v_goal()).begins_with("Defend") or str(v_goal()).begins_with("Hold")):
		var far := 1e9
		for id: int in level.fighters:
			var f: Node3D = level.fighters[id]
			if is_instance_valid(f) and not f.down and f.d["side"] == 1:
				var d: float = f.global_position.distance_to(level.town.walker.global_position)
				if d < far:
					far = d
					at = [f.global_position.x, f.global_position.z]
					foe = true
		if far < 14.0:
			at = null
	_mark.modulate = Color(1.0, 0.45, 0.35) if foe else Color.WHITE
	_mark.visible = at != null and not level.down
	if not _mark.visible:
		return
	var t: Node3D = level.town
	var p := Vector3(at[0], t.floor_at(at[0], at[1]) + 2.6, at[1])
	var cam: Camera3D = t.walker.cam
	var size_ := get_viewport().get_visible_rect().size
	var q := cam.unproject_position(p)
	if cam.is_position_behind(p):
		q = Vector2(size_.x - q.x, size_.y)
	q.x = clampf(q.x, 90.0, size_.x - 90.0)
	q.y = clampf(q.y, 140.0, size_.y - 220.0)
	_mark.position = q - Vector2(150, 40)
	_mark.text = "%d m\n▼" % int(cam.global_position.distance_to(p))
