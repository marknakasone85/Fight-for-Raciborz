extends RefCounted
## An explosion (borrowed from Fog Apocalypse, scripts/audio/sounds_world.gd: explosion() and its SMALL settings).

const S := preload("res://scripts/audio/synth.gd")

const SMALL := {"len": 1.6, "nw": [0.9, 0.002], "snap": [0.5, 0.004, 8000.0, 1000.0],
	"body": [1.0, 0.001, 0.09, 4000.0, 400.0, 40.0], "boom": [1.0, 90.0, 35.0, 0.04, 0.15],
	"rumble": [0.35, 0.03, 0.05, 0.35, 600.0, 150.0], "debris": [40, 0.1, 1.1, 0.12],
	"echo": [0.27, 0.25, 700.0], "drive": 3.0}


static func explosion(p: Dictionary, rate: int, rng: RandomNumberGenerator, extra: float = 0.0,
		raw: bool = false) -> PackedFloat32Array:
	var j := rng.randf_range(0.88, 1.12)
	var k := rng.randf_range(0.9, 1.1)
	var m := rng.randf_range(0.85, 1.15)
	var b := S.make(float(p["len"]) + extra, rate)
	var a: Array = p["nw"]
	b = S.nwave(b, rate, 0.0, a[0], a[1] * j)
	a = p["snap"]
	b = S.burst(b, rate, 0.0, a[0], 0.0003, a[1] * j, a[2] * k, a[2] * k * 0.6, a[3], rng)
	a = p["body"]
	b = S.burst(b, rate, 0.0005, a[0], a[1], a[2] * j, a[3] * k, a[4] * k, a[5], rng)
	a = p["boom"]
	b = S.thump(b, rate, 0.0, a[0], a[1] * k, a[2] * k, a[3] * j, 0.002, a[4] * j)
	a = p["rumble"]
	b = S.burst(b, rate, a[1], a[0] * rng.randf_range(0.8, 1.2), a[2], a[3] * j, a[4] * k, a[5], 20.0, rng)
	# the rumble rolls: a few late swells
	for i in 2:
		var t: float = a[1] + rng.randf_range(0.15, 0.6) * (1.0 + i)
		b = S.burst(b, rate, t, a[0] * rng.randf_range(0.3, 0.55), 0.08, float(a[3]) * 0.5, a[5] * 1.5, a[5], 20.0, rng)
	if p.has("debris"):
		a = p["debris"]
		b = S.crackle(b, rate, a[1], a[2], a[3], a[0], 0.003, 3000.0, rng)
	a = p["echo"]
	for e in range(0, a.size() - 2, 3):
		b = S.echo(b, rate, a[e] * m, a[e + 1] * rng.randf_range(0.85, 1.1), a[e + 2])
	if raw:
		return S.normalize(b)
	return S.finish(b, rate, 0.89, p["drive"], 14.0)


## Anti-aircraft shell bursting in the air: a sharp hollow crack, a short puff, shrapnel whizz and a long echo.
