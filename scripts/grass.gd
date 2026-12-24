extends Node3D
## Real grass round your feet: little tiles of it that come and go as you walk.

const Trees := preload("res://scripts/battle/props_trees.gd")
const TILE := 11.0
const REACH := 4

var town: Node3D
var _tiles := {}
var _mesh: Mesh


func _ready() -> void:
	_mesh = Trees.grass_mesh("temperate")


func _process(_dt: float) -> void:
	var p: Vector3 = town.walker.cam.global_position
	var at := Vector2i(floori(p.x / TILE), floori(p.z / TILE))
	for k: Vector2i in _tiles.keys():
		if maxi(absi(k.x - at.x), absi(k.y - at.y)) > REACH + 1:
			if _tiles[k]:
				_tiles[k].queue_free()
			_tiles.erase(k)
	if p.y - town.height(p.x, p.z) > 40.0:
		return
	var made := 0
	var reach := REACH if town.old_book == "" else REACH - 1          # (out in the country it's everywhere: a little less far)
	for r in reach + 1:                    # the nearest first, a few in each frame
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				var k := at + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == r and not _tiles.has(k):
					_tiles[k] = _grow(k)
					made += 1
					if made >= 3:
						return


func _grow(k: Vector2i) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k)
	var spots: Array[Transform3D] = []
	for i in 210:
		var x := (k.x + rng.randf()) * TILE
		var z := (k.y + rng.randf()) * TILE
		if absf(x) > town.half - 5.0 or absf(z) > town.half - 5.0:
			continue
		if town.map == "grom" and (z > 0.0 or town.height(x, z) < town.river + 1.0):          # (no grass on the terminal, nor in the dust of the valley)
			continue
		if town.lodges != null and town.lodges.covers(x, z):
			continue
		var jx := x + rng.randf_range(-0.55, 0.55)
		var jz := z + rng.randf_range(-0.55, 0.55)
		var a: Color = town.pixel(0, jx, jz)
		if town.old_book != "":                       # 1648: none on the tracks, little by the houses and in the corn
			if a.r > 0.25 or a.g > 0.55 or (a.b > 0.5 and rng.randf() > 0.15) or rng.randf() < 0.35:          # (and thinner: it's everywhere out here)
				continue
			var yo: float = town.height(x, z)
			var so := rng.randf_range(0.45, 0.85)
			spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(so, so * rng.randf_range(0.6, 1.0), so)), Vector3(x, yo - 0.03, z)))
			continue
		var b: Color = town.pixel(1, jx, jz)
		var c: Color = town.pixel(2, x, z)
		if a.r + a.g + a.b * 0.8 + b.r + b.g + c.g * 0.9 + c.b > 0.3 or town.pixel(3, x, z).r > 0.02 or (c.r > 0.5 and rng.randf() > 0.3) or (b.b > 0.5 and rng.randf() > 0.45):
			continue
		var y: float = town.height(x, z)
		if y < town.river + 0.5:
			continue
		var s := rng.randf_range(0.45, 0.85)
		spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.6, 1.0), s)), Vector3(x, y - 0.03, z)))
	if spots.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi
