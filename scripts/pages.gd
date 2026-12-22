extends RefCounted
## The pages of the menus, the same on the first screen and in the game (Esc): your mission, how to play, settings.

const Words := preload("res://scripts/data/words.gd")
const Keys := preload("res://scripts/keys.gd")
const Briefs := preload("res://scripts/data/briefs.gd")
const GOLD := Color(1.0, 0.82, 0.36)
const WIDE := 1040.0


## The dark sheet a page lies on (its first child takes the page)
static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.05, 0.045, 0.04, 0.88)
	b.border_color = Color(1.0, 0.80, 0.22, 0.7)
	b.border_width_top = 3
	b.set_corner_radius_all(6)
	b.set_content_margin_all(28)
	p.add_theme_stylebox_override("panel", b)
	var m := MarginContainer.new()
	m.custom_minimum_size = Vector2(WIDE, 660)
	p.add_child(m)
	return p


static func text(s: String, size: int, col := Color.WHITE, wide := WIDE) -> Label:
	var l := Label.new()
	l.text = Words.of(s)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(wide, 0)
	return l


static func _column(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


# ------------------------------------------------------------------ your mission
static func mission(town: Node3D) -> Control:
	var v := _column(9)
	var lv: Node = town.level
	if lv == null:
		v.add_child(text("A walk round the town", 34))
		v.add_child(text("There's no mission here: look round. The churches and the shops on the west side of the Rynek are open, you can drive the parked cars, and there are straw men on the Rynek to practise on. Every one you knock down pays gold.", 20))
		v.add_child(text("The keys 1 to 9 take you to the best-known places. For a mission, go back to the first screen and choose one.", 20))
		return v
	var b: Array = Briefs.of(lv.NAME)
	var s: int = lv.view["stage"]
	if not b.is_empty():
		v.add_child(text(b[0], 34))
		v.add_child(text(b[1], 18, GOLD))
		v.add_child(text(b[2], 18, Color(1, 1, 1, 0.85)))
	v.add_child(_gap(4))
	v.add_child(text("WHAT TO DO NOW", 16, GOLD))
	v.add_child(text(str(lv.view["goal"]) if str(lv.view["goal"]) != "" else "Wait and listen: somebody's talking.", 25))
	if str(lv.view["note"]) != "":
		v.add_child(text(str(lv.view["note"]), 18, Color(1, 0.86, 0.55)))
	v.add_child(text("The gold diamond on the screen and on the small map shows where. The number under it is how many metres it is.", 16, Color(1, 1, 1, 0.65)))
	v.add_child(_gap(4))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	v.add_child(row)
	var l := _column(5)
	row.add_child(l)
	l.add_child(text("THE WHOLE MISSION", 16, GOLD, 380))
	for i in range(1, lv.STAGES.size()):
		var line := "%d.  %s" % [i, Words.of(lv.STAGES[i])]
		l.add_child(text(line + ("   (%s)" % Words.of("done") if i < s else ("   (%s)" % Words.of("you're here") if i == s else "")), 19, Color(1, 1, 1, 0.5) if i < s else (Color.WHITE if i == s else Color(1, 1, 1, 0.75)), 380))
	var r := _column(5)
	row.add_child(r)
	r.add_child(text("WHAT PEOPLE SAID", 16, GOLD, 600))
	var said: Array = lv.screen.log_ if lv.screen else []
	for q: Array in said.slice(maxi(0, said.size() - 4)):
		var n := RichTextLabel.new()
		n.bbcode_enabled = false
		n.fit_content = true
		n.scroll_active = false
		n.custom_minimum_size = Vector2(600, 0)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.add_theme_font_size_override("normal_font_size", 16)
		if str(q[0]) != "":
			n.push_color(Color(1, 0.86, 0.55))
			n.add_text(Words.of(q[0]) + ":  ")
			n.pop()
		n.add_text(Words.of(q[1]))
		r.add_child(n)
	return v


static func _gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


# ------------------------------------------------------------------ how to play
static func how() -> Control:
	var v := _column(10)
	v.add_child(text("How to play", 34))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	v.add_child(row)
	var W := (WIDE - 40.0) * 0.5
	var l := _column(6)
	var r := _column(6)
	row.add_child(l)
	row.add_child(r)
	_part(l, "WALKING", W)
	_key(l, ["W", "A", "S", "D"], "walk (or the arrows)", W)
	_key(l, ["Shift"], "run", W)
	_key(l, ["Space"], "jump", W)
	_part(l, "FIGHTING", W)
	_key(l, ["left"], "hit or shoot. Aim with the dot in the middle", W)
	_key(l, ["right"], "keep them off: blows hurt you much less", W)
	_key(l, ["wheel", "Q", "E"], "the next weapon", W)
	_key(l, ["1–9"], "the weapon with that number at the bottom of the screen", W)
	_key(l, ["G"], "set a trap or throw a grenade", W)
	_key(l, ["T"], "another kind of trap", W)
	_part(l, "LOOKING AFTER YOURSELF", W)
	_key(l, ["R"], "eat: it heals you and you're not hungry any more", W)
	_key(l, ["F"], "talk, buy, open, help somebody, ride a horse", W)
	_key(l, ["1–9"], "in a shop: buy the thing with that number", W)
	_part(l, "THE SCREEN", W)
	_key(l, ["Tab"], "your mission, and what people said", W)
	_key(l, ["M"], "a bigger map", W)
	_key(l, ["H"], "hide the keys, or show them again", W)
	_key(l, ["Esc"], "the menu. On your own, the game stops", W)
	_part(r, "WHERE TO GO", W)
	_dot(r, "diamond", GOLD, "Your mission is written at the top of the screen. The gold diamond and the pillar of light show where, and how many metres it is.", W)
	_part(r, "THE SMALL MAP", W)
	_dot(r, "arrow", Color.WHITE, "you. The way you're looking is up", W)
	_dot(r, "diamond", GOLD, "where to go", W)
	_dot(r, "dot", Color(1.0, 0.16, 0.12), "an enemy", W)
	_dot(r, "ring", Color(1.0, 0.35, 0.2), "an enemy who hasn't seen you, and which way he's looking", W)
	_dot(r, "dot", Color(0.35, 0.65, 1.0), "somebody on your side", W)
	_dot(r, "dot", Color(1.0, 0.95, 0.25), "a friend who's playing with you", W)
	_dot(r, "dot", Color(1.0, 0.80, 0.25), "a shop", W)
	_part(r, "GOOD TO KNOW", W)
	r.add_child(text("Every enemy you stop pays gold złoty. Spend it in the shops: weapons, armour, food and traps.", 17, Color.WHITE, W))
	r.add_child(text("Down isn't out: somebody pulls you up again. If everybody's down too often, only this stage starts again.", 17, Color.WHITE, W))
	r.add_child(text("The more you're hurt, the angrier you get: the red bar is your rage, and it makes you hit harder.", 17, Color.WHITE, W))
	r.add_child(text("Very hungry people can't run. Eat before a fight, not in the middle of it.", 17, Color.WHITE, W))
	return v


static func _part(to: Control, s: String, wide: float) -> void:
	to.add_child(_gap(3))
	to.add_child(text(s, 15, GOLD, wide))


static func _key(to: Control, keys: Array, s: String, wide: float) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var box := Control.new()
	box.custom_minimum_size = Vector2(112, 25)
	var k := Keys.new(keys, 23.0)
	k.size = Vector2(112, 25)
	box.add_child(k)
	h.add_child(box)
	h.add_child(text(s, 17, Color.WHITE, wide - 124.0))
	to.add_child(h)


static func _mark(c: Control, what: String, col: Color) -> void:
	var m := Vector2(14, 13)
	if what == "diamond":
		c.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -10), m + Vector2(10, 0), m + Vector2(0, 10), m + Vector2(-10, 0)]), col)
	elif what == "arrow":
		c.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -10), m + Vector2(7, 8), m + Vector2(0, 4), m + Vector2(-7, 8)]), col)
	elif what == "ring":
		c.draw_arc(m, 6.5, 0, TAU, 20, col, 2.5, true)
	else:
		c.draw_circle(m, 6.0, col)


