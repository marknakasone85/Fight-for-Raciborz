extends Node
## Does everything that makes a sound work? With nothing coming out of the loudspeakers:
##   tests/game.pl 60 --headless --audio-driver Dummy --path . -- --test=sound --sound [--level=1920]
## Waits for the sounds and the music to be made, plays each of them, listens to how loud the two buses are, and walks from the street into a church.
const Sounds := preload("res://scripts/audio/sounds_1241.gd")
var town: Node3D
var bad := 0


func say(ok: bool, text: String) -> void:
	bad += int(not ok)
	print("%s %s" % ["ok  " if ok else "BAD ", text])


func loud(bus: String, secs: float) -> float:
	var i := AudioServer.get_bus_index(bus)
	var top := -200.0
	var t := 0.0
	while t < secs:
		await get_tree().process_frame
		t += get_process_delta_time()
		top = maxf(top, AudioServer.get_bus_peak_volume_left_db(i, 0))
	return top


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	var want := 0
	for nm: String in Sounds.LIST:
		want += int(Sounds.LIST[nm][0])
	while Sfx._have.size() < want and Time.get_ticks_msec() - t0 < 40000:
		await get_tree().create_timer(0.2).timeout
	say(Sfx._have.size() == want, "%d of %d sounds made, in %.1f s" % [Sfx._have.size(), want, (Time.get_ticks_msec() - t0) / 1000.0])
	while (Sfx.tunes._calm.stream == null) and Time.get_ticks_msec() - t0 < 45000:
		await get_tree().create_timer(0.2).timeout
	say(Sfx.tunes._calm.stream != null, "the music (%s) was ready after %.1f s" % [Sfx.tunes.theme, (Time.get_ticks_msec() - t0) / 1000.0])
	await get_tree().create_timer(9.0).timeout
	var m: float = await loud("Music", 2.0)
	say(Sfx.tunes._calm.playing and m > -45.0 and m < -3.0, "the calm piece plays: %.0f dB" % m)
	if town.level != null:                                     # (the level says how hot it is: hold it there)
		town.level.set_process(false)
	Sfx.tunes.heat = 1.0
	await get_tree().create_timer(2.5).timeout
	m = await loud("Music", 2.0)
	say(Sfx.tunes._battle.playing and m > -40.0 and m < 0.0, "the battle piece takes over: %.0f dB" % m)
	Sfx.tunes.heat = 0.0
	Sfx.tunes.hush(true)
	var w: Node3D = town.walker
	town.get_node("Ambience").set_process(false)               # (its dogs and cocks were measured along with whatever was playing)
	for nm: String in ["bird", "crow", "owl", "dog", "cock", "faraway", "door", "step", "step_grass", "step_snow", "step_wood", "step_hall", "clang", "swing", "thunk", "coin", "iron", "scrap", "anvil", "draw", "ready", "blast", "break", "cheer", "chant", "rifle", "eat", "mosin", "ppsh", "ak", "smg", "mg", "pistol", "musket", "cannon", "rocket", "reload", "twang", "arrows", "hoof", "neigh", "howl", "sheep", "cow", "bell"]:
		for i in 9:
			for v in Sfx._voices:
				v.stop()
		await get_tree().create_timer(0.25).timeout
		Sfx.at(nm, w.cam.global_position + Vector3(0.0, 0.0, -2.0))
		m = await loud("World", 0.6)
		say(m > -50.0 and m < 6.0, "%s: %.0f dB" % [nm, m])
	for nm: String in ["water", "crickets", "murmur", "birds", "cafe"]:
		town.get_node("Ambience").set_process(false)
		for v in Sfx._voices:
			v.stop()
		Sfx.hum(nm, 1.0)
		await get_tree().create_timer(2.6).timeout
		m = await loud("World", 0.5)
		say(m > -60.0 and m < -3.0, "%s, on and on: %.0f dB" % [nm, m])
		if m >= -3.0:
			for v in Sfx._voices + Sfx._flat:
				if v.playing:
					for k: String in Sfx._have:
						if Sfx._have[k] == v.stream:
							print("     playing too: ", k, " ", v.volume_db)
		Sfx.hum(nm, 0.0)
	town.get_node("Ambience").set_process(true)
	if town.rooms:
		var c: Dictionary = town.rooms.CHURCHES["church_james"]
		var o: Vector2 = c["o"]
		var y: float = town.height(o.x, o.y) + 0.6
		w.place(Vector3(o.x, y, o.y) - Vector3(c["x"].x, 0, c["x"].y) * 12.0, 0.0)
		await get_tree().create_timer(1.4).timeout
		var street: String = town.underfoot()
		var dry: float = Sfx._room.wet
		w.place(Vector3(o.x, y, o.y) + Vector3(c["x"].x, 0, c["x"].y) * 5.0, 0.0)
		await get_tree().create_timer(1.8).timeout
		say(dry < 0.02 and Sfx._room.wet > 0.3 and town.underfoot() == "step_hall", "into the church: echo %.2f to %.2f, footsteps %s to %s" % [dry, Sfx._room.wet, street, town.underfoot()])
		if town.level == null:
			m = await loud("World", 2.0)
			say(m > -45.0, "the organ: %.0f dB" % m)
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	print("CLOSING %d" % Time.get_ticks_msec())
	get_tree().quit()
