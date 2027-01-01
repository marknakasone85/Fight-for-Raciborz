extends Node
## Squads (asked, 30 December 2026: "a lot of ours just stand there ... they can be done by groups in code"; after Hold the Line's squad). /root/Town/Level/Squads.
## The host thinks for whole groups, one group at a time, a few times a second, and gives everybody in it a place to be (fighter.gd `task`; `_soldier()` gets there, and shoots on the way):
##   nobody about: round you in a loose wedge while you walk, spread out behind corners and looking outwards when you stand
##   somebody to fight: up to places from which they see them, one squad from the front and the next from a side; blades go straight in; never far from you, or from the place that's to be held
##   lost some: more of them come up from behind, once for everybody there was
## What the level itself tells somebody (`post`) still counts: that's where they wait. In a group of enemies, and in each of your squads, one carries a big flag (bearers: sent to friends); when he
## falls, another one picks it up. The small map shows the flags, at its edge when they're further off.
const Marks := preload("res://scripts/marks.gd")
const Tag := preload("res://scripts/nametag.gd")
const Fighter := preload("res://scripts/fighter.gd")
const OFF := ["1981", "1983", "teams", "ages", "maze"]                                # nobody fights in squads here
const OURS := ["trooper", "operator", "seal", "marine", "ally", "guard", "bowman", "hajduk", "hussar", "kosynier", "polonais", "legion", "insurgent", "partisan", "indigene", "maroon"]
const FLAGS := ["pl", "haiti", "us", "gb", "ru", "de", "eu", "kp", "red", "cross", "kaiser", "fr", "pr", "turk", "sky", "mongol"]          # (1943's band and GROM's have none: they aren't a country)
const BIG := 5                       # in one of yours
const THEIRS := 7                    # in one of theirs

var level: Node
var town: Node3D
var squads := {}                     # number -> {"who": [ids], "foe": Vector3, "t": until it thinks again, "way": which side it goes round, "army"}
var groups := {}                     # the same for them: {"who", "army", "born", "flag"}
var banners := {}                    # everybody: fighter -> which flag he carries
var _next := 1
var _t := 0.0
var _turn := 0
var _posts := {}                     # what the level last told each of them, and since when it counts
var _step := -99
var _still := 0.0
var _me := Vector3.INF
var _sent := 0.0
var _want := 0                       # how many of yours there were at the most, in this stage
var _more := 0                       # how many can still come up
var _more_t := 0.0
var _stage := -1
var _clock := 0.0
var shots := 0                       # (tests)


func on() -> bool:
	return not level.NAME in OFF and not level.view["party"] and int(level.view["stage"]) > 0 and not Settings.has_arg("nosquads") and not ("gate_shut" in town.era and town.era.gate_shut > 0.5)


func _physics_process(dt: float) -> void:
	if level == null or not level._ready_ or not level._host():
		return
	if level.cut.playing:
		return
	_clock += dt
	_t -= dt
	_more_t -= dt
	var me: Vector3 = _lead()
	_still = _still + dt if _me != Vector3.INF and me != Vector3.INF and _me.distance_to(me) < 0.5 else 0.0
	if _still <= 0.0:
		_me = me
	if _t > 0.0:
		return
	_t = 0.12
	if not on() or me == Vector3.INF:
		for id: int in level.fighters:
			level.fighters[id].task = Vector3.INF
		if level.view["party"] and not banners.is_empty():
			_set_banners({})
		return
	if int(level.view["stage"]) != _stage or level._tries != int(get_meta("tries", -1)):
		_stage = int(level.view["stage"])
		set_meta("tries", level._tries)
		squads.clear()
		groups.clear()
		_posts.clear()
		_want = 0
		_more = 0
		_more_t = 25.0
	_turn += 1
	if _turn % 4 == 0:
		_muster()
		_flags()
	if squads.is_empty():
		return
	var all := squads.keys()
	_think(squads[all[_turn % all.size()]], me)


## The player the squads go with: the first one on his feet
func _lead() -> Vector3:
	var up: Array = level.standing()
	return Vector3.INF if up.is_empty() else level.place_of(up[0])


