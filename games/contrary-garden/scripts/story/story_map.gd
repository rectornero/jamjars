extends Control
## The Greenhorn Trials map (option A, "The Lane to the Bone Altar"): one tall painted hill climbed at night, the
## stages as iron medallions on a glowing lane, each rival beside their fence, the Bone Altar and the night sky
## at the top. Drag to scroll. Tap a stage to open its card. Art: assets/story/map_hill.jpg (a tall painting,
## 720 wide in canvas pixels) when the art desk has painted it; until then the night sky and the plot are stacked.

signal picked(id: String)

const VW := 720.0
const VH := 1280.0
const STEP := 150.0
const TOP_PAD := 520.0
const BOT_PAD := 300.0
const BONE := Color("#efe3d3")
const LILAC := Color("#c9a6dc")
const GOLD := Color("#f2c14e")
const MINT := Color("#a8e6cf")
const INK := Color("#0c0710")
const RIVAL_BUST := {"grimgor": "grimgor", "vex": "sister_vex", "kettlebrand": "kettlebrand", "mildew": "mother_mildew"}

var P                          # story_progress.gd
var puzzles_live := false      # set by story_screen once the battle can load a fixed puzzle board
var fonts := {}
var scroll := 0.0              # canvas y of the screen top within the map
var drag_from := -1.0
var drag_scroll := 0.0
var dragged := 0.0
var t := 0.0
var tex := {}
var reduce_motion := false
## With the painted hill (assets/story/map_hill.jpg, 720x2800 canvas px): the footpath traced by hand, bottom to top,
## and where each of the 19 stages sits on it (East Fence at the bottom, the Bone Altar at the top).
const HILL_H := 2800.0
const PATH := [Vector2(375, 2800), Vector2(375, 2783), Vector2(300, 2667), Vector2(283, 2600), Vector2(358, 2500), Vector2(417, 2400),
	Vector2(375, 2300), Vector2(317, 2217), Vector2(300, 2133), Vector2(283, 2000), Vector2(333, 1900), Vector2(267, 1800),
	Vector2(400, 1700), Vector2(483, 1567), Vector2(467, 1450), Vector2(300, 1333), Vector2(417, 1200), Vector2(300, 1100),
	Vector2(150, 1033), Vector2(167, 950), Vector2(250, 833), Vector2(383, 733), Vector2(317, 650), Vector2(383, 600),
	Vector2(367, 525), Vector2(360, 470)]
const NODE_Y := [2745, 2640, 2525, 2410, 2290, 2190, 2060, 1920, 1815, 1745, 1630, 1530, 1440, 1335, 1230, 1110, 990, 720, 480]

func setup(progress, f: Dictionary) -> void:
	P = progress
	fonts = f
	size = Vector2(VW, VH)
	mouse_filter = Control.MOUSE_FILTER_STOP

func hill() -> bool:
	return _tex("res://assets/story/map_hill.jpg") != null and P.stages.size() == NODE_Y.size()

func map_h() -> float:
	if hill():
		return HILL_H
	return TOP_PAD + BOT_PAD + STEP * maxi(1, P.stages.size() - 1)

## x of the painted footpath at canvas height y.
func path_x(y: float) -> float:
	for k in PATH.size() - 1:
		var a: Vector2 = PATH[k]
		var b: Vector2 = PATH[k + 1]
		if y <= a.y and y >= b.y:
			return lerpf(a.x, b.x, (a.y - y) / maxf(1.0, a.y - b.y))
	return VW / 2

func node_pos(i: int) -> Vector2:
	if hill():
		var yy: float = NODE_Y[i]
		return Vector2(path_x(yy), yy)
	var y := map_h() - BOT_PAD - i * STEP
	var x := VW / 2 + sin(i * 1.05 + 0.4) * 190.0
	return Vector2(x, y)

func focus_current() -> void:
	var cur: String = P.current()
	var i: int = P.index_of(cur) if cur != "" else P.stages.size() - 1
	scroll = clampf(node_pos(maxi(i, 0)).y - VH * 0.6, 0.0, map_h() - VH)

func _tex(p: String) -> Texture2D:
	if not tex.has(p):
		tex[p] = load(p) if ResourceLoader.exists(p) else null
	return tex[p]

