extends RefCounted
## The background music, made in code like every other sound. One tune (TUNE, the game's own) comes back in every age, dressed for it: THEMES says in
## which key and mode, how fast, in three or in four, and on what. Each has a calm piece (about a minute and a half, with an end) and a battle piece (a loop).
##   Music.compose("sarmatian", false)  -> AudioStreamWAV.   LEVELS: which level has which.   The player is autoload/tunes.gd

const S := preload("res://scripts/audio/synth.gd")
const R := 22050
const TAIL := 5.0                    # seconds left at the end for what's still ringing

const MINOR := [0, 2, 3, 5, 7, 8, 10]
const DORIAN := [0, 2, 3, 5, 7, 9, 10]
const MAJOR := [0, 2, 4, 5, 7, 9, 11]

## The tune, in three: [step of the scale, beats]. A asks, B answers.
const TUNE_A := [[-3, 1], [0, 1], [1, 1], [2, 2], [1, 0.5], [2, 0.5], [3, 1], [2, 1], [1, 1], [2, 3],
	[-3, 1], [0, 1], [1, 1], [2, 1.5], [3, 0.5], [4, 1], [5, 1], [4, 0.5], [3, 0.5], [1, 1], [0, 3]]
const TUNE_B := [[4, 1], [4, 0.5], [5, 0.5], [6, 1], [7, 2], [6, 0.5], [5, 0.5], [4, 1], [5, 0.5], [4, 0.5], [2, 1], [4, 3],
	[5, 1], [4, 0.5], [3, 0.5], [5, 1], [4, 1.5], [2, 0.5], [0, 1], [3, 1], [2, 1], [1, 1], [0, 3]]
## The chords under it, one a bar (roots, as steps of the scale); 4 is always major
const UNDER_A := [0, 5, 3, 0, 0, 2, 4, 0]
const UNDER_B := [2, 0, 0, 4, 3, 0, 4, 0]
const FIGHT := [0, 0, 5, 5, 3, 3, 4, 4, 0, 0, 5, 5, 3, 4, 0, 4]

## root: MIDI number; lead, second: who has the tune the first and second time; under: how the chords are played; drum: "" for none
const THEMES := {
	"town": {"root": 55, "scale": MAJOR, "bpm": 88, "meter": 3, "lead": "piano", "second": "strings", "under": "waltz", "on": "piano", "pad": "strings", "drum": "", "kit": "snare", "fast": 126},
	"piast": {"root": 50, "scale": DORIAN, "bpm": 66, "meter": 3, "lead": "flute", "second": "choir", "under": "drone", "on": "choir", "pad": "choir", "drum": "frame", "kit": "war", "fast": 120},
	"wild": {"root": 57, "scale": MINOR, "bpm": 84, "meter": 3, "lead": "fiddle", "second": "flute", "under": "arp", "on": "lute", "pad": "strings", "drum": "", "kit": "war", "fast": 138},
	"sarmatian": {"root": 50, "scale": MINOR, "bpm": 92, "meter": 3, "lead": "brass", "second": "strings", "under": "polonaise", "on": "lute", "pad": "strings", "drum": "frame", "kit": "war", "fast": 144},
	"scythe": {"root": 52, "scale": MINOR, "bpm": 76, "meter": 3, "lead": "strings", "second": "fiddle", "under": "polonaise", "on": "piano", "pad": "strings", "drum": "", "kit": "snare", "fast": 132},
	"cazale": {"root": 48, "scale": DORIAN, "bpm": 96, "meter": 4, "lead": "choir", "second": "flute", "under": "arp", "on": "lute", "pad": "choir", "drum": "hands", "kit": "hands", "fast": 128},
	"legion": {"root": 55, "scale": MAJOR, "bpm": 104, "meter": 4, "lead": "brass", "second": "flute", "under": "march", "on": "strings", "pad": "strings", "drum": "snare", "kit": "snare", "fast": 138, "fight": MINOR},
	"night": {"root": 52, "scale": MINOR, "bpm": 58, "meter": 3, "lead": "fiddle", "second": "piano", "under": "arp", "on": "piano", "pad": "strings", "drum": "", "kit": "low", "fast": 116},
	"solidarity": {"root": 57, "scale": MINOR, "bpm": 72, "meter": 4, "lead": "piano", "second": "strings", "under": "arp", "on": "piano", "pad": "organ", "drum": "", "kit": "low", "fast": 112},
	"hope": {"root": 53, "scale": MAJOR, "bpm": 72, "meter": 4, "lead": "piano", "second": "choir", "under": "arp", "on": "piano", "pad": "organ", "drum": "", "kit": "snare", "fast": 112, "fight": MINOR},
	"siege": {"root": 50, "scale": MINOR, "bpm": 64, "meter": 4, "lead": "strings", "second": "brass", "under": "drone", "on": "strings", "pad": "strings", "drum": "low", "kit": "low", "fast": 124},
	"odd": {"root": 49, "scale": MINOR, "bpm": 54, "meter": 3, "lead": "flute", "second": "choir", "under": "drone", "on": "organ", "pad": "choir", "drum": "", "kit": "war", "fast": 118},
}
const LEVELS := {"": "town", "fall": "siege", "allotment": "town", "1241": "piast", "1648": "wild", "maze": "wild", "1683": "sarmatian", "1794": "scythe", "haiti": "cazale", "1920": "legion",
	"1921": "legion", "1943": "night", "1945": "night", "1981": "solidarity", "1983": "hope", "pocket": "siege", "hunt": "odd", "beasts": "odd", "dragon": "odd", "brewery": "sarmatian", "teams": "sarmatian"}

