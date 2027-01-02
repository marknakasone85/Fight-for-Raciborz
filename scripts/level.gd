extends Node
## What every level has: fighters and how they fight, players' health, food, shops, traps, horses and wagons, going down and
## getting up, and all of it over Wi-Fi. A level (level_1241.gd, level_today.gd) extends this and tells its story.
## Lives at /root/Town/Level on every computer. The host runs the story and everybody in it; friends are sent `view`
## (what the screen shows), where the fighters are, and what happens to them.

const Fighter := preload("res://scripts/fighter.gd")
const Paths := preload("res://scripts/paths.gd")
const Folk := preload("res://scripts/folk.gd")
const Pierogi := preload("res://scripts/pierogi.gd")
const Arms := preload("res://scripts/arms.gd")
const Screen := preload("res://scripts/level_hud.gd")
const Shot := preload("res://scripts/shot.gd")
const Ranks := preload("res://scripts/data/ranks.gd")
const Finds := preload("res://scripts/finds.gd")

# ---- what a level fills in (in its _init)
var NAME := ""                    # for the save: how far you've got
var STAGES: Array = [""]          # names of the stages, from 1
var SUBTITLES: Array = [""]       # what the title says under each name
var HOURS: Array = ["day"]        # the time of day each stage starts at
var SEASONS: Array = []           # and its season, in today's town: summer, bare, winter, autumn (town.gd set_season)
var DRUM_STAGES: Array = []       # stages with war drums under them
var CUTS := {}                    # cut-scenes: stage (or "end") -> shots for scripts/cutscene.gd
var GATE_HP := 1500.0
var gate_guns := false              # do rifles wear the gate down too, when there's nobody to shoot at?
var START_GOLD := 40
var GOODS := {}                   # what can be bought: [name, price, what it does]
## [food, health]: what each fills. Hunger drains as you go; you heal when you're fed, and starve slowly when you're not
var FOOD := {"bread": [40.0, 22.0], "cheese": [30.0, 35.0], "honey": [15.0, 60.0], "beer": [10.0, 12.0], "herbs": [0.0, 80.0]}
var TRAPS: Array = []
var SHOPS := {}                   # where, who stands there [kind, x, z, facing], what they say, what they sell, in which stages
var WELL := Vector2(1e6, 1e6)     # places to use (F) when the view says so
var BELL := Vector2(1e6, 1e6)
var GATE_SPOT := Vector3(123.4, 0, -419.0)          # where they stand to break the gate, and which way they face
var GATE_FACE := Vector3.LEFT
var RAM_SPOT := Vector3(126.4, 0, -419.0)
var GATE_SOUND := Vector3(121, 9, -419)
var GATE_GONE := ["The captain", "The gate's gone! Hold them in the yard!"]
var START_KIT := {"arms": [8], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
var FOOD_HINT := "the market women sell bread"
var LOYAL := true                 # does stopping somebody count as loyalty? (not in Volhynia: there it's only who you bring out)
var FINDS := 12                   # how much food lies about in a stage, for whoever finds it
var TRAP_HINT := "No traps. The smith sells iron garlic and stake fences; the castle armoury has pitch."
var HELPER := "The captain"        # who pulls you up when everybody's down
var AMMO_HINT := "No bolts left. Lasota has more by the well."
var CARRY_STAGES: Array = [2]     # when people climb into the back of your wagon
var SPAWN_STAGE := 4              # the highest stage
const SEATS := [Vector3(-0.42, 0.85, 2.15), Vector3(0.42, 0.85, 2.15), Vector3(-0.42, 0.85, 3.05), Vector3(0.42, 0.85, 3.05)]
var _chief := 0

var town: Node3D
var paths := Paths.new()
var screen: Screen
var cut: Node                     # scripts/cutscene.gd
var _hid := false                 # the screen is hidden for a cut-scene
var fighters := {}                # id -> Fighter
var view := {"stage": 0, "goal": "", "mark": null, "note": "", "gate": -1.0, "bell": false, "well": false, "party": false, "hour": "day", "end": {}, "downs": []}
var hp := 100.0
## Your health when you're whole: 100, and 10 more for each rank (data/ranks.gd)
var full: float:
	get:
		return Ranks.health(int(Profile.data["loyalty"]))
var down := false
var blocking := false
var courage := 0.0
var bolts := 0
var kit := {}
var hunger := 85.0                # 100 full .. 0 starving
var rage := 0.0                   # 0 .. 100: seeing the town hit and its people killed. You hit harder (the host keeps everybody's in _rages)
var blood := true                 # this computer's Blood setting
var _rages := {}                  # the host: who -> [rage, seconds since it last grew]
var _blasted := {}                # the host: killed by a blast (blown apart, with the Blood setting on)
var trap_pick := "garlic"
var shop := ""
var bot_block := false
var god := false                  # (for tests)

var extras: Node3D
var squads: Node                   # groups and their flags (squads.gd)
var battery: Node3D                # cannon you can fire (battery.gd)
var purse: Node                   # what you have and take along (purse.gd)
var replay: Node3D                # how you went down, once more (replay.gd)
var _kits := {}                   # the host: player's own id -> what they have
var _downs := {}                  # the host: who's down -> seconds left
var _next := 0
var _step := 0
var _t := 0.0                     # in this step
var _all := 0.0                   # in the whole level
var _gate := GATE_HP
var _saved := -1                  # -1: we started at the castle, so nobody was counted
var _alive := 14                  # townspeople
var _killed := 0
var _budget := 0
var _net_t := 0.0
var _net_n := 0
var _gates_t := 0.0
var _waves: Array = []
var _calm := 0.0
var _helped := 0                  # the host: how often everybody was down and somebody pulled them up, in this stage
var _keepers := {}
const Sign := preload("res://scripts/shopsign.gd")
const Spotart := preload("res://scripts/spotart.gd")
var _signs := {}
var _shown_shops := false
var _said := ""
var _ready_ := false
var brought_in := 0               # a friend: how many times the host has put me somewhere (once when I arrive, then when somebody helps me up)
var _met := {}                    # the host: friends who have been brought into this level
var clock := {}                   # (tests: how long each part takes, in ms per 900 frames)
var _asked := 0.0
var _let_in := false              # a friend: the host has answered with what I carry. Knowing the stage isn't enough: that's told to everybody, and whoever heard it first used to stop asking and never got their things
var _beat := 0.0
var _struck := {}                 # who I hit last, and when: so a friend knows the kill was theirs
var _tip_t := 0.0
var _gate_sent := 1.0
var _raised := {}                 # the host: when each player was last stood up
var _dead := {}                   # a friend: who has fallen (a late snapshot mustn't bring them back)
var _riders := {}                 # the host: who's riding what ("horse" or "cart")
var _traps := {}                  # the host: id -> {kind, at, yaw, t, hp, hit, who}
var _trap_nodes := {}             # everybody: id -> what's drawn
var _next_trap := 0
var _trample := {}                # me: when I last rode over each one
var _hoof := 0.0
const TRAMPLE := -2


func _ready() -> void:
	kit = START_KIT.duplicate(true)
	hp = full
	blood = bool(Profile.data.get("blood", true))
	var c0 := Time.get_ticks_msec()
	START_GOLD = roundi(START_GOLD * 1.8)            # (asked: there wasn't enough to buy anything with)
	extras = preload("res://scripts/extras.gd").new()          # the weapon you bring, side jobs, the hidden thing
	extras.name = "Extras"
	extras.level = self
	extras.town = town
	add_child(extras)
	var townsfolk: Node3D = preload("res://scripts/townsfolk.gd").new()          # whoever lives here: strolling, or running for it
	townsfolk.name = "Townsfolk"
	townsfolk.level = self
	townsfolk.town = town
	add_child(townsfolk)
	purse = preload("res://scripts/purse.gd").new()            # your money comes along from age to age
	purse.name = "Purse"
	purse.level = self
	purse.town = town
	add_child(purse)
	squads = preload("res://scripts/squads.gd").new()          # your men fight in groups, and theirs come in groups with a flag
	squads.name = "Squads"
	squads.level = self
	squads.town = town
	add_child(squads)
	battery = preload("res://scripts/battery.gd").new()        # cannon you've taken, and can fire
	battery.name = "Battery"
	battery.level = self
	battery.town = town
	add_child(battery)
	replay = preload("res://scripts/replay.gd").new()
	replay.name = "Replay"
	replay.level = self
	replay.town = town
	add_child(replay)
	town.lodges = Lodges.new()                      # the armouries and the inns: before the paths, which go round them
	town.lodges.name = "Lodges"
	_open_shops()
	town.add_child(town.lodges)
	town.lodges.build(self)
	town.era.blocks.append_array(town.lodges.blocks())
	_paths()
	var c1 := Time.get_ticks_msec()
	paths.shut_gate(false)
	paths.join()
	if Settings.has_arg("clock"):
		print("     clock: paths %d ms, joining %d ms" % [c1 - c0, Time.get_ticks_msec() - c1])
	screen = Screen.new()
	screen.level = self
	add_child(screen)
	screen.visible = not Settings.has_arg("shots") or Settings.has_arg("hud")
	cut = preload("res://scripts/cutscene.gd").new()
	cut.town = town
	add_child(cut)
	town.hud.for_level()
	Sfx.prepare()
	Sfx.loop("wind", true)
	if Sfx.tunes:
		Sfx.tunes.start(NAME)
	for f: Node3D in town.era.fire_nodes:
		Sfx.burn(f)
	if town.rooms:
		town.rooms.stock(self)
	for k: String in SHOPS:
		_signs[k] = Sign.new()                   # what they sell, over their head
		add_child(_signs[k])
		_signs[k].shop(self, k)
		var over := Vector2(SHOPS[k]["who"][1], SHOPS[k]["who"][2]) if SHOPS[k].has("who") else Vector2(SHOPS[k]["at"])
		_signs[k].position = Vector3(over.x, town.floor_at(over.x, over.y) + 2.35, over.y)
		_signs[k].visible = false
		if not SHOPS[k].has("who"):              # (the shops you go into have their own people: rooms.gd)
			continue
		var w: Array = SHOPS[k]["who"]
		_keepers[k] = _stand(w[0], Vector2(w[1], w[2]), w[3], hash(k))
	_level_ready()
	god = Settings.has_arg("god")
	_dress()
	if _host():
		town.set_gold(int(Settings.arg("gold", str(purse.begin_with(purse.saved())))))
		_begin(clampi(int(Settings.arg("stage", str(Net.cfg.get("stage", 1)))), 1, SPAWN_STAGE))
	_ready_ = true


# ------------------------------------------------------------------ the armoury and the inn (lodges.gd)
const Lodges := preload("res://scripts/lodges.gd")
const LodgesAt := preload("res://scripts/data/lodges.gd")
## What hangs on the armoury's racks in each story, and who minds it; the rest (armour, something to throw, good ammunition) comes from the level's own GOODS
const RACKS := {"1241": ["smith", "spear", "bow", "mace", "sword"], "1648": ["hajduk", "szabla", "hornbow", "pistol", "musket", "nadziak"], "maze": ["hajduk", "szabla", "hornbow", "pistol", "musket", "nadziak"],
	"1683": ["smith", "szabla", "hornbow", "pistol", "musket", "koncerz"], "1794": ["smith", "kosa", "szabla", "pistol", "musket"], "haiti": ["polonais", "machete", "szabla", "pistol", "charleville", "lanca"],
	"1920": ["legion", "szabla", "lanca", "revolver", "wz29", "wz28"], "1921": ["insurgent", "axe", "revolver", "wz29", "wz28"], "1943": ["partisan", "vis", "wz29", "blyskawica"], "1945": ["partisan", "vis", "wz29", "blyskawica", "ur"],
	"1981": ["striker"], "1983": ["striker"], "grom": ["operator", "mp5", "carbine", "komar"], "fall": ["trooper", "vis100", "fireaxe", "hunting", "ukm", "komar"], "allotment": ["trooper", "vis100", "fireaxe", "hunting", "grot"], "pocket": ["trooper", "vis100", "hunting", "grot", "ukm", "komar"],
	"hunt": ["trooper", "vis100", "crossbow", "nadziak", "hunting"], "beasts": ["today", "vis100", "crossbow", "nadziak", "hunting"], "dragon": ["today", "vis100", "crossbow", "nadziak", "hunting"], "brewery": ["today", "szabla", "nadziak", "crossbow"]}
const PRICE := {"axe": 15, "spear": 15, "kosa": 20, "machete": 25, "fireaxe": 10, "bow": 25, "szabla": 35, "mace": 35, "sword": 40, "hornbow": 40, "nadziak": 45, "koncerz": 55, "lanca": 45, "crossbow": 45, "pistol": 50, "revolver": 30, "vis": 45, "vis100": 30,
	"musket": 60, "charleville": 60, "wz29": 50, "hunting": 40, "grot": 50, "blyskawica": 80, "mp5": 45, "carbine": 70, "wz28": 80, "ukm": 70, "komar": 45, "ur": 120}


## Up to nine things, one for each number key
func armoury_goods() -> Array:
	var out: Array = (RACKS.get(NAME, ["man"]) as Array).slice(1).filter(func(g: String) -> bool: return _index(g) >= 0)
	for g: String in out:
		if not GOODS.has(g):
			GOODS[g] = [Arms.LIST[_index(g)]["name"], PRICE.get(g, 40), ""]
	var guns: bool = out.any(func(g: String) -> bool: return _good_for(_index(g)))
	for g: String in ["hat", "mail", "shield"]:
		if GOODS.has(g):
			out.append(g)
	for g: String in ["grenade", "pitch", "garlic", "fence"]:
		if g in TRAPS and GOODS.has(g) and out.size() < (8 if guns else 9):
			out.append(g)
	if guns:
		GOODS["ammo"] = [ammo_name(), 12, "the next 20 hits go through armour, and hurt more"]
		out = out.slice(0, 8) + ["ammo"]
	return out.slice(0, 9)


func _open_shops() -> void:
	var i := 0
	for q: Array in LodgesAt.OF.get(NAME, []):
		var z := Vector2(sin(q[3]), cos(q[3]))
		var x := Vector2(cos(q[3]), -sin(q[3]))
		var o := Vector2(q[1], q[2])
		if q[0] == "arms":
			var p := o + x * 0.6 - z * 1.45
			SHOPS["lodge_%d" % i] = {"name": "The armoury", "at": o + x * 0.6 + z * 0.55, "who": [RACKS.get(NAME, ["man"])[0], p.x, p.y, rad_to_deg(PI - float(q[3]))], "say": "Look round. Everything on the wall is for sale, and all of it works.",
				"goods": armoury_goods(), "from": q[4], "to": q[5]}
		else:
			var food: Array = FOOD.keys().filter(func(g: String) -> bool: return GOODS.has(g))
			var p := o - x * 1.2 - z * 2.85
			var who: String = "hwoman" if NAME == "haiti" else ("today_w" if town.year in [1981, 1983, 2003, 2026, 2027, 2032] else "woman")
			SHOPS["lodge_%d" % i] = {"name": "The inn", "at": o - x * 1.2 - z * 1.15, "who": [who, p.x, p.y, rad_to_deg(PI - float(q[3]))], "say": "Sit down, you look terrible. What'll it be?", "goods": food.slice(0, 9), "from": q[4], "to": q[5]}
		i += 1


func _paths() -> void:                    # the way round things
	paths.setup(town, town.era.blocks)


func _exit_tree() -> void:
	paths.finish()


# ------------------------------------------------------------------ the people of the story (data/cast.gd): standing by, with their names over their heads
const Cast := preload("res://scripts/data/cast.gd")
const Tag := preload("res://scripts/nametag.gd")
var _cast: Array = []             # [who they are (cast.gd's line), the figure]

## Where they stand round: where you begin, or the feast
func _cast_at(stage: Variant) -> Vector3:
	return _home() if typeof(stage) == TYPE_INT or _crowd_at() == Vector2.INF else Vector3(_crowd_at().x, town.floor_at(_crowd_at().x, _crowd_at().y), _crowd_at().y)


## A house that's just been put up for this stage isn't solid until the next step of the physics: look again a moment later, and if a wall has come between somebody and the camera, find them another place
func _look_at_cast(stage: Variant) -> void:
	for i in 3:
		await get_tree().physics_frame
	if not is_inside_tree():
		return
	for q: Array in _cast:
		if is_instance_valid(q[1]):
			var at: Vector3 = q[1].global_position
			var fwd := -Basis(Vector3.UP, q[1].rotation.y).z
			var side := fwd.cross(Vector3.UP)
			for c: Vector3 in [at + fwd * 3.3 + side * 1.7 + Vector3.UP * 1.35, at + fwd * 2.3 - side * 0.55 + Vector3.UP * 1.72]:
				if town.walker._wall_between(c, at + Vector3.UP * 1.55):
					_bring_cast(stage)
					return


func _bring_cast(stage: Variant) -> void:
	for q: Array in _cast:
		if is_instance_valid(q[1]):
			q[1].queue_free()
	_cast.clear()
	var l: Array = Cast.here(NAME, stage)
	var home := _cast_at(stage)
	var given: Array = view["mark"] if view["mark"] != null else []
	var look := Vector2(given[0] - home.x, given[1] - home.z).angle() if given.size() == 2 else 0.9
	for i in l.size():
		var best := home
		for k in 24:                         # a few steps away, off to the side of where you're going, where there's room and nobody's shop
			var a := look + (0.9 + 0.55 * i) * (1.0 if k % 2 == 0 else -1.0) + 0.35 * float(k / 2)
			var at := paths.place(paths.nearest(home + Vector3(cos(a), 0, sin(a)) * (5.0 + 0.8 * float(k % 5))))
			var free: bool = paths.open(at) and town.walker.fits(at) and at.distance_to(home) > 3.0 and not town.walker._wall_between(home + Vector3.UP * 1.2, at + Vector3.UP * 1.2)
			if free:                             # and room for the camera in front of them (cutscene.gd "node"): not up against the armoury
				var fwd := Vector3(home.x - at.x, 0, home.z - at.z).normalized()
				var side := fwd.cross(Vector3.UP)
				for c: Vector3 in [at + fwd * 3.3 + side * 1.7 + Vector3.UP * 1.35, at + fwd * 2.3 - side * 0.55 + Vector3.UP * 1.72]:
					free = free and not town.walker._wall_between(c, at + Vector3.UP * 1.55)
			for q: Array in _cast:
				free = free and q[1].position.distance_to(at) > 2.2
			for s: String in SHOPS:
				free = free and SHOPS[s]["at"].distance_to(Vector2(at.x, at.z)) > 3.0
			if free:
				best = at
				break
		if best == home:
			continue
		var f := _stand(l[i][2], Vector2(best.x, best.z), rad_to_deg(atan2(home.x - best.x, -(home.z - best.z))), 7 + absi(hash(l[i][0])) % 90)
		var t := Tag.new()
		f.add_child(t)
		t.named([l[i][0], l[i][1], l[i][3]])
		t.position.y = 2.35
		_cast.append([l[i], f])


## The big scenes before the last pictures (show.gd)
func _big_end() -> Array:
	return preload("res://scripts/show.gd").ending(self)


## What's shown before anything else in a stage: how it came to this (harmonia.gd)
func _first_of_all(_s: int) -> Array:
	return []


## A stage's cut-scene, and then a close look at each of them
func _with_cast(shots: Array) -> Array:
	var out := shots.duplicate()
	for q: Array in _cast:
		if q[0][4] != "":
			out.append({"node": q[1], "from": Vector3.ZERO, "to": Vector3.ZERO, "look": Vector3.ZERO, "secs": 6.0, "title": "%s, %s" % [Tag.Words.of(q[0][0]), Tag.Words.of(q[0][1])], "text": q[0][4]})
	return out


func _host() -> bool:
	return not Net.is_online() or multiplayer.is_server()


func _stand(kind: String, at: Vector2, facing: float, n: int) -> Node3D:
	var f := Folk.new()
	f.setup(kind, n)
	f.hold("")
	f.state = "talk"
	f.position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
	f.rotation.y = -deg_to_rad(facing)
	add_child(f)
	return f


# ------------------------------------------------------------------ what a level does with these
func _level_ready() -> void:              # after the shared things are set up
	pass


func _level_process(_dt: float, _me: Vector3) -> void:      # every frame, on every computer
	pass


func _late(_id: int, _mine: Dictionary) -> void:   # a friend has just come into the level
	pass


func _gated(_s: int) -> bool:             # does this stage have a gate to hold?
	return false


func _stage_start(_s: int) -> void:       # before the stage's view goes out
	pass


func _stage(_s: int) -> void:             # who's there when the stage starts
	pass


func _stable(_s: int) -> void:            # horses and wagons waiting
	pass


func _story(_dt: float) -> void:          # the host, every physics frame
	pass


func _home() -> Vector3:                  # where somebody gets up again
	return town.walker.global_position


func _use(_who: int, _what: String) -> void:     # F on something the level offers
	pass


## Where the crowd comes to at the end, to eat giant pierogi (pierogi.gd). Vector2.INF: nobody comes
func _crowd_at() -> Vector2:
	return Vector2.INF


## Somebody at the feast: most of them eat, some of them cheer
func _enjoy(f: Node3D, id: int) -> void:
	if _crowd_at() == Vector2.INF or absi(id) % 4 == 0:
		f.state = "cheer"
	else:
		f.snack()


## The whole town comes out: every computer makes its own, they're only for looking at
func _crowd(at: Vector2, n := 44) -> void:
	var old: bool = town.year < 1950 and town.year > 0
	var taken: Array = []
	var ring := 0
	while taken.size() < n and ring < 9:
		var r := 7.5 + ring * 1.5
		for i in int(TAU * r / 1.9):
			var a := TAU * i / int(TAU * r / 1.9) + ring * 0.7
			var p := at + Vector2(cos(a), sin(a)) * (r + 0.35 * float(i % 3))
			var q := Vector3(p.x, 0, p.y)
			if taken.size() >= n or absi(hash([ring, i])) % 5 == 0 or not paths.open(q):
				continue
			taken.append(p)
			var f := Folk.new()
			f.setup(("man" if old else "today") if taken.size() % 2 == 0 else ("woman" if old else "today_w"), hash([ring, i]) % 997)
			f.hold("")
			f.position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
			f.rotation.y = atan2(p.x - at.x, p.y - at.y) + 0.5 * float(i % 3 - 1)
			add_child(f)
			_enjoy(f, taken.size())
			_guests.append(f)
		ring += 1
	for s: Vector2 in [Vector2(0, -5.6), Vector2(0, 5.6), Vector2(-8.5, 0), Vector2(8.5, 0)]:           # two platters, where there's room
		var g := at + s
		if paths.open(Vector3(g.x, 0, g.y)):
			var h := Pierogi.heap()
			h.position = Vector3(g.x, town.floor_at(g.x, g.y), g.y)
			add_child(h)
			_platters += 1
			if _platters == 2:
				break


## Everybody has a place of their own at the feast (asked: people stood inside each other, and in the tables): the same places on every computer, worked out once the tables are there.
## The first of them are for those who were in the story (the host sends them there), the rest for the town
var _guests: Array[Node3D] = []
var _seated := Vector3.INF               # the middle of it, once everybody has a place
const FIRST := 56
func _seat() -> void:
	var c := _crowd_at()
	if c == Vector2.INF and "FEAST" in self and not (get("FEAST") as Dictionary).is_empty():
		c = get("FEAST")["at"]
	if c == Vector2.INF:
		return
	for i in 4:                              # (the tables are solid from the next step of the physics on)
		await get_tree().physics_frame
	if not is_inside_tree() or not view["party"]:
		return
	var mid := Vector3(c.x, town.floor_at(c.x, c.y), c.y)
	var not_: Array = []
	for q: Array in _cast:
		if is_instance_valid(q[1]):
			not_.append(q[1].global_position)
	var space := town.get_world_3d().direct_space_state
	var s := SphereShape3D.new()
	s.radius = 0.50
	var look := PhysicsShapeQueryParameters3D.new()
	look.shape = s
	look.collision_mask = 1
	look.margin = 0.0
	look.exclude = [town.walker.get_rid()]
	var spots: Array[Vector3] = []
	var r := 3.4
	while r < 24.0 and spots.size() < FIRST + 52:
		var n := int(TAU * r / 1.65)
		for i in n:
			var a := TAU * i / n + r * 0.7
			var p := Vector3(c.x + cos(a) * r, 0, c.y + sin(a) * r)
			if not paths.open(p):
				continue
			p.y = town.floor_at(p.x, p.z)
			if absf(p.y - mid.y) > 2.6 or not_.any(func(o: Vector3) -> bool: return Vector2(o.x - p.x, o.z - p.z).length() < 1.25):
				continue
			var free := true
			for h: float in [0.62, 1.35]:
				look.transform.origin = p + Vector3.UP * h
				free = free and space.intersect_shape(look, 1).is_empty()
			if free:
				spots.append(p)
		r += 1.6
	_seated = mid
	for q: Array in _cast:                                     # (somebody by name, and there's a table there now)
		if not is_instance_valid(q[1]) or spots.size() < 12:
			continue
		look.transform.origin = q[1].global_position + Vector3.UP * 0.62
		if not space.intersect_shape(look, 1).is_empty():
			var k := 0
			for i in mini(30, spots.size()):
				if spots[i].distance_to(q[1].global_position) < spots[k].distance_to(q[1].global_position):
					k = i
			q[1].global_position = spots[k]
			q[1].rotation.y = atan2(spots[k].x - c.x, spots[k].z - c.y)
			spots.remove_at(k)
	var first := mini(FIRST, spots.size())
	if _host():
		var left: Array[int] = []
		for i in first:
			left.append(i)
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.down or f.kind in Fighter.MACHINES or f.kind in Fighter.BEASTS or f.kind == "pope" or (f.global_position.distance_to(mid) > 60.0 and not cut.playing) or left.is_empty():
				continue
			var best := 0
			for k in left.size():
				if spots[left[k]].distance_to(f.global_position) < spots[left[best]].distance_to(f.global_position):
					best = k
			f.post = spots[left[best]]
			if cut.playing:                          # (nobody walks while the end scene plays: they're there already)
				f.global_position = f.post
				f.yaw = atan2(f.post.x - c.x, f.post.z - c.y)
			left.remove_at(best)
	for i in _guests.size():
		var g := _guests[i]
		if not is_instance_valid(g):
			continue
		if first + i >= spots.size():
			g.queue_free()
			continue
		var p := spots[first + i]
		g.position = p
		g.rotation.y = atan2(p.x - c.x, p.z - c.y) + 0.4 * float(i % 3 - 1)


var _platters := 0
var _next_bite := 3.0
func _feast() -> void:                    # the end
	pass


func _offer(_p: Vector2) -> Array:        # what F would do here, that only this level has: [what, words]
	return []


func _view_changed(_was: Dictionary) -> void:     # something in the view has changed, on every computer
	pass


func _number(_n: int) -> bool:            # a number key, when no shop is open: true if the level used it
	return false


## The words on the panel at the end
func end_words(_e: Dictionary) -> String:
	return ""


## Cut-scenes play in a game, not in the tests or the pictures (unless asked for with --cuts)
func _cuts() -> bool:
	return Settings.has_arg("cuts") or not (Settings.has_arg("test") or Settings.has_arg("shots"))


## Every one of theirs still up, looking for you or not (_foes counts only the ones hunting)
func _enemies() -> int:
	var n := 0
	for id: int in fighters:
		n += int(fighters[id].d["side"] == 1 and not fighters[id].down)
	return n


func _me() -> int:
	return multiplayer.get_unique_id() if Net.is_online() else 1


## Carrying somebody: no hands for a weapon, and no running
func carrying() -> bool:
	return (view.get("carrying", []) as Array).has(_me())


## Several places to go at once (things to carry, things to take apart): [where, what it says]. They're shown instead of the goal's own mark.
func _marks() -> Array:
	return []


func over() -> bool:                      # the fighting's done: nobody gets hurt any more
	return int(view["stage"]) == 4 and _step >= 50


func up_high(p: Vector3) -> bool:         # on the wall, where archers at the gate can see you
	return p.x > 112.0


func cheer() -> void:
	pass


# ------------------------------------------------------------------ what everybody's computer does
func can_fight() -> bool:
	return not down and not blocking and not (kit["arms"] as Array).is_empty() and not carrying() and battery.at < 0


## The music goes by how many of them are near you, awake
var _listen_t := 0.0
func _listen(dt: float) -> void:
	_listen_t -= dt
	if _listen_t > 0.0 or Sfx.tunes == null:
		return
	_listen_t = 0.5
	var near := 0.0
	var me: Vector3 = town.walker.global_position
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if not f.down and int(f.d["side"]) == 1 and not f.has_meta("calm"):
			var d := f.global_position.distance_to(me)
			near += 1.0 if d < 28.0 else (0.4 if d < 60.0 else 0.0)
	Sfx.tunes.heat = 0.0 if view["party"] or cut.playing else near
	Sfx.tunes.hush(bool(view["party"]))


func sound(nm: String, at: Vector3, db := 0.0) -> void:
	Sfx.at(nm, at, db)


func _process(dt: float) -> void:
	courage = maxf(0.0, courage - dt)
	_listen(dt)
	if cut.playing != _hid:               # (nothing of the game on the screen while a cut-scene plays)
		_hid = cut.playing
		screen.visible = not _hid and (not Settings.has_arg("shots") or Settings.has_arg("hud"))
	if (kit["arms"] as Array).is_empty() or carrying():
		town.walker.arms.visible = false
	_hunger(dt)
	if not _work_seen.is_empty():
		_work_on()
	if _aim_throw or _arc_dots:
		_show_throw()
	_tip_t -= dt
	if not _shown_shops and Engine.get_physics_frames() % 20 == 0 and not cut.playing and not Profile.data.get("shops", false):          # the first time you pass somebody who sells things
		for k: String in _signs:
			if _signs[k].visible and _signs[k].global_position.distance_to(town.walker.global_position) < 30.0:
				_shown_shops = true
				screen.say("", "The green signs are over people who sell things. The house that says ARMOURY has weapons and armour: go in and press F.")
				break
	_beat -= dt
	if not down and hp < 35.0 and _beat <= 0.0:             # (Fog Apocalypse's heartbeat)
		_beat = lerpf(0.65, 1.1, hp / 35.0)
		Sfx.near("heart", -4.0 + (35.0 - hp) * 0.15)
	_calm += dt
	if not down and hunger > 25.0 and _calm > 6.0:          # you heal when you're fed: more when you're full
		var by := float(_hard()["heal"])
		var cap := full * (by if hunger > 70.0 else by * 0.7)          # (healing stops there; it never takes health away)
		if hp < cap:
			hp = minf(cap, hp + dt * (2.2 if by < 1.0 else 4.5))
	blocking = bot_block or not town.walker.arms.can_aim() and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not down
	var me: Vector3 = town.walker.global_position
	if shop != "" and (down or Vector2(me.x, me.z).distance_to(SHOPS[shop]["at"]) > 4.5):
		shop = ""
	if Engine.get_process_frames() % 30 == 0:
		for id: int in town.together.people:
			town.together.people[id].lie(view["downs"].has(id))
	_level_process(dt, me)
	if not _host():
		_asked -= dt
		if not _ready_ or ((int(view["stage"]) == 0 or not _let_in) and _asked <= 0.0 and town.together._welcomed):
			_asked = 1.0
			_c_ready.rpc_id(1)
		for id: int in fighters.keys():
			var f: Fighter = fighters[id]
			if not is_instance_valid(f) or (not f.down and f.seen > 3.0):
				if is_instance_valid(f):
					f.queue_free()
				fighters.erase(id)


func _physics_process(dt: float) -> void:
	if not _host() or not _ready_:
		return
	if cut.playing:                         # the story waits while the host watches a cut-scene; friends still hear where everybody is
		_send_fighters(dt)
		return
	_budget = 2
	hush = maxf(0.0, hush - dt)
	var c0 := Time.get_ticks_usec()
	_queue_up()
	_tick_traps(dt)
	_tick_searches(dt)
	_carry()
	_send_more(dt)
	for id: int in fighters.keys():
		if fighters.has(id):               # (somebody may have fallen a moment ago)
			fighters[id].think(dt)
	var c1 := Time.get_ticks_usec()
	_all += dt if not view["party"] else 0.0
	if view["party"] and not cut.playing and _crowd_at() != Vector2.INF:
		_next_bite -= dt
		if _next_bite <= 0.0:
			_next_bite = 14.0
			town.walker.arms.bite()
	_t += dt
	_story(dt)
	_fallen(dt)
	_cool_rage(dt)
	clock["think"] = clock.get("think", 0.0) + (c1 - c0) / 1000.0
	clock["story"] = clock.get("story", 0.0) + (Time.get_ticks_usec() - c1) / 1000.0
	_send_fighters(dt)


func _send_fighters(dt: float) -> void:
	_net_t += dt
	if Net.is_online() and _net_t > 0.08:
		_net_t = 0.0
		_net_n += 1
		var a := PackedFloat32Array()
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if not f.down and (not f.has_meta("held") or f.speed_now > 0.05 or (id + _net_n) % 8 == 0):          # (two hundred people behind wire who stand still: now and then is enough)
				a.append_array([id, Fighter.NAMES.find(f.kind), f.global_position.x, f.global_position.y, f.global_position.z, f.yaw, f.hp])
		for from in range(0, a.size(), 7 * 40):          # (forty at a time: more doesn't fit in one packet, and a cut-up one gets lost far more often)
			for id: int in town.together._here:
				_s_fighters.rpc_id(id, a.slice(from, from + 7 * 40))


# ------------------------------------------------------------------ you: health, food, shops, the well, the bell
## Armour (asked: it should be clear, and get better): none, the first you buy, and a stronger one. How much of a blow gets through each.
const ARMOUR := {"hat": [1.0, 0.86, 0.78], "mail": [1.0, 0.62, 0.50]}
const PAY := 3.0                          # what an invader's worth, against what's written in fighter.gd (asked: more gold for each)

func less(what: String) -> float:
	return float(ARMOUR[what][clampi(int(kit[what]), 0, 2)])


## One line of a shop: [name, price, what it does, have you got the best of it]
func ware(item: String, mine: Dictionary) -> Array:
	var g: Array = GOODS[item]
	if ARMOUR.has(item) and int(mine[item]) == 1:
		return ["%s, a stronger one" % g[0], int(roundf(int(g[1]) * 1.6)), "%d%% less harm instead of %d%%" % [roundi((1.0 - float(ARMOUR[item][2])) * 100.0), roundi((1.0 - float(ARMOUR[item][1])) * 100.0)], false]
	return [g[0], int(g[1]), g[2], (ARMOUR.has(item) and int(mine[item]) >= 2) or (item == "shield" and mine["shield"]) or (_index(item) >= 0 and mine["arms"].has(_index(item)))]


## Weapons get better too (asked): up to three times each, for gold, wherever somebody sells weapons, armour or traps. kit["up"]: weapon -> how many times
const BETTER := {"dmg": 1.18, "reach": 1.10, "every": 0.92}
const BETTER_COST := [30, 55, 90]

func made(arm: int, mine: Dictionary) -> int:
	return clampi(int((mine.get("up", {}) as Dictionary).get(arm, 0)), 0, BETTER_COST.size())


## This weapon as good as it's been made
func tuned(arm: int, mine: Dictionary, more := 0) -> Dictionary:
	var w: Dictionary = Arms.LIST[arm].duplicate()
	w["i"] = arm
	var n := made(arm, mine) + more
	for q: String in BETTER:
		w[q] = float(w[q]) * pow(BETTER[q], n)
	return w


func smithy(k: String) -> bool:
	return SHOPS.has(k) and (SHOPS[k]["goods"] as Array).any(func(g: String) -> bool: return ARMOUR.has(g) or g in TRAPS or _index(g) >= 0)


## U in a shop: the weapon in your hand, made better
func improve() -> void:
	var arm: int = town.walker.arms.now
	if shop == "" or not smithy(shop) or not town.walker.arms.visible:
		return
	if _host():
		_improve(1, shop, arm)
	else:
		_c_improve.rpc_id(1, shop, arm)


func _improve(who: int, k: String, arm: int) -> void:
	var mine := _kit_of(who)
	if not smithy(k) or not (mine["arms"] as Array).has(arm) or arm == 26 or not _near(who, SHOPS[k]["at"], 6.0) or int(view["stage"]) < SHOPS[k]["from"] or int(view["stage"]) > SHOPS[k]["to"]:
		return
	var n := made(arm, mine)
	if n >= BETTER_COST.size():
		_tell(who, SHOPS[k]["name"], "It doesn't get any better than that.")
		return
	if not town.together.pay(who, -int(BETTER_COST[n])):
		_tell(who, SHOPS[k]["name"], "Come back with %d gold złoty." % int(BETTER_COST[n]))
		return
	if not mine.has("up"):
		mine["up"] = {}
	mine["up"][arm] = n + 1
	_give(who, mine, arm)


## Who somebody is, for the screen when you point at them: [words, is it an enemy]. Nobody still "calm" is given away as a friend.
const Marks := preload("res://scripts/marks.gd")
func who_is(f: Fighter) -> Array:
	var foe := int(f.d["side"]) == 1
	var k: String = f.kind if f.kind != "soldier" else "soldier/" + f.folk.army
	if not foe and preload("res://scripts/nametag.gd").TAGS.has(k):          # (his name's over his head)
		return [str(preload("res://scripts/nametag.gd").TAGS[k][0]), false]
	if foe:
		return [str(Marks.NAMES.get(k, "Enemy")), true]
	return ["" if f.kind in ["horse", "cart", "deer", "goat", "mothgone", "bigfriend"] else ("On your side" if f.d["how"] != "" else "One of ours: don't shoot"), false]


## Which army a soldier of 2027 or 2032 belongs to: by the stage, a handful at a time (ids come one after another, and are the same on every computer)
var hush := 0.0                    # (the host) this long the machines stand still (level_pocket.gd: Liberty's getting in)
var ARMIES := {}                  # stage -> ["ru", "de", "eu"]
func army(id: int) -> String:
	var l: Array = ARMIES.get(int(view["stage"]), ["ru", "de", "eu"])
	return str(l[(absi(id) / 5) % l.size()])


func worth(f: Fighter) -> int:
	var n := int(f.d["gold"])
	return int(ceilf(n * (PAY if n < 20 else 1.5) * float(_hard()["pay"])))


## Loyalty to Poland: a point for each invader you stop yourself, more for a mission done
func _loyal(points: int) -> void:
	var was := full
	if Profile.loyal(points):
		hp = minf(full, hp + full - was)
		screen.title(Ranks.RANKS[Ranks.rank(int(Profile.data["loyalty"]))][1], "Loyalty to Poland: you're tougher now, +10 health")
		Sfx.near("coin")


func hurt_me(dmg: float, from: Vector3, how: String) -> void:
	if down or god or view["party"]:
		return
	var k := 1.0
	k *= less("mail") * less("hat")
	if battery.at >= 0:                                  # behind a cannon, or down in a turret with your head out
		k *= 0.70 if battery.turret(battery.at) < 0 else 0.35
	if courage > 0.0:
		k *= 0.8
	var to: Vector3 = from - town.walker.global_position
	to.y = 0.0
	var facing: float = (-town.walker.global_basis.z).dot(to.normalized())
	if how == "gaze":                                    # the basilisk's look: turn away from it, or show it itself (level_brewery.gd)
		if facing < 0.30:
			screen.say("", "You looked away in time.")
			return
		if blocking:
			sound("clang", town.walker.cam.global_position + to.normalized() * 0.5)
			if _host():
				_use(1, "mirror")
			else:
				_c_use_thing.rpc_id(1, "mirror")
			return
	if blocking and facing > 0.25:
		var far_ := how in ["bow", "gun", "mg"]
		k *= 0.12 if kit["shield"] else (0.55 if not far_ else 1.0)
		sound("clang" if not far_ else "thunk", town.walker.cam.global_position + to.normalized() * 0.5)
	hp -= dmg * k
	replay.struck(from, how, dmg * k)
	_calm = 0.0
	if blood and dmg * k > 4.0:
		bleed(town.walker.global_position + Vector3.UP * 1.0, -to, 6)
	var side_: float = town.walker.global_basis.x.dot(to.normalized())
	screen.flash(clampf(dmg * k / 22.0, 0.15, 1.0), "front" if facing > 0.6 else ("behind" if facing < -0.6 else ("right" if side_ > 0.0 else "left")))
	town.walker.shake(clampf(dmg * k / 30.0, 0.1, 0.7))
	if k > 0.3:
		Sfx.near("hurt")
	town.walker.jolt(clampf(dmg * k * 0.004, 0.01, 0.10), signf(town.walker.global_basis.x.dot(to)))
	if hp <= 0.0:
		hp = 0.0
		down = true
		shop = ""
		town.walker.get_off()                  # (off the horse, if you were on one)
		town.walker.lie_down(true)
		replay.show_it()
		screen.title("You're down", "")
		screen._title.text = replay.words[0]
		screen._under.text = replay.words[1]
		if _host():
			_down(1)
		else:
			_c_down.rpc_id(1)


func get_up(at: Vector3, health: float) -> void:
	replay.stop()
	if down:
		screen.title("", "")
	hp = full if health >= 100.0 else health
	down = false
	town.walker.lie_down(false)
	town.walker.place(at, town.walker.rotation.y)


var _hungry_said := false
func _hunger(dt: float) -> void:
	if down or view["party"] or int(view["stage"]) == 0:
		return
	var w: CharacterBody3D = town.walker
	var how := float(_hard()["hunger"])
	if how <= 0.0:                            # easy: nobody has to eat
		hunger = 100.0
		return
	var rate := 0.15 * how * (2.4 if w.ride == "" and w.pace() > 4.0 else (0.6 if w.ride != "" else 1.0))
	hunger = maxf(0.0, hunger - rate * dt)
	if hunger <= 0.0 and hp > 15.0:
		hp -= dt * 0.35                      # starving: slowly, never all the way
	if hunger < 25.0 and not _hungry_said:
		_hungry_said = true
		screen.say("", "You're hungry. R to eat." if _has_food() else "You're hungry. R to eat; %s." % FOOD_HINT)
	elif hunger > 35.0:
		_hungry_said = false


func _has_food() -> bool:
	for f: String in kit["food"]:
		if int(kit["food"][f]) > 0:
			return true
	return false


## Too hungry to run (or carrying somebody)
func weary() -> bool:
	return hunger <= 0.0 or carrying()


## R: eat whatever does most good now (food for hunger, health for wounds), wasting least
func eat() -> void:
	if down:
		return
	if view["party"]:                       # at a feast there's always another pieróg
		town.walker.arms.bite()
		return
	var best := ""
	var score := 6.0
	for f: String in kit["food"]:
		if int(kit["food"][f]) <= 0:
			continue
		var q: Array = FOOD[f]
		var good := minf(q[0], 100.0 - hunger) + minf(q[1], full - hp) * 1.3 - maxf(0.0, q[0] - (100.0 - hunger)) * 0.2
		if f in ["beer", "honeybeer"] and courage <= 0.0:
			good += 4.0
		if good > score:
			score = good
			best = f
	if best == "":
		screen.say("", "Nothing to eat: %s." % FOOD_HINT if not _has_food() else ("You're not hungry." if float(_hard()["hunger"]) > 0.0 else "You're not hurt."))
		return
	kit["food"][best] = int(kit["food"][best]) - 1
	hunger = minf(100.0, hunger + float(FOOD[best][0]))
	hp = minf(full, hp + float(FOOD[best][1]))
	if best in ["beer", "honeybeer"]:
		courage = 60.0
	if best == "pierogi":
		town.walker.arms.bite()
	else:
		Sfx.near("eat")
	if _host():
		_kits[Profile.player_id()] = kit
	else:
		_c_ate.rpc_id(1, best)


## What F would do here: [what, words]
func offer() -> Array:
	if down:
		return []
	if view["party"]:                     # (only what the level has for the end, and the way on)
		var last := _offer(Vector2(town.walker.global_position.x, town.walker.global_position.z))
		return ["next", ("F   On to the next phase" if not NAME in MONSTERS else "F   On to the next quest") if next_level() != "ages" else "F   And so, after eight hundred years..."] if last.is_empty() and next_level() != "" and _host() and not cut.playing else last
	var p := Vector2(town.walker.global_position.x, town.walker.global_position.z)
	var s: int = view["stage"]
	if town.high and town.high.offer() != "":
		return ["climb", town.high.offer()]
	if battery.at >= 0:
		return ["gunoff", ""]                 # (battery.gd says it, out of your way)
	if battery.near() >= 0:
		return ["gun", "F   Fire this cannon" if battery.turret(battery.near()) < 0 else "F   Climb into the turret"]
	if town.walker.ride != "":
		return ["getoff", "F   Get down" if town.walker.ride == "horse" else "F   Get off the wagon"]
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.kind in ["horse", "cart"] and not f.down and p.distance_to(Vector2(f.global_position.x, f.global_position.z)) < (2.8 if f.kind == "horse" else 4.2):
			return ["mount:%d" % id, "F   Ride the horse" if f.kind == "horse" else "F   Drive the wagon (people can ride in the back)"]
	var errand: Array = extras.offer(p)
	if not errand.is_empty():
		return errand
	if town.lodges:
		var b: Array = town.lodges.offer(town.walker.global_position)
		if not b.is_empty() and b[0] == "board":
			return b
	for k: String in SHOPS:
		if s >= SHOPS[k]["from"] and s <= SHOPS[k]["to"] and p.distance_to(SHOPS[k]["at"]) < 3.2 and town.walker.global_position.y < town.height(p.x, p.y) + 2.0:
			return ["shop:" + k, "F   " + SHOPS[k]["name"]]
	for q: Array in view.get("found", []):
		if p.distance_to(Vector2(q[2], q[3])) < 1.9:
			return ["find:%d" % q[0], "F   Take it: %s" % find_name(q[1])]
	for q: Array in view.get("search", []):
		if int(q[4]) == 0 and p.distance_to(Vector2(q[2], q[3])) < 2.0 and not _searched_now():
			return ["search:%d" % q[0], Caches.NAMES.get(str(q[1]), "")]
	if town.lodges:
		var o: Array = town.lodges.offer(town.walker.global_position)
		if not o.is_empty() and not (o[0] == "rest" and _rested == int(view["stage"])):
			return o
	if town.rooms:
		var o: Array = town.rooms.comfort(town.walker.global_position, hp < full - 1.0 and _rested != int(view["stage"]))
		if not o.is_empty():
			return o
	if view["well"] and p.distance_to(WELL) < 4.2:
		return ["well", "F   Go down the well on the rope"]
	if view["bell"] and p.distance_to(BELL) < 3.4:
		return ["bell", "F   Ring the chapel bell"]
	return _offer(p)


func interact() -> void:
	if shop != "":
		shop = ""
		return
	var o := offer()
	if o.is_empty():
		return
	if o[0] == "board":
		_read_board()
		return
	if str(o[0]).begins_with("home:"):
		var said: String = town.rooms.at_home(str(o[0]).substr(5))
		if said != "":
			screen.say("", said)
		return
	if o[0] == "rest":
		_rest_a_while()
		return
	if o[0] == "gun":
		battery.man(battery.near())
		return
	if o[0] == "gunoff":
		battery.leave()
		return
	if o[0] == "climb":                      # (up a tower: every computer for itself, the others see where you are)
		town.high.use()
		return
	if o[0] == "getoff":
		var w: CharacterBody3D = town.walker
		var at := w.global_position
		var yaw := w.rotation.y
		w.get_off()
		w.step_down(1.4, 1.8)
		if _host():
			_getoff(1, at, yaw)
		else:
			_c_getoff.rpc_id(1, at, yaw)
		return
	if o[0].begins_with("mount:"):
		if _host():
			_mount(1, int(o[0].substr(6)))
		else:
			_c_mount.rpc_id(1, int(o[0].substr(6)))
		return
	if o[0] == "next":
		_go_on()
		return
	if o[0].begins_with("shop:"):
		if not Profile.data.get("shops", false):          # (you know now what the green signs are)
			Profile.data["shops"] = true
			Profile.save()
		shop = o[0].substr(5)
		if _said != shop:
			_said = shop
			screen.say(SHOPS[shop]["name"], SHOPS[shop]["say"])
	elif _host():
		_thing(1, o[0])
	else:
		_c_use_thing.rpc_id(1, o[0])


## The whole story, phase by phase
const STORY := ["fall", "allotment", "1241", "1648", "maze", "1683", "1794", "haiti", "1920", "1921", "1943", "1945", "1981", "1983", "grom", "pocket"]
## The other campaign: folk tales, not history (menu.gd SIDES)
const MONSTERS := ["hunt", "beasts", "dragon", "brewery"]
func next_level() -> String:
	var all: Array = MONSTERS if NAME in MONSTERS else STORY
	var i := all.find(NAME)
	return all[i + 1] if i >= 0 and i + 1 < all.size() else ""


## Everybody goes on to the next phase together
func _go_on() -> void:
	var c: Dictionary = Net.cfg.duplicate()
	c["level"] = next_level()
	c["year"] = town.LEVELS[next_level()][0] if town.LEVELS.has(next_level()) else 0
	c["stage"] = 1
	Profile.reached(next_level(), 1)
	Settings.args.erase("level")               # (started from the command line: the rest of the story isn't)
	Settings.args.erase("stage")
	Settings.args.erase("year")
	if Net.is_online():
		Net.start_game(c)
	else:
		Net.start_offline(c)


func number(n: int) -> void:
	if battery.at >= 0:                     # (at a cannon: which shot)
		battery.choose(n - 1)
		return
	if shop == "" and not view["party"] and _number(n):           # (the level's own use for 1, 2, 3: answering a riddle)
		return
	if shop == "":                          # the weapon with that number (weapon_bar.gd)
		var arms: Node3D = town.walker.arms
		if n >= 1 and n <= arms.owned.size() and arms.now != arms.owned[n - 1]:
			arms.take(arms.owned[n - 1])
		return
	if n < 1 or n > SHOPS[shop]["goods"].size():
		return
	var item: String = SHOPS[shop]["goods"][n - 1]
	if _host():
		_buy(1, shop, item)
	else:
		_c_buy.rpc_id(1, shop, item)


func has_shot(arm: int) -> bool:
	if arm != 1:
		return true
	if bolts <= 0:
		screen.say("", AMMO_HINT)
		return false
	bolts -= 1
	return true


## Puts on and picks up what the kit says
func _dress(now := -1) -> void:
	var a: Array[int] = []
	for i: Variant in kit["arms"]:
		a.append(int(i))
	a.sort()
	if a.is_empty():                       # empty hands
		var only: Array[int] = [town.walker.arms.now]
		town.walker.arms.owned = only
		town.walker.arms.visible = false
		return
	town.walker.arms.visible = true
	town.walker.arms.owned = a
	if now >= 0 and a.has(now):
		town.walker.arms.take(now)
	elif not a.has(town.walker.arms.now):
		town.walker.arms.take(a[0])


func strike(id: int, arm: int, from: Vector3, head: bool) -> void:
	if fighters.has(id):
		var f: Fighter = fighters[id]
		var good: bool = arm >= 0 and int(kit.get("good", 0)) > 0 and _good_for(arm)
		if good and not _host():                             # (the host counts too, _strike; this is so that a friend sees it)
			kit["good"] = int(kit["good"]) - 1
		var iron: bool = f.d.has("armour") and arm >= 0 and not Arms.LIST[arm].has("pierce") and not good
		var machine: bool = f.kind in Fighter.WHEELS or f.kind in ["robot", "drone"]
		sound(("iron" if machine else "clang") if iron or machine else "hit", f.heart())
		if not f.kind in Fighter.MACHINES and not f.kind in Fighter.SOFT and f.kind != "utopek":
			bleed(f.heart(), f.global_position - town.walker.global_position, 10)
		puff(f.heart(), Color(0.2, 0.2, 0.2) if f.kind in Fighter.QUIET else (Folk.DEEL[absi(id) % 5] if f.d["side"] == 1 and f.kind != "utopek" else Color(0.45, 0.50, 0.42)), 9)
		screen.hit(false)
		Sfx.near("tick")
		_struck[id] = Time.get_ticks_msec()
		if iron and _tip_t <= 0.0 and f.kind == "heavy":
			_tip_t = 40.0
			screen.say("", "Iron! A mace or a crossbow goes through it; a blade mostly doesn't.")
		if iron and _tip_t <= 0.0 and (f.kind in Fighter.WHEELS or f.kind == "robot"):          # (asked: people went on shooting at it with whatever they had)
			_tip_t = 12.0
			var how: Array = preload("res://scripts/data/recon.gd").stops(self, f.kind, int(view["stage"]))
			if how.is_empty():
				screen.say("", "It's bouncing off! Get behind something and let it pass, or keep shooting: a little gets through.")
			else:
				var names: Array = how.slice(0, 2).map(func(q: Array) -> String: return Tag.Words.of(q[0]) + ("" if q[1] == "" else " (%s)" % Tag.Words.of(q[1])))
				screen.say("", "It's bouncing off! This gets through: %s." % ", ".join(names))
	if _host():
		_strike(1, id, arm, from, head)
	else:
		_c_strike.rpc_id(1, id, arm, from, head)


# ------------------------------------------------------------------ the host: questions the fighters ask
func may_path() -> bool:
	_budget -= 1
	return _budget >= 0


func standing() -> Array[int]:
	var out: Array[int] = []
	if not _downs.has(1):
		out.append(1)
	for id: int in town.together._here:
		if not _downs.has(id) and town.together._moves.has(id):
			out.append(id)
	return out


func place_of(key: int) -> Vector3:
	if key < 0:
		return fighters[key].global_position if fighters.has(key) and not fighters[key].down else Vector3.INF
	if _downs.has(key):
		return Vector3.INF
	if key == 1:
		return town.walker.global_position
	return town.together._moves[key][0] if town.together._moves.has(key) else Vector3.INF


func inside(p: Vector3) -> bool:
	return Paths.inside(p)


func gate_between(a: Vector3, b: Vector3) -> bool:
	return town.era.gate_shut > 0.5 and not inside(a) and inside(b)


func on_the_wall() -> int:
	var best := 0
	for k in standing():
		var p := place_of(k)
		if inside(p) and up_high(p) and (best == 0 or randf() < 0.5):
			best = k
	if best == 0:
		for id: int in fighters:
			if fighters[id].kind == "bowman" and not fighters[id].down:
				return id
	return best


func sees(a: Vector3, b: Vector3) -> bool:
	return town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, [town.walker.get_rid()])).is_empty()


