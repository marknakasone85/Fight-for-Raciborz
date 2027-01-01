extends CanvasLayer
## What a level puts on the screen: health, what you carry, what to do next and which way, who's talking, the shop,
## the gate, and the last page.

const Words := preload("res://scripts/data/words.gd")

var level: Node
const Keys := preload("res://scripts/keys.gd")
const Briefs := preload("res://scripts/data/briefs.gd")
const Ranks := preload("res://scripts/data/ranks.gd")
const Arms := preload("res://scripts/arms.gd")
var _head := Label.new()          # which mission, which stage
var log_: Array = []               # what people said, for the mission page
var _bars := Control.new()
var _shop := Control.new()
var _goal := Label.new()
var _note := Label.new()
var _title := Label.new()
var _under := Label.new()
var _who := Label.new()
var _text := Label.new()
var _aim := Control.new()
var _goal_back := Panel.new()
var _goal_k := 0.0
var _last_goal := ""
var _red := ColorRect.new()
var _gate := ColorRect.new()
var _gate_back := ColorRect.new()
var _gate_name := Label.new()
var _end := PanelContainer.new()
var _end_text := Label.new()
var _say_t := 0.0
var _queue: Array = []             # [who, what, when it came]
var _clock := 0.0
var _title_t := 0.0
var _tick := 0.0
var _marks := Control.new()
var _mark_k := 0.0
var _mark_red := false
var _gain := Label.new()
var _gain_k := 0.0
var _edges := {}
var _scouts := Control.new()      # what's coming, and what stops it (data/recon.gd): for a while as a stage begins
var _scouts_t := 0.0
var _scouts_of := -1
var _report: Array = []
const Recon := preload("res://scripts/data/recon.gd")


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
	_aim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_aim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aim.draw.connect(_draw_aim)
	add_child(_aim)
	var gb := StyleBoxFlat.new()                       # what to do, on a dark strip with a gold edge
	gb.bg_color = Color(0.04, 0.035, 0.03, 0.62)
	gb.border_color = GOLD
	gb.border_width_left = 5
	gb.set_corner_radius_all(4)
	_goal_back.add_theme_stylebox_override("panel", gb)
	_place(_goal_back, Control.PRESET_CENTER_TOP, Vector2(-300, 14), Vector2(600, 46))
	_label(_head, 14, Control.PRESET_CENTER_TOP, Vector2(-600, 18), Vector2(1200, 20))
	_head.modulate = GOLD
	_label(_goal, 25, Control.PRESET_CENTER_TOP, Vector2(-600, 37), Vector2(1200, 34))
	_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(_note, 19, Control.PRESET_CENTER_TOP, Vector2(-600, 62), Vector2(1200, 28))
	_note.modulate = Color(1, 0.86, 0.55)
	_label(_title, 62, Control.PRESET_CENTER, Vector2(-800, -210), Vector2(1600, 80))
	_label(_under, 25, Control.PRESET_CENTER, Vector2(-800, -128), Vector2(1600, 40))
	_label(_who, 18, Control.PRESET_CENTER_BOTTOM, Vector2(-600, -276), Vector2(1200, 26))
	_who.modulate = Color(1, 0.86, 0.55)
	_label(_text, 25, Control.PRESET_CENTER_BOTTOM, Vector2(-520, -250), Vector2(1040, 74))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bars.draw.connect(_draw_bars)
	_place(_bars, Control.PRESET_BOTTOM_LEFT, Vector2(36, -150), Vector2(800, 140))
	_scouts.draw.connect(_draw_scouts)
	_place(_scouts, Control.PRESET_TOP_LEFT, Vector2(36, 108), Vector2(470, 400))          # (where the keys are: they wait until it's gone, hud.gd)
	_rank.draw.connect(_draw_rank)
	_place(_rank, Control.PRESET_TOP_RIGHT, Vector2(-266, 306), Vector2(230, 44))
	_gate_back.color = Color(0, 0, 0, 0.55)
	_place(_gate_back, Control.PRESET_CENTER_TOP, Vector2(-162, 98), Vector2(324, 12))
	_gate.color = Color(0.72, 0.52, 0.26)
	_place(_gate, Control.PRESET_CENTER_TOP, Vector2(-160, 100), Vector2(320, 8))
	_label(_gate_name, 15, Control.PRESET_CENTER_TOP, Vector2(-160, 110), Vector2(320, 22))
	_gate_name.text = "The gate"
	_shop.draw.connect(_draw_shop)
	_place(_shop, Control.PRESET_CENTER, Vector2(150, -250), Vector2(600, 560))
	_shop.visible = false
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
	var at := _queue.size()                                 # somebody who has a name goes before the small hints that are waiting; and what only makes sense this very moment (a level's NOW) before everybody
	if level.get("NOW") is Array and text in level.NOW:
		at = 0
	elif who != "":
		while at > 0 and _queue[at - 1][0] == "":
			at -= 1
	_queue.insert(at, [who, text, _clock])
	if log_.is_empty() or log_[-1][1] != text:
		log_.append([who, text])
		if log_.size() > 12:
			log_.pop_front()
	if _queue.size() > 6:                                  # too much at once: a small hint goes first
		var i := 0
		while i < _queue.size() - 1 and _queue[i][0] != "":
			i += 1
		_queue.remove_at(i if _queue[i][0] == "" else 0)


func flash(k: float, side := "") -> void:
	_red.color.a = maxf(_red.color.a, k * 0.25)
	if _edges.has(side):
		_edges[side].modulate.a = maxf(_edges[side].modulate.a, 0.45 + k * 0.55)


## You landed one: four little ticks round the middle (red when they go down), and the gold it's worth
func hit(kill: bool, gold := 0, loyal := 0) -> void:
	_mark_k = 1.0
	_mark_red = kill
	_marks.queue_redraw()
	if kill and gold > 0:
		_gain.text = "+%d złoty" % gold + ("\n" + Words.of("loyalty +%d" % loyal) if loyal > 0 else "")
		_gain_k = 1.6


