extends Node3D
## Three things that go with every level (asked): the weapon you take with you into the next age, side jobs from the notice board, and the thing hidden in every age (data/relics.gd).
## /root/Town/Level/Extras on every computer. The host decides about jobs and finds; what you keep is in your own profile: "kept" {level: {id, up}}, "with" (the level whose weapon you've chosen, in your house), "relics".
const Relics := preload("res://scripts/data/relics.gd")
const Arms := preload("res://scripts/arms.gd")
const Folk := preload("res://scripts/folk.gd")
const Words := preload("res://scripts/data/words.gd")
const BLUE := Color(0.35, 0.86, 1.0)                    # a side job, on the screen and on the map
const NOT_KEPT := ["fists"]
const NOWHERE := ["1981", "1983", "teams", "ages"]      # nobody brings a weapon here

var level: Node
var town: Node3D
var _asked := false                   # a friend: I've told the host what I bring
var _brought := {}                    # the host: player's own id -> true
var _hand := ""


static func _saves() -> bool:
	return not Settings.has_arg("test") or Settings.has_arg("profile")


# ------------------------------------------------------------------ the weapon that goes with you
static func index(id: String) -> int:
	for i in Arms.LIST.size():
		if Arms.LIST[i]["id"] == id:
			return i
	return -1


## Has this weapon been thought of by then? (No rifle in 1241: it waits at home until its time.)
static func fits(id: String, year: int, lv: String) -> bool:
	var i := index(id)
	return i >= 0 and not id in NOT_KEPT and not lv in NOWHERE and int(Arms.LIST[i]["year"]) <= (year if year > 0 else 2026)


## [weapon, how often it's been improved, the level it's from] to bring into this one, or []: the one you've chosen, or else the last one that's old enough
static func bring(year: int, lv: String, story: Array) -> Array:
	var kept: Dictionary = Profile.data["kept"]
	var order: Array = [str(Profile.data["with"])]
	var here := story.find(lv)
	for i in story.size():                                # (what you won just before this one first)
		order.append(story[posmod((here if here >= 0 else story.size()) - 1 - i, story.size())])
	for k: String in kept:
		order.append(k)
	for k: String in order:
		var q: Variant = kept.get(k)
		if typeof(q) == TYPE_DICTIONARY and fits(str(q.get("id", "")), year, lv):
			return [str(q["id"]), clampi(int(q.get("up", 0)), 0, 3), k]
	return []


## The host: into somebody's hands, once in a level
func _take(who: int, id: String, up: int) -> bool:
	var pid := Net.player_pid(who) if Net.is_online() else Profile.player_id()
	if _brought.has(pid) or not fits(id, town.year, level.NAME):
		return false
	_brought[pid] = true
	var mine: Dictionary = level._kit_of(who)
	var i := index(id)
	if not (mine["arms"] as Array).has(i):
		mine["arms"].append(i)
		mine["kept"] = 1
	if up > 0:
		if not mine.has("up"):
			mine["up"] = {}
		mine["up"][i] = maxi(int(mine["up"].get(i, 0)), clampi(up, 0, 3))
	if i == 1:
		level._bolts_for(who, 8)
	level._give(who, mine, i)
	return true


func _bring_mine() -> void:
	var q := bring(town.year, level.NAME, level.STORY)
	if q.is_empty() or Settings.has_arg("stage") and Settings.has_arg("test") and not Settings.has_arg("bring"):
		return
	if level._host():
		if not _take(1, q[0], q[1]):
			return
	else:
		_c_bring.rpc_id(1, q[0], q[1])
	level.purse.brought = index(q[0])
	level.screen.say("", "From your house: %s." % str(Arms.LIST[index(q[0])]["name"]))


@rpc("any_peer", "call_remote", "reliable")
func _c_bring(id: String, up: int) -> void:
	if not is_inside_tree():
		return
	var who := multiplayer.get_remote_sender_id()
	if level._ok(who) and id.length() < 24 and town.together.often(who, "bring", 3.0, 0.5):
		_take(who, id, up)


## At the feast: whatever's in your hand is what you take. [its name, how good it is] for the screen, or []
func keeping() -> Array:
	if not level.view["party"] or level.NAME in ["teams", "ages"]:             # (your hands are free for bread, but it's still the one you had last)
		return []
	var i: int = town.walker.arms.now
	if i < 0 or i >= Arms.LIST.size() or str(Arms.LIST[i]["id"]) in NOT_KEPT or not (level.kit["arms"] as Array).any(func(a: Variant) -> bool: return int(a) == i):
		return []
	return [str(Arms.LIST[i]["name"]), level.made(i, level.kit), str(Arms.LIST[i]["id"])]


