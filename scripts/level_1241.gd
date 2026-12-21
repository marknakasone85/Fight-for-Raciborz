extends Node
## 1241: the Mongols at Racibórz. Four stages: the market, the bridge, the gate, the arrow; then the feast.
## Lives at /root/Town/Level on every computer. The host runs the story and everybody in it; friends are sent `view`
## (what the screen shows), where the fighters are, and what happens to them.

const Fighter := preload("res://scripts/fighter.gd")
const Paths := preload("res://scripts/paths.gd")
const Folk := preload("res://scripts/folk.gd")
const Arms := preload("res://scripts/arms.gd")
const Screen := preload("res://scripts/level_hud.gd")

const STAGES := ["", "The market", "The bridge", "The gate", "The arrow"]
const GATE_HP := 1500.0
const START_GOLD := 40
## what can be bought: [name, price, what it does]
const GOODS := {
	"spear": ["Spear", 15, "long reach"], "bow": ["Hunting bow", 25, "from far away"], "mace": ["Mace", 35, "goes through armour"], "sword": ["Knight's sword", 40, "quick"],
	"hat": ["Kettle hat", 25, "14% less harm"], "shield": ["Shield with the Silesian eagle", 30, "hold the right button behind it"], "mail": ["Mail shirt", 80, "38% less harm"],
	"bread": ["Bread", 3, "+30 health"], "cheese": ["Smoked cheese", 5, "+45"], "honey": ["Honey", 8, "+70"], "beer": ["Beer", 4, "+15, and courage for a minute"], "herbs": ["Healer's herbs", 10, "+100"],
}
const FOOD := {"bread": 30.0, "cheese": 45.0, "honey": 70.0, "beer": 15.0, "herbs": 100.0}
## where, who stands there [kind, x, z, facing], what they say, what they sell, in which stages
const SHOPS := {
	"smith": {"name": "Bolko the smith, ul. Długa", "at": Vector2(-24.6, 28), "who": ["smith", -28.6, 28.0, 90.0], "say": "Iron first, talking after.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail"], "from": 1, "to": 1},
	"hunter": {"name": "Lasota the hunter", "at": Vector2(-7.0, 16.2), "who": ["bowman", -8.5, 12.8, 205.0], "say": "A bow is for people who like to stay alive.", "goods": ["bow", "spear"], "from": 1, "to": 1},
	"market": {"name": "The market women", "at": Vector2(6.7, 22.2), "who": ["woman", 5.6, 18.8, 163.0], "say": "Eat. Nobody ever won anything hungry.", "goods": ["bread", "cheese", "honey", "beer"], "from": 1, "to": 1},
	"healer": {"name": "Ofka the healer, by St James's", "at": Vector2(29.5, 2.8), "who": ["woman", 32.6, 0.8, 238.0], "say": "Tastes like a ditch. Works.", "goods": ["herbs", "bread"], "from": 1, "to": 1},
	"fletcher": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["bowman", 63.2, -389.6, 8.0], "say": "Whatever we've got. Pay if you live.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail"], "from": 2, "to": 4},
	"kitchen": {"name": "The castle kitchen", "at": Vector2(71.6, -393.6), "who": ["woman", 72.2, -389.6, 8.0], "say": "The soup's gone. There's bread.", "goods": ["bread", "cheese", "honey", "beer", "herbs"], "from": 2, "to": 4},
}
const WELL := Vector2(47.0, -431.0)
const BELL := Vector2(64.0, -417.0)
const WEST := Vector2(-82, -34)
const SOUTH := Vector2(-12, 112)
const EAST := Vector2(104, -4)

var town: Node3D
var paths := Paths.new()
var screen: Screen
var fighters := {}                # id -> Fighter
var view := {"stage": 0, "goal": "", "mark": null, "note": "", "gate": -1.0, "bell": false, "well": false, "party": false, "hour": "day", "end": {}, "downs": []}
var hp := 100.0
var down := false
var blocking := false
var courage := 0.0
var bolts := 0
var kit := {"arms": [8], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}}
var shop := ""
var bot_block := false
var god := false                  # (for tests)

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
var _gates_t := 0.0
var _waves: Array = []
var _chief := 0
var _calm := 0.0
var _helped := 0                  # the host: how often everybody was down and somebody pulled them up, in this stage
var _keepers := {}
var _said := ""
var _ready_ := false
var clock := {}                   # (tests: how long each part takes, in ms per 900 frames)
var _asked := 0.0
var _granny: Node3D
var _granny_t := 0.0
var _beat := 0.0
var _struck := {}                 # who I hit last, and when: so a friend knows the kill was theirs
var _tip_t := 0.0
var _gate_sent := 1.0
var _raised := {}                 # the host: when each player was last stood up
var _dead := {}                   # a friend: who has fallen (a late snapshot mustn't bring them back)
var _road_t := 0.0


