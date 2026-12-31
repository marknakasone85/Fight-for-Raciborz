extends Node3D
const Pierogi := preload("res://scripts/pierogi.gd")
const Shot := preload("res://scripts/shot.gd")
const Smith := preload("res://scripts/gunsmith.gd")
const Hands := preload("res://scripts/hands.gd")
const NETTING := 16                 # highground.gd RAIL, era_grom.gd _net
## What you're holding: Polish weapons through the ages. Mouse wheel or Q / E changes, left click uses.
## Every model is made here out of simple shapes. Forward is -Z, the grip is at 0,0,0.

## kind: cut (swings), stab (thrusts), bolt (one slow shot), shot (one shot each click), auto (keeps firing)
const LIST := [
	{"id": "sword", "name": "Knight's sword", "year": 1241, "kind": "cut", "dmg": 45, "reach": 2.3, "every": 0.62, "info": "The sword of the Piast knights who held this castle against the Mongols."},
	{"id": "crossbow", "name": "Crossbow", "year": 1241, "kind": "bolt", "dmg": 110, "reach": 120.0, "every": 2.4, "pierce": true, "info": "Slow, silent, and it goes through mail. One bolt is said to have saved the town."},
	{"id": "szabla", "name": "Szabla", "year": 1648, "kind": "cut", "dmg": 40, "reach": 2.3, "every": 0.42, "info": "The Polish sabre: light, curved and very quick."},
	{"id": "kopia", "name": "Hussar's lance", "year": 1683, "kind": "stab", "dmg": 160, "reach": 5.4, "every": 1.5, "info": "The kopia of the winged hussars, about five metres of hollowed fir."},
	{"id": "kosa", "name": "War scythe", "year": 1794, "kind": "cut", "dmg": 70, "reach": 3.2, "every": 0.95, "info": "A farmer's scythe with the blade set straight. With these they took the cannon at Racławice."},
	{"id": "vis", "name": "Vis wz. 35", "year": 1939, "kind": "shot", "dmg": 34, "reach": 90.0, "every": 0.2, "info": "Designed and made in Radom. One of the best army pistols of its time."},
	{"id": "blyskawica", "name": "Błyskawica", "year": 1944, "kind": "auto", "dmg": 24, "reach": 110.0, "every": 0.1, "info": "\"Lightning\": the submachine gun the Polish underground built in secret workshops."},
	{"id": "grot", "name": "Grot", "year": 2027, "kind": "auto", "dmg": 32, "reach": 300.0, "every": 0.086, "info": "The rifle the Polish army carries today, made in Radom."},
	{"id": "axe", "name": "Woodcutter's axe", "year": 1241, "kind": "cut", "dmg": 50, "reach": 2.1, "every": 0.72, "info": "Every house has one. It opens doors, logs and helmets."},
	{"id": "spear", "name": "Spear", "year": 1241, "kind": "stab", "dmg": 62, "reach": 3.3, "every": 0.9, "info": "The weapon of every town guard: long enough to stop a horse."},
	{"id": "mace", "name": "Mace", "year": 1241, "kind": "cut", "dmg": 62, "reach": 2.0, "every": 0.86, "pierce": true, "info": "Iron on a stick. Armour doesn't help much against it."},
	{"id": "bow", "name": "Hunting bow", "year": 1241, "kind": "bolt", "dmg": 50, "reach": 90.0, "every": 1.15, "info": "Yew from the woods by Obora. Quick, quiet, and good against anybody without armour."},
	{"id": "vis100", "name": "VIS 100", "year": 2026, "kind": "shot", "dmg": 38, "reach": 90.0, "every": 0.22, "info": "The army's pistol today, made in Radom, and named after the Vis of 1935."},
	{"id": "hunting", "name": "Hunting rifle", "year": 2026, "kind": "shot", "dmg": 85, "reach": 300.0, "every": 1.3, "pierce": true, "info": "The hunter's own, with a telescope on it. Slow, and it doesn't miss."},
	{"id": "fireaxe", "name": "Fire axe", "year": 2026, "kind": "cut", "dmg": 55, "reach": 2.2, "every": 0.75, "info": "From the fire station on ul. Wileńska. For doors, mostly."},
	{"id": "ukm", "name": "UKM-2000", "year": 2026, "kind": "auto", "dmg": 30, "reach": 450.0, "every": 0.095, "pierce": true, "info": "The Polish army's machine gun, made in Tarnów."},
	{"id": "nadziak", "name": "Nadziak", "year": 1648, "kind": "cut", "dmg": 58, "reach": 2.1, "every": 0.8, "pierce": true, "info": "The Polish war hammer: a hammer on one side, a spike on the other. It goes through a breastplate."},
	{"id": "hornbow", "name": "Polish horn bow", "year": 1648, "kind": "bolt", "dmg": 62, "reach": 110.0, "every": 1.0, "info": "Short, of horn, wood and sinew, like the Tatars' own. Quicker than any musket, and quiet."},
	{"id": "pistol", "name": "Wheel-lock pistol", "year": 1648, "kind": "shot", "dmg": 80, "reach": 45.0, "every": 4.5, "info": "Wound up with a key; a steel wheel spins on a stone and lights the powder. One shot, then a long wait."},
	{"id": "musket", "name": "Musket", "year": 1648, "kind": "shot", "dmg": 125, "reach": 160.0, "every": 6.5, "pierce": true, "info": "Heavy and slow, and it goes through anything. Aim low, fire, and wait for the smoke to clear."},
	{"id": "koncerz", "name": "Koncerz", "year": 1683, "kind": "stab", "dmg": 78, "reach": 3.2, "every": 0.8, "pierce": true, "info": "The hussar's long thrusting sword, for when the lance is broken. It goes through mail."},
	{"id": "revolver", "name": "Nagant revolver", "year": 1920, "kind": "shot", "dmg": 40, "reach": 60.0, "every": 0.45, "info": "Seven shots, and it works in the mud. Later they made it in Radom too."},
	{"id": "wz29", "name": "Mauser rifle", "year": 1920, "kind": "shot", "dmg": 90, "reach": 280.0, "every": 1.35, "pierce": true, "info": "Taken down from over somebody's fireplace. Poland later made its own, the wz. 29, in Radom."},
	{"id": "wz28", "name": "Light machine gun", "year": 1920, "kind": "auto", "dmg": 28, "reach": 300.0, "every": 0.12, "info": "In 1920 a French Chauchat, with a bad temper. From 1928 Poland made its own, the wz. 28, in Warsaw."},
	{"id": "ur", "name": "wz. 35 \"Ur\"", "year": 1939, "kind": "shot", "dmg": 420, "reach": 320.0, "every": 2.6, "pierce": true, "info": "The secret Polish rifle that went through the armour of a tank. The crates said it was for Uruguay."},
	{"id": "hockey", "name": "Hockey stick", "year": 1981, "kind": "cut", "dmg": 34, "reach": 2.3, "every": 0.6, "info": "From the school gym. Nobody asked for it back."},
	{"id": "fists", "name": "Bare hands", "year": 1981, "kind": "cut", "dmg": 24, "reach": 1.8, "every": 0.38, "info": "All you've got, and there are ten million of you."},
	{"id": "charleville", "name": "Charleville musket", "year": 1777, "kind": "shot", "dmg": 110, "reach": 150.0, "every": 4.6, "pierce": true, "info": "What the French gave the Polish Legions, bayonet and all. Bite the cartridge, ram it down, fire."},
	{"id": "machete", "name": "Machete", "year": 1803, "kind": "cut", "dmg": 52, "reach": 2.2, "every": 0.5, "info": "It was made to cut somebody else's sugar cane. Somebody handed it to you."},
	{"id": "lanca", "name": "Lancer's lance", "year": 1803, "kind": "stab", "dmg": 90, "reach": 4.0, "every": 1.1, "info": "Ash wood, a steel point and a white and red pennant. The Polish lancers made it so feared that every army in Europe copied it. Best from a horse."},
	{"id": "komar", "name": "RPG-76 Komar", "year": 1976, "kind": "shot", "dmg": 470, "reach": 260.0, "every": 5.0, "pierce": true, "blast": 4.5, "info": "Komar means mosquito. A small Polish rocket launcher, for armoured cars and robots."},
	{"id": "mp5", "name": "MP5", "year": 1994, "kind": "auto", "dmg": 27, "reach": 110.0, "every": 0.078, "info": "Quiet, quick and exact, for rooms and corridors. Special units all over the world carried it, GROM too."},
	{"id": "carbine", "name": "Carbine", "year": 2003, "kind": "auto", "dmg": 33, "reach": 280.0, "every": 0.088, "info": "Short enough for a boat, long enough for a valley. The red dot is where it goes."},
	{"id": "ak", "name": "Captured rifle", "year": 2027, "kind": "auto", "dmg": 34, "reach": 240.0, "every": 0.105, "info": "Its last owner won't be needing it. It kicks, it rattles, and it always works."},
]

## Looking down the sights (asked): the right button, or Z to keep it up. y: how high the line of sight is above the grip; z: how far from your eye; zoom; glass: "scope" (the wheel
## makes it stronger, up to "most") or "dot". loose: how far a shot from the hip can go wide, in thousandths of the distance; down the sights it goes where you look.
const SIGHTS := {
	"crossbow": {"y": 0.075, "z": -0.30, "zoom": 1.5, "loose": 9.0}, "bow": {"zoom": 1.4, "loose": 9.0}, "hornbow": {"zoom": 1.4, "loose": 9.0},
	"vis": {"y": 0.057, "z": -0.44, "zoom": 1.35, "loose": 12.0}, "vis100": {"y": 0.057, "z": -0.44, "zoom": 1.35, "loose": 11.0}, "revolver": {"y": 0.054, "z": -0.44, "zoom": 1.35, "loose": 13.0},
	"pistol": {"y": 0.048, "z": -0.42, "zoom": 1.3, "loose": 17.0}, "blyskawica": {"y": 0.066, "z": -0.30, "zoom": 1.45, "loose": 15.0},
	"grot": {"y": 0.10, "z": -0.30, "zoom": 2.5, "loose": 11.0, "glass": "dot"}, "hunting": {"y": 0.072, "z": -0.30, "zoom": 4.0, "loose": 14.0, "glass": "scope", "most": 10.0},
	"ukm": {"y": 0.100, "z": -0.30, "zoom": 1.7, "loose": 16.0}, "wz28": {"y": 0.066, "z": -0.30, "zoom": 1.6, "loose": 16.0}, "wz29": {"y": 0.054, "z": -0.26, "zoom": 1.8, "loose": 13.0},
	"ur": {"y": 0.056, "z": -0.26, "zoom": 1.9, "loose": 15.0}, "musket": {"y": 0.047, "z": -0.26, "zoom": 1.5, "loose": 18.0}, "charleville": {"y": 0.047, "z": -0.26, "zoom": 1.5, "loose": 17.0},
	"komar": {"y": 0.098, "z": -0.30, "zoom": 1.8, "loose": 12.0}, "mp5": {"y": 0.072, "z": -0.30, "zoom": 1.5, "loose": 12.0}, "carbine": {"y": 0.10, "z": -0.30, "zoom": 2.2, "loose": 12.0, "glass": "dot"}, "ak": {"y": 0.075, "z": -0.30, "zoom": 1.5, "loose": 16.0},
}
const IRON := {                   # the post at the front and the notch at the back of each: [where the post is, where the notch is, how high they stand on]
	"vis100": [-0.165, 0.005, 0.046], "revolver": [-0.21, 0.01, 0.043], "pistol": [-0.34, 0.0, 0.034], "blyskawica": [-0.49, 0.05, 0.040], "ukm": [-0.84, -0.08, 0.045],
	"wz28": [-0.88, 0.02, 0.026], "wz29": [-0.84, -0.12, 0.034], "ur": [-1.30, -0.10, 0.036], "musket": [-0.90, -0.10, 0.036], "charleville": [-0.84, -0.10, 0.036], "vis": [-0.170, 0.005, 0.046], "crossbow": [-0.62, 0.10, 0.030],
	"komar": [-0.34, 0.04, 0.026], "mp5": [-0.40, 0.03, 0.045], "ak": [-0.70, -0.02, 0.045]}