## Players that hold a note: how strong each harmonic is, how it starts and stops, how much it wavers
const PLAYERS := {
	"flute": {"parts": [1.0, 0.22, 0.10, 0.03], "in": 0.05, "out": 0.10, "vib": 0.006, "gain": 0.30, "up": 12},
	"fiddle": {"parts": [1.0, 0.62, 0.48, 0.30, 0.24, 0.14, 0.10, 0.06], "in": 0.07, "out": 0.12, "vib": 0.007, "gain": 0.20, "up": 12},
	"strings": {"parts": [1.0, 0.50, 0.34, 0.20, 0.12, 0.07], "in": 0.16, "out": 0.30, "vib": 0.004, "gain": 0.17, "up": 12, "two": 0.004},
	"brass": {"parts": [0.8, 1.0, 0.75, 0.50, 0.32, 0.20, 0.12], "in": 0.05, "out": 0.10, "vib": 0.002, "gain": 0.17, "up": 12, "two": 0.002},
	"choir": {"parts": [1.0, 0.70, 0.22, 0.10, 0.12, 0.05], "in": 0.20, "out": 0.35, "vib": 0.005, "gain": 0.19, "up": 12, "two": 0.006},
	"organ": {"parts": [1.0, 0.55, 0.30, 0.35, 0.0, 0.12, 0.0, 0.14], "in": 0.06, "out": 0.20, "vib": 0.0, "gain": 0.13, "up": 12, "two": 0.0015},
}

static var _tables := {}
static var _lock := Mutex.new()


static func _table(who: String) -> PackedFloat32Array:
	_lock.lock()
	if not _tables.has(who):
		var t := PackedFloat32Array()
		t.resize(1025)
		var most := 0.0
		for i in 1025:
			var y := 0.0
			var parts: Array = PLAYERS[who]["parts"]
			for h in parts.size():
				y += float(parts[h]) * sin(TAU * i * (h + 1) / 1024.0)
			t[i] = y
			most = maxf(most, absf(y))
		for i in 1025:
			t[i] /= most
		_tables[who] = t
	var out: PackedFloat32Array = _tables[who]
	_lock.unlock()
	return out


static func hz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


## A step of the scale as a MIDI number; sharp: the seventh step raised, as it is over the fifth chord
static func note(th: Dictionary, deg: int, sharp := false) -> int:
	var sc: Array = th["scale"]
	var st := posmod(deg, 7)
	return int(th["root"]) + 12 * floori(deg / 7.0) + int(sc[st]) + (1 if sharp and st == 6 and int(sc[6]) == 10 else 0)


