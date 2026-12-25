extends RefCounted
## Hair that looks like hair (asked, December 2026; it used to be a swimming cap): the head's own shape (face.gd), pushed out where hair grows and ending in a hairline: over the forehead, down to the sideburns, round the ears, to the
## nape. The surface runs in locks, and each lock has its own shade. The numbers are metres from the bottom of the head; the front is -z.

const Face := preload("res://scripts/face.gd")
## The hairline: [degrees from the front, how high]
const LINES := {
	"short": [[0, 0.229], [18, 0.233], [34, 0.238], [50, 0.226], [60, 0.196], [68, 0.158], [78, 0.146], [86, 0.166], [94, 0.184], [110, 0.176], [122, 0.120], [138, 0.082], [180, 0.070]],
	"back": [[0, 0.240], [20, 0.246], [38, 0.250], [54, 0.230], [62, 0.198], [70, 0.160], [80, 0.146], [88, 0.168], [96, 0.184], [110, 0.176], [122, 0.116], [138, 0.074], [180, 0.060]],
	"thin": [[0, 0.262], [20, 0.264], [40, 0.262], [56, 0.236], [64, 0.200], [71, 0.162], [80, 0.150], [88, 0.170], [96, 0.184], [110, 0.176], [122, 0.120], [138, 0.084], [180, 0.074]],
	"long": [[0, 0.236], [16, 0.233], [30, 0.224], [44, 0.202], [56, 0.150], [66, 0.060], [76, -0.030], [90, -0.090], [120, -0.125], [180, -0.140]],
	"bun": [[0, 0.234], [20, 0.236], [38, 0.236], [54, 0.216], [66, 0.186], [80, 0.178], [96, 0.184], [112, 0.150], [130, 0.100], [180, 0.088]]}


static func _line(name: String, a: float) -> float:
	var l: Array = LINES[name]
	for i in l.size() - 1:
		if a <= l[i + 1][0]:
			return lerpf(l[i][1], l[i + 1][1], smoothstep(float(l[i][0]), float(l[i + 1][0]), a))
	return l[-1][1]


## how: "short", "back" (combed), "thin", "long", "bun"; thick: how far it stands out; n: whose hair it is; flat: something's worn on top of it
static func grow(st: SurfaceTool, how: String, c: Color, thick: float, n: int, flat := false) -> void:
	var around := 52
	var down := 10
	var top := 0.272
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + n * 31
	var phase := PackedFloat32Array()
	for i in 6:
		phase.append(rng.randf() * TAU)
	var part_at := 0.030 * (1.0 if n % 2 == 0 else -1.0)
	var rows: Array = []
	var tints: Array = []
	for j in down + 1:
		var t := float(j) / down
		var row := PackedVector3Array()
		var tint := PackedColorArray()
		for i in around:
			var a := TAU * i / around                         # 0 in front
			var deg := rad_to_deg(a if a <= PI else TAU - a)
			var low := _line(how, deg)
			# the head's shape is laid on from the crown down, the points closer together where it's steep
			var y := low + (top - low) * cos(t * PI * 0.5) if t < 1.0 else low
			var p := Face._plain(minf(y, 0.2715))
			if y < 0.12:                                       # (below the jaw it hangs, it doesn't follow the neck)
				p.x = maxf(p.x, 0.076)
				p.y = maxf(p.y, 0.084)
				p.z = maxf(p.z, 0.0)
			var lock := sin(a * 9.0 + phase[0] + t * 2.2) * 0.5 + sin(a * 17.0 + phase[1] - t * 3.0) * 0.32 + sin(a * 29.0 + phase[2] + t * 5.0) * 0.18
			var o := thick * (1.0 + 0.30 * lock)
			var front := smoothstep(70.0, 10.0, deg)
			if how == "short" and not flat:                    # higher in front, over to one side
				o += thick * 0.75 * front * smoothstep(0.95, 0.35, t) * smoothstep(0.0, 0.25, t)
			elif how == "back" and not flat:
				o += thick * 0.55 * front * smoothstep(1.0, 0.4, t)
			elif how == "long":
				o += thick * 0.65 * smoothstep(0.16, 0.0, y) + 0.004 * sin(y * 46.0 + phase[3])
			if t > 0.80:                                        # it comes to the skin at the edge
				o = lerpf(o, 0.0012 if how != "long" else o * 0.65, smoothstep(0.80, 1.0, t))
			var q := Vector3(sin(a) * (p.x + o), y + o * 0.9 * cos(t * PI * 0.5), p.z - cos(a) * (p.y + o))
			if how in ["short", "back"] and not flat and n % 3 != 1:        # a parting
				q.y -= 0.0045 * exp(-pow((q.x - part_at) / 0.0055, 2.0)) * smoothstep(0.75, 0.2, t) * smoothstep(0.07, -0.03, q.z)
			row.append(q)
			var shade := 0.84 + 0.26 * lock + 0.10 * sin(a * 41.0 + phase[4])
			tint.append(Color(c.r * shade, c.g * shade, c.b * shade, c.a))
		rows.append(row)
		tints.append(tint)
	st.set_smooth_group(7300)
	for j in down:
		for i in around:
			var k := (i + 1) % around
			for q: Array in [[j, i], [j + 1, k], [j + 1, i], [j, i], [j, k], [j + 1, k]]:
				st.set_color(tints[q[0]][q[1]])
				st.add_vertex(rows[q[0]][q[1]])
	if how == "bun":
		Face.ball(st, Vector3(0, 0.205, 0.128), Vector3(0.040, 0.038, 0.034), Color(c.r * 0.9, c.g * 0.9, c.b * 0.9, c.a), 16, 10)