func _process(dt: float) -> void:
	if visible:
		t += dt
		queue_redraw()

func _gui_input(e: InputEvent) -> void:
	var press := false
	var release := false
	var pos := Vector2.ZERO
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		press = e.pressed
		release = not e.pressed
		pos = e.position
	elif e is InputEventScreenTouch:
		press = e.pressed
		release = not e.pressed
		pos = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		scroll = clampf(scroll + (-90.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 90.0), 0.0, map_h() - VH)
		return
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and drag_from >= 0.0:
		dragged = maxf(dragged, absf(e.position.y - drag_from))
		scroll = clampf(drag_scroll - (e.position.y - drag_from), 0.0, map_h() - VH)
		return
	if press:
		drag_from = pos.y
		drag_scroll = scroll
		dragged = 0.0
	elif release and drag_from >= 0.0:
		drag_from = -1.0
		if dragged < 14.0:
			_tap(pos)

func _tap(p: Vector2) -> void:
	if puzzles_live:
		for i in P.stages.size():
			for pz in P.puzzles_after(P.stages[i].id):
				if p.distance_to(puzzle_pos(i) - Vector2(0, scroll)) < 46.0:
					picked.emit(pz.id)
					return
	for i in P.stages.size():
		var c := node_pos(i) - Vector2(0, scroll)
		var r := 62.0 if P.stages[i].get("boss", false) else 50.0
		if p.distance_to(c) < r + 14.0:
			picked.emit(P.stages[i].id)
			return

func _draw() -> void:
	var H := map_h()
	draw_set_transform(Vector2(0, -scroll), 0.0, Vector2.ONE)
	var hill := _tex("res://assets/story/map_hill.jpg")
	if hill != null:
		draw_texture_rect(hill, Rect2(0, 0, VW, H), false)
	else:
		_draw_fallback_bg(H)
	_draw_lane()
	_draw_acts()
	for i in P.stages.size():
		_draw_node(i)
	if puzzles_live:
		for i in P.stages.size():
			_draw_puzzle(i)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_fallback_bg(H: float) -> void:
	draw_rect(Rect2(0, 0, VW, H), Color("#120a16"))
	var sky := _tex("res://assets/story/bg/night_sky.jpg")
	if sky != null:
		draw_texture_rect(sky, Rect2(0, 0, VW, VH), false)
	# the hill: layered dark slopes, warmer near the fences at the bottom
	for k in 6:
		var y0 := VH * 0.72 + k * (H - VH * 0.72) / 6.0
		var col := Color("#2a1a34").lerp(Color("#1a1020"), k / 6.0)
		var pts := PackedVector2Array()
		for s in 13:
			var x := s * VW / 12.0
			pts.append(Vector2(x, y0 - 60.0 * sin(s * 0.7 + k) - (80.0 if k == 0 else 0.0) * sin(s * 0.26)))
		pts.append(Vector2(VW, H))
		pts.append(Vector2(0, H))
		draw_colored_polygon(pts, col)
	var plot := _tex("res://assets/quiet/ui/plot_night_portrait.jpg")
	if plot != null:
		draw_texture_rect(plot, Rect2(0, H - VH * 0.9, VW, VH * 0.9), false, Color(0.5, 0.45, 0.55, 0.85))
	# the Bone Altar on the summit
	var ap := Vector2(VW / 2, 300)
	for r in [150.0, 100.0, 60.0]:
		draw_circle(ap, r, Color(1, 0.95, 0.8, 0.07 + (0.02 if reduce_motion else 0.03 * sin(t * 1.5))))
	draw_colored_polygon(PackedVector2Array([ap + Vector2(-46, 50), ap + Vector2(-30, -10), ap + Vector2(0, -50), ap + Vector2(30, -10), ap + Vector2(46, 50)]), Color("#e6dccb"))

