extends Control
## A character's "life panel": their needs drawn as objects in their own corner of the Contrary.
## One script, drawing style picked by id. All code-drawn, no images.
##   setup(id, values, defs, gate)          the game's call; before add_child is fine
##   setup_full(id, needs_def, values, gate, fonts, reduced)
##   gate: {"open": bool, "lines": [[text, met], ...]}  or the older {"label": String, "needs": {key: min}}
##   Size: 520x360 draws one card with the gate as a strip; a tall size (height >= 480, e.g. 590x590)
##   scales the scene card to the width and puts the gate on its own card below ("What tonight needs").
##   set_values(values)            animates the change and floats "+8 rest"
##   default_needs(id) / default_gate(id)   static fallbacks
##   gate_met()
## Shared needs ("rest", "closeness") always look the same, and always sit on the right:
##   rest = a brass lamp beside a porthole whose moon waxes; closeness = two cups that slide together.

const W := 520.0
const H := 360.0

const NIGHT := Color("#22152f")
const PLUM := Color("#3a2450")
const PAPER := Color("#f5e9d4")
const INK := Color("#2b1d2e")
const ROSE := Color("#e46b8a")
const GOLD := Color("#e8b45a")
const LAMP := Color("#ffd9a0")
const AMBER := Color("#f2a65a")
const BLUSH := Color("#ff8fa3")
const WOOD := Color("#6b4430")
const BRASS := Color("#c9953f")
const STEEL := Color("#a9a6a8")
const WAX := Color("#9c2f4d")

const CHAR_COL := {"aria": Color("#c9a0dc"), "matilda": Color("#7fb49a"),
	"wilhelm": Color("#d98a5f"), "martin": Color("#a98bd6"), "clem": Color("#c0584a"),
	"delia": Color("#b5803e"), "charlotte": Color("#ec5d1c"), "mara": Color("#6f9a5c")}
const NAMES := {"aria": "Aria", "matilda": "Matilda", "wilhelm": "Wilhelm", "martin": "Martin", "clem": "Clem",
	"delia": "Delia", "charlotte": "Charlotte", "mara": "Mara"}
const PLACES := {"wilhelm": "the workbench, after hours", "martin": "the little chapel shelf",
	"matilda": "the duty desk", "aria": "the Summoning Hall counter", "clem": "the galley counter",
	"delia": "the Half-Batch, before dawn", "charlotte": "the spell room", "mara": "the training deck, after lights-out"}

const SCENE := Rect2(20, 58, 480, 200)
const BASE := 214.0        # top of the bench / shelf / desk / counter

var id := ""
var needs: Array = []      # display order: personal first, shared last
var target := {}
var shown := {}
var pop := {}              # key -> seconds since last change (for stamps, bell wobble)
var gate := {}
var reduced := false
var f_body: Font
var f_hand: Font
var f_title: Font
var floats: Array = []     # {text, pos, age}
var gate_anim := 0.0
var t := 0.0
var col := ROSE

const TOP_H := 318.0       # design height of the scene card when the gate has its own card below
const ALIAS := {"timeoff": "time_off", "hands": "useful_hands", "gentle": "small_things", "notes": "treaty_notes"}
## An unknown personal need borrows this character's spare in-world drawing (if no other need uses it).
const SPARE := {"wilhelm": "small_things", "martin": "doubt", "matilda": "off_duty", "aria": "seen", "clem": "places",
	"delia": "table"}
const KNOWN := ["rest", "closeness", "useful_hands", "small_things", "quiet", "doubt", "orders",
	"off_duty", "time_off", "seen", "treaty_notes", "flock", "kit", "intimacy", "board", "places", "batch", "table"]
var kinds := {}            # need key -> which drawing it uses
var big := false           # tall layout: scene card on top, gate card below
var _s := 1.0              # scale of the 520-wide design in the tall layout
var _org := Vector2.ZERO


func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	reduced = reduced or _scene_reduced()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


## Reduced motion, read from the running scene (main.gd has _reduced()).
func _scene_reduced() -> bool:
	if not is_inside_tree():
		return false
	var m = get_tree().current_scene
	if m != null and m.has_method("_reduced"):
		return bool(m._reduced())
	return false


# ---------------------------------------------------------------- API

## The game's call: p.setup(id, needs, defs, gate), then position/size, then add_child.
func setup(p_id: String, values: Dictionary, defs: Array, p_gate: Dictionary) -> void:
	custom_minimum_size = Vector2.ZERO     # the caller sets the size (590x590)
	setup_full(p_id, defs, values, p_gate, {}, false)


func setup_full(p_id: String, needs_def: Array, values: Dictionary, p_gate: Dictionary, fonts: Dictionary, p_reduced: bool) -> void:
	id = p_id
	reduced = p_reduced or _scene_reduced()
	gate = p_gate if p_gate != null else {}
	f_body = _font(fonts.get("body"), "res://assets/fonts/Nunito.ttf")
	f_hand = _font(fonts.get("hand"), "res://assets/fonts/Caveat.ttf")
	f_title = _font(fonts.get("title"), "res://assets/fonts/Cinzel.ttf")
	col = _char_color(id)
	var defs: Array = needs_def if not needs_def.is_empty() else default_needs(id)
	needs.clear()
	for d in defs:
		if not d.get("shared", false):
			needs.append(d)
	for d in defs:
		if d.get("shared", false):
			needs.append(d)
	target.clear()
	shown.clear()
	pop.clear()
	floats.clear()
	for d in needs:
		var k: String = d["key"]
		target[k] = clampf(float(values.get(k, 0)), 0.0, 100.0)
		shown[k] = target[k]
		pop[k] = 99.0
	# which drawing each need uses
	kinds.clear()
	var used := {}
	for d in needs:
		var k: String = d["key"]
		var kind: String = ALIAS.get(k, k)
		if KNOWN.has(kind):
			kinds[k] = kind
			used[kind] = true
	var spare: String = SPARE.get(id, "")
	for d in needs:
		var k: String = d["key"]
		if kinds.has(k):
			continue
		if spare != "" and not used.has(spare) and not d.get("shared", false):
			kinds[k] = spare
			used[spare] = true
		else:
			kinds[k] = "jar"
	gate_anim = 1.0 if gate_met() else 0.0
	set_process(true)
	queue_redraw()


func set_values(values: Dictionary) -> void:
	for k in values:
		if not target.has(k):
			continue
		var nv := clampf(float(values[k]), 0.0, 100.0)
		var diff := int(round(nv - float(target[k])))
		target[k] = nv
		if diff == 0:
			continue
		pop[k] = 0.0
		if reduced:
			shown[k] = nv
		var i := _index_of(k)
		var word := _float_word(k)
		floats.append({"text": "%s%d %s" % ["+" if diff > 0 else "", diff, word],
			"pos": Vector2(_slot_cx(i), SCENE.position.y + 30), "age": 0.0, "up": diff > 0})
	if reduced:
		gate_anim = 1.0 if gate_met() else 0.0
	queue_redraw()


func _truthy(v) -> bool:
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	return false


func _gate_new() -> bool:
	return gate.has("open") or gate.has("lines")


## The gate as a checklist: [[text, met], ...], at most 6.
func _gate_lines() -> Array:
	if gate.is_empty():
		return [["Whenever you're both ready", true]]
	var out: Array = []
	if _gate_new():
		var src = gate.get("lines", [])
		if src is Array:
			for ln in src:
				if out.size() >= 6:
					break
				if ln is Array and ln.size() >= 1:
					out.append([str(ln[0]), ln.size() > 1 and _truthy(ln[1])])
				elif ln is Dictionary:
					out.append([str(ln.get("text", "")), _truthy(ln.get("met", false))])
				else:
					out.append([str(ln), gate_met()])
		return out
	var req: Dictionary = gate.get("needs", {})
	for k in req:
		if out.size() >= 6:
			break
		var label := String(k).replace("_", " ").capitalize()
		for d in needs:
			if d["key"] == k:
				label = String(d.get("label", label))
		out.append(["%s, %d or more" % [label, int(req[k])], float(target.get(k, 0.0)) >= float(req[k])])
	return out


func gate_met() -> bool:
	if gate.is_empty():
		return true
	if _gate_new():
		return _truthy(gate.get("open", false))
	var req: Dictionary = gate.get("needs", {})
	for k in req:
		if float(target.get(k, 0.0)) < float(req[k]):
			return false
	return true


static func default_needs(p_id: String) -> Array:
	var personal := {
		"wilhelm": [{"key": "useful_hands", "label": "Useful hands", "shared": false},
			{"key": "small_things", "label": "Something small to make", "shared": false}],
		"martin": [{"key": "quiet", "label": "Quiet", "shared": false},
			{"key": "doubt", "label": "Room to doubt", "shared": false}],
		"matilda": [{"key": "orders", "label": "Orders done", "shared": false},
			{"key": "off_duty", "label": "Permission to stop", "shared": false}],
		"aria": [{"key": "time_off", "label": "Time off", "shared": false},
			{"key": "seen", "label": "Being seen, not just useful", "shared": false}],
		"clem": [{"key": "board", "label": "The board", "shared": false},
			{"key": "places", "label": "New places", "shared": false}],
		"delia": [{"key": "batch", "label": "The batch", "shared": false},
			{"key": "table", "label": "Rosa's table", "shared": false}],
		"charlotte": [{"key": "mana", "label": "A bit of mana", "shared": false},
			{"key": "flame", "label": "The small flame", "shared": false}],
		"mara": [{"key": "still", "label": "Still minutes", "shared": false},
			{"key": "letters", "label": "Letters to Nadir", "shared": false}],
	}
	var out: Array = personal.get(p_id, []).duplicate(true)
	out.append({"key": "rest", "label": "Rest", "shared": true})
	out.append({"key": "closeness", "label": "Closeness", "shared": true})
	return out


