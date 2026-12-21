extends RefCounted
## Gifts with tastes you discover (Nero approved, 7 Dec). Things are FOUND on dates, walks and quiet evenings in at the
## seaside resort, kept in a pocket, and given one per evening per person. Tastes start unknown and are learned by
## giving; "What they like" is a code-drawn log page. Nothing is bought, nothing is on chance with money, no real clock,
## and nothing punishes: a shrug still gets a kind line. Words live in gifts_data.gd. Wiring in main.gd: DECISIONS.md, v1.4.
##
## Save keys (all "gift_"):
##   gift_pocket  {item: count}           what you carry
##   gift_seen    {item: count}           every find ever (spreads finds across all 24)
##   gift_acts    {group: count}          evenings of each kind, for "every other care evening"
##   gift_known   {id: {item: tier}}      tastes learned
##   gift_given   {id: [item, ...]}       everything given to them, in order (rooms can show these)
##   gift_favs    {id: [item, ...]}       loves, in the order you learned them
##   gift_last    {id: "leave:evening"}   the evening they last had a gift (or you kept it in your pocket)

const GD := preload("res://scripts/features/gifts_data.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const LogBook := preload("res://scripts/log_book.gd")
const Leanings := preload("res://scripts/features/leanings.gd")
const Self := preload("res://scripts/features/gifts.gd")   # inner classes reach the static helpers through this

const F_TITLE := "res://assets/fonts/Cinzel.ttf"
const F_BODY := "res://assets/fonts/Nunito.ttf"
const F_HAND := "res://assets/fonts/Caveat.ttf"
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_PLUM := Color("#3a2450")
const C_GOLD := Color("#e8b45a")


# --- Items and tastes -------------------------------------------------------

static func items() -> Array:
	return GD.ORDER.duplicate()


static func item(it: String) -> Dictionary:
	return GD.ITEMS.get(it, {})


## The truth of the table (the player only sees what known() returns).
static func tier(id: String, it: String) -> String:
	var t: Dictionary = GD.TASTES.get(id, {})
	if (t.get("love", []) as Array).has(it):
		return "love"
	if (t.get("like", []) as Array).has(it):
		return "like"
	return "shrug"


## What the player has learned: "love", "like", "shrug" or "" (not yet).
static func known(save: Dictionary, id: String, it: String) -> String:
	return String((_dict(save, "gift_known").get(id, {}) as Dictionary).get(it, ""))


static func known_count(save: Dictionary, id: String) -> int:
	return (_dict(save, "gift_known").get(id, {}) as Dictionary).size()


## Loves you have discovered, in the order you learned them. For the rooms: draw them with draw_item().
static func favourites(save: Dictionary, id: String) -> Array:
	return (_dict(save, "gift_favs").get(id, []) as Array).duplicate()


## Everything you have given them, oldest first (repeats included).
static func given(save: Dictionary, id: String) -> Array:
	return (_dict(save, "gift_given").get(id, []) as Array).duplicate()


# --- Pocket and finding -----------------------------------------------------

static func pocket(save: Dictionary) -> Dictionary:
	var p := _dict(save, "gift_pocket")
	for k in p.keys():
		p[k] = int(p[k])   # JSON brings numbers back as floats
		if int(p[k]) <= 0:
			p.erase(k)
	return p


## Items in the pocket, in table order.
static func pocket_list(save: Dictionary) -> Array:
	var p := pocket(save)
	var out: Array = []
	for it in GD.ORDER:
		if p.has(it):
			out.append(it)
	return out


static func add(save: Dictionary, it: String, n := 1) -> void:
	if not GD.ITEMS.has(it):
		return
	var p := pocket(save)
	p[it] = int(p.get(it, 0)) + n
	var s := _dict(save, "gift_seen")
	s[it] = int(s.get(it, 0)) + n


## Call once after an evening: activity is main's act ("date", "help", "rest", "night", ...) or "walk".
## Dates and walks always turn something up; quiet evenings in (help, rest) every other time; games and nights nothing.
## Picks the least-found item that fits the evening, so all 24 turn up; ties break on the save's seed (no real clock).
## Returns the item id (now in the pocket) or "".
static func find_after(save: Dictionary, activity: String) -> String:
	var g: String = GD.GROUP.get(activity, "")
	if g == "":
		return ""
	var acts := _dict(save, "gift_acts")
	var n := int(acts.get(g, 0))
	acts[g] = n + 1
	if n % int(GD.FIND_EVERY[g]) != 0:
		return ""
	var pool: Array = []
	for it in GD.ORDER:
		var wh: Array = GD.ITEMS[it].where
		if wh.has(g) or (g == "date" and wh.has("walk")):
			pool.append(it)
	var seen := _dict(save, "gift_seen")
	var low := 1 << 30
	for it in pool:
		low = mini(low, int(seen.get(it, 0)))
	var least: Array = []
	for it in pool:
		if int(seen.get(it, 0)) == low:
			least.append(it)
	var total := 0
	for k in seen:
		total += int(seen[k])
	var lean: Array = Leanings.prefer(save, least)   # among the least-found, what your guest card says you'd keep
	if not lean.is_empty():
		least = lean
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d:%s" % [str(save.get("seed", 1)), total, g])
	var it: String = least[rng.randi_range(0, least.size() - 1)]
	add(save, it)
	return it


## One line for the result card.
static func found_text(it: String) -> String:
	if not GD.ITEMS.has(it):
		return ""
	return "Found on the way back: %s. It's in your pocket now." % GD.ITEMS[it].find


# --- Giving -----------------------------------------------------------------

static func tonight(save: Dictionary) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), int(save.get("evenings", 0))]