## Who's in front of you: looked up ten times a second, written small under the middle, red for an enemy and white over red for your own (asked: it has to be clear who's who)
var _who_t := 0.0
var _pointed: Array = []
func _point_at(dt: float) -> void:
	_who_t -= dt
	if _who_t > 0.0:
		return
	_who_t = 0.1
	var was := _pointed
	_pointed = []
	var w: CharacterBody3D = level.town.walker
	if not level.down and level.shop == "" and not level.view["party"] and w.ride != "car":
		var a: Vector3 = w.cam.global_position
		var fwd: Vector3 = -w.cam.global_basis.z
		var best := 0.0
		for id: int in level.fighters:
			var f: Node3D = level.fighters[id]
			if not is_instance_valid(f) or f.down or (f.kind == "fieldgun" and int(f.d["side"]) == 0):          # (a cannon of ours isn't somebody)
				continue
			var to: Vector3 = f.heart() - a
			var d := to.length()
			var off := (to - fwd * to.dot(fwd)).length()          # how far past them you're looking
			if d < 120.0 and to.dot(fwd) > 0.0 and off < 0.75 + d * 0.006 and 1.0 / (1.0 + off + d * 0.02) > best and level.sees(a, f.heart()):
				best = 1.0 / (1.0 + off + d * 0.02)
				_pointed = level.who_is(f) + [int(d)]
	if was != _pointed:
		_marks.queue_redraw()


## How far you're looking down the sights, 0 to 1 (asked: the red labels stood right on the man you were aiming at)
func _aiming() -> float:
	var arms: Node3D = level.town.walker.arms
	return clampf(arms.aim, 0.0, 1.0) if arms.visible and arms.SIGHTS.has(arms.LIST[arms.now]["id"]) else 0.0


## How much of a mark at that spot of the screen is left while you aim: none round the middle, a little further out; through a telescope there's nothing but the glass
func _clear_of(q: Vector2) -> float:
	var a := _aiming()
	if a <= 0.0:
		return 1.0
	if level.town.walker.arms.glass() == "scope":
		return 0.0
	return lerpf(1.0, 0.55 * smoothstep(_aim.size.y * 0.26, _aim.size.y * 0.42, q.distance_to(_aim.size * 0.5)), a)


