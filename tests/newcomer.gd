extends SceneTree
## Somebody who has never played it: starts at the first screen, presses Play, and then knows only what the screen says (the gold diamond, the F prompt, who's red).
## Real key presses go in; only the mouse is pretended, so that it never takes yours. It isn't a test you pass: it tells you where a newcomer didn't know what to do.
## godot --headless --fixed-fps 60 --path . -s tests/newcomer.gd -- --profile=new1 --play=1920 [--secs=900]     (all of them: tests/newcomer.sh)
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	await process_frame
	var b: Node = load("res://tests/newcomer_bot.gd").new()
	root.add_child(b)
	change_scene_to_file("res://scenes/menu.tscn")