func _draw_lane() -> void:
	var n: int = P.stages.size()
	var cur: int = P.index_of(P.current())
	if hill():
		var reach: float = node_pos(cur).y if cur >= 0 else 0.0
		var y := HILL_H - 20.0
		var d := 0
		while y > float(NODE_Y[-1]):
			var p := Vector2(path_x(y), y)
			var done := y >= reach
			var pulse := 0.0 if reduce_motion else 0.25 * sin(t * 4.0 - d * 0.5)
			draw_circle(p, 6.0 if done else 4.5, Color(GOLD, 0.9 + pulse) if done else Color(BONE, 0.35))
			y -= 26.0
			d += 1
		if cur >= 0 and not reduce_motion:
			draw_arc(node_pos(cur), 70.0 + 6.0 * sin(t * 3.0), 0.0, TAU, 48, Color(MINT, 0.6), 4.0)
		return
	for i in n - 1:
		var a := node_pos(i)
		var b := node_pos(i + 1)
		var done: bool = P.is_cleared(P.stages[i].id)
		var mid := (a + b) / 2 + Vector2(sin(i * 2.3) * 60.0, 0)
		var dots := 9
		for d in dots:
			var u := (d + 0.5) / dots
			var p := a.lerp(mid, u).lerp(mid.lerp(b, u), u)
			var pulse := 0.0 if reduce_motion else 0.25 * sin(t * 4.0 - (i * dots + d) * 0.5)
			var col := Color(GOLD, 0.85 + pulse) if done else Color(LILAC, 0.25)
			draw_circle(p, 5.0 if done else 4.0, col)
	if cur >= 0 and not reduce_motion:
		var c := node_pos(cur)
		draw_arc(c, 70.0 + 6.0 * sin(t * 3.0), 0.0, TAU, 48, Color(MINT, 0.5), 4.0)

func _draw_acts() -> void:
	var seen := {}
	for i in P.stages.size():
		var s: Dictionary = P.stages[i]
		if seen.has(s.act):
			continue
		seen[s.act] = true
		var act := _act(s.act)
		var ids: Array = P.act_stages(s.act).map(func(x): return x.id)
		var mid_i: int = P.index_of(ids[ids.size() / 2])
		var np := node_pos(mid_i)
		var right := np.x < VW / 2
		var open: bool = P.is_open(ids[0])
		var rv: String = act.get("rival", "")
		if RIVAL_BUST.has(rv) and (open or not hill()):
			var bt := _tex("res://assets/battle/gardeners/%s.png" % RIVAL_BUST[rv])
			if bt != null:
				var w := 250.0
				var x := VW - w + 40.0 if right else -40.0
				var col := Color.WHITE if open else Color(0.3, 0.26, 0.34, 0.7)
				if right:
					draw_texture_rect(bt, Rect2(x, np.y - w * 0.75, w, w), false, col)
				else:
					draw_set_transform(Vector2(x * 2 + w, -scroll), 0.0, Vector2(-1, 1))
					draw_texture_rect(bt, Rect2(x, np.y - w * 0.75, w, w), false, col)
					draw_set_transform(Vector2(0, -scroll), 0.0, Vector2.ONE)
		# the fence sign
		var first := node_pos(P.index_of(ids[0]))
		var sp := Vector2(first.x + (110.0 if first.x < VW / 2 else -250.0), first.y + 40.0)
		var nm: String = str(act.get("name", s.act)).to_upper()
		var w2: float = fonts.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 28.0
		draw_set_transform(Vector2(sp.x, sp.y - scroll), -0.05, Vector2.ONE)
		draw_rect(Rect2(0, -26, w2, 40), Color("#2a1a12"))
		draw_rect(Rect2(0, -26, w2, 40), Color("#8a5a3a"), false, 2.0)
		draw_string(fonts.rocker, Vector2(14, 2), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(act.get("color", "#f2c14e")))
		draw_set_transform(Vector2(0, -scroll), 0.0, Vector2.ONE)

func _act(id: String) -> Dictionary:
	for a in P.campaign.get("acts", []):
		if a.id == id:
			return a
	return {}