func _draw_marks() -> void:
	if _pointed.size() > 0 and str(_pointed[0]) != "" and _aiming() > 0.35:          # aiming: only the name, well above what you're aiming at
		var font := _marks.get_theme_default_font()
		var s := Words.of(str(_pointed[0])) + "   %d m" % _pointed[2]
		var y := -_aim.size.y * 0.30
		var broad := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		_marks.draw_rect(Rect2(-broad * 0.5 - 8, y - 17, broad + 16, 24), Color(0.03, 0.03, 0.04, 0.6))
		_marks.draw_string(font, Vector2(-200, y), s, HORIZONTAL_ALIGNMENT_CENTER, 400, 17, Color(1.0, 0.42, 0.34) if _pointed[1] else Color(1, 1, 1))
	elif _pointed.size() > 0 and str(_pointed[0]) != "":
		var font := _marks.get_theme_default_font()
		var s := Words.of(str(_pointed[0])) + "   %d m" % _pointed[2]
		var at := Vector2(-200, 46)
		var broad := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		_marks.draw_rect(Rect2(-broad * 0.5 - 8, 29, broad + 16, 24), Color(0.03, 0.03, 0.04, 0.55))
		_marks.draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_CENTER, 400, 17, 5, Color(0, 0, 0, 0.85))
		_marks.draw_string(font, at, s, HORIZONTAL_ALIGNMENT_CENTER, 400, 17, Color(1.0, 0.36, 0.28) if _pointed[1] else Color(1, 1, 1))
		if _pointed[1]:                                      # brackets round the middle: red, this one's an enemy
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				_marks.draw_polyline(PackedVector2Array([q * 20.0 - Vector2(q.x * 7.0, 0), q * 20.0, q * 20.0 - Vector2(0, q.y * 7.0)]), Color(1.0, 0.30, 0.22, 0.9), 2.0, true)
		else:
			var wide := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			_marks.draw_rect(Rect2(-wide * 0.5, 51, wide, 2), Color(0.95, 0.95, 0.93))
			_marks.draw_rect(Rect2(-wide * 0.5, 53, wide, 2), Color(0.84, 0.08, 0.14))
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
	_point_at(dt)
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
	_note.text = Words.of(v["note"]) if Net.silence() < 3.0 else Words.of("NO WORD FROM THE HOST for %d s" % int(Net.silence()))
	_title_t -= dt
	for l: Label in [_title, _under]:
		l.modulate.a = (clampf(_title_t, 0.0, 1.0) if level.town.walker.arms.glass() == "" else 0.0) if not level.down else 1.0          # (not in the telescope)
	_say_t -= dt
	_clock += dt
	while _queue.size() > 0 and level.get("NOW") is Array and _queue[0][1] in level.NOW and _clock - float(_queue[0][2]) > 5.0 and not level.cut.playing:
		_queue.pop_front()                                  # (too late for it now)
	if _say_t <= 0.0 and not level.cut.playing:          # (whatever is said meanwhile waits for the end of the cut-scene)
		if _queue.size() > 0:
			var q: Array = _queue.pop_front()
			_who.text = Words.of(q[0])
			_text.text = Words.of(q[1])
			_say_t = 2.2 + str(q[1]).length() * 0.045
			var spoken: float = Sfx.voices.say(q[1])
			if spoken > 0.0:
				_say_t = maxf(spoken + 0.35, 2.0)
		else:
			_who.text = ""
			_text.text = ""
	_text.offset_right = 520.0 if level.shop == "" else 130.0          # (beside the shop, not under it)
	_who.offset_right = 600.0 if level.shop == "" else 130.0
	_text.offset_left = -520.0 if level.shop == "" else -440.0
	_who.offset_left = -600.0 if level.shop == "" else -440.0
	_look_round(dt)
	_tell_scouts(dt)
	_bars.queue_redraw()
	_rank.queue_redraw()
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
	if v["goal"] != _last_goal:              # a new thing to do: it flashes, so you notice
		_last_goal = v["goal"]
		_goal_k = 1.0
		if v["goal"] != "":
			Sfx.near("coin")
	_goal_k = maxf(0.0, _goal_k - dt * 0.35)
	_goal.modulate = Color(1, 1, 1).lerp(GOLD, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)) if _goal_k > 0.0 else Color(1, 1, 1)
	_goal_back.visible = _goal.text != ""
	var at: int = v["stage"]
	_head.text = "" if _goal.text == "" or at < 1 or at >= level.STAGES.size() else (_where() + Words.of("MISSION") + ("  %d / %d" % [at, level.STAGES.size() - 1] if level.STAGES.size() > 2 else "") + "   ·   " + Words.of(level.STAGES[at]).to_upper())
	var wide := minf(1240.0, maxf(maxf(_head.get_theme_default_font().get_string_size(_head.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, _goal.get_theme_default_font().get_string_size(_goal.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x), 260.0) + 60.0)
	var two := wide > 830.0                          # (a long one goes on two lines: the street's name is beside it)
	wide = minf(wide, 830.0)
	_goal.offset_left = -wide * 0.5 + 20.0
	_goal.offset_right = wide * 0.5 - 20.0
	_goal.offset_bottom = 107.0 if two else 71.0
	_note.offset_top = 105.0 if two else 71.0
	_note.offset_bottom = _note.offset_top + 28.0
	for c: Control in [_gate_back, _gate, _gate_name]:
		c.position.y = {_gate_back: 98.0, _gate: 100.0, _gate_name: 110.0}[c] + (46.0 if two else 14.0)
	_goal_back.offset_left = -wide * 0.5
	_goal_back.offset_right = wide * 0.5
	_goal_back.offset_bottom = (105.0 if _note.text != "" else 77.0) + (34.0 if two else 0.0)
	_aim.queue_redraw()
	_stand_pillars()
	level.town.hud._map.visible = not v["party"] and level.shop == "" and (not Settings.has_arg("shots") or Settings.has_arg("hud"))


func v_goal() -> String:
	return level.view["goal"]


## Bottom left: what you carry and the key for it, then rage, health and food, each with its name on it
func _draw_bars() -> void:
	if level.view["party"]:
		return
	var font := _bars.get_theme_default_font()
	var y := 118.0
	var line := func(at_y: float, name_: String, k: float, col: Color, extra := "", much := "") -> void:          # (a lambda keeps the numbers it was made with)
		_bars.draw_rect(Rect2(0, at_y, 304, 20), Color(0, 0, 0, 0.58))
		_bars.draw_rect(Rect2(2, at_y + 2, 300.0 * clampf(k, 0.0, 1.0), 16), col)
		var s := "%s  %s" % [Words.of(name_), much if much != "" else str(roundi(clampf(k, 0.0, 1.0) * 100.0))] + ("   " + Words.of(extra) if extra != "" else "")
		_bars.draw_string_outline(font, Vector2(8, at_y + 15), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.75))
		_bars.draw_string(font, Vector2(8, at_y + 15), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1))
	var low := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
	if float(level._hard()["hunger"]) > 0.0:               # (on easy nobody has to eat)
		line.call(y, "Food", level.hunger / 100.0, Color(0.70, 0.50, 0.14) if level.hunger > 25.0 else Color(0.90, 0.30, 0.12).lerp(Color(0.70, 0.50, 0.14), low), "" if level.hunger >= 25.0 else ("hungry: eat (R)" if level.hunger > 0.0 else "starving: you can't run"))
		y -= 24.0
	line.call(y, "Health", level.hp / level.full, Color(0.80, 0.56, 0.12) if level.courage > 0.0 else (Color(0.72, 0.10, 0.10) if level.hp > 30.0 else Color(0.95, 0.15, 0.12).lerp(Color(0.60, 0.06, 0.06), low)), "", "%d / %d" % [ceili(level.hp), int(level.full)])
	if level.rage > 0.5:
		y -= 24.0
		line.call(y, "Rage", level.rage / 100.0, Color(0.95, 0.32, 0.05), "you hit harder")
	# what you're wearing: a helmet, a coat and a shield, filled in when you've got them, with a plus when it's the stronger one, and what it all does
	y -= 50.0
	var k: Dictionary = level.kit
	var x := 0.0
	for what: String in ["hat", "mail", "shield"]:
		if what == "shield" and not k["shield"] and not level.GOODS.has("shield"):
			continue
		var n := int(k[what])
		_bars.draw_rect(Rect2(x, y, 44, 42), Color(0, 0, 0, 0.58))
		_bars.draw_rect(Rect2(x, y, 44, 42), GOLD if n > 0 else Color(1, 1, 1, 0.25), false, 2.0 if n > 0 else 1.0)
		_wear(what, Vector2(x + 22, y + 21), Color(0.92, 0.90, 0.84) if n > 0 else Color(1, 1, 1, 0.22))
		if n > 1:
			_bars.draw_string_outline(font, Vector2(x + 30, y + 15), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0, 0, 0, 0.9))
			_bars.draw_string(font, Vector2(x + 30, y + 15), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
		x += 50.0
	var less := roundi((1.0 - level.less("hat") * level.less("mail")) * 100.0)
	var says := [Words.of("Armour: blows hurt %d%% less" % less) if less > 0 else Words.of("No armour yet: the shops sell it"), Words.of("Hold the right button behind the shield") if k["shield"] and not level.town.walker.arms.can_aim() else ""]
	for i in 2:
		_bars.draw_string_outline(font, Vector2(x + 6, y + 18 + 19 * i), says[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, 0.75))
		_bars.draw_string(font, Vector2(x + 6, y + 18 + 19 * i), says[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1))
	y -= 32.0
	x = 0.0
	for q: Array in _carry:                                # [keys, words]
		if not (q[0] as Array).is_empty():
			x += Keys.paint(_bars, font, Vector2(x, y), q[0], 22.0) + 8.0
		_bars.draw_string_outline(font, Vector2(x, y + 17), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, 0.75))
		_bars.draw_string(font, Vector2(x, y + 17), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1))
		x += font.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 22.0
		if x > 520.0:                                      # (a long bag: the rest a line higher)
			x = 0.0
			y -= 28.0


