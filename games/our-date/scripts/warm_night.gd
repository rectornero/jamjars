extends Control
## "A Warm Night on the Contrary": Our Place's warm off-screen device for an intimate night.
## We stay in their cabin. A hanging lantern glows, the camera politely looks away toward it (a slow drift in, the
## room going soft, dark and rosy), the whole frame breathes in a gentle bounce with a playful double-hop or two,
## and soft hearts in the date's colour and lamp-gold rise from the glow and sway away. In the lamplight a small
## character touch: Aria's two mismatched cups slide together until they touch, Matilda's boots (hers and yours)
## stand by the door until one leans on the other, Wilhelm's kettle breathes out one slow heart of steam, Martin's
## bell ties its own ribbon into a bow. The lamp sinks to an ember, warm dark, then morning: dawn light slanting in,
## the touch still there, and the Ship's Log. Nothing of the night itself is shown.
## Click / Space / Enter: first press skips to the morning, second ends it.
## Reduced motion: no bounce, no drift, no rising; hearts appear in place and fade. Colours and text unchanged.

signal finished

var reduced := false
var who := ""          # display name
var who_id := ""       # aria/matilda/wilhelm/martin/clem/delia/charlotte/mara
var font_title: Font
var font_body: Font
var font_hand: Font

var t := 0.0
var _done := false
var _rung := false
var _hearts: Array = []
var _still_hearts: Array = []
var _motes: Array = []
var _spawn_acc := 0.0
var _rng := RandomNumberGenerator.new()
var _room: Texture2D
var _lamp: Texture2D
var _mug: Texture2D
var _mug_l: Texture2D
var _kettle: Texture2D
var _chime: AudioStreamPlayer
var _light: Control
var _front: Control

const DUR := 11.7
const MORNING := 9.4
const DIM_FROM := 7.9
const DIM_TO := 9.1
const HOPS := [3.7, 6.3]
const TOUCH_FROM := 3.3
const TOUCH_TO := 6.0
const PX := 5
const LAMP_HOOK := Vector2(880, 150)    # where the lantern's ring hangs (world, room space)
const GLASS := Vector2(880, 250)        # the lit glass of the lantern
const SHELF_Y := 470.0
const BM := 12.0                        # spare room kept around the frame for the bounce

const C_WARM_BLACK := Color("#1c0b12")
const C_GOLD := Color("#f2c46b")
const C_PEACH := Color("#f3a58c")
const C_CREAM := Color("#fbefd9")
const C_WOOD := Color("#6b4128")
const C_WOOD_HI := Color("#9a6440")

const COLOURS := {
	"aria": Color("#c9a0dc"),
	"matilda": Color("#7fb89a"),
	"wilhelm": Color("#e0894f"),
	"martin": Color("#b48ad8"),
	"clem": Color("#d0675a"),
	"delia": Color("#c9944f"),
	"charlotte": Color("#f2743a"),
	"mara": Color("#7fae6a"),
}

const TOUCH_LINES := {
	"aria": "Two cups that don't match. Touching.",
	"matilda": "Her boots and yours, lined up by the door. One leans in.",
	"wilhelm": "The kettle, left on low, lets out one slow breath.",
	"martin": "The bell won't ring tonight. Its ribbon ties itself a bow.",
	"clem": "A stub of chalk rolls off the shelf and leaves one small mark on the floor.",
	"delia": "In its case on the shelf, a tuning fork goes on humming all by itself, and nobody checks it.",
	"charlotte": "The little flame on the shelf leans towards the bunk, and stays small.",
	"mara": "Two pairs of hand-wraps on one hook slide together until they're a single tangle.",
}

