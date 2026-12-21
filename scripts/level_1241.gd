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
	"bread": ["Bread", 3, "fills you up (+40 food, +22 health)"], "cheese": ["Smoked cheese", 5, "+30 food, +35 health"], "honey": ["Honey", 8, "+15 food, +60 health"],
	"beer": ["Beer", 4, "+10 food, and courage for a minute"], "herbs": ["Healer's herbs", 10, "+80 health, no food"],
	"garlic": ["Iron garlic", 6, "spikes to scatter (G): hurt, slow, throw riders"], "fence": ["Stake fence", 12, "sharp stakes, 3 m (G): go round or hack through"],
	"pitch": ["Pot of burning pitch", 10, "throw it (G): fire on the ground for ten seconds"],
}
## [food, health]: what each fills. Hunger drains as you go; you heal when you're fed, and starve slowly when you're not
const FOOD := {"bread": [40.0, 22.0], "cheese": [30.0, 35.0], "honey": [15.0, 60.0], "beer": [10.0, 12.0], "herbs": [0.0, 80.0]}
const TRAPS := ["garlic", "fence", "pitch"]
## where, who stands there [kind, x, z, facing], what they say, what they sell, in which stages
const SHOPS := {
	"smith": {"name": "Bolko the smith, ul. Długa", "at": Vector2(-24.6, 28), "who": ["smith", -28.6, 28.0, 90.0], "say": "Iron first, talking after.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail", "garlic", "fence"], "from": 1, "to": 1},
	"hunter": {"name": "Lasota the hunter", "at": Vector2(-7.0, 16.2), "who": ["bowman", -8.5, 12.8, 205.0], "say": "A bow is for people who like to stay alive.", "goods": ["bow", "spear"], "from": 1, "to": 1},
	"market": {"name": "The market women", "at": Vector2(6.7, 22.2), "who": ["woman", 5.6, 18.8, 163.0], "say": "Eat. Nobody ever won anything hungry.", "goods": ["bread", "cheese", "honey", "beer"], "from": 1, "to": 1},
	"healer": {"name": "Ofka the healer, by St James's", "at": Vector2(29.5, 2.8), "who": ["woman", 32.6, 0.8, 238.0], "say": "Tastes like a ditch. Works.", "goods": ["herbs", "bread"], "from": 1, "to": 1},
	"fletcher": {"name": "The castle armoury", "at": Vector2(62.6, -393.6), "who": ["bowman", 63.2, -389.6, 8.0], "say": "Whatever we've got. Pay if you live.", "goods": ["spear", "hat", "shield", "mace", "sword", "mail", "garlic", "fence", "pitch"], "from": 2, "to": 4},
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
var kit := {"arms": [8], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
var hunger := 85.0                # 100 full .. 0 starving
var trap_pick := "garlic"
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
var _riders := {}                 # the host: who's riding what ("horse" or "cart")
var _traps := {}                  # the host: id -> {kind, at, yaw, t, hp, hit, who}
var _trap_nodes := {}             # everybody: id -> what's drawn
var _next_trap := 0
var _trample := {}                # me: when I last rode over each one
var _hoof := 0.0
const TRAMPLE := -2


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
	_hunger(dt)
	_tip_t -= dt
	_beat -= dt
	if not down and hp < 35.0 and _beat <= 0.0:             # (Fog Apocalypse's heartbeat)
		_beat = lerpf(0.65, 1.1, hp / 35.0)
		Sfx.near("heart", -4.0 + (35.0 - hp) * 0.15)
	_calm += dt
	if not down and hunger > 25.0 and _calm > 6.0:          # you heal when you're fed: more when you're full
		hp = minf(70.0 if hunger > 70.0 else 50.0, maxf(hp, hp + dt * 2.2))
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
	_tick_traps(dt)
	_carry()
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


var _hungry_said := false
func _hunger(dt: float) -> void:
	if down or view["party"] or int(view["stage"]) == 0:
		return
	var w: CharacterBody3D = town.walker
	var rate := 0.15 * (2.4 if w.ride == "" and w.pace() > 4.0 else (0.6 if w.ride != "" else 1.0))
	hunger = maxf(0.0, hunger - rate * dt)
	if hunger <= 0.0 and hp > 15.0:
		hp -= dt * 0.35                      # starving: slowly, never all the way
	if hunger < 25.0 and not _hungry_said:
		_hungry_said = true
		screen.say("", "You're hungry. R to eat" + ("" if _has_food() else "; the market women sell bread") + ".")
	elif hunger > 35.0:
		_hungry_said = false


func _has_food() -> bool:
	for f: String in kit["food"]:
		if int(kit["food"][f]) > 0:
			return true
	return false


## Too hungry to run
func weary() -> bool:
	return hunger <= 0.0


## R: eat whatever does most good now (food for hunger, health for wounds), wasting least
func eat() -> void:
	if down:
		return
	var best := ""
	var score := 6.0
	for f: String in kit["food"]:
		if int(kit["food"][f]) <= 0:
			continue
		var q: Array = FOOD[f]
		var good := minf(q[0], 100.0 - hunger) + minf(q[1], 100.0 - hp) * 1.3 - maxf(0.0, q[0] - (100.0 - hunger)) * 0.2
		if f == "beer" and courage <= 0.0:
			good += 4.0
		if good > score:
			score = good
			best = f
	if best == "":
		screen.say("", "Nothing to eat. The market sells bread." if not _has_food() else "You're not hungry.")
		return
	kit["food"][best] = int(kit["food"][best]) - 1
	hunger = minf(100.0, hunger + float(FOOD[best][0]))
	hp = minf(100.0, hp + float(FOOD[best][1]))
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
	if town.walker.ride != "":
		return ["getoff", "F   Get down" if town.walker.ride == "horse" else "F   Get off the wagon"]
	for id: int in fighters:
		var f: Fighter = fighters[id]
		if f.kind in ["horse", "cart"] and not f.down and p.distance_to(Vector2(f.global_position.x, f.global_position.z)) < (2.8 if f.kind == "horse" else 4.2):
			return ["mount:%d" % id, "F   Ride the horse" if f.kind == "horse" else "F   Drive the wagon (people can ride in the back)"]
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
	if o[0] == "getoff":
		var w: CharacterBody3D = town.walker
		var at := w.global_position
		var yaw := w.rotation.y
		w.get_off()
		w.global_position += w.global_basis.x * -1.4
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
		var iron: bool = f.d.has("armour") and arm >= 0 and not Arms.LIST[arm].has("pierce")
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
		if o.down or o.d["side"] == f.d["side"] or o.kind in ["ram", "horse", "cart"]:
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


const GD := preload("res://scripts/data/game_data.gd")
func _hard() -> Dictionary:
	return GD.DIFFICULTY.get(str(Settings.arg("difficulty", Net.cfg.get("difficulty", "normal"))), GD.DIFFICULTY["normal"])


func blow(f: Fighter, key: int, dmg: float) -> void:
	if key > 0:
		dmg *= float(_hard()["hurt"])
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
	if arm == TRAMPLE:                    # ridden down by a horse or a wagon
		if f.kind in ["chief", "ram"]:
			return
		_take(id, 55.0 if _riders.get(who, "") == "cart" else 38.0, from, who)
		return
	var w: Dictionary = Arms.LIST[arm]
	var dmg := float(w["dmg"])
	if arm == 9 and _riders.get(who, "") == "horse":          # a spear from horseback, at the gallop
		dmg *= 1.6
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
	if f.kind == "rider" and randf() < 0.75:          # the horse runs a little way, and stands
		var h := _make(_new_id(), "horse", paths.place(paths.nearest(f.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))), false)
		h.yaw = f.yaw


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
	if _riders.has(who):                  # the horse is left where you fell
		_getoff(who, place_of(who), 0.0)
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
		_kits[pid] = {"arms": [8], "hat": false, "shield": false, "mail": false, "food": {"bread": 2}, "traps": {}}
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
	elif item in TRAPS:
		if not mine.has("traps"):
			mine["traps"] = {}
		mine["traps"][item] = int(mine["traps"].get(item, 0)) + 1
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


