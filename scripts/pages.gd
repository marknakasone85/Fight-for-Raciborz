extends RefCounted
## The pages of the menus, the same on the first screen and in the game (Esc): your mission, how to play, settings.

const GD := preload("res://scripts/data/game_data.gd")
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


## A page that's too tall for the screen gets a little smaller, so that its last line and its button are there (they'd slid off the bottom)
static func fit(c: Control, tall: float, middle: bool) -> void:
	for i in 2:
		await c.get_tree().process_frame
		if not is_instance_valid(c) or not c.is_inside_tree():
			return
	if c.size.y > tall:
		var k := tall / c.size.y
		c.pivot_offset = Vector2(c.size.x * 0.5, ((c.get_viewport_rect().size.y - tall) * 0.5 - c.position.y) / (1.0 - k)) if middle else Vector2.ZERO
		c.scale = Vector2.ONE * k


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


# ------------------------------------------------------------------ what you've found: one thing from every age (data/relics.gd)
static func finds() -> Control:
	var Relics := preload("res://scripts/data/relics.gd")
	var v := _column(8)
	v.add_child(text(Words.of("What you've found") + "   ·   " + Words.of("%d of %d" % [Relics.count(), Relics.OF.size()]), 32))
	v.add_child(text("Every age of the story hides one thing that belongs to Racibórz, in an iron casket off the way. The notice board in an inn puts it on your map as a gold star. They all stand in your house on the Rynek.", 16, Color(1, 1, 1, 0.75)))
	v.add_child(_gap(2))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for k: String in Relics.OF:
		var c := _column(1)
		g.add_child(c)
		var got: bool = Relics.found().has(k)
		var b: Array = Briefs.of(k)
		c.add_child(text(Relics.OF[k][0] if got else "?", 15, GOLD if got else Color(1, 1, 1, 0.45), 330))
		c.add_child(text(Relics.OF[k][2] if got else ("Still hidden:" if b.is_empty() else str(b[0])), 12, Color(1, 1, 1, 0.88 if got else 0.45), 330))
	return v


