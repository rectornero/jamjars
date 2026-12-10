extends RefCounted
## Mysteries: one small mystery per date (8), set at the resort on Halcyon Shore. Words: mysteries_data.gd.
## Nero approved the feature (7 Dec). Wiring in scripts/main.gd: DECISIONS.md, v1.4. Test: tests/mystery_test.gd.
##
## THE RULE (also printed on the Clues page). Clues are found in order. At the start of an evening with someone,
## their next clue turns up as a few extra steps when the evening is the clue's kind (a date, a help evening, a rest
## evening or a night together) and you have already shared at least its "from" nights with them. At most one clue
## per evening. The evening after the last clue (any kind), the reveal scene plays first. After that the mystery
## is solved: it counts as an ending in the gallery (key "mystery") and adds a short beat after their story ending.
## Unsolved changes nothing. No clock, no randomness, nothing is lost or missed for good.
##
##   Mysteries.extra_steps(save, id, context, n) -> Array   steps to put in front of the evening; context is
##       "date", "help", "rest" or "night"; n = nights already shared (N.nights(save, id)). Marks them as pending.
##   Mysteries.commit(save, id) -> String     at the end of that evening: keeps the pending clue or solves the mystery.
##       Returns a line for the Ship's Log ("" if nothing). A left date never commits, so its clue comes back.
##   Mysteries.reveal_ready(save, id) / reveal_steps(id) / ending_beat(save, id) / ending_name(id)
##   Mysteries.make_page(save, opts) -> Control    the code-drawn Clues page (full rect, own log-book frame).
##
## Save keys: mystery_clues {id: clues found}, mystery_solved {id: true}, mystery_pending {id, kind, k}.
## Solving also appends "mystery" to save.found[id], like every other ending key.

const D := preload("res://scripts/data.gd")
const MD := preload("res://scripts/features/mysteries_data.gd")
const LogBook := preload("res://scripts/log_book.gd")

const CONTEXTS := ["date", "help", "rest", "night"]
const GALLERY_KEY := "mystery"
const K_CLUES := "mystery_clues"
const K_SOLVED := "mystery_solved"
const K_PENDING := "mystery_pending"

const INK := Color("#2b1d2e")
const ROSE := Color("#e46b8a")
const PLUM := Color("#3a2450")
const STRING_RED := Color("#b8323a")


static func _dict(save: Dictionary, key: String) -> Dictionary:
	if not save.has(key) or not (save[key] is Dictionary):
		save[key] = {}
	return save[key]


## The dates that have a mystery, in picker order.
static func ids() -> Array:
	var out: Array = []
	for id in D.ORDER:
		if MD.MYSTERIES.has(id):
			out.append(id)
	return out


static func has(id: String) -> bool:
	return MD.MYSTERIES.has(id)


static func title(id: String) -> String:
	return String(MD.MYSTERIES[id].title) if has(id) else ""


## The endings-gallery name for key "mystery" (main.gd ending_name).
static func ending_name(id: String) -> String:
	return String(MD.MYSTERIES[id].solved) if has(id) else ""


static func clue_count(id: String) -> int:
	return (MD.MYSTERIES[id].clues as Array).size() if has(id) else 0


static func clues_found(save: Dictionary, id: String) -> int:
	return clampi(int(_dict(save, K_CLUES).get(id, 0)), 0, clue_count(id))


static func is_solved(save: Dictionary, id: String) -> bool:
	return bool(_dict(save, K_SOLVED).get(id, false))


static func reveal_ready(save: Dictionary, id: String) -> bool:
	return has(id) and not is_solved(save, id) and clues_found(save, id) >= clue_count(id)


static func reveal_steps(id: String) -> Array:
	if not has(id):
		return []
	return (MD.MYSTERIES[id].reveal as Array).duplicate(true)


## Clue k's steps, plus a line saying it went on the Clues page.
static func clue_steps(id: String, k: int) -> Array:
	var c: Dictionary = MD.MYSTERIES[id].clues[k]
	var out: Array = (c.steps as Array).duplicate(true)
	out.append(["n", "Clue %d of %d for your Clues page (%s): %s" % [k + 1, clue_count(id), title(id), c.note]])
	return out


