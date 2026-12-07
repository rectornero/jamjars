extends RefCounted
## Hand-drawn look in code: wobbly double-stroked lines, uneven fills, scribble hatching, and a "boil"
## (the lines are re-drawn a little differently a few times a second, like animation drawn on paper).
## The palette slides from pastel to dark as Ned learns the truth (dk = 0..1).

static var boil := 0          # bumps ~6 times a second unless reduce motion is on
static var dk := 0.0          # current darkness, eased toward the target
static var contrast := false  # high contrast: darker ink

const PASTEL := {
	"sky_top": Color("#f6d9e4"), "sky_low": Color("#fdf0dc"), "hill": Color("#cfe8d2"), "hill2": Color("#b9dcc4"),
	"ground": Color("#eadcc4"), "path": Color("#f7eee0"), "grass": Color("#c3e3b5"),
	"ink": Color("#4a3b52"), "paper": Color("#fffaf0"), "shade": Color("#d8c3d9"),
	"house1": Color("#f9cfd6"), "house2": Color("#cde4f4"), "house3": Color("#fbe7b5"), "house4": Color("#d9ccf1"), "house5": Color("#cdeedd"),
	"roof": Color("#e79a9a"), "roof2": Color("#9fb6d8"), "window": Color("#fff6cf"), "door": Color("#a7d3c1"),
	"leaf": Color("#a9d79c"), "trunk": Color("#c9a27f"), "flower": Color("#ff9fb6"), "flower2": Color("#ffe08a"),
	"cloud": Color("#ffffff"), "water": Color("#bfe3ef"), "red": Color("#e0506a"),
}
const DARK := {
	"sky_top": Color("#1d1626"), "sky_low": Color("#3b2a3a"), "hill": Color("#2b2f30"), "hill2": Color("#232628"),
	"ground": Color("#3a3132"), "path": Color("#4a4040"), "grass": Color("#2f3a2d"),
	"ink": Color("#0d0a10"), "paper": Color("#d9cfc0"), "shade": Color("#2a2030"),
	"house1": Color("#5a4048"), "house2": Color("#3e4a55"), "house3": Color("#5a5040"), "house4": Color("#463e58"), "house5": Color("#3c4a44"),
	"roof": Color("#3a2226"), "roof2": Color("#262c38"), "window": Color("#1a1418"), "door": Color("#2c3833"),
	"leaf": Color("#3c4a36"), "trunk": Color("#3a2e26"), "flower": Color("#6a2a38"), "flower2": Color("#6a5a30"),
	"cloud": Color("#5a5260"), "water": Color("#2a3a40"), "red": Color("#c2243b"),
}


static func c(name: String) -> Color:
	var col: Color = PASTEL[name].lerp(DARK[name], dk)
	if contrast and name == "ink":
		return Color.BLACK
	return col


static func _h(a: int, b: int) -> float:
	# small deterministic noise in -1..1
	var x := int(a * 374761393 + b * 668265263 + boil * 2147483) & 0x7fffffff
	x = (x ^ (x >> 13)) * 1274126177 & 0x7fffffff
	return float(x % 2001) / 1000.0 - 1.0


static func wob() -> float:
	return 1.3 + dk * 1.6


## A hand-drawn line: subdivided, nudged sideways, drawn twice slightly apart.
static func line(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w := 2.0, seed_i := 0) -> void:
	var n := maxi(2, int(a.distance_to(b) / 26.0) + 1)
	var nrm := (b - a).orthogonal().normalized()
	for pass_i in 2:
		var pts := PackedVector2Array()
		for i in n + 1:
			var t := float(i) / n
			var off := _h(seed_i + i * 7, pass_i * 31) * wob()
			if i == 0 or i == n:
				off *= 0.5
			pts.append(a.lerp(b, t) + nrm * off + Vector2(pass_i * 0.6, pass_i * -0.4))
		ci.draw_polyline(pts, Color(col, col.a * (1.0 if pass_i == 0 else 0.55)), w * (1.0 if pass_i == 0 else 0.7), true)


