extends Node3D
## Builds the real Racibórz out of data/centre.bin (made by tools/build_map.py) and puts you in it.
## Metres everywhere: the Rynek is 0,0, x = east, z = south.

const Look := preload("res://scripts/battle/look.gd")
const Trees := preload("res://scripts/battle/props_trees.gd")
const Walker := preload("res://scripts/walker.gd")
const Hud := preload("res://scripts/hud.gd")
const Dummy := preload("res://scripts/dummy.gd")
const Together := preload("res://scripts/together.gd")
const Station := preload("res://scripts/station.gd")
const Prison := preload("res://scripts/prison.gd")
const Atlas := preload("res://scripts/atlas.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Ambience := preload("res://scripts/ambience.gd")
const Rynek := preload("res://scripts/rynek.gd")
const Fronts := preload("res://scripts/fronts.gd")
const Yards := preload("res://scripts/yards.gd")
const Ages := preload("res://scripts/ages.gd")
const Rooms := preload("res://scripts/rooms.gd")
const High := preload("res://scripts/highground.gd")
const Street := preload("res://scripts/street.gd")
const OldTown := preload("res://scripts/old_town.gd")
const Era1648 := preload("res://scripts/era_1648.gd")
## The ages with their own book of old houses (tools/old_town.py, tools/old_east.py): today's houses, streets and lamps are left out
const OLD_BOOKS := {1241: "1241", 1648: "1648", 1683: "1700", 1794: "1700", 1803: "haiti", 1943: "volhynia", 2003: "grom"}
## 1920 to 1945: today's map with the houses that stood before the war where the concrete blocks are now (tools/later_towns.py)
const HOUSE_BOOKS := {1920: "1920", 1921: "1920", 1945: "1920"}
const ERAS := {1683: ["Era1700", "res://scripts/era_1700.gd"], 1794: ["Era1700", "res://scripts/era_1700.gd"], 1920: ["WarTown", "res://scripts/era_1900.gd"], 1921: ["WarTown", "res://scripts/era_1900.gd"],
	1803: ["EraHaiti", "res://scripts/era_haiti.gd"], 1943: ["EraVolhynia", "res://scripts/era_volhynia.gd"], 2003: ["EraGrom", "res://scripts/era_grom.gd"], 1945: ["WarTown", "res://scripts/era_1900.gd"], 1981: ["WarTown", "res://scripts/era_1900.gd"], 2026: ["Wilds", "res://scripts/era_wilds.gd"], 1983: ["WarTown", "res://scripts/era_1900.gd"]}
const WarTown := preload("res://scripts/war_town.gd")
## The levels: name -> [the year it's played in, its script]. (Year 0 is today's town, to walk round.)
const LEVELS := {"fall": [2027, "res://scripts/level_fall.gd"], "allotment": [2027, "res://scripts/level_allotment.gd"], "1241": [1241, "res://scripts/level_1241.gd"],
	"1648": [1648, "res://scripts/level_1648.gd"], "maze": [1648, "res://scripts/level_maze.gd"], "1683": [1683, "res://scripts/level_1683.gd"], "1794": [1794, "res://scripts/level_1794.gd"],
	"haiti": [1803, "res://scripts/level_haiti.gd"], "1920": [1920, "res://scripts/level_1920.gd"], "1921": [1921, "res://scripts/level_1921.gd"], "1943": [1943, "res://scripts/level_1943.gd"], "1945": [1945, "res://scripts/level_1945.gd"], "1981": [1981, "res://scripts/level_1981.gd"], "1983": [1983, "res://scripts/level_1983.gd"], "grom": [2003, "res://scripts/level_grom.gd"],
	 "pocket": [2032, "res://scripts/level_pocket.gd"], "hunt": [2027, "res://scripts/level_hunt.gd"],
	"beasts": [2026, "res://scripts/level_beasts.gd"], "brewery": [2026, "res://scripts/level_brewery.gd"], "dragon": [2026, "res://scripts/level_dragon.gd"],
	"teams": [2027, "res://scripts/level_teams.gd"]}
const Grass := preload("res://scripts/grass.gd")

## Places to jump to: name, x, z, which way to look (degrees, 0 = north), up or down
const PLACES := [
	["The Rynek", -6.0, 44.0, 0.0], ["St James's church", 22.0, -4.0, -70.0], ["Church of the Assumption", 16.0, 128.0, -75.0],
	["ul. Długa", -274.0, -142.0, -37.0], ["The Zamkowy bridge", 172.0, -248.0, 25.0], ["The castle", 122.0, -417.0, -90.0],
	["The station", 392.0, 176.0, 160.0], ["Park Roth", -196.0, 748.0, -140.0], ["The old hospital, ul. Bema", -38.0, 622.0, -140.0],
]

var year := 0                    # 0 = today; 1241 = the Mongols; 2027 = today's town at war (phase 0)
var level_name := ""             # which of LEVELS is being played, if any
var map := "centre"              # which map book: "centre" (the town) or "east" (Obora, Brzezie, the Widok hill: phase 2), with --map=east
## Places to jump to in the eastern map (keys 1-9 there), in its own metres: it counts from x 2800, z 1200 of the town's
const EAST_PLACES := [
	["The long bridge over the Ulga canal", -545.0, -1265.0, 99.0], ["Obora", -155.5, -1141.0, 120.0], ["The canal allotments", -500.0, 280.0, -135.0],
	["The flooded gravel pits", -560.0, 560.0, 100.0], ["Brzezie, Sts Matthew and Matthias", 388.0, 778.0, 153.0], ["The Widok hill", 1777.0, 1689.0, -60.0],
	["The Ulga canal, south", -1100.0, 1300.0, 0.0], ["The arboretum: the hedge maze", 466.0, -1916.0, 90.0], ["The arboretum: the zoo and the Shady Pond", 408.0, -1636.0, -40.0],
]
var head := {}
var old := {}                    # what data/1241.bin (or 1648.bin) says
var house_book := ""             # "1920", in those years: `old` is then only what differs from today
var old_book := ""               # "1241" or "1648", in those ages
var era: Node3D                  # in a level: scripts/old_town.gd in 1241, scripts/war_town.gd in 2027
var atlas: Control               # the map you click on, on a free walk (atlas.gd)
var arboretum: Node3D            # on the eastern map (scripts/arboretum.gd)
var level: Node                  # the level being played, if any
var hgt := PackedFloat32Array()
var n := 0
var cell := 4.0
var half := 1200.0
var river := 0.0
var walker: Walker
var hud: Hud
var sun: DirectionalLight3D
var gold := 0
var halinka := Vector2.ZERO
var men: Array[Node3D] = []       # the straw men
var together := Together.new()
var _books := {}                 # map file -> [its bytes, where the numbers start]
var _env: WorldEnvironment
var fx: Node3D                    # fire, smoke, bullets, holes (fx.gd); null without a window
var _old_pic := -1
var _old_tex: Image
var _walls := ShaderMaterial.new()
var _roofs := ShaderMaterial.new()
var _pics: Array[Image] = []
var _noise: Texture2D


func _ready() -> void:
	get_tree().paused = false
	if Settings.has_arg("freeze"):          # (tests/badwifi.sh: a computer that stands still while it loads its first town)
		var secs := float(Settings.arg("freeze"))
		Settings.args.erase("freeze")
		OS.delay_msec(int(secs * 1000.0))
	var t0 := Time.get_ticks_msec()
	_tick_at = t0
	year = int(Net.cfg.get("year", 0))
	if Settings.has_arg("year"):
		year = int(Settings.arg("year"))
	level_name = str(Settings.arg("level", Net.cfg.get("level", "")))
	if Ages.on():                           # (the end of the story: ages.gd)
		year = Ages.CHAPTERS[Ages.chapter()]["year"]
	if not LEVELS.has(level_name):          # (just a year: its first level)
		level_name = ""
		for k: String in LEVELS:
			if LEVELS[k][0] == year and level_name == "":
				level_name = k
	if level_name != "":
		year = LEVELS[level_name][0]
	load("res://scripts/folk.gd").year = year
	if level_name != "":
		load("res://scripts/folk.gd").ahead(level_name, {"teams": ["eu"], "pocket": ["ru", "de", "eu", "kp"]}.get(level_name, ["ru", "de", "eu"]))          # (its people, before the fighting starts)
	map = str(Settings.arg("map", Net.cfg.get("map", "centre")))
	if not map in ["centre", "east"] or year == 1241 or ERAS.has(year):
		map = "centre"
	house_book = HOUSE_BOOKS.get(year, "")
	if level_name in ["beasts", "dragon"]:          # (the second hunt: the canal, the forest and the hill)
		map = "east"
	if year == 1648:                    # (phase 2 is played east of the town)
		map = "east"
	if year == 1803:                    # (the side quest: another island altogether, tools/haiti.py)
		map = "haiti"
	if year == 1943:                    # (Volhynia, tools/volhynia.py)
		map = "volhynia"
	if year == 2003:                    # (GROM's four missions, tools/grom.py)
		map = "grom"
	old_book = OLD_BOOKS.get(year, "")
	if DisplayServer.get_name() != "headless":
		fx = load("res://scripts/fx.gd").new()
		fx.town = self
		add_child(fx)
		_tick("fx")
	_read()
	_tick("_read()")
	_start_ground()
	_light()
	_tick("_light()")
	_ground()
	_tick("_ground()")
	_houses()
	_tick("_houses()")
	_water()
	_tick("_water()")
	_bridges()
	_tick("_bridges()")
	_plants()
	_tick("_plants()")
	if old_book == "":
		_rails()
		_huts()
		if map == "centre":
			_street_things()
	var marks := Landmarks.new()
	marks.town = self
	add_child(marks)
	marks.build()
	_tick("marks.build()")
	if old_book == "" and house_book == "" and not year in [1981, 1983]:
		var street := Street.new()
		street.name = "Street"
		street.town = self
		add_child(street)
		street.build()
	if year >= 2027:                    # today's town at war: the Fall, and 2032
		era = WarTown.new()
		era.name = "WarTown"
		era.town = self
		add_child(era)
		era.build()
		_tick("era.build()")
	elif ERAS.has(year):
		era = load(ERAS[year][1]).new()
		era.name = ERAS[year][0]
		era.town = self
		add_child(era)
		era.build()
		_tick("era.build()")
	elif year == 1241:
		era = OldTown.new()
		era.name = "OldTown"
		era.town = self
		add_child(era)
		era.build()
		_tick("era.build()")
	elif year == 1648:
		era = Era1648.new()
		era.name = "Era1648"
		era.town = self
		add_child(era)
		era.build()
		_tick("era.build()")
	if map == "east":                    # the arboretum in the Obora wood: today, and in 1648
		arboretum = preload("res://scripts/arboretum.gd").new()
		arboretum.name = "Arboretum"
		arboretum.town = self
		add_child(arboretum)
		arboretum.build()
		_tick("arboretum.build()")
	if not fresh.is_empty():
		var yards := Yards.new()
		yards.name = "Yards"
		yards.town = self
		add_child(yards)
		yards.build()
		_tick("yards.build()")
	if map == "centre" and old_book == "":
		var fronts := Fronts.new()
		fronts.name = "Fronts"
		fronts.town = self
		add_child(fronts)
		fronts.build()
		_tick("fronts.build()")
	if new_rynek():
		var station := Station.new()
		station.name = "Station"
		station.town = self
		add_child(station)
		station.build()
		_tick("station.build()")
		rynek = Rynek.new()
		rynek.name = "Rynek"
		rynek.town = self
		add_child(rynek)
		rynek.build()
		_tick("rynek.build()")
		if year == 0 and walk_season() in ["christmas", "newyear"]:
			var xmas := preload("res://scripts/christmas.gd").new()
			xmas.name = "Christmas"
			xmas.town = self
			add_child(xmas)
			xmas.build()
			_tick("christmas.build()")
	if map == "centre":
		rooms = Rooms.new()
		rooms.name = "Rooms"
		rooms.town = self
		add_child(rooms)
		rooms.build()
		_tick("rooms.build()")
		if High.stands(self):
			high = High.new()
			high.name = "High"
			high.town = self
			add_child(high)
			high.build()
			_tick("high.build()")
	together.name = "Together"
	together.town = self
	add_child(together)
	walker = Walker.new()
	walker.town = self
	add_child(walker)
	if year != 1241:
		var grass := Grass.new()
		grass.name = "Grass"
		grass.town = self
		add_child(grass)
	hud = Hud.new()
	hud.town = self
	add_child(hud)
	_tick("add_child(hud)")
	walker.arms.take(walker.arms.now)
	for p in [[-13, 30], [-9, 31], [-5, 32], [-14, 24], [10, 28]] if year == 0 and not Ages.on() and not walk_season() in ["christmas", "newyear"] else []:        # straw men on the Rynek to practise on
		var d := Dummy.new()
		d.town = self
		d.n = men.size()
		men.append(d)
		d.position = Vector3(p[0], height(p[0], p[1]), p[1])
		add_child(d)
	go_to(int(Settings.args.get("place", "0")))
	if year == 0 and level_name == "" and not Ages.on() and map in ["centre", "east"]:
		atlas = Atlas.new()
		atlas.town = self
		hud.add_child(atlas)
		if not Settings.has_arg("arm") and not Settings.has_arg("test"):
			walker.arms.visible = false                # (a walk, not a fight: the wheel or Q and E take something in your hand)
		if Atlas.arrive >= 0:
			var to := Atlas.arrive
			Atlas.arrive = -1
			atlas.go(to)
		elif not Settings.has_arg("test") and not Settings.has_arg("shots") and not Settings.has_arg("probe"):
			atlas.toggle(true)
	if level_name != "" and not Settings.has_arg("nolevel") and not Ages.on():
		level = load(LEVELS[level_name][1]).new()
		level.name = "Level"
		level.town = self
		add_child(level)
	if Net.is_online() and year == 0:              # side by side, not inside each other
		walker.global_position += Vector3(together.seat(multiplayer.get_unique_id()) * 1.4 - 2.1, 0, 1.5)
	if level == null or Settings.has_arg("season"):          # (for pictures: --season=winter; a level has set its own by now)
		set_season({"christmas": "bare", "newyear": "winter"}.get(walk_season(), walk_season()))
	if year == 0 and level == null and map == "centre" and not Ages.on() and walk_season() == "newyear":
		var ny := preload("res://scripts/newyear.gd").new()
		ny.name = "NewYear"
		ny.town = self
		add_child(ny)
		ny.build()
	if Ages.on():
		var ages := Ages.new()
		ages.name = "Ages"
		ages.town = self
		add_child(ages)
	elif level == null and Sfx.tunes:           # (a level starts its own)
		Sfx.tunes.start("")
	var amb := Ambience.new()
	amb.name = "Ambience"
	amb.town = self
	add_child(amb)
	print("TOWN ready in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_books.clear()
	if Settings.args.has("test") and Settings.args["test"] != "":
		var t: Node = load("res://tests/%s.gd" % Settings.args["test"].validate_filename()).new()
		t.town = self
		add_child(t)
	elif Settings.args.has("test"):
		_test()
	elif Settings.args.has("shots"):
		_shots(Settings.args["shots"])


var _tick_at := 0
func _tick(what: String) -> void:
	if Settings.has_arg("clock"):
		print("     clock: %s %d ms" % [what, Time.get_ticks_msec() - _tick_at])
	_tick_at = Time.get_ticks_msec()


func earn(n_: int) -> void:
	set_gold(gold + n_)


func set_gold(n_: int) -> void:
	gold = n_
	hud.gold(gold)


func start_place() -> Vector3:
	var p: Array = places()[0]
	return Vector3(p[1], height(p[1], p[2]) + 0.3, p[2])


## On the edge of the round square, near the pond but not in it, its face to the middle
func _shell_place() -> Array:
	var q: Array = head["park"]["square"]
	var a: float = q[2] + 1.05
	return [snappedf(q[0] + sin(a) * 13.4, 0.1), snappedf(q[1] + cos(a) * 13.4, 0.1), a + PI]


func places() -> Array:
	return PLACES if map == "centre" else EAST_PLACES


func go_to(i: int) -> void:
	var list := places()
	var p: Array = list[posmod(i, list.size())]
	walker.place(Vector3(p[1], height(p[1], p[2]) + 0.3, p[2]), -deg_to_rad(p[3]))


# ------------------------------------------------------------------ the map file
func _read() -> void:
	head = _open(map)
	if old_book == map:
		old = head
	elif old_book != "":
		old = _open(old_book)
	if map == "centre" and head.has("park"):          # the concert shell stands on the round square (the map file has the old guess)
		head["park"]["shell"] = _shell_place()
	if head.is_empty() or (old_book != "" and old.is_empty()):
		get_tree().quit(1)
		return
	if house_book != "":                 # (the chimneys, dormers and parapets of the houses that aren't there yet go with them)
		old = _open(house_book)
		if old.is_empty():
			get_tree().quit(1)
			return
		for k: String in ["stacks", "dormers", "parapets"]:
			head[k] = old[k]
	if (year == 0 or year >= 2026) and map in ["centre", "east"] and not Settings.has_arg("houses-2017"):          # (what has been built and pulled down since the houses were measured: tools/new_houses.py)
		fresh = _open(map + "_2026")
	n = int(head["n"])
	cell = head["cell"]
	half = head["half"]
	_walk_decks()
	hgt = _part("ground").to_float32_array()
	if new_rynek():
		Station.level_ground(self)
	if old_book != "":                   # (today's pictures of the streets aren't needed; the old one is read meanwhile)
		_old_pic = WorkerThreadPool.add_task(func() -> void:
			var im := picture("pic0", old_book)
			im.generate_mipmaps()
			_old_tex = im, false, "old ground")
	for i in 4 if old_book == "" else 0:
		var im := Image.new()
		im.load_png_from_buffer(_part("pic%d" % i))
		_pics.append(im)
	if map == "centre" and old_book == "":
		Prison.pave(self, _pics[0])
	if house_book != "":
		_pics[3] = solid_picture()
	if new_rynek():
		Fronts.mark(self, _pics[3])
	if not fresh.is_empty():
		_mark_fresh()
		Yards.mark(self)
		head["huts"] = (head["huts"] as Array).filter(func(h: Array) -> bool: return not built_since(h[0], h[1], 2.0))
	for w in head["water"]:
		if w["river"]:
			river = w["level"]
	_noise = Look.noise_texture()


func _open(book: String) -> Dictionary:
	var f := FileAccess.open("res://data/%s.bin" % book, FileAccess.READ)
	if f == null:
		push_error("data/%s.bin is missing: run  python3 -I tools/build_map.py" % book)
		return {}
	var b := f.get_buffer(f.get_length())
	var ln := b.decode_u32(4)
	_books[book] = [b, 8 + ln]
	return JSON.parse_string(b.slice(8, 8 + ln).get_string_from_utf8())


func _part(key: String, book := "") -> PackedByteArray:
	if book == "":
		book = map
	var t: Array = (head if book == map else (fresh if book == map + "_2026" else old))["toc"][key]
	var from: int = _books[book][1] + int(t[0])
	return (_books[book][0] as PackedByteArray).slice(from, from + int(t[1]))


## What has changed since 2017 (data/<map>_2026.bin, from 2026 on): "new" houses, "gone" ones, "skip" (which of the map's triangles to leave out)
var fresh := {}
var _since: Array = []                    # the new houses' outlines and the boxes round them
var _gone: Array = []
func _mark_fresh() -> void:
	var pic := _pics[3]
	var k: float = pic.get_width() / (2.0 * half)
	for what: String in ["gone", "new"]:
		for h: Variant in fresh[what]:
			var p := PackedVector2Array()
			for q: Array in (h["p"] if what == "new" else h):
				p.append(Vector2(q[0], q[1]))
			var r := Rect2(p[0], Vector2.ZERO)
			for q in p:
				r = r.expand(q)
			(_since if what == "new" else _gone).append([p, r])
			var on := Color.WHITE if what == "new" else Color.BLACK
			for j in range(maxi(0, int((r.position.y + half) * k) - 1), mini(pic.get_height(), int((r.end.y + half) * k) + 2)):
				for i in range(maxi(0, int((r.position.x + half) * k) - 1), mini(pic.get_width(), int((r.end.x + half) * k) + 2)):
					if Geometry2D.is_point_in_polygon(Vector2((i + 0.5) / k - half, (j + 0.5) / k - half), p):
						pic.set_pixel(i, j, on)


## Is there a house here that the map's trees, cars and lamps don't know about?
func built_since(x: float, z: float, more := 0.0) -> bool:
	return _in_any(_since, Vector2(x, z), more)


func pulled_down(x: float, z: float) -> bool:
	return _in_any(_gone, Vector2(x, z), 0.8)


func _in_any(list: Array, p: Vector2, more: float) -> bool:
	for q: Array in list:
		if (q[1] as Rect2).grow(more).has_point(p):
			if Geometry2D.is_point_in_polygon(p, q[0]):
				return true
			var o: PackedVector2Array = q[0]
			for i in o.size():
				if more > 0.0 and Geometry2D.get_closest_point_to_segment(p, o[i], o[(i + 1) % o.size()]).distance_to(p) < more:
					return true
	return false


var _solid: Image
## The old book's picture of what's solid (houses, walls, the church), kept after the file's bytes are let go: a level may set its paths up
## again for each stage (level_1648.gd)
func solid_picture() -> Image:
	if _solid == null:
		_solid = picture("solid", old_book if old_book != "" else house_book)
		_solid.convert(Image.FORMAT_L8)
	return _solid


## Where you can't walk: the houses' footprints today, or the old book's picture. (Kept: the paths may be set up again for each stage)
func houses_picture() -> Image:
	return (_pics[3] if old_book == "" and house_book == "" else solid_picture()).duplicate()


## What the small map is painted from (scripts/minimap.gd): the ground's pictures, the houses, and the water
var _map_pics: Array = []
func map_pictures() -> Array:
	var wet := Image.create(n, n, false, Image.FORMAT_L8)
	for w: Dictionary in head["water"]:
		for c: Array in w["cells"]:
			if int(c[0]) < n and int(c[1]) < n:
				wet.set_pixel(int(c[0]), int(c[1]), Color.WHITE)
	var solid_: Image = solid_picture() if old_book != "" or house_book != "" else _pics[3]
	return [_map_pics[0], _map_pics[1] if _map_pics.size() > 1 else null, _map_pics[2] if _map_pics.size() > 2 else null, ImageTexture.create_from_image(solid_), ImageTexture.create_from_image(wet)]


func picture(key: String, book: String) -> Image:
	var im := Image.new()
	im.load_png_from_buffer(_part(key, book))
	return im


func height(x: float, z: float) -> float:
	var fx := clampf((x + half) / cell, 0.0, n - 1.001)
	var fz := clampf((z + half) / cell, 0.0, n - 1.001)
	var i := int(fx)
	var j := int(fz)
	var a := fx - i
	var b := fz - j
	var k := j * n + i
	return lerpf(lerpf(hgt[k], hgt[k + 1], a), lerpf(hgt[k + n], hgt[k + n + 1], a), b)


# ------------------------------------------------------------------ driving today's cars
var _car := -1                      # the parked car I'm in


## The parked car near enough to get into, or -1
func street_car() -> int:
	var s: Node = get_node_or_null("Street")
	return -1 if s == null or walker.ride != "" else s.near_car(walker.global_position)


## F: into the car, or out of it
func car_door() -> void:
	var s: Node = get_node_or_null("Street")
	if s == null:
		return
	if walker.ride == "car":
		var t := Transform3D(walker.global_basis, walker.global_position)
		walker.get_off()
		walker.step_down(1.6, 2.8)          # out of the driver's door
		s.leave(_car, t)
		together.car(_car, t, false)
		_car = -1
		return
	var i: int = s.near_car(walker.global_position)
	if i < 0:
		return
	var p: Dictionary = s.parked[i]
	_car = i
	s.take(i)
	walker.global_position = p["t"].origin + Vector3.UP * 0.1
	walker.rotation.y = atan2(-(p["t"].basis.z.x), -(p["t"].basis.z.z)) + PI
	walker.mount_up("car", i, s.car_model(i, true))
	together.car(i, Transform3D(walker.global_basis, walker.global_position), true)


## Every physics frame while driving: straw men in the way are knocked flying, people jump out of the way
func driven(w: CharacterBody3D, _dt: float) -> void:
	if absf(w.speed) < 4.0:
		return
	var ahead: Vector3 = -w.global_basis.z * signf(w.speed)
	for m in men:
		if not m.down and (m.global_position - w.global_position).dot(ahead) > 0.0 and m.global_position.distance_to(w.global_position + ahead * 1.6) < 2.2:
			m.hit(-2, ahead)


## Where your feet are: the ground, or the planks of the bridge to the castle
const RAMP := 3.0                    # every bridge ends in a ramp this long, or shorter where the ground comes up to meet it: its edge was a kerb nobody could step over
const RAMP_DOWN := 0.35
func floor_at(x: float, z: float) -> float:
	var y := height(x, z)
	if rooms != null and x > 25.0 and x < 60.0 and z < -445.0 and z > -482.0:          # (the brewery's hall)
		y = maxf(y, rooms.floor_in(x, z))
	if lodges != null:                                                                    # (the armoury, the inn)
		y = maxf(y, lodges.floor_in(x, z))
	for f: Array in _floors:                # (bridges people walk over: the town's to the castle; out east, the long one over the canal)
		if not (f[1] as Rect2).has_point(Vector2(x, z)):
			continue
		var pts: Array = f[0]["pts"]
		for i in pts.size() - 1:
			var a := Vector2(pts[i][0], pts[i][2])
			var b := Vector2(pts[i + 1][0], pts[i + 1][2])
			var q := Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b)
			if (i == 0 and (Vector2(x, z) - a).dot(b - a) < 0.0) or (i == pts.size() - 2 and (Vector2(x, z) - b).dot(b - a) > 0.0):
				var first := (Vector2(x, z) - a).dot(b - a) < 0.0 and i == 0           # (before its first end or past its last: its ramp, then the ground)
				var e: Array = pts[i if first else i + 1]
				var out := (a - b if first else b - a).normalized()
				var from := Vector2(x, z) - Vector2(e[0], e[2])
				var past := from.dot(out)
				if past < RAMP and absf(from.dot(out.orthogonal())) < float(f[0]["w"]) * 0.5 and _has_ramp(Vector3(e[0], e[1], e[2]), Vector3(out.x, 0, out.y)):
					y = maxf(y, float(e[1]) - past * RAMP_DOWN)
				continue
			if q.distance_to(Vector2(x, z)) < float(f[0]["w"]) * 0.5:
				y = maxf(y, lerpf(pts[i][1], pts[i + 1][1], clampf(a.distance_to(q) / maxf(a.distance_to(b), 0.01), 0.0, 1.0)))
	return y


## (not a jetty's far end, over the water)
func _has_ramp(end: Vector3, out: Vector3) -> bool:
	return height(end.x + out.x * 1.5, end.z + out.z * 1.5) > end.y - 1.3


var _floors: Array = []
## The bridges floor_at() knows: [the deck, a box round it]
func _walk_decks() -> void:
	if map == "centre":
		_floors = [[head["decks"][0], Rect2(170.0, -360.0, 50.0, 105.0)]]
		return
	if map == "haiti":                   # the jetty
		_floors = [[head["decks"][0], Rect2(-4.0, -394.0, 8.0, 80.0)]]
		return
	if map == "grom":
		return
	if map == "volhynia":                # the bridge over the Bug
		_floors = [[head["decks"][0], Rect2(-472.0, 34.0, 84.0, 12.0)]]
		return
	var best := -1
	for i in (head["decks"] as Array).size():               # the long bridge over the Ulga canal (its west end)
		var p: Array = head["decks"][i]["pts"][0]
		if Vector2(p[0], p[2]).distance_to(Vector2(-504.0, -1258.0)) < 6.0:
			best = i
	if best >= 0:
		var r := Rect2()
		var pts: Array = head["decks"][best]["pts"]
		r.position = Vector2(pts[0][0], pts[0][2])
		for q: Array in pts:
			r = r.expand(Vector2(q[0], q[2]))
		_floors = [[head["decks"][best], r.grow(float(head["decks"][best]["w"]))]]


## How much of picture p, channel c lies at a spot (0..1): 0 = asphalt, cobbles, dirt; 1 = pavement, fields, wood; 2 = allotments, yards, railway; 3 = houses
func paint(p: int, c: int, x: float, z: float) -> float:
	return pixel(p, x, z)[c]


func pixel(p: int, x: float, z: float) -> Color:
	var s := _pics[p].get_width()
	return _pics[p].get_pixel(clampi(int((x + half) / (2 * half) * s), 0, s - 1), clampi(int((z + half) / (2 * half) * s), 0, s - 1))


## The round restaurant on the Rynek (dome.gd), on a walk at Christmas; or null
func dome() -> Node3D:
	return get_node_or_null("Christmas/Dome") if level == null else null


## What your footsteps sound like here
var high: Node3D                    # towers you can climb (highground.gd), or null
var rooms: Node3D                   # the buildings you can go into (rooms.gd), or null
var lodges: Node3D                  # and those of our own: a level's armouries and inns (lodges.gd), or null
func underfoot() -> String:
	var p: Vector3 = walker.global_position
	if lodges != null and lodges.inside(p) >= 0:
		return "step_wood"
	if dome() != null and dome().inside(p):
		return "step_wood"
	var room: String = rooms.inside(p) if rooms != null else ""
	if room != "":
		return "step_hall" if room.begins_with("church") else "step_wood"
	if p.y > height(p.x, p.z) + 0.5:          # a bridge, a platform
		return "step_wood" if year in [1241, 1648, 1683, 1794, 1803, 1943] else "step"
	if season == "winter" or year == 1241:
		return "step_snow"
	var a := pixel(0, p.x, p.z)
	if old_book != "":
		return "step" if a.r > 0.35 else "step_grass"
	var b := pixel(1, p.x, p.z)
	return "step" if a.r + a.g + a.b * 0.8 + b.r > 0.4 else "step_grass"


# ------------------------------------------------------------------ light and sky
func _light() -> void:
	Look.sky_override = {"sun_elev": float(Settings.args.get("sun", "34")), "sun_az": 128.0, "clouds": 0.40, "fog": 0.00022, "vol": 0.00025, "haze": 0.35, "saturation": 1.14, "contrast": 1.05, "exposure": 1.05, "ambient": 0.85}
	var we := WorldEnvironment.new()
	_env = we
	if year == 1241:
		Look.sky_override = {"sun_elev": 17.0, "sun_az": 128.0, "fog": 0.0011, "vol": 0.0009, "clouds": 0.62, "overcast": 0.35, "ambient": 0.80, "saturation": 1.08}
	we.environment = Look.make_environment(biome(), Settings.quality)
	we.environment.ssr_enabled = false
	add_child(we)
	sun = DirectionalLight3D.new()
	add_child(sun)
	Look.setup_sun(sun, biome(), Settings.quality)
	_shadows()
	Trees.again()
	Settings.changed.connect(_picture)
	cloudy.call_deferred(0.75 if year != 1241 else 0.3)


## In a town there's always a house in the way: shadows don't have to reach as far as in open country, except in the sharpest picture
func _shadows() -> void:
	if Settings.quality == 1:
		sun.directional_shadow_max_distance = 300.0
		sun.directional_shadow_split_1 = 0.08
		sun.directional_shadow_split_2 = 0.22
		sun.directional_shadow_split_3 = 0.50
		sun.directional_shadow_blend_splits = false


## Another picture chosen in the settings, in the middle of a game: the light's extras, the shadows, the trees. The hour stays as it is.
func _picture() -> void:
	var q: int = Settings.quality
	var env := _env.environment
	env.ssao_enabled = q >= 1
	env.ssil_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 1
	env.volumetric_fog_length = 220.0 if q >= 2 else 128.0
	_mirrors()
	var was := [sun.rotation, sun.light_color, sun.light_energy, sun.shadow_enabled]
	Look.setup_sun(sun, biome(), q)
	_shadows()
	sun.rotation = was[0]
	sun.light_color = was[1]
	sun.light_energy = was[2]
	sun.shadow_enabled = was[3]
	Trees.again()


func biome() -> String:
	return "snow" if year == 1241 else ("island" if map == "haiti" else "temperate")


# ------------------------------------------------------------------ the ground
var _ground_mat: ShaderMaterial
func _ground() -> void:
	var mat := ShaderMaterial.new()
	_ground_mat = mat
	mat.shader = {"": preload("res://shaders/ground.gdshader"), "1241": preload("res://shaders/ground_1241.gdshader"), "1648": preload("res://shaders/ground_1648.gdshader"), "1700": preload("res://shaders/ground_1648.gdshader"), "haiti": preload("res://shaders/ground_1648.gdshader"), "volhynia": preload("res://shaders/ground_1648.gdshader"), "grom": preload("res://shaders/ground_1648.gdshader")}[old_book]
	if old_book != "":
		WorkerThreadPool.wait_for_task_completion(_old_pic)
		_map_pics = [ImageTexture.create_from_image(_old_tex)]
		mat.set_shader_parameter("pic", _map_pics[0])
		if year != 1241:
			_pics = [_old_tex]               # (the grass reads it: tracks, by the houses, fields, woods)
	for i in 3 if old_book == "" else 0:
		var im: Image = _pics[i].duplicate()
		im.generate_mipmaps()
		_map_pics.append(ImageTexture.create_from_image(im))
		mat.set_shader_parameter("pic%d" % i, _map_pics[i])
	mat.set_shader_parameter("rynek", 1.0 if new_rynek() else 0.0)
	mat.set_shader_parameter("noise_tex", _noise)
	mat.set_shader_parameter("normal_tex", Look.normal_texture())
	mat.set_shader_parameter("half_size", half)
	mat.set_shader_parameter("tropic", 1.0 if map == "haiti" else 0.0)
	mat.set_shader_parameter("places", 1.0 if map == "grom" else 0.0)
	if house_book != "":                 # before asphalt: stone setts
		mat.set_shader_parameter("old_streets", 1.0)
	mat.set_shader_parameter("river", river)
	WorkerThreadPool.wait_for_group_task_completion(_ground_job)
	for c in _ground_bits:
		_mesh({Mesh.ARRAY_VERTEX: c[0], Mesh.ARRAY_NORMAL: c[1], Mesh.ARRAY_INDEX: _ground_ix}, mat).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# a height map to walk on (scaled evenly, which is all the physics allows)
	var hs := HeightMapShape3D.new()
	hs.map_width = n
	hs.map_depth = n
	var m := hgt.duplicate()
	for i in m.size():
		m[i] /= cell
	hs.map_data = m
	var cs := CollisionShape3D.new()
	cs.shape = hs
	cs.scale = Vector3.ONE * cell
	var body := StaticBody3D.new()
	body.add_child(cs)
	add_child(body)


## The ground in squares of 40 x 40 cells, worked out on other threads while the houses go up
const STEP := 40
var _ground_job := -1
var _ground_bits := []
var _ground_ix := PackedInt32Array()


func _start_ground() -> void:
	var w := STEP + 1
	for j in STEP:
		for i in STEP:
			var a := j * w + i
			_ground_ix.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var per := int((n - 1) / STEP)
	_ground_bits.resize(per * per)
	_ground_job = WorkerThreadPool.add_group_task(func(q: int) -> void:
		var ci := (q % per) * STEP
		var cj := (q / per) * STEP
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		v.resize(w * w)
		nn.resize(w * w)
		var o := 0
		for j in range(cj, cj + w):
			for i in range(ci, ci + w):
				var k := j * n + i
				v[o] = Vector3(i * cell - half, hgt[k], j * cell - half)
				nn[o] = Vector3(hgt[k - 1 if i > 0 else k] - hgt[k + 1 if i < n - 1 else k], 2.0 * cell, hgt[k - n if j > 0 else k] - hgt[k + n if j < n - 1 else k]).normalized()
				o += 1
		_ground_bits[q] = [v, nn], per * per, -1, false, "ground")


func _mesh(parts: Dictionary, mat: Material, far := 0.0) -> MeshInstance3D:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	for k in parts:
		arr[k] = parts[k]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.visibility_range_end = far
	add_child(mi)
	return mi


# ------------------------------------------------------------------ the houses
func _houses() -> void:
	var walls := _walls
	walls.shader = preload("res://shaders/walls.gdshader")
	walls.set_shader_parameter("noise_tex", _noise)
	walls.set_shader_parameter("normal_tex", Look.normal_texture())
	walls.set_shader_parameter("worn", {0: 0.12, 1648: 0.4, 1683: 0.4, 1794: 0.6, 1803: 0.5, 1920: 0.7, 1921: 0.7, 1943: 0.6, 1945: 1.0, 1981: 0.9, 1983: 0.8, 2026: 0.12, 2027: 0.35, 2032: 0.9}.get(year, 0.3))
	var roofs := _roofs
	roofs.shader = preload("res://shaders/roofs.gdshader")
	roofs.set_shader_parameter("noise_tex", _noise)
	for m in [walls, roofs]:
		m.set_shader_parameter("snow", 1.0 if year == 1241 else 0.0)
	var book := map if old_book == "" else old_book
	var body := StaticBody3D.new()
	var doorways := Rooms.holes(year)
	var keys: Array = []
	for key: String in (head if old_book == "" else old)["toc"]:
		keys.append([key, book])
	if house_book != "":
		for key: String in old["toc"]:
			keys.append([key, house_book])
	if not fresh.is_empty():
		for key: String in fresh["toc"]:
			keys.append([key, map + "_2026"])
	for kb: Array in keys:
		var key: String = kb[0]
		if not (key.begins_with("wall_") or key.begins_with("roof_")):
			continue
		var b := _part(key, kb[1])
		var out: Array = _not_yet(key) if house_book != "" and kb[1] == map else []
		if not out.is_empty():
			b = _without(b, out)
			if b.is_empty():
				continue
		if fresh.has("skip") and fresh["skip"].has(key) and kb[1] == map:          # (first of all: it counts the corners as they are in the file. In 0.9.24 and 0.9.25 the station went first, and a whole square of walls was gone)
			b = _without(b, fresh["skip"][key])
			if b.is_empty():
				continue
		if new_rynek() and key.ends_with("_6_5"):                   # the station of 1979 was rebuilt in 2024 (station.gd)
			b = _without(b, Station.old_one(b, key))
		if map == "centre" and kb[1] == map:                       # St James's as it really looks (fronts.gd)
			b = Fronts.repaint(b, key, new_rynek())
		if map == "centre" and key.begins_with("wall_"):          # doorways, where you can go in (rooms.gd)
			b = Rooms.cut(b, key, doorways, self)
		var c := b.size() / 56                                      # 14 numbers for each corner
		var v := b.slice(0, c * 12).to_vector3_array()
		_mesh({Mesh.ARRAY_VERTEX: v, Mesh.ARRAY_NORMAL: b.slice(c * 12, c * 24).to_vector3_array(),
			Mesh.ARRAY_TEX_UV: b.slice(c * 24, c * 32).to_vector2_array(), Mesh.ARRAY_TEX_UV2: b.slice(c * 32, c * 40).to_vector2_array(),
			Mesh.ARRAY_COLOR: b.slice(c * 40, c * 56).to_color_array()}, walls if key.begins_with("wall_") else roofs)
		var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true
		sh.set_faces(v)
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
	add_child(body)


## One piece of the map's houses without some of its corners (from, to)
## Which of today's triangles weren't there in this year: the concrete blocks, and before 1935 the round church on ul. Warszawska
func _not_yet(key: String) -> Array:
	var out: Array = (old["skip"].get(key, []) as Array).duplicate()
	if year < 1935:
		out.append_array((old.get("later", {}) as Dictionary).get(key, []))
		out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out


func _without(b: PackedByteArray, skip: Array) -> PackedByteArray:
	var c := b.size() / 56
	var keep: Array = []
	var at := 0
	for q: Array in skip:
		if int(q[0]) > at:
			keep.append([at, int(q[0])])
		at = int(q[1])
	if at < c:
		keep.append([at, c])
	var out := PackedByteArray()
	for part: Array in [[0, 12], [12, 12], [24, 8], [32, 8], [40, 16]]:          # corners, normals, uv, uv2, colours: one after another in the file
		for k: Array in keep:
			out.append_array(b.slice(c * part[0] + k[0] * part[1], c * part[0] + k[1] * part[1]))
	return out


# ------------------------------------------------------------------ water, bridges, rails
func _water() -> void:
	for s in head["water"]:
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var uv := PackedVector2Array()
		var y: float = s["level"]
		for c in s["cells"]:
			var x: float = c[0] * cell - half
			var z: float = c[1] * cell - half
			for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				v.append(Vector3(x + q[0] * cell, y, z + q[1] * cell))
				nn.append(Vector3.UP)
				uv.append(Vector2(x + q[0] * cell, z + q[1] * cell) / 2048.0)
		if v.size() > 0:
			_mesh({Mesh.ARRAY_VERTEX: v, Mesh.ARRAY_NORMAL: nn, Mesh.ARRAY_TEX_UV: uv}, Look.water_material(biome())).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _paintbox(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p in [a, b, c, a, c, d]:
		st.add_vertex(p)


func _bridges() -> void:
	var road := SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := SurfaceTool.new()
	iron.begin(Mesh.PRIMITIVE_TRIANGLES)
	var decks: Array = head["decks"]
	if old_book != "":                   # (in 1241 only the bridge to the castle; in 1648 the long bridge over the old river)
		decks = head["decks"].slice(0, 1) if year in [1241, 1803, 1943, 2003] else (old["decks"] as Array).map(func(i: float) -> Dictionary: return head["decks"][int(i)])
	if decks.is_empty():
		return
	for d in decks:
		var pts: Array[Vector3] = []
		for p in d["pts"]:
			pts.append(Vector3(p[0], p[1], p[2]))
		var hw: float = d["w"] * 0.5
		var side: Array[Vector3] = []
		for i in pts.size():
			var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)])
			t.y = 0.0
			side.append(t.normalized().cross(Vector3.UP) * hw)
		for e: int in [] if d.get("rail", false) else [0, pts.size() - 1]:
			var out := pts[e] - pts[1 if e == 0 else pts.size() - 2]
			out.y = 0.0
			out = out.normalized()
			if not _has_ramp(pts[e], out):
				continue
			var c := pts[e] + out * RAMP + Vector3.DOWN * RAMP * RAMP_DOWN
			var under := Vector3.DOWN * 0.95
			_quad(road, pts[e] - side[e], pts[e] + side[e], c + side[e], c - side[e])
			for k: float in [1.0, -1.0]:
				_quad(road, pts[e] + side[e] * k, c + side[e] * k, c + side[e] * k + under, pts[e] + side[e] * k + under)
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var sa := side[i]
			var sb := side[i + 1]
			var dn := Vector3.DOWN * 0.95
			_quad(road, a - sa, b - sb, b + sb, a + sa)
			_quad(road, a + sa, b + sb, b + sb + dn, a + sa + dn)
			_quad(road, a - sa + dn, b - sb + dn, b - sb, a - sa)
			_quad(road, a + sa + dn, b + sb + dn, b - sb + dn, a - sa + dn)
			for s in [1.0, -1.0]:
				var p0: Vector3 = a + sa * s * 0.98
				var p1: Vector3 = b + sb * s * 0.98
				for h in [0.35, 0.7, 1.08]:
					_bar(iron, p0 + Vector3.UP * h, p1 + Vector3.UP * h, (0.045 if h > 1.0 else 0.025) * (1.0 if old_book == "" else 1.9))
				var k := maxi(1, int(p0.distance_to(p1) / 2.0))
				for j in k + 1:
					var q := p0.lerp(p1, float(j) / k)
					_bar(iron, q, q + Vector3.UP * 1.1, 0.035 if old_book == "" else 0.075)
	road.generate_normals()
	iron.generate_normals()
	var m1 := _paintbox(Color(0.42, 0.41, 0.39) if old_book == "" else Color(0.36, 0.27, 0.19))
	m1.cull_mode = BaseMaterial3D.CULL_DISABLED
	var a1 := road.commit()
	a1.surface_set_material(0, m1)
	var mi := MeshInstance3D.new()
	mi.mesh = a1
	add_child(mi)
	mi.create_trimesh_collision()
	var a2 := iron.commit()
	var m2 := _paintbox(Color(0.13, 0.20, 0.17), 0.5, 0.3) if old_book == "" else _paintbox(Color(0.30, 0.21, 0.14), 0.95)
	m2.cull_mode = BaseMaterial3D.CULL_DISABLED
	a2.surface_set_material(0, m2)
	var mi2 := MeshInstance3D.new()
	mi2.mesh = a2
	mi2.visibility_range_end = 350.0
	add_child(mi2)