## One meter: how full, in gold how full it would be, and a white line for the one you're comparing it with
static func _meter(on: CanvasItem, r: Rect2, k: float, more := -1.0, other := -1.0, dim := 1.0) -> void:
	on.draw_rect(r, Color(0, 0, 0, 0.65))
	on.draw_rect(r, Color(1, 1, 1, 0.22 * dim), false, 1.0)
	if more > k:
		on.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2((r.size.x - 2) * more, r.size.y - 2)), Color(1.0, 0.80, 0.22))
	on.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2((r.size.x - 2) * k, r.size.y - 2)), Color(0.86, 0.88, 0.90, dim) if more >= 0.0 else Color(0.95, 0.62, 0.20, dim))
	if other >= 0.0:
		on.draw_rect(Rect2(r.position + Vector2(r.size.x * other - 1.0, -2), Vector2(2, r.size.y + 4)), Color(1, 1, 1, 0.9))


## How many times it's been made better, out of three
static func _stars(on: CanvasItem, at: Vector2, n: int, r := 6.0) -> void:
	for i in 3:
		var c := at + Vector2(i * r * 2.6, 0)
		var p := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		on.draw_colored_polygon(p, Color(1.0, 0.80, 0.22) if i < n else Color(0, 0, 0, 0.6))
		p.append(p[0])
		on.draw_polyline(p, Color(1.0, 0.80, 0.22, 1.0 if i < n else 0.5), 1.2, true)


## A helmet, a breastplate, a shield: drawn small
func _wear(what: String, m: Vector2, c: Color) -> void:
	var p := PackedVector2Array()
	match what:
		"hat":
			for i in 13:
				p.append(m + Vector2(-cos(PI * i / 12.0) * 12.0, 4.0 - sin(PI * i / 12.0) * 15.0))
			_bars.draw_colored_polygon(p, c)
			_bars.draw_rect(Rect2(m + Vector2(-15, 5), Vector2(30, 4)), c)
		"mail":
			for v: Vector2 in [Vector2(-7, -14), Vector2(-3, -9), Vector2(3, -9), Vector2(7, -14), Vector2(14, -10), Vector2(11, -2), Vector2(10, 14), Vector2(-10, 14), Vector2(-11, -2), Vector2(-14, -10)]:
				p.append(m + v)
			_bars.draw_colored_polygon(p, c)
		_:
			for v: Vector2 in [Vector2(-12, -14), Vector2(12, -14), Vector2(12, 0), Vector2(7, 9), Vector2(0, 16), Vector2(-7, 9), Vector2(-12, 0)]:
				p.append(m + v)
			_bars.draw_colored_polygon(p, c)


## The shop: a number to press, what it is, what it costs (red: not enough gold yet), what it does
func _tell_scouts(dt: float) -> void:
	var s: int = level.view["stage"]
	if s != _scouts_of and not level.cut.playing and not level.view["party"]:
		_scouts_of = s
		_report = Recon.lines(level, s) if not Settings.has_arg("shots") or Settings.has_arg("hud") else []
		_scouts_t = 0.0 if _report.is_empty() else 22.0
	if _scouts_t > 0.0:
		if int(_scouts_t) != int(_scouts_t - dt):                  # (you may have bought something meanwhile, or your things have only just come over the Wi-Fi)
			_report = Recon.lines(level, s)
		_scouts_t -= dt
		if level.view["party"] or level.view["stage"] != _scouts_of:
			_scouts_t = 0.0
		_scouts.modulate.a = clampf(_scouts_t, 0.0, 1.0) * (0.0 if level.shop != "" or level.town.walker.arms.glass() == "scope" else 1.0)
		_scouts.queue_redraw()


func _draw_scouts() -> void:
	if _scouts_t <= 0.0 or _report.is_empty():
		return
	var font := _scouts.get_theme_default_font()
	var wide := 470.0
	var tall := 46.0
	for q: Array in _report:
		tall += 26.0 + (font.get_multiline_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, wide - 40.0, 15).y + 4.0 if q[1].strip_edges() != "" else 0.0)
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.05, 0.04, 0.03, 0.78)
	b.border_color = GOLD
	b.border_width_left = 5
	b.set_corner_radius_all(4)
	_scouts.draw_style_box(b, Rect2(0, 0, wide, tall))
	_scouts.draw_string(font, Vector2(20, 28), Words.of("THE SCOUTS' REPORT"), HORIZONTAL_ALIGNMENT_LEFT, wide - 40.0, 16, GOLD)
	var y := 54.0
	for q: Array in _report:
		_scouts.draw_string(font, Vector2(20, y), q[0], HORIZONTAL_ALIGNMENT_LEFT, wide - 40.0, 18, Color(1, 1, 1))
		y += 20.0
		if q[1].strip_edges() != "":
			_scouts.draw_multiline_string(font, Vector2(20, y), q[1], HORIZONTAL_ALIGNMENT_LEFT, wide - 40.0, 15, -1, Color(1.0, 0.90, 0.66, 0.95))
			y += font.get_multiline_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, wide - 40.0, 15).y + 4.0
		y += 6.0


