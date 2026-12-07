extends Control
## Warm lamp-light overlay: lamp glow, warm vignette, drifting motes, rosy wash at high warmth.
## Purely decorative; never takes input. The centre stays clear so dialogue reads.

const LAMP := Color("#ffd9a0")
const AMBER := Color("#f2a65a")
const PLUM := Color("#3a2450")
const NIGHT := Color("#22152f")
const ROSE := Color("#e46b8a")
const BLUSH := Color("#ff8fa3")
const GOLD := Color("#e8b45a")

var _reduced := false
var _warmth := 0.4
var _tween: Tween
var _t := 0.0
var _glow_tex: Texture2D
var _vig_tex: Texture2D
var _dot_tex: Texture2D
var _motes: Array = []
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_textures()
	if _motes.is_empty():
		_seed_motes()

func setup(reduced: bool) -> void:
	_reduced = reduced
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _glow_tex == null:
		_build_textures()
	_seed_motes()
	set_process(true)
	queue_redraw()

func set_warmth(level: float) -> void:
	level = clampf(level, 0.0, 1.0)
	if _tween and _tween.is_valid():
		_tween.kill()
	if _reduced or not is_inside_tree():
		_warmth = level
		queue_redraw()
		return
	_tween = create_tween()
	_tween.tween_method(_apply_warmth, _warmth, level, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func get_warmth() -> float:
	return _warmth

func _apply_warmth(v: float) -> void:
	_warmth = v
	queue_redraw()

func _radial(stops: PackedFloat32Array, cols: PackedColorArray, size_px: int = 256) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = stops
	g.colors = cols
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = size_px
	t.height = size_px
	return t

func _build_textures() -> void:
	# White-based so draw_texture_rect's modulate sets the colour.
	_glow_tex = _radial(PackedFloat32Array([0.0, 0.25, 0.6, 1.0]),
		PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.15), Color(1, 1, 1, 0)]), 256)
	# Inverted radial: clear centre, opaque edges (corners reach past 1.0 and clamp).
	_vig_tex = _radial(PackedFloat32Array([0.0, 0.55, 0.85, 1.0]),
		PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 0.55), Color(1, 1, 1, 1)]), 256)
	_dot_tex = _radial(PackedFloat32Array([0.0, 0.3, 0.65, 1.0]),
		PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0)]), 32)

func _seed_motes() -> void:
	_motes.clear()
	_rng.seed = 2207
	for i in 26:
		_motes.append({
			"x": _rng.randf(), "y": _rng.randf(),
			"r": _rng.randf_range(2.5, 6.0),
			"v": _rng.randf_range(0.008, 0.025),
			"sway": _rng.randf_range(6.0, 18.0),
			"ph": _rng.randf() * TAU,
			"tw": _rng.randf_range(0.6, 1.6),
			"col": [LAMP, GOLD, AMBER, BLUSH][i % 4],
		})

func _process(delta: float) -> void:
	_t += delta
	if not _reduced:
		for m in _motes:
			m["y"] = float(m["y"]) - float(m["v"]) * delta
			if float(m["y"]) < -0.05:
				m["y"] = 1.05
				m["x"] = _rng.randf()
	queue_redraw()

func _draw() -> void:
	var s := size
	if (s.x < 2.0 or s.y < 2.0) and is_inside_tree():
		s = get_viewport_rect().size
	var w := _warmth
	var flick := 1.0
	if not _reduced:
		flick = 1.0 + 0.02 * sin(_t * 7.3) + 0.012 * sin(_t * 13.1 + 1.7) + 0.008 * sin(_t * 2.1)
	# Warm vignette: plum at the edges, clear centre.
	var vig_a := 0.55 + 0.1 * w
	draw_texture_rect(_vig_tex, Rect2(-s.x * 0.08, -s.y * 0.12, s.x * 1.16, s.y * 1.24), false, Color(PLUM, vig_a))
	# Rosy wash at the edges as warmth rises.
	if w > 0.35:
		var ra := clampf((w - 0.35) / 0.65, 0.0, 1.0) * 0.42
		draw_texture_rect(_vig_tex, Rect2(-s.x * 0.02, -s.y * 0.04, s.x * 1.04, s.y * 1.08), false, Color(ROSE, ra))
	# Lamp glow from near the top-left; grows with warmth.
	var lamp_pos := Vector2(s.x * 0.12, s.y * 0.08)
	var rad := s.x * (0.42 + 0.22 * w) * flick
	draw_texture_rect(_glow_tex, Rect2(lamp_pos - Vector2(rad, rad), Vector2(rad, rad) * 2.0), false, Color(AMBER, (0.24 + 0.16 * w) * flick))
	var core := rad * 0.45
	draw_texture_rect(_glow_tex, Rect2(lamp_pos - Vector2(core, core), Vector2(core, core) * 2.0), false, Color(LAMP, (0.22 + 0.12 * w) * flick))
	# A faint second warm pool, bottom-right, at higher warmth.
	if w > 0.5:
		var r2 := s.x * 0.3 * (0.6 + w)
		var p2 := Vector2(s.x * 0.95, s.y * 1.02)
		draw_texture_rect(_glow_tex, Rect2(p2 - Vector2(r2, r2), Vector2(r2, r2) * 2.0), false, Color(BLUSH, (w - 0.5) * 0.22))
	# Dust motes / fireflies.
	for m in _motes:
		var ph: float = m["ph"]
		var tw: float = 0.55 + 0.45 * sin(_t * float(m["tw"]) + ph)
		var px: float = float(m["x"]) * s.x + sin(_t * 0.4 + ph) * float(m["sway"])
		var py: float = float(m["y"]) * s.y
		var r: float = float(m["r"]) * (1.0 + 0.35 * w)
		var col: Color = m["col"]
		var a: float = (0.3 + 0.5 * w) * tw
		if _reduced:
			a = 0.3 + 0.4 * w
		draw_texture_rect(_dot_tex, Rect2(px - r * 2.5, py - r * 2.5, r * 5.0, r * 5.0), false, Color(col, a * 0.4))
		draw_texture_rect(_dot_tex, Rect2(px - r, py - r, r * 2.0, r * 2.0), false, Color(LAMP, minf(1.0, a * 1.2)))