## Who to go for: players first, then whoever is near
func choose(f: Fighter) -> int:
	var best := 0
	var far := 1e9
	var here := f.global_position
	if f.d["side"] == 1:
		for k in standing():
			var d := here.distance_to(place_of(k))
			if town.high and town.high.up(place_of(k)) and not sees(f.heart(), place_of(k) + Vector3.UP * 1.2):          # (up a tower and out of sight: whoever's on the ground first)
				d *= 2.5
			if d < far:
				far = d
				best = k
	for id: int in fighters:
		var o: Fighter = fighters[id]
		if o.down or o.d["side"] == f.d["side"] or o.kind in ["ram", "horse", "cart", "fieldgun", "deer", "goat", "mothgone", "bigfriend"]:
			continue
		if o.has_meta("held"):          # (behind the wire, or running out of it: 2032)
			continue
		if f.kind in Fighter.QUIET and o.d["how"] == "":          # (today's soldiers have orders: they don't shoot at people walking away)
			continue
		if o.has_meta("perch") and not sees(f.heart(), o.heart()):          # (up on a roof: only for whoever can see him)
			continue
		if f.kind == "hero" and o.kind == "drone":          # (his fists don't reach the sky)
			continue
		var d := here.distance_to(o.global_position) * (1.0 if f.d["side"] == 0 else (1.7 if o.d["how"] == "" else 1.2))
		if d < far:
			far = d
			best = id
	var limit := 400.0 if f.hunt else (float(f.d["reach"]) if f.has_meta("hold") else (26.0 if f.alert <= 0.0 else 150.0))          # (awake: somebody has been shooting at them)
	if f.d["side"] == 0:
		limit = 46.0 if f.d["how"] == "bow" else (58.0 if f.d["how"] == "gun" else (90.0 if f.kind == "hero" else 24.0))
		if f.task != Vector3.INF and f.busy:          # (in a squad that has somebody to fight)
			limit = 75.0 if f.d["how"] == "gun" else 48.0
	return best if far < limit else 0


