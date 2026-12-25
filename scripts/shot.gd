extends RefCounted
## A bullet you can see: Shot.fire(town, from, to, {...}) on every computer. It only shows; who's hit is settled elsewhere. What it looks like: fx.gd shoot().
##   "col": the streak's colour   "hit": is something solid there   "normal": which way it faces   "body": it went into somebody   "metal": it struck a machine   "water": a jet of water
##   "rocket": slower, with smoke behind it   "flash": how big the flash is

const ROCKET := 85.0


static func fire(town: Node3D, from: Vector3, to: Vector3, o := {}) -> void:
	var lv: Node = town.level if "level" in town else null
	if lv != null and "replay" in lv and lv.replay != null and not o.has("again"):          # (how you went down: replay.gd)
		if lv.replay.playing and lv.replay._ui.visible:
			return
		lv.replay.shot(from, to, o)
	if town.fx != null:
		town.fx.shoot(from, to, o)


## A colour that glows (the dots of a grenade's way through the air: level.gd)
static var _mats := {}
static func glowing(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = c
		m.disable_fog = true
		_mats[c] = m
	return _mats[c]