static func _dot(to: Control, what: String, col: Color, s: String, wide: float) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var c := Control.new()
	c.custom_minimum_size = Vector2(28, 25)
	c.draw.connect(_mark.bind(c, what, col))
	h.add_child(c)
	h.add_child(text(s, 17, Color.WHITE, wide - 40.0))
	to.add_child(h)


# ------------------------------------------------------------------ settings
static func settings() -> Control:
	var v := _column(16)
	v.add_child(text("Settings", 34))
	var langs := HBoxContainer.new()
	langs.add_theme_constant_override("separation", 8)
	for q: Array in [["Polski", "pl"], ["English", "en"]]:
		var b := Button.new()
		b.text = q[0]
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.custom_minimum_size = Vector2(150, 46)
		b.add_theme_font_size_override("font_size", 20)
		b.toggle_mode = true
		b.button_pressed = Words.lang() == q[1]
		b.pressed.connect(func() -> void:
			Profile.data["lang"] = q[1]
			Profile.save()
			TranslationServer.set_locale(q[1])
			var on := v.get_parent()                          # the page again, in that language
			v.queue_free()
			on.add_child(settings()))
		langs.add_child(b)
	v.add_child(langs)
	v.add_child(_slider("How quickly the mouse turns you", "mouse", 0.3, 2.5))
	v.add_child(_slider("How loud everything is", "volume", 0.0, 1.0))
	v.add_child(_tick("Music", "music"))
	v.add_child(_tick("Blood", "blood"))
	v.add_child(_tick("Show the keys on the screen (H)", "keys"))
	return v


static func _tick(s: String, k: String) -> CheckBox:
	var c := CheckBox.new()
	c.text = s
	c.button_pressed = bool(Profile.data.get(k, true))
	c.add_theme_font_size_override("font_size", 20)
	c.toggled.connect(func(on: bool) -> void:
		Profile.data[k] = on
		Profile.save())
	return c


static func _slider(s: String, k: String, lo: float, hi: float) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	h.add_child(text(s, 20, Color.WHITE, 420))
	var b := HSlider.new()
	b.min_value = lo
	b.max_value = hi
	b.step = 0.05
	b.value = float(Profile.data.get(k, 1.0))
	b.custom_minimum_size = Vector2(380, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.value_changed.connect(func(x: float) -> void:
		Profile.data[k] = x
		Settings.apply())
	b.drag_ended.connect(func(_c: bool) -> void: Profile.save())
	h.add_child(b)
	return h
