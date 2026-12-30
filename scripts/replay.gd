extends Node3D
## How you went down (asked): the last seconds again, seen from behind whoever did it, the bullet's way to you in slow motion, and in words who, from how far, from which side and with what.
## /root/Town/Level/Replay, on every computer for itself: it remembers what went on round you (tick(), shot(), arrow(), acted()), level.gd hurt_me() says who hit you (struck()) and that you're down (show_it()).
## The people in it are puppets made for it; the real ones can't be seen meanwhile (alone they wait, with friends the fight goes on). Space or Esc ends it. Settings: "How you went down". In tests only with --replay.
const Fighter := preload("res://scripts/fighter.gd")
const Folk := preload("res://scripts/folk.gd")
const Marks := preload("res://scripts/marks.gd")
const Words := preload("res://scripts/data/words.gd")
const Arms := preload("res://scripts/arms.gd")
const Shot := preload("res://scripts/shot.gd")
const Person := preload("res://scripts/person.gd")
const KEEP := 6.0                      # how many seconds it remembers
const EVERY := 1.0 / 15.0
const FAR := 75.0
const BEFORE := 3.2                    # how much of it you see again
const RED := Color(1.0, 0.26, 0.18)

var level: Node
var town: Node3D
var playing := false
var cause := {}                        # who did it: {id, name, how, from, me, far, side, high, arm}
var words := ["", ""]                  # and in words
var _frames: Array = []                # [when, where I was, which way I looked, {who: [where, yaw, down]}]
var _shots: Array = []                 # [when, from, to, how it looks, secs (an arrow), whose]
var _acts: Array = []                  # [when, who, what]
var _booms: Array = []                 # [when, where]
var _hits: Array = []                  # [when, who, how much]
var _clock := 0.0
var _next := 0.0
var _ghosts := {}
var _me: Node3D
var _hidden: Array = []
var _cam := Camera3D.new()
var _ui := CanvasLayer.new()
var _big := Label.new()
var _small := Label.new()
var _rec := Label.new()
var _line := MeshInstance3D.new()
var _ball := MeshInstance3D.new()
var _name := Label3D.new()
var _you := Label3D.new()
var _run := 0                          # (each one its own number: an old one that's still waiting knows it's over)


func _ready() -> void:
	_cam.near = 0.08
	_cam.far = 1500.0
	add_child(_cam)
	_ui.layer = 6
	_ui.visible = false
	add_child(_ui)
	for top: bool in [true, false]:
		var b := ColorRect.new()
		b.color = Color(0, 0, 0, 0.92)
		b.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		b.offset_top = 0.0 if top else -128.0
		b.offset_bottom = 58.0 if top else 0.0
		_ui.add_child(b)
	for q: Array in [[_rec, 20, RED, 14.0, 46.0, true], [_big, 32, Color.WHITE, -118.0, -70.0, false], [_small, 20, Color(1.0, 0.88, 0.60), -68.0, -12.0, false]]:
		var l: Label = q[0]
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.set_anchors_preset(Control.PRESET_TOP_WIDE if q[5] else Control.PRESET_BOTTOM_WIDE)
		l.offset_top = q[3]
		l.offset_bottom = q[4]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", q[1])
		l.add_theme_color_override("font_color", q[2])
		_ui.add_child(l)
	for q: Array in [[_vow, 58, Color(1.0, 0.86, 0.50), 0.075, 0.185, 12], [_vow2, 26, Color(0.96, 0.95, 0.92), 0.18, 0.25, 8], [_quote, 22, Color(1.0, 0.90, 0.66), 0.835, 0.985, 6]]:
		var l: Label = q[0]
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.anchor_left = 0.08
		l.anchor_right = 0.92
		l.anchor_top = q[3]
		l.anchor_bottom = q[4]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", q[1])
		l.add_theme_color_override("font_color", q[2])
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		l.add_theme_constant_override("outline_size", q[5])
		l.visible = false
		_ui.add_child(l)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(RED, 0.55)
	m.no_depth_test = true
	m.disable_fog = true
	var box := BoxMesh.new()
	box.material = m
	_line.mesh = box
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ball := SphereMesh.new()
	ball.radius = 0.045
	ball.height = 0.09
	var hot := m.duplicate()
	hot.albedo_color = Color(1.0, 0.86, 0.50, 1.0)
	ball.material = hot
	_ball.mesh = ball
	for n: Label3D in [_name, _you]:
		n.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		n.no_depth_test = true
		n.fixed_size = true
		n.pixel_size = 0.0011
		n.font_size = 30
		n.outline_size = 10
	_name.modulate = Color(1.0, 0.50, 0.42)
	_you.text = Words.of("You")
	for n: Node3D in [_line, _ball, _name, _you]:
		n.visible = false
		add_child(n)


