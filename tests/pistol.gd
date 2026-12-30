extends Node
## Do men guarding a flag notice when you shoot at them from far off? (--test=pistol --level=1945 --stage=3 --step=4 [--far=64] [--arm=vis] [--fixed-fps 60 --headless]): each group in turn, a shot past their ears, and what they've done 3, 8 and 16 s later.
var town: Node3D
func wait(s: float) -> void:
	await get_tree().create_timer(s, false, true).timeout
func _ready() -> void:
	await wait(1.5)
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	for id: int in lv.fighters.keys():
		if int(lv.fighters[id].d["side"]) == 0:
			lv.drop(id)
	lv._i = int(Settings.arg("step", "4")) - 1
	lv._next_step()
	await wait(0.5)
	var arm: int = lv._index(Settings.arg("arm", "vis"))
	var far := float(Settings.arg("far", "64"))
	for q: Array in lv._posts:
		var c := Vector3(q[0].x, town.floor_at(q[0].x, q[0].y) + 1.3, q[0].y)
		var from := Vector3.INF
		for i in 48:                                             # a place that far off from where you see them
			var a := TAU * i / 48.0
			var p := c + Vector3(cos(a), 0, sin(a)) * far
			var g: Vector3 = lv.paths.place(lv.paths.nearest(p))
			if g.distance_to(p) < 5.0 and lv.sees(g + Vector3.UP * 1.6, c):
				from = g
				break
		if from == Vector3.INF:
			print("PISTOL %s: nowhere to see them from at %d m" % [q[1], int(far)])
			continue
		w.place(from + Vector3.UP * 0.2, 0.0)
		await wait(1.0)
		var men: Array = q[3].filter(func(id: int) -> bool: return lv.fighters.has(id) and not lv.fighters[id].down)
		var at := {}
		var before := 0
		for id: int in men:
			at[id] = lv.fighters[id].global_position
			before += int(lv.fighters[id].target != 0)
		lv.squads.heard(1, arm, from + Vector3.UP * 1.6, (c + Vector3(0, 2.0, 0) - from - Vector3.UP * 1.6).normalized())
		var out := "PISTOL %s, %d men, %d m: %d on to me before" % [q[1], men.size(), int(from.distance_to(c)), before]
		var t := 0.0
		for s: float in [3.0, 5.0, 8.0]:
			await wait(s)
			t += s
			var up := 0
			var moved := 0
			var fired := 0
			var close := 1e9
			for id: int in men:
				if lv.fighters.has(id):
					var f: Node3D = lv.fighters[id]
					up += int(f.target != 0)
					moved += int(f.global_position.distance_to(at[id]) > 1.5)
					fired += int(f._fired > 0 or f._cool > 0.0)
					close = minf(close, f.global_position.distance_to(w.global_position))
			out += "  |  after %d s: %d on to me, %d on the move, %d shooting, nearest %d m" % [int(t), up, moved, fired, int(close)]
		print(out)
		for id: int in men:
			lv.drop(id)
	get_tree().quit()
