extends Node
## Every sound: recordings (data/sounds, tools/sounds.py), and the rest made in code on background threads the first time a level asks for them.
##   Sfx.at("clang", place)    a sound somewhere in the town        Sfx.near("coin")    a sound with no place
##   Sfx.loop("wind", true)    starts or stops a loop with no place  Sfx.burn(node)      a crackling fire on a node

const Sounds := preload("res://scripts/audio/sounds_1241.gd")
const Synth := preload("res://scripts/audio/synth.gd")

var on := true
var _have := {}                    # "clang0" -> AudioStreamWAV
var _asked := false
var _voices: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _loops := {}
var _mutex := Mutex.new()
var _jobs: Array[int] = []
var tunes: Node                    # the music: scripts/audio/tunes.gd
var voices: Node                   # what people say out loud: scripts/audio/voices.gd
var _hums := {}                    # loop -> [player, how loud it should be, 0..1]
var _room: AudioEffectReverb


func _ready() -> void:
	on = (DisplayServer.get_name() != "headless" and not Settings.has_arg("shots") and not Settings.has_arg("test")) or Settings.has_arg("sound")          # (--sound: tests/sound.gd)
	for nm: String in ["World", "Music"]:                 # the town, with whatever room you're in round it; and the music
		var i := AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, nm)
		AudioServer.set_bus_send(i, "Master")
		var r := AudioEffectReverb.new()
		r.room_size = 0.85 if nm == "World" else 0.6
		r.damping = 0.45
		r.spread = 1.0
		r.wet = 0.0 if nm == "World" else 0.16
		r.dry = 1.0
		AudioServer.add_bus_effect(i, r)
		if nm == "World":
			_room = r
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), -7.0)
	var lid := AudioEffectHardLimiter.new()                # (a battle with forty guns in it: loud, but nothing crackles)
	lid.ceiling_db = -0.6
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Master"), lid)
	voices = preload("res://scripts/audio/voices.gd").new()
	add_child(voices)
	if on:
		Synth.init_noise()
		tunes = preload("res://scripts/audio/tunes.gd").new()
		add_child(tunes)


## Under a high roof (a church, 1), or a low one (a shop, 0.35), or neither (0)
func room(k: float) -> void:
	if _room and absf(_room.wet - k * 0.42) > 0.01:
		create_tween().tween_property(_room, "wet", k * 0.42, 0.5)


## A loop that's always there, louder or softer: water, crickets, people talking. k: 0 to 1
func hum(nm: String, k: float) -> void:
	if not _asked or _get_one(nm) == null or (k <= 0.01 and not _hums.has(nm)):
		return
	if not _hums.has(nm):
		var p := AudioStreamPlayer.new()
		p.bus = "World"
		p.stream = _get_one(nm)
		p.volume_db = -60.0
		add_child(p)
		_hums[nm] = [p, 0.0]
	_hums[nm][1] = k


func _process(dt: float) -> void:
	for p in _flat:                                         # (a crowd and the bells step back while somebody's speaking)
		if p.playing and p.has_meta("db"):
			p.volume_db = move_toward(p.volume_db, float(p.get_meta("db")) - (7.0 if voices.talking() else 0.0), 12.0 * dt)
	for nm: String in _hums:
		var p: AudioStreamPlayer = _hums[nm][0]
		var k: float = _hums[nm][1]
		p.volume_db = move_toward(p.volume_db, float(Sounds.LIST[nm][1]) + linear_to_db(k) if k > 0.01 else -60.0, 22.0 * dt)
		if p.playing != (p.volume_db > -55.0):
			p.playing = p.volume_db > -55.0


func prepare() -> void:
	if _asked or not on:
		return
	_asked = true
	Synth.init_noise()
	for i in 40:
		var p := AudioStreamPlayer3D.new()
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p.attenuation_filter_cutoff_hz = 4500.0
		p.bus = "World"
		add_child(p)
		_voices.append(p)
	for i in 20:
		var q := AudioStreamPlayer.new()
		add_child(q)
		_flat.append(q)
	for nm: String in Sounds.LIST:
		for v in Sounds.LIST[nm][0]:
			if nm in Sounds.RECORDED:                      # (a recording: data/sounds)
				var p := "res://data/sounds/%s_%d.%s" % [nm, v, "mp3" if nm in Sounds.MP3 else "wav"]
				if ResourceLoader.exists(p):
					var w: AudioStream = load(p)
					if nm in Sounds.LOOPS and w is AudioStreamMP3:
						w.loop = true
					_have["%s%d" % [nm, v]] = w
				continue
			_jobs.append(WorkerThreadPool.add_task(_make.bind(nm, v), false, "sound"))


