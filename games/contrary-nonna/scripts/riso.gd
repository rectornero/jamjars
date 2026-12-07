extends RefCounted
## Two-ink risograph look, drawn in code: fluorescent pink and medium blue on cream paper,
## halftone dot fills and a slight misregistration between the inks.

const PAPER := Color("#f4ede0")
const PAPER_DARK := Color("#e6dccb")
const PINK := Color("#ff48b0")
const BLUE := Color("#3255a4")
const INK := Color("#1f2f6e")
const PURPLE := Color("#7a3f9e")
const YELLOW := Color("#ffe14d")
const SHIFT := Vector2(2.0, 1.5)   # misregistration of the pink plate

static var _dots := {}


## A tileable halftone texture: one dot per cell, radius as a share of the cell.
static func dots(share: float, cell := 7) -> Texture2D:
	var key := "%d_%.2f" % [cell, share]
	if _dots.has(key):
		return _dots[key]
	var img := Image.create(cell * 2, cell * 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var r := share * cell * 0.75
	for y in cell * 2:
		for x in cell * 2:
			for c in [Vector2(cell * 0.5, cell * 0.5), Vector2(cell * 1.5, cell * 1.5)]:
				var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
				if d < r + 0.5:
					var a := clampf(r + 0.5 - d, 0.0, 1.0)
					img.set_pixel(x, y, Color(1, 1, 1, maxf(img.get_pixel(x, y).a, a)))
	var t := ImageTexture.create_from_image(img)
	_dots[key] = t
	return t


## Fills a polygon with halftone dots in `col` (the canvas item needs texture_repeat enabled).
static func halftone_poly(ci: CanvasItem, pts: PackedVector2Array, col: Color, share := 0.6, cell := 7) -> void:
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append(p / float(cell * 2))
	ci.draw_colored_polygon(pts, col, uvs, dots(share, cell))


static func halftone_rect(ci: CanvasItem, r: Rect2, col: Color, share := 0.6, cell := 7) -> void:
	halftone_poly(ci, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), col, share, cell)


static func circle_pts(c: Vector2, rx: float, ry := -1.0, n := 40, a0 := 0.0, a1 := TAU) -> PackedVector2Array:
	if ry < 0.0:
		ry = rx
	var out := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return out


static func round_rect_pts(r: Rect2, rad: float, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var cs := [Vector2(r.end.x - rad, r.position.y + rad), Vector2(r.end.x - rad, r.end.y - rad), Vector2(r.position.x + rad, r.end.y - rad), Vector2(r.position.x + rad, r.position.y + rad)]
	var starts := [-PI / 2, 0.0, PI / 2, PI]
	for k in 4:
		for i in n + 1:
			var a: float = starts[k] + PI / 2 * float(i) / n
			out.append(cs[k] + Vector2(cos(a), sin(a)) * rad)
	return out


## A solid shape printed in two inks: a pink plate shifted under a blue plate.
static func two_ink(ci: CanvasItem, pts: PackedVector2Array, top: Color, under := PINK, shift := SHIFT) -> void:
	var moved := PackedVector2Array()
	for p in pts:
		moved.append(p + shift)
	ci.draw_colored_polygon(moved, Color(under, 0.85))
	ci.draw_colored_polygon(pts, Color(top, 0.92))


static func outline(ci: CanvasItem, pts: PackedVector2Array, col: Color, w := 2.0) -> void:
	var closed := pts.duplicate()
	if closed.size() > 0 and closed[0] != closed[closed.size() - 1]:
		closed.append(closed[0])
	ci.draw_polyline(closed, col, w, true)


## Text with a pink plate under it (the riso headline look).
static func headline(ci: CanvasItem, font: Font, pos: Vector2, text: String, size: int, col := BLUE, under := PINK, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	ci.draw_string(font, pos + Vector2(3, 3), text, align, width, size, Color(under, 0.9))
	ci.draw_string(font, pos, text, align, width, size, col)