## What a weapon can do, for the meters (asked): [name, 0 to 1, in figures] for damage, range and speed
static func meters(w: Dictionary) -> Array:
	var each := 60.0 / float(w["every"])
	return [["damage", clampf(sqrt(float(w["dmg"]) / 300.0), 0.03, 1.0), str(roundi(w["dmg"]))],
		["range", clampf(sqrt(float(w["reach"]) / 480.0), 0.03, 1.0), ("%.1f m" if float(w["reach"]) < 10.0 else "%.0f m") % float(w["reach"])],
		["speed", clampf(sqrt(each / 800.0), 0.03, 1.0), "%d/min" % roundi(each)]]


var aim := 0.0                    # 0 from the hip, 1 looking down the sights
var aim_wish := false             # a test's own player aims with this
var _aim_on := false              # Z: keeps it up without holding the button
var _strong := 1.0                # the wheel, on a telescope

var town: Node3D
var cam: Camera3D
var now := 0
var owned: Array[int] = []        # in a level: only what you have; empty = everything
var busy := 0.0
var firing := false
var _loaded := {}                 # weapon -> when it's ready to fire again
var _models: Array[Node3D] = []
var _hand := Node3D.new()
var _rest := Vector3(0.26, -0.27, -0.52)
var _kick := 0.0
var _flash := OmniLight3D.new()
var _last_bolt: Node3D


func _ready() -> void:
	add_child(_hand)
	_hand.position = _rest
	for w in LIST:
		var m := Node3D.new()
		if Smith.has(w["id"]):                                  # (what you see up close: gunsmith.gd)
			Smith.fine(w["id"], m)
		else:
			call("_make_" + w["id"], m)
			_iron(m, w["id"])
		_glove(m, w["id"])
		m.visible = false
		_hand.add_child(m)
		_models.append(m)
	_flash.light_color = Color(1.0, 0.75, 0.4)
	_flash.omni_range = 9.0
	_flash.light_energy = 0.0
	_flash.position = Vector3(0.2, -0.1, -1.1)
	add_child(_flash)
	take(int(Settings.args.get("arm", "0")))


## Eating a giant pieróg: it comes up in your fist, three bites, gone (pierogi.gd)
var _snack: Node3D
var _snack_mesh: MeshInstance3D
var _snack_t := -1.0
var _bites := 0
func bite() -> void:
	if _snack_t >= 0.0:
		return
	if _snack == null:
		_snack = Node3D.new()
		town.walker.cam.add_child(_snack)                       # (not on the arms: they're put away at a feast)
		_snack_mesh = MeshInstance3D.new()
		_snack_mesh.rotation = Vector3(0.75, 0.25, 0.0)
		_snack_mesh.scale = Vector3.ONE * 0.8
		_snack_mesh.position = Vector3(-0.06, 0.09, -0.05)
		_snack.add_child(_snack_mesh)
		if Hands.there():                                       # in both hands: it's a big one
			for s: float in [1.0, -1.0]:
				_open_hand(_snack, "easy", s, Vector3(-0.06 + 0.205 * s, 0.088, -0.045 - 0.05 * s), Vector3(-0.38 * s, 0.22, -0.90), Vector3(-0.90 * s, 0.42, -0.15), Vector3(-0.06 + 0.40 * s, -0.34, 0.36))
		else:
			_glove(_snack, "fists")
	_snack_t = 0.0
	_bites = 0


func _eating(dt: float) -> void:
	if _snack_t < 0.0:
		return
	_snack_t += dt
	var t := _snack_t
	var up := smoothstep(0.0, 0.35, t) - smoothstep(2.75, 3.1, t)
	var near := 0.0
	for i in 3:
		near = maxf(near, 1.0 - absf(t - 0.85 - i * 0.75) / 0.28)
		if _bites == i and t > 0.85 + i * 0.75:
			_bites += 1
			Sfx.near("eat")
	_snack_mesh.mesh = Pierogi.mesh(_bites)
	_snack.visible = t < 3.1
	_snack.position = Vector3(0.15, lerpf(-0.75, -0.27, up), -0.62) + Vector3(-0.09, 0.10, 0.20) * smoothstep(0.0, 1.0, near)
	_hand.visible = t > 3.1
	if t > 3.1:
		_snack_t = -1.0


## The next one you own, going up or down the list
func change(by: int) -> void:
	if town.level == null and not visible:          # (on a walk your hands are empty until you want something in them)
		take(now)
		return
	if owned.is_empty():
		take(now + by)
	elif town.level == null or town.level.can_fight():
		take(owned[posmod(owned.find(now) + by, owned.size())])


func take(i: int) -> void:
	now = posmod(i, LIST.size())
	_aim_on = false
	_strong = 1.0
	if town.level == null and town.hud and town.walker and town.walker.arms == self:
		visible = true
	for k in _models.size():
		_models[k].visible = k == now
	busy = maxf(0.25, float(int(_loaded.get(now, 0)) - Time.get_ticks_msec()) * 0.001)          # (it went on loading while it was away: asked)
	_cyc = float(LIST[now]["every"])
	_shot_t = busy if busy > 0.25 else 0.0
	_hand.position = _rest + Vector3(0, -0.25, 0)
	if town.hud:
		town.hud.show_arm(LIST[now])
	if town.level != null and is_visible_in_tree() and town.walker and town.walker.arms == self:
		if LIST[now]["kind"] in ["cut", "stab"] and LIST[now]["id"] in ["sword", "szabla", "koncerz", "machete", "kosa"]:
			Sfx.near("draw")                                  # out of its scabbard
		elif LIST[now]["kind"] in ["shot", "auto"]:
			Sfx.near("ready")


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if e.button_index == MOUSE_BUTTON_LEFT:
			firing = e.pressed
			if e.pressed:
				use()
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			if not _stronger(1.0):
				change(-1)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not _stronger(-1.0):
				change(1)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_Q:
			change(-1)
		elif e.physical_keycode == KEY_E:
			change(1)
		elif e.physical_keycode == KEY_Z:
			_aim_on = can_aim() and not _aim_on


# ------------------------------------------------------------------ looking down the sights
func can_aim() -> bool:
	return visible and not (doing and doing.working()) and SIGHTS.has(LIST[now]["id"]) and not town.walker.lying and town.walker.ride in ["", "horse"] and not town.hud.paused() and (town.level == null or (town.level.shop == "" and not town.level.down and not town.level.carrying()))


## On a telescope the wheel brings things nearer; it says whether it did
func _stronger(by: float) -> bool:
	var s: Dictionary = SIGHTS.get(LIST[now]["id"], {})
	if aim < 0.5 or not s.has("most"):
		return false
	_strong = clampf(_strong * (1.25 if by > 0.0 else 0.8), 1.0, float(s["most"]) / float(s["zoom"]))
	return true


func power() -> float:
	return float(SIGHTS.get(LIST[now]["id"], {}).get("zoom", 1.0)) * _strong


## What's drawn over the screen (sights.gd)
func glass() -> String:
	return str(SIGHTS.get(LIST[now]["id"], {}).get("glass", "")) if aim > 0.8 and visible else ""


## How much slower the mouse turns you
func slow() -> float:
	return tan(deg_to_rad(cam.fov * 0.5)) / tan(deg_to_rad(Settings.fov * 0.5)) if cam else 1.0


func _aiming(dt: float) -> void:
	if not can_aim():
		_aim_on = false
	var want := can_aim() and (aim_wish or _aim_on or (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED))
	aim = move_toward(aim, 1.0 if want else 0.0, dt * 6.0)
	var k := smoothstep(0.0, 1.0, aim)
	cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(Settings.fov * 0.5)) / lerpf(1.0, power(), k)))
	if _models.size() > now and _snack_t < 0.0:
		_hand.visible = glass() == "" and not (doing and doing.working())


## How far this shot goes wide. A test's own player shoots straight, so that what it measures is the level and not its luck
func _wide(w: Dictionary) -> Vector3:
	var fwd := -cam.global_basis.z
	if Settings.has_arg("test") and not aim_wish and not Settings.has_arg("loose"):
		return fwd
	var s: Dictionary = SIGHTS.get(w["id"], {})
	var loose := float(s.get("loose", 0.0)) * 0.001 * (1.5 if town.walker.pace() > 4.0 else 1.0)
	loose = lerpf(loose, 0.0015 if w["kind"] == "auto" else 0.0, smoothstep(0.5, 1.0, aim))
	var o := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * loose
	return (fwd + cam.global_basis.x * o.x + cam.global_basis.y * o.y).normalized()


## A post at the front and a notch at the back, their tops in one line
func _iron(m: Node3D, id: String) -> void:
	if not IRON.has(id):
		return
	var q: Array = IRON[id]
	var y: float = SIGHTS[id]["y"]
	var foot: float = q[2]
	var wide := 0.0068 * absf(float(q[0]) + float(SIGHTS[id]["z"]))                    # (as wide to the eye on a long barrel as on a short one)
	_part(m, "box", Vector3(wide, y - foot, 0.004), Vector3(0, (y + foot) * 0.5, q[0]), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(wide * 0.8, 0.0035 * absf(float(q[0]) + float(SIGHTS[id]["z"])), 0.002), Vector3(0, y - 0.0018 * absf(float(q[0]) + float(SIGHTS[id]["z"])), float(q[0]) + 0.003), Vector3.ZERO, "white")
	for s: float in [-1.0, 1.0]:
		_part(m, "box", Vector3(0.0055, y - foot, 0.005), Vector3(0.0072 * s, (y + foot) * 0.5, q[1]), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.0199, maxf(0.002, y - foot - 0.007), 0.005), Vector3(0, foot + (y - foot - 0.007) * 0.5, q[1]), Vector3.ZERO, "dark")


var doing: Node3D                 # your hands at a task (doing.gd), made the first time you work at one
func work(what: String, seconds: float) -> void:
	if what == "":
		if doing:
			doing.stop()
		return
	if doing == null:
		doing = preload("res://scripts/doing.gd").new()
		doing.arms = self
		town.walker.cam.add_child(doing)
	doing.start(what, seconds)


