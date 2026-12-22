extends Control
## What you see through the glass (asked): a telescope with a cross in it, or the army's red-dot sight. The plain guns have a notch and a post of their own (arms.gd _iron).
var arms: Node3D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_dt: float) -> void:
	var on: bool = arms != null and arms.glass() != ""
	if on or visible:
		visible = on
		queue_redraw()


func _draw() -> void:
	var what: String = arms.glass()
	if what == "":
		return
	var mid := size * 0.5
	var r := size.y * (0.44 if what == "scope" else 0.36)
	var dark := Color(0.0, 0.0, 0.0, 1.0 if what == "scope" else 0.62)
	var n := 72
	var far := size.length()
	for i in n:                                               # everything but the round piece in the middle
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		draw_colored_polygon(PackedVector2Array([mid + a * r, mid + b * r, mid + b * far, mid + a * far]), dark)
	draw_arc(mid, r, 0, TAU, 96, Color(0.02, 0.02, 0.025), 14.0, true)
	draw_arc(mid, r - 9.0, 0, TAU, 96, Color(0, 0, 0, 0.35), 8.0, true)
	if what == "scope":
		var ink := Color(0.02, 0.02, 0.02, 0.95)
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
			draw_line(mid + d * r * 0.30, mid + d * r, ink, 5.0)
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
			draw_line(mid + d * 5.0, mid + d * r * (0.30 if d != Vector2.UP else 1.0), ink, 1.6, true)
		for i in range(1, 4):
			draw_line(mid + Vector2(-7, r * 0.075 * i), mid + Vector2(7, r * 0.075 * i), ink, 1.6, true)
		draw_circle(mid, 1.8, Color(0.85, 0.1, 0.08))
		draw_string(get_theme_default_font(), mid + Vector2(r * 0.50, r * 0.62), "%d×" % roundi(arms.power()), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.05, 0.05, 0.05, 0.9))
	else:
		draw_circle(mid, 3.4, Color(1.0, 0.12, 0.08))
		draw_arc(mid, 22.0, 0, TAU, 40, Color(1.0, 0.12, 0.08, 0.85), 2.2, true)