static func _held(b: PackedFloat32Array, t: PackedFloat32Array, at: float, dur: float, f: float, gain: float, in_: float, out_: float, vib: float) -> PackedFloat32Array:
	var i := int(at * R)
	var n := mini(int((dur + out_) * R), b.size() - i)
	var na := maxi(1, int(minf(in_, dur * 0.5) * R))
	var nr := maxi(1, int(out_ * R))
	var ph := 0.0
	var k := 0
	while k < n:
		var secs := float(k) / R
		var inc := 1024.0 * f / R * (1.0 + vib * minf(1.0, secs * 2.5) * sin(TAU * 5.4 * secs))
		var e := gain * minf(1.0, float(k) / na) * minf(1.0, float(n - k) / nr)
		var k2 := mini(k + 64, n)
		var e2 := gain * minf(1.0, float(k2) / na) * minf(1.0, float(n - k2) / nr)
		var de := (e2 - e) / 64.0
		for j in range(i + k, i + k2):
			b[j] += e * t[int(ph)]
			e += de
			ph += inc
			if ph >= 1024.0:
				ph -= 1024.0
		k = k2
	return b


## A string that's plucked: noise going round and round a loop as long as the note, a little duller each time
static func _pluck(b: PackedFloat32Array, at: float, f: float, gain: float, g: RandomNumberGenerator, last := 1.6) -> PackedFloat32Array:
	var whole := R / f - 0.5
	var l := int(whole)
	var fr := whole - l
	var c := (1.0 - fr) / (1.0 + fr)
	var s := PackedFloat32Array()
	s.resize(l)
	var y := 0.0
	for i in l:
		y += 0.45 * (g.randf() * 2.0 - 1.0 - y)
		s[i] = y * 2.0
	var i0 := int(at * R)
	var n := mini(int(last * 1.6 * R), b.size() - i0)
	var damp := pow(0.001, 1.0 / (f * last * 1.6))
	var p := 0
	var was := 0.0
	var x1 := 0.0
	var y1 := 0.0
	for k in n:
		var v := s[p]
		b[i0 + k] += v * gain
		var avg := 0.5 * (v + was) * damp
		was = v
		var ap := c * avg + x1 - c * y1
		x1 = avg
		y1 = ap
		s[p] = ap
		p += 1
		if p == l:
			p = 0
	return b


static func _piano(b: PackedFloat32Array, at: float, f: float, gain: float, g: RandomNumberGenerator) -> PackedFloat32Array:
	var k := clampf(sqrt(220.0 / f), 0.45, 1.6)
	b = S.ring(b, R, at, gain, PackedFloat32Array([f, 1.0, 0.95 * k, f * 2.001, 0.55, 0.60 * k, f * 3.004, 0.28, 0.40 * k, f * 4.01, 0.16, 0.28 * k, f * 5.02, 0.08, 0.20 * k, f * 1.0015, 0.5, 1.3 * k]))
	return S.burst(b, R, at, gain * 0.10, 0.001, 0.012, 2600, 900, 200, g)


## One note, on whatever
static var stop := false                # the game's closing: leave the rest out
static func play(b: PackedFloat32Array, who: String, at: float, dur: float, midi: float, gain: float, g: RandomNumberGenerator) -> PackedFloat32Array:
	if stop:
		return b
	match who:
		"piano":
			return _piano(b, at, hz(midi), 0.30 * gain, g)
		"lute":
			return _pluck(b, at, hz(midi), 0.34 * gain, g)
	var p: Dictionary = PLAYERS[who]
	var t := _table(who)
	b = _held(b, t, at, dur, hz(midi), float(p["gain"]) * gain, p["in"], p["out"], p["vib"])
	if p.has("two"):
		b = _held(b, t, at + 0.011, dur, hz(midi) * (1.0 + float(p["two"])), float(p["gain"]) * gain * 0.8, p["in"], p["out"], float(p["vib"]) * 0.8)
	return b


