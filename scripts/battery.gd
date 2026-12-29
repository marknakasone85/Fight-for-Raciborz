extends Node3D
## Cannon you take and then fire yourself (asked, 29 December 2026: "lead the men across the river, capture more cannon, then actually fire those cannon at enemy troops on the other side
## with explosive ball and grape shot"). /root/Town/Level/Battery on every computer. The guns are the level's "fieldgun" fighters; once they're ours the host puts them in
## view["guns"]: [[x, z, which way (radians), how far it turns either side, 1 when it can be fired], ...] (level_story.gd: "ours" in a step). They're green on the map then.
## F at one: you stand behind it, look, and it turns with you; the left button fires, 1 and 2 (or the wheel) choose the shot, the right button looks closer, F or S leaves it.
## A sixth thing in a gun's line: which of Bruno's turrets it is (bruno.gd, 1921): then you look out of its lid, and get down again where you got up.
## A ball flies to the place you're pointing at and goes off there; grapeshot is a wide swathe of iron, for whoever has got close. The host decides who's hit.
const Shot := preload("res://scripts/shot.gd")
const Words := preload("res://scripts/data/words.gd")
const Keys := preload("res://scripts/keys.gd")
const GREEN := Color(0.40, 0.92, 0.46)
const BACK := 2.75                 # how far behind the axle you stand
const LOAD := 4.2                  # seconds between two shots of one gun: stand by two of them and go from one to the other
const SHOTS := [{"name": "Explosive ball", "reach": 240.0, "wide": 9.0, "dmg": 210.0}, {"name": "Grapeshot", "reach": 95.0, "wide": 0.13, "dmg": 150.0}]

var level: Node
var town: Node3D
var at := -1                       # which gun I'm at
var kind := 0
var last := -99.0                  # the host: when somebody last fired one (seconds)
var fired := 0                     # (the tests count)
var hits := 0
var _yaw := {}                     # gun -> which way it's pointing, as you see it
var _to := {}                      # gun -> which way it should
var _full := {}                    # gun -> when it's loaded again (ms), on this computer
var _next := {}                    # the same, the host's
var _kick := {}
var _look_t := 0.0
var _near := 0.0
var _mark: MultiMeshInstance3D
var _ui: CanvasLayer
var _panel: Control
var _since := 0.0
var _from := Vector3.ZERO


func _ready() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 3
	_ui.visible = false
	add_child(_ui)
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.draw.connect(_draw_panel)
	_ui.add_child(_panel)


## The game's own time in ms: a gun doesn't get loaded while the game stands still (and the tests run ten times as fast as a clock)
var _clock := 0.0
func ms() -> int:
	return int(_clock * 1000.0)


func guns() -> Array:
	return level.view.get("guns", [])


## The gun itself: the fighter that stands there
func gun(i: int) -> Node3D:
	var l := guns()
	if i < 0 or i >= l.size():
		return null
	for id: int in level.fighters:
		var f: Node3D = level.fighters[id]
		if is_instance_valid(f) and f.kind == "fieldgun" and Vector2(f.global_position.x - l[i][0], f.global_position.z - l[i][1]).length() < 3.0:
			return f
	return null


## One of the armoured train's turrets, or -1
func turret(i: int) -> int:
	var q: Array = guns()[i]
	return int(q[5]) if q.size() > 5 and "bruno" in town.era and town.era.bruno != null else -1


## Where you go to get at it
func stand(i: int) -> Vector3:
	return town.era.bruno.side(turret(i)) if turret(i) >= 0 else place(i) + Basis(Vector3.UP, float(guns()[i][2])).z * 2.6


func place(i: int) -> Vector3:
	var q: Array = guns()[i]
	if turret(i) >= 0:
		return town.era.bruno.turret_at(turret(i))
	return Vector3(q[0], town.floor_at(q[0], q[1]), q[1])