const LOG_LINES := {
	"aria": "Ship's log: cabin lights out late. Back on early. Two cups, still touching.",
	"matilda": "Ship's log: cabin lights out late. Back on early. Boots by the door, leaning.",
	"wilhelm": "Ship's log: cabin lights out late. Back on early. Kettle cold. Nobody minded.",
	"martin": "Ship's log: cabin lights out late. Back on early. One bell, tied in a bow.",
	"clem": "Ship's log: cabin lights out late. Back on early. One chalk mark, nobody counting.",
	"delia": "Ship's log: cabin lights out late. Back on early. One fork left ringing. Nobody checked it.",
	"charlotte": "Ship's log: cabin lights out late. Back on early. One small flame, never checked.",
	"mara": "Ship's log: cabin lights out late. Back on early. One sandbag under a towel. Nobody asked.",
}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_rng.seed = 1402
	_room = _load_tex("res://assets/place/rooms/ourplace.jpg")
	_lamp = _px_tex("res://assets/place/decor/prop_lantern-hanging-a.png", false, Color(0, 0, 0, 0))
	_mug = _px_tex("res://assets/place/decor/prop_mug.png", false, Color(0, 0, 0, 0))
	_mug_l = _px_tex("res://assets/place/decor/prop_mug.png", true, _col())
	_kettle = _px_tex("res://assets/place/decor/prop_kettle.png", false, Color(0, 0, 0, 0))
	# the light layer adds onto the scene, so the lamp and the dawn really brighten the room
	_light = _layer()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = mat
	_light.draw.connect(_draw_light)
	_front = _layer()
	_front.draw.connect(_draw_front)
	if ResourceLoader.exists("res://assets/place/audio/amb_chime.wav"):
		var s: AudioStream = load("res://assets/place/audio/amb_chime.wav") as AudioStream
		if s:
			_chime = AudioStreamPlayer.new()
			_chime.bus = "Sound" if AudioServer.get_bus_index("Sound") != -1 else "Master"
			_chime.stream = s
			_chime.volume_db = -10.0
			add_child(_chime)
	# reduced motion: a fixed constellation of hearts around the lamp that simply fades in and out
	for i in 16:
		var p := Vector2.ZERO
		for _try in 12:
			p = GLASS + Vector2(_rng.randf_range(-300, 300), _rng.randf_range(-215, 40))
			if absf(p.x - GLASS.x) > 70.0:
				break
		_still_hearts.append({"p": p, "s": _rng.randf_range(8.0, 15.0), "col": _pick_col(), "rot": _rng.randf_range(-0.3, 0.3)})
	for i in 34:
		_motes.append({"p": Vector2(_rng.randf() * 1280.0, _rng.randf() * 720.0), "r": _rng.randf_range(1.0, 2.4), "ph": _rng.randf() * TAU})


func _layer() -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(c)
	return c