func _near_player(p: Vector3) -> float:
	var d := 1e9
	for k: int in level.standing():
		d = minf(d, level.place_of(k).distance_to(p))
	return d


# ------------------------------------------------------------------ who belongs together
func _muster() -> void:
	var mine := {}
	var n := 0
	for id: int in level.fighters:
		var f: Fighter = level.fighters[id]
		if f.down:
			continue
		if int(f.d["side"]) == 0 and f.kind in OURS and f.d["how"] != "" and not f.has_meta("aboard") and not f.has_meta("hold") and not f.has_meta("perch") and not is_instance_valid(f.tag):
			mine[id] = f
			n += 1
		elif int(f.d["side"]) == 1:
			_group(f)
	for k: int in squads.keys():
		var q: Dictionary = squads[k]
		q["who"] = q["who"].filter(func(id: int) -> bool: return mine.has(id))
		if q["who"].is_empty():
			squads.erase(k)
			continue
		for id: int in q["who"]:
			mine.erase(id)
	for id: int in mine:                                        # newcomers: to the nearest squad of theirs with room, or a new one
		var f: Fighter = mine[id]
		var best := 0
		var near := 45.0
		for k: int in squads:
			var q: Dictionary = squads[k]
			if q["who"].size() < BIG and q["blades"] == _blade(f):
				var d := _middle(q).distance_to(f.global_position)
				if d < near:
					near = d
					best = k
		if best == 0:
			best = _next
			squads[best] = {"who": [], "foe": Vector3.INF, "way": [0.0, 1.0, -1.0][_next % 3], "blades": _blade(f), "army": Marks.of(f.kind), "flag": 0}
			_next += 1
		squads[best]["who"].append(id)
	if n > _want:
		_more = mini(_more + n - _want, 12)
		_want = n
	_reinforce(n)
	for k: int in groups.keys():
		groups[k]["who"] = groups[k]["who"].filter(func(id: int) -> bool: return level.fighters.has(id) and not level.fighters[id].down)
		if groups[k]["who"].is_empty():
			groups.erase(k)


static func _blade(f: Fighter) -> bool:
	return not f.d["how"] in ["gun", "bow", "mg"]


## They come together, and they stay a group: whoever turned up near them at about the same time, of the same army
func _group(f: Fighter) -> void:
	if f.has_meta("group") or f.has_meta("calm") or f.has_meta("perch") or f.kind in Fighter.MACHINES or f.kind in Fighter.WILD or level.NAME in ["1943", "grom"]:
		return
	var army := Marks.of(f.kind, level.army(f.id) if f.kind == "soldier" else "")
	if not army in FLAGS:
		return
	for k: int in groups:
		var g: Dictionary = groups[k]
		if g["army"] == army and g["who"].size() < THEIRS and _clock - float(g["born"]) < 14.0 and not g["who"].is_empty() and _middle(g).distance_to(f.global_position) < 24.0:
			g["who"].append(f.id)
			f.set_meta("group", k)
			return
	groups[_next] = {"who": [f.id], "army": army, "born": _clock, "flag": 0}
	f.set_meta("group", _next)
	_next += 1


func _middle(q: Dictionary) -> Vector3:
	var o := Vector3.ZERO
	var n := 0
	for id: int in q["who"]:
		if level.fighters.has(id):
			o += level.fighters[id].global_position
			n += 1
	return o / maxf(1.0, n)


## You've lost some of them: two more come up from where the stage began, if that's out of sight. Once for everybody there was
func _reinforce(n: int) -> void:
	if _want < 3 or n >= _want or _more <= 0 or _more_t > 0.0 or not _fighting():
		return
	var at: Vector3 = level._home()
	var up: Array = level.standing()
	if up.is_empty() or up.any(func(k: int) -> bool: return level.place_of(k).distance_to(at) < 40.0 and level.sees(level.place_of(k) + Vector3.UP * 1.6, at + Vector3.UP * 1.3)):
		at = _behind(level.place_of(up[0]))
	if at == Vector3.INF or _foes_near(at, 26.0):
		_more_t = 5.0
		return
	var kind := ""
	for k: int in squads:
		kind = level.fighters[squads[k]["who"][0]].kind
	if kind == "":
		return
	_more_t = 24.0
	for i in mini(mini(2, _more), _want - n):
		_more -= 1
		var f: Fighter = level._spawn(kind, Vector2(at.x, at.z), 2.5)
		f.post = f.global_position
	if not bool(get_meta("told", false)):
		set_meta("told", true)
		level._everyone(level.HELPER, "More of ours are coming up!")