static func _ordinal(n: int) -> String:
	if n % 100 in [11, 12, 13]:
		return "%dth" % n
	return "%d%s" % [n, {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")]


## Where clue k turns up, in words.
static func rule_text(id: String, k: int) -> String:
	var c: Dictionary = MD.MYSTERIES[id].clues[k]
	var f := int(c.from)
	match String(c.ctx):
		"night":
			return "in a night-together conversation" + ("" if f == 0 else ", from your %s night on" % _ordinal(f + 1))
		"date":
			return "on a date, anywhere" + ("" if f == 0 else ", once you've shared %d night%s" % [f, "" if f == 1 else "s"])
		"help":
			return "on a help evening" + ("" if f == 0 else ", once you've shared %d night%s" % [f, "" if f == 1 else "s"])
		"rest":
			return "on a rest evening" + ("" if f == 0 else ", once you've shared %d night%s" % [f, "" if f == 1 else "s"])
	return ""


## One line for the page: what's next.
static func next_hint(save: Dictionary, id: String) -> String:
	if not has(id):
		return ""
	if is_solved(save, id):
		return "Solved: %s." % ending_name(id)
	var k := clues_found(save, id)
	if k >= clue_count(id):
		return "All clues found. It comes together at your next evening with %s." % D.CAST[id].name
	return "Next clue: %s." % rule_text(id, k)


## Steps to put in front of an evening with id (or [] for none). Sets or clears the pending clue/reveal.
static func extra_steps(save: Dictionary, id: String, context: String, n: int) -> Array:
	save[K_PENDING] = {}
	if not has(id) or is_solved(save, id) or not (context in CONTEXTS):
		return []
	if reveal_ready(save, id):
		save[K_PENDING] = {"id": id, "kind": "reveal", "k": -1}
		return reveal_steps(id)
	var k := clues_found(save, id)
	var c: Dictionary = MD.MYSTERIES[id].clues[k]
	if String(c.ctx) == context and n >= int(c.from):
		save[K_PENDING] = {"id": id, "kind": "clue", "k": k}
		return clue_steps(id, k)
	return []


static func _pending(save: Dictionary, id: String) -> Dictionary:
	var p: Dictionary = _dict(save, K_PENDING)
	return p if String(p.get("id", "")) == id else {}


## Call when that evening ends (main.gd _end_date). Returns a Ship's Log line, or "".
static func commit(save: Dictionary, id: String) -> String:
	var p := _pending(save, id)
	save[K_PENDING] = {}
	if p.is_empty() or not has(id):
		return ""
	var nm: String = D.CAST[id].name
	if String(p.kind) == "clue":
		var k := int(p.k)
		if k != clues_found(save, id):
			return ""
		_dict(save, K_CLUES)[id] = k + 1
		return "A clue with %s for the Clues page (%s, %d of %d): %s" % [nm, title(id), k + 1, clue_count(id), MD.MYSTERIES[id].clues[k].note]
	if String(p.kind) == "reveal" and reveal_ready(save, id):
		_dict(save, K_SOLVED)[id] = true
		var found := _dict(save, "found")
		var fl: Array = found.get(id, [])
		if not fl.has(GALLERY_KEY):
			fl.append(GALLERY_KEY)
		found[id] = fl
		return "Mystery solved with %s: %s." % [nm, ending_name(id)]
	return ""


## The solved beat for their story ending. Also counts a reveal still playing this evening (night 10).
static func ending_beat(save: Dictionary, id: String) -> Array:
	if not has(id):
		return []
	var p := _pending(save, id)
	if not (is_solved(save, id) or (String(p.get("kind", "")) == "reveal" and reveal_ready(save, id))):
		return []
	return [["n", "— Solved: %s —" % ending_name(id)]] + (MD.MYSTERIES[id].beat as Array).duplicate(true)


# --- The Clues page ---------------------------------------------------------

## A full-rect Control: the log book drawn in code, the rule, and one pinned card per mystery (four a page).
## opts (all optional): title, body, hand (Font); fs (Callable int -> int, main.gd's _fs for text size); page_no (int).
static func make_page(save: Dictionary, opts := {}) -> Control:
	var page := Control.new()
	page.name = "CluesPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var book := LogBook.new()
	book.font_hand = opts.get("hand", null)
	book.page_no = int(opts.get("page_no", 77))
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_child(book)
	var fs: Callable = opts.get("fs", Callable())
	var sz := func(n: int) -> int: return int(fs.call(n)) if fs.is_valid() else n
	var head := _lbl("Clues · one small mystery each", sz.call(26), opts.get("title", null), Color("#f5e9d4"))
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	page.add_child(head)
	var solved := 0
	for id in ids():
		solved += 1 if is_solved(save, id) else 0
	var rule := _lbl("%d of %d solved. Clues turn up in order, at the start of an evening with them; the card says which kind. The evening after the last clue, it all comes together." % [solved, ids().size()], sz.call(13), opts.get("body", null), Color("#f5e9d4"))
	rule.position = Vector2(470, 14)
	rule.custom_minimum_size = Vector2(780, 0)
	rule.size = Vector2(780, 40)
	page.add_child(rule)
	var all := ids()
	var half := int(ceil(all.size() / 2.0))
	for side in 2:
		var scr := ScrollContainer.new()
		scr.position = Vector2(44 if side == 0 else 668, 74)
		scr.size = Vector2(574, 584)
		scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.add_child(scr)
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(556, 0)
		col.add_theme_constant_override("separation", 10)
		scr.add_child(col)
		for i in range(side * half, min(all.size(), (side + 1) * half)):
			col.add_child(_card(save, all[i], opts, sz))
	return page


static func _lbl(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if font:
		l.add_theme_font_override("font", font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _card(save: Dictionary, id: String, opts: Dictionary, sz: Callable) -> Control:
	var c := ClueCard.new()
	c.name = "Card_" + id
	c.tint = Color(D.CAST[id].color)
	c.solved = is_solved(save, id)
	c.font_title = opts.get("title", null)
	c.add_theme_constant_override("margin_left", 32)
	c.add_theme_constant_override("margin_right", 14)
	c.add_theme_constant_override("margin_top", 14)
	c.add_theme_constant_override("margin_bottom", 10)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	c.add_child(v)
	c.box = v
	var hand: Font = opts.get("hand", null)
	var body: Font = opts.get("body", null)
	v.add_child(_lbl("%s · %s" % [D.CAST[id].name, title(id)], sz.call(19), opts.get("title", null), Color(D.CAST[id].color).darkened(0.35)))
	v.add_child(_lbl(String(MD.MYSTERIES[id].question), sz.call(14), body, Color(INK, 0.8)))
	var k := clues_found(save, id)
	for i in clue_count(id):
		var got := i < k
		var t := String(MD.MYSTERIES[id].clues[i].note) if got else "???"
		var l := _lbl(t, sz.call(15), hand, INK if got else Color(INK, 0.4))
		l.custom_minimum_size = Vector2(500, 0)
		v.add_child(l)
		c.pins.append([l, got])
	v.add_child(_lbl(next_hint(save, id), sz.call(14), hand, ROSE.darkened(0.3) if not c.solved else PLUM))
	return c


## One pinned note: paper, a colour band, a pin, red string between found clues, and a SOLVED stamp.
class ClueCard extends MarginContainer:
	var tint := Color.WHITE
	var solved := false
	var font_title: Font
	var box: VBoxContainer
	var pins: Array = []   # [Label, found] per clue

	func _ready() -> void:
		custom_minimum_size = Vector2(556, 0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		sort_children.connect(queue_redraw)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var r := Rect2(Vector2(4, 6), size - Vector2(8, 8))
		draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.12))
		draw_rect(r, Color("#fbf3e2"))
		draw_rect(Rect2(r.position, Vector2(8, r.size.y)), tint)
		draw_rect(r, Color(tint, 0.5), false, 1.5)
		# the pin
		var pin := Vector2(r.position.x + r.size.x * 0.5, r.position.y + 2)
		draw_circle(pin + Vector2(1, 2), 6.0, Color(0, 0, 0, 0.2))
		draw_circle(pin, 6.0, ROSE)
		draw_circle(pin + Vector2(-2, -2), 2.0, Color(1, 1, 1, 0.7))
		# a pin per clue; red string from pin to pin down the found ones, open rings for the rest
		var pts := PackedVector2Array()
		for e in pins:
			var l: Control = e[0]
			if not is_instance_valid(l) or not is_instance_valid(box):
				continue
			var p := Vector2(r.position.x + 18, box.position.y + l.position.y + l.size.y * 0.5)
			if e[1]:
				pts.append(p)
			else:
				draw_arc(p, 4.0, 0.0, TAU, 16, Color(INK, 0.35), 1.2, true)
		for i in pts.size():
			if i > 0:
				draw_line(pts[i - 1], pts[i], STRING_RED, 1.5, true)
		for p in pts:
			draw_circle(p, 4.0, STRING_RED)
		if solved:
			var f: Font = font_title if font_title else ThemeDB.fallback_font
			var at := Vector2(r.end.x - 160, r.end.y - 14)
			draw_set_transform(at, deg_to_rad(-8), Vector2.ONE)
			draw_rect(Rect2(Vector2(-8, -28), Vector2(142, 38)), Color(ROSE, 0.85), false, 3.0)
			draw_string(f, Vector2(0, 0), "SOLVED", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(ROSE, 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
