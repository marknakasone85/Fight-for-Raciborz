extends "res://scripts/level.gd"
## A level told as a list: PLAY holds the stages, and each stage is a list of steps the host goes through one by one. Phases 3 to 8 are made
## with it (level_1683.gd ... level_1981.gd); tests/play_story.gd plays any of them.
##
## A stage: {"name", "sub", "hour", "season", "home": where you start and get up, "arms": [what everybody has from now on], "cut": [shots], "drums",
##   "area", "cell": its own piece of the map for the paths and how big a square is, "people": [who's there from the start], "gate": the castle's gate is shut, "steps": [...]}
## Somebody: [kind, where, {"n": how many, "spread", "tag", "hold": keeps to that spot and shoots, "calm": hasn't noticed you yet, "asleep": and won't, "walk": [round it goes],
##   "stay": doesn't go looking for you}]
## A step: {"do": what ends it, "goal", "say": [[who, what], ...], "mark": where, "wave": [[{kind: how many}, where], ...], "people", "hour", "max": seconds, "pay": [gold, why],
##   "after": [[who, what]] once it's done, "shell": [every, how near, harm]: guns far off, while it lasts, "give": [arms]}
##   go    {"at", "r"}               somebody gets there                     buy    until you've bought something, or "max"
##   wait  {"secs"}                                                          fight  {"left"}: until that many are left (after "min" seconds, or "max")
##   clear {"tag"}: until everybody with that tag is down                    use    {"spots": [[where, "F   words", seconds of work], ...]}
##   hold  {"at", "r", "secs", "waves": [[when, {kind: n}, where], ...]}      escort {"tag", "to", "r", "waves"}: they walk while one of you is near
##   points {"points": [[where, name, {guards}], ...], "r", "counter": [[when, {kind: n}, where], ...], "stand": seconds}: take them all, then hold the last one
##   ("roofs" in a stage: [[at which step, round where, kind, how many, tag]]: marksmen up high; "clear" with the tag "roofs" shows where they lie)
##   ("ours" in a step: [[where, which way (radians), how far it turns either side, 1 if it can be fired], ...]: cannon that are yours from now on, battery.gd. "mass": they come sixteen at a time. "cannon": the tests' player uses them)
##   boss  {"kind", "at", "with": {kind: n}, "who", "hp"}: until he's down
## "watch" in a stage: {"sight", "after": seconds, "wave": {...}, "at", "say"}: what happens when somebody calm has seen you for that long.

const NOTICE := 75.0              # degrees either side of where they're looking

var PLAY: Array = [{}]
var PROPS: Array = []             # [first stage, last stage or 9, what...]: era.prop(), on every computer, at the start
var AREA := Rect2()               # the part of today's map it needs (the walled town knows its own)
var FEAST := {}                   # {"at": Vector2, "turn", "title", "sub", "hour"}
var ENDING := ""                  # how it went: %d of them down, %s how long
var TRUE_ := ""                   # what's true

var _i := -1                      # which step
var _st := {}                     # the step itself
var _tags := {}                   # tag -> [fighters]
var _left: Array = []             # spots still to do: [number, where, words, seconds]
var _busy := {}                   # who's working -> [spot, how long so far]
var _told_stay := {}
var _done_waves := {}
var _held_for := 0.0
var _shell_t := 0.0
var _seen_for := {}               # somebody calm -> seconds one of you has been in sight
var _full := {}                   # fighter -> health at the start
var _rounds := {}                 # fighter -> [places, which one next]
var _raised_ := false             # the alarm
var _home_at := Vector2.ZERO
var _spoke := 0.0
var _lines: Array = []
var _boss := 0
var _set_out := 0                 # how many there were to bring home
var _worst := 0.0                 # how nearly somebody has noticed you
var _late_steps: Array = []
var _second := false               # a second lot has come
var _taken := false               # every position is ours
var _home_n := 0                  # brought home


func _init() -> void:
	START_GOLD = 40
	TRAP_HINT = "Nothing to throw or put down. The shops sell some."
	HELPER = "Somebody beside you"
	CARRY_STAGES = []
	_fill()
	SPAWN_STAGE = PLAY.size() - 1
	STAGES = [""]
	SUBTITLES = [""]
	HOURS = ["day"]
	SEASONS = [str(PLAY[1].get("season", "summer"))]
	for s in range(1, PLAY.size()):
		var q: Dictionary = PLAY[s]
		STAGES.append(q["name"])
		SUBTITLES.append(q["sub"])
		HOURS.append(q.get("hour", "day"))
		SEASONS.append(q.get("season", "summer"))
		if q.has("cut"):
			CUTS[s] = q["cut"]
		if q.get("drums", false):
			DRUM_STAGES.append(s)


## The level's own story goes in here
func _fill() -> void:
	pass


static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


# ------------------------------------------------------------------ setting up
func _paths() -> void:
	for q: Array in PROPS:
		town.era.prop(q)
	if _walled():
		super._paths()
		return
	_area_of(clampi(int(Settings.arg("stage", str(Net.cfg.get("stage", 1)))), 1, SPAWN_STAGE), false)


## The town inside its walls (1683, 1794), which has its own grid of paths
func _walled() -> bool:
	return town.old_book == "1700"


## A stage far from the others has its own piece of the map ("area" in the stage)
var _area_now := Rect2()
func _area_of(s: int, join := true) -> void:
	var a: Rect2 = PLAY[s].get("area", AREA)
	if _walled() or a == _area_now:
		return
	_area_now = a
	paths.setup(town, [], a, float(PLAY[s].get("cell", 2.0)))
	paths.inside_of = func(_p: Vector3) -> bool: return false
	if "opens" in town.era:
		paths.add(town.era.opens, false)
	paths.add(town.era.blocks, true)
	if town.arboretum:
		paths.add(town.arboretum.blocks, true)
	if join:
		paths.join()


func inside(p: Vector3) -> bool:
	return Paths.inside(p) if _walled() else false


func _gated(s: int) -> bool:
	return bool(PLAY[s].get("gate", false))


func _late(_id: int, mine: Dictionary) -> void:
	for s in range(1, int(view["stage"]) + 1):
		for id: String in PLAY[s].get("arms", []):
			if not mine["arms"].has(_index(id)):
				mine["arms"].append(_index(id))
	for i in range(0, _i + 1):                    # and what was handed out in this stage before they came
		if i < (PLAY[int(view["stage"])]["steps"] as Array).size():
			_hand_out(mine, PLAY[int(view["stage"])]["steps"][i].get("give", []))


func _hand_out(mine: Dictionary, what: Array) -> void:
	for id: String in what:
		if _index(id) >= 0 and not mine["arms"].has(_index(id)):
			mine["arms"].append(_index(id))
		elif id in TRAPS:
			mine["traps"][id] = int(mine["traps"].get(id, 0)) + 3


func _stage_start(s: int) -> void:
	_area_of(s)
	_i = -1
	_st = {}
	_tags.clear()
	_left.clear()
	_busy.clear()
	_seen_for.clear()
	_full.clear()
	_rounds.clear()
	_lines.clear()
	_raised_ = false
	_worst = 0.0
	_boss = 0
	_home_n = 0
	_home_at = PLAY[s]["home"]
	var was: int = view["stage"]               # (_late looks at it; put back below, or nobody would see the stage change: no title, no cut-scene)
	view["stage"] = s
	for k in [1] + town.together._here.keys():
		var mine := _kit_of(k)
		_late(k, mine)
		_give(k, mine, _index(PLAY[s]["arms"][-1]) if PLAY[s].get("arms", []).size() > 0 else -1)
	view["stage"] = was
	if _walled() or _gated(s):
		_shut(_gated(s))
	_posts.clear()
	_show({"spots": [], "work": [], "seen": 0, "posts": [], "guns": []})


func _stage(s: int) -> void:
	for q: Array in PLAY[s].get("people", []):
		_bring(q)


func _bring(q: Array) -> void:
	var o: Dictionary = q[2] if q.size() > 2 else {}
	for i in int(o.get("n", 1)):
		var f := _spawn(q[0], q[1], float(o.get("spread", 0.6 if int(o.get("n", 1)) == 1 else 4.0)))
		f.post = f.global_position
		_full[f.id] = f.hp
		if o.has("tag"):
			if not _tags.has(o["tag"]):
				_tags[o["tag"]] = []
			_tags[o["tag"]].append(f.id)
		if o.get("hold", false):
			f.set_meta("hold", true)
			f.hunt = false
		if o.get("stay", false):
			f.hunt = false
		if o.get("calm", false):
			f.set_meta("calm", true)
			if o.get("asleep", false):
				f.set_meta("asleep", true)
			f.hunt = false
		if o.has("walk"):
			_rounds[f.id] = [o["walk"], i % (o["walk"] as Array).size()]


func _prowl_here(s: int) -> bool:         # no patrols where you mustn't be seen, or where they'd go for the people you're leading
	var st: Dictionary = PLAY[s]
	return not st.has("watch") and not (st["steps"] as Array).any(func(q: Dictionary) -> bool: return q["do"] in ["escort", "hold"])


func _ease() -> float:
	return float({"escort": 0.64, "hold": 0.85, "boss": 0.8}.get(_st.get("do", ""), 1.0)) * float(PLAY[int(view["stage"])].get("ease", 1.0)) * (0.68 if NAME in squads.OFF else 1.0)          # (nobody fights beside you there)


## You've got cannon: they come in a column, not in dribs and drabs
func _at_once() -> int:
	return maxi(super(), 16) if _st.get("mass", false) else super()


func _home() -> Vector3:
	return paths.place(paths.nearest(Vector3(_home_at.x, 0, _home_at.y)))


# ------------------------------------------------------------------ F
## What the story needs done here comes before a shop that stands in the same place
func offer() -> Array:
	if not down and not view["party"] and town.walker.ride == "":
		var o := _offer(Vector2(town.walker.global_position.x, town.walker.global_position.z))
		if not o.is_empty():
			return o
	return super()


func _offer(p: Vector2) -> Array:
	if view["party"]:
		return []
	for q: Array in view.get("spots", []):
		if p.distance_to(Vector2(q[1], q[2])) < 3.4:
			return ["spot:%d" % int(q[0]), q[3]]
	return []


func _use(who: int, what: String) -> void:
	if not what.begins_with("spot:") or _busy.has(who):
		return
	var n := int(what.substr(5))
	for q: Array in _left:
		if q[0] == n and _near(who, q[1], 5.0):
			if float(q[3]) <= 0.0:
				_spot_done(q)
			else:
				_busy[who] = [n, 0.0]
				at_work(who, q[2], q[3], q[1])
				if not _told_stay.has(who):                        # (once: many held F down all the while)
					_told_stay[who] = true
					_tell(who, "", "You don't have to hold F: just stay close.")
			return


func _spot_done(q: Array) -> void:
	_left.erase(q)
	_hear("thunk", Vector3(q[1].x, town.floor_at(q[1].x, q[1].y) + 1.0, q[1].y))
	_show_spots()


func _show_spots() -> void:
	_show({"spots": _left.map(func(q: Array) -> Array: return [q[0], q[1].x, q[1].y, q[2]])})


# ------------------------------------------------------------------ the host: the story
func _speak(lines: Array) -> void:
	for l: Array in lines:
		_lines.append(l)