# ------------------------------------------------------------------ remembering
func on() -> bool:
	return bool(Profile.data.get("replay", true)) and (not (Settings.has_arg("test") or Settings.has_arg("shots")) or Settings.has_arg("replay"))


func _process(dt: float) -> void:
	if playing or level.down or not level._ready_:
		return
	_clock += dt
	if _clock < _next:
		return
	_next = _clock + EVERY
	var w: Node3D = town.walker
	var here: Vector3 = w.global_position
	var all := {}
	for id: int in level.fighters:
		var f: Node3D = level.fighters[id]
		if is_instance_valid(f) and (f.global_position.distance_to(here) < FAR or f.has_meta("perch") or f.global_position.y > here.y + 5.0):
			all[id] = [f.global_position, f.yaw, f.down, f.kind, f.folk.army]
	for p: int in town.together.people:
		var f: Node3D = town.together.people[p]
		if f.global_position.distance_to(here) < FAR:
			all[p] = [f.global_position, f.rotation.y, (level.view["downs"] as Array).has(p)]
	_frames.append([_clock, here, w.rotation.y, all])
	for l: Array in [_frames, _shots, _acts, _booms, _hits]:
		while not l.is_empty() and float(l[0][0]) < _clock - KEEP:
			l.pop_front()


func shot(a: Vector3, b: Vector3, o: Dictionary) -> void:
	if not playing and _shots.size() < 400:
		_shots.append([_clock, a, b, o, 0.0])


func arrow(a: Vector3, b: Vector3, secs: float) -> void:
	if not playing:
		_shots.append([_clock, a, b, {}, secs])


func acted(id: int, how: String) -> void:
	if not playing and _acts.size() < 400:
		_acts.append([_clock, id, how])


func boom(at: Vector3) -> void:
	if not playing:
		_booms.append([_clock, at])


## Something has hit me. `from` is where whoever did it stands (or where it went off)
func struck(from: Vector3, how: String, much: float) -> void:
	if playing:
		return
	var me: Vector3 = town.walker.global_position
	var id := 0
	var near := 3.5
	if how != "blast":
		for k: int in level.fighters:
			var f: Node3D = level.fighters[k]
			if is_instance_valid(f) and f.global_position.distance_to(from) < near:
				near = f.global_position.distance_to(from)
				id = k
		for i in range(_frames.size() - 1, maxi(-1, _frames.size() - 40), -1):          # (he may be gone himself by now: his arrow was still on its way)
			if id != 0:
				break
			for k: int in _frames[i][3]:
				if k < 0 and (_frames[i][3][k][0] as Vector3).distance_to(from) < near:
					id = k
		if id == 0:                                        # (team fights: another player)
			for p: int in town.together.people:
				if town.together.people[p].global_position.distance_to(from) < near:
					near = town.together.people[p].global_position.distance_to(from)
					id = p
	var nm := "Enemy"
	var arm := ""
	if how == "blast":
		nm = ""
	elif id < 0:
		var kind := _kind_of(id)
		nm = str(Marks.NAMES.get(kind[0] if kind[0] != "soldier" else "soldier/" + kind[1], "Enemy"))
		var i: int = preload("res://scripts/extras.gd").index(str(preload("res://scripts/finds.gd").CARRIED.get(kind[0], [""])[0]))
		var fits: Array = {"gun": ["shot", "auto"], "mg": ["auto"], "bow": ["bolt"]}.get(how, ["cut", "stab"])
		arm = str(Arms.LIST[i]["name"]) if i >= 0 and str(Arms.LIST[i]["kind"]) in fits else ""
	elif id > 0:
		nm = Net.player_name(id)
	var to := from - me
	var ahead: Vector3 = -town.walker.global_basis.z
	var a := rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)))
	cause = {"id": id, "name": nm, "how": how, "from": from, "me": me, "far": Vector2(to.x, to.z).length(), "side": "from the front" if absf(a) < 45.0 else ("from behind" if absf(a) > 135.0 else ("from the right" if a > 0.0 else "from the left")),
		"high": to.y > 4.0, "arm": arm, "t": _clock}
	_hits.append([_clock, nm, much])


