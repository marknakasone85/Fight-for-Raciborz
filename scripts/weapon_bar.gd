extends Control
## The weapons you have, along the bottom right: a picture of each, its number, and a gold frame round the one in your hand. After a shot the slot fills up again
## as you load. Too many to show (the free walk has them all): the ones either side of it.

const Words := preload("res://scripts/data/words.gd")
const Keys := preload("res://scripts/keys.gd")
const Arms := preload("res://scripts/arms.gd")
const Hud := preload("res://scripts/level_hud.gd")
const SLOT := Vector2(98, 60)
const MOST := 7

var town: Node3D
static var _icons := {}          # weapon -> its picture (drawn once by _shoot)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	offset_right = -36
	offset_left = -36 - (SLOT.x + 6) * MOST
	offset_bottom = -18
	offset_top = -18 - SLOT.y
	_icons.clear()                                       # (the pictures live in this bar: a new town, new ones)


func _process(_dt: float) -> void:
	queue_redraw()


## A weapon's picture: its model, lying along the slot, in a little world of its own
func _icon(id: String) -> Texture2D:
	if _icons.has(id):
		return _icons[id]
	_icons[id] = null
	var mesh: Mesh = Arms.welded(id)
	if mesh == null or mesh.get_surface_count() == 0:
		return null
	var v := SubViewport.new()
	v.size = Vector2i(176, 88)
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	add_child(v)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS          # for a moment, and then never again: the first pictures come out before the graphics card
	get_tree().create_timer(1.5).timeout.connect(func() -> void:     # has the materials ready, with pieces missing
		if is_instance_valid(v):
			v.render_target_update_mode = SubViewport.UPDATE_DISABLED)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	v.add_child(mi)
	var b := mesh.get_aabb()
	var ax := [0, 1, 2]
	ax.sort_custom(func(i: int, j: int) -> bool: return b.size[i] < b.size[j])
	if id in ["sword", "koncerz"]:                       # (a straight blade from its flat side)
		ax = [ax[1], ax[0], ax[2]]
	var out := Vector3.ZERO                              # look along its thinnest way, its longest way across the picture
	out[ax[0]] = 1.0
	var up := Vector3.ZERO
	up[ax[1]] = 1.0
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var tall := maxf(b.size[ax[1]] * 1.12, b.size[ax[2]] * 0.5 * 1.08)
	cam.size = maxf(tall, 0.05)
	cam.near = 0.01
	cam.far = 20.0
	v.add_child(cam)
	cam.look_at_from_position(b.get_center() + out * 6.0, b.get_center(), up)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 2.4
	v.add_child(sun)
	sun.look_at_from_position(b.get_center() + out * 3.0 + up * 3.0 + up.cross(out), b.get_center(), up)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.9, 0.92, 1.0)
	e.ambient_light_energy = 1.7
	cam.environment = e
	_icons[id] = v.get_texture()
	return _icons[id]


func _draw() -> void:
	var arms: Node3D = town.walker.arms
	var have: Array = arms.owned if arms.owned.size() > 0 else range(Arms.LIST.size())
	if not arms.visible or have.is_empty() or (town.level != null and town.level.view["party"]):
		return
	var font := get_theme_default_font()
	var held: Dictionary = town.level.tuned(arms.now, town.level.kit) if town.level != null else Arms.LIST[arms.now]
	if arms.glass() == "" and (town.level == null or town.level.shop == ""):          # what the one in your hand can do
		var ms: Array = Arms.meters(held)
		for i in 3:
			var y := -132.0 + 18.0 * i
			draw_string_outline(font, Vector2(size.x - 250, y + 11), Words.of(ms[i][0]), HORIZONTAL_ALIGNMENT_RIGHT, 70, 14, 5, Color(0, 0, 0, 0.75))
			draw_string(font, Vector2(size.x - 250, y + 11), Words.of(ms[i][0]), HORIZONTAL_ALIGNMENT_RIGHT, 70, 14, Color(1, 1, 1))
			Hud._meter(self, Rect2(size.x - 172, y, 104, 12), ms[i][1])
			draw_string_outline(font, Vector2(size.x - 62, y + 11), ms[i][2], HORIZONTAL_ALIGNMENT_RIGHT, 62, 14, 5, Color(0, 0, 0, 0.75))
			draw_string(font, Vector2(size.x - 62, y + 11), ms[i][2], HORIZONTAL_ALIGNMENT_RIGHT, 62, 14, Color(1, 1, 1))
	var at: int = maxi(0, have.find(arms.now))
	var n := mini(MOST, have.size())
	var first := clampi(at - n / 2, 0, have.size() - n)
	for i in n:
		var k: int = have[first + i]
		var w: Dictionary = Arms.LIST[k]
		var mine: bool = k == arms.now
		var r := Rect2(Vector2(size.x - (n - i) * (SLOT.x + 6) + 6, 0 if not mine else -5), SLOT + Vector2(0, 0 if not mine else 5))
		var b := StyleBoxFlat.new()
		b.bg_color = Color(0.16, 0.15, 0.14, 0.62) if not mine else Color(0.34, 0.27, 0.12, 0.85)
		b.border_color = Keys.GOLD if mine else Color(1, 1, 1, 0.20)
		b.set_border_width_all(3 if mine else 1)
		b.set_corner_radius_all(5)
		draw_style_box(b, r)
		if mine and arms.busy > 0.25 and float(held["every"]) > 1.0:          # loading
			var left := clampf(arms.busy / float(held["every"]), 0.0, 1.0)
			draw_rect(Rect2(r.position + Vector2(4, r.size.y - 9), Vector2((r.size.x - 8) * (1.0 - left), 5)), Keys.GOLD)
		var t := _icon(w["id"])
		if t:
			draw_texture_rect(t, Rect2(r.position + Vector2(6, 10), Vector2(86, 43)), false, Color(1, 1, 1, 1.0 if mine else 0.72))
		else:
			draw_string(font, r.position + Vector2(4, 38), Words.of(w["name"]), HORIZONTAL_ALIGNMENT_CENTER, SLOT.x - 8, 13, Color(1, 1, 1, 0.9))
		if town.level != null and town.level.made(k, town.level.kit) > 0:          # how many times it's been made better
			Hud._stars(self, r.position + Vector2(r.size.x - 40, 11), town.level.made(k, town.level.kit), 4.5)
		if town.level != null and first + i < 9:
			Keys.paint(self, font, r.position + Vector2(4, 4), [str(first + i + 1)], 17.0, 1.0 if mine else 0.7)