func _story(dt: float) -> void:
	_spoke -= dt
	if _lines.size() > 0 and _spoke <= 0.0:
		var l: Array = _lines.pop_front()
		_everyone(l[0], l[1])
		_spoke = maxf(clampf(1.5 + float(str(l[1]).length()) * 0.035, 2.5, 7.0), Sfx.voices.secs(l[1]) + 0.4)
	if view["party"]:
		if int(_t / 3.4) != int((_t - 0.017) / 3.4) and _t < 60.0 and FEAST.get("bells", true):
			_hear("bell", Vector3(40, 30, -10))
		return
	if _i < 0:
		_next_step()
		return
	_watch(dt)
	_walk_rounds()
	_work(dt)
	_shells(dt)
	for q: Array in _st.get("waves", []):
		if not _done_waves.has(q) and _t >= float(q[0]):
			_done_waves[q] = true
			_hear(str(_st.get("horn", "horn")), Vector3(q[2].x, 20, q[2].y))
			_wave(q[1], q[2], 7.0)
	var ended := _is_done(dt)
	if not ended and _t > float(_st.get("max", 600.0)):
		_late_steps.append("%d %s" % [_i, _st["do"]])          # (the tests want to know: nothing should need this but a fight)
		ended = true
	if ended:
		if _st["do"] in ["fight", "hold", "clear"] and _i > 0 and not standing().is_empty():          # something to eat before the next one
			_leave_food(place_of(standing()[0]) + Vector3(2.0, 0, 1.0))
		if _st.has("pay"):
			_purse(int(_st["pay"][0]), str(_st["pay"][1]))
		_speak(_st.get("after", []))
		_next_step()


func _next_step() -> void:
	var steps: Array = PLAY[int(view["stage"])]["steps"]
	_i += 1
	_step = _i                                 # (the tests read it)
	if _i >= steps.size():
		_i = 0
		_st = {"do": "wait", "secs": 9999.0}
		if int(view["stage"]) < PLAY.size() - 1:
			_begin(int(view["stage"]) + 1)
		else:
			_party()
		return
	_st = steps[_i]
	_t = 0.0
	if not (view.get("nests", []) as Array).is_empty():
		_off_the_roofs()
	_second = false
	_taken = false
	if _st["do"] == "hold":                    # longer (asked), with one more lot at the end, from where the last ones came
		_st = _st.duplicate()
		var w: Array = _st.get("waves", [])
		if w.size() > 0:
			_st["waves"] = w + [[float(_st["secs"]) * 0.9, w[0][1], w[-1][2]]]
		_st["secs"] = float(_st["secs"]) * 1.3
	_done_waves.clear()
	_held_for = 0.0
	_left.clear()
	_busy.clear()
	if not (view.get("work", []) as Array).is_empty():
		_show({"work": []})
	if _st.has("home"):
		_home_at = _st["home"]
	_speak(_st.get("say", []))
	for q: Array in _st.get("people", []):
		_bring(q)
	for q: Array in _st.get("wave", []):
		_hear(str(_st.get("horn", "horn")), Vector3(q[1].x, 20, q[1].y))
		_wave(q[0], q[1], 7.0)
	for q: Array in PLAY[int(view["stage"])].get("roofs", []):          # marksmen: [at which step, round where, kind, how many, tag]
		if int(q[0]) == _i:
			var who := _perch(q[2], q[1], int(q[3]))
			if q.size() > 4:
				_tags[q[4]] = who
	if _st.has("ours"):
		_show({"guns": _st["ours"].map(func(q: Array) -> Array: return [q[0].x, q[0].y] + q.slice(1))})
	if _st.get("call", "") != "":
		call(_st["call"])
	if _st.has("give"):
		for k in [1] + town.together._here.keys():
			var mine := _kit_of(k)
			_hand_out(mine, _st["give"])
			_give(k, mine, _index(_st["give"][0]))
	var to := {"goal": _st.get("goal", view["goal"]), "note": "", "mark": null, "roofs": _st.get("tag", "") == "roofs"}
	var at: Variant = _st.get("mark", _st.get("at", _st.get("to", null)))
	if at != null and _st["do"] != "boss":
		to["mark"] = [at.x, at.y]
	if _st.has("hour"):
		to["hour"] = _st["hour"]
	if _st["do"] == "use":
		var n := 0
		for q: Array in _st["spots"]:
			_left.append([n, q[0], q[1], float(q[2]) if q.size() > 2 else 0.0])
			n += 1
	if _st["do"] == "escort":                  # (they may have been brought somewhere before)
		_set_out = _up(_st["tag"]).size()
		for id: int in _up(_st["tag"]):
			fighters[id].remove_meta("home")
	if _st["do"] == "points":
		_posts_begin(_st["points"])
		to.erase("mark")
	if _st["do"] == "boss":
		var b := _spawn(_st["kind"], _st["at"], 1.0)
		_boss = b.id
		if _st.has("hp"):
			b.hp = float(_st["hp"])
		_wave(_st.get("with", {}), _st["at"], 9.0)
	if _st["do"] == "buy":
		for k: String in SHOPS:
			if int(view["stage"]) >= SHOPS[k]["from"] and int(view["stage"]) <= SHOPS[k]["to"] and not k.begins_with("in_"):
				to["mark"] = [SHOPS[k]["at"].x, SHOPS[k]["at"].y]
				break
	_show(to)
	_show_spots()


