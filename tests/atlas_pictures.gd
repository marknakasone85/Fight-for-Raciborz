extends Node
## Paints the two maps you click on (art/atlas_centre.jpg, art/atlas_east.jpg) from the map files; do it again when a map file changes, then --import. A window:
## tests/game.pl 40 --path . --resolution 1400x1400 --position 3200,2200 -- --test=atlas_pictures --map=east     (and without --map for the town)
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	print("painting")
	var v := SubViewport.new()
	v.size = Vector2i(1400, 1400)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var c := ColorRect.new()
	c.size = Vector2(1400, 1400)
	var m: ShaderMaterial = town.hud._map._mat.duplicate()
	m.set_shader_parameter("flat_", true)
	m.set_shader_parameter("at", Vector2.ZERO)
	m.set_shader_parameter("turn", 0.0)
	m.set_shader_parameter("reach", town.half)
	m.set_shader_parameter("snow", 0.0)
	c.material = m
	v.add_child(c)
	for i in 4:
		await get_tree().process_frame
	v.get_texture().get_image().save_jpg("res://art/atlas_%s.jpg" % town.map, 0.9)
	print("PAINTED ", town.map, " half ", town.half)
	get_tree().quit()
