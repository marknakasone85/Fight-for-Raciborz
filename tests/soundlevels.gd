extends Node
var town: Node3D
## How loud each sound is (--test=soundlevels --sound --audio-driver Dummy, no window): the loudest tenth of a second in dB, and how long; for tools/sounds.py, so that a recording takes its place at the same loudness
const Sounds := preload("res://scripts/audio/sounds_1241.gd")
func _ready() -> void:
	var want := 0
	for nm: String in Sounds.LIST:
		want += int(Sounds.LIST[nm][0])
	var t0 := Time.get_ticks_msec()
	while Sfx._have.size() < want and Time.get_ticks_msec() - t0 < 40000:
		await get_tree().create_timer(0.2).timeout
	var out: Array = []
	for nm: String in Sounds.LIST:
		var w: Variant = Sfx._have.get(nm + "0")
		if not w is AudioStreamWAV or w.format != AudioStreamWAV.FORMAT_16_BITS:
			continue
		var d: PackedByteArray = w.data
		var n: int = d.size() / 2
		var step := maxi(1, int(w.mix_rate / 10.0))
		var top := 0.0
		for i in range(0, maxi(1, n - step), step / 2):
			var s := 0.0
			for j in range(i, mini(i + step, n), 3):
				var v := d.decode_s16(j * 2) / 32768.0
				s += v * v
			top = maxf(top, s / (minf(step, n) / 3.0))
		out.append("%s %.1f %.1fs" % [nm, 10.0 * log(top + 1e-9) / log(10.0), n / float(w.mix_rate)])
	print("LEVELS ", " | ".join(out))
	get_tree().quit()
