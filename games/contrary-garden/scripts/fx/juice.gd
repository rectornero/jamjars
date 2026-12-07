extends RefCounted
## v0.9.3 field juice: extra particle kinds for main.gd's fx list, and the presets that spawn them.
## Looks only: nothing here reads a number to change it, and nothing writes to the garden.
## Particles are the same dictionaries main.gd already moves (pos, vel, grav, drag, life, max, delay);
## the kinds main.gd does not know are drawn by draw_particle().

const D := preload("res://scripts/data.gd")

const WATER := Color("#9fd8ff")
const SPECTRE := Color("#e6dcff")
const EMBER := Color("#ff9a3c")
const LILAC := Color("#c9a6dc")
const FROST := Color("#dff3ff")

static var _ring: PackedVector2Array = PackedVector2Array()

static func _p(kind: String, pos: Vector2, vel: Vector2, life: float, size: float, col: Color) -> Dictionary:
	return {"kind": kind, "pos": pos, "vel": vel, "life": life, "max": life, "size": size, "col": col}

# ----------------------------------------------------------------- presets

## Petals or leaves: thrown up and out, then they flutter down.
static func petals(fx: Array, at: Vector2, col: Color, n: int, power: float = 1.0) -> void:
	for i in n:
		var a := randf_range(-PI, 0.0)
		var p := _p("petal", at + Vector2(randf_range(-8, 8), randf_range(-10, 4)), Vector2.from_angle(a) * randf_range(60, 220) * power, randf_range(1.1, 2.0), randf_range(4.0, 7.5), col.lerp(Color.WHITE, randf() * 0.35))
		p.grav = Vector2(0, 260)
		p.drag = 0.97
		p.rot = randf() * TAU
		p.spin = randf_range(-7.0, 7.0)
		p.sway = randf() * TAU
		fx.append(p)

## A fountain of water drops.
static func drops(fx: Array, at: Vector2, n: int) -> void:
	for i in n:
		var p := _p("drop", at + Vector2(randf_range(-6, 6), -4), Vector2(randf_range(-150, 150), randf_range(-330, -140)), randf_range(0.45, 0.85), randf_range(2.5, 4.0), WATER)
		p.grav = Vector2(0, 900)
		fx.append(p)

## Four-point star glints that wink in and out around a point.
static func glints(fx: Array, at: Vector2, n: int, col: Color, radius: float, spread: float = 0.5) -> void:
	for i in n:
		var p := _p("glint", at + Vector2.from_angle(randf() * TAU) * randf_range(radius * 0.3, radius), Vector2.ZERO, randf_range(0.35, 0.6), randf_range(5.0, 10.0), col)
		p.delay = randf() * spread + 0.001
		fx.append(p)

## Low dust that rolls out along the ground from a point.
static func dust(fx: Array, at: Vector2, n: int, col: Color = Color(0.48, 0.36, 0.33, 0.55)) -> void:
	for i in n:
		var dir := -1.0 if i % 2 == 0 else 1.0
		var p := _p("dust", at + Vector2(dir * randf_range(4, 16), randf_range(18, 28)), Vector2(dir * randf_range(40, 130), randf_range(-26, -6)), randf_range(0.45, 0.8), randf_range(4.0, 8.0), col)
		p.drag = 0.94
		fx.append(p)

## One expanding shock ring.
static func shock(fx: Array, at: Vector2, size: float, col: Color, life: float = 0.45) -> void:
	fx.append(_p("shock", at, Vector2.ZERO, life, size, col))

## A small pale wisp that leaves a grave.
static func soul(fx: Array, at: Vector2, delay: float = 0.0) -> void:
	var p := _p("soul", at, Vector2(0, -42), 1.9, 7.0, SPECTRE)
	p.delay = delay + 0.001
	fx.append(p)

## Drops that fly in an arc from one point to another (a grave's water going to the Cistern).
static func stream(fx: Array, from: Vector2, to: Vector2, n: int, col: Color = WATER, delay: float = 0.0) -> void:
	for i in n:
		var p := _p("homing", from, Vector2.ZERO, randf_range(0.6, 0.85), randf_range(2.5, 3.5), col)
		p.from = from + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		p.to = to + Vector2(randf_range(-6, 6), randf_range(-4, 4))
		p.arc = randf_range(30, 90)
		p.delay = delay + i * 0.07 + 0.001
		fx.append(p)