## [what kind of enemy, which army], from the last time he was seen if he isn't there any more
func _kind_of(id: int) -> Array:
	if level.fighters.has(id) and is_instance_valid(level.fighters[id]):
		return [level.fighters[id].kind, level.fighters[id].folk.army]
	for i in range(_frames.size() - 1, -1, -1):
		if _frames[i][3].has(id):
			return [_frames[i][3][id][3], _frames[i][3][id][4]]
	return ["", ""]


## Who, how, from where: two lines
func tell() -> Array:
	if cause.is_empty():
		return ["You're down", "Somebody will help you up"]
	var nm := Words.of(str(cause["name"]))
	var big := Words.of("An explosion")
	match str(cause["how"]):
		"blast": pass
		"gun", "mg": big = Words.of("Shot by: %s" % cause["name"])
		"bow": big = Words.of("An arrow from: %s" % cause["name"])
		"gaze": big = Words.of("Its look was enough: %s" % cause["name"])
		"fire": big = Words.of("Burnt by: %s" % cause["name"])
		_: big = Words.of("Struck down by: %s" % cause["name"])
	var bits: Array = []
	if cause["arm"] != "":
		bits.append(Words.of(cause["arm"]))
	if float(cause["far"]) >= 3.0:
		bits.append(Words.of("%d m away" % roundi(cause["far"])))
	bits.append(Words.of(cause["side"]))
	if cause["high"]:
		bits.append(Words.of("from high up"))
	var before := {}
	for q: Array in _hits.slice(0, -1):
		if float(q[2]) >= 1.0:
			var k: String = Words.of(str(q[1])) if q[1] != "" else Words.of("An explosion")
			before[k] = float(before.get(k, 0.0)) + float(q[2])
	var line := "   ·   ".join(bits)
	if not before.is_empty():
		line += "\n" + Words.of("Before that:") + " " + ",  ".join(before.keys().slice(0, 3).map(func(k: String) -> String: return "%s −%d" % [k, roundi(before[k])]))
	return [big if nm != "" or cause["how"] == "blast" else Words.of("You're down"), line]


# ------------------------------------------------------------------ and again
func show_it() -> void:
	words = tell()
	if level.cut.playing or level.view["party"]:
		return
	var again_: bool = on() and not cause.is_empty() and _frames.size() >= 8
	if not again_ and not honours():
		return
	_run += 1
	var run := _run
	playing = true
	await get_tree().create_timer(0.75, false).timeout                # (you see yourself fall first)
	if run != _run or not is_inside_tree() or not level.down:
		playing = false
		return
	_skip = false
	if again_:
		await _play(run)
	if run == _run and honours():
		await _honour(run)
	if run == _run:
		stop()


# ------------------------------------------------------------------ and what it was for (asked: epic; data/honour.gd)
const Honour := preload("res://scripts/data/honour.gd")
var _skip := false
var _vow := Label.new()
var _vow2 := Label.new()
var _quote := Label.new()
var _env_was := {}
var _embers: CPUParticles3D
var _friend: Node3D
var _last_quote := ""
var _fell := 0                         # how often, in this stage: the first time it takes longer
var _fell_in := -1


func honours() -> bool:
	return not level.NAME in Honour.NOWHERE and (not (Settings.has_arg("test") or Settings.has_arg("shots")) or Settings.has_arg("replay"))


func _drain(on_: bool) -> void:
	var env: Environment = town._env.environment
	if on_ and _env_was.is_empty():
		_env_was = {"on": env.adjustment_enabled, "sat": env.adjustment_saturation, "con": env.adjustment_contrast, "bri": env.adjustment_brightness}
		env.adjustment_enabled = true
		create_tween().tween_property(env, "adjustment_saturation", 0.42, 0.8)
		env.adjustment_contrast = 1.16
	elif not on_ and not _env_was.is_empty():
		env.adjustment_enabled = _env_was["on"]
		env.adjustment_saturation = _env_was["sat"]
		env.adjustment_contrast = _env_was["con"]
		env.adjustment_brightness = _env_was["bri"]
		_env_was = {}


