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
var _vow := Label.new()           # one hard line in the middle of the picture (oath.gd)
var _black := ColorRect.new()
var _focus := CameraAttributesPractical.new()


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
	_black.color = Color(0, 0, 0, 0)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	var wide := FontVariation.new()                        # capitals, set wide
	wide.base_font = _vow.get_theme_default_font()
	wide.spacing_glyph = 5
	wide.variation_embolden = 0.5
	_vow.add_theme_font_override("font", wide)
	_vow.add_theme_font_size_override("font_size", 35)
	_vow.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_vow.add_theme_constant_override("shadow_offset_x", 0)
	_vow.add_theme_constant_override("shadow_offset_y", 3)
	_vow.add_theme_constant_override("shadow_outline_size", 14)
	_vow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_vow.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vow.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	_vow.anchor_top = 0.795
	_vow.anchor_bottom = 0.795
	_vow.offset_top = -70
	_vow.offset_bottom = 70
	_vow.offset_left = 90
	_vow.offset_right = -90
	_vow.modulate = Color(0.96, 0.93, 0.88)
	add_child(_vow)
	_focus.dof_blur_far_transition = 1.4
	_focus.dof_blur_amount = 0.07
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
	Sfx.voices.hush()
	visible = true
	_skip.text = Words.of("Space: the next picture      Esc: skip them all")
	var w: Node3D = town.walker
	w.process_mode = Node.PROCESS_MODE_DISABLED
	w.cam.visible = false                                   # (your own hands with what's in them: they'd hang in the air where you stand)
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
	_vow.text = ""
	_black.color.a = 0.0
	_cam.fov = 60.0
	_cam.attributes = null
	_cam.current = false
	w.cam.current = true
	w.process_mode = Node.PROCESS_MODE_INHERIT
	w.cam.visible = true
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
	var line: String = s.get("vow", "") if s.get("vow", "") != "" else s.get("text", "")
	var lead := 0.75 if s.get("vow", "") != "" else 0.45                                # (a moment of picture, then the voice)
	if Sfx.voices.secs(line) > 0.0:
		secs = maxf(secs, lead + Sfx.voices.secs(line) + 0.8)
	if s.has("begin"):                                      # a scene with actors (show.gd)
		s["begin"].call()
	var vow: String = s.get("vow", "")
	_vow.text = Words.of(vow).to_upper()
	_vow.modulate.a = 0.0
	_cam.fov = s.get("fov", 60.0)
	_cam.attributes = _focus if s.has("dof") else null
	_focus.dof_blur_far_enabled = s.has("dof")
	_focus.dof_blur_far_distance = float(s.get("dof", 10.0)) + 0.35
	_top.offset_bottom = 96.0 if vow == "" else 118.0
	_bottom.offset_top = -170.0 if vow == "" else -118.0
	_black.color.a = 1.0 if vow != "" else 0.0
	if s.has("drum"):
		Sfx.near(s["drum"])
	if vow != "":                                           # out of the dark, the line a moment later, and gone before the next cut
		var v := create_tween()
		v.tween_property(_black, "color:a", 0.0, 0.7)
		v.parallel().tween_property(_vow, "modulate:a", 1.0, 0.5).set_delay(0.55)
		v.tween_interval(maxf(0.1, secs - 1.05 - 0.75))
		v.tween_property(_vow, "modulate:a", 0.0, 0.35)
		v.parallel().tween_property(_black, "color:a", 1.0, 0.35).set_delay(0.30)
		_tween = v
	_title.text = Words.of(s.get("title", ""))
	_text.text = Words.of(s.get("text", ""))
	var more := 17.0 * maxi(0, _text.get_line_count() - 2)          # (three lines or four: they ran into the words about Space)
	_title.offset_top = -158.0 - more * 1.6
	_text.offset_top = -112.0 - more * 1.6
	if vow == "":
		_bottom.offset_top = -170.0 - more * 1.6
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
	var said := false
	while t < secs and not _stop and not _next:
		if not said and t >= lead:
			said = true
			Sfx.voices.say(line)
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
	Sfx.voices.hush()
	if _tween and _tween.is_valid():
		_tween.kill()


func _unhandled_input(e: InputEvent) -> void:
	if not playing:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		_stop = true
		get_viewport().set_input_as_handled()
	elif (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]) or (e is InputEventMouseButton and e.pressed):
		_next = true
		get_viewport().set_input_as_handled()
