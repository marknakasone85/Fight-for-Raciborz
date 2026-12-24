extends Control
## The map for the free walks (asked: a map where you can click and go, with about twenty-five places, the country outside the town too). M or Tab opens it; it's open when a walk begins.
## Left the town, right the country to the east (the other map file: going there loads it). The pictures: tests/atlas_pictures.gd.

const Words := preload("res://scripts/data/words.gd")
const GOLD := Color(1.0, 0.80, 0.22)
## [map, name, x, z, which way you look (0 north, 90 east), a line about it]
const SPOTS := [
	["centre", "The Rynek", -6.0, 44.0, 0.0, "The market square, with the column of Our Lady of 1727 and the new trees and seats."],
	["centre", "St James's church", 22.0, -39.0, 80.0, "The Dominicans' old church on the Rynek. The door's open: go in."],
	["centre", "Church of the Assumption", 12.0, 104.0, 100.0, "The parish church, the oldest in the town. You can go in here too."],
	["centre", "Your house", -33.6, 28.8, -78.0, "On the west side of the Rynek. What you find and what you bring home from every age ends up here. Go in."],
	["centre", "ul. Długa", -128.0, 30.0, -68.0, "The street of shops, from the Rynek to the old town gate."],
	["centre", "The museum", -207.0, -122.0, -32.0, "In the old Dominican nuns' church, with the dukes' tombs and a mummy."],
	["centre", "The Zamkowy bridge", 172.0, -248.0, 25.0, "The bridge to the castle. It's blown up and saved in half of the levels."],
	["centre", "The Piast castle", 48.0, -392.0, 8.0, "The dukes' yard, the well, and the chapel of St Thomas, the pearl of Silesian Gothic. Its door is open: go in."],
	["centre", "The castle brewery", 44.5, -450.5, -30.0, "In the castle's north wing: copper kettles, open vats, and a bar. On record since 1567. Go in: F at the bar."],
	["centre", "The old open-air theatre", -34.4, -355.2, 75.0, "A forgotten little amphitheatre by the Oder, grown over."],
	["centre", "The station", 401.0, 241.0, 58.0, "The station as it is since 2024. The hall and the terrace are open."],
	["centre", "The prison tower", 38.0, 328.0, -58.0, "A tower of 1574 with four turrets, and a piece of the town wall."],
	["centre", "Park Roth: the concert shell", 0.0, 0.0, 0.0, "The round square with the twin towns' coats of arms, the stage, the pond and its fountains."],
	["centre", "The old hospital, ul. Bema", -38.0, 622.0, -140.0, "Red brick, empty windows. Nobody goes in after dark."],
	["centre", "The Strzecha", -690.0, -470.0, 65.0, "The house of culture on ul. Londzina, where Racibórz's Poles used to meet."],
	["centre", "The prison", -386.0, 1032.0, 194.0, "The gatehouse on ul. Eichendorffa. Here the townspeople stand in 1983."],
	["centre", "The water tower", -48.0, 1172.0, 116.0, "Eight sides of brick on ul. 1 Maja."],
	["centre", "St Nicholas's church, Stara Wieś", -664.0, -618.0, -43.0, "Red brick and one tall tower, from 1902. In the older levels there are only fields here."],
	["centre", "St John the Baptist's, Ostróg", 296.0, -616.0, -41.0, "The big church over the river, from the 1860s. Until then a much smaller one stood here."],
	["centre", "The Sacred Heart church", -826.0, 994.0, -122.0, "A round church with a dome and a square tower, from 1935: the newest of the big ones."],
	["east", "The long bridge over the Ulga canal", -545.0, -1265.0, 99.0, "The canal takes the Oder's floods round the town. In 1648 this is where it all begins."],
	["east", "Obora", -155.5, -1141.0, 120.0, "The forest quarter: the way to the arboretum and the springs."],
	["east", "The canal allotments", -500.0, 280.0, -135.0, "Huts, beans, and somebody's uncle."],
	["east", "The flooded gravel pits", -560.0, 560.0, 100.0, "Lakes where gravel was dug."],
	["east", "Brzezie: Sts Matthew and Matthias", 388.0, 778.0, 153.0, "The brick church on the hill, and the village round it."],
	["east", "The Widok hill", 1752.0, 1664.0, -58.0, "The best view of Racibórz there is."],
	["east", "The hedge maze", 466.0, -1916.0, 90.0, "In the arboretum. The platform in the middle shows you the way."],
	["east", "The zoo and the Shady Pond", 412.0, -1640.0, -50.0, "Goats, deer, and a pond under the oaks."],
	["east", "The toboggan run", 378.0, -1656.0, -118.0, "Down through the oaks of Obora."],
]
const BOX := 560.0
const LEFT := {"centre": Vector2(130, 118), "east": Vector2(910, 118)}
const HALF := {"centre": 1200.0, "east": 2000.0}
static var arrive := -1               # the place to stand at when the other map has loaded
var town: Node3D
var _over := -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	for m: String in LEFT:
		var t := TextureRect.new()
		t.texture = load("res://art/atlas_%s.jpg" % m)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = LEFT[m]
		t.size = Vector2(BOX, BOX)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(t)
	var pins := Pins.new()
	pins.atlas = self
	pins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pins)