func _process(dt: float) -> void:
	_eating(dt)
	_aiming(dt)
	busy = maxf(0.0, busy - dt)
	_shot_t = minf(maxf(0.0, _shot_t - dt), busy)
	if firing and LIST[now]["kind"] == "auto":
		use()
	_kick = lerpf(_kick, 0.0, minf(1.0, dt * 14.0))
	_flash.light_energy = lerpf(_flash.light_energy, 0.0, minf(1.0, dt * 30.0))
	var sway := Vector3(sin(town.walker.steps()) * 0.012, absf(cos(town.walker.steps())) * 0.010, 0.0) * minf(1.0, town.walker.pace() / 3.0)
	if town.level != null:                 # held across you to keep them off
		_hand.rotation.z = lerpf(_hand.rotation.z, 1.0 if town.level.blocking else 0.0, minf(1.0, dt * 12.0))
	var s: Dictionary = SIGHTS.get(LIST[now]["id"], {})
	var at := _rest + (Vector3(-0.2, 0.12, 0.05) if town.level != null and town.level.blocking else Vector3.ZERO) + sway
	if aim > 0.0:
		at = at.lerp(Vector3(0, -float(s["y"]), s["z"]) if s.has("y") else _rest + Vector3(-0.10, 0.04, 0.0), smoothstep(0.0, 1.0, aim))
	var m: Node3D = _models[now]
	var l: Node3D = m.get_node_or_null("left")
	if l:                                                     # (a lance on horseback: the other hand has the reins, saddle.gd)
		l.visible = two_handed() or town.walker.ride != "horse"
	if m.has_meta("bow"):
		_draw_bow(m)
	elif m.has_meta("stock"):                                 # (down the sights the hand comes round the stock, out of your eyes' way)
		var h: Node3D = m.get_node("right")
		var ax: Vector3 = m.get_meta("stock")
		var g: Vector3 = m.get_meta("grip")
		var b := Basis(ax, 1.30 * smoothstep(0.0, 1.0, aim))
		h.transform = Transform3D(b, g - b * g + Vector3(0.004, -0.022, 0.030) * aim)
		m.transform = Transform3D()
		if m.has_node("action"):
			_work_bolt(m, h, g)
		elif m.has_node("rod"):
			_ram(m, h, g)
	_hand.position = _hand.position.lerp(at + Vector3(0, _kick * lerpf(0.02, 0.004, aim), _kick * lerpf(0.07, 0.035, aim)), minf(1.0, dt * lerpf(12.0, 26.0, aim)))


var _cyc := 1.0                       # how long that takes in all (less once it's been made better)
var _shot_t := 0.0                    # how long the weapon still loads after a shot (and only then: "busy" is also said for other reasons)
func _since() -> float:
	return clampf(1.0 - _shot_t / _cyc, 0.0, 1.0) if _shot_t > 0.0 else 1.0


## Up, back, forward, down: the hand goes to the bolt after each shot
func _work_bolt(m: Node3D, h: Node3D, g: Vector3) -> void:
	var a: Node3D = m.get_node("action")
	var k := _since()
	var up := smoothstep(0.24, 0.34, k) - smoothstep(0.68, 0.78, k)
	var back := smoothstep(0.35, 0.47, k) - smoothstep(0.52, 0.66, k)
	a.rotation.z = 1.15 * up
	a.position.z = 0.082 * back
	var on := smoothstep(0.12, 0.24, k) - smoothstep(0.78, 0.96, k)
	if on > 0.0:
		var knob := a.transform * Vector3(0.050, -0.045, 0.012)
		h.position += (knob + Vector3(0.012, -0.010, 0.046) - g) * on
		m.rotation = Vector3(0.05 * back, 0, 0.10 * up) * on       # (it moves in your hands)
		m.position = Vector3(0.0, -0.018, 0.010) * up


## Powder and ball: the musket goes down with its muzzle up, the ramrod out, three times down the barrel, and home
func _ram(m: Node3D, h: Node3D, g: Vector3) -> void:
	var r: Node3D = m.get_node("rod")
	var k := _since()
	var low := smoothstep(0.08, 0.22, k) - smoothstep(0.82, 0.96, k)
	var home := Vector3(0, -0.012, -0.560)
	var y: float = m.get_meta("bore")
	r.position = home
	if m.has_node("reach"):
		m.get_node("reach").visible = false
	if low <= 0.0:
		return
	m.rotation = Vector3(0.92, 0.10, 0.10) * low
	m.position = Vector3(-0.10, -0.40, 0.08) * low
	var out := smoothstep(0.28, 0.38, k) - smoothstep(0.72, 0.80, k)
	var stroke := 0.0
	if k > 0.38 and k < 0.72:
		stroke = 0.5 - 0.5 * cos(TAU * 3.0 * (k - 0.38) / 0.34)
	var over := Vector3(0, y, -1.240 + 0.40 * stroke)
	r.position = home.lerp(over, out)
	var hold := smoothstep(0.18, 0.28, k) - smoothstep(0.80, 0.90, k)
	var to := g + (r.position + Vector3(0.0, 0.0, -0.22) - g) * hold
	var b := Basis(Vector3.RIGHT, -0.62 * hold)
	h.transform = Transform3D(b, to - b * g) * h.transform
	if not m.has_node("reach"):                             # so far away you see the whole arm, up to the shoulder
		var u := MeshInstance3D.new()
		u.name = "reach"
		u.mesh = Hands.upper(_worn()[0])
		m.add_child(u)
	var e: Vector3 = h.transform * (m.get_meta("elbow") as Vector3)
	var from := m.global_transform.affine_inverse() * (cam.global_transform * Vector3(0.36, -0.50, 0.18))
	var arm: Node3D = m.get_node("reach")
	arm.visible = true
	arm.transform = Hands.between(from, e + (e - from).normalized() * 0.02)


## The bow in your hands: half drawn at the hip, all the way at your cheek; after a shot the right hand goes for the next arrow, lays it on and draws again
func _draw_bow(m: Node3D) -> void:
	var h: Node3D = m.get_node_or_null("right")
	var k := _since()
	var full := lerpf(0.42, 1.0, smoothstep(0.0, 1.0, aim))
	var d := full * smoothstep(0.72, 1.0, k)
	var away := smoothstep(0.02, 0.30, k) - smoothstep(0.45, 0.70, k)          # down to the quiver and back
	if k < 0.12:                                              # the string sings
		d = 0.05 * sin(k * 400.0) * (1.0 - k / 0.12)
	var at: Vector3 = Smith.draw(m, d)
	m.get_node("bolt").visible = k > 0.44
	var loose := smoothstep(0.0, 0.04, k) * (1.0 - smoothstep(0.3, 0.7, k)) * 0.5
	var back: Vector3 = Vector3(0.24, -0.30, 0.10) * away + Vector3(0.02, 0, 0.16) * loose * (1.0 - away)
	if h:
		h.position = at + back
		h.rotation = Vector3(-0.5 * away, 0, 0)
	if k > 0.44 and k < 0.72:
		m.get_node("bolt").position += back


func use() -> void:
	if town.level != null and town.level.shop != "":          # a click closes the stall and gets on with it
		town.level.shop = ""
	if busy > 0.0 or not visible or (town.level != null and not town.level.can_fight()):
		return
	if doing and doing.working():                             # (the tool down, the weapon up: the next click shoots)
		doing.interrupt()
		busy = 0.22
		return
	var w: Dictionary = town.level.tuned(now, town.level.kit) if town.level != null else LIST[now]          # (as good as you've had it made)
	if town.level != null and not town.level.has_shot(now):
		busy = 0.6
		return
	busy = w["every"]
	_loaded[now] = Time.get_ticks_msec() + int(busy * 1000.0)
	_shot_t = busy
	_cyc = busy
	town.together.used(now)
	match w["kind"]:
		"cut":
			var side := 1.0 if randf() < 0.5 else -1.0
			if town.level != null:
				town.level.sound("swing", cam.global_position)
			var t := create_tween()
			var e: float = w["every"]
			t.tween_property(_hand, "rotation", Vector3(0.55, -0.7 * side, 0.5 * side), e * 0.22).set_ease(Tween.EASE_OUT)
			t.tween_property(_hand, "rotation", Vector3(-0.75, 1.0 * side, -0.9 * side), e * 0.24).set_trans(Tween.TRANS_QUAD)
			t.tween_callback(_strike.bind(w))
			t.tween_property(_hand, "rotation", Vector3.ZERO, e * 0.42).set_ease(Tween.EASE_OUT)
		"stab":
			var t := create_tween()
			t.tween_property(_hand, "position", _rest + Vector3(0, 0, 0.35), 0.28).set_ease(Tween.EASE_OUT)
			t.tween_property(_hand, "position", _rest + Vector3(-0.1, 0.05, -1.1), 0.12)
			t.tween_callback(_strike.bind(w))
		_:
			if town.level != null:
				town.level.sound(bang(w), cam.global_position)
				if w["id"] in ["musket", "charleville", "pistol"]:                # black powder: a cloud you can't see through
					town.level.puff(cam.global_transform * Vector3(0.25, -0.1, -1.6), Color(0.88, 0.88, 0.86), 16 if w["id"] != "pistol" else 9)
			_shoot(w)


func _ray(reach: float, way: Vector3) -> Dictionary:
	var a := cam.global_position
	var q := PhysicsRayQueryParameters3D.create(a, a + way * reach)
	q.exclude = [town.walker.get_rid()]
	q.collision_mask = 0xFFFFFFFF & ~NETTING                 # (up a tower: the netting that keeps you from falling isn't there for bullets; until December 2026 they stuck in it)
	return get_world_3d().direct_space_state.intersect_ray(q)


## Swords and lances: whatever is in front of you and near enough, the best-placed first (the way Fog Apocalypse's
## knife picks), aimed at the middle of them, and never through a wall or the shut gate
func _strike(w: Dictionary) -> void:
	var a := cam.global_position
	var fwd := -cam.global_basis.z
	var found := []
	for d in get_tree().get_nodes_in_group("target"):
		var mid: Vector3 = d.heart() if d.has_method("heart") else d.global_position + Vector3.UP * 1.2
		var to: Vector3 = mid - a
		var flat := Vector2(to.x, to.z).length()
		var ok: bool = flat < float(w["reach"]) + 0.45 and absf(to.y) < 2.2 and fwd.dot(to.normalized()) > (0.86 if w["kind"] == "stab" else 0.55)
		if ok and town.level != null and not town.level.sees(a, mid):
			ok = false
		if ok:
			found.append([fwd.dot(to.normalized()) * 2.0 - flat * 0.25, d])
	found.sort_custom(func(p: Array, q: Array) -> bool: return p[0] > q[0])
	for i in mini(found.size(), 1 if w["kind"] == "stab" else 3):
		found[i][1].hit(int(w.get("i", LIST.find(w))), fwd)
	if found.size() > 0 and town.level != null:
		var t := create_tween()                   # the blade stops in them for a moment
		t.tween_property(_hand, "position", _hand.position, 0.06)
		town.walker.shake(0.12 if w["id"] in ["mace", "axe"] else 0.05)


## What it sounds like
static func bang(w: Dictionary) -> String:
	var one: String = {"wz29": "mosin", "blyskawica": "ppsh", "mp5": "smg", "ak": "ak"}.get(w["id"], "")
	if one != "":
		return one
	return "rocket" if w.has("blast") else {"bolt": "twang", "shot": "musket" if w["id"] in ["musket", "charleville", "pistol"] else ("pistol" if w["id"] in ["vis", "vis100", "revolver"] else "rifle"), "auto": "mg" if w["id"] in ["ukm", "wz28"] else "rifle"}.get(w["kind"], "swing")


