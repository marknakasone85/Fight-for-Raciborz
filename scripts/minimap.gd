extends Control
## The small map in the corner: the real streets, houses, water and woods round you, the way you're facing at the top. The gold diamond is where to go,
## red are enemies (a ring: he hasn't noticed you, and which way he's looking), blue your side, yellow your friends, green badges the shops (what they sell), violet dots what an enemy dropped, pale ones food. M makes it bigger.

const NEAR := 85.0               # metres from the middle to the edge
const FAR := 260.0

const Marks := preload("res://scripts/marks.gd")
var town: Node3D
var big := false
var _face := ColorRect.new()
var _mat := ShaderMaterial.new()
var _font: Font

const PAINT := "shader_type canvas_item;
uniform sampler2D p0 : filter_linear; uniform sampler2D p1 : filter_linear; uniform sampler2D p2 : filter_linear;
uniform sampler2D solid : filter_linear; uniform sampler2D water : filter_linear;
uniform bool old = false; uniform bool woods = false; uniform vec2 at; uniform float turn; uniform float reach; uniform float half_size; uniform float snow = 0.0; uniform bool flat_ = false;
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float r = length(q);
	vec2 d = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * q * reach;
	vec2 uv = (at + d) / (half_size * 2.0) + 0.5;
	vec3 a = texture(p0, uv).rgb; vec4 aa = texture(p0, uv);
	vec3 c = mix(vec3(0.33, 0.42, 0.25), vec3(0.72, 0.75, 0.80), snow);
	if (old) {
		c = mix(c, vec3(0.62, 0.56, 0.34), aa.b * (1.0 - snow)); c = mix(c, vec3(0.17, 0.27, 0.15), woods ? aa.a : 0.0);
		c = mix(c, vec3(0.74, 0.66, 0.50), smoothstep(0.25, 0.6, aa.r));
	} else {
		vec3 b = texture(p1, uv).rgb, e = texture(p2, uv).rgb;
		c = mix(c, vec3(0.62, 0.56, 0.34), b.g * (1.0 - snow)); c = mix(c, vec3(0.17, 0.27, 0.15), b.b); c = mix(c, vec3(0.52, 0.50, 0.45), e.g * 0.7);
		c = mix(c, vec3(0.80, 0.78, 0.72), max(b.r * 0.8, max(smoothstep(0.2, 0.6, a.r), smoothstep(0.2, 0.6, a.g)))); c = mix(c, vec3(0.72, 0.62, 0.46), a.b); c = mix(c, vec3(0.30, 0.22, 0.20), e.b);
	}
	c = mix(c, vec3(0.24, 0.42, 0.62), smoothstep(0.3, 0.6, texture(water, uv).r));
	c = mix(c, vec3(0.36, 0.20, 0.16), smoothstep(0.3, 0.6, texture(solid, uv).r) * (1.0 - smoothstep(0.3, 0.6, texture(water, uv).r)));          // (the sea on the made-up maps is \"solid\" too: nobody walks there)
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) c = vec3(0.12);
	float ring = smoothstep(0.955, 0.965, r);
	COLOR = flat_ ? vec4(c, 1.0) : vec4(mix(c, vec3(0.93, 0.90, 0.82), ring), (1.0 - smoothstep(0.985, 1.0, r)) * 0.93);          // (flat: the whole map, square, for atlas.gd)
}"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = get_theme_default_font()
	var sh := Shader.new()
	sh.code = PAINT
	_mat.shader = sh
	_face.material = _mat
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.show_behind_parent = true
	add_child(_face)
	_mat.set_shader_parameter("old", town.old_book != "")
	_mat.set_shader_parameter("woods", town.old_book != "" and town.old_book != "1241")          # (1241's picture has no woods in it)
	_mat.set_shader_parameter("half_size", town.half)
	var tex: Array = town.map_pictures()
	for i in tex.size():
		_mat.set_shader_parameter(["p0", "p1", "p2", "solid", "water"][i], tex[i])
	_size()


func _size() -> void:
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	var s := 560.0 if big else 216.0
	offset_right = -30.0
	offset_left = -30.0 - s
	offset_top = 66.0
	offset_bottom = 66.0 + s
	_face.position = Vector2.ZERO
	_face.size = Vector2(s, s)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_M and town.atlas == null:          # (on a free walk M is the map you can click on)
		big = not big
		_size()


func _process(_dt: float) -> void:
	var w: Node3D = town.walker
	_mat.set_shader_parameter("at", Vector2(w.global_position.x, w.global_position.z))
	_mat.set_shader_parameter("turn", _turn())
	_mat.set_shader_parameter("reach", FAR if big else NEAR)
	_mat.set_shader_parameter("snow", 1.0 if town.season == "winter" or town.year == 1241 else 0.0)
	queue_redraw()


## Which way is up: where you're looking (in a wagon or a car your head turns on its own)
func _turn() -> float:
	return -town.walker.cam.global_rotation.y


