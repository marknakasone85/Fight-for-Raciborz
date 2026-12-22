extends Control
## Keys drawn as keys, and the mouse as a mouse with the button that's meant in gold. One of these shows `keys`; paint() draws them anywhere (the hud, the prompt, the shop).
## Names: "W", "Shift", "1–9"... and "left", "right", "wheel" for the mouse.

const Words := preload("res://scripts/data/words.gd")
const GOLD := Color(1.0, 0.80, 0.22)

var keys: Array = []
var high := 24.0


func _init(k: Array = [], h := 24.0) -> void:
	keys = k
	high = h
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	custom_minimum_size = Vector2(wide(get_theme_default_font(), keys, high), high)


func _draw() -> void:
	paint(self, get_theme_default_font(), Vector2(0, (size.y - high) * 0.5), keys, high)


static func _cap(font: Font, k: String, h: float) -> float:
	if k in ["left", "right", "wheel"]:
		return h * 0.78
	return maxf(h, font.get_string_size(Words.of(k), HORIZONTAL_ALIGNMENT_LEFT, -1, int(h * 0.62)).x + h * 0.55)


static func wide(font: Font, keys_: Array, h := 24.0) -> float:
	var w := 0.0
	for k: String in keys_:
		w += _cap(font, k, h) + 3.0
	return maxf(0.0, w - 3.0)


## Draws them from the top left corner `at`; says how wide they were
static func paint(on: CanvasItem, font: Font, at: Vector2, keys_: Array, h := 24.0, dim := 1.0) -> float:
	var x := at.x
	for k: String in keys_:
		var w := _cap(font, k, h)
		if k in ["left", "right", "wheel"]:
			_mouse(on, Rect2(x, at.y, w, h), k)
		else:
			var b := StyleBoxFlat.new()
			b.bg_color = Color(0.93, 0.91, 0.86, 0.95 * dim)
			b.border_color = Color(0.52, 0.49, 0.43, dim)
			b.border_width_bottom = 3
			b.set_corner_radius_all(int(h * 0.2))
			on.draw_style_box(b, Rect2(x, at.y, w, h))
			var fs := int(h * 0.62)
			on.draw_string(font, Vector2(x, at.y + h * 0.5 + fs * 0.30), Words.of(k), HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color(0.10, 0.09, 0.08, dim))
		x += w + 3.0
	return x - at.x - 3.0


static func _mouse(on: CanvasItem, r: Rect2, which: String) -> void:
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.93, 0.91, 0.86, 0.95)
	b.set_corner_radius_all(int(r.size.x * 0.45))
	on.draw_style_box(b, r)
	var c := r.position + Vector2(r.size.x * 0.5, 0)
	if which != "wheel":                                   # the button that's meant
		var g := StyleBoxFlat.new()
		g.bg_color = Color(0.86, 0.12, 0.14)
		if which == "left":
			g.corner_radius_top_left = int(r.size.x * 0.45)
		else:
			g.corner_radius_top_right = int(r.size.x * 0.45)
		on.draw_style_box(g, Rect2(r.position + Vector2(0 if which == "left" else r.size.x * 0.5, 0), Vector2(r.size.x * 0.5, r.size.y * 0.45)))
	on.draw_line(r.position + Vector2(0, r.size.y * 0.45), r.position + Vector2(r.size.x, r.size.y * 0.45), Color(0.3, 0.28, 0.25), 1.5)
	on.draw_line(c, c + Vector2(0, r.size.y * 0.45), Color(0.3, 0.28, 0.25), 1.5)
	on.draw_line(c + Vector2(0, r.size.y * 0.10), c + Vector2(0, r.size.y * 0.34), Color(0.86, 0.12, 0.14) if which == "wheel" else Color(0.3, 0.28, 0.25), 4.0 if which == "wheel" else 2.5)
