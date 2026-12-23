extends "res://scripts/level.gd"
## Team fights (asked: friends on the Wi-Fi in two teams, in the real streets): the Whites from the castle yard against the
## Reds from the Rynek, with the Zamkowy bridge between them. Put the other team down; first to fifteen, or the most in ten
## minutes. On your own, the Reds are the computer's soldiers. In today's town at war (2027), in summer.

const Body := preload("res://scripts/target_body.gd")
const AREA := Rect2(-150, -480, 460, 560)
const BASES := [Vector2(60, -405), Vector2(2, 30)]
const TEAMS := ["The Whites", "The Reds"]
const WIN := 15

var _last_hit := {}                                # the host: who hit each player last
var _bodies := {}                                  # every computer: peer id -> the body you can hit
var _bots_t := 0.0


func _init() -> void:
	NAME = "teams"
	STAGES = ["", "Team fight"]
	SUBTITLES = ["", "The castle against the Rynek"]
	HOURS = ["day", "day"]
	SEASONS = ["summer", "summer"]
	SPAWN_STAGE = 1
	START_GOLD = 0
	FOOD_HINT = "there's no food in a team fight; you'll get up again"
	FINDS = 6
	ARMIES = {1: ["eu"]}
	START_KIT = {"arms": [], "hat": false, "shield": false, "mail": false, "food": {"pierogi": 3}, "traps": {}}
	GOODS = {"pierogi": ["Pierogi", 4, "+45 food, +35 health"]}
	FOOD = {"pierogi": [45.0, 35.0]}
	TRAPS = []
	SHOPS = {}
	CARRY_STAGES = []


func _paths() -> void:
	paths.setup(town, [], AREA, 2.0)
	paths.inside_of = func(_p: Vector3) -> bool: return false
	paths.add(town.era.opens, false)
	paths.add(town.era.blocks, true)
	paths.way = []


func inside(_p: Vector3) -> bool:
	return false


## Which team: by the order people came (the host is a White); on your own, you're the Whites
func team(id: int) -> int:
	if not Net.is_online():
		return 0
	return maxi(0, Net.players.keys().find(id)) % 2


func _level_ready() -> void:
	for c: Node3D in town.era.charges:
		c.visible = false
	town.era.raise_flag()


func _late(_id: int, mine: Dictionary) -> void:
	for id: String in ["grot", "vis100", "szabla", "fireaxe"]:
		var i := _index(id)
		if not mine["arms"].has(i):
			mine["arms"].append(i)


func _stage_start(_s: int) -> void:
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		_give(k, mine, -1)
	_show({"score": [0, 0]})


func _stage(_s: int) -> void:
	_show({"goal": "Put the other team down: first to %d" % WIN})          # (here: _begin empties it after _stage_start)
	_everyone("", "%s against %s. The bridge is between you." % [TEAMS[0], TEAMS[1]])


func _home() -> Vector3:
	return paths.place(paths.nearest(Vector3(BASES[0].x, 0, BASES[0].y)))


func _stable(_s: int) -> void:
	pass


## Everybody gets up at their own team's base
func _raise(id: int, health: float) -> void:
	_raised[id] = Time.get_ticks_msec()
	var b: Vector2 = BASES[team(id)]
	var at := paths.place(paths.nearest(Vector3(b.x + randf_range(-4, 4), 0, b.y + randf_range(-4, 4)))) + Vector3.UP * 0.3
	if id == 1:
		get_up(at, health)
	elif town.together._here.has(id):
		_s_up.rpc_id(id, at, health)


## Down for five seconds, then up again at home: nobody's out for good in a team fight
func _fallen(dt: float) -> void:
	for id: int in _downs.keys():
		_downs[id] = float(_downs[id]) - dt * 1.8
		if _downs[id] <= 0.0:
			_downs.erase(id)
			_raise(id, 100.0)
			_show({"downs": _downs.keys()})


func _down(who: int) -> void:
	super._down(who)
	var by: int = _last_hit.get(who, 0)
	_last_hit.erase(who)
	var t := 1 - team(who)                             # (whoever did it, the other team scores)
	if by != 0 and by > 0 and team(by) == team(who):
		return
	_point(t, who)


func _point(t: int, _who: int) -> void:
	var score: Array = (view.get("score", [0, 0]) as Array).duplicate()
	score[t] = int(score[t]) + 1
	_show({"score": score})
	_everyone("", "%s: %d   ·   %s: %d" % [TEAMS[0], score[0], TEAMS[1], score[1]])
	if int(score[t]) >= WIN:
		_finish(t)


func _finish(t: int) -> void:
	if view["party"]:
		return
	_clear(false)
	_everyone("", "%s win." % TEAMS[t])
	_show({"party": true, "end": {"saved": view["score"][0], "killed": view["score"][1], "secs": int(_all), "bank": town.gold}})