## A gift is possible: something in the pocket, and nothing given (or kept back) with them this evening.
static func can_give(save: Dictionary, id: String) -> bool:
	return D.CAST.has(id) and not pocket(save).is_empty() and String(_dict(save, "gift_last").get(id, "")) != tonight(save)


## Should main offer the picker at the end of this evening? Not after a night (the screen is gone by then) or a
## declined night, and never on replays (main checks _replay itself).
static func should_offer(save: Dictionary, id: String, kind: String) -> bool:
	return kind in ["route", "quiet", "epilogue", "friends", "help", "rest", "date", "walk", "care"] and can_give(save, id)


## "Keep it in my pocket": no gift tonight, and no more asking this evening.
static func pass_tonight(save: Dictionary, id: String) -> void:
	_dict(save, "gift_last")[id] = tonight(save)


## Give one gift. Returns {"ok", "tier", "first", "steps", "hearts", "closeness"}.
## steps are main's step arrays (["n", text], ["s", mood, text]) ready for main._queue.
## Closeness is applied here (needs.gd nudge). Hearts are applied here too unless apply_hearts is false:
## main passes false and calls its own _add_hearts(r.hearts, ...) so the heart pops, counts toward tonight's
## Postcards and follows the "leaving a date keeps no hearts" rule.
static func give(save: Dictionary, id: String, it: String, apply_hearts := true) -> Dictionary:
	var out := {"ok": false, "tier": "", "first": false, "steps": [], "hearts": 0, "closeness": 0}
	if not can_give(save, id) or not pocket(save).has(it) or not GD.ITEMS.has(it):
		return out
	var p := pocket(save)
	p[it] = int(p[it]) - 1
	if int(p[it]) <= 0:
		p.erase(it)
	_dict(save, "gift_last")[id] = tonight(save)
	var gv := _dict(save, "gift_given")
	var gl: Array = gv.get(id, [])
	var nth := gl.size()
	var again := gl.has(it)
	gl.append(it)
	gv[id] = gl
	var t := tier(id, it)
	var kn := _dict(save, "gift_known")
	var mine: Dictionary = kn.get(id, {})
	var first := not mine.has(it)
	mine[it] = t
	kn[id] = mine
	var who: String = D.CAST[id].name
	var I: Dictionary = GD.ITEMS[it]
	var line: Array
	match t:
		"love":
			if first:
				var fv := _dict(save, "gift_favs")
				var fl: Array = fv.get(id, [])
				fl.append(it)
				fv[id] = fl
			line = GD.LOVE_AGAIN[id] if again else GD.LOVE_LINES[id][it]
			out.hearts = GD.LOVE_HEARTS
			out.closeness = GD.LOVE_CLOSE
		"like":
			var ll: Array = GD.LIKE_LINES[id]
			line = ll[nth % ll.size()]
			out.closeness = GD.LIKE_CLOSE
		_:
			var sl: Array = GD.SHRUG_LINES[id]
			line = sl[nth % sl.size()]
	var text: String = String(line[1])
	if text.contains("%s"):
		text = text % I.the
	var steps: Array = [["n", "You give %s %s." % [who, I.give]], ["s", String(line[0]), _cap(text)]]
	if first:
		steps.append(["n", GD.REVEAL[t] % [who, String(I.name).to_lower()]])
	if out.closeness > 0:
		N.nudge(save, id, "closeness", out.closeness)
	if apply_hearts and out.hearts > 0:
		if not save.has("hearts") or not (save.hearts is Dictionary):
			save["hearts"] = {}
		save.hearts[id] = int(save.hearts.get(id, 0)) + out.hearts
	out.ok = true
	out.tier = t
	out.first = first
	out.steps = steps
	return out


# --- Drawing (no images) ----------------------------------------------------

