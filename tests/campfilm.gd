extends "res://tests/play_pocket.gd"
## 2032's camps and siege for the camera (tests/movie.sh ... --run=campfilm --level=pocket --stage=1 --only=1 --hud, or --stage=3 --scene=lookout|wall|gate --wave=3): the test player begins right in front of it, and nobody can hurt them.
## Once a gate's open they stand aside and watch everybody run out.
var which := 1
var scene := ""
var watch := 0.0
var burst := 0.0


func _ready() -> void:
	super()
	limit = 9999.0
	scene = Settings.arg("scene", "camp")
	which = int(Settings.arg("only", "1"))
	lv.god = true
	await get_tree().create_timer(0.3).timeout
	if scene == "camp":
		var b: Dictionary = lv._built[which]
		var q: Vector2 = b["gate"] + b["out"] * float(Settings.arg("back", "44")) + Vector2(6, 0)
		var at: Vector3 = lv.paths.place(lv.paths.nearest(Vector3(q.x, 0, q.y)))
		w.place(at + Vector3.UP * 0.1, atan2(at.x - b["gate"].x, at.z - b["gate"].y))
		var i := 0
		for f: Node3D in lv.fighters.values():
			if f.kind == "trooper":
				f.global_position = lv.paths.place(lv.paths.nearest(at + w.global_basis.x * (i * 2.2 - 6.0) - w.global_basis.z * (3.0 + i % 2)))
				f.post = f.global_position
				i += 1
	else:
		lv._step = 10 + 2 * int(Settings.arg("wave", "3"))
		if scene in ["lookout", "wall"]:
			var k := 1 if scene == "lookout" else 2
			w.place(town.high.rail(town.high.deck(k)) + Vector3.UP * 0.15, -PI * 0.5)
	w.arms.take(lv._index("ukm"))


func play(dt: float) -> void:
	if scene == "camp" and lv._opened(which):
		watch += dt
		var b: Dictionary = lv._built[which]
		var q: Vector2 = b["gate"] + b["out"] * 17.0 + Vector2(-9.0, 0)
		var at := Vector3(q.x, 0, q.y)
		if _flat(at) > 1.6 and watch < 5.0:
			_walk(at, 6.5, dt, false)
		else:
			w.drive = Vector3.ZERO
		_look(Vector3(b["gate"].x, town.floor_at(b["gate"].x, b["gate"].y) + 1.3, b["gate"].y), dt * 0.45)
		return
	if scene in ["lookout", "wall"]:
		w.drive = Vector3.ZERO
		var foe := _seen()
		if foe == null:
			return
		var arm: int = lv._index("komar" if foe.kind in ["robot", "scout"] else "ukm")
		if w.arms.now != arm and w.arms.busy <= 0.0:
			w.arms.take(arm)
		var off := _look(foe.heart() + Vector3.UP * 0.1, dt * 0.55, sin(t * 1.7) * 0.006)
		burst += dt
		if off < 0.03 and (fmod(burst, 1.6) < 1.1 or foe.kind in ["robot", "scout"]) and w.arms.busy <= 0.0:
			w.arms.use()
		return
	super(dt)


func _seen() -> Node3D:
	var best: Node3D = null
	var far := 170.0
	for f: Node3D in lv.fighters.values():
		if f.down or f.d["side"] == 0:
			continue
		var d := f.global_position.distance_to(w.global_position)
		if d < far and lv.sees(w.cam.global_position, f.heart()):
			far = d
			best = f
	return best