func _is_done(dt: float) -> bool:
	match _st["do"]:
		"wait":
			return _t > float(_st["secs"])
		"go":
			for k in standing():
				if _near(k, _st["at"], float(_st.get("r", 8.0))):
					return true
		"buy":
			for k: String in _kits:
				if _t > 8.0 and (_kits[k]["mail"] or _kits[k]["hat"] or _kits[k]["arms"].size() - int(_kits[k].get("kept", 0)) > (START_KIT["arms"] as Array).size() + (PLAY[int(view["stage"])].get("arms", []) as Array).size()):
					return true
			return _t > float(_st.get("max", 45.0))
		"fight":
			_note("%d of them left" % _foes())
			var over_: bool = _t > float(_st.get("min", 6.0)) and _foes() <= int(_st.get("left", 0))
			if over_ and not _second and _st.has("wave"):          # and then the rest of them, some another way (asked: longer)
				_second = true
				_t = 0.0
				var q: Array = _st["wave"][-1]
				var side := _other_side(q[1])
				var half := {}
				for k: String in q[0]:
					half[k] = maxi(1, int(q[0][k]) * 2 / 3)
				_hear(str(_st.get("horn", "horn")), Vector3(q[1].x, 20, q[1].y))
				_wave(half, side if side != Vector2.INF else q[1], 7.0)
				_everyone(HELPER, "Here come the rest of them!")
				return false
			return over_
		"points":
			if not _taken:
				if not _posts_done(dt, float(_st.get("r", 12.0))):
					return false
				_taken = true
				_t = 0.0
				if _st.has("counter"):
					_show({"goal": "They want it back. Hold it!", "mark": [_st["points"][-1][0].x, _st["points"][-1][0].y]})
			if not _st.has("counter"):
				return true
			for q: Array in _st["counter"]:
				if not _done_waves.has(q) and _t >= float(q[0]):
					_done_waves[q] = true
					_hear(str(_st.get("horn", "horn")), Vector3(q[2].x, 20, q[2].y))
					_wave(q[1], q[2], 7.0)
			var there := standing().any(func(k: int) -> bool: return _near(k, _st["points"][-1][0], 30.0 + _reach_from(k)))
			_held_for += dt if there else 0.0
			_note("Hold on: %d" % maxi(0, int(float(_st.get("stand", 35.0)) - _held_for)) if there else "Get back there!")
			return _held_for > float(_st.get("stand", 35.0))
		"clear":
			var n := _up(_st["tag"]).size()
			_note("%d of them left" % n)
			return n == 0 and _t > 1.0
		"use":
			_nearest_spot()
			if _left.size() > 0 and _busy.is_empty() and (_st["spots"] as Array).size() > 1:
				_note("%d to go" % _left.size())
			return _left.is_empty()
		"hold":
			var here := false
			for k in standing():
				here = here or _near(k, _st["at"], float(_st.get("r", 25.0)) + _reach_from(k))
			if here:
				_held_for += dt
			_note("Hold on: %d" % maxi(0, int(float(_st["secs"]) - _held_for)) if here else "Get back there!")
			return _held_for > float(_st["secs"])
		"escort":
			return _escort()
		"boss":
			_note("%d of them left" % _foes())
			return _t > 2.0 and (not fighters.has(_boss) or fighters[_boss].down)
	return false


