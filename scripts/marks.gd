extends RefCounted
## Who's who (asked: the enemies must be easy to tell from your own). Every army has its colours: a wide band on both arms, a flag on the chest and the back, a band round the helmet, and
## a uniform of its own. Everybody on your side wears white and red. of(kind, army): which colours; NAMES: what the screen says when you point at somebody.
## (1943 is kept as it was asked: the enemy there is a band and not a nation, so only plain black. No Nazi signs anywhere: 1945 has the army's black cross.)

## (alpha 0.75: cloth that throws back what light there is, folk.gdshader: at dusk and at night you still see whose they are)
const WHITE := Color(0.93, 0.93, 0.90, 0.75)
const RED := Color(0.80, 0.06, 0.10, 0.75)
const BLUE := Color(0.08, 0.22, 0.66, 0.75)
const BLACK := Color(0.045, 0.045, 0.05, 0.75)
const GOLD := Color(0.96, 0.74, 0.10, 0.75)
const NAVY := Color(0.05, 0.13, 0.52, 0.75)
## From the top down
const COLOURS := {"pl": [WHITE, RED], "ru": [WHITE, BLUE, RED], "de": [BLACK, RED, GOLD], "eu": [NAVY], "red": [RED], "cross": [WHITE], "kaiser": [BLACK, WHITE, RED], "fr": [BLUE, WHITE, RED], "pr": [WHITE, BLACK],
	"turk": [RED], "sky": [Color(0.20, 0.52, 0.86, 0.75)], "mongol": [GOLD], "haiti": [BLUE, RED], "zomo": [WHITE, NAVY, WHITE], "black": [BLACK],
	"kp": [BLUE, WHITE, RED, RED, RED, WHITE, BLUE], "us": [NAVY, NAVY, NAVY, RED, WHITE, RED], "gb": [NAVY], "jp": [WHITE]}
const WHO := {"guardsman": "black", "gunman": "black", "bodyguard": "black", "kingpin": "black", "soldier": "", "bolshevik": "red", "soviet": "red", "wehr": "cross", "freikorps": "kaiser", "french": "fr", "frofficer": "fr", "grenadier": "ru", "prussian": "pr", "janissary": "turk", "akinji": "turk",
	"sipahi": "turk", "pasha": "turk", "cossack": "sky", "musketeer": "sky", "ataman": "sky", "raider": "mongol", "archer": "mongol", "heavy": "mongol", "rider": "mongol", "chief": "mongol", "tatar": "mongol",
	"zomo": "zomo", "colonel": "zomo", "upa": "black", "kruk": "black",
	"trooper": "pl", "operator": "pl", "seal": "us", "marine": "gb", "ally": "pl", "guard": "pl", "bowman": "pl", "captain": "pl", "hajduk": "pl", "hussar": "pl", "kosynier": "pl", "polonais": "pl", "legion": "pl", "insurgent": "pl", "partisan": "pl", "striker": "pl", "hero": "pl", "president": "pl", "leader": "us", "pmuk": "gb", "pmjp": "jp", "clerk": "eu",
	"indigene": "haiti", "maroon": "haiti", "capois": "haiti", "player": "pl"}
## The armies of 2027 and 2032 (North Korea's only in 2032: asked, 1 January 2027): [coat, helmet, the flag's name]
const ARMY := {"ru": [Color(0.24, 0.29, 0.17), Color(0.20, 0.25, 0.14)], "de": [Color(0.42, 0.43, 0.40), Color(0.33, 0.34, 0.32)], "eu": [Color(0.20, 0.29, 0.47), Color(0.13, 0.24, 0.58)],
	"kp": [Color(0.47, 0.41, 0.26), Color(0.38, 0.33, 0.20)]}
