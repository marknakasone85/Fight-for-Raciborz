extends Node
## Everybody side by side, against a plain wall (--test=parade --who=today|now|war|old, a window): are they easy to tell apart? shots/parade_<who>_near.jpg, _back, _far (45 m away) and _night.
var town: Node3D
const SETS := {"leaders": [["hero", ""], ["leader", ""], ["pmuk", ""], ["pmjp", ""], ["ally", ""], ["ally", ""], ["ally", ""]],
	"machines": [["robot", ""], ["scout", "ru"], ["scout", "eu"], ["tank", ""], ["armcar", ""]],
	"now": [["soldier", "ru"], ["soldier", "de"], ["soldier", "eu"], ["trooper", ""], ["ally", ""], ["zomo", ""], ["striker", ""]],
	"war": [["bolshevik", ""], ["legion", ""], ["freikorps", ""], ["insurgent", ""], ["wehr", ""], ["soviet", ""], ["partisan", ""], ["upa", ""]],
	"old": [["raider", ""], ["guard", ""], ["cossack", ""], ["hajduk", ""], ["janissary", ""], ["grenadier", ""], ["prussian", ""], ["kosynier", ""], ["french", ""], ["polonais", ""], ["indigene", ""]]}
func _ready() -> void:
	var who := Settings.arg("who", "now")
	var o := Vector3(0, 260, 0)
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.arms.visible = false
	var wall := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(60, 0.2, 90)
	b.material = town._paintbox(Color(0.52, 0.53, 0.50))
	wall.mesh = b
	add_child(wall)
	wall.position = o + Vector3(0, -0.1, 20)
	var x := 0.0
	var l: Array = SETS[who]
	var all: Array[Node3D] = []
	for q: Array in l:
		var F: GDScript = load("res://scripts/folk.gd")
		var f: Node3D = (F.robot() if q[0] == "robot" else (F.scout_car(q[1]) if q[0] == "scout" else F.machine(q[0]))) if who == "machines" else F.new()
		if who != "machines":
			f.setup(q[0], (1 + all.size() * 3) if q[0] != "ally" else 12 + all.size(), q[1])
		add_child(f)
		f.position = o + Vector3((all.size() - (l.size() - 1) * 0.5) * (4.2 if who == "machines" else 0.92), 0, 0)
		f.rotation.y = PI + 0.30
		all.append(f)
	await get_tree().create_timer(1.6).timeout
	var far: float = l.size() * 0.80 if who != "machines" else 17.0
	for shot: Array in [["near", far, 25.0 if who != "machines" else 30.0], ["back", far, 25.0 if who != "machines" else 30.0], ["far", 45.0, 72.0], ["night", 9.0, 40.0]]:
		for f in all:
			f.rotation.y = (PI + 0.30) if shot[0] != "back" else 0.30
		if shot[0] == "night":
			town.sun.light_energy = 0.06
			town._env.environment.ambient_light_energy *= 0.25
		w.look_from(o + Vector3(0, 1.45, shot[1]), 0.0, (-0.09 if who != "machines" else 0.02) if shot[0] in ["near", "back"] else 0.0)
		Settings.fov = shot[2]
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		if shot[0] in ["far", "night"]:
			var k := 0.16 if shot[0] == "far" else 1.0
			var s := Vector2(im.get_width(), im.get_height())
			im = im.get_region(Rect2i(Vector2i(s * (0.5 - k * 0.5)), Vector2i(s * k)))
		im.save_jpg("res://shots/parade_%s_%s.jpg" % [who, shot[0]], 0.92)
	get_tree().quit()