func _ready() -> void:
	var c0 := Time.get_ticks_msec()
	paths.setup(town, town.era.blocks)
	var c1 := Time.get_ticks_msec()
	paths.shut_gate(false)
	paths.join()
	if Settings.has_arg("clock"):
		print("     clock: paths %d ms, joining %d ms" % [c1 - c0, Time.get_ticks_msec() - c1])
	screen = Screen.new()
	screen.level = self
	add_child(screen)
	screen.visible = not Settings.has_arg("shots") or Settings.has_arg("hud")
	town.hud.for_level()
	Sfx.prepare()
	Sfx.loop("wind", true)
	for f: Node3D in town.era.fire_nodes:
		Sfx.burn(f)
	for k: String in SHOPS:
		var w: Array = SHOPS[k]["who"]
		_keepers[k] = _stand(w[0], Vector2(w[1], w[2]), w[3], hash(k))
	_granny = _stand("woman", Vector2(198.6, -314.0), 200.0, 4)
	var b: Vector3 = town.head["decks"][0]["pts"].map(func(p: Array) -> Vector3: return Vector3(p[0], p[1], p[2]))[3]
	_granny.position.y = b.y
	god = Settings.has_arg("god")
	_dress()
	if _host():
		town.set_gold(int(Settings.arg("gold", str(START_GOLD))))
		_begin(clampi(int(Settings.arg("stage", str(Net.cfg.get("stage", 1)))), 1, 4))
	_ready_ = true


func _exit_tree() -> void:
	paths.finish()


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


# ------------------------------------------------------------------ what everybody's computer does
func can_fight() -> bool:
	return not down and not blocking


func sound(nm: String, at: Vector3, db := 0.0) -> void:
	Sfx.at(nm, at, db)


func _process(dt: float) -> void:
	courage = maxf(0.0, courage - dt)
	_tip_t -= dt
	_beat -= dt
	if not down and hp < 35.0 and _beat <= 0.0:             # (Fog Apocalypse's heartbeat)
		_beat = lerpf(0.65, 1.1, hp / 35.0)
		Sfx.near("heart", -4.0 + (35.0 - hp) * 0.15)
	_calm += dt
	if not down and hp < 40.0 and _calm > 6.0:
		hp = minf(40.0, hp + dt * 2.0)
	blocking = bot_block or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not down
	var me: Vector3 = town.walker.global_position
	if shop != "" and (down or Vector2(me.x, me.z).distance_to(SHOPS[shop]["at"]) > 4.5):
		shop = ""
	_granny_t -= dt
	if Engine.get_process_frames() % 30 == 0:
		for id: int in town.together.people:
			town.together.people[id].lie(view["downs"].has(id))
	if _granny_t < 0.0 and me.distance_to(_granny.position) < 6.0 and int(view["stage"]) < 4:
		_granny_t = 40.0
		screen.say("The old woman on the bridge", ["I've crossed this bridge for seventy years. Let them go round.", "Mongols? I've buried three husbands. Mind the ice.", "You go. I'm waiting for the fish."][randi() % 3])
	if not _host():
		_asked -= dt
		if not _ready_ or (int(view["stage"]) == 0 and _asked <= 0.0 and town.together._welcomed):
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
	_budget = 2
	var c0 := Time.get_ticks_usec()
	_queue_up()
	for id: int in fighters.keys():
		if fighters.has(id):               # (somebody may have fallen a moment ago)
			fighters[id].think(dt)
	var c1 := Time.get_ticks_usec()
	_all += dt if not view["party"] else 0.0
	_t += dt
	_story(dt)
	_fallen(dt)
	clock["think"] = clock.get("think", 0.0) + (c1 - c0) / 1000.0
	clock["story"] = clock.get("story", 0.0) + (Time.get_ticks_usec() - c1) / 1000.0
	_net_t += dt
	if Net.is_online() and _net_t > 0.08:
		_net_t = 0.0
		var a := PackedFloat32Array()
		for id: int in fighters:
			var f: Fighter = fighters[id]
			if not f.down:
				a.append_array([id, Fighter.NAMES.find(f.kind), f.global_position.x, f.global_position.y, f.global_position.z, f.yaw, f.hp])
		for id: int in town.together._here:
			_s_fighters.rpc_id(id, a)


# ------------------------------------------------------------------ you: health, food, shops, the well, the bell
func hurt_me(dmg: float, from: Vector3, how: String) -> void:
	if down or god or view["party"]:
		return
	var k := 1.0
	if kit["mail"]:
		k *= 0.62
	if kit["hat"]:
		k *= 0.86
	if courage > 0.0:
		k *= 0.8
	var to: Vector3 = from - town.walker.global_position
	to.y = 0.0
	var facing: float = (-town.walker.global_basis.z).dot(to.normalized())
	if blocking and facing > 0.25:
		k *= 0.12 if kit["shield"] else (0.55 if how != "bow" else 1.0)
		sound("clang" if how != "bow" else "thunk", town.walker.cam.global_position + to.normalized() * 0.5)
	hp -= dmg * k
	_calm = 0.0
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
		town.walker.lie_down(true)
		screen.title("You're down", "Somebody will help you up")
		if _host():
			_down(1)
		else:
			_c_down.rpc_id(1)


func get_up(at: Vector3, health: float) -> void:
	if down:
		screen.title("", "")
	hp = health
	down = false
	town.walker.lie_down(false)
	town.walker.place(at, town.walker.rotation.y)


## R: eat whatever fits best what you're missing
func eat() -> void:
	if down or hp >= 100.0 and courage > 0.0:
		return
	var best := ""
	for f: String in kit["food"]:
		if int(kit["food"][f]) > 0 and (best == "" or absf(FOOD[f] - (100.0 - hp)) < absf(FOOD[best] - (100.0 - hp))):
			best = f
	if best == "" or (hp >= 100.0 and best != "beer"):
		screen.say("", "Nothing to eat. The market sells bread." if best == "" else "You're not hungry.")
		return
	kit["food"][best] = int(kit["food"][best]) - 1
	hp = minf(100.0, hp + FOOD[best])
	if best == "beer":
		courage = 60.0
	Sfx.near("eat")
	if _host():
		_kits[Profile.player_id()] = kit
	else:
		_c_ate.rpc_id(1, best)


