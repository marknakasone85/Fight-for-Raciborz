extends Node
## What your own men do while you stand still and don't fire a shot (--test=squadwatch --level=1945 --stage=3 --step=2 [--nosquads] [--secs=80] [--fixed-fps 60 --headless]): how far they went, how often they shot, how many they got, how much of the time they just stood there. In a window: --pics
var town: Node3D
var t := 0.0
var moved := 0.0
var idle := 0.0
var all := 0.0
var last := {}
var busy := {}
var shots := 0
var got := 0
var lost := 0
var start := 0
var cost := 0.0
var frames := 0
var snap := 0
func _ready() -> void:
	seed(7)
	await get_tree().create_timer(1.5).timeout
	var lv: Node = town.level
	lv.god = true
	var i := int(Settings.arg("step", "2"))
	if "_i" in lv:
		lv._i = i - 1
		lv._next_step()
		var at: Variant = lv._st.get("at", lv._st.get("mark", null))
		if at != null:
			town.walker.place(lv.paths.place(lv.paths.nearest(Vector3(at.x, 0, at.y))) + Vector3.UP * 0.3, 0.0)
			for id: int in lv.fighters:
				var f: Node3D = lv.fighters[id]
				if int(f.d["side"]) == 0 and f.d["how"] != "":
					f.global_position = lv.paths.place(lv.paths.nearest(Vector3(at.x + randf_range(-8, 8), 0, at.y + randf_range(-8, 8))))
	for id: int in lv.fighters:
		start += int(int(lv.fighters[id].d["side"]) == 0 and lv.fighters[id].d["how"] != "")
	t = 0.001
func _physics_process(dt: float) -> void:
	if t <= 0.0:
		return
	t += dt
	var lv: Node = town.level
	for id: int in lv.fighters:
		var f: Node3D = lv.fighters[id]
		if int(f.d["side"]) != 0 or f.d["how"] == "" or f.down:
			continue
		var p: Vector3 = f.global_position
		if last.has(id):
			var m: float = p.distance_to(last[id][0])
			moved += m
			if f._fired != last[id][1] or f._cool > last[id][2] + 0.2:
				shots += 1
				busy[id] = t
			all += dt
			if m < 0.3 * dt and t - float(busy.get(id, -9.0)) > 3.0:
				idle += dt
		last[id] = [p, f._fired, f._cool]
	if Settings.has_arg("look"):                              # towards the nearest flag, one of theirs if there is one
		var best: Node3D = null
		for id: int in lv.squads.banners:
			var f: Node3D = lv.fighters.get(id)
			if f and not f.down and f.global_position.distance_to(town.walker.global_position) > 6.0 and lv.sees(town.walker.cam.global_position, f.global_position + Vector3.UP * 2.6):
				if best == null or f.global_position.distance_to(town.walker.global_position) * (1.0 if f.d["side"] == 1 else 3.0) < best.global_position.distance_to(town.walker.global_position) * (1.0 if best.d["side"] == 1 else 3.0):
					best = f
		if best:
			var to: Vector3 = best.global_position - town.walker.global_position
			town.walker.rotation.y = lerp_angle(town.walker.rotation.y, atan2(-to.x, -to.z), minf(1.0, dt * 3.0))
			town.walker.arms.visible = false
			town.walker.cam.fov = clampf(1100.0 / maxf(to.length(), 1.0), 24.0, 65.0)
	if Settings.has_arg("pics") and t > 6.0 + snap * 5.0:
		snap += 1
		get_viewport().get_texture().get_image().save_jpg("res://shots/squad_%d.jpg" % snap, 0.9)
	if t > float(Settings.arg("secs", "80")):
		var up := 0
		for id: int in lv.fighters:
			up += int(int(lv.fighters[id].d["side"]) == 0 and lv.fighters[id].d["how"] != "" and not lv.fighters[id].down)
		print("SQUADS %s %s: %d of ours at the start, %d now; each walked %.0f m a minute, %.1f shots or blows a minute, just stood there %d%% of the time; %d of theirs down, flags %s" % [lv.NAME, "off" if Settings.has_arg("nosquads") else "on", start, up, moved / maxf(all, 1.0) * 60.0, shots / maxf(all, 1.0) * 60.0, int(100.0 * idle / maxf(all, 0.01)), lv._killed, lv.squads.banners.values()])
		get_tree().quit()