## Draw an item on any CanvasItem, from inside its _draw(): Gifts.draw_item(self, "sea_glass", Vector2(40, 40), 16).
static func draw_item(ci: CanvasItem, it: String, c: Vector2, r: float, alpha := 1.0) -> void:
	var I: Dictionary = GD.ITEMS.get(it, {})
	if I.is_empty():
		return
	var col := Color(String(I.col))
	col.a *= alpha
	var ink := Color(C_INK, 0.75 * alpha)
	var hi := Color(1, 1, 1, 0.45 * alpha)
	var w := maxf(1.0, r / 9.0)
	match String(I.shape):
		"blob":
			ci.draw_colored_polygon(_ellipse(c, Vector2(r, r * 0.72), 14, 0.15), Color(col, 0.85 * alpha))
			ci.draw_circle(c + Vector2(-r * 0.3, -r * 0.2), r * 0.18, hi)
		"egg":
			ci.draw_colored_polygon(_egg(c, r), col)
			ci.draw_polyline(_egg(c, r, true), ink, w)
			for k in 3:
				ci.draw_line(c + Vector2(-r * 0.6, -r * 0.2 + k * r * 0.4), c + Vector2(r * 0.6, -r * 0.2 + k * r * 0.4), Color(ink, 0.3 * alpha), w * 0.6)
		"shell":
			ci.draw_colored_polygon(_ellipse(c, Vector2(r * 0.7, r), 16), col)
			ci.draw_line(c + Vector2(0, -r * 0.7), c + Vector2(0, r * 0.7), ink, w)
			for k in 3:
				ci.draw_line(c + Vector2(-r * 0.45, -r * 0.35 + k * r * 0.35), c + Vector2(-r * 0.1, -r * 0.35 + k * r * 0.35), Color(ink, 0.6 * alpha), w * 0.6)
		"card", "sketch", "map":
			var rr := Rect2(c - Vector2(r, r * 0.68), Vector2(r * 2, r * 1.36))
			ci.draw_rect(rr, col if String(I.shape) != "card" else Color(C_PAPER, alpha))
			ci.draw_rect(rr, ink, false, w)
			if String(I.shape) == "card":
				ci.draw_rect(Rect2(rr.position + Vector2(r * 0.15, r * 0.15), Vector2(r * 1.1, r * 1.06)), col)
				ci.draw_circle(rr.position + Vector2(r * 0.7, r * 0.55), r * 0.22, Color(C_GOLD, alpha))
				ci.draw_rect(Rect2(rr.end - Vector2(r * 0.55, r * 1.2), Vector2(r * 0.35, r * 0.4)), Color(C_ROSE, alpha))
			elif String(I.shape) == "sketch":
				ci.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.8, r * 0.3), c + Vector2(-r * 0.3, -r * 0.2), c + Vector2(0.1 * r, r * 0.1), c + Vector2(r * 0.5, -r * 0.35), c + Vector2(r * 0.85, r * 0.3)]), ink, w)
				ci.draw_line(c + Vector2(-r * 0.8, r * 0.45), c + Vector2(r * 0.85, r * 0.45), Color(ink, 0.5 * alpha), w * 0.6)
			else:
				var pts := PackedVector2Array([c + Vector2(-r * 0.7, r * 0.4), c + Vector2(-r * 0.2, -r * 0.1), c + Vector2(r * 0.2, r * 0.25), c + Vector2(r * 0.6, -r * 0.35)])
				for k in pts.size() - 1:
					ci.draw_dashed_line(pts[k], pts[k + 1], Color(C_ROSE.darkened(0.2), alpha), w, r * 0.18)
				ci.draw_circle(pts[3], r * 0.14, Color(C_ROSE, alpha))
		"bag":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.7, r * 0.8), c + Vector2(r * 0.7, r * 0.8), c + Vector2(r * 0.35, -r * 0.35), c + Vector2(-r * 0.35, -r * 0.35)]), col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.35, -r * 0.35), c + Vector2(r * 0.35, -r * 0.35), c + Vector2(r * 0.15, -r * 0.6), c + Vector2(r * 0.4, -r * 0.95), c + Vector2(-r * 0.4, -r * 0.95), c + Vector2(-r * 0.15, -r * 0.6)]), col.darkened(0.12))
			ci.draw_line(c + Vector2(-r * 0.2, -r * 0.55), c + Vector2(r * 0.2, -r * 0.55), ink, w)
		"bird":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r, r * 0.1), c + Vector2(-r * 0.2, -r * 0.35), c + Vector2(r * 0.45, -r * 0.55), c + Vector2(r, -r * 0.45), c + Vector2(r * 0.55, -r * 0.2), c + Vector2(r * 0.4, r * 0.4), c + Vector2(-r * 0.3, r * 0.45)]), col)
			ci.draw_line(c + Vector2(-r * 0.5, 0), c + Vector2(r * 0.2, -r * 0.05), Color(ink, 0.5 * alpha), w)
			ci.draw_circle(c + Vector2(r * 0.6, -r * 0.4), r * 0.07, ink)
		"heart":
			ci.draw_colored_polygon(_heart(c, r), col)
			ci.draw_circle(c + Vector2(-r * 0.35, -r * 0.3), r * 0.15, hi)
		"fan":
			var pts := PackedVector2Array([c + Vector2(0, r * 0.7)])
			for k in 9:
				var a := PI + PI * k / 8.0
				pts.append(c + Vector2(0, r * 0.7) + Vector2(cos(a), sin(a)) * r * 1.3)
			ci.draw_colored_polygon(pts, col)
			for k in 9:
				var a := PI + PI * k / 8.0
				ci.draw_line(c + Vector2(0, r * 0.7), c + Vector2(0, r * 0.7) + Vector2(cos(a), sin(a)) * r * 1.3, Color(C_PAPER, 0.8 * alpha), w * 0.7)
			ci.draw_arc(c + Vector2(0, r * 0.7), r * 0.8, PI, TAU, 12, Color(C_PAPER, 0.9 * alpha), w)
		"bell":
			ci.draw_line(c + Vector2(0, -r), c + Vector2(0, -r * 0.6), ink, w)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.6, r * 0.3), c + Vector2(-r * 0.45, -r * 0.4), c + Vector2(0, -r * 0.65), c + Vector2(r * 0.45, -r * 0.4), c + Vector2(r * 0.6, r * 0.3)]), Color(col, 0.85 * alpha))
			ci.draw_line(c + Vector2(0, r * 0.3), c + Vector2(0, r * 0.65), ink, w * 0.7)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.2, r * 0.65), Vector2(r * 0.4, r * 0.35)), Color(C_PAPER, alpha))
		"swan":
			ci.draw_colored_polygon(_ellipse(c + Vector2(0, r * 0.3), Vector2(r * 0.9, r * 0.5), 14), col)
			ci.draw_polyline(_ellipse(c + Vector2(0, r * 0.3), Vector2(r * 0.9, r * 0.5), 14, 0.0, true), Color(ink, 0.4 * alpha), w * 0.7)
			ci.draw_arc(c + Vector2(r * 0.3, -r * 0.2), r * 0.45, -PI * 0.9, PI * 0.1, 10, col.darkened(0.08), w * 3.0)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.15, -r * 0.35), c + Vector2(-r * 0.55, -r * 0.25), c + Vector2(-r * 0.15, -r * 0.2)]), Color(C_GOLD, alpha))
		"bottle":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.4, -r * 0.3), Vector2(r * 0.8, r * 1.2)), Color(col, 0.9 * alpha))
			ci.draw_rect(Rect2(c + Vector2(-r * 0.18, -r * 0.85), Vector2(r * 0.36, r * 0.6)), Color(col, 0.9 * alpha))
			ci.draw_rect(Rect2(c + Vector2(-r * 0.2, -r), Vector2(r * 0.4, r * 0.2)), ink)
			if it == "bottle_message":
				ci.draw_rect(Rect2(c + Vector2(-r * 0.22, -r * 0.05), Vector2(r * 0.44, r * 0.6)), Color(C_PAPER, alpha))
			else:
				ci.draw_rect(Rect2(c + Vector2(-r * 0.4, r * 0.05), Vector2(r * 0.8, r * 0.3)), Color(C_PAPER, 0.8 * alpha))
			ci.draw_line(c + Vector2(-r * 0.28, -r * 0.2), c + Vector2(-r * 0.28, r * 0.7), hi, w)
		"flower":
			ci.draw_line(c + Vector2(0, r * 0.2), c + Vector2(r * 0.1, r), Color("#5f8a52", alpha), w * 1.4)
			for k in 5:
				var a := TAU * k / 5.0 - PI / 2.0
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * r * 0.42, r * 0.36, col)
			ci.draw_circle(c, r * 0.22, Color(C_GOLD, alpha))
		"kite":
			var kp := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.7, -r * 0.1), c + Vector2(0, r * 0.7), c + Vector2(-r * 0.7, -r * 0.1)])
			ci.draw_colored_polygon(kp, col)
			ci.draw_line(kp[0], kp[2], ink, w * 0.7)
			ci.draw_line(kp[1], kp[3], ink, w * 0.7)
			ci.draw_polyline(PackedVector2Array([kp[2], c + Vector2(r * 0.25, r * 0.85), c + Vector2(-r * 0.1, r), c + Vector2(r * 0.2, r * 1.15)]), Color(C_ROSE, alpha), w)
		"lantern":
			ci.draw_colored_polygon(_ellipse(c, Vector2(r * 0.7, r * 0.8), 16), col)
			for k in 3:
				ci.draw_line(c + Vector2(-r * 0.7, -r * 0.4 + k * r * 0.4), c + Vector2(r * 0.7, -r * 0.4 + k * r * 0.4), Color(ink, 0.35 * alpha), w * 0.6)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.35, -r * 0.95), Vector2(r * 0.7, r * 0.18)), ink)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.35, r * 0.78), Vector2(r * 0.7, r * 0.18)), ink)
			ci.draw_circle(c, r * 0.2, Color(1, 0.85, 0.5, 0.7 * alpha))
		"crab":
			var body := PackedVector2Array()
			for k in 13:
				var a := PI + PI * k / 12.0
				body.append(c + Vector2(cos(a) * r * 0.7, sin(a) * r * 0.55 + r * 0.2))
			ci.draw_colored_polygon(body, col)
			for s in [-1.0, 1.0]:
				for k in 3:
					ci.draw_line(c + Vector2(s * r * (0.3 + k * 0.15), r * 0.2), c + Vector2(s * r * (0.6 + k * 0.15), r * 0.6), col.darkened(0.2), w)
				ci.draw_circle(c + Vector2(s * r * 0.8, -r * 0.35), r * 0.22, col)
			ci.draw_circle(c + Vector2(-r * 0.2, -r * 0.15), r * 0.07, ink)
			ci.draw_circle(c + Vector2(r * 0.2, -r * 0.15), r * 0.07, ink)
		"hat":
			ci.draw_colored_polygon(_ellipse(c + Vector2(0, r * 0.25), Vector2(r, r * 0.35), 18), col)
			ci.draw_colored_polygon(_ellipse(c + Vector2(0, -r * 0.05), Vector2(r * 0.5, r * 0.45), 14, 0.0, false, true), col.darkened(0.06))
			ci.draw_line(c + Vector2(-r * 0.5, r * 0.05), c + Vector2(r * 0.5, r * 0.05), Color(C_ROSE, alpha), w * 1.6)
		"stone":
			ci.draw_colored_polygon(_ellipse(c, Vector2(r * 0.9, r * 0.65), 16, 0.08), col)
			ci.draw_arc(c + Vector2(-r * 0.15, -r * 0.1), r * 0.45, PI * 1.1, PI * 1.5, 6, hi, w)
			for k in 2:
				ci.draw_arc(c + Vector2(r * (0.1 + 0.3 * k), -r * 0.9), r * 0.18, PI * 0.5, PI * 1.5, 6, Color(C_ROSE, 0.6 * alpha), w * 0.8)
		"round":
			ci.draw_circle(c, r * 0.8, col)
			ci.draw_circle(c + Vector2(-r * 0.25, -r * 0.25), r * 0.15, hi)
			ci.draw_colored_polygon(_ellipse(c + Vector2(r * 0.35, -r * 0.8), Vector2(r * 0.3, r * 0.14), 10), Color("#6c9a4a", alpha))
		"spiral":
			ci.draw_circle(c, r * 0.85, col)
			var sp := PackedVector2Array()
			for k in 40:
				var a := k * 0.42
				sp.append(c + Vector2(cos(a), sin(a)) * r * 0.8 * (k / 40.0))
			ci.draw_polyline(sp, Color(col.darkened(0.45), alpha), w)
		"tin":
			ci.draw_circle(c, r * 0.85, col)
			ci.draw_arc(c, r * 0.85, 0, TAU, 24, Color(C_GOLD, alpha), w * 1.4)
			ci.draw_arc(c, r * 0.55, 0, TAU, 20, Color(C_PAPER, 0.7 * alpha), w)
		"jar":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.45), Vector2(r * 1.1, r * 1.3)), Color(col, 0.95 * alpha))
			ci.draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.45), Vector2(r * 1.1, r * 1.3)), ink, false, w)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.45, -r * 0.8), Vector2(r * 0.9, r * 0.32)), Color("#a8835a", alpha))
			for k in 4:
				ci.draw_colored_polygon(_star(c + Vector2(-r * 0.25 + (k % 2) * r * 0.5, r * 0.05 + (k / 2) * r * 0.4), r * 0.13), Color(C_GOLD.darkened(0.15), alpha))
		_:
			ci.draw_circle(c, r * 0.8, col)