## Which one I'm standing by, or -1
func near() -> int:
	var p: Vector3 = town.walker.global_position
	var l := guns()
	for i in l.size():
		if int(l[i][4]) == 1 and Vector2(p.x - l[i][0], p.z - l[i][1]).length() < (3.7 if turret(i) < 0 else 5.4) and town.walker.ride == "":
			return i
	return -1


func loaded(i: int) -> bool:
	return ms() >= int(_full.get(i, 0))


func man(i: int) -> void:
	if i < 0 or i >= guns().size() or level.down:
		return
	at = i
	_from = town.walker.global_position
	_since = 0.0
	_near = 0.0
	var w: CharacterBody3D = town.walker
	w.tied = true
	w.velocity = Vector3.ZERO
	w.arms.visible = false
	w.rotation.y = float(_yaw.get(i, guns()[i][2]))
	w._pitch = -0.04
	w.cam.rotation = Vector3(-0.04, 0, 0)
	Sfx.near("ready")


func leave() -> void:
	if at < 0:
		return
	var up := at < guns().size() and turret(at) >= 0
	at = -1
	var w: CharacterBody3D = town.walker
	w.tied = false
	if up or w.global_position.y > town.floor_at(w.global_position.x, w.global_position.z) + 1.5:          # down from the turret again
		w.place(_from + Vector3.UP * 0.05, w.rotation.y)
	w._was = Vector3.INF
	w.arms.visible = not level.view["party"]
	w.cam.fov = Settings.fov
	_clear_the_way(w.global_position, Vector3.FORWARD)


func _input(e: InputEvent) -> void:
	if at < 0 or town.hud.paused() or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			fire()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			choose(1 - kind)
		get_viewport().set_input_as_handled()


func choose(k: int) -> void:
	if k >= 0 and k < SHOTS.size() and k != kind:
		kind = k
		Sfx.near("reload", -3.0)


## The place you're pointing at: somebody, a wall, the ground, or as far as it goes
func aim() -> Vector3:
	var w: CharacterBody3D = town.walker
	var a: Vector3 = w.cam.global_position
	var look: Vector3 = -w.cam.global_basis.z
	var far: float = SHOTS[kind]["reach"]
	var q := PhysicsRayQueryParameters3D.create(a, a + look * (far + 20.0))
	q.collision_mask = 0xFFFFFFFF & ~16
	var not_: Array[RID] = [w.get_rid()]
	var g := gun(at)
	if g:
		not_.append(g.get_rid())
	if turret(at) >= 0:
		not_.append_array(town.era.bruno.rids())
	q.exclude = not_
	var r := town.get_world_3d().direct_space_state.intersect_ray(q)
	var flat := Vector3(look.x, 0, look.z).normalized()
	var o := place(at)
	var p: Vector3 = r["position"] if not r.is_empty() else o + flat * far
	var d := Vector2(p.x - o.x, p.z - o.z).length()
	if d < 13.0 or d > far:
		p = o + flat * clampf(d, 13.0, far)
	p.y = maxf(town.floor_at(p.x, p.z), town.river - 0.2) if r.is_empty() or r["collider"].has_method("heart") or d < 13.0 or d > far else maxf(p.y, town.river - 0.2)
	return p


func fire() -> void:
	if at < 0 or not loaded(at) or _since < 0.35:
		return
	var p := aim()
	_full[at] = ms() + int(LOAD * 1000.0)
	if level._host():
		_fire(1, at, p, kind)
	else:
		_c_fire.rpc_id(1, at, p, kind)


@rpc("any_peer", "call_remote", "reliable")
func _c_fire(i: int, p: Vector3, k: int) -> void:
	if not is_inside_tree():
		return
	var who := multiplayer.get_remote_sender_id()
	if level._ok(who) and not level._downs.has(who) and p.is_finite() and i >= 0 and i < guns().size() and k >= 0 and k < SHOTS.size() and level._near(who, Vector2(guns()[i][0], guns()[i][1]), 6.0) and town.together.often(who, "cannon", 3.0, 0.6):
		_fire(who, i, p, k)