func _make(nm: String, v: int) -> void:
	var w: AudioStream = Sounds.make(nm, v)
	_mutex.lock()
	_have["%s%d" % [nm, v]] = w
	_mutex.unlock()


func _exit_tree() -> void:
	preload("res://scripts/audio/music.gd").stop = true
	for j in _jobs:
		WorkerThreadPool.wait_for_task_completion(j)


func _get_one(nm: String) -> AudioStream:
	_mutex.lock()
	var w: AudioStream = _have.get("%s%d" % [nm, randi() % int(Sounds.LIST[nm][0])])
	_mutex.unlock()
	return w


func at(nm: String, place: Vector3, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var s: Array = Sounds.LIST[nm]
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(place) > float(s[3]):
		return
	if cam and Sounds.LIST.has(nm + "_far") and cam.global_position.distance_to(place) > Sounds.FAR:
		nm += "_far"
		s = Sounds.LIST[nm]
	var w: AudioStream = _get_one(nm)
	if w == null:
		return
	if nm in ["cheer", "chant"]:                            # (they last ten seconds: five of them on top of each other was only noise)
		var n := 0
		for p in _voices:
			n += int(p.playing and p.stream is AudioStreamMP3)
		if n >= 2 or _flat.any(func(q: AudioStreamPlayer) -> bool: return q.playing and q.has_meta("db") and q.get_playback_position() < 6.0):
			return
	var best := _voices[0]
	for p in _voices:
		if not p.playing:
			best = p
			break
		if p.get_playback_position() > best.get_playback_position():
			best = p
	best.stream = w
	best.global_position = place
	best.unit_size = s[2]
	best.max_distance = s[3]
	best.volume_db = float(s[1]) + db
	best.pitch_scale = randf_range(0.94, 1.06)
	best.play()
	if Sounds.WITH.has(nm):                                # (an explosion, and what comes down after it)
		at(Sounds.WITH[nm], place, db)


func near(nm: String, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var w: AudioStream = _get_one(nm)
	if nm in ["peal", "triumph"] and _flat.any(func(q: AudioStreamPlayer) -> bool: return q.playing and q.stream == w):          # (these go on for half a minute: once is enough)
		return
	for p in _flat:
		if w and not p.playing:
			p.stream = w
			p.volume_db = float(Sounds.LIST[nm][1]) + db
			if nm in ["peal", "triumph", "cheer", "chant"]:
				p.set_meta("db", p.volume_db)
			elif p.has_meta("db"):
				p.remove_meta("db")
			p.play()
			return


func loop(nm: String, playing: bool, db := 0.0) -> void:
	if not _asked:
		return
	if not _loops.has(nm):
		if not playing:
			return
		var p := AudioStreamPlayer.new()
		p.volume_db = -60.0
		add_child(p)
		_loops[nm] = p
	var q: AudioStreamPlayer = _loops[nm]
	var t := create_tween()
	if playing:
		while _get_one(nm) == null:
			await get_tree().create_timer(0.3).timeout
		if not q.playing:
			q.stream = _get_one(nm)
			q.play()
		t.kill()
		t = create_tween()
		t.tween_property(q, "volume_db", float(Sounds.LIST[nm][1]) + db, 2.0)
	else:
		t.tween_property(q, "volume_db", -60.0, 1.6)
		t.tween_callback(q.stop)


## A sound that goes on where something is: a fire, an engine, a drone
func burn(n: Node3D, nm := "fire", far := 26.0, db := -11.0) -> void:
	if not _asked:
		return
	while _get_one(nm) == null:
		await get_tree().create_timer(0.5).timeout
	if not is_instance_valid(n):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = _get_one(nm)
	p.unit_size = 2.5 * far / 26.0
	p.max_distance = far
	p.volume_db = db
	p.bus = "World"
	n.add_child(p)
	if not p.is_inside_tree():                             # (somebody who's only just being made: until 0.9.25 the drones of the first wave were silent)
		await p.tree_entered
	p.play(randf() * 3.0)


func quiet() -> void:
	voices.hush()
	for nm: String in _hums:
		_hums[nm][1] = 0.0
	room(0.0)
	for nm: String in _loops:
		loop(nm, false)