## Somewhere behind you that you can't see, and can be walked from
func _behind(p: Vector3) -> Vector3:
	for i in 10:
		var a := randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * randf_range(28.0, 46.0)
		var c: Vector3 = level.paths.place(level.paths.nearest(q))
		if level.paths.open(c) and level.paths.joined(c, p) and not level.wet(c, p) and not level.sees(p + Vector3.UP * 1.6, c + Vector3.UP * 1.3) and not _foes_near(c, 26.0):
			return c
	return Vector3.INF


func _foes_near(p: Vector3, far: float) -> bool:
	for id: int in level.fighters:
		var f: Fighter = level.fighters[id]
		if not f.down and int(f.d["side"]) == 1 and f.global_position.distance_to(p) < far:
			return true
	return false


## Half as many more of them at once as you have men in squads
func help() -> int:
	var n := 0
	for k: int in squads:
		n += squads[k]["who"].size()
	return mini(8, n / 2)


func _fighting() -> bool:
	for k: int in squads:
		if squads[k]["foe"] != Vector3.INF:
			return true
	return false


# ------------------------------------------------------------------ what one squad does now
func _do() -> String:
	return str(level._st.get("do", "")) if "_st" in level else "fight"


func _think(q: Dictionary, me: Vector3) -> void:
	var step: int = level._step
	if step != _step:                                         # a new order from the level: what it told them before doesn't count any more
		_step = step
		for id: int in _posts:
			_posts[id][1] = false
	var sneaking: bool = "_raised_" in level and not level._raised_ and not (level.PLAY[_stage].get("watch", {}) as Dictionary).is_empty()
	var mid := _middle(q)
	var foe := Vector3.INF if sneaking else _pick(q, mid, me)
	q["foe"] = foe
	var who: Array = q["who"]
	for i in who.size():
		var f: Fighter = level.fighters.get(who[i])
		if f == null or f.down:
			continue
		if not _posts.has(f.id):
			_posts[f.id] = [f.post, false]
		elif f.post != _posts[f.id][0]:                          # the level has sent them somewhere
			_posts[f.id] = [f.post, f.post != Vector3.INF]
		if sneaking:
			f.task = Vector3.INF
			continue
		if foe != Vector3.INF:
			if q["blades"]:
				f.task = foe
				f.busy = true
			elif _clock > f.task_t or f.task == Vector3.INF or not f.busy or f.task.distance_to(foe) > float(f.d["reach"]) * 0.95:
				f.task_t = _clock + randf_range(5.0, 9.0)
				f.task = _stand(f, foe, mid, float(q["way"]), i)
				f.busy = true
			f.task_look = foe
			continue
		if f.busy:
			f.busy = false
			f.task_t = 0.0
		if bool(_posts[f.id][1]) and _near_player(f.post) < 45.0:      # where it was told to be
			f.task = f.post
			f.task_look = f.post + (f.post - me)
			continue
		if _clock > f.task_t or f.task.distance_to(me) > 26.0:
			f.task_t = _clock + (randf_range(7.0, 13.0) if _still > 3.0 else 0.9)
			_with_you(f, me, i + absi(f.squad_no(q)) * BIG)


## Who to go for: near this squad, near one of you, awake, and not somebody another squad is on already
func _pick(q: Dictionary, mid: Vector3, me: Vector3) -> Vector3:
	var do := _do()
	var waiting: bool = do in ["wait", "buy"]
	var leash := 34.0 if waiting else (42.0 if do in ["escort", "use"] or not "_st" in level else 72.0)
	var best := Vector3.INF
	var far := 1e9
	for id: int in level.fighters:
		var o: Fighter = level.fighters[id]
		if o.down or int(o.d["side"]) != 1 or o.has_meta("calm") or o.kind in ["ram", "drone", "fieldgun"] or (o.has_meta("perch") and q["blades"]) or o.fleeing:
			continue
		if waiting and not o.hunt:
			continue
		var p := o.global_position
		if _near_player(p) > leash and p.distance_to(mid) > 24.0:
			continue
		if q["blades"] and (o.kind in Fighter.WHEELS or not _in_reach(p)):
			continue
		var d := p.distance_to(mid)
		for k: int in squads:
			if squads[k] != q and squads[k]["foe"] != Vector3.INF and squads[k]["foe"].distance_to(p) < 9.0:
				d += 16.0
		if d < far:
			far = d
			best = p
	return best