func _load_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _px_tex(path: String, flip: bool, tint: Color) -> Texture2D:
	## The decor props are tiny pixel sprites: blow them up crisply once, so linear filtering keeps them clean.
	## With a tint, the blue glaze is repainted in that colour (the second, mismatched cup).
	var tex := _load_tex(path)
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if tint.a > 0.0:
		for y in img.get_height():
			for x in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.b > c.r + 0.06:
					var lum := c.get_luminance()
					var n: Color = tint.lightened(0.15) * (0.55 + lum * 1.6)
					img.set_pixel(x, y, Color(minf(n.r, 1.0), minf(n.g, 1.0), minf(n.b, 1.0), c.a))
	if flip:
		img.flip_x()
	img.resize(img.get_width() * PX, img.get_height() * PX, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


func _col() -> Color:
	if COLOURS.has(who_id):
		var c: Color = COLOURS[who_id]
		return c
	return Color("#e98aa6")


func _pick_col() -> Color:
	var r := _rng.randf()
	if r < 0.45:
		return _col().lightened(_rng.randf_range(0.0, 0.2))
	if r < 0.85:
		return C_GOLD.lerp(Color("#ffd99a"), _rng.randf())
	return C_PEACH


# ---------------------------------------------------------------- flow

func _process(delta: float) -> void:
	t += delta
	if not reduced:
		_tick_hearts(delta)
	if t >= MORNING and not _rung:
		_rung = true
		if _chime:
			_chime.play()
	if t >= DUR:
		_finish()
		return
	queue_redraw()
	_light.queue_redraw()
	_front.queue_redraw()


func _tick_hearts(delta: float) -> void:
	# the count swells from the first bounces, peaks mid-night, then eases off as the lamp dims
	var rate := 10.0 * smoothstep(1.7, 4.6, t) * (1.0 - smoothstep(5.8, 8.0, t))
	if t < 8.0:
		_spawn_acc += rate * delta
	while _spawn_acc >= 1.0:
		_spawn_acc -= 1.0
		var a := _rng.randf() * TAU
		var off := Vector2(cos(a) * _rng.randf_range(20, 150), sin(a) * _rng.randf_range(0, 60))
		_hearts.append({"p": GLASS + off, "vy": _rng.randf_range(38, 62), "life": 0.0,
			"max": _rng.randf_range(3.2, 4.6), "s": _rng.randf_range(9.0, 18.0), "col": _pick_col(),
			"ph": _rng.randf() * TAU, "sw": _rng.randf_range(14, 34), "dx": _rng.randf_range(-30, 30)})
	var settle := smoothstep(DIM_FROM, DIM_TO, t)
	for h in _hearts:
		h.life += delta
		var p: Vector2 = h.p
		var vy: float = h.vy
		var dx: float = h.dx
		h.p = p + Vector2(dx * delta, -vy * delta * (1.0 - 0.75 * settle))
	_hearts = _hearts.filter(func(h): return h.life < h.max)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		accept_event()
		_press()


func _input(e: InputEvent) -> void:
	var ke := e as InputEventKey
	if ke and ke.pressed and not ke.echo:
		var k := ke.keycode
		if k == KEY_SPACE or k == KEY_ENTER or k == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_press()


func _press() -> void:
	if _done:
		return
	if t < MORNING:
		t = MORNING
		_hearts.clear()
		_spawn_acc = 0.0
	else:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


# ---------------------------------------------------------------- timing helpers

func _ease(a: float, b: float) -> float:
	return smoothstep(a, b, t)


func _night() -> bool:
	return t < MORNING


func _drift() -> float:
	## How far the camera has looked away toward the lamp.
	if reduced or not _night():
		return 0.0
	return _ease(1.5, 7.2)


func _bounce() -> Vector2:
	## x: vertical offset in px (negative is up), y: soft swell on each landing (0..1).
	if reduced or not _night():
		return Vector2.ZERO
	var env := _ease(1.8, 2.8) * (1.0 - _ease(7.0, 8.3))
	var s := absf(sin(t * PI / 1.45))
	var lift := s * s * (3.0 - 2.0 * s)
	var y := -lift * 4.0 * env
	var swell := (1.0 - lift) * env
	for h in HOPS:
		var d: float = t - float(h)
		if d > 0.0 and d < 1.0:
			# a playful little double-bounce: two hops, the second smaller
			var hop := absf(sin(d * PI / 0.36)) * exp(-d * 2.8)
			y -= hop * 6.0 * env
			swell += (1.0 - hop) * 0.5 * exp(-d * 2.8) * env
	return Vector2(y, swell)


func _cam() -> Transform2D:
	## Room space to screen: the camera leans toward the lamp and the frame breathes.
	if reduced:
		return Transform2D.IDENTITY
	var k := _drift()
	var z := 1.03 + 0.09 * k
	if not _night():
		z = 1.03 + 0.025 * _ease(MORNING, DUR)
	var b := _bounce()
	z *= 1.0 + 0.007 * b.y
	var f := Vector2(640, 360).lerp(GLASS, 0.32 * k)
	var mx := 640.0 / z + BM
	var my := 360.0 / z + BM
	f.x = clampf(f.x, mx, 1280.0 - mx)
	f.y = clampf(f.y, my, 720.0 - my)
	return Transform2D(0.0, Vector2(z, z), 0.0, Vector2(640, 360 + b.x) - f * z)


func _lamp_level() -> float:
	## 1 = lit, ~0.18 = an ember, 0 = out (morning).
	if not _night():
		return 0.0
	var fl := 0.0 if reduced else 0.035 * sin(t * 5.3) + 0.02 * sin(t * 8.9)
	return clampf(lerpf(1.0, 0.18, _ease(DIM_FROM, DIM_TO)) * smoothstep(0.0, 0.5, t + 0.25) + fl, 0.0, 1.1)


func _touch_k() -> float:
	## Progress of the character's tender touch, 0..1 (eased); it stays done in the morning.
	if not _night():
		return 1.0
	if reduced:
		return _ease(TOUCH_FROM + 1.0, TOUCH_FROM + 1.8)
	return _ease(TOUCH_FROM, TOUCH_TO)


func _dawn() -> float:
	return 0.0 if _night() else _ease(MORNING, MORNING + 1.1)


func _fh() -> Font:
	return font_hand if font_hand else ThemeDB.fallback_font


func _fb() -> Font:
	return font_body if font_body else ThemeDB.fallback_font


func _ft() -> Font:
	return font_title if font_title else ThemeDB.fallback_font


func _heart_pts(c: Vector2, s: float, rot := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		var v := Vector2(16.0 * pow(sin(a), 3), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * s / 16.0
		pts.append(c + v.rotated(rot))
	return pts


func _soft_heart(ci: CanvasItem, c: Vector2, s: float, col: Color, a: float, rot := 0.0) -> void:
	## A soft rounded heart: two faint halos, a body, and a small highlight on the left lobe.
	if a <= 0.01 or s < 1.0:
		return
	ci.draw_colored_polygon(_heart_pts(c, s * 1.6, rot), Color(col, 0.10 * a))
	ci.draw_colored_polygon(_heart_pts(c, s * 1.25, rot), Color(col, 0.2 * a))
	ci.draw_colored_polygon(_heart_pts(c, s, rot), Color(col, 0.88 * a))
	ci.draw_circle(c + Vector2(-0.45 * s, -0.42 * s).rotated(rot), s * 0.2, Color(1, 1, 1, 0.45 * a))


# ---------------------------------------------------------------- scene (room, lamp, touch)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), C_WARM_BLACK)
	var cam := _cam()
	var dawn := _dawn()
	draw_set_transform_matrix(cam)
	if _room:
		var mod := Color(1.0, 0.87, 0.74).lerp(Color(0.72, 0.46, 0.42), _ease(1.5, 6.5) if _night() else 0.0)
		if not _night():
			mod = Color(0.86, 0.74, 0.66).lerp(Color(1.0, 0.94, 0.84), dawn)
		var r := Rect2(0, 0, 1280, 720)
		draw_texture_rect(_room, r, false, mod)
		# a cheap defocus: the room drawn again, nudged a few px each way, as the eye goes to the lamp
		var blur := _ease(1.5, 5.5) if _night() else 0.0
		if blur > 0.01:
			var o := 3.5 * blur
			for d in [Vector2(o, 0), Vector2(-o, 0), Vector2(0, o), Vector2(0, -o), Vector2(o, o) * 0.7, Vector2(-o, -o) * 0.7]:
				var dv: Vector2 = d
				draw_texture_rect(_room, Rect2(dv, r.size), false, Color(mod, 0.2 * blur))
	# the room darkens and goes rosy while we look away; the lamp corner stays bright (see the light layer)
	if _night():
		draw_rect(Rect2(-50, -50, 1380, 820), Color(0.24, 0.06, 0.1, 0.26 * _ease(1.5, 6.5)))
	_draw_lantern()
	_draw_touch()
	# the lamp sinking to an ember takes the whole cabin into warm dark
	var dim := 0.0
	if _night():
		dim = 0.86 * _ease(DIM_FROM, DIM_TO)
	else:
		dim = 0.86 * (1.0 - _ease(MORNING, MORNING + 0.9))
	dim = maxf(dim, 1.0 - _ease(0.0, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if dim > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(C_WARM_BLACK, dim))


func _draw_lantern() -> void:
	if _lamp == null:
		return
	var L := _lamp_level()
	var sz := _lamp.get_size()
	var pos := LAMP_HOOK - Vector2(sz.x / 2.0, 10.0)
	# its chain, up into the dark
	draw_line(Vector2(LAMP_HOOK.x, -60), LAMP_HOOK + Vector2(0, 2), Color(0.42, 0.3, 0.2), 3.0)
	for i in 9:
		draw_circle(Vector2(LAMP_HOOK.x, LAMP_HOOK.y - 12 - i * 18), 3.0, Color(0.55, 0.4, 0.24))
	var lit := Color(1.0, 1.0, 1.0).lerp(Color(1.0, 0.7, 0.5), 1.0 - clampf(L, 0.0, 1.0))
	if not _night():
		lit = Color(0.92, 0.86, 0.8)
	draw_texture_rect(_lamp, Rect2(pos, sz), false, lit)


func _draw_table(cx: float) -> void:
	## A little round side table under the lamp, for the cups or the kettle.
	var top := SHELF_Y
	var foot := SHELF_Y + 78.0
	draw_rect(Rect2(cx - 7, top + 6, 14, foot - top - 10), C_WOOD.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 34, foot), Vector2(cx + 34, foot), Vector2(cx + 12, foot - 10), Vector2(cx - 12, foot - 10)]), C_WOOD.darkened(0.3))
	draw_set_transform_matrix(_cam() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, Vector2(cx, top + 8)))
	draw_circle(Vector2.ZERO, 92.0, C_WOOD.darkened(0.35))
	draw_set_transform_matrix(_cam() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, Vector2(cx, top + 2)))
	draw_circle(Vector2.ZERO, 92.0, C_WOOD)
	draw_circle(Vector2(0, -6), 80.0, C_WOOD_HI.darkened(0.12))
	draw_set_transform_matrix(_cam())


