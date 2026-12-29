extends RefCounted
## The sounds of 1241, made in code from the blocks in synth.gd. make(name, variant) runs on a background thread.

const S := preload("res://scripts/audio/synth.gd")
const GUNS := preload("res://scripts/audio/sounds_weapons.gd")
const BLAST := preload("res://scripts/audio/sounds_blast.gd")
const R := 22050

## name -> [variants, loudness in dB, how near it's at full volume (m), how far it's heard (m)]
const LIST := {
	"swing": [10, -10.0, 2.0, 30.0], "clang": [10, -5.0, 4.0, 120.0], "hit": [4, -4.0, 3.0, 60.0], "twang": [3, -7.0, 3.0, 70.0], "thunk": [6, -6.0, 3.0, 80.0],
	"hurt": [3, -5.0, 3.0, 60.0], "shout": [4, -5.0, 7.0, 200.0], "horn": [2, 0.0, 40.0, 900.0], "bell": [2, 0.0, 40.0, 1200.0], "groan": [4, -6.0, 5.0, 90.0], "splash": [2, -5.0, 4.0, 90.0],
	"hoof": [4, -7.0, 5.0, 120.0], "step": [5, -17.0, 2.0, 25.0], "coin": [4, -9.0, 3.0, 30.0], "boom": [3, 0.0, 14.0, 300.0], "break": [1, 1.0, 20.0, 400.0], "cheer": [4, -3.0, 14.0, 300.0], "eat": [2, -11.0, 2.0, 15.0],
	"tick": [1, -8.0, 1.0, 1.0], "glint": [1, -7.0, 14.0, 220.0], "roar": [2, -1.0, 16.0, 260.0], "flame": [1, -3.0, 9.0, 120.0], "gulp": [2, -3.0, 9.0, 90.0], "kill": [1, -9.0, 1.0, 1.0], "heart": [1, -6.0, 1.0, 1.0],
	"rifle": [4, -2.0, 6.0, 700.0], "pistol": [3, -4.0, 4.0, 400.0], "musket": [3, 0.0, 8.0, 900.0], "mg": [4, -2.0, 8.0, 900.0], "blast": [3, -1.0, 20.0, 1500.0], "whistle": [2, -6.0, 10.0, 300.0], "rocket": [2, 0.0, 12.0, 900.0],
	"growl": [3, -3.0, 6.0, 120.0], "howl": [3, -4.0, 14.0, 500.0], "hiss": [2, -4.0, 5.0, 90.0], "cackle": [3, -5.0, 7.0, 180.0], "flutter": [2, -6.0, 6.0, 120.0], "hex": [2, -7.0, 5.0, 160.0], "pour": [1, -8.0, 2.0, 25.0], "doom": [3, -1.0, 1.0, 1.0],
	"engine": [1, -9.0, 4.0, 120.0], "drone": [1, -9.0, 6.0, 140.0], "radio": [1, -10.0, 2.0, 30.0],
	"wind": [1, -20.0, 1.0, 1.0], "fire": [1, -11.0, 2.5, 26.0], "bees": [1, -8.0, 2.5, 30.0],
	"bird": [10, -15.0, 7.0, 90.0], "crow": [3, -10.0, 9.0, 160.0], "owl": [3, -11.0, 9.0, 140.0], "dog": [3, -12.0, 16.0, 260.0], "cock": [1, -12.0, 16.0, 260.0], "faraway": [3, -3.0, 60.0, 500.0],
	"water": [1, -13.0, 1.0, 1.0], "crickets": [1, -24.0, 1.0, 1.0], "murmur": [1, -17.0, 1.0, 1.0], "panic": [3, -7.0, 7.0, 75.0],
	"step_grass": [5, -18.0, 2.0, 25.0], "step_snow": [5, -14.0, 2.0, 25.0], "step_wood": [4, -13.0, 2.5, 30.0], "step_hall": [4, -12.0, 4.0, 40.0], "door": [1, -7.0, 3.0, 40.0], "organ": [1, -10.0, 1.0, 1.0], "drums": [1, -13.0, 1.0, 1.0], "feast": [1, -9.0, 1.0, 1.0],
	"iron": [6, -4.0, 6.0, 200.0], "scrap": [4, -5.0, 7.0, 160.0], "anvil": [4, -6.0, 4.0, 90.0], "draw": [3, -8.0, 2.0, 20.0], "ready": [3, -12.0, 2.0, 20.0], "case": [3, -15.0, 1.5, 12.0],
	"mosin": [4, -1.0, 7.0, 700.0], "ppsh": [4, -3.0, 5.0, 450.0], "ak": [4, -2.0, 6.0, 700.0], "smg": [3, -4.0, 4.0, 350.0], "cannon": [2, 3.0, 24.0, 1500.0], "reload": [3, -9.0, 2.0, 18.0],
	"rifle_far": [2, 2.0, 18.0, 900.0], "mg_far": [2, 2.0, 20.0, 900.0], "ak_far": [2, 2.0, 18.0, 900.0], "neigh": [1, -5.0, 6.0, 160.0], "arrows": [1, -4.0, 6.0, 90.0], "sheep": [1, -12.0, 12.0, 160.0], "cow": [1, -12.0, 14.0, 220.0],
	"toot": [1, -2.0, 24.0, 900.0],
	"tankengine": [1, -5.0, 6.0, 170.0], "helicopter": [1, -6.0, 10.0, 260.0], "steam": [1, -8.0, 6.0, 130.0], "birds": [1, -20.0, 1.0, 1.0], "cafe": [1, -15.0, 1.0, 1.0], "triumph": [1, -5.0, 1.0, 1.0], "peal": [1, -6.0, 1.0, 1.0],
	"rubble": [3, -1.0, 18.0, 600.0], "splinter": [2, 0.0, 14.0, 300.0], "chant": [1, -4.0, 16.0, 300.0], "crowd": [1, -13.0, 1.0, 1.0],
}
## These are recordings (data/sounds/, tools/sounds.py, SOUNDS.md); all the others are made in code
const RECORDED := ["swing", "clang", "thunk", "coin", "cheer", "iron", "scrap", "anvil", "draw", "ready", "case", "rubble", "splinter", "chant", "crowd",
	"rifle", "pistol", "musket", "mg", "mosin", "ppsh", "ak", "smg", "cannon", "reload", "rifle_far", "mg_far", "ak_far", "blast", "faraway", "rocket", "twang", "arrows", "hoof", "neigh", "howl", "cock", "sheep", "cow", "owl", "bell",
	"step", "step_grass", "step_snow", "step_wood", "step_hall", "door", "engine", "tankengine", "drone", "helicopter", "radio", "steam", "water", "wind", "birds", "panic", "murmur", "cafe", "triumph", "peal"]