static func default_gate(p_id: String) -> Dictionary:
	match p_id:
		"wilhelm":
			return {"label": "When he's rested and close to you", "needs": {"rest": 60, "closeness": 70}}
		"martin":
			return {"label": "When the room is quiet and he feels close", "needs": {"quiet": 60, "closeness": 70}}
		"matilda":
			return {"label": "When her orders are done and she can stop", "needs": {"orders": 60, "off_duty": 50, "closeness": 65}}
		"aria":
			return {"label": "When she's truly taken the evening off", "needs": {"time_off": 60, "closeness": 65}}
		"clem":
			return {"label": "When the room's laughing and she's been somewhere new", "needs": {"board": 55, "places": 45, "closeness": 65}}
		"delia":
			return {"label": "When the batch is whole and the table's full", "needs": {"batch": 55, "table": 45, "closeness": 65}}
		"charlotte":
			return {"label": "When she's eaten something and the flame stays small", "needs": {"mana": 50, "flame": 45, "closeness": 65}}
		"mara":
			return {"label": "When she's sat still with you and written home", "needs": {"still": 55, "letters": 45, "closeness": 65}}
	return {"label": "When you're both rested and close", "needs": {"rest": 60, "closeness": 70}}


# ---------------------------------------------------------------- internals

func _font(v, fallback: String) -> Font:
	if v is Font:
		return v
	if v is String and ResourceLoader.exists(v):
		return load(v)
	if ResourceLoader.exists(fallback):
		return load(fallback)
	return ThemeDB.fallback_font


func _char_color(p_id: String) -> Color:
	if ResourceLoader.exists("res://scripts/data.gd"):
		var data = load("res://scripts/data.gd")
		var cast = data.get("CAST") if data != null else null
		if cast is Dictionary and cast.has(p_id) and cast[p_id].has("color"):
			return Color(cast[p_id]["color"])
	return CHAR_COL.get(p_id, ROSE)


func _index_of(k: String) -> int:
	for i in needs.size():
		if needs[i]["key"] == k:
			return i
	return 0


func _float_word(k: String) -> String:
	for d in needs:
		if d["key"] == k:
			var l: String = d.get("label", k)
			if l.length() <= 12:
				return l.to_lower()
	return k.replace("_", " ")


## Personal needs get a little more room than the shared ones (their labels run longer).
func _weight(i: int) -> float:
	return 0.85 if needs[i].get("shared", false) else 1.15


func _slot_w(i := 0) -> float:
	if needs.is_empty():
		return SCENE.size.x
	var tot := 0.0
	for j in needs.size():
		tot += _weight(j)
	return SCENE.size.x * _weight(clampi(i, 0, needs.size() - 1)) / tot


func _slot_x(i: int) -> float:
	var x := SCENE.position.x
	for j in i:
		x += _slot_w(j)
	return x


func _slot_cx(i: int) -> float:
	return _slot_x(i) + _slot_w(i) * 0.5


func _process(delta: float) -> void:
	t += delta
	for k in target:
		pop[k] = float(pop[k]) + delta
		if reduced:
			shown[k] = target[k]
		else:
			var s: float = shown[k]
			var g: float = target[k]
			shown[k] = move_toward(s, g, maxf(abs(g - s) * delta * 3.0, delta * 12.0))
	var gm := 1.0 if gate_met() else 0.0
	gate_anim = gm if reduced else move_toward(gate_anim, gm, delta * 1.5)
	for f in floats:
		f["age"] = float(f["age"]) + delta
	floats = floats.filter(func(f): return float(f["age"]) < 1.8)
	queue_redraw()


# ---------------------------------------------------------------- drawing helpers

func _reset() -> void:
	draw_set_transform(_org, 0.0, Vector2(_s, _s))


## Local transform in design units, on top of the card's own scale.
func _xf(p: Vector2, rot: float, sc: Vector2) -> void:
	draw_set_transform(_org + p * _s, rot, sc * _s)


## draw_string in design units; when the card is scaled the font size is scaled instead, so text stays crisp.
func _str(font: Font, pos: Vector2, s: String, align: HorizontalAlignment, w: float, fs: int, color: Color) -> void:
	if is_equal_approx(_s, 1.0):
		draw_string(font, pos, s, align, w, fs, color)
		return
	draw_set_transform(_org + pos * _s, 0.0, Vector2.ONE)
	draw_string(font, Vector2.ZERO, s, align, w * _s if w > 0.0 else w, int(round(fs * _s)), color)
	_reset()


func _ell(c: Vector2, rx: float, ry: float, ang := 0.0, n := 20) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(ang))
	return p


func _fill_ell(c: Vector2, rx: float, ry: float, color: Color, ang := 0.0) -> void:
	draw_colored_polygon(_ell(c, rx, ry, ang), color)


func _heart(c: Vector2, s: float, color: Color) -> void:
	var p := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		var x := 16.0 * pow(sin(a), 3)
		var y := -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))
		p.append(c + Vector2(x, y) * s / 16.0)
	draw_colored_polygon(p, color)


## Checklist mark: a filled rose heart when met, a thin outline when not.
func _heart_mark(c: Vector2, s: float, met: bool) -> void:
	if met:
		_heart(c, s, ROSE)
		return
	var p := PackedVector2Array()
	for i in 29:
		var a := TAU * i / 28.0
		var x := 16.0 * pow(sin(a), 3)
		var y := -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))
		p.append(c + Vector2(x, y) * s / 16.0)
	draw_polyline(p, Color(INK, 0.5), 1.3, true)