## A little cloud of snow, or of cloth, where something lands (after Fog Apocalypse's fx.impact)
func puff(at: Vector3, col: Color, n: int) -> void:
	if town.fx != null:
		town.fx.cloud(at, col, n)


## Who's going for whom, nearest first: worked out once a frame, so asking is cheap
var _queues := {}
func _queue_up() -> void:
	_queues.clear()
	for id: int in fighters:
		var o: Fighter = fighters[id]
		if o.down or o.d["side"] != 1 or o.d["how"] in ["bow", "gun", "mg", "ram", ""] or o.target == 0:
			continue
		if not _queues.has(o.target):
			_queues[o.target] = []
		_queues[o.target].append(o)
	for k: int in _queues:
		var to := place_of(k)
		if to != Vector3.INF:
			_queues[k].sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.global_position.distance_squared_to(to) < b.global_position.distance_squared_to(to))


## Three of them at somebody already
func crowded(key: int, f: Fighter) -> bool:
	return _queues.has(key) and _queues[key].find(f) >= 3


func apart(f: Fighter) -> Vector3:
	if (Engine.get_physics_frames() + absi(f.id)) % 3 != 0:          # (every third frame is plenty)
		return f._apart
	var out := Vector3.ZERO
	var p := f.global_position
	for id: int in fighters:
		var o: Fighter = fighters[id]
		if o == f or o.down:
			continue
		var v := p - o.global_position
		v.y = 0.0
		var l := v.length()
		if l < 1.5 and l > 0.01:
			out += v / l * (1.5 - l) * 0.7
	f._apart = out
	return out


# ------------------------------------------------------------------ the host: blows
func acted(id: int, how: String) -> void:
	_act(id, how)
	for p: int in town.together._here:
		_s_act.rpc_id(p, id, how)


func _act(id: int, how: String) -> void:
	replay.acted(id, how)
	if fighters.has(id) and is_instance_valid(fighters[id]):
		fighters[id].act(how)
		if how in ["cut", "stab"]:
			sound("swing", fighters[id].heart())


const GD := preload("res://scripts/data/game_data.gd")
func _hard() -> Dictionary:
	var how := str(Settings.arg("difficulty", Net.cfg.get("difficulty", "normal")))
	var d: Dictionary = GD.DIFFICULTY.get(how, GD.DIFFICULTY["normal"])
	if _beaten > 0 and how != "hard":                 # lost this stage before: blows hurt less each time, down to a third, and fewer come
		d = d.duplicate()
		d["hurt"] = float(d["hurt"]) * maxf(0.35, 1.0 - 0.17 * _beaten)
		d["many"] = float(d["many"]) * maxf(0.7, 1.0 - 0.1 * _beaten)
	return d


func blow(f: Fighter, key: int, dmg: float) -> void:
	if key > 0:
		dmg *= float(_hard()["hurt"]) * _cover(key)
	if over():
		return
	if key > 0:
		if key == 1:
			hurt_me(dmg, f.global_position, f.d["how"])
		else:
			_s_hurt.rpc_id(key, dmg, f.global_position, f.d["how"])
	elif fighters.has(key):
		var dir := f.global_position.direction_to(place_of(key))
		if f.kind == "hero":                           # his fists: machines too, and they go flying
			if fighters[key].kind in Fighter.MACHINES:
				dmg *= 3.0
			var big: bool = fighters[key].kind in Fighter.MACHINES
			_pow(fighters[key].heart(), dir, big)
			for p: int in town.together._here:
				_s_pow.rpc_id(p, fighters[key].heart(), dir, big)
			dir *= 2.0                                 # (longer than one: they're sent flying, fighter.gd fall())
		_take(key, dmg, dir, 0)
		if fighters.has(key):
			fighters[key].stagger(dir.normalized(), 0.6 if f.kind != "hero" else 3.0)


## How much of a shot gets to you where you're standing (behind sandbags on the castle's wall: level_pocket.gd)
func _cover(_key: int) -> float:
	return 1.0


## The leader's fists: seen and heard on every computer
func _pow(at: Vector3, dir: Vector3, big: bool) -> void:
	sound("boom", at, -4.0 if big else -8.0)
	sound("clang" if big else "thunk", at)
	preload("res://scripts/punch.gd").burst(town, at, dir, big)
	var d: float = town.walker.global_position.distance_to(at)
	if d < 25.0:
		town.walker.shake((0.45 if big else 0.2) * (1.0 - d / 25.0))


func arrow(f: Fighter, key: int) -> void:
	var a: Vector3 = f.heart() + Vector3.UP * 0.25
	var at := place_of(key)
	var b := at + Vector3(randfn(0, 0.22), 1.1 + randfn(0, 0.2), randfn(0, 0.22))
	var secs := a.distance_to(b) / 42.0
	_fly(a, b, secs)
	for p: int in town.together._here:
		_s_arrow.rpc_id(p, a, b, secs)
	await get_tree().create_timer(secs, false, true).timeout
	if not is_instance_valid(f) or not is_inside_tree():
		return
	var now := place_of(key)
	if now != Vector3.INF and now.distance_to(at) < 0.85:          # (step aside and it misses)
		blow(f, key, float(f.d["dmg"]))


