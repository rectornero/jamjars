extends "res://scripts/minigames/mini_base.gd"
## Glass Scream (minigames-spec.md v3, game 6): hold to scream, fill the pitch meter, release in
## the sweet zone to shatter one of Sister Vex's quince jars. Five jars.
## Type: Doom slow and wide, Epic steady, Pit fast, Grim's zone drifts.
## Scars widen the zone (+15 ms each). Wild: a shatter also breaks the next jar (+1 bonus).
## A release outside the zone, or a scream past the top, cracks the voice: one life.

const JARS := 5
const ZONES := [0.55, 0.72, 0.46, 0.82, 0.63]     # zone centre per jar, high jars need high pitch
## meter speed (pitch per second) and base window (seconds the marker spends in half the zone)
const STYLE := {
	"doom": {"speed": 0.42, "win": 0.17, "drift": 0.0},
	"epic": {"speed": 0.62, "win": 0.12, "drift": 0.0},
	"pit": {"speed": 0.95, "win": 0.10, "drift": 0.0},
	"grim": {"speed": 0.66, "win": 0.12, "drift": 0.13},
}
const MIN_SCREAM := 0.08          # shorter taps are ignored, never punished
const JAR_Y := 372.0

var cur := 0
var broken: Array = []            # per jar: 0 whole, 1 shattered, 2 shattered perfectly
var pts := 0
var pitch := 0.0
var screaming := false
var choked := false               # overflowed: waits for the release
var tremble := 0.0

func game_id() -> String:
	return "glass_scream"

func title() -> String:
	return "GLASS SCREAM"

func how_to() -> String:
	var s: String = {"doom": "a slow, wide note", "epic": "a steady note", "pit": "a fast shriek", "grim": "the sweet spot drifts"}[ty]
	return "Hold to scream, let go in the sweet zone: %s" % s

func _start() -> void:
	duration = 40.0
	cur = 0
	pts = 0
	pitch = 0.0
	screaming = false
	choked = false
	broken = []
	broken.resize(JARS)
	broken.fill(0)

func speed() -> float:
	return STYLE[ty].speed

## Half-width of the sweet zone in pitch units: time window times meter speed.
func half_zone() -> float:
	return speed() * (STYLE[ty].win + win_bonus)

func zone_centre() -> float:
	var z: float = ZONES[cur % ZONES.size()]
	if STYLE[ty].drift > 0.0:
		z += STYLE[ty].drift * sin(t * 2.3 + cur)
	return clampf(z, 0.2, 0.9)

func _step(dt: float) -> void:
	if screaming and not choked:
		pitch += speed() * dt
		var d := absf(pitch - zone_centre())
		tremble = clampf(1.0 - d / (half_zone() * 3.0), 0.0, 1.0)
		if pitch > 1.0:
			choked = true
			screaming = false
			pitch = 0.0
			tremble = 0.0
			pop("VOICE CRACKED", jar_pos(cur) + Vector2(0, -90), LILAC)
			lose_life(_plant_mouth())
	else:
		tremble = maxf(0.0, tremble - dt * 4.0)

func _on_press(down: bool) -> void:
	if down:
		if choked:
			return
		screaming = true
		pitch = 0.0
		_sfx("growl")
	else:
		if choked:
			choked = false
			return
		if screaming:
			screaming = false
			release()

## Let go of the scream: grade the pitch against the zone.
func release() -> void:
	if pitch < MIN_SCREAM:
		pitch = 0.0
		return
	var d := absf(pitch - zone_centre())
	var hz := half_zone()
	var at := jar_pos(cur)
	var high := pitch > zone_centre()
	pitch = 0.0
	if d > hz:
		pop("TOO HIGH" if high else "TOO LOW", at + Vector2(0, -90), LILAC)
		lose_life(at)
		return
	var p := 2 if d <= hz * 0.4 else 1
	_shatter(cur, p)
	pop("PERFECT PITCH!" if p == 2 else "SHATTERED!", at + Vector2(0, -100), EMBER if p == 2 else BONE)
	if wild:
		var nx := _next_whole(cur)
		if nx >= 0:
			_shatter(nx, p)
			pts += 1
			score = pts
			pop("+1 THE NEXT ONE TOO", jar_pos(nx) + Vector2(0, -70), MINT)
	var n := _next_whole(cur)
	if n < 0:
		end_round()
	else:
		cur = n

func _shatter(i: int, p: int) -> void:
	broken[i] = p
	pts += p
	score = pts
	var at := jar_pos(i)
	hit_fx(at, p == 2)
	fx.shards(at, Color(MINT, 0.9), 12)         # glass
	fx.shards(at, PEACH, 5)                     # quince
	if p == 2:
		_sfx("crowd")
		_kick(8)

func _next_whole(from: int) -> int:
	for k in range(1, JARS + 1):
		var j := (from + k) % JARS
		if broken[j] == 0:
			return j
	return -1

## 2 points per jar; the wild bonus can top it up past 1.0.
func _ratio() -> float:
	return minf(1.0, float(pts) / float(2 * JARS))

func _score_text() -> String:
	return "Jars %d / %d" % [broken.count(1) + broken.count(2), JARS]

func _end_line() -> String:
	return "%d of %d jars of Sister Vex's quince, %d perfect" % [broken.count(1) + broken.count(2), JARS, broken.count(2)]

func jar_pos(i: int) -> Vector2:
	return Vector2(470 + i * 132, JAR_Y)