func _shoot(w: Dictionary) -> void:
	_kick = 1.0
	var way := _wide(w)
	var r := _ray(w["reach"], way)
	var muzzle := cam.global_transform * Vector3(0.2, -0.16, -1.0).lerp(Vector3(0, -0.10, -1.0), aim)
	var end: Vector3 = r["position"] if r else cam.global_position + way * float(w["reach"])
	if w["kind"] == "bolt":
		var b := _part(null, "cyl", Vector3(0.012, 0.42, 0.012), Vector3.ZERO, Vector3.ZERO, "wood")
		town.add_child(b)
		_last_bolt = b
		b.global_position = muzzle
		if muzzle.distance_to(end) > 0.3:
			b.look_at(end, Vector3.UP if absf((end - muzzle).normalized().y) < 0.95 else Vector3.RIGHT)
			b.rotate_object_local(Vector3.RIGHT, -PI / 2)
		var t := create_tween()
		t.tween_property(b, "global_position", end, clampf(muzzle.distance_to(end) / 90.0, 0.02, 1.4))
		t.tween_callback(_land.bind(r, w))
		town.get_tree().create_timer(20.0).timeout.connect(b.queue_free)
		_models[now].get_node("bolt").visible = false
		get_tree().create_timer(float(w["every"]) * 0.7).timeout.connect(_reloaded.bind(now))
	elif w.has("blast"):                                 # a rocket: you see it go, and what it does it does when it gets there
		_flash.light_energy = 3.0
		var head: Node3D = _models[now].get_node_or_null("head")
		if head:
			head.visible = false
			get_tree().create_timer(float(w["every"]) * 0.7).timeout.connect(func() -> void: head.visible = true)
		Shot.fire(town, muzzle, end, {"rocket": true, "hit": not r.is_empty(), "normal": r.get("normal", Vector3.UP), "flash": 1.1, "col": Color(1.0, 0.62, 0.25)})
		town.walker.shake(0.25)
		get_tree().create_timer(muzzle.distance_to(end) / Shot.ROCKET, false).timeout.connect(_rocket.bind(r, w, end))
	else:
		_flash.light_energy = 2.2
		var o: Object = r["collider"] if r else null
		var tip := cam.global_transform * Vector3(lerpf(0.14, 0.0, aim), lerpf(-0.10, -0.07, aim), {"pistol": -0.75, "vis": -0.7, "vis100": -0.7, "revolver": -0.7}.get(w["id"], -1.25))
		Shot.fire(town, tip, end, {"hit": not r.is_empty(), "normal": r.get("normal", Vector3.UP), "body": is_instance_valid(o) and o.has_method("hit") and not _iron_one(o), "metal": is_instance_valid(o) and _iron_one(o), "flash": 0.42 if w["kind"] == "auto" else 0.6})
		if town.fx != null and town.year > 1900:              # the empty case
			town.fx.brass(cam.global_transform * Vector3(lerpf(0.16, 0.05, aim), lerpf(-0.12, -0.10, aim), -0.55), cam.global_basis.x, town.walker.global_position.y + 0.02)
			if w["kind"] == "shot" and float(w["every"]) > 0.9:          # (the bolt, back and home again)
				get_tree().create_timer(0.32, false).timeout.connect(func() -> void: Sfx.near("reload"))
			if randf() < 0.4:
				get_tree().create_timer(randf_range(0.42, 0.6), false).timeout.connect(func() -> void: Sfx.near("case"))
		_land(r, w)


## Something made of iron: sparks, not dust
func _iron_one(o: Object) -> bool:
	return "kind" in o and str(o.kind) in ["ram", "scout", "drone", "robot", "armcar", "tank", "hydrant", "fieldgun"]


func _rocket(r: Dictionary, w: Dictionary, end: Vector3) -> void:
	if not is_inside_tree() or r.is_empty():
		return
	var o: Variant = r["collider"]                         # (whoever it was may be gone by now)
	var hit_one: bool = is_instance_valid(o) and o.has_method("hit")
	if hit_one:
		o.hit(int(w.get("i", LIST.find(w))), (end - cam.global_position).normalized(), r["position"])
	if town.level != null:
		town.level.rocket(int(w["i"]), end - (end - cam.global_position).normalized() * 0.4, int(o.id) if hit_one and "id" in o else 0)
	else:
		Sfx.at("blast", end)


func _reloaded(i: int) -> void:
	_models[i].get_node("bolt").visible = true


func _land(r: Dictionary, w: Dictionary) -> void:
	if r.is_empty():
		return
	var o: Object = r["collider"]
	if is_instance_valid(o) and o.has_method("hit"):
		o.hit(int(w.get("i", LIST.find(w))), -cam.global_basis.z, r["position"])
		if w["kind"] == "bolt" and o.get("folk") != null and _last_bolt != null and is_instance_valid(_last_bolt):
			_last_bolt.reparent(o.folk)                   # it stays in them
	elif w["kind"] == "bolt" and town.level != null:
		town.level.puff(r["position"], Color(0.80, 0.83, 0.88), 6)
	elif w["kind"] != "bolt" and w["kind"] != "shot" and w["kind"] != "auto":          # (a bullet's dust is Shot's)
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.emitting = true
		p.amount = 9
		p.lifetime = 0.5
		p.explosiveness = 1.0
		p.direction = r["normal"]
		p.initial_velocity_min = 1.0
		p.initial_velocity_max = 3.0
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * 0.035
		bm.material = _mat("stone")
		p.mesh = bm
		town.add_child(p)
		p.global_position = r["position"]
		get_tree().create_timer(1.0).timeout.connect(p.queue_free)


# ------------------------------------------------------------------ making the models
## Just the weapon, without a hand: for other people to hold
static func held(id: String) -> Node3D:
	var a: Node3D = load("res://scripts/arms.gd").new()
	var m := Node3D.new()
	a.call("_make_" + id, m)
	a._hand.free()
	a._flash.free()
	a.free()
	return m


## Every weapon's materials, once for everybody (weapon.gdshader): [colour, how rough, how much metal, what it is: 1 wood, 2 metal, 3 leather and cloth]
const STUFF := {"steel": [Color(0.56, 0.57, 0.58), 0.38, 0.80, 2], "dark": [Color(0.090, 0.093, 0.100), 0.40, 0.62, 2], "wood": [Color(0.36, 0.21, 0.11), 0.52, 0.0, 1],
	"ash": [Color(0.58, 0.43, 0.26), 0.62, 0.0, 1], "leather": [Color(0.19, 0.10, 0.055), 0.72, 0.0, 3], "brass": [Color(0.80, 0.58, 0.24), 0.28, 0.9, 2], "tan": [Color(0.38, 0.33, 0.23), 0.62, 0.05, 0],
	"red": [Color(0.72, 0.05, 0.09), 0.85, 0.0, 3], "white": [Color(0.9, 0.9, 0.88), 0.85, 0.0, 3], "cord": [Color(0.75, 0.68, 0.52), 0.9, 0.0, 3], "paper": [Color(0.62, 0.60, 0.53), 0.9, 0.0, 3], "stone": [Color(0.55, 0.52, 0.47), 0.95, 0.0, 0], "olive": [Color(0.20, 0.23, 0.12), 0.62, 0.1, 0],
	"skin": [Color(0.72, 0.52, 0.42), 0.6, 0.0, 0], "sleeve": [Color(0.20, 0.23, 0.20), 0.95, 0.0, 3]}
static var _mats := {}
static func _mat(k: String) -> Material:
	if _mats.has(k):
		return _mats[k]
	if k == "trace":                                         # red-hot, and other things that glow by themselves
		var t := StandardMaterial3D.new()
		t.albedo_color = Color(1.0, 0.85, 0.5)
		t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[k] = t
		return t
	var d: Array = STUFF[k]
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/weapon.gdshader")
	m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
	m.set_shader_parameter("colour", Vector3(d[0].r, d[0].g, d[0].b))
	m.set_shader_parameter("rough", d[1])
	m.set_shader_parameter("metal", d[2])
	m.set_shader_parameter("kind", d[3])
	_mats[k] = m
	return m


## A box with its edges taken off, so that they catch the light. Boxes thinner than a few millimetres stay as they are.
static var _boxes := {}
static func bevelled(size: Vector3) -> Mesh:
	var key := size.snappedf(0.0002)
	if _boxes.has(key):
		return _boxes[key]
	var c := minf(0.0055, minf(size.x, minf(size.y, size.z)) * 0.17)
	if c < 0.0009:
		var b := BoxMesh.new()
		b.size = size
		_boxes[key] = b
		return b
	var h := size * 0.5
	var i := h - Vector3.ONE * c
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(p: Array) -> void:
		var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
		if n.dot(p[0] + p[2]) < 0.0:                      # (always looking out)
			p = [p[0], p[3], p[2], p[1]]
			n = -n
		st.set_normal(n)
		for k: int in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(p[k])
	for ax in 3:
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		for s: float in [-1.0, 1.0]:
			var p := []
			for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var w := Vector3.ZERO
				w[ax] = h[ax] * s
				w[u] = i[u] * q[0]
				w[v] = i[v] * q[1]
				p.append(w)
			quad.call(p)
		for s: float in [-1.0, 1.0]:                          # the twelve edges
			for t: float in [-1.0, 1.0]:
				var a := Vector3.ZERO
				a[ax] = h[ax] * s
				a[u] = i[u] * t
				var b := Vector3.ZERO
				b[ax] = i[ax] * s
				b[u] = h[u] * t
				var d := Vector3.ZERO
				d[v] = i[v]
				quad.call([a - d, a + d, b + d, b - d])
	for sx: float in [-1.0, 1.0]:                             # and the eight corners
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var a := Vector3(h.x * sx, i.y * sy, i.z * sz)
				var b := Vector3(i.x * sx, h.y * sy, i.z * sz)
				var d := Vector3(i.x * sx, i.y * sy, h.z * sz)
				st.set_normal(Vector3(sx, sy, sz).normalized())
				for q: Vector3 in ([a, b, d] if sx * sy * sz < 0.0 else [a, d, b]):
					st.add_vertex(q)
	_boxes[key] = st.commit()
	return _boxes[key]