static func _tune(b: PackedFloat32Array, th: Dictionary, tune: Array, under: Array, at: float, beat: float, who: String, gain: float, up: int, g: RandomNumberGenerator, steps := 0) -> PackedFloat32Array:
	var t := 0.0
	var longer: float = float(th["meter"]) / 3.0
	for q: Array in tune:
		var bar := mini(int(t / 3.0), under.size() - 1)
		var d: float = q[1] * longer * beat
		var first := fmod(t, 3.0) < 0.01
		b = play(b, who, at + t * longer * beat + g.randf() * 0.012, d * 0.96, note(th, int(q[0]) + steps, int(under[bar]) == 4) + up, gain * (1.08 if first else 0.92) * g.randf_range(0.94, 1.04), g)
		t += float(q[1])
	return b


## What's under the tune for one bar
static func _bar(b: PackedFloat32Array, th: Dictionary, ch: int, at: float, beat: float, how: String, on: String, gain: float, g: RandomNumberGenerator) -> PackedFloat32Array:
	var m: int = th["meter"]
	var sharp := ch == 4
	var low := note(th, ch if ch < 4 else ch - 7, sharp)
	var c := [note(th, ch if ch < 4 else ch - 7, sharp) + 12, note(th, (ch if ch < 4 else ch - 7) + 2, sharp) + 12, note(th, (ch if ch < 4 else ch - 7) + 4, sharp) + 12]
	match how:
		"drone":
			b = play(b, on, at, m * beat * 1.02, note(th, 0) - 12, gain * 0.7, g)
			b = play(b, on, at, m * beat * 1.02, note(th, 4) - 12, gain * 0.5, g)
		"waltz":
			b = play(b, on, at, beat, low - 12, gain * 0.9, g)
			for k in range(1, m):
				for n: int in c:
					b = play(b, on, at + k * beat, beat * 0.6, n, gain * 0.36, g)
		"arp":
			var order := [low - 12, low, c[1] - 12, c[2] - 12, c[0], c[1], c[2], c[1]]
			for k in m * 2:
				b = play(b, on, at + k * beat * 0.5 + g.randf() * 0.008, beat, order[k % 8] if k < 7 else c[2], gain * (0.72 if k == 0 else 0.42), g)
		"polonaise":                                    # long, short short, long long long long: the step of it
			for q: Array in [[0.0, 0], [0.5, 1], [0.75, 1], [1.0, 1], [1.5, 1], [2.0, 1], [2.5, 1]]:
				if q[1] == 0:
					b = play(b, on, at, beat, low - 12, gain * 0.95, g)
				else:
					for n: int in c:
						b = play(b, on, at + float(q[0]) * beat, beat * 0.4, n, gain * (0.34 if q[0] >= 1.0 else 0.24), g)
		"march":
			for k in m:
				if k % 2 == 0:
					b = play(b, on, at + k * beat, beat * 0.5, (low if k == 0 else c[2] - 12) - 12, gain * 0.9, g)
				else:
					for n: int in c:
						b = play(b, on, at + k * beat, beat * 0.3, n, gain * 0.42, g)
	return b


