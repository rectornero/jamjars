extends Node2D
## Linden Row, drawn by hand in code. The view scrolls with Ned; everything is drawn in _draw.

const K := preload("res://scripts/sketch.gd")
const F := preload("res://scripts/figures.gd")
const S := preload("res://scripts/story.gd")

const GROUND := 560.0
const FEET := 612.0
const VIEW_W := 1280.0

var state            # walk_state.gd
var font: Font
var cam_x := 0.0
var ned_x := S.HOME_X + 60.0
var ned_face := 1
var ned_phase := 0.0
var target_x := -1.0
var moving := false
var outfit := {}     # {"hat","neck","hand","pal"}
var near := ""       # id of the person/spot in reach
var t := 0.0
var still := false   # reduce motion
var quiet := false   # title and ghost walk: no "!" marks
var pup_x := S.HOME_X
var thought := ""
var thought_t := 0.0
var thought_seen := {}   # index -> day it was thought


func targets() -> Array:
	var out := []
	for id in S.PEOPLE:
		if not S.present(id, state.truths):
			continue
		out.append({"id": id, "x": S.person_x(id, state.day, state.truths.size()), "kind": "person", "name": S.PEOPLE[id].name})
	for id in S.SPOTS:
		if state.spot_open(id):
			out.append({"id": id, "x": S.SPOTS[id].x, "kind": "spot", "name": S.SPOTS[id].name, "verb": S.SPOTS[id].verb})
	if S.EVENTS.has(state.day):
		var e: Dictionary = S.EVENTS[state.day]
		out.append({"id": "event", "x": e.x, "kind": "spot", "name": e.name, "verb": e.verb})
	return out


func update(delta: float, dir: float) -> void:
	t += delta
	if dir != 0.0:
		target_x = -1.0
	elif target_x >= 0.0:
		var d := target_x - ned_x
		if absf(d) < 6.0:
			target_x = -1.0
		else:
			dir = signf(d)
	moving = dir != 0.0
	if moving:
		ned_face = 1 if dir > 0 else -1
		ned_x = clampf(ned_x + dir * 270.0 * delta, 40.0, S.STREET_LEN - 40.0)
		ned_phase += delta * 9.0
	else:
		ned_phase = lerpf(ned_phase, roundf(ned_phase / PI) * PI, 0.2)
	var want := clampf(ned_x - VIEW_W * 0.45, 0.0, S.STREET_LEN - VIEW_W)
	cam_x = lerpf(cam_x, want, 1.0 - exp(-delta * 6.0)) if not still else want
	position.x = -cam_x
	pup_x = lerpf(pup_x, ned_x - ned_face * 46.0, 1.0 - exp(-delta * 4.0))
	if thought_t > 0.0:
		thought_t -= delta
	for i in S.THOUGHTS.size():
		if absf(S.THOUGHTS[i].x - ned_x) < 40.0 and thought_seen.get(i, 0) != state.day and moving:
			thought_seen[i] = state.day
			thought = S.THOUGHTS[i].say[clampi(int(state.truths.size() / 2), 0, 2)]
			thought_t = 3.2
	near = ""
	var best := 80.0
	for tg in targets():
		var dd: float = absf(tg.x - ned_x)
		if dd < best:
			best = dd
			near = tg.id
	queue_redraw()


func target_at(world_x: float) -> String:
	for tg in targets():
		if absf(tg.x - world_x) < 45.0:
			return tg.id
	return ""