## shape: box, cyl (radius, length, radius at the top), ball. Cylinders lie along Y until turned.
func _part(to: Node3D, shape: String, size: Vector3, at: Vector3, turn: Vector3, mat: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	match shape:
		"box":
			mi.mesh = bevelled(size)
		"cyl":
			var c := CylinderMesh.new()
			c.bottom_radius = size.x
			c.height = size.y
			c.top_radius = size.z
			c.radial_segments = 18
			c.rings = 1
			mi.mesh = c
		"ball":
			var s := SphereMesh.new()
			s.radius = size.x
			s.height = size.y * 2.0
			mi.mesh = s
			mi.scale.z = size.z / size.x
	mi.material_override = _mat(mat)
	mi.position = at
	mi.rotation = turn
	if to:
		to.add_child(mi)
	return mi


const TWO := ["crossbow", "blyskawica", "grot", "kosa", "kopia", "lanca", "spear", "bow", "hunting", "ukm", "musket", "charleville", "hornbow", "wz29", "wz28", "ur", "komar", "ak", "mp5", "carbine"]
func two_handed() -> bool:
	return LIST[now]["id"] in TWO and not (LIST[now]["id"] in ["kopia", "lanca", "spear"] and town.walker.ride == "horse")


const GRIPPED := ["vis", "blyskawica", "grot", "crossbow", "vis100", "hunting", "ukm", "musket", "charleville", "pistol", "wz29", "wz28", "ur", "revolver", "komar", "ak", "mp5", "carbine"]          # a finger on the trigger
func _glove(m: Node3D, id: String) -> void:
	if id == "fists" and Hands.there():                      # both of them up, as you'd stand to box
		for s: float in [1.0, -1.0]:
			var g := Vector3(-0.02, 0.02, -0.02) if s > 0.0 else Vector3(-0.32, 0.0, -0.10)
			var elbow := g + Vector3(0.10 * s, -0.30, 0.30)
			var y := Vector3(-0.30 * s, 0.86, 0.10).normalized()          # the thumb's end up, the palm inwards
			var x := Vector3(s * 0.90, 0.20, 0.42)
			if s < 0.0:
				x = Vector3(-0.90, 0.20, 0.42)
			x = (x - y * x.dot(y)).normalized()
			var f := MeshInstance3D.new()
			f.transform = Transform3D(Basis(x, y, x.cross(y)), g)
			m.add_child(f)
			var wrist := f.transform * Hands.wrist("clench", s)
			f.mesh = Hands.real("clench", s, _worn()[1], f.transform.basis.inverse() * (elbow - wrist))
			var a := MeshInstance3D.new()
			a.mesh = Hands.sleeve(_worn()[0], _worn()[1], false)
			a.transform = Hands.between(elbow, wrist - (elbow - wrist).normalized() * 0.012)
			m.add_child(a)
		return
	var two := id in TWO
	for k in (2 if two else 1):
		var g := Vector3(0, -0.01, 0.0) if k == 0 else Vector3(-0.02, -0.05, {"crossbow": -0.42, "blyskawica": -0.34, "grot": -0.40, "kosa": -0.55, "kopia": -0.5, "lanca": -0.5, "spear": -0.55, "bow": -0.42, "hunting": -0.40, "ukm": -0.45, "musket": -0.42, "charleville": -0.42, "hornbow": -0.42, "wz29": -0.40, "wz28": -0.42, "komar": -0.30, "ak": -0.40, "mp5": -0.30, "carbine": -0.36, "ur": -0.45}[id])
		if id in ["vis", "blyskawica", "grot", "crossbow", "vis100", "hunting", "ukm", "musket", "charleville", "pistol", "wz29", "wz28", "ur", "revolver", "komar", "ak", "mp5", "carbine"] and k == 0:
			g = Vector3(0, -0.075, 0.03)
		if k == 0 and id in ["kopia", "lanca"]:
			g = Vector3(0.02, 0.03, 0)                            # (where the shaft is)
		var blade := id in ["sword", "szabla", "machete", "axe", "mace", "nadziak", "koncerz", "hockey", "baton"]
		var pole := id in ["spear", "kopia", "lanca", "kosa"]
		var bow := id in ["bow", "hornbow"]
		var straight := k == 0 and Smith.has(id) and id in ["wz29", "hunting", "musket", "charleville", "ur", "crossbow"]          # (no pistol grip: you hold the stock behind the lock)
		if straight:
			g = Vector3(0, -0.040, 0.082) if id != "crossbow" else Vector3(0, -0.038, 0.085)
		var up := Vector3(0, 0.80, -0.60) if straight else Vector3(0, 0.81, -0.58) if blade else (Vector3(0, 0.2, -0.98) if pole else Vector3(0, 0.98, -0.2))          # along the handle, the thumb's end
		var palm := Vector3(1, 0, 0) if blade or pole or straight else Vector3(0.80, 0.0, 0.60)                                                 # which side of it the palm's on
		if k == 1 and not bow:                                   # the other hand holds it from below
			up = Vector3(0, 0.05, -1.0)
			palm = Vector3(-0.42, -0.90, 0.0)
		elif k == 1:
			palm = Vector3(-0.75, 0.0, 0.66)
		if k == 1:                                               # and round it, not beside it
			var tip: Vector3 = {"spear": Vector3(0.06, 0.06, 0), "kopia": Vector3(0.035, 0.045, 0), "lanca": Vector3(0.035, 0.045, 0), "kosa": Vector3(0.50, 0.30, 0)}.get(id, Vector3.ZERO)
			g = Basis.from_euler(tip) * Vector3(0, 0, g.z) + (Vector3(0.02, 0.03, 0) if id in ["kopia", "lanca"] else Vector3.ZERO)
			up = Basis.from_euler(tip) * up
			if bow:
				g = Vector3(-0.10, 0.02, -0.42)
				up = Vector3(sin(0.35), cos(0.35), 0)
			elif not pole:
				g.y = {"komar": 0.02, "blyskawica": 0.02, "ukm": 0.028}.get(id, 0.002)
		up = up.normalized()
		palm = (palm - up * palm.dot(up)).normalized()
		if Hands.there() and (straight or pole):                 # (a round handle: the hand goes round it until the wrist points at the elbow)
			var to := (Vector3(0.13, -0.24, 0.36) if k == 0 else Vector3(-0.42, -0.50, 0.60)).normalized()
			var best := -9.0
			var p0 := palm
			for i in (range(8, 20) if straight else range(37)):          # (on a stock the palm stays on the right, the thumb over the top)
				var p1 := p0.rotated(up, (i - 18) * PI / 24.0)
				var a1: Vector3 = Basis(p1, up, p1.cross(up)) * (Hands.arm(Hands.pose(0.017, straight), 1.0 if k == 0 else -1.0))
				var s1 := a1.dot(to) - 0.0006 * absf(i - 18)
				if s1 > best:
					best = s1
					palm = p1
		if Hands.there() and bow and k == 0 and m.has_meta("bow"):          # two fingers and the thumb on the string
			_on_string(m)
			continue
		var into := Node3D.new()
		into.name = "right" if k == 0 else "left"
		m.add_child(into)
		if straight:
			m.set_meta("stock", up)
			m.set_meta("grip", g)
		var side := 1.0 if k == 0 else -1.0
		var thick: float = 0.026 if id == "kopia" and k == 0 else 0.017 if k == 0 or bow or pole else {"komar": 0.036, "blyskawica": 0.021}.get(id, 0.026)
		var f := MeshInstance3D.new()
		f.transform = Transform3D(Basis(palm, up, palm.cross(up)), g)
		into.add_child(f)
		var wrist := g + palm * 0.030 - up * 0.030
		var elbow := g + (Vector3(0.13, -0.24, 0.36) if k == 0 else Vector3(-0.21, -0.25, 0.30) * (2.0 if pole else 1.0))
		var real := Hands.there()
		if real:
			var which := Hands.pose(thick, k == 0 and id in GRIPPED)
			wrist = f.transform * Hands.wrist(which, side)
			f.mesh = Hands.real(which, side, _worn()[1], f.transform.basis.inverse() * (elbow - wrist))
			wrist += (elbow - wrist).normalized() * 0.004
		else:
			f.mesh = Hands.fist(side, _worn()[1], thick)
			wrist += (elbow - wrist).normalized() * 0.012
		var a := MeshInstance3D.new()
		a.mesh = Hands.sleeve(_worn()[0], _worn()[1], not real)
		a.transform = Hands.between(elbow, wrist)
		into.add_child(a)
		if straight:
			m.set_meta("elbow", elbow)


## An open hand somewhere, with its arm: where the fingers point, where the palm looks, where the elbow is
func _open_hand(m: Node3D, which: String, s: float, at: Vector3, fingers: Vector3, palm: Vector3, elbow: Vector3) -> void:
	var z := -fingers.normalized() * s
	var x := -palm
	x = (x - z * x.dot(z)).normalized()
	var f := MeshInstance3D.new()
	f.transform = Transform3D(Basis(x, z.cross(x), z), at)
	m.add_child(f)
	var wrist := f.transform * Hands.wrist(which, s)
	f.mesh = Hands.real(which, s, _worn()[1], f.transform.basis.inverse() * (elbow - wrist))
	var a := MeshInstance3D.new()
	a.mesh = Hands.sleeve(_worn()[0], _worn()[1], false)
	a.transform = Hands.between(elbow, wrist - (elbow - wrist).normalized() * 0.02)
	m.add_child(a)


func _on_string(m: Node3D) -> void:
	var h := Node3D.new()
	h.name = "right"
	m.add_child(h)
	var z := Vector3(0.42, 0.10, 0.90).normalized()          # the fingers point away from you and to the left, the palm looks at your cheek
	var x := Vector3(0.86, 0.05, -0.42)
	x = (x - z * x.dot(z)).normalized()
	var f := MeshInstance3D.new()
	f.basis = Basis(x, z.cross(x), z)
	h.add_child(f)
	var elbow := Vector3(0.20, -0.17, 0.42)
	var wrist := f.basis * Hands.wrist("pinch", 1.0)
	f.mesh = Hands.real("pinch", 1.0, _worn()[1], f.basis.inverse() * (elbow - wrist))
	var a := MeshInstance3D.new()
	a.mesh = Hands.sleeve(_worn()[0], _worn()[1], false)
	a.transform = Hands.between(elbow, wrist - (elbow - wrist).normalized() * 0.02)
	h.add_child(a)


var _wear: Array = []
func _worn() -> Array:
	if _wear.is_empty():
		_wear = Hands.dressed(town)
	return _wear


func _make_sword(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.017, 0.17, 0.015), Vector3(0, 0, 0.02), Vector3(PI / 2, 0, 0), "leather")
	_part(t, "ball", Vector3(0.034, 0.034, 0.022), Vector3(0, 0, 0.125), Vector3.ZERO, "steel")
	_part(t, "box", Vector3(0.23, 0.020, 0.024), Vector3(0, 0, -0.075), Vector3.ZERO, "steel")
	_part(t, "box", Vector3(0.052, 0.008, 0.74), Vector3(0, 0, -0.455), Vector3.ZERO, "steel")
	_part(t, "box", Vector3(0.014, 0.0095, 0.55), Vector3(0, 0, -0.37), Vector3.ZERO, "dark")
	_part(t, "box", Vector3(0.037, 0.0078, 0.037), Vector3(0, 0, -0.825), Vector3(0, PI / 4, 0), "steel")


func _make_szabla(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.1, 0.25)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.016, 0.13, 0.015), Vector3(0, 0, 0.01), Vector3(PI / 2, 0, 0), "leather")
	_part(t, "box", Vector3(0.018, 0.045, 0.03), Vector3(0, -0.02, 0.075), Vector3(0.5, 0, 0), "brass")
	_part(t, "box", Vector3(0.016, 0.15, 0.022), Vector3(0, 0, -0.065), Vector3.ZERO, "brass")
	_part(t, "box", Vector3(0.008, 0.010, 0.13), Vector3(0, -0.068, 0.0), Vector3(-0.12, 0, 0), "brass")
	var p := Vector3(0, 0, -0.07)
	var a := 0.03
	for i in 15:                                   # the curve, one short piece after another
		var l := 0.053
		var d := Vector3(0, sin(a), -cos(a))
		_part(t, "box", Vector3(0.006, 0.034 - (0.0 if i < 13 else (i - 12) * 0.009), l + 0.006), p + d * l * 0.5, Vector3(a, 0, 0), "steel")
		p += d * l
		a += 0.030


func _make_kopia(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.035, 0.045, 0)
	t.position = Vector3(0.02, 0.03, 0)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.030, 1.3, 0.026), Vector3(0, 0, 0.55), Vector3(PI / 2, 0, 0), "red")
	_part(t, "ball", Vector3(0.082, 0.082, 0.07), Vector3(0, 0, -0.17), Vector3.ZERO, "red")
	_part(t, "cyl", Vector3(0.036, 3.7, 0.017), Vector3(0, 0, -2.05), Vector3(-PI / 2, 0, 0), "white")
	for i in 9:
		_part(t, "cyl", Vector3(0.0368 - i * 0.0018, 0.16, 0.0360 - i * 0.0018), Vector3(0, 0, -0.45 - i * 0.38), Vector3(-PI / 2, 0, 0), "red")
	_part(t, "cyl", Vector3(0.022, 0.26, 0.001), Vector3(0, 0, -4.02), Vector3(-PI / 2, 0, 0), "steel")
	for i in 2:                                    # the long pennant, white over red
		_part(t, "box", Vector3(0.006, 0.11, 0.95), Vector3(0.0, -0.09 - i * 0.11, -3.25), Vector3(0.05, 0.05, 0), "white" if i == 0 else "red")