func _to(p: Vector3) -> Vector2:
	var d := Vector2(p.x - town.walker.global_position.x, p.z - town.walker.global_position.z).rotated(-_turn())
	return size * 0.5 + d / (FAR if big else NEAR) * size.x * 0.5


func _in(q: Vector2) -> bool:
	return q.distance_to(size * 0.5) < size.x * 0.5 - 6.0


func _draw() -> void:
	var mid := size * 0.5
	var lv: Node = town.level
	var k := 1.35 if big else 1.0
	if town.arboretum and town.arboretum.known and _in(_to(Vector3(town.arboretum.MIDDLE.x, 0, town.arboretum.MIDDLE.y)).lerp(mid, 0.35)):          # the maze, once you've seen it from the platform
		for h: Array in town.arboretum.plan()["walls"]:
			var a := _to(Vector3(h[0].x, 0, h[0].y))
			var b := _to(Vector3(h[1].x, 0, h[1].y))
			if _in(a) and _in(b):
				draw_line(a, b, Color(0.05, 0.16, 0.04), 2.4 if big else 1.8, true)
	if lv != null:
		for id: String in lv.SHOPS:
			var h: Dictionary = lv.SHOPS[id]
			var q := _to(Vector3(h["at"].x, 0, h["at"].y))
			if int(lv.view["stage"]) >= h["from"] and int(lv.view["stage"]) <= h["to"] and _in(q):
				var sells: Array = lv.Sign.sells(lv, id)               # the same green badges as over the seller's head (shopsign.gd)
				for i in mini(sells.size(), 2 if big else 1):
					var s := Vector2.ONE * 17.0 * k
					draw_texture_rect(lv.Sign.picture(sells[i]), Rect2(q - s * 0.5 + Vector2(i * s.x * 0.95, 0), s), false)
		for q: Array in lv.view.get("found", []):             # food for whoever finds it
			var at := _to(Vector3(q[2], 0, q[3]))
			if _in(at):
				draw_circle(at, 3.4 * k, Color(0.1, 0.08, 0.02))
				draw_circle(at, 2.4 * k, Color(0.86, 0.50, 1.0) if str(q[1]) == "ammo" or ":" in str(q[1]) else Color(1.0, 0.93, 0.72))
		for q: Array in lv.view.get("search", []):            # something to look into: near you, or all of them once you've read the notice board in an inn
			var at := _to(Vector3(q[2], 0, q[3]))
			if int(q[4]) == 0 and str(q[1]) == "relic":            # the thing hidden in this age: a gold star, at the edge when you've been told
				var away := Vector2(q[2], q[3]).distance_to(Vector2(town.walker.global_position.x, town.walker.global_position.z))
				if lv._told_where or away < 34.0:
					_star(at if _in(at) else mid + (at - mid).normalized() * (size.x * 0.5 - 9.0), 8.0 * k)
			elif int(q[4]) == 0 and _in(at) and (lv._told_where or Vector2(q[2], q[3]).distance_to(Vector2(town.walker.global_position.x, town.walker.global_position.z)) < 28.0):
				draw_rect(Rect2(at - Vector2.ONE * 4.0 * k, Vector2.ONE * 8.0 * k), Color(0.1, 0.08, 0.02))
				draw_rect(Rect2(at - Vector2.ONE * 2.8 * k, Vector2.ONE * 5.6 * k), Color(0.80, 0.52, 0.24))
		if lv.battery:                                        # the turrets of the train that's ours now
			for i in (lv.view.get("guns", []) as Array).size():
				if lv.battery.turret(i) >= 0 and _in(_to(lv.battery.place(i))):
					_cannon(_to(lv.battery.place(i)), k, float(lv.battery._yaw.get(i, 0.0)), int(lv.view["guns"][i][4]) == 1)
		for id: int in lv.fighters:
			var f: Node3D = lv.fighters[id]
			if not is_instance_valid(f) or f.down:
				continue
			var q := _to(f.global_position)
			if not _in(q):
				continue
			if f.kind == "fieldgun":                         # a cannon is a thing and not somebody to fight (asked): green, hollow until it's yours
				_cannon(q, 1.0 * k, (float(lv.battery._yaw.get(_gun_no(f), f.yaw)) if lv.battery else f.yaw), int(f.d["side"]) == 0)
			elif f.kind == "horse" or f.kind == "cart":
				draw_circle(q, 3.2 * k, Color(0.45, 0.28, 0.14))
			elif f.d["side"] == 1:
				if f.has_meta("calm"):                       # not yet: a ring, and what he can see
					var look := Vector2(-sin(f.yaw), -cos(f.yaw)).rotated(-_turn())
					var l := 30.0 / (FAR if big else NEAR) * size.x * 0.5
					draw_colored_polygon(PackedVector2Array([q, q + look.rotated(-0.7) * l, q + look * l * 1.1, q + look.rotated(0.7) * l]), Color(1.0, 0.75, 0.2, 0.28))
					draw_arc(q, 4.5 * k, 0, TAU, 14, Color(1.0, 0.35, 0.2), 2.0, true)
				else:
					draw_circle(q, 5.0 * k, Color(0.15, 0, 0))
					draw_circle(q, 3.8 * k, Color(1.0, 0.16, 0.12))
			else:
				draw_circle(q, 3.4 * k, Color(0.35, 0.65, 1.0) if f.d["how"] != "" else Color(0.94, 0.94, 0.90))
	if lv != null and lv.squads:                              # the groups' flags, theirs and yours: at the edge when they're further off, so that you know where they're coming from
		for id: int in lv.squads.banners:
			var f: Node3D = lv.fighters.get(id)
			if f == null or not is_instance_valid(f) or f.down:
				continue
			var q := _to(f.global_position)
			var inside := _in(q)
			if not inside:
				if f.global_position.distance_to(town.walker.global_position) > 260.0:
					continue
				q = mid + (q - mid).normalized() * (size.x * 0.5 - 15.0 * k)
			var w := (15.0 if inside else 12.0) * k
			var hue := Color(1.0, 0.20, 0.14) if int(f.d["side"]) == 1 else Color(0.40, 0.70, 1.0)
			draw_line(q, q + Vector2(0, -17.0 * k), Color(0.05, 0.04, 0.03), 3.4 * k)
			draw_rect(Rect2(q + Vector2(-1.6 * k, -19.0 * k), Vector2(w + 3.2 * k, w * 0.62 + 3.2 * k)), hue)
			draw_texture_rect(Marks.cloth(lv.squads.banners[id]), Rect2(q + Vector2(0, -17.4 * k), Vector2(w, w * 0.62)), false)
	for id: int in town.together.people:
		var q := _to(town.together.people[id].global_position)
		if _in(q):
			draw_circle(q, 5.5 * k, Color(0.1, 0.1, 0))
			draw_circle(q, 4.2 * k, Color(1.0, 0.95, 0.25))
	if lv != null and lv.screen != null:
		for m: Array in lv.screen.targets():                 # where to go: at the edge if it's further off
			var q := _to(m[0])
			if not _in(q):
				q = mid + (q - mid).normalized() * (size.x * 0.5 - 8.0)
			_diamond(q, (7.5 if m[3] else 5.5) * k * (1.0 + (0.18 * sin(Time.get_ticks_msec() * 0.006) if m[3] else 0.0)), m[2])
	draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -9) * k, mid + Vector2(6.5, 7) * k, mid + Vector2(0, 3.5) * k, mid + Vector2(-6.5, 7) * k]), Color(1, 1, 1))
	draw_polyline(PackedVector2Array([mid + Vector2(0, -9) * k, mid + Vector2(6.5, 7) * k, mid + Vector2(0, 3.5) * k, mid + Vector2(-6.5, 7) * k, mid + Vector2(0, -9) * k]), Color(0, 0, 0, 0.8), 1.5, true)
	var n := mid + Vector2(0, -1).rotated(-_turn()) * (size.x * 0.5 - 12.0)
	draw_circle(n, 8.0, Color(0, 0, 0, 0.55))
	draw_string(_font, n + Vector2(-5, 5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1))