func _new_id() -> int:
	_next -= 1
	return _next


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
	var more := float(_hard()["many"]) + 0.55 * (standing().size() + _downs.keys().filter(func(k: int) -> bool: return k > 0 and (k == 1 or town.together._here.has(k))).size() - 1)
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
	_clear_traps()
	for k: int in _riders.keys():
		_riders.erase(k)
		if k == 1:
			town.walker.get_off()
		elif town.together._here.has(k):
			_s_ride.rpc_id(k, "", 0, Vector3.ZERO, 0.0)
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
	_gate = GATE_HP if s < 4 else GATE_HP * 0.7
	Profile.reached("1241", s)
	_show({"stage": s, "goal": "", "mark": null, "note": "", "gate": _gate / GATE_HP if s >= 3 else -1.0, "bell": false, "well": false, "party": false, "hour": ["day", "day", "dusk", "night", "night"][s], "downs": [], "end": {}})
	_stable(s)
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
		_wave({"raider": 3, "archer": 2}, Vector2(170, -419), 7.0)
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
	hunger = 100.0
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


# ------------------------------------------------------------------ horses and the wagon
## The horses (and in stage 2 the wagon) waiting at the start of each stage
func _stable(s: int) -> void:
	var at: Array = [[["horse", Vector2(-21, -6), 0.6], ["horse", Vector2(-17, -9), 0.9]], [["cart", Vector2(22, -76), -0.25], ["horse", Vector2(-4, -54), 0.6]], [["horse", Vector2(70, -409), 1.4], ["horse", Vector2(75, -411), 1.2]], [["horse", Vector2(70, -409), 1.4]]][s - 1]
	for q: Array in at:                      # (the wagon faces down ul. Odrzańska, the way to the bridge)
		var f := _make(_new_id(), q[0], paths.place(paths.nearest(Vector3(q[1].x, 0, q[1].y))), false)
		f.yaw = q[2]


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


