extends CanvasLayer
## The end of the whole story (asked: from the past to today; they suffer, and they keep their culture and traditions, and they win): one square, eight ages.
## The camera hangs over the Rynek while the town changes round it: each chapter is the real town of that year, loaded behind a picture of the last one, which then melts.
## Net.cfg {"level": "ages", "stage": chapter}: from the last feast (level_pocket.gd), the menu, or --level=ages --stage=N. The host turns the pages for everybody.
## Space: the next age. Esc: straight to today. At the end you're standing on the Rynek and can walk about.

const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const Pierogi := preload("res://scripts/pierogi.gd")
const C := Vector2(3.0, 33.0)                 # what the camera looks at: the middle of the square

## who: [kind, how many, "ring"/"row"/"march", where, how they stand, radius or which way]
const CHAPTERS := [
	{"year": 1241, "hour": "mist", "title": "The Mongols burned the country from end to end.", "text": "The castle held. The people came out, buried their dead, rang the bells and baked bread.",
		"who": [["man", 12, "ring", C, "enjoy", 7.0], ["woman", 12, "ring", C, "enjoy", 9.5], ["guard", 5, "row", Vector2(-8, 20), "cheer", 1.2]], "heap": true},
	{"year": 1683, "hour": "day", "title": "The Turks stood before Vienna.", "text": "King Jan Sobieski rode through here with his winged hussars. The town fed them, and they saved Europe.",
		"who": [["hussar", 7, "march", Vector2(15, 33), "", -1.25], ["man", 9, "row", Vector2(-4, 40), "cheer", 0.0], ["woman", 9, "row", Vector2(-4, 22), "enjoy", 3.14]], "sound": "horn"},
	{"year": 1794, "hour": "day", "title": "Three empires wiped Poland off the map.", "text": "Farmers set their scythes straight and stood up to cannon. You can take away a country. You can't take its language, its songs or its Christmas Eve.",
		"who": [["kosynier", 16, "march", Vector2(13, 32), "", -1.25], ["woman", 10, "row", Vector2(-4, 41), "cheer", 0.0]]},
	{"year": 1920, "hour": "day", "season": "summer", "title": "After a hundred and twenty-three years, Poland came back.", "text": "Then it had to be defended, by students, clerks and miners. The Red Army was stopped, and in Silesia people rose three times to be Polish.",
		"who": [["legion", 12, "march", Vector2(13, 32), "", -1.25], ["man", 10, "row", Vector2(-4, 41), "cheer", 0.0], ["woman", 10, "row", Vector2(-4, 22), "enjoy", 3.14]], "props": [["flag", Vector2(14, 18), 10.0]], "sound": "cheer"},
	{"year": 1945, "hour": "night", "season": "winter", "title": "Six years of war, and not a light in any window.", "text": "People who had lost everything came here from the east, with a cow, a clock and a holy picture. They lit a candle, and began again.",
		"who": [["man", 7, "ring", C, "", 4.0], ["woman", 9, "ring", C, "", 5.6], ["priest", 1, "ring", C, "", 1.5]], "props": [["ruin", Vector2(36, 52), 12.5], ["ruin", Vector2(32, 26), 12.0], ["ruin", Vector2(34, 8), 12.5], ["ruin", Vector2(44, -14), 14.0], ["fire", Vector2(17, 42)], ["heap", Vector2(17, 20), 0.5, 5.0], ["heap", Vector2(12, 46), 0.9, 4.0]], "candles": true, "dark": true, "sound": "faraway"},
	{"year": 1981, "hour": "dusk", "season": "winter", "title": "Tanks in the snow, and nothing in the shops.", "text": "On Christmas Eve they set one more place at the table, for whoever might come. Somebody always came.",
		"who": [["today", 9, "ring", C, "enjoy", 6.5], ["today_w", 9, "ring", C, "enjoy", 7.6], ["zomo", 7, "row", Vector2(-9, 46), "", 0.0]], "props": [["tree", Vector2(14, 20)]], "table": true},
	{"year": 1983, "hour": "day", "season": "summer", "title": "\"Be not afraid,\" said a Pole in white.", "text": "And after that they weren't. Six years later they voted, and an empire went home without a shot.",
		"who": [["pope", 1, "ring", C, "", 0.5], ["today", 14, "ring", C, "cheer", 7.5], ["today_w", 14, "ring", C, "cheer", 9.0], ["priest", 3, "ring", C, "", 3.5]], "props": [["flag", Vector2(12, 20), 10.0], ["flag", Vector2(-6, 38), 10.0]], "sound": "cheer"},
	{"year": 0, "title": "And today", "text": "They were burned out, crossed off the map, and told to speak something else. They're still here. The same bells, the same prayers, the same pierogi, and children running across the same square.",
		"who": [["today", 13, "ring", C, "enjoy", 7.0], ["today_w", 13, "ring", C, "enjoy", 8.6], ["today", 7, "run", C, "", 12.5]], "heap": true, "sound": "bell"},
]