func _draw_shop() -> void:
	if not level.SHOPS.has(level.shop):
		return
	var font := _shop.get_theme_default_font()
	var d: Dictionary = level.SHOPS[level.shop]
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.05, 0.04, 0.03, 0.88)
	b.border_color = GOLD
	b.border_width_top = 3
	b.set_corner_radius_all(6)
	var k: Dictionary = level.kit
	var now: int = level.town.walker.arms.now
	var better: bool = level.smithy(level.shop) and (k["arms"] as Array).has(now) and level.town.walker.arms.visible and Arms.LIST[now]["id"] != "fists"
	var tall: float = 126.0 + d["goods"].size() * 50 + (92.0 if better else 0.0)
	_shop.offset_top = minf(-250.0, -tall * 0.5 - 40.0)
	_shop.draw_style_box(b, Rect2(0, 0, 600, tall))
	if (d["goods"] as Array).any(func(g: String) -> bool: return level._index(g) >= 0):          # the three meters have their names once, at the top
		for i in 3:
			_shop.draw_string(font, Vector2(268 + 62 * i, 80), Words.of(["damage", "range", "speed"][i]), HORIZONTAL_ALIGNMENT_LEFT, 60, 12, Color(1, 1, 1, 0.75))
	_shop.draw_string(font, Vector2(24, 38), Words.of(d["name"]), HORIZONTAL_ALIGNMENT_LEFT, 552, 23, Color(1, 1, 1))
	_shop.draw_string(font, Vector2(24, 64), Words.of("You have %d gold złoty" % level.town.gold), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	for i in d["goods"].size():
		var id: String = d["goods"][i]
		var item: Array = level.ware(id, k)          # (a helmet you've got: the stronger one)
		var mine: bool = item[3]
		var can: bool = level.town.gold >= int(item[1])
		var y: float = 82.0 + i * 50
		var dim := 0.5 if mine or not can else 1.0
		Keys.paint(_shop, font, Vector2(24, y + 3), [str(i + 1)], 28.0, dim)
		_shop.draw_string(font, Vector2(66, y + 17), Words.of(item[0]), HORIZONTAL_ALIGNMENT_LEFT, 390, 19, Color(1, 1, 1, dim))
		if level._index(id) >= 0:                          # a weapon: what it can do, and (the white line) what the one in your hand can
			var ms: Array = Arms.meters(level.tuned(level._index(id), k))
			var held: Array = Arms.meters(level.tuned(now, k)) if better else []
			for j in 3:
				_meter(_shop, Rect2(268 + 62 * j, y + 6, 54, 10), ms[j][1], -1.0, held[j][1] if better else -1.0, dim)
		_shop.draw_string(font, Vector2(66, y + 37), Words.of(item[2]), HORIZONTAL_ALIGNMENT_LEFT, 510, 14, Color(1, 1, 1, 0.7 * dim))
		_shop.draw_string(font, Vector2(440, y + 17), Words.of("yours" if mine else "%d gold" % item[1]), HORIZONTAL_ALIGNMENT_RIGHT, 136, 19, Color(0.6, 0.9, 0.6) if mine else (GOLD if can else Color(1.0, 0.45, 0.38)))
	if better:                                             # the weapon in your hand, made better: what it is now, and in gold what it would be
		var y: float = 86.0 + d["goods"].size() * 50
		var n: int = level.made(now, k)
		var most: bool = n >= level.BETTER_COST.size()
		_shop.draw_rect(Rect2(14, y - 2, 572, 88), Color(1.0, 0.8, 0.22, 0.10))
		Keys.paint(_shop, font, Vector2(24, y + 6), ["U"], 28.0, 0.5 if most else 1.0)
		_shop.draw_string(font, Vector2(66, y + 22), Words.of("Make yours better: %s" % Arms.LIST[now]["name"]), HORIZONTAL_ALIGNMENT_LEFT, 360, 18, Color(1, 1, 1))
		_stars(_shop, Vector2(76, y + 38), n)
		_shop.draw_string(font, Vector2(440, y + 22), Words.of("as good as it gets") if most else Words.of("%d gold" % level.BETTER_COST[n]), HORIZONTAL_ALIGNMENT_RIGHT, 136, 19 if not most else 14, Color(0.6, 0.9, 0.6) if most else (GOLD if level.town.gold >= level.BETTER_COST[n] else Color(1.0, 0.45, 0.38)))
		var a: Array = Arms.meters(level.tuned(now, k))
		var z: Array = Arms.meters(level.tuned(now, k, 0 if most else 1))
		for j in 3:
			var x0 := 150.0 + 146.0 * j
			_shop.draw_string(font, Vector2(x0, y + 48), Words.of(a[j][0]) + "  " + (a[j][2] if most else str(a[j][2]).trim_suffix("/min").trim_suffix(" m") + " → " + z[j][2]), HORIZONTAL_ALIGNMENT_LEFT, 142, 13, Color(1, 1, 1, 0.9))
			_meter(_shop, Rect2(x0, y + 56, 130, 12), a[j][1], z[j][1])
	var end: float = 94.0 + d["goods"].size() * 50 + (92.0 if better else 0.0)
	var x := 24.0 + Keys.paint(_shop, font, Vector2(24, end), ["1–%d" % d["goods"].size()], 22.0) + 8.0
	_shop.draw_string(font, Vector2(x, end + 17), Words.of("buy"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1))
	x += font.get_string_size(Words.of("buy"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 26.0
	x += Keys.paint(_shop, font, Vector2(x, end), ["F"], 22.0) + 8.0
	_shop.draw_string(font, Vector2(x, end + 17), Words.of("close the shop"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1))


## Loyalty to Poland, under the small map: your rank, and how far it is to the next
var _rank := Control.new()
func _draw_rank() -> void:
	if level.view["party"] or level.shop != "" or level.town.hud._map.big:
		return
	var font := _rank.get_theme_default_font()
	var points := int(Profile.data["loyalty"])
	var n: int = Ranks.rank(points)
	var s := "%s   %s" % [Words.of(Ranks.RANKS[n][1]), str(points) if n + 1 >= Ranks.RANKS.size() else "%d / %d" % [points, Ranks.RANKS[n + 1][0]]]
	_rank.draw_string_outline(font, Vector2(0, 14), Words.of("Loyalty to Poland"), HORIZONTAL_ALIGNMENT_RIGHT, 230, 13, 4, Color(0, 0, 0, 0.75))
	_rank.draw_string(font, Vector2(0, 14), Words.of("Loyalty to Poland"), HORIZONTAL_ALIGNMENT_RIGHT, 230, 13, GOLD)
	_rank.draw_string_outline(font, Vector2(0, 32), s, HORIZONTAL_ALIGNMENT_RIGHT, 230, 15, 5, Color(0, 0, 0, 0.75))
	_rank.draw_string(font, Vector2(0, 32), s, HORIZONTAL_ALIGNMENT_RIGHT, 230, 15, Color(1, 1, 1))
	_rank.draw_rect(Rect2(90, 38, 140, 5), Color(0, 0, 0, 0.6))
	_rank.draw_rect(Rect2(90, 38, 70.0 * Ranks.way(points), 5), Color(0.95, 0.95, 0.95))          # (white and red)
	_rank.draw_rect(Rect2(90 + 70.0 * Ranks.way(points), 38, 70.0 * Ranks.way(points), 5), Color(0.86, 0.10, 0.18))


var _carry: Array = []
func _words() -> void:
	var k: Dictionary = level.kit
	_carry = []
	var named := func(id: String) -> String: return Words.of(level.GOODS[id][0]).to_lower() if level.GOODS.has(id) else Words.of(id)
	var food := PackedStringArray()
	for f: String in k["food"]:
		if int(k["food"][f]) > 0:
			food.append("%s %d" % [named.call(f), int(k["food"][f])])
	if food.size() > 0:
		_carry.append([["R"], ", ".join(food)])
	var kinds := 0
	var trap := ""
	for t: String in level.TRAPS:
		if int(k.get("traps", {}).get(t, 0)) > 0:
			kinds += 1
			if t == level.trap_pick or trap == "":
				trap = "%s %d" % [named.call(t), int(k["traps"][t])]
	if trap != "":
		_carry.append([["G"], trap])
		if kinds > 1:
			_carry.append([["T"], Words.of("another trap")])
	if k["arms"].has(1):
		_carry.append([[], Words.of("%d bolts" % level.bolts)])
	if int(k.get("good", 0)) > 0:
		_carry.append([[], "%s: %d" % [Words.of(level.ammo_name()), int(k["good"])]])
	var o: Array = level.offer()
	if not o.is_empty() and o[0] == "climb":                 # up there it would sit right where you're aiming: only at first, and when you look down at your feet
		if not level.town.high.up(level.town.walker.global_position):
			_up_since = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - _up_since > 3500 and level.town.walker.cam.rotation.x > -0.6:
			o = []
	level.town.hud.prompt("" if level.town.walker.arms.doing and level.town.walker.arms.doing.words != "" else "F   Get out of here" if level.town.walker.boxed > 1.0 else (o[1] if o.size() > 0 and level.shop == "" else ""))
	_shop.visible = level.shop != ""
	_shop.queue_redraw()
	if not level.view["end"].is_empty() and not _end.visible and _title_t < 0.0:
		var e: Dictionary = level.view["end"]
		_end.visible = true
		_end_text.text = level.end_words(e) if level.end_words(e) != "" else (Words.of("%d people of Racibórz got to the castle alive.\n%d Mongols and drowned didn't.\nIt took you %s.\n\n" % [e["saved"], e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)])
			+ Words.of("WHAT'S TRUE\nIn January 1241 a Mongol army came to Racibórz, and the castle didn't fall. In April they beat the Polish knights at Legnica, and the next year they went home. The story of the single arrow, the hunter with Lasota, and the stone head that looks at the well is an old legend of this town.\n\n")
			+ Words.of("Stay and eat as long as you like. Esc to leave."))
		_fit_end()


## The page at the end, as tall as its words, and smaller letters if they'd run off the screen (2032's did, 1 January 2027)
func _fit_end() -> void:
	var font := _end_text.get_theme_font("font")
	var room: float = _end.get_viewport_rect().size.y - 150.0
	var px := 20
	var tall := 0.0
	while true:
		tall = font.get_multiline_string_size(_end_text.text, HORIZONTAL_ALIGNMENT_LEFT, 500.0, px).y + 3.0 * _end_text.text.count("\n") + 60.0
		if tall <= room or px <= 13:
			break
		px -= 1
	_end_text.add_theme_font_size_override("font_size", px)
	_end.offset_top = -minf(tall, room) * 0.5 + 20.0
	_end.offset_bottom = minf(tall, room) * 0.5 + 20.0


## Where to go, on the screen and on the small map: [place, words, colour, is it the main one]. The story's mark; every spot there's something to do;
## or, when there's only fighting to do, the nearest of them
const GOLD := Color(1.0, 0.80, 0.22)


## Where and when you are, always on the screen (somebody in 2027 thought it was 1241)
func _where() -> String:
	var b: Array = Briefs.OF.get(level.NAME, [])
	return "" if b.size() < 2 else Words.of(str(b[1])) + "   ·   "


var _up_since := 0


func targets() -> Array:
	return _story_targets() + level.extras.targets()


func _story_targets() -> Array:
	var v: Dictionary = level.view
	var t: Node3D = level.town
	var out: Array = []
	if v["party"] or level.down:
		return out
	var post := Vector3.INF
	for q: Array in v.get("posts", []):
		if float(q[2]) < 1.0:
			var p := Vector3(q[0], t.floor_at(q[0], q[1]), q[1])
			out.append([p, Words.of(str(q[3])), GOLD, false])
			if post == Vector3.INF or p.distance_to(t.walker.global_position) < post.distance_to(t.walker.global_position):
				post = p
	if not out.is_empty():
		for q: Array in out:
			q[3] = q[0] == post
		return out
	if v.get("roofs", false):                          # the marksmen you've been told to deal with: where they lie
		for q: Array in v.get("nests", []):
			if level.fighters.has(int(q[4])) and not level.fighters[int(q[4])].down:
				out.append([Vector3(q[0], q[1], q[2]), "", Color(1.0, 0.30, 0.22), true])
		if not out.is_empty():
			return out
	for q: Array in level._marks():
		out.append([q[0], Words.of(str(q[1])), GOLD, true])
	if not out.is_empty():
		return out
	var main: Variant = v["mark"]
	for q: Array in v.get("spots", []):
		var is_main: bool = main != null and Vector2(main[0], main[1]).distance_to(Vector2(q[1], q[2])) < 0.5
		out.append([Vector3(q[1], t.floor_at(q[1], q[2]), q[2]), Words.of(str(q[3])).trim_prefix("F   "), GOLD, is_main or main == null])
	if main != null and not out.any(func(q: Array) -> bool: return q[3]):
		var here := Vector3(main[0], t.floor_at(main[0], main[1]), main[1])
		out.append([here, "", GOLD, true])
		if here.distance_to(t.walker.global_position) < 14.0:          # you're there: and who's still in the way?
			var by: Node3D = null
			for id: int in level.fighters:
				var f: Node3D = level.fighters[id]
				if is_instance_valid(f) and not f.down and f.d["side"] == 1 and not f.has_meta("calm") and f.kind != "fieldgun" and f.global_position.distance_to(t.walker.global_position) < 60.0:
					if by == null or f.global_position.distance_to(t.walker.global_position) < by.global_position.distance_to(t.walker.global_position):
						by = f
			if by != null and by.global_position.distance_to(t.walker.global_position) > 6.0:
				out.append([by.global_position, "", Color(1.0, 0.30, 0.22), true])
	if out.is_empty() and str(v["goal"]) != "":
		var far := 1e9
		var at := Vector3.INF
		for hunting: bool in [true, false]:                  # the nearest who's after you; else the nearest at all ("8 of them left": but where?)
			for id: int in level.fighters:
				var f: Node3D = level.fighters[id]
				if is_instance_valid(f) and not f.down and f.d["side"] == 1 and (f.hunt if hunting else not f.has_meta("calm")):
					var d: float = f.global_position.distance_to(t.walker.global_position)
					if d < far:
						far = d
						at = f.global_position
			if far < 1e8:
				break
		if far > 6.0 and far < 1e8:
			out.append([at, "", Color(1.0, 0.30, 0.22), true])
	return out


## A stage begins with you looking where you have to go, or at least not at a wall
var _began := ""
var _turn_t := -1.0
func _look_round(dt: float) -> void:
	var now := "%s/%s" % [level.view["stage"], level.view.get("tries", 0)]
	if now != _began:
		_began = now
		_turn_t = 0.4
	if _turn_t < 0.0 or level.cut.playing:
		return
	_turn_t -= minf(dt, 0.04)                       # (at least ten pictures: right after loading the walls aren't there yet to be looked at)
	if _turn_t >= 0.0 or level.town.walker.ride != "" or (Settings.has_arg("test") and not Settings.has_arg("face")):          # (the computer player turns by itself)
		return
	var w: CharacterBody3D = level.town.walker
	var eye: Vector3 = w.cam.global_position
	var yaw := w.rotation.y
	var near := 1e9
	for m: Array in targets():
		var d: Vector3 = m[0] - eye
		if m[2] == GOLD and Vector2(d.x, d.z).length() < near:
			near = Vector2(d.x, d.z).length()
			yaw = atan2(-d.x, -d.z)
	var best := yaw
	var most := 0.0
	for a: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7, 2.3, -2.3, PI]:
		var to := Vector3(-sin(yaw + a), 0, -cos(yaw + a))
		var hit := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + to * 30.0, 1, [w.get_rid()]))
		var far := 30.0 if hit.is_empty() else eye.distance_to(hit["position"])
		if far >= minf(14.0, near - 1.0):
			best = yaw + a
			break
		if far > most:
			most = far
			best = yaw + a
	w.rotation.y = best