func _gun_no(f: Node3D) -> int:
	var l: Array = town.level.view.get("guns", [])
	for i in l.size():
		if Vector2(f.global_position.x - l[i][0], f.global_position.z - l[i][1]).length() < 3.0:
			return i
	return -1


const GREEN := Color(0.40, 0.92, 0.46)
func _cannon(q: Vector2, k: float, yaw: float, ours: bool) -> void:
	var way := Vector2(-sin(yaw), -cos(yaw)).rotated(-_turn())
	var side := way.orthogonal()
	for o: Array in [[2.0, Color(0.02, 0.10, 0.04)], [0.0, GREEN]]:
		var w: float = o[0]
		draw_line(q - way * (5.0 * k + w), q + way * (9.5 * k + w), o[1], 3.6 * k + w * 1.4, true)
		for s: float in [-1.0, 1.0]:
			draw_line(q + side * s * 4.6 * k - way * (3.6 * k + w * 0.5), q + side * s * 4.6 * k + way * (3.6 * k + w * 0.5), o[1], 2.6 * k + w * 1.4, true)
	if not ours:
		draw_line(q - way * 3.4 * k, q + way * 8.0 * k, Color(0.03, 0.12, 0.05), 1.7 * k, true)


func _star(q: Vector2, r: float) -> void:
	for o: Array in [[r + 2.4, Color(0.08, 0.05, 0.0)], [r, Color(1.0, 0.84, 0.30)]]:
		var l := PackedVector2Array()
		for i in 10:
			l.append(q + Vector2.UP.rotated(TAU * i / 10.0) * (o[0] if i % 2 == 0 else o[0] * 0.48))
		draw_colored_polygon(l, o[1])


func _diamond(q: Vector2, r: float, c: Color) -> void:
	for o: Array in [[r + 2.0, Color(0, 0, 0, 0.85)], [r, c]]:
		draw_colored_polygon(PackedVector2Array([q + Vector2(0, -o[0]), q + Vector2(o[0], 0), q + Vector2(0, o[0]), q + Vector2(-o[0], 0)]), o[1])
