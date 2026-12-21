extends RefCounted
## The forged-iron UI language as static draw helpers for screens outside the battle (UI/UX pass, 21 Dec).
## Same look as battle_screen's _forge_btn / _socket / _gild: pewter rim, enamel face, gilded words.

const PEWTER := Color("#9c8a96")
const PEWTER_HI := Color("#efe4ea")
const IRON_LO := Color("#22161d")
const GOLD_FACE := Color("#f1cd72")
const GOLD_BODY := Color("#7a4f1a")
const GOLD_HI := Color("#fff1c4")

static var _ring: Texture2D

## gilded text centred on p.x, baseline p.y
static func gild(ci: CanvasItem, p: Vector2, s: String, f: Font, fs: int, ok := true) -> void:
	fs = maxi(10, fs)
	var o := p - Vector2(4000, 0)
	var face := GOLD_FACE if ok else Color("#9c8a6a")
	var body := GOLD_BODY if ok else Color("#4e4030")
	ci.draw_string_outline(f, o + Vector2(1, 2.2), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(3, fs / 6), Color(0.05, 0.02, 0.02, 0.85))
	ci.draw_string_outline(f, o, s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(2, fs / 9), Color("#2a1608"))
	ci.draw_string(f, o + Vector2(0, 1.2), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, body)
	ci.draw_string(f, o, s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, face)
	ci.draw_string(f, o + Vector2(0, -0.6), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color(GOLD_HI if ok else Color("#c0b298"), 0.35))

## a forged button: face = the enamel colour (plum for quiet buttons, red for the main action)
static func button(ci: CanvasItem, r: Rect2, txt: String, f: Font, face: Color, fs: int, hot := false) -> void:
	var cr := int(r.size.y * 0.22)
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0, 0, 0, 0.5)
	sh.set_corner_radius_all(cr)
	ci.draw_style_box(sh, Rect2(r.position + Vector2(4, 7), r.size))
	var rim := StyleBoxFlat.new()
	rim.bg_color = PEWTER
	rim.set_corner_radius_all(cr)
	rim.border_color = IRON_LO
	rim.set_border_width_all(3)
	ci.draw_style_box(rim, r)
	ci.draw_line(r.position + Vector2(cr, 4), Vector2(r.end.x - cr, r.position.y + 4), Color(PEWTER_HI, 0.8), 2.0)
	var inr := r.grow(-9.0)
	var icr := int(inr.size.y * 0.18)
	var fb := StyleBoxFlat.new()
	fb.bg_color = face.darkened(0.45)
	fb.set_corner_radius_all(icr)
	ci.draw_style_box(fb, inr)
	var ft := StyleBoxFlat.new()
	ft.bg_color = face.lightened(0.18)
	ft.corner_radius_top_left = icr
	ft.corner_radius_top_right = icr
	ci.draw_style_box(ft, Rect2(inr.position, Vector2(inr.size.x, inr.size.y * 0.5)))
	ci.draw_rect(Rect2(inr.position.x + 6, inr.get_center().y - 2, inr.size.x - 12, 4), Color(face, 0.9))
	ci.draw_rect(Rect2(inr.position.x + 10, inr.position.y + 5, inr.size.x - 20, 3), Color(1, 1, 1, 0.22 if hot else 0.11))
	for cx in [r.position.x + 16.0, r.end.x - 16.0]:
		ci.draw_circle(Vector2(cx, r.get_center().y), 5.0, IRON_LO)
		ci.draw_circle(Vector2(cx - 1, r.get_center().y - 1), 3.6, Color("#d2c3cb"))
	while fs > 12 and f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > inr.size.x - 40:
		fs -= 1
	gild(ci, Vector2(r.get_center().x, r.get_center().y + fs * 0.36), txt, f, fs, true)

## a pewter socket (the round sockets of the battle header and the Merch Stand)
static func socket(ci: CanvasItem, c: Vector2, d: float) -> void:
	var r := d / 2.0
	ci.draw_circle(c + Vector2(0, 3), r * 0.98, Color(0, 0, 0, 0.55))
	for i in 6:
		ci.draw_circle(c, r * 0.64 * (1.0 - i * 0.13), Color("#140b12").lerp(Color("#3a2b38"), i / 5.0))
	if _ring == null and ResourceLoader.exists("res://assets/battle/ui/socket_ring.png"):
		_ring = load("res://assets/battle/ui/socket_ring.png")
	if _ring != null:
		ci.draw_texture_rect(_ring, Rect2(c - Vector2(r, r), Vector2(d, d)), false)
	else:
		ci.draw_arc(c, r * 0.82, 0, TAU, 32, PEWTER, r * 0.3)

## the gilded back arrow inside a socket
static func back(ci: CanvasItem, c: Vector2, d: float) -> void:
	socket(ci, c, d)
	var s := d * 0.3
	var pts := PackedVector2Array([c + Vector2(-s, 0), c + Vector2(-s * 0.1, -s * 0.8), c + Vector2(-s * 0.1, -s * 0.35),
		c + Vector2(s, -s * 0.35), c + Vector2(s, s * 0.35), c + Vector2(-s * 0.1, s * 0.35), c + Vector2(-s * 0.1, s * 0.8)])
	var sh := PackedVector2Array()
	for q in pts:
		sh.append(q + Vector2(1.5, 2.5))
	ci.draw_colored_polygon(sh, Color(0.05, 0.02, 0.02, 0.85))
	ci.draw_colored_polygon(pts, GOLD_FACE)
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#2a1608"), 2.0)
