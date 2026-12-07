extends RefCounted
## Shared juice for the six Shed minigames: a small CPU particle system. Cosmetic only: no rule,
## score or timing ever reads it. An array of dicts drawn with CanvasItem draw_* calls (no
## shaders, nodes or textures; the three shapes are built once). Both base classes
## (mg_base.gd and mini_base.gd) own one and call update(dt) and draw(canvas, size).
## Kinds: spark (line), shard (triangle), conf (flipping confetti rectangle), glint (star),
## ring (soft expanding ring), puff (dust), leaf (the single sad leaf of a CRACKED end card).
## calm = reduce motion: nothing travels and nothing flashes; only a still ring or glint fades.
## It rolls its own dice (rng), so the rules' and the tests' random numbers stay untouched.

const CAP := 200
const DUST := Color("#b9aec4")
const BLOOD := Color("#c2243b")
const SHINE := Color("#fff3d6")
## lavender, peach, mint, thorn lilac, spectre; then the accents ember, blood, void
const PAPER := [Color("#e9dcf2"), Color("#f7e3d7"), Color("#bfe3c8"), Color("#c9a6dc"), Color("#e6dcff"), Color("#ff9a3c"), Color("#c2243b"), Color("#7b3fe4")]

var parts: Array = []
var on := false                # the host screen turns it on; headless rule tests leave it off
var calm := false
var edge := 0.0                # red flash at the screen edge after a miss, 1 -> 0
var rng := RandomNumberGenerator.new()
var _tri := PackedVector2Array([Vector2(0, -1.2), Vector2(0.9, 0.7), Vector2(-0.7, 0.9)])
var _star := PackedVector2Array([Vector2(0, -1), Vector2(0.17, -0.17), Vector2(1, 0), Vector2(0.17, 0.17), Vector2(0, 1), Vector2(-0.17, 0.17), Vector2(-1, 0), Vector2(-0.17, -0.17)])
var _leaf := PackedVector2Array([Vector2(0, -1), Vector2(0.42, -0.5), Vector2(0.5, 0.05), Vector2(0.28, 0.62), Vector2(0, 1), Vector2(-0.28, 0.62), Vector2(-0.5, 0.05), Vector2(-0.42, -0.5)])

func clear() -> void:
	parts.clear()
	edge = 0.0

func _add(k: String, pos: Vector2, vel: Vector2, life: float, col: Color, size: float, grav := 0.0, drag := 0.0, wait := 0.0) -> Dictionary:
	var p := {"k": k, "pos": pos, "vel": vel, "age": 0.0, "life": life, "col": col, "size": size, "grav": grav, "drag": drag, "wait": wait, "rot": rng.randf() * TAU, "spin": rng.randf_range(-7.0, 7.0), "ph": rng.randf() * TAU}
	if on and parts.size() < CAP:
		parts.append(p)
	return p

# ------------------------------------------------------------------ emitters

func sparks(at: Vector2, col: Color, n := 8, speed := 280.0) -> void:
	if calm:
		return
	for i in n:
		var v := Vector2.from_angle(rng.randf() * TAU) * speed * rng.randf_range(0.35, 1.0)
		_add("spark", at + v * 0.02, v, rng.randf_range(0.22, 0.5), col.lightened(rng.randf() * 0.35), rng.randf_range(1.6, 3.2), 520.0, 3.0)

func shards(at: Vector2, col: Color, n := 6) -> void:
	if calm:
		return
	for i in n:
		var v := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(90.0, 330.0) + Vector2(0, -150)
		var p := _add("shard", at, v, rng.randf_range(0.5, 0.95), Color(col, col.a * rng.randf_range(0.6, 1.0)), rng.randf_range(4.0, 9.0), 900.0, 0.6)
		p.spin = rng.randf_range(-13.0, 13.0)

func ring(at: Vector2, col: Color, r := 54.0) -> void:
	_add("ring", at, Vector2.ZERO, 0.42, col, r)

