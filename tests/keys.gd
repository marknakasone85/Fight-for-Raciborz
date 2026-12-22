extends Node
## Do the keys move you? (tests/game.pl 30 --headless --path . -- --test=keys --level=1920) Presses W, A, S, D and the arrows, one by one.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	town.level.god = true
	var w: CharacterBody3D = town.walker
	var bad := 0
	for q: Array in [[KEY_W, Vector3.FORWARD], [KEY_S, Vector3.BACK], [KEY_A, Vector3.LEFT], [KEY_D, Vector3.RIGHT], [KEY_UP, Vector3.FORWARD], [KEY_DOWN, Vector3.BACK], [KEY_LEFT, Vector3.LEFT], [KEY_RIGHT, Vector3.RIGHT]]:
		w.place(town.level._home() + Vector3.UP * 0.3, 0.0)
		await get_tree().create_timer(0.3).timeout
		var from := w.global_position
		for down: bool in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = q[0]
			e.keycode = q[0]
			e.pressed = down
			Input.parse_input_event(e)
			await get_tree().create_timer(0.7 if down else 0.1).timeout
		var went := (w.global_position - from).dot(q[1])
		bad += int(went < 0.8)
		print("%s %s moved me %.1f m" % ["ok  " if went >= 0.8 else "BAD ", OS.get_keycode_string(q[0]), went])
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
