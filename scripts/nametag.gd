extends Node3D
## A name over somebody's head (asked: where's the President of the United States?): their flag, their name, what they are. You see it through walls, so that you can find them,
## and it fades when you're close enough to shake hands or too far away to care. Who has one: TAGS (by kind); fighter.gd puts it on.

const Words := preload("res://scripts/data/words.gd")
const TAGS := {
	"hero": ["Karol Nawrocki", "President of Poland", "pl"], "leader": ["Hakeem Al-Marylandi", "President of the United States", "us"],
	"pmuk": ["Dominik Tarczyński", "Prime Minister of the United Kingdom", "gb"], "pmjp": ["Yoshi Nakasone", "Prime Minister of Japan", "jp"],
	"capois": ["François Capois", "General of the free army of Haiti", "ht"], "pope": ["John Paul II", "", "va"],
	"captain": ["The captain", "of the castle", "pl"], "chief": ["The Mongol chief", "", ""], "ataman": ["The ataman", "", ""], "pasha": ["The Pasha", "", ""], "kruk": ["\"Kruk\"", "the band's leader", ""], "colonel": ["The colonel", "", ""],
}
const FAR := 75.0
var who := ""
var foe := false
var big := 1.0                     # (in the big scenes: larger)
var _parts: Array[Node3D] = []


## Names and signs are gone while you look down the sights (asked: a clear sight picture)
static func unaimed(cam: Camera3D) -> float:
	var w := cam.get_parent()
	return 1.0 - clampf(w.arms.aim, 0.0, 1.0) if w and "arms" in w and w.arms and w.arms.visible else 1.0


static var _flags := {}


func setup(kind: String, foe_: bool) -> void:
	named(TAGS[kind], kind, foe_)


## [name, what they are, flag]
func named(q: Array, kind := "", foe_ := false) -> void:
	who = kind
	foe = foe_
	var y := 0.0
	for l: Array in [[q[1], 30, Color(1, 1, 1, 0.9)], [q[0], 46, Color(1.0, 0.45, 0.36) if foe else Color(1.0, 0.86, 0.42)]]:
		if str(l[0]) == "":
			continue
		var t := Label3D.new()
		t.text = Words.of(str(l[0]))
		t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		t.font_size = l[1]
		t.outline_size = 14
		t.outline_modulate = Color(0.02, 0.02, 0.03, 0.9)
		t.modulate = l[2]
		t.offset = Vector2(0, y)
		_flat(t)
		y += float(l[1]) * 1.25
	if q[2] != "":
		var s := Sprite3D.new()
		s.texture = flag(q[2])
		s.offset = Vector2(0, y + 18.0)
		_flat(s)


func _flat(s: GeometryInstance3D) -> void:
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = true
	s.shaded = false
	s.pixel_size = 0.0042
	s.render_priority = 8
	add_child(s)
	_parts.append(s)


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var d := cam.global_position.distance_to(global_position)
	visible = d < FAR and d > 1.6
	if not visible:
		return
	var k := clampf((FAR - d) / 12.0, 0.0, 1.0) * clampf((d - 1.6) / 1.2, 0.0, 1.0) * unaimed(cam)
	scale = Vector3.ONE * clampf(d / 9.0, 0.55, 3.4) * big          # (about as big on the screen from near and from far)
	for p: Node3D in _parts:
		p.modulate.a = k
		if p is Label3D:
			p.outline_modulate.a = k * 0.9


## A country's flag, painted: 96 by 60
static func flag(what: String) -> Texture2D:
	if _flags.has(what):
		return _flags[what]
	var w := 96
	var h := 60
	var im := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var white := Color(0.97, 0.97, 0.95)
	for y in h:
		for x in w:
			var u := (x + 0.5) / w
			var v := (y + 0.5) / h
			var c := white
			match what:
				"pl":
					c = white if v < 0.5 else Color(0.86, 0.08, 0.20)
				"us":
					c = Color(0.72, 0.10, 0.18) if int(v * 13.0) % 2 == 0 else white
					if u < 0.42 and v < 7.0 / 13.0:
						c = Color(0.13, 0.17, 0.42)
						var p := Vector2(fposmod(u / 0.42 * 6.0 + (0.5 if int(v * 13.0 / 7.0 * 5.0) % 2 == 1 else 0.0), 1.0) - 0.5, fposmod(v * 13.0 / 7.0 * 5.0, 1.0) - 0.5)
						if p.length() < 0.26:
							c = white
				"gb":
					c = Color(0.02, 0.13, 0.40)
					var p := Vector2((u - 0.5) * 1.6, v - 0.5)
					var a := absf(p.x * 0.53 - p.y * 0.848)
					var b := absf(p.x * 0.53 + p.y * 0.848)
					if minf(a, b) < 0.085:
						c = white
					if minf(a, b) < 0.030:
						c = Color(0.80, 0.07, 0.16)
					if minf(absf(p.x), absf(p.y)) < 0.165:
						c = white
					if minf(absf(p.x), absf(p.y)) < 0.098:
						c = Color(0.80, 0.07, 0.16)
				"jp":
					c = Color(0.76, 0.0, 0.16) if Vector2((u - 0.5) * 1.6, v - 0.5).length() < 0.30 else white
				"ht":
					c = Color(0.02, 0.14, 0.62) if v < 0.5 else Color(0.84, 0.06, 0.18)
				"va":
					c = Color(0.98, 0.84, 0.10) if u < 0.5 else white
			if x < 2 or y < 2 or x >= w - 2 or y >= h - 2:
				c = Color(0.05, 0.05, 0.06)
			im.set_pixel(x, y, c)
	_flags[what] = ImageTexture.create_from_image(im)
	return _flags[what]