## Glints fanned evenly round a point (squash flattens the fan into an ellipse).
func glints(at: Vector2, col: Color, n := 4, spread := 46.0, squash := 1.0) -> void:
	for i in n:
		var a := (float(i) + rng.randf() * 0.6) / n * TAU
		var d := Vector2(cos(a), sin(a) * squash) * spread * rng.randf_range(0.8, 1.0)
		var p := _add("glint", at + d, Vector2.ZERO if calm else d.normalized() * 30.0 + Vector2(0, -24), rng.randf_range(0.5, 0.85), col, rng.randf_range(6.0, 12.0), 0.0, 2.0, 0.0 if calm else i * 0.05)
		p.rot = rng.randf_range(-0.3, 0.3)
		p.spin = rng.randf_range(-1.6, 1.6)

func puff(at: Vector2, n := 7, col := DUST) -> void:
	if calm:
		return
	for i in n:
		var v := Vector2(rng.randf_range(-75.0, 75.0), rng.randf_range(-95.0, -15.0))
		_add("puff", at + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-6.0, 6.0)), v, rng.randf_range(0.45, 0.85), Color(col, 0.5), rng.randf_range(7.0, 15.0), -40.0, 2.5)

## n pieces of confetti from above the screen, let go over a few moments.
func confetti(n: int, over := 1.2, width := 1280.0) -> void:
	if calm:
		return
	for i in n:
		var col: Color = PAPER[rng.randi() % (PAPER.size() if i % 4 == 0 else 5)]   # pastel, an accent now and then
		_add("conf", Vector2(rng.randf() * width, rng.randf_range(-70.0, -12.0)), Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(60.0, 200.0)), rng.randf_range(2.6, 3.8), col, rng.randf_range(8.0, 14.0), 420.0, 1.6, rng.randf() * over)

## A party popper: confetti shot from a point along an angle.
func popper(at: Vector2, ang: float, n := 22) -> void:
	if calm:
		return
	for i in n:
		var v := Vector2.from_angle(ang + rng.randf_range(-0.36, 0.36)) * rng.randf_range(520.0, 1250.0)
		_add("conf", at, v, rng.randf_range(1.7, 2.7), PAPER[rng.randi() % PAPER.size()], rng.randf_range(8.0, 14.0), 640.0, 1.9, rng.randf() * 0.12)

func leaf(at: Vector2) -> void:
	if calm:
		return
	_add("leaf", at, Vector2(0, 84), 5.2, Color("#9fb79a"), 12.0)

# ------------------------------------------------------------------ moments

## A good hit: sparks and a soft ring in the plant's type colour; a perfect adds glints.
func hit(at: Vector2, col: Color, perfect := false) -> void:
	ring(at, col, 76.0 if perfect else 50.0)
	sparks(at, col, 12 if perfect else 7, 380.0 if perfect else 270.0)
	if perfect:
		glints(at, SHINE, 3, 40.0)

## A miss: a grey puff. A lost life (hurt) adds a short red flash at the screen edge.
func miss(at: Vector2, hurt := true) -> void:
	puff(at, 8 if hurt else 4)
	if hurt and not calm and on:
		edge = 1.0

## The end card: confetti by grade. PERFECT gets a proper shower, CRACKED a single sad leaf.
func end_card(grade: int) -> void:
	match grade:
		2:
			confetti(80, 1.6)
			popper(Vector2(30, 730), -1.08)
			popper(Vector2(1250, 730), -PI + 1.08)
			glints(Vector2(640, 360), SHINE, 8, 440.0, 0.55)
		1:
			confetti(32, 1.0)
			glints(Vector2(640, 360), SHINE, 4, 440.0, 0.55)
		0:
			confetti(12, 0.7)
		_:
			leaf(Vector2(1070, 104))

# ------------------------------------------------------------------ tick and draw

func update(dt: float) -> void:
	edge = maxf(0.0, edge - dt * 3.2)
	var i := parts.size() - 1
	while i >= 0:
		var p: Dictionary = parts[i]
		if p.wait > 0.0:
			p.wait -= dt
		else:
			p.age += dt
			if p.age >= p.life:
				parts[i] = parts[-1]
				parts.pop_back()
			else:
				var v: Vector2 = p.vel
				v.y += p.grav * dt
				v -= v * minf(1.0, p.drag * dt)
				p.vel = v
				p.pos += v * dt
				p.rot += p.spin * dt
		i -= 1