func _draw_touch() -> void:
	match who_id:
		"aria":
			_touch_cups()
		"matilda":
			_touch_boots()
		"wilhelm":
			_touch_kettle()
		"martin":
			_touch_bell()


func _appear() -> float:
	## The touch props fade into the lamplight just before they move.
	if not _night():
		return 1.0
	return _ease(TOUCH_FROM - 1.0, TOUCH_FROM - 0.2)


func _bloom(at: Vector2, start: float) -> void:
	## When the touch lands: one small gold heart blooms above it and hangs there.
	var a := 0.0
	var s := 0.0
	if not _night():
		a = 0.85
		s = 1.0
	else:
		var d := t - start
		if d <= 0.0:
			return
		a = minf(d / 0.35, 1.0)
		s = 1.0 if reduced else minf(d / 0.5, 1.0) * (1.0 + 0.25 * sin(minf(d / 0.5, 1.0) * PI))
	var pulse := 0.0 if reduced or not _night() else 0.06 * sin(t * 4.0)
	_soft_heart(self, at, 9.0 * s * (1.0 + pulse), C_GOLD, a)


func _touch_cups() -> void:
	## Aria: two cups that don't match, slid together along the shelf until their rims touch, handles out.
	_draw_table(960)
	if _mug == null or _mug_l == null:
		return
	var a := _appear()
	var k := _touch_k()
	var e := 1.0 - pow(1.0 - k, 3.0)
	var gap := 120.0 * (1.0 - e)
	var sz := _mug.get_size()
	var cx := 960.0
	var x0 := cx - (sz.x + 65.0 + gap) / 2.0
	var x1 := x0 + 65.0 + gap
	var y := SHELF_Y - sz.y + 5.0
	draw_texture_rect(_mug_l, Rect2(Vector2(x0, y), sz), false, Color(1, 1, 1, a))   # the lilac one, handle left
	draw_texture_rect(_mug, Rect2(Vector2(x1, y), sz), false, Color(1, 1, 1, a))     # the navy one, handle right
	# two thin curls of warmth off the tops
	if a > 0.0:
		for i in 2:
			var bx := (x0 + 42.0) if i == 0 else (x1 + 32.0)
			for j in 2:
				var w := 0.0 if reduced else sin(t * 2.2 + j * 1.7 + i) * 4.0
				var sx := bx - 6.0 + j * 12.0
				draw_line(Vector2(sx, y - 4), Vector2(sx + w, y - 26), Color(1, 0.95, 0.88, 0.32 * a), 2.0, true)
	_bloom(Vector2(x1 + 4.0, y - 40.0), TOUCH_TO - 0.1 if not reduced else TOUCH_FROM + 1.8)


