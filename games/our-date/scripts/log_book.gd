extends Control
## The Ship's Log: an open leather log book drawn in code, used as the frame behind the evening screens.
## Two parchment pages, a stitched spine, a rose ribbon, faint rules, and a page number in each corner.

var spine_x := 646.0
var page_no := 1
var ribbon_x := -1.0   # -1: just inside the right edge of the book
var font_hand: Font

const LEATHER := Color("#4a2a3a")
const LEATHER_DARK := Color("#2e1824")
const PAGE := Color("#f3e6cc")
const PAGE_EDGE := Color("#e2cfa9")
const RULE := Color("#c9b48d")
const RIBBON := Color("#e46b8a")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2(22, 62), Vector2(size.x - 44, size.y - 112))
	# cover
	draw_rect(r.grow(10), LEATHER_DARK)
	draw_rect(r.grow(4), LEATHER)
	# pages, with a slight stack edge
	var left := Rect2(r.position, Vector2(spine_x - r.position.x, r.size.y))
	var right := Rect2(Vector2(spine_x, r.position.y), Vector2(r.end.x - spine_x, r.size.y))
	for i in 3:
		draw_rect(Rect2(left.position + Vector2(-3 + i, 3 - i), left.size), PAGE_EDGE)
		draw_rect(Rect2(right.position + Vector2(3 - i, 3 - i), right.size), PAGE_EDGE)
	draw_rect(left, PAGE)
	draw_rect(right, PAGE)
	# rules
	var y := r.position.y + 40.0
	while y < r.end.y - 10:
		draw_line(Vector2(left.position.x + 14, y), Vector2(spine_x - 14, y), Color(RULE, 0.45), 1.0)
		draw_line(Vector2(spine_x + 14, y), Vector2(right.end.x - 14, y), Color(RULE, 0.45), 1.0)
		y += 28.0
	# spine shading and stitches
	for i in 18:
		var a := 0.22 * (1.0 - i / 18.0)
		draw_line(Vector2(spine_x - i, r.position.y), Vector2(spine_x - i, r.end.y), Color(0, 0, 0, a * 0.5), 1.0)
		draw_line(Vector2(spine_x + i, r.position.y), Vector2(spine_x + i, r.end.y), Color(0, 0, 0, a * 0.5), 1.0)
	var sy := r.position.y + 12.0
	while sy < r.end.y:
		draw_line(Vector2(spine_x, sy), Vector2(spine_x, sy + 8), Color(LEATHER, 0.6), 2.0)
		sy += 22.0
	# ribbon
	var rx := ribbon_x if ribbon_x >= 0.0 else r.end.x - 16.0
	draw_colored_polygon(PackedVector2Array([Vector2(rx, r.position.y - 6), Vector2(rx + 11, r.position.y - 6), Vector2(rx + 11, r.end.y + 34), Vector2(rx + 5.5, r.end.y + 26), Vector2(rx, r.end.y + 34)]), RIBBON)
	# page numbers
	var f: Font = font_hand if font_hand else ThemeDB.fallback_font
	draw_string(f, Vector2(left.position.x + 14, r.end.y - 6), str(page_no * 2 - 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(RULE.darkened(0.3), 0.9))
	draw_string(f, Vector2(right.end.x - 34, r.end.y - 6), str(page_no * 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(RULE.darkened(0.3), 0.9))