const NAMES := {"soldier/ru": "Russian soldier", "soldier/de": "German soldier", "soldier/eu": "EU soldier", "soldier/kp": "North Korean soldier", "bolshevik": "Red Army soldier", "soviet": "Soviet soldier", "wehr": "German soldier", "freikorps": "Freikorps soldier",
	"french": "French soldier", "frofficer": "French officer", "grenadier": "Russian grenadier", "prussian": "Prussian soldier", "janissary": "Janissary", "akinji": "Turkish raider", "sipahi": "Turkish horseman", "pasha": "The Pasha",
	"cossack": "Cossack", "musketeer": "Cossack with a musket", "ataman": "The ataman", "raider": "Mongol warrior", "archer": "Mongol archer", "heavy": "Mongol in armour", "rider": "Mongol horseman", "chief": "The Mongol chief", "tatar": "Tatar horseman",
	"zomo": "Riot policeman", "guardsman": "One of the dictator's guards", "gunman": "Kidnapper", "bodyguard": "Bodyguard", "kingpin": "The kidnappers' leader", "upa": "One of the band", "kruk": "The band's leader", "utopek": "Drowned man", "strzyga": "The strzyga", "leszy": "The leszy", "leszyfriend": "The leszy", "bies": "The bies", "smok": "The dragon", "mothman": "The moth man", "witch": "Witch", "babajaga": "Baba Jaga", "bigfoot": "Bigfoot", "bear": "Bear", "wolf": "Wolf", "skrzat": "Cellar goblin", "basilisk": "The basilisk", "poludnica": "The noon lady", "scout": "Armoured car", "armcar": "Armoured car", "tank": "Tank",
	"drone": "Drone", "robot": "Walking robot", "hydrant": "Water cannon", "ram": "The ram", "fieldgun": "Cannon"}


static func of(kind: String, army := "") -> String:
	return army if kind == "soldier" and army != "" else str(WHO.get(kind, ""))


# ------------------------------------------------------------------ drawing them (into a mesh painted by vertex: folk.gd)
## A flat piece, a hair's breadth off what's under it: middle, half its width, half its height
static func quad(st: SurfaceTool, o: Vector3, u: Vector3, v: Vector3, c: Color) -> void:
	st.set_smooth_group(-1)
	st.set_color(c)
	for p: Vector3 in [o - u - v, o + u + v, o + u - v, o - u - v, o - u + v, o + u + v]:
		st.add_vertex(p)


static func star(st: SurfaceTool, o: Vector3, u: Vector3, v: Vector3, r: float, c: Color) -> void:
	st.set_smooth_group(-1)
	st.set_color(c)
	for i in 10:
		var a := PI / 2 + TAU * i / 10.0
		var b := PI / 2 + TAU * (i + 1) / 10.0
		for p: Vector3 in [o, o + (u * cos(a) + v * sin(a)) * (r if i % 2 == 0 else r * 0.42), o + (u * cos(b) + v * sin(b)) * (r if i % 2 == 1 else r * 0.42)]:
			st.add_vertex(p)