func _boot(heel: Vector2, rot: float, leather: Color, cuff: Color, a: float) -> void:
	var h := 72.0
	draw_set_transform_matrix(_cam() * Transform2D(rot, heel))
	var body := PackedVector2Array([Vector2(-2, 0), Vector2(34, 0), Vector2(40, -3), Vector2(43, -8), Vector2(40, -14),
		Vector2(31, -19), Vector2(22, -24), Vector2(21, -h), Vector2(-1, -h), Vector2(-3, -40), Vector2(-4, -6)])
	draw_colored_polygon(body, Color(leather, a))
	draw_line(Vector2(-4, 1), Vector2(42, 1), Color(leather.darkened(0.55), a), 5.0)
	draw_rect(Rect2(-3, -h - 2, 26, 10), Color(cuff, a))
	for i in 4:
		var ly := -28.0 - i * 9.0
		draw_line(Vector2(13, ly), Vector2(21, ly - 4), Color(C_CREAM, 0.8 * a), 1.6, true)
		draw_line(Vector2(13, ly - 4), Vector2(21, ly), Color(C_CREAM, 0.8 * a), 1.6, true)
	draw_line(Vector2(2, -h + 10), Vector2(2, -10), Color(1, 1, 1, 0.12 * a), 3.0)
	draw_set_transform_matrix(_cam())


func _touch_boots() -> void:
	## Matilda: her boots and yours, set neatly side by side by the door; then hers tips over to lean on yours.
	var a := _appear()
	var floor_y := 528.0
	# a little rag rug by the door
	draw_colored_polygon(PackedVector2Array([Vector2(828, floor_y - 4), Vector2(1012, floor_y - 4), Vector2(1024, floor_y + 12), Vector2(816, floor_y + 12)]), Color(0.55, 0.25, 0.22, 0.85 * a))
	for i in 5:
		var yy := floor_y - 1.0 + i * 3.0
		draw_line(Vector2(826 - i * 2.0, yy), Vector2(1014 + i * 2.0, yy), Color(C_GOLD, 0.25 * a), 1.0)
	var lean := 0.0
	if not _night():
		lean = 0.5
	elif reduced:
		lean = 0.5 * _touch_k()
	else:
		var d := t - (TOUCH_FROM + 1.4)
		if d > 0.0:
			var fall := minf(d / 0.9, 1.0)
			lean = 0.5 * fall * fall
			if d > 0.9:
				lean = 0.5 - 0.05 * sin((d - 0.9) * 9.0) * exp(-(d - 0.9) * 4.0)
	# yours: plain tan; hers: dark leather with a green cuff. Hers leans, pivoting on its toe.
	_boot(Vector2(942, floor_y), 0.0, Color(0.6, 0.42, 0.26), Color(0.48, 0.32, 0.2), a)
	var toe := Vector2(882 + 40, floor_y)
	var heel := toe + Vector2(-40, 0).rotated(lean)
	_boot(heel, lean, Color(0.3, 0.19, 0.15), _col(), a)
	_bloom(Vector2(948, floor_y - 104), TOUCH_FROM + 2.4 if not reduced else TOUCH_FROM + 1.8)


