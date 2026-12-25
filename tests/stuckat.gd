extends Node
## What's touching you there (--test=stuckat --level=X --stage=N --at="x,z;x,z", headless): walks a step to every side from each place and names what stops you.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var w: CharacterBody3D = town.walker
	if town.level:
		town.level.god = true
	for q: String in str(Settings.arg("at", "")).split(";", false):
		var c := q.split(",")
		var p := Vector3(float(c[0]), town.floor_at(float(c[0]), float(c[1])) + 0.05, float(c[1]))
		w.place(p, 0.0)
		await get_tree().create_timer(0.5).timeout
		var line := "%s floor %.2f, I'm at %.2f %.2f %.2f, cut %s paused %s: " % [q, p.y, w.global_position.x, w.global_position.y, w.global_position.z, town.level.cut.playing if town.level else false, get_tree().paused]
		for a in 8:
			var d := Vector3(cos(TAU * a / 8.0), 0, sin(TAU * a / 8.0))
			var k := KinematicCollision3D.new()
			if w.test_move(w.global_transform, d * 1.2, k):
				line += "\n     %3d deg: %.2f m, %s layer %d normal %s" % [a * 45, k.get_travel().length(), str(k.get_collider().get_path()), k.get_collider().collision_layer, k.get_normal().snappedf(0.01)]
		print(line)
	get_tree().quit()