## You, falling slowly, sparks in the air; the words; and somebody who runs up and stands over you with the flag
func _honour(run: int) -> void:
	_skip = false
	for id: int in _ghosts:
		if is_instance_valid(_ghosts[id]):
			_ghosts[id].queue_free()
	_ghosts.clear()
	for n: Node3D in [_line, _ball, _name, _you]:
		n.visible = false
	if is_instance_valid(_me):
		_me.queue_free()
	if _fell_in != int(level.view["stage"]):
		_fell_in = int(level.view["stage"])
		_fell = 0
	_fell += 1
	var quiet: bool = level.NAME == "1943"
	var tale: bool = level.NAME in ["hunt", "beasts", "dragon", "brewery", "maze"]
	_hide_real()
	for k: String in level._signs:                             # (nobody's selling anything just now)
		if level._signs[k].visible:
			level._signs[k].visible = false
			_hidden.append(level._signs[k])
	_drain(true)
	var at: Vector3 = town.walker.global_position
	at.y = town.floor_at(at.x, at.z) if at.y < town.floor_at(at.x, at.z) + 4.0 else at.y
	var from: Vector3 = cause.get("from", at - town.walker.global_basis.z * 5.0)
	var fwd := Vector3(from.x - at.x, 0, from.z - at.z)          # he goes down facing them
	fwd = fwd.normalized() if fwd.length() > 0.4 else -town.walker.global_basis.z
	fwd = Vector3(fwd.x, 0, fwd.z).normalized()
	var eye := at + Vector3.UP * 1.2
	var best := -1.0
	for i in 12:                                             # with the most room round him for the camera, as near to that as can be
		var d := fwd.rotated(Vector3.UP, (i + 1) / 2 * 0.5 * (1.0 if i % 2 == 0 else -1.0))
		var room := _clear(eye, eye + d * 4.0).distance_to(eye) + 0.7 * _clear(eye, eye - d * 5.0).distance_to(eye) - 0.12 * i
		if room > best + 0.2:
			best = room
			fwd = d
	var side := fwd.cross(Vector3.UP)
	_me = Folk.new()
	_me.setup(Person.AGES.get(town.level_name, "today") if town.old_book == "" else "player", 3)
	add_child(_me)
	_me.global_position = at
	_me.rotation.y = atan2(-fwd.x, -fwd.z)
	if town.walker.arms.owned.size() > 0 and not (level.kit["arms"] as Array).is_empty() and str(Arms.LIST[town.walker.arms.now]["id"]) != "fists":
		_me.hold(str(Arms.LIST[town.walker.arms.now]["id"]))
	var kind: String = {"hunt": "trooper", "beasts": "trooper", "dragon": "trooper", "brewery": "trooper", "maze": "hajduk", "allotment": "trooper", "pocket": "trooper", "1943": "partisan", "1683": "hajduk"}.get(level.NAME, "")
	if kind == "":
		kind = str((preload("res://scripts/show.gd").SIDES.get(level.NAME, [["trooper"]]) as Array)[0][0])
	_friend = Fighter.new()
	_friend.setup(level, -900001, kind, at - fwd * 9.0, true)
	_friend.collision_layer = 0
	_friend.remove_from_group("target")
	add_child(_friend)
	_friend.set_physics_process(false)
	_friend.set_process(false)                               # (told where to be from here)
	_friend.carry_flag("pl")
	_friend.visible = false
	_embers = CPUParticles3D.new()
	_embers.amount = 60
	_embers.lifetime = 5.0
	_embers.preprocess = 3.0
	_embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_embers.emission_box_extents = Vector3(5, 0.3, 5)
	_embers.direction = Vector3(0.3, 1, 0.1)
	_embers.spread = 30.0
	_embers.gravity = Vector3(0.15, 0.22, 0.0)
	_embers.initial_velocity_min = 0.2
	_embers.initial_velocity_max = 0.7
	_embers.scale_amount_min = 0.5
	_embers.scale_amount_max = 1.3
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(1.0, 0.62, 0.25) if not quiet else Color(0.85, 0.85, 0.90)
	m.albedo_texture = preload("res://scripts/old_town.gd")._soft()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	_embers.mesh = q
	add_child(_embers)
	_embers.global_position = at + Vector3.UP * 0.2
	var said: Array = Honour.pick(level.NAME, town.year, _last_quote)
	_last_quote = said[0]
	var head: Array = Honour.QUIET if quiet else (Honour.MONSTERS if tale else [Honour.TITLE, Honour.UNDER])
	_vow.text = Words.of(head[0]).to_upper()
	_vow2.text = Words.of(head[1])
	_quote.text = "„" + Words.of(said[0]) + "”" + ("\n" + Words.of(said[1]) if said[1] != "" else "") if said[1] != "" else Words.of(said[0])
	for l: Label in [_vow, _vow2, _quote]:
		l.modulate.a = 0.0
		l.visible = true
	_big.text = ""
	_small.text = ""
	_rec.text = Words.of("Space: skip it")
	_ui.visible = true
	town.hud.visible = false
	level.screen.visible = false
	_cam.current = true
	_cam.fov = 52.0
	Sfx.near("doom", -3.0)
	if not quiet:
		Sfx.near("heart")
	var t := 0.0
	var fell := false
	var came := false
	var spoke := 0
	var hush := 2.5                                              # when the next line may be spoken
	var brisk := 1.0 if _fell <= 1 else 1.5                      # (not the first time: quicker)
	var secs := 10.5
	var low := _clear(eye, at + fwd * 2.7 + side * 1.0 + Vector3.UP * 0.55)
	var high := _clear(eye, at + fwd * 2.1 - side * 0.9 + Vector3.UP * 1.05)
	var last := _clear(eye, at + fwd * 3.4 - side * 0.9 + Vector3.UP * 0.42)
	var slow_ := not Net.is_online()
	while run == _run and is_inside_tree() and t < secs:
		var dt := get_process_delta_time() / maxf(Engine.time_scale, 0.05)
		t += dt * brisk
		if _skip:
			break
		if slow_:
			Engine.time_scale = 0.34 if t > 0.35 and t < 2.6 else 1.0
		if t > 0.45 and not fell:
			fell = true
			_me.fall(-fwd)
			Sfx.near("hurt", -5.0)
			level.bleed(at + Vector3.UP * 1.3, -fwd, 9)
		_friend.visible = t > 3.5
		if t > 3.5:                                             # he runs up, stops over you and turns to them
			var go := clampf((t - 3.5) / 1.6, 0.0, 1.0)
			var p := at - fwd * lerpf(8.0, 1.25, 1.0 - pow(1.0 - go, 1.6)) + side * 0.75
			p.y = town.floor_at(p.x, p.z) if at.y < town.floor_at(p.x, p.z) + 4.0 else at.y
			_friend.folk.pace = 5.2 * (1.0 - go) if go < 1.0 else 0.0
			_friend.global_position = p
			_friend.rotation.y = atan2(-fwd.x, -fwd.z)
			if is_instance_valid(_friend._sail):
				var see := _cam.global_position - _friend.global_position
				_friend._sail.global_rotation.y = atan2(see.x, see.z) + 0.25 * sin(t * 0.9)
			if go >= 1.0 and not came:
				came = true
				if not quiet:
					Sfx.near("horn", -9.0)
		var a := smoothstep(0.0, 2.6, t)
		var pos := low.lerp(high, a * 0.75) if t < 3.3 else low.lerp(high, 0.75).lerp(last, smoothstep(3.3, 5.0, t))
		var look := (at + Vector3.UP * lerpf(1.35, 0.35, smoothstep(0.6, 2.0, t))).lerp(at - fwd * 1.2 - side * 0.35 + Vector3.UP * 2.05, smoothstep(3.4, 5.1, t))
		pos += side * 0.25 * sin(t * 0.35)
		pos.y = maxf(pos.y, town.floor_at(pos.x, pos.z) + 0.28)
		_cam.global_position = pos
		if pos.distance_to(look) > 0.05:
			_cam.look_at(look)
		_cam.fov = lerpf(50.0, 62.0, smoothstep(3.3, 5.2, t))
		_vow.modulate.a = smoothstep(1.3, 2.3, t)
		_vow2.modulate.a = smoothstep(3.0, 4.0, t)
		_quote.modulate.a = smoothstep(5.4, 6.6, t)
		var lines_: Array = [[1.3, head[0]], [3.0, head[1]], [5.4, said[0]]]
		if spoke < 3 and t > float(lines_[spoke][0]) and not Sfx.voices.talking():
			Sfx.voices.say(lines_[spoke][1])
			hush = t + float(Sfx.voices.secs(lines_[spoke][1])) * brisk + 0.8
			secs = maxf(secs, hush + 0.6) if spoke == 2 else maxf(secs, hush + 4.0)
			spoke += 1
		await get_tree().process_frame
	Engine.time_scale = 1.0