## A post, a rail, a spoke: round (eight sides if it's thick, fewer if it's thin: a whole town is full of them), with ends if you could see into them. (They were square sticks until 28 December 2026.)
func _bar(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void:
	var t := (b - a).normalized()
	var u := t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized() * r
	var w := t.cross(u).normalized() * r
	var n := 8 if r >= 0.09 else (6 if r >= 0.035 else 4)
	u *= 1.10                                                  # (as thick to the eye as the square ones were)
	w *= 1.10
	var ring := PackedVector3Array()
	for i in n + 1:
		ring.append(u * cos(TAU * i / n) - w * sin(TAU * i / n))
	for i in n:
		_quad(st, a + ring[i], b + ring[i], b + ring[i + 1], a + ring[i + 1])
	if r >= 0.09:
		for i in range(1, n - 1):
			for p: Vector3 in [a + ring[0], a + ring[i], a + ring[i + 1], b + ring[0], b + ring[i + 1], b + ring[i]]:
				st.add_vertex(p)


## Heights along a line that may cross the river: over the water it runs straight from bank to bank
func _along(line: Array, gap: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in line.size() - 1:
		var a := Vector2(line[i][0], line[i][1])
		var b := Vector2(line[i + 1][0], line[i + 1][1])
		var k := maxi(1, int(a.distance_to(b) / gap))
		for j in k:
			var p := a.lerp(b, float(j) / k)
			out.append(Vector3(p.x, height(p.x, p.y), p.y))
	var e: Array = line[-1]
	out.append(Vector3(e[0], height(e[0], e[1]), e[1]))
	var i := 0
	while i < out.size():
		if out[i].y < river + 3.1:
			var j := i
			while j < out.size() and out[j].y < river + 3.1:
				j += 1
			var y0 := out[i - 1].y if i > 0 else (out[j].y if j < out.size() else river + 4.0)
			var y1 := out[j].y if j < out.size() else y0
			for k in range(i, j):
				out[k].y = lerpf(y0, y1, float(k - i + 1) / (j - i + 1))
			i = j
		i += 1
	return out


func _rails() -> void:
	var bed := SurfaceTool.new()
	bed.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel := SurfaceTool.new()
	steel.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sleeper := BoxMesh.new()
	sleeper.size = Vector3(2.5, 0.14, 0.24)
	sleeper.material = _paintbox(Color(0.27, 0.23, 0.20))
	var spots: Array[Transform3D] = []
	for line in head["tracks"]:
		var pts := _along(line, 5.0)
		var walked := 0.0
		for i in pts.size() - 1:
			var a := pts[i] + Vector3.UP * 0.1
			var b := pts[i + 1] + Vector3.UP * 0.1
			if maxf(absf(a.x), absf(a.z)) > half - 6.0 or a.distance_to(b) < 0.05:
				continue
			var t := (b - a).normalized()
			var s := t.cross(Vector3.UP).normalized()
			for o in [0.75, -0.75]:
				_bar(steel, a + s * o + Vector3.UP * 0.16, b + s * o + Vector3.UP * 0.16, 0.05)
			var d := a.distance_to(b)
			while walked < d:
				spots.append(Transform3D(Basis(s, s.cross(t), t).orthonormalized(), a + t * walked))
				walked += 0.72
			walked -= d
	steel.generate_normals()
	var m := steel.commit()
	m.surface_set_material(0, _paintbox(Color(0.32, 0.25, 0.21), 0.45, 0.6))
	var mi := MeshInstance3D.new()
	mi.mesh = m
	add_child(mi)
	_many(sleeper, spots, 160.0, 260.0)


## Lots of the same thing, in tiles so what's far away isn't drawn
func _many(mesh: Mesh, spots: Array[Transform3D], tile: float, far: float, colours: PackedColorArray = PackedColorArray(), custom := false) -> Array:          # custom: the colours go to the shader by themselves (shaders/car.gdshader)
	var where := []                     # for each spot: [the MultiMeshInstance3D, which one in it]
	where.resize(spots.size())
	var by := {}
	for i in spots.size():
		var k := Vector2i(floori(spots[i].origin.x / tile), floori(spots[i].origin.z / tile))
		if not by.has(k):
			by[k] = []
		by[k].append(i)
	for k in by:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = colours.size() > 0 and not custom
		mm.use_custom_data = custom
		mm.mesh = mesh
		mm.instance_count = by[k].size()
		var c := Vector3((k.x + 0.5) * tile, 0.0, (k.y + 0.5) * tile)
		for j in by[k].size():
			var tr: Transform3D = spots[by[k][j]]
			tr.origin -= c
			mm.set_instance_transform(j, tr)
			if mm.use_colors:
				mm.set_instance_color(j, colours[by[k][j]])
			elif custom:
				mm.set_instance_custom_data(j, colours[by[k][j]])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.position = c
		if far > 0.0:
			mi.visibility_range_end = far + tile * 0.7
		add_child(mi)
		for j in by[k].size():
			where[by[k][j]] = [mi, j]
	return where


# ------------------------------------------------------------------ trees and allotment huts
var TREE_TILE := float(Settings.args.get("tree-tile", "100"))          # a square of trees gets simpler all at once (props_trees.gd _finish): small squares, so that far ones do
func _plants() -> void:
	var by := [[], [], []]
	for t in (head if old_book == "" else old)["trees"]:
		if map == "centre" and old_book == "" and (Vector2(t[0], t[1]).distance_to(Vector2(head["park"]["shell"][0], head["park"]["shell"][1])) < 6.5 or Vector2(t[0], t[1]).distance_to(Vector2(-29.6, -356.6)) < 8.0):
			continue
		if map == "centre" and old_book == "" and Prison.yard(t[0], t[1], 1.5):
			continue
		if new_rynek() and Fronts.here(t[0], t[1], 2.0) or built_since(t[0], t[1], 2.0) or Yards.taken(self, t[0], t[1]):
			continue
		by[int(t[3]) % 3].append(t)
	for k in 3:
		var spots: Array[Transform3D] = []
		for t in by[k]:
			var h := hash(Vector2(t[0], t[1]))
			var s: float = t[2]
			spots.append(Transform3D(Basis(Vector3.UP, float(h % 628) / 100.0).scaled(Vector3(s, s * (0.9 + float(h % 23) / 100.0), s)), Vector3(t[0], height(t[0], t[1]) - 0.05, t[1])))
		var groups := {}
		var far: float = {1241: 620.0}.get(year, 1100.0)
		if map in ["east", "volhynia"]:       # out east the woods are thick: whole trees near you, simple ones further off
			far = 110.0
		if map == "haiti":                   # (the forest up in the hills the same; the palms are few)
			far = 90.0 if k == 2 else 420.0
		for q: Array in _many(Trees.tree_mesh(biome(), k), spots, TREE_TILE if far > 400.0 else 200.0, far):
			groups[q[0]] = true
		_tree_groups.append(groups.keys())
		if map in ["east", "volhynia"] or (map == "haiti" and k == 2):
			var simple := {}
			for q: Array in _many(_far_tree(k), spots, 200.0, 1100.0):
				simple[q[0]] = true
			for mi: MultiMeshInstance3D in simple:
				mi.visibility_range_begin = 220.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A tree as seen from far off: a trunk and one lump of leaves the size and colour of the real one (tree_mesh), about 60 triangles
func _far_tree(k: int) -> Mesh:
	var real := Trees.tree_mesh(biome(), k)
	var box := real.get_aabb()
	var h := box.size.y
	var w := maxf(box.size.x, box.size.z) * 0.5
	var sp: String = Trees.species(biome())[k % Trees.species(biome()).size()]
	var leaf := Color(0.13, 0.22, 0.08) if sp != "pine" else Color(0.08, 0.15, 0.07)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0.22, 0.18, 0.14))
	_bar(st, Vector3.ZERO, Vector3(0, h * 0.55, 0), h * 0.025)
	var c := Vector3(0, h * 0.64, 0)                     # one lump of leaves
	var r := Vector3(w * 0.85, h * (0.30 if sp != "pine" else 0.40), w * 0.85)
	for j in 4:
		for m in 6:
			var p: Array[Vector3] = []
			for q: Array in [[j, m], [j + 1, m], [j + 1, m + 1], [j, m + 1]]:
				var th := PI * float(q[0]) / 4.0
				var ph := TAU * float(q[1]) / 6.0 + 0.5 * float(q[0] % 2)
				p.append(c + Vector3(sin(th) * cos(ph) * r.x, cos(th) * r.y, sin(th) * sin(ph) * r.z))
			st.set_color(leaf.lightened(0.10 * float(j < 1)).darkened(0.12 * float(j > 2)))
			for v: Vector3 in [p[0], p[1], p[2], p[0], p[2], p[3]]:
				st.add_vertex(v)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 1.0
	var mesh := st.commit()
	mesh.surface_set_material(0, m)
	return mesh


