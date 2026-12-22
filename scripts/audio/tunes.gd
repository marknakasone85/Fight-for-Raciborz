extends Node
## Plays the background music (made by music.gd): the level's calm piece, with a silence after it, and its battle piece while there's danger about.
##   Sfx.tunes.start("1648")   which level's music      Sfx.tunes.heat = 0..1   how near the danger is      Sfx.tunes.hush(true)   silence (the feast has its own dance)

const Music := preload("res://scripts/audio/music.gd")
var heat := 0.0
var theme := ""
var _calm := AudioStreamPlayer.new()
var _battle := AudioStreamPlayer.new()
var _new := []                       # [theme, calm, battle], from the background thread
var _mutex := Mutex.new()
var _jobs: Array[int] = []
var _hot := 0.0                      # seconds since the danger was last near, counted down
var _wait := 2.0                     # until the calm piece starts again
var _quiet := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for p: AudioStreamPlayer in [_calm, _battle]:
		p.bus = "Music"
		p.volume_db = -60.0
		add_child(p)


func start(level: String) -> void:
	var t: String = Music.LEVELS.get(level, "town")
	heat = 0.0
	_hot = 0.0
	_quiet = false
	if t == theme:
		return
	theme = t
	_calm.stop()
	_battle.stop()
	_wait = 1.5
	_jobs.append(WorkerThreadPool.add_task(_make.bind(t), false, "music"))


func _make(t: String) -> void:
	var calm := Music.compose(t, false)
	var battle := Music.compose(t, true)
	_mutex.lock()
	_new = [t, calm, battle]
	_mutex.unlock()


func hush(on: bool) -> void:
	_quiet = on


func _exit_tree() -> void:
	Music.stop = true
	for j in _jobs:
		WorkerThreadPool.wait_for_task_completion(j)


func _process(dt: float) -> void:
	if _new.size() > 0 and _mutex.try_lock():
		if _new[0] == theme:
			_calm.stream = _new[1]
			_battle.stream = _new[2]
		_new = []
		_mutex.unlock()
	if _calm.stream == null or theme == "":
		return
	var on: bool = bool(Profile.data.get("music", true)) and not _quiet
	_hot = 7.0 if heat > 0.5 else maxf(0.0, _hot - dt)
	var fight := _hot > 0.0 and on
	if fight and not _battle.playing:
		_battle.play()
	if not fight and on and not _calm.playing:
		_wait -= dt
		if _wait <= 0.0:
			_wait = randf_range(18.0, 40.0)            # (after it ends: a while with only the town)
			_calm.play()
	_fade(_battle, 0.0 if fight else -60.0, 40.0 if fight else 9.0, dt)
	_fade(_calm, 0.0 if on and not fight else -60.0, 7.0 if on and not fight else 26.0, dt)
	if _battle.volume_db < -40.0 and not fight and _battle.playing:
		_battle.stop()


func _fade(p: AudioStreamPlayer, to: float, how_fast: float, dt: float) -> void:
	p.volume_db = move_toward(p.volume_db, to, how_fast * dt)
