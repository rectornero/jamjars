extends "res://scripts/minigames/mini_base.gd"
## Thorn Toss (minigames-spec.md v3, game 4): aim with the mouse, click to fling thorns at the
## tin cans Grimgor lines up on the fence. 20 seconds, 24 cans in three waves.
## Type sets the thorn and the ammo: Pit sprays small thorns (hold), Epic lobs that bounce once,
## Grim shoots straight through a row, Doom throws a boulder-thorn that knocks a whole shelf.
## Scars make the cans easier to hit (+6 px per scar, the aiming version of +15 ms).
## Grimgor's mother's teapot hangs between the shelves: hit it and you lose a life.
## Wild: thorns ricochet once off the walls, the sky and the ground.

const LAUNCH := Vector2(250, 520)
const GROUND := 680.0
const SHELVES := [300.0, 450.0]          # plank tops
const SHELF_X := [660.0, 1220.0]
const CAN := Vector2(30, 40)
const TEAPOT := Vector2(940, 380)
const STYLE := {
	"pit": {"speed": 980.0, "grav": 520.0, "r": 5.0, "cool": 0.11, "ammo": 70, "pierce": false, "bounce": 0, "spread": 0.07, "auto": true},
	"epic": {"speed": 1120.0, "grav": 980.0, "r": 10.0, "cool": 0.38, "ammo": 20, "pierce": false, "bounce": 1, "spread": 0.0, "auto": false},
	"grim": {"speed": 1400.0, "grav": 0.0, "r": 7.0, "cool": 0.6, "ammo": 14, "pierce": true, "bounce": 0, "spread": 0.0, "auto": false},
	"doom": {"speed": 1000.0, "grav": 760.0, "r": 22.0, "cool": 1.2, "ammo": 7, "pierce": false, "bounce": 0, "spread": 0.0, "auto": false},
}
## Three waves: [shelf, slot] per can (8 slots a shelf), slide = the lower shelf slides.
const WAVES := [
	{"cans": [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4], [1, 5], [1, 6], [1, 7]], "slide": false, "teapot": false},
	{"cans": [[0, 1], [0, 3], [0, 5], [0, 7], [1, 0], [1, 2], [1, 4], [1, 6]], "slide": true, "teapot": true},
	{"cans": [[0, 0], [0, 1], [0, 2], [0, 3], [1, 4], [1, 5], [1, 6], [1, 7]], "slide": true, "teapot": true},
]
const TOTAL := 24

var cans: Array = []          # {shelf, x, down, vel, rot, spin, y}
var shots: Array = []         # {pos, vel, r, pierce, bounce, ric, hit: {}}
var wave := 0
var wave_gap := 0.0           # pause before the next wave comes up
var knocked := 0
var ammo := 0
var cool := 0.0
var aim := Vector2(900, 380)
var teapot_ok := true
var slide := 0.0

func game_id() -> String:
	return "thorn_toss"

func title() -> String:
	return "THORN TOSS"

func how_to() -> String:
	return {"pit": "hold to spray small thorns", "epic": "click to lob, it bounces once", "grim": "click to shoot through a row", "doom": "one boulder-thorn knocks a whole shelf"}[ty] + ". Mind the teapot."

func _start() -> void:
	duration = 20.0
	wave = 0
	wave_gap = 0.0
	slide = 0.0
	knocked = 0
	shots.clear()
	ammo = STYLE[ty].ammo
	cool = 0.0
	teapot_ok = true
	_set_wave(0)

func _set_wave(w: int) -> void:
	wave = w
	cans.clear()
	for s in shots:
		s.hit.clear()  # v0.9.5: a thorn still in the air may hit the new cans
	for c in WAVES[w].cans:
		cans.append({"shelf": c[0], "slot": c[1], "x": slot_x(c[1]), "down": false, "vel": Vector2.ZERO, "rot": 0.0, "spin": 0.0, "y": 0.0})

func slot_x(slot: int) -> float:
	return SHELF_X[0] + 40.0 + slot * 66.0

func hit_pad() -> float:
	return 6.0 * float(mini(int(plant.get("scars", 0)), 2))

func can_rect(c: Dictionary) -> Rect2:
	var x: float = c.x + (slide if (c.shelf == 1 and WAVES[wave].slide) else 0.0)
	var pad := hit_pad()
	return Rect2(Vector2(x - CAN.x / 2 - pad, SHELVES[c.shelf] - CAN.y - pad), CAN + Vector2(pad * 2, pad))