const MP3 := ["cheer", "chant", "crowd", "engine", "tankengine", "drone", "helicopter", "radio", "steam", "water", "wind", "birds", "panic", "murmur", "cafe", "triumph", "peal"]          # the rest are wav
## What's played along with what
const WITH := {"blast": "rubble", "break": "splinter"}
## Black powder (1648): a slower, deeper bang than a rifle's, and a long roll back off the hills
const MUSKET := {"len": 1.7, "nw": [0.8, 0.0012], "snap": [0.3, 0.005, 6000.0, 900.0],
	"blast": [1.0, 0.0009, 0.085, 2600.0, 380.0, 40.0], "boom": [1.0, 82.0, 30.0, 0.04, 0.16],
	"mech": [0.10, 0.0, 1500.0], "tail": [0.32, 0.03, 0.07, 0.5, 800.0, 220.0, 40.0],
	"echo": [0.28, 0.3, 800.0, 0.62, 0.2, 500.0], "drive": 2.4}
const LOOPS := ["wind", "fire", "bees", "water", "crickets", "murmur", "panic", "organ", "drums", "feast", "engine", "drone", "radio", "crowd", "tankengine", "helicopter", "steam", "birds", "cafe"]
## From this far on (m) you hear a shot's roll and not its crack
const FAR := 75.0