## A shot from a gun: a tracer and a crack, and it hits or it doesn't (farther, running, or behind something: less often)
## The basilisk looks at somebody: what comes of it is decided where they are, by which way they're facing (hurt_me)
func gaze(f: Fighter, key: int, dmg: float) -> void:
	if over() or key < 0:
		return
	dmg *= float(_hard()["hurt"])
	if key == 1:
		hurt_me(dmg, f.global_position, "gaze")
	else:
		_s_hurt.rpc_id(key, dmg, f.global_position, "gaze")


## Somewhere that calls a creature more than you do (a lit lamp, for the moth man): Vector3.INF, unless the level says otherwise
func lure(_f: Fighter) -> Vector3:
	return Vector3.INF


func shot(f: Fighter, key: int) -> void:
	var at := place_of(key)
	if at == Vector3.INF:
		return
	var a: Vector3 = f.muzzle()
	var b := at + Vector3(0, 1.5 if key > 0 else 1.0, 0)          # (a player's head and shoulders show over sandbags)
	var far := a.distance_to(b)
	var moving: bool = key == 1 and town.walker.pace() > 4.0
	var hit := sees(a, b) and randf() < clampf(1.12 - far / float(f.d["reach"]), 0.22, 0.8) * (0.6 if moving else 1.0)
	if not hit:
		b += Vector3(randfn(0, 1.4), randfn(0, 0.9), randfn(0, 1.4))
		b = a + (b - a).normalized() * (far + 25.0)
	var loud: String = f.d.get("sound", "mg" if f.d["how"] == "mg" else ("mosin" if town.year < 1960 else ("ak" if f.kind == "gunman" or (f.kind == "soldier" and army(f.id) == "ru") else "rifle")))
	if f.kind == "soviet" and f.id % 3 == 0:
		loud = "ppsh"
	a = f.barrel()
	_tracer(a, b, loud)
	for p: int in town.together._here:
		_s_tracer.rpc_id(p, a, b, loud)
	if hit:
		blow(f, key, float(f.d["dmg"]))


func _tracer(a: Vector3, b: Vector3, loud: String) -> void:
	sound(loud, a, -3.0)
	if loud == "musket":                       # black powder: a white cloud where they stand
		puff(a + (b - a).normalized() * 1.2, Color(0.88, 0.88, 0.86), 14)
	var on := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, [town.walker.get_rid()]))
	if not on.is_empty():
		b = on["position"]
	var wet := loud == "splash"
	if loud == "hex":                          # a witch's green fire
		Shot.fire(town, a, b, {"col": Color(0.35, 1.0, 0.30), "hit": not on.is_empty(), "normal": on.get("normal", Vector3.UP), "water": false})
		return
	Shot.fire(town, a, b, {"col": Color(0.55, 0.75, 0.95) if wet else Color(1.0, 0.55, 0.22), "hit": not on.is_empty(), "normal": on.get("normal", Vector3.UP), "water": wet})


func _fly(a: Vector3, b: Vector3, secs: float) -> void:
	replay.arrow(a, b, secs)
	sound("twang", a)
	var on := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(b, b + (b - a).normalized() * 40.0, 1, [town.walker.get_rid()]))
	if not on.is_empty():                  # one that misses goes on until it sticks in something
		secs *= (on["position"] as Vector3).distance_to(a) / maxf(a.distance_to(b), 0.1)
		b = on["position"]
	var m := MeshInstance3D.new()
	m.mesh = _arrow_mesh()
	m.material_override = town._paintbox(Color(0.55, 0.42, 0.27))
	town.add_child(m)
	m.global_position = a
	if a.distance_to(b) > 0.2:
		m.look_at(b, Vector3.UP if absf(a.direction_to(b).y) < 0.95 else Vector3.RIGHT)
	var t := m.create_tween()
	t.tween_property(m, "global_position", b, secs)
	t.tween_callback(func() -> void: sound("thunk", b, -4.0))
	t.tween_interval(12.0)
	t.tween_callback(m.queue_free)


static var _arrow_m: BoxMesh
static func _arrow_mesh() -> Mesh:
	if _arrow_m == null:
		_arrow_m = BoxMesh.new()
		_arrow_m.size = Vector3(0.018, 0.018, 0.75)
	return _arrow_m


func _strike(who: int, id: int, arm: int, from: Vector3, head: bool) -> void:
	if fighters.has(id) and not fighters[id].down and int(fighters[id].d["side"]) == 0 and not fighters[id].kind in ["horse", "cart", "deer", "goat"] and arm != TRAMPLE:
		if _ours_t < Time.get_ticks_msec():          # (nobody of yours is ever hurt by you; but you should know)
			_ours_t = Time.get_ticks_msec() + 5000
			_tell(who, "", "That's one of ours! Enemies have a red arrow over them.")
		return
	if not fighters.has(id) or fighters[id].down or fighters[id].d["side"] == 0:
		return
	var f: Fighter = fighters[id]
	if f.kind == "fieldgun":              # (bronze: it's the crew you want)
		if _tip_t <= 0.0:
			_tip_t = 12.0
			_tell(who, "", "That's solid bronze. It's the men round it you want!")
		return
	if arm == TRAMPLE:                    # ridden down by a horse or a wagon
		if f.kind in ["chief", "ram"]:
			return
		_take(id, 55.0 if _riders.get(who, "") == "cart" else 38.0, from, who)
		return
	var w: Dictionary = tuned(arm, _kit_of(who)) if who > 0 else Arms.LIST[arm]
	var dmg := float(w["dmg"])
	if w["id"] == "kopia" and _riders.get(who, "") == "horse":          # the hussar's lance, at the gallop: what it was made for
		dmg *= 2.5
	if w["id"] == "lanca" and _riders.get(who, "") == "horse":
		dmg *= 2.0
	if arm == 9 and _riders.get(who, "") == "horse":          # a spear from horseback, at the gallop
		dmg *= 1.6
	if head:
		dmg *= 1.7
	dmg *= 1.0 + _rage_of(who) * 0.005                  # rage: up to half as much again
	if f.kind in ["strzyga", "poludnica"] and w["kind"] in ["shot", "auto", "bolt"]:          # (bullets barely slow what's already dead: iron, up close)
		dmg *= 0.3
		if _tip_t <= 0.0:
			_tip_t = 30.0
			_tell(who, "", "Bullets barely slow her. The old stories say iron, up close: the axe!")
	var good: bool = who > 0 and int(_kit_of(who).get("good", 0)) > 0 and _good_for(arm)          # good ammunition: through armour, and a quarter more
	if good:
		_kit_of(who)["good"] = int(_kit_of(who)["good"]) - 1
		dmg *= 1.25
	if f.d.has("armour") and not w.has("pierce") and not good:
		dmg *= float(f.d["armour"])
	if f.kind == "ram":
		dmg *= 0.12 if w["kind"] == "bolt" else 1.0
	if f.kind == "chief":
		if arm != 1:
			_tell(who, "", "It doesn't even slow him down. Only the crossbow from the well will do it.")
			return
		dmg = 1000.0
	_take(id, dmg, from, who)


func _take(id: int, dmg: float, dir: Vector3, who: int) -> void:
	var f: Fighter = fighters[id]
	if f.kind == "chief" and dmg < 900.0:          # only the arrow from the well, and only yours
		return
	f.hp -= dmg
	if f.d["side"] == 1:
		squads.stir(f.global_position, 24.0)
	if f.hp > 0.0:
		f.folk.flinch()
		if who > 0:
			f.stagger(dir, clampf(dmg / 50.0, 0.4, 1.3))
		if f._wind > 0.0 and dmg > 40.0 and f.kind != "heavy":          # a good hit spoils theirs
			f._wind = 0.0
		for p: int in town.together._here:
			_s_flinch.rpc_id(p, id)
		return
	_fell(id, dir)
	for p: int in town.together._here:
		_s_fell.rpc_id(p, id, dir)
	if f.d["side"] == 1:
		_killed += 1
		if who > 0 and FINDS > 0 and not f.kind in Fighter.MACHINES and not f.kind in Fighter.BEASTS and not f.kind in Fighter.WHEELS and not f.kind in ["utopek", "strzyga", "poludnica"]:
			_drops(f, who)                                  # (what he had in his hands, and in his bag)
		if who > 0 and int(f.d["gold"]) > 0:
			town.together.pay(who, worth(f))
	else:
		if f.d["how"] == "":
			_alive -= 1
		_anger(f.global_position, 45.0, 22.0 if f.d["how"] == "" else 14.0, "One of ours is down")
	if f.kind == "chief":
		_step = 50
		_t = 0.0
	if f.kind in ["rider", "tatar", "sipahi"] and randf() < 0.75:          # the horse runs a little way, and stands
		var h := _make(_new_id(), "horse", paths.place(paths.nearest(f.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))), false)
		h.yaw = f.yaw


## A bomb or a shell lands (the host): a flash and a bang on every computer, and it hurts whoever's near
func boom(at: Vector3, dmg: float, far: float) -> void:
	_boom(at)
	_anger(at, 35.0, 5.0, "")
	for p: int in town.together._here:
		_s_boom.rpc_id(p, at)
	for k in standing():
		var d := place_of(k).distance_to(at)
		if d < far:
			var h := dmg * (1.0 - d / far) * float(_hard()["hurt"])
			if k == 1:
				hurt_me(h, at, "blast")
			else:
				_s_hurt.rpc_id(k, h, at, "blast")
	for id: int in fighters.keys():
		if fighters.has(id) and not fighters[id].down and not fighters[id].kind in Fighter.BEASTS and not fighters[id].kind in Fighter.WHEELS and fighters[id].kind != "fieldgun" and fighters[id].global_position.distance_to(at) < far * 0.7:
			_take(id, dmg, at.direction_to(fighters[id].global_position), 0)


## A rocket has gone off at that spot (arms.gd). direct: who it went into, and has already been hurt by it (_strike)
func rocket(arm: int, at: Vector3, direct: int) -> void:
	if _host():
		_rocket(1, arm, at, direct)
	else:
		_c_rocket.rpc_id(1, arm, at, direct)


func _rocket(who: int, arm: int, at: Vector3, direct: int) -> void:
	var far := float(Arms.LIST[arm]["blast"])
	for fid: int in fighters.keys():
		var f: Fighter = fighters.get(fid)
		if f == null or f.down or fid == direct or int(f.d["side"]) != 1 or f.kind in ["chief", "smok"]:
			continue
		var d := f.global_position.distance_to(at)
		if f.kind in Fighter.WHEELS:
			if d < 3.2:                                    # (a near miss shakes it, no more)
				_take(fid, 200.0, at.direction_to(f.global_position), who)
		elif d < far:
			_blasted[fid] = Time.get_ticks_msec()
			_take(fid, 120.0 * (1.15 - d / (far * 1.3)), at.direction_to(f.global_position), who)
	boom(at, 35.0, far)


@rpc("any_peer", "call_remote", "reliable")
func _c_rocket(arm: int, at: Vector3, direct: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var who := multiplayer.get_remote_sender_id()
	if not _ok(who) or arm < 0 or arm >= Arms.LIST.size() or not Arms.LIST[arm].has("blast") or not at.is_finite() or _downs.has(who) or not _kit_of(who)["arms"].has(arm):
		return
	if place_of(who).distance_to(at) > float(tuned(arm, _kit_of(who))["reach"]) + 6.0 or not town.together.often(who, "rocket", 2.0, 0.35):
		return
	_rocket(who, arm, at, direct)


func _boom(at: Vector3) -> void:
	replay.boom(at)
	sound("blast", at)
	for id: int in fighters:               # (who's in it: if they fall now, they come apart; on every computer)
		if fighters[id].global_position.distance_to(at) < 4.9:
			_blasted[id] = Time.get_ticks_msec()
	if town.fx != null:
		town.fx.blast(at)
	var d: float = town.walker.global_position.distance_to(at)
	if d < 40.0:
		town.walker.shake(clampf(1.0 - d / 40.0, 0.1, 0.8))


## Everybody down off their horses
func _all_off() -> void:
	for k: int in _riders.keys():
		_riders.erase(k)
		if k == 1:
			town.walker.get_off()
		elif town.together._here.has(k):
			_s_ride.rpc_id(k, "", 0, Vector3.ZERO, 0.0)


## Wrecks and their fires, gone
var _tries := 0
var _ours_t := 0
var _beaten := 0                   # how often this stage has been lost
var _again := false
var _face_it := 0
## A stage begins, and there's nowhere marked yet: look the way that's most open
func _look_open() -> void:
	if _face_it == 0 or town.walker.ride != "":
		return
	var eye: Vector3 = town.walker.global_position + Vector3.UP * 1.6
	var best := -1.0
	for i in 16:
		var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var far := 0.0
		for side: float in [-0.12, 0.0, 0.12]:
			var r := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + d.rotated(Vector3.UP, side) * 70.0, 1, [town.walker.get_rid()]))
			far += 70.0 if r.is_empty() else eye.distance_to(r["position"])
		if far > best:
			best = far
			town.walker.rotation.y = TAU * i / 16.0
var _wrecks: Array[Node] = []
func _sweep() -> void:
	if town.fx != null:
		town.fx.clear()
	for n: Node in _wrecks:
		if is_instance_valid(n):
			if n is OmniLight3D:
				town.era._fires.erase(n)
				town.era.fire_nodes.erase(n)
			n.queue_free()
	_wrecks.clear()


func _asleep() -> bool:                      # (switched off, not beaten: it falls over, and nothing burns: level_pocket.gd)
	return false


## A walking robot that's finished (asked, 31 December 2026: "it is hard if they don't fall over when dead, maybe also blow up or catch fire"): a flash in its chest, its knees give, and down it comes, away from whoever did it,
## to blow up and burn where it lies. One in three bursts instead: the top flies off, the legs fall apart. The same on every computer (it goes by its number).
func _topple(f: Fighter, dir: Vector3) -> void:
	var off_ := _asleep()
	_wrecks.append(f)
	var m: Node3D = f.machine
	var chest := f.global_position + Vector3.UP * 2.3
	sound("blast" if not off_ else "scrap", chest)
	if town.fx != null and not off_:
		town.fx.cloud(chest, Color(1.0, 0.45, 0.10), 36)                # (fire and no black smoke yet: that hid it as it fell)
		town.fx.cloud(chest + Vector3.UP * 0.4, Color(1.0, 0.75, 0.25), 18)
	if m == null:
		return
	if off_:
		Fighter.Machines.mood(m, -1.0)                                  # (and its eyes go out)
	var later := func(secs: float, what: Callable) -> void:             # (tied to it: swept away, and nothing more happens)
		var w := f.create_tween()
		w.tween_interval(secs)
		w.tween_callback(what)
	if not off_:
		later.call(0.12, func() -> void: Fighter.Machines.burnt(m))
	var way := Vector3(dir.x, 0, dir.z)
	way = way.normalized() if way.length() > 0.05 else f.global_basis.z
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, PI]:                 # where there's room to lie down
		var w := way.rotated(Vector3.UP, turn)
		if sees(f.global_position + Vector3.UP * 1.0, f.global_position + Vector3.UP * 1.0 + w * 3.6):
			way = w
			break
	var there := f.global_position + way * 1.9
	there.y = town.floor_at(there.x, there.z)
	f.set_meta("chest", f.global_position + way * 2.95)                # (where its chest comes to lie: 2032's drives)
	var l := (f.global_basis.inverse() * way).normalized()
	var t := f.create_tween()
	var hips := [m.get_node("Hip0") as Node3D, m.get_node("Hip1") as Node3D]
	var top: Node3D = m.get_node("Top")
	if (posmod(f.id, 3) == 0 or dir.length() > 1.5) and not off_:                     # it bursts (always, under the President's fists)
		there = f.global_position
		var off := l * 2.3
		var from := top.position
		var was: Array = [hips[0].position, hips[1].position]
		t.tween_interval(0.22)
		t.tween_callback(func() -> void:
			sound("blast", chest, 4.0)
			if town.fx != null:
				town.fx.blast(there + Vector3.UP * 1.2, 1.9))
		t.tween_method(func(k: float) -> void:
			top.position = from.lerp(Vector3(off.x, 0.62, off.z), k) + Vector3.UP * 2.6 * sin(PI * k)
			top.rotation = Vector3(k * 7.4, k * 2.0, k * 1.57)
			for i in 2:                                             # and its legs fall one to each side
				var q := minf(1.0, k * 1.4)
				hips[i].position = (was[i] as Vector3).lerp(Vector3((was[i] as Vector3).x * 1.5, 0.34, 0.5 * (i * 2 - 1)), q * q)
				hips[i].rotation = Vector3(-1.45 * q * q * (1.0 if i == 0 else -1.0), 0, 0.25 * q * (1.0 if i == 0 else -1.0)), 0.0, 1.0, 0.95)
	else:                                                              # it goes down like a tree
		var axis := Vector3.UP.cross(l).normalized()
		t.tween_method(func(k: float) -> void:
			hips[0].rotation.x = 0.45 * k
			hips[1].rotation.x = 0.30 * k
			(hips[0].get_node("Knee") as Node3D).rotation.x = -0.85 * k
			(hips[1].get_node("Knee") as Node3D).rotation.x = -0.60 * k
			m.position.y = -0.16 * k
			top.rotation = Vector3(0.20 * k, 0.25 * sin(k * 9.0), 0.14 * k), 0.0, 1.0, 0.42)
		t.tween_method(func(k: float) -> void:
			var a := k * k * PI * 0.485 if k <= 1.0 else PI * 0.485 - 0.10 * sin((k - 1.0) / 0.35 * PI)          # (it bounces once)
			m.transform = Transform3D(Basis(axis, a), Vector3(0, -0.16 + 0.58 * minf(1.0, k), 0)), 0.0, 1.35, 1.0)
		later.call(0.42 + 1.0 / 1.35, func() -> void:
			sound("scrap", there, 5.0)
			if off_:
				puff(there, Color(0.55, 0.52, 0.48), 18)
				return
			if town.fx != null:
				town.fx.blast(there, 1.3)
			sound("blast", there, -2.0))
	if off_:
		return
	later.call(1.25, func() -> void:
		if town.fx != null:
			town.fx.burn(there + Vector3.UP * 0.35, 1.4, 60.0)
		if town.era.has_method("blaze"):
			var before: int = town.era.get_child_count()
			Sfx.burn(town.era.blaze(there + Vector3.UP * 0.9, true))
			for i in range(before, town.era.get_child_count()):
				_wrecks.append(town.era.get_child(i)))
	later.call(2.6 + 0.4 * posmod(f.id, 5), func() -> void:             # what's left of its ammunition
		if town.fx != null:
			town.fx._exp_air(there + Vector3.UP * 0.7, 0.7, town.fx._q)
			sound("blast", there, -6.0))


## A machine that's been stopped burns where it stands
func wreck(f: Fighter, dir := Vector3.ZERO) -> void:
	if f.kind == "robot":
		_topple(f, dir)
		return
	_wrecks.append(f)
	var before: int = town.era.get_child_count()
	if f.machine:                                        # black all over once the flash is gone
		get_tree().create_timer(0.12, false).timeout.connect(func() -> void:
			if is_instance_valid(f) and is_instance_valid(f.machine):
				Fighter.Machines.burnt(f.machine))
	sound("blast", f.heart())
	if town.fx != null:
		town.fx.wreck(f.global_position + Vector3.UP * 0.5)
	var there := f.global_position
	for i in 2:                                          # (what came off it comes down)
		get_tree().create_timer(0.55 + 0.7 * i, false).timeout.connect(func() -> void: sound("scrap", there + Vector3(randf_range(-4, 4), 0.3, randf_range(-4, 4)), -3.0 * i))
	if town.era.has_method("blaze"):
		Sfx.burn(town.era.blaze(f.global_position + Vector3.UP * 1.2, true))
		for i in range(before, town.era.get_child_count()):
			_wrecks.append(town.era.get_child(i))
	var t := f.create_tween()
	t.tween_property(f.folk, "rotation", Vector3(0.05, 0.3, 0.12), 0.5)


# ------------------------------------------------------------------ rage
## Something terrible near the players (the host): whoever is near enough to see it gets angrier
func _anger(at: Vector3, far: float, n: float, why: String) -> void:
	for k in standing():
		var p := place_of(k)
		if p.distance_to(at) < far and (p.distance_to(at) < 12.0 or sees(p + Vector3.UP * 1.6, at + Vector3.UP)):
			var r: Array = _rages.get(k, [0.0, 0.0])
			r[0] = minf(100.0, float(r[0]) + n)
			r[1] = 0.0
			_rages[k] = r
			_send_rage(k, why if float(r[0]) - n < 1.0 else "")