func _make_lanca(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.035, 0.045, 0)
	t.position = Vector3(0.02, 0.03, 0)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.019, 3.5, 0.017), Vector3(0, 0, -0.95), Vector3(-PI / 2, 0, 0), "wood")
	_part(t, "cyl", Vector3(0.024, 0.30, 0.024), Vector3(0, 0, -0.02), Vector3(PI / 2, 0, 0), "leather")
	_part(t, "cyl", Vector3(0.022, 0.12, 0.022), Vector3(0, 0, -2.66), Vector3(-PI / 2, 0, 0), "steel")
	_part(t, "cyl", Vector3(0.020, 0.24, 0.001), Vector3(0, 0, -2.83), Vector3(-PI / 2, 0, 0), "steel")
	for i in 2:                                    # the pennant, white over red
		_part(t, "box", Vector3(0.006, 0.12, 0.62), Vector3(0.0, -0.08 - i * 0.12, -2.28), Vector3(0.05, 0.05, 0), "white" if i == 0 else "red")


func _make_kosa(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.50, 0.30, 0.0)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.019, 1.75, 0.017), Vector3(0, 0, -0.35), Vector3(-PI / 2, 0, 0), "ash")
	for z in [-1.04, -1.16]:
		_part(t, "cyl", Vector3(0.025, 0.035, 0.025), Vector3(0, 0, z), Vector3(PI / 2, 0, 0), "dark")
	var p := Vector3(0, 0, -1.12)
	var a := 0.02
	for i in 13:
		var d := Vector3(0, sin(a), -cos(a))
		_part(t, "box", Vector3(0.006, 0.072 * (1.0 - pow(i / 13.0, 2.4)) + 0.006, 0.066), p + d * 0.03, Vector3(a, 0, 0), "steel")
		p += d * 0.06
		a += 0.035


func _make_axe(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.018, 0.82, 0.015), Vector3(0, 0, -0.28), Vector3(-PI / 2, 0, 0), "ash")
	_part(t, "box", Vector3(0.036, 0.060, 0.075), Vector3(0, 0, -0.62), Vector3.ZERO, "steel")
	for i in 5:
		_part(t, "box", Vector3(0.026 - i * 0.0045, 0.030, 0.085 + i * 0.024), Vector3(0, 0.040 + i * 0.026, -0.62 + i * 0.004), Vector3.ZERO, "steel")


func _make_spear(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.06, 0.06, 0)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.017, 2.5, 0.014), Vector3(0, 0, -0.55), Vector3(-PI / 2, 0, 0), "ash")
	_part(t, "cyl", Vector3(0.020, 0.14, 0.012), Vector3(0, 0, -1.83), Vector3(-PI / 2, 0, 0), "steel")
	_part(t, "box", Vector3(0.048, 0.010, 0.17), Vector3(0, 0, -1.96), Vector3.ZERO, "steel")
	_part(t, "box", Vector3(0.034, 0.010, 0.034), Vector3(0, 0, -2.045), Vector3(0, PI / 4, 0), "steel")
	_part(t, "box", Vector3(0.012, 0.018, 0.20), Vector3(0, 0, -1.94), Vector3.ZERO, "dark")


func _make_mace(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.017, 0.62, 0.015), Vector3(0, 0, -0.20), Vector3(-PI / 2, 0, 0), "wood")
	_part(t, "ball", Vector3(0.048, 0.048, 0.060), Vector3(0, 0, -0.55), Vector3.ZERO, "dark")
	for i in 6:
		_part(t, "box", Vector3(0.010, 0.075, 0.105), Vector3(cos(TAU * i / 6.0), sin(TAU * i / 6.0), 0) * 0.045 + Vector3(0, 0, -0.55), Vector3(0, 0, TAU * i / 6.0 + PI / 2), "steel")
	_part(t, "cyl", Vector3(0.020, 0.14, 0.020), Vector3(0, 0, 0.03), Vector3(PI / 2, 0, 0), "leather")


func _make_bow(m: Node3D) -> void:
	var t := Node3D.new()                          # held across, a little tilted
	t.position = Vector3(-0.10, 0.02, -0.42)
	t.rotation = Vector3(0, 0, -0.35)
	m.add_child(t)
	_part(t, "box", Vector3(0.030, 0.16, 0.034), Vector3.ZERO, Vector3.ZERO, "leather")
	for s in [1.0, -1.0]:
		var p := Vector3(0, 0.07 * s, 0)
		var a := 0.10
		for i in 9:
			var d := Vector3(0, cos(a) * s, sin(a))
			_part(t, "box", Vector3(0.028 - i * 0.0018, 0.088, 0.022 - i * 0.0014), p + d * 0.04, Vector3(a * s, 0, 0), "ash")
			p += d * 0.080
			a += 0.055
		var nock := Vector3(0, 0, 0.40)
		var c := _part(t, "cyl", Vector3(0.0028, p.distance_to(nock), 0.0028), (p + nock) * 0.5, Vector3.ZERO, "cord")
		c.basis = Basis(Quaternion(Vector3.UP, (p - nock).normalized()))
	var b := Node3D.new()
	b.name = "bolt"
	m.add_child(b)
	_part(b, "cyl", Vector3(0.0055, 0.74, 0.0055), Vector3(-0.085, 0.03, -0.42), Vector3(-PI / 2, 0, 0), "ash")
	_part(b, "cyl", Vector3(0.011, 0.06, 0.001), Vector3(-0.085, 0.03, -0.82), Vector3(-PI / 2, 0, 0), "steel")


## One mesh for a whole weapon: for crowds
static var _welded := {}
static func welded(id: String) -> Mesh:
	if not _welded.has(id):
		var n := held(id)
		var by := {}
		var stack: Array = [[n, Transform3D()]]
		while stack.size() > 0:
			var q: Array = stack.pop_back()
			for c: Node3D in q[0].get_children():
				var t: Transform3D = q[1] * c.transform
				stack.append([c, t])
				if c is MeshInstance3D:
					var m: Material = c.material_override
					if not by.has(m):
						by[m] = SurfaceTool.new()
					by[m].append_from(c.mesh, 0, t)
		var mesh: ArrayMesh = null
		for m: Material in by:
			mesh = by[m].commit(mesh)
			mesh.surface_set_material(mesh.get_surface_count() - 1, m)
		n.free()
		_welded[id] = mesh
	return _welded[id]


func _make_crossbow(m: Node3D) -> void:
	_part(m, "box", Vector3(0.044, 0.055, 0.86), Vector3(0, -0.01, -0.25), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.040, 0.10, 0.22), Vector3(0, -0.045, 0.20), Vector3(-0.2, 0, 0), "wood")
	_part(m, "box", Vector3(0.010, 0.012, 0.22), Vector3(0, -0.075, -0.02), Vector3(0.2, 0, 0), "steel")
	_part(m, "cyl", Vector3(0.020, 0.052, 0.020), Vector3(0, 0.018, -0.20), Vector3(0, 0, PI / 2), "cord")
	for s in [1.0, -1.0]:
		var p := Vector3(0, 0.005, -0.63)
		var a := 0.12
		for i in 7:
			var d := Vector3(cos(a) * s, 0, sin(a))
			_part(m, "box", Vector3(0.062, 0.030 - i * 0.002, 0.022 - i * 0.0014), p + d * 0.029, Vector3(0, -a * s, 0), "ash")
			p += d * 0.057
			a += 0.075
		var nock := Vector3(0.004 * s, 0.022, -0.21)
		var c := _part(m, "cyl", Vector3(0.0032, p.distance_to(nock), 0.0032), (p + nock) * 0.5, Vector3.ZERO, "cord")
		c.basis = Basis(Quaternion(Vector3.UP, (p - nock).normalized()))
	var st := _part(m, "cyl", Vector3(0.006, 0.14, 0.006), Vector3(0, -0.03, -0.72), Vector3(0, 0, PI / 2), "dark")
	st.scale = Vector3.ONE
	var b := Node3D.new()
	b.name = "bolt"
	m.add_child(b)
	_part(b, "cyl", Vector3(0.0065, 0.42, 0.0065), Vector3(0, 0.028, -0.43), Vector3(-PI / 2, 0, 0), "ash")
	_part(b, "cyl", Vector3(0.013, 0.07, 0.001), Vector3(0, 0.028, -0.67), Vector3(-PI / 2, 0, 0), "steel")
	_part(b, "box", Vector3(0.040, 0.002, 0.08), Vector3(0, 0.028, -0.26), Vector3.ZERO, "leather")


## Not for you: the rifle the soldiers of 2027 carry, and the priest's storm lantern
func _make_ak(m: Node3D) -> void:
	_part(m, "box", Vector3(0.05, 0.07, 0.30), Vector3(0, 0.01, -0.12), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.046, 0.05, 0.20), Vector3(0, 0.005, -0.36), Vector3.ZERO, "wood")
	_part(m, "cyl", Vector3(0.010, 0.34, 0.010), Vector3(0, 0.025, -0.56), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.007, 0.26, 0.007), Vector3(0, 0.055, -0.36), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.036, 0.075, 0.24), Vector3(0, -0.035, 0.17), Vector3(0.12, 0, 0), "wood")
	_part(m, "box", Vector3(0.034, 0.08, 0.04), Vector3(0, -0.06, 0.0), Vector3(0.3, 0, 0), "dark")
	for i in 4:
		_part(m, "box", Vector3(0.030, 0.05, 0.05), Vector3(0, -0.06 - i * 0.04, -0.16 + i * 0.016), Vector3(-0.25 - i * 0.07, 0, 0), "dark")


func _make_mp5(m: Node3D) -> void:
	_part(m, "box", Vector3(0.046, 0.062, 0.34), Vector3(0, 0.012, -0.12), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.021, 0.17, 0.021), Vector3(0, 0.010, -0.35), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.011, 0.10, 0.011), Vector3(0, 0.012, -0.46), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "cyl", Vector3(0.008, 0.20, 0.008), Vector3(0, 0.042, -0.33), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.034, 0.075, 0.042), Vector3(0, -0.055, 0.005), Vector3(0.28, 0, 0), "dark")
	for i in 4:
		_part(m, "box", Vector3(0.026, 0.05, 0.036), Vector3(0, -0.045 - i * 0.042, -0.175 - i * 0.010), Vector3(-0.12 - i * 0.05, 0, 0), "dark")
	for s: float in [-0.016, 0.016]:
		_part(m, "cyl", Vector3(0.005, 0.20, 0.005), Vector3(s, 0.020, 0.14), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "box", Vector3(0.040, 0.095, 0.022), Vector3(0, -0.005, 0.245), Vector3.ZERO, "dark")


func _make_carbine(m: Node3D) -> void:
	_part(m, "box", Vector3(0.044, 0.070, 0.26), Vector3(0, 0.010, -0.09), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.050, 0.052, 0.24), Vector3(0, 0.016, -0.34), Vector3.ZERO, "tan")
	for i in 7:
		_part(m, "box", Vector3(0.054, 0.010, 0.016), Vector3(0, 0.045, -0.24 - i * 0.032), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.010, 0.16, 0.010), Vector3(0, 0.018, -0.53), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.014, 0.05, 0.014), Vector3(0, 0.018, -0.62), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "cyl", Vector3(0.012, 0.16, 0.012), Vector3(0, 0.020, 0.12), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.040, 0.105, 0.11), Vector3(0, -0.012, 0.215), Vector3(0.10, 0, 0), "tan")
	_part(m, "box", Vector3(0.032, 0.080, 0.040), Vector3(0, -0.060, 0.015), Vector3(0.32, 0, 0), "dark")
	for i in 3:
		_part(m, "box", Vector3(0.026, 0.055, 0.058), Vector3(0, -0.055 - i * 0.046, -0.135 - i * 0.006), Vector3(-0.08 - i * 0.05, 0, 0), "dark")
	_part(m, "box", Vector3(0.036, 0.012, 0.075), Vector3(0, 0.052, -0.09), Vector3.ZERO, "dark")
	for q: Array in [[Vector3(0.006, 0.058, 0.050), Vector3(-0.022, 0.085, -0.09)], [Vector3(0.006, 0.058, 0.050), Vector3(0.022, 0.085, -0.09)], [Vector3(0.050, 0.007, 0.050), Vector3(0, 0.117, -0.09)]]:
		_part(m, "box", q[0], q[1], Vector3.ZERO, "dark")