## From up a tower you hold what you can see (high ground, asked)
func _reach_from(k: int) -> float:
	return 75.0 if town.high and town.high.up(place_of(k)) else 0.0


func _up(tag: String) -> Array:
	return _tags.get(tag, []).filter(func(id: int) -> bool: return fighters.has(id) and not fighters[id].down)


## The people you're bringing home: they walk while one of you is near, and wait when nobody is. Whoever falls a little behind comes after the
## others; whoever has lost sight of you altogether waits, and the marker shows where
func _escort() -> bool:
	var to: Vector2 = _st["to"]
	var out := 0
	var home := 0
	var last := Vector3.INF
	var last_far := 1e9
	var lost := Vector3.INF
	var lost_far := 1e9
	var behind := 0
	var led := false
	var off := {}
	for id: int in _up(_st["tag"]):
		off[id] = 1e9
		for k in standing():
			off[id] = minf(off[id], place_of(k).distance_to(fighters[id].global_position))
		led = led or off[id] < 26.0 or fighters[id].has_meta("home")
	for id: int in off:
		var f: Fighter = fighters[id]
		if Vector2(f.global_position.x, f.global_position.z).distance_to(to) < float(_st.get("r", 9.0)) or f.has_meta("home"):
			f.set_meta("home", true)
			home += 1
			continue
		out += 1
		if off[id] < last_far:
			last_far = off[id]
			last = f.global_position
		var near: bool = off[id] < 26.0 or (led and off[id] < 90.0)
		if not near:
			behind += 1
			if off[id] < lost_far:
				lost_far = off[id]
				lost = f.global_position
		f.post = paths.place(paths.nearest(Vector3(to.x + float(id % 5) - 2.0, 0, to.y + float(id % 3) - 1.0))) if near else f.global_position
	_home_n = home
	_note("%d safe   ·   %d on the road" % [home, out] if behind == 0 or not standing().size() else "%d safe   ·   %d on the road   ·   %d left behind" % [home, out - behind, behind])
	if last != Vector3.INF and Engine.get_physics_frames() % 30 == 0:
		for id: int in fighters:                                # our soldiers go along with them
			var g: Fighter = fighters[id]
			if g.d["side"] == 0 and g.d["how"] != "" and g.global_position.distance_to(last) < 90.0:
				g.post = paths.place(paths.nearest(last + Vector3(float(absi(id) % 5) * 1.6 - 3.2, 0, float(absi(id) % 3) * 1.8 - 1.8)))
		_home_at = Vector2(last.x, last.z)                       # (whoever goes down gets up by the last of them)
		view["mark"] = [lost.x, lost.z] if lost != Vector3.INF else [to.x, to.y]
		_show({"mark": view["mark"]})
	if (out + home) * 2 < _set_out and _t > 1.0:                  # more than half of them lost: that isn't bringing anybody home
		_everyone("", "Too many of them are dead. Again, and stay closer to them.")
		_begin(int(view["stage"]))
		return false
	return out == 0 and _t > 3.0


func _nearest_spot() -> void:
	if Engine.get_physics_frames() % 30 != 0 or _left.is_empty():
		return
	var best: Array = []
	var far := 1e9
	for q: Array in _left:
		for k in standing():
			var p := place_of(k)
			var d := Vector2(p.x, p.z).distance_to(q[1])
			if d < far:
				far = d
				best = q
	if best.size() > 0 and view["mark"] != [best[1].x, best[1].y]:
		_show({"mark": [best[1].x, best[1].y]})


## Work that takes a while: stay by it
func _work(dt: float) -> void:
	for who: int in _busy.keys():
		var n: int = _busy[who][0]
		var q: Array = []
		for l: Array in _left:
			if l[0] == n:
				q = l
		if q.is_empty() or _downs.has(who) or not _near(who, q[1], 5.0):
			_busy.erase(who)
			at_work(who)
			continue
		_busy[who][1] += dt
		_note("Working: %d%%" % int(100.0 * _busy[who][1] / float(q[3])))
		if _busy[who][1] >= float(q[3]):
			_busy.erase(who)
			at_work(who)
			_spot_done(q)