## The host: people who've climbed into a wagon go where it goes
const SEATS := [Vector3(-0.42, 0.85, 2.15), Vector3(0.42, 0.85, 2.15), Vector3(-0.42, 0.85, 3.05), Vector3(0.42, 0.85, 3.05)]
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
			elif taken.size() < 4 and not inside(f.global_position) and f.global_position.distance_to(p + b * Vector3(0, 0, 2.6)) < 4.0 and int(view["stage"]) == 2:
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
			screen.say("", "No traps. The smith sells iron garlic and stake fences; the castle armoury has pitch.")
			return
	var w: CharacterBody3D = town.walker
	var fwd := -w.global_basis.z
	var at := w.global_position + Vector3(fwd.x, 0, fwd.z).normalized() * 2.4
	if trap_pick == "pitch":                  # thrown where you're looking, up to 15 m
		var c: Camera3D = w.cam
		var hit := town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position, c.global_position - c.global_basis.z * 15.0, 1, [w.get_rid()]))
		at = hit["position"] if not hit.is_empty() else w.global_position + Vector3(fwd.x, 0, fwd.z).normalized() * 9.0
	at.y = town.floor_at(at.x, at.z)
	if _host():
		_trap(1, trap_pick, at, w.rotation.y)
	else:
		_c_trap.rpc_id(1, trap_pick, at, w.rotation.y)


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
	if not kind in TRAPS or int(mine.get("traps", {}).get(kind, 0)) <= 0 or not at.is_finite() or place_of(who).distance_to(at) > 17.0:
		return
	mine["traps"][kind] = int(mine["traps"][kind]) - 1
	_give(who, mine, -1)
	_next_trap += 1
	var id := _next_trap
	_traps[id] = {"kind": kind, "at": at, "yaw": yaw, "t": 0.0, "hp": 240.0, "hit": {}, "who": who, "tick": 0.0}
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
						_take(fid, 75.0 if f.kind == "rider" else 20.0, Vector3.UP, int(q["who"]))
			"fence":
				var e: Array = _fence_ends(at, q["yaw"])
				for fid: int in fighters:
					var f: Fighter = fighters[fid]
					if not f.down and f.d["side"] == 1 and f.d["how"] != "bow":
						var c := Geometry3D.get_closest_point_to_segment(f.global_position, e[0], e[1])
						if c.distance_to(f.global_position) < 1.5:
							q["hp"] = float(q["hp"]) - 14.0 * dt
				gone = float(q["hp"]) <= 0.0
			"pitch":
				gone = q["t"] > 10.5
				q["tick"] = float(q["tick"]) + dt
				if q["tick"] >= 0.5 and q["t"] > 0.7:
					q["tick"] = 0.0
					for fid: int in fighters.keys():
						var f: Fighter = fighters.get(fid)
						if f != null and not f.down and f.d["side"] == 1 and f.global_position.distance_to(at) < 3.2:
							_take(fid, 20.0 if f.kind == "utopek" else 13.0, Vector3.UP, int(q["who"]))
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
			var mid := (from + at) * 0.5 + Vector3.UP * 3.0
			t.tween_method(func(k: float) -> void: pot.global_position = from.lerp(mid, k).lerp(mid.lerp(at, k), k), 0.0, 1.0, 0.65)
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
			fire.emitting = false
			n.add_child(fire)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.55, 0.22)
			l.omni_range = 11.0
			l.light_energy = 0.0
			l.position.y = 1.2
			n.add_child(l)
			var go := n.create_tween()
			go.tween_interval(0.65)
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
	if not _ok(who) or not fighters.has(id) or arm < TRAMPLE or arm >= Arms.LIST.size() or not from.is_finite() or _downs.has(who):
		return
	if arm == TRAMPLE:
		if not _riders.has(who) or place_of(who).distance_to(fighters[id].global_position) > 7.0:
			return
	elif arm < 0 or not _kit_of(who)["arms"].has(arm) or place_of(who).distance_to(fighters[id].global_position) > float(Arms.LIST[arm]["reach"]) + 4.0:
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
func _c_mount(id: int) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who):
		_mount(who, id)


@rpc("any_peer", "call_remote", "reliable")
func _c_getoff(at: Vector3, yaw: float) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and at.is_finite() and is_finite(yaw) and place_of(who).distance_to(at) < 8.0:
		_getoff(who, at, yaw)


@rpc("any_peer", "call_remote", "reliable")
func _c_trap(kind: String, at: Vector3, yaw: float) -> void:
	var who := multiplayer.get_remote_sender_id()
	if _ok(who) and is_finite(yaw):
		_trap(who, kind, at, yaw)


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
func _s_ride(kind: String, look_: int, at: Vector3, yaw: float) -> void:
	if is_inside_tree():
		_ride_now(kind, look_, at, yaw)


@rpc("authority", "call_remote", "reliable")
func _s_trap(id: int, kind: String, at: Vector3, yaw: float, from: Vector3) -> void:
	if is_inside_tree():
		_show_trap(id, kind, at, yaw, from)


@rpc("authority", "call_remote", "reliable")
func _s_trap_gone(id: int) -> void:
	if is_inside_tree():
		_hide_trap(id)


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
