extends CanvasLayer
## What's on the screen: the real name of the street, which way you're facing, and the buttons.

const Words := preload("res://scripts/data/words.gd")
const WAYS := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]

var town: Node3D
var _street := Label.new()
var _way := Label.new()
var _help := Label.new()
var _arm := Label.new()
var _fact := Label.new()
var _gold := Label.new()
var _next := 0.0
var _with := Label.new()
var _menu := Control.new()
var _map: Control = preload("res://scripts/minimap.gd").new()


func _ready() -> void:
	for l: Label in [_street, _way, _help, _arm, _fact, _gold, _with]:
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 2)
		add_child(l)
	_street.position = Vector2(36, 26)
	_street.add_theme_font_size_override("font_size", 34)
	_way.position = Vector2(38, 72)
	_way.add_theme_font_size_override("font_size", 18)
	_help.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.offset_left = 38
	_help.offset_bottom = -24
	_help.offset_top = -24
	_help.add_theme_font_size_override("font_size", 17)
	for q in [[_arm, 30, 800], [_fact, 17, 844], [_gold, 26, 28], [_with, 18, 290]]:
		q[0].add_theme_font_size_override("font_size", q[1])
		q[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		q[0].set_anchors_preset(Control.PRESET_TOP_RIGHT)
		q[0].offset_left = -900
		q[0].offset_right = -36
		q[0].offset_top = q[2]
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
	var s := "W A S D or arrows  walk     Shift  run     Space  jump     click  use your weapon     mouse wheel or Q E  change it\nF  fly     M  bigger map     H  hide this     Esc  menu\n"
	var list: Array = town.places()
	for i in list.size():
		s += "\n%d  %s" % [i + 1, Words.of(list[i][0])]
	_help.text = s
	_map.town = town
	add_child(_map)
	_map.visible = not Settings.has_arg("shots") or Settings.has_arg("hud")
	_pause_menu()


func _pause_menu() -> void:
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.visible = false
	add_child(_menu)
	var dark := ColorRect.new()
	dark.color = Color(0, 0, 0, 0.55)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(dark)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.custom_minimum_size = Vector2(440, 0)
	box.add_theme_constant_override("separation", 14)
	_menu.add_child(box)
	for q in [["Back to the town", func() -> void: pause(false)], ["Leave, back to the first screen", func() -> void: Net.leave()], ["Quit", func() -> void: get_tree().quit()]]:
		var b := Button.new()
		b.text = q[0]
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(q[1])
		box.add_child(b)
	var tune := CheckBox.new()
	tune.text = "Music"
	tune.button_pressed = bool(Profile.data.get("music", true))
	tune.add_theme_font_size_override("font_size", 20)
	tune.toggled.connect(func(on: bool) -> void:
		Profile.data["music"] = on
		Profile.save())
	box.add_child(tune)
	if Net.is_host():
		var l := Label.new()
		l.text = "Friends on this Wi-Fi can see your town in their list." + ("  The code: " + Net.join_code if Net.join_code != "" else "")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 18)
		box.add_child(l)


func paused() -> bool:
	return _menu.visible


func pause(on: bool) -> void:
	_menu.visible = on
	town.walker.arms.firing = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED


func show_arm(w: Dictionary) -> void:
	_arm.text = "%s,  %d" % [Words.of(w["name"]), w["year"]]
	_fact.text = Words.of(w["info"])


## In a level there's nowhere to jump to and nothing to fly over
func for_level() -> void:
	_help.text = "W A S D or arrows  walk     Shift  run     Space  jump     left button  fight     right button  hold them off\nmouse wheel or Q E  another weapon     R  eat     F  talk, buy, use, ride\nG  set a trap     T  another trap     M  bigger map     H  hide this     Esc  menu"
	_help.offset_bottom = -78
	_help.offset_top = -78


## A line about something you've bought or read, on the free walk
func tell(text: String) -> void:
	_fact.text = Words.of(text)


func gold(n: int) -> void:
	_gold.text = Words.of("%d gold złoty" % n)


func toggle_help() -> void:
	_help.visible = not _help.visible


func _process(dt: float) -> void:
	_next -= dt
	if _next > 0.0:
		return
	_next = 0.25
	var say := ""
	if Net.is_online():
		var names := []
		for id: int in Net.players:
			if id != multiplayer.get_unique_id():
				names.append(Net.player_name(id))
		say = "with " + ", ".join(names) if names.size() > 0 else "nobody has joined yet"
		if Net.silence() > 3.0:
			say = "NO WORD FROM THE HOST for %d s" % int(Net.silence())
	if town.level == null and town.walker.ride == "car":
		say = "F  get out     W S  faster, slower     A D  steer     Shift  floor it"
	elif town.level == null and town.street_car() >= 0:
		say = "F  get into the car"
	elif town.rooms and town.rooms.hint() != "":
		say = town.rooms.hint()
	_with.text = say
	var p: Vector3 = town.walker.global_position
	var nm: String = town.street_at(p.x, p.z)
	if Vector2(p.x, p.z).length() < 48.0:
		nm = "Rynek"
	_street.text = str(nm if nm != "" else {"haiti": "Saint-Domingue", "volhynia": "Volhynia"}.get(town.map, "Racibórz")).replace("pl. Plac ", "pl. ")
	var a := fposmod(-rad_to_deg(town.walker.rotation.y), 360.0)
	_way.text = Words.of("facing %s,  %d m above the sea" % [WAYS[int(roundf(a / 45.0)) % 8], int(p.y + town.head["h0"])])
