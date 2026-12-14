extends RefCounted
## Contrary Garden lettering (type thread, 14 Dec 2026; Nero 19:43 "all text still looks super bland").
## One place for every font and every text treatment, so all screens letter the same way.
##
## Roles, picked from the font a screen passes in (screens keep passing m.metal / m.rocker / m.body):
##   display : m.metal. Titles, plaques, big calls. Gradient metal face, bevel, heavy outline, cast
##             shadow; a slow glint crosses it when it is big (or opts.shine).
##   plaque  : m.rocker. Names, headers, small plaques. Gradient face, outline, small shadow.
##   number  : any digits-only string in a display or plaque font. Number font, gradient, heavy outline.
##   body    : m.body. Sentences. Flat colour, soft outline so it reads over painted art.
## The gradient is real (scripts/ui/lettering.gdshader): Lettering.bind(canvas) once per screen.
## The colour a screen passes still means what it meant (gold, blood, mint...): it tints the ramp.
##
## Transforms: the face is drawn with draw_set_transform, so pass the screen's current transform in
## xf (screens track it in _xf_now through their _xf/_xfm helpers) or it is restored to identity.

const SHADER := preload("res://scripts/ui/lettering.gdshader")
const ROWS := 128
const RAMP_W := 64

## The look (the option Nero picks). "candy" | "gilded" | "forged".
static var look := "forged"   # Nero 22:46 picked C, Forged Album (A rejected 21:43)
static var _mat: ShaderMaterial
static var _img: Image
static var _tex: ImageTexture
static var _rows := {}
static var F := {}   # role -> Font
static var _cap_k := {}   # Font rid -> cap height / font size

const LOOKS := {
	# Pastel Metal, cute rather than grim: metal display, chunky round plaques, rounded body
	"candy": {
		"display": ["MetalMania-Regular.ttf", 0], "plaque": ["TitanOne-Regular.ttf", 0],
		"number": ["TitanOne-Regular.ttf", 0], "body": ["Nunito-Variable.ttf", 650], "squeeze": 0.88,
		"ink": Color("#2a0f2e"), "shadow": Color("#12051a"), "drop": 0.10, "out": 0.16,
	},
	# Old boxed fantasy game: inscribed capitals, gold leaf
	"gilded": {
		"display": ["CinzelDecorative-Black.ttf", 0], "plaque": ["Cinzel-Variable.ttf", 800],
		"number": ["Cinzel-Variable.ttf", 900], "body": ["AlegreyaSans-Medium.ttf", 0],
		"squeeze": 0.84, "dsqueeze": 0.86, "nsqueeze": 0.92, "bscale": 1.12,
		"ink": Color("#2a1608"), "shadow": Color("#0a0402"), "drop": 0.07, "out": 0.13,
	},
	# Metal album: blackletter-ish display, condensed steel plaques, 80s chrome
	"forged": {
		"display": ["PirataOne-Regular.ttf", 0], "plaque": ["Anton-Regular.ttf", 0],
		"number": ["Anton-Regular.ttf", 0], "body": ["BarlowSemiCondensed-SemiBold.ttf", 0],
		"ink": Color("#0b0710"), "shadow": Color("#000000"), "drop": 0.08, "out": 0.14,
	},
}

## squeeze < 1 narrows a wide face so it fits where the old narrow fonts were laid out.
static func _font(spec: Array, squeeze := 1.0, grow := 1.0) -> Font:
	var f: Font = load("res://assets/fonts/" + spec[0])
	if f == null:
		return ThemeDB.fallback_font
	if int(spec[1]) > 0 or squeeze < 1.0 or grow != 1.0:
		var v := FontVariation.new()
		v.base_font = f
		if int(spec[1]) > 0:
			v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): int(spec[1])}
		if squeeze < 1.0 or grow != 1.0:
			v.variation_transform = Transform2D(Vector2(squeeze * grow, 0), Vector2(0, grow), Vector2.ZERO)
		return v
	return f

## Load the fonts of the look. Returns [display, plaque, body] for main.metal / rocker / body.
static func setup(lk := "") -> Array:
	if lk != "" and LOOKS.has(lk):
		look = lk
	var L: Dictionary = LOOKS[look]
	F.clear()
	_cap_k.clear()
	for r in ["display", "plaque", "number", "body"]:
		var sq: float = float(L.get({"plaque": "squeeze", "display": "dsqueeze", "number": "nsqueeze"}.get(r, "-"), 1.0))
		F[r] = _font(L[r], sq, float(L.get("bscale", 1.0)) if r == "body" else 1.0)
	_rows.clear()
	_img = null
	material()
	return [F.display, F.plaque, F.body]

