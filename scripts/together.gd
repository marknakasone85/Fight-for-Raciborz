extends Node
## Playing together. The host decides (straw men, gold); everybody sends where they are 20 times a second and the host
## passes it on. Lives at /root/Town/Together on every computer.

const Person := preload("res://scripts/person.gd")
const Arms := preload("res://scripts/arms.gd")

var town: Node3D
var people := {}          # peer id -> Person (everybody but me)
var _moves := {}          # the host: peer id -> [place, yaw, pitch, arm, pace]
var _here := {}           # the host: friends whose town is built and listening
var _gold := {}           # the host: player's own id -> gold, so it's there when they join again
var _welcomed := false
var _t := 0.0
var _asked := {}          # the host: friend -> when they last said hello (ms)
var _spent := {}          # the host: [who, what] -> [how much is left, when (ms)]
var _hello_t := 0.0


func _ready() -> void:
	Net.player_left.connect(_left)


## 0 for the host, then 1, 2, 3 as friends come: where they stand at first, and the colour of their coat
func seat(id: int) -> int:
	return maxi(0, Net.players.keys().find(id))          # (in the order they came: everybody has the same list)


## What I'm riding, as one number: 0 on foot, 1000 + n a horse, 2000 a wagon, 3000 + n car n
func riding_code() -> int:
	var w: Node3D = town.walker
	return {"": 0, "horse": 1000, "cart": 2000, "car": 3000}[w.ride] + (w.look if w.ride in ["horse", "car"] else 0)


func _me() -> Array:
	var w: Node3D = town.walker
	return [w.global_position, w.rotation.y, w.cam.rotation.x, w.arms.now, w.pace(), riding_code()]


func _physics_process(dt: float) -> void:
	if not Net.is_online():
		return
	_t += dt
	if not multiplayer.is_server() and not _welcomed:          # keep knocking until the host answers
		_hello_t -= dt
		if _hello_t <= 0.0:
			_hello_t = 0.7
			_c_hello.rpc_id(1, town.level.purse.saved() if town.level != null and "purse" in town.level else 0)
	if _t < 0.05:
		return
	_t = 0.0
	if multiplayer.is_server():
		_moves[1] = _me()
		for id: int in _here:
			_s_moves.rpc_id(id, _moves)
		_show(_moves)
	elif _welcomed:
		var m := _me()
		_c_move.rpc_id(1, m[0], m[1], m[2], m[3], m[4], m[5])


func _show(all: Dictionary) -> void:
	var mine := multiplayer.get_unique_id()
	for id: Variant in all:
		if typeof(id) != TYPE_INT or id == mine or typeof(all[id]) != TYPE_ARRAY or all[id].size() != 6 or people.size() > 8 or typeof(all[id][0]) != TYPE_VECTOR3 or not all[id][0].is_finite():
			continue
		var m: Array = all[id]
		if not people.has(id):
			var p := Person.new()
			p.town = town
			p.setup(Net.player_name(id), seat(id))
			add_child(p)
			p.position = m[0]
			people[id] = p
		var q: Person = people[id]
		q.goal = m[0]
		q.yaw = m[1]
		q.pitch = m[2]
		q.pace = m[4]
		q.hold(m[3])
		q.ride(int(m[5]))
	for id: int in people.keys():
		if not all.has(id):
			people[id].queue_free()
			people.erase(id)


## The host: may they do this again already? `most` at once, `each` more every second (a friend's bad Wi-Fi delivers a few seconds' worth together)
func often(who: int, what: String, most: float, each: float) -> bool:
	var now := Time.get_ticks_msec()
	var s: Array = _spent.get([who, what], [most, now])
	var left := minf(most, float(s[0]) + float(now - int(s[1])) * 0.001 * each)
	_spent[[who, what]] = [left - 1.0 if left >= 1.0 else left, now]
	return left >= 1.0


func _left(id: int) -> void:
	if is_inside_tree() and multiplayer.is_server():
		if town.level != null:
			town.level.gone(id)
		for i: int in _drivers.keys():          # the car they were driving is left where they were
			if _drivers[i] == id:
				var m: Array = _moves.get(id, [])
				var s: Node = town.get_node_or_null("Street")
				if s:
					_car_news(0, i, Transform3D(Basis(Vector3.UP, m[1]), m[0]) if not m.is_empty() else s.parked[i]["t"], false)
				_drivers.erase(i)
	_asked.erase(id)
	for k: Array in _spent.keys():
		if k[0] == id:
			_spent.erase(k)
	_moves.erase(id)
	_here.erase(id)
	if people.has(id):
		people[id].queue_free()
		people.erase(id)