func _touch_kettle() -> void:
	## Wilhelm: the kettle on the shelf breathes out one slow heart of steam.
	_draw_table(990)
	if _kettle == null:
		return
	var a := _appear()
	var sz := _kettle.get_size()
	var pos := Vector2(990 - sz.x / 2.0, SHELF_Y - sz.y + 5.0)
	draw_texture_rect(_kettle, Rect2(pos, sz), false, Color(1, 1, 1, a))
	var spout := pos + Vector2(97, 48)
	var hc := spout + Vector2(28, -112)
	var hs := 42.0
	if not _night():
		return
	var steam := Color(1.0, 0.96, 0.92)
	var k := 0.0
	var rise := 0.0
	var fade := 1.0
	if reduced:
		k = 1.0
		fade = _ease(TOUCH_FROM + 0.8, TOUCH_FROM + 1.8) * (1.0 - _ease(7.4, 8.2))
	else:
		k = _ease(TOUCH_FROM + 0.4, TOUCH_FROM + 2.4)
		var d := t - (TOUCH_FROM + 2.4)
		if d > 0.0:
			rise = d * 14.0
			fade = 1.0 - smoothstep(1.2, 3.0, d)
	if fade <= 0.0:
		return
	# a wisp from the spout up to the heart's point
	var tip := hc + Vector2(0, hs * 1.06)
	var wn := 8
	for i in wn:
		var f := float(i) / float(wn - 1)
		if not reduced and f > k * 3.0:
			break
		var p := spout.lerp(tip, f) + Vector2(sin(f * 5.0 + t * 1.8) * 4.0 * (0.0 if reduced else 1.0), 0)
		draw_circle(p, 4.0 + f * 3.0, Color(steam, 0.16 * fade * (1.0 - 0.5 * f)))
	# the heart traced in puffs, up both sides from the point to the dip
	var n := 30
	var c := hc + Vector2(0, -rise)
	var sc := 1.0 + rise * 0.006
	for i in n:
		var u := float(i) / float(n)
		if u > k:
			break
		for side in [-1.0, 1.0]:
			var sd: float = side
			var ang := PI + sd * u * PI
			var v := Vector2(16.0 * pow(sin(ang), 3), -(13.0 * cos(ang) - 5.0 * cos(2 * ang) - 2.0 * cos(3 * ang) - cos(4 * ang))) * hs * sc / 16.0
			var wob := 0.0 if reduced else sin(t * 2.0 + u * 7.0) * 1.5
			draw_circle(c + v + Vector2(wob, 0), 6.5 + 2.0 * sin(u * 11.0), Color(steam, 0.2 * fade))
			draw_circle(c + v + Vector2(wob, 0), 3.5, Color(steam, 0.28 * fade))


func _touch_bell() -> void:
	## Martin: a little bell hanging in the lamplight; its loose ribbon slowly ties itself into a bow.
	var a := _appear()
	var top := Vector2(1030, 345)
	var sw := 0.0 if reduced or not _night() else sin(t * 1.3) * 0.05
	draw_line(Vector2(top.x, -60), top, Color(0.55, 0.4, 0.24, a), 2.0, true)
	draw_set_transform_matrix(_cam() * Transform2D(sw, Vector2(3.0, 3.0), 0.0, top))
	var gold := Color(0.95, 0.74, 0.34, a)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(4, 0), Vector2(7, 8), Vector2(11, 16), Vector2(-11, 16), Vector2(-7, 8)]), gold)
	draw_circle(Vector2(0, 1), 5.0, gold)
	draw_line(Vector2(-11, 16), Vector2(11, 16), Color(0.62, 0.43, 0.18, a), 2.0)
	draw_circle(Vector2(0, 18), 2.5, Color(0.62, 0.43, 0.18, a))
	draw_line(Vector2(-3, 4), Vector2(-6, 13), Color(1, 0.96, 0.8, 0.6 * a), 1.5)
	# the ribbon, tied round the top of the bell
	var k := _touch_k()
	var e := k * k * (3.0 - 2.0 * k)
	var rib := Color(_col(), a)
	var rib_d := Color(_col().darkened(0.3), a)
	var knot := Vector2(0, 2)
	draw_line(Vector2(-5, 2), Vector2(5, 2), rib, 2.4)
	# loops grow out and up as it ties
	for side in [-1.0, 1.0]:
		var sd: float = side
		var flutter := 0.0 if reduced or not _night() else sin(t * 2.3 + sd) * 0.08 * (1.0 - e)
		var ang := lerpf(PI / 2.0 + sd * 0.25, PI / 2.0 + sd * 1.95, e) + flutter
		var ls := 9.0 * e
		if ls > 0.5:
			var dir := Vector2(cos(ang), sin(ang))
			var nrm := Vector2(-dir.y, dir.x)
			var loop := PackedVector2Array([knot, knot + dir * ls * 0.5 + nrm * ls * 0.42, knot + dir * ls, knot + dir * ls * 0.5 - nrm * ls * 0.42])
			draw_colored_polygon(loop, rib)
			draw_polyline(loop + PackedVector2Array([knot]), rib_d, 0.8, true)
		# tails: long and loose before, short and neat after
		var tl := lerpf(18.0, 9.0, e)
		var ta := lerpf(PI / 2.0 + sd * 0.12, PI / 2.0 + sd * 0.55, e) + flutter * 1.5
		var tend := knot + Vector2(cos(ta), sin(ta)) * tl
		draw_line(knot, tend, rib, 2.2, true)
		draw_colored_polygon(PackedVector2Array([tend + Vector2(-1.4, 0), tend + Vector2(1.4, 0), tend + Vector2(sd * 1.6, 2.4)]), rib)
	draw_circle(knot, 1.9 * (0.5 + 0.5 * e), rib_d)
	draw_set_transform_matrix(_cam())
	_bloom(top + Vector2(0, -40), TOUCH_TO - 0.1 if not reduced else TOUCH_FROM + 1.8)


