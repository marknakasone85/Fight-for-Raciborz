extends Node
## This computer's player. Saved in user://profile.json. (Tests with --profile=X use profile_X.json.)

var path := "user://profile.json"
## "rejoin": the game this computer was last in; "host_code": the join code it last gave out; "ask_code": it asks friends for one
var data := {"name": "", "id": "", "rejoin": {}, "host_code": {}, "ask_code": false, "levels": {}, "bank": 0.0, "difficulty": "normal", "blood": true, "music": true, "lang": "pl", "keys": true, "mouse": 1.0, "volume": 1.0, "fall_cart": [], "1648_fair": 0.0}


func _ready() -> void:
	if Settings.has_arg("profile"):
		path = "user://profile_%s.json" % Settings.arg("profile").validate_filename()
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		var d: Variant = JSON.parse_string(f.get_as_text()) if f else null
		if typeof(d) == TYPE_DICTIONARY:
			for k: String in data:
				if typeof(d.get(k)) == typeof(data[k]):
					data[k] = d[k]
	if str(data["id"]).length() < 8:          # who this player is, so a host can give them their gold back
		data["id"] = "%08x%08x" % [randi(), randi()]
		save()
	if Settings.has_arg("name"):
		data["name"] = Settings.arg("name").substr(0, 16)
	if Settings.has_arg("lang"):
		data["lang"] = "en" if Settings.arg("lang") == "en" else "pl"
	Settings.apply()
	preload("res://scripts/data/words.gd").setup()          # Polish or English on every screen


func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


## The furthest stage of a level this player has seen
func reached(level: String, stage: int) -> void:
	if Settings.has_arg("test") and not Settings.has_arg("profile"):
		return
	var l: Dictionary = data["levels"].get(level, {})
	if stage > int(l.get("stage", 0)):
		l["stage"] = stage
		data["levels"][level] = l
		save()


func won(level: String, gold: int) -> void:
	if Settings.has_arg("test") and not Settings.has_arg("profile"):
		return
	var l: Dictionary = data["levels"].get(level, {})
	l["won"] = int(l.get("won", 0)) + 1
	data["levels"][level] = l
	data["bank"] = maxf(float(data["bank"]), float(gold))
	save()


func player_id() -> String:
	return str(data["id"])


func player_name() -> String:
	var n := str(data["name"]).strip_edges().substr(0, 16)
	return n if n != "" else "Friend"