## A diamond over each of them with how far it is; an arrow at the edge of the screen when it's behind you or to the side
## A red arrow over every enemy you can see (asked: it was hard to tell them from the townspeople). Filled: he's after you; hollow: he hasn't noticed you yet. Settings can switch them off.
var _in_sight := {}               # enemy -> until when (ms) he counts as seen
var _turn_of := 0
func _look_for() -> void:
	var ids: Array = level.fighters.keys()
	var eye: Vector3 = level.town.walker.cam.global_position
	var now := Time.get_ticks_msec()
	for n in mini(5, ids.size()):                      # a few a frame, in turn
		_turn_of = (_turn_of + 1) % ids.size()
		var f: Node3D = level.fighters[ids[_turn_of]]
		if is_instance_valid(f) and not f.down and int(f.d["side"]) == 1 and f.kind != "fieldgun":
			var d: float = f.global_position.distance_to(eye)
			if d < 130.0 and (level.sees(eye, f.heart()) or level.sees(eye, f.heart() + Vector3.UP * 0.55)):
				_in_sight[ids[_turn_of]] = now + 900
	for id: int in _in_sight.keys():
		if _in_sight[id] < now or not level.fighters.has(id):
			_in_sight.erase(id)


func _draw_arrows() -> void:
	if not bool(Profile.data.get("arrows", true)) or level.view["party"] or level.down or level.shop != "":
		return
	_look_for()
	var cam: Camera3D = level.town.walker.cam
	for id: int in _in_sight:
		var f: Node3D = level.fighters[id]
		if not is_instance_valid(f) or f.down:
			continue
		var tall := 1.05 + (0.75 if f.folk.riding else 0.0) + (1.45 if f.kind == "robot" else (1.7 if f.kind in ["tank", "armcar", "scout", "hydrant"] else 0.0)) + (0.45 if is_instance_valid(f.tag) else 0.0)
		var p: Vector3 = f.heart() + Vector3.UP * tall
		if cam.is_position_behind(p):
			continue
		var q := cam.unproject_position(p)
		if not Rect2(Vector2.ZERO, _aim.size).grow(-6.0).has_point(q):
			continue
		var left := _clear_of(q)
		if left <= 0.02:
			continue
		var d: float = f.global_position.distance_to(cam.global_position)
		var r := clampf(150.0 / maxf(d, 1.0) + 6.5, 8.0, 21.0)
		q.y -= 2.0 * absf(sin(Time.get_ticks_msec() * 0.005 + id)) + r
		var head := PackedVector2Array([q + Vector2(0, r), q + Vector2(-r, -r * 0.25), q + Vector2(-r * 0.42, -r * 0.25), q + Vector2(-r * 0.42, -r * 1.05), q + Vector2(r * 0.42, -r * 1.05), q + Vector2(r * 0.42, -r * 0.25), q + Vector2(r, -r * 0.25)])
		var line := head.duplicate()
		line.append(head[0])
		if not f.has_meta("calm") and (f.hunt or f.target != 0 or not level._host()):
			_aim.draw_colored_polygon(head, Color(0.95, 0.08, 0.06, 0.95 * left))
			_aim.draw_polyline(line, Color(1, 1, 1, 0.95 * left), 1.6, true)
		else:
			_aim.draw_colored_polygon(head, Color(0.25, 0.0, 0.0, 0.35 * left))
			_aim.draw_polyline(line, Color(1.0, 0.22, 0.16, 0.95 * left), 2.2, true)


