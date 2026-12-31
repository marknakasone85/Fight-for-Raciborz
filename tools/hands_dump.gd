extends SceneTree
## The skin of one of Cryptid Forest's people that shows (hands, shins), as numbers: for tools/hands.py
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for who in a.slice(2):
		var r: ArrayMesh = load(a[0] + "/pp_%s_body.res" % who)
		for s in r.get_surface_count():
			if r.surface_get_name(s) != "hands": continue
			var q: Array = r.surface_get_arrays(s)
			var f := FileAccess.open(a[1] + "/hand_%s.json" % who, FileAccess.WRITE)
			var v := []; var n := []; var u := []; var b := []; var w := []
			for p: Vector3 in q[0]: v.append_array([p.x, p.y, p.z])
			for p: Vector3 in q[1]: n.append_array([p.x, p.y, p.z])
			for p: Vector2 in q[4]: u.append_array([p.x, p.y])
			for p in q[10]: b.append(p)
			for p in q[11]: w.append(p)
			f.store_string(JSON.stringify({"v": v, "n": n, "u": u, "b": b, "w": w, "i": Array(q[12])}))
	for sk in ["sk_young_caucasian_male", "sk_middleage_caucasian_male", "sk_old_caucasian_male"]:
		var t: Texture2D = load(a[0] + "/" + sk + ".res")
		var im := t.get_image(); if im.is_compressed(): im.decompress()
		im.save_png(a[1] + "/" + sk + ".png")
	quit()