var town: Node3D
var n := 0                            # which chapter, from 0
var over := false                     # the last one's finished: you can walk about
var _cam := Camera3D.new()
var _title := Label.new()
var _text := Label.new()
var _date := Label.new()
var _skip := Label.new()
var _bars: Array[ColorRect] = []
var _movers: Array = []               # [figure, direction or null, how fast, where it began]
var _next := false
var _to_end := false
static var _was := 1241               # the year on the screen last


static func chapter() -> int:
	return clampi(int(Settings.arg("stage", str(Net.cfg.get("stage", 1)))), 1, CHAPTERS.size()) - 1


static func on() -> bool:
	return str(Settings.arg("level", Net.cfg.get("level", ""))) == "ages"


func _ready() -> void:
	layer = 20
	n = chapter()
	var c: Dictionary = CHAPTERS[n]
	for i in 2:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		b.offset_top = 0.0 if i == 0 else -190.0
		b.offset_bottom = 84.0 if i == 0 else 0.0
		add_child(b)
		_bars.append(b)
	for q: Array in [[_title, 34, -176.0], [_text, 22, -126.0], [_skip, 14, -26.0]]:
		var l: Label = q[0]
		l.add_theme_font_size_override("font_size", q[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = q[2]
		l.offset_bottom = q[2] + 90.0
		l.offset_left = 170
		l.offset_right = -170
		add_child(l)
	_title.modulate = Color(1.0, 0.90, 0.70, 0.0)
	_text.modulate = Color(0.94, 0.94, 0.94, 0.0)
	_skip.modulate = Color(1, 1, 1, 0.4)
	_date.add_theme_font_size_override("font_size", 92)
	_date.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_date.add_theme_constant_override("outline_size", 14)
	_date.modulate = Color(1.0, 0.84, 0.42)
	_date.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_date.offset_top = 96.0
	_date.offset_bottom = 220.0
	_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_date)
	_title.text = Words.of(c["title"])
	_text.text = Words.of(c["text"])
	_skip.text = Words.of("Space: the next age.  Esc: today")
	_cam.fov = 58.0
	_cam.far = 4000.0
	town.add_child(_cam)
	town.hud.visible = false
	town.walker.process_mode = Node.PROCESS_MODE_DISABLED
	town.walker.arms.visible = false
	if c.has("season"):
		town.set_season(c["season"])
		if town.era and town.era.has_method("snowing"):
			town.era.snowing(c["season"] == "winter")
	if town.era and c.has("hour"):
		town.era.set_hour(c["hour"], 0.0)
	for q: Array in c.get("props", []):
		town.era.prop(q)
	_people(c)
	_cam.current = true
	if c.get("dark", false):                         # (no light in any window)
		town._walls.set_shader_parameter("night", 0.0)
	if Sfx.tunes:
		Sfx.prepare()
		Sfx.tunes.start("1983")
	_play(c)


func _people(c: Dictionary) -> void:
	for q: Array in c["who"]:
		var at: Vector2 = q[3]
		for i in int(q[1]):
			var p := at
			var turn := 0.0
			var way: Variant = null
			match q[2]:
				"ring":
					var a := TAU * i / float(q[1]) + float(q[5])
					var r: float = float(q[5]) + 0.7 * float(absi(hash([i, q[0]])) % 3)
					p = at + Vector2(cos(a), sin(a)) * r
					turn = atan2(p.x - at.x, p.y - at.y)
				"row":
					p = at + Vector2(i * 1.15, 0.25 * float(i % 2))
					turn = float(q[5])
				"march":                                 # two by two across the square
					var gap := 3.4 if q[0] == "hussar" else 1.5
					var d := Vector2(sin(float(q[5])), -cos(float(q[5]))) * 1.0
					p = at - d * gap * float(i / 2) + Vector2(-d.y, d.x) * (float(i % 2) * (2.2 if q[0] == "hussar" else 1.3))
					turn = atan2(-d.x, -d.y)
					way = d
				"run":                                   # children, round and round
					p = at + Vector2(cos(i * 0.32), sin(i * 0.32)) * float(q[5])
			var f := Folk.new()
			f.setup(q[0], absi(hash([i, q[0], c["year"]])) % 997)
			if q[0] in ["man", "woman", "today", "today_w"]:
				f.hold("")
			town.add_child(f)
			f.position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
			f.rotation.y = turn
			match q[4]:
				"enjoy":
					if i % 4 == 0:
						f.state = "cheer"
					else:
						f.snack()
				"cheer":
					f.state = "cheer"
			if q[2] == "march":
				f.pace = 2.6 if q[0] == "hussar" else 1.35
				_movers.append([f, way, f.pace, 0.0])
			elif q[2] == "run":
				f.scale = Vector3.ONE * (0.58 + 0.05 * float(i % 3))
				f.pace = 3.3
				_movers.append([f, null, 3.3, i * 0.32])
			if c.get("candles", false):
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.66, 0.30)
				l.light_energy = 0.7
				l.omni_range = 3.2
				l.position = Vector3(0, 1.25, -0.45)
				var wick := MeshInstance3D.new()
				var ball := SphereMesh.new()
				ball.radius = 0.045
				ball.height = 0.16
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(2.4, 1.6, 0.7)
				ball.material = m
				wick.mesh = ball
				l.add_child(wick)
				l.visible = i % 2 == 0
				f.add_child(l)
	if c.get("heap", false):
		var h := Pierogi.heap()
		h.position = Vector3(C.x, town.floor_at(C.x, C.y), C.y)
		town.add_child(h)
	if c.get("table", false) and town.era:
		town.era.feast_at(C)


