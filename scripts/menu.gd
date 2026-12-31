extends Control
## The first screen: your name, on your own, open your town to friends, or join one on this Wi-Fi.

var _name := LineEdit.new()
var _code := LineEdit.new()
var _list := VBoxContainer.new()
var _status := Label.new()
var _again := Button.new()
var _from := OptionButton.new()
var _hard := OptionButton.new()
var _hard_says := Label.new()
var _which := OptionButton.new()
var _won := Label.new()
var _langs: HBoxContainer
static var _told := false             # what kind of game this is: said once each time it's opened
const GD := preload("res://scripts/data/game_data.gd")
const Getting := preload("res://scripts/getting_ready.gd")
const Words := preload("res://scripts/data/words.gd")
const Pages := preload("res://scripts/pages.gd")
const Briefs := preload("res://scripts/data/briefs.gd")
var _brief := VBoxContainer.new()       # what the chosen mission is about, on the right
var _sheet: Control                     # how to play or the settings, when they're open
## The levels so far: [what the menu says, the year it's played in, its name in the save, its stages]
const LEVELS := [["Phase 0:  The Fall.  Racibórz today", 2027, "fall", ["", "the last train", "the road from the east", "the Zamkowy bridge", "the castle gate"]],
	["Phase 0:  Uncle's allotment.  Holy Thursday", 2027, "allotment", ["", "across the town", "the huts"]],
	["Phase 1:  1241.  The Mongols at the gate", 1241, "1241", ["", "the market", "the bridge", "the gate", "the arrow"]],
	["Phase 2:  1648.  The Wild Fields", 1648, "1648", ["", "the bridge", "Corpus Christi", "the wagon fort"]],
	["Phase 2:  1648.  The hedge maze in the wood", 1648, "maze", ["", "the wood", "the maze", "the Shady Pond", "the springs"]],
	["Phase 3:  1683.  Sobieski rides for Vienna", 1683, "1683", ["", "the night riders", "the King's supper", "the charge"]],
	["Phase 4:  1794.  The scythes", 1794, "1794", ["", "papers, please", "the forge", "the guns on the Rynek"]],
	["Side quest:  1802.  The Poles of Haiti", 1803, "haiti", ["", "the landing", "the order", "Vertières"]],
	["Phase 5:  1920.  The Miracle", 1920, "1920", ["", "the aerial", "the wires", "the Gap"]],
	["Phase 6:  1921.  The Uprising", 1921, "1921", ["", "the points", "Bruno", "over the water"]],
	["Phase 7:  1943.  Volhynia: bring them home", 1943, "1943", ["", "the night before", "Sunday", "the bridge over the Bug"]],
	["Phase 7:  1945.  Fire from both sides", 1945, "1945", ["", "the cellars", "the prison", "the Hour"]],
	["Phase 8:  1981.  Solidarity", 1981, "1981", ["", "the leaflets", "the strike", "the shields"]],
	["Phase 8:  1983.  Be not afraid", 1983, "1983", ["", "the wheels of the bus", "the gate", "the helicopter"]],
	["Phase 8:  1994 to 2013.  GROM", 2003, "grom", ["", "Haiti", "the sealed paper", "the terminal", "twenty people"]],
	["Phase 9:  2032.  The last Polish pocket", 2032, "pocket", ["", "the camps", "the machines", "the siege", "the counter-attack"]],
	["The ending:  from 1241 to today", 0, "ages", ["", "eight hundred years on one square"]],
	["Quest 1:  the drowned, the strzyga and the noon lady", 2027, "hunt", ["", "the drowned", "the strzyga", "the noon lady"]],
	["Quest 2:  the moth man, Bigfoot and Baba Jaga", 2026, "beasts", ["", "the moth man", "the forest", "the bald hill"]],
	["Quest 3:  the leszy, the bies and the Wawel dragon", 2026, "dragon", ["", "the lord of the forest", "the bies", "the dragon"]],
	["Quest 4:  the castle brewery", 2026, "brewery", ["", "the first barrel", "the basilisk"]],
	["Team fight:  the castle against the Rynek", 2027, "teams", ["", "team fight"]]]
## Three things to play, each with its own button (asked, 25 December 2026: the monsters aren't history, so they don't belong in the middle of the story): [the button, which levels, a line about it]
const Level := preload("res://scripts/level.gd")
const SIDES := {"story": ["The story", "The history of one town and one country, more or less as it was, from 1241 to 2032. What's true about it, you hear at the end of every phase."],
	"monsters": ["Monster quests", "Not history: a campaign of its own. Creatures from Polish folk tales, and a few guests from further away, in the Racibórz of today."],
	"teams": ["Team fight", "Friends against friends on this Wi-Fi: the castle against the Rynek."]}