# --- Controls ---------------------------------------------------------------

## The pocket, offered to one person. Emits picked(item), or picked("") for "keep it in my pocket".
## Buttons answer emit_signal("pressed"); keys 1-9 pick, Esc keeps.
static func make_picker(save: Dictionary, id: String, font_scale := 1.0) -> Control:
	var p := Picker.new()
	p.build(save, id, font_scale)
	return p


## The "What they like" page: a log-book spread drawn in code. Emits closed when Back is pressed (or Esc).
static func make_page(save: Dictionary, font_scale := 1.0) -> Control:
	var p := Page.new()
	p.build(save, font_scale)
	return p


class ItemIcon extends Control:
	var it := ""
	var alpha := 1.0
	var mark := ""   # "love" draws a small heart on the corner

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.36
		Self.draw_item(self, it, size / 2.0, r, alpha)
		if mark == "love":
			draw_colored_polygon(Self._heart(Vector2(size.x - r * 0.4, r * 0.45), r * 0.42), C_ROSE)


class Picker extends Control:
	signal picked(item: String)
	## Short taste words for the tiles (the tooltip has the whole sentence).
	const TILE_MARK := {"love": "♥ loves it", "like": "likes it", "shrug": "not for them", "": "?"}
	var buttons: Array = []
	var keep: Button
	var _done := false

	func build(save: Dictionary, id: String, fs: float) -> void:
		name = "GiftPicker"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		var dim := ColorRect.new()
		dim.color = Color(0.07, 0.04, 0.09, 0.55)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(dim)
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(C_PAPER, 0.98)
		sb.set_corner_radius_all(14)
		sb.set_border_width_all(3)
		sb.border_color = Color(String(D.CAST[id].color))
		sb.set_content_margin_all(18)
		pc.add_theme_stylebox_override("panel", sb)
		pc.position = Vector2(290, 60)
		pc.custom_minimum_size = Vector2(700, 0)
		add_child(pc)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 8)
		pc.add_child(v)
		var who: String = D.CAST[id].name
		v.add_child(Self._lbl("Something from your pocket for %s?" % who, 24, F_TITLE, C_PLUM, fs))
		v.add_child(Self._lbl("One gift an evening. You find out what they like by giving.", 17, F_HAND, Color(C_INK, 0.7), fs))
		# Q5 follow-up (21 Dec): the pocket is laid out on a cloth as tiles (the thing drawn big, its name and what
		# you know under it), four across, instead of a column of buttons.
		var n_items := Self.pocket_list(save).size()
		var tile_h := 112.0 + 40.0 * (fs - 1.0)
		var scr := ScrollContainer.new()
		scr.custom_minimum_size = Vector2(664, minf(440.0, (tile_h + 8.0) * ceilf(n_items / 4.0) + 14.0))
		scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		v.add_child(scr)
		var cloth := PanelContainer.new()
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(String(D.CAST[id].color)).lerp(C_PAPER, 0.78)
		csb.set_corner_radius_all(10)
		csb.set_content_margin_all(6)
		cloth.add_theme_stylebox_override("panel", csb)
		cloth.custom_minimum_size = Vector2(652, 0)
		scr.add_child(cloth)
		var list := GridContainer.new()
		list.columns = 4
		list.add_theme_constant_override("h_separation", 8)
		list.add_theme_constant_override("v_separation", 8)
		cloth.add_child(list)
		var p := Self.pocket(save)
		var k := 0
		for it in Self.pocket_list(save):
			k += 1
			var kn := Self.known(save, id, it)
			var count: int = int(p[it])
			var b := Button.new()
			b.text = "%s%s%s\n%s" % [("%d · " % k) if k <= 9 else "", GD.ITEMS[it].name, ("  x%d" % count) if count > 1 else "", TILE_MARK[kn]]
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.custom_minimum_size = Vector2(154, tile_h)
			b.tooltip_text = "%s. %s: %s." % [Self._cap(String(GD.ITEMS[it].find)), D.CAST[id].name, GD.MARK[kn]]
			_style(b, fs, kn == "love")
			b.add_theme_font_size_override("font_size", int(round(14 * fs)))
			for st in ["normal", "hover", "pressed", "focus"]:   # room for the thing above the words
				var sb2: StyleBoxFlat = b.get_theme_stylebox(st)
				sb2.content_margin_top = 58.0
				sb2.content_margin_left = 6.0
				sb2.content_margin_right = 6.0
				sb2.content_margin_bottom = 6.0
			b.pressed.connect(_pick.bind(it))
			list.add_child(b)
			var ic := ItemIcon.new()
			ic.it = it
			ic.mark = kn
			ic.position = Vector2(77.0 - 28.0, 3.0)
			ic.size = Vector2(56, 56)
			b.add_child(ic)
			buttons.append(b)
		keep = Button.new()
		keep.text = "Keep it in your pocket for now"
		_style(keep, fs, false)
		keep.pressed.connect(_pick.bind(""))
		v.add_child(keep)

	func _pick(it: String) -> void:
		if _done:
			return
		_done = true
		picked.emit(it)

	func _unhandled_input(e: InputEvent) -> void:
		if not (e is InputEventKey) or not e.pressed or e.echo:
			return
		if e.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			keep.pressed.emit()
		elif e.keycode >= KEY_1 and e.keycode <= KEY_9:
			var n: int = e.keycode - KEY_1
			if n < buttons.size():
				get_viewport().set_input_as_handled()
				buttons[n].pressed.emit()

	func _style(b: Button, fs: float, warm: bool) -> void:
		b.add_theme_font_override("font", load(F_BODY))
		b.add_theme_font_size_override("font_size", int(round(18 * fs)))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for st in ["normal", "hover", "pressed", "focus"]:
			var s := StyleBoxFlat.new()
			s.bg_color = Color("#fbf3e4") if st == "normal" else (Color("#fde7ea") if st != "focus" else Color(0, 0, 0, 0))
			s.set_corner_radius_all(10)
			s.set_border_width_all(2)
			s.border_color = C_ROSE if (warm or st != "normal") else Color(C_INK, 0.25)
			s.set_content_margin_all(10)
			s.draw_center = st != "focus"
			b.add_theme_stylebox_override(st, s)
		b.add_theme_color_override("font_color", C_INK)
		b.add_theme_color_override("font_hover_color", C_INK)
		b.add_theme_color_override("font_pressed_color", C_INK)
		b.add_theme_color_override("font_focus_color", C_INK)