## How far you've got with what you're doing: a gold ring under the middle, closing
func _draw_work() -> void:
	var d: Node3D = level.town.walker.arms.doing
	var k: float = d.progress() if d else -1.0
	if k < 0.0:
		return
	var o := _aim.size * 0.5 + Vector2(0, 96)
	var font := _aim.get_theme_default_font()
	var s := Words.of("F   " + d.words)
	s = s.trim_prefix("F   ") if s != "F   " + d.words else Words.of(d.words)
	_aim.draw_circle(o, 31.0, Color(0.04, 0.035, 0.03, 0.72))
	_aim.draw_arc(o, 25.0, 0, TAU, 48, Color(1, 1, 1, 0.18), 6.0, true)
	_aim.draw_arc(o, 25.0, -PI * 0.5, -PI * 0.5 + TAU * maxf(k, 0.01), 48, GOLD, 6.0, true)
	_aim.draw_string(font, o + Vector2(-30, 6), "%d%%" % int(k * 100.0), HORIZONTAL_ALIGNMENT_CENTER, 60, 15, Color(1, 1, 1))
	_aim.draw_string_outline(font, o + Vector2(-250, 54), s, HORIZONTAL_ALIGNMENT_CENTER, 500, 18, 6, Color(0, 0, 0, 0.8))
	_aim.draw_string(font, o + Vector2(-250, 54), s, HORIZONTAL_ALIGNMENT_CENTER, 500, 18, Color(1, 1, 1))


