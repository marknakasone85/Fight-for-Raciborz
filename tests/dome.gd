extends Node
## The round restaurant on the Rynek (--test=dome --season=christmas): walks in by the door, sits down at the free table, eats all eight, gets up, walks out again. In a window: pictures, shots/dome_<n>.jpg
var town: Node3D
var n := 0
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func snap() -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/dome_%d.jpg" % n, 0.9)
	n += 1


func wait(s: float) -> void:
	await get_tree().create_timer(s, false, true).timeout


## Towards a place, as somebody holding W: gives how near it got
func go(to: Vector3, secs: float) -> float:
	var w: CharacterBody3D = town.walker
	var t := 0.0
	var near := 1e9
	while t < secs:
		var d := Vector3(to.x - w.global_position.x, 0, to.z - w.global_position.z)
		near = minf(near, d.length())
		if d.length() < 0.35:
			break
		w.drive = d.normalized() * 2.9
		await get_tree().physics_frame
		t += 1.0 / 60.0
	w.drive = Vector3.INF
	return near


func _ready() -> void:
	await wait(2.0)
	var w: CharacterBody3D = town.walker
	var d: Node3D = town.dome()
	say(d != null, "it's there")
	town.hud.visible = false
	w.arms.visible = false
	var door: float = d.ang(d.DOOR + 0.5)
	for q: Array in [[d.spot(1.5, 13.0, 1.7), PI * 0.5 - 1.5 , 0.06], [d.spot(door + 0.12, 8.5, 1.7), 0, 0.05], [d.spot(PI * 0.5 - 0.1, 3.9, 1.35), 0, 0.10], [d.spot(PI * 0.5 + 0.9, 3.0, 1.65), 0, 0.22], [d.spot(-0.4, 3.2, 1.65), 0, -0.05]]:
		w.flying = true
		var c := Vector2(d.AT.x - q[0].x, d.AT.y - q[0].z)
		w.look_from(q[0], atan2(-c.x, -c.y), q[2])
		await wait(0.5)
		await snap()
	w.flying = false
	w.frozen = false                                       # (look_from() stops you)
	var out: Vector3 = d.spot(door, 7.0, 0.1)
	w.place(out, 0.0)
	await wait(0.5)
	say(await go(d.spot(door, 3.0, 0.0), 5.0) < 0.5, "in by the door")
	say(d.inside(w.global_position), "inside")
	for a: float in [door + 0.9, door + 1.8, door + 2.6]:
		say(await go(d.spot(a, 2.55, 0.0), 5.0) < 0.6, "round the bar")
	say(await go(d._seat_at(), 5.0) < 1.4, "to the free table")
	say(d.hint() != "", "F: " + d.hint())
	d.use()
	await wait(0.5)
	await snap()
	w.rotation.y = 0.35
	w.cam.rotation.x = 0.02
	w._pitch = 0.02
	await wait(0.4)
	await snap()
	w.rotation.y = PI
	w._pitch = -0.42
	w.cam.rotation.x = -0.42
	for i in 8:
		d.use()
		await wait(0.3)
		if i == 1:
			await snap()
		await wait(0.5)
	say(d._left == 0, "all eight eaten")
	d.use()
	await wait(0.3)
	say(not d._sitting and not w.tied and w.fits(w.global_position), "up again, with room to stand")
	for a: float in [door + 2.6, door + 1.8, door + 0.9, door]:
		await go(d.spot(a, 2.55, 0.0), 5.0)
	say(await go(out, 6.0) < 0.5, "and out again")
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d BAD" % bad))
	get_tree().quit()
