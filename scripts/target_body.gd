extends StaticBody3D
## Another player you can hit, in a team fight: a body the guns and blades find, that passes the hit to the level.

var peer := 0
var level: Node


func hit(arm: int, dir: Vector3, at := Vector3.ZERO) -> void:
	if level and level.has_method("pvp"):
		level.pvp(peer, arm, dir, at)


func heart() -> Vector3:
	return global_position + Vector3.UP * 1.15