static var _side := "story"
var _sides: HBoxContainer
var _side_says := Label.new()
var _back: TextureRect
var _shown: Array[int] = []             # which of LEVELS are in the list now


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.quiet()
	if Sfx.tunes:
		Sfx.tunes.start("")
	# started by a test, for pictures, or straight into a game
	for a in ["shots", "test", "solo"]:
		if Settings.has_arg(a) and not Settings.has_arg("host") and not Settings.has_arg("join") and not Settings.has_arg("find"):
			Net.start_offline({})
			return
	Settings.window(bool(Profile.data["full"]), true)
	_build()
	if Getting.needed():                      # (once on every computer: before anybody can host or join, or the first town stands still for a minute, and the Wi-Fi with it)
		var g := Getting.new()
		add_child(g)
		await g.done
		if not is_inside_tree():
			return
	Net.hosts_changed.connect(_show_hosts)
	Net.status.connect(func(t: String) -> void: _say(t))
	if Net.last_status != "":
		_say(Net.last_status)
	if Settings.has_arg("host"):
		_host({"year": int(Settings.arg("year", "0")), "level": Settings.arg("level", ""), "stage": int(Settings.arg("stage", "1"))})
	elif Settings.arg("join") == "find":          # a test: the first town that turns up in the list
		Net.start_listening()
		while Net.found_hosts.is_empty():
			await get_tree().create_timer(0.2).timeout
		var h: Dictionary = Net.found_hosts.values()[0]
		print("FOUND ", h["host"])
		_join(h["ip"], h["port"])
	elif Settings.has_arg("join"):
		_join(Settings.arg("join"), 0)
	elif Settings.has_arg("find"):                 # a test: wait for a town in the list and press its own button; or press "Join again"
		Net.start_listening()
		var b: Button = null
		while b == null:
			await get_tree().create_timer(0.3).timeout
			if Settings.arg("find") == "again":
				b = _again if _again.visible else null
			else:
				for c in _list.get_children():
					if c is Button and not c.disabled:
						b = c
		print("PRESSING ", b.text)
		b.pressed.emit()
	else:
		if not Net.start_listening():
			_say("The game is already open on this computer, so friends' towns can't show here. Close the other one.")
		if not _told and not Settings.has_arg("no-note"):
			_note()
	if Settings.has_arg("menu-shot"):
		await get_tree().create_timer(1.0).timeout
		if Settings.has_arg("side"):
			_choose(Settings.arg("side"))
		if Settings.has_arg("page"):
			_open(Settings.arg("page"))
		await get_tree().create_timer(1.0).timeout
		get_viewport().get_texture().get_image().save_jpg(Settings.arg("menu-shot"), 0.9)
		get_tree().quit()


