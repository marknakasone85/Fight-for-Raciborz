extends Node
## Every weapon's picture on one sheet: tests/game.pl 30 --path . --resolution 1600x900 --position 3200,2200 -- --test=icons -> shots/icons.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var A: Script = load("res://scripts/arms.gd")
	var bar: Control = load("res://scripts/weapon_bar.gd").new()
	bar.town = town
	add_child(bar)
	var sheet := CanvasLayer.new()
	sheet.layer = 50
	add_child(sheet)
	var bg := ColorRect.new()
	bg.color = Color(0.2, 0.2, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.add_child(bg)
	for i in A.LIST.size():
		var id: String = A.LIST[i]["id"]
		var t := TextureRect.new()
		t.texture = bar._icon(id)
		t.position = Vector2(20 + (i % 8) * 196, 20 + (i / 8) * 130)
		sheet.add_child(t)
		var l := Label.new()
		l.text = "%s %s" % [id, str(A.welded(id).get_aabb().size.snappedf(0.01)) if A.welded(id) else "-"]
		l.position = t.position + Vector2(0, 92)
		l.add_theme_font_size_override("font_size", 13)
		sheet.add_child(l)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://") + "/shots/icons.jpg", 0.9)
	get_tree().quit()