func _tidy_honour() -> void:
	Engine.time_scale = 1.0
	_drain(false)
	for l: Label in [_vow, _vow2, _quote]:
		l.visible = false
	for n: Variant in [_friend, _embers]:
		if is_instance_valid(n):
			n.queue_free()
	_friend = null
	_embers = null


func stop() -> void:
	_run += 1
	if not playing:
		return
	playing = false
	if Sfx.voices.talking():
		Sfx.voices.hush()
	_tidy_honour()
	for id: int in _ghosts:
		if is_instance_valid(_ghosts[id]):
			_ghosts[id].queue_free()
	_ghosts.clear()
	if is_instance_valid(_me):
		_me.queue_free()
	_me = null
	for n: Variant in _hidden:
		if is_instance_valid(n):
			n.visible = true
			n.process_mode = Node.PROCESS_MODE_INHERIT
	_hidden.clear()
	for n: Node3D in [_line, _ball, _name, _you]:
		n.visible = false
	_ui.visible = false
	if _cam.current:
		_cam.current = false
		town.walker.cam.current = true
	town.hud.visible = true
	level.screen.visible = true
	_frames.clear()
	_shots.clear()
	_acts.clear()
	_booms.clear()
	_hits.clear()
	if level.down:
		level.screen.title("You're down", "")
		level.screen._title.text = words[0]
		level.screen._under.text = words[1]
		if level._host() and not Net.is_online() and level._downs.has(0):
			level._downs[0] = minf(float(level._downs[0]), 1.6)