## Blades that hold a place don't run a mile from it
func _in_reach(p: Vector3) -> bool:
	if "_st" in level and _do() == "hold":
		var at: Vector2 = level._st["at"]
		return Vector2(p.x, p.z).distance_to(at) < float(level._st.get("r", 25.0)) + 14.0
	return true


## A place to shoot from: in sight of them and near enough, better with something to get behind, and not where one of the others is already
func _stand(f: Fighter, foe: Vector3, mid: Vector3, way: float, i: int) -> Vector3:
	var off := Vector3(mid.x - foe.x, 0, mid.z - foe.z)
	var r := clampf(off.length() * 0.82, 15.0, minf(float(f.d["reach"]) * 0.62, 34.0))
	var out := off.normalized() if off.length() > 1.0 else Vector3.FORWARD
	var best := Vector3.INF
	var most := -1e9
	for go in 4:
		var a := way * 0.75 + (i - 2.0) * 0.20 + randf_range(-0.35, 0.35)
		var p := foe + out.rotated(Vector3.UP, a) * r * randf_range(0.85, 1.15)
		var c: Vector3 = level.paths.place(level.paths.nearest(p))
		if not level.paths.open(c) or Vector2(c.x - p.x, c.z - p.z).length() > 7.0 or not level.paths.joined(f.global_position, c) or level.wet(f.global_position, c):
			continue
		if _do() == "hold":
			var at: Vector2 = level._st["at"]
			if Vector2(c.x, c.z).distance_to(at) > float(level._st.get("r", 25.0)):
				continue
		var k := -0.03 * f.global_position.distance_to(c)
		if level.sees(c + Vector3.UP * 1.4, foe + Vector3.UP * 1.2):
			k += 3.0
		k += 0.35 * _shelter(c, foe)
		if _near_player(c) > 45.0:
			k -= 2.0
		for o: int in level.fighters:
			if o != f.id and level.fighters[o].task != Vector3.INF and level.fighters[o].task.distance_to(c) < 2.2:
				k -= 1.5
		if k > most:
			most = k
			best = c
	return best if best != Vector3.INF else f.global_position


## How many squares round it have something in them on the side they'd shoot from
func _shelter(c: Vector3, foe: Vector3) -> int:
	var n := 0
	var to := Vector3(foe.x - c.x, 0, foe.z - c.z).normalized()
	for a: float in [-1.1, -0.6, 0.6, 1.1]:
		n += int(not level.paths.open(c + to.rotated(Vector3.UP, a) * float(level.paths.CELL) * 1.3))
	return n


## Nobody to fight: round you, and once you've stood still for a bit, spread out behind corners and looking the other way
func _with_you(f: Fighter, me: Vector3, i: int) -> void:
	var w: Node3D = town.walker
	var yaw: float = w.rotation.y if level.standing().has(1) else 0.0
	var p: Vector3
	if _still < 3.0:
		var side := -1.0 if i % 2 == 0 else 1.0
		p = me + Vector3(side * (3.6 + 1.7 * (i / 2)), 0, 1.0 + 1.5 * (i / 2)).rotated(Vector3.UP, yaw)
		f.task_look = me + Vector3(side * 6.0, 0, -30.0).rotated(Vector3.UP, yaw)
	else:
		var a := TAU * (i * 0.382) + _clock * 0.03
		p = me + Vector3(cos(a), 0, sin(a)) * (7.0 + 2.2 * (i % 4))
		f.task_look = me + Vector3(cos(a), 0, sin(a)) * 60.0
	var c: Vector3 = level.paths.place(level.paths.nearest(p))
	if level.paths.joined(f.global_position, c) and not level.wet(f.global_position, c) and level.inside(c) == level.inside(me):
		f.task = c