## Cuts a string to fit a width, ending in "..." when it had to.
func _fit_text(font: Font, s: String, fs: int, w: float) -> String:
	if font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= w:
		return s
	var out := s
	while out.length() > 1 and font.get_string_size(out + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		out = out.left(out.length() - 1)
	return out.strip_edges() + "..."


func _rect(r: Rect2, color: Color, radius := 0.0, border := 0.0, bcol := Color.TRANSPARENT) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(int(radius))
	if border > 0.0:
		sb.set_border_width_all(int(border))
		sb.border_color = bcol
	sb.anti_aliasing = true
	draw_style_box(sb, r)


func _ctext(font: Font, c: Vector2, s: String, fs: int, color: Color) -> void:
	_str(font, Vector2(c.x - 150, c.y), s, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, color)


func _fit_size(font: Font, s: String, fs: int, w: float, min_fs: int) -> int:
	var f := fs
	while f > min_fs and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x > w:
		f -= 1
	return f


func _wavy(a: Vector2, b: Vector2, color: Color, w := 1.2, amp := 1.2, seed := 0.0) -> void:
	var p := PackedVector2Array()
	var n := int(max(4.0, (b - a).length() / 4.0))
	for i in n + 1:
		var u := float(i) / n
		p.append(a.lerp(b, u) + Vector2(0, sin(u * 11.0 + seed) * amp))
	draw_polyline(p, color, w, true)


func _flame(base: Vector2, s: float, flick := true) -> void:
	if s <= 0.02:
		return
	var wob := 0.0
	if flick and not reduced:
		wob = sin(t * 9.0 + base.x) * 0.12 + sin(t * 23.0 + base.x * 0.3) * 0.06
	var h := 16.0 * s * (1.0 + wob)
	var w := 5.0 * s
	for g in 4:
		draw_circle(base + Vector2(0, -h * 0.4), (10.0 + g * 9.0) * s, Color(LAMP, 0.10 * (1.0 - g * 0.2)))
	var p := PackedVector2Array([base + Vector2(0, -h), base + Vector2(w, -h * 0.35), base + Vector2(w * 0.8, 0),
		base + Vector2(0, h * 0.12), base + Vector2(-w * 0.8, 0), base + Vector2(-w, -h * 0.35)])
	draw_colored_polygon(p, AMBER)
	var q := PackedVector2Array()
	for v in p:
		q.append(base + (v - base) * 0.55 + Vector2(0, h * 0.05))
	draw_colored_polygon(q, LAMP)


# ---------------------------------------------------------------- draw

func _draw() -> void:
	if id == "" and needs.is_empty():
		return
	big = size.y >= 480.0 and size.x >= 200.0
	_s = 1.0
	_org = Vector2.ZERO
	if big:
		_s = maxf(0.2, minf(size.x / W, (size.y - 170.0) / TOP_H))
		_org = Vector2((size.x - W * _s) * 0.5, 0.0)
	_reset()
	var ch := TOP_H if big else H
	# card: wood frame, paper inside, soft shadow
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.set_corner_radius_all(16)
	sb.set_border_width_all(7)
	sb.border_color = WOOD
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	draw_style_box(sb, Rect2(0, 0, W, ch))
	_rect(Rect2(10, 10, W - 20, ch - 20), Color(0, 0, 0, 0), 11, 1, Color(WOOD, 0.25))
	# header
	_str(f_title, Vector2(28, 44), String(NAMES.get(id, id.capitalize())).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	var nw := f_title.get_string_size(String(NAMES.get(id, id.capitalize())).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_line(Vector2(28, 50), Vector2(28 + nw, 50), col.darkened(0.15), 3.0, true)
	_str(f_hand, Vector2(W - 28 - 300, 44), String(PLACES.get(id, "their corner of the ship")),
		HORIZONTAL_ALIGNMENT_RIGHT, 300, 22, Color(INK, 0.72))
	# scene
	_backdrop()
	for i in needs.size():
		var k: String = needs[i]["key"]
		var v: float = float(shown.get(k, 0.0)) / 100.0
		_object(k, i, _slot_cx(i), v)
	_scene_frame()
	_labels()
	if not big:
		_gate()
	_floats()
	if big:
		_gate_card()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _scene_frame() -> void:
	var r := SCENE
	# soft inner vignette + frame
	for g in 3:
		_rect(r.grow(-g * 2.0), Color(0, 0, 0, 0), 10, 2, Color(0, 0, 0, 0.08 - g * 0.02))
	_rect(r, Color(0, 0, 0, 0), 10, 2, Color(WOOD, 0.85))
	# divider before shared needs: a little brass nail-line, the common thread
	var first_shared := -1
	for i in needs.size():
		if needs[i].get("shared", false):
			first_shared = i
			break
	if first_shared > 0:
		var x := _slot_x(first_shared)
		for y in range(int(SCENE.position.y + 10), int(SCENE.end.y - 8), 9):
			draw_line(Vector2(x, y), Vector2(x, y + 4), Color(GOLD, 0.45), 1.5)


func _backdrop() -> void:
	var r := SCENE
	var wall_r := Rect2(r.position, Vector2(r.size.x, BASE - r.position.y))
	var top_r := Rect2(Vector2(r.position.x, BASE), Vector2(r.size.x, r.end.y - BASE))
	match id:
		"wilhelm":
			_rect(r, Color("#c99c6c"), 10)
			for y in range(int(r.position.y + 10), int(BASE - 4), 14):
				for x in range(int(r.position.x + 10), int(r.end.x - 4), 14):
					draw_circle(Vector2(x, y), 1.7, Color("#7a5236", 0.55))
			_rect(top_r, Color("#7a4e33"), 0)
			_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#7a4e33"), 10)
			draw_line(Vector2(r.position.x, BASE), Vector2(r.end.x, BASE), Color("#a7744c"), 3.0)
			for gy in [BASE + 12, BASE + 24, BASE + 35]:
				_wavy(Vector2(r.position.x + 6, gy), Vector2(r.end.x - 6, gy), Color("#5e3a26", 0.6), 1.0, 1.5, gy)
			# shavings
			for j in 6:
				var sx := r.position.x + 40 + j * 71.0
				draw_arc(Vector2(sx, BASE + 4), 4, PI, TAU, 6, Color("#e8c79a", 0.9), 1.5)
		"martin":
			_rect(r, Color("#3d2a54"), 10)
			for row in 9:
				var y := r.position.y + 6 + row * 19.0
				if y > BASE - 4:
					break
				draw_line(Vector2(r.position.x + 4, y), Vector2(r.end.x - 4, y), Color(0, 0, 0, 0.18), 1.0)
				for x in range(int(r.position.x + (row % 2) * 22 + 10), int(r.end.x), 44):
					draw_line(Vector2(x, y), Vector2(x, y + 19), Color(0, 0, 0, 0.14), 1.0)
			# a small round window of night with a star
			var wc := Vector2(r.position.x + r.size.x * 0.5 - _slot_w() * 0.0, r.position.y + 26)
			wc.x = _slot_x(1) if needs.size() >= 2 else wc.x
			draw_circle(wc, 15, Color("#5c4378"))
			draw_circle(wc, 12, NIGHT)
			draw_line(wc + Vector2(-12, 0), wc + Vector2(12, 0), Color("#5c4378"), 2.0)
			draw_line(wc + Vector2(0, -12), wc + Vector2(0, 12), Color("#5c4378"), 2.0)
			draw_circle(wc + Vector2(5, -6), 1.2, LAMP)
			# shelf + lace altar cloth
			_rect(top_r, Color("#5a3826"), 0)
			_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#5a3826"), 10)
			draw_rect(Rect2(r.position.x, BASE - 2, r.size.x, 12), PAPER)
			var x0 := r.position.x
			while x0 < r.end.x - 4:
				draw_circle(Vector2(x0 + 6, BASE + 10), 6, PAPER)
				draw_circle(Vector2(x0 + 6, BASE + 10), 1.6, Color("#5a3826"))
				x0 += 12
			draw_line(Vector2(r.position.x, BASE - 2), Vector2(r.end.x, BASE - 2), Color(GOLD, 0.6), 1.5)
		"matilda":
			_rect(r, Color("#d8c7a8"), 10)
			# corkboard
			var cork := Rect2(r.position.x + 10, r.position.y + 8, r.size.x - 20, 66)
			_rect(cork, Color("#b8875a"), 4, 4, Color("#6b4430"))
			for j in 140:
				var px := cork.position.x + 6 + fposmod(j * 37.3, cork.size.x - 12)
				var py := cork.position.y + 6 + fposmod(j * 19.7, cork.size.y - 12)
				draw_circle(Vector2(px, py), 1.0, Color("#8e6138", 0.6))
			# desk with green leather inlay
			_rect(top_r, Color("#4f3a2c"), 0)
			_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#4f3a2c"), 10)
			draw_rect(Rect2(r.position.x + 14, BASE - 2, r.size.x - 28, 8), Color("#355e4c"))
			draw_line(Vector2(r.position.x + 14, BASE + 6), Vector2(r.end.x - 14, BASE + 6), Color(GOLD, 0.5), 1.0)
			draw_line(Vector2(r.position.x, BASE + 24), Vector2(r.end.x, BASE + 24), Color(0, 0, 0, 0.25), 1.0)
			for j in 3:
				var kx := r.position.x + r.size.x * (0.2 + j * 0.3)
				draw_circle(Vector2(kx, BASE + 32), 3, GOLD.darkened(0.2))
		"aria":
			var wall := PAPER.lerp(col, 0.32)
			_rect(r, wall, 10)
			for x in range(int(r.position.x + 12), int(r.end.x), 24):
				draw_line(Vector2(x, r.position.y + 4), Vector2(x, BASE), Color(col.darkened(0.3), 0.12), 6.0)
			# constellation dots on the wall
			var stars := [Vector2(0.08, 0.12), Vector2(0.15, 0.22), Vector2(0.23, 0.1), Vector2(0.9, 0.15), Vector2(0.84, 0.3), Vector2(0.95, 0.38)]
			for j in stars.size():
				var sp: Vector2 = r.position + stars[j] * r.size
				draw_circle(sp, 2.0, Color(GOLD, 0.8))
				if j % 3 != 2:
					var nx: Vector2 = r.position + stars[j + 1] * r.size
					draw_line(sp, nx, Color(GOLD, 0.35), 1.0)
			# counter: brass trim, wood front
			_rect(top_r, Color("#8a5a3c"), 0)
			_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#8a5a3c"), 10)
			draw_rect(Rect2(r.position.x, BASE - 3, r.size.x, 7), Color("#a8744e"))
			draw_line(Vector2(r.position.x, BASE + 4), Vector2(r.end.x, BASE + 4), GOLD, 2.0)
			for x in range(int(r.position.x + 22), int(r.end.x - 44), 60):
				_rect(Rect2(x, BASE + 12, 40, 28), Color(0, 0, 0, 0), 3, 1, Color("#6e4529"))
		"clem":
			# the back of a bar: dark panelling, a shelf of bottles, a brass rail along the counter
			_rect(r, Color("#4a2f26"), 10)
			for x in range(int(r.position.x + 8), int(r.end.x), 32):
				draw_line(Vector2(x, r.position.y + 4), Vector2(x, BASE - 2), Color(0, 0, 0, 0.18), 2.0)
			var sy := r.position.y + 30
			draw_rect(Rect2(r.position.x + 6, sy, r.size.x - 12, 5), Color("#7a5236"))
			for j in 14:
				var bx := r.position.x + 18 + j * 33.0
				var bh := 14.0 + float(j % 3) * 4.0
				var bc: Color = [Color("#3f6b4a"), Color("#8a3b2f"), Color("#c9953f"), Color("#5a4a7a")][j % 4]
				draw_rect(Rect2(bx - 4, sy - bh, 8, bh), Color(bc, 0.85))
				draw_rect(Rect2(bx - 1.5, sy - bh - 5, 3, 5), Color(bc.darkened(0.3), 0.85))
			_rect(top_r, Color("#6b4128"), 0)
			_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#6b4128"), 10)
			draw_rect(Rect2(r.position.x, BASE - 3, r.size.x, 7), Color("#8a5a3c"))
			draw_line(Vector2(r.position.x, BASE + 30), Vector2(r.end.x, BASE + 30), BRASS, 3.0)
		_:
			_rect(r, PAPER.darkened(0.08), 10)
			_rect(top_r, WOOD, 0)


func _object(k: String, i: int, cx: float, v: float) -> void:
	match String(kinds.get(k, ALIAS.get(k, k))):
		"rest": _o_rest(cx, v)
		"closeness": _o_close(cx, v)
		"intimacy": _o_hearts_jar(cx, v)
		"useful_hands": _o_tools(cx, v, k)
		"small_things": _o_flower(cx, v)
		"quiet": _o_candles(cx, v)
		"doubt": _o_book(cx, v)
		"flock": _o_book(cx, v, true)
		"kit": _o_kit(cx, v)
		"treaty_notes": _o_stack(cx, v)
		"orders": _o_ledger(cx, v, k)
		"off_duty": _o_jacket(cx, v)
		"time_off":
			if kinds.values().has("treaty_notes"):
				# the paperwork has its own need: time off is the sign, and a bell nobody rings
				_o_sign(cx, v)
				_o_bell(cx, 1.0 - v, k, true)
			else:
				_o_notes(cx, v)
		"seen": _o_bell(cx, v, k)
		"board": _o_board(cx, v)
		"places": _o_places(cx, v)
		_: _o_jar(cx, v)


# ---- shared: rest = lamp + porthole moon
func _o_rest(cx: float, v: float) -> void:
	var pc := Vector2(cx + 18, SCENE.position.y + 34)
	if id == "matilda":
		pc.y = SCENE.position.y + 40
	draw_circle(pc, 23, BRASS.darkened(0.25))
	draw_circle(pc, 20, BRASS)
	draw_circle(pc, 17, NIGHT)
	for j in 6:
		draw_circle(pc + Vector2(cos(j * 1.05), sin(j * 1.05)) * 18.5, 1.2, BRASS.darkened(0.4))
	draw_circle(pc + Vector2(-9, 8), 0.9, Color(LAMP, 0.6))
	draw_circle(pc + Vector2(8, 10), 0.7, Color(LAMP, 0.5))
	# moon waxes with rest
	var mc := pc + Vector2(-1, -1)
	draw_circle(mc, 9, Color(LAMP, 0.18))
	draw_circle(mc, 9, LAMP)
	draw_circle(mc + Vector2(-2.0 - 18.0 * v, -1.0 * (1.0 - v)), 9.5, NIGHT)
	draw_arc(mc, 9, 0, TAU, 24, Color(LAMP, 0.35), 1.0, true)
	# lamp on the surface
	var b := Vector2(cx - 18, BASE)
	for g in 5:
		draw_circle(b + Vector2(0, -30), (12.0 + g * 10.0) * (0.3 + v), Color(LAMP, 0.07 * v + 0.01))
	_fill_ell(b + Vector2(0, -2), 16, 4, BRASS.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([b + Vector2(-12, -3), b + Vector2(12, -3), b + Vector2(9, -16), b + Vector2(-9, -16)]), BRASS)
	_fill_ell(b + Vector2(0, -16), 9, 3, BRASS.lightened(0.2))
	draw_arc(b + Vector2(15, -9), 5, -PI * 0.5, PI * 0.5, 8, BRASS.darkened(0.2), 2.0, true)
	# glass chimney
	var gl := PackedVector2Array([b + Vector2(-6, -17), b + Vector2(6, -17), b + Vector2(9, -32), b + Vector2(5, -46), b + Vector2(-5, -46), b + Vector2(-9, -32)])
	draw_colored_polygon(gl, Color(LAMP, 0.25 + 0.45 * v))
	gl.append(gl[0])
	draw_polyline(gl, Color(PAPER, 0.8), 1.2, true)
	_flame(b + Vector2(0, -20), 0.25 + 0.75 * v)


# ---- shared: closeness = two cups sliding together
func _o_close(cx: float, v: float) -> void:
	var b := Vector2(cx, BASE)
	_fill_ell(b + Vector2(0, -1), 42, 5, Color(PAPER.darkened(0.15)))
	_fill_ell(b + Vector2(0, -2), 38, 4, PAPER)
	var gap := lerpf(28.0, 12.5, v)
	_cup(b + Vector2(-gap, -3), col, -1)
	_cup(b + Vector2(gap, -3), ROSE, 1)
	# steam: two wisps that lean in and become a heart
	var a := clampf(0.25 + v, 0.0, 1.0)
	for s: int in [-1, 1]:
		var p := PackedVector2Array()
		for j in 12:
			var u := j / 11.0
			var x := -s * gap * u * v * 0.9 + sin(u * 6.0 + t * (0.0 if reduced else 2.0) + s) * 3.0
			p.append(b + Vector2(s * gap + x, -26 - u * 40))
		draw_polyline(p, Color(PAPER, a * 0.8), 2.0, true)
	if v > 0.6:
		var hv := clampf((v - 0.6) / 0.25, 0.0, 1.0)
		_heart(b + Vector2(0, -78), 9.0 * hv, Color(BLUSH, hv))


func _cup(b: Vector2, c: Color, side: int) -> void:
	var a0 := -PI * 0.5 if side > 0 else PI * 0.5
	draw_arc(b + Vector2(side * 11, -12), 5, a0, a0 + PI, 10, c.darkened(0.25), 3.0, true)
	draw_colored_polygon(PackedVector2Array([b + Vector2(-11, -22), b + Vector2(11, -22), b + Vector2(8, 0), b + Vector2(-8, 0)]), c)
	draw_line(b + Vector2(-9, -16), b + Vector2(9, -16), Color(PAPER, 0.5), 2.0)
	_fill_ell(b + Vector2(0, -22), 11, 2.5, c.darkened(0.35))
	_fill_ell(b + Vector2(0, -21.5), 9, 1.8, Color("#c58a4a"))


# ---- wilhelm: pegboard tools (painted silhouettes when missing)
func _o_tools(cx: float, v: float, k: String) -> void:
	var spots := [Vector2(-38, 18), Vector2(0, 14), Vector2(38, 18), Vector2(-19, 88), Vector2(19, 88)]
	var pf := v * 5.0
	for j in 5:
		var o: Vector2 = Vector2(cx, SCENE.position.y) + spots[j]
		_tool(j, o, 0, 1.0)
		var f := clampf(pf - j, 0.0, 1.0)
		if f > 0.0:
			_tool(j, o + Vector2(0, -(1.0 - f) * 26.0), 1, f)
		draw_circle(o, 2.4, Color("#3b2a20"))
	# the belt: a strip of leather along the bottom
	var by := SCENE.position.y + 150
	draw_rect(Rect2(cx - 48, by, 96, 12), Color("#5b3b26"))
	draw_rect(Rect2(cx - 7, by - 1, 14, 14), Color(0, 0, 0, 0), false, 2.0)
	draw_line(Vector2(cx - 48, by + 2), Vector2(cx + 48, by + 2), Color("#8a5f3e"), 1.0)
	for x in [cx - 36, cx - 24, cx + 24, cx + 36]:
		draw_circle(Vector2(x, by + 6), 1.5, GOLD)


func _tool(kind: int, o: Vector2, mode: int, a: float) -> void:
	var sil := Color("#6a4630", 0.45)
	var metal := sil if mode == 0 else Color(STEEL, a)
	var wood := sil if mode == 0 else Color("#8b5a2b", a)
	var grip := sil if mode == 0 else Color(col.darkened(0.1), a)
	match kind:
		0:  # wrench
			draw_line(o + Vector2(0, 10), o + Vector2(0, 44), metal, 5.0)
			draw_arc(o + Vector2(0, 8), 6, PI * 0.15, PI * 1.85, 14, metal, 4.0)
			draw_arc(o + Vector2(0, 46), 4.5, 0, TAU, 14, metal, 3.0)
		1:  # hammer
			draw_line(o + Vector2(0, 8), o + Vector2(0, 50), wood, 5.0)
			draw_rect(Rect2(o + Vector2(-13, 3), Vector2(26, 9)), metal)
			draw_rect(Rect2(o + Vector2(10, 4), Vector2(5, 7)), metal)
		2:  # screwdriver
			draw_rect(Rect2(o + Vector2(-4.5, 4), Vector2(9, 20)), grip)
			draw_line(o + Vector2(0, 24), o + Vector2(0, 46), metal, 2.5)
			draw_line(o + Vector2(0, 46), o + Vector2(0, 49), metal, 1.5)
		3:  # pliers
			draw_line(o + Vector2(-3, 6), o + Vector2(3, 20), metal, 3.0)
			draw_line(o + Vector2(3, 6), o + Vector2(-3, 20), metal, 3.0)
			draw_line(o + Vector2(3, 20), o + Vector2(8, 46), grip, 4.0)
			draw_line(o + Vector2(-3, 20), o + Vector2(-8, 46), grip, 4.0)
			draw_circle(o + Vector2(0, 13), 2.5, metal)
		4:  # file
			draw_rect(Rect2(o + Vector2(-3.5, 6), Vector2(7, 30)), metal)
			draw_rect(Rect2(o + Vector2(-3, 36), Vector2(6, 13)), wood)
			if mode == 1:
				for y in range(10, 34, 4):
					draw_line(o + Vector2(-3, y), o + Vector2(3, y + 2), Color(0, 0, 0, 0.25 * a), 1.0)


# ---- wilhelm: brass flower that completes petal by petal
func _o_flower(cx: float, v: float) -> void:
	var b := Vector2(cx + 4, BASE)
	var head := b + Vector2(0, -86)
	var stem := PackedVector2Array()
	for j in 10:
		var u := j / 9.0
		stem.append(b.lerp(head, u) + Vector2(sin(u * 3.0) * 4.0, 0))
	draw_polyline(stem, BRASS.darkened(0.35), 3.0, true)
	_fill_ell(b + Vector2(-8, -34), 9, 3.5, BRASS.darkened(0.15), -0.5)
	_fill_ell(b + Vector2(9, -50), 8, 3, BRASS.darkened(0.15), 0.5)
	# wooden block it stands in
	draw_rect(Rect2(b + Vector2(-12, -8), Vector2(24, 8)), Color("#a06b44"))
	var pf := v * 8.0
	for j in 8:
		var ang := TAU * j / 8.0 - PI * 0.5
		var pc := head + Vector2(cos(ang), sin(ang)) * 12.0
		var outline := _ell(pc, 10, 5.5, ang, 16)
		outline.append(outline[0])
		draw_polyline(outline, Color(INK, 0.35), 1.0, true)
		var f := clampf(pf - j, 0.0, 1.0)
		if f > 0.0:
			var c := head + Vector2(cos(ang), sin(ang)) * (12.0 * f)
			_fill_ell(c, 10 * f, 5.5 * f, BRASS.lerp(GOLD, 0.35 + 0.1 * (j % 2)), ang)
			draw_line(head, c + Vector2(cos(ang), sin(ang)) * 7 * f, Color(BRASS.darkened(0.3), f), 1.0)
	draw_circle(head, 5.5, BRASS.darkened(0.3))
	draw_circle(head + Vector2(-1.5, -1.5), 2, GOLD.lightened(0.3))
	# offcuts still waiting to become petals
	var left := 8 - int(floor(pf))
	for j in left:
		var p := b + Vector2(-46 + (j % 4) * 9.0, -2 - (j / 4) * 5.0)
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(6, -1), p + Vector2(4, -4)]), BRASS.darkened(0.1))
	# the little pliers, lying on the bench
	var pp := b + Vector2(32, -3)
	draw_line(pp, pp + Vector2(18, -2), STEEL, 2.0)
	draw_line(pp, pp + Vector2(18, 2), STEEL, 2.0)
	draw_line(pp + Vector2(18, -2), pp + Vector2(26, -1), STEEL.darkened(0.2), 1.5)