# ---------------------------------------------------------------- light (additive)

func _draw_light() -> void:
	var c: Control = _light
	var cam := _cam()
	var L := _lamp_level()
	if L > 0.0:
		var ember := _ease(DIM_FROM, DIM_TO)
		var col := Color(1.0, 0.6, 0.26).lerp(Color(1.0, 0.3, 0.1), ember)
		var rad := lerpf(1.0, 0.45, ember)
		c.draw_rect(Rect2(0, 0, 1280, 720), Color(0.09 * L, 0.04 * L, 0.0))
		c.draw_set_transform_matrix(cam)
		for i in 28:
			c.draw_circle(GLASS, (330.0 - i * 11.0) * rad, Color(col, 0.0115 * L))
		# a pool of lamplight on the shelf and floor below
		c.draw_set_transform_matrix(cam * Transform2D(0.0, Vector2(2.4, 0.7), 0.0, GLASS + Vector2(60, 250)))
		for i in 14:
			c.draw_circle(Vector2.ZERO, (95.0 - i * 6.0) * rad, Color(col, 0.013 * L))
		c.draw_set_transform_matrix(cam)
		for i in 10:
			c.draw_circle(GLASS, (64.0 - i * 5.0) * rad, Color(1.0, 0.82, 0.55, 0.035 * L))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var dawn := _dawn()
	if dawn > 0.0:
		c.draw_rect(Rect2(0, 0, 1280, 720), Color(0.13 * dawn, 0.1 * dawn, 0.05 * dawn))
		# soft morning light slanting in from the upper left
		var beams := [[-160.0, 150.0, 0.2], [90.0, 90.0, 0.14], [300.0, 200.0, 0.18], [610.0, 70.0, 0.1]]
		for bm in beams:
			var x0: float = bm[0]
			var w: float = bm[1]
			var al: float = bm[2] * dawn
			var hi := Color(1.0, 0.86, 0.6, al)
			var lo := Color(1.0, 0.8, 0.55, 0.0)
			c.draw_polygon(PackedVector2Array([Vector2(x0, -20), Vector2(x0 + w, -20), Vector2(x0 + w + 620, 760), Vector2(x0 + 620, 760)]),
				PackedColorArray([hi, hi, lo, lo]))
		for m in _motes:
			var p: Vector2 = m.p
			var ph: float = m.ph
			var r: float = m.r
			if not reduced:
				p += Vector2(sin(t * 0.6 + ph) * 10.0 + (t - MORNING) * 8.0, -(t - MORNING) * 6.0 + cos(t * 0.8 + ph) * 6.0)
			c.draw_circle(p, r, Color(1.0, 0.9, 0.7, 0.35 * dawn * (0.6 + 0.4 * sin(t * 2.0 + ph))))


# ---------------------------------------------------------------- front (hearts, vignette, words)