## The host: gold for somebody, or (below zero) from them. False if they haven't got it
func pay(who: int, n: int) -> bool:
	if who == 1:
		if town.gold + n < 0:
			return false
		town.earn(n)
		return true
	var pid := Net.player_pid(who)
	var have := int(_gold.get(pid, _purse()))
	if have + n < 0:
		return false
	_gold[pid] = have + n
	_s_gold.rpc_id(who, _gold[pid])
	return true


## Something nice from a shop on the Rynek (rooms.gd): the host takes the gold
func treat(k: String) -> void:
	if Net.is_online() and not multiplayer.is_server():
		_c_treat.rpc_id(1, k)
	elif town.rooms:
		town.rooms.served(k, pay(1, -int(town.rooms.what(k)["price"])))


@rpc("any_peer", "call_remote", "reliable")
func _c_treat(k: String) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	var who := multiplayer.get_remote_sender_id()
	if multiplayer.is_server() and _here.has(who) and town.rooms and not town.rooms.what(k).is_empty():
		_s_treat.rpc_id(who, k, pay(who, -int(town.rooms.what(k)["price"])))


@rpc("authority", "call_remote", "reliable")
func _s_treat(k: String, paid: bool) -> void:
	if not is_inside_tree():                     # (a level that's just been left)
		return
	if town.rooms and not town.rooms.what(k).is_empty():
		town.rooms.served(k, paid)


func _purse() -> int:
	return int(town.level.START_GOLD) if town.level != null else 0


# ---------------------------------------------------------------- today's cars, driven by anybody
var _drivers := {}                   # the host: car -> who's in it


func _cars_known() -> int:
	var s: Node = town.get_node_or_null("Street")
	return s.parked.size() if s else 0


## I've got into car i (on), or left it at t
func car(i: int, t: Transform3D, on: bool) -> void:
	if not Net.is_online():
		return
	if multiplayer.is_server():
		_car_news(1, i, t, on)
	else:
		_c_car.rpc_id(1, i, t, on)


@rpc("any_peer", "call_remote", "reliable")
func _c_car(i: int, t: Transform3D, on: bool) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not _moves.has(id) or i < 0 or i >= _cars_known() or not t.is_finite() or (_drivers.has(i) and _drivers[i] != id):
		return
	var p: Dictionary = town.get_node("Street").parked[i]
	var me: Vector3 = _moves[id][0]
	if on and (me.distance_to(p["t"].origin) > 15.0 or _drivers.values().has(id)):          # (beside it, and one car at a time)
		return
	if not on and (_drivers.get(i, 0) != id or me.distance_to(t.origin) > 40.0):
		return
	if on and not often(id, "car", 12.0, 0.5):
		return
	# (only where it stands and which way it points: a car of any size, on its head or in the sky, isn't one)
	_car_news(id, i, Transform3D(Basis(Vector3.UP, atan2(t.basis.z.x, t.basis.z.z)), t.origin.clamp(Vector3(-town.half, -20, -town.half), Vector3(town.half, 400, town.half))), on)


func _car_news(who: int, i: int, t: Transform3D, on: bool) -> void:
	if on:
		_drivers[i] = who
	else:
		_drivers.erase(i)
	if who != 1:
		_seen_car(i, t, on)
	for id: int in _here:
		if id != who:
			_s_car.rpc_id(id, i, t, on)


@rpc("authority", "call_remote", "reliable")
func _s_car(i: int, t: Transform3D, on: bool) -> void:
	if is_inside_tree() and t.is_finite():
		_seen_car(i, t, on)


func _seen_car(i: int, t: Transform3D, on: bool) -> void:
	var s: Node = town.get_node_or_null("Street")
	if s == null or i < 0 or i >= s.parked.size():
		return
	if on:
		s.take(i)
	else:
		s.leave(i, t)