# ---- martin: candles whose height and flame are the value
func _o_candles(cx: float, v: float) -> void:
	var xs := [-30.0, 0.0, 28.0]
	var hmax := [64.0, 96.0, 50.0]
	for j in 3:
		var b := Vector2(cx + xs[j], BASE)
		var h: float = 8.0 + (hmax[j] - 8.0) * v
		_fill_ell(b + Vector2(0, -2), 13, 3.5, BRASS.darkened(0.2))
		var body := Rect2(b + Vector2(-7, -h - 3), Vector2(14, h))
		draw_rect(body, Color("#f3e6c8"))
		draw_rect(Rect2(body.position + Vector2(9, 0), Vector2(5, h)), Color("#e2cfa8"))
		_fill_ell(body.position + Vector2(7, 0), 7, 2, Color("#fff5df"))
		draw_colored_polygon(PackedVector2Array([body.position + Vector2(1, 0), body.position + Vector2(5, 0),
			body.position + Vector2(4, 9 + j * 2), body.position + Vector2(2, 11 + j * 2)]), Color("#fff5df"))
		var top := body.position + Vector2(7, 0)
		draw_line(top, top + Vector2(0, -5), INK, 1.5)
		var lit := clampf(v * 3.0 - j * 0.6, 0.0, 1.0)
		if lit > 0.0:
			_flame(top + Vector2(0, -4), (0.45 + 0.6 * v) * lit)
		else:
			draw_line(top + Vector2(0, -6), top + Vector2(3, -16), Color(PAPER, 0.35), 1.2)