## What F would do here: [what, words]
func offer() -> Array:
	if down or view["party"]:
		return []
	var p := Vector2(town.walker.global_position.x, town.walker.global_position.z)
	var s: int = view["stage"]
	for k: String in SHOPS:
		if s >= SHOPS[k]["from"] and s <= SHOPS[k]["to"] and p.distance_to(SHOPS[k]["at"]) < 3.2 and town.walker.global_position.y < town.height(p.x, p.y) + 2.0:
			return ["shop:" + k, "F   " + SHOPS[k]["name"]]
	if view["well"] and p.distance_to(WELL) < 4.2:
		return ["well", "F   Go down the well on the rope"]
	if view["bell"] and p.distance_to(BELL) < 3.4:
		return ["bell", "F   Ring the chapel bell"]
	return []


func interact() -> void:
	if shop != "":
		shop = ""
		return
	var o := offer()
	if o.is_empty():
		return
	if o[0].begins_with("shop:"):
		shop = o[0].substr(5)
		if _said != shop:
			_said = shop
			screen.say(SHOPS[shop]["name"], SHOPS[shop]["say"])
	elif _host():
		_use(1, o[0])
	else:
		_c_use_thing.rpc_id(1, o[0])


func number(n: int) -> void:
	if shop == "" or n < 1 or n > SHOPS[shop]["goods"].size():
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
		screen.say("", "No bolts left. Lasota has more by the well.")
		return false
	bolts -= 1
	return true


## Puts on and picks up what the kit says
func _dress(now := -1) -> void:
	var a: Array[int] = []
	for i: Variant in kit["arms"]:
		a.append(int(i))
	a.sort()
	town.walker.arms.owned = a
	if now >= 0 and a.has(now):
		town.walker.arms.take(now)
	elif not a.has(town.walker.arms.now):
		town.walker.arms.take(a[0])


func strike(id: int, arm: int, from: Vector3, head: bool) -> void:
	if fighters.has(id):
		var f: Fighter = fighters[id]
		var iron: bool = f.d.has("armour") and not Arms.LIST[arm].has("pierce")
		sound("clang" if iron else "hit", f.heart())
		puff(f.heart(), Folk.DEEL[absi(id) % 5] if f.d["side"] == 1 and f.kind != "utopek" else Color(0.45, 0.50, 0.42), 9)
		screen.hit(false)
		Sfx.near("tick")
		_struck[id] = Time.get_ticks_msec()
		if iron and _tip_t <= 0.0 and f.kind == "heavy":
			_tip_t = 40.0
			screen.say("", "Iron! A mace or a crossbow goes through it; a blade mostly doesn't.")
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
		if inside(p) and p.x > 112.0 and (best == 0 or randf() < 0.5):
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
			if d < far:
				far = d
				best = k
	for id: int in fighters:
		var o: Fighter = fighters[id]
		if o.down or o.d["side"] == f.d["side"] or o.kind == "ram":
			continue
		var d := here.distance_to(o.global_position) * (1.0 if f.d["side"] == 0 else (1.7 if o.d["how"] == "" else 1.2))
		if d < far:
			far = d
			best = id
	var limit := 400.0 if f.hunt else 26.0
	if f.d["side"] == 0:
		limit = 46.0 if f.d["how"] == "bow" else 24.0
	return best if far < limit else 0