static func _drums(b: PackedFloat32Array, kit: String, m: int, at: float, beat: float, gain: float, hard: bool, bar: int, g: RandomNumberGenerator) -> PackedFloat32Array:
	match kit:
		"frame":                                        # one drum, held in the hand
			for q: Array in ([[0, 1.0], [1.5, 0.4], [2, 0.6]] if m == 3 else [[0, 1.0], [1.5, 0.4], [2, 0.7], [3, 0.5]]):
				b = S.thump(b, R, at + q[0] * beat, gain * q[1] * 0.5, 120, 74, 0.03, 0.003, 0.10)
		"war":
			for q: Array in [[0, 1.0], [0.75, 0.4], [1, 0.7], [1.5, 0.5], [2, 0.95], [2.5, 0.45], [3, 0.75], [3.5, 0.6]]:
				b = S.thump(b, R, at + q[0] * beat, gain * q[1] * 0.8, 88, 48, 0.03, 0.003, 0.13)
				b = S.burst(b, R, at + q[0] * beat, gain * q[1] * 0.16, 0.002, 0.03, 900, 300, 60, g)
		"snare":
			for k in m * 4:
				var a := 0.9 if k % 4 == 0 else (0.45 if k % 2 == 0 else (0.28 if hard or k % 8 == 7 else 0.0))
				if a > 0.0:
					b = S.burst(b, R, at + k * beat * 0.25, gain * a * (0.30 if hard else 0.14), 0.001, 0.035, 5200, 2600, 500, g)
			b = S.thump(b, R, at, gain * (0.7 if hard else 0.35), 90, 52, 0.03, 0.003, 0.12)
			b = S.thump(b, R, at + 2 * beat, gain * (0.55 if hard else 0.25), 90, 52, 0.03, 0.003, 0.12)
		"hands":                                        # three drums and a bell, twelve to the bar
			for q: Array in [[0, 90, 1.0], [2, 210, 0.4], [3, 150, 0.6], [5, 210, 0.5], [6, 90, 0.8], [8, 210, 0.45], [9, 150, 0.7], [10, 210, 0.35], [11, 210, 0.5]]:
				b = S.thump(b, R, at + q[0] * beat * m / 12.0, gain * q[2] * (0.6 if hard else 0.32), q[1] * 1.25, q[1] * 0.8, 0.02, 0.002, 0.07)
			for k: int in [0, 2, 4, 5, 7, 9, 11]:
				b = S.ring(b, R, at + k * beat * m / 12.0, gain * 0.05, PackedFloat32Array([812, 1.0, 0.06, 1270, 0.6, 0.04]))
		"low":                                          # something big, a long way off
			b = S.thump(b, R, at, gain * (0.9 if hard else 0.45), 58, 38, 0.05, 0.006, 0.30)
			if hard:
				for k in 8:
					b = S.thump(b, R, at + k * beat * 0.5, gain * (0.36 if k % 2 == 0 else 0.22), 74, 50, 0.02, 0.003, 0.06)
				if bar % 2 == 1:
					b = S.thump(b, R, at + 3.5 * beat, gain * 0.7, 62, 40, 0.04, 0.004, 0.2)
	return b


static func compose(name: String, fight: bool) -> AudioStreamWAV:
	return S.to_wav(render(name, fight), R, fight)


static func render(name: String, fight: bool) -> PackedFloat32Array:
	var g := RandomNumberGenerator.new()
	g.seed = hash(name)
	var th: Dictionary = (THEMES[name] as Dictionary).duplicate()
	var b := _fight(th, g) if fight else _calm(th, g)
	return _level(b, 0.10 if fight else 0.075)


static func _calm(th: Dictionary, g: RandomNumberGenerator) -> PackedFloat32Array:
	var beat := 60.0 / float(th["bpm"])
	var bar: float = beat * float(th["meter"])
	# [what the chords are, who has the tune (0 nobody, 1 the lead, 2 the second, 3 both), which half of it, pad]
	var form := [[[0, 5, 3, 4], 0, 0, 0.0], [UNDER_A, 1, 0, 0.0], [UNDER_B, 2, 1, 0.8], [UNDER_A, 3, 0, 1.0], [[5, 3, 4, 0], 0, 0, 0.7]]
	if bar > 3.1:                                       # (slow ones: once through is enough)
		form.remove_at(3)
	var bars := 0
	for f: Array in form:
		bars += (f[0] as Array).size()
	var b := S.make(bars * bar + TAIL, R)
	var t := 0.0
	for f: Array in form:
		var under: Array = f[0]
		for i in under.size():
			b = _bar(b, th, under[i], t + i * bar, beat, th["under"], th["on"], 0.8, g)
			if f[3] > 0.0:
				var ch: int = under[i]
				for k: int in [0, 2, 4]:
					b = play(b, th["pad"], t + i * bar, bar * 0.98, note(th, ch - (7 if ch > 3 else 0) + k, ch == 4) + (12 if k > 0 else 0), 0.30 * f[3], g)
			if th["drum"] != "" and t > 0.0:
				b = _drums(b, th["drum"], th["meter"], t + i * bar, beat, 0.55, false, i, g)
		var tune: Array = TUNE_B if f[2] == 1 else TUNE_A
		if f[1] in [1, 3]:
			b = _tune(b, th, tune, under, t, beat, th["lead"], 1.0, 12, g)
		if f[1] == 2:
			b = _tune(b, th, tune, under, t, beat, th["second"], 1.0, 12, g)
		if f[1] == 3:                                   # the second a third below
			b = _tune(b, th, tune, under, t, beat, th["second"], 0.55, 12, g, -2)
		t += under.size() * bar
	return b