class Board extends Control:
	## The right page: one person's 24 things, 6 x 4, each with what you have learned.
	signal hovered(item: String)
	var save: Dictionary
	var id := ""
	var font: Font
	var fs := 1.0
	const COLS := 6
	const CELL := Vector2(86, 104)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		custom_minimum_size = Vector2(CELL.x * COLS, CELL.y * 4)

	func cell_at(p: Vector2) -> String:
		var cx := int(p.x / CELL.x)
		var cy := int(p.y / CELL.y)
		var k := cy * COLS + cx
		if p.x < 0 or p.y < 0 or cx >= COLS or k < 0 or k >= GD.ORDER.size():
			return ""
		return GD.ORDER[k]

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			hovered.emit(cell_at(e.position))

	func _draw() -> void:
		var seen := Self._dict(save, "gift_seen")
		for k in GD.ORDER.size():
			var it: String = GD.ORDER[k]
			var o := Vector2((k % COLS) * CELL.x, (k / COLS) * CELL.y)
			var c := o + Vector2(CELL.x / 2.0, 34)
			var kn := Self.known(save, id, it)
			var found := int(seen.get(it, 0)) > 0 or kn != ""
			if kn == "love":
				draw_circle(c, 31, Color(C_ROSE, 0.18))
			if found:
				Self.draw_item(self, it, c, 22, 1.0 if kn != "shrug" else 0.5)
			else:
				draw_arc(c, 22, 0, TAU, 24, Color(C_INK, 0.3), 1.5)
				draw_string(font, c + Vector2(-6, 9), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(C_INK, 0.35))
			var nm: String = GD.ITEMS[it].short if found else "not found"
			draw_string(font, o + Vector2(2, 76), nm, HORIZONTAL_ALIGNMENT_CENTER, CELL.x - 4, int(14 * minf(fs, 1.15)), Color(C_INK, 0.85 if found else 0.4))
			var mk: String = {"love": "♥ loves", "like": "likes", "shrug": "shrug", "": "?"}[kn]
			var mc := C_ROSE.darkened(0.2) if kn == "love" else (C_PLUM if kn == "like" else Color(C_INK, 0.45))
			draw_string(font, o + Vector2(2, 96), mk, HORIZONTAL_ALIGNMENT_CENTER, CELL.x - 4, int(14 * minf(fs, 1.15)), mc)