# ---- martin: prayer book; room to doubt = question marks in the margin
func _o_book(cx: float, v: float, cared := false) -> void:
	var c := Vector2(cx, BASE - 44)
	# lectern
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 20), c + Vector2(6, 20), c + Vector2(9, 44), c + Vector2(-9, 44)]), Color("#5a3826"))
	draw_line(c + Vector2(-44, 24), c + Vector2(44, 18), Color("#5a3826"), 4.0)
	# cover
	draw_colored_polygon(PackedVector2Array([c + Vector2(-48, -26), c + Vector2(0, -20), c + Vector2(48, -26), c + Vector2(48, 22), c + Vector2(0, 26), c + Vector2(-48, 22)]), Color("#6d2440"))
	for s: int in [-1, 1]:
		var pg := PackedVector2Array()
		for j in 9:
			var u := j / 8.0
			pg.append(c + Vector2(s * (2 + u * 42), -22 - sin(u * PI) * 4.0 - u * 2))
		for j in 9:
			var u := 1.0 - j / 8.0
			pg.append(c + Vector2(s * (2 + u * 42), 20 + (1.0 - u) * 0.0 - sin(u * PI) * 2.0))
		draw_colored_polygon(pg, PAPER.lightened(0.3))
		for ln in 5:
			var y := -14 + ln * 7.0
			_wavy(c + Vector2(s * 8, y), c + Vector2(s * (8 + 26 - (ln % 2) * 6), y), Color(INK, 0.45), 1.0, 0.5, ln + s)
	draw_line(c + Vector2(0, -20), c + Vector2(0, 22), Color(INK, 0.3), 1.0)
	# pages lifting / turning as doubt is allowed
	var turning := int(round(v * 3.0))
	for j in turning:
		var lift := 0.35 + j * 0.22
		var pg2 := PackedVector2Array()
		for q in 10:
			var u := q / 9.0
			pg2.append(c + Vector2(u * 40 * cos(lift), -22 - u * 40 * sin(lift) * 0.6 - sin(u * PI) * 3))
		draw_polyline(pg2, Color(INK, 0.35), 1.0, true)
	# ribbon
	draw_line(c + Vector2(2, 24), c + Vector2(5, 40), ROSE, 2.5)
	# margin questions
	var spots := [Vector2(-52, -34), Vector2(50, -40), Vector2(-40, -56), Vector2(34, -62), Vector2(-4, -70)]
	var q := v * 5.0
	for j in 5:
		var f := clampf(q - j, 0.0, 1.0)
		if f <= 0.0:
			continue
		var p: Vector2 = c + spots[j]
		_xf(p, (j % 2 - 0.5) * 0.4, Vector2.ONE * (0.6 + 0.4 * f))
		if cared:
			_heart(Vector2.ZERO, 7.0, Color(GOLD, f))  # his people, looked after
		else:
			draw_string(f_hand, Vector2(-6, 8), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(BLUSH, f))
		_reset()


# ---- matilda: pinned orders + ledger lines stamped DONE
func _o_ledger(cx: float, v: float, k: String) -> void:
	var pf := v * 5.0
	var top := SCENE.position.y + 18
	for j in 5:
		var p := Vector2(cx - 44 + j * 22.0, top + (j % 2) * 6.0)
		var gone := clampf(pf - j, 0.0, 1.0)
		if gone < 1.0:
			var a := 1.0 - gone
			_xf(p + Vector2(0, gone * 18.0), (j - 2) * 0.08 + gone * 0.6, Vector2.ONE)
			draw_rect(Rect2(-10, 0, 20, 26), Color(PAPER, a))
			for ln in 3:
				draw_line(Vector2(-6, 8 + ln * 5), Vector2(6 - ln * 2, 8 + ln * 5), Color(INK, 0.5 * a), 1.0)
			draw_rect(Rect2(-10, 0, 20, 4), Color(ROSE, 0.7 * a))
			_reset()
			draw_circle(p + Vector2(0, 2), 2.5, Color(ROSE.darkened(0.2), a))
		else:
			draw_circle(p + Vector2(0, 2), 1.0, Color(0, 0, 0, 0.45))
	# ledger, propped open on the desk
	var r := Rect2(cx - 50, BASE - 90, 100, 84)
	draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 6)), Color("#2f4a3e"))
	draw_rect(r, PAPER.lightened(0.25))
	draw_line(r.position + Vector2(14, 0), r.position + Vector2(14, r.size.y), Color(ROSE, 0.6), 1.0)
	for j in 5:
		var y := r.position.y + 14 + j * 15.0
		draw_line(Vector2(r.position.x + 2, y + 4), Vector2(r.end.x - 2, y + 4), Color("#8fb3c7", 0.6), 1.0)
		_wavy(Vector2(r.position.x + 18, y), Vector2(r.position.x + 52 - (j % 3) * 6, y), Color(INK, 0.7), 1.1, 1.0, j)
		var f := clampf(pf - j, 0.0, 1.0)
		if f > 0.0:
			var popf := 1.0
			if not reduced and float(pop.get(k, 99.0)) < 0.6 and pf - j < 1.0 + 0.2:
				popf = 1.0 + (1.0 - f) * 0.5
			_xf(Vector2(r.end.x - 22, y - 2), -0.12 + (j % 2) * 0.06, Vector2.ONE * popf)
			_rect(Rect2(-17, -7, 34, 13), Color(ROSE.darkened(0.15), 0.12 * f), 2, 2, Color(ROSE.darkened(0.15), 0.9 * f))
			draw_string(f_body, Vector2(-17, 3.5), "DONE", HORIZONTAL_ALIGNMENT_CENTER, 34, 10, Color(ROSE.darkened(0.2), f))
			_reset()
	# the stamp itself, waiting
	var sp := Vector2(cx + 50, BASE - 4)
	draw_rect(Rect2(sp + Vector2(-6, -6), Vector2(12, 6)), ROSE.darkened(0.3))
	draw_rect(Rect2(sp + Vector2(-2, -16), Vector2(4, 10)), Color("#4f3a2c"))
	draw_circle(sp + Vector2(0, -18), 4, Color("#6b4430"))