## The host: it goes off
func _fire(who: int, i: int, p: Vector3, k: int) -> void:
	var now := ms()
	var q: Array = guns()[i]
	if int(q[4]) != 1 or now < int(_next.get(i, 0)) - 350 or level.view["party"]:
		return
	var o := place(i)
	var flat := Vector2(p.x - o.x, p.z - o.z)
	if flat.length() < 8.0 or flat.length() > float(SHOTS[k]["reach"]) + 12.0 or absf(p.y - o.y) > 90.0 or absf(angle_difference(atan2(-flat.x, -flat.y), float(q[2]))) > float(q[3]) + 0.2:
		return
	_next[i] = now + int(LOAD * 1000.0)
	last = now * 0.001
	fired += 1
	_shown(i, p, k)
	for id: int in town.together._here:
		_s_fired.rpc_id(id, i, p, k)
	var go: int = level._tries
	if k == 0:
		get_tree().create_timer(flight(muzzle(i, p), p), false, true).timeout.connect(func() -> void:
			if level._tries == go and not level.view["party"]:
				_burst(who, p))
	else:
		_grape(who, i, p)


static func flight(a: Vector3, b: Vector3) -> float:
	return clampf(a.distance_to(b) / 85.0, 0.25, 2.4)


func muzzle(i: int, p: Vector3) -> Vector3:
	var o := place(i)
	if turret(i) >= 0:
		return o + Vector3.UP * 0.50 + Vector3(p.x - o.x, 0, p.z - o.z).normalized() * 3.3
	return o + Vector3.UP * 1.15 + Vector3(p.x - o.x, 0, p.z - o.z).normalized() * 1.75


## Where it lands (the host). Nobody of ours is hurt by it: they know when to keep their heads down
func _burst(who: int, p: Vector3) -> void:
	level._boom(p)
	for id: int in town.together._here:
		level._s_boom.rpc_id(id, p)
	var wide: float = SHOTS[0]["wide"]
	for id: int in level.fighters.keys():
		if not level.fighters.has(id):
			continue
		var f: Node3D = level.fighters[id]
		if not _theirs(f):
			continue
		var d: float = f.global_position.distance_to(p)
		if d < wide:
			_hit(id, float(SHOTS[0]["dmg"]) * (1.0 - d / (wide * 1.35)), p.direction_to(f.global_position), who)
	level._anger(p, 40.0, 6.0, "")


func _grape(who: int, i: int, p: Vector3) -> void:
	var a := muzzle(i, p)
	var way := Vector2(p.x - a.x, p.z - a.z).normalized()
	for id: int in level.fighters.keys():
		if not level.fighters.has(id):
			continue
		var f: Node3D = level.fighters[id]
		if not _theirs(f):
			continue
		var h: Vector3 = f.heart()
		var to := Vector2(h.x - a.x, h.z - a.z)
		var d := to.length()
		if d < float(SHOTS[1]["reach"]) and absf(way.angle_to(to)) < float(SHOTS[1]["wide"]) + 0.9 / maxf(d, 3.0) and (level.sees(a + Vector3.UP * 0.35, h) or level.sees(a + Vector3.UP * 0.35, h + Vector3.UP * 0.5)):
			_hit(id, float(SHOTS[1]["dmg"]) * (1.15 - 0.75 * d / float(SHOTS[1]["reach"])), Vector3(to.x, 0, to.y).normalized(), who)


func _theirs(f: Node3D) -> bool:
	return is_instance_valid(f) and not f.down and int(f.d["side"]) == 1 and f.kind != "fieldgun"


func _hit(id: int, dmg: float, dir: Vector3, who: int) -> void:
	hits += 1
	if level.fighters[id].has_meta("calm"):
		level.fighters[id].remove_meta("calm")
	level._take(id, dmg, dir, who)


