extends CanvasLayer
## What's on the screen: the real name of the street, which way you're facing, and the buttons.

const WAYS := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]

var town: Node3D
var _street := Label.new()
var _way := Label.new()
var _help := Label.new()
var _arm := Label.new()
var _fact := Label.new()
var _gold := Label.new()
var _next := 0.0


func _ready() -> void:
	for l: Label in [_street, _way, _help, _arm, _fact, _gold]:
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
	for q in [[_arm, 30, 800], [_fact, 17, 844], [_gold, 26, 28]]:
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
	var s := "W A S D  walk     Shift  run     Space  jump     click  use your weapon     mouse wheel or Q E  change it\nF  fly     H  hide this     Esc  free the mouse, again to quit\n"
	for i in town.PLACES.size():
		s += "\n%d  %s" % [i + 1, town.PLACES[i][0]]
	_help.text = s


func show_arm(w: Dictionary) -> void:
	_arm.text = "%s,  %d" % [w["name"], w["year"]]
	_fact.text = w["info"]


func gold(n: int) -> void:
	_gold.text = "%d gold złoty" % n


func toggle_help() -> void:
	_help.visible = not _help.visible


func _process(dt: float) -> void:
	_next -= dt
	if _next > 0.0:
		return
	_next = 0.25
	var p: Vector3 = town.walker.global_position
	var nm: String = town.street_at(p.x, p.z)
	if Vector2(p.x, p.z).length() < 48.0:
		nm = "Rynek"
	_street.text = nm if nm != "" else "Racibórz"
	var a := fposmod(-rad_to_deg(town.walker.rotation.y), 360.0)
	_way.text = "facing %s,  %d m above the sea" % [WAYS[int(roundf(a / 45.0)) % 8], int(p.y + town.head["h0"])]