func _rage_of(who: int) -> float:
	return float(_rages.get(who, [0.0, 0.0])[0])


## After a while, rage cools: slowly
func _cool_rage(dt: float) -> void:
	for k: int in _rages.keys():
		var r: Array = _rages[k]
		r[1] = float(r[1]) + dt
		if float(r[1]) > 10.0 and float(r[0]) > 0.0:
			var was := int(float(r[0]) / 5.0)
			r[0] = maxf(0.0, float(r[0]) - dt * 1.2)
			if int(float(r[0]) / 5.0) != was:
				_send_rage(k, "")


func _send_rage(k: int, why: String) -> void:
	if k == 1:
		_s_rage(_rage_of(1), why)
	elif town.together._here.has(k):
		_s_rage.rpc_id(k, _rage_of(k), why)


@rpc("authority", "call_remote", "reliable")
func _s_rage(v: float, why: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	if is_finite(v):
		var was := rage
		rage = clampf(v, 0.0, 100.0)
		if why != "" and rage > was:
			screen.say("", why + ". Rage makes you hit harder.")


## Blood, where somebody's hit (with the Blood setting on): a spray, and on the ground a dark pool
func bleed(at: Vector3, dir: Vector3, n: int) -> void:
	if blood and town.fx != null:
		town.fx.blood(at, dir, n)


func _pool(at: Vector3, size: float) -> void:
	if not blood:
		return
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = size
	c.bottom_radius = size
	c.height = 0.01
	c.radial_segments = 14
	c.material = _red()
	m.mesh = c
	town.add_child(m)
	m.global_position = Vector3(at.x, town.floor_at(at.x, at.z) + 0.02, at.z)
	m.scale = Vector3(0.2, 1, 0.2)
	m.create_tween().tween_property(m, "scale", Vector3(1, 1, 0.8), 4.0)
	get_tree().create_timer(60.0, false).timeout.connect(m.queue_free)


## Blown apart: bits flying, with the Blood setting on
func _bits(at: Vector3, col: Color) -> void:
	if not blood:
		return
	for i in 6:
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(randf_range(0.08, 0.18), randf_range(0.08, 0.32), randf_range(0.08, 0.14))
		bm.material = _red() if i % 2 == 0 else town._paintbox(col)
		m.mesh = bm
		town.add_child(m)
		m.global_position = at + Vector3.UP * 0.8
		var to := at + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
		to.y = town.floor_at(to.x, to.z) + 0.05
		var t := m.create_tween().set_parallel()
		t.tween_property(m, "global_position:x", to.x, 0.7)
		t.tween_property(m, "global_position:z", to.z, 0.7)
		t.tween_property(m, "global_position:y", to.y + 1.5, 0.3).set_ease(Tween.EASE_OUT)
		t.tween_property(m, "global_position:y", to.y, 0.4).set_delay(0.3).set_ease(Tween.EASE_IN)
		t.tween_property(m, "rotation", Vector3(randf() * 6, randf() * 6, randf() * 6), 0.7)
		get_tree().create_timer(40.0, false).timeout.connect(m.queue_free)


static var _red_m: StandardMaterial3D
static func _red() -> StandardMaterial3D:
	if _red_m == null:
		_red_m = StandardMaterial3D.new()
		_red_m.albedo_color = Color(0.36, 0.02, 0.02)
		_red_m.roughness = 0.3
	return _red_m


func _fell(id: int, dir: Vector3) -> void:
	_dead[id] = true
	if fighters.has(id):
		var f: Fighter = fighters[id]
		puff(f.global_position + Vector3.UP * 0.2, Color(0.82, 0.85, 0.90), 14)
		if not f.kind in Fighter.MACHINES and not f.kind in Fighter.SOFT and f.kind != "utopek":
			bleed(f.heart(), dir, 26)
			_pool(f.global_position + dir.normalized() * 0.8, randf_range(0.5, 0.8))
			if Time.get_ticks_msec() - int(_blasted.get(id, -99999)) < 700 and blood:
				_bits(f.global_position, Color(0.3, 0.3, 0.28))
				f.folk._head.visible = false
				f.folk._arm[randi() % 2].visible = false
		if f.kind == "utopek":
			sound("splash", f.global_position)
		if Time.get_ticks_msec() - int(_struck.get(id, -99999)) < 1500 and f.d["side"] == 1:          # it was me
			screen.hit(true, worth(f), 0 if not LOYAL else (5 if int(f.d["gold"]) >= 20 else 1))
			if LOYAL:
				_loyal(5 if int(f.d["gold"]) >= 20 else 1)
			Sfx.near("kill")
		fighters[id].fall(dir)
		fighters.erase(id)


func hit_gate(dmg: float) -> void:
	if town.era.gate_shut < 0.5:
		return
	_gate -= dmg
	var broken := _gate <= 0.0
	_gate_event(broken, dmg)
	for p: int in town.together._here:
		_s_gate.rpc_id(p, broken, dmg)
	if broken:
		paths.shut_gate(false)
		if GATE_GONE[1] != "":
			_everyone(GATE_GONE[0], GATE_GONE[1])
	var g := maxf(0.0, _gate / GATE_HP)
	if absf(g - _gate_sent) > 0.02 or broken:
		_gate_sent = g
		_show({"gate": g})
	else:
		view["gate"] = g


func _gate_event(broken: bool, dmg: float) -> void:
	if broken:
		town.era.break_gate()
		sound("break", GATE_SOUND)
	else:
		town.era.shake_gate()
		sound("boom", GATE_SOUND, 0.0 if dmg > 40.0 else -9.0)


# ------------------------------------------------------------------ the host: players down and up
func _down(who: int) -> void:
	if _riders.has(who):                  # the horse is left where you fell
		_getoff(who, place_of(who), 0.0)
	_downs[who] = 9.0
	_show({"downs": _downs.keys()})


func _fallen(dt: float) -> void:
	if _downs.is_empty():
		return
	if replay.playing and not Net.is_online():          # (alone it waits till you've seen how it happened)
		return
	if standing().is_empty():
		_downs[0] = float(_downs.get(0, 4.5 if not Net.is_online() else 7.0)) - dt
		if _downs[0] <= 0.0:
			_downs.clear()
			if _helped < 2:                    # twice in a stage somebody pulls you out of it; then it starts again
				_helped += 1
				for k in [1] + town.together._here.keys():
					_raise(k, 70.0)
				_everyone(HELPER, ["Up! Up, you're no use to me lying down.", "On your feet. I can't do that again."][_helped - 1])
				_show({"downs": []})
			else:
				_beaten += 1
				_again = true
				_begin(view["stage"])
				_again = false
				_everyone(HELPER, "Again, then. They're as tired as you are: it'll be a little easier.")
		return
	for id: int in _downs.keys():
		_downs[id] = float(_downs[id]) - dt
		if _downs[id] <= 0.0:
			_downs.erase(id)
			_raise(id, 60.0)
			_show({"downs": _downs.keys()})


## Somewhere near, but never through a wall (people used to be stood up again inside the house next door)
func _beside(at: Vector3, far: float) -> Vector3:
	var w: CharacterBody3D = town.walker
	if not w.fits(at):
		at = paths.place(paths.nearest(at))
	for i in 12:
		var to := at + Vector3(randf_range(-far, far), 0.0, randf_range(-far, far))
		to.y = maxf(at.y, town.floor_at(to.x, to.z))
		if paths.open(to) and w.fits(to) and not w._wall_between(at + Vector3.UP * 0.9, to + Vector3.UP * 0.9):
			return to + Vector3.UP * 0.3
	return at + Vector3.UP * 0.3


func _raise(id: int, health: float) -> void:
	_raised[id] = Time.get_ticks_msec()
	var at := _beside(_home(), 1.5)
	if id == 1:
		get_up(at, health)
	elif town.together._here.has(id):
		_s_up.rpc_id(id, at, health)


# ------------------------------------------------------------------ the host: shops and things to use
func _kit_of(who: int) -> Dictionary:
	var pid := Net.player_pid(who) if Net.is_online() else Profile.player_id()
	if who == 1:
		_kits[pid] = kit
	if not _kits.has(pid):
		_kits[pid] = START_KIT.duplicate(true)
	return _kits[pid]


func _index(id: String) -> int:
	for i in Arms.LIST.size():
		if Arms.LIST[i]["id"] == id:
			return i
	return -1


func _near(who: int, at: Vector2, far: float) -> bool:
	var p := place_of(who)
	return p != Vector3.INF and Vector2(p.x, p.z).distance_to(at) < far


func _buy(who: int, k: String, item: String) -> void:
	if not SHOPS.has(k) or not SHOPS[k]["goods"].has(item) or not _near(who, SHOPS[k]["at"], 6.0) or int(view["stage"]) < SHOPS[k]["from"] or int(view["stage"]) > SHOPS[k]["to"]:
		return
	var mine := _kit_of(who)
	var arm := _index(item)
	var w := ware(item, mine)
	if w[3]:
		_tell(who, SHOPS[k]["name"], "You've already got one.")
		return
	if not town.together.pay(who, -int(w[1])):
		_tell(who, SHOPS[k]["name"], "Come back with %d gold złoty." % int(w[1]))
		return
	if arm >= 0:
		mine["arms"].append(arm)
	elif item in TRAPS:
		if not mine.has("traps"):
			mine["traps"] = {}
		mine["traps"][item] = int(mine["traps"].get(item, 0)) + 1
	elif FOOD.has(item):
		mine["food"][item] = int(mine["food"].get(item, 0)) + 1
	elif ARMOUR.has(item):
		mine[item] = int(mine[item]) + 1
	elif item == "ammo":
		mine["good"] = mini(int(mine.get("good", 0)) + GOOD, GOOD * 5)
	else:
		mine[item] = true
	_give(who, mine, arm)


func _give(who: int, mine: Dictionary, arm: int) -> void:
	if who == 1:
		kit = mine
		_dress(arm)
		Sfx.near("coin")
	else:
		_s_kit.rpc_id(who, mine, arm)


func _tell(who: int, name_: String, text: String) -> void:
	if who == 1:
		screen.say(name_, text)
	elif who > 1:
		_s_say.rpc_id(who, name_, text)


func _everyone(name_: String, text: String) -> void:
	screen.say(name_, text)
	for p: int in town.together._here:
		_s_say.rpc_id(p, name_, text)


func _hear(nm: String, at: Vector3) -> void:
	sound(nm, at)
	for p: int in town.together._here:
		_s_sound.rpc_id(p, nm, at)


func _bolts_for(who: int, n: int) -> void:
	if who == 1:
		bolts = n
	else:
		_s_bolts.rpc_id(who, n)


# ------------------------------------------------------------------ the host: the story
func _show(d: Dictionary) -> void:
	var was := view.duplicate()
	view.merge(d, true)
	_seen(was)
	for p: int in town.together._here:
		_s_view.rpc_id(p, view)


func _new_id() -> int:
	_next -= 1
	return _next


func _spawn(k: String, at: Vector2, spread := 5.0) -> Fighter:
	_next -= 1
	var p := Vector3(at.x + randf_range(-spread, spread), 0, at.y + randf_range(-spread, spread))
	var c := paths.place(paths.nearest(p)) if k != "utopek" else Vector3(p.x, maxf(town.height(p.x, p.z), town.river - 1.1), p.z)
	for i in 8:                                              # (nobody turns up inside somebody else)
		if spread <= 0.0 or k == "utopek" or not fighters.values().any(func(f: Fighter) -> bool: return not f.down and absf(f.global_position.x - c.x) < 0.9 and absf(f.global_position.z - c.z) < 0.9):
			break
		var wide := spread + 0.4 * i
		c = paths.place(paths.nearest(Vector3(at.x + randf_range(-wide, wide), 0, at.y + randf_range(-wide, wide))))
	return _make(_next, k, c, false)


func _make(id: int, k: String, at: Vector3, puppet: bool) -> Fighter:
	var f := Fighter.new()
	f.setup(self, id, k, at, puppet)
	add_child(f)
	fighters[id] = f
	return f


# ------------------------------------------------------------------ marksmen on the roofs (asked: high ground)
## Somebody with a rifle on a roof from which he sees most of what's round `near`; `n` of them, on different roofs. view["nests"]: their planks and sandbags, on every computer (highground.gd)
func _perch(k: String, near: Vector2, n := 1) -> Array[int]:
	var out: Array[int] = []
	if town.high == null:
		return out
	var list: Array = (view.get("nests", []) as Array).duplicate()
	for i in n:
		var at := _roof_by(near, list)
		if at == Vector3.INF:
			break
		_next -= 1
		var f := _make(_next, k, at, false)
		f.perch(near)
		out.append(f.id)
		list.append([at.x, at.y, at.z, f.yaw, f.id])
	if not out.is_empty():
		_show({"nests": list})
	return out


## Whoever was only there to make it hard for you slips away when that part is over
func _off_the_roofs() -> void:
	var list: Array = []
	for q: Array in view.get("nests", []):
		var id := int(q[4])
		if fighters.has(id) and not fighters[id].down:
			drop(id)
	_show({"nests": list, "roofs": false})


func _roof_by(near: Vector2, taken: Array) -> Vector3:
	var s := town.get_world_3d().direct_space_state
	var marks: Array[Vector3] = []                          # places down there he should see
	for i in 14:
		var c := paths.place(paths.nearest(Vector3(near.x, 0, near.y) + Vector3(5.0 + 4.5 * float(i % 5), 0, 0).rotated(Vector3.UP, TAU * i / 14.0)))
		marks.append(c + Vector3.UP * 1.3)
	var best: Array = []
	for r in range(26, 92, 6):
		for i in 28:
			var p := near + Vector2(r, 0).rotated(TAU * (i + 0.5 * float(r / 6 % 2)) / 28.0)
			var g: float = town.floor_at(p.x, p.y)              # (a bridge isn't a roof)
			if town.high.near(Vector3(p.x, 0, p.y)):            # (nor is your own lookout)
				continue
			var hit := s.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, g + 60.0, p.y), Vector3(p.x, g + 5.0, p.y), 1))
			if hit.is_empty() or hit["normal"].y < 0.5 or hit["position"].y - g > 26.0 or hit["position"].y - g < 5.5:
				continue
			var at: Vector3 = hit["position"] + Vector3.UP * (0.14 + 1.1 * (1.0 - hit["normal"].y))
			if taken.any(func(q: Array) -> bool: return Vector2(q[0], q[2]).distance_to(p) < 24.0) or standing().any(func(k: int) -> bool: return place_of(k).distance_to(at) < 26.0):
				continue
			var n := 0
			for m in marks:
				n += int(sees(at + Vector3.UP * 0.85, m))           # (well out in the open himself: whoever he can hit can hit him)
			if n >= 6:
				best.append([n + randf() * 4.0, at])
	if best.is_empty():
		return Vector3.INF
	best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return best[0][1]


## He's had you in his sights for two seconds and more, and you're still there. Running, he mostly misses
func snipe(f: Fighter, key: int) -> void:
	var at := place_of(key)
	if at == Vector3.INF:
		return
	var a: Vector3 = f.muzzle()
	var b := at + Vector3.UP * (1.45 if key > 0 else 1.0)
	var pace: float = town.walker.pace() if key == 1 else (float(town.together._moves[key][4]) if key > 0 and town.together._moves.has(key) else 0.0)
	var hit := sees(a, b) and randf() < (0.30 if pace > 3.6 else 0.88)
	if not hit:
		b += Vector3(randfn(0, 0.9), randfn(0, 0.5), randfn(0, 0.9))
		b = a + (b - a).normalized() * (a.distance_to(b) + 25.0)
	a = f.barrel()
	_tracer(a, b, "rifle")
	for p: int in town.together._here:
		_s_tracer.rpc_id(p, a, b, "rifle")
	if hit:
		blow(f, key, float(f.d["dmg"]))


var _warned := {}
func warn_of(key: int) -> void:
	if key > 0 and Time.get_ticks_msec() > int(_warned.get(key, 0)):
		_warned[key] = Time.get_ticks_msec() + 24000
		_tell(key, "", "A marksman has you in his sights! Get behind something, or run.")


## Somewhere on the ground from which you see somebody up high: near `here`, and not farther from him than `far`. INF: nowhere
func vantage(at: Vector3, here: Vector3, far := 70.0) -> Vector3:
	var best := Vector3.INF
	var near := 1e9
	for r: float in [18.0, 27.0, 36.0, 46.0, 56.0, 66.0]:
		if r > far:
			break
		for i in 20:
			var p := paths.place(paths.nearest(Vector3(at.x, 0, at.z) + Vector3(r, 0, 0).rotated(Vector3.UP, TAU * i / 20.0)))
			var d := Vector2(p.x - here.x, p.z - here.z).length()
			if d < near and paths.joined(p, here) and [Vector3.ZERO, Vector3(0.8, 0, 0), Vector3(-0.8, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8)].all(func(o: Vector3) -> bool: return sees(p + o + Vector3.UP * 1.45, at + Vector3.UP * 1.0)):
				near = d
				best = p
	return best


## Some of each kind, from one side; more of them when there are more of you
var _sides_told := 0
var ONE_SIDE: Array = []           # stages where they only come from where they come from
var _reserve: Array = []           # [kind, where, spread]: they come as the others fall, so that more of them is longer and not hopeless
var _reserve_t := 0.0

## Where there's somebody to protect, or one place to stand, more of them is worse than anywhere else: not so many more (level_story.gd)
func _ease() -> float:
	return 1.0


func _at_once() -> int:
	return mini(28, roundi(8.0 * float(_hard()["many"]) * _ease()) + 4 * (standing().size() - 1) + squads.help())          # (more at once when there are more of yours to meet them)


func _fighting() -> int:
	return fighters.values().filter(func(f: Fighter) -> bool: return not f.down and f.d["side"] == 1 and f.hunt).size()


func _send_more(dt: float) -> void:
	_reserve_t -= dt
	if _reserve_t > 0.0 or _reserve.is_empty() or _fighting() >= _at_once():
		return
	_reserve_t = 1.6
	var q: Array = _reserve.pop_front()
	var at: Vector2 = q[1]
	if standing().any(func(k: int) -> bool: return Vector2(place_of(k).x, place_of(k).z).distance_to(at) < 22.0):          # (not out of thin air beside you)
		var side := _other_side(at)
		if side == Vector2.INF:
			_reserve.append(q)
			_reserve_t = 0.5
			_waited += 1
			if _waited < 24:
				return
			_reserve.erase(q)          # (you're standing where they'd come from: they've thought better of it)
			_waited = 0
			return
		at = side
	_waited = 0
	_spawn(q[0], at, float(q[2]))
	for i in 3:                                          # (they come in groups, not one by one)
		if _reserve.is_empty() or _fighting() >= _at_once() or _reserve[0][1] != q[1]:
			break
		_spawn(_reserve.pop_front()[0], at, float(q[2]))
	_reserve_t = 4.0


var _waited := 0
func _wave(who: Dictionary, at: Vector2, spread := 7.0) -> void:
	var more := 1.3 * float(_hard()["many"]) * _ease() + 0.55 * (standing().size() + _downs.keys().filter(func(k: int) -> bool: return k > 0 and (k == 1 or town.together._here.has(k))).size() - 1)
	var all: Array[String] = []
	for k: String in who:
		for i in maxi(1, int(roundf(int(who[k]) * (minf(more, 1.3) if k in Fighter.MACHINES and standing().size() < 2 else more)))):      # (more people, but not two armoured cars where there was one)
			all.append(k)
	var side := _other_side(at) if all.size() >= 5 and not int(view["stage"]) in ONE_SIDE else Vector2.INF
	for i in all.size():
		var from := side if side != Vector2.INF and i % 3 == 2 and not all[i] in Fighter.MACHINES else at
		if _reserve.is_empty() and _fighting() < _at_once():
			_spawn(all[i], from, spread)
		else:
			_reserve.append([all[i], from, spread])
	if side != Vector2.INF and _sides_told != int(view["stage"]):
		_sides_told = int(view["stage"])
		get_tree().create_timer(5.0, false).timeout.connect(func() -> void: _everyone(HELPER, "Watch the sides! Some of them are coming round."))


