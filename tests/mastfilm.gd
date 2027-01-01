extends "res://tests/play_pocket.gd"
## The end of 2032 for the camera (tests/movie.sh ... --run=mastfilm --level=pocket --stage=4 [--hud] [--no-blood]): Liberty goes into Harmonia's mast on the Rynek while the robots come, they all fall asleep, and a drive is pulled out of one of them. About 45 s.
var asleep := 0.0
var sent := false


func _ready() -> void:
	super()
	limit = 9999.0
	lv.god = true
	await get_tree().create_timer(0.3).timeout
	for id: int in lv.fighters.keys():
		lv.drop(id)
	for i in 6:                                            # yours, round the mast
		var q: Vector2 = lv.MAST + Vector2(-7.5 + 3.0 * i, -4.5 if i in [2, 3] else -1.5)
		var f: Node3D = lv._spawn("trooper" if i % 2 == 0 else "ally", q, 0.2)
		f.post = f.global_position
	w.place(Vector3(lv.DOOR.x + 1.5, town.floor_at(lv.DOOR.x, lv.DOOR.y + 11.0) + 0.1, lv.DOOR.y + 11.0), 0.0)
	for id: String in ["ukm", "komar"]:
		if not w.arms.owned.has(lv._index(id)):
			w.arms.owned.append(lv._index(id))
	w.arms.take(lv._index("ukm"))
	lv._step = 4
	lv._t = 0.0
	lv._show({"posts": [], "goal": "Plug Liberty into Harmonia's mast on the Rynek", "mark": [lv.DOOR.x, lv.DOOR.y], "note": "", "mast": 1})


func play(dt: float) -> void:
	var v: Dictionary = lv.view
	if int(v.get("mast", 0)) == 2 and lv._step < 7:          # they go down: watch them
		asleep += dt
		w.drive = Vector3.ZERO
		var best: Node3D = null
		for f: Node3D in lv.fighters.values():
			if f.kind == "robot" and (best == null or _flat(f.global_position) < _flat(best.global_position)):
				best = f
		if best and asleep > 0.5:
			_look(best.global_position + Vector3.UP * 1.3, dt * 0.35)
		return
	if lv._step == 5 and not lv._plugging.is_empty() and lv._plugged > 1.5 and not sent:
		sent = true                                        # (near enough to be seen going down)
		for q: Vector2 in [Vector2(-18, 30), Vector2(-9, 22), Vector2(2, 19), Vector2(12, 22), Vector2(-24, 40)]:
			var f: Node3D = lv._spawn("robot", q, 0.5)
			f.hunt = true
	if lv._step == 5 and not lv._plugging.is_empty():
		var foe := _foe()
		w.drive = Vector3.ZERO
		if foe and lv._plugged > 2.2:
			_fight(foe, dt)
			w.drive = Vector3.ZERO
		return
	super(dt)
