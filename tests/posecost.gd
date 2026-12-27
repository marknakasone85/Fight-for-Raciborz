extends Node
## What moving forty people costs the processor, without a window (--test=posecost [--old-bodies --old-heads]): milliseconds for all of them, walking, for one frame
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var F: GDScript = load("res://scripts/folk.gd")
	var all: Array = []
	for i in 40:
		var f: Node3D = F.new()
		f.setup(["soldier", "trooper", "today", "today_w"][i % 4], i, "ru" if i % 4 == 0 else "")
		town.add_child(f)
		f.global_position = town.walker.global_position + Vector3(i % 8, 0, i / 8 + 2)
		f.pace = 1.4
		f.set_process(false)
		all.append(f)
	var got: Array = []
	for n in 200:
		var t := Time.get_ticks_usec()
		for f: Node3D in all:
			f._late = 1.0
			f._process(0.016)
		got.append((Time.get_ticks_usec() - t) / 1000.0)
	got.sort()
	print("forty people: %.2f ms (the quickest quarter under %.2f)" % [got[100], got[50]])
	get_tree().quit()