func _input(e: InputEvent) -> void:
	if playing and _ui.visible and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER]:
		get_viewport().set_input_as_handled()
		if e.physical_keycode == KEY_ESCAPE:
			stop()
		_skip = true                                         # (space: on to the next bit)


## How it was at that moment: [where I was, my yaw, {who: [where, yaw, down]}], between two of the frames
func _at(t: float) -> Array:
	var i := 0
	while i < _frames.size() - 2 and float(_frames[i + 1][0]) < t:
		i += 1
	var a: Array = _frames[i]
	var b: Array = _frames[mini(i + 1, _frames.size() - 1)]
	var k := clampf((t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0)
	var all := {}
	for id: int in a[3]:
		var p: Array = a[3][id]
		var q: Array = b[3].get(id, p)
		all[id] = [(p[0] as Vector3).lerp(q[0], k), lerp_angle(p[1], q[1], k), q[2]]
	return [(a[1] as Vector3).lerp(b[1], k), lerp_angle(a[2], b[2], k), all]


func _make_people(first: Array, killer: int) -> void:
	var near: Array = first[2].keys()
	var me: Vector3 = cause["me"]
	near.sort_custom(func(a: int, b: int) -> bool: return first[2][a][0].distance_to(me) < first[2][b][0].distance_to(me))
	near = near.slice(0, 13)
	if killer != 0 and not near.has(killer) and first[2].has(killer):
		near.append(killer)
	for id: int in near:
		var g: Node3D
		if id < 0:
			var kind := _kind_of(id)
			if kind[0] in ["", "cart"]:
				continue
			g = Fighter.new()
			g.setup(level, id, kind[0], first[2][id][0], true)
			g.set_physics_process(false)
			g.collision_layer = 0
			g.remove_from_group("target")
		else:
			g = Folk.new()
			g.setup(Person.AGES.get(town.level_name, "today") if town.old_book == "" else "player", 3 + id % 7)
		add_child(g)
		g.global_position = first[2][id][0]
		if first[2][id][2]:
			g.visible = false                                  # (lying there already: the real one still does)
		_ghosts[id] = g
	_me = Folk.new()
	_me.setup(Person.AGES.get(town.level_name, "today") if town.old_book == "" else "player", 3)
	add_child(_me)
	_me.hold(str(Arms.LIST[town.walker.arms.now]["id"]) if town.walker.arms.owned.size() > 0 and str(Arms.LIST[town.walker.arms.now]["id"]) != "fists" and not (level.kit["arms"] as Array).is_empty() else "")


func _hide_real() -> void:
	var l: Array = town.together.people.values()
	for id: int in level.fighters:
		if is_instance_valid(level.fighters[id]) and not level.fighters[id].down:
			l.append(level.fighters[id])
	for n: Node3D in l:
		if n.visible:
			n.visible = false
			_hidden.append(n)
			if not Net.is_online():
				n.process_mode = Node.PROCESS_MODE_DISABLED


func _clear(from: Vector3, to: Vector3) -> Vector3:            # a place for the camera that isn't behind a wall
	var on_ := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, [town.walker.get_rid()]))
	return to if on_.is_empty() else from.lerp(on_["position"], 0.88)