func _process(dt: float) -> void:
	for m: Array in _movers:
		var f: Node3D = m[0]
		if m[1] == null:
			m[3] = float(m[3]) + dt * float(m[2]) / 12.5
			var p := C + Vector2(cos(m[3]), sin(m[3])) * 12.5
			f.position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
			f.rotation.y = atan2(sin(m[3]), -cos(m[3]))
		else:
			var d: Vector2 = m[1]
			var p := Vector2(f.position.x, f.position.z) + d * float(m[2]) * dt
			f.position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)


## Where the camera is: k 0 to 8 through the whole of it, one long slow curve that never stops
func _look(k: float) -> void:
	var a := lerpf(-1.10, -0.62, k / 8.0)
	var r := lerpf(25.0, 20.0, k / 8.0)
	var p := C + Vector2(sin(a), -cos(a)) * r
	_cam.global_position = Vector3(p.x, town.height(C.x, C.y) + lerpf(7.6, 6.2, k / 8.0), p.y)
	_cam.look_at(Vector3(C.x + 4.0, town.height(C.x, C.y) + 3.4, C.y + 7.0))


func _play(c: Dictionary) -> void:
	var last := n == CHAPTERS.size() - 1
	var secs := 15.0 if last else 11.0
	if Settings.has_arg("quick"):
		secs = 2.5
	var one: float = Sfx.voices.secs(c["title"])                       # the headline out loud, then the rest of it
	var two: float = Sfx.voices.secs(c["text"])
	if one + two > 0.0:
		secs = maxf(secs, 1.6 + one + 0.5 + two + 1.6)
	var said := 0
	var year: int = c["year"] if c["year"] != 0 else int(Time.get_date_dict_from_system()["year"])
	var curtain := get_tree().root.get_node_or_null("AgesCurtain")
	var from := _was if curtain else year
	_was = year
	_look(n)
	_date.text = str(from)
	for i in 3:                                       # (let the new town draw itself behind the old picture)
		await get_tree().process_frame
	var t := 0.0
	var rung := false
	while t < secs and not _next and not _to_end:
		var dt := get_process_delta_time()
		t += dt
		if curtain:
			(curtain.get_child(0) as CanvasItem).modulate.a = 1.0 - smoothstep(0.1, 1.9, t)
			if t > 1.9:
				curtain.queue_free()
				curtain = null
		_date.text = str(int(lerpf(from, year, smoothstep(0.0, 1.8, t))))
		_title.modulate.a = smoothstep(1.2, 2.4, t)
		_text.modulate.a = smoothstep(3.0, 4.4, t)
		if said == 0 and t > 1.6:
			said = 1
			Sfx.voices.say(c["title"])
		elif said == 1 and t > 2.1 + one:
			said = 2
			Sfx.voices.say(c["text"])
		if t > 2.0 and not rung:
			rung = true
			if c.has("sound"):
				Sfx.near(c["sound"], -6.0)
		_look(n + minf(1.0, t / secs))
		await get_tree().process_frame
	Sfx.voices.hush()
	if curtain:
		curtain.queue_free()
	if last:
		await _finish()
	elif _host():
		_turn(CHAPTERS.size() if _to_end else n + 2)


