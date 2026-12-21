extends Node
## Looking into one thing at a time (a scratch test): where the first few fighters are and how they're getting on.
var town: Node3D
var t := 0.0
var next := 0.0

func _ready() -> void:
	town.level.paths.finish()
	var lv: Node = town.level
	for q: Array in [[Vector3(1050, 0, -216), Vector3(833, 0, -289)], [Vector3(1050, 0, -216), Vector3(905, 0, -262)], [Vector3(905, 0, -262), Vector3(833, 0, -289)]]:
		print("joined %s %s: %s, find %d points" % [q[0], q[1], lv.paths.joined(q[0], q[1]), lv.paths.find(q[0], q[1]).size()])

func _physics_process(dt: float) -> void:
	t += dt
	town.walker.drive = Vector3.ZERO
	if t > next:
		next = t + 6.0
		var lv: Node = town.level
		for id: int in lv.fighters:
			var f: Node3D = lv.fighters[id]
			if f.d["side"] == 1:
				print("%3d s %s at %s target %d path %d/%d next %.1f open %s" % [int(t), f.kind, f.global_position.round(), f.target, f._i, f._path.size(), f._path_t, lv.paths.open(f.global_position)])
	if t > 60.0:
		get_tree().quit()
