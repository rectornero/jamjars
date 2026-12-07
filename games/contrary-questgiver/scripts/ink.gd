extends RefCounted
## Hand-drawn look, in code: wobbly ink lines that overshoot their corners, watercolour washes with
## soft uneven edges, and "line boil" (the drawing redraws itself a few times a second, like animation
## drawn frame by frame). Reduce motion freezes the boil.

const PAPER := Color("#f6efe1")
const PAPER_DEEP := Color("#ece0c8")
const INK := Color("#3b2f2a")
const INK_SOFT := Color("#7a6a5e")
const ROSE := Color("#e9a6a1")
const SAGE := Color("#a8c69f")
const SKY := Color("#9cc3e0")
const BUTTER := Color("#f3d98b")
const PLUM := Color("#c3a3d6")
const TERRA := Color("#d98a6c")
const CRIMSON := Color("#9e2a3a")
const GOLD := Color("#d9a441")

static var boil := 0          # bumped by main a few times a second
static var contrast := false  # high contrast: darker ink, stronger washes


static func ink() -> Color:
	return Color("#1a1410") if contrast else INK


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(seed_value * 7919 + boil * 104729)
	return r


## A wobbly path through pts (subdivided so long lines bend a little).
static func wobble(pts: PackedVector2Array, seed_value: int, amp := 1.1) -> PackedVector2Array:
	var r := _rng(seed_value)
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var steps := maxi(1, int(a.distance_to(b) / 14.0))
		var n := (b - a).orthogonal().normalized()
		var drift := r.randf_range(-amp, amp)
		for s in steps:
			var t := float(s) / steps
			var bow := sin(t * PI) * drift * 1.6
			out.append(a.lerp(b, t) + n * (bow + r.randf_range(-amp, amp) * 0.45))
	out.append(pts[pts.size() - 1] + Vector2(r.randf_range(-amp, amp), r.randf_range(-amp, amp)) * 0.5)
	return out


static func line(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w := 2.0, seed_value := 0, amp := 1.1) -> void:
	var p := wobble(PackedVector2Array([a, b]), seed_value, amp)
	ci.draw_polyline(p, col, w, true)


## Rectangle drawn as four strokes that overshoot the corners, the way a pen does.
static func rect(ci: CanvasItem, rc: Rect2, col: Color, w := 2.0, seed_value := 0, over := 4.0) -> void:
	var r := _rng(seed_value + 11)
	var p := rc.position
	var q := rc.end
	var o := func(): return r.randf_range(0.3, 1.0) * over
	line(ci, Vector2(p.x - o.call(), p.y), Vector2(q.x + o.call(), p.y + r.randf_range(-1, 1)), col, w, seed_value + 1)
	line(ci, Vector2(q.x, p.y - o.call()), Vector2(q.x + r.randf_range(-1, 1), q.y + o.call()), col, w, seed_value + 2)
	line(ci, Vector2(q.x + o.call(), q.y), Vector2(p.x - o.call(), q.y + r.randf_range(-1, 1)), col, w, seed_value + 3)
	line(ci, Vector2(p.x, q.y + o.call()), Vector2(p.x + r.randf_range(-1, 1), p.y - o.call()), col, w, seed_value + 4)


static func ellipse_pts(c: Vector2, rx: float, ry: float, seed_value: int, jitter := 1.2, start := 0.0, sweep := TAU, n := 28) -> PackedVector2Array:
	var r := _rng(seed_value + 5)
	var out := PackedVector2Array()
	for i in n + 1:
		var t := start + sweep * float(i) / n
		var j := 1.0 + r.randf_range(-jitter, jitter) / maxf(rx, 1.0)
		out.append(c + Vector2(cos(t) * rx, sin(t) * ry) * j)
	return out


## Open-ended circle: starts and ends a little past itself.
static func circle(ci: CanvasItem, c: Vector2, rx: float, col: Color, w := 2.0, seed_value := 0, ry := -1.0) -> void:
	var r := _rng(seed_value + 9)
	var st := r.randf_range(0, TAU)
	var p := ellipse_pts(c, rx, ry if ry > 0 else rx, seed_value, 1.0, st, TAU + 0.35)
	ci.draw_polyline(p, col, w, true)


static func arc(ci: CanvasItem, c: Vector2, rx: float, ry: float, from: float, sweep: float, col: Color, w := 2.0, seed_value := 0) -> void:
	ci.draw_polyline(ellipse_pts(c, rx, ry, seed_value, 0.6, from, sweep, 14), col, w, true)


## Watercolour wash: two soft, offset, uneven layers that pool darker at the edge.
static func wash(ci: CanvasItem, pts: PackedVector2Array, col: Color, seed_value := 0, strength := 1.0) -> void:
	var r := _rng(seed_value + 21)
	var k := (1.35 if contrast else 1.0) * strength
	for layer in 2:
		var off := Vector2(r.randf_range(-2, 2), r.randf_range(-2, 2))
		var p := PackedVector2Array()
		for v in pts:
			p.append(v + off + Vector2(r.randf_range(-1.6, 1.6), r.randf_range(-1.6, 1.6)))
		var c := col
		c.a = (0.42 if layer == 0 else 0.30) * k
		if Geometry2D.triangulate_polygon(p).size() > 0:
			ci.draw_colored_polygon(p, c)
	var edge := col.darkened(0.15)
	edge.a = 0.35 * k
	var closed := pts.duplicate()
	closed.append(pts[0])
	ci.draw_polyline(closed, edge, 1.4, true)


