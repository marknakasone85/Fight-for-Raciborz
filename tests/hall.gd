extends Node
## The brewhouse's squares (a scratch test): --test=hall: . open, o open but cut off from the yard, s shut by the list of snags, # shut
var town: Node3D
func _ready() -> void:
	var p: Object = town.level.paths
	p.finish()
	var R: Script = load("res://scripts/rooms.gd")
	var plan: Dictionary = R.brew_plan()
	var snag := {}
	for i: int in p._known_snags().get(p.key(), PackedInt32Array()):
		snag[Vector2i(i % p.W, i / p.W)] = true
	var lo: Vector2i = p.cell(Vector3(28, 0, -474))
	var hi: Vector2i = p.cell(Vector3(56, 0, -446))
	for y in range(lo.y, hi.y + 1):
		var row := ""
		for x in range(lo.x, hi.x + 1):
			var c := Vector2i(x, y)
			var w: Vector3 = p.place(c)
			var d: Vector2 = Vector2(w.x, w.z) - plan["o"]
			var u: float = d.dot(plan["x"])
			var inside: bool = u > 0.0 and u < 12.7 and absf(d.dot(plan["al"])) < 9.0
			row += ("s" if snag.has(c) else "#" if inside else "+") if p.grid.is_point_solid(c) else ("." if p.joined(w, Vector3(60, 0, -430)) else "o")
			row += " "
		print("HALL %6.1f  %s" % [p.place(Vector2i(lo.x, y)).z, row])
	print("HALL from x %.1f" % p.place(lo).x)
	get_tree().quit()
