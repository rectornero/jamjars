extends Control
## The person on the evening page: their painted figure when the game has one, else the room's stand-in
## silhouette. They breathe, lean a little toward what you point at, and notice when you look at them.
## Owner: the warm UI thread.

signal noticed

const MOODS := ["neutral", "bright", "flustered", "dozing"]

var room                          # hub_room.gd
var reduced := false
var depth := "flat"               # hub.gd depth_mode: "A" casts her paper shadow on the wall behind
var feet := Vector2(640, 700)
var h := 600.0
var face := Rect2()
var busy := false                 # true while an option is under the pointer

var _tex: Dictionary = {}         # mood -> Texture2D
var _used := Rect2()              # the visible part of the neutral texture, in its pixels
var _mood := "neutral"
var _prev := ""
var _fade := 1.0
var _lean := 0.0
var _lean_to := 0.0
var _t := 0.0
var _look := 0.0
var _cool := 0.0
var _shade: Control               # the room's light, clipped to the figure


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_shade = Control.new()
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.draw.connect(_draw_shade)
	add_child(_shade)


func _draw_shade() -> void:
	if room == null:
		return
	for l in room.person_lights(painted()):
		room.light(_shade, l.at, float(l.r), l.c, float(l.a))


func setup(p_room, textures: Dictionary, reduced_motion: bool) -> void:
	room = p_room
	reduced = reduced_motion
	var who: Dictionary = room.person()
	feet = who.get("feet", feet)
	h = float(who.get("h", h))
	for m in MOODS:
		var p := String(textures.get(m, ""))
		if p != "" and ResourceLoader.exists(p):
			_tex[m] = load(p)
	if _tex.has("neutral") and flat(_tex.neutral):
		_tex.clear()      # a flat "art coming" placeholder: the room's own stand-in, lit by its lamps, reads better here
	if _tex.has("neutral"):
		var img: Image = (_tex.neutral as Texture2D).get_image()
		_used = Rect2(img.get_used_rect()) if img != null else Rect2(Vector2.ZERO, (_tex.neutral as Texture2D).get_size())
		if _used.size.y < 8.0:
			_used = Rect2(Vector2.ZERO, (_tex.neutral as Texture2D).get_size())
	else:
		_tex.clear()
	face = who.get("face", Rect2(feet + Vector2(-0.06 * h, -0.995 * h), Vector2(0.12, 0.15) * h))
	if painted():
		face = Rect2(feet + Vector2(-0.075 * h, -0.94 * h), Vector2(0.15, 0.16) * h)


## True for a flat placeholder (a few hundred colours at most) rather than a painting (well over a thousand).
## Measured on the game's own figures, 46 x 100 sample: paintings 1,200-2,000 colours, placeholders 137-187.
static func flat(tex: Texture2D) -> bool:
	var img: Image = tex.get_image() if tex != null else null
	if img == null:
		return false
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(46, 100, Image.INTERPOLATE_NEAREST)
	var seen := {}
	for y in 100:
		for x in 46:
			var c := img.get_pixel(x, y)
			if c.a > 0.8:
				seen[c.to_rgba32()] = true
	return seen.size() < 500


func painted() -> bool:
	return not _tex.is_empty()


## Their head with its hair: what a card must never sit on.
func head() -> Rect2:
	if painted():
		return Rect2(feet + Vector2(-0.14 * h, -1.02 * h), Vector2(0.28, 0.3) * h)
	return Rect2(feet + Vector2(-0.085 * h, -1.07 * h), Vector2(0.17, 0.22) * h)


## Everything of them you can see and touch (the room may cut it off with furniture).
func body() -> Rect2:
	return Rect2(feet + Vector2(-0.17 * h, -h), Vector2(0.34 * h, h))


func set_mood(m: String) -> void:
	if m == _mood or not m in MOODS:
		return
	_prev = _mood
	_mood = m
	_fade = 0.0 if not reduced else 1.0


## -1..1: lean toward the left or the right of the room.
func look_toward(x: float) -> void:
	_lean_to = clampf((x - feet.x) / 520.0, -1.0, 1.0)


func look_home() -> void:
	_lean_to = 0.0


func _process(delta: float) -> void:
	_t += delta
	_lean = lerpf(_lean, _lean_to, clampf(delta * (3.2 if not reduced else 30.0), 0.0, 1.0))
	_fade = minf(1.0, _fade + delta * 3.0)
	_cool = maxf(0.0, _cool - delta)
	if not busy and face.has_point(get_local_mouse_position()) and _cool <= 0.0:
		_look += delta
		if _look > 1.2:
			_look = 0.0
			_cool = 7.0
			noticed.emit()
	else:
		_look = 0.0
	queue_redraw()
	_shade.queue_redraw()


func _draw() -> void:
	var breath := 0.0 if reduced else sin(_t * 1.5)
	if _tex.is_empty():
		room.paint_person(self, feet, h, breath, _lean)
		return
	var sc := h / _used.size.y
	var rot := _lean * 0.028
	draw_set_transform(feet, rot, Vector2(1.0, 1.0 + breath * 0.004))
	var origin := Vector2(-(_used.position.x + _used.size.x * 0.5) * sc, -_used.end.y * sc)
	if _fade < 1.0 and _tex.has(_prev):
		var tp: Texture2D = _tex[_prev]
		draw_texture_rect(tp, Rect2(origin, tp.get_size() * sc), false, Color(1, 1, 1, 1.0))
	var tx: Texture2D = _tex.get(_mood, _tex.neutral)
	draw_texture_rect(tx, Rect2(origin, tx.get_size() * sc), false, Color(1, 1, 1, _fade if _tex.has(_prev) else 1.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Depth A: her cut-paper shadow on the room behind her (drawn by a layer under her, see hub.gd).
func paint_shadow(ci: CanvasItem) -> void:
	if _tex.is_empty():
		return
	var sc := h / _used.size.y
	var tx: Texture2D = _tex.get(_mood, _tex.neutral)
	var origin := Vector2(-(_used.position.x + _used.size.x * 0.5) * sc, -_used.end.y * sc)
	ci.draw_set_transform(feet + Vector2(22, -10), _lean * 0.028, Vector2.ONE)
	ci.draw_texture_rect(tx, Rect2(origin, tx.get_size() * sc), false, Color(0.05, 0.02, 0.08, 0.34))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