## A little cloud of snow, or of cloth, where something lands (after Fog Apocalypse's fx.impact)
func puff(at: Vector3, col: Color, n: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = n
	p.lifetime = 0.7
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.2
	p.gravity = Vector3(0, -6, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.4
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 0.05
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	bm.material = m
	p.mesh = bm
	town.add_child(p)
	p.global_position = at
	get_tree().create_timer(1.2, false).timeout.connect(p.queue_free)


## Who's going for whom, nearest first: worked out once a frame, so asking is cheap
var _queues := {}
func _queue_up() -> void:
	_queues.clear()
	for id: int in fighters:
		var o: Fighter = fighters[id]
		if o.down or o.d["side"] != 1 or o.d["how"] in ["bow", "ram", ""] or o.target == 0:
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
	if fighters.has(id) and is_instance_valid(fighters[id]):
		fighters[id].act(how)
		if how in ["cut", "stab"]:
			sound("swing", fighters[id].heart())


func blow(f: Fighter, key: int, dmg: float) -> void:
	if int(view["stage"]) == 4 and _step >= 50:          # it's over
		return
	if key > 0:
		if key == 1:
			hurt_me(dmg, f.global_position, f.d["how"])
		else:
			_s_hurt.rpc_id(key, dmg, f.global_position, f.d["how"])
	elif fighters.has(key):
		_take(key, dmg, f.global_position.direction_to(place_of(key)), 0)
		if fighters.has(key):
			fighters[key].stagger(f.global_position.direction_to(place_of(key)), 0.6)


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


func _fly(a: Vector3, b: Vector3, secs: float) -> void:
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
	if not fighters.has(id) or fighters[id].down or fighters[id].d["side"] == 0:
		return
	var f: Fighter = fighters[id]
	var w: Dictionary = Arms.LIST[arm]
	var dmg := float(w["dmg"])
	if head:
		dmg *= 1.7
	if f.d.has("armour") and not w.has("pierce"):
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
		if who > 0 and int(f.d["gold"]) > 0:
			town.together.pay(who, int(f.d["gold"]))
	elif f.d["how"] == "":
		_alive -= 1
	if f.kind == "chief":
		_step = 50
		_t = 0.0


func _fell(id: int, dir: Vector3) -> void:
	_dead[id] = true
	if fighters.has(id):
		var f: Fighter = fighters[id]
		puff(f.global_position + Vector3.UP * 0.2, Color(0.82, 0.85, 0.90), 14)
		if f.kind == "utopek":
			sound("splash", f.global_position)
		if Time.get_ticks_msec() - int(_struck.get(id, -99999)) < 1500 and f.d["side"] == 1:          # it was me
			screen.hit(true, int(f.d["gold"]))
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
		_everyone("The captain", "The gate's gone! Hold them in the yard!")
	var g := maxf(0.0, _gate / GATE_HP)
	if absf(g - _gate_sent) > 0.02 or broken:
		_gate_sent = g
		_show({"gate": g})
	else:
		view["gate"] = g


func _gate_event(broken: bool, dmg: float) -> void:
	if broken:
		town.era.break_gate()
		sound("break", Vector3(121, 9, -419))
	else:
		town.era.shake_gate()
		sound("boom", Vector3(121, 9, -419), 0.0 if dmg > 40.0 else -9.0)


# ------------------------------------------------------------------ the host: players down and up
func _down(who: int) -> void:
	_downs[who] = 9.0
	_show({"downs": _downs.keys()})


func _fallen(dt: float) -> void:
	if _downs.is_empty():
		return
	if standing().is_empty():
		_downs[0] = float(_downs.get(0, 4.5)) - dt
		if _downs[0] <= 0.0:
			_downs.clear()
			if _helped < 2:                    # twice in a stage somebody pulls you out of it; then it starts again
				_helped += 1
				for k in [1] + town.together._here.keys():
					_raise(k, 70.0)
				_everyone("The captain", ["Up! Up, you're no use to me lying down.", "On your feet. I can't do that again."][_helped - 1])
				_show({"downs": []})
			else:
				_begin(view["stage"])
		return
	for id: int in _downs.keys():
		_downs[id] = float(_downs[id]) - dt
		if _downs[id] <= 0.0:
			_downs.erase(id)
			_raise(id, 60.0)
			_show({"downs": _downs.keys()})


func _home() -> Vector3:
	var s: int = view["stage"]
	var at := Vector2(-5, 40) if s < 2 else Vector2(84, -405)
	if s == 2 and _step < 10:                               # by the last of the people still on the road
		for id: int in fighters:
			if fighters[id].d["how"] == "" and not inside(fighters[id].global_position):
				return paths.place(paths.nearest(fighters[id].global_position + Vector3(2, 0, 2)))
	return paths.place(paths.nearest(Vector3(at.x, 0, at.y)))


func _raise(id: int, health: float) -> void:
	_raised[id] = Time.get_ticks_msec()
	var at := _home() + Vector3(randf_range(-1.5, 1.5), 0.3, randf_range(-1.5, 1.5))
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
		_kits[pid] = {"arms": [8], "hat": false, "shield": false, "mail": false, "food": {"bread": 1}}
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
	if (arm >= 0 and mine["arms"].has(arm)) or (item in ["hat", "shield", "mail"] and mine[item]):
		_tell(who, SHOPS[k]["name"], "You've already got one.")
		return
	if not town.together.pay(who, -int(GOODS[item][1])):
		_tell(who, SHOPS[k]["name"], "Come back with %d gold złoty." % int(GOODS[item][1]))
		return
	if arm >= 0:
		mine["arms"].append(arm)
	elif FOOD.has(item):
		mine["food"][item] = int(mine["food"].get(item, 0)) + 1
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


func _use(who: int, what: String) -> void:
	if what == "well" and view["well"] and _near(who, WELL, 6.0):
		_everyone("Lasota the hunter", "There's a chest down there. The old duke's crossbow, and three bolts. My grandfather swore it never missed.")
		var mine := _kit_of(who)
		if not mine["arms"].has(1):
			mine["arms"].append(1)
		_give(who, mine, 1)
		_bolts_for(who, 3)
		if _step < 20:
			_step = 20
			_t = 0.0
	elif what == "bell" and view["bell"] and _near(who, BELL, 6.0):
		_step = 30
		_t = 0.0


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


func _spawn(k: String, at: Vector2, spread := 5.0) -> Fighter:
	_next -= 1
	var p := Vector3(at.x + randf_range(-spread, spread), 0, at.y + randf_range(-spread, spread))
	var c := paths.place(paths.nearest(p)) if k != "utopek" else Vector3(p.x, maxf(town.height(p.x, p.z), town.river - 1.1), p.z)
	return _make(_next, k, c, false)


func _make(id: int, k: String, at: Vector3, puppet: bool) -> Fighter:
	var f := Fighter.new()
	f.setup(self, id, k, at, puppet)
	add_child(f)
	fighters[id] = f
	return f


## Some of each kind, from one side; more of them when there are more of you
func _wave(who: Dictionary, at: Vector2, spread := 7.0) -> void:
	var more := 1.0 + 0.55 * (standing().size() + _downs.keys().filter(func(k: int) -> bool: return k > 0 and (k == 1 or town.together._here.has(k))).size() - 1)
	for k: String in who:
		for i in int(roundf(int(who[k]) * more)):
			_spawn(k, at, spread)


func _foes() -> int:
	var n := 0
	for id: int in fighters:
		n += int(fighters[id].d["side"] == 1 and fighters[id].kind != "chief" and fighters[id].kind != "ram" and fighters[id].hunt)
	return n


func _clear(all: bool) -> void:
	for id: int in fighters.keys():
		if all or fighters[id].d["side"] == 1:
			fighters[id].queue_free()
			fighters.erase(id)
			for p: int in town.together._here:
				_s_gone.rpc_id(p, id)


func _begin(s: int) -> void:
	_clear(true)
	_step = 0
	_t = 0.0
	_chief = 0
	_waves.clear()
	_helped = 0
	if s <= 2:
		_saved = 0
		_alive = 14
	elif _saved < 0:
		_saved = 11
		_alive = 11
	_shut(s >= 3)
	_gate = GATE_HP if s < 4 else GATE_HP * 0.45
	Profile.reached("1241", s)
	_show({"stage": s, "goal": "", "mark": null, "note": "", "gate": _gate / GATE_HP if s >= 3 else -1.0, "bell": false, "well": false, "party": false, "hour": ["day", "day", "dusk", "night", "night"][s], "downs": [], "end": {}})
	match s:
		1:
			for i in 14:
				_spawn("man" if i % 2 == 0 else "woman", Vector2(4, 10), 24.0).post = Vector3.INF
			for q: Vector2 in [Vector2(-14, 8), Vector2(20, 26)]:
				_spawn("guard", q, 0.5).post = Vector3(q.x, 0, q.y)
			_spawn("captain", Vector2(-3, 33), 0.5).post = Vector3(-3, 0, 33)
			_everyone("The captain of the castle", "Racibórz, January 1241. Scouts from the east, they say. Buy yourself something better than that axe.")
		2:
			for i in 14:
				var f := _spawn("man" if i % 2 == 0 else "woman", Vector2(12, -62), 9.0)
				f.set_meta("go", i * 1.3)
			for i in 2:
				_spawn("guard", Vector2(4, -52), 3.0)
			_spawn("captain", Vector2(20, -80), 1.0)
			_everyone("The captain", "The town can't be held. Everybody to the castle! You: stay behind them and keep the riders off.")
		3, 4:
			for q: Vector2 in [Vector2(108, -415), Vector2(108, -423)]:
				_spawn("guard", q, 0.5).post = Vector3(q.x, 0, q.y)
			_spawn("captain", Vector2(110, -419), 0.5).post = Vector3(110, 0, -419)
			for z: float in [-425.0, -409.5]:
				var b := _spawn("bowman", Vector2(118.6, z), 0.0)
				b.global_position = Vector3(119.9, town.era.deck_y(z), z)
				b.post = b.global_position
			for i in mini(_saved, 11):
				var f := _spawn("man" if i % 2 == 0 else "woman", Vector2(66, -404), 7.0)
				f.post = f.global_position
			for k in [1] + town.together._here.keys():
				var mine := _kit_of(k)
				if not mine["arms"].has(11):
					mine["arms"].append(11)
					_give(k, mine, 11)
			_everyone("The captain", "Take a bow, everybody, and get up on the platforms." if s == 3 else "They're coming back, and this time he's with them. Look: the one with the red plume.")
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


func _story(dt: float) -> void:
	match int(view["stage"]):
		1: _market()
		2: _bridge(dt)
		3: _siege()
		4: _arrow_stage()


func _market() -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Buy something to fight with. The smith is at the corner of ul. Długa", "mark": [-24.6, 28.0]})
	elif _step == 1:
		var bought := false
		for k: String in _kits:
			bought = bought or _kits[k]["arms"].size() > 1 or _kits[k]["shield"] or _kits[k]["mail"] or _kits[k]["hat"]
		if (bought and _t > 16.0) or _t > 70.0:
			_step = 2
			_t = 0.0
			_hear("horn", Vector3(-120, 20, -70))
			_everyone("The captain", "Riders, from the west gate! Everybody to St James's! You, with me!")
			_show({"goal": "Defend the market", "mark": null})
			for id: int in fighters:
				if fighters[id].d["how"] == "":
					fighters[id].post = paths.place(paths.nearest(Vector3(34 + randf_range(-5, 5), 0, -10 + randf_range(-6, 6))))
			_wave({"rider": 2, "raider": 3}, WEST)
	elif _step == 2 and (_t > 50.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_hear("horn", Vector3(-20, 20, 160))
		_everyone("The captain", "More of them, from the south! Mind the archers!")
		_wave({"raider": 4, "archer": 2}, SOUTH)
	elif _step == 3 and (_t > 60.0 or (_t > 6.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_hear("horn", Vector3(150, 20, -16))
		_everyone("The captain", "From the east too. That one's in iron: a mace, if you've got one!")
		_wave({"rider": 2, "raider": 3, "heavy": 1}, EAST)
	elif _step == 4 and _t > 6.0 and (_foes() == 0 or _t > 150.0):
		_step = 5
		_t = 0.0
		_purse(15, "The market held")
		_everyone("The captain", "That was only the front of it. The whole valley's burning. We go to the castle, now.")
		_show({"goal": "Get your breath back. Eat something", "note": ""})
	elif _step == 5 and _t > 14.0:
		_begin(2)
		return
	if _step >= 2 and _step <= 4:
		_note("%d of them left" % _foes())


func _bridge(dt: float) -> void:
	var on_road := 0
	var last := Vector3.INF
	var front := false
	for id: int in fighters.keys():
		var f: Fighter = fighters[id]
		if f.down or f.d["how"] != "":
			continue
		if f.has_meta("go") and _t > float(f.get_meta("go")) + 3.0:
			f.remove_meta("go")
			f.post = Vector3(66 + (id * 7) % 12, 0, -404 + (id * 5) % 10)
		if inside(f.global_position):
			if not f.has_meta("in"):
				f.set_meta("in", true)
				_saved += 1
		else:
			on_road += 1
			front = front or f.global_position.z < -225.0
			if last == Vector3.INF or f.global_position.z > last.z:
				last = f.global_position
	for id: int in fighters:                                   # the guards stay with the last of them, the captain goes ahead
		var f: Fighter = fighters[id]
		if f.kind == "guard" and last != Vector3.INF:
			f.post = last + Vector3(1.5 if id % 2 == 0 else -1.5, 0, 2.5)
		elif f.kind == "captain":
			f.post = Vector3(110, 0, -419)
	_road_t += dt
	if _step == 0:
		_step = 1
		_road_t = 0.0
		_show({"goal": "Get the people over the bridge and into the castle"})
	elif _step == 1 and _t > 16.0:
		_step = 2
		_wave({"raider": 4}, Vector2(-34, 6), 5.0)
		_everyone("The captain", "Behind you!")
	elif _step == 2 and _t > 52.0:
		_step = 3
		_hear("horn", Vector3(20, 20, -20))
		_wave({"rider": 2, "archer": 2}, Vector2(10, -40), 6.0)
	elif _step == 3 and front:
		_step = 4
		_t = 0.0
		_hear("groan", Vector3(186, 3, -290))
		_everyone("Somebody on the bridge", "There's something in the water. Mother of God, there's people in the water!")
		for q: Vector2 in [Vector2(176, -286), Vector2(180, -289), Vector2(202, -288), Vector2(208, -290), Vector2(188, -334), Vector2(212, -332)]:
			_wave({"utopek": 1}, q, 1.5)
			_hear("splash", Vector3(q.x, 1, q.y))
	elif _step == 4 and _t > 34.0:
		_step = 5
		_t = 0.0
		_everyone("The captain", "Utopki! The drowned. The river gives them back when there's war. Keep them off the people!")
		_wave({"raider": 4, "heavy": 1}, Vector2(74, -170), 6.0)
	elif _step == 5 and _t > 30.0:
		_step = 6
		_t = 0.0
		for q: Vector2 in [Vector2(180, -288), Vector2(206, -289), Vector2(210, -331), Vector2(190, -333)]:
			_wave({"utopek": 1}, q, 1.5)
			_hear("splash", Vector3(q.x, 1, q.y))
	if _step < 10:
		_note("%d safe   ·   %d on the road" % [_saved, on_road])
		view["mark"] = [last.x, last.z] if last != Vector3.INF else null
		if _road_t > 330.0 and on_road > 0:          # whoever's still out there now has been lost to the dark
			for id: int in fighters.keys():
				if fighters.has(id) and fighters[id].d["how"] == "" and not inside(fighters[id].global_position):
					_take(id, 999.0, Vector3.RIGHT, 0)
			on_road = 0
		if on_road == 0 and _t > 3.0 and _step > 0:
			_step = 10
			_t = 0.0
			_everyone("The captain", "That's everybody. Now you! Run, we're shutting the gate!")
			_show({"goal": "Get inside the castle", "mark": [108.0, -419.0]})
	elif _step == 10:
		_note("%d saved" % _saved)
		var all_in := true
		for k in standing():
			all_in = all_in and inside(place_of(k))
		if all_in or _t > 60.0:
			_step = 11
			_t = 0.0
			for k in standing():
				if not inside(place_of(k)):
					_raise(k, 80.0)
			_shut(true)
			_clear(false)
			_purse(10 + _saved, "%d people saved" % _saved)
			_everyone("The captain", "Shut it! ... Good. Now they'll have to knock.")
			_show({"goal": "The gate is shut", "mark": null})
	elif _step == 11 and _t > 7.0:
		_begin(3)


func _siege() -> void:
	if _step == 0:
		_step = 1
		_show({"goal": "Get ready. Bread and iron are in the yard; the platforms are by the gate", "mark": [118.0, -409.0]})
	elif _step == 1:
		_note("They'll be here in %d" % maxi(0, int(38.0 - _t)))
		if _t > 38.0:
			_step = 2
			_t = 0.0
			_hear("horn", Vector3(200, 20, -420))
			_show({"goal": "Hold the gate", "mark": null})
			_wave({"raider": 6, "archer": 3}, Vector2(196, -420), 8.0)
	elif _step == 2 and (_t > 80.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 3
		_t = 0.0
		_hear("horn", Vector3(200, 20, -420))
		_everyone("The captain", "They've built a ram. It's nothing without the men who push it: shoot the men!")
		_wave({"raider": 6, "archer": 3, "heavy": 1}, Vector2(192, -420), 5.0)
		_spawn("ram", Vector2(188, -419), 1.0)
	elif _step == 3 and (_t > 100.0 or (_t > 8.0 and _foes() <= 1)):
		_step = 4
		_t = 0.0
		_hear("horn", Vector3(200, 20, -420))
		_hear("groan", Vector3(160, 8, -420))
		_everyone("Lasota the hunter", "The noise has brought the drowned up the hill. They don't care whose side they're on. They only like the living.")
		_wave({"raider": 4, "archer": 4, "heavy": 2, "rider": 2}, Vector2(196, -420), 8.0)
		_wave({"utopek": 5}, Vector2(186, -395), 6.0)
	elif _step == 4 and _t > 8.0 and (_foes() == 0 or _t > 150.0):
		_step = 5
		_t = 0.0
		_purse(20, "The gate held" if _gate > 0.0 else "The yard held")
		_everyone("The captain", "They're pulling back. ... No. They're making room for somebody.")
		_show({"goal": "Eat, and see to the gate"})
	elif _step == 5 and _t > 13.0:
		_begin(4)
		return
	if _step >= 2 and _step <= 4:
		_note("%d of them left" % _foes())
	view["gate"] = maxf(0.0, _gate / GATE_HP)


func _arrow_stage() -> void:
	if _step < 50:
		view["gate"] = maxf(0.0, _gate / GATE_HP)
	if _step == 0:
		_step = 1
		var c := _spawn("chief", Vector2(182, -421), 0.5)
		c.hunt = false
		c.post = c.global_position
		_chief = c.id
		for q: Vector2 in [Vector2(178, -415), Vector2(178, -427)]:
			var h := _spawn("heavy", q, 0.5)
			h.hunt = false
			h.post = h.global_position
		_hear("horn", Vector3(190, 20, -420))
		_wave({"raider": 5, "archer": 2, "heavy": 1}, Vector2(170, -419), 7.0)
	elif _step == 1 and _t > 5.0:
		_step = 10
		_t = 0.0
		_everyone("Lasota the hunter", "Our arrows don't reach him, and when they do they bounce. But there's an old story about the well in this yard.")
		_show({"goal": "Go down the well in the castle yard", "mark": [WELL.x, WELL.y], "well": true})
	elif _step == 20:
		_step = 21
		_show({"goal": "He won't come near while it's quiet. Ring the chapel bell", "mark": [BELL.x, BELL.y], "bell": true})
	elif _step == 30:
		_step = 31
		_t = 0.0
		_show({"goal": "He's coming to see who rings. To the platforms. One shot", "mark": [128.0, -419.0], "bell": false})
		_everyone("The captain", "The dead stop when it rings. And look: he's riding in!")
	elif _step == 31:
		if int(_t / 2.6) != int((_t - 0.017) / 2.6) or _t < 0.03:
			if _t < 17.0:
				_hear("bell", Vector3(BELL.x, 14, BELL.y))
		if fighters.has(_chief):
			var c: Fighter = fighters[_chief]
			c.post = paths.place(paths.nearest(Vector3(134, 0, -419)))
			if c.global_position.distance_to(c.post) < 3.0 and not c.has_meta("came"):
				c.set_meta("came", _t)
				_hear("shout", c.heart())
			if c.has_meta("came") and _t > float(c.get_meta("came")) + 24.0:
				c.remove_meta("came")
				c.post = Vector3(182, 0, -421)
				_step = 21
				_everyone("Lasota the hunter", "He's turning back. Ring it again! I'll find you more bolts.")
				for k in [1] + town.together._here.keys():
					if _kit_of(k)["arms"].has(1):
						_bolts_for(k, 3)
				_show({"goal": "Ring the chapel bell again", "mark": [BELL.x, BELL.y], "bell": true})
	elif _step == 50:                                          # the arrow has found him
		_step = 51
		_t = 0.0
		for k: int in _downs.keys():
			if k > 0:
				_raise(k, 60.0)
		_downs.clear()
		for id: int in fighters.keys():
			if not fighters.has(id):
				continue
			var f: Fighter = fighters[id]
			if f.kind == "utopek" or f.kind == "ram":
				_take(id, 9999.0, Vector3.RIGHT, 0)
			elif f.d["side"] == 1:
				f.fleeing = true
				f.post = Vector3(300, 0, -426)
		_everyone("Lasota the hunter", "... In the throat. Just like my grandfather said.")
		_show({"goal": "", "mark": null, "bell": false, "well": false, "hour": "dawn", "downs": []})
	elif _step == 51 and _t > 9.0:
		_step = 52
		_clear(false)
		_shut(false)
		_purse(40, "The castle holds")
		var bank: int = town.gold
		_show({"party": true, "gate": -1.0, "note": "", "goal": "", "end": {"saved": _saved, "killed": _killed, "secs": int(_all), "bank": bank}})
		var i := 0
		for id: int in fighters:                                 # everybody to the tables
			var f: Fighter = fighters[id]
			if f.kind != "bowman":
				var a := TAU * i / 14.0
				f.post = paths.place(paths.nearest(Vector3(60 + cos(a) * 9.5, 0, -405 + sin(a) * 6.0)))
				i += 1
	elif _step == 52:
		if int(_t / 3.4) != int((_t - 0.017) / 3.4) and _t < 60.0:
			_hear("bell", Vector3(BELL.x, 14, BELL.y))
		return
	if _step >= 10 and _step < 50 and _foes() < 7 and _gates_t < _all:          # they never quite stop coming
		_gates_t = _all + 13.0
		_wave({"raider": 3, "archer": 1} if randf() < 0.6 else {"heavy": 1, "utopek": 3}, Vector2(186, -418), 7.0)


func _note(s: String) -> void:
	if s != view["note"] or Engine.get_physics_frames() % 60 == 0:
		_show({"note": s})


## Something in the view has changed: the same on every computer
func _seen(was: Dictionary) -> void:
	if view["hour"] != was["hour"]:
		town.era.set_hour(view["hour"], 0.0 if int(was["stage"]) == 0 else (20.0 if view["hour"] != "dawn" else 11.0))
	if view["stage"] != was["stage"]:
		var s: int = view["stage"]
		screen.title("%d.  %s" % [s, STAGES[s]], ["", "Racibórz, January 1241", "Before dark", "After dark", "The last hour of the night"][s])
		for k: String in _keepers:
			_keepers[k].visible = s >= SHOPS[k]["from"] and s <= SHOPS[k]["to"]
		Sfx.loop("drums", s in [2, 3, 4])
		if _host() == false:
			Profile.reached("1241", s)
	if view["party"] and not was["party"]:
		_feast()
	for id: int in town.together.people:
		town.together.people[id].lie(view["downs"].has(id))


func _feast() -> void:
	Sfx.loop("drums", false)
	Sfx.loop("feast", true)
	Sfx.near("cheer")
	town.era.feast()
	_granny.position = Vector3(56.0, town.height(56.0, -399.0), -399.0)
	_granny.state = "cheer"
	screen.title("1241.  The castle holds", "Every bell in the town is ringing")
	Profile.won("1241", town.gold)
	hp = 100.0
	town.walker.arms.visible = false          # nothing to fight: hands free for bread


## Called every second or so by the screen: people at the feast cheer once they've got there
func cheer() -> void:
	if not view["party"]:
		return
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if is_instance_valid(f) and f.d["side"] == 0 and f.speed_now < 0.4:
			f.folk.state = "cheer"
			f.folk.hold("")
	if randf() < 0.35:
		sound("cheer", Vector3(60, 11, -405))


# ------------------------------------------------------------------ from friends to the host
func _ok(id: int) -> bool:
	return is_inside_tree() and _host() and town.together._here.has(id)


@rpc("any_peer", "call_remote", "reliable")
func _c_ready() -> void:
	var id := multiplayer.get_remote_sender_id()
	if not _ok(id):
		return
	_s_view.rpc_id(id, view)
	_s_shut.rpc_id(id, town.era.gate_shut > 0.5)
	if town.era.gate_broken:
		_s_gate.rpc_id(id, true, 0.0)
	var mine := _kit_of(id)
	if int(view["stage"]) >= 3 and not mine["arms"].has(11):
		mine["arms"].append(11)
	_s_kit.rpc_id(id, mine, -1)
	if mine["arms"].has(1):
		_s_bolts.rpc_id(id, 3)
	_raise(id, 100.0)


@rpc("any_peer", "call_remote", "reliable")
func _c_strike(id: int, arm: int, from: Vector3, head: bool) -> void:
	var who := multiplayer.get_remote_sender_id()
	if not _ok(who) or not fighters.has(id) or arm < 0 or arm >= Arms.LIST.size() or not from.is_finite() or _downs.has(who):
		return
	if not _kit_of(who)["arms"].has(arm) or place_of(who).distance_to(fighters[id].global_position) > float(Arms.LIST[arm]["reach"]) + 4.0:
		return
	_strike(who, id, arm, from.limit_length(1.0), head)


@rpc("any_peer", "call_remote", "reliable")
func _c_buy(k: String, item: String) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_buy(who, k, item)


@rpc("any_peer", "call_remote", "reliable")
func _c_ate(f: String) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and FOOD.has(f):
		var mine := _kit_of(who)
		mine["food"][f] = maxi(0, int(mine["food"].get(f, 0)) - 1)


@rpc("any_peer", "call_remote", "reliable")
func _c_use_thing(what: String) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_use(who, what)


@rpc("any_peer", "call_remote", "reliable")
func _c_down() -> void:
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
		var id := int(a[i])
		var at := Vector3(a[i + 2], a[i + 3], a[i + 4])
		if _dead.has(id):
			continue
		if not fighters.has(id):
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


@rpc("authority", "call_remote", "reliable")
func _s_fell(id: int, dir: Vector3) -> void:
	if is_inside_tree():
		_fell(id, dir)


@rpc("authority", "call_remote", "reliable")
func _s_gone(id: int) -> void:
	if is_inside_tree() and fighters.has(id):
		if is_instance_valid(fighters[id]):
			fighters[id].queue_free()
		fighters.erase(id)


@rpc("authority", "call_remote", "reliable")
func _s_hurt(dmg: float, from: Vector3, how: String) -> void:
	if is_inside_tree():
		hurt_me(dmg, from, how)


@rpc("authority", "call_remote", "reliable")
func _s_up(at: Vector3, health: float) -> void:
	if is_inside_tree():
		get_up(at, health)


@rpc("authority", "call_remote", "unreliable")
func _s_arrow(a: Vector3, b: Vector3, secs: float) -> void:
	if is_inside_tree():
		_fly(a, b, secs)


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
		_dress(arm)
		if arm >= 0:
			Sfx.near("coin")


@rpc("authority", "call_remote", "reliable")
func _s_bolts(n: int) -> void:
	bolts = n


@rpc("authority", "call_remote", "reliable")
func _s_say(name_: String, text: String) -> void:
	if is_inside_tree():
		screen.say(name_, text)


@rpc("authority", "call_remote", "unreliable")
func _s_sound(nm: String, at: Vector3) -> void:
	if is_inside_tree():
		sound(nm, at)