## Another way in for a third of them (asked: tactics): as far off, but well round to one side; on the same bank of the river, out of your sight. INF: there isn't one
func _other_side(at: Vector2) -> Vector2:
	var up := standing()
	if up.is_empty():
		return Vector2.INF
	var me := place_of(up[0])
	var c := Vector2(me.x, me.z)
	if at.distance_to(c) < 30.0 or at.distance_to(c) > 170.0:
		return Vector2.INF
	var from := Vector3(at.x, 0, at.y)
	var turns: Array = [1.1, -1.1, 0.8, -0.8, 1.5, -1.5, 0.55, -0.55]
	if randf() < 0.5:
		turns = turns.map(func(a: float) -> float: return -a)
	for a: float in turns:
		var q := c + (at - c).rotated(a)
		var p := Vector3(q.x, 0, q.y)
		if not paths.knows(p):
			continue
		var g := paths.place(paths.nearest(p))
		if Vector2(g.x - q.x, g.z - q.y).length() > 8.0 or not paths.open(g) or not paths.joined(g, from) or inside(g) != inside(from) or wet(from, g):
			continue
		if up.any(func(k: int) -> bool: return place_of(k).distance_to(g) < 30.0 or (place_of(k).distance_to(g) < 80.0 and sees(place_of(k) + Vector3.UP * 1.6, g + Vector3.UP * 1.4))):
			continue
		return Vector2(g.x, g.z)
	return Vector2.INF


## Is there a river between two places?
func wet(a: Vector3, b: Vector3) -> bool:
	var n := int(Vector2(a.x - b.x, a.z - b.z).length() / 6.0) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if town.height(p.x, p.z) < town.river:
			return true
	return false


# ------------------------------------------------------------------ positions to take (asked): drive them off, stand there, and the flag goes up
var _posts: Array = []             # [where, what it's called, how far up the flag is, [who guards it]]
var _poles: Array[Node3D] = []
var POST_FLAG := "pl"
const POST_SECS := 9.0

## [[where, name, {kind: how many}], ...]
func _posts_begin(list: Array) -> void:
	_posts.clear()
	for q: Array in list:
		var ids: Array[int] = []
		for k: String in q[2]:
			for i in maxi(1, int(roundf(int(q[2][k]) * (float(_hard()["many"]) + 0.4 * (standing().size() - 1))))):
				var f := _spawn(k, q[0], 5.0)
				f.post = f.global_position
				f.hunt = false
				ids.append(f.id)
		_posts.append([q[0], q[1], 0.0, ids])
	_posts_tell()


func _posts_tell() -> void:
	var to := {"posts": _posts.map(func(q: Array) -> Array: return [q[0].x, q[0].y, snappedf(q[2], 0.1), q[1]])}
	var near := 1e9
	for q: Array in _posts:
		for k in standing():
			var d := Vector2(place_of(k).x, place_of(k).z).distance_to(q[0])
			if q[2] < 1.0 and d < near:
				near = d
				to["mark"] = [q[0].x, q[0].y]
	_show(to)


## True once every one of them is yours
func _posts_done(dt: float, r := 12.0) -> bool:
	var all := true
	var said := ""
	var told := false
	for q: Array in _posts:
		if q[2] >= 1.0:
			continue
		all = false
		var up: int = q[3].filter(func(id: int) -> bool: return fighters.has(id) and not fighters[id].down).size()
		var here := standing().any(func(k: int) -> bool: return _near(k, q[0], r))
		var was: float = q[2]
		q[2] = clampf(was + (dt / POST_SECS if here and up == 0 else (0.0 if here else -dt / 30.0)), 0.0, 1.0)
		if here:
			said = "%d of them left" % up if up > 0 else "Stay by the flag: %d" % int(ceilf((1.0 - q[2]) * POST_SECS))
		told = told or snappedf(was, 0.1) != snappedf(q[2], 0.1)
		if q[2] >= 1.0:
			_hear("bell", Vector3(q[0].x, 12, q[0].y))
			if NAME != "1943":
				_hear("cheer", Vector3(q[0].x, 8, q[0].y))
			_purse(10, "Taken: %s" % q[1])
			_leave_food(Vector3(q[0].x + 1.5, 0, q[0].y + 1.0))          # (what they left behind: eat, and on)
			_leave_food(Vector3(q[0].x - 1.5, 0, q[0].y + 1.0))
			said = ""
	_note(said)
	if told or Engine.get_physics_frames() % 90 == 0:
		_posts_tell()
	return all


## The flagpoles, on every computer
func _raise_poles() -> void:
	var l: Array = view.get("posts", [])
	while _poles.size() > l.size():
		_poles.pop_back().queue_free()
	while _poles.size() < l.size():
		_poles.append(pole(POST_FLAG))
		add_child(_poles[-1])
	for i in l.size():
		_poles[i].position = Vector3(l[i][0], town.floor_at(l[i][0], l[i][1]), l[i][1])
		for k in 8:                                          # (the flag flies where there's no wall)
			var way := Vector3.RIGHT.rotated(Vector3.UP, 0.6 + TAU * k / 8.0)
			if sees(_poles[i].position + Vector3.UP * 5.8, _poles[i].position + Vector3.UP * 5.8 + way * 2.6):
				_poles[i].rotation.y = 0.6 + TAU * k / 8.0
				break
		var f: Node3D = _poles[i].get_child(1)
		f.visible = l[i][2] > 0.0
		create_tween().tween_property(f, "position:y", 1.2 + 5.0 * float(l[i][2]), 0.8)


static func pole(country: String) -> Node3D:
	var n := Node3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.045
	c.bottom_radius = 0.07
	c.height = 7.0
	c.radial_segments = 8
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.80, 0.80, 0.78)
	c.material = m
	var p := MeshInstance3D.new()
	p.mesh = c
	p.position.y = 3.5
	n.add_child(p)
	var b := BoxMesh.new()
	b.size = Vector3(1.9, 1.2, 0.03)
	var fm := StandardMaterial3D.new()
	fm.albedo_texture = Tag.flag(country)
	fm.uv1_scale = Vector3(3, 2, 1)                      # (a box's front is a third of the picture across and half of it down)
	b.material = fm
	var f := MeshInstance3D.new()
	f.mesh = b
	f.position = Vector3(1.0, 1.2, 0)
	n.add_child(f)
	n.rotation.y = 0.6
	return n


func _foes() -> int:
	var n := 0
	for id: int in fighters:
		n += int(not fighters[id].has_meta("perch") and fighters[id].d["side"] == 1 and fighters[id].kind != "chief" and fighters[id].kind != "ram" and fighters[id].hunt)
	return n + _reserve.size()


func _clear(all: bool) -> void:
	_reserve.clear()
	if not (view.get("nests", []) as Array).is_empty():
		_show({"nests": [], "roofs": false})
	for id: int in fighters.keys():
		if all or fighters[id].d["side"] == 1:
			fighters[id].queue_free()
			fighters.erase(id)
			for p: int in town.together._here:
				_s_gone.rpc_id(p, id)


func _begin(s: int) -> void:
	_clear(true)
	_clear_traps()
	if not _again:
		_beaten = 0
	_tries += 1                            # (a new go at it: what's burnt out from the last one is cleared away, on every computer)
	view["tries"] = _tries
	_sweep()
	_all_off()
	_step = 0
	_t = 0.0
	_chief = 0
	extras.new_stage()
	_waves.clear()
	_helped = 0
	_gate = GATE_HP
	_stage_start(s)
	Profile.reached(NAME, s)
	_show({"stage": s, "goal": "", "mark": null, "note": "", "gate": _gate / GATE_HP if _gated(s) else -1.0, "bell": false, "well": false, "party": false, "hour": HOURS[s], "downs": [], "end": {}, "found": [], "search": [], "job": {}, "work": [],
		"season": SEASONS[s] if s < SEASONS.size() else "summer"})
	_stable(s)
	_stage(s)
	var go := _tries
	get_tree().create_timer(2.0, false, true).timeout.connect(func() -> void:          # (once the stage has said where to go)
		if _tries == go and not view["party"]:
			_scatter()
			_hide_things()
			_prowlers())
	if s > 1 or _t == 0.0:
		for k in [1] + town.together._here.keys():
			_raise(k, 100.0)
	_downs.clear()


func _shut(on: bool) -> void:
	town.era.shut_gate(on)
	paths.shut_gate(on)
	for p: int in town.together._here:
		_s_shut.rpc_id(p, on)


func _purse(n: int, why: String) -> void:
	for k in [1] + town.together._here.keys():
		town.together.pay(k, n)
	_everyone("", "%s: %d gold złoty each." % [why, n])


func _note(s: String) -> void:
	if s != view["note"] or Engine.get_physics_frames() % 60 == 0:
		_show({"note": s})


## Something in the view has changed: the same on every computer
func _seen(was: Dictionary) -> void:
	if str(view.get("season", "summer")) != str(was.get("season", "summer")) and town.has_method("set_season"):
		town.set_season(view["season"])
	if view["hour"] != was["hour"] or (int(was["stage"]) == 0 and int(view["stage"]) != 0):          # (and always at the start: the town may begin in another hour)
		town.era.set_hour(view["hour"], 0.0 if int(was["stage"]) == 0 else (20.0 if view["hour"] != "dawn" else 11.0))
	if not _host() and int(view.get("tries", 0)) != int(was.get("tries", 0)):
		_sweep()
	if view.get("found", []) != was.get("found", []):
		_show_finds()
	if view.get("search", []) != was.get("search", []):
		_show_caches()
	if view.get("job", {}) != was.get("job", {}):
		extras.seen()
	if view.get("work", []) != was.get("work", []):          # who's at work on what: hands, tools and all
		_show_work()
	if view.get("spots", []) != was.get("spots", []) or view["stage"] != was["stage"] or int(view.get("tries", 0)) != int(was.get("tries", 0)):          # what there is to do, to be seen
		Spotart.show_all(self, view.get("spots", []), view["stage"] != was["stage"] or int(view.get("tries", 0)) != int(was.get("tries", 0)))
	if town.high and view.get("nests", []) != was.get("nests", []):
		town.high.nests(view.get("nests", []))
	if int(view["stage"]) > int(was["stage"]) and int(was["stage"]) > 0:
		_loyal(5)
	if view["party"] and not was["party"]:
		_loyal(15)
	if view.get("posts", []) != was.get("posts", []):
		_raise_poles()
	if view["stage"] != was["stage"] or (view["party"] and not was["party"]):
		_bring_cast("end" if view["party"] else int(view["stage"]))
		_look_at_cast("end" if view["party"] else int(view["stage"]))
	if view["stage"] != was["stage"]:
		purse.keep()
		var s: int = view["stage"]
		if _cuts() and CUTS.has(s):
			cut.done.connect(func() -> void: screen.title("%d.  %s" % [s, STAGES[s]], SUBTITLES[s]), CONNECT_ONE_SHOT)
			cut.play(_first_of_all(s) + preload("res://scripts/oath.gd").shots(self, s) + _with_cast(CUTS[s]))
		else:
			screen.title("%d.  %s" % [s, STAGES[s]], SUBTITLES[s])
		for k: String in _keepers:
			_keepers[k].visible = s >= SHOPS[k]["from"] and s <= SHOPS[k]["to"]
		for k: String in _signs:
			_signs[k].visible = s >= SHOPS[k]["from"] and s <= SHOPS[k]["to"]
		Sfx.loop("drums", s in DRUM_STAGES and not bool(Profile.data.get("music", true)))          # (with music on, the battle piece has its own)
		if _host() == false:
			Profile.reached(NAME, s)
	if view["stage"] != was["stage"] or int(view.get("tries", 0)) != int(was.get("tries", 0)):
		_face_it = Time.get_ticks_msec()
		get_tree().create_timer(0.35, false).timeout.connect(_look_open)
	if _face_it > 0 and view["mark"] != null:          # a stage begins looking at where you have to go, not at a wall
		if Time.get_ticks_msec() - _face_it < 4000 and town.walker.ride == "":
			var me: Vector3 = town.walker.global_position
			town.walker.rotation.y = atan2(me.x - float(view["mark"][0]), me.z - float(view["mark"][1]))
		_face_it = 0
	if view["party"] and not was["party"]:
		if _cuts():
			cut.done.connect(func() -> void:
				_feast()
				_seat(), CONNECT_ONE_SHOT)
			cut.play(_big_end() + _with_cast(CUTS.get("end", [])))
		else:
			_feast()
		if _crowd_at() != Vector2.INF:
			_crowd(_crowd_at())
		_seat()                                            # (and once more when the tables are there)
	_view_changed(was)
	for id: int in town.together.people:
		town.together.people[id].lie(view["downs"].has(id))


## The host: a friend has gone (together.gd). Their horse or wagon stays, and if they come back they're met again
func gone(id: int) -> void:
	if _riders.has(id):
		_getoff(id, place_of(id), 0.0)
	_met.erase(id)


# ------------------------------------------------------------------ food for whoever finds it (asked: a town at war, you don't always have to pay)
var _find_nodes := {}
var _find_id := 0

func food_name(f: String) -> String:
	return str(GOODS[f][0]) if GOODS.has(f) else f.capitalize()


## What might be lying about here: pierogi more than anything, if this age has them
func _find_kind() -> String:
	var l: Array = FOOD.keys().filter(func(f: String) -> bool: return GOODS.has(f) or f == "pierogi")
	if l.is_empty():
		return ""
	return "pierogi" if FOOD.has("pierogi") and randf() < 0.45 else str(l[randi() % l.size()])


## The host, as a stage begins: by the walls and doorsteps near where you start, near the shops, and along the way to where you're going
func _scatter() -> void:
	if FINDS <= 0:
		return
	var near: Array[Vector3] = [_home(), _home()]
	for k: String in SHOPS:
		if int(view["stage"]) >= int(SHOPS[k]["from"]) and int(view["stage"]) <= int(SHOPS[k]["to"]):
			var by := Vector3(SHOPS[k]["at"].x, 0, SHOPS[k]["at"].y)
			if Vector2(by.x - _home().x, by.z - _home().z).length() < 220.0 or (view["mark"] != null and Vector2(by.x - view["mark"][0], by.z - view["mark"][1]).length() < 120.0):
				near.append(by)
	if view["mark"] != null:
		var way := paths.find(_home(), Vector3(view["mark"][0], 0, view["mark"][1]))
		for i in 6:
			if way.size() > 8:
				near.append(way[int(way.size() * (i + 1) / 7.0)])
	var out: Array = []
	for i in 900:
		if out.size() >= FINDS:
			break
		var o: Vector3 = near[randi() % near.size()]
		var a := Vector2.from_angle(randf() * TAU) * randf_range(6.0, 48.0)
		var c := paths.cell(Vector3(o.x + a.x, 0, o.z + a.y))
		if c.x < 2 or c.y < 2 or c.x > paths.W - 3 or c.y > paths.H - 3 or paths.grid.is_point_solid(c):
			continue
		var wall := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			wall = wall or paths.grid.is_point_solid(c + d)
		var at := paths.place(c)
		if (not wall and i < 600) or not paths.joined(at, _home()) or at.y < town.river + 0.4 or not town.walker.fits(at):
			continue
		var free := true
		for q: Array in out:
			free = free and Vector2(q[2], q[3]).distance_to(Vector2(at.x, at.z)) > 7.0
		for k: String in SHOPS:
			free = free and SHOPS[k]["at"].distance_to(Vector2(at.x, at.z)) > 5.0
		if free:
			out.append(_find_at(at))
	_show({"found": out})


func _find_at(at: Vector3, what := "") -> Array:
	_find_id += 1
	return [_find_id, what if what != "" else _find_kind(), snappedf(at.x, 0.01), snappedf(at.z, 0.01)]


## What somebody who falls leaves behind (asked): his weapon, if whoever got him hasn't one; good ammunition; something to throw; or his bread. A leader always has something
func _drops(f: Fighter, who: int) -> void:
	var mine := _kit_of(who)
	var r := randf() * (0.30 if int(Fighter.KINDS[f.kind]["gold"]) >= 40 else 1.0)
	if not LOYAL or f.kind in Fighter.SOFT:                      # (Volhynia, 1981, 1983: only what's in his bag)
		if randf() < 0.22:
			_leave_food(f.global_position)
		return
	var l: Array = Finds.CARRIED.get(f.kind, [])
	if r < 0.14 and not l.is_empty():
		var id: String = l[0] if l.size() == 1 or randf() < 0.75 else l[1]
		if _index(id) >= 0 and not (mine["arms"] as Array).has(_index(id)):
			_leave_food(f.global_position, "arm:" + id)
			return
		r = 0.2                                                  # (you've got one: his cartridges, then)
	if r < 0.28 and (mine["arms"] as Array).any(func(a: Variant) -> bool: return _good_for(int(a))):
		_leave_food(f.global_position, "ammo")
	elif r < 0.36:
		var t: Array = TRAPS.filter(func(k: String) -> bool: return k in ["grenade", "pitch", "garlic"])
		_leave_food(f.global_position, "trap:" + str(t[randi() % t.size()]) if not t.is_empty() else "")
	elif r < 0.52:
		_leave_food(f.global_position)


const GOOD := 20                  # how many hits a box of good ammunition is good for
## Which weapons it's for: those that shoot, and don't go through armour anyway or would like to do it better
func _good_for(arm: int) -> bool:
	return Arms.LIST[arm]["kind"] in ["bolt", "shot", "auto"] and not Arms.LIST[arm].has("blast") and Arms.LIST[arm]["id"] != "crossbow"


## Good ammunition has a name in every age
func ammo_name() -> String:
	return "Iron arrowheads" if town.year < 1500 and town.year > 0 else ("Good dry powder" if town.year < 1900 and town.year > 0 else "Armour-piercing rounds")


## What something lying about is called
func find_name(k: String) -> String:
	return str(Arms.LIST[_index(k.substr(4))]["name"]) if k.begins_with("arm:") else (ammo_name() if k == "ammo" else food_name(k.trim_prefix("trap:")))


func _is_find(k: String) -> bool:
	return FOOD.has(k) or k == "ammo" or (k.begins_with("arm:") and _index(k.substr(4)) >= 0) or (k.begins_with("trap:") and k.substr(5) in TRAPS)


func _leave_food(at: Vector3, what := "") -> void:
	var l: Array = (view.get("found", []) as Array).duplicate()
	at = paths.place(paths.nearest(at))
	if l.size() < FINDS + 14 and paths.joined(at, _home()):
		l.append(_find_at(at, what))
		_show({"found": l})


## The host: F on something. Food that's lying about, or whatever this level has
func _thing(who: int, what: String) -> void:
	if what == "job":
		extras.use(who)
		return
	if what.begins_with("search:"):
		_begin_search(who, int(what.substr(7)))
		return
	if not what.begins_with("find:"):
		_use(who, what)
		return
	var l: Array = (view.get("found", []) as Array).duplicate()
	for q: Array in l:
		if int(q[0]) == int(what.substr(5)) and _is_find(q[1]) and _near(who, Vector2(q[2], q[3]), 4.0):
			l.erase(q)
			_pocket(who, q[1])
			_show({"found": l})
			return


## Into somebody's bag, or hands: food, "arm:...", "trap:...", "ammo"
func _pocket(who: int, k: String) -> void:
	var mine := _kit_of(who)
	var arm := _index(k.substr(4)) if k.begins_with("arm:") else -1
	if k == "ammo":
		mine["good"] = mini(int(mine.get("good", 0)) + GOOD, GOOD * 3)
	elif k.begins_with("trap:"):
		if not mine.has("traps"):
			mine["traps"] = {}
		mine["traps"][k.substr(5)] = int(mine["traps"].get(k.substr(5), 0)) + 2
	elif arm < 0:
		mine["food"][k] = int(mine["food"].get(k, 0)) + 1
	elif not (mine["arms"] as Array).has(arm):
		mine["arms"].append(arm)
	_give(who, mine, arm)
	_tell(who, "", "You found: %s" % find_name(k) if k != "ammo" else "Your next %d hits go through armour, and hurt more." % int(mine["good"]))


# ------------------------------------------------------------------ places to search (caches.gd), patrols on the way, the inn
const Caches := preload("res://scripts/caches.gd")
var _cache_nodes := {}
var _searches := {}               # the host: who -> [which, for how long]
var _rested := 0                  # the last stage you sat by the fire in
var _told_where := false          # you've read the notice board: everything there is to search is on your map

func _searched_now() -> bool:
	var d: Node3D = town.walker.arms.doing
	return d != null and d.words != ""