# ---- matilda: the uniform jacket goes from its hook to the back of the chair
func _o_jacket(cx: float, v: float) -> void:
	var hook := Vector2(cx - 30, SCENE.position.y + 90)
	draw_circle(hook, 3, BRASS)
	draw_line(hook, hook + Vector2(0, 6), BRASS, 2.0)
	# chair
	var cb := Vector2(cx + 22, BASE)
	var wood := Color("#7a4e33")
	draw_line(cb + Vector2(-16, 0), cb + Vector2(-16, -38), wood, 4.0)
	draw_line(cb + Vector2(16, 0), cb + Vector2(16, -38), wood, 4.0)
	draw_line(cb + Vector2(16, -38), cb + Vector2(18, -92), wood, 4.0)
	draw_line(cb + Vector2(-16, -36), cb + Vector2(-14, -92), Color(wood, 0.0), 1.0)
	draw_rect(Rect2(cb + Vector2(-20, -42), Vector2(40, 6)), wood.lightened(0.1))
	draw_line(cb + Vector2(18, -92), cb + Vector2(-2, -92), wood, 5.0)
	draw_line(cb + Vector2(17, -66), cb + Vector2(0, -66), wood, 3.0)
	# jacket
	var e := smoothstep(0.0, 1.0, v)
	var anchor := hook.lerp(cb + Vector2(8, -92), e)
	var rot := lerpf(0.0, -0.18, e)
	var jc := col.darkened(0.55)
	_xf(anchor, rot, Vector2.ONE)
	if e < 0.5:
		draw_line(Vector2(-14, 6), Vector2(0, 0), Color(BRASS, 1.0 - e * 2.0), 1.5)
		draw_line(Vector2(14, 6), Vector2(0, 0), Color(BRASS, 1.0 - e * 2.0), 1.5)
	var body := PackedVector2Array([Vector2(-17, 6), Vector2(-6, 2), Vector2(6, 2), Vector2(17, 6), Vector2(19, 30),
		Vector2(16, 58), Vector2(-16, 58), Vector2(-19, 30)])
	draw_colored_polygon(body, jc)
	draw_colored_polygon(PackedVector2Array([Vector2(-6, 2), Vector2(0, 18), Vector2(6, 2)]), Color("#e9dcc4"))
	draw_line(Vector2(0, 18), Vector2(0, 58), jc.darkened(0.3), 1.0)
	for by in [24, 34, 44]:
		draw_circle(Vector2(3, by), 1.8, GOLD)
	draw_rect(Rect2(-19, 4, 9, 3), GOLD)
	draw_rect(Rect2(10, 4, 9, 3), GOLD)
	draw_rect(Rect2(-17, 50, 34, 3), Color(ROSE.darkened(0.3), 0.9))
	_reset()
	if v >= 0.5:
		_str(f_hand, Vector2(cx - 50, SCENE.position.y + 118), "off duty", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(INK, clampf((v - 0.5) * 4.0, 0.0, 0.8)))


# ---- aria: treaty notes shrink as time off rises; the sign finally turns
func _o_notes(cx: float, v: float) -> void:
	_o_sign(cx, v)
	_o_stack(cx, v)


func _o_sign(cx: float, v: float) -> void:
	var nail := Vector2(cx, SCENE.position.y + 12)
	var flip := smoothstep(0.0, 1.0, clampf((v - 0.45) / 0.25, 0.0, 1.0))
	var sx := absf(cos(flip * PI))
	var sc := nail + Vector2(0, 40)
	draw_line(nail, sc + Vector2(-30 * maxf(sx, 0.15), -12), Color(INK, 0.6), 1.2, true)
	draw_line(nail, sc + Vector2(30 * maxf(sx, 0.15), -12), Color(INK, 0.6), 1.2, true)
	draw_circle(nail, 2.5, BRASS)
	var closed := flip >= 0.5
	_xf(sc, 0.0, Vector2(maxf(sx, 0.04), 1.0))
	_rect(Rect2(-38, -13, 76, 27), ROSE.darkened(0.1) if closed else Color("#4f8a6a"), 5, 2, PAPER)
	draw_string(f_title, Vector2(-38, 6), "CLOSED" if closed else "OPEN", HORIZONTAL_ALIGNMENT_CENTER, 76, 14, PAPER)
	_reset()


## The pile of treaty notes: tall when she is behind, nearly gone when she is caught up.
func _o_stack(cx: float, v: float) -> void:
	var n := int(round(lerpf(14.0, 1.0, v)))
	var b := Vector2(cx - 4, BASE - 3)
	for j in n:
		var jx := sin(j * 2.3) * 3.0
		draw_rect(Rect2(b + Vector2(-32 + jx, -(j + 1) * 4.0), Vector2(62, 4)), PAPER if j % 2 == 0 else PAPER.darkened(0.06))
		draw_line(b + Vector2(-32 + jx, -(j + 1) * 4.0), b + Vector2(30 + jx, -(j + 1) * 4.0), Color(INK, 0.25), 1.0)
	var tp := b + Vector2(sin((n - 1) * 2.3) * 3.0, -n * 4.0)
	draw_colored_polygon(PackedVector2Array([tp + Vector2(-32, 0), tp + Vector2(30, 0), tp + Vector2(24, -12), tp + Vector2(-26, -12)]), PAPER.lightened(0.3))
	for ln in 2:
		_wavy(tp + Vector2(-20, -8 + ln * 4), tp + Vector2(10 - ln * 8, -8 + ln * 4), Color(INK, 0.5), 1.0, 0.4, ln)
	draw_circle(tp + Vector2(18, -5), 3, WAX)
	# quill in an inkpot
	var ip := Vector2(cx + 42, BASE - 3)
	draw_rect(Rect2(ip + Vector2(-7, -10), Vector2(14, 10)), INK)
	draw_line(ip + Vector2(0, -10), ip + Vector2(10, -40), PAPER, 2.0, true)
	draw_line(ip + Vector2(4, -22), ip + Vector2(11, -40), Color(col, 0.9), 4.0, true)


# ---- aria: the bell rings and a thank-you note appears for her
func _o_bell(cx: float, v: float, k: String, plain := false) -> void:
	var b := Vector2(cx - 10, BASE - 3)
	var wob := 0.0
	var pt := float(pop.get(k, 99.0))
	if not reduced and pt < 1.0:
		wob = sin(pt * 30.0) * 0.18 * (1.0 - pt)
	_fill_ell(b, 22, 4, Color("#5b3b26"))
	_xf(b + Vector2(0, -4), wob, Vector2.ONE)
	var dome := PackedVector2Array()
	for j in 17:
		var a := PI + PI * j / 16.0
		dome.append(Vector2(cos(a) * 18, sin(a) * 17))
	draw_colored_polygon(dome, GOLD)
	draw_line(Vector2(-19, 0), Vector2(19, 0), BRASS.darkened(0.2), 3.0)
	draw_arc(Vector2(-4, -6), 9, PI * 1.1, PI * 1.45, 6, Color(PAPER, 0.7), 2.5)
	draw_line(Vector2(0, -17), Vector2(0, -22), BRASS.darkened(0.3), 2.0)
	_fill_ell(Vector2(0, -23), 5, 2, BRASS.darkened(0.2))
	_reset()
	var rings := int(floor(v * 4.0 + 0.001))
	for j in rings:
		var rr := 26.0 + j * 8.0
		var a := 0.75 - j * 0.15
		draw_arc(b + Vector2(0, -12), rr, PI * 1.12, PI * 1.38, 8, Color(col.darkened(0.25), a), 2.0, true)
		draw_arc(b + Vector2(0, -12), rr, PI * 1.62, PI * 1.88, 8, Color(col.darkened(0.25), a), 2.0, true)
	# a note left for her
	var na := 0.0 if plain else clampf((v - 0.35) * 3.0, 0.0, 1.0)
	if na > 0.0:
		_xf(b + Vector2(42, -18), 0.12, Vector2.ONE)
		draw_rect(Rect2(-18, -14, 36, 26), Color(PAPER.lightened(0.3), na))
		draw_rect(Rect2(-18, -14, 36, 26), Color(INK, 0.3 * na), false, 1.0)
		draw_string(f_hand, Vector2(-18, 0), "thank you,", HORIZONTAL_ALIGNMENT_CENTER, 36, 11, Color(INK, na))
		draw_string(f_hand, Vector2(-18, 9), "Aria", HORIZONTAL_ALIGNMENT_CENTER, 36, 12, Color(ROSE.darkened(0.1), na))
		_reset()
	# name plate on the counter front: lit when she is seen
	var plate := Rect2(cx - 26, BASE + 16, 52, 16)
	var pv := 0.5 if plain else v
	_rect(plate, BRASS.darkened(0.35).lerp(GOLD, pv), 3)
	_str(f_title, plate.position + Vector2(0, 12), "ARIA", HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 11, Color(INK, 0.35 + 0.6 * pv))