# ------------------------------------------------------------------ your mission
static func mission(town: Node3D) -> Control:
	var v := _column(9)
	var lv: Node = town.level
	if lv == null:
		v.add_child(text("A walk round the town", 34))
		v.add_child(text("There's no mission here: look round. The churches, the shops on the west side of the Rynek and the pub and the restaurant on its south side are open, you can drive the parked cars, and there are straw men on the Rynek to practise on. Every one you knock down pays gold.", 20))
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
	var scouts: Array = preload("res://scripts/data/recon.gd").lines(lv, s)
	if not scouts.is_empty():
		v.add_child(_gap(2))
		v.add_child(text("THE SCOUTS' REPORT", 16, GOLD))
		for q: Array in scouts.slice(0, 4):
			v.add_child(text(q[0] + ("" if q[1].strip_edges() == "" else ".  " + q[1]), 17))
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
	row.add_theme_constant_override("separation", 30)
	v.add_child(row)
	var W := (WIDE - 60.0) / 3.0
	var l := _column(5)
	var r := _column(5)
	var g := _column(7)
	for c: Control in [l, r, g]:                             # (three columns: it has to fit on one screen)
		row.add_child(c)
	_room = 96.0
	_part(l, "WALKING", W)
	_key(l, ["W", "A", "S", "D"], "walk (or the arrows)", W)
	_key(l, ["Shift"], "run", W)
	_key(l, ["Space"], "jump", W)
	_part(l, "FIGHTING", W)
	_key(l, ["left"], "hit or shoot. Aim with the dot in the middle", W)
	_key(l, ["right"], "with a sword or an axe: keep them off", W)
	_key(l, ["right", "Z"], "with a gun or a bow: look down the sights (from the hip, far shots go wide)", W)
	_key(l, ["wheel"], "through a telescope: nearer or further", W)
	_key(l, ["wheel", "Q", "E"], "the next weapon", W)
	_key(l, ["1–9"], "the weapon with that number", W)
	_key(l, ["G"], "set a trap; hold it to aim a grenade, let go to throw", W)
	_key(l, ["T"], "another kind of trap", W)
	_room = 42.0
	_part(r, "LOOKING AFTER YOURSELF", W)
	_key(r, ["R"], "eat: it heals you and you're not hungry any more", W)
	_key(r, ["F"], "talk, buy, open, help somebody, ride a horse", W)
	_key(r, ["1–9"], "in a shop: buy the thing with that number", W)
	_key(r, ["U"], "in a weapon shop: improve the one in your hand", W)
	_part(r, "THE SCREEN", W)
	_key(r, ["Tab"], "your mission, and what people said", W)
	_key(r, ["M"], "a bigger map", W)
	_key(r, ["H"], "hide the keys, or show them again", W)
	_key(r, ["Esc"], "the menu. On your own, the game stops", W)
	_part(l, "WHERE TO GO", W)
	_dot(l, "diamond", GOLD, "Your mission is written at the top of the screen. The gold diamond and the pillar of light show where, and how many metres it is.", W)
	_part(r, "THE SMALL MAP", W)
	_dot(r, "arrow", Color.WHITE, "you. The way you're looking is up", W)
	_dot(r, "diamond", GOLD, "where to go", W)
	_dot(r, "dot", Color(1.0, 0.16, 0.12), "an enemy", W)
	_dot(r, "ring", Color(1.0, 0.35, 0.2), "an enemy who hasn't seen you, and which way he's looking", W)
	_dot(r, "dot", Color(0.35, 0.65, 1.0), "somebody on your side", W)
	_dot(r, "dot", Color(1.0, 0.95, 0.25), "a friend who's playing with you", W)
	_dot(r, "dot", Color(0.20, 0.62, 0.30), "somebody who sells things: the green sign says what", W)
	_dot(r, "dot", Color(0.86, 0.50, 1.0), "what an enemy dropped: F takes it", W)
	_dot(r, "dot", Color(1.0, 0.93, 0.72), "free food: F takes it", W)
	_dot(r, "dot", Color(0.80, 0.52, 0.24), "a chest, a crate, a cupboard: F searches it", W)
	_dot(r, "diamond", Color(0.35, 0.86, 1.0), "a side job, from the notice board in an inn", W)
	_dot(r, "diamond", Color(1.0, 0.84, 0.30), "a star: the thing hidden in this age", W)
	_part(g, "GOOD TO KNOW", W)
	g.add_child(text("Every enemy you stop pays gold złoty, and there's some in chests and cupboards. Spend it in the armoury, the inn and the shops. What's left goes with you into the next age.", 15, Color.WHITE, W))
	g.add_child(text("A red arrow over somebody's head: an enemy (hollow: he hasn't noticed you). Everybody on your side wears white and red.", 15, Color.WHITE, W))
	g.add_child(text("The three meters over your weapons are its damage, its range and its speed. In a shop the white line is the weapon you're holding, so you can compare.", 15, Color.WHITE, W))
	g.add_child(text("Armour is the row of pictures over your health: a helmet, a coat, a shield. Buy each, then buy the stronger one. It says how much less a blow hurts.", 15, Color.WHITE, W))
	g.add_child(text("Every invader you stop, and every mission, is loyalty to Poland. A new rank makes you tougher: 10 more health, for good.", 15, Color.WHITE, W))
	g.add_child(text("Caught somewhere you can't get out of? Press Esc: there's a button that gets you out.", 15, Color.WHITE, W))
	g.add_child(text("Down isn't out: somebody pulls you up again. If everybody's down too often, only this stage starts again.", 15, Color.WHITE, W))
	g.add_child(text("The more you're hurt, the angrier you get: the red bar is your rage, and it makes you hit harder.", 15, Color.WHITE, W))
	g.add_child(text("Very hungry people can't run. Eat before a fight, not in the middle of it. On easy you never have to eat: food only heals you.", 15, Color.WHITE, W))
	return v


static func _part(to: Control, s: String, wide: float) -> void:
	to.add_child(_gap(3))
	to.add_child(text(s, 15, GOLD, wide))


