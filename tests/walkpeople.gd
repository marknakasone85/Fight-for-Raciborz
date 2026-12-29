extends Node
## Today's people on a free walk (--test=walkpeople --year=0, a window): the Rynek, a bus stop, a pavement with people talking, a couple walking. shots/wp_1..6.jpg, and how many there are
var town: Node3D
func _ready() -> void:
	var s: Node = town.get_node("Street")
	var w: CharacterBody3D = town.walker
	await get_tree().create_timer(2.0).timeout
	town.hud.visible = false
	w.arms.visible = false
	var shots: Array = [[Vector2(-8, 44), Vector2(6, 12)], [Vector2(14, 40), Vector2(0, 22)]]
	var ch: Array = town.get_node("Rynek").chairs
	shots.append([Vector2(ch[4][0].x, ch[4][0].z) + Vector2(-4.5, 3.0), Vector2(ch[4][0].x, ch[4][0].z)])
	var stop: Array = s._circles.filter(func(c: Array) -> bool: return not c[2] and c[1].size() > 2)
	var rings: Array = s._circles.filter(func(c: Array) -> bool: return c[2] and (c[0] as Vector2).length() > 80.0)
	for l: Array in [stop, rings]:
		for i in mini(2, l.size()):
			var p: Vector2 = l[i * 3 % l.size()][0]
			var best := Vector2(6, 0)
			for k in 8:                                         # from where nothing's in the way
				var q := Vector2.from_angle(TAU * k / 8.0) * 6.0
				if range(1, 7).all(func(m: int) -> bool: return town.pixel(3, p.x + q.x * m / 6.0, p.y + q.y * m / 6.0).r < 0.02):
					best = q
			shots.append([p + best, p])
	var n: int = s._walkers.size() + s._strollers.size()
	for q: Array in s._walkers:
		n += q[6].size()
	for c: Array in s._circles:
		n += c[1].size()
	print("%d people in today's town: %d on their way, %d places where they stand about" % [n, s._walkers.size(), s._circles.size()])
	var on := 0
	var all := 0
	for q: Array in s._walkers:
		if (q[0] as Node3D).visible:
			all += 1
			on += int(s._on_foot(s.f_pos(q[0])))
	print("%d of %d walkers near here are on a pavement or cobbles; %d of %d rings" % [on, all, rings.filter(func(c: Array) -> bool: return s._on_foot(c[0])).size(), rings.size()])
	for i in shots.size():
		var a: Vector2 = shots[i][0]
		var b: Vector2 = shots[i][1]
		w.look_from(Vector3(a.x, town.floor_at(a.x, a.y) + 1.65, a.y), atan2(a.x - b.x, a.y - b.y), -0.03)
		await get_tree().create_timer(1.2).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/wp_%d.jpg" % (i + 1), 0.9)
	get_tree().quit()