# ---------------------------------------------------------------- from friends to the host
@rpc("any_peer", "call_remote", "reliable")
func _c_hello(comes_with: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not Net.players.has(id) or Time.get_ticks_msec() - int(_asked.get(id, -9999)) < 2000:          # (they knock until they're answered: once is enough)
		return
	_asked[id] = Time.get_ticks_msec()
	_here[id] = true
	if town.level != null and "purse" in town.level and not _gold.has(Net.player_pid(id)):          # their own money, out of their own profile
		_gold[Net.player_pid(id)] = town.level.purse.begin_with(comes_with)
	var men := []
	for m in town.men:
		men.append([m.hp, m.down])
	_s_welcome.rpc_id(id, int(_gold.get(Net.player_pid(id), _purse())), men)
	Net.settled(id)
	var s: Node = town.get_node_or_null("Street")
	if s:                              # cars somebody has moved, or is driving
		for i in s.parked.size():
			if s.parked[i].has("node") or s.parked[i].get("taken", false):
				_s_car.rpc_id(id, i, s.parked[i]["t"], s.parked[i].get("taken", false))


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _c_move(p: Vector3, yaw: float, pitch: float, arm: int, pace: float, ride: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not p.is_finite() or not is_finite(yaw) or not is_finite(pitch) or not is_finite(pace):
		return
	Net.heard(id)
	_moves[id] = [p.clamp(Vector3(-town.half, -20, -town.half), Vector3(town.half, 400, town.half)), yaw, clampf(pitch, -1.6, 1.6), clampi(arm, 0, Arms.LIST.size() - 1), clampf(pace, 0.0, 30.0), ride if ride in [0, 2000] or (ride >= 1000 and ride < 1005) or (ride >= 3000 and ride < 3000 + _cars_known()) else 0]


## I've used what I'm holding (so the others see it)
func used(arm: int) -> void:
	if town.level != null and (not Net.is_online() or multiplayer.is_server()):          # (whoever's near them hears it: squads.gd)
		town.level.squads.heard(1, arm, town.walker.cam.global_position, -town.walker.cam.global_basis.z)
	if not Net.is_online():
		return
	if multiplayer.is_server():
		_tell_used(1, arm)
	else:
		_c_use.rpc_id(1, arm)


@rpc("any_peer", "call_remote", "unreliable")
func _c_use(arm: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	arm = clampi(arm, 0, Arms.LIST.size() - 1)
	if _here.has(id) and often(id, "use", 40.0, 20.0):
		_tell_used(id, arm)
		if people.has(id):
			people[id].use(arm)
			if town.level != null:
				town.level.squads.heard(id, arm, people[id].global_position + Vector3.UP * 1.6, -people[id].global_basis.z)


func _tell_used(who: int, arm: int) -> void:
	for id: int in _here:
		if id != who:
			_s_use.rpc_id(id, who, arm)


## I've hit straw man n
func strike(n: int, arm: int, from: Vector3) -> void:
	if Net.is_online() and not multiplayer.is_server():
		_c_hit.rpc_id(1, n, arm, from)
		return
	_hit(1, n, arm, from)


@rpc("any_peer", "call_remote", "reliable")
func _c_hit(n: int, arm: int, from: Vector3) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not _moves.has(id) or n < 0 or n >= town.men.size() or arm < -2 or arm == -1 or arm >= Arms.LIST.size() or not from.is_finite():
		return
	if not often(id, "hit", 60.0, 20.0):
		return
	# (they must really be near enough to reach it; two metres' grace for the Wi-Fi)
	if (_moves[id][0] as Vector3).distance_to(town.men[n].global_position) <= (6.0 if arm == -2 else float(Arms.LIST[arm]["reach"]) + 2.5):
		_hit(id, n, arm, from)


func _hit(who: int, n: int, arm: int, from: Vector3) -> void:
	var m: Node3D = town.men[n]
	if m.down:
		return
	var hp: float = m.hp - (150.0 if arm == -2 else float(Arms.LIST[arm]["dmg"]))          # (-2: hit by somebody driving)
	m.show_hit(hp, from)
	for id: int in _here:
		_s_man.rpc_id(id, n, hp, from)
	if hp <= 0.0:
		if who == 1:
			town.earn(1)
		else:
			var pid := Net.player_pid(who)
			_gold[pid] = int(_gold.get(pid, 0)) + 1
			_s_gold.rpc_id(who, _gold[pid])


# ---------------------------------------------------------------- from the host to friends
@rpc("authority", "call_remote", "reliable")
func _s_welcome(gold: int, men: Array) -> void:
	if not is_inside_tree():
		return
	_welcomed = true
	Net.settled(1)
	town.set_gold(gold)
	for i in mini(men.size(), town.men.size()):
		town.men[i].hp = float(men[i][0])


@rpc("authority", "call_remote", "unreliable_ordered")
func _s_moves(all: Dictionary) -> void:
	if is_inside_tree():
		Net.heard(1)
		_show(all)


@rpc("authority", "call_remote", "unreliable")
func _s_use(who: int, arm: int) -> void:
	if is_inside_tree() and people.has(who):
		people[who].use(arm)


@rpc("authority", "call_remote", "reliable")
func _s_man(n: int, hp: float, from: Vector3) -> void:
	if is_inside_tree() and n >= 0 and n < town.men.size():
		town.men[n].show_hit(hp, from)


@rpc("authority", "call_remote", "reliable")
func _s_gold(gold: int) -> void:
	if is_inside_tree():
		town.set_gold(gold)