func _plant_mouth() -> Vector2:
	return Vector2(230, 470)

# ------------------------------------------------------------------ drawing

func _draw_game() -> void:
	dusk(Color("#2c1a3a"), Color("#120a18"))
	# Sister Vex's pantry wall: lilac planks, a pruned rose vine, her cross-stitched sign
	for i in 14:
		draw_rect(Rect2(380, 120 + i * 34, 860, 32), Color("#3b2550") if i % 2 == 0 else Color("#352048"))
	text(Vector2(810, 168), "SISTER VEX · QUINCE · DO NOT TOUCH", m.metal, 26, Color(LILAC, 0.55), true)
	# the shelf
	draw_rect(Rect2(400, JAR_Y + 46, 820, 16), Color("#6b4a3a"))
	draw_rect(Rect2(400, JAR_Y + 62, 820, 6), Color("#3a2620"))
	for x in [430.0, 1190.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10, JAR_Y + 68), Vector2(x + 10, JAR_Y + 68), Vector2(x, JAR_Y + 110)]), Color("#3a2620"))
	for i in JARS:
		_draw_jar(i)
	# the singer
	draw_rect(Rect2(0, 600, 380, 120), Color("#1a0f22"))
	var sc := 2.6
	draw_plant(Vector2(210, 610), sc, "fury" if screaming else "idle")
	if screaming:
		var mouth := _plant_mouth()
		var target := jar_pos(cur)
		var dir := (target - mouth).normalized()
		var n := 4
		for k in n:
			var ph := fposmod(st * 3.0 + float(k) / n, 1.0)
			var c := mouth + dir * (40.0 + ph * (target - mouth).length() * 0.85)
			var col := Color(EMBER.lerp(BLOOD, pitch), (1.0 - ph) * 0.9)
			draw_arc(c, 18.0 + pitch * 30.0, dir.angle() - 0.9, dir.angle() + 0.9, 12, col, 3.0 + pitch * 4.0)
	_draw_meter()

func _draw_jar(i: int) -> void:
	var at := jar_pos(i)
	if broken[i] > 0:
		# shards and a quince puddle
		draw_rect(Rect2(at.x - 30, at.y + 40, 60, 6), Color(PEACH, 0.7))
		for k in 5:
			var x := at.x - 26 + k * 13
			draw_colored_polygon(PackedVector2Array([Vector2(x, at.y + 46), Vector2(x + 5, at.y + 30 + (k % 2) * 6), Vector2(x + 9, at.y + 46)]), Color(MINT, 0.6))
		return
	var tr := tremble if i == cur else 0.0
	var off := Vector2(randf_range(-tr, tr) * 4.0, 0) if not _reduced() else Vector2.ZERO
	var c := at + off
	var body := Rect2(c + Vector2(-32, -40), Vector2(64, 86))
	draw_rect(body, Color(MINT, 0.35))
	draw_rect(Rect2(c + Vector2(-28, -4), Vector2(56, 46)), Color("#f2b25c"))   # quince
	draw_rect(Rect2(c + Vector2(-26, -12), Vector2(52, 10)), Color(PEACH, 0.9))
	draw_rect(Rect2(c + Vector2(-36, -54), Vector2(72, 16)), LILAC)            # lid
	draw_rect(body, INK, false, 2.0)
	draw_rect(Rect2(c + Vector2(-20, 8), Vector2(40, 24)), BONE)               # label
	skull(c + Vector2(0, 20), 6, INK)
	draw_line(c + Vector2(-24, -30), c + Vector2(-24, 30), Color(1, 1, 1, 0.35), 3.0)
	if i == cur and state == "play":
		draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -80), c + Vector2(10, -80), c + Vector2(0, -66)]), EMBER)
		if tr > 0.5:
			# hairline cracks as the pitch closes in
			draw_polyline(PackedVector2Array([c + Vector2(-10, -30), c + Vector2(2, -14), c + Vector2(-6, 4), c + Vector2(6, 22)]), Color(BONE, tr), 1.5)

func _draw_meter() -> void:
	var r := Rect2(1180, 130, 54, 440)
	chip(Rect2(r.position - Vector2(10, 10), r.size + Vector2(20, 20)))
	draw_rect(r, Color("#140a1a"))
	var zc := zone_centre()
	var hz := half_zone()
	var y0 := r.end.y - (zc + hz) * r.size.y
	var y1 := r.end.y - (zc - hz) * r.size.y
	draw_rect(Rect2(r.position.x, y0, r.size.x, y1 - y0), Color(MINT, 0.55))
	var pz := hz * 0.4
	draw_rect(Rect2(r.position.x, r.end.y - (zc + pz) * r.size.y, r.size.x, 2 * pz * r.size.y), Color(EMBER, 0.75))
	if pitch > 0.0:
		var fill := r.size.y * clampf(pitch, 0, 1)
		draw_rect(Rect2(r.position.x + 8, r.end.y - fill, r.size.x - 16, fill), Color(BLOOD, 0.85))
		var my := r.end.y - fill
		draw_rect(Rect2(r.position.x - 8, my - 3, r.size.x + 16, 6), BONE)
	draw_rect(r, INK, false, 2.0)
	text(Vector2(r.get_center().x, r.position.y - 18), "PITCH", m.rocker, 14, BONE, true)
	if choked:
		text(Vector2(r.get_center().x, r.end.y + 34), "let go", m.rocker, 14, LILAC, true)