## One of them on the "What they like" page: her together place as a postcard, her name, what you have learned,
## her known favourites drawn along the bottom of the picture. The one shown on the right is lifted and ringed.
class LikeCard extends Button:
	var page: Control
	var id := ""
	var tilt := 0.0
	var _tex: Texture2D

	func _init() -> void:
		flat = true
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		for sig in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
			sig.connect(queue_redraw)

	func _ready() -> void:
		for pth in ["res://assets/scenes/%s_together.png" % id, "res://assets/art/banner_%s.jpg" % id]:
			if ResourceLoader.exists(pth):
				_tex = load(pth)
				break

	func _draw() -> void:
		var on: bool = page != null and String(page.sel) == id
		var lit := on or is_hovered() or has_focus()
		var fs: float = minf(float(page.fs) if page else 1.0, 1.5)
		var hand: Font = load(F_HAND)
		draw_set_transform(size * 0.5, tilt, Vector2.ONE)
		var r := Rect2(-size * 0.5 + Vector2(0, -5.0 if lit else 0.0), size)
		draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0, 0, 0, 0.3))
		draw_rect(r, Color("#fbf6ec"))
		var img := Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12.0, (r.size.x - 12.0) * 0.56))
		if _tex:
			var ts := _tex.get_size()
			var src := Rect2(Vector2(0, ts.y * 0.05), Vector2(ts.x, ts.x * img.size.y / img.size.x))
			draw_texture_rect_region(_tex, img, src)
		draw_rect(Rect2(img.position.x, img.end.y, img.size.x, 3.0), Color(String(D.CAST[id].color)))
		var favs: Array = Self.favourites(page.save, id) if page else []
		for k in mini(favs.size(), 4):   # her known favourites, drawn on a strip along the picture's foot
			var c := Vector2(img.position.x + 18.0 + k * 30.0, img.end.y - 14.0)
			draw_circle(c, 13.0, Color("#fbf6ec", 0.9))
			Self.draw_item(self, favs[k], c, 10.0)
		var lv := 0
		var lk := 0
		var sh := 0
		for it in GD.ORDER:
			match Self.known(page.save, id, it):
				"love": lv += 1
				"like": lk += 1
				"shrug": sh += 1
		var y := img.end.y + 6.0
		var nz := int(round(24 * fs))
		draw_string(hand, Vector2(r.position.x + 8.0, y + hand.get_ascent(nz)), String(D.CAST[id].name), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16.0, nz, C_INK)
		y += hand.get_height(nz) * 0.9
		var sz := int(round(16 * fs))
		var l1 := "♥ %d   likes %d   shrugs %d" % [lv, lk, sh]
		while sz > 11 and hand.get_string_size(l1, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > r.size.x - 14.0:
			sz -= 1
		draw_string(hand, Vector2(r.position.x + 8.0, y + hand.get_ascent(sz)), l1, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 14.0, sz, C_ROSE.darkened(0.2))
		y += hand.get_height(sz) * 0.9
		draw_string(hand, Vector2(r.position.x + 8.0, y + hand.get_ascent(sz)), "%d still to learn" % (GD.ORDER.size() - lv - lk - sh), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 14.0, sz, Color(C_INK, 0.6))
		draw_circle(Vector2(0, r.position.y + 3.0), 4.5, C_ROSE)   # the pin
		if lit:
			draw_rect(r.grow(2.0), Color("#e8b45a"), false, 2.5 if on else 1.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class Page extends Control:
	signal closed
	var save: Dictionary
	var fs := 1.0
	var sel := ""
	var board: Board
	var who_lbl: Label
	var sum_lbl: Label
	var hint_lbl: Label
	var rows: Dictionary = {}
	var back: Button

	func build(s: Dictionary, font_scale: float) -> void:
		save = s
		fs = font_scale
		name = "GiftPage"
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var bg := ColorRect.new()
		bg.color = Color("#22152f")
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
		var book := LogBook.new()
		book.font_hand = load(F_HAND)
		book.page_no = 77
		book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(book)
		var head := Self._lbl("Ship's Log · what they like", 26, F_TITLE, C_PAPER, 1.0)
		head.autowrap_mode = TextServer.AUTOWRAP_OFF
		head.position = Vector2(30, 18)
		add_child(head)
		var left := VBoxContainer.new()
		left.position = Vector2(60, 80)
		left.custom_minimum_size = Vector2(560, 0)
		left.add_theme_constant_override("separation", 4)
		add_child(left)
		left.add_child(Self._lbl("What they like", 26, F_TITLE, C_PLUM, fs))
		left.add_child(Self._lbl("Give a found thing and their face tells you. Every answer is written here.", 16, F_HAND, Color(C_INK, 0.7), fs))
		# Q5 follow-up (21 Dec): the five of them as postcards pinned on the page (it was a list of names and counts).
		var n := D.ORDER.size()
		var cols := 3 if n > 4 else maxi(1, n)
		var cw := 172.0
		var ch := 186.0 + 26.0 * (minf(fs, 1.5) - 1.0)
		var top := 166.0 + 20.0 * (minf(fs, 1.5) - 1.0)
		for i in n:
			var id: String = D.ORDER[i]
			var row := i / cols
			var in_row := mini(cols, n - row * cols)
			var x0 := 340.0 - (in_row * cw + (in_row - 1) * 16.0) * 0.5
			var b := LikeCard.new()
			b.page = self
			b.id = id
			b.tilt = [-0.03, 0.025, -0.015, 0.035, -0.025][i % 5]
			b.position = Vector2(x0 + (i % cols) * (cw + 16.0), top + row * (ch + 16.0))
			b.size = Vector2(cw, ch)
			b.pressed.connect(select.bind(id))
			add_child(b)
			rows[id] = b
		var right := VBoxContainer.new()
		right.position = Vector2(680, 80)
		right.custom_minimum_size = Vector2(520, 0)
		right.add_theme_constant_override("separation", 4)
		add_child(right)
		who_lbl = Self._lbl("", 26, F_TITLE, C_PLUM, fs)
		right.add_child(who_lbl)
		sum_lbl = Self._lbl("", 16, F_HAND, Color(C_INK, 0.75), fs)
		right.add_child(sum_lbl)
		board = Board.new()
		board.save = save
		board.font = load(F_BODY)
		board.fs = fs
		board.hovered.connect(_hover)
		right.add_child(board)
		hint_lbl = Self._lbl("", 15, F_HAND, Color(C_INK, 0.75), fs)
		hint_lbl.custom_minimum_size = Vector2(516, 0)
		right.add_child(hint_lbl)
		back = Button.new()
		back.text = "Back"
		back.position = Vector2(30, 682)
		back.add_theme_font_override("font", load(F_BODY))
		back.add_theme_font_size_override("font_size", int(round(16 * fs)))
		back.pressed.connect(func(): closed.emit())
		add_child(back)
		var first := "aria"
		for id in D.ORDER:
			if Self.known_count(save, id) > 0:
				first = id
				break
		select(first)

	func row_text(id: String) -> String:
		var lv := 0
		var lk := 0
		var sh := 0
		for it in GD.ORDER:
			match Self.known(save, id, it):
				"love": lv += 1
				"like": lk += 1
				"shrug": sh += 1
		var left: int = GD.ORDER.size() - lv - lk - sh
		return "%s%s    ♥ %d  ·  likes %d  ·  shrugs %d  ·  %d to learn" % ["▸ " if id == sel else "", D.CAST[id].name, lv, lk, sh, left]

	func select(id: String) -> void:
		sel = id
		for k in rows:
			rows[k].tooltip_text = row_text(k).trim_prefix("▸ ")
			rows[k].queue_redraw()
		board.id = id
		board.queue_redraw()
		who_lbl.text = D.CAST[id].name
		var favs: Array = []
		for it in Self.favourites(save, id):
			favs.append(String(GD.ITEMS[it].name).to_lower())
		sum_lbl.text = ("Loves: %s." % ", ".join(favs)) if not favs.is_empty() else "No favourites found yet. Something from your pocket will tell you."
		hint_lbl.text = "Point at a thing to read about it."

	func _hover(it: String) -> void:
		if it == "":
			return
		var kn := Self.known(save, sel, it)
		var found := int(Self._dict(save, "gift_seen").get(it, 0)) > 0 or kn != ""
		if not found:
			hint_lbl.text = "Something you haven't found yet. Keep going out."
			return
		var I: Dictionary = GD.ITEMS[it]
		hint_lbl.text = "%s: %s. %s" % [I.name, I.find, ("%s: %s." % [D.CAST[sel].name, GD.MARK[kn]]) if kn != "" else "You don't know yet what %s thinks of it." % D.CAST[sel].name]

	func _unhandled_input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			closed.emit()


# --- Helpers ----------------------------------------------------------------

static func _lbl(t: String, sz: int, font_path: String, col: Color, fs: float) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", load(font_path))
	l.add_theme_font_size_override("font_size", int(round(sz * fs)))
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _dict(save: Dictionary, key: String) -> Dictionary:
	if not save.has(key) or not (save[key] is Dictionary):
		save[key] = {}
	return save[key]


static func _cap(s: String) -> String:
	return s if s.is_empty() else s.left(1).to_upper() + s.substr(1)


static func _ellipse(c: Vector2, rad: Vector2, n: int, wobble := 0.0, closed := false, top_only := false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var count := n + (1 if closed else 0)
	for k in count:
		var a := (PI + PI * k / float(n - 1)) if top_only else TAU * k / float(n)
		var wv := 1.0 + wobble * sin(a * 3.0)
		pts.append(c + Vector2(cos(a) * rad.x, sin(a) * rad.y) * wv)
	return pts


static func _egg(c: Vector2, r: float, closed := false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in (21 if closed else 20):
		var a := TAU * k / 20.0
		var y := sin(a)
		pts.append(c + Vector2(cos(a) * r * (0.62 + 0.1 * y), y * r * 0.85))
	return pts


static func _heart(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 24:
		var t := TAU * k / 24.0
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
		pts.append(c + Vector2(x, y) * (r / 17.0))
	return pts


static func _star(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2.0 + PI * k / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	return pts