func _shells(dt: float) -> void:
	if not _st.has("shell"):
		return
	_shell_t -= dt
	if _shell_t > 0.0:
		return
	_shell_t = float(_st["shell"][0]) * randf_range(0.7, 1.3)
	var who := standing()
	if who.is_empty():
		return
	var p := place_of(who[randi() % who.size()])
	var a := randf() * TAU
	var d := randf_range(6.0, float(_st["shell"][1]))          # (never right on top of anybody)
	var at := Vector3(p.x + cos(a) * d, 0, p.z + sin(a) * d)
	at.y = town.floor_at(at.x, at.z)
	_hear("whistle", at + Vector3.UP * 6.0)
	get_tree().create_timer(1.4, false, true).timeout.connect(func() -> void: boom(at, float(_st.get("shell", [0, 0, 40.0])[2]), 6.0))


func _walk_rounds() -> void:
	for id: int in _rounds.keys():
		if not fighters.has(id) or not fighters[id].has_meta("calm"):
			_rounds.erase(id)
			continue
		var f: Fighter = fighters[id]
		var r: Array = _rounds[id]
		var to: Vector2 = r[0][r[1]]
		if Vector2(f.global_position.x, f.global_position.z).distance_to(to) < 3.0:
			r[1] = (int(r[1]) + 1) % (r[0] as Array).size()
			to = r[0][r[1]]
		f.post = paths.place(paths.nearest(Vector3(to.x, 0, to.y)))


## Those who haven't noticed you yet: somebody in front of them, near and in plain sight for long enough, and the alarm goes up. Hurting one does it at once
func _watch(dt: float) -> void:
	var w: Dictionary = PLAY[int(view["stage"])].get("watch", {})
	if w.is_empty() or _raised_:
		return
	var worst := 0.0
	for id: int in _full.keys():
		if not fighters.has(id):
			if _seen_for.has(id):                   # one of them is gone: quietly, if nobody of theirs was near enough to see
				_seen_for.erase(id)
			continue
		var f: Fighter = fighters[id]
		if not f.has_meta("calm") or f.down or f.has_meta("asleep"):          # (asleep on his feet: he hears an alarm, he sees nothing)
			continue
		if f.hp < float(_full[id]) - 0.5:
			_alarm(w)
			return
		var seen_ := false
		var fwd := -Basis(Vector3.UP, f.yaw).z
		for k in standing():
			var p := place_of(k)
			var to := p - f.global_position
			to.y = 0.0
			if to.length() < 3.0 or (to.length() < float(w.get("sight", 40.0)) and rad_to_deg(fwd.angle_to(to)) < NOTICE and sees(f.heart(), p + Vector3.UP * 1.4)):
				seen_ = true
		var s: float = _seen_for.get(id, 0.0)
		s = s + dt if seen_ else maxf(0.0, s - dt * 0.6)
		_seen_for[id] = s
		worst = maxf(worst, s)
	var after: float = float(w.get("after", 3.0)) * (1.0 + 0.5 * mini(_beaten, 4))          # (lost it before: they take longer to notice)
	_worst = worst
	if worst >= after:
		_worst = 0.0
		_alarm(w)
	elif worst > 0.3 and Engine.get_physics_frames() % 12 == 0:
		_note("They've nearly noticed you: %d%%" % int(100.0 * worst / after))


## While somebody's about to notice you, that's the only thing worth reading
func _note(s: String) -> void:
	if _worst <= 0.3 or s.begins_with("They've nearly"):
		super(s)


func _alarm(w: Dictionary) -> void:
	_raised_ = true
	_worst = 0.0
	for id: int in _full:
		if fighters.has(id) and fighters[id].has_meta("calm"):
			fighters[id].remove_meta("calm")
			fighters[id].hunt = true
	_hear(str(w.get("horn", "horn")), place_of(standing()[0]) + Vector3(20, 8, 0) if standing().size() > 0 else Vector3.ZERO)
	if w.has("wave"):
		_wave(w["wave"], w["at"], 6.0)
	_speak(w.get("say", []))