## The season (asked: one phase can run from winter to summer): "summer" (leaves), "bare" (late March, late November: no
## leaves, no snow), "winter" (snow on the ground, the roofs and the walls, snowy firs, no grass) or "autumn" (dry, yellowing).
## Today's town only; 1241 has its own snow.
var season := "summer"
var lamp_glass: StandardMaterial3D         # the old town's round lamps (landmarks.gd), to switch on at night
## What time of year it is on a walk in today's town: as it is outside, unless you've chosen something else in the Settings (alone; friends all have the calendar's).
## "christmas": bare trees, no snow, and the tree and the carousel on the Rynek (christmas.gd). "newyear": the same at night, in the snow, with fireworks (newyear.gd). Levels say it themselves (SEASONS)
func walk_season() -> String:
	if Settings.has_arg("season"):
		return Settings.arg("season")
	if year != 0 or level_name != "" or Ages.on() or Settings.has_arg("test") or Settings.has_arg("shots") or Settings.has_arg("probe"):
		return "summer"
	var chosen := str(Profile.data.get("walk", "now"))
	if not Net.is_online() and chosen in ["summer", "autumn", "winter", "christmas", "newyear"]:
		return chosen
	var d := Time.get_date_dict_from_system()
	var day := int(d["month"]) * 100 + int(d["day"])
	if day == 1231 or day == 101:
		return "newyear"
	if day >= 1201 or day <= 110:
		return "christmas"
	if day <= 310:
		return "winter"
	if day <= 415:
		return "bare"
	if day <= 930:
		return "summer"
	return "autumn" if day <= 1105 else "bare"


