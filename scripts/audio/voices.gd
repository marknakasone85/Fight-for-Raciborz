extends Node
## What people say, out loud and in Polish (asked). The recordings are made by tools/voices_make.py and lie in data/voices_<level>.bin: a line's name is its English text, as it's
## written in the scripts, so nothing needs to be marked: whatever the screen shows is spoken if there's a recording of it.
##   Sfx.voices.say(text) -> how many seconds it takes (0: nobody says it)     .secs(text): only how long     .hush(): stop, somebody pressed Space
## A pack: "RVOX", how long the list is, the list as JSON {name: [where, how many bytes, seconds, what it was made from]}, then the recordings (MP3).

var _where := {}                  # name -> [file, where, bytes, seconds]
var _now := AudioStreamPlayer.new()
var _music_db := 0.0
var spoken: Array = []            # (for tests/voices.gd: what's been said)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS             # (the menu stops the game: see _process)
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, "Voice")
	AudioServer.set_bus_send(i, "Master")
	_now.bus = "Voice"
	add_child(_now)
	_music_db = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	for f in DirAccess.get_files_at("res://data"):
		if f.begins_with("voices_") and f.ends_with(".bin"):
			_open("res://data/" + f)


func _open(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_buffer(4).get_string_from_ascii() != "RVOX":
		return
	var n := f.get_32()
	var list: Variant = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	if typeof(list) != TYPE_DICTIONARY:
		return
	for k: String in list:
		_where[k] = [path, 8 + n + int(list[k][0]), int(list[k][1]), float(list[k][2])]


static func name_of(text: String) -> String:
	return text.md5_text().left(12)


func on() -> bool:
	return Sfx.on and float(Profile.data.get("voices", 1.0)) > 0.02


func secs(text: String) -> float:
	return float(_where[name_of(text)][3]) if text != "" and on() and _where.has(name_of(text)) else 0.0


func say(text: String) -> float:
	var t := secs(text)
	if t <= 0.0:
		return 0.0
	var q: Array = _where[name_of(text)]
	var f := FileAccess.open(q[0], FileAccess.READ)
	if f == null:
		return 0.0
	f.seek(q[1])
	var s := AudioStreamMP3.new()
	s.data = f.get_buffer(q[2])
	_now.stream = s
	_now.volume_db = linear_to_db(clampf(float(Profile.data.get("voices", 1.0)), 0.02, 1.0))
	_now.play()
	spoken.append(text)
	return t


func talking() -> bool:
	return _now.playing and not _now.stream_paused


func hush() -> void:
	_now.stop()


func _process(dt: float) -> void:
	_now.stream_paused = get_tree().paused
	var i := AudioServer.get_bus_index("Music")               # the music makes room for whoever's talking
	AudioServer.set_bus_volume_db(i, move_toward(AudioServer.get_bus_volume_db(i), _music_db - (7.0 if talking() else 0.0), dt * (20.0 if talking() else 7.0)))