func _draw_node(i: int) -> void:
	var s: Dictionary = P.stages[i]
	var c := node_pos(i)
	var boss: bool = s.get("boss", false)
	var r := (56.0 if boss else 44.0) * (0.86 if hill() else 1.0)
	var open: bool = P.is_open(s.id)
	var done: bool = P.is_cleared(s.id)
	var cur: bool = s.id == P.current()
	var act := _act(s.act)
	var ring := Color(act.get("color", "#c9a6dc")) if open else Color("#4a3a52")
	if cur:
		ring = MINT
	draw_circle(c + Vector2(0, 7), r, Color(0, 0, 0, 0.5))
	draw_circle(c, r, Color("#20142a"))
	draw_circle(c, r * 0.8, Color("#3a2448") if open else Color("#1a1020"))
	draw_arc(c, r, 0.0, TAU, 48, ring, 5.0 if boss else 4.0)
	if boss and open:
		for k in 8:
			var ang := k * TAU / 8.0
			draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(ang - 0.12) * r, c + Vector2.from_angle(ang) * (r + 16.0), c + Vector2.from_angle(ang + 0.12) * r]), ring)
	var label: String = {"duel": str(i), "lesson": "✎", "scene": "❦", "gauntlet": "☠"}.get(s.kind, str(i))
	if boss and s.kind == "duel":
		label = "☠"
	if not open:
		label = "✕"
	var fs := 34 if label.length() <= 2 else 26
	var f: Font = fonts.metal if label.is_valid_int() else fonts.body
	var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(c.x - w / 2, c.y + fs * 0.36), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, BONE if open else Color("#5a4a62"))
	# stars
	var goals: Array = s.get("stars", [])
	if goals.size() > 0 and open:
		var have: Array = P.stars_of(s.id)
		for k in goals.size():
			var on: bool = k < have.size() and have[k]
			_star(c + Vector2((k - (goals.size() - 1) / 2.0) * 30.0, r + 22.0), 13.0, GOLD if on else Color("#3a2c44"))
	# title
	if open:
		var tt: String = s.title
		var tw: float = fonts.rocker.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var tx: float = c.x + r + 14.0 if c.x < VW / 2 else c.x - r - 14.0 - tw
		draw_string_outline(fonts.rocker, Vector2(tx, c.y + 7), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, INK)
		draw_string(fonts.rocker, Vector2(tx, c.y + 7), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, BONE if not done else Color("#d8c8a8"))

## Optional puzzle beside its stage (Nero 15 Dec 00:04): a seed-packet tag on the side away from the title.
func puzzle_pos(i: int) -> Vector2:
	var c := node_pos(i)
	var dx := -118.0 if c.x < VW / 2 else 118.0
	return Vector2(clampf(c.x + dx, 46.0, VW - 46.0), c.y - 34.0)

func _draw_puzzle(i: int) -> void:
	var list: Array = P.puzzles_after(P.stages[i].id)
	if list.is_empty():
		return
	var pz: Dictionary = list[0]
	var c := puzzle_pos(i)
	var open: bool = P.is_open(pz.id)
	var col := GOLD if open else Color("#4a3a52")
	draw_line(node_pos(i), c, Color(col, 0.55), 3.0)
	var pts := PackedVector2Array([c + Vector2(-24, -30), c + Vector2(24, -30), c + Vector2(28, 26), c + Vector2(-28, 26)])
	draw_colored_polygon(PackedVector2Array([pts[0] + Vector2(0, 6), pts[1] + Vector2(0, 6), pts[2] + Vector2(0, 6), pts[3] + Vector2(0, 6)]), Color(0, 0, 0, 0.5))
	draw_colored_polygon(pts, Color("#3a2448") if open else Color("#1a1020"))
	pts.append(pts[0])
	draw_polyline(pts, col, 3.0)
	var label := "?" if open else "✕"
	var w: float = fonts.metal.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	draw_string(fonts.metal, Vector2(c.x - w / 2, c.y + 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, BONE if open else Color("#5a4a62"))
	if open:
		var have: Array = P.stars_of(pz.id)
		for k in 3:
			var on: bool = k < have.size() and have[k]
			_star(c + Vector2((k - 1) * 20.0, 42.0), 9.0, GOLD if on else Color("#3a2c44"))

func _star(p: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		pts.append(p + Vector2.from_angle(-PI / 2 + k * TAU / 10.0) * (r if k % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)
	if col == GOLD:
		draw_circle(p, r * 1.4, Color(GOLD, 0.12))
