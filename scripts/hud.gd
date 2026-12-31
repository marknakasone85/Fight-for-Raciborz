extends CanvasLayer
## What's on the screen all the time: the real name of the street, the small map, the weapons you have (weapon_bar.gd), which key does what (H hides it, and it stays
## hidden), what F would do here, and the menu (Esc; Tab opens it too): your mission, how to play, settings (pages.gd). On your own the menu stops the game.

const Words := preload("res://scripts/data/words.gd")
const Keys := preload("res://scripts/keys.gd")
const Pages := preload("res://scripts/pages.gd")
const WAYS := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]

var town: Node3D
var _street := Label.new()
var _way := Label.new()
var _arm := Label.new()
var _fact := Label.new()
var _fact_arm := false            # what it says is about the weapon
var _gold := Label.new()
var _next := 0.0
var _with := Label.new()
var _keys := Control.new()           # which key does what
var _prompt := Control.new()         # what F would do here
var _prompt_text := ""
var panel := Rect2()                 # where the list of keys is
var _fact_t := 0.0
var _menu := Control.new()
var _dot: Label                    # the dot in the middle: not while you look down the sights
var _page: Control               # what's open on the right of it
var _map: Control = preload("res://scripts/minimap.gd").new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for l: Label in [_street, _way, _arm, _fact, _gold, _with]:
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 2)
		add_child(l)
	_street.position = Vector2(36, 26)
	_street.add_theme_font_size_override("font_size", 30)
	_street.size = Vector2(318, 44)                   # (the mission is written beside it)
	_street.clip_text = true
	_street.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_way.position = Vector2(38, 72)
	_way.add_theme_font_size_override("font_size", 16)
	_keys.position = Vector2(36, 108)
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.draw.connect(_draw_keys)
	add_child(_keys)
	_prompt.set_anchors_preset(Control.PRESET_CENTER)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.draw.connect(_draw_prompt)
	add_child(_prompt)
	var bar: Control = preload("res://scripts/weapon_bar.gd").new()
	bar.town = town
	add_child(bar)
	for q in [[_arm, 24, 778], [_fact, 16, 752], [_gold, 26, 28], [_with, 18, 312]]:
		q[0].add_theme_font_size_override("font_size", q[1])
		q[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		q[0].set_anchors_preset(Control.PRESET_TOP_RIGHT)
		q[0].offset_left = -900
		q[0].offset_right = -36
		q[0].offset_top = q[2]
	for l: Label in [_arm, _fact]:                     # (from the bottom, like the weapons: a full screen is taller than 900)
		l.anchor_top = 1.0
		l.anchor_bottom = 1.0
	_arm.offset_top = -122
	_arm.offset_bottom = -90
	_fact.offset_top = -386                            # over the weapon's meters, growing upwards, and narrow enough to stay out of what people say
	_fact.offset_bottom = -216
	_fact.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gold.add_theme_color_override("font_color", Color(1.0, 0.82, 0.32))
	gold(0)
	var dot := Label.new()
	dot.text = "·"
	dot.add_theme_font_size_override("font_size", 40)
	dot.set_anchors_preset(Control.PRESET_CENTER)
	dot.position = Vector2(-6, -31)
	var mid := Control.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mid)
	mid.add_child(dot)
	_dot = dot
	var glass: Control = preload("res://scripts/sights.gd").new()
	glass.arms = town.walker.arms
	add_child(glass)
	move_child(glass, 0)                                    # (under everything that's written)
	_map.town = town
	add_child(_map)
	_map.visible = not Settings.has_arg("shots") or Settings.has_arg("hud")
	_pause_menu()


func _pause_menu() -> void:
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.visible = false
	add_child(_menu)
	var dark := ColorRect.new()
	dark.color = Color(0.02, 0.02, 0.03, 0.80)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(dark)
	var box := VBoxContainer.new()
	box.position = Vector2(80, 150)
	box.custom_minimum_size = Vector2(330, 0)
	box.add_theme_constant_override("separation", 12)
	_menu.add_child(box)
	for q in [["Back to the game", func() -> void: pause(false)], ["Your mission", _open.bind("mission")], ["I'm stuck: get me out", func() -> void:
				pause(false)
				town.walker.get_out()], ["How to play", _open.bind("how")], ["What you've found", _open.bind("finds")], ["Settings", _open.bind("settings")],
			["Leave, back to the first screen", func() -> void:
				get_tree().paused = false
				Net.leave()], ["Quit", func() -> void: get_tree().quit()]]:
		var b := Button.new()
		b.text = q[0]
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(q[1])
		box.add_child(b)
	if Net.is_online():
		var l := Label.new()
		l.text = "You're playing with friends: the game goes on while you read."
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(330, 0)
		l.add_theme_font_size_override("font_size", 16)
		box.add_child(l)
	if Net.is_host():
		var l := Label.new()
		l.text = Words.of("Friends on this Wi-Fi can see your town in their list.") + ("\n" + Words.of("The code: %s" % Net.join_code) if Net.join_code != "" else "")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(330, 0)
		l.add_theme_font_size_override("font_size", 16)
		box.add_child(l)