# ------------------------------------------------------------------ hitting each other
## Every computer: a body for each player of the other team, for the guns and blades to find
func _level_process(_dt: float, _me_: Vector3) -> void:
	for id: int in town.together.people:
		var p: Node3D = town.together.people[id]
		if not _bodies.has(id) or not is_instance_valid(_bodies[id]):
			var b := Body.new()
			b.peer = id
			p.side(team(id))
			b.level = self
			b.collision_layer = 4
			b.collision_mask = 0
			var cs := CollisionShape3D.new()
			var c := CapsuleShape3D.new()
			c.radius = 0.38
			c.height = 1.85
			cs.shape = c
			cs.position.y = 0.92
			b.add_child(cs)
			p.add_child(b)
			_bodies[id] = b
		var foe: bool = team(id) != team(_me())
		var body: Node = _bodies[id]
		if foe and not body.is_in_group("target"):
			body.add_to_group("target")
		elif not foe and body.is_in_group("target"):
			body.remove_from_group("target")
		(body as CollisionObject3D).collision_layer = 4 if foe and not (view["downs"] as Array).has(id) else 0


## I've hit another player: the host decides
func pvp(peer: int, arm: int, _dir: Vector3, at: Vector3) -> void:
	if team(peer) == team(_me()) or view["party"]:
		return
	var p: Node3D = town.together.people.get(peer)
	var head: bool = p != null and at != Vector3.ZERO and at.y > p.global_position.y + 1.5
	sound("hit", at if at != Vector3.ZERO else town.walker.global_position)
	if p:
		bleed(p.global_position + Vector3.UP * 1.1, p.global_position - town.walker.global_position, 8)
	screen.hit(false)
	if _host():
		_pvp(1, peer, arm, head)
	else:
		_c_pvp.rpc_id(1, peer, arm, head)


func _pvp(who: int, target: int, arm: int, head: bool) -> void:
	if arm < 0 or arm >= Arms.LIST.size() or team(who) == team(target) or _downs.has(target) or view["party"]:
		return
	var dmg := float(tuned(arm, _kit_of(who))["dmg"]) * (1.7 if head else 1.0) * 0.6          # (people are tougher than straw)
	_last_hit[target] = who
	var from := place_of(who)
	if target == 1:
		hurt_me(dmg, from, "gun")
	elif town.together._here.has(target):
		_s_hurt.rpc_id(target, dmg, from, "gun")


@rpc("any_peer", "call_remote", "reliable")
func _c_pvp(target: int, arm: int, head: bool) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if not _ok(who) or not (target == 1 or town.together._here.has(target)) or arm < 0 or arm >= Arms.LIST.size() or _downs.has(who):
		return
	if not _kit_of(who)["arms"].has(arm) or place_of(who) == Vector3.INF or place_of(target) == Vector3.INF or place_of(who).distance_to(place_of(target)) > float(tuned(arm, _kit_of(who))["reach"]) + 5.0:
		return
	if town.together.often(who, "hit", 60.0, 20.0):
		_pvp(who, target, arm, head)


# ------------------------------------------------------------------ the host: the clock, and soldiers when you're on your own
func _story(dt: float) -> void:
	if view["party"]:
		return
	var s: Array = view.get("score", [0, 0])
	_note("%s %d  ·  %s %d   ·   %s" % [TEAMS[0], s[0], TEAMS[1], s[1], "%d:%02d" % [maxi(0, int(600.0 - _t)) / 60, maxi(0, int(600.0 - _t)) % 60]])
	if town.together._here.is_empty():                  # on your own: the Reds are soldiers from the Rynek
		_bots_t -= dt
		if _bots_t <= 0.0 and _foes() < 4:
			_bots_t = 6.0
			_wave({"soldier": 1}, BASES[1], 6.0)
	if _t > 600.0:
		_finish(0 if int(s[0]) >= int(s[1]) else 1)


## A soldier down counts for the Whites (on your own)
func _take(id: int, dmg: float, dir: Vector3, who: int) -> void:
	var was: bool = fighters.has(id) and fighters[id].d["side"] == 1
	super._take(id, dmg, dir, who)
	if was and not fighters.has(id) and who > 0:
		_point(team(who), 0)


func _feast() -> void:
	Sfx.near("cheer")
	var s: Array = view.get("score", [0, 0])
	screen.title("%s win" % TEAMS[0 if int(s[0]) >= int(s[1]) else 1], "%d to %d" % [maxi(s[0], s[1]), mini(s[0], s[1])])


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	return W.of("%s %d, %s %d.\n\n" % [TEAMS[0], e["saved"], TEAMS[1], e["killed"]]) + W.of("Esc to leave.")