func shelf_rect(s: int) -> Rect2:
	return Rect2(Vector2(SHELF_X[0], SHELVES[s]), Vector2(SHELF_X[1] - SHELF_X[0], 14))

func _on_aim(pos: Vector2) -> void:
	aim = pos

func _on_press(down: bool) -> void:
	if down:
		aim = mouse
		fire()

## Throw one thorn (or a Pit burst) toward the aim point. Returns false when it cannot.
func fire() -> bool:
	if state != "play" or ammo <= 0 or cool > 0.0 or wave_gap > 0.0:
		return false
	var s: Dictionary = STYLE[ty]
	var dir := (aim - LAUNCH).normalized()
	if dir.x < 0.05:
		dir = Vector2(0.05, dir.y).normalized()
	if s.spread > 0.0:
		dir = dir.rotated(randf_range(-s.spread, s.spread))
	shots.append({"pos": LAUNCH, "vel": dir * s.speed, "r": s.r, "pierce": s.pierce, "bounce": s.bounce, "ric": 1 if wild else 0, "hit": {}, "age": 0.0})
	ammo -= 1
	cool = s.cool
	_sfx("hit_" + ty if ty != "doom" else "slam")
	return true

func _step(dt: float) -> void:
	cool = maxf(0.0, cool - dt)
	slide = 34.0 * sin(t * 1.4)
	if STYLE[ty].auto and held:
		aim = mouse
		fire()
	if wave_gap > 0.0:
		wave_gap -= dt
		if wave_gap <= 0.0:
			_set_wave(wave + 1)
	_move_shots(dt)
	_move_cans(dt)
	if wave_gap <= 0.0 and _standing() == 0:
		if wave + 1 < WAVES.size():
			wave_gap = 0.6
			pop("GRIMGOR SETS UP MORE", Vector2(940, 230), EMBER)
		else:
			end_round()
			return
	if ammo <= 0 and shots.is_empty() and state == "play":
		end_round()

func _standing() -> int:
	var n := 0
	for c in cans:
		if not c.down:
			n += 1
	return n

func _move_shots(dt: float) -> void:
	var keep: Array = []
	var g: float = STYLE[ty].grav
	for s in shots:
		s.age += dt
		s.vel.y += g * dt
		s.pos += s.vel * dt
		var alive := true
		# cans
		for i in cans.size():
			var c: Dictionary = cans[i]
			if c.down or s.hit.has(i):
				continue
			if can_rect(c).grow(s.r).has_point(s.pos):
				s.hit[i] = true
				if ty == "doom":
					_knock_shelf(c.shelf, s.pos)
					alive = false
				else:
					_knock(i, s.vel)
					if not s.pierce:
						if s.bounce > 0:
							s.bounce -= 1
							s.vel = Vector2(absf(s.vel.x) * 0.3 + 90.0, -380.0)   # hops along to the next can
						else:
							alive = false
				break
		if not alive:
			continue
		# the teapot
		if teapot_ok and WAVES[wave].teapot and s.pos.distance_to(TEAPOT) < 26.0 + s.r:
			teapot_ok = false
			pop("NOT THE TEAPOT!", TEAPOT + Vector2(0, -50), LILAC)
			fx.shards(TEAPOT, Color("#f6f1e7"), 12)   # porcelain
			lose_life(TEAPOT)
			if not s.pierce:
				continue
		# shelves: Doom knocks the shelf, the rest stick in the plank (or bounce)
		for k in SHELVES.size():
			if shelf_rect(k).grow(s.r).has_point(s.pos) and s.vel.y > -50.0:
				if ty == "doom":
					_knock_shelf(k, s.pos)
					alive = false
				elif s.bounce > 0:
					s.bounce -= 1
					s.vel.y = -absf(s.vel.y) * 0.7
					s.pos.y = SHELVES[k] - s.r
				elif not s.pierce:
					alive = false
				break
		if not alive:
			continue
		# walls, sky and ground: ricochet (wild) or bounce (Epic), else gone
		var out: bool = s.pos.x > 1280 + 40 or s.pos.x < -40 or s.pos.y > GROUND or s.pos.y < HEADER_H - 200
		if s.pos.y > GROUND and s.vel.y > 0 and (s.bounce > 0 or s.ric > 0):
			if s.bounce > 0:
				s.bounce -= 1
			else:
				s.ric -= 1
			s.vel.y = -absf(s.vel.y) * 0.65
			s.pos.y = GROUND
			out = false
		elif (s.pos.x > 1280 or s.pos.y < HEADER_H) and s.ric > 0:
			s.ric -= 1
			if s.pos.x > 1280:
				s.vel.x = -absf(s.vel.x)
				s.pos.x = 1280
			else:
				s.vel.y = absf(s.vel.y)
				s.pos.y = HEADER_H
			out = false
			_burst(s.pos, 5, LILAC)
		if out:
			continue
		keep.append(s)
	shots = keep