static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		_mat.set_shader_parameter("rows", float(ROWS))
	if _img == null:
		_img = Image.create(RAMP_W, ROWS, false, Image.FORMAT_RGBA8)
		_img.fill(Color.WHITE)
		_tex = ImageTexture.create_from_image(_img)
		_mat.set_shader_parameter("ramps", _tex)
	return _mat

## Give a screen the lettering material (only if it has none of its own).
static func bind(ci: CanvasItem) -> void:
	if ci.material == null:
		ci.material = material()

static func set_motion(on: bool) -> void:
	material().set_shader_parameter("shimmer", 1.0 if on else 0.0)

# ------------------------------------------------------------------ ramps

## The metal ramp for a colour in the current look: stops over cap top (0) .. baseline (1).
static func _stops(c: Color) -> Array:
	var W := Color.WHITE
	match look:
		"gilded":
			return [[0.0, c.lerp(W, 0.8)], [0.34, c.lerp(W, 0.12)], [0.5, c.darkened(0.45)], [0.57, c.lerp(W, 0.4)], [1.0, c.darkened(0.5)]]
		"forged":
			return [[0.0, c.lerp(W, 0.95)], [0.44, c.lerp(W, 0.3)], [0.5, c.darkened(0.72)], [0.56, c.darkened(0.42)], [1.0, c.lerp(W, 0.7)]]
		_:
			var pink := Color("#ff9ed8")
			var plum := Color("#7a3a8a")
			return [[0.0, c.lerp(W, 0.9)], [0.42, c.lerp(pink, 0.12)], [0.5, c.lerp(plum, 0.45)], [0.56, c.lerp(pink, 0.5)], [1.0, c.lerp(W, 0.55).lerp(pink, 0.2)]]

static func _row(c: Color) -> int:
	var key := c.to_html(false)
	if _rows.has(key):
		return _rows[key]
	material()
	var r := _rows.size()
	if r >= ROWS:
		return 0
	_rows[key] = r
	var st := _stops(c)
	for x in RAMP_W:
		var t := float(x) / (RAMP_W - 1)
		var col: Color = st[0][1]
		for i in range(1, st.size()):
			if t <= st[i][0]:
				var a: Array = st[i - 1]
				col = (a[1] as Color).lerp(st[i][1], (t - a[0]) / maxf(0.0001, st[i][0] - a[0]))
				break
			col = st[i][1]
		_img.set_pixel(x, r, Color(col, 1.0))
	_tex.update(_img)
	return r

# ------------------------------------------------------------------ drawing

static func role_of(font: Font, s: String) -> String:
	if F.is_empty():
		return "body"
	if font == F.body:
		return "body"
	if _is_num(s):
		return "number"
	return "display" if font == F.display else "plaque"

static func _is_num(s: String) -> bool:
	var st := s.strip_edges()
	if st == "":
		return false
	for ch in st:
		if not ch in "0123456789+-/x%:., ×–":
			return false
	return true

## Cap height of the font at size fs (measured once per font from the letter H's ink).
static func cap(font: Font, fs: int) -> float:
	var id := font.get_rid().get_id()
	if not _cap_k.has(id):
		_cap_k[id] = 0.70
		var ts := TextServerManager.get_primary_interface()
		var rids := font.get_rids()
		if rids.size() > 0:
			var g := ts.font_get_glyph_index(rids[0], 100, "H".unicode_at(0), 0)
			ts.font_render_glyph(rids[0], Vector2i(100, 0), g)
			var off: Vector2 = ts.font_get_glyph_offset(rids[0], Vector2i(100, 0), g)
			var sz: Vector2 = ts.font_get_glyph_size(rids[0], Vector2i(100, 0), g)
			if sz.y > 10:
				_cap_k[id] = clampf((-off.y) / 100.0, 0.5, 0.95)
	return _cap_k[id] * fs

static func width(font: Font, s: String, fs: int) -> float:
	var f := face_font(font, s)
	return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

static func face_font(font: Font, s: String) -> Font:
	if not F.is_empty() and font != F.body and _is_num(s):
		return F.number
	return font

