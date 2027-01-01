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
	for id: String in ["ukm"]:
		if not w.arms.owned.has(lv._index(id)):
			w.arms.owned.append(lv._index(id))
	w.arms.take(lv._index("ukm"))
	lv.screen._queue.clear()                               # (what's said as the stage begins: the lines of this scene would wait for it)
	lv.screen._say_t = 0.0
	lv.screen._scouts.visible = false
	Sfx.voices.hush()
	lv._step = 4
	lv._t = 0.0
	lv._show({"posts": [], "goal": "Plug Liberty into Harmonia's mast on the Rynek", "mark": [lv.DOOR.x, lv.DOOR.y], "note": "", "mast": 1})


func play(dt: float) -> void:
	lv.screen._scouts.visible = false
	var v: Dictionary = lv.view
	if int(v.get("mast", 0)) == 2 and lv._step < 7:          # they go down: watch them
		asleep += dt
		w.drive = Vector3.ZERO
		if asleep > 0.4:
			_look(Vector3(9.5, town.floor_at(9.5, 35.0) + 1.5, 35.0), dt * 0.35)
		return
	if lv._step == 5 and not lv._plugging.is_empty() and lv._plugged > 6.5 and not sent:
		sent = true                                        # (near enough to be seen going down)
		for q: Vector2 in [Vector2(8, 32), Vector2(12.5, 35), Vector2(17, 32), Vector2(10, 27), Vector2(15, 26), Vector2(20, 37)]:
			var f: Node3D = lv._spawn("robot", q, 0.5)
			f.hunt = true
	if lv._step == 5 and not lv._plugging.is_empty():
		var foe: Node3D = null                             # (not the robots: they're to be still standing when it goes dark)
		for f: Node3D in lv.fighters.values():
			if not f.down and f.d["side"] == 1 and f.kind != "robot" and lv.sees(w.cam.global_position, f.heart()) and (foe == null or _flat(f.global_position) < _flat(foe.global_position)):
				foe = f
		w.drive = Vector3.ZERO
		if sent:
			_look(Vector3(9.5, town.floor_at(9.5, 33.0) + 1.6, 33.0), dt * 0.5)
		elif foe and lv._plugged > 2.2:
			_fight(foe, dt)
			w.drive = Vector3.ZERO
		return
	super(dt)