var _tree_groups: Array = []
var seasonal: Array = []          # single trees that change with the season too: [MeshInstance3D, which kind]
func set_season(s: String) -> void:
	if old_book != "" or s == season or not s in ["summer", "bare", "winter", "autumn"]:
		return
	season = s
	var kinds: Array = Trees.species("temperate")
	for k in _tree_groups.size():
		var sp: String = kinds[k % kinds.size()]
		var mesh: Mesh = Trees.tree_mesh("temperate", k)
		if s in ["bare", "winter"] and sp != "pine":
			mesh = Trees.tree_mesh("bare", k)                      # (the same tree, without its leaves)
		elif s == "winter":
			mesh = Trees.tree_mesh("snow", 0)
		for mi: MultiMeshInstance3D in _tree_groups[k]:
			mi.multimesh.mesh = mesh
	for q: Array in seasonal:
		var bare: bool = s in ["bare", "winter"] and kinds[int(q[1]) % kinds.size()] != "pine"
		(q[0] as MeshInstance3D).mesh = Trees.tree_mesh("bare" if bare else "temperate", int(q[1]))
	var snow := 1.0 if s == "winter" else 0.0
	_walls.set_shader_parameter("snow", snow)
	_roofs.set_shader_parameter("snow", snow)
	if _ground_mat:
		_ground_mat.set_shader_parameter("snow", snow)
		_ground_mat.set_shader_parameter("dry", {"summer": 0.0, "bare": 0.55, "winter": 0.3, "autumn": 0.8}[s])
		_ground_mat.set_shader_parameter("wet", _wet())
		_mirrors()
	var g := get_node_or_null("Grass")
	if g:
		g.visible = s != "winter"
	if rynek:
		rynek.season(s)
	var yards := get_node_or_null("Yards")
	if yards:
		yards.season(s)