## The host, as a stage begins: by the walls on the way to where you're going, and near where you start
func _hide_things() -> void:
	var near: Array[Vector3] = [_home()]
	if view["mark"] != null:
		var way := paths.find(_home(), Vector3(view["mark"][0], 0, view["mark"][1]))
		for i in 9:
			if way.size() > 6:
				near.append(way[int((way.size() - 1) * (i + 1) / 10.0)])
	var want := 6 if not LOYAL or FINDS < 8 else 11
	var kinds: Array = Caches.kinds(town.year)
	var out: Array = []
	for i in 1200:
		if out.size() >= want:
			break
		var o: Vector3 = near[(out.size() + i / 120) % near.size()]
		var a := Vector2.from_angle(randf() * TAU) * randf_range(4.0, 26.0 if i < 900 else 45.0)
		var c := paths.cell(Vector3(o.x + a.x, 0, o.z + a.y))
		if c.x < 2 or c.y < 2 or c.x > paths.W - 3 or c.y > paths.H - 3 or paths.grid.is_point_solid(c):
			continue
		var wall := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			wall = wall or paths.grid.is_point_solid(c + d)
		var at := paths.place(c)
		if (not wall and i < 700) or not paths.joined(at, _home()) or at.y < town.river + 0.4 or not town.walker.fits(at):
			continue
		var free := true
		for q: Array in out:
			free = free and Vector2(q[2], q[3]).distance_to(Vector2(at.x, at.z)) > 9.0
		for q: Array in view.get("found", []) + view.get("spots", []).map(func(s: Array) -> Array: return [0, "", s[1], s[2]]):
			free = free and Vector2(q[2], q[3]).distance_to(Vector2(at.x, at.z)) > 3.5
		for k: String in SHOPS:
			free = free and SHOPS[k]["at"].distance_to(Vector2(at.x, at.z)) > 4.5
		for q: Array in _cast:                                  # (a man stood in a barrel once)
			free = free and is_instance_valid(q[1]) and q[1].global_position.distance_to(at) > 2.2
		for id: int in fighters:
			free = free and fighters[id].global_position.distance_to(at) > 2.2
		if free:
			_find_id += 1
			out.append([_find_id, kinds[randi() % kinds.size()], snappedf(at.x, 0.01), snappedf(at.z, 0.01), 0])
	var hid: Array = extras.hide_relic()
	if not hid.is_empty():
		_find_id += 1
		out.append([_find_id, "relic", snappedf(hid[0], 0.01), snappedf(hid[1], 0.01), 0])
	_show({"search": out})


func _show_caches() -> void:
	var here := {}
	for q: Variant in view.get("search", []):
		if typeof(q) != TYPE_ARRAY or q.size() != 5 or not Caches.NAMES.has(str(q[1])) or here.size() > 30:
			continue
		var at := Vector2(float(q[2]), float(q[3]))
		if not at.is_finite():
			continue
		var id := int(q[0])
		here[id] = true
		if not _cache_nodes.has(id):
			var n := Caches.new()
			n.town = town
			n.kind = q[1]
			add_child(n)
			n.position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
			n.rotation.y = float(id * 53 % 100) * 0.0628
			_cache_nodes[id] = n
		if int(q[4]) == 1:
			_cache_nodes[id].empty()
	for id: int in _cache_nodes.keys():
		if not here.has(id):
			_cache_nodes[id].queue_free()
			_cache_nodes.erase(id)


func _begin_search(who: int, id: int) -> void:
	for q: Array in view.get("search", []):
		if int(q[0]) == id and int(q[4]) == 0 and _near(who, Vector2(q[2], q[3]), 4.0) and not _searches.has(who):
			_searches[who] = [id, 0.0]
			at_work(who, Caches.NAMES[q[1]], 1.6, Vector2(q[2], q[3]))


func _tick_searches(dt: float) -> void:
	for who: int in _searches.keys():
		_searches[who][1] += dt
		var l: Array = (view.get("search", []) as Array).duplicate(true)
		var it: Array = []
		for q: Array in l:
			if int(q[0]) == int(_searches[who][0]) and int(q[4]) == 0:
				it = q
		if it.is_empty() or _downs.has(who) or not _near(who, Vector2(it[2], it[3]), 5.0):
			_searches.erase(who)
			at_work(who)
		elif _searches[who][1] >= 1.6:
			_searches.erase(who)
			it[4] = 1
			_show({"search": l})
			at_work(who)
			if it[1] == "relic":
				_hear("thunk", Vector3(it[2], 0.5, it[3]))
				extras.found_relic()
			else:
				_turn_up(who, Vector3(it[2], 0, it[3]))


## What was in it: gold mostly; food, good ammunition, something to throw; now and then a weapon you haven't got, or a piece of armour; and sometimes only dust
func _turn_up(who: int, at: Vector3) -> void:
	var mine := _kit_of(who)
	var r := randf()
	_hear("thunk", at + Vector3.UP * 0.5)
	if r < 0.40:
		var n := roundi(randf_range(6.0, 18.0) * maxf(0.8, float(_hard()["pay"])))
		town.together.pay(who, n)
		_tell(who, "", "You found %d gold złoty." % n)
		return
	var fights: bool = LOYAL or NAME in ["beasts", "dragon", "brewery"]
	if fights and r < 0.50 and (mine["arms"] as Array).any(func(a: Variant) -> bool: return _good_for(int(a))):
		_find_into(who, "ammo")
	elif fights and r < 0.61 and TRAPS.any(func(k: String) -> bool: return k in ["grenade", "pitch", "garlic"]):
		_find_into(who, "trap:" + str(TRAPS.filter(func(k: String) -> bool: return k in ["grenade", "pitch", "garlic"]).pick_random()))
	elif fights and r < 0.71:
		var l: Array = (RACKS.get(NAME, ["man"]) as Array).slice(1).filter(func(g: String) -> bool: return _index(g) >= 0 and not (mine["arms"] as Array).has(_index(g)) and PRICE.get(g, 40) <= 60)
		_find_into(who, "arm:" + str(l.pick_random()) if not l.is_empty() else _find_kind())
	elif r < 0.75 and GOODS.has("hat") and int(mine["hat"]) == 0:
		mine["hat"] = 1
		_give(who, mine, -1)
		_tell(who, "", "You found: %s" % GOODS["hat"][0])
	elif r < 0.93:
		_find_into(who, _find_kind())
	else:
		_tell(who, "", ["Dust, and a mousetrap. The mouse has had the cheese.", "Somebody's love letters. You put them back.", "One left glove."].pick_random())


func _find_into(who: int, k: String) -> void:
	if k == "":
		_tell(who, "", "One left glove.")
	else:
		_pocket(who, k)


## The host: people of theirs about the streets, on the long way to where you're going (asked: there's a lot of walking, and too little on the way). They stand in twos and threes till they see you
func _prowlers() -> void:
	if not LOYAL or view["mark"] == null or NAME in preload("res://scripts/data/recon.gd").NONE or not _prowl_here(int(view["stage"])):
		return
	var f: Dictionary = preload("res://scripts/data/recon.gd").foes(self, int(view["stage"]))
	var kinds: Array = f.keys().filter(func(k: String) -> bool: return Fighter.KINDS.has(k) and not k in Fighter.MACHINES and not k in Fighter.WILD and float(Fighter.KINDS[k]["hp"]) < 140.0)
	if kinds.is_empty():
		return
	kinds.sort_custom(func(a: String, b: String) -> bool: return int(f[a]) > int(f[b]))
	var way := paths.find(_home(), Vector3(view["mark"][0], 0, view["mark"][1]))
	var long := 0.0
	for i in range(1, way.size()):
		long += way[i].distance_to(way[i - 1])
	if long < 70.0:
		return
	var groups := clampi(int(long / 75.0), 1, 4)
	for g in groups:
		var at := way[int((way.size() - 1) * (g + 1.0) / (groups + 1.0))]
		var a := randf() * TAU
		var p := paths.place(paths.nearest(at + Vector3(cos(a), 0, sin(a)) * randf_range(5.0, 12.0)))
		if p.distance_to(_home()) < 38.0 or not paths.joined(p, _home()):
			continue
		for i in maxi(1, roundi(2.0 * float(_hard()["many"]))):
			var who := _spawn(kinds[0] if i != 1 or kinds.size() < 2 else kinds[1], Vector2(p.x, p.z), 2.5)
			who.hunt = false
			who.post = who.global_position


func _prowl_here(_s: int) -> bool:        # not where you mustn't be seen (level_story.gd), or where nobody of theirs has any business
	return true


## The notice board in the inn: a true thing about that year, and everything there is to search comes on your map
func _read_board() -> void:
	var s: String = Tag.Words.of(str(get("TRUE_"))) if "TRUE_" in self and str(get("TRUE_")) != "" else ""
	if s == "":
		var l: Array = []
		for q: Array in CUTS.values():
			for c: Dictionary in q:
				if str(c.get("text", "")) != "":
					l.append(Tag.Words.of(c["text"]))
		s = str(l.pick_random()) if not l.is_empty() else ""
	var bits: Array = []
	for t: String in s.split(". "):
		if t.length() > 25:
			bits.append(t.strip_edges().trim_suffix(".") + ".")
	screen.say("The notice board", str(bits.pick_random()) if not bits.is_empty() else s)
	if not _told_where:
		_told_where = true
		screen.say("", "And in pencil underneath: where people have hidden things. It's all on your map now.")
	extras.ask_job()
	Sfx.near("tick")


func _rest_a_while() -> void:
	if _searched_now():
		return
	_rested = int(view["stage"])
	town.walker.arms.work("Warm yourself by the fire", 2.5)
	await get_tree().create_timer(2.5).timeout
	town.walker.arms.work("", 0.0)
	if not down:
		hp = full
		screen.say("", "Warm hands, dry feet. You're as good as new.")


## On every computer: what's there now
func _show_finds() -> void:
	var here := {}
	for q: Variant in view.get("found", []):
		if typeof(q) != TYPE_ARRAY or q.size() != 4 or not _is_find(str(q[1])) or here.size() > 40:
			continue
		var at := Vector2(float(q[2]), float(q[3]))
		if not at.is_finite():
			continue
		here[int(q[0])] = true
		if not _find_nodes.has(int(q[0])):
			var n := Finds.node(str(q[1]), town)
			add_child(n)
			n.position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
			n.rotation.y = float(int(q[0]) * 37 % 100) * 0.0628
			_find_nodes[int(q[0])] = n
	for id: int in _find_nodes.keys():
		if not here.has(id):
			_find_nodes[id].queue_free()
			_find_nodes.erase(id)


## The host: somebody begins to work on something, or stops ("")
func at_work(who: int, words := "", seconds := 0.0, at := Vector2.ZERO) -> void:
	var l: Array = (view.get("work", []) as Array).filter(func(q: Array) -> bool: return int(q[0]) != who)
	if words != "":
		l.append([who, words, seconds, at.x, at.y])
	if l != view.get("work", []):
		_show({"work": l})


var _work_seen := {}              # who -> [what, since when, where, how long]
func _show_work() -> void:
	var me := _me()
	var here := {}
	for q: Variant in view.get("work", []):
		if typeof(q) != TYPE_ARRAY or q.size() != 5 or typeof(q[1]) != TYPE_STRING:
			continue
		var who := int(q[0])
		here[who] = true
		if _work_seen.has(who) and _work_seen[who][0] == q[1] and _work_seen[who][2] == Vector2(q[3], q[4]):
			continue
		_work_seen[who] = [q[1], Time.get_ticks_msec(), Vector2(q[3], q[4]), maxf(0.1, float(q[2]))]
		if who == me:
			town.walker.arms.work(q[1], float(q[2]))
		elif town.together.people.has(who) and town.together.people[who].folk:
			town.together.people[who].folk.working = str(preload("res://scripts/doing.gd").HOW.get(str(q[1]).trim_prefix("F   "), ["search"])[0])
	for who: int in _work_seen.keys():
		if here.has(who):
			continue
		_work_seen.erase(who)
		if who == me:
			town.walker.arms.work("", 0.0)
		elif town.together.people.has(who) and town.together.people[who].folk:
			town.together.people[who].folk.working = ""


## What's being worked on changes while you look: the fire gets smaller, the flag goes up (spotart.gd)
func _work_on() -> void:
	for who: int in _work_seen:
		var q: Array = _work_seen[who]
		var k := clampf(float(Time.get_ticks_msec() - int(q[1])) * 0.001 / float(q[3]), 0.0, 1.0)
		for n: Node3D in (get_meta("spotart", {}) as Dictionary).values():
			if not n._done and n.spot.distance_to(q[2]) < 0.3:
				n.progress(k)


## Somebody leaves the story: gone, on every computer, without falling
func drop(id: int) -> void:
	if not fighters.has(id):
		return
	fighters[id].queue_free()
	fighters.erase(id)
	for p: int in town.together._here:
		_s_gone.rpc_id(p, id)


# ------------------------------------------------------------------ horses and the wagon
func _mount(who: int, id: int) -> void:
	if not fighters.has(id) or not fighters[id].kind in ["horse", "cart"] or _riders.has(who) or not _near(who, Vector2(fighters[id].global_position.x, fighters[id].global_position.z), 6.0):
		return
	var f: Fighter = fighters[id]
	_riders[who] = f.kind
	var at := f.global_position
	var yaw := f.yaw
	f.queue_free()
	fighters.erase(id)
	for p: int in town.together._here:
		_s_gone.rpc_id(p, id)
	if who == 1:
		_ride_now(f.kind, absi(id) % 5, at, yaw)
	else:
		_s_ride.rpc_id(who, f.kind, absi(id) % 5, at, yaw)


func _getoff(who: int, at: Vector3, yaw: float) -> void:
	if not _riders.has(who):
		return
	var kind: String = _riders[who]
	_riders.erase(who)
	if at == Vector3.INF or not at.is_finite():
		return
	var f := _make(_new_id(), kind, paths.place(paths.nearest(at)), false)
	f.yaw = yaw
	for id: int in fighters:                # whoever was riding in the back climbs down
		if fighters[id].has_meta("aboard") and fighters[id].get_meta("aboard")[0] == who:
			fighters[id].remove_meta("aboard")


func _ride_now(kind: String, look_: int, at: Vector3, yaw: float) -> void:
	var w: CharacterBody3D = town.walker
	if kind == "":
		w.get_off()
		return
	var m := Folk.new()
	m.setup("man", look_)
	m.only_horse()
	if kind == "cart":
		m.add_wagon(Color(0.66, 0.56, 0.36))
	w.place(at + Vector3.UP * 0.2, yaw)
	w.mount_up(kind, look_, m)
	Sfx.at("hoof", at)
	Sfx.at("neigh", at + Vector3.UP * 1.5, -5.0)


## Every physics frame while I ride: hoofbeats, and whoever's in the way goes down
func ridden(w: CharacterBody3D, dt: float) -> void:
	_hoof -= dt * absf(w.speed) / 6.0
	if _hoof < 0.0 and absf(w.speed) > 1.0:
		_hoof = 0.42
		sound("hoof", w.global_position)
	if absf(w.speed) < 3.5:
		return
	var ahead: Vector3 = -w.global_basis.z * signf(w.speed)
	var now := Time.get_ticks_msec()
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.down or f.d["side"] != 1 or now - int(_trample.get(id, -9999)) < 1200:
			continue
		var to := f.global_position - w.global_position
		if to.dot(ahead) > -0.3 and to.length() < (2.4 if w.ride == "horse" else 2.8):
			_trample[id] = now
			strike(id, TRAMPLE, ahead, false)
			w.shake(0.25)


func _carry() -> void:
	for who: int in _riders:
		if _riders[who] != "cart":
			continue
		var p := place_of(who)
		if p == Vector3.INF:
			continue
		var yaw: float = town.walker.rotation.y if who == 1 else float(town.together._moves[who][1]) if town.together._moves.has(who) else 0.0
		var b := Basis(Vector3.UP, yaw)
		var taken: Array[int] = []
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.has_meta("aboard") and f.get_meta("aboard")[0] == who:
				taken.append(f.get_meta("aboard")[1])
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if f.down or f.d["how"] != "" or f.kind in ["horse", "cart"]:
				continue
			if f.has_meta("aboard"):
				if f.get_meta("aboard")[0] != who:
					continue
				if inside(p) and inside(f.global_position):       # home: everybody down
					f.remove_meta("aboard")
					continue
				f.global_position = p + b * SEATS[f.get_meta("aboard")[1]]
				f.yaw = yaw
			elif taken.size() < 4 and not inside(f.global_position) and f.global_position.distance_to(p + b * Vector3(0, 0, 2.6)) < 4.0 and int(view["stage"]) in CARRY_STAGES:
				for k in 4:
					if not taken.has(k):
						f.set_meta("aboard", [who, k])
						taken.append(k)
						break


# ------------------------------------------------------------------ traps
## G: put down (or throw) the trap you've chosen
func set_trap() -> void:
	if down or view["party"]:
		return
	var mine: Dictionary = kit.get("traps", {})
	if int(mine.get(trap_pick, 0)) <= 0:
		next_trap()
		if int(mine.get(trap_pick, 0)) <= 0:
			screen.say("", TRAP_HINT)
			return
	var w: CharacterBody3D = town.walker
	var fwd := -w.global_basis.z
	var at := w.global_position + Vector3(fwd.x, 0, fwd.z).normalized() * 2.4
	if trap_pick in THROWN:                           # where you're looking
		at = _throw_to()
	at.y = town.floor_at(at.x, at.z)
	if _host():
		_trap(1, trap_pick, at, w.rotation.y)
	else:
		_c_trap.rpc_id(1, trap_pick, at, w.rotation.y)


const THROWN := ["pitch", "grenade", "hive"]
const THROW := 30.0               # how far you can throw (asked: you had to stand on top of an armoured car)
var _aim_throw := false           # G is held down: the arc and the ring are showing
var _arc_dots: MultiMeshInstance3D

## Where it comes down if you let go now: on whatever is in the middle of the screen, or as far as you can throw; never beyond a wall
func _throw_to() -> Vector3:
	var w: CharacterBody3D = town.walker
	var c: Camera3D = w.cam
	var space := town.get_world_3d().direct_space_state
	var look := -c.global_basis.z
	var flat := Vector3(look.x, 0, look.z).normalized()
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position, c.global_position + look * THROW, 1, [w.get_rid()]))
	var at: Vector3
	if not hit.is_empty():
		at = hit["position"] - flat * 0.15
	else:
		var far := clampf(23.0 + look.y * 22.0, 16.0, THROW - 1.0)
		var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position, c.global_position + flat * far, 1, [w.get_rid()]))
		at = w.global_position + flat * far if wall.is_empty() else wall["position"] - flat * 0.3
	at.y = town.floor_at(at.x, at.z)
	return at


## The way it flies, 0 to 1: what you're shown is what it does
static func throw_arc(from: Vector3, at: Vector3, k: float) -> Vector3:
	var up := (from + at) * 0.5 + Vector3.UP * (1.4 + 0.26 * from.distance_to(at))
	return from.lerp(up, k).lerp(up.lerp(at, k), k)


static func throw_secs(from: Vector3, at: Vector3) -> float:
	return clampf(from.distance_to(at) / 17.0, 0.45, 1.8)


## G goes down: aim, if it's something you throw; everything else is put down at once
func trap_key(down_: bool) -> void:
	if down_:
		if not down and not view["party"] and trap_pick in THROWN and int((kit.get("traps", {}) as Dictionary).get(trap_pick, 0)) > 0 and shop == "":
			_aim_throw = true
		else:
			set_trap()
	elif _aim_throw:
		_aim_throw = false
		set_trap()


## Dots along the way it'll fly, and a ring as wide as the blast where it comes down: red when there's an enemy in it
func _show_throw() -> void:
	if _aim_throw and (down or view["party"] or shop != "" or town.hud.paused() or not trap_pick in THROWN):
		_aim_throw = false
	if _arc_dots == null:
		if not _aim_throw:
			return
		_arc_dots = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = false
		var b := BoxMesh.new()
		b.size = Vector3.ONE * 0.10
		mm.mesh = b
		mm.instance_count = 74
		_arc_dots.multimesh = mm
		_arc_dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		town.add_child(_arc_dots)
	_arc_dots.visible = _aim_throw
	if not _aim_throw:
		return
	var from: Vector3 = town.walker.cam.global_transform * Vector3(0.25, -0.2, -0.5)
	var at := _throw_to()
	var wide: float = {"grenade": 5.5, "pitch": 3.2, "hive": 6.0}[trap_pick]
	var hot := false
	for id: int in fighters:
		var f: Fighter = fighters[id]
		hot = hot or not f.down and int(f.d["side"]) == 1 and f.global_position.distance_to(at) < wide
	var c := Color(1.0, 0.22, 0.12) if hot else Color(1.0, 0.80, 0.25)
	_arc_dots.material_override = Shot.glowing(c)
	for i in 74:
		var p: Vector3
		if i < 26:
			p = throw_arc(from, at, (i + 1) / 26.0)
		elif i < 66:                                          # the ring, on the ground it lies on
			var a := TAU * (i - 26) / 40.0
			p = Vector3(at.x + cos(a) * wide, 0, at.z + sin(a) * wide)
			p.y = town.floor_at(p.x, p.z) + 0.08
			if absf(p.y - at.y) > 2.5:
				p.y = at.y + 0.08
		else:                                                 # and a cross in the middle
			var s := (i - 66) % 4 * 0.14 + 0.14
			p = at + (Vector3(s, 0.08, 0) if i < 70 else Vector3(0, 0.08, s)) * Vector3(1.0 if i % 2 == 0 else -1.0, 1, 1.0 if i % 2 == 0 else -1.0)
		var big := (0.35 + 0.65 * i / 26.0) if i < 26 else 1.0
		_arc_dots.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * big), p))