## A flag: middle, across, up, and out of the cloth (all of length 1), how wide and how high
static func flag(st: SurfaceTool, what: String, o: Vector3, u: Vector3, v: Vector3, n: Vector3, w: float, h: float) -> void:
	var l: Array = COLOURS[what]
	quad(st, o, u * (w * 0.5 + minf(0.007, w * 0.06)), v * (h * 0.5 + minf(0.007, w * 0.06)), Color(0.10, 0.10, 0.10))          # a dark edge, so it stands out
	if what == "us":                                      # thirteen stripes and the blue corner
		l = []
		for i in 13:
			l.append(RED if i % 2 == 0 else WHITE)
	for i in l.size():
		quad(st, o + v * h * (0.5 - (i + 0.5) / l.size()) + n * 0.003, u * w * 0.5, v * h * 0.5 / l.size(), l[i])
	var m := o + n * 0.006
	match what:
		"us":
			quad(st, m - u * w * 0.29 + v * h * 0.23, u * w * 0.21, v * h * 0.27, NAVY)
			for i in 12:
				quad(st, m + n * 0.002 + u * w * (-0.44 + 0.10 * (i % 4)) + v * h * (0.40 - 0.16 * (i / 4)), u * h * 0.028, v * h * 0.028, WHITE)
		"gb":                                            # the crosses: white slanting, red upright with a white edge
			for s: float in [-1.0, 1.0]:
				var d := (u * w * 0.5 + v * h * 0.5 * s)
				var e := (u * h * 0.5 - v * w * 0.5 * s).normalized()
				quad(st, m, d, e * h * 0.075, WHITE)
				quad(st, m + n * 0.001, d, e * h * 0.026, RED)
			quad(st, m + n * 0.002, u * w * 0.5, v * h * 0.17, WHITE)
			quad(st, m + n * 0.002, u * h * 0.17, v * h * 0.5, WHITE)
			quad(st, m + n * 0.003, u * w * 0.5, v * h * 0.10, RED)
			quad(st, m + n * 0.003, u * h * 0.10, v * h * 0.5, RED)
		"jp":
			for i in 12:
				quad(st, m, (u * cos(PI * i / 12.0) + v * sin(PI * i / 12.0)) * h * 0.30, (v * cos(PI * i / 12.0) - u * sin(PI * i / 12.0)) * h * 0.09, RED)
		"eu":                                            # a ring of gold stars
			for i in 12:
				var a := TAU * i / 12.0
				star(st, m + (u * cos(a) + v * sin(a)) * h * 0.34, u, v, h * 0.085, GOLD)
		"cross":
			quad(st, m, u * h * 0.36, v * h * 0.11, BLACK)
			quad(st, m + n * 0.001, u * h * 0.11, v * h * 0.36, BLACK)
		"red":
			star(st, m, u, v, h * 0.32, GOLD)
		"kp":                                            # a red star on a white round, towards the pole
			for i in 8:
				quad(st, m - u * w * 0.16, (u * cos(PI * i / 8.0) + v * sin(PI * i / 8.0)) * h * 0.20, (v * cos(PI * i / 8.0) - u * sin(PI * i / 8.0)) * h * 0.08, WHITE)
			star(st, m + n * 0.002 - u * w * 0.16, u, v, h * 0.19, RED)
		"turk":                                          # a crescent and a star
			for i in 11:
				var a := deg_to_rad(50.0 + 26.0 * i)
				quad(st, m + (u * cos(a) + v * sin(a)) * h * 0.26 - u * w * 0.08, u * h * 0.055, v * h * 0.055, WHITE)
			star(st, m + u * w * 0.16, u, v, h * 0.13, WHITE)


## Round something: from y0 up to y1, as wide as rx and rz at both ends
static func ring(st: SurfaceTool, what: String, y0: float, y1: float, lo: Vector2, hi: Vector2, x := 0.0, z := 0.0) -> void:
	var l: Array = COLOURS[what]
	var sides := 14
	for i in l.size():
		var ka := 1.0 - float(i) / l.size()
		var kb := 1.0 - float(i + 1) / l.size()
		var a := lo.lerp(hi, ka)
		var b := lo.lerp(hi, kb)
		st.set_smooth_group(900 + i)
		st.set_color(l[i])
		for k in sides:
			var p := TAU * k / sides
			var q := TAU * (k + 1) / sides
			var va := func(r: Vector2, t: float, ky: float) -> Vector3: return Vector3(x + cos(t) * r.x, lerpf(y0, y1, ky), z + sin(t) * r.y)
			for v: Vector3 in [va.call(b, p, kb), va.call(a, p, ka), va.call(a, q, ka), va.call(b, p, kb), va.call(a, q, ka), va.call(b, q, kb)]:
				st.add_vertex(v)