## How wet the streets are: puddles in the bare months and in autumn, between the snow in winter; dry in summer (the summers with rain in them: 1997's isn't here)
const WET := {"summer": 0.0, "bare": 1.0, "winter": 0.7, "autumn": 0.9}
func _wet() -> float:
	return 0.0 if Settings.has_arg("dry-streets") or map != "centre" else float(WET[season])


## The houses in the puddles (screen space reflections): only when there are puddles, and only in the finest picture (13 % of a frame; the puddles themselves 4 %, the clouds 3 %: tests/wetcost.gd)
func _mirrors() -> void:
	var env := _env.environment
	env.ssr_enabled = _wet() > 0.0 and Settings.quality >= 2 and not Settings.has_arg("no-mirrors")
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.08
	env.ssr_fade_out = 1.6
	env.ssr_depth_tolerance = 0.6


## Clouds throw shadows when the sun's out
func cloudy(how_sunny: float) -> void:
	if _ground_mat:
		_ground_mat.set_shader_parameter("clouds", 0.0 if Settings.has_arg("no-clouds") else clampf(how_sunny, 0.0, 1.0))


var rynek: Node3D
## Rebuilt in the summer and autumn of 2026: today and later (scripts/rynek.gd)
func new_rynek() -> bool:
	return map == "centre" and (year == 0 or year >= 2026)