func _knock(i: int, push: Vector2) -> void:
	var c: Dictionary = cans[i]
	c.down = true
	c.vel = Vector2(push.normalized().x * 260.0 + randf_range(-40, 40), -320.0)
	c.spin = randf_range(-12, 12)
	knocked += 1
	score = knocked
	var r := can_rect(c)
	hit_fx(r.get_center(), false)
	pop("CLANG", r.get_center() + Vector2(0, -30), BONE)

func _knock_shelf(k: int, at: Vector2) -> void:
	var n := 0
	for i in cans.size():
		if cans[i].shelf == k and not cans[i].down:
			_knock(i, Vector2(1, -1))
			n += 1
	_kick(10)
	_sfx("slam")
	fx.shards(at, Color("#a87a5e"), 12)         # splinters
	if n >= 4:
		hit_fx(at, true)
		pop("THE WHOLE SHELF!", at + Vector2(0, -60), EMBER)

func _move_cans(dt: float) -> void:
	for c in cans:
		if c.down:
			c.vel.y += 1200.0 * dt
			c.y += c.vel.y * dt
			c.x += c.vel.x * dt
			c.rot += c.spin * dt

func _ratio() -> float:
	return float(knocked) / float(TOTAL)

func _score_text() -> String:
	return "Cans %d · Ammo %d" % [knocked, ammo]

func _end_line() -> String:
	return "%d of %d of Grimgor's cans%s" % [knocked, TOTAL, "" if teapot_ok else ", and his mother's teapot"]

# ------------------------------------------------------------------ drawing

func _draw_game() -> void:
	dusk(Color("#46305a"), Color("#1a0f22"))
	# Grimgor's side of the fence: posts and a rusty sign
	draw_rect(Rect2(620, 120, 640, 560), Color("#2b1d33"))
	for i in 11:
		var x := 620.0 + i * 64.0
		draw_rect(Rect2(x, 120, 8, 560), Color("#22162a"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 122), Vector2(x + 4, 96), Vector2(x + 14, 122)]), Color("#2b1d33"))
	text(Vector2(940, 172), "GRIMGOR'S · CANS · ALL OF THEM", m.metal, 24, Color(EMBER, 0.5), true)
	# the ground on your side
	draw_rect(Rect2(0, GROUND, 1280, 720 - GROUND), Color("#2a1a1f"))
	for k in SHELVES.size():
		var r := shelf_rect(k)
		draw_rect(r, Color("#6b4a3a"))
		draw_rect(Rect2(r.position + Vector2(0, r.size.y), Vector2(r.size.x, 4)), Color("#3a2620"))
	if WAVES[wave].teapot:
		_draw_teapot()
	for c in cans:
		_draw_can(c)
	for s in shots:
		_draw_shot(s)
	# the thrower
	draw_plant(Vector2(200, 610), 2.4, "lunge" if cool > STYLE[ty].cool * 0.5 else "idle")
	if state == "play":
		_draw_aim()
		# ammo as small thorns along the bottom
		var n := mini(ammo, 35)
		for i in n:
			var x := 40.0 + i * 16.0
			draw_colored_polygon(PackedVector2Array([Vector2(x, 704), Vector2(x + 5, 688), Vector2(x + 10, 704)]), EMBER if ty != "doom" else Color("#8a5a44"))
		if ammo > 35:
			text(Vector2(40 + n * 16.0 + 8, 704), "+%d" % (ammo - 35), m.rocker, 16, BONE)