## Draw lettering. align: 0 left (pos = baseline start), 1 centre, 2 right (pos = baseline end).
## opts: xf (Transform2D the screen has set), fit (max width: narrower if wider), shine (bool), flat (no gradient), ink (outline colour),
## out (outline width factor), drop (shadow offset factor), role (force a role), width (max width).
static func draw(ci: CanvasItem, pos: Vector2, s: String, font: Font, fs: int, col: Color, align := 0, opts := {}) -> void:
	if s == "" or col.a <= 0.003:
		return
	if F.is_empty():
		setup()
	fs = maxi(6, fs)
	var role: String = opts.get("role", role_of(font, s))
	var f := face_font(font, s) if role != "body" else font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := pos.x - (w / 2.0 if align == 1 else (w if align == 2 else 0.0))
	var p := Vector2(x, pos.y)
	var fit: float = opts.get("fit", -1.0)
	if fit > 0.0 and w > fit:
		# too wide for its plate: narrow it around its anchor instead of clipping or overlapping
		var k := fit / w
		var xf0: Transform2D = opts.get("xf", Transform2D.IDENTITY)
		var sq := xf0 * Transform2D(0.0, Vector2(k, 1.0), 0.0, Vector2(pos.x * (1.0 - k), 0.0))
		var o2 := opts.duplicate()
		o2.erase("fit")
		o2["xf"] = sq
		ci.draw_set_transform_matrix(sq)
		draw(ci, pos, s, font, fs, col, align, o2)
		ci.draw_set_transform_matrix(xf0)
		return
	var L: Dictionary = LOOKS[look]
	var a := col.a
	var ink: Color = opts.get("ink", L.ink)
	if col.get_luminance() < 0.3 and not opts.has("ink"):
		# dark ink on a light plate or paper: engraved (a light lip below), never embossed
		ci.draw_string(f, p + Vector2(0, maxf(1.0, fs * 0.05)), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.97, 0.9, 0.4 * a))
		ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		return
	if role == "body":
		var ow := maxi(2, int(fs * 0.14))
		ci.draw_string_outline(f, p + Vector2(0, maxf(1.0, fs * 0.06)), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow + 1, Color(L.shadow, 0.45 * a))
		ci.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow, Color(ink, 0.72 * a))
		ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		return
	var big := role == "display" or role == "number"
	var ofk: float = opts.get("out", L.out * (1.0 if big else 0.85))
	var ow2 := maxi(3, int(round(fs * ofk)))
	var drop: float = maxf(1.5, fs * float(opts.get("drop", L.drop if big else L.drop * 0.6)))
	# cast shadow, then the dark rim, then a dark body below the face and a bright lip above it
	ci.draw_string_outline(f, p + Vector2(drop * 0.35, drop), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow2 + maxi(2, int(fs * 0.05)), Color(L.shadow, 0.7 * a))
	ci.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow2, Color(ink, a))
	if fs >= 18:
		var bd := maxf(1.0, fs * 0.045)
		ci.draw_string(f, p + Vector2(0, bd), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.darkened(0.62), a))
		ci.draw_string(f, p - Vector2(0, maxf(0.8, fs * 0.022)), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.lerp(Color.WHITE, 0.85), 0.8 * a))
	if ci.material == null:
		ci.material = material()   # a canvas that was never bound: bind it now
	if opts.get("flat", false) or fs < 14 or ci.material != _mat:
		ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		return
	var c := cap(f, fs)
	var shine: bool = opts.get("shine", role == "display" and fs >= 40)
	var k := _row(Color(col, 1.0)) + (128 if shine else 0)
	var marker := Color(1.0 / 255.0, k / 255.0, clampf(roundf(c), 4.0, 255.0) / 255.0, a)
	var xf: Transform2D = opts.get("xf", Transform2D.IDENTITY)
	ci.draw_set_transform_matrix(xf * Transform2D(0.0, p - Vector2(0, c)))
	ci.draw_string(f, Vector2(0, c), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, marker)
	ci.draw_set_transform_matrix(xf)

## Wrapped body text (draw_multiline_string with the lettering's soft outline). Same arguments as
## CanvasItem.draw_multiline_string, plus the canvas first.
static func para(ci: CanvasItem, pos: Vector2, s: String, font: Font, align: int, w: float, fs: int, lines: int, col: Color) -> void:
	if s == "" or col.a <= 0.003:
		return
	if F.is_empty():
		setup()
	var L: Dictionary = LOOKS[look]
	var a := col.a
	if col.get_luminance() < 0.3:
		ci.draw_multiline_string(font, pos + Vector2(0, maxf(1.0, fs * 0.05)), s, align, w, fs, lines, Color(1, 0.97, 0.9, 0.35 * a))
	else:
		var ow := maxi(2, int(fs * 0.14))
		ci.draw_multiline_string_outline(font, pos + Vector2(0, maxf(1.0, fs * 0.06)), s, align, w, fs, lines, ow + 1, Color(L.shadow, 0.4 * a))
		ci.draw_multiline_string_outline(font, pos, s, align, w, fs, lines, ow, Color(L.ink, 0.7 * a))
	ci.draw_multiline_string(font, pos, s, align, w, fs, lines, col)