## Notes drifting up from a flower that plays its anthem.
static func notes(fx: Array, at: Vector2, n: int, col: Color) -> void:
	for i in n:
		var p := _p("note", at + Vector2(randf_range(-16, 16), randf_range(-24, -6)), Vector2(randf_range(-14, 14), randf_range(-58, -34)), randf_range(1.0, 1.6), randf_range(5.0, 7.0), col)
		p.sway = randf() * TAU
		p.delay = i * 0.12 + 0.001
		fx.append(p)

# ----------------------------------------------------------------- moments (called from main.gd)

static func _center(m, q: Vector2i) -> Vector2:
	return m.PLOT + Vector2(q) * m.CELL + Vector2(m.CELL, m.CELL) / 2

static func _petal_of(c: Dictionary, fallback: Color) -> Color:
	if c.get("type", "") == "plant" and D.SPECIES.has(c.get("species", "")):
		return D.SPECIES[c.species].petal
	return fallback

## Extra particles for a gesture, on top of main.gd's own.
static func gesture(m, k: String, at: Vector2, cell: Vector2i) -> void:
	var fx: Array = m.fx
	match k:
		"baptise":
			drops(fx, at, 16)
			glints(fx, at + Vector2(0, -14), 5, FROST, 30.0)
		"sever":
			petals(fx, at, _petal_of(m.g.at(cell), Color("#7fb069")), 12)
		"sow":
			dust(fx, at, 8)
			glints(fx, at + Vector2(0, -8), 3, Color("#bfe3c8"), 22.0, 0.8)
		"stone":
			dust(fx, at, 12, Color(0.55, 0.5, 0.6, 0.6))
			shock(fx, at, 70.0, Color("#cfc6d8"))
		"uproot":
			dust(fx, at, 10)
			petals(fx, at, Color("#7fb069"), 8)
		"coax":
			glints(fx, at, 8, LILAC, 40.0)

## The night's extras: a clash ring and torn petals for each fight, a wisp for each death with its
## water flying to the Cistern, and notes from the flowers that played.
static func night(m, fights: Array, cistern: Vector2) -> void:
	var fx: Array = m.fx
	for e in fights:
		if e.winner == -1 or e.has("border"):
			continue
		var a := _center(m, e.a)
		var b := _center(m, e.b)
		shock(fx, a.lerp(b, 0.5), 34.0, EMBER, 0.35)
		var loser: Vector2i = e.b if e.winner == 0 else e.a
		petals(fx, _center(m, loser), _petal_of(m.g.at(loser), Color("#7fb069")), 6, 0.7)
	var i := 0
	for d in m.g.deaths:
		var c := _center(m, d.pos)
		soul(fx, c + Vector2(0, -10), 0.25 + i * 0.12)
		stream(fx, c, cistern, 5, WATER, 0.7 + i * 0.12)
		i += 1
	if i > 0:
		glints(fx, cistern, 4, FROST, 22.0, 0.4)
		for q in fx.slice(fx.size() - 4):
			q.delay += 1.3
	for an in m.g.anthems:
		notes(fx, _center(m, an.pos), 3, _petal_of(m.g.at(an.pos), LILAC).lerp(Color.WHITE, 0.3))

## An evolution: a shower of the plant's own petals over the cut-in and glints around it.
static func evolve(m, ev: Dictionary, at: Vector2) -> void:
	var col: Color = D.SPECIES[ev.species].petal if D.SPECIES.has(ev.get("species", "")) else LILAC
	petals(m.fx, Vector2(640, 300), col, 30, 1.7)
	petals(m.fx, at, col, 8)
	glints(m.fx, Vector2(640, 330), 12, Color.WHITE, 230.0, 0.9)

## A soft contact shadow under a plant standing on the field.
static func shadow(cv: CanvasItem, feet: Vector2, sc: float) -> void:
	if _ring.is_empty():
		for i in 14:
			_ring.append(Vector2.from_angle(float(i) / 14.0 * TAU))
	var pts := PackedVector2Array()
	var pts2 := PackedVector2Array()
	for u in _ring:
		pts.append(feet + Vector2(u.x * 24.0 * sc, u.y * 6.5 * sc - 2.0))
		pts2.append(feet + Vector2(u.x * 15.0 * sc, u.y * 4.0 * sc - 2.0))
	cv.draw_colored_polygon(pts, Color(0.07, 0.03, 0.1, 0.16))
	cv.draw_colored_polygon(pts2, Color(0.07, 0.03, 0.1, 0.2))