@rpc("authority", "call_remote", "reliable")
func _s_fired(i: int, p: Vector3, k: int) -> void:
	if is_inside_tree() and i >= 0 and i < guns().size() and p.is_finite() and k >= 0 and k < SHOTS.size():
		_shown(i, p, k)


## What everybody sees and hears: a white cloud, the gun jumping back, the ball in the air or the ground torn up in front of it
func _shown(i: int, p: Vector3, k: int) -> void:
	var a := muzzle(i, p)
	var way := (p - a).normalized()
	var flat := Vector3(way.x, 0, way.z).normalized()
	_to[i] = atan2(-way.x, -way.z)
	_kick[i] = 1.0
	_full[i] = maxi(int(_full.get(i, 0)), ms() + int(LOAD * 1000.0) - 200)
	level.sound("cannon", a, 2.0)
	var smoky := 4 if turret(i) < 0 else 1                   # (black powder, or not)
	for n in smoky:
		level.puff(a + flat * (0.6 + n * 1.3) + Vector3.UP * 0.1 * n, Color(0.90, 0.90, 0.87), 12)
	if town.fx != null:
		town.fx._flare(a, flat, 2.3)
	if town.walker.global_position.distance_to(a) < 14.0:
		town.walker.shake(0.55 if at == i else 0.3)
	if k == 1:
		for n in 16:
			var d := flat.rotated(Vector3.UP, randf_range(-1.0, 1.0) * float(SHOTS[1]["wide"]))
			var e := a + d * randf_range(35.0, float(SHOTS[1]["reach"]))
			e.y = maxf(town.floor_at(e.x, e.z), town.river)
			Shot.fire(town, a + d * 0.5, e, {"hit": true, "normal": Vector3.UP, "flash": 0.05, "col": Color(1.0, 0.75, 0.40)})
		return
	var b := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.15
	s.height = 0.30
	b.mesh = s
	b.material_override = Shot.glowing(Color(1.0, 0.45, 0.15)) if town.fx == null else null
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.05, 0.055)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.35, 0.08)
	m.emission_energy_multiplier = 1.4
	b.material_override = m
	town.add_child(b)
	b.global_position = a
	if town.fx != null:
		town.fx.attach_trail(b, "rocket")
	var t := b.create_tween()
	t.tween_method(func(q: float) -> void: b.global_position = arc(a, p, q), 0.0, 1.0, flight(a, p))
	t.tween_callback(b.queue_free)


static func arc(a: Vector3, b: Vector3, k: float) -> Vector3:
	return a.lerp(b, k) + Vector3.UP * (0.055 * a.distance_to(b) * 4.0 * k * (1.0 - k))


# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	_clock += dt
	if level == null or not level.is_inside_tree():
		return
	var l := guns()
	_look_t -= dt
	if _look_t <= 0.0:                                     # they're ours now, on every computer: nobody shoots at them, and they're green on the map
		_look_t = 0.4
		for i in l.size():
			var g := gun(i)
			if g and int(g.d["side"]) == 1:
				g.d = g.d.duplicate()
				g.d["side"] = 0
				g.remove_from_group("target")
	if l.is_empty() and not _yaw.is_empty():
		_yaw.clear()
		_to.clear()
		_full.clear()
		_next.clear()
		_kick.clear()
	if at >= 0 and (at >= l.size() or level.down or level.view["party"] or level.cut.playing or int(l[at][4]) != 1 or level.shop != ""):
		leave()
	if at >= 0:
		_at_it(dt, l[at])
	for i in l.size():
		var g := gun(i)
		if turret(i) >= 0:
			_yaw[i] = lerp_angle(float(_yaw.get(i, l[i][2])), float(_to.get(i, l[i][2])), minf(1.0, dt * (9.0 if at == i else 2.2)))
			_kick[i] = move_toward(float(_kick.get(i, 0.0)), 0.0, dt * 1.4)
			town.era.bruno.aim(turret(i), _yaw[i], _kick[i])
			continue
		if g == null or not is_instance_valid(g.machine):
			continue
		if not _yaw.has(i):
			_yaw[i] = g.yaw
		var to: float = _to.get(i, l[i][2]) if int(l[i][4]) == 1 else _yaw[i]
		_yaw[i] = lerp_angle(_yaw[i], to, minf(1.0, dt * (9.0 if at == i else 2.2)))
		_kick[i] = move_toward(float(_kick.get(i, 0.0)), 0.0, dt * 0.55)
		g.machine.global_rotation = Vector3(0, _yaw[i], 0)
		g.machine.global_position = g.global_position + Basis(Vector3.UP, _yaw[i]).z * 0.85 * pow(float(_kick[i]), 2.0)
	_ui.visible = at >= 0 and not town.hud.paused()
	if _ui.visible:
		_panel.queue_redraw()
	_show_mark()