# ------------------------------------------------------------------ they hear you (asked: "shooting my pistol 64 metres from them ... they don't seem to react")
const LOUD := {"vis": 75.0, "vis100": 75.0, "revolver": 75.0, "pistol": 90.0, "mp5": 60.0}          # the rest of the guns: 120 m

## Somebody has fired. Whoever has it going past his ear wakes up, and so does whoever's near enough to hear where it came from; and then everybody round him
func heard(_who: int, arm: int, from: Vector3, way: Vector3) -> void:
	if arm < 0 or arm >= level.Arms.LIST.size() or level.view["party"]:
		return
	var w: Dictionary = level.Arms.LIST[arm]
	if not w["kind"] in ["shot", "auto", "bolt"]:
		return
	var loud := 0.0 if w["kind"] == "bolt" else float(LOUD.get(w["id"], 120.0))
	for id: int in level.fighters:
		var f: Fighter = level.fighters[id]
		if f.down or f.hunt or f.alert > 14.0 or int(f.d["side"]) != 1 or f.has_meta("calm") or f.has_meta("perch") or f.d["how"] == "":
			continue
		var to: Vector3 = f.global_position + Vector3.UP * 1.2 - from
		var on := to.dot(way)
		var past := on > 0.0 and on < float(w["reach"]) + 25.0 and (to - way * on).length() < 9.0
		if past or to.length() < loud * 0.5 or (to.length() < loud and level.sees(from, f.heart())):
			stir(f.global_position, 24.0)


## Everybody round there is up and looking for whoever it was: some behind something, some coming (fighter.gd). Those who haven't noticed anything at all (sneaking past sentries) have their own rules
func stir(at: Vector3, far: float) -> void:
	for id: int in level.fighters:
		var f: Fighter = level.fighters[id]
		if not f.down and int(f.d["side"]) == 1 and not f.hunt and not f.has_meta("calm") and f.global_position.distance_to(at) < far:
			if f.alert <= 0.0:
				f._look_t = randf_range(0.1, 0.7)              # (not all in the same moment)
				f._stand_t = 0.0
			f.alert = 24.0


# ------------------------------------------------------------------ the flags
func _flags() -> void:
	var now := {}
	for all: Dictionary in [groups, squads]:
		for k: int in all:
			var q: Dictionary = all[k]
			if q["who"].size() < (3 if int(q["flag"]) == 0 else 1) or not q["army"] in FLAGS:
				continue
			if not q["who"].has(int(q["flag"])):               # the first time, or he's fallen: another one takes it
				var got := 0
				for id: int in q["who"]:
					if level.fighters.has(id) and (got == 0 or level.fighters[id].folk.riding):
						got = id
				q["flag"] = got
			if int(q["flag"]) != 0:
				now[int(q["flag"])] = q["army"]
	if now != banners:
		_set_banners(now)
	elif _clock - _sent > 5.0:
		_tell()


func _set_banners(now: Dictionary) -> void:
	_show(now)
	_tell()


func _tell() -> void:
	_sent = _clock
	if town.together._here.is_empty():
		return
	var ids := PackedInt32Array(banners.keys())
	var what := PackedStringArray(banners.values())
	for p: int in town.together._here:
		_s_flags.rpc_id(p, ids, what)


@rpc("authority", "call_remote", "reliable")
func _s_flags(ids: PackedInt32Array, what: PackedStringArray) -> void:
	if not is_inside_tree() or ids.size() != what.size() or ids.size() > 40:
		return
	var now := {}
	for i in ids.size():
		if what[i] in FLAGS:
			now[ids[i]] = what[i]
	_show(now)


func _show(now: Dictionary) -> void:
	banners = now
	for id: int in level.fighters:
		var f: Node3D = level.fighters[id]
		if is_instance_valid(f) and not f.down and f.banner != str(now.get(id, "")):
			f.carry_flag(str(now.get(id, "")))


func _process(_dt: float) -> void:                             # (a friend may hear of the flag before he hears of the man)
	if level != null and not banners.is_empty() and Engine.get_process_frames() % 30 == 0 and not level._host():
		_show(banners)