static func _fight(th: Dictionary, g: RandomNumberGenerator) -> PackedFloat32Array:
	th["scale"] = th.get("fight", th["scale"])
	th["meter"] = 4
	var beat := 60.0 / float(th["fast"])
	var bar := beat * 4.0
	var n := int(FIGHT.size() * bar * R)
	var b := S.make(FIGHT.size() * bar + TAIL, R)
	var bow: String = "strings"
	for i in FIGHT.size():
		var at := i * bar
		var ch: int = FIGHT[i]
		var low := note(th, ch - (7 if ch > 3 else 0), ch == 4)
		for k in 8:                                     # the basses never stop
			b = play(b, "strings", at + k * beat * 0.5, beat * 0.26, low - 12 + (12 if k in [3, 6] else 0), 1.0 if k % 4 == 0 else 0.7, g)
		for q: float in ([0.0, 1.5, 3.0] if i % 2 == 0 else [0.0, 1.5, 2.5, 3.0, 3.5]):
			for k: int in [0, 2, 4]:
				b = play(b, bow, at + q * beat, beat * 0.3, note(th, ch - (7 if ch > 3 else 0) + k, ch == 4) + 12, 0.42, g)
		b = _drums(b, th["kit"], 4, at, beat, 0.9, true, i, g)
	th["bpm"] = th["fast"]
	var lead: String = "brass" if th["lead"] in ["piano", "strings", "brass"] else th["lead"]
	b = _motif(b, th, 8 * bar, beat, lead, g)
	for i in range(n, b.size()):                        # what's still ringing goes on over the beginning
		b[i - n] += b[i]
	return b.slice(0, n)


## The tune's first four notes, over the chords of the second half of a battle
static func _motif(b: PackedFloat32Array, th: Dictionary, at: float, beat: float, who: String, g: RandomNumberGenerator) -> PackedFloat32Array:
	var t := at
	for q: Array in [[-3, 1], [0, 1], [1, 1], [2, 5], [0, 1], [2, 1], [3, 1], [5, 5], [5, 1], [3, 1], [1, 1], [3, 1], [4, 2], [6, 2], [7, 6], [4, 2]]:
		var sharp := int(q[0]) == 6
		b = play(b, who, t, float(q[1]) * beat * 0.95, note(th, q[0], sharp) + 12, 0.95, g)
		t += float(q[1]) * beat
	return b


## The organ, playing the tune as a hymn: a loop, for the churches (sounds_1241.gd "organ")
static func hymn() -> AudioStreamWAV:
	var g := RandomNumberGenerator.new()
	g.seed = 7
	var th := {"root": 55, "scale": MAJOR, "meter": 3}
	var beat := 60.0 / 58.0
	var bar := beat * 3.0
	var n := int(16 * bar * R)
	var b := S.make(16 * bar + 2.0, R)
	for half: int in 2:
		var under: Array = UNDER_B if half == 1 else UNDER_A
		for i in 8:
			var ch: int = under[i]
			for k: int in [-7, 0, 2, 4]:
				b = play(b, "organ", (half * 8 + i) * bar, bar * 0.99, note(th, ch - (7 if ch > 3 else 0) + k, ch == 4) + (12 if k > 0 else 0), 0.55, g)
		b = _tune(b, th, TUNE_B if half == 1 else TUNE_A, under, half * 8 * bar, beat, "organ", 1.0, 12, g)
	for i in range(n, b.size()):
		b[i - n] += b[i]
	return S.to_wav(_level(b.slice(0, n), 0.11), R, true)


## The same loudness for every piece, and no clipping
static func _level(b: PackedFloat32Array, want: float) -> PackedFloat32Array:
	var sum := 0.0
	var top := 0.0
	for x in b:
		sum += x * x
		top = maxf(top, absf(x))
	var k := want / maxf(1e-6, sqrt(sum / b.size()))
	k = minf(k, 1.6 / maxf(1e-6, top))
	for i in b.size():
		var x := b[i] * k
		b[i] = x if absf(x) < 0.6 else signf(x) * (0.6 + 0.38 * tanh((absf(x) - 0.6) / 0.38))
	return b
