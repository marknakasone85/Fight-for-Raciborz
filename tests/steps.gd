extends Node
## Cliffs on the paths (--test=steps): places next to each other that people walk between although one stands more than --high (1.2 m) above the other. --box="x0,z0,x1,z1" draws the heights there.
var town: Node3D

func _ready() -> void:
	var p: RefCounted = town.level.paths
	p.finish()
	var high := float(Settings.arg("high", "1.2"))
	var n := 0
	var where := {}
	for j in p.H - 1:
		for i in p.W - 1:
			if p.grid.is_point_solid(Vector2i(i, j)):
				continue
			var a: Vector3 = p.place(Vector2i(i, j))
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				if p.grid.is_point_solid(Vector2i(i, j) + d):
					continue
				var b: Vector3 = p.place(Vector2i(i, j) + d)
				if absf(a.y - b.y) > high:
					n += 1
					var k := Vector2i(int(a.x / 20.0) * 20, int(a.z / 20.0) * 20)
					where[k] = maxf(where.get(k, 0.0), absf(a.y - b.y))
	print("CLIFFS %s: %d, water at %.1f: %s" % [town.level_name, n, town.river, str(where).left(1500)])
	if Settings.has_arg("box"):
		var b: PackedStringArray = str(Settings.arg("box")).split(",")
		var z := float(b[1])
		while z < float(b[3]):
			var row := "%5d " % int(z)
			var x := float(b[0])
			while x < float(b[2]):
				row += ("%3d" % roundi(town.floor_at(x, z))) + ("." if p.open(Vector3(x, 0, z)) else "#")
				x += 3.0
			print(row)
			z += 3.0
	get_tree().quit()
