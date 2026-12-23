extends Node
## Do people really talk? With nothing coming out of the loudspeakers:
##   tests/game.pl 70 --headless --audio-driver Dummy --path . -- --test=voices --sound --cuts --level=1241
## Every recording opens and is as long as its pack says; then the level's first cut-scene: each picture stays until its line is over, the music makes room, the menu stops the voice, and with the slider at nothing nobody talks.
const V := preload("res://scripts/audio/voices.gd")
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.data["voices"] = 1.0
	Profile.data["music"] = true
	var v: Node = Sfx.voices
	say(v._where.size() > 0, "%d recordings" % v._where.size())
	var wrong := 0
	var mins := 0.0
	for k: String in v._where:
		var q: Array = v._where[k]
		var f := FileAccess.open(q[0], FileAccess.READ)
		f.seek(q[1])
		var s := AudioStreamMP3.new()
		s.data = f.get_buffer(q[2])
		mins += float(q[3]) / 60.0
		if absf(s.get_length() - float(q[3])) > 0.2 or s.get_length() < 0.2:
			wrong += 1
			if wrong < 5:
				print("     %s: %.2f s, not %.2f" % [k, s.get_length(), q[3]])
	say(wrong == 0, "all of them open and are as long as they should be (%.0f minutes)" % mins)
	for i in 600:
		if town.level and town.level.cut and town.level.cut.playing:
			break
		await get_tree().process_frame
	var cut: Node = town.level.cut
	say(cut.playing, "a cut-scene plays")
	var i := AudioServer.get_bus_index("Voice")
	var m := AudioServer.get_bus_index("Music")
	var loud := -200.0
	var low := 0.0
	var early := 0
	var t := 0.0
	var paused := false
	while cut.playing and t < 38.0:
		var was: int = v.spoken.size()
		await get_tree().process_frame
		t += get_process_delta_time()
		loud = maxf(loud, AudioServer.get_bus_peak_volume_left_db(i, 0))
		low = minf(low, AudioServer.get_bus_volume_db(m))
		if v.spoken.size() > was and was > 0 and v.talking() and v._now.get_playback_position() > 0.6:
			early += 1
		if v.talking() and v.spoken.size() == 2 and not paused:
			paused = true
			get_tree().paused = true
			await get_tree().create_timer(0.3, true).timeout
			say(not v.talking(), "the menu stops the voice")
			get_tree().paused = false
			await get_tree().create_timer(0.2, true).timeout
			say(v.talking(), "and it goes on afterwards")
	say(v.spoken.size() >= 3, "%d lines said in %.0f s: %s" % [v.spoken.size(), t, str(v.spoken).left(160)])
	say(loud > -40.0, "you hear it (%.0f dB)" % loud)
	say(low < -12.0, "the music makes room (%.0f dB)" % low)
	say(early == 0, "nobody's cut off by the next line")
	cut._stop = true
	await get_tree().create_timer(0.5).timeout
	say(not v.talking() or v.spoken.size() > 3, "Esc: the voice stops with the pictures")
	if town.level_name == "1241":                       # and what somebody says in the middle of it
		var before: int = v.spoken.size()
		town.level.screen._queue.clear()
		town.level.screen._say_t = 0.0
		town.level.screen.say("The captain", "Behind you!")
		await get_tree().create_timer(0.5).timeout
		say(v.spoken.size() > before and v.spoken[-1] == "Behind you!" and v.talking(), "the captain's shout is out loud too")
	Profile.data["voices"] = 0.0
	say(v.secs(v.spoken[0]) == 0.0 and v.say(v.spoken[0]) == 0.0, "with the slider at nothing nobody talks")
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
