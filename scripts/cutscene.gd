extends CanvasLayer
## Between the stages (asked: lots of cut-scenes, with the history, the key people and the buildings): the camera flies over
## the real town while a few lines say what happened here. Space, Enter or a click goes on to the next picture, Esc skips them all. Each level gives its shots in CUTS.
## A shot: {"from": Vector3, "to": Vector3, "look": Vector3, "look2": Vector3 (optional), "secs": float, "title": "", "text": ""}

const Words := preload("res://scripts/data/words.gd")

signal done

var town: Node3D
var playing := false
var _cam := Camera3D.new()
var _lamp := OmniLight3D.new()
var _top := ColorRect.new()
var _bottom := ColorRect.new()
var _title := Label.new()
var _text := Label.new()
var _skip := Label.new()
var _stop := false                # Esc: all of it
var _next := false                # Space: on to the next picture
var _tween: Tween


func _ready() -> void:
	layer = 20
	visible = false
	for b: ColorRect in [_top, _bottom]:               # black bars above and below, like the cinema
		b.color = Color(0, 0, 0, 1)
		b.anchor_left = 0.0
		b.anchor_right = 1.0
		b.offset_left = 0.0
		b.offset_right = 0.0
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(b)
	_top.anchor_top = 0.0
	_top.anchor_bottom = 0.0
	_top.offset_top = 0.0
	_top.offset_bottom = 96.0
	_bottom.anchor_top = 1.0
	_bottom.anchor_bottom = 1.0
	_bottom.offset_top = -170.0
	_bottom.offset_bottom = 0.0
	for q: Array in [[_title, 34, -158.0], [_text, 21, -112.0], [_skip, 14, -26.0]]:
		var l: Label = q[0]
		l.add_theme_font_size_override("font_size", q[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = q[2]
		l.offset_bottom = q[2] + 100.0
		l.offset_left = 160
		l.offset_right = -160
		add_child(l)
	_title.modulate = Color(1.0, 0.92, 0.80)
	_text.modulate = Color(0.92, 0.92, 0.92)
	_skip.modulate = Color(1, 1, 1, 0.45)
	_skip.text = Words.of("Space: the next picture      Esc: skip them all")
	_cam.fov = 60.0
	_cam.far = 4000.0
	town.add_child(_cam)
	_lamp.light_energy = 1.1                           # (a close look at somebody, by night too)
	_lamp.light_color = Color(1.0, 0.90, 0.76)
	_lamp.omni_range = 7.0
	_lamp.position = Vector3(-0.7, 0.5, 0.0)
	_lamp.visible = false
	_cam.add_child(_lamp)


## Plays the shots one after another, then gives the camera back
func play(shots: Array) -> void:
	if shots.is_empty() or playing:
		done.emit()
		return
	playing = true
	_stop = false
	visible = true
	_skip.text = Words.of("Space: the next picture      Esc: skip them all")
	var w: Node3D = town.walker
	w.process_mode = Node.PROCESS_MODE_DISABLED
	var hud_on: bool = town.hud.visible
	town.hud.visible = false
	_cam.current = true
	for s: Dictionary in shots:
		if _stop:
			break
		_next = false
		await _shot(s)
		if s.has("then"):
			s["then"].call()
	_lamp.visible = false
	_cam.current = false
	w.cam.current = true
	w.process_mode = Node.PROCESS_MODE_INHERIT
	town.hud.visible = hud_on
	visible = false
	playing = false
	done.emit()


func _shot(s: Dictionary) -> void:
	var a: Vector3 = s["from"]
	var b: Vector3 = s["to"]
	var la: Vector3 = s["look"]
	var lb: Vector3 = s.get("look2", la)
	var secs: float = s.get("secs", 7.0)
	secs = maxf(secs * 1.1, 3.2 + Words.of(s.get("text", "")).length() * 0.056)          # (long enough to read: asked)
	if s.get("exact", false):
		secs = s["secs"]
	if s.has("begin"):                                      # a scene with actors (show.gd)
		s["begin"].call()
	_title.text = Words.of(s.get("title", ""))
	_text.text = Words.of(s.get("text", ""))
	_title.modulate.a = 0.0
	_text.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(_title, "modulate:a", 1.0, 0.8)
	fade.parallel().tween_property(_text, "modulate:a", 1.0, 1.2)
	var t := 0.0
	var them: Node3D = s["node"] if is_instance_valid(s.get("node")) else null                                 # "who": a close look at somebody in the level, wherever they stand (they may still be on their way over the Wi-Fi)
	while s.has("who") and them == null and t < 2.5 and not _stop and not _next:
		for f: Node3D in town.level.fighters.values():
			if is_instance_valid(f) and f.kind == s["who"]:
				them = f
		if them == null:
			await get_tree().process_frame
			t += get_process_delta_time()
	_lamp.visible = is_instance_valid(them)
	t = 0.0
	while t < secs and not _stop and not _next:
		var k := smoothstep(0.0, 1.0, t / secs)
		if is_instance_valid(them):                         # from the side, round to the front, and a little nearer
			var fwd := -Basis(Vector3.UP, them.yaw if "yaw" in them else them.rotation.y).z
			var side := fwd.cross(Vector3.UP)
			a = them.global_position + fwd * 3.3 + side * 1.7 + Vector3.UP * 1.35
			b = them.global_position + fwd * 2.3 - side * 0.55 + Vector3.UP * 1.72
			la = them.global_position + Vector3.UP * 1.55
			lb = la
		var l := la.lerp(lb, k)
		if s.has("cam"):
			var c: Array = s["cam"].call(t / secs)
			_cam.global_position = c[0]
			l = c[1]
		else:
			_cam.global_position = a.lerp(b, k)
		if _cam.global_position.distance_to(l) > 0.5:
			_cam.look_at(l, Vector3.UP)
		await get_tree().process_frame
		t += get_process_delta_time()


func _unhandled_input(e: InputEvent) -> void:
	if not playing:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		_stop = true
		get_viewport().set_input_as_handled()
	elif (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]) or (e is InputEventMouseButton and e.pressed):
		_next = true
		get_viewport().set_input_as_handled()