func _play(run: int) -> void:
	var t1: float = cause["t"]
	var t := maxf(t1 - BEFORE, float(_frames[0][0]))
	var killer: int = cause["id"]
	var how: String = cause["how"]
	var first := _at(t)
	_make_people(first, killer)
	_hide_real()
	var far: float = cause["far"]
	var ranged: bool = how in ["gun", "mg", "bow", "gaze", "fire"] and far > 5.0
	var slow := 0.42                                            # the last bit, slowly: as long as the bullet's in the air
	if how == "bow":
		for q: Array in _shots:
			if float(q[4]) > 0.0 and absf(float(q[0]) + float(q[4]) - t1) < 0.25:
				slow = clampf(float(q[4]), 0.3, 1.4)
	var secs_slow := 1.7 if ranged else 1.3
	_rec.text = "●  " + Words.of("AGAIN") + "      " + Words.of("Space: skip it")
	_big.text = words[0]
	_small.text = words[1]
	_ui.visible = true
	town.hud.visible = false
	level.screen.visible = false
	_name.text = Words.of(str(cause["name"]) if how != "blast" else "An explosion") + ("\n%d m" % roundi(far) if far >= 3.0 else "")
	_cam.current = true
	var said := {}
	var seen_shots := 0
	while seen_shots < _shots.size() and float(_shots[seen_shots][0]) < t:
		seen_shots += 1
	var seen_acts := 0
	while seen_acts < _acts.size() and float(_acts[seen_acts][0]) < t:
		seen_acts += 1
	var from: Vector3 = cause["from"]
	var side_way := 1.0
	var over := 0.0
	var fell := false
	var start := t
	var was := {}
	while run == _run and is_inside_tree() and not _skip:
		var dt := get_process_delta_time()
		var k := clampf((t - (t1 - slow)) / slow, 0.0, 1.0)          # how far through the slow bit
		t += dt * (1.0 if k <= 0.0 else slow / secs_slow) if t < t1 else 0.0
		if t >= t1:
			over += dt
		var now := _at(minf(t, t1))
		for id: int in _ghosts:
			if not now[2].has(id) or not is_instance_valid(_ghosts[id]):
				continue
			var g: Node3D = _ghosts[id]
			var q: Array = now[2][id]
			var pace: float = Vector2(q[0].x - g.global_position.x, q[0].z - g.global_position.z).length() / maxf(dt, 0.001)
			was[id] = lerpf(float(was.get(id, 0.0)), minf(pace, 9.0), 0.3)
			g.global_position = q[0]
			if id < 0:
				g.yaw = q[1]
				g.speed_now = was[id]
			else:
				g.rotation.y = q[1]
				g.pace = was[id]
			if q[2] and not said.has(id):
				said[id] = true
				if id > 0 or g.beast == null:
					(g if id > 0 else g.folk).fall(Vector3.FORWARD)
		var mine: Vector3 = now[0]
		_me.pace = lerpf(_me.pace, minf(9.0, Vector2(mine.x - _me.global_position.x, mine.z - _me.global_position.z).length() / maxf(dt, 0.001)), 0.3) if t < t1 else 0.0
		_me.global_position = mine
		_me.rotation.y = now[1]
		while seen_shots < _shots.size() and float(_shots[seen_shots][0]) <= t:
			var q: Array = _shots[seen_shots]
			seen_shots += 1
			if float(q[0]) < t1 - 0.02 and float(q[4]) == 0.0:
				var o: Dictionary = q[3].duplicate()
				o["again"] = true
				Shot.fire(town, q[1], q[2], o)
		while seen_acts < _acts.size() and float(_acts[seen_acts][0]) <= t:
			var q: Array = _acts[seen_acts]
			seen_acts += 1
			if int(q[1]) < 0 and _ghosts.has(q[1]) and not said.has(q[1]) and not str(q[2]) in ["smoke"]:
				_ghosts[q[1]].act(q[2])
		# whoever did it, me, and the line between us
		var g: Node3D = _ghosts.get(killer)
		var body := from
		var eye := from + Vector3.UP * 1.4
		if is_instance_valid(g):
			body = g.global_position
			eye = g.muzzle() if killer < 0 else body + Vector3.UP * 1.4
		var chest := mine + Vector3.UP * 1.25
		var d := chest - eye
		var dir := d.normalized() if d.length() > 0.1 else Vector3.FORWARD
		var out := dir.cross(Vector3.UP).normalized() if absf(dir.y) < 0.98 else Vector3.RIGHT
		_name.visible = true
		_name.global_position = body + Vector3.UP * (1.1 if how == "blast" else 2.35 if not (is_instance_valid(g) and killer < 0 and g.kind in Fighter.WHEELS + ["robot"]) else 3.9)
		_you.visible = true
		_you.global_position = mine + Vector3.UP * (2.2 if over < 0.3 else 0.9)
		_line.visible = ranged or how == "blast"
		if _line.visible and d.length() > 0.3:
			var a := eye if how != "blast" else from + Vector3.UP * 0.2
			var wide := 0.007 + 0.0005 * a.distance_to(chest)
			_line.global_transform = Transform3D(Basis.looking_at(chest - a, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT).scaled_local(Vector3(wide, wide, a.distance_to(chest))), (a + chest) * 0.5)
		_ball.visible = (ranged and k > 0.0 and t < t1) or how == "blast"
		var at_ := eye.lerp(chest, k)
		_ball.global_position = at_ if how != "blast" else from + Vector3.UP * 0.15
		_ball.scale = Vector3.ONE * (1.0 if how != "blast" else 3.0 + 9.0 * k)
		# the camera
		var pos: Vector3
		var look := chest
		var fov := 58.0
		if ranged:
			var behind := eye - dir * 2.5 + out * 0.95 + Vector3.UP * 0.55
			behind = _clear(eye + Vector3.UP * 0.2, behind)
			if k <= 0.0:
				pos = behind
				fov = lerpf(58.0, clampf(rad_to_deg(2.0 * atan(5.5 / maxf(far, 1.0))), 20.0, 58.0), smoothstep(0.5, 2.2, t - start))
			else:                                                    # along with it, and past the last wall
				var ride := at_ - dir * 1.5 + out * 0.30 + Vector3.UP * 0.16
				var last := chest - dir * 3.0 + out * 1.3 + Vector3.UP * 0.55
				pos = behind.lerp(ride, smoothstep(0.0, 0.18, k)).lerp(_clear(chest, last), smoothstep(0.72, 1.0, k))
				fov = lerpf(clampf(rad_to_deg(2.0 * atan(5.5 / maxf(far, 1.0))), 20.0, 58.0), 60.0, smoothstep(0.0, 0.25, k))
		elif how == "blast":
			var away := Vector3(mine.x - from.x, 0, mine.z - from.z)
			away = away.normalized() if away.length() > 0.3 else Vector3.BACK
			pos = _clear(chest, chest + away * 3.4 + away.cross(Vector3.UP) * 2.6 + Vector3.UP * 1.8)
			look = chest.lerp(from + Vector3.UP * 0.5, 0.45)
		else:                                                        # hand to hand: from the side, slowly round
			var mid := (body + mine) * 0.5 + Vector3.UP * 1.15
			if t - start < 0.1:
				var a := _clear(mid, mid + out * 3.6 + Vector3.UP * 0.5)
				var b := _clear(mid, mid - out * 3.6 + Vector3.UP * 0.5)
				side_way = 1.0 if a.distance_to(mid) >= b.distance_to(mid) else -1.0
			var wide := 3.0 + clampf(body.distance_to(mine) * 0.45, 0.0, 7.0)
			pos = _clear(mid, mid + (out * side_way).rotated(Vector3.UP, 0.35 * (t - start) / BEFORE) * wide + Vector3.UP * 0.55)
			look = mid
		if t >= t1:
			if not fell:
				fell = true
				_me.fall(dir)
				Sfx.near("hurt", -6.0)
				if how == "blast":
					if level.town.fx != null:
						level.town.fx.blast(from)
			look = mine + Vector3.UP * lerpf(1.25, 0.45, smoothstep(0.0, 0.7, over))
			if ranged:
				pos = _clear(chest, chest - dir * 3.0 + out * 1.3 + Vector3.UP * 0.55)
		pos.y = maxf(pos.y, town.floor_at(pos.x, pos.z) + 0.35)
		_cam.global_position = pos
		if pos.distance_to(look) > 0.05:
			_cam.look_at(look)
		_cam.fov = fov
		if over > 1.5:
			return
		await get_tree().process_frame