static func wash_rect(ci: CanvasItem, rc: Rect2, col: Color, seed_value := 0, strength := 1.0) -> void:
	var p := PackedVector2Array()
	var r := _rng(seed_value + 31)
	var steps := 5
	for i in steps:
		p.append(rc.position + Vector2(rc.size.x * i / steps, r.randf_range(-1.5, 1.5)))
	for i in steps:
		p.append(Vector2(rc.end.x + r.randf_range(-1.5, 1.5), rc.position.y + rc.size.y * i / steps))
	for i in steps:
		p.append(Vector2(rc.end.x - rc.size.x * i / steps, rc.end.y + r.randf_range(-1.5, 1.5)))
	for i in steps:
		p.append(Vector2(rc.position.x + r.randf_range(-1.5, 1.5), rc.end.y - rc.size.y * i / steps))
	wash(ci, p, col, seed_value, strength)


static func wash_circle(ci: CanvasItem, c: Vector2, rx: float, col: Color, seed_value := 0, ry := -1.0, strength := 1.0) -> void:
	var p := ellipse_pts(c, rx, ry if ry > 0 else rx, seed_value + 3, 1.6, 0.0, TAU, 20)
	p.remove_at(p.size() - 1)
	wash(ci, p, col, seed_value, strength)


## Pencil hatching inside a rect (diagonal strokes).
static func hatch(ci: CanvasItem, rc: Rect2, col: Color, gap := 7.0, seed_value := 0) -> void:
	var r := _rng(seed_value + 41)
	var x := rc.position.x - rc.size.y
	while x < rc.end.x:
		var a := Vector2(x, rc.end.y)
		var b := Vector2(x + rc.size.y, rc.position.y)
		# clip to rect horizontally
		if a.x < rc.position.x:
			a = Vector2(rc.position.x, rc.end.y - (rc.position.x - a.x))
		if b.x > rc.end.x:
			b = Vector2(rc.end.x, rc.position.y + (b.x - rc.end.x))
		if a.x < b.x:
			ci.draw_line(a + Vector2(r.randf_range(-1, 1), 0), b, col, 1.0, true)
		x += gap + r.randf_range(-1.5, 1.5)


## Paper: a warm sheet with soft blotches and a few fibres. Fixed (no boil): paper doesn't move.
static func paper(ci: CanvasItem, rc: Rect2, seed_value := 3, base := PAPER) -> void:
	ci.draw_rect(rc, base)
	if contrast:
		return
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	for i in 40:
		var c := Vector2(r.randf_range(rc.position.x, rc.end.x), r.randf_range(rc.position.y, rc.end.y))
		var col := PAPER_DEEP
		col.a = r.randf_range(0.05, 0.16)
		ci.draw_circle(c, r.randf_range(20, 90), col)
	for i in 70:
		var a := Vector2(r.randf_range(rc.position.x, rc.end.x), r.randf_range(rc.position.y, rc.end.y))
		var col := INK_SOFT
		col.a = 0.08
		ci.draw_line(a, a + Vector2(r.randf_range(-8, 8), r.randf_range(-3, 3)), col, 1.0)


## Ruled notebook lines with a red margin, like Laura's ledger.
static func ruled(ci: CanvasItem, rc: Rect2, gap := 30.0, margin := 60.0) -> void:
	var blue := Color("#9cb7d4")
	blue.a = 0.45
	var y := rc.position.y + gap
	while y < rc.end.y:
		ci.draw_line(Vector2(rc.position.x, y), Vector2(rc.end.x, y), blue, 1.0)
		y += gap
	var red := Color("#d77a7a")
	red.a = 0.6
	ci.draw_line(Vector2(rc.position.x + margin, rc.position.y), Vector2(rc.position.x + margin, rc.end.y), red, 1.5)


## A pin (round head) for notes on the board.
static func pin(ci: CanvasItem, at: Vector2, col: Color, seed_value := 0) -> void:
	wash_circle(ci, at, 7, col, seed_value, -1, 1.6)
	circle(ci, at, 7, ink(), 1.6, seed_value)
	ci.draw_circle(at + Vector2(-2, -2), 1.8, Color(1, 1, 1, 0.8))


## Tape strip (for postcards and the title).
static func tape(ci: CanvasItem, c: Vector2, w: float, angle: float, seed_value := 0) -> void:
	var d := Vector2(cos(angle), sin(angle))
	var n := d.orthogonal()
	var p := PackedVector2Array([c - d * w / 2 - n * 9, c + d * w / 2 - n * 9, c + d * w / 2 + n * 9, c - d * w / 2 + n * 9])
	var col := Color("#efe2b0")
	col.a = 0.75
	ci.draw_colored_polygon(p, col)
	var e := INK_SOFT
	e.a = 0.4
	line(ci, p[0], p[1], e, 1.0, seed_value)
	line(ci, p[3], p[2], e, 1.0, seed_value + 1)