func _build() -> void:
	var pic := TextureRect.new()
	_back = pic
	pic.texture = load("res://art/menu.jpg")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.set_anchors_preset(PRESET_FULL_RECT)
	add_child(pic)
	var dark := ColorRect.new()
	dark.color = Color(0.03, 0.03, 0.05, 0.55)
	dark.set_anchors_preset(PRESET_FULL_RECT)
	add_child(dark)
	var red := ColorRect.new()          # white over red, down the left side
	red.color = Color(0.78, 0.05, 0.12)
	red.position = Vector2(84, 178)
	red.size = Vector2(8, 60)
	add_child(red)
	var white := ColorRect.new()
	white.color = Color(0.95, 0.95, 0.94)
	white.position = Vector2(84, 118)
	white.size = Vector2(8, 60)
	add_child(white)
	var t := _text("The Fight for Racibórz", 58)
	t.position = Vector2(112, 104)
	add_child(t)
	var s := _text("One real town. Eight hundred years of not giving in.", 21)
	s.position = Vector2(114, 186)
	s.modulate = Color(1, 1, 1, 0.85)
	add_child(s)

	var left := VBoxContainer.new()
	left.position = Vector2(112, 236)
	left.custom_minimum_size = Vector2(480, 0)
	left.add_theme_constant_override("separation", 8)
	add_child(left)
	var langs := HBoxContainer.new()          # Polish first; English if you like
	langs.add_theme_constant_override("separation", 8)
	for q: Array in [["Polski", "pl"], ["English", "en"]]:
		var b := _button(q[0], _lang.bind(q[1]))
		b.toggle_mode = true
		b.button_pressed = Words.lang() == q[1]
		b.custom_minimum_size = Vector2(104, 44)
		b.add_theme_font_size_override("font_size", 19)
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.name = q[1]
		langs.add_child(b)
	_langs = langs
	var first := HBoxContainer.new()                     # your name and the language, in one row: the rest needs the room
	first.add_theme_constant_override("separation", 8)
	left.add_child(first)
	first.add_child(_text("Your name", 18))
	_name.text = str(Profile.data["name"])
	_name.placeholder_text = "Friend"
	_name.max_length = 16
	_name.add_theme_font_size_override("font_size", 22)
	_name.text_changed.connect(func(x: String) -> void:
		Profile.data["name"] = x
		Profile.save())
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	first.add_child(_name)
	first.add_child(langs)
	_sides = HBoxContainer.new()
	_sides.add_theme_constant_override("separation", 8)
	for k: String in SIDES:
		var b := _button(SIDES[k][0], _choose.bind(k))
		b.name = k
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", 19)
		var on := StyleBoxFlat.new()                      # (the one that's chosen is red)
		on.bg_color = Color(0.62, 0.06, 0.12, 0.95)
		on.set_corner_radius_all(4)
		on.set_content_margin_all(6)
		b.add_theme_stylebox_override("pressed", on)
		b.add_theme_stylebox_override("hover_pressed", on)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sides.add_child(b)
	left.add_child(_sides)
	_side_says.add_theme_font_size_override("font_size", 14)
	_side_says.modulate = Color(1, 1, 1, 0.8)
	_side_says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_side_says.custom_minimum_size = Vector2(480, 0)
	left.add_child(_side_says)
	_which.add_theme_font_size_override("font_size", 19)
	_which.item_selected.connect(func(_i: int) -> void: _stages())
	_fill()
	left.add_child(_which)
	var big := _button("Play", func() -> void: Net.start_offline(_level()))
	big.custom_minimum_size = Vector2(0, 60)
	big.add_theme_font_size_override("font_size", 25)
	left.add_child(big)
	left.add_child(_button("Play with friends on this Wi-Fi", func() -> void: _host(_level())))
	_from.add_theme_font_size_override("font_size", 17)
	left.add_child(_from)
	for q: Array in GD.DIFFICULTY_SAYS:
		_hard.add_item(q[1])
		_hard.set_item_metadata(_hard.item_count - 1, q[0])
	_hard.select(["easy", "normal", "hard"].find(str(Profile.data.get("difficulty", "normal"))))
	_hard.item_selected.connect(func(i: int) -> void:
		Profile.data["difficulty"] = _hard.get_item_metadata(i)
		Profile.save()
		_hard_says.text = GD.DIFFICULTY_SAYS[i][2])
	_hard.add_theme_font_size_override("font_size", 17)
	left.add_child(_hard)
	_hard_says.text = GD.DIFFICULTY_SAYS[maxi(0, _hard.selected)][2]          # (what it means, in a line or two)
	_hard_says.add_theme_font_size_override("font_size", 14)
	_hard_says.modulate = Color(1, 1, 1, 0.8)
	_hard_says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hard_says.custom_minimum_size = Vector2(480, 0)
	left.add_child(_hard_says)
	_won.add_theme_font_size_override("font_size", 16)
	_won.modulate = Color(1, 0.86, 0.5)
	left.add_child(_won)
	_stages()
	var walks := HBoxContainer.new()                 # the town, or the country to the east, side by side
	walks.add_theme_constant_override("separation", 8)
	for q: Array in [["Walk around: choose a place on the map", func() -> void: Net.start_offline({})]]:
		var b := _button(q[0], q[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = Words.of("Obora, Brzezie, the Widok hill") if q[0] == "East of town" else ""
		walks.add_child(b)
	left.add_child(walks)
	left.add_child(_button("Open my town to friends on this Wi-Fi", _host))
	var ticks := HBoxContainer.new()
	ticks.add_theme_constant_override("separation", 24)
	left.add_child(ticks)
	var ask := CheckBox.new()
	ask.text = "Ask friends for a code"
	ask.button_pressed = Profile.data["ask_code"]
	ask.add_theme_font_size_override("font_size", 17)
	ask.toggled.connect(func(on: bool) -> void: Net.set_ask_code(on))
	ticks.add_child(ask)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	foot.position = Vector2(760, 812)                    # (on the right: the left side needs its room when there are stages to choose from)
	foot.custom_minimum_size = Vector2(700, 0)
	add_child(foot)
	for q: Array in [["How to play", _open.bind("how")], ["What you've found", _open.bind("finds")], ["Settings", _open.bind("settings")], ["Quit", func() -> void: get_tree().quit()]]:
		var b := _button(q[0], q[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)

	var right := VBoxContainer.new()
	right.position = Vector2(760, 250)
	right.custom_minimum_size = Vector2(700, 0)
	right.add_theme_constant_override("separation", 12)
	add_child(right)
	_brief.custom_minimum_size = Vector2(700, 0)
	_brief.add_theme_constant_override("separation", 8)
	right.add_child(_brief)
	right.add_child(_text("Friends' towns on this Wi-Fi", 22))
	_list.add_theme_constant_override("separation", 10)
	right.add_child(_list)
	_code.placeholder_text = "The host's 4-digit code"
	_code.max_length = 4
	_code.visible = Net.need_code
	_code.add_theme_font_size_override("font_size", 22)
	right.add_child(_code)
	var r := Net.rejoin_info()
	_again.visible = not r.is_empty()
	_again.text = Words.of("Join %s's town again" % r.get("host", ""))
	_again.add_theme_font_size_override("font_size", 21)
	_again.pressed.connect(func() -> void:
		var e := Net.rejoin()
		if e != "":
			_say(e))
	right.add_child(_again)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(700, 0)
	_status.add_theme_font_size_override("font_size", 18)
	_status.modulate = Color(1.0, 0.86, 0.5)
	right.add_child(_status)
	_show_hosts()


## How to play, or the settings, over everything (Esc or the button closes it)
func _open(what: String) -> void:
	_close()
	_sheet = ColorRect.new()
	_sheet.color = Color(0.03, 0.03, 0.05, 0.88)
	_sheet.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_sheet)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(PRESET_FULL_RECT)
	_sheet.add_child(mid)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	mid.add_child(box)
	var p := Pages.panel()
	box.add_child(p)
	p.get_child(0).add_child(Pages.how() if what == "how" else Pages.finds() if what == "finds" else Pages.settings())
	var b := _button("Back", _close)
	box.add_child(b)
	b.grab_focus.call_deferred()
	Pages.fit(box, 872.0, true)


func _close() -> void:
	if _sheet:
		_sheet.queue_free()
		_sheet = null
		for b: Button in _langs.get_children():          # (the language may have been changed in there)
			b.button_pressed = b.name == Words.lang()
		_stages()


func _unhandled_key_input(e: InputEvent) -> void:
	if _sheet and e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		_close()


## Before anything else: it's a game, it's made up, and where to find what's true (asked)
func _note() -> void:
	_told = true
	var all := ColorRect.new()
	all.color = Color(0.03, 0.03, 0.05, 0.93)
	all.set_anchors_preset(PRESET_FULL_RECT)
	add_child(all)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(PRESET_FULL_RECT)
	all.add_child(mid)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(860, 0)
	box.add_theme_constant_override("separation", 20)
	mid.add_child(box)
	box.add_child(_text("Before you play", 40))
	for t: String in ["This is a game. The story is made up, and only loosely based on the history of Racibórz and of Poland. The town is real. Battles, dates and places have been changed, and most of the people are invented. Where a real person appears, what they say and do here is invented too.",
			"Nobody in it stands for a whole nation. There were brave people and cruel people on every side, and some of the bravest helped their neighbours against their own.",
			"It was made to be played, and to tell you about things not many people have heard of. When you finish a level, the last screen says what's really true. Some of it is sad. It isn't a history book: if something makes you curious, look it up."]:
		var l := _text(t, 21)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(860, 0)
		box.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	for q: Array in [["Polski", "pl"], ["English", "en"]]:
		var b := _button(q[0], _lang.bind(q[1]))
		b.custom_minimum_size = Vector2(150, 52)
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		row.add_child(b)
	var on := _button("I understand", all.queue_free)
	on.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(on)
	on.grab_focus.call_deferred()


func _text(s: String, size_: int) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", size_)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _button(s: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(f)
	return b


func _say(t: String) -> void:
	_status.text = Words.of(t)
	if Net.need_code:
		_code.visible = true


## Polski or English: everything on the screen changes at once
func _lang(l: String) -> void:
	Profile.data["lang"] = l
	Profile.save()
	TranslationServer.set_locale(l)
	for b: Button in _langs.get_children():
		b.button_pressed = b.name == l
	_stages()


## The story, the monsters or a team fight
func _choose(side: String) -> void:
	_side = side
	_fill()
	_stages()


## The levels of the side that's chosen; each goes on where you left it: the first one you haven't won
func _fill() -> void:
	_shown.clear()
	_which.clear()
	for i in LEVELS.size():
		var k: String = LEVELS[i][2]
		if _side == ("monsters" if k in Level.MONSTERS else ("teams" if k == "teams" else "story")):
			_shown.append(i)
			_which.add_item(LEVELS[i][0])
	for n in _shown.size():
		var k: String = LEVELS[_shown[n]][2]
		if (k in Level.STORY or k in Level.MONSTERS) and int(Profile.data["levels"].get(k, {}).get("won", 0)) == 0:
			_which.select(n)
			break
	for b: Button in _sides.get_children():
		b.button_pressed = b.name == _side
	_side_says.text = SIDES[_side][1]
	_back.texture = load("res://art/menu.jpg" if _side != "monsters" else "res://art/menu_monsters.jpg")


## The one that's chosen, out of LEVELS
func _chosen() -> Array:
	return LEVELS[_shown[clampi(_which.selected, 0, _shown.size() - 1)]]


## The stages you can start at, for the level that's chosen: the ones you've reached
func _stages() -> void:
	var q := _chosen()
	var l: Dictionary = Profile.data["levels"].get(q[2], {})
	_from.clear()
	_from.visible = int(l.get("stage", 1)) > 1
	for i in range(1, mini(q[3].size() - 1, int(l.get("stage", 1))) + 1):
		_from.add_item(Words.of("Start at stage %d:  %s" % [i, q[3][i]]), i)
	_from.select(_from.item_count - 1)
	for c in _brief.get_children():
		c.queue_free()
	var about: Array = Briefs.of(q[2])
	if not about.is_empty():
		_brief.add_child(Pages.text(about[0], 30, Color.WHITE, 700))
		_brief.add_child(Pages.text(about[1], 18, Pages.GOLD, 700))
		_brief.add_child(Pages.text(about[2], 19, Color.WHITE, 700))
		_brief.add_child(Pages.text("YOUR MISSION", 15, Pages.GOLD, 700))
		_brief.add_child(Pages.text(about[3], 19, Color.WHITE, 700))
		_brief.add_child(Pages._gap(10))
	_won.visible = int(l.get("won", 0)) > 0 or float(Profile.data["bank"]) > 0.0
	_won.text = Words.of("Won %d times.  In your purse: %d gold złoty" % [int(l.get("won", 0)), int(Profile.data["bank"])])


func _level() -> Dictionary:
	return {"year": _chosen()[1], "level": _chosen()[2], "stage": _from.get_selected_id() if _from.visible and _from.item_count > 0 else 1, "difficulty": _hard.get_item_metadata(maxi(0, _hard.selected))}


func _host(c := {}) -> void:
	var e := Net.host_game()
	if e != "":
		_say(e)
		return
	Net.start_game(c)


func _join(ip: String, port: int) -> void:
	Net.typed_code = _code.text.strip_edges()
	var e := Net.join_game(ip, port)
	if e != "":
		_say(e)


func _show_hosts() -> void:
	for c in _list.get_children():
		c.queue_free()
	if Net.found_hosts.is_empty():
		var l := _text("Nobody yet. When somebody on this Wi-Fi opens their town, it shows here by itself.", 18)
		l.modulate = Color(1, 1, 1, 0.75)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(700, 0)
		_list.add_child(l)
		return
	for k: String in Net.found_hosts:
		var h: Dictionary = Net.found_hosts[k]
		var b := _button("Join %s's town   (%d here)" % [h["host"], h["players"]], _join.bind(h["ip"], h["port"]))
		b.disabled = not h["same"]
		_list.add_child(b)
		if h["busy"]:
			_list.add_child(_text("Their computer is loading the town. You can press it now: it lets you in as soon as they're there.", 16))
		if not h["same"]:
			_list.add_child(_text("A different version of the game: put the newest one on both computers.", 16))
		elif h["warned"] and not h["direct"]:
			var w := _text(Words.of(Net.cant_reach()), 16)
			w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			w.custom_minimum_size = Vector2(700, 0)
			_list.add_child(w)
		if h["code"]:
			_code.visible = true
