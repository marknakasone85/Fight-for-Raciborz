extends Node
## Frames a second in front of a full camp, the crowd running out (--test=campfps --season=winter --level=pocket --stage=1, a window, --disable-vsync before the --, nothing else running)
var town: Node3D
var n := 0
var slow := 0.0


func _process(dt: float) -> void:
	n += 1
	slow = maxf(slow, dt)


func count(what: String, secs: float) -> void:
	n = 0
	slow = 0.0
	var t := Time.get_ticks_usec()
	await get_tree().create_timer(secs).timeout
	print("FPS %s: %.0f, the slowest frame %.0f ms, %d fighters" % [what, n * 1e6 / (Time.get_ticks_usec() - t), slow * 1000.0, town.level.fighters.size()])


func _ready() -> void:
	var lv: Node = town.level
	var w: CharacterBody3D = town.walker
	lv.god = true
	await get_tree().create_timer(4.0).timeout
	await count("in the castle's yard", 4.0)
	var b: Dictionary = lv._built[1]
	var eye: Vector2 = b["gate"] + b["out"] * 22.0 + Vector2(8, 0)
	w.place(Vector3(eye.x, town.floor_at(eye.x, eye.y) + 0.2, eye.y), 0.15)
	await get_tree().create_timer(2.0).timeout
	await count("the stadium, fighting", 5.0)
	for id: int in lv._camps[1]["guards"].duplicate():
		if lv.fighters.has(id):
			lv._fell(id, Vector3.FORWARD)
	await get_tree().create_timer(1.0).timeout
	lv._show({"open": int(lv.view["open"]) | 2})
	lv.paths.add(b["cells"], false)
	lv._rejoin()
	await count("the crowd running out", 9.0)
	get_tree().quit()