static var _room := 96.0          # how much room the keys get before the words
static func _key(to: Control, keys: Array, s: String, wide: float) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var box := Control.new()
	box.custom_minimum_size = Vector2(_room, 22)
	var k := Keys.new(keys, 20.0)
	k.size = Vector2(_room, 22)
	box.add_child(k)
	h.add_child(box)
	h.add_child(text(s, 15, Color.WHITE, wide - _room - 10.0))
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
	h.add_theme_constant_override("separation", 10)
	var c := Control.new()
	c.custom_minimum_size = Vector2(28, 25)
	c.draw.connect(_mark.bind(c, what, col))
	h.add_child(c)
	h.add_child(text(s, 15, Color.WHITE, wide - 40.0))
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
	if not Net.is_online():                                # (with friends it's the host's choice, on the first screen)
		var says := text("", 16, Color(1, 1, 1, 0.8), 700)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		for q: Array in GD.DIFFICULTY_SAYS:
			var b := Button.new()
			b.text = q[1]
			b.custom_minimum_size = Vector2(150, 46)
			b.add_theme_font_size_override("font_size", 20)
			b.toggle_mode = true
			b.button_pressed = str(Profile.data["difficulty"]) == q[0]
			if b.button_pressed:
				says.text = q[2]
			b.pressed.connect(func() -> void:
				Profile.data["difficulty"] = q[0]
				Profile.save()
				Net.cfg["difficulty"] = q[0]
				says.text = q[2]
				for o: Button in row.get_children():
					o.set_pressed_no_signal(o == b))
			row.add_child(b)
		v.add_child(text("How hard it is", 20))
		v.add_child(row)
		v.add_child(says)
	if not Net.is_online():
		var walk := HBoxContainer.new()
		walk.add_theme_constant_override("separation", 8)
		for q: Array in [["now", "Today's date"], ["summer", "Summer"], ["autumn", "Autumn"], ["winter", "Winter"], ["christmas", "Christmas"], ["newyear", "New Year's Eve"]]:
			var b := Button.new()
			b.text = q[1]
			b.custom_minimum_size = Vector2(110, 46)
			b.add_theme_font_size_override("font_size", 20)
			b.toggle_mode = true
			b.button_pressed = str(Profile.data.get("walk", "now")) == q[0]
			b.pressed.connect(func() -> void:
				Profile.data["walk"] = q[0]
				Profile.save()
				for o: Button in walk.get_children():
					o.set_pressed_no_signal(o == b))
			walk.add_child(b)
		v.add_child(text("The season on a free walk (from the next walk on)", 20))
		v.add_child(walk)
	v.add_child(text("The picture", 20))
	var pics := HBoxContainer.new()
	pics.add_theme_constant_override("separation", 8)
	var tells := text("", 16, Color(1, 1, 1, 0.8), 700)
	for q: Array in [["low", "Low", "For slow computers: less light and shade, fewer leaves."], ["high", "High", "Sharp and smooth: best for most computers."], ["ultra", "Ultra", "The sharpest, with all the light. For strong graphics cards."]]:
		var b := Button.new()
		b.text = q[1]
		b.custom_minimum_size = Vector2(150, 46)
		b.add_theme_font_size_override("font_size", 20)
		b.toggle_mode = true
		b.button_pressed = str(Profile.data["picture"]) == q[0]
		if b.button_pressed:
			tells.text = q[2]
		b.pressed.connect(func() -> void:
			Profile.data["picture"] = q[0]
			Profile.save()
			Settings.apply()
			tells.text = q[2]
			for o: Button in pics.get_children():
				o.set_pressed_no_signal(o == b))
		pics.add_child(b)
	v.add_child(pics)
	v.add_child(tells)
	var whole := _tick("Fill the whole screen", "full")
	whole.toggled.connect(func(on: bool) -> void: Settings.window(on))
	v.add_child(whole)
	v.add_child(_slider("How quickly the mouse turns you", "mouse", 0.3, 2.5))
	v.add_child(_slider("How loud everything is", "volume", 0.0, 1.0))
	v.add_child(_slider("How loud the voices are (Polish)", "voices", 0.0, 1.0))
	var ticks := GridContainer.new()                    # in two columns: the page has to fit on the screen with its button
	ticks.columns = 2
	ticks.add_theme_constant_override("h_separation", 60)
	for q: Array in [["Music", "music"], ["Blood", "blood"], ["Red arrows over enemies", "arrows"], ["How you went down: show it again", "replay"], ["Show the keys on the screen (H)", "keys"]]:
		ticks.add_child(_tick(q[0], q[1]))
	v.add_child(ticks)
	v.add_child(text("Recorded sounds: crowds by Gregor Quendel (CC BY 4.0, shortened and levelled); guns from the Free Firearm Sound Library; swords by StarNinjas; metal, wood and explosions by rubberduck; BigSoundBank, DVIDS and Pixabay. Everybody by name: SOUNDS.md. The appearance of U.S. Department of War (DoW) visual information does not imply or constitute DoW endorsement. The buildings and heights: GUGiK, the Polish national mapping agency.", 13, Color(1, 1, 1, 0.6)))          # (CC BY asks for the name: SOUNDS.md)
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