static func make(name: String, v: int) -> AudioStreamWAV:
	var g := RandomNumberGenerator.new()
	g.seed = hash(name) + v * 7919
	var b: PackedFloat32Array
	var up := 1.0 + 0.07 * (v - 1.0)
	match name:
		"rifle":
			return S.to_wav(GUNS.gun(GUNS.RIFLE, R, g), R)
		"pistol":
			return S.to_wav(GUNS.gun(GUNS.SMG, R, g), R)
		"musket":
			return S.to_wav(GUNS.gun(MUSKET, R, g), R)
		"mg":
			return S.to_wav(GUNS.gun(GUNS.MG, R, g), R)
		"blast":
			return S.to_wav(BLAST.explosion(BLAST.SMALL, R, g), R)
		"rocket":                                        # out of the tube with a crack, and away with a hiss
			b = BLAST.explosion(BLAST.SMALL, R, g, 0.4, true)
			b = S.band(b, R, 0.03, 1.1, 0.55, 3200 * up, 900 * up, 1.2, 0.9, 0.02, g)
		"whistle":                                       # a mortar bomb coming down
			b = S.make(1.6, R)
			b = S.tone(b, R, 0.0, 1.5, 0.5, 1900 * up, 700 * up, 0.4, 0.05, 0.1, 0.05)
			b = S.band(b, R, 0.0, 1.5, 0.1, 2500, 900, 3.0, 0.5, 0.05, g)
		"engine":                                        # a diesel ticking over: a loop, pitched up by how fast
			var n := R * 2
			b = S.lowpass_loop(S.noise_loop(n, g), R, 180, 2)
			b = S.sine_loop(b, R, 38.0, 0.9, 0.6, 0.4, 0.5, 0.02)
			b = S.am_loop(b, R, 19.0, 0.5)
			b = S.resonate_loop(b, R, 120, 4.0, 1.5)
			return S.to_wav(S.finish_loop(b, 0.8), R, true)
		"drone":                                         # a small drone overhead: a buzz that wavers
			var n := R * 3
			b = S.make(3.0, R)
			b = S.sine_loop(b, R, 186.0, 0.6, 0.7, 0.5, 0.7, 0.03)
			b = S.sine_loop(b, R, 191.0, 0.5, 0.6, 0.5, 0.33, 0.04)
			b = S.am_loop(b, R, 4.0, 0.15)
			var hiss := S.lowpass_loop(S.noise_loop(n, g), R, 3000, 1)
			for i in n:
				b[i] += hiss[i] * 0.15
			return S.to_wav(S.finish_loop(b, 0.8), R, true)
		"radio":                                         # static on a loudspeaker
			var n := R * 3
			b = S.noise_loop(n, g)
			b = S.highpass_loop(b, R, 700)
			b = S.lowpass_loop(b, R, 3500)
			b = S.am_loop(b, R, 0.67, 0.6)
			return S.to_wav(S.finish_loop(b, 0.5), R, true)
		"toot":                                          # an engine's whistle: three pipes and a lot of steam
			b = S.make(2.6, R)
			for q: Array in [[587.0, 0.5], [740.0, 0.42], [880.0, 0.34], [1174.0, 0.12]]:
				b = S.tone(b, R, 0.0, 1.9, q[1], q[0] * 0.94, q[0], 0.10, 0.30, 0.35, 0.3, 5.5, 0.008)
			b = S.band(b, R, 0.0, 2.0, 0.42, 2600, 3400, 1.0, 0.05, 0.40, g)
			b = S.echo(b, R, 0.31, 0.28, 1500)
		"swing":
			b = S.make(0.34, R)
			b = S.band(b, R, 0.0, 0.30, 1.0, 700 * up, 2300 * up, 1.4, 0.13, 0.14, g)
		"clang":
			b = S.make(0.9, R)
			b = S.burst(b, R, 0.0, 0.7, 0.001, 0.012, 9000, 3000, 900, g)
			b = S.ring(b, R, 0.0, 0.5, PackedFloat32Array([1730 * up, 1.0, 0.16, 2590 * up, 0.8, 0.13, 3870 * up, 0.55, 0.09, 5230 * up, 0.4, 0.06, 760 * up, 0.35, 0.08]))
			b = S.ring(b, R, 0.035, 0.18, PackedFloat32Array([2140 * up, 1.0, 0.08, 3390 * up, 0.8, 0.06]))
		"hit":
			b = S.make(0.35, R)
			b = S.thump(b, R, 0.0, 1.0, 170 * up, 62, 0.03, 0.002, 0.055)
			b = S.burst(b, R, 0.0, 0.8, 0.002, 0.030, 1500 * up, 400, 80, g)
		"twang":
			b = S.make(0.5, R)
			b = S.ring(b, R, 0.0, 0.8, PackedFloat32Array([172 * up, 1.0, 0.10, 347 * up, 0.6, 0.07, 690 * up, 0.35, 0.045, 1210 * up, 0.2, 0.03]))
			b = S.burst(b, R, 0.0, 0.5, 0.001, 0.014, 5000, 1500, 300, g)
			b = S.band(b, R, 0.02, 0.25, 0.35, 2600, 1300, 1.2, 0.02, 0.2, g)
		"thunk":
			b = S.make(0.3, R)
			b = S.thump(b, R, 0.0, 0.9, 340 * up, 150, 0.02, 0.001, 0.035)
			b = S.burst(b, R, 0.0, 0.7, 0.001, 0.016, 3500, 900, 200, g)
			b = S.ring(b, R, 0.0, 0.25, PackedFloat32Array([430 * up, 1.0, 0.05, 915 * up, 0.5, 0.03]))
		"hurt":
			b = S.make(0.4, R)
			b = S.tone(b, R, 0.0, 0.26, 0.8, 215 * up, 128 * up, 0.02, 0.16, 0.8, 0.6, 26, 0.03)
			b = S.band(b, R, 0.0, 0.24, 0.35, 800, 560, 3.0, 0.02, 0.15, g)
			b = S.lowpass(b, R, 1500)
		"shout":                                         # a long rising cry, and an answer
			b = S.make(1.25, R)
			var f: float = [290.0, 250.0, 330.0, 270.0][v]
			b = S.tone(b, R, 0.0, 0.42, 0.6, f, f * 1.45, 0.05, 0.10, 0.9, 0.7, 7.5, 0.025)
			b = S.tone(b, R, 0.38, 0.62, 0.7, f * 1.45, f * 1.12, 0.03, 0.40, 0.9, 0.7, 8.5, 0.035)
			b = S.band(b, R, 0.0, 1.0, 0.25, 1100, 1500, 4.0, 0.06, 0.45, g)
			b = S.lowpass(b, R, 2300)
			b = S.echo(b, R, 0.21, 0.22, 1200)
		"horn":
			b = S.make(3.4, R)
			var f := 110.0 if v == 0 else 98.0
			for k: float in [1.0, 1.006]:
				b = S.tone(b, R, 0.0, 0.55, 0.4, f * 0.94 * k, f * k, 0.18, 0.02, 0.9, 0.8)
				b = S.tone(b, R, 0.53, 1.9, 0.5, f * k, f * 1.01 * k, 0.02, 0.7, 0.9, 0.8, 4.6, 0.006)
				b = S.tone(b, R, 0.53, 1.9, 0.16, f * 4.0 * k, f * 4.03 * k, 0.1, 0.8, 0.7, 0.5)
			b = S.band(b, R, 0.0, 2.3, 0.05, 500, 700, 2.0, 0.2, 0.8, g)
			b = S.echo(b, R, 0.33, 0.30, 900)
		"bell":
			b = S.make(5.5, R)
			b = S.ring(b, R, 0.0, 0.6, PackedFloat32Array([98, 0.5, 2.6, 196, 1.0, 1.9, 235, 0.75, 1.5, 294, 0.45, 1.2, 392, 0.7, 1.0, 588, 0.4, 0.7, 784, 0.3, 0.5, 1046, 0.2, 0.35, 1570, 0.12, 0.2]))
			b = S.burst(b, R, 0.0, 0.25, 0.001, 0.02, 4000, 1000, 200, g)
		"growl":                                         # something big, close by
			b = S.make(1.7, R)
			var f: float = [62.0, 54.0, 71.0][v]
			b = S.tone(b, R, 0.0, 1.3, 0.8, f, f * 0.72, 0.12, 0.5, 0.95, 0.9, 27.0, 0.16)
			b = S.band(b, R, 0.0, 1.3, 0.8, 340, 210, 2.0, 0.12, 0.6, g)
			b = S.lowpass(S.drive(b, 2.2), R, 1300)
		"howl":                                          # a wolf, and the wood answering
			b = S.make(3.6, R)
			var f: float = [330.0, 294.0, 370.0][v]
			b = S.tone(b, R, 0.0, 0.5, 0.5, f * 0.62, f, 0.12, 0.05, 0.22, 0.10, 0.0, 0.0)
			b = S.tone(b, R, 0.45, 1.5, 0.6, f, f * 0.97, 0.05, 0.4, 0.22, 0.10, 4.6, 0.012)
			b = S.tone(b, R, 1.85, 0.6, 0.35, f * 0.95, f * 0.66, 0.04, 0.4, 0.2, 0.08, 0.0, 0.0)
			b = S.lowpass(S.echo(b, R, 0.31, 0.35, 1100), R, 2200)
		"hiss":
			b = S.make(1.6, R)
			b = S.band(b, R, 0.0, 1.4, 0.9, 5200, 3600, 1.2, 0.35, 0.5, g)
			b = S.tone(b, R, 0.1, 0.9, 0.12, 180, 120, 0.2, 0.4, 0.8, 0.8, 33.0, 0.2)
		"cackle":                                        # an old woman who's thought of something
			b = S.make(1.9, R)
			for i in 7:
				var t := 0.03 + i * (0.19 + 0.01 * i)
				b = S.tone(b, R, t, 0.12, 0.6, (560.0 - 32.0 * i) * up, (430.0 - 26.0 * i) * up, 0.012, 0.06, 0.8, 0.6, 38.0, 0.06)
				b = S.band(b, R, t, 0.11, 0.3, 2100, 1400, 2.0, 0.01, 0.06, g)
			b = S.lowpass(S.echo(b, R, 0.17, 0.2, 1400), R, 3000)
		"flutter":                                       # a lot of wing
			b = S.make(1.1, R)
			for i in 6:
				b = S.band(b, R, i * 0.15, 0.13, 0.8, 420.0 * up, 170, 1.0, 0.03, 0.06, g)
				b = S.thump(b, R, i * 0.15 + 0.03, 0.5, 80, 45, 0.02, 0.01, 0.05)
		"hex":
			b = S.make(0.8, R)
			b = S.tone(b, R, 0.0, 0.5, 0.5, 1300 * up, 260, 0.01, 0.2, 0.5, 0.4, 24.0, 0.12)
			b = S.burst(b, R, 0.0, 0.5, 0.002, 0.09, 3800, 900, 200, g)
		"doom":                                          # one stroke on the biggest drum there is, and low voices behind it
			b = S.make(4.6, R)
			b = S.thump(b, R, 0.0, 1.0, 88, 38, 0.05, 0.002, 0.55)
			b = S.burst(b, R, 0.0, 0.35, 0.002, 0.06, 1500, 400, 60, g)
			var root: float = [55.0, 49.0, 58.27][v]
			for q: Array in [[1.0, 0.30], [1.5, 0.22], [2.0, 0.24], [2.4, 0.15], [3.0, 0.12], [4.0, 0.07]]:
				b = S.tone(b, R, 0.12, 4.2, float(q[1]), root * float(q[0]), root * float(q[0]) * 0.995, 0.9, 1.9, 0.5, 0.35, 4.4 + float(q[0]) * 0.3, 0.006)
			b = S.lowpass(S.echo(b, R, 0.23, 0.35, 700), R, 1500)
		"pour":                                          # a pint
			b = S.make(2.6, R)
			b = S.band(b, R, 0.0, 2.3, 0.6, 500, 1500, 2.5, 0.1, 0.2, g)
			b = S.crackle(b, R, 0.05, 2.3, 0.4, 120, 0.010, 1700, g, 0.5)
		"groan":
			b = S.make(2.0, R)
			var f: float = [88.0, 76.0, 101.0, 69.0][v]
			b = S.tone(b, R, 0.0, 1.5, 0.7, f, f * 0.78, 0.35, 0.7, 0.95, 0.9, 5.0, 0.05)
			b = S.tone(b, R, 0.1, 1.3, 0.3, f * 3.02, f * 2.2, 0.4, 0.7, 0.8, 0.5, 6.1, 0.05)
			b = S.band(b, R, 0.0, 1.5, 0.4, 520, 330, 3.0, 0.4, 0.8, g)
			b = S.crackle(b, R, 0.2, 1.1, 0.25, 26, 0.022, 700, g, 0.2)
			b = S.lowpass(b, R, 1100)
		"splash":
			b = S.make(1.1, R)
			b = S.burst(b, R, 0.0, 0.8, 0.01, 0.16, 3800, 700, 150, g)
			b = S.crackle(b, R, 0.06, 0.8, 0.5, 70, 0.012, 2600, g, 0.8)
		"hoof":
			b = S.make(0.42, R)
			for q: Array in [[0.0, 1.0], [0.085, 0.8], [0.20, 0.9]]:
				b = S.thump(b, R, q[0], q[1] * 0.9, 140 * up, 58, 0.02, 0.002, 0.030)
				b = S.burst(b, R, q[0], q[1] * 0.35, 0.002, 0.020, 1300, 500, 100, g)
		"step":
			b = S.make(0.24, R)
			b = S.crackle(b, R, 0.0, 0.13, 1.0, 34, 0.004, 4200 * up, g, 0.4)
			b = S.burst(b, R, 0.0, 0.35, 0.015, 0.035, 1500, 700, 250, g)
		"coin":
			b = S.make(0.5, R)
			for q: Array in [[0.0, 1.0], [0.07 + 0.02 * v, 0.7]]:
				b = S.ring(b, R, q[0], q[1] * 0.5, PackedFloat32Array([3120 * up, 1.0, 0.10, 4710 * up, 0.7, 0.08, 6890 * up, 0.5, 0.05]))
		"boom":                                          # on the gate
			b = S.make(0.9, R)
			b = S.thump(b, R, 0.0, 1.0, 118 * up, 46, 0.05, 0.002, 0.14)
			b = S.burst(b, R, 0.0, 0.8, 0.002, 0.06, 1400, 250, 40, g)
			b = S.ring(b, R, 0.0, 0.2, PackedFloat32Array([212 * up, 1.0, 0.09, 377 * up, 0.6, 0.06]))
			b = S.crackle(b, R, 0.03, 0.4, 0.3, 14, 0.012, 1800, g)
		"break":
			b = S.make(2.2, R)
			b = S.thump(b, R, 0.0, 1.0, 105, 38, 0.08, 0.002, 0.25)
			b = S.burst(b, R, 0.0, 0.9, 0.002, 0.18, 2600, 300, 40, g)
			b = S.crackle(b, R, 0.0, 1.5, 0.9, 120, 0.02, 2200, g, 0.9)
			b = S.thump(b, R, 0.55, 0.8, 90, 40, 0.06, 0.002, 0.2)
		"cheer":
			b = S.make(2.6, R)
			for i in 15:
				var f := g.randf_range(140, 340)
				var at := g.randf_range(0.0, 0.35)
				b = S.tone(b, R, at, 0.35, 0.10, f, f * 1.1, 0.06, 0.08, 0.9, 0.8, 6.0, 0.02)
				b = S.tone(b, R, at + 0.33, g.randf_range(0.9, 1.6), 0.13, f * 1.35, f * 1.12, 0.05, 0.7, 0.9, 0.8, 6.5, 0.025)
			b = S.band(b, R, 0.0, 2.3, 0.35, 900, 1200, 1.2, 0.2, 1.4, g)
			b = S.lowpass(b, R, 2600)
		"eat":
			b = S.make(0.6, R)
			for k in 3:
				b = S.crackle(b, R, k * 0.17, 0.09, 0.9, 16, 0.006, 2600, g, 0.3)
		"roar":                                          # a very big animal, from a long way down
			b = S.make(2.4, R)
			for i in 16:
				var k := i / 15.0
				b = S.tone(b, R, 0.05 + i * 0.11, 0.22, 0.5 * sin(PI * minf(1.0, k + 0.15)), (58.0 + 34.0 * sin(PI * k)) * up, (52.0 + 28.0 * sin(PI * k)) * up, 0.03, 0.10, 0.9, 0.9)
			b = S.burst(b, R, 0.05, 0.55, 0.25, 0.9, 900.0, 260.0, 60.0, g)
			b = S.echo(b, R, 0.21, 0.35, 900)
		"flame":                                         # a door opened on a furnace
			b = S.make(1.9, R)
			b = S.burst(b, R, 0.0, 0.9, 0.10, 0.75, 2600.0, 500.0, 90.0, g)
			b = S.burst(b, R, 0.35, 0.7, 0.20, 0.60, 1500.0, 350.0, 70.0, g)
		"gulp":
			b = S.make(0.6, R)
			b = S.thump(b, R, 0.02, 0.9, 210.0 * up, 70.0 * up, 0.10, 0.01, 0.12)
			b = S.thump(b, R, 0.26, 0.7, 150.0 * up, 95.0 * up, 0.08, 0.01, 0.10)
		"glint":                                         # a marksman's glass: thin, high, and it hangs in the air
			b = S.make(1.4, R)
			b = S.ring(b, R, 0.0, 0.5, PackedFloat32Array([2960.0, 1.0, 0.40, 4430.0, 0.5, 0.26, 5920.0, 0.25, 0.15]))
			b = S.ring(b, R, 0.16, 0.35, PackedFloat32Array([3320.0, 1.0, 0.5, 6640.0, 0.3, 0.2]))
		"tick":                                          # (these three come from Fog Apocalypse: sounds_ui.gd and sounds_fog.gd)
			b = S.make(0.06, R)
			b = S.ring(b, R, 0.0, 0.6, PackedFloat32Array([3400.0, 1.0, 0.012, 5300.0, 0.4, 0.008]))
			b = S.nwave(b, R, 0.0, 0.4, 0.00015)
			b = S.burst(b, R, 0.0, 0.3, 0.0001, 0.002, 12000.0, 9000.0, 2000.0, g)
			return S.to_wav(S.finish(b, R, 0.7), R)
		"kill":
			b = S.make(0.6, R)
			b = S.thump(b, R, 0.0, 0.5, 140.0, 70.0, 0.02, 0.001, 0.05)
			b = S.burst(b, R, 0.0, 0.25, 0.0002, 0.006, 6000.0, 3000.0, 500.0, g)
			for q: Array in [[0.0, 1318.5, 0.45, 0.22], [0.07, 1975.5, 0.5, 0.3]]:
				b = S.ring(b, R, q[0], q[2], PackedFloat32Array([q[1], 1.0, q[3], q[1] * 2.0, 0.5, q[3] * 0.6, q[1] * 3.0, 0.25, q[3] * 0.4, q[1] * 4.2, 0.12, q[3] * 0.3]))
			return S.to_wav(S.finish(b, R, 0.8), R)
		"heart":
			b = S.make(0.6, R)
			b = S.thump(b, R, 0.0, 1.0, 72.0, 44.0, 0.03, 0.008, 0.07)
			b = S.thump(b, R, 0.22, 0.7, 64.0, 40.0, 0.03, 0.008, 0.08)
			return S.to_wav(S.finish(b, R, 0.89, 1.5), R)
		"wind":
			var n := R * 9
			b = S.noise_loop(n, g)
			b = S.lowpass_loop(b, R, 420, 2)
			b = S.resonate_loop(b, R, 330, 5.0, 1.6)
			b = S.am_loop(b, R, 0.11, 0.45)
			b = S.am_loop(b, R, 0.33, 0.22, 1.2)
			return S.to_wav(S.finish_loop(b, 0.8), R, true)
		"fire":
			var n := R * 4
			b = S.lowpass_loop(S.noise_loop(n, g), R, 260, 2)
			for i in b.size():
				b[i] *= 0.6
			b = S.crackle(b, R, 0.05, 3.8, 0.5, 90, 0.005, 5000, g, 0.0)
			return S.to_wav(S.finish_loop(b, 0.8), R, true)
		"bird":                                          # ten different phrases: tits, a blackbird, a finch, something that repeats itself
			b = S.make(1.5, R)
			var t := 0.02
			var base: float = [4200.0, 3100.0, 2300.0, 5200.0, 3600.0, 2700.0, 4700.0, 2050.0, 3900.0, 3300.0][v]
			var same := v % 3 == 0
			var up_ := g.randf_range(0.8, 1.35)
			for i in (g.randi_range(4, 7) if v % 2 == 0 else g.randi_range(2, 4)):
				if not same:
					up_ = g.randf_range(0.72, 1.4)
				var ln := g.randf_range(0.04, 0.09) if v % 2 == 0 else g.randf_range(0.10, 0.24)
				var f := base * (g.randf_range(0.85, 1.15) if not same else (1.0 if i % 2 == 0 else 0.8))
				b = S.tone(b, R, t, ln, 0.6, f, f * up_, ln * 0.25, ln * 0.4, 0.06, 0.0, 28.0 if v in [2, 5, 7] else 0.0, 0.02)
				t += ln + g.randf_range(0.02, 0.09)
			return S.to_wav(S.finish(b, R, 0.7), R)
		"crow":
			b = S.make(1.5, R)
			for i in 2 + v % 2:
				var t := i * 0.42
				b = S.tone(b, R, t, 0.26, 0.5, 620.0 * up, 510.0 * up, 0.02, 0.10, 0.9, 0.8, 62.0, 0.16)
				b = S.band(b, R, t, 0.26, 0.5, 1500, 1100, 2.0, 0.02, 0.1, g)
			b = S.lowpass(b, R, 2600)
		"owl":
			b = S.make(2.4, R)
			for q: Array in [[0.0, 0.5], [0.95, 0.12], [1.2, 0.9]]:
				b = S.tone(b, R, q[0], q[1], 0.6, 390.0 * up, 372.0 * up, 0.06, 0.12, 0.08, 0.03, 9.0 if q[1] > 0.6 else 0.0, 0.02)
			return S.to_wav(S.finish(b, R, 0.7), R)
		"dog":
			b = S.make(1.8, R)
			for i in 2 + v:
				var t := i * 0.38
				b = S.tone(b, R, t, 0.13, 0.7, 430.0 * up, 270.0 * up, 0.012, 0.07, 0.9, 0.7, 40.0, 0.05)
				b = S.band(b, R, t, 0.12, 0.35, 1300, 700, 1.6, 0.01, 0.07, g)
			b = S.lowpass(S.echo(b, R, 0.21, 0.22, 900), R, 1800)
		"cock":
			b = S.make(2.4, R)
			for q: Array in [[0.0, 0.16, 640, 780], [0.22, 0.14, 760, 800], [0.42, 0.26, 860, 1010], [0.72, 1.0, 1000, 620]]:
				b = S.tone(b, R, q[0], q[1], 0.6, q[2] * up, q[3] * up, 0.03, 0.10, 0.8, 0.65, 24.0, 0.012)
			b = S.lowpass(S.echo(b, R, 0.26, 0.18, 1200), R, 3000)
		"faraway":                                       # guns beyond the horizon: only the bottom of it gets here
			b = S.make(4.5, R)
			for i in 2 + v * 2:
				b = S.burst(b, R, g.randf() * 2.2, g.randf_range(0.4, 1.0), 0.05, 0.40, 170, 60, 20, g)
			b = S.lowpass(b, R, 170, 2)
		"water":
			var n := R * 7
			b = S.noise_loop(n, g)
			b = S.lowpass_loop(b, R, 900, 1)
			b = S.highpass_loop(b, R, 160)
			b = S.resonate_loop(b, R, 520, 2.0, 0.8)
			b = S.am_loop(b, R, 0.29, 0.18)
			b = S.am_loop(b, R, 1.4, 0.10, 0.7)
			return S.to_wav(S.finish_loop(b, 0.7), R, true)
		"crickets":
			b = S.make(4.0, R)
			for i in 5:
				var c := S.sine_loop(S.make(4.0, R), R, 4100.0 + 230.0 * i, 0.3)
				c = S.am_loop(c, R, 31.0 + i, 1.0)
				c = S.am_loop(c, R, 1.75 + 0.25 * i, 1.0, i * 1.3)
				for j in b.size():
					b[j] += c[j] * 0.3
			return S.to_wav(S.finish_loop(b, 0.6), R, true)
		"murmur":                                        # thirty people, none of them saying anything you could write down
			b = S.make(9.0, R)
			for i in 170:
				var f := g.randf_range(95.0, 175.0) if i % 2 == 0 else g.randf_range(180.0, 270.0)
				var ln := g.randf_range(0.09, 0.30)
				b = S.add_wrapped(b, S.tone(S.make(ln, R), R, 0.0, ln, g.randf_range(0.2, 0.7), f, f * g.randf_range(0.84, 1.12), 0.03, 0.06, 0.9, 0.7, 5.0, 0.01), g.randi() % b.size(), 0.5)
			var s_ := S.lowpass_loop(S.noise_loop(b.size(), g), R, 1400, 1)
			for i in b.size():
				b[i] += s_[i] * 0.05
			b = S.resonate_loop(b, R, 520, 1.6, 1.0)
			b = S.lowpass_loop(b, R, 1100, 1)
			return S.to_wav(S.finish_loop(b, 0.7), R, true)
		"panic":                                         # a crowd running: cries over each other, and feet
			b = S.make(6.0, R)
			for i in 46:
				var f := g.randf_range(210.0, 330.0) if i % 3 == 0 else g.randf_range(330.0, 560.0)
				var ln := g.randf_range(0.18, 0.62)
				b = S.add_wrapped(b, S.tone(S.make(ln, R), R, 0.0, ln, g.randf_range(0.2, 0.6), f, f * g.randf_range(0.78, 1.35), 0.03, ln * 0.45, 0.9, 0.7, 6.5, 0.03), g.randi() % b.size(), 0.42)
			for i in 110:
				b = S.add_wrapped(b, S.lowpass(S.burst(S.make(0.09, R), R, 0.0, 0.5, 0.001, 0.018, 900, 300, 60, g), R, 900), g.randi() % b.size(), 0.35)
			b = S.resonate_loop(b, R, 900, 1.4, 0.8)
			b = S.lowpass_loop(b, R, 2100, 1)
			return S.to_wav(S.finish_loop(b, 0.7), R, true)
		"step_grass":
			b = S.make(0.30, R)
			b = S.band(b, R, 0.0, 0.17, 0.7, 1500 * up, 2600, 0.8, 0.05, 0.10, g)
			b = S.burst(b, R, 0.0, 0.4, 0.012, 0.035, 500, 240, 60, g)
		"step_snow":                                     # the squeak of it
			b = S.make(0.32, R)
			b = S.crackle(b, R, 0.0, 0.20, 1.0, 90, 0.005, 2600 * up, g, 0.0)
			b = S.band(b, R, 0.02, 0.16, 0.35, 900 * up, 1500 * up, 5.0, 0.04, 0.08, g)
			b = S.lowpass(b, R, 3200)
		"step_wood":
			b = S.make(0.30, R)
			b = S.thump(b, R, 0.0, 0.8, 190 * up, 105, 0.015, 0.002, 0.030)
			b = S.ring(b, R, 0.0, 0.3, PackedFloat32Array([310 * up, 1.0, 0.03, 540 * up, 0.5, 0.02]))
			b = S.burst(b, R, 0.0, 0.2, 0.004, 0.012, 2400, 1000, 200, g)
		"step_hall":                                     # stone, under a roof
			b = S.make(1.1, R)
			b = S.burst(b, R, 0.0, 0.7, 0.002, 0.016, 2600 * up, 900, 200, g)
			b = S.thump(b, R, 0.0, 0.4, 170, 90, 0.015, 0.002, 0.025)
			b = S.echo(b, R, 0.071, 0.42, 1800)
		"door":                                          # an old one, and heavy
			b = S.make(1.5, R)
			for i in 14:
				b = S.tone(b, R, 0.05 + i * 0.045 + g.randf() * 0.01, 0.03, 0.25, (240.0 + 14.0 * i) * up, (260.0 + 16.0 * i) * up, 0.004, 0.02, 0.8, 0.7)
			b = S.thump(b, R, 0.86, 0.9, 120, 60, 0.03, 0.003, 0.09)
			b = S.burst(b, R, 0.86, 0.4, 0.002, 0.04, 1200, 400, 80, g)
			b = S.echo(b, R, 0.13, 0.25, 1200)
		"organ":
			return preload("res://scripts/audio/music.gd").hymn()
		"bees":                                          # a lot of small wings, none quite in tune
			b = S.make(4.0, R)
			for i in 9:
				b = S.sine_loop(b, R, 205.0 + 9.0 * float(i) + float((i * 7) % 5), 0.16, 0.5, 0.35)
			b = S.am_loop(b, R, 0.75, 0.35)
			b = S.am_loop(b, R, 7.0, 0.25, 0.8)
			return S.to_wav(S.finish_loop(b, 0.7), R, true)
		"drums":                                         # war drums, 8 beats
			var beat := 0.52
			b = S.make(beat * 8, R)
			for q: Array in [[0, 1.0], [1.5, 0.5], [2, 0.8], [3, 0.6], [4, 1.0], [5, 0.45], [5.5, 0.5], [6, 0.85], [7, 0.6], [7.5, 0.7]]:
				b = S.thump(b, R, q[0] * beat, q[1], 92, 52, 0.03, 0.003, 0.12)
				b = S.burst(b, R, q[0] * beat, q[1] * 0.3, 0.002, 0.03, 900, 300, 60, g)
			b = S.sine_loop(b, R, 55, 0.10, 0.5, 0.3)
			return S.to_wav(S.finish_loop(b, 0.85), R, true)
		"feast":                                         # a quick dance in three, for fiddle, lute and drum
			var e := 0.172
			var a := [7, 9, 11, 12, 11, 9, 7, 9, 7, 4, 2, 0, 2, 4, 5, 7, 5, 4, 2, 4, 2, 0, -99, -99]
			var c := [12, 12, 14, 16, 14, 12, 11, 12, 11, 9, 7, -99, 5, 7, 9, 7, 5, 4, 2, 4, 2, 0, -99, -99]
			var tune: Array = a + a + c + c
			var bass := [0, 0, -5, -5, 5, 0, -5, 0]
			b = S.make(e * tune.size(), R)
			for i in tune.size():
				var at := i * e
				if tune[i] > -50:
					var f := 293.66 * pow(2.0, tune[i] / 12.0)
					var ln := e * (2.6 if i + 1 < tune.size() and tune[i + 1] < -50 else 1.02)
					b = S.tone(b, R, at, minf(ln, b.size() / float(R) - at), 0.30, f, f, 0.022, 0.05, 0.75, 0.55, 5.8, 0.006)
					b = S.ring(b, R, at, 0.20, PackedFloat32Array([f * 0.5, 1.0, 0.20, f, 0.6, 0.14, f * 1.5, 0.3, 0.09, f * 2.0, 0.3, 0.07]))
				var bar := (i / 3) % 8
				var root := 146.83 * pow(2.0, bass[bar] / 12.0)
				if i % 3 == 0:
					b = S.thump(b, R, at, 0.55, 110, 62, 0.02, 0.002, 0.07)
					b = S.ring(b, R, at, 0.30, PackedFloat32Array([root * 0.5, 1.0, 0.25, root, 0.6, 0.18]))
				else:
					b = S.burst(b, R, at, 0.13, 0.001, 0.02, 5000, 2500, 800, g)
					b = S.ring(b, R, at, 0.13, PackedFloat32Array([root * 1.5, 1.0, 0.10, root * 2.0, 0.8, 0.09, root * 2.5, 0.5, 0.08]))
			return S.to_wav(S.finish_loop(b, 0.8), R, true)
	return S.to_wav(S.finish(b, R, 0.89, 1.2), R)