## The band on an arm, from just under the shoulder: with its sign on both sides and in front, so you see it whichever way he stands
static func band(st: SurfaceTool, what: String, wide := 1.0) -> void:
	if not COLOURS.has(what):
		return
	ring(st, what, -0.245, -0.095, Vector2(0.066, 0.070) * wide, Vector2(0.077, 0.081) * wide)
	for i in 4:
		var n := Vector3(cos(PI * 0.5 * i), 0, sin(PI * 0.5 * i))
		var u := Vector3(-n.z, 0, n.x)
		var o := n * 0.079 * wide + Vector3(0, -0.170, 0)
		match what:
			"eu":
				for j in 6:
					var a := TAU * j / 6.0
					star(st, o + (u * cos(a) + Vector3.UP * sin(a)) * 0.036, u, Vector3.UP, 0.014, GOLD)
			"us":
				for j in 3:
					star(st, o + Vector3(0, 0.040, 0) + u * 0.030 * (j - 1), u, Vector3.UP, 0.015, WHITE)
			"gb":
				quad(st, o, u * 0.050, Vector3.UP * 0.020, WHITE)
				quad(st, o, u * 0.020, Vector3.UP * 0.062, WHITE)
				quad(st, o + n * 0.001, u * 0.050, Vector3.UP * 0.011, RED)
				quad(st, o + n * 0.001, u * 0.011, Vector3.UP * 0.062, RED)
			"jp":
				for j in 8:
					quad(st, o, (u * cos(PI * j / 8.0) + Vector3.UP * sin(PI * j / 8.0)) * 0.040, (Vector3.UP * cos(PI * j / 8.0) - u * sin(PI * j / 8.0)) * 0.016, RED)
			"cross":
				quad(st, o, u * 0.044, Vector3.UP * 0.013, BLACK)
				quad(st, o + n * 0.001, u * 0.013, Vector3.UP * 0.044, BLACK)
			"red":
				star(st, o, u, Vector3.UP, 0.040, GOLD)
			"kp":
				for j in 8:
					quad(st, o, (u * cos(PI * j / 8.0) + Vector3.UP * sin(PI * j / 8.0)) * 0.042, (Vector3.UP * cos(PI * j / 8.0) - u * sin(PI * j / 8.0)) * 0.017, WHITE)
				star(st, o + n * 0.001, u, Vector3.UP, 0.038, RED)
			"turk":
				star(st, o, u, Vector3.UP, 0.034, WHITE)


## An army's flag as a picture, for the big ones they carry (squads.gd) and the small map: its colours from the top down, and its sign
static var _cloth := {}
static func cloth(what: String) -> Texture2D:
	if _cloth.has(what):
		return _cloth[what]
	if what in ["pl", "us", "gb", "jp", "haiti"]:
		_cloth[what] = load("res://scripts/nametag.gd").flag("ht" if what == "haiti" else what)
		return _cloth[what]
	var l: Array = COLOURS[what]
	var im := Image.create_empty(96, 60, false, Image.FORMAT_RGBA8)
	for y in 60:
		for x in 96:
			var c: Color = l[mini(l.size() - 1, y * l.size() / 60)]
			var p := Vector2((x - 47.5) / 60.0, (y - 29.5) / 60.0)
			match what:
				"cross":                                          # the army's cross on field grey: nothing else
					c = Color(0.36, 0.38, 0.35)
					if minf(absf(p.x), absf(p.y)) < 0.105 and maxf(absf(p.x), absf(p.y)) < 0.375:
						c = WHITE
					if minf(absf(p.x), absf(p.y)) < 0.065 and maxf(absf(p.x), absf(p.y)) < 0.340:
						c = BLACK
				"kp":
					c = BLUE if absf(p.y) > 0.36 else (WHITE if absf(p.y) > 0.31 else RED)
					if (p - Vector2(-0.22, 0)).length() < 0.235:
						c = RED if _in_star(p - Vector2(-0.22, 0), 0.215) else WHITE
				"red":
					c = GOLD if _in_star(p - Vector2(-0.45, -0.18), 0.20) else c
				"eu":
					for i in 12:
						if _in_star(p - Vector2(cos(TAU * i / 12.0), sin(TAU * i / 12.0)) * 0.32, 0.075):
							c = GOLD
				"turk":
					if (p - Vector2(-0.12, 0)).length() < 0.29 and (p - Vector2(-0.03, 0)).length() > 0.235 or _in_star(p - Vector2(0.19, 0), 0.12):
						c = WHITE
				"sky":
					if minf(absf(p.x), absf(p.y)) < 0.05 and maxf(absf(p.x), absf(p.y)) < 0.36:
						c = GOLD
				"mongol":                                         # a dark sun on yellow
					c = BLACK if p.length() < 0.17 or (p.length() < 0.33 and p.length() > 0.28) else c
			if x < 2 or y < 2 or x >= 94 or y >= 58:
				c = Color(0.05, 0.05, 0.06)
			im.set_pixel(x, y, Color(c.r, c.g, c.b))
	im.generate_mipmaps()
	_cloth[what] = ImageTexture.create_from_image(im)
	return _cloth[what]


static func _in_star(p: Vector2, r: float) -> bool:          # five points, one of them up
	var a := fposmod(p.angle() + PI * 0.5 + TAU / 10.0, TAU / 5.0) - TAU / 10.0
	return p.length() < r * lerpf(1.0, 0.40, absf(a) / (TAU / 10.0))