## Your mission, how to play or the settings, on the right of the menu
func _open(what: String) -> void:
	if _page:
		_page.queue_free()
	_page = Pages.panel()
	_menu.add_child(_page)
	_page.position = Vector2(450, 34)
	var inside: Control = {"mission": Pages.mission.bind(town), "how": Pages.how, "finds": Pages.finds, "settings": Pages.settings}[what].call()
	_page.get_child(0).add_child(inside)
	Pages.fit(_page, 840.0, false)


func paused() -> bool:
	return _menu.visible or (town.atlas != null and town.atlas.visible)


func pause(on: bool, page := "mission") -> void:
	_menu.visible = on
	if town.level != null and town.level.screen:             # (nothing shines through the menu)
		town.level.screen.visible = not on
	town.walker.arms.firing = false
	if not Settings.has_arg("test") and not Settings.has_arg("shots"):          # (a test never takes the real mouse)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	get_tree().paused = on and not Net.is_online()          # (with friends the town can't wait for you)
	if on:
		_open(page)
	_keys.queue_redraw()


## While the game's stopped nobody else hears the keys
func _unhandled_key_input(e: InputEvent) -> void:
	if _menu.visible and get_tree().paused and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ESCAPE, KEY_TAB]:
		pause(false)
		get_viewport().set_input_as_handled()


func show_arm(w: Dictionary) -> void:
	# (never "Knight's sword, 1241" in a level: it's the first thing in your hands, and somebody in 2027 took it for the year they were in)
	_arm.text = Words.of(w["name"]) if town.level_name != "" else Words.of("%s  (a weapon of %d)" % [w["name"], w["year"]])
	_fact.text = Words.of(w["info"])
	_fact_arm = true
	_fact.offset_left = -300
	_fact_t = 9.0                            # (what it is, for as long as it takes to read)


func for_level() -> void:
	_keys.queue_redraw()


## Which key does what, here and now: [keys, words]
func rows() -> Array:
	if town.walker.ride in ["car", "cart"]:
		return [[["W", "S"], "faster, slower"], [["A", "D"], "steer"], [["Shift"], "floor it"], [["F"], "get out"], [["M"], "bigger map"], [["H"], "hide the keys"], [["Esc"], "menu and help"]]
	var out := [[["W", "A", "S", "D"], "walk (or the arrows)"], [["Shift"], "run"], [["Space"], "jump"], [["left"], "hit, shoot"]]
	var gun: bool = town.walker.arms.SIGHTS.has(town.walker.arms.LIST[town.walker.arms.now]["id"]) and town.walker.arms.visible
	if town.level != null:
		out += [[["right"], "keep them off"] if not gun else [["right", "Z"], "look down the sights"], [["wheel", "1–9"], "choose a weapon"], [["F"], "talk, buy, use, ride"], [["R"], "eat"]]
		if not town.level.TRAPS.is_empty():
			out += [[["G"], "trap; hold: aim a grenade"], [["T"], "another trap"]]
		out += [[["M"], "bigger map"], [["Tab"], "your mission"]]
	else:
		if gun:
			out += [[["right", "Z"], "look down the sights"]]
		out += [[["wheel"], "choose a weapon"], [["F"], "fly, go in, use"], [["M"], "the map: click a place and go"]]
	out += [[["H"], "hide the keys"], [["Esc"], "menu and help"]]
	if town.level == null:
		var list: Array = town.places()
		for i in mini(9, list.size()):
			out.append([[str(i + 1)], str(list[i][0])])
	return out