func _draw_aim() -> void:
	_draw_arrows()
	_draw_work()
	var t: Node3D = level.town
	var cam: Camera3D = t.walker.cam
	var box := _aim.size
	var font := _aim.get_theme_default_font()
	var me: Vector3 = t.walker.global_position
	var all := targets()
	all.sort_custom(func(a: Array, b: Array) -> bool: return me.distance_to(a[0]) > me.distance_to(b[0]))          # (the nearest on top)
	var said: Array = []
	for m: Array in all:
		var p: Vector3 = m[0] + Vector3.UP * (2.3 if m[2] == GOLD else 2.6)
		var behind := cam.is_position_behind(p)
		var q := cam.unproject_position(p)
		if behind:
			q = Vector2(box.x - q.x, box.y + 400.0)
		var in_ := Rect2(70, 120, box.x - 140, box.y - 390)
		var edge := behind or not in_.has_point(q)
		if edge and not m[3]:
			continue                                         # (only the nearest one points from the edge)
		var mid := in_.get_center()
		if edge:
			var d := q - mid
			var k := minf(in_.size.x * 0.5 / maxf(absf(d.x), 0.001), in_.size.y * 0.5 / maxf(absf(d.y), 0.001))
			q = mid + d * k
			if t.hud.panel.grow(30.0).has_point(q):          # (beside the list of keys, not on top of it)
				q.x = t.hud.panel.end.x + 60.0
		var far := int(t.walker.global_position.distance_to(m[0]))
		var left := _clear_of(q)
		if left <= 0.02:
			continue
		var r := (15.0 + 2.0 * sin(Time.get_ticks_msec() * 0.006)) if m[3] else 10.0
		var c := Color(m[2], left)
		for o: Array in [[r + 3.5, Color(0, 0, 0, 0.75 * left)], [r, c]]:
			_aim.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -o[0]), q + Vector2(o[0], 0), q + Vector2(0, o[0]), q + Vector2(-o[0], 0)]), o[1])
		if edge:                                             # which way to turn
			var a := (q - mid).normalized()
			var s := a.orthogonal()
			_aim.draw_colored_polygon(PackedVector2Array([q + a * 44.0, q + a * 24.0 + s * 13.0, q + a * 24.0 - s * 13.0]), c)
		said.push_front([q, r, "%d m" % far, m[1] if far < 40 else "", left])
	for n in said.size():                                # (the words last, so that no diamond stands on them; of several close together only the nearest says it)
		var q: Vector2 = said[n][0]
		var r: float = said[n][1]
		if said.slice(0, n).any(func(o: Array) -> bool: return absf(o[0].x - q.x) < 90.0 and absf(o[0].y - q.y) < 50.0):
			continue
		for z: Array in [[said[n][2], 34.0, 20], [said[n][3], 56.0, 17]]:
			if z[0] != "":
				_aim.draw_string_outline(font, q + Vector2(-150, r + z[1] - 12.0), z[0], HORIZONTAL_ALIGNMENT_CENTER, 300, z[2], 6, Color(0, 0, 0, 0.8 * said[n][4]))
				_aim.draw_string(font, q + Vector2(-150, r + z[1] - 12.0), z[0], HORIZONTAL_ALIGNMENT_CENTER, 300, z[2], Color(1, 1, 1, said[n][4]))


## And in the town itself: a pillar of gold light standing on the place
var _pillars: Array[MeshInstance3D] = []
func _stand_pillars() -> void:
	var at: Array = targets().filter(func(m: Array) -> bool: return m[2] == GOLD)
	while _pillars.size() < at.size():
		var c := CylinderMesh.new()
		c.top_radius = 0.5
		c.bottom_radius = 0.5
		c.height = 26.0
		c.cap_top = false
		c.cap_bottom = false
		c.radial_segments = 20
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/data/made.gd").shader("pillar")
		c.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		level.town.add_child(mi)
		_pillars.append(mi)
	for i in _pillars.size():
		_pillars[i].visible = i < at.size() and visible and _aiming() < 0.5
		if i < at.size():
			_pillars[i].global_position = at[i][0] + Vector3.UP * 13.0
			var d: float = level.town.walker.global_position.distance_to(at[i][0])
			((_pillars[i].mesh as CylinderMesh).material as ShaderMaterial).set_shader_parameter("near", clampf((d - 5.0) / 14.0, 0.06, 1.0))