func _keep() -> void:
	var q := keeping()
	if q.is_empty() or _hand == q[2] + str(q[1]):
		return
	_hand = q[2] + str(q[1])
	Profile.data["kept"][level.NAME] = {"id": q[2], "up": q[1]}
	Profile.data["with"] = level.NAME
	if _saves():
		Profile.save()


# ------------------------------------------------------------------ side jobs. view["job"]: {} or {kind, step 1 (go there) or 2 (bring it back), at, to, who}
const JOBS := {
	"letter": {"ask": "Side job: a letter for somebody up the road. Nobody here can leave. The blue diamond shows where.", "do": "F   Hand over the letter", "go": "The letter", "done": "They read the letter twice, and then once more out loud"},
	"goat": {"ask": "Side job: the innkeeper's goat has got out again. The blue diamond shows where she was last seen. Bring her back.", "do": "F   Take the goat by her rope", "go": "The goat", "back": "Bring the goat home", "done": "The goat's home. She doesn't look sorry"},
	"flour": {"ask": "Side job: somebody's made off with the winter's flour. The blue diamond shows where they were seen. Bring back what you can.", "do": "F   Pick up the sack of flour", "go": "The flour", "back": "Take the flour back", "done": "There'll be pierogi after all"},
}
const PAY := 30
var _job := {}
var _look_t := 0.0
var _done := false                    # the host: there's been one in this stage
var _thing: Node3D                    # the goat, the sack, or whoever waits for the letter
var _drawn := ""


func new_stage() -> void:             # (level.gd _begin, on the host)
	_done = false


func ask_job() -> void:
	if level._host():
		_new_job(1)
	else:
		_c_job.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func _c_job() -> void:
	if not is_inside_tree():
		return
	var who := multiplayer.get_remote_sender_id()
	if level._ok(who) and town.together.often(who, "job", 3.0, 0.5):
		_new_job(who)


func _new_job(who: int, kind := "") -> void:
	var p: Vector3 = level.place_of(who)
	if _done or not (level.view.get("job", {}) as Dictionary).is_empty() or level.view["party"] or p == Vector3.INF:
		return
	var at := somewhere(p, 45.0, 120.0)
	if at == Vector3.INF:
		return
	_done = true
	if kind == "":
		kind = str(JOBS.keys().pick_random())
	level._everyone("The notice board", JOBS[kind]["ask"])
	level._show({"job": {"kind": kind, "step": 1, "at": [snappedf(at.x, 0.01), snappedf(at.z, 0.01)], "to": [snappedf(p.x, 0.01), snappedf(p.z, 0.01)], "who": 0}})
	if kind == "flour" and level.LOYAL and level._prowl_here(int(level.view["stage"])):
		var f: Dictionary = preload("res://scripts/data/recon.gd").foes(level, int(level.view["stage"])) if not level.NAME in preload("res://scripts/data/recon.gd").NONE else {}
		var l: Array = f.keys().filter(func(k: String) -> bool: return level.Fighter.KINDS.has(k) and not k in level.Fighter.MACHINES and not k in level.Fighter.WILD and float(level.Fighter.KINDS[k]["hp"]) < 140.0)
		for i in 2 if not l.is_empty() else 0:
			var g: Node3D = level._spawn(l[0], Vector2(at.x, at.z), 3.0)
			g.hunt = false
			g.post = g.global_position


## An open place you can walk to, this far from there: not in the river, not on top of anything
func somewhere(from: Vector3, near: float, far: float) -> Vector3:
	var paths: Object = level.paths
	for i in 400:
		var a := randf() * TAU
		var r := randf_range(near, far if i < 250 else far * 1.6)
		var c: Vector2i = paths.cell(from + Vector3(cos(a), 0, sin(a)) * r)
		if c.x < 3 or c.y < 3 or c.x > paths.W - 4 or c.y > paths.H - 4 or paths.grid.is_point_solid(c):
			continue
		var at: Vector3 = paths.place(c)
		if at.y < town.river + 0.6 or not paths.joined(at, from) or not town.walker.fits(at) or not town.walker.fits(at + Vector3(0.9, 0, 0)):
			continue
		var way: PackedVector3Array = paths.find(from, at)
		if way.size() < 2:
			continue
		var long := 0.0
		for j in range(1, way.size()):
			long += way[j].distance_to(way[j - 1])
		if long < far * 2.4:
			return at
	return Vector3.INF


