extends Node
## The people about town (--test=townsfolk --level=1241 --stage=1 [--foe=raider] [--pics]): counts who's out in peace, brings six of the enemy, and counts who runs. Is anybody in a wall? Do they get away?
## In a window with --pics: shots/tf_<level>_p1.jpg (peace), _w1.jpg (running) ...
var town: Node3D
var bad := 0
func say(ok: bool, what: String) -> void:
	print("ok   " if ok else "BAD  ", what)
	bad += int(not ok)
func snap(n: String) -> void:
	if Settings.has_arg("pics"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/tf_%s_%s.jpg" % [town.level_name, n], 0.9)
func look(t: Node3D, w: Node3D) -> void:                    # turned to the biggest group there is in front of a wall-free line
	var best: Object = null
	for g: Object in t.groups:
		var p: Vector3 = g.who[0].global_position
		var d: float = p.distance_to(w.global_position)
		if d < 45.0 and (best == null or g.who.size() > best.who.size()):
			var ray := PhysicsRayQueryParameters3D.create(w.global_position + Vector3.UP * 1.6, p + Vector3.UP * 1.3, 1, [w.get_rid()])
			if w.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				best = g
	if best:
		var q: Vector3 = best.who[0].global_position - w.global_position
		w.rotation.y = atan2(-q.x, -q.z)
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var lv: Node = town.level
	var t: Node3D = lv.get_node("Townsfolk")
	var w: CharacterBody3D = town.walker
	lv.god = true
	if Settings.has_arg("pics"):
		town.hud.visible = false
	lv.screen.visible = false
	w.arms.visible = false
	if Settings.has_arg("at"):
		var p := Settings.arg("at").split(",")
		w.place(Vector3(float(p[0]), town.floor_at(float(p[0]), float(p[1])) + 0.2, float(p[1])), 0.0)
	var most := 0
	var walls := 0
	var seen := 0
	for i in 5:
		await get_tree().create_timer(3.0).timeout
		most = maxi(most, t._busy())
		for g: Object in t.groups:
			for f: Node3D in g.who:
				seen += 1
				walls += int(not lv.paths.open(f.global_position))
		look(t, w)
		await get_tree().create_timer(0.3).timeout
		await snap("p%d" % (i + 1))
	var hows := {}
	for g: Object in t.groups:
		hows[g.how] = int(hows.get(g.how, 0)) + g.who.size()
	say(most >= int(t._most * 0.35), "in peace %d people about: %s" % [most, hows])
	var a: float = w.rotation.y
	var foe := w.global_position - Vector3(sin(a), 0, cos(a)) * 34.0
	for i in 6:
		var f: Node3D = lv._spawn(Settings.arg("foe", "raider"), Vector2(foe.x, foe.z), 5.0)
	var runs := 0
	var fast := 0.0
	var groups := {}
	for i in 8:
		await get_tree().create_timer(1.2).timeout
		for g: Object in t.groups:
			if g.how == "flee":
				groups[g] = true
				runs = maxi(runs, g.who.size())
				for f: Node3D in g.who:
					fast = maxf(fast, f.pace)
					seen += 1
					walls += int(not lv.paths.open(f.global_position))
		look(t, w)
		await get_tree().create_timer(0.2).timeout
		await snap("w%d" % (i + 1))
	say(groups.size() >= 2 and fast > 3.0, "at war %d groups ran, up to %d together, %.1f m/s" % [groups.size(), runs, fast])
	say(walls <= seen * 0.04, "%d of %d times somebody was where nobody can walk" % [walls, seen])
	for id: int in lv.fighters.keys():
		if lv.fighters[id].d["side"] == 1:
			lv.drop(id)
	await get_tree().create_timer(14.0).timeout
	say(t.groups.all(func(g: Object) -> bool: return g.how != "flee" or g.done), "and when it's over they stop running")
	if Settings.has_arg("close"):                            # right in front of them as they run
		t._alarm = 60.0
		t._foes = PackedVector3Array([w.global_position + Vector3(25, 0, 10)])
		t._look_t = 99.0
		t._scare(w.global_position)
		var cam := Camera3D.new()
		add_child(cam)
		cam.fov = 50
		for k in 6:
			await get_tree().create_timer(1.4).timeout
			var l: Array = t.groups.filter(func(g: Object) -> bool: return g.how == "flee" and not g.done and g.at > 3.0 and (g.who.size() > 2 or g.cart != null))
			l.sort_custom(func(a: Object, b: Object) -> bool: return (a.cart != null and b.cart == null) or a.who.size() > b.who.size())
			if l.is_empty():
				continue
			var g: Object = l[k % mini(2, l.size())]
			var q: Array = t._along(g.way, g.at + 6.5)
			var p: Vector2 = q[0]
			cam.current = true
			cam.global_position = Vector3(p.x, town.floor_at(p.x, p.y) + 1.5, p.y) + Vector3((q[1] as Vector2).orthogonal().x, 0, (q[1] as Vector2).orthogonal().y) * 1.6
			cam.look_at(g.who[mini(1, g.who.size() - 1)].global_position + Vector3.UP * 1.0)
			await get_tree().process_frame
			await snap("c%d" % (k + 1))
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "PROBLEMS"))
	get_tree().quit()
