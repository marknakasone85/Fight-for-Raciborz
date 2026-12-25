extends Node
## Do letters get lost? (--test=glyphs --level=fall --stage=4, a window.) New letters are drawn again and again, in sizes nobody has used yet, twice each (two copies of the font), while something else happens in the same frame;
## if the two don't look alike, one lost some. Found 25 December 2026: "Climb down" without its C and m.
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	var lv: Node = town.level
	if lv:
		lv.god = true
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var back := ColorRect.new()
	back.color = Color.BLACK
	back.size = Vector2(700, 170)
	layer.add_child(back)
	var base: Font = ThemeDB.fallback_font
	var size := 18
	for what: String in Settings.arg("while", "none,blast,hole,shoot,people,texture").split(","):
		var lost := 0
		var n := 14
		for i in n:
			size += 1
			if size > 58:
				size = 18
			var labels: Array[Label] = []
			var fonts: Array = []
			for k in 2:
				var f := (base as FontFile).duplicate() if base is FontFile else base.duplicate()
				fonts.append(f)
				var l := Label.new()
				l.add_theme_font_override("font", f)
				l.add_theme_font_size_override("font_size", size)
				l.position = Vector2(4, 5 + k * 80)
				labels.append(l)
			var w: Vector3 = town.walker.global_position - town.walker.global_basis.z * 14.0
			match what:
				"blast": town.fx.blast(w, 1.6)
				"hole": town.fx._hole(w, Vector3.UP, 0.0)
				"shoot":
					for q in 6:
						town.fx.shoot(w + Vector3.UP * 2.0, w + Vector3(randf() * 9.0, 0, 5), {"hit": true, "normal": Vector3.UP})
				"people":
					var f: Node3D = load("res://scripts/folk.gd").new()
					f.setup("today", i + 3)
					town.add_child(f)
					f.global_position = w
				"texture":
					ImageTexture.create_from_image(Image.create_empty(256, 256, true, Image.FORMAT_RGBA8))
			labels[0].text = "Climb down Qm%d" % i
			layer.add_child(labels[0])
			await get_tree().process_frame
			await get_tree().create_timer(0.12).timeout
			labels[1].text = labels[0].text
			layer.add_child(labels[1])
			await get_tree().create_timer(0.1).timeout
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			var c := [0, 0]
			var z := float(im.get_width()) / get_viewport().get_visible_rect().size.x
			for k in 2:
				for y in range(int((4 + k * 80) * z), int((82 + k * 80) * z)):
					for x in int(690 * z):
						if im.get_pixel(x, y).r > 0.7:
							c[k] += 1
			if absf(c[0] - c[1]) > maxf(c[0], c[1]) * 0.05:
				lost += 1
				im.get_region(Rect2i(0, 0, 700, 170)).save_png("res://shots/glyph_%s_%d.png" % [what, i])
				print("   size %d: %s" % [size, c])
			for l in labels:
				l.queue_free()
		print("GLYPHS while %s: %d of %d lost letters" % [what, lost, n])
	get_tree().quit()