func offer(p: Vector2) -> Array:
	if int(_job.get("step", 0)) == 1 and p.distance_to(_v(_job["at"])) < 2.4:
		return ["job", JOBS[_job["kind"]]["do"]]
	return []


## The host: F, by somebody who's there
func use(who: int) -> void:
	if int(_job.get("step", 0)) != 1 or not level._near(who, _v(_job["at"]), 4.5):
		return
	if _job["kind"] == "letter":
		_paid()
		return
	var j := _job.duplicate()
	j["step"] = 2
	j["who"] = who
	level._show({"job": j})
	level._everyone("", JOBS[j["kind"]]["back"] + ".")


func _paid() -> void:
	var k: String = _job["kind"]
	level._show({"job": {}})
	level._purse(roundi(PAY * maxf(0.8, float(level._hard()["pay"]))), JOBS[k]["done"])


static func _v(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


## What came with the view, if it makes sense
func seen() -> void:
	var j: Variant = level.view.get("job", {})
	_job = {}
	if typeof(j) == TYPE_DICTIONARY and JOBS.has(str(j.get("kind", ""))) and typeof(j.get("at")) == TYPE_ARRAY and typeof(j.get("to")) == TYPE_ARRAY and j["at"].size() == 2 and j["to"].size() == 2 and _v(j["at"]).is_finite() and _v(j["to"]).is_finite():
		_job = j
	var now := "" if _job.is_empty() else "%s %s" % [_job["kind"], _job["at"]]
	if now == _drawn:
		return
	_drawn = now
	if _thing:
		_thing.queue_free()
		_thing = null
	if now == "":
		return
	var at := _v(_job["at"])
	match _job["kind"]:
		"letter":
			_thing = Folk.new()
			_thing.setup("today_w" if town.year in [0, 1981, 1983, 2003, 2026, 2027, 2032] else ("hwoman" if level.NAME == "haiti" else "woman"), 17)
			_thing.hold("")
			_thing.state = "talk"
		"goat":
			_thing = Folk.beast("goat")
		"flour":
			_thing = preload("res://scripts/relics.gd").new()
			_thing.kind = "flour"
	add_child(_thing)
	_thing.position = Vector3(at.x, town.floor_at(at.x, at.y), at.y)
	var to := _v(_job["to"])
	_thing.rotation.y = atan2(at.x - to.x, at.y - to.y)                  # (looking out for whoever's coming)
	if _job["kind"] == "flour":
		_thing.scale = Vector3.ONE * 1.5


## Where the blue diamond stands: [place, words, colour, does it point from the edge], for level_hud.gd and minimap.gd
func targets() -> Array:
	if _job.is_empty() or level.view["party"]:
		return []
	var back := int(_job["step"]) == 2
	var at := _v(_job["to"] if back else _job["at"])
	return [[Vector3(at.x, town.floor_at(at.x, at.y), at.y), Words.of(JOBS[_job["kind"]]["back" if back else "go"]), BLUE, true]]


# ------------------------------------------------------------------ the thing hidden in every age
var _gone := false                    # the host: it's been found, in this game

## Where it lies in this stage: well off the way (the host, from level.gd _hide_things())
func hide_relic() -> Array:
	if _gone or not Relics.OF.has(level.NAME):
		return []
	var at := Vector3.INF
	for i in 6:                                                  # (not under a loaf somebody dropped)
		at = somewhere(level._home(), 38.0, 85.0)
		if at == Vector3.INF or not (level.view.get("found", []) as Array).any(func(q: Array) -> bool: return Vector2(q[2], q[3]).distance_to(Vector2(at.x, at.z)) < 5.0):
			break
	return [] if at == Vector3.INF else [at.x, at.z]


func found_relic() -> void:           # the host: everybody who's here gets it
	_gone = true
	_show_relic(level.NAME)
	for p: int in town.together._here:
		_s_relic.rpc_id(p)


@rpc("authority", "call_remote", "reliable")
func _s_relic() -> void:
	if is_inside_tree() and Relics.OF.has(level.NAME):
		_show_relic(level.NAME)


func _show_relic(k: String) -> void:
	var new: bool = not Relics.found().has(k)
	Profile.data["relics"][k] = true
	if new and _saves():
		Profile.save()
	card(self, k, true)
	Sfx.near("bell", -6.0)


## The card with what it is and what's true about it, for as long as it takes to say (your house shows it too: rooms.gd). It goes by itself
static func card(by: Node, k: String, new: bool) -> void:
	for old in by.get_tree().get_nodes_in_group("card"):
		old.queue_free()
	var Pages := preload("res://scripts/pages.gd")
	var c := CanvasLayer.new()
	c.layer = 4
	c.add_to_group("card")
	by.add_child(c)
	var p := Pages.panel()
	p.get_child(0).custom_minimum_size = Vector2(700, 0)
	c.add_child(p)
	var v := Pages._column(6)
	p.get_child(0).add_child(v)
	if new:
		v.add_child(Pages.text(Words.of("FOUND") + "   ·   " + Words.of("%d of %d" % [Relics.count(), Relics.OF.size()]), 16, Pages.GOLD, 700))
	v.add_child(Pages.text(Words.of(Relics.OF[k][0]) + ", " + Words.of(Relics.OF[k][1]), 27, Color.WHITE, 700))
	v.add_child(Pages.text(Relics.OF[k][2], 19, Color(1, 1, 1, 0.92), 700))
	if new:
		v.add_child(Pages.text("It's in your house on the Rynek now.", 15, Color(1, 1, 1, 0.6), 700))
	p.position = Vector2(by.get_viewport().get_visible_rect().size.x * 0.5 - 378.0, 150.0)
	var secs := maxf(14.0, Sfx.voices.say(Relics.OF[k][2]) + 3.0 if Sfx.voices else 0.0)
	var t := c.create_tween()
	t.tween_interval(secs)
	t.tween_property(p, "modulate:a", 0.0, 1.0)
	t.tween_callback(c.queue_free)


## Where somebody is, on this computer (level.place_of is the host's)
func _where(who: int) -> Vector3:
	if who == (multiplayer.get_unique_id() if Net.is_online() else 1):
		return town.walker.global_position
	return town.together.people[who].global_position if town.together.people.has(who) else Vector3.INF


## At the feast, under everything: what goes with you, and how much you've found
var _line := Label.new()
func _ready() -> void:
	var c := CanvasLayer.new()
	c.layer = 3
	add_child(c)
	_line.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_line.offset_top = -206.0
	_line.offset_bottom = -110.0
	_line.offset_left = 330.0
	_line.offset_right = -640.0
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.add_theme_font_size_override("font_size", 24)
	_line.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	_line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_line.add_theme_constant_override("outline_size", 6)
	_line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_line.visible = false
	c.add_child(_line)


func _say_line() -> void:
	var q := keeping()
	_line.visible = not q.is_empty() and not level.cut.playing and level.screen.visible
	if not _line.visible:
		return
	var next: String = level.next_level()
	var wait: bool = town.LEVELS.has(next) and not fits(q[2], int(town.LEVELS[next][0]), next)
	_line.text = "%s %s%s\n%s" % [Words.of("You take this home with you:"), Words.of(q[0]), " " + "★".repeat(q[1]) if q[1] > 0 else "",
		Words.of("Another one: 1 to 9. It waits in your house until its time." if wait else "Another one: 1 to 9. It'll be in your hands in the next age.")]


# ------------------------------------------------------------------
func _process(dt: float) -> void:
	if not level._ready_:
		return
	if not _asked and (level._host() or level._let_in) and int(level.view["stage"]) > 0:
		_asked = true
		_bring_mine()
	if level.view["party"]:
		_keep()
		_say_line()
	if _thing and int(_job.get("step", 0)) == 2:                  # it comes along with whoever has it
		var p := _where(int(_job["who"]))
		if p != Vector3.INF:
			var d := Vector3(p.x - _thing.position.x, 0, p.z - _thing.position.z)
			var far := d.length()
			if far > 1.7:
				_thing.position += d / far * minf(far - 1.7, dt * maxf(3.0, far * 1.6))
				_thing.rotation.y = lerp_angle(_thing.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 6.0))
			_thing.position.y = town.floor_at(_thing.position.x, _thing.position.z) + (absf(sin(Time.get_ticks_msec() * 0.009)) * 0.05 if far > 1.8 else 0.0)
	_look_t -= dt
	if level._host() and int(_job.get("step", 0)) == 2 and _look_t <= 0.0:
		_look_t = 0.2
		var who := int(_job["who"])
		var p: Vector3 = level.place_of(who)
		if p == Vector3.INF or level._downs.has(who):              # whoever had it is down, or gone: it waits where it is
			var j := _job.duplicate()
			j["step"] = 1
			j["at"] = [snappedf(_thing.position.x, 0.01), snappedf(_thing.position.z, 0.01)] if _thing else j["at"]
			j["who"] = 0
			level._show({"job": j})
		elif Vector2(p.x, p.z).distance_to(_v(_job["to"])) < 5.0:
			_paid()