## A closed shape: uneven fill, then a sketchy outline.
static func shape(ci: CanvasItem, pts: PackedVector2Array, fill: Color, ink: Color, w := 2.0, seed_i := 0) -> void:
	var jp := PackedVector2Array()
	for i in pts.size():
		jp.append(pts[i] + Vector2(_h(seed_i + i, 3), _h(seed_i + i, 5)) * wob() * 0.8)
	if fill.a > 0.0:
		_fill(ci, jp, pts, fill)
	if ink.a > 0.0:
		for i in pts.size():
			line(ci, pts[i], pts[(i + 1) % pts.size()], ink, w, seed_i + i * 13)


static func _fill(ci: CanvasItem, jp: PackedVector2Array, pts: PackedVector2Array, fill: Color) -> void:
	if Geometry2D.triangulate_polygon(jp).size() > 0:
		ci.draw_colored_polygon(jp, fill)
	elif Geometry2D.triangulate_polygon(pts).size() > 0:
		ci.draw_colored_polygon(pts, fill)


static func rect(ci: CanvasItem, r: Rect2, fill: Color, ink: Color, w := 2.0, seed_i := 0) -> void:
	shape(ci, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), fill, ink, w, seed_i)


static func circle(ci: CanvasItem, ctr: Vector2, rad: float, fill: Color, ink: Color, w := 2.0, seed_i := 0, steps := 14) -> void:
	var pts := PackedVector2Array()
	for i in steps:
		var a := TAU * i / steps
		pts.append(ctr + Vector2(cos(a), sin(a)) * (rad + _h(seed_i + i, 9) * wob() * 0.6))
	if fill.a > 0.0:
		_fill(ci, pts, pts, fill)
	if ink.a > 0.0:
		var outline := pts.duplicate()
		outline.append(pts[0] + Vector2(1.5, -1))
		ci.draw_polyline(outline, ink, w, true)


static func ellipse(ci: CanvasItem, ctr: Vector2, rx: float, ry: float, fill: Color, ink: Color, w := 2.0, seed_i := 0) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16
		pts.append(ctr + Vector2(cos(a) * rx, sin(a) * ry) + Vector2(_h(seed_i + i, 4), _h(seed_i + i, 6)) * wob() * 0.5)
	if fill.a > 0.0:
		_fill(ci, pts, pts, fill)
	if ink.a > 0.0:
		var o := pts.duplicate()
		o.append(pts[0])
		ci.draw_polyline(o, ink, w, true)


## Scribbled shading inside a rectangle (more of it as the Row darkens).
static func hatch(ci: CanvasItem, r: Rect2, col: Color, density: float, seed_i := 0) -> void:
	if density <= 0.02:
		return
	var step := lerpf(26.0, 7.0, clampf(density, 0.0, 1.0))
	var x := r.position.x - r.size.y
	var i := 0
	while x < r.end.x:
		var a := Vector2(x, r.end.y)
		var b := Vector2(x + r.size.y, r.position.y)
		# clip to rect (cheap: clamp endpoints)
		if a.x < r.position.x:
			a = Vector2(r.position.x, r.end.y - (r.position.x - a.x))
		if b.x > r.end.x:
			b = Vector2(r.end.x, r.position.y + (b.x - r.end.x))
		if a.x < b.x:
			ci.draw_line(a + Vector2(_h(seed_i + i, 1), 0), b + Vector2(_h(seed_i + i, 2), 0), Color(col, 0.35 + density * 0.3), 1.2, true)
		x += step
		i += 1


## Little hand-lettered label (used in the world, e.g. house numbers).
static func text(ci: CanvasItem, font: Font, pos: Vector2, s: String, size: int, col: Color) -> void:
	ci.draw_string(font, pos + Vector2(_h(s.length(), 8), _h(s.length(), 9)) * 0.6, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