func _host() -> bool:
	return not Net.is_online() or multiplayer.is_server()


## The next page: keep the last picture up while the next town's being built
func _turn(chapter_: int) -> void:
	var c: Dictionary = Net.cfg.duplicate()
	c["level"] = "ages"
	c["year"] = 0
	c["stage"] = chapter_
	for k: String in ["level", "stage", "year"]:
		Settings.args.erase(k)
	if Net.is_online():
		Net.start_game(c)
	else:
		Net.start_offline(c)


## (on every computer, whoever turned the page)
func _exit_tree() -> void:
	if over or not Net.in_game or str(Net.cfg.get("level", "")) != "ages":
		return
	var pic := _last
	if pic == null:
		return
	var root := get_tree().root
	var old := root.get_node_or_null("AgesCurtain")
	if old:
		old.free()
	var up := CanvasLayer.new()
	up.name = "AgesCurtain"
	up.layer = 19
	var r := TextureRect.new()
	r.texture = pic
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	up.add_child(r)
	root.add_child.call_deferred(up)


var _last: Texture2D
var _shot_at := 0.0
func _physics_process(dt: float) -> void:          # a picture of the town now and then, to melt from
	_shot_at -= dt
	if _shot_at <= 0.0 and not over and DisplayServer.get_name() != "headless":
		_shot_at = 0.8
		await RenderingServer.frame_post_draw
		if is_inside_tree():
			_last = ImageTexture.create_from_image(get_viewport().get_texture().get_image())


## The last card, then up over the roofs and down onto the square, and it's yours to walk about in
func _finish() -> void:
	Profile.reached("ages", 1)
	var fade := create_tween()
	for l: CanvasItem in [_title, _text, _date, _skip]:
		fade.parallel().tween_property(l, "modulate:a", 0.0, 1.0)
	await fade.finished
	_title.text = Words.of("The Fight for Racibórz")
	_text.text = Words.of("For everybody who stayed, and everybody who came home.")
	_title.add_theme_font_size_override("font_size", 46)
	_title.offset_top = -184.0
	_text.offset_top = -112.0
	fade = create_tween()
	fade.tween_property(_title, "modulate:a", 1.0, 1.5)
	fade.tween_property(_text, "modulate:a", 1.0, 1.5)
	var a := _cam.global_transform
	var up := Vector3(-70.0, 95.0, -78.0)
	var b := Transform3D(Basis.IDENTITY, up).looking_at(Vector3(20.0, 10.0, 40.0))
	var t := 0.0
	_next = false
	var secs := 14.0 if not Settings.has_arg("quick") else 2.0
	Sfx.near("peal")
	Sfx.near("triumph", -5.0)
	while t < secs and not _next:
		t += get_process_delta_time()
		_cam.global_transform = a.interpolate_with(b, smoothstep(0.0, 1.0, t / secs))
		await get_tree().process_frame
	over = true
	var w: Node3D = town.walker
	fade = create_tween()
	for l: CanvasItem in [_title, _text, _bars[0], _bars[1]]:
		fade.parallel().tween_property(l, "modulate:a", 0.0, 1.5)
	var p := C + Vector2(-14.0, -7.0)
	w.place(Vector3(p.x, town.floor_at(p.x, p.y) + 0.1, p.y), atan2(p.x - C.x, p.y - C.y))
	w.cam.current = true
	w.process_mode = Node.PROCESS_MODE_INHERIT
	w.arms.visible = true
	town.hud.visible = true
	town.hud.tell("The town's yours. Your house is on the west side of the Rynek, with everything you've brought home. The door's open.")
	await fade.finished
	visible = false


func _unhandled_input(e: InputEvent) -> void:
	if over or not (e is InputEventKey and e.pressed and not e.echo) or not _host():
		return
	if e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		_next = true
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_ESCAPE:
		_to_end = true
		_next = true
		get_viewport().set_input_as_handled()