func _huts() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 1.9
	var l := 1.6
	var h := 2.1
	var c := [Vector3(-w, -0.5, -l), Vector3(w, -0.5, -l), Vector3(w, -0.5, l), Vector3(-w, -0.5, l), Vector3(-w, h, -l), Vector3(w, h, -l), Vector3(w, h, l), Vector3(-w, h, l)]
	var r0 := Vector3(-w, h + 0.95, 0)
	var r1 := Vector3(w, h + 0.95, 0)
	st.set_color(Color.WHITE)
	for q in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]:
		_quad(st, c[q[0]], c[q[1]], c[q[2]], c[q[3]])
	for t in [c[4], r0, c[7], c[5], c[6], r1]:
		st.add_vertex(t)
	st.set_color(Color(0.42, 0.26, 0.20))
	var o := Vector3(0.25, 0, 0)
	_quad(st, c[4] - o + Vector3(0, -0.15, -0.25), c[5] + o + Vector3(0, -0.15, -0.25), r1 + o, r0 - o)
	_quad(st, r0 - o, r1 + o, c[6] + o + Vector3(0, -0.15, 0.25), c[7] - o + Vector3(0, -0.15, 0.25))
	st.set_color(Color(0.22, 0.17, 0.13))
	_quad(st, Vector3(-0.42, 0, l + 0.02), Vector3(0.42, 0, l + 0.02), Vector3(0.42, 1.85, l + 0.02), Vector3(-0.42, 1.85, l + 0.02))
	st.generate_normals()
	var m := st.commit()
	var mat := _paintbox(Color.WHITE)
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0, mat)
	var spots: Array[Transform3D] = []
	var cols := PackedColorArray()
	var pal := [Color(0.55, 0.38, 0.24), Color(0.36, 0.45, 0.33), Color(0.72, 0.66, 0.50), Color(0.45, 0.30, 0.20), Color(0.40, 0.48, 0.55), Color(0.62, 0.30, 0.22)]
	for u in head["huts"]:
		spots.append(Transform3D(Basis(Vector3.UP, u[2]), Vector3(u[0], height(u[0], u[1]), u[1])))
		cols.append(pal[absi(hash(u[0])) % pal.size()])
	_many(m, spots, 200.0, 700.0, cols)


## The Column of Our Lady on the Rynek (scripts/column.gd)
func _column(at: Vector3) -> void:
	var col := preload("res://scripts/column.gd").new()
	col.name = "Column"
	col.town = self
	col.position = at
	add_child(col)
	col.build()


# ------------------------------------------------------------------ things made by hand
func _street_things() -> void:
	_column(Vector3(-1.0, height(-1.0, 3.5), 3.5))
	if year != 2027:                     # (in the Fall there's no flag on the castle until the last stage)
		_flag(Vector3(70.0, 0, -449.0), 19.0)
	for c in head["chimneys"]:
		if absf(c[0]) < half and absf(c[1]) < half:
			var cy := CylinderMesh.new()
			cy.height = c[2]
			cy.top_radius = 0.7 + c[2] * 0.012
			cy.bottom_radius = 1.1 + c[2] * 0.025
			cy.material = _paintbox(Color(0.74, 0.62, 0.36) if absf(c[0] - 1.5) < 3.0 and absf(c[1] + 472.0) < 4.0 else Color(0.50, 0.27, 0.20))
			var mi := MeshInstance3D.new()
			mi.mesh = cy
			mi.position = Vector3(c[0], height(c[0], c[1]) + c[2] * 0.5 - 0.5, c[1])
			add_child(mi)
	# land beyond the edge of the map, so the world doesn't end in a drop
	var far := PlaneMesh.new()
	far.size = Vector2(16000, 16000)
	far.material = _paintbox(Color(0.33, 0.38, 0.22), 1.0)
	var fm := MeshInstance3D.new()
	fm.mesh = far
	fm.position.y = river - 3.5
	add_child(fm)


func _flag(at: Vector3, tall: float) -> void:
	var y := height(at.x, at.z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bar(st, Vector3(0, 20, 0), Vector3(0, tall + 5.0, 0), 0.07)
	st.generate_normals()
	var pole := MeshInstance3D.new()
	pole.mesh = st.commit()
	pole.mesh.surface_set_material(0, _paintbox(Color(0.8, 0.8, 0.78), 0.4))
	pole.position = Vector3(at.x, y, at.z)
	add_child(pole)
	for i in 2:
		var q := PlaneMesh.new()
		q.size = Vector2(4.2, 1.3)
		q.subdivide_width = 16
		q.orientation = PlaneMesh.FACE_Z
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/data/made.gd").shader("flag")
		m.set_shader_parameter("c", Vector3(0.93, 0.93, 0.92) if i == 0 else Vector3(0.78, 0.05, 0.12))
		q.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.position = Vector3(at.x + 2.15, y + tall + 4.2 - i * 1.3, at.z)
		add_child(mi)


## The street you're standing in, by its real name
func street_at(x: float, z: float) -> String:
	var best := 16.0
	var name_ := ""
	var p := Vector2(x, z)
	for nm in head["streets"]:
		for line in head["streets"][nm]:
			for i in line.size() - 1:
				var q := Geometry2D.get_closest_point_to_segment(p, Vector2(line[i][0], line[i][1]), Vector2(line[i + 1][0], line[i + 1][1]))
				var d := q.distance_to(p)
				if d < best:
					best = d
					name_ = nm
	return name_


# ------------------------------------------------------------------ checks
func _test() -> void:
	var bad := 0
	for i in 3:
		await get_tree().physics_frame
	# every place you can jump to must be out in the open, and you must be able to walk away from it
	for i in PLACES.size():
		go_to(i)
		for k in 30:
			await get_tree().physics_frame
		var p := walker.global_position
		var up := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p + Vector3.UP * 60.0, 0xffffffff, [walker.get_rid()])
		var roof := not get_world_3d().direct_space_state.intersect_ray(up).is_empty()
		var free := 0
		for a in 8:
			var d := Vector3(cos(a * PI / 4), 0, sin(a * PI / 4)) * 4.0
			var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP, p + Vector3.UP + d, 0xffffffff, [walker.get_rid()])
			free += int(get_world_3d().direct_space_state.intersect_ray(q).is_empty())
		var off := p.y - height(p.x, p.z)
		var ok := not roof and free >= 5 and absf(off) < 1.6 and walker.is_on_floor()
		bad += int(not ok)
		print("%s place %d %s: roof over it %s, %d of 8 ways clear, %.2f m off the ground, standing %s, street %s" % ["ok  " if ok else "BAD ", i + 1, PLACES[i][0], roof, free, off, walker.is_on_floor(), street_at(p.x, p.z)])
	# the Rynek has houses round it: walking straight on has to end at a wall
	go_to(0)
	var stopped := 0
	for a in 12:
		var c := walker.move_and_collide(Vector3(cos(a * PI / 6), 0.02, sin(a * PI / 6)) * 170.0, true)
		stopped += int(c != null)
	bad += int(stopped < 8)
	print("%s walls stop you: %d of 12 ways out of the Rynek end at a wall" % ["ok  " if stopped >= 8 else "BAD ", stopped])
	# both gateways have to let you through
	for g in [["the castle gate", 112.0, -417.4, 74.0, -417.2], ["the yellow gateway", -20.0, -9.0, -42.0, -14.5]]:
		walker.place(Vector3(g[1], height(g[1], g[2]) + 0.4, g[2]), 0.0)
		var to := Vector3(g[3], 0, g[4])
		for i in 900:
			var d := to - walker.global_position
			d.y = 0.0
			if d.length() < 0.6:
				break
			walker.velocity = d.normalized() * 5.0 + Vector3.DOWN * 2.0
			walker.move_and_slide()
			if i % 30 == 0:
				await get_tree().physics_frame
		var left := Vector2(walker.global_position.x - to.x, walker.global_position.z - to.z).length()
		bad += int(left > 1.0)
		print("%s I can walk through %s (%.1f m short)" % ["ok  " if left <= 1.0 else "BAD ", g[0], left])
	# a parked car: in, drive it, out, and it stays where it was left
	var s: Node = get_node_or_null("Street")
	var car_i := -1
	if s:
		for j in s.parked.size():
			var o: Vector3 = s.parked[j]["t"].origin
			if Vector2(o.x - 120.0, o.z - 200.0).length() < 260.0:
				car_i = j
				break
	if car_i >= 0:
		var t: Transform3D = s.parked[car_i]["t"]
		walker.place(t.origin + t.basis.x * 1.6 + Vector3.UP * 0.3, 0.0)
		for k in 5:
			await get_tree().physics_frame
		car_door()
		var ok_in := walker.ride == "car"
		var from := walker.global_position
		walker.auto = Vector2(0, 1)
		for k in 150:
			await get_tree().physics_frame
		walker.auto = Vector2.INF
		var went := walker.global_position.distance_to(from)
		car_door()
		var moved: bool = walker.ride == "" and s.parked[car_i].has("node") and (s.parked[car_i]["t"] as Transform3D).origin.distance_to(t.origin) > 2.0
		var ok := ok_in and went > 8.0 and moved
		bad += int(not ok)
		print("%s a parked car: got in %s, drove %.0f m in 2.5 s, left it there %s" % ["ok  " if ok else "BAD ", ok_in, went, moved])
	var walking: int = s._walkers.size() + s._strollers.size() if s else 0
	bad += int(walking < 60)
	print("%s %d people out walking" % ["ok  " if walking >= 60 else "BAD ", walking])
	# every weapon must hurt a straw man
	var man: Node3D = get_tree().get_nodes_in_group("target")[0]
	for i in walker.arms.LIST.size():
		var w: Dictionary = walker.arms.LIST[i]
		var dist := 1.5 if w["kind"] == "cut" else (3.5 if w["kind"] == "stab" else 14.0)
		man.hp = 1000.0
		walker.place(man.global_position + Vector3(0, 0.1, dist), 0.0)
		walker.cam.rotation.x = -0.28 if dist < 2.0 else -0.03
		walker.arms.take(i)
		await get_tree().create_timer(0.5).timeout
		walker.arms.use()
		await get_tree().create_timer(1.0).timeout
		var ok: bool = man.hp < 1000.0
		bad += int(not ok)
		print("%s %s took %d" % ["ok  " if ok else "BAD ", w["name"], int(1000.0 - man.hp)])
	man.hp = 1.0
	walker.arms.take(7)
	await get_tree().create_timer(0.5).timeout
	walker.arms.use()
	await get_tree().create_timer(0.3).timeout
	bad += int(gold != 1)
	print("%s knocking one down pays: %d gold złoty" % ["ok  " if gold == 1 else "BAD ", gold])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()


