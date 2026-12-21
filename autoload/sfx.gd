extends Node
## Every sound, made in code on background threads the first time a level asks for them (no sound files).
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


func _ready() -> void:
	on = DisplayServer.get_name() != "headless" and not Settings.has_arg("shots") and not Settings.has_arg("test")


func prepare() -> void:
	if _asked or not on:
		return
	_asked = true
	Synth.init_noise()
	for i in 28:
		var p := AudioStreamPlayer3D.new()
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p.attenuation_filter_cutoff_hz = 4500.0
		add_child(p)
		_voices.append(p)
	for i in 8:
		var q := AudioStreamPlayer.new()
		add_child(q)
		_flat.append(q)
	for nm: String in Sounds.LIST:
		for v in Sounds.LIST[nm][0]:
			_jobs.append(WorkerThreadPool.add_task(_make.bind(nm, v), false, "sound"))


func _make(nm: String, v: int) -> void:
	var w := Sounds.make(nm, v)
	_mutex.lock()
	_have["%s%d" % [nm, v]] = w
	_mutex.unlock()


func _exit_tree() -> void:
	for j in _jobs:
		WorkerThreadPool.wait_for_task_completion(j)


func _get_one(nm: String) -> AudioStreamWAV:
	_mutex.lock()
	var w: AudioStreamWAV = _have.get("%s%d" % [nm, randi() % int(Sounds.LIST[nm][0])])
	_mutex.unlock()
	return w


func at(nm: String, place: Vector3, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var s: Array = Sounds.LIST[nm]
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(place) > float(s[3]):
		return
	var w: AudioStreamWAV = _get_one(nm)
	if w == null:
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


func near(nm: String, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var w: AudioStreamWAV = _get_one(nm)
	for p in _flat:
		if w and not p.playing:
			p.stream = w
			p.volume_db = float(Sounds.LIST[nm][1]) + db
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
	n.add_child(p)
	p.play(randf() * 3.0)


func quiet() -> void:
	for nm: String in _loops:
		loop(nm, false)
