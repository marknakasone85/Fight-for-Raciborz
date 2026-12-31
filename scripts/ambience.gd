extends Node
## What the place sounds like when nothing's happening: birds where there are trees, crickets at night, water by the river, a murmur where people stand together,
## a cock and a dog in the villages, crows in winter, guns a long way off in the wars. /root/Town/Ambience, on every computer for itself.

const FAR_GUNS := ["1920", "1921", "1945", "fall", "pocket"]
var town: Node3D
var _woods := {}                     # squares of 32 m -> how many trees
var _t := 0.0
var _next := {"bird": 2.0, "crow": 12.0, "owl": 9.0, "dog": 20.0, "cock": 14.0, "farm": 18.0, "guns": 25.0, "clock": 90.0}
var _wet := 0.0


func _ready() -> void:
	if not Sfx.on:
		set_process(false)
		return
	Sfx.prepare()
	for t: Array in (town.head if town.old_book == "" else town.old)["trees"]:
		var k := Vector2i(int(floorf(float(t[0]) / 32.0)), int(floorf(float(t[1]) / 32.0)))
		_woods[k] = int(_woods.get(k, 0)) + 1
	if town.arboretum:
		var w: Rect2 = town.arboretum.WOOD
		for i in range(int(w.position.x / 32.0), int(w.end.x / 32.0)):
			for j in range(int(w.position.y / 32.0) - 1, int(w.end.y / 32.0)):
				_woods[Vector2i(i, j)] = 12


func _hour() -> String:
	return str(town.level.view["hour"]) if town.level != null and town.level.view["hour"] != "" else ("night" if town.get_node_or_null("NewYear") else "day")


func _cold() -> bool:
	return town.year == 1241 or town.season in ["winter", "bare"] or (town.level != null and str(town.level.view.get("season", "summer")) in ["winter", "bare"])


## How wooded it is just here, 0 to 1
func _leafy(p: Vector3) -> float:
	var n := 0
	var c := Vector2i(int(floorf(p.x / 32.0)), int(floorf(p.z / 32.0)))
	for i in range(-1, 2):
		for j in range(-1, 2):
			n += int(_woods.get(c + Vector2i(i, j), 0))
	return clampf(n / 22.0, 0.0, 1.0)


## How near the river is, 0 to 1
func _water(p: Vector3) -> float:
	for r: float in [3.0, 10.0, 20.0, 32.0, 46.0]:
		for k in 8:
			var a := TAU * k / 8.0
			if town.height(p.x + cos(a) * r, p.z + sin(a) * r) < town.river + 0.1:
				return 1.0 - r / 50.0
	return 0.0


## How many people are standing about near you
func _folk(p: Vector3) -> int:
	var n := 0
	if town.level != null:
		for id: int in town.level.fighters:
			var f: Node3D = town.level.fighters[id]
			if is_instance_valid(f) and int(f.d["side"]) != 1 and f.global_position.distance_to(p) < 24.0:
				n += 1
	return n


## The cafés on the Rynek today: how loud you hear them, 0 to 1
func _tables(p: Vector3) -> float:
	if town.level != null or town.map != "centre" or _hour() == "night" or town.get_node_or_null("Rynek") == null or not "chairs" in town.get_node("Rynek"):
		return 0.0
	var d := INF
	for q: Array in town.get_node("Rynek").chairs:
		d = minf(d, Vector2(q[0].x - p.x, q[0].z - p.z).length())
	return clampf(1.0 - (d - 3.0) / 30.0, 0.0, 1.0)


func _some(p: Vector3, near_: float, far: float, up: float) -> Vector3:
	var a := randf() * TAU
	var r := randf_range(near_, far)
	return p + Vector3(cos(a) * r, up, sin(a) * r)


## Where John Paul II walks, people call out to him: a cheer, or all of them together, every half a minute or so
var _call := 6.0
func _pilgrims(_dt: float) -> void:
	_call -= 0.6
	if _call > 0.0 or town.level == null or town.level.view.get("party", false):
		return
	for id: int in town.level.fighters:
		var f: Node3D = town.level.fighters[id]
		if is_instance_valid(f) and f.kind == "pope" and not f.down:
			_call = randf_range(18.0, 34.0)
			Sfx.at("chant" if randf() < 0.5 else "cheer", _some(f.global_position, 6.0, 16.0, 1.5), -7.0)
			return


func _process(dt: float) -> void:
	_t -= dt
	var p: Vector3 = town.walker.global_position
	var h := _hour()
	var dark := h in ["night"]
	if _t <= 0.0:
		_t = 0.6
		_wet = _water(p)
		var room: String = town.rooms.inside(p) if town.rooms != null else ""
		var k := 0.25 if room != "" else 1.0
		Sfx.hum("water", _wet * _wet * k)
		Sfx.hum("crickets", (0.75 if dark else (0.35 if h == "dusk" else 0.0)) * k if not _cold() else 0.0)
		Sfx.hum("birds", _leafy(p) * k if not dark and not _cold() else 0.0)
		Sfx.hum("cafe", _tables(p))
		Sfx.hum("murmur", clampf((_folk(p) - 3) / 12.0, 0.0, 0.8))
		_pilgrims(dt)
		Sfx.room(1.0 if room.begins_with("church") else (0.3 if room != "" else 0.0))
	for nm: String in _next:
		_next[nm] = float(_next[nm]) - dt
		if _next[nm] > 0.0:
			continue
		var leafy := _leafy(p)
		match nm:
			"bird":
				_next[nm] = randf_range(0.6, 3.0) if leafy > 0.5 else randf_range(2.5, 9.0)
				if not dark and not _cold() and randf() < 0.25 + leafy and Sfx._room.wet < 0.05:
					Sfx.at("bird", _some(p, 9.0, 38.0, 7.0), -4.0 if h == "dusk" else 0.0)
			"crow":
				_next[nm] = randf_range(9.0, 28.0)
				if not dark and _cold():
					Sfx.at("crow", _some(p, 25.0, 70.0, 14.0))
			"owl":
				_next[nm] = randf_range(12.0, 35.0)
				if dark and leafy > 0.25:
					Sfx.at("owl", _some(p, 20.0, 55.0, 8.0))
			"dog":
				_next[nm] = randf_range(25.0, 70.0)
				if leafy < 0.8:
					Sfx.at("dog", _some(p, 60.0, 120.0, 1.0))
			"cock":
				_next[nm] = randf_range(30.0, 80.0)
				if h in ["dawn", "mist"] and town.year < 2000 or (h == "day" and town.year < 1950 and randf() < 0.3):
					Sfx.at("cock", _some(p, 50.0, 110.0, 2.0))
			"farm":                                     # the village: a cow or a sheep, somewhere behind the houses
				_next[nm] = randf_range(22.0, 60.0)
				if not dark and town.year > 0 and town.year < 1950 and leafy < 0.8 and not town.map in ["haiti", "grom"]:
					Sfx.at("sheep" if randf() < 0.5 else "cow", _some(p, 45.0, 120.0, 1.0))
			"guns":
				_next[nm] = randf_range(14.0, 45.0)
				if town.level != null and town.level.NAME in FAR_GUNS and not town.level.view["party"]:
					Sfx.at("faraway", _some(p, 120.0, 220.0, 10.0))
			"clock":                                    # today's walk: the church strikes now and then
				_next[nm] = randf_range(150.0, 260.0)
				if town.level == null and town.map == "centre":
					Sfx.at("bell", Vector3(60, 50, 120), -6.0)