func _at_it(dt: float, q: Array) -> void:
	_since += dt
	var w: CharacterBody3D = town.walker
	var still: bool = town.hud.paused()
	w.tied = true
	w.arms.visible = false
	if not still:
		var side := float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)) - float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))
		w.rotation.y += side * dt * 0.5
		if _since > 0.6 and (Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)):
			leave()
			return
	var off := clampf(angle_difference(float(q[2]), w.rotation.y), -float(q[3]), float(q[3]))
	w.rotation.y = float(q[2]) + off
	_to[at] = w.rotation.y
	var o := place(at)
	var p := o + Basis(Vector3.UP, float(_yaw.get(at, w.rotation.y))).z * BACK
	p.y = town.floor_at(p.x, p.z) + 0.02
	if turret(at) >= 0:                                    # head and shoulders out of the lid
		p = o + Basis(Vector3.UP, float(_yaw.get(at, w.rotation.y))).z * 0.30 + Vector3.UP * (1.52 - 1.66)
	w.global_position = w.global_position.lerp(p, minf(1.0, dt * 10.0))
	w.velocity = Vector3.ZERO
	w._was = Vector3.INF
	var close := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not still
	_near = move_toward(_near, 1.0 if close else 0.0, dt * 5.0)
	w.cam.fov = lerpf(Settings.fov, 26.0, smoothstep(0.0, 1.0, _near))
	_clear_the_way(w.global_position, -w.global_basis.z)


## Nobody walks about in front of a loaded gun: whoever only lives here isn't drawn between you and what you're looking at
func _clear_the_way(p: Vector3, way: Vector3) -> void:
	var t: Node = level.get_node_or_null("Townsfolk")
	if t == null:
		return
	for g: Object in t.groups:
		for f: Node3D in g.who:
			if is_instance_valid(f):
				var d := f.global_position - p
				d.y = 0.0
				f.visible = at < 0 or d.length() > 16.0 or (d.length() > 5.0 and way.dot(d.normalized()) < 0.5)