func _make_lantern(m: Node3D) -> void:
	_part(m, "cyl", Vector3(0.008, 0.18, 0.008), Vector3(0, 0.0, 0), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.13, 0.03, 0.13), Vector3(0, -0.10, 0), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.055, 0.15, 0.055), Vector3(0, -0.19, 0), Vector3.ZERO, "white")
	_part(m, "box", Vector3(0.14, 0.03, 0.14), Vector3(0, -0.28, 0), Vector3.ZERO, "dark")
	for s in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		_part(m, "cyl", Vector3(0.006, 0.18, 0.006), Vector3(0.055 * s.x, -0.19, 0.055 * s.y), Vector3.ZERO, "dark")


func _make_vis100(m: Node3D) -> void:
	_part(m, "box", Vector3(0.028, 0.032, 0.19), Vector3(0, 0.032, -0.08), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.026, 0.022, 0.16), Vector3(0, 0.006, -0.065), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.030, 0.115, 0.052), Vector3(0, -0.054, 0.012), Vector3(0.26, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.006, 0.016, 0.006), Vector3(0, 0.032, -0.18), Vector3(PI / 2, 0, 0), "dark")
	for i in 7:
		_part(m, "box", Vector3(0.0295, 0.024, 0.002), Vector3(0, 0.034, -0.0 + i * 0.006), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.006, 0.004, 0.032), Vector3(0, -0.016, -0.045), Vector3.ZERO, "dark")


func _make_hunting(m: Node3D) -> void:
	_part(m, "box", Vector3(0.040, 0.050, 0.36), Vector3(0, -0.01, -0.13), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.038, 0.11, 0.24), Vector3(0, -0.05, 0.16), Vector3(0.14, 0, 0), "wood")
	_part(m, "cyl", Vector3(0.010, 0.62, 0.009), Vector3(0, 0.025, -0.55), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.030, 0.030, 0.14), Vector3(0, 0.022, -0.06), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.006, 0.05, 0.006), Vector3(0.025, 0.03, 0.0), Vector3(0, 0, PI / 2), "steel")
	_part(m, "cyl", Vector3(0.017, 0.30, 0.017), Vector3(0, 0.072, -0.10), Vector3(PI / 2, 0, 0), "dark")
	for z: float in [-0.26, 0.06]:
		_part(m, "cyl", Vector3(0.024, 0.07, 0.020), Vector3(0, 0.072, z), Vector3(PI / 2 * (1.0 if z < 0.0 else -1.0), 0, 0), "dark")
	for z: float in [-0.16, -0.03]:
		_part(m, "box", Vector3(0.012, 0.04, 0.012), Vector3(0, 0.048, z), Vector3.ZERO, "dark")


func _make_fireaxe(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.019, 0.86, 0.016), Vector3(0, 0, -0.30), Vector3(-PI / 2, 0, 0), "wood")
	_part(t, "box", Vector3(0.034, 0.05, 0.09), Vector3(0, 0, -0.66), Vector3.ZERO, "red")
	for i in 5:
		_part(t, "box", Vector3(0.024 - i * 0.004, 0.030, 0.095 + i * 0.026), Vector3(0, 0.040 + i * 0.026, -0.66 + i * 0.004), Vector3.ZERO, "red" if i < 4 else "steel")
	_part(t, "box", Vector3(0.018, 0.12, 0.022), Vector3(0, -0.085, -0.66), Vector3(0.25, 0, 0), "red")


func _make_ukm(m: Node3D) -> void:
	_part(m, "box", Vector3(0.060, 0.080, 0.36), Vector3(0, 0.02, -0.12), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.016, 0.58, 0.016), Vector3(0, 0.03, -0.58), Vector3(PI / 2, 0, 0), "dark")
	for i in 10:
		_part(m, "cyl", Vector3(0.022, 0.012, 0.022), Vector3(0, 0.03, -0.36 - i * 0.03), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.022, 0.06, 0.018), Vector3(0, 0.03, -0.9), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.04, 0.10, 0.06), Vector3(0, -0.06, -0.02), Vector3(0.2, 0, 0), "dark")
	_part(m, "box", Vector3(0.04, 0.09, 0.22), Vector3(0, -0.01, 0.17), Vector3(0.05, 0, 0), "tan")
	_part(m, "box", Vector3(0.09, 0.10, 0.10), Vector3(-0.08, -0.04, -0.10), Vector3.ZERO, "tan")
	for s in [1.0, -1.0]:
		_part(m, "cyl", Vector3(0.008, 0.26, 0.008), Vector3(0.05 * s, -0.08, -0.62), Vector3(0.5, 0, 0.3 * s), "dark")
	_part(m, "box", Vector3(0.012, 0.03, 0.05), Vector3(0, 0.08, -0.08), Vector3.ZERO, "dark")


func _make_vis(m: Node3D) -> void:
	_part(m, "box", Vector3(0.026, 0.034, 0.205), Vector3(0, 0.030, -0.085), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.023, 0.020, 0.165), Vector3(0, 0.004, -0.065), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.028, 0.115, 0.050), Vector3(0, -0.055, 0.012), Vector3(0.24, 0, 0), "wood")
	_part(m, "cyl", Vector3(0.0065, 0.018, 0.0065), Vector3(0, 0.031, -0.194), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "box", Vector3(0.005, 0.009, 0.010), Vector3(0, 0.051, -0.170), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.018, 0.010, 0.010), Vector3(0, 0.051, 0.005), Vector3.ZERO, "dark")
	for i in 6:
		_part(m, "box", Vector3(0.0275, 0.026, 0.0022), Vector3(0, 0.030, -0.020 + i * 0.006), Vector3.ZERO, "steel")
	for q in [[0.034, -0.026, -0.036], [0.004, -0.013, -0.063]]:
		_part(m, "box", Vector3(0.006, 0.005 if q[0] > 0.01 else 0.030, q[0]), Vector3(0, q[1], q[2]), Vector3.ZERO, "dark")


func _make_blyskawica(m: Node3D) -> void:
	_part(m, "cyl", Vector3(0.024, 0.44, 0.024), Vector3(0, 0.02, -0.12), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.019, 0.17, 0.019), Vector3(0, 0.02, -0.42), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.009, 0.08, 0.009), Vector3(0, 0.02, -0.54), Vector3(PI / 2, 0, 0), "steel")
	for i in 5:
		for s in [1.0, -1.0]:
			_part(m, "cyl", Vector3(0.005, 0.040, 0.005), Vector3(0, 0.02, -0.36 - i * 0.029), Vector3(0, 0, PI / 4 * s), "steel")
	_part(m, "box", Vector3(0.027, 0.225, 0.040), Vector3(0, -0.105, -0.235), Vector3(0.05, 0, 0), "dark")
	_part(m, "box", Vector3(0.026, 0.100, 0.042), Vector3(0, -0.055, 0.035), Vector3(0.28, 0, 0), "wood")
	_part(m, "box", Vector3(0.006, 0.005, 0.055), Vector3(0, -0.040, -0.030), Vector3.ZERO, "dark")
	for x in [0.021, -0.021]:
		_part(m, "box", Vector3(0.005, 0.013, 0.27), Vector3(x, 0.004, 0.225), Vector3(0.06, 0, 0), "dark")
	_part(m, "box", Vector3(0.050, 0.095, 0.007), Vector3(0, -0.022, 0.360), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.034, 0.010, 0.014), Vector3(0.028, 0.030, -0.13), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.004, 0.022, 0.006), Vector3(0, 0.055, -0.490), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.020, 0.018, 0.008), Vector3(0, 0.050, 0.050), Vector3.ZERO, "dark")


func _make_grot(m: Node3D) -> void:
	_part(m, "box", Vector3(0.042, 0.062, 0.30), Vector3(0, 0.025, -0.10), Vector3.ZERO, "tan")
	_part(m, "box", Vector3(0.046, 0.050, 0.25), Vector3(0, 0.028, -0.37), Vector3.ZERO, "tan")
	_part(m, "box", Vector3(0.022, 0.012, 0.52), Vector3(0, 0.062, -0.23), Vector3.ZERO, "dark")
	for i in 17:
		_part(m, "box", Vector3(0.0235, 0.006, 0.012), Vector3(0, 0.070, 0.01 - i * 0.029), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.0088, 0.24, 0.0088), Vector3(0, 0.026, -0.60), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.0125, 0.060, 0.0125), Vector3(0, 0.026, -0.735), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.026, 0.110, 0.062), Vector3(0, -0.055, -0.165), Vector3(-0.10, 0, 0), "dark")
	_part(m, "box", Vector3(0.026, 0.090, 0.060), Vector3(0, -0.140, -0.182), Vector3(-0.26, 0, 0), "dark")
	_part(m, "box", Vector3(0.028, 0.105, 0.046), Vector3(0, -0.055, 0.030), Vector3(0.32, 0, 0), "dark")
	_part(m, "box", Vector3(0.036, 0.046, 0.17), Vector3(0, 0.018, 0.140), Vector3.ZERO, "tan")
	_part(m, "box", Vector3(0.036, 0.120, 0.055), Vector3(0, -0.012, 0.235), Vector3(0.05, 0, 0), "tan")
	_part(m, "box", Vector3(0.034, 0.036, 0.070), Vector3(0, 0.095, -0.115), Vector3.ZERO, "dark")
	_part(m, "cyl", Vector3(0.016, 0.074, 0.016), Vector3(0, 0.098, -0.115), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.005, 0.004, 0.060), Vector3(0, -0.034, -0.045), Vector3.ZERO, "dark")


# ------------------------------------------------------------------ 1648
## The nadziak: a long haft, a hammer face on one side and a long beak on the other
func _make_nadziak(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.014, 0.66, 0.013), Vector3(0, 0, -0.22), Vector3(-PI / 2, 0, 0), "wood")
	_part(t, "cyl", Vector3(0.018, 0.13, 0.018), Vector3(0, 0, 0.04), Vector3(PI / 2, 0, 0), "leather")
	_part(t, "box", Vector3(0.030, 0.06, 0.06), Vector3(0, 0, -0.56), Vector3.ZERO, "dark")
	_part(t, "cyl", Vector3(0.022, 0.07, 0.020), Vector3(0, 0.055, -0.56), Vector3.ZERO, "steel")
	_part(t, "cyl", Vector3(0.016, 0.17, 0.002), Vector3(0, -0.105, -0.575), Vector3(-0.25, 0, 0), "steel")
	_part(t, "box", Vector3(0.012, 0.03, 0.11), Vector3(0, 0, -0.50), Vector3.ZERO, "brass")