func _draw_front() -> void:
	var c: Control = _front
	var cam := _cam()
	if _night():
		c.draw_set_transform_matrix(cam)
		var settle := 1.0 - _ease(DIM_FROM + 0.2, DIM_TO + 0.1)
		if reduced:
			var ra := _ease(2.0, 3.2) * (1.0 - _ease(7.6, 8.9))
			for h in _still_hearts:
				var p: Vector2 = h.p
				var s: float = h.s
				var col: Color = h.col
				var rot: float = h.rot
				_soft_heart(c, p, s, col, ra * 0.9, rot)
		else:
			for h in _hearts:
				var life: float = h.life
				var mx: float = h.max
				var p: Vector2 = h.p
				var s: float = h.s
				var col: Color = h.col
				var ph: float = h.ph
				var sw: float = h.sw
				var a := minf(life / 0.5, 1.0) * (1.0 - smoothstep(mx * 0.55, mx, life)) * settle
				var swing := sin(life * 1.7 + ph)
				var grow := 0.7 + 0.3 * minf(life / 0.8, 1.0)
				_soft_heart(c, p + Vector2(swing * sw * minf(life, 1.0), 0), s * grow, col, a, swing * 0.22)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_vignette(c)
	_draw_words(c)


func _ring(c: CanvasItem, r0: Vector2, c0: Color, r1: Vector2, c1: Color) -> void:
	var n := 48
	var ctr := Vector2(640, 360)
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		c.draw_polygon(PackedVector2Array([ctr + d0 * r0, ctr + d1 * r0, ctr + d1 * r1, ctr + d0 * r1]),
			PackedColorArray([c0, c0, c1, c1]))


func _draw_vignette(c: CanvasItem) -> void:
	var dawn := _dawn()
	if _night():
		var v := _ease(0.2, 1.5) * (0.85 + 0.15 * _drift())
		var amber := Color(0.78, 0.4, 0.12, 0.3 * v)
		var rose := Color(0.42, 0.1, 0.2, 0.78 * v)
		_ring(c, Vector2(470, 250), Color(amber, 0.0), Vector2(700, 420), amber)
		_ring(c, Vector2(700, 420), amber, Vector2(1000, 660), rose)
	else:
		var haze := Color(1.0, 0.84, 0.58, 0.32 * dawn)
		var edge := Color(0.62, 0.36, 0.26, 0.5 * dawn)
		_ring(c, Vector2(500, 270), Color(haze, 0.0), Vector2(720, 430), haze)
		_ring(c, Vector2(720, 430), haze, Vector2(1000, 660), edge)


func _say(c: CanvasItem, f: Font, y: float, s: String, size: int, col: Color, a: float) -> void:
	if a <= 0.01:
		return
	c.draw_string_outline(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, 7, Color(0.12, 0.04, 0.06, 0.5 * a))
	c.draw_string(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, Color(col, a))


func _band(c: CanvasItem, y0: float, a: float) -> void:
	## A soft warm-dark fall-off behind the words at the bottom, so they read over anything.
	if a <= 0.01:
		return
	var top := Color(0.11, 0.04, 0.06, 0.0)
	var bot := Color(0.11, 0.04, 0.06, 0.62 * a)
	c.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(1280, y0), Vector2(1280, 720), Vector2(0, 720)]),
		PackedColorArray([top, top, bot, bot]))


func _draw_words(c: CanvasItem) -> void:
	var warm := Color(1.0, 0.9, 0.78)
	if _night():
		var a1 := _ease(0.3, 1.0) * (1.0 - _ease(3.0, 3.6))
		var a2 := 0.0
		if TOUCH_LINES.has(who_id):
			a2 = _ease(TOUCH_FROM + 1.2, TOUCH_FROM + 2.0) * (1.0 - _ease(DIM_FROM - 0.2, DIM_FROM + 0.4))
		_band(c, 560, maxf(a1, a2))
		_say(c, _fh(), 668, "The lamp stays on a little longer than it needs to.", 36, warm, a1)
		if a2 > 0.0:
			var line: String = TOUCH_LINES[who_id]
			_say(c, _fh(), 668, line, 36, Color(1.0, 0.88, 0.8), a2)
	else:
		var a3 := _ease(MORNING + 0.2, MORNING + 0.7)
		var a4 := _ease(MORNING + 0.4, MORNING + 0.9)
		var a5 := _ease(MORNING + 0.6, MORNING + 1.1)
		_band(c, 500, a3)
		_say(c, _ft(), 600, "Morning, on the Contrary.", 34, Color(1.0, 0.93, 0.8), a3)
		var log_line := "Ship's log: cabin lights out late. Back on early."
		if LOG_LINES.has(who_id):
			log_line = LOG_LINES[who_id]
		_say(c, _fh(), 646, log_line, 30, warm, a4)
		_say(c, _fh(), 688, "Nothing to report. Everything to report.", 30, C_GOLD.lightened(0.15), a5)