func _draw_can(c: Dictionary) -> void:
	var r := can_rect(c)
	var pad := hit_pad()
	r = Rect2(r.position + Vector2(pad, pad), CAN)
	var ctr := r.get_center() + Vector2(0, c.y)
	if c.down and ctr.y > 760:
		return
	draw_set_transform(ctr, c.rot)
	var rr := Rect2(-CAN / 2, CAN)
	draw_rect(rr, Color("#b7b3c2"))
	draw_rect(Rect2(rr.position + Vector2(0, 10), Vector2(CAN.x, 16)), [BLOOD, Color("#7b3fe4"), MINT][int(c.slot) % 3])
	draw_rect(rr, INK, false, 2.0)
	draw_line(rr.position + Vector2(6, 3), rr.position + Vector2(6, CAN.y - 3), Color(1, 1, 1, 0.5), 2.0)
	draw_set_transform(Vector2.ZERO)

func _draw_teapot() -> void:
	draw_rect(Rect2(TEAPOT + Vector2(-34, 22), Vector2(68, 8)), Color("#3a2620"))
	if not teapot_ok:
		for k in 4:
			draw_circle(TEAPOT + Vector2(-20 + k * 13, 18), 6, Color("#f6f1e7"))
		return
	draw_circle(TEAPOT, 22, Color("#f6f1e7"))
	draw_rect(Rect2(TEAPOT + Vector2(-22, 4), Vector2(44, 18)), Color("#f6f1e7"))
	draw_colored_polygon(PackedVector2Array([TEAPOT + Vector2(20, -2), TEAPOT + Vector2(40, -14), TEAPOT + Vector2(22, 8)]), Color("#f6f1e7"))
	draw_arc(TEAPOT + Vector2(-24, 2), 10, PI * 0.5, PI * 1.5, 10, Color("#f6f1e7"), 4.0)
	draw_circle(TEAPOT + Vector2(0, -22), 5, Color("#e6a6c0"))
	for k in 3:
		draw_circle(TEAPOT + Vector2(-10 + k * 10, 4), 3, Color("#e6a6c0"))
	draw_arc(TEAPOT, 22, 0, TAU, 20, INK, 2.0)
	text(TEAPOT + Vector2(0, 50), "MUM'S", m.rocker, 13, LILAC, true)

func _draw_shot(s: Dictionary) -> void:
	var d: Vector2 = s.vel.normalized()
	var r: float = s.r
	if ty == "doom":
		draw_circle(s.pos, r, Color("#8a5a44"))
		for k in 6:
			var a: float = k * TAU / 6.0 + s.age * 8.0
			var p: Vector2 = s.pos + Vector2.from_angle(a) * r
			draw_colored_polygon(PackedVector2Array([p + Vector2.from_angle(a + 1.4) * 6, p + Vector2.from_angle(a) * 12, p + Vector2.from_angle(a - 1.4) * 6]), BONE)
		draw_arc(s.pos, r, 0, TAU, 16, INK, 2.0)
		return
	var tip: Vector2 = s.pos + d * r * 2.2
	var side := d.orthogonal() * r * 0.7
	var col: Color = EMBER if ty == "pit" else (Color("#9ec9ff") if ty == "grim" else D.SPECIES[plant.species].petal)
	draw_colored_polygon(PackedVector2Array([tip, s.pos + side, s.pos - d * r * 1.4, s.pos - side]), col)
	draw_polyline(PackedVector2Array([tip, s.pos + side, s.pos - d * r * 1.4, s.pos - side, tip]), INK, 1.5)
	if ty == "grim":
		draw_line(s.pos - d * 40, s.pos, Color(0.62, 0.79, 1.0, 0.4), 3.0)

## Where a throw toward aim point a goes, ignoring hits: [point every dt] (the aim preview
## shows the first third of a second; the tests use the rest to aim).
func path(a: Vector2, steps := 10, dt := 0.03) -> PackedVector2Array:
	var s: Dictionary = STYLE[ty]
	var p := LAUNCH
	var v: Vector2 = (a - LAUNCH).normalized() * s.speed
	var out := PackedVector2Array()
	for k in steps:
		v.y += s.grav * dt
		p += v * dt
		out.append(p)
	return out

## A short dotted preview of the throw: the first third of a second, so aiming still matters.
func _draw_aim() -> void:
	var pts := path(aim)
	for k in pts.size():
		draw_circle(pts[k], 3.0, Color(BONE, 0.7 - k * 0.06))
	draw_arc(aim, 14, 0, TAU, 18, Color(EMBER, 0.8), 2.0)
	draw_line(aim - Vector2(20, 0), aim + Vector2(20, 0), Color(EMBER, 0.6), 1.5)
	draw_line(aim - Vector2(0, 20), aim + Vector2(0, 20), Color(EMBER, 0.6), 1.5)
