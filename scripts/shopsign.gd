extends "res://scripts/nametag.gd"
## The sign over somebody who sells things (asked: you had to know who they were): green, with a picture of what they have (food, weapons, armour, things to throw, medicine), and in words when you're
## nearer. You see it through walls from 70 m. The same pictures are on the small map (minimap.gd). Gold is where to go, red is an enemy, violet is what somebody dropped, green is a shop.
const GREEN := Color(0.16, 0.50, 0.24)
const SEEN := 70.0
const WHAT := {"food": "food", "arms": "weapons", "armour": "armour", "throw": "things to throw", "aid": "medicine"}
static var _pics := {}
var _near: Array = []
var _lv: Node


## What a shop sells, the most of it first: ["food", "arms", ...]
static func sells(lv: Node, k: String) -> Array:
	var n := {}
	for g: String in lv.SHOPS[k]["goods"]:
		var w := "aid" if g in ["aid", "herbs"] else ("arms" if lv._index(g) >= 0 or g == "ammo" else ("armour" if lv.ARMOUR.has(g) or g == "shield" else ("throw" if g in lv.TRAPS else ("food" if lv.FOOD.has(g) else ""))))
		if w != "":
			n[w] = int(n.get(w, 0)) + 1
	var out: Array = n.keys()
	out.sort_custom(func(a: String, b: String) -> bool: return n[a] > n[b])
	return out


func shop(lv: Node, k: String) -> void:
	_lv = lv
	var l := sells(lv, k)
	var y := 0.0
	var words: Array = l.slice(0, 3).map(func(w: String) -> String: return Words.of(WHAT[w]))
	for q: Array in [[str(lv.SHOPS[k]["name"]), 26, Color(1, 1, 1, 0.92)], [" · ".join(words), 38, Color(0.66, 1.0, 0.70)]]:
		var t := Label3D.new()
		t.text = Words.of(q[0])
		t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		t.font_size = q[1]
		t.outline_size = 13
		t.outline_modulate = Color(0.02, 0.05, 0.02, 0.9)
		t.modulate = q[2]
		t.offset = Vector2(0, y)
		_flat(t)
		_near.append(t)
		y += float(q[1]) * 1.25
	var n := mini(l.size(), 3)
	for i in n:
		var s := Sprite3D.new()
		s.texture = picture(l[i])
		s.offset = Vector2((i - (n - 1) * 0.5) * 80.0, y + 32.0)
		_flat(s)


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not visible:
		return
	var d := cam.global_position.distance_to(global_position)
	var k := clampf((SEEN - d) / 12.0, 0.0, 1.0) * clampf((d - 1.4) / 1.0, 0.0, 1.0) * unaimed(cam)
	if _lv.cut.playing or _lv.view["party"] or (Settings.has_arg("shots") and not Settings.has_arg("hud")):
		k = 0.0
	scale = Vector3.ONE * clampf(d / 9.0, 0.45, 5.0) * 1.55
	for p: Node3D in _parts:
		var a := k * (clampf((30.0 - d) / 6.0, 0.0, 1.0) if p in _near else 1.0)
		p.modulate.a = a
		if p is Label3D:
			p.outline_modulate.a = a * 0.9


static func _line(p: Vector2, a: Vector2, b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


## A round green badge, 72 across, with a picture in white
static func picture(what: String) -> Texture2D:
	if _pics.has(what):
		return _pics[what]
	var n := 72
	var im := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var ink := 0.0
			for q: Vector2 in [Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.75), Vector2(0.75, 0.75)]:          # (four looks at each dot: smooth edges)
				var p := (Vector2(x, y) + q) / n * 2.0 - Vector2.ONE
				var on := false
				match what:
					"food":                                # a bowl, with steam
						on = (p.y > 0.05 and Vector2(p.x, (p.y - 0.05) * 1.15).length() < 0.56) or (absf(p.y - 0.02) < 0.055 and absf(p.x) < 0.64) or (p.y > 0.5 and p.y < 0.60 and absf(p.x) < 0.28)
						for s: float in [-0.26, 0.0, 0.26]:
							on = on or (p.y > -0.56 and p.y < -0.14 and absf(p.x - s - 0.07 * sin(p.y * 13.0)) < 0.05)
					"arms":                                # two swords, crossed
						for s: float in [-1.0, 1.0]:
							var m := Vector2(p.x * s, p.y)
							on = on or _line(m, Vector2(-0.46, -0.52), Vector2(0.34, 0.36)) < 0.062 or _line(m, Vector2(0.10, 0.44), Vector2(0.44, 0.10)) < 0.05 or _line(m, Vector2(0.34, 0.36), Vector2(0.50, 0.53)) < 0.075
					"armour":                              # a shield
						on = p.y > -0.52 and p.y < 0.62 and absf(p.x) < (0.46 if p.y < 0.05 else 0.46 * sqrt(maxf(0.0, 1.0 - pow((p.y - 0.05) / 0.57, 2.0)))) and not (absf(p.x) < 0.045 or absf(p.y + 0.08) < 0.045)
					"throw":                               # a round bomb with its fuse alight
						on = (p - Vector2(-0.06, 0.16)).length() < 0.42 or _line(p, Vector2(0.18, -0.16), Vector2(0.34, -0.36)) < 0.07 or (p - Vector2(0.43, -0.48)).length() < 0.11
					"aid":
						on = (absf(p.x) < 0.15 and absf(p.y) < 0.5) or (absf(p.y) < 0.15 and absf(p.x) < 0.5)
				ink += 0.25 * float(on)
			var r := (Vector2(x + 0.5, y + 0.5) / n * 2.0 - Vector2.ONE).length()
			var c := GREEN.lerp(Color(1, 1, 1), ink)
			c = c.lerp(Color(0.93, 1.0, 0.93), smoothstep(0.84, 0.88, r))
			c.a = 1.0 - smoothstep(0.94, 0.99, r)
			im.set_pixel(x, y, c)
	_pics[what] = ImageTexture.create_from_image(im)
	return _pics[what]