## Where it'll come down: a ring as wide as the blast, or the two edges of the swathe. Red when somebody's in it
func _show_mark() -> void:
	if _mark == null:
		if at < 0:
			return
		_mark = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var b := BoxMesh.new()
		b.size = Vector3.ONE
		mm.mesh = b
		mm.instance_count = 64
		_mark.multimesh = mm
		_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		town.add_child(_mark)
	_mark.visible = at >= 0
	if at < 0:
		return
	var p := aim()
	var hot := false
	var o := place(at)
	var flat := Vector3(p.x - o.x, 0, p.z - o.z).normalized()
	for id: int in level.fighters:
		var f: Node3D = level.fighters[id]
		if not _theirs(f):
			continue
		if kind == 0:
			hot = hot or f.global_position.distance_to(p) < float(SHOTS[0]["wide"]) * 0.9
		else:
			var to := Vector2(f.global_position.x - o.x, f.global_position.z - o.z)
			hot = hot or (to.length() < float(SHOTS[1]["reach"]) and absf(Vector2(flat.x, flat.z).angle_to(to)) < float(SHOTS[1]["wide"]))
	_mark.material_override = Shot.glowing(Color(1.0, 0.22, 0.12) if hot else Color(1.0, 0.80, 0.25))
	var big := clampf(o.distance_to(p) * 0.0075, 0.12, 1.1)
	for i in 64:
		var q: Vector3
		if kind == 0:
			var a := TAU * i / 56.0
			q = p + Vector3(cos(a), 0, sin(a)) * float(SHOTS[0]["wide"]) if i < 56 else p + Vector3((i - 59.5) * 0.35, 0, 0)
		else:
			big = 0.12 + 0.42 * (i / 2) / 32.0
			q = o + flat.rotated(Vector3.UP, float(SHOTS[1]["wide"]) * (1.0 if i % 2 == 0 else -1.0)) * lerpf(9.0, float(SHOTS[1]["reach"]), (i / 2) / 31.0)
		q.y = maxf(town.floor_at(q.x, q.z), town.river) + 0.10 + big * 0.35
		if kind == 0 and absf(q.y - p.y) > 3.5:
			q.y = p.y + 0.12
		_mark.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(big, big * 0.7, big)), q))


func _draw_panel() -> void:
	var font := _panel.get_theme_default_font()
	var mid := Vector2(_panel.size.x * 0.5, _panel.size.y)
	_panel.draw_arc(Vector2(mid.x, mid.y * 0.5), 5.0, 0, TAU, 20, Color(1, 1, 1, 0.85), 1.6, true)
	var b := StyleBoxFlat.new()
	b.bg_color = Color(0.04, 0.035, 0.03, 0.74)
	b.set_corner_radius_all(6)
	var o := Vector2(mid.x - 250, mid.y - 178)
	_panel.draw_style_box(b, Rect2(o, Vector2(500, 122)))
	for i in SHOTS.size():
		var r := Rect2(o + Vector2(10 + i * 243, 10), Vector2(237, 40))
		if i == kind:
			_panel.draw_rect(r, Color(1.0, 0.80, 0.22, 0.20))
			_panel.draw_rect(r, Keys.GOLD, false, 2.0)
		Keys.paint(_panel, font, r.position + Vector2(8, 8), [str(i + 1)], 24.0)
		_panel.draw_string(font, r.position + Vector2(42, 19), Words.of(SHOTS[i]["name"] if turret(at) < 0 else ["Shell", "Case shot"][i]), HORIZONTAL_ALIGNMENT_LEFT, 190, 17, Color(1, 1, 1))
		_panel.draw_string(font, r.position + Vector2(42, 34), "%d m" % int(SHOTS[i]["reach"]), HORIZONTAL_ALIGNMENT_LEFT, 190, 13, Color(1, 1, 1, 0.65))
	var left := clampf(float(int(_full.get(at, 0)) - ms()) / (LOAD * 1000.0), 0.0, 1.0)
	_panel.draw_rect(Rect2(o + Vector2(10, 58), Vector2(480, 18)), Color(1, 1, 1, 0.12))
	_panel.draw_rect(Rect2(o + Vector2(10, 58), Vector2(480 * (1.0 - left), 18)), Color(0.95, 0.60, 0.20) if left > 0.0 else GREEN)
	_panel.draw_string(font, o + Vector2(10, 72), Words.of("Loading") if left > 0.0 else Words.of("Ready"), HORIZONTAL_ALIGNMENT_CENTER, 480, 14, Color(0.05, 0.05, 0.05) if left <= 0.0 else Color(1, 1, 1))
	var x := o.x + 12
	for q: Array in [["left", "fire"], ["right", "look closer"], ["F", "step back"]]:
		Keys.paint(_panel, font, Vector2(x, o.y + 87), [q[0]], 22.0)
		x += Keys.wide(font, [q[0]], 22.0) + 8
		var s := Words.of(q[1])
		_panel.draw_string(font, Vector2(x, o.y + 104), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.9))
		x += font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 26