# ------------------------------------------------------------------ pictures for checking
func _shots(folder: String) -> void:
	hud.visible = Settings.args.has("hud")
	if Settings.has_arg("wait"):          # for friends to arrive
		await get_tree().create_timer(float(Settings.arg("wait"))).timeout
	DirAccess.make_dir_recursive_absolute(folder)
	var only: PackedStringArray = Settings.args.get("only", "").split(",", false)
	var list := [
		["rynek", 8, 44, 1.7, -28, 5], ["sq_top", 6, 78, 52.0, -8, -38], ["sq_wide", -14, 50, 13.0, 18, -14], ["sq_seat", -1.5, 25.5, 1.7, -12, -5], ["sq_new", 14, 36, 1.8, -42, 6], ["sq_col", 5.5, -5, 1.7, -150, 24], ["rynek_n", -4, 40, 1.7, 2, 6], ["james", -14, 12, 1.7, 62, 9], ["east", -16, 34, 1.7, 95, 6], ["dluga", -14, 40, 1.7, -76, 8], ["gate", -8, -4, 1.7, -78, 5],
		["farny", 10, 128, 1.7, 65, 12], ["bridge", 196, -262, 2.6, -22, 0], ["castle", 48, -392, 1.7, 8, 7], ["castle_e", 40, -432, 1.7, 98, 6], ["castle_gate", 118, -417, 1.7, -88, 5],
		["station", 372, 262, 1.7, 40, 5], ["st_south", 401, 241, 1.7, 58, 7], ["st_front", 415, 206, 1.7, 40, 14], ["st_mid", 421, 178, 1.7, 100, 6], ["st_platform", 463, 212, 1.7, -30, 5], ["st_terrace", 440, 212, 5.3, -20, 2], ["st_hall", 438.0, 188.2, 1.6, 140, -2], ["square", 404, 186, 1.7, -70, 8], ["halinka", 0, 0, 1.6, 0, 0], ["tower", 38, 328, 1.7, -58, 12], ["sundial", -44, 45, 1.7, 8, 24], ["museum", -207, -122, 1.7, -32, 22], ["strzecha", -690, -470, 1.7, 65, 9], ["court", -34, 326, 1.7, -63, 14], ["post", 398, 116, 1.7, 158, 9], ["jail", -386, 1032, 1.7, 194, 8], ["bench", -9, 17.5, 1.5, -40, -8], ["lamp", -13, 33, 1.7, -53, 12], ["jail_wall", -352, 1008, 1.7, -138, 6], ["jail_near", -391, 1064, 1.7, 202, 9], ["jail_tower", -470, 1085, 40.0, 150, -12], ["jail_side", -510, 1062, 1.7, 195, 12], ["ramp_n", 103.0, -437.0, 3.2, 70.0, -4.0], ["ramp_s", 103.0, -399.0, 3.2, 50.0, -4.0], ["water_tower", -48, 1176, 1.7, 116, 17], ["cars", 0, 0, 1.7, 0, 0], ["stop", 0, 0, 1.7, 0, 0], ["zebra", 0, 0, 1.7, 0, 0], ["corner", 0, 0, 1.7, 0, 0],
		["dluga2", -196, -4, 1.7, -45, 6], ["dluga3", -128, 30, 1.7, -68, 6], ["roth2", 0, 0, 1.7, 0, 0], ["shell", 0, 0, 1.7, 0, 0], ["bema2", -150, 700, 1.7, -30, 8], ["roth", -196, 748, 2.4, -140, 1], ["bema", -38, 622, 1.7, -140, 8], ["above", -150, 420, 170.0, 12, -26], ["river", 40, -330, 26.0, 190, -10],
		["w_platform", 463, 190, 1.7, -150, 2], ["w_train", 472, 168, 6.0, -165, -10], ["w_church", 8, 120, 1.7, 75, 8], ["w_bosacka", 818, -296, 1.7, 72, 2],
		["w_bridge", 204, -356, 1.8, 186, 1], ["w_gate", 72, -412, 1.7, 86, 3], ["w_gate_out", 128, -416, 1.7, -92, 2], ["w_yard", 34, -392, 1.7, 62, 4], ["w_station_air", 560, 120, 45.0, -125, -26], ["w_gardens", -566, 446, 1.7, -108, 1], ["w_gardens_air", -520, 400, 30.0, -115, -22], ["w_handcart", 105, -410, 1.7, 230, 2], ["w_camp", 300, -540, 2.0, 0, 3], ["w_camp_air", 360, -500, 35.0, -50, -28], ["w_hero", 119, -413, 1.7, -105, 4], ["w_allies", 38, -398, 1.7, 75, 3],
		["bank", 150, -300, 3.0, -80, -3], ["roofs", -190, 130, 38.0, 55, -13], ["castle_air", 150, -560, 60.0, 215, -28],
		["people", -4, 36, 1.7, 170, 2], ["people2", 60, 160, 1.7, 30, 2], ["m_menu", 236, -300, 46.0, -118, -14], ["m_town", -150, 190, 34.0, 25, -12], ["m_rynek", -14, 44, 1.7, -8, 4], ["m_street", 22, -92, 1.7, 158, 4], ["m_long", -120, -66, 1.7, 70, 4], ["m_gate", 150, -424, 1.7, -82, 6], ["m_yard", 62, -398, 1.7, 60, 5], ["m_bridge", 176, -250, 1.7, 28, 1], ["m_air", -40, 330, 90.0, 12, -20], ["m_castle", 230, -340, 34.0, -62, -14], ["m_inside", 104, -421, 1.7, 80, 6],
		["i_james_door", 24, -39, 1.7, 80, 6], ["i_james", 37, -37.2, 1.7, 98, 8], ["i_james2", 58, -34, 1.7, 98, 6], ["i_james3", 62, -33.5, 1.7, 278, 12], ["i_james4", 78, -31.5, 1.7, 98, 8],
		["i_farny_door", 17, 102, 1.7, 102, 8], ["i_farny", 31, 104.5, 1.7, 101, 6], ["i_farny2", 62, 111, 1.7, 101, 6], ["i_farny3", 62, 111, 1.7, 281, 10],
		["p_bar", -23, -3.4, 1.6, -100, -3], ["p_near", -27.2, -4.6, 1.6, -30, -3], ["i_shops", -14, 0, 1.7, -74, 5], ["i_shops2", -9, -36, 1.7, -60, 5], ["k_mik", -664.0, -618.0, 1.7, -43, 18], ["k_ost", 296.0, -616.0, 1.7, -41, 16], ["k_serce", -826.0, 994.0, 1.7, -122, 12], ["k_sky", 60.0, 60.0, 45.0, -15, -4], ["ch_front", 53.0, -413.5, 1.7, 51, 17], ["ch_yard", 38.0, -424.0, 1.7, 80, 9], ["ch_door", 66.8, -427.1, 1.6, 71, 14], ["ch_top", 40.0, -400.0, 20.0, 48, 4], ["ch_in", 73.4, -429.1, 1.6, 71, 12], ["ch_back", 83.6, -430.4, 1.6, 246, 16], ["ch_wall", 79.0, -429.6, 1.7, 20, 24],
		["pub_front", -7.8, 53.4, 1.7, 166, 6], ["pub_in", -10.8, 62.8, 1.6, -169, -4], ["pub_back", -9.7, 69.4, 1.6, 14, -4], ["rest_front", -19.4, 50.3, 1.7, 165, 6], ["rest_in", -21.0, 61.2, 1.6, 168, -4], ["rest_back", -22.8, 66.0, 1.6, -42, -4], ["br_front", 46.5, -444.0, 1.7, -26, 7], ["br_in", 42.3, -457.4, 1.7, -30, 6], ["br_bar", 41.5, -459.5, 1.6, 42, -2], ["br_kettle", 40.0, -462.0, 1.7, -78, 6], ["br_vats", 45.6, -459.4, 1.7, -110, -4], ["i_bakery", -33.9, 9.1, 1.6, -60, -4], ["i_milkbar", -30.2, -2.0, 1.6, -62, -4], ["i_pharmacy", -25.0, -20.7, 1.6, -90, -4], ["i_deli", -22.7, -29.2, 1.6, -90, -4], ["i_books", -36.0, 17.5, 1.6, -90, -4], ["i_army", -20.6, -37.5, 1.6, -60, -4],
		["i_james_old", 37, -37.2, 1.7, 98, 6], ["i_james_old2", 62, -33.5, 1.7, 98, 4],
		["friends", -6, 41.2, 1.6, 180, -4], ["arm0", -14, 34, 1.66, 12, -2, 0], ["arm1", -14, 34, 1.66, 12, -2, 1], ["arm2", -14, 34, 1.66, 12, -2, 2], ["arm3", -14, 34, 1.66, 12, -2, 3],
		["arm4", -14, 34, 1.66, 12, -2, 4], ["arm5", -14, 34, 1.66, 12, -2, 5], ["arm6", -14, 34, 1.66, 12, -2, 6], ["arm7", -14, 34, 1.66, 12, -2, 7],
	]
	if year == 1983 and Settings.has_arg("heli"):
		list = [["heli", -2.0, 38.0, 1.8, -42, 2]]
	if map == "grom":
		list = [["g_quay", -452, -300, 3.0, -115, 2], ["g_street", -412, -330, 1.7, -90, 2], ["g_hospital", -262, -332, 1.7, -25, 4], ["g_cazale", -228, -462, 1.7, -40, 3], ["g_air", -460, -210, 60.0, -50, -22], ["g_road", 200, -322, 1.7, -90, 1], ["g_car", 318, -318, 1.7, -45, 0], ["g_farms", 230, -240, 30.0, -60, -14],
			["g_deck", -474, 324, 11.0, -98, -4], ["g_pipes", -404, 322, 10.7, -80, 0], ["g_term", -520, 420, 46.0, -50, -18], ["g_heli", 210, 452, 1.7, -50, 4], ["g_gate", 350, 366, 1.7, 0, 3], ["g_yard", 340, 312, 1.7, -35, 2], ["g_valley", 200, 500, 45.0, -40, -14]]
	if map == "volhynia":
		list = [["v_air", 230, 60, 70.0, 20, -30], ["v_street", 262, -34, 1.7, 48, 0], ["v_church", 124, 72, 1.7, 165, 6], ["v_farm", 308, 132, 1.7, 140, 0], ["v_gate", -128, -118, 1.7, 0, 2], ["v_dabrowa", -120, -172, 1.7, -15, 0], ["v_bridge", -372, 46, 2.2, -97, 0], ["v_river", -340, 90, 14.0, -65, -8], ["v_wood", -76, -20, 1.7, 0, 0]]
	if map == "haiti":
		list = [["h_bay", -30, -250, 14.0, 20, -8], ["h_jetty", 0, -376, 4.0, 180, 0], ["h_ship", 2, -340, 4.0, 20, 6], ["h_road", 30, -190, 1.7, 170, 0], ["h_mill", 40, -34, 1.7, -50, 0], ["h_house", 96, -88, 1.7, -35, 4], ["h_huts", 2, -14, 1.7, -60, 0], ["h_camp", -200, 184, 1.7, 215, 0], ["h_view", -190, 170, 4.0, 45, -6], ["h_cane", 60, -168, 1.7, 90, 0], ["h_fort", 340, -36, 1.7, 75, 6], ["h_air", 60, -60, 120.0, 0, -35]]
	if map == "east":                      # the eastern map: its own places
		list = [["e_bridge", -545, -1265, 1.7, 99, 1], ["e_canal", -470, -1150, 25.0, 200, -18], ["e_allotments", -500, 280, 1.7, -135, 2], ["e_pits", -330, 470, 6.0, -100, -4],
			["e_brzezie", 388, 778, 1.7, 153, 12], ["e_widok", 1700, 1600, 1.8, 120, -1], ["e_from_widok", 1765, 1674, 12.0, -60, -6], ["e_air", 600, -400, 220.0, 225, -32], ["e_obora", -220, -1200, 1.7, 100, 2],
			["o_hives", 612, -1684, 9.0, 0, -28], ["o_spring", 451, -1733, 1.8, 59, -18], ["o_pipe", 420, -1708, 2.2, 45, -12], ["e_fort", 1258, 996, 1.8, 58, 3], ["e_bridge2", -455, -1312, 12.0, 132, -9], ["e_fort_air", 1225, 1040, 45.0, 45, -32], ["e_altar", 318, 760, 1.7, 122, 4], ["e_village", -40, -1340, 1.7, -20, 1], ["a_maze", 462, -1916, 1.7, 88, 0], ["a_tower", 531, -1916, 6.0, -90, -22], ["a_in", 484, -1916, 1.6, 90, 0], ["a_wood", 430, -1760, 1.7, 60, 4], ["a_run", 378, -1656, 2.2, -118, -10], ["a_zoo", 412, -1640, 1.7, -50, 0], ["a_air", 420, -1840, 60.0, 45, -35], ["a_pond", 440, -1676, 1.7, 45, -2], ["e_manor", 352, 803, 1.8, -96, 5], ["e_garden", 438, 775, 2.2, 36, -4], ["e_ring", 1300, 995, 9.0, -35, -24], ["e_well", 459, 880, 2.0, 37, 6], ["e_brzezie_air", 330, 690, 28.0, 150, -28], ["e_sutler", -590, -1300, 1.7, 146, 0]]
	if Settings.has_arg("audit"):          # random spots on real streets, looking along them: --audit=24 --seed=1
		list = []
		var r := RandomNumberGenerator.new()
		r.seed = int(Settings.arg("seed", "1"))
		var names: Array = head["streets"].keys()
		while list.size() < int(Settings.arg("audit")):
			var nm: String = names[r.randi() % names.size()]
			var line: Array = head["streets"][nm][r.randi() % head["streets"][nm].size()]
			var i := r.randi() % (line.size() - 1)
			var a := Vector2(line[i][0], line[i][1])
			var b := Vector2(line[i + 1][0], line[i + 1][1])
			if a.distance_to(b) < 6.0 or absf(a.x) > 1050 or absf(a.y) > 1050:
				continue
			list.append(["audit%02d" % list.size(), a.x, a.y, 1.7, rad_to_deg(atan2(b.x - a.x, -(b.y - a.y))) + r.randf_range(-35, 35), 4])
			print("AUDIT %02d %s at %d %d" % [list.size() - 1, nm, a.x, a.y])
	if Settings.has_arg("lineup"):          # one of everybody, side by side
		var x := 0.0
		var who: Array = ["raider", "archer", "heavy", "utopek", "utopek", "guard", "bowman", "captain", "man", "woman", "smith", "monk", "player", "rider", "chief"]
		if Settings.arg("lineup") == "today":
			who = ["soldier", "trooper", "priest", "ally", "ally", "ally", "leader", "hero", "strzyga", "poludnica", "today", "today_w"]
		elif Settings.arg("lineup") == "later":
			who = ["janissary", "akinji", "pasha", "sipahi", "hussar", "grenadier", "prussian", "kosynier"]
		elif Settings.arg("lineup") == "modern":
			who = ["bolshevik", "legion", "freikorps", "insurgent", "wehr", "soviet", "partisan", "zomo", "colonel", "striker", "pope"]
		elif Settings.arg("lineup") == "1943":
			who = ["upa", "upa", "upa", "kruk", "partisan", "partisan", "man", "woman", "woman", "priest"]
		elif Settings.arg("lineup") == "haiti":
			who = ["french", "french", "frofficer", "polonais", "polonais", "indigene", "indigene", "maroon", "maroon", "capois", "hman", "hman", "hwoman", "hwoman", "hwoman"]
		elif Settings.arg("lineup") == "1648":
			who = ["cossack", "cossack", "cossack", "musketeer", "ataman", "tatar", "hajduk", "hajduk", "man", "woman", "priest"]
		for k in who:
			var f: Node3D = load("res://scripts/folk.gd").new()
			f.setup(k, int(x * 3.0) + 1)
			add_child(f)
			x += 1.9 if k in ["rider", "chief", "player", "hero", "poludnica", "tatar", "ataman", "sipahi", "hussar"] else 1.15
			f.position = Vector3(-14.0 + x, height(-14.0 + x, 30.0), 30.0)
			f.rotation.y = PI + 0.35
		list = [["line1", -11.0, 34.4, 1.55, -2, -4], ["line2", -6.3, 34.4, 1.55, 0, -4], ["line3", 0.6, 34.8, 1.65, 4, -2], ["line4", 4.6, 35.6, 1.8, 6, -2]]
	for s in list:
		if only.size() > 0 and not only.has(s[0]):
			continue
		if s[0] == "halinka":
			s[1] = halinka.x + 11.5
			s[2] = halinka.y - 0.5
			s[4] = -98
		elif s[0] == "roth2":
			var q: Array = head["park"]["square"]
			s[1] = q[0] - sin(q[2]) * 14.0
			s[2] = q[1] - cos(q[2]) * 14.0
			s[4] = 180.0 - rad_to_deg(q[2])
		elif s[0] in ["cars", "stop", "zebra", "corner"]:       # the one nearest the middle of the town
			var from: Vector2 = Vector2(float(Settings.arg("nx", "120")), float(Settings.arg("nz", "200")))
			var best := 1e9
			for q in head[{"cars": "cars", "stop": "stops", "zebra": "zebras", "corner": "corners"}[s[0]]]:
				var o := Vector2(q[1], q[2]) if s[0] == "stop" else Vector2(q[0], q[1])
				if o.distance_to(from) < best:
					best = o.distance_to(from)
					var turn: float = q[3] if s[0] == "stop" else (q[2][0][1] + PI / 2 + 0.3 if s[0] == "corner" else q[2] + (2.5 if s[0] == "cars" else 0.35))
					var back: float = {"cars": 6.0, "stop": 7.0, "zebra": 11.0, "corner": 4.0}[s[0]]
					s[1] = o.x + sin(turn) * back
					s[2] = o.y + cos(turn) * back
					s[4] = -rad_to_deg(turn)
					s[5] = 9 if s[0] == "corner" else 0
		elif s[0] == "shell":
			var q: Array = head["park"]["shell"]
			s[1] = q[0] + sin(q[2]) * 15.0 + 4.0
			s[2] = q[1] + cos(q[2]) * 15.0
			s[4] = -rad_to_deg(q[2]) - 8.0
		walker.look_from(Vector3(s[1], height(s[1], s[2]) + s[3], s[2]), -deg_to_rad(s[4]), deg_to_rad(s[5]))
		if s.size() > 6:
			walker.arms.take(s[6])
		walker.arms.visible = s.size() > 6 or Settings.args.has("arm")
		for i in 45:
			await get_tree().process_frame
		var im := get_viewport().get_texture().get_image()
		im.save_jpg(folder.path_join(s[0] + ".jpg"), 0.9)
		print("SHOT %s  %d fps, %.1f million triangles" % [s[0], Engine.get_frames_per_second(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])
	get_tree().quit()