# ----------------------------------------------------------------- drawing

## Draws one particle of a kind main.gd does not know. k runs 1 -> 0 over its life.
static func draw_particle(cv: CanvasItem, p: Dictionary, k: float) -> void:
	var col: Color = p.col
	var pos: Vector2 = p.pos
	var age: float = p.max - p.life
	match p.kind:
		"petal":
			var rot: float = p.get("rot", 0.0) + p.get("spin", 0.0) * age
			var flip: float = absf(sin(age * 6.0 + p.get("sway", 0.0)))
			var s: float = p.size
			var ax := Vector2.from_angle(rot) * s
			var ay := Vector2.from_angle(rot + PI / 2) * s * (0.25 + 0.4 * flip)
			cv.draw_colored_polygon(PackedVector2Array([pos - ax, pos + ay, pos + ax, pos - ay]), Color(col, minf(1.0, k * 3.0)))
		"drop":
			var v: Vector2 = p.vel
			var a1: float = minf(1.0, k * 3.0)
			cv.draw_line(pos, pos - v * 0.03, Color(col, 0.55 * a1), p.size * 0.9)
			cv.draw_circle(pos, p.size * 0.6, Color(col.lerp(Color.WHITE, 0.4), a1))
		"glint":
			var gl: float = sin((1.0 - k) * PI)
			var s2: float = p.size * gl
			if s2 > 0.4:
				cv.draw_line(pos - Vector2(s2, 0), pos + Vector2(s2, 0), Color(col, gl), 1.6)
				cv.draw_line(pos - Vector2(0, s2), pos + Vector2(0, s2), Color(col, gl), 1.6)
				cv.draw_circle(pos, maxf(0.6, s2 * 0.28), Color(1, 1, 1, gl))
		"soul":
			var a3: float = minf(1.0, k * 2.5) * minf(1.0, age * 4.0)
			for i in 5:
				var q := pos + Vector2(sin(age * 5.0 + i * 0.9) * (3.0 + i * 1.5), i * 7.0)
				cv.draw_circle(q, p.size * (1.0 - i * 0.17), Color(col, a3 * (0.55 - i * 0.09)))
			cv.draw_circle(pos + Vector2(-2.2, -1), 1.3, Color(0.11, 0.06, 0.14, a3))
			cv.draw_circle(pos + Vector2(2.2, -1), 1.3, Color(0.11, 0.06, 0.14, a3))
		"homing":
			var u: float = 1.0 - k
			var e: float = u * u * (3.0 - 2.0 * u)
			var e0: float = maxf(0.0, e - 0.07)
			var from: Vector2 = p.from
			var to: Vector2 = p.to
			var mid := from.lerp(to, 0.5) + Vector2(0, -float(p.get("arc", 60.0)))
			var q2 := from.lerp(mid, e).lerp(mid.lerp(to, e), e)
			var q3 := from.lerp(mid, e0).lerp(mid.lerp(to, e0), e0)
			cv.draw_line(q3, q2, Color(col, 0.6), p.size)
			cv.draw_circle(q2, p.size * 0.8, col.lerp(Color.WHITE, 0.4))
		"dust":
			cv.draw_circle(pos, p.size * (1.0 + (1.0 - k) * 1.6), Color(col, col.a * k * 0.7))
		"shock":
			var u2: float = 1.0 - k
			var r: float = p.size * (0.2 + 0.8 * (1.0 - (1.0 - u2) * (1.0 - u2)))
			cv.draw_arc(pos, r, 0, TAU, 48, Color(col, k * 0.8), 2.0 + 6.0 * k)
			cv.draw_arc(pos, r * 0.82, 0, TAU, 40, Color(1, 1, 1, k * 0.35), 1.5)
		"note":
			var a4: float = minf(1.0, k * 2.5)
			var s4: float = p.size
			var w := pos + Vector2(sin(age * 4.0 + p.get("sway", 0.0)) * 5.0, 0)
			cv.draw_circle(w, s4 * 0.5, Color(col, a4))
			cv.draw_line(w + Vector2(s4 * 0.42, 0), w + Vector2(s4 * 0.42, -s4 * 1.7), Color(col, a4), 1.8)
			cv.draw_line(w + Vector2(s4 * 0.42, -s4 * 1.7), w + Vector2(s4 * 1.1, -s4 * 1.2), Color(col, a4), 2.4)