func _draw_keys() -> void:
	if town.level != null and town.level.screen and town.level.screen._scouts_t > 0.0 and town.level.shop == "":          # (the scouts' report is there first)
		return
	var font := _keys.get_theme_default_font()
	panel = Rect2()
	if (town.level != null and town.level.view["party"]) or _menu.visible:
		return
	if not bool(Profile.data.get("keys", true)):          # hidden: only how to bring them back
		var w := Keys.paint(_keys, font, Vector2(2, 0), ["H"], 20.0)
		_keys.draw_string_outline(font, Vector2(w + 12, 15), Words.of("show the keys"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0, 0, 0, 0.7))
		_keys.draw_string(font, Vector2(w + 12, 15), Words.of("show the keys"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.85))
		return
	var all := rows()
	var left := 0.0
	var right := 0.0
	for q: Array in all:
		left = maxf(left, Keys.wide(font, q[0], 21.0))
		right = maxf(right, font.get_string_size(Words.of(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.04, 0.035, 0.03, 0.55)
	b.set_corner_radius_all(6)
	panel = Rect2(_keys.position, Vector2(left + right + 34, all.size() * 26 + 14))
	_keys.draw_style_box(b, Rect2(0, 0, left + right + 34, all.size() * 26 + 14))
	for i in all.size():
		Keys.paint(_keys, font, Vector2(10, 8 + i * 26), all[i][0], 21.0)
		_keys.draw_string(font, Vector2(left + 22, 24 + i * 26), Words.of(all[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.95))


## What F would do here, in the middle of the screen: "F   Open the door" ("" for nothing)
func prompt(text: String) -> void:
	if text != _prompt_text:
		_prompt_text = text
		_prompt.queue_redraw()


func _draw_prompt() -> void:
	if _prompt_text == "" or _menu.visible:
		return
	var font := _prompt.get_theme_default_font()
	var key := _prompt_text.get_slice(" ", 0)
	var whole := Words.of(_prompt_text)
	var words := whole.substr(key.length()).strip_edges()
	if whole == _prompt_text:                                  # (a shop: only its name is in the list)
		words = Words.of(words)
	var kw := Keys.wide(font, [key], 30.0)
	var w := kw + 14.0 + font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.04, 0.035, 0.03, 0.72)
	b.border_color = Keys.GOLD
	b.border_width_bottom = 2
	b.set_corner_radius_all(6)
	_prompt.draw_style_box(b, Rect2(-w * 0.5 - 14, 56, w + 28, 46))
	Keys.paint(_prompt, font, Vector2(-w * 0.5, 64), [key], 30.0)
	_prompt.draw_string(font, Vector2(-w * 0.5 + kw + 14, 87), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1))


## A line about something you've bought or read, on the free walk
func tell(text: String) -> void:
	_fact_arm = false
	_fact.offset_left = -560
	_fact.text = Words.of(text)
	_fact_t = 14.0


func gold(n: int) -> void:
	_gold.text = Words.of("%d gold złoty" % n)


func toggle_help() -> void:
	Profile.data["keys"] = not bool(Profile.data.get("keys", true))          # (it stays the way you like it)
	Profile.save()
	_keys.queue_redraw()


func _process(dt: float) -> void:
	_fact_t -= dt
	_fact.modulate.a = clampf(_fact_t, 0.0, 1.0)
	_fact.visible = town.walker.arms.visible or not _fact_arm
	_arm.visible = town.walker.arms.visible and not (town.level != null and town.level.view["party"])          # (empty hands have no name)
	var s: Dictionary = town.walker.arms.SIGHTS.get(town.walker.arms.LIST[town.walker.arms.now]["id"], {})
	_dot.visible = town.walker.arms.aim < 0.6 or not s.has("y")
	_next -= dt
	if _next > 0.0:
		return
	_next = 0.25
	var say := ""
	_keys.queue_redraw()
	if Net.is_online():
		var names := []
		for id: int in Net.players:
			if id != multiplayer.get_unique_id():
				names.append(Net.player_name(id))
		say = "with " + ", ".join(names) if names.size() > 0 else "nobody has joined yet"
		if Net.silence() > 3.0:
			say = "NO WORD FROM THE HOST for %d s" % int(Net.silence())
	if town.level == null:                           # (in a level: level_hud.gd says)
		var here := ""
		if town.walker.ride != "car" and town.street_car() >= 0:
			here = "F  get into the car"
		elif town.high and town.high.offer() != "":
			here = town.high.offer().replace("F   ", "F  ")
		elif town.dome() != null and town.dome().hint() != "":
			here = town.dome().hint()
		elif town.rooms and town.rooms.hint() != "":
			here = town.rooms.hint()
		if town.walker.boxed > 1.0:
			here = "F  Get out of here"
		if here.begins_with("F "):
			prompt(here)
		else:
			prompt("")
			say = here if here != "" else say
	_with.text = say
	var p: Vector3 = town.walker.global_position
	var nm: String = town.street_at(p.x, p.z)
	if Vector2(p.x, p.z).length() < 48.0:
		nm = "Rynek"
	_street.text = str(nm if nm != "" else {"haiti": "Saint-Domingue", "volhynia": "Volhynia", "grom": ("Haiti" if town.walker.global_position.x < 0.0 else "Slavonia") if town.walker.global_position.z < 0.0 else ("The Gulf" if town.walker.global_position.x < 0.0 else "Afghanistan")}.get(town.map, "Racibórz")).replace("pl. Plac ", "pl. ")
	var a := fposmod(-rad_to_deg(town.walker.rotation.y), 360.0)
	_way.text = Words.of("facing %s,  %d m above the sea" % [WAYS[int(roundf(a / 45.0)) % 8], int(p.y + town.head["h0"])])