# ---- matilda: kit in order. Picks slide home into their roll, boots stand by the door.
func _o_kit(cx: float, v: float) -> void:
	var b := Vector2(cx, BASE - 3)
	var roll := Rect2(b + Vector2(-46, -66), Vector2(54, 32))
	_rect(roll, Color("#8a7a5c"), 3, 1.5, Color("#5b4a34"))
	draw_line(roll.position + Vector2(4, 8), roll.position + Vector2(50, 8), Color("#5b4a34"), 2.0)
	var home := int(round(v * 5.0))
	for j in 5:
		var x := roll.position.x + 8.0 + j * 9.5
		if j < home:
			draw_line(Vector2(x, roll.position.y + 4), Vector2(x, roll.position.y + 26), STEEL, 2.0, true)
			draw_circle(Vector2(x, roll.position.y + 26), 1.7, STEEL)
		else:
			# still loose on the desk
			var lp := b + Vector2(-42 + j * 10.0, -4.0 - float(j % 2) * 3.0)
			draw_line(lp, lp + Vector2(15, -3.0 + float(j % 3) * 3.0), STEEL, 2.0, true)
	# boots: toppled when the kit is in pieces, upright and side by side when it is ready
	var up := smoothstep(0.35, 0.75, v)
	for sdx in 2:
		var o := b + Vector2(24 + sdx * 19, 0)
		var ang := (1.0 - up) * (1.25 if sdx == 0 else -0.45)
		_xf(o, ang, Vector2.ONE)
		draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(11, 0), Vector2(11, -6), Vector2(4, -9), Vector2(3, -30), Vector2(-7, -30)]), Color("#3b2a22"))
		draw_line(Vector2(-7, -24), Vector2(3, -24), Color(GOLD, 0.85), 1.5)
		draw_line(Vector2(-7, -1), Vector2(11, -1), Color("#1f1512"), 2.0)
		_reset()