## T: the next kind of trap you have
func next_trap() -> void:
	var mine: Dictionary = kit.get("traps", {})
	for i in range(1, TRAPS.size() + 1):
		var k: String = TRAPS[(TRAPS.find(trap_pick) + i) % TRAPS.size()]
		if int(mine.get(k, 0)) > 0:
			trap_pick = k
			return


func _trap(who: int, kind: String, at: Vector3, yaw: float) -> void:
	var mine := _kit_of(who)
	if not kind in TRAPS or int(mine.get("traps", {}).get(kind, 0)) <= 0 or not at.is_finite() or place_of(who).distance_to(at) > (THROW + 6.0 if kind in THROWN else 17.0) or _traps.size() >= 60:
		return
	mine["traps"][kind] = int(mine["traps"][kind]) - 1
	_give(who, mine, -1)
	_next_trap += 1
	var id := _next_trap
	_traps[id] = {"kind": kind, "at": at, "yaw": yaw, "t": 0.0, "fly": throw_secs(place_of(who) + Vector3.UP * 1.5, at), "hp": 240.0, "hit": {}, "who": who, "tick": 0.0}
	if kind == "fence":
		paths.block(_fence_ends(at, yaw), true)
		paths.join()
	var from := place_of(who) + Vector3.UP * 1.5
	_show_trap(id, kind, at, yaw, from)
	for p: int in town.together._here:
		_s_trap.rpc_id(p, id, kind, at, yaw, from)


func _fence_ends(at: Vector3, yaw: float) -> Array:
	var x := Basis(Vector3.UP, yaw) * Vector3.RIGHT
	return [at - x * 1.7, at + x * 1.7]


func _tick_traps(dt: float) -> void:
	for id: int in _traps.keys():
		var q: Dictionary = _traps[id]
		q["t"] = float(q["t"]) + dt
		var at: Vector3 = q["at"]
		var gone := false
		match q["kind"]:
			"garlic":
				gone = q["t"] > 150.0
				for fid: int in fighters.keys():
					var f: Fighter = fighters.get(fid)
					if f == null or f.down or f.d["side"] != 1 or q["hit"].has(fid) or f.kind == "ram":
						continue
					if Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length() < 2.0:
						q["hit"][fid] = true
						f.slow = 4.0
						_take(fid, 75.0 if f.kind in ["rider", "tatar", "sipahi"] else 20.0, Vector3.UP, int(q["who"]))
			"fence":
				var e: Array = _fence_ends(at, q["yaw"])
				for fid: int in fighters:
					var f: Fighter = fighters[fid]
					if not f.down and f.d["side"] == 1 and f.d["how"] != "bow":
						var c := Geometry3D.get_closest_point_to_segment(f.global_position, e[0], e[1])
						if c.distance_to(f.global_position) < 1.5:
							q["hp"] = float(q["hp"]) - 14.0 * dt
				gone = float(q["hp"]) <= 0.0
			"grenade":
				gone = q["t"] > float(q["fly"]) + 0.9
				if not gone and q["t"] > float(q["fly"]):          # it came down by a machine: at once, before that drives on
					for fid: int in fighters:
						gone = gone or fighters[fid].kind in Fighter.WHEELS and not fighters[fid].down and fighters[fid].global_position.distance_to(at) < 3.2
				if gone:
					for fid: int in fighters.keys():           # (whoever threw it gets the gold; a direct hit stops wheels too)
						var f: Fighter = fighters.get(fid)
						if f != null and not f.down and f.d["side"] == 1 and f.global_position.distance_to(at) < 5.5:
							_blasted[fid] = Time.get_ticks_msec()
							_take(fid, 420.0 if f.kind in Fighter.WHEELS or f.kind == "fieldgun" else 150.0 * (1.15 - f.global_position.distance_to(at) / 7.0), at.direction_to(f.global_position), int(q["who"]))
					boom(at, 45.0, 5.0)
			"pitch":
				gone = q["t"] > float(q["fly"]) + 9.8
				q["tick"] = float(q["tick"]) + dt
				if q["tick"] >= 0.5 and q["t"] > float(q["fly"]):
					q["tick"] = 0.0
					for fid: int in fighters.keys():
						var f: Fighter = fighters.get(fid)
						if f != null and not f.down and f.d["side"] == 1 and f.global_position.distance_to(at) < 3.2:
							_take(fid, 20.0 if f.kind == "utopek" else 13.0, Vector3.UP, int(q["who"]))
			"hive":                               # they go for whoever's nearest, and it isn't you: you carried them nicely
				gone = q["t"] > 13.0
				q["tick"] = float(q["tick"]) + dt
				if q["tick"] >= 0.5 and q["t"] > 0.7:
					q["tick"] = 0.0
					for fid: int in fighters.keys():
						var f: Fighter = fighters.get(fid)
						if f != null and not f.down and f.d["side"] == 1 and f.global_position.distance_to(at) < 5.5:
							f.slow = 1.0
							_take(fid, 12.0, Vector3.UP, int(q["who"]))
		if gone:
			_trap_off(id)


func _trap_off(id: int) -> void:
	if not _traps.has(id):
		return
	var q: Dictionary = _traps[id]
	if q["kind"] == "fence":
		paths.block(_fence_ends(q["at"], q["yaw"]), false)
		paths.join()
	_traps.erase(id)
	_hide_trap(id)
	for p: int in town.together._here:
		_s_trap_gone.rpc_id(p, id)


func _clear_traps() -> void:
	for id: int in _traps.keys():
		_trap_off(id)
	for id: int in _trap_nodes.keys():
		_hide_trap(id)


func _show_trap(id: int, kind: String, at: Vector3, yaw: float, from: Vector3) -> void:
	var n := Node3D.new()
	town.add_child(n)
	n.global_position = at
	n.rotation.y = yaw
	_trap_nodes[id] = n
	match kind:
		"garlic":                           # little four-pointed irons, however they fall one point is up
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			var p := PrismMesh.new()
			p.size = Vector3(0.07, 0.09, 0.07)
			p.material = town._paintbox(Color(0.16, 0.16, 0.17), 0.5, 0.6)
			mm.mesh = p
			mm.instance_count = 46
			var r := RandomNumberGenerator.new()
			r.seed = id
			for i in 46:
				var o := Vector2.from_angle(r.randf() * TAU) * sqrt(r.randf()) * 1.9
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3(o.x, town.floor_at(at.x + o.x, at.z + o.y) - at.y + 0.03, o.y)))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(mi)
		"fence":                            # sharpened stakes crossed over a log
			var wood: StandardMaterial3D = town._paintbox(Color(0.42, 0.31, 0.21), 0.95)
			var log_ := CylinderMesh.new()
			log_.top_radius = 0.12
			log_.bottom_radius = 0.12
			log_.height = 3.6
			log_.material = wood
			var li := MeshInstance3D.new()
			li.mesh = log_
			li.rotation.z = PI / 2
			li.position.y = 0.55
			n.add_child(li)
			for i in 6:
				for s: float in [-1.0, 1.0]:
					var st := CylinderMesh.new()
					st.top_radius = 0.005
					st.bottom_radius = 0.06
					st.height = 1.9
					st.material = wood
					var sm := MeshInstance3D.new()
					sm.mesh = st
					sm.position = Vector3(-1.5 + i * 0.6, 0.55, 0)
					sm.rotation = Vector3(0.75 * s, 0, 0)
					n.add_child(sm)
			var body := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var b := BoxShape3D.new()
			b.size = Vector3(3.6, 1.2, 1.2)
			cs.shape = b
			cs.position.y = 0.6
			body.add_child(cs)
			n.add_child(body)
		"grenade":                          # thrown; it lies there a moment
			var g_ := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.045
			cy.bottom_radius = 0.045
			cy.height = 0.13
			cy.material = town._paintbox(Color(0.24, 0.26, 0.20), 0.6, 0.3)
			g_.mesh = cy
			n.add_child(g_)
			var fly := g_.create_tween()
			fly.tween_method(func(k: float) -> void:
				g_.global_position = throw_arc(from, at + Vector3.UP * 0.06, k)
				g_.rotation.x = k * 14.0, 0.0, 1.0, throw_secs(from, at))
			fly.tween_callback(func() -> void: sound("thunk", at))
		"hive":                             # a straw hive, thrown, and what was in it
			var skep := MeshInstance3D.new()
			var round_ := SphereMesh.new()
			round_.radius = 0.24
			round_.height = 0.44
			round_.material = town._paintbox(Color(0.72, 0.56, 0.26), 0.95)
			skep.mesh = round_
			n.add_child(skep)
			skep.global_position = from
			var go_ := n.create_tween()
			go_.tween_method(func(k: float) -> void: skep.global_position = throw_arc(from, at + Vector3.UP * 0.12, k), 0.0, 1.0, throw_secs(from, at))
			go_.tween_callback(func() -> void:
				sound("thunk", at)
				var cloud: CPUParticles3D = town.era.bees(3.2, 160)
				n.add_child(cloud)
				cloud.position.y = 1.3
				Sfx.burn(cloud, "bees", 45.0, -2.0))
		"pitch":                            # a pot, thrown, and fire where it breaks
			var pot := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 0.16
			sp.height = 0.3
			sp.material = town._paintbox(Color(0.48, 0.30, 0.18), 0.9)
			pot.mesh = sp
			town.add_child(pot)
			pot.global_position = from
			var t := pot.create_tween()
			t.tween_method(func(k: float) -> void: pot.global_position = throw_arc(from, at, k), 0.0, 1.0, throw_secs(from, at))
			t.tween_callback(func() -> void:
				sound("break", at, -8.0)
				puff(at + Vector3.UP * 0.3, Color(0.3, 0.2, 0.12), 12))
			t.tween_callback(pot.queue_free)
			var fire := CPUParticles3D.new()
			fire.amount = 70
			fire.lifetime = 0.9
			fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			fire.emission_sphere_radius = 2.8
			fire.direction = Vector3.UP
			fire.spread = 15.0
			fire.gravity = Vector3(0, 2.0, 0)
			fire.initial_velocity_min = 0.6
			fire.initial_velocity_max = 2.0
			fire.scale_amount_min = 1.0
			fire.scale_amount_max = 2.6
			var g := Gradient.new()
			g.colors = PackedColorArray([Color(1.0, 0.78, 0.35, 0.9), Color(1.0, 0.36, 0.08, 0.7), Color(0.2, 0.08, 0.04, 0.0)])
			fire.color_ramp = g
			fire.mesh = town.era._puff(0.6, true)
			fire.anim_offset_max = 1.0
			fire.angle_min = -180.0
			fire.angle_max = 180.0
			fire.emitting = false
			n.add_child(fire)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.55, 0.22)
			l.omni_range = 11.0
			l.light_energy = 0.0
			l.position.y = 1.2
			n.add_child(l)
			var go := n.create_tween()
			go.tween_interval(throw_secs(from, at))
			go.tween_callback(func() -> void:
				fire.emitting = true
				Sfx.burn(n))
			go.tween_property(l, "light_energy", 3.0, 0.3)
			go.tween_interval(9.0)
			go.tween_callback(func() -> void: fire.emitting = false)
			go.tween_property(l, "light_energy", 0.0, 1.0)


func _hide_trap(id: int) -> void:
	if _trap_nodes.has(id):
		if is_instance_valid(_trap_nodes[id]):
			_trap_nodes[id].queue_free()
		_trap_nodes.erase(id)


# ------------------------------------------------------------------ from friends to the host
func _ok(id: int) -> bool:
	return is_inside_tree() and _host() and town.together._here.has(id)


@rpc("any_peer", "call_remote", "reliable")
func _c_ready() -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var id := multiplayer.get_remote_sender_id()
	if not _ok(id):
		return
	if not town.together.often(id, "ready", 4.0, 1.0):
		return
	_s_view.rpc_id(id, view)
	_s_shut.rpc_id(id, town.era.gate_shut > 0.5)
	if town.era.gate_broken:
		_s_gate.rpc_id(id, true, 0.0)
	var mine := _kit_of(id)
	if not _met.has(id):                    # (it hands things out: once each)
		_late(id, mine)
	_s_kit.rpc_id(id, mine, -1)
	if mine["arms"].has(1):
		_s_bolts.rpc_id(id, 3)
	for t: int in _traps:                   # (traps already down: a late friend must see the wire too)
		var q: Dictionary = _traps[t]
		_s_trap.rpc_id(id, t, q["kind"], q["at"], q["yaw"], q["at"])
	if not _met.has(id):                    # (a slow answer, and they ask again: only put them at the start the first time, or they're snatched back from where they've walked to)
		_met[id] = true
		_raise(id, 100.0)


@rpc("any_peer", "call_remote", "reliable")
func _c_strike(id: int, arm: int, from: Vector3, head: bool) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if not _ok(who) or not fighters.has(id) or arm < TRAMPLE or arm >= Arms.LIST.size() or not from.is_finite() or _downs.has(who) or not town.together.often(who, "hit", 60.0, 20.0):
		return
	if arm == TRAMPLE:
		if not _riders.has(who) or place_of(who).distance_to(fighters[id].global_position) > 7.0:
			return
	elif arm < 0 or not _kit_of(who)["arms"].has(arm) or place_of(who).distance_to(fighters[id].global_position) > float(tuned(arm, _kit_of(who))["reach"]) + 4.0:
		return
	_strike(who, id, arm, from.limit_length(1.0), head)


@rpc("any_peer", "call_remote", "reliable")
func _c_buy(k: String, item: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_buy(who, k, item)


@rpc("any_peer", "call_remote", "reliable")
func _c_improve(k: String, arm: int) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and arm >= 0 and arm < Arms.LIST.size():
		_improve(who, k, arm)


@rpc("any_peer", "call_remote", "reliable")
func _c_ate(f: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and FOOD.has(f):
		var mine := _kit_of(who)
		mine["food"][f] = maxi(0, int(mine["food"].get(f, 0)) - 1)


@rpc("any_peer", "call_remote", "reliable")
func _c_use_thing(what: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_thing(who, what)


@rpc("any_peer", "call_remote", "reliable")
func _c_mount(id: int) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_mount(who, id)


@rpc("any_peer", "call_remote", "reliable")
func _c_getoff(at: Vector3, yaw: float) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and at.is_finite() and is_finite(yaw) and place_of(who).distance_to(at) < 8.0:
		_getoff(who, at, yaw)


@rpc("any_peer", "call_remote", "reliable")
func _c_trap(kind: String, at: Vector3, yaw: float) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and is_finite(yaw):
		_trap(who, kind, at, yaw)


@rpc("any_peer", "call_remote", "reliable")
func _c_down() -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and not _downs.has(who) and Time.get_ticks_msec() - int(_raised.get(who, -99999)) > 1500:
		_down(who)


# ------------------------------------------------------------------ from the host to friends
@rpc("authority", "call_remote", "reliable")
func _s_view(v: Dictionary) -> void:
	if not is_inside_tree():
		return
	var was := view.duplicate()
	view.merge(v, true)
	_seen(was)


@rpc("authority", "call_remote", "unreliable_ordered")
func _s_fighters(a: PackedFloat32Array) -> void:
	if not is_inside_tree() or not _ready_:
		return
	for i in range(0, a.size() - 6, 7):
		if not is_finite(a[i]) or not is_finite(a[i + 1]) or not is_finite(a[i + 5]) or not is_finite(a[i + 6]):
			continue
		var id := int(a[i])
		var at := Vector3(a[i + 2], a[i + 3], a[i + 4])
		if _dead.has(id) or not at.is_finite():
			continue
		if not fighters.has(id):
			if fighters.size() >= 280:
				return
			_make(id, Fighter.NAMES[clampi(int(a[i + 1]), 0, Fighter.NAMES.size() - 1)], at, true)
		if is_instance_valid(fighters[id]) and not fighters[id].down:
			fighters[id].heard(at, a[i + 5], a[i + 6])


@rpc("authority", "call_remote", "unreliable")
func _s_act(id: int, how: String) -> void:
	if is_inside_tree():
		_act(id, how)


@rpc("authority", "call_remote", "unreliable")
func _s_flinch(id: int) -> void:
	if is_inside_tree() and fighters.has(id) and is_instance_valid(fighters[id]):
		fighters[id].folk.flinch()


@rpc("authority", "call_remote", "unreliable")
func _s_pow(at: Vector3, dir: Vector3, big: bool) -> void:
	if is_inside_tree() and at.is_finite() and dir.is_finite():
		_pow(at, dir.limit_length(1.0), big)


@rpc("authority", "call_remote", "reliable")
func _s_fell(id: int, dir: Vector3) -> void:
	if is_inside_tree() and dir.is_finite():
		_fell(id, dir)


@rpc("authority", "call_remote", "reliable")
func _s_gone(id: int) -> void:
	if is_inside_tree() and fighters.has(id):
		if is_instance_valid(fighters[id]):
			fighters[id].queue_free()
		fighters.erase(id)


@rpc("authority", "call_remote", "reliable")
func _s_hurt(dmg: float, from: Vector3, how: String) -> void:
	if is_inside_tree() and is_finite(dmg) and from.is_finite():
		hurt_me(dmg, from, how)


@rpc("authority", "call_remote", "reliable")
func _s_up(at: Vector3, health: float) -> void:
	if is_inside_tree() and at.is_finite() and is_finite(health):
		brought_in += 1
		get_up(at, health)


@rpc("authority", "call_remote", "unreliable")
func _s_arrow(a: Vector3, b: Vector3, secs: float) -> void:
	if is_inside_tree() and a.is_finite() and b.is_finite() and is_finite(secs):
		_fly(a, b, clampf(secs, 0.0, 10.0))


@rpc("authority", "call_remote", "reliable")
func _s_boom(at: Vector3) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	if at.is_finite():
		_boom(at)


@rpc("authority", "call_remote", "unreliable")
func _s_tracer(a: Vector3, b: Vector3, loud: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	if a.is_finite() and b.is_finite():
		_tracer(a, b, loud)


@rpc("authority", "call_remote", "reliable")
func _s_gate(broken: bool, dmg: float) -> void:
	if is_inside_tree():
		_gate_event(broken, dmg)


@rpc("authority", "call_remote", "reliable")
func _s_shut(on: bool) -> void:
	if is_inside_tree():
		town.era.shut_gate(on)


@rpc("authority", "call_remote", "reliable")
func _s_kit(k: Dictionary, arm: int) -> void:
	if is_inside_tree():
		kit = k
		_let_in = true
		_dress(arm)
		if arm >= 0:
			Sfx.near("coin")


@rpc("authority", "call_remote", "reliable")
func _s_ride(kind: String, look_: int, at: Vector3, yaw: float) -> void:
	if is_inside_tree() and at.is_finite() and is_finite(yaw):
		_ride_now(kind, look_, at, yaw)


@rpc("authority", "call_remote", "reliable")
func _s_trap(id: int, kind: String, at: Vector3, yaw: float, from: Vector3) -> void:
	if is_inside_tree() and at.is_finite() and is_finite(yaw) and from.is_finite():
		_hide_trap(id)                      # (told twice: one trap)
		if _trap_nodes.size() < 80:
			_show_trap(id, kind, at, yaw, from)


@rpc("authority", "call_remote", "reliable")
func _s_trap_gone(id: int) -> void:
	if is_inside_tree():
		_hide_trap(id)


@rpc("authority", "call_remote", "reliable")
func _s_bolts(n: int) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	bolts = n


@rpc("authority", "call_remote", "reliable")
func _s_say(name_: String, text: String) -> void:
	if is_inside_tree():
		screen.say(name_, text)


@rpc("authority", "call_remote", "unreliable")
func _s_sound(nm: String, at: Vector3) -> void:
	if is_inside_tree() and at.is_finite():
		sound(nm, at)