## Nobody calm goes for anybody
func choose(f: Fighter) -> int:
	if f.has_meta("calm"):
		return 0
	var k := super(f)
	return 0 if k < 0 and fighters.has(k) and fighters[k].has_meta("calm") else k          # (nor does anybody of ours go for them, and wake the rest)


func _party() -> void:
	_clear(false)
	_t = 0.0
	if _gated(int(view["stage"])):
		_shut(false)
	_downs.clear()
	_all_off()
	_show({"party": true, "goal": "", "mark": null, "note": "", "gate": -1.0, "spots": [], "hour": FEAST.get("hour", view["hour"]), "downs": [],
		"end": {"saved": _home_n, "killed": _killed, "secs": int(_all), "bank": town.gold}})
	var at: Vector2 = FEAST["at"]
	for q: Array in FEAST.get("who", [["man" if town.year < 1950 else "today", 5], ["woman" if town.year < 1950 else "today_w", 5]]):
		for i in int(q[1]):
			_spawn(q[0], at, 9.0)
	for k in [1] + town.together._here.keys():
		_home_at = at + Vector2(0, 6)
		_raise(k, 100.0)
	var i := 0
	for id: int in fighters:                                # everybody to the table
		var f: Fighter = fighters[id]
		if f.d["side"] == 0 and not f.kind in Fighter.MACHINES:
			var a := TAU * i / 16.0
			f.post = paths.place(paths.nearest(Vector3(at.x + cos(a) * (7.5 + i % 3), 0, at.y + sin(a) * (5.5 + i % 3))))
			i += 1


func _feast() -> void:
	Sfx.loop("drums", false)
	Sfx.loop("feast", true)
	if NAME != "1943":
		Sfx.loop("crowd", true)
		Sfx.near("cheer")
	else:
		Sfx.near("peal", -9.0)
	town.era.feast_at(FEAST["at"], float(FEAST.get("turn", 0.0)))
	screen.title(FEAST["title"], FEAST["sub"])
	Profile.won(NAME)
	if next_level() != "":
		Profile.reached(next_level(), 1)
	hp = 100.0
	hunger = 100.0
	town.walker.arms.visible = false


func _crowd_at() -> Vector2:
	if NAME in ["1943", "haiti"]:            # (bread that people died for, and the Haitians' own pumpkin soup: not a place for jokes)
		return Vector2.INF
	return FEAST["at"]


func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4 and not f.kind in Fighter.MACHINES:
			f.folk.hold("")
			_enjoy(f.folk, id)
	if randf() < 0.35:
		sound("cheer", Vector3(FEAST["at"].x, town.height(FEAST["at"].x, FEAST["at"].y) + 1.0, FEAST["at"].y))


func _view_changed(was: Dictionary) -> void:
	if not _host() and int(view.get("stage", 0)) != int(was.get("stage", 0)) and int(view["stage"]) > 0:
		_area_of(int(view["stage"]))
	if view.get("season", "") != was.get("season", "") and town.era.has_method("snowing"):
		town.era.snowing(view.get("season", "") == "winter")


func end_words(e: Dictionary) -> String:
	var W := preload("res://scripts/data/words.gd")
	return (W.of(ENDING % [e["killed"], "1 minute" if int(e["secs"]) < 90 else "%d minutes" % roundi(float(e["secs"]) / 60.0)]) + "\n\n" + W.of("WHAT'S TRUE") + "\n" + W.of(TRUE_) + "\n\n"
		+ W.of("Esc to leave." if next_level() == "" else (("F: on to the next phase. Esc to leave." if not NAME in MONSTERS else "F: on to the next quest. Esc to leave.") if _host() else ("Your host can take everybody on to the next phase. Esc to leave." if not NAME in MONSTERS else "Your host can take everybody on to the next quest. Esc to leave."))))