## Grows past full size and settles, then shrinks away (for glints).
func _twinkle(u: float) -> float:
	if u < 0.2:
		var x := u / 0.2 - 1.0
		return 1.0 + 2.7 * x * x * x + 1.7 * x * x
	var y := (u - 0.2) / 0.8
	return 1.0 - y * y

## Draws every particle, then the edge flash. Leaves the canvas transform reset.
func draw(cv: CanvasItem, size: Vector2) -> void:
	for p in parts:
		if p.wait > 0.0:
			continue
		var u: float = p.age / p.life
		var col: Color = p.col
		var at: Vector2 = p.pos
		var s: float = p.size
		match p.k:
			"spark":
				var v: Vector2 = p.vel
				col.a *= 1.0 - u * u
				cv.draw_line(at - v * 0.04 - v.normalized() * s * 1.5, at, col, maxf(1.0, s * (1.0 - u * 0.6)), true)
			"shard":
				col.a *= 1.0 - u * u
				s *= 1.0 - u * 0.35
				cv.draw_set_transform(at, p.rot, Vector2(s, s))
				cv.draw_colored_polygon(_tri, col)
				cv.draw_set_transform(Vector2.ZERO)
			"conf":
				var flip := cos(p.age * 9.0 + p.ph)
				if flip < 0.0:
					col = col.darkened(0.24)      # the back of the paper
				col.a *= 1.0 - u * u * u
				cv.draw_set_transform(at + Vector2(sin(p.age * 2.4 + p.ph) * 12.0, 0), p.rot, Vector2(absf(flip) * 0.9 + 0.1, 1.0))
				cv.draw_rect(Rect2(-s * 0.5, -s * 0.3, s, s * 0.6), col)
				cv.draw_set_transform(Vector2.ZERO)
			"glint":
				col.a *= 1.0 - u * u
				if not calm:
					s *= _twinkle(u)
				cv.draw_set_transform(at, p.rot, Vector2(s, s))
				cv.draw_colored_polygon(_star, col)
				cv.draw_set_transform(Vector2.ZERO)
			"ring":
				var r: float = s if calm else lerpf(s * 0.3, s, 1.0 - pow(1.0 - u, 3.0))
				var a: float = col.a * (1.0 - u) * (1.0 - u)
				cv.draw_arc(at, r, 0.0, TAU, 40, Color(col, a * 0.3), 4.0 + 7.0 * (1.0 - u), true)
				cv.draw_arc(at, r, 0.0, TAU, 40, Color(col, a * 0.9), 1.0 + 2.5 * (1.0 - u), true)
			"puff":
				col.a *= 1.0 - u
				cv.draw_circle(at, s * (0.5 + 0.9 * (1.0 - (1.0 - u) * (1.0 - u))), col)
			"leaf":
				col.a *= 1.0 - pow(u, 6.0)
				cv.draw_set_transform(at + Vector2(sin(p.age * 1.7) * 38.0, 0), 0.5 + cos(p.age * 1.7) * 0.7, Vector2(s, s))
				cv.draw_colored_polygon(_leaf, col)
				cv.draw_line(Vector2(0, -0.8), Vector2(0, 1.5), Color(col.darkened(0.35), col.a), 0.14)
				cv.draw_set_transform(Vector2.ZERO)
	cv.draw_set_transform(Vector2.ZERO)
	if edge > 0.0:
		var k := edge * edge
		for i in 7:
			var c := Color(BLOOD, k * 0.42 * pow(1.0 - i / 7.0, 2.0))
			var d := i * 8.0
			cv.draw_rect(Rect2(d, d, size.x - 2.0 * d, 8.0), c)
			cv.draw_rect(Rect2(d, size.y - d - 8.0, size.x - 2.0 * d, 8.0), c)
			cv.draw_rect(Rect2(d, d + 8.0, 8.0, size.y - 2.0 * d - 16.0), c)
			cv.draw_rect(Rect2(size.x - d - 8.0, d + 8.0, 8.0, size.y - 2.0 * d - 16.0), c)