## The Polish horn bow: short and deeply curved, the tips bent forward, red leather on the grip
func _make_hornbow(m: Node3D) -> void:
	var t := Node3D.new()
	t.position = Vector3(-0.10, 0.02, -0.42)
	t.rotation = Vector3(0, 0, -0.35)
	m.add_child(t)
	_part(t, "box", Vector3(0.032, 0.15, 0.036), Vector3.ZERO, Vector3.ZERO, "red")
	for s in [1.0, -1.0]:
		var p := Vector3(0, 0.065 * s, 0)
		var a := -0.25
		for i in 8:
			var d := Vector3(0, cos(a) * s, sin(a))
			_part(t, "box", Vector3(0.026 - i * 0.0016, 0.068, 0.020 - i * 0.0012), p + d * 0.032, Vector3(a * s, 0, 0), "tan" if i < 6 else "dark")
			p += d * 0.064
			a += 0.16 if i < 6 else -0.55
		var nock := Vector3(0, 0, 0.34)
		var c := _part(t, "cyl", Vector3(0.0028, p.distance_to(nock), 0.0028), (p + nock) * 0.5, Vector3.ZERO, "cord")
		c.basis = Basis(Quaternion(Vector3.UP, (p - nock).normalized()))
	var b := Node3D.new()
	b.name = "bolt"
	m.add_child(b)
	_part(b, "cyl", Vector3(0.0055, 0.70, 0.0055), Vector3(-0.085, 0.03, -0.40), Vector3(-PI / 2, 0, 0), "ash")
	_part(b, "cyl", Vector3(0.011, 0.06, 0.001), Vector3(-0.085, 0.03, -0.78), Vector3(-PI / 2, 0, 0), "steel")


## A wheel-lock pistol: a ball on the end of the grip, the round lock plate, a long barrel
func _make_pistol(m: Node3D) -> void:
	_part(m, "cyl", Vector3(0.011, 0.34, 0.010), Vector3(0, 0.025, -0.19), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.030, 0.034, 0.30), Vector3(0, 0.005, -0.13), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.028, 0.12, 0.045), Vector3(0, -0.05, 0.03), Vector3(0.5, 0, 0), "wood")
	_part(m, "ball", Vector3(0.034, 0.034, 0.034), Vector3(0, -0.105, 0.065), Vector3.ZERO, "brass")
	_part(m, "cyl", Vector3(0.026, 0.008, 0.026), Vector3(0.018, 0.008, 0.0), Vector3(0, 0, PI / 2), "steel")
	_part(m, "box", Vector3(0.006, 0.006, 0.03), Vector3(0, -0.018, -0.02), Vector3.ZERO, "steel")


## A matchlock musket: a long octagonal barrel on a full wooden stock, the lock and its pan
func _make_musket(m: Node3D) -> void:
	_part(m, "box", Vector3(0.042, 0.050, 0.72), Vector3(0, -0.005, -0.30), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.040, 0.12, 0.26), Vector3(0, -0.055, 0.17), Vector3(0.18, 0, 0), "wood")
	_part(m, "cyl", Vector3(0.012, 1.02, 0.010), Vector3(0, 0.026, -0.42), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.006, 0.6, 0.006), Vector3(0, -0.028, -0.40), Vector3(PI / 2, 0, 0), "ash")
	_part(m, "box", Vector3(0.008, 0.04, 0.10), Vector3(0.024, 0.0, 0.0), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.006, 0.05, 0.012), Vector3(0.026, 0.035, 0.03), Vector3(-0.6, 0, 0), "brass")
	for z: float in [-0.66, -0.36, -0.08]:
		_part(m, "cyl", Vector3(0.024, 0.012, 0.024), Vector3(0, 0.005, z), Vector3(PI / 2, 0, 0), "brass")


# ------------------------------------------------------------------ 1802
## The French army's flintlock, its bayonet fixed
func _make_charleville(m: Node3D) -> void:
	_make_musket(m)
	_part(m, "cyl", Vector3(0.015, 0.09, 0.015), Vector3(0.006, 0.026, -0.91), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "box", Vector3(0.006, 0.020, 0.40), Vector3(0.026, 0.026, -1.13), Vector3.ZERO, "steel")


## A cane knife: a plain wooden grip, a broad blade wider towards the end
func _make_machete(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.1, 0.25)
	m.add_child(t)
	_part(t, "box", Vector3(0.024, 0.034, 0.14), Vector3(0, 0, 0.01), Vector3.ZERO, "wood")
	for i in 9:
		_part(t, "box", Vector3(0.005, 0.040 + i * 0.0042 - (0.03 if i == 8 else 0.0), 0.062), Vector3(0, 0.002 * i, -0.09 - i * 0.058), Vector3(0.02 * i, 0, 0), "steel")


# ------------------------------------------------------------------ 1683, 1920 to 1989
func _make_koncerz(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.55, 0.08, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.016, 0.16, 0.015), Vector3(0, 0, 0.02), Vector3(PI / 2, 0, 0), "leather")
	_part(t, "ball", Vector3(0.026, 0.026, 0.026), Vector3(0, 0, 0.11), Vector3.ZERO, "brass")
	_part(t, "box", Vector3(0.17, 0.018, 0.020), Vector3(0, 0, -0.07), Vector3.ZERO, "brass")
	_part(t, "cyl", Vector3(0.013, 1.25, 0.003), Vector3(0, 0, -0.70), Vector3(-PI / 2, 0, 0), "steel")


func _make_revolver(m: Node3D) -> void:
	_part(m, "cyl", Vector3(0.010, 0.15, 0.009), Vector3(0, 0.034, -0.15), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.023, 0.055, 0.023), Vector3(0, 0.026, -0.045), Vector3(PI / 2, 0, 0), "steel")
	_part(m, "box", Vector3(0.022, 0.050, 0.11), Vector3(0, 0.018, -0.03), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.027, 0.105, 0.042), Vector3(0, -0.052, 0.025), Vector3(0.35, 0, 0), "wood")


func _make_wz29(m: Node3D) -> void:
	_part(m, "box", Vector3(0.040, 0.046, 0.62), Vector3(0, -0.004, -0.26), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.038, 0.11, 0.25), Vector3(0, -0.05, 0.16), Vector3(0.15, 0, 0), "wood")
	_part(m, "cyl", Vector3(0.0095, 0.74, 0.008), Vector3(0, 0.024, -0.50), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.026, 0.026, 0.16), Vector3(0, 0.024, -0.05), Vector3.ZERO, "steel")
	_part(m, "cyl", Vector3(0.006, 0.055, 0.006), Vector3(0.03, 0.018, 0.0), Vector3(0, 0, PI / 2 - 0.5), "steel")
	_part(m, "ball", Vector3(0.011, 0.011, 0.011), Vector3(0.054, 0.004, 0.0), Vector3.ZERO, "steel")
	_part(m, "box", Vector3(0.004, 0.020, 0.006), Vector3(0, 0.040, -0.84), Vector3.ZERO, "dark")


func _make_wz28(m: Node3D) -> void:
	_part(m, "box", Vector3(0.046, 0.085, 0.34), Vector3(0, 0.0, -0.10), Vector3.ZERO, "dark")
	_part(m, "box", Vector3(0.050, 0.055, 0.22), Vector3(0, -0.008, -0.38), Vector3.ZERO, "wood")
	_part(m, "cyl", Vector3(0.012, 0.48, 0.010), Vector3(0, 0.018, -0.68), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.040, 0.11, 0.24), Vector3(0, -0.035, 0.19), Vector3(0.12, 0, 0), "wood")
	_part(m, "box", Vector3(0.026, 0.17, 0.070), Vector3(0, -0.115, -0.13), Vector3(-0.06, 0, 0), "dark")
	for s: float in [-1.0, 1.0]:
		_part(m, "cyl", Vector3(0.006, 0.26, 0.006), Vector3(0.045 * s, -0.10, -0.84), Vector3(0.1, 0, 0.35 * s), "dark")


func _make_ur(m: Node3D) -> void:
	_part(m, "box", Vector3(0.044, 0.050, 0.50), Vector3(0, -0.006, -0.20), Vector3.ZERO, "wood")
	_part(m, "box", Vector3(0.042, 0.13, 0.26), Vector3(0, -0.055, 0.17), Vector3(0.16, 0, 0), "wood")
	_part(m, "cyl", Vector3(0.012, 1.15, 0.010), Vector3(0, 0.026, -0.78), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "cyl", Vector3(0.020, 0.07, 0.020), Vector3(0, 0.026, -1.36), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.024, 0.075, 0.060), Vector3(0, -0.065, -0.10), Vector3.ZERO, "dark")
	for s: float in [-1.0, 1.0]:
		_part(m, "cyl", Vector3(0.006, 0.28, 0.006), Vector3(0.045 * s, -0.11, -0.62), Vector3(0.1, 0, 0.35 * s), "dark")


func _make_komar(m: Node3D) -> void:
	_part(m, "cyl", Vector3(0.024, 0.74, 0.024), Vector3(0, 0.0, -0.10), Vector3(PI / 2, 0, 0), "olive")
	for z: float in [-0.45, -0.12, 0.25]:
		_part(m, "cyl", Vector3(0.027, 0.018, 0.027), Vector3(0, 0.0, z), Vector3(PI / 2, 0, 0), "dark")
	_part(m, "box", Vector3(0.022, 0.085, 0.034), Vector3(0, -0.060, 0.02), Vector3(0.25, 0, 0), "dark")          # what you hold
	_part(m, "box", Vector3(0.016, 0.014, 0.16), Vector3(0, 0.030, -0.12), Vector3.ZERO, "dark")
	for s: float in [-1.0, 1.0]:                                                                                  # the wire stock, folded out behind
		_part(m, "cyl", Vector3(0.005, 0.24, 0.005), Vector3(0.018 * s, -0.030, 0.36), Vector3(PI / 2 - 0.18, 0, 0), "dark")
	_part(m, "box", Vector3(0.050, 0.10, 0.010), Vector3(0, -0.055, 0.48), Vector3.ZERO, "dark")
	var h := Node3D.new()                                                                                         # the rocket's fat head, in front of the tube
	h.name = "head"
	m.add_child(h)
	_part(h, "cyl", Vector3(0.034, 0.16, 0.034), Vector3(0, 0, -0.56), Vector3(PI / 2, 0, 0), "olive")
	_part(h, "cyl", Vector3(0.034, 0.11, 0.009), Vector3(0, 0, -0.695), Vector3(-PI / 2, 0, 0), "olive")
	_part(h, "cyl", Vector3(0.0345, 0.012, 0.0345), Vector3(0, 0, -0.60), Vector3(PI / 2, 0, 0), "brass")


func _make_hockey(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "box", Vector3(0.022, 0.030, 1.05), Vector3(0, 0, -0.40), Vector3.ZERO, "ash")
	_part(t, "box", Vector3(0.020, 0.26, 0.062), Vector3(0, -0.11, -0.92), Vector3(0.25, 0, 0), "ash")
	_part(t, "box", Vector3(0.024, 0.20, 0.066), Vector3(0, -0.13, -0.92), Vector3(0.25, 0, 0), "dark")
	_part(t, "box", Vector3(0.026, 0.034, 0.20), Vector3(0, 0, 0.02), Vector3.ZERO, "white")


func _make_fists(_m: Node3D) -> void:          # (the glove is all there is)
	pass


func _make_baton(m: Node3D) -> void:
	var t := Node3D.new()
	t.rotation = Vector3(0.95, 0.12, 0.10)
	m.add_child(t)
	_part(t, "cyl", Vector3(0.018, 0.78, 0.016), Vector3(0, 0, -0.28), Vector3(-PI / 2, 0, 0), "white")
