extends RefCounted
## Contrary Garden UI skin (UI overhaul thread, 7 Dec 2026).
## Turns the look thread's Pastel Metal kit (assets/ui/, drawn in code, LIC-032) into StyleBoxes.
## Every screen gets it through main._button / main._overlay_root / panel(), so new screens match for free.

const INK := Color("#1d1024")
const SOFT := Color("#5a4466")
const BONE := Color("#efe3d3")
const GRAVE := Color("#1c0d24")
const SPECTRE := Color("#f1d6ff")
const LILAC := Color("#c9a6dc")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const VOID := Color("#7b3fe4")
const MINT := Color("#bfe3c8")
const FROST := Color("#9ec9ff")
const CHIP := Color("#2d1838")
const CHIP_EDGE := Color("#4a2d5a")

static var _cache := {}

static func tex(name: String) -> Texture2D:
	var path := "res://assets/ui/%s.png" % name
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]

static func icon(name: String) -> Texture2D:
	return tex("icons/" + name)

## A riveted bone plate (kind "") or the ember-to-blood primary plate (kind "primary").
static func plate(state: String, kind: String = "") -> StyleBox:
	var n := ("button_primary_" if kind == "primary" else "button_") + state
	if kind == "primary" and state == "disabled":
		n = "button_disabled"
	var t := tex(n)
	if t == null:
		return flat(BONE, INK, 2, 6)
	var sb := StyleBoxTexture.new()
	sb.texture = t
	var top := 16 if (kind == "primary" or state == "hover") else 12
	sb.texture_margin_left = 20
	sb.texture_margin_right = 20
	sb.texture_margin_top = top
	sb.texture_margin_bottom = 12
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = (6 if state != "pressed" else 9) + (top - 12)
	sb.content_margin_bottom = 6 if state != "pressed" else 3
	return sb

## Thorn-edged 9-slice panel: "dark" (overlays, letters) or "paper" (cards, lists).
static func panel(kind: String = "dark", pad: int = 22) -> StyleBox:
	var t := tex("panel_thorn_" + kind)
	if t == null:
		return flat(GRAVE if kind == "dark" else BONE, INK, 4, 14)
	var sb := StyleBoxTexture.new()
	sb.texture = t
	for s in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		sb.set_texture_margin(s, 40)
		sb.set_content_margin(s, pad)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb

static func flat(bg: Color, edge: Color, w: int, r: int, pad: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(w)
	sb.set_corner_radius_all(r)
	sb.set_content_margin_all(pad)
	return sb

## Apply a plate look to a button. kind: "" (bone plate), "primary" (ember), "chip" (dark square in the top bar).
static func style_button(b: Button, kind: String = "") -> void:
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if kind == "chip":
		var n := flat(CHIP, CHIP_EDGE, 2, 10, 4)
		var h := flat(Color("#3a2148"), LILAC, 2, 10, 4)
		var p := flat(GRAVE, EMBER, 2, 10, 4)
		var d := flat(Color(CHIP, 0.5), Color(CHIP_EDGE, 0.5), 2, 10, 4)
		for st in [["normal", n], ["hover", h], ["pressed", p], ["focus", StyleBoxEmpty.new()], ["disabled", d], ["hover_pressed", p]]:
			b.add_theme_stylebox_override(st[0], st[1])
		b.add_theme_color_override("font_color", LILAC)
		b.add_theme_color_override("font_hover_color", SPECTRE)
		b.add_theme_color_override("font_pressed_color", EMBER)
		b.add_theme_color_override("font_disabled_color", Color(LILAC, 0.4))
		b.add_theme_color_override("font_outline_color", Color("#12051a"))
		b.add_theme_constant_override("outline_size", 5)
		return
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, plate(st, kind))
	b.add_theme_stylebox_override("hover_pressed", plate("pressed", kind))
	var f := plate("hover", kind)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if kind == "primary":
		b.add_theme_color_override("font_color", BONE)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.add_theme_color_override("font_pressed_color", SPECTRE)
		b.add_theme_color_override("font_outline_color", INK)
		b.add_theme_constant_override("outline_size", 8)
		b.add_theme_color_override("font_shadow_color", Color(0.07, 0.01, 0.08, 0.8))
		b.add_theme_constant_override("shadow_offset_x", 1)
		b.add_theme_constant_override("shadow_offset_y", 3)
		b.add_theme_constant_override("shadow_outline_size", 8)
	else:
		b.add_theme_color_override("font_color", INK)
		b.add_theme_color_override("font_hover_color", VOID)
		b.add_theme_color_override("font_pressed_color", SPECTRE)
		b.add_theme_color_override("font_hover_pressed_color", SPECTRE)
		# engraved into the bone plate: a light lip under dark letters (lettering, type thread)
		b.add_theme_color_override("font_shadow_color", Color(1, 0.97, 0.9, 0.45))
		b.add_theme_constant_override("shadow_offset_x", 0)
		b.add_theme_constant_override("shadow_offset_y", 1)
	b.add_theme_color_override("font_disabled_color", Color(SOFT, 0.7))
	b.add_theme_color_override("icon_normal_color", Color.WHITE)
	b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.4))

## Shrink a button's font (from its base size) until its text fits inside the plate.
static func fit_label(b: Button, base: int) -> void:
	if not is_instance_valid(b) or b.text == "" or b.size.x <= 0.0:
		return
	var f := b.get_theme_font("font")
	var sb := b.get_theme_stylebox("normal")
	var room := b.size.x - (sb.get_content_margin(SIDE_LEFT) + sb.get_content_margin(SIDE_RIGHT) if sb != null else 0.0) - 4.0
	if b.icon != null:
		room -= b.get_theme_constant("icon_max_width") + b.get_theme_constant("h_separation")
	var fs := base
	while fs > 10 and f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	if b.get_theme_font_size("font_size") != fs:
		b.add_theme_font_size_override("font_size", fs)

## A panel container in the kit's style.
static func make_panel(kind: String = "dark", pad: int = 22) -> PanelContainer:
	var p := PanelContainer.new()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	p.add_theme_stylebox_override("panel", panel(kind, pad))
	return p
