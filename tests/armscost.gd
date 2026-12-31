extends Node
## What your weapons and hands cost to make (--test=armscost, headless; also with --old-arms --old-hands): milliseconds as a town loads
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	for i in 2:                                             # (the second time everything's been made once)
		var a := Time.get_ticks_msec()
		var n: Node3D = load("res://scripts/arms.gd").new()
		n.town = town
		n.cam = town.walker.cam
		town.walker.cam.add_child(n)
		print("RESULT %d ms, %s" % [Time.get_ticks_msec() - a, "first" if i == 0 else "again"])
		n.queue_free()
	var h := preload("res://scripts/gunsmith.gd")
	h._meshes.clear()
	preload("res://scripts/hands.gd")._made.clear()
	var a := Time.get_ticks_msec()
	var n: Node3D = load("res://scripts/arms.gd").new()
	n.town = town
	n.cam = town.walker.cam
	town.walker.cam.add_child(n)
	print("RESULT %d ms, all of it new" % (Time.get_ticks_msec() - a))
	var slow := []
	for id: String in h.FINE:
		h._meshes.clear()
		var b := Time.get_ticks_usec()
		var m := Node3D.new()
		h.fine(id, m)
		slow.append([(Time.get_ticks_usec() - b) / 1000, id])
		m.free()
	var H := preload("res://scripts/hands.gd")
	H.real("easy", 1.0, Color(0.8, 0.6, 0.5, 0.9), Vector3(0, 0, 1))
	var d := Time.get_ticks_usec()
	for i in 10:
		H.real("easy", 1.0, Color(0.8, 0.6, 0.5, 0.9), Vector3(0.1 * i, -0.3, 1))
	print("RESULT %.1f ms for a wrist bent another way, %d corners at the wrist" % [(Time.get_ticks_usec() - d) / 10000.0, H._made.values().filter(func(x: Variant) -> bool: return x is Array)[0][4].size()])
	slow.sort()
	slow.reverse()
	print(slow)
	get_tree().quit()
