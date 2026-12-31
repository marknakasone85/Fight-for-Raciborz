extends Node
## Your own hands on every kind of weapon, as you see them (--test=hands [--arms=grot,szabla,...] [--aim], a window): shots/hands_<id>.jpg
var town: Node3D
func _ready() -> void:
	var w: CharacterBody3D = town.walker
	town.hud.visible = false
	w.look_from(Vector3(-10, town.floor_at(-10, 24) + 1.6, 24), 0.4, 0.0)
	await get_tree().create_timer(2.0).timeout
	var A: Node3D = w.arms
	for id in Settings.arg("arms", "grot,ak,wz29,vis,szabla,spear,crossbow,bow,musket,komar,mace,kosa").split(","):
		var i := -1
		for k in A.LIST.size():
			if A.LIST[k]["id"] == id:
				i = k
		A.visible = true
		if not A.owned.has(i):
			A.owned.append(i)
		A.take(i)
		A.aim_wish = Settings.has_arg("aim")
		await get_tree().create_timer(0.9).timeout
		if Settings.has_arg("eat"):                        # (--eat=0.6: that long after the first bite's begun)
			A.bite()
			await get_tree().create_timer(float(Settings.arg("eat", "0.5"))).timeout
		if Settings.has_arg("shot"):                       # (--shot=0.3: that long after a shot)
			A.use()
			var was := 0.0
			var all := Settings.arg("shot", "0.3").split(",")
			for q in all.size():                           # (--shot=0.3,0.6: several, the last one's the usual picture)
				await get_tree().create_timer(float(all[q]) - was).timeout
				was = float(all[q])
				if q < all.size() - 1:
					await RenderingServer.frame_post_draw
					var j := get_viewport().get_texture().get_image()
					j.get_region(Rect2i(int(j.get_width() * 0.25), int(j.get_height() * 0.1), int(j.get_width() * 0.75), int(j.get_height() * 0.9))).save_jpg("res://shots/hands_%s_%d.jpg" % [id, q], 0.92)
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		var s := im.get_size()
		im.get_region(Rect2i(int(s.x * 0.25), int(s.y * 0.35), int(s.x * 0.75), int(s.y * 0.65))).save_jpg("res://shots/hands_%s.jpg" % id, 0.92)
	get_tree().quit()