func x_of(id: String) -> float:
	for tg in targets():
		if tg.id == id:
			return tg.x
	return ned_x


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	var dk := K.dk
	var L := cam_x - 40.0
	var R := cam_x + VIEW_W + 40.0
	# sky (screen-wide gradient)
	var top := K.c("sky_top")
	var low := K.c("sky_low")
	draw_polygon(PackedVector2Array([Vector2(L, 0), Vector2(R, 0), Vector2(R, GROUND), Vector2(L, GROUND)]), PackedColorArray([top, top, low, low]))
	# sun, which turns into a pale moon
	var sun := Vector2(cam_x + 1040.0, 110.0)
	K.circle(self, sun, 44.0, Color("#fff1b8").lerp(Color("#d8d4e8"), dk), K.c("ink"), 2.0, 900)
	if dk > 0.5:
		K.circle(self, sun + Vector2(18, -8), 38.0, top, Color(0, 0, 0, 0), 1.0, 901)
	# hills (parallax)
	for layer in 2:
		var par := 0.3 + layer * 0.2
		var base_y := 430.0 + layer * 40.0
		var pts := PackedVector2Array([Vector2(L, GROUND)])
		var x0 := floorf((L - cam_x * par) / 160.0) * 160.0
		var x := x0
		while x < R - cam_x * par + 200.0:
			pts.append(Vector2(x + cam_x * par, base_y - 50.0 * (0.5 + 0.5 * sin(x * 0.011 + layer * 2.0))))
			x += 80.0
		pts.append(Vector2(R, GROUND))
		draw_colored_polygon(pts, K.c("hill" if layer == 0 else "hill2"))
		var ol := pts.slice(1, pts.size() - 1)
		draw_polyline(ol, Color(K.c("ink"), 0.35), 1.5, true)
	# clouds
	for i in 6:
		var cx := fposmod(i * 420.0 + (0.0 if still else t * (6.0 + i)) - cam_x * 0.15, 2600.0) + cam_x - 300.0
		var cy := 70.0 + (i % 3) * 46.0 + dk * 20.0
		var ccol := K.c("cloud")
		for j in 3:
			K.circle(self, Vector2(cx + j * 34.0, cy - (12.0 if j == 1 else 0.0)), 26.0 + dk * 10.0, ccol, Color(K.c("ink"), 0.5), 1.5, 300 + i * 10 + j, 12)
	# ground
	draw_rect(Rect2(L, GROUND, R - L, 200), K.c("ground"))
	draw_rect(Rect2(L, GROUND, R - L, 26), K.c("grass"))
	K.line(self, Vector2(L, GROUND), Vector2(R, GROUND), K.c("ink"), 2.0, 5)
	draw_rect(Rect2(L, FEET - 26, R - L, 44), K.c("path"))
	K.line(self, Vector2(L, FEET - 26), Vector2(R, FEET - 26), Color(K.c("ink"), 0.6), 1.5, 6)
	K.line(self, Vector2(L, FEET + 18), Vector2(R, FEET + 18), Color(K.c("ink"), 0.6), 1.5, 7)
	for x in range(int(L / 90) * 90, int(R), 90):
		K.line(self, Vector2(x, FEET - 26), Vector2(x - 8, FEET + 18), Color(K.c("ink"), 0.25), 1.0, x)
	_buildings()
	_wires()
	_event()
	_chalk()
	_pond()
	_people()
	# Ned's companion pup (cosmetic) and Ned
	if outfit.get("pal", "") != "":
		F.dog(self, Vector2(pup_x, FEET + 4), 0.8, ned_face, ned_phase, Color("#f4e2c8"), 777)
	F.person(self, "ned", Vector2(ned_x, FEET), 1.0, ned_phase if moving else 0.0, ned_face, outfit, 1)
	if thought_t > 0.0 and thought != "":
		var a := clampf(thought_t, 0.0, 1.0)
		var w := font.get_string_size(thought, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 24
		var at := Vector2(clampf(ned_x - w * 0.5, cam_x + 10, cam_x + VIEW_W - w - 10), FEET - 268)
		K.ellipse(self, Vector2(ned_x - 14, FEET - 190), 7, 5, Color(K.c("paper"), a), Color(K.c("ink"), a), 1.4, 61)
		K.ellipse(self, Vector2(ned_x - 10, FEET - 170), 5, 4, Color(K.c("paper"), a), Color(K.c("ink"), a), 1.4, 62)
		K.ellipse(self, Vector2(ned_x - 18, FEET - 214), 9, 6, Color(K.c("paper"), a), Color(K.c("ink"), a), 1.4, 64)
		K.rect(self, Rect2(at, Vector2(w, 32)), Color(K.c("paper"), a), Color(K.c("ink"), a), 1.6, 63)
		K.text(self, font, at + Vector2(12, 23), thought, 19, Color(K.c("ink"), a))
	# foreground tufts
	for x in range(int(L / 70) * 70, int(R), 70):
		var tx := x + int(abs(x * 13) % 40)
		var tuft := K.c("grass").darkened(0.1)
		for j in 3:
			K.line(self, Vector2(tx + j * 4, 700), Vector2(tx + j * 5 - 4, 684 - j * 2), tuft, 2.0, tx + j)


func _house(x: float, w: float, h: float, body: String, roof: String, num: String, s: int, opts := {}) -> void:
	var ink := K.c("ink")
	var r := Rect2(x, GROUND - h, w, h)
	K.rect(self, r, K.c(body), ink, 2.2, s)
	K.hatch(self, r, ink, K.dk * 0.5 - 0.1, s)
	K.shape(self, PackedVector2Array([Vector2(x - 16, GROUND - h), Vector2(x + w + 16, GROUND - h), Vector2(x + w * 0.5, GROUND - h - h * 0.45)]), K.c(roof), ink, 2.2, s + 5)
	# chimney
	K.rect(self, Rect2(x + w * 0.72, GROUND - h - h * 0.38, 20, h * 0.22), K.c(body).darkened(0.1), ink, 1.8, s + 6)
	# windows
	var lit: bool = opts.get("lit", true)
	for wx in [x + w * 0.16, x + w * 0.62]:
		var wr := Rect2(wx, GROUND - h * 0.82, w * 0.22, h * 0.26)
		K.rect(self, wr, K.c("window") if lit else K.c("window").darkened(0.4), ink, 1.8, s + int(wx))
		K.line(self, wr.position + Vector2(wr.size.x * 0.5, 0), wr.position + Vector2(wr.size.x * 0.5, wr.size.y), ink, 1.2, s + 7)
		K.line(self, wr.position + Vector2(0, wr.size.y * 0.5), wr.position + Vector2(wr.size.x, wr.size.y * 0.5), ink, 1.2, s + 8)
	# door
	var dr := Rect2(x + w * 0.42, GROUND - h * 0.42, w * 0.18, h * 0.42)
	K.rect(self, dr, K.c("door"), ink, 2.0, s + 9)
	draw_circle(dr.position + Vector2(dr.size.x * 0.8, dr.size.y * 0.55), 2.2, ink)
	if num != "":
		K.text(self, font, Vector2(dr.position.x + 2, dr.position.y - 6), num, 18, ink)


func _sign(x: float, y: float, txt: String, s: int, col := Color(-1, 0, 0)) -> void:
	var ink := K.c("ink")
	var bg := K.c("paper") if col.r < 0 else col
	K.line(self, Vector2(x + 40, y + 30), Vector2(x + 40, GROUND + 10), ink, 2.5, s)
	K.rect(self, Rect2(x, y, 120, 34), bg, ink, 2.0, s + 1)
	K.text(self, font, Vector2(x + 8, y + 24), txt, 15, ink)


func _buildings() -> void:
	var ink := K.c("ink")
	# No. 1, Ned's
	_house(60, 220, 200, "house2", "roof2", "1", 1000)
	# No. 2, Mrs. Pell's, with roses
	_house(420, 260, 210, "house1", "roof", "2", 1100)
	for i in 9:
		var rx := 560.0 + i * 22.0
		var wilt := clampf(K.dk * 1.4 - 0.2, 0.0, 1.0)
		var top := Vector2(rx + wilt * 10.0, GROUND + 4 - 40.0 + wilt * 18.0)
		K.line(self, Vector2(rx, GROUND + 18), top, K.c("leaf").darkened(0.2), 2.0, 1200 + i)
		K.circle(self, top, 7.0, K.c("flower") if i % 3 else K.c("red"), ink, 1.4, 1210 + i, 8)
	# No. 4: the Abaras' (empty)
	_house(930, 170, 180, "house5", "roof2", "4", 1300, {"lit": false})
	if state.knows("buying"):
		_sign(1110, GROUND - 120, "SOLD: L.R. Homes", 1310, Color("#f2c0c0").lerp(Color("#5a2a2a"), K.dk))
	# Okafor's bakery
	_house(1140, 260, 220, "house3", "roof", "", 1400)
	K.shape(self, PackedVector2Array([Vector2(1130, GROUND - 120), Vector2(1410, GROUND - 120), Vector2(1430, GROUND - 90), Vector2(1110, GROUND - 90)]), K.c("red").lerp(K.c("paper"), 0.35), ink, 2.0, 1410)
	for i in 8:
		K.line(self, Vector2(1140 + i * 36, GROUND - 120), Vector2(1128 + i * 38, GROUND - 90), Color(K.c("paper"), 0.8), 3.0, 1420 + i)
	K.text(self, font, Vector2(1205, GROUND - 228), "OKAFOR'S BAKERY", 22, ink)
	# Committee Hall with the noticeboard
	K.rect(self, Rect2(1470, GROUND - 250, 200, 250), K.c("house4"), ink, 2.2, 1500)
	K.shape(self, PackedVector2Array([Vector2(1455, GROUND - 250), Vector2(1685, GROUND - 250), Vector2(1570, GROUND - 330)]), K.c("roof2"), ink, 2.2, 1501)
	K.text(self, font, Vector2(1500, GROUND - 222), "COMMITTEE HALL", 18, ink)
	K.rect(self, Rect2(1530, GROUND - 150, 70, 150), K.c("door"), ink, 2.0, 1502)
	K.rect(self, Rect2(1515, GROUND - 120, 95, 70), Color("#e9c9a0").lerp(Color("#4a3a2a"), K.dk), ink, 2.0, 1503)
	for i in 4:
		var pr := Rect2(1520 + (i % 2) * 44, GROUND - 114 + (i / 2) * 32, 38, 26)
		var missing: bool = i == 0 and state.truths.size() >= 4
		if not missing:
			K.rect(self, pr, K.c("paper"), ink, 1.2, 1504 + i)
			for j in 3:
				K.line(self, pr.position + Vector2(5, 7 + j * 6), pr.position + Vector2(32, 7 + j * 6), Color(ink, 0.5), 1.0, 1510 + i * 3 + j)
	# No. 6, with the Queen on the wall
	_house(1800, 210, 190, "house4", "roof", "6", 1600)
	K.rect(self, Rect2(1780, GROUND - 40, 250, 40), K.c("house3").darkened(0.15), ink, 1.8, 1610)
	var cat := Vector2(1960, GROUND - 40)
	K.ellipse(self, cat + Vector2(0, -10), 16, 9, Color("#3a3a44"), ink, 1.6, 1611)
	K.circle(self, cat + Vector2(14, -20), 8, Color("#3a3a44"), ink, 1.6, 1612, 9)
	K.shape(self, PackedVector2Array([cat + Vector2(8, -30), cat + Vector2(11, -38), cat + Vector2(14, -30), cat + Vector2(17, -38), cat + Vector2(20, -30)]), Color("#ffd65a").lerp(Color("#6a5a30"), K.dk), ink, 1.2, 1613)
	# No. 7 (sold)
	_house(2060, 200, 200, "house2", "roof2", "7", 1700, {"lit": false})
	if state.knows("buying"):
		_sign(2270, GROUND - 120, "SOLD: L.R. Homes", 1710, Color("#f2c0c0").lerp(Color("#5a2a2a"), K.dk))
	# No. 8, Constance's
	_house(2400, 220, 200, "house5", "roof", "8", 1800)
	# No. 9, Mr. Hollis's
	_house(2720, 240, 210, "house1", "roof2", "9", 1900, {"lit": false})
	var cur := 0.5 if state.truths.size() < 5 else 1.0
	var twitch := 0.0 if still else sin(t * 0.7) * 4.0 * K.dk
	for wx in [2720 + 240 * 0.16, 2720 + 240 * 0.62]:
		var wr := Rect2(wx, GROUND - 210 * 0.82, 240 * 0.22, 210 * 0.26)
		K.rect(self, Rect2(wr.position, Vector2(wr.size.x * cur * 0.5 + twitch, wr.size.y)), Color("#c8a0b8").lerp(Color("#3a2030"), K.dk), ink, 1.4, 1920)
		K.rect(self, Rect2(wr.position + Vector2(wr.size.x * (1.0 - cur * 0.5), 0), Vector2(wr.size.x * cur * 0.5, wr.size.y)), Color("#c8a0b8").lerp(Color("#3a2030"), K.dk), ink, 1.4, 1921)
	# letters piled at No. 9's gate (Rafi leaves them there once the Row is dark)
	if state.truths.size() >= 4:
		for i in 5:
			K.rect(self, Rect2(2840 + i * 9, GROUND + 6 - i * 3, 22, 12), Color("#c9a77a"), ink, 1.2, 1930 + i)
	# the back hedge (side of No. 9)
	for i in 6:
		K.circle(self, Vector2(2975 + i * 22, GROUND - 30 - (i % 2) * 14), 24.0, K.c("leaf").darkened(0.15), ink, 1.8, 1940 + i, 12)
	if state.knows("hedge"):
		K.ellipse(self, Vector2(3010, GROUND + 14), 40, 8, Color("#6a4a3a"), ink, 1.6, 1950)
		for i in 6:
			K.line(self, Vector2(2975 + i * 14, GROUND + 4), Vector2(2985 + i * 14, GROUND + 22), Color(K.c("ink"), 0.6), 1.0, 1951 + i)
	# trees and lamps
	for tx in [330.0, 880.0, 1450.0, 2330.0, 3340.0]:
		K.line(self, Vector2(tx, GROUND + 6), Vector2(tx + 4, GROUND - 150), K.c("trunk"), 9.0, int(tx))
		var leaves := K.c("leaf")
		var bare := K.dk > 0.7
		if not bare:
			for j in 4:
				K.circle(self, Vector2(tx - 30 + j * 20, GROUND - 170 - (j % 2) * 26), 34.0 - K.dk * 8.0, leaves, ink, 2.0, int(tx) + j, 12)
		else:
			for j in 5:
				K.line(self, Vector2(tx + 2, GROUND - 120), Vector2(tx - 40 + j * 20, GROUND - 200 - (j % 2) * 20), K.c("trunk"), 3.0, int(tx) + j)
	for lx in [740.0, 1700.0, 2680.0]:
		K.line(self, Vector2(lx, GROUND + 10), Vector2(lx, GROUND - 190), K.c("ink"), 4.0, int(lx))
		K.rect(self, Rect2(lx - 10, GROUND - 210, 20, 22), Color("#fff1b8").lerp(Color("#ffd36a"), K.dk), K.c("ink"), 1.8, int(lx) + 1)
		if K.dk > 0.4:
			draw_circle(Vector2(lx, GROUND - 199), 30.0, Color(1, 0.85, 0.4, 0.08 + K.dk * 0.08))


## The day's walk event, drawn in the street.
func _event() -> void:
	if not S.EVENTS.has(state.day):
		return
	var e: Dictionary = S.EVENTS[state.day]
	var x: float = e.x
	var ink := K.c("ink")
	match e.kind:
		"balloon":
			var b := Vector2(x, GROUND - 230 + (0.0 if still else sin(t * 1.3) * 4.0))
			K.line(self, b + Vector2(0, 22), Vector2(x + 6, GROUND - 160), ink, 1.2, 7001)
			K.ellipse(self, b, 16, 21, K.c("red"), ink, 1.8, 7002)
		"flyer":
			K.rect(self, Rect2(x - 15, GROUND - 120, 30, 38), K.c("paper"), ink, 1.4, 7010)
			K.circle(self, Vector2(x, GROUND - 106), 7, Color("#f2a55a").lerp(Color("#5a3a20"), K.dk), ink, 1.2, 7011, 9)
			K.line(self, Vector2(x - 9, GROUND - 92), Vector2(x + 9, GROUND - 92), ink, 1.0, 7012)
		"van":
			var vr := Rect2(x - 90, GROUND - 70, 170, 80)
			K.rect(self, vr, Color("#f4f4f0").lerp(Color("#5a5a5a"), K.dk), ink, 2.2, 7020)
			K.rect(self, Rect2(x + 80, GROUND - 46, 40, 56), Color("#f4f4f0").lerp(Color("#5a5a5a"), K.dk), ink, 2.2, 7021)
			K.rect(self, Rect2(x + 86, GROUND - 40, 26, 20), K.c("window"), ink, 1.4, 7022)
			K.circle(self, Vector2(x - 50, GROUND + 12), 14, Color("#333333"), ink, 1.8, 7023, 10)
			K.circle(self, Vector2(x + 90, GROUND + 12), 14, Color("#333333"), ink, 1.8, 7024, 10)
			K.text(self, font, Vector2(x - 80, GROUND - 30), "L.R. HOMES LTD", 16, ink)
		"banner":
			K.rect(self, Rect2(x - 120, GROUND - 290, 220, 36), Color("#fbe7b5").lerp(Color("#5a5040"), K.dk), ink, 1.8, 7030)
			K.text(self, font, Vector2(x - 110, GROUND - 266), "LOVELIEST ROW, 7 YEARS!", 15, K.c("red"))
		"skip":
			K.shape(self, PackedVector2Array([Vector2(x - 70, GROUND - 40), Vector2(x + 70, GROUND - 40), Vector2(x + 55, GROUND + 14), Vector2(x - 55, GROUND + 14)]), Color("#e0a040").lerp(Color("#4a3a20"), K.dk), ink, 2.0, 7040)
			K.rect(self, Rect2(x - 40, GROUND - 66, 30, 28), Color("#ffffff").lerp(Color("#555555"), K.dk), ink, 1.4, 7041)
			K.rect(self, Rect2(x + 4, GROUND - 58, 40, 20), Color("#c9a77a"), ink, 1.4, 7042)
		"smoke":
			for i in 5:
				var py := GROUND - 60.0 - i * 34.0 - (0.0 if still else fmod(t * 14.0, 34.0))
				K.circle(self, Vector2(x + sin(i * 1.7 + t * 0.5) * 12.0, py), 16.0 + i * 5.0, Color(0.55, 0.52, 0.56, 0.55 - i * 0.08), Color(K.c("ink"), 0.3), 1.2, 7050 + i, 10)


func _wires() -> void:
	var ink := K.c("ink")
	var poles := [500.0, 1300.0, 2100.0, 2900.0]
	for i in poles.size() - 1:
		var a := Vector2(poles[i], GROUND - 300)
		var b := Vector2(poles[i + 1], GROUND - 300)
		var pts := PackedVector2Array()
		for j in 13:
			var tt := j / 12.0
			pts.append(a.lerp(b, tt) + Vector2(0, sin(tt * PI) * 26.0))
		draw_polyline(pts, Color(ink, 0.7), 1.4, true)
		# birds on the wire; more and blacker as the Row darkens (crows)
		var n := 2 + int(K.dk * 6.0)
		for j in n:
			var tt := 0.15 + j * 0.7 / maxf(1.0, n - 1)
			var p := a.lerp(b, tt) + Vector2(0, sin(tt * PI) * 26.0)
			var bc := Color("#9fb6d8").lerp(Color("#111015"), K.dk)
			K.ellipse(self, p + Vector2(0, -7), 7.0 + K.dk * 3.0, 6.0, bc, ink, 1.2, 2000 + i * 20 + j)
			draw_circle(p + Vector2(6, -12), 4.0 + K.dk, bc)
	for px in poles:
		K.line(self, Vector2(px, GROUND + 8), Vector2(px, GROUND - 310), K.c("trunk").darkened(0.2), 6.0, int(px) + 3)


func _chalk() -> void:
	# Bea's pavement drawings: sun, cat, then the carpet once she's shown it
	var y := FEET + 2
	var cols := [Color("#ff9fb6"), Color("#8fc7e8"), Color("#ffe08a")]
	K.circle(self, Vector2(2120, y), 12, Color(0, 0, 0, 0), cols[2].lerp(Color("#bbbbbb"), K.dk), 2.0, 2100)
	for i in 6:
		var a := TAU * i / 6
		K.line(self, Vector2(2120, y) + Vector2(cos(a), sin(a) * 0.4) * 16, Vector2(2120, y) + Vector2(cos(a), sin(a) * 0.4) * 24, cols[2].lerp(Color("#bbbbbb"), K.dk), 1.6, 2110 + i)
	K.ellipse(self, Vector2(2240, y), 14, 6, Color(0, 0, 0, 0), cols[0].lerp(Color("#bbbbbb"), K.dk), 2.0, 2120)
	if state.pieces.has("carpet"):
		K.rect(self, Rect2(2280, y - 8, 46, 10), Color(0, 0, 0, 0), Color("#f0f0f0"), 2.0, 2130)
		K.line(self, Vector2(2300, y - 8), Vector2(2304, y - 24), Color("#f0f0f0"), 2.0, 2131)
		K.ellipse(self, Vector2(2304, y - 28), 10, 3, Color(0, 0, 0, 0), Color("#ffe08a"), 2.0, 2132)


func _pond() -> void:
	var ink := K.c("ink")
	K.ellipse(self, Vector2(3150, FEET + 46), 170, 26, K.c("water"), ink, 2.0, 2200)
	for i in 7:
		var dx := 3060.0 + i * 26.0 + (0.0 if still else sin(t * 0.8 + i) * 6.0)
		var dc := Color("#ffffff").lerp(Color("#2a2a2a"), K.dk)
		var face := -1 if (K.dk > 0.8) else (1 if i % 2 else -1)
		K.ellipse(self, Vector2(dx, FEET + 42), 9, 5, dc, ink, 1.2, 2210 + i)
		draw_circle(Vector2(dx + face * 7, FEET + 35), 3.5, dc)
	# bench
	K.rect(self, Rect2(3180, FEET - 52, 90, 10), K.c("trunk"), ink, 2.0, 2230)
	K.rect(self, Rect2(3180, FEET - 34, 90, 8), K.c("trunk"), ink, 2.0, 2231)
	K.line(self, Vector2(3188, FEET - 26), Vector2(3188, FEET - 4), ink, 3.0, 2232)
	K.line(self, Vector2(3262, FEET - 26), Vector2(3262, FEET - 4), ink, 3.0, 2233)


func _people() -> void:
	for id in S.PEOPLE:
		if not S.present(id, state.truths):
			continue
		var x: float = S.person_x(id, state.day, state.truths.size())
		var face := 1 if ned_x > x else -1
		var bob := 0.0 if still else sin(t * 2.0 + x) * 1.5
		F.person(self, id, Vector2(x, FEET + bob * 0.2), 1.0, 0.0, face, {}, 3000 + int(x))
		if id == "constance":
			var dig: bool = state.truths.size() < 5 and not still
			F.dog(self, Vector2(x + face * 50.0, FEET), 1.0, face, t * 6.0 if dig else 0.0, Color("#e8c79a"), 3100)
		_marker(id, x, 150.0 * F.LOOK[id].h)
	for id in S.SPOTS:
		if state.spot_open(id) and id != "home":
			_marker(id, S.SPOTS[id].x, 120.0 if id != "board" else 150.0)
	if state.spot_open("home"):
		_marker("home", S.HOME_X, 230.0)
	if S.EVENTS.has(state.day):
		_marker("event", S.EVENTS[state.day].x, 170.0)


func _marker(id: String, x: float, h: float) -> void:
	var ink := K.c("ink")
	var top := Vector2(x, FEET - h - 12.0 + (0.0 if still else sin(t * 3.0 + x) * 3.0))
	if id == near:
		var label: String = S.label(id, state.day).name
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 20
		K.rect(self, Rect2(top + Vector2(-w * 0.5, -34), Vector2(w, 28)), K.c("paper"), ink, 1.8, int(x) + 50)
		K.text(self, font, top + Vector2(-w * 0.5 + 10, -14), label, 18, ink)
	elif not quiet and state.has_new(id) and id != "home":
		K.circle(self, top + Vector2(0, -12), 12, K.c("paper"), ink, 1.6, int(x) + 51, 10)
		K.text(self, font, top + Vector2(-4, -4), "!", 20, K.c("red"))