# ---- clem: the chalkboard. Tally marks go up in fives as the room laughs again.
func _o_board(cx: float, v: float) -> void:
	var b := Rect2(cx - 50, SCENE.position.y + 44, 100, 82)
	_rect(b.grow(4), WOOD, 3)
	_rect(b, Color("#2f3a34"), 2)
	draw_string(f_hand, b.position + Vector2(8, 18), "jokes", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#eef0e6", 0.9))
	var n := int(round(v * 15.0))
	for j in n:
		var grp := j / 5
		var inn := j % 5
		var o := b.position + Vector2(10 + (grp % 3) * 30.0, 30 + (grp / 3) * 26.0)
		if inn < 4:
			draw_line(o + Vector2(inn * 5.0, 0), o + Vector2(inn * 5.0 + 1, 18), Color("#eef0e6"), 2.0)
		else:
			draw_line(o + Vector2(-2, 14), o + Vector2(19, 4), Color("#eef0e6"), 2.0)
	# a stub of chalk on the ledge, and a mug that fills as the room wakes up
	draw_rect(Rect2(b.position.x + 64, b.end.y + 2, 14, 4), Color("#eef0e6"))
	var m := Vector2(cx + 2, BASE - 3)
	draw_rect(Rect2(m + Vector2(-9, -20), Vector2(18, 20)), Color(PAPER, 0.35))
	draw_rect(Rect2(m + Vector2(-9, -20 * v), Vector2(18, 20 * v)), Color("#d9922e"))
	draw_rect(Rect2(m + Vector2(-9, -20), Vector2(18, 20)), Color(PAPER, 0.9), false, 1.5)
	draw_arc(m + Vector2(11, -10), 5, -PI * 0.5, PI * 0.5, 8, Color(PAPER, 0.9), 2.0, true)


# ---- clem: a map pinned to the wall. Pins and a dotted route appear as she goes somewhere new.
func _o_places(cx: float, v: float) -> void:
	var m := Rect2(cx - 52, SCENE.position.y + 42, 104, 74)
	_rect(m, Color("#e9d9b4"), 3, 1.5, Color("#8a6a44"))
	_wavy(m.position + Vector2(8, 52), m.position + Vector2(96, 46), Color("#6f9fb0", 0.8), 1.5, 2.0, 3.0)
	draw_circle(m.position + Vector2(18, 58), 4, Color("#8a3b2f"))   # home: The Long Sit
	var pins := [Vector2(38, 22), Vector2(60, 40), Vector2(84, 18), Vector2(72, 60), Vector2(92, 36)]
	var n := int(round(v * pins.size()))
	var prev := m.position + Vector2(18, 58)
	for j in n:
		var p: Vector2 = m.position + pins[j]
		var seg := prev.distance_to(p)
		var dots := int(seg / 6.0)
		for d in dots:
			draw_circle(prev.lerp(p, float(d) / maxf(1.0, float(dots))), 1.0, Color(INK, 0.6))
		draw_circle(p, 3.5, col)
		draw_circle(p, 1.4, PAPER)
		prev = p
	draw_circle(m.position + Vector2(52, 2), 3, BRASS)


# ---- fallback for any other need: a jar on the shelf, filling
func _o_jar(cx: float, v: float) -> void:
	var r := Rect2(cx - 20, BASE - 56, 40, 54)
	draw_rect(Rect2(r.position.x, r.end.y - r.size.y * v * 0.9, r.size.x, r.size.y * v * 0.9), ROSE.darkened(0.1))
	_rect(r, Color(PAPER, 0.25), 6, 2, Color(PAPER, 0.9))
	draw_rect(Rect2(r.position + Vector2(-3, -8), Vector2(46, 9)), col.darkened(0.2))


# ---- shared: intimacy = a jar of kept hearts with a ribbon, the same on every shelf
func _o_hearts_jar(cx: float, v: float) -> void:
	var r := Rect2(cx - 19, BASE - 52, 38, 50)
	if v > 0.05:
		_fill_ell(r.get_center() + Vector2(0, 4), 30.0, 32.0, Color(BLUSH, 0.10 + 0.16 * v))
	_rect(r, Color(PAPER, 0.22), 7, 2, Color(PAPER, 0.9))
	# hearts settle in from the bottom, two to a row
	var n := int(round(v * 8.0))
	for j in n:
		var row := j / 2
		var side := -1.0 if j % 2 == 0 else 1.0
		var hp := Vector2(cx + side * 8.0 + sin(j * 1.7) * 1.5, r.end.y - 8.0 - row * 10.5)
		var bob := 0.0 if reduced else sin(t * 1.6 + j) * 0.6
		_heart(hp + Vector2(0, bob), 6.0, ROSE if j % 3 != 0 else BLUSH)
	# lid and ribbon
	draw_rect(Rect2(r.position + Vector2(-3, -8), Vector2(44, 9)), col.darkened(0.2))
	draw_line(r.position + Vector2(-2, 3), r.position + Vector2(40, 3), ROSE, 2.0)
	_heart(Vector2(cx, r.position.y + 4), 5.0, ROSE.darkened(0.1))
	draw_arc(Vector2(r.position.x + 9, r.position.y + 18), 10.0, PI * 1.05, PI * 1.45, 6, Color(PAPER, 0.7), 2.0)


# ---------------------------------------------------------------- labels, gate, floats

func _labels() -> void:
	for i in needs.size():
		var sw := _slot_w(i)
		var d: Dictionary = needs[i]
		var k: String = d["key"]
		var cx := _slot_cx(i)
		var label: String = d.get("label", k)
		var fs := _fit_size(f_hand, label, 22, sw - 8, 15)
		var shared: bool = d.get("shared", false)
		var num := str(int(round(float(target.get(k, 0.0)))))
		var nfs := 13
		var nw := f_body.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x
		var chip := Rect2(cx - nw * 0.5 - 8, SCENE.end.y + 29, nw + 16, 17)
		if fs < 19 and label.contains(" "):
			# two lines; the number sits beside the second
			var words := label.split(" ")
			var cut := int(ceil(words.size() / 2.0))
			var l1 := " ".join(words.slice(0, cut))
			var l2 := " ".join(words.slice(cut))
			fs = mini(_fit_size(f_hand, l1, 20, sw - 6, 14), _fit_size(f_hand, l2, 20, sw - nw - 26, 14))
			var w2 := f_hand.get_string_size(l2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			_ctext(f_hand, Vector2(cx, SCENE.end.y + 19), l1, fs, INK)
			_ctext(f_hand, Vector2(cx - (nw + 20) * 0.5, SCENE.end.y + 37), l2, fs, INK)
			chip.position = Vector2(cx - (nw + 20) * 0.5 + w2 * 0.5 + 4, SCENE.end.y + 24)
		else:
			_ctext(f_hand, Vector2(cx, SCENE.end.y + 22), label, fs, INK)
		_rect(chip, Color(ROSE, 0.16) if shared else Color(col, 0.22), 8)
		_str(f_body, Vector2(chip.position.x, chip.position.y + 13), num, HORIZONTAL_ALIGNMENT_CENTER, chip.size.x, nfs, Color(INK, 0.8))
		if shared:
			_heart(Vector2(chip.end.x + 7, chip.position.y + 8), 4.0, Color(ROSE, 0.7))


func _gate() -> void:
	var y := H - 26.0
	draw_line(Vector2(28, y - 26), Vector2(W - 28, y - 26), Color(WOOD, 0.25), 1.0)
	if gate.is_empty():
		_str(f_hand, Vector2(30, y + 6), "Whenever you're both ready", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(INK, 0.8))
		_seal(Vector2(W - 46, y - 8), 1.0)
		return
	if _gate_new():
		# checklist squeezed into the strip (the tall layout gives it a card of its own)
		var lines := _gate_lines()
		var x1 := W - 76.0
		if lines.size() <= 2:
			var cap := "tonight, if you both want" if gate_met() else "not tonight, and that's all right"
			var capc: Color = ROSE.darkened(0.3) if gate_met() else Color(INK, 0.7)
			draw_multiline_string(f_hand, Vector2(x1 - 122, y - 6), cap, HORIZONTAL_ALIGNMENT_RIGHT, 118, 16, 2, capc)
			x1 -= 128
		_checklist(Rect2(28, y - 23, x1 - 28, 38), lines, 1 if lines.size() <= 2 else 2, 20, 11)
		_seal(Vector2(W - 46, y - 8), gate_anim)
		return
	var met := gate_met()
	var label: String = gate.get("label", "")
	var fs := _fit_size(f_hand, label, 23, W - 250, 16)
	_str(f_hand, Vector2(30, y + 4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var lw := f_hand.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_wavy(Vector2(30, y + 9), Vector2(30 + lw, y + 9), Color(GOLD if met else ROSE, 0.5), 1.2, 1.0)
	# little requirement chips, right side
	var req: Dictionary = gate.get("needs", {})
	var x := W - 76.0
	var keys := req.keys()
	keys.reverse()
	for kk in keys:
		var ok := float(target.get(kk, 0.0)) >= float(req[kk])
		var s := "%s %d" % [String(kk).replace("_", " "), int(req[kk])]
		var w := f_body.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 12
		x -= w + 4
		if x < 30 + lw + 8:
			break
		_rect(Rect2(x, y - 9, w, 17), Color(GOLD, 0.35) if ok else Color(INK, 0.07), 8, 1, Color(GOLD.darkened(0.2), 0.8) if ok else Color(INK, 0.2))
		_str(f_body, Vector2(x, y + 4), s, HORIZONTAL_ALIGNMENT_CENTER, w, 11, Color(INK, 0.85 if ok else 0.5))
	_seal(Vector2(W - 46, y - 8), gate_anim)


## A handwritten checklist inside r (pixels of the current transform), in `cols` columns.
func _checklist(r: Rect2, lines: Array, cols: int, max_fs: int, min_fs: int) -> void:
	var n := lines.size()
	if n == 0:
		return
	var rows := int(ceil(n / float(cols)))
	var lh := minf(r.size.y / rows, max_fs * 1.25)
	var cw := r.size.x / cols
	var fs := clampi(int(lh * 0.82), min_fs, max_fs)
	for i in n:
		var ln: Array = lines[i]
		var met: bool = ln[1]
		var o := r.position + Vector2(floorf(i / float(rows)) * cw, (i % rows) * lh)
		var hs := fs * 0.34
		_heart_mark(o + Vector2(hs + 1.0, lh * 0.5), hs, met)
		var tx := hs * 2.0 + 10.0
		var tw := cw - tx - 6.0
		var text: String = ln[0]
		var f := _fit_size(f_hand, text, fs, tw, min_fs)
		text = _fit_text(f_hand, text, f, tw)
		draw_string(f_hand, o + Vector2(tx, lh * 0.5 + f * 0.32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, f,
			INK if met else Color(INK, 0.58))


## Tall layout: the gate on its own paper card under the scene card, drawn in real pixels.
func _gate_card() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var y0 := _org.y + TOP_H * _s + 12.0
	var r := Rect2(_org.x, y0, W * _s, size.y - y0 - 2.0)
	if r.size.y < 80.0:
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.set_corner_radius_all(16)
	sb.set_border_width_all(7)
	sb.border_color = WOOD
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	draw_style_box(sb, r)
	_rect(r.grow(-10.0), Color(0, 0, 0, 0), 11, 1, Color(WOOD, 0.25))
	var met := gate_met()
	var title := "What tonight needs"
	draw_string(f_hand, r.position + Vector2(32, 48), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, INK)
	var tw := f_hand.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	_wavy(r.position + Vector2(32, 56), r.position + Vector2(32 + tw, 56), Color(GOLD.darkened(0.1) if met else ROSE, 0.7), 1.6, 1.2)
	# seal and its caption, right
	var colw := minf(190.0, r.size.x * 0.33)
	var sc := Vector2(r.end.x - 28.0 - colw * 0.5, r.position.y + r.size.y * 0.5 - 26.0)
	draw_set_transform(sc, 0.0, Vector2(1.7, 1.7))
	_seal(Vector2.ZERO, gate_anim)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var cap := "tonight, if you both want" if met else "not tonight,\nand that's all right"
	var capc: Color = ROSE.darkened(0.3) if met else Color(INK, 0.72)
	draw_multiline_string(f_hand, Vector2(sc.x - colw * 0.5, sc.y + 68.0), cap, HORIZONTAL_ALIGNMENT_CENTER, colw, 21, 2, capc)
	# checklist, left
	var lr := Rect2(r.position.x + 32.0, r.position.y + 68.0, r.size.x - 32.0 - colw - 36.0, r.size.y - 68.0 - 20.0)
	_checklist(lr, _gate_lines(), 1, 26, 15)


func _seal(c: Vector2, m: float) -> void:
	# ribbon tails
	var rc := ROSE.darkened(0.25).lerp(GOLD.darkened(0.1), m)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 6), c + Vector2(-12, 22), c + Vector2(-7, 19), c + Vector2(-2, 22), c + Vector2(2, 8)]), rc.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([c + Vector2(2, 6), c + Vector2(9, 21), c + Vector2(13, 17), c + Vector2(16, 20), c + Vector2(8, 4)]), rc.darkened(0.1))
	var wax := WAX.lerp(GOLD, m)
	if m > 0.0:
		for g in 4:
			draw_circle(c, 20.0 + g * 5.0, Color(LAMP, 0.10 * m))
	# blobby wax edge
	var p := PackedVector2Array()
	for j in 24:
		var a := TAU * j / 24.0
		p.append(c + Vector2(cos(a), sin(a)) * (17.0 + sin(j * 2.7) * 1.5))
	draw_colored_polygon(p, wax)
	draw_circle(c, 12.5, wax.darkened(0.15))
	draw_arc(c, 12.5, 0, TAU, 24, wax.lightened(0.15), 1.2, true)
	if m < 0.5:
		var a := 1.0 - m * 2.0
		draw_circle(c + Vector2(0, -3), 4.0, Color(NIGHT, a))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-1.5, -1), c + Vector2(1.5, -1), c + Vector2(3.5, 7), c + Vector2(-3.5, 7)]), Color(NIGHT, a))
	else:
		var a := (m - 0.5) * 2.0
		_heart(c + Vector2(0, 0.5), 7.0 * (0.6 + 0.4 * a), Color(PAPER, a))
		# open shackle: the lock has given way
		draw_arc(c + Vector2(11, -16), 6, PI, TAU * 0.92, 10, Color(GOLD.darkened(0.3), a), 2.5, true)


func _floats() -> void:
	for f in floats:
		var age: float = f["age"]
		var u := age / 1.8
		var a := 1.0 - u * u
		var p: Vector2 = f["pos"]
		if not reduced:
			p += Vector2(sin(age * 4.0) * 3.0, -26.0 * u)
		var c: Color = ROSE.darkened(0.15) if bool(f["up"]) else INK
		var s: String = f["text"]
		# paper backing so it reads on any wall
		var w := f_hand.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 14
		p.x = clampf(p.x, 18.0 + w * 0.5, W - 18.0 - w * 0.5)
		_rect(Rect2(p.x - w * 0.5, p.y - 19, w, 25), Color(PAPER, 0.85 * a), 10)
		_ctext(f_hand, p, s, 22, Color(c, a))