func spot(i: int) -> Array:
	var q: Array = SPOTS[i].duplicate()
	if q[1].begins_with("Park Roth") and town.map == "centre":          # (it stands where town.gd puts it: from behind the seats)
		var k: Array = town.head["park"]["shell"]
		q[2] = k[0] + sin(k[2]) * 17.0
		q[3] = k[1] + cos(k[2]) * 17.0
		q[4] = -rad_to_deg(k[2])
	return q


## Where a place's pin is on the page: at its spot, or pushed a little aside when its neighbours stand too close (a line leads back)
var _pins: Array[Vector2] = []
func _pin(i: int) -> Vector2:
	if _pins.is_empty():
		for k in SPOTS.size():
			_pins.append(_spot_at(k))
		for turn in 60:
			for a in _pins.size():
				for b in range(a + 1, _pins.size()):
					var d := _pins[b] - _pins[a]
					if d.length() < 29.0:
						var push := (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * (29.5 - d.length()) * 0.5
						_pins[a] -= push
						_pins[b] += push
			for a in _pins.size():
				var o: Vector2 = LEFT[SPOTS[a][0]]
				_pins[a] = _pins[a].clamp(o + Vector2.ONE * 13.0, o + Vector2.ONE * (BOX - 13.0))
	return _pins[i]


func _spot_at(i: int) -> Vector2:
	var q: Array = SPOTS[i]
	var at := Vector2(q[2], q[3]) if not str(q[1]).begins_with("Park Roth") else Vector2(-172.0, 748.0)
	return LEFT[q[0]] + (at / (HALF[q[0]] * 2.0) + Vector2.ONE * 0.5) * BOX


func _row(i: int) -> Rect2:
	var first := 0
	while SPOTS[first][0] != SPOTS[i][0]:
		first += 1
	var n := i - first
	var tall := 10 if first == 0 else 5
	return Rect2(LEFT[SPOTS[i][0]].x + 284.0 * (n / tall), 688.0 + 17.5 * (n % tall), 280.0, 17.5)


func can(i: int) -> bool:
	return SPOTS[i][0] == town.map or not Net.is_online()          # (friends stay on the host's map)


func toggle(on := not visible) -> void:
	visible = on
	_over = -1
	town.walker.arms.firing = false
	if not Settings.has_arg("test") and not Settings.has_arg("shots"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	queue_redraw()


func go(i: int) -> void:
	if not can(i):
		return
	var q := spot(i)
	if q[0] != town.map:
		arrive = i
		toggle(false)
		Settings.args.erase("map")
		Net.start_offline({"map": q[0]})
		return
	town.walker.get_off()
	town.walker.flying = false
	town.walker.place(Vector3(q[2], town.floor_at(q[2], q[3]) + 0.3, q[3]), -deg_to_rad(q[4]))
	toggle(false)


func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var was := _over
		_over = -1
		for i in SPOTS.size():
			if e.position.distance_to(_pin(i)) < 15.0 or _row(i).has_point(e.position):
				_over = i
		if was != _over:
			queue_redraw()
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _over >= 0:
			go(_over)
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_M, KEY_TAB, KEY_ESCAPE, KEY_SPACE]:
		toggle(false)
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.04, 0.045, 0.96))
	draw_string(font, Vector2(130, 62), Words.of("Where would you like to go?"), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color.WHITE)
	draw_string(font, Vector2(130, 100), Words.of("RACIBÓRZ"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	draw_string(font, Vector2(910, 100), Words.of("EAST OF THE TOWN: OBORA, BRZEZIE, THE ULGA CANAL"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	draw_string(font, Vector2(910, 62), Words.of("Click a place. M or Esc: stay where you are"), HORIZONTAL_ALIGNMENT_RIGHT, BOX, 18, Color(1, 1, 1, 0.75))
	for m: String in LEFT:
		draw_rect(Rect2(LEFT[m] - Vector2.ONE * 3.0, Vector2.ONE * (BOX + 6.0)), GOLD if m == town.map else Color(1, 1, 1, 0.35), false, 3.0)


## The pins, over the pictures (the pictures lie behind this page's own drawing, but in front of its dark ground)
class Pins extends Control:
	var atlas: Control
	func _process(_dt: float) -> void:
		if atlas.visible:
			queue_redraw()
	func _draw() -> void:
		var font := get_theme_default_font()
		var W := preload("res://scripts/data/words.gd")
		for i in atlas.SPOTS.size():
			var true_: Vector2 = atlas._spot_at(i)
			if true_.distance_to(atlas._pin(i)) > 4.0:
				draw_line(true_, atlas._pin(i), Color(0, 0, 0, 0.7), 4.0, true)
				draw_line(true_, atlas._pin(i), Color(1, 1, 1), 2.0, true)
				draw_circle(true_, 3.0, Color(1, 1, 1))
		for i in atlas.SPOTS.size():
			var on: bool = i == atlas._over
			var ok: bool = atlas.can(i)
			var p: Vector2 = atlas._pin(i)
			var r := 15.0 if on else 11.5
			draw_circle(p + Vector2(0, 2), r + 2.0, Color(0, 0, 0, 0.55))
			draw_circle(p, r, (Color(0.86, 0.08, 0.16) if not on else Color(1.0, 0.80, 0.22)) if ok else Color(0.45, 0.45, 0.45))
			draw_arc(p, r, 0, TAU, 28, Color(1, 1, 1), 2.0, true)
			draw_string(font, p + Vector2(-14, 5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 28, 14 if not on else 17, Color(1, 1, 1) if not on else Color(0.1, 0.05, 0.02))
			var q: Rect2 = atlas._row(i)
			if on:
				draw_rect(q, Color(1.0, 0.80, 0.22, 0.22))
			draw_string(font, q.position + Vector2(0, 14), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_RIGHT, 22, 14, Color(1.0, 0.80, 0.22, 1.0 if ok else 0.4))
			draw_string(font, q.position + Vector2(30, 14), W.of(atlas.SPOTS[i][1]), HORIZONTAL_ALIGNMENT_LEFT, 250, 14, Color(1, 1, 1, 1.0 if ok else 0.4))
		if atlas.town.map in atlas.LEFT:                         # you, now
			var w: Node3D = atlas.town.walker
			var me: Vector2 = atlas.LEFT[atlas.town.map] + (Vector2(w.global_position.x, w.global_position.z) / (atlas.HALF[atlas.town.map] * 2.0) + Vector2.ONE * 0.5) * atlas.BOX
			var f := Vector2(-sin(w.rotation.y), -cos(w.rotation.y))
			var s := f.orthogonal()
			draw_colored_polygon(PackedVector2Array([me + f * 15.0, me - f * 9.0 + s * 9.0, me - f * 4.0, me - f * 9.0 - s * 9.0]), Color(1, 1, 1))
			draw_polyline(PackedVector2Array([me + f * 15.0, me - f * 9.0 + s * 9.0, me - f * 4.0, me - f * 9.0 - s * 9.0, me + f * 15.0]), Color(0.05, 0.05, 0.05), 2.0, true)
		if atlas._over >= 0:                                     # what it is, beside the pin
			var q: Array = atlas.SPOTS[atlas._over]
			var p: Vector2 = atlas._pin(atlas._over)
			var a := W.of(q[1])
			var b: String = W.of(q[5]) if atlas.can(atlas._over) else W.of("Only when you walk on your own: with friends you stay on this map.")
			var wide := clampf(maxf(font.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x, font.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x * 0.55), 190.0, 420.0)
			var tall := font.get_multiline_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, wide, 15).y
			var o := Vector2(p.x + 22.0 if p.x + 60.0 + wide < size.x - 20.0 else p.x - wide - 52.0, clampf(p.y - 30.0, 20.0, size.y - tall - 70.0))
			draw_rect(Rect2(o, Vector2(wide + 30.0, tall + 50.0)), Color(0.05, 0.04, 0.04, 0.95))
			draw_rect(Rect2(o, Vector2(4, tall + 50.0)), Color(1.0, 0.80, 0.22))
			draw_string(font, o + Vector2(16, 30), a, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(1.0, 0.80, 0.22))
			draw_multiline_string(font, o + Vector2(16, 53), b, HORIZONTAL_ALIGNMENT_LEFT, wide, 15, -1, Color(1, 1, 1))
