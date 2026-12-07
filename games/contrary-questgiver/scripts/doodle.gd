extends RefCounted
## Doodles in ink and watercolour, all drawn in code: adventurer portraits, Laura, talent and place
## icons, and the Lost & Found trinkets and stickers.

const I := preload("res://scripts/ink.gd")


# --- Portraits -------------------------------------------------------------------------------

## look: {head, skin, hair [style, colour], hat, coat, extra}. s = scale (1.0 is a ~70 px head).
static func face(ci: CanvasItem, c: Vector2, s: float, look: Dictionary, seed_value: int, mood := "smile") -> void:
	var ink := I.ink()
	var skin := Color(look.get("skin", "#f0c8a8"))
	var hair: Array = look.get("hair", ["short", "#5a4030"])
	var hcol := Color(hair[1])
	var coat := Color(look.get("coat", "#9cc3e0"))
	var head: String = look.get("head", "round")
	var rx := 26.0 * s
	var ry := 28.0 * s
	match head:
		"long": rx = 22.0 * s; ry = 32.0 * s
		"square": rx = 28.0 * s; ry = 27.0 * s
		"tiny": rx = 21.0 * s; ry = 22.0 * s
	# shoulders / coat
	var sh := PackedVector2Array([c + Vector2(-46, ry + 34) * Vector2(s, 1) , c + Vector2(-38 * s, ry + 4 * s), c + Vector2(0, ry + 10 * s),
		c + Vector2(38 * s, ry + 4 * s), c + Vector2(46 * s, ry + 34)])
	I.wash(ci, PackedVector2Array([sh[0], sh[1], sh[2], sh[3], sh[4]]), coat, seed_value + 1, 1.3)
	ci.draw_polyline(I.wobble(PackedVector2Array([sh[0], sh[1], sh[2], sh[3], sh[4]]), seed_value + 2), ink, 2.0 * s, true)
	# hair behind the head
	match hair[0]:
		"long", "braids", "ponytail":
			I.wash(ci, PackedVector2Array([c + Vector2(-rx - 5 * s, -ry * 0.4), c + Vector2(rx + 5 * s, -ry * 0.4), c + Vector2(rx + 8 * s, ry + 12 * s), c + Vector2(-rx - 8 * s, ry + 12 * s)]), hcol, seed_value + 3, 1.4)
		"veil":
			I.wash_circle(ci, c + Vector2(0, 4 * s), rx + 9 * s, Color("#f7f7f2"), seed_value + 3, ry + 12 * s, 2.0)
			I.circle(ci, c + Vector2(0, 4 * s), rx + 9 * s, ink, 1.6 * s, seed_value + 4, ry + 12 * s)
		"beard":
			pass
	# head
	I.wash_circle(ci, c, rx, skin, seed_value + 5, ry, 1.8)
	I.circle(ci, c, rx, ink, 2.2 * s, seed_value + 6, ry)
	# face
	var ey := c.y - 2 * s
	var ex := 9.0 * s
	if mood == "worried":
		I.arc(ci, Vector2(c.x - ex, ey - 7 * s), 4 * s, 2 * s, PI * 1.1, PI * 0.6, ink, 1.4 * s, seed_value + 7)
		I.arc(ci, Vector2(c.x + ex, ey - 7 * s), 4 * s, 2 * s, PI * 1.3, PI * 0.6, ink, 1.4 * s, seed_value + 8)
	if look.get("extra", "") == "eyepatch":
		ci.draw_circle(Vector2(c.x + ex, ey), 5 * s, ink)
		I.line(ci, Vector2(c.x - rx, ey - 9 * s), Vector2(c.x + rx, ey - 4 * s), ink, 1.6 * s, seed_value + 9)
	else:
		ci.draw_circle(Vector2(c.x + ex, ey), 2.6 * s, ink)
	ci.draw_circle(Vector2(c.x - ex, ey), 2.6 * s, ink)
	match mood:
		"smile": I.arc(ci, Vector2(c.x, c.y + 8 * s), 8 * s, 5 * s, 0.2, PI - 0.4, ink, 1.8 * s, seed_value + 10)
		"grin": I.arc(ci, Vector2(c.x, c.y + 7 * s), 10 * s, 7 * s, 0.1, PI - 0.2, ink, 2.0 * s, seed_value + 10)
		"worried": I.arc(ci, Vector2(c.x, c.y + 16 * s), 6 * s, 3 * s, PI + 0.4, PI - 0.8, ink, 1.8 * s, seed_value + 10)
		_: I.line(ci, Vector2(c.x - 5 * s, c.y + 11 * s), Vector2(c.x + 5 * s, c.y + 11 * s), ink, 1.8 * s, seed_value + 10)
	var blush := I.ROSE
	I.wash_circle(ci, Vector2(c.x - 15 * s, c.y + 6 * s), 5 * s, blush, seed_value + 11, 3 * s, 1.2)
	I.wash_circle(ci, Vector2(c.x + 15 * s, c.y + 6 * s), 5 * s, blush, seed_value + 12, 3 * s, 1.2)
	# hair on top
	_hair(ci, c, s, rx, ry, hair[0], hcol, seed_value)
	_hat(ci, c, s, rx, ry, look.get("hat", "none"), seed_value)
	_extra(ci, c, s, rx, ry, look.get("extra", ""), seed_value)


static func _hair(ci: CanvasItem, c: Vector2, s: float, rx: float, ry: float, style: String, col: Color, sd: int) -> void:
	var ink := I.ink()
	var top := c + Vector2(0, -ry)
	match style:
		"short", "messy", "swoop", "bob", "long", "braids", "ponytail", "curly", "tuft", "puffs", "bun":
			var cap := I.ellipse_pts(c + Vector2(0, -ry * 0.35), rx + 2 * s, ry * 0.72, sd + 20, 1.2, PI, PI, 12)
			I.wash(ci, cap, col, sd + 21, 1.6)
			ci.draw_polyline(cap, ink, 1.8 * s, true)
	match style:
		"messy":
			var p := PackedVector2Array()
			for i in 7:
				p.append(top + Vector2(-rx + i * rx / 3.0, (-8 if i % 2 == 0 else 0) * s))
			ci.draw_polyline(I.wobble(p, sd + 22), ink, 1.8 * s, true)
		"swoop":
			I.arc(ci, top + Vector2(6 * s, 6 * s), rx * 0.9, 10 * s, PI, PI * 0.9, ink, 2.0 * s, sd + 22)
		"curly", "puffs":
			var n := 5 if style == "curly" else 2
			for i in n:
				var x := -rx * 0.8 + i * (rx * 1.6 / maxf(n - 1, 1))
				var r := (7.0 if style == "curly" else 13.0) * s
				var at := top + Vector2(x, (2 if style == "curly" else 0) * s)
				if style == "puffs":
					at = c + Vector2((-rx - 4 * s) if i == 0 else (rx + 4 * s), -ry * 0.75)
				I.wash_circle(ci, at, r, col, sd + 23 + i, -1, 1.6)
				I.circle(ci, at, r, ink, 1.6 * s, sd + 30 + i)
		"bun":
			I.wash_circle(ci, top + Vector2(0, -6 * s), 10 * s, col, sd + 24, -1, 1.6)
			I.circle(ci, top + Vector2(0, -6 * s), 10 * s, ink, 1.8 * s, sd + 25)
		"braids":
			for side in [-1, 1]:
				var p := PackedVector2Array()
				for i in 6:
					p.append(c + Vector2(side * (rx + 4 * s) + (2 if i % 2 else -2) * s, -ry * 0.2 + i * 9 * s))
				ci.draw_polyline(I.wobble(p, sd + 26 + side), ink, 2.0 * s, true)
		"ponytail":
			I.wash(ci, PackedVector2Array([c + Vector2(rx, -ry * 0.5), c + Vector2(rx + 18 * s, -ry * 0.1), c + Vector2(rx + 10 * s, ry * 0.8), c + Vector2(rx - 2 * s, 0)]), col, sd + 27, 1.6)
		"beard":
			var p := I.ellipse_pts(c + Vector2(0, ry * 0.45), rx * 0.95, ry * 0.75, sd + 28, 1.5, 0.0, PI, 12)
			I.wash(ci, p, col, sd + 29, 2.0)
			ci.draw_polyline(p, ink, 1.6 * s, true)
			I.arc(ci, Vector2(c.x, c.y + 9 * s), 7 * s, 3 * s, 0.3, PI - 0.6, ink, 1.6 * s, sd + 30)
		"bald":
			I.arc(ci, c + Vector2(-8 * s, -ry * 0.6), 6 * s, 3 * s, PI * 1.1, PI * 0.5, Color(1, 1, 1, 0.9), 2.0 * s, sd + 31)
			I.arc(ci, c + Vector2(-rx * 0.9, 0), 4 * s, 7 * s, PI * 0.5, PI, col, 3 * s, sd + 32)
			I.arc(ci, c + Vector2(rx * 0.9, 0), 4 * s, 7 * s, -PI * 0.5, PI, col, 3 * s, sd + 33)
		"tuft":
			for i in 3:
				I.line(ci, top + Vector2((i - 1) * 4 * s, 4 * s), top + Vector2((i - 1) * 7 * s, -9 * s), ink, 2.0 * s, sd + 34 + i)
		"bob":
			for side in [-1, 1]:
				I.wash(ci, PackedVector2Array([c + Vector2(side * rx * 0.7, -ry * 0.6), c + Vector2(side * (rx + 5 * s), -ry * 0.2), c + Vector2(side * (rx + 4 * s), ry * 0.5), c + Vector2(side * rx * 0.6, ry * 0.3)]), col, sd + 37 + side, 1.6)


static func _hat(ci: CanvasItem, c: Vector2, s: float, rx: float, ry: float, hat: String, sd: int) -> void:
	var ink := I.ink()
	var top := c + Vector2(0, -ry)
	match hat:
		"helm":
			var p := I.ellipse_pts(c + Vector2(0, -ry * 0.25), rx + 5 * s, ry * 0.95, sd + 40, 1.0, PI, PI, 14)
			I.wash(ci, p, Color("#aeb8c2"), sd + 41, 2.2)
			ci.draw_polyline(p, ink, 2.0 * s, true)
			I.line(ci, Vector2(c.x - rx - 5 * s, c.y - ry * 0.25), Vector2(c.x + rx + 5 * s, c.y - ry * 0.25), ink, 2.0 * s, sd + 42)
			I.wash(ci, PackedVector2Array([top + Vector2(-3 * s, -2 * s), top + Vector2(6 * s, -22 * s), top + Vector2(14 * s, -18 * s), top + Vector2(4 * s, 0)]), I.ROSE, sd + 43, 2.0)
		"wizard":
			var p := PackedVector2Array([c + Vector2(-rx - 10 * s, -ry * 0.55), top + Vector2(14 * s, -46 * s), c + Vector2(rx + 10 * s, -ry * 0.55)])
			I.wash(ci, p, Color("#6f7fc4"), sd + 44, 1.8)
			ci.draw_polyline(I.wobble(p, sd + 45), ink, 2.0 * s, true)
			I.line(ci, p[0], p[2], ink, 2.0 * s, sd + 46)
			_star(ci, top + Vector2(4 * s, -18 * s), 5 * s, I.BUTTER, sd + 47)
		"hood":
			var p := I.ellipse_pts(c + Vector2(0, -2 * s), rx + 8 * s, ry + 8 * s, sd + 48, 1.2, PI * 0.95, PI * 1.1, 14)
			ci.draw_polyline(p, ink, 2.2 * s, true)
			I.wash(ci, p, Color("#7fa36b"), sd + 49, 1.4)
		"furs":
			I.wash_rect(ci, Rect2(c + Vector2(-rx - 4 * s, -ry - 4 * s), Vector2(rx * 2 + 8 * s, 14 * s)), Color("#b5835a"), sd + 50, 2.0)
			for i in 6:
				I.line(ci, top + Vector2(-rx + i * rx * 0.4, -2 * s), top + Vector2(-rx + i * rx * 0.4 + 3 * s, 8 * s), ink, 1.4 * s, sd + 51 + i)
		"beret":
			I.wash_circle(ci, top + Vector2(6 * s, 2 * s), rx * 0.85, Color("#c45e6e"), sd + 57, 9 * s, 2.0)
			I.circle(ci, top + Vector2(6 * s, 2 * s), rx * 0.85, ink, 1.8 * s, sd + 58, 9 * s)
		"captain":
			I.wash_rect(ci, Rect2(top + Vector2(-rx * 0.9, -12 * s), Vector2(rx * 1.8, 16 * s)), Color("#2f5a7a"), sd + 59, 2.0)
			I.rect(ci, Rect2(top + Vector2(-rx * 0.9, -12 * s), Vector2(rx * 1.8, 16 * s)), ink, 1.8 * s, sd + 60, 2)
			I.line(ci, top + Vector2(-rx - 4 * s, 5 * s), top + Vector2(rx + 4 * s, 5 * s), ink, 2.4 * s, sd + 61)
			_star(ci, top + Vector2(0, -4 * s), 4 * s, I.GOLD, sd + 62)
		"goggles":
			for side in [-1, 1]:
				I.wash_circle(ci, top + Vector2(side * 9 * s, 10 * s), 7 * s, I.SKY, sd + 63 + side, -1, 1.8)
				I.circle(ci, top + Vector2(side * 9 * s, 10 * s), 7 * s, ink, 1.8 * s, sd + 65 + side)
		"straw":
			I.wash_circle(ci, top + Vector2(0, 8 * s), rx + 18 * s, Color("#e8cf7a"), sd + 67, 8 * s, 2.0)
			I.circle(ci, top + Vector2(0, 8 * s), rx + 18 * s, ink, 1.8 * s, sd + 68, 8 * s)
			I.wash_circle(ci, top + Vector2(0, -2 * s), rx * 0.7, Color("#e8cf7a"), sd + 69, 11 * s, 2.0)
			I.arc(ci, top + Vector2(0, -2 * s), rx * 0.7, 11 * s, PI, PI, ink, 1.8 * s, sd + 70)


static func _extra(ci: CanvasItem, c: Vector2, s: float, rx: float, ry: float, extra: String, sd: int) -> void:
	var ink := I.ink()
	match extra:
		"moustache":
			I.arc(ci, c + Vector2(-5 * s, 6 * s), 6 * s, 3 * s, PI * 1.0, PI * 0.9, ink, 2.6 * s, sd + 80)
			I.arc(ci, c + Vector2(5 * s, 6 * s), 6 * s, 3 * s, PI * 1.1, PI * 0.9, ink, 2.6 * s, sd + 81)
		"scar":
			I.line(ci, c + Vector2(10 * s, -12 * s), c + Vector2(18 * s, 2 * s), I.TERRA, 2.0 * s, sd + 82)
		"freckles":
			for i in 6:
				ci.draw_circle(c + Vector2((-14 + (i % 3) * 3 + (14 if i >= 3 else 0)) * s, (3 + (i % 2) * 2) * s), 1.0 * s, I.TERRA)
		"glasses":
			for side in [-1, 1]:
				I.circle(ci, c + Vector2(side * 9 * s, -2 * s), 6 * s, ink, 1.5 * s, sd + 83 + side)
			I.line(ci, c + Vector2(-3 * s, -2 * s), c + Vector2(3 * s, -2 * s), ink, 1.4 * s, sd + 85)
		"feather":
			I.wash(ci, PackedVector2Array([c + Vector2(rx - 4 * s, -ry * 0.6), c + Vector2(rx + 18 * s, -ry - 14 * s), c + Vector2(rx + 4 * s, -ry * 0.5)]), I.SAGE, sd + 86, 2.0)
			I.line(ci, c + Vector2(rx - 4 * s, -ry * 0.55), c + Vector2(rx + 16 * s, -ry - 12 * s), ink, 1.4 * s, sd + 87)
		"rosy":
			I.wash_circle(ci, c + Vector2(-15 * s, 6 * s), 7 * s, I.ROSE, sd + 88, 4 * s, 1.6)
			I.wash_circle(ci, c + Vector2(15 * s, 6 * s), 7 * s, I.ROSE, sd + 89, 4 * s, 1.6)
		"bandage":
			I.wash_rect(ci, Rect2(c + Vector2(-20 * s, -14 * s), Vector2(12 * s, 6 * s)), Color("#f5f0e6"), sd + 90, 2.5)
			I.rect(ci, Rect2(c + Vector2(-20 * s, -14 * s), Vector2(12 * s, 6 * s)), ink, 1.2 * s, sd + 91, 1)
		"earring":
			I.circle(ci, c + Vector2(-rx + 1 * s, 10 * s), 3 * s, I.GOLD, 1.8 * s, sd + 92)
		"stars":
			_star(ci, c + Vector2(-rx - 8 * s, -ry * 0.5), 4 * s, I.BUTTER, sd + 93)
			_star(ci, c + Vector2(rx + 10 * s, -ry * 0.1), 3 * s, I.BUTTER, sd + 94)
		"bee":
			var b := c + Vector2(rx + 12 * s, -ry * 0.4)
			I.wash_circle(ci, b, 4 * s, I.BUTTER, sd + 95, 3 * s, 2.0)
			I.circle(ci, b, 4 * s, ink, 1.2 * s, sd + 96, 3 * s)
			I.circle(ci, b + Vector2(-2 * s, -4 * s), 2.5 * s, ink, 1.0 * s, sd + 97)
			I.circle(ci, b + Vector2(2 * s, -4 * s), 2.5 * s, ink, 1.0 * s, sd + 98)
		"lute", "basket":
			pass


## Laura, after her Starchasers v3 look: honey-blond wavy hair with a braid, a quill tucked behind the
## ear, a crimson long coat with gold trim and a white cravat.
static func laura(ci: CanvasItem, c: Vector2, s: float, seed_value: int, mood := "smile") -> void:
	var ink := I.ink()
	var hair := Color("#d9a04a")
	# hair behind
	I.wash(ci, PackedVector2Array([c + Vector2(-34 * s, -10 * s), c + Vector2(34 * s, -10 * s), c + Vector2(38 * s, 44 * s), c + Vector2(-38 * s, 46 * s)]), hair, seed_value + 1, 1.5)
	# coat
	var sh := PackedVector2Array([c + Vector2(-58 * s, 80 * s), c + Vector2(-44 * s, 36 * s), c + Vector2(0, 44 * s), c + Vector2(44 * s, 36 * s), c + Vector2(58 * s, 80 * s)])
	I.wash(ci, sh, I.CRIMSON, seed_value + 2, 1.5)
	ci.draw_polyline(I.wobble(sh, seed_value + 3), ink, 2.0 * s, true)
	I.line(ci, c + Vector2(-14 * s, 44 * s), c + Vector2(-20 * s, 80 * s), I.GOLD, 2.4 * s, seed_value + 4)
	I.line(ci, c + Vector2(14 * s, 44 * s), c + Vector2(20 * s, 80 * s), I.GOLD, 2.4 * s, seed_value + 5)
	# cravat
	I.wash(ci, PackedVector2Array([c + Vector2(-10 * s, 34 * s), c + Vector2(10 * s, 34 * s), c + Vector2(6 * s, 56 * s), c + Vector2(-6 * s, 56 * s)]), Color("#ffffff"), seed_value + 6, 2.4)
	ci.draw_polyline(I.wobble(PackedVector2Array([c + Vector2(-10 * s, 34 * s), c + Vector2(0, 56 * s), c + Vector2(10 * s, 34 * s)]), seed_value + 7), ink, 1.6 * s, true)
	# head
	var skin := Color("#f3cfae")
	I.wash_circle(ci, c, 25 * s, skin, seed_value + 8, 28 * s, 1.8)
	I.circle(ci, c, 25 * s, ink, 2.2 * s, seed_value + 9, 28 * s)
	# fringe, waves
	var cap := I.ellipse_pts(c + Vector2(0, -10 * s), 28 * s, 20 * s, seed_value + 10, 1.2, PI, PI, 12)
	I.wash(ci, cap, hair, seed_value + 11, 1.8)
	ci.draw_polyline(cap, ink, 1.8 * s, true)
	for side in [-1, 1]:
		var p := PackedVector2Array()
		for i in 6:
			p.append(c + Vector2(side * (28 + (3 if i % 2 else -2)) * s, -6 * s + i * 9 * s))
		ci.draw_polyline(I.wobble(p, seed_value + 12 + side), ink, 1.8 * s, true)
	# braid over the shoulder
	for i in 4:
		I.circle(ci, c + Vector2(-26 * s + i * 2 * s, 34 * s + i * 9 * s), 5 * s, ink, 1.4 * s, seed_value + 14 + i, 4 * s)
		I.wash_circle(ci, c + Vector2(-26 * s + i * 2 * s, 34 * s + i * 9 * s), 5 * s, hair, seed_value + 18 + i, 4 * s, 1.6)
	# quill behind the right ear
	I.wash(ci, PackedVector2Array([c + Vector2(20 * s, -6 * s), c + Vector2(44 * s, -40 * s), c + Vector2(48 * s, -34 * s), c + Vector2(24 * s, 0)]), Color("#f7f2e8"), seed_value + 22, 2.6)
	I.line(ci, c + Vector2(20 * s, -2 * s), c + Vector2(46 * s, -38 * s), ink, 1.6 * s, seed_value + 23)
	# face
	ci.draw_circle(c + Vector2(-9 * s, 0), 2.6 * s, ink)
	ci.draw_circle(c + Vector2(9 * s, 0), 2.6 * s, ink)
	I.arc(ci, c + Vector2(-9 * s, -7 * s), 4 * s, 2 * s, PI * 1.15, PI * 0.7, ink, 1.3 * s, seed_value + 24)
	I.arc(ci, c + Vector2(9 * s, -7 * s), 4 * s, 2 * s, PI * 1.15, PI * 0.7, ink, 1.3 * s, seed_value + 25)
	match mood:
		"grin": I.arc(ci, c + Vector2(0, 9 * s), 9 * s, 6 * s, 0.1, PI - 0.2, ink, 2.0 * s, seed_value + 26)
		"think": I.line(ci, c + Vector2(-4 * s, 13 * s), c + Vector2(5 * s, 12 * s), ink, 1.8 * s, seed_value + 26)
		_: I.arc(ci, c + Vector2(0, 10 * s), 7 * s, 4 * s, 0.25, PI - 0.5, ink, 1.8 * s, seed_value + 26)
	I.wash_circle(ci, c + Vector2(-15 * s, 8 * s), 5 * s, I.ROSE, seed_value + 27, 3 * s, 1.3)
	I.wash_circle(ci, c + Vector2(15 * s, 8 * s), 5 * s, I.ROSE, seed_value + 28, 3 * s, 1.3)


# --- Icons -----------------------------------------------------------------------------------

static func icon(ci: CanvasItem, kind: String, c: Vector2, s: float, seed_value: int, hidden := false) -> void:
	var ink := I.ink()
	if hidden:
		I.wash_circle(ci, c, 11 * s, I.PAPER_DEEP, seed_value, -1, 2.0)
		I.circle(ci, c, 11 * s, I.INK_SOFT, 1.4 * s, seed_value)
		return
	match kind:
		"brave":  # shield
			var p := PackedVector2Array([c + Vector2(-9, -10) * s, c + Vector2(9, -10) * s, c + Vector2(9, 0) * s, c + Vector2(0, 11) * s, c + Vector2(-9, 0) * s, c + Vector2(-9, -10) * s])
			I.wash(ci, p, I.SKY, seed_value, 1.8)
			ci.draw_polyline(I.wobble(p, seed_value, 0.6), ink, 1.6 * s, true)
		"gentle":  # heart
			var p := PackedVector2Array()
			for i in 25:
				var t := TAU * i / 24.0
				p.append(c + Vector2(16 * pow(sin(t), 3), -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))) * 0.6 * s)
			I.wash(ci, p, I.ROSE, seed_value, 1.8)
			ci.draw_polyline(I.wobble(p, seed_value, 0.5), ink, 1.5 * s, true)
		"strong":  # dumbbell
			I.line(ci, c + Vector2(-8, 0) * s, c + Vector2(8, 0) * s, ink, 2.4 * s, seed_value)
			for side in [-1, 1]:
				I.wash_rect(ci, Rect2(c + Vector2(side * 10 - 3, -7) * s, Vector2(6, 14) * s), I.TERRA, seed_value + side, 2.0)
				I.rect(ci, Rect2(c + Vector2(side * 10 - 3, -7) * s, Vector2(6, 14) * s), ink, 1.4 * s, seed_value + side, 1)
		"clever":  # open book
			for side in [-1, 1]:
				var p := PackedVector2Array([c + Vector2(0, -6) * s, c + Vector2(side * 11, -9) * s, c + Vector2(side * 11, 8) * s, c + Vector2(0, 10) * s])
				I.wash(ci, p, I.BUTTER, seed_value + side, 1.8)
				ci.draw_polyline(I.wobble(p, seed_value + side, 0.5), ink, 1.4 * s, true)
		"nimble":  # winged boot
			var p := PackedVector2Array([c + Vector2(-4, -10) * s, c + Vector2(2, -10) * s, c + Vector2(2, 3) * s, c + Vector2(10, 6) * s, c + Vector2(10, 10) * s, c + Vector2(-4, 10) * s, c + Vector2(-4, -10) * s])
			I.wash(ci, p, I.TERRA, seed_value, 1.6)
			ci.draw_polyline(I.wobble(p, seed_value, 0.5), ink, 1.4 * s, true)
			for i in 3:
				I.line(ci, c + Vector2(-5, -6 + i * 4) * s, c + Vector2(-12, -9 + i * 4) * s, ink, 1.3 * s, seed_value + i)
		"swimmer", "water":  # waves
			for i in 2:
				var p := PackedVector2Array()
				for k in 9:
					p.append(c + Vector2(-11 + k * 2.75, -3 + i * 8 + sin(k * 1.4) * 2.5) * s)
				ci.draw_polyline(p, I.SKY.darkened(0.3) if kind == "water" else ink, 2.0 * s, true)
			if kind == "swimmer":
				I.circle(ci, c + Vector2(0, -9) * s, 4 * s, ink, 1.4 * s, seed_value)
		"animals":  # paw
			I.wash_circle(ci, c + Vector2(0, 4) * s, 6 * s, I.TERRA, seed_value, 5 * s, 1.6)
			I.circle(ci, c + Vector2(0, 4) * s, 6 * s, ink, 1.4 * s, seed_value, 5 * s)
			for i in 4:
				var at := c + Vector2(-9 + i * 6, -5 - (3 if i in [1, 2] else 0)) * s
				ci.draw_circle(at, 2.6 * s, ink)
		"cook":  # pot
			I.wash_rect(ci, Rect2(c + Vector2(-9, -3) * s, Vector2(18, 12) * s), Color("#8d8d95"), seed_value, 1.6)
			I.rect(ci, Rect2(c + Vector2(-9, -3) * s, Vector2(18, 12) * s), ink, 1.4 * s, seed_value, 2)
			for i in 3:
				I.arc(ci, c + Vector2(-5 + i * 5, -8) * s, 1.5 * s, 3 * s, -PI / 2, PI, I.INK_SOFT, 1.2 * s, seed_value + i)
		"singer":  # note
			I.wash_circle(ci, c + Vector2(-4, 6) * s, 4 * s, I.PLUM, seed_value, 3 * s, 2.0)
			ci.draw_circle(c + Vector2(-4, 6) * s, 3.5 * s, ink)
			I.line(ci, c + Vector2(-1, 6) * s, c + Vector2(-1, -10) * s, ink, 1.6 * s, seed_value)
			I.line(ci, c + Vector2(-1, -10) * s, c + Vector2(8, -6) * s, ink, 2.2 * s, seed_value + 1)
		"charmer":  # sparkle
			_star(ci, c, 10 * s, I.BUTTER, seed_value)
		"heights":  # ladder
			for side in [-1, 1]:
				I.line(ci, c + Vector2(side * 6, -11) * s, c + Vector2(side * 6, 11) * s, ink, 1.6 * s, seed_value + side)
			for i in 4:
				I.line(ci, c + Vector2(-6, -8 + i * 6) * s, c + Vector2(6, -8 + i * 6) * s, ink, 1.4 * s, seed_value + i)
		"dark":  # moon
			var p := I.ellipse_pts(c, 10 * s, 10 * s, seed_value, 0.5, PI * 0.35, PI * 1.3, 14)
			var q := I.ellipse_pts(c + Vector2(4, -3) * s, 8 * s, 8 * s, seed_value + 1, 0.5, PI * 1.65, -PI * 1.3, 14)
			var poly := p.duplicate()
			poly.append_array(q)
			I.wash(ci, poly, Color("#55608a"), seed_value, 1.8)
			ci.draw_polyline(poly, ink, 1.5 * s, true)
		"crowds":  # three heads
			for i in 3:
				var at := c + Vector2(-8 + i * 8, 2 - (4 if i == 1 else 0)) * s
				I.wash_circle(ci, at, 4.5 * s, I.TERRA, seed_value + i, -1, 1.6)
				I.circle(ci, at, 4.5 * s, ink, 1.3 * s, seed_value + i)
			I.line(ci, c + Vector2(-13, 11) * s, c + Vector2(13, 11) * s, ink, 1.4 * s, seed_value + 5)
		"critters":  # mouse
			I.wash_circle(ci, c + Vector2(0, 3) * s, 9 * s, Color("#9a9aa6"), seed_value, 6 * s, 1.8)
			I.circle(ci, c + Vector2(0, 3) * s, 9 * s, ink, 1.4 * s, seed_value, 6 * s)
			I.circle(ci, c + Vector2(5, -4) * s, 3.5 * s, ink, 1.3 * s, seed_value + 1)
			ci.draw_circle(c + Vector2(7, 1) * s, 1.4 * s, ink)
			I.arc(ci, c + Vector2(-12, 4) * s, 5 * s, 4 * s, -PI / 2, PI, ink, 1.2 * s, seed_value + 2)
		"noise":  # bell with sound lines
			var p := PackedVector2Array([c + Vector2(-8, 6) * s, c + Vector2(-6, -6) * s, c + Vector2(0, -9) * s, c + Vector2(6, -6) * s, c + Vector2(8, 6) * s])
			I.wash(ci, p, I.GOLD, seed_value, 1.6)
			ci.draw_polyline(I.wobble(p, seed_value, 0.5), ink, 1.5 * s, true)
			for side in [-1, 1]:
				I.arc(ci, c, 13 * s, 11 * s, (0.0 if side > 0 else PI) - 0.5, 1.0, ink, 1.3 * s, seed_value + side)
		"none":
			I.circle(ci, c, 8 * s, I.SAGE.darkened(0.3), 1.4 * s, seed_value)


static func _star(ci: CanvasItem, c: Vector2, r: float, col: Color, sd: int) -> void:
	var p := PackedVector2Array()
	for i in 11:
		var t := -PI / 2 + TAU * i / 10.0
		var rr := r if i % 2 == 0 else r * 0.45
		p.append(c + Vector2(cos(t), sin(t)) * rr)
	I.wash(ci, p, col, sd, 2.0)
	ci.draw_polyline(I.wobble(p, sd, 0.4), I.ink(), 1.4, true)


# --- Trinkets (Lost & Found) and stickers ---------------------------------------------------------

static func trinket(ci: CanvasItem, id: String, c: Vector2, s: float, seed_value: int) -> void:
	var ink := I.ink()
	match id:
		"mug_chip":
			I.wash_rect(ci, Rect2(c + Vector2(-10, -10) * s, Vector2(20, 22) * s), I.SKY, seed_value, 1.6)
			I.rect(ci, Rect2(c + Vector2(-10, -10) * s, Vector2(20, 22) * s), ink, 1.6 * s, seed_value, 2)
			I.arc(ci, c + Vector2(12, 1) * s, 5 * s, 6 * s, -PI / 2, PI, ink, 1.6 * s, seed_value)
		"mitten":
			var p := PackedVector2Array([c + Vector2(-8, 12) * s, c + Vector2(-9, -4) * s, c + Vector2(-4, -12) * s, c + Vector2(5, -10) * s, c + Vector2(8, 0) * s, c + Vector2(13, -3) * s, c + Vector2(12, 4) * s, c + Vector2(7, 12) * s])
			I.wash(ci, p, I.ROSE, seed_value, 1.8)
			p.append(p[0]); ci.draw_polyline(I.wobble(p, seed_value, 0.5), ink, 1.5 * s, true)
		"pressed_flower", "st_leaf", "st_clover":
			var col := I.SAGE if id != "pressed_flower" else I.PLUM
			var n := 4 if id == "st_clover" else (5 if id == "pressed_flower" else 1)
			for i in n:
				var t := TAU * i / n
				var at := c + Vector2(cos(t), sin(t)) * (7 if n > 1 else 0) * s
				I.wash_circle(ci, at, 7 * s, col, seed_value + i, 5 * s if n == 1 else -1, 1.8)
				I.circle(ci, at, 7 * s, ink, 1.3 * s, seed_value + i, 5 * s if n == 1 else -1)
			if id == "pressed_flower":
				ci.draw_circle(c, 3 * s, I.GOLD)
			I.line(ci, c + Vector2(0, 6) * s, c + Vector2(2, 16) * s, ink, 1.4 * s, seed_value + 9)
		"spoon":
			I.wash_circle(ci, c + Vector2(0, -7) * s, 6 * s, Color("#c99b62"), seed_value, 8 * s, 1.8)
			I.circle(ci, c + Vector2(0, -7) * s, 6 * s, ink, 1.4 * s, seed_value, 8 * s)
			I.line(ci, c + Vector2(0, 1) * s, c + Vector2(1, 16) * s, ink, 2.6 * s, seed_value)
		"sock":
			var p := PackedVector2Array([c + Vector2(-5, -14) * s, c + Vector2(5, -14) * s, c + Vector2(5, 4) * s, c + Vector2(12, 8) * s, c + Vector2(10, 14) * s, c + Vector2(-5, 12) * s])
			I.wash(ci, p, I.BUTTER, seed_value, 1.8)
			p.append(p[0]); ci.draw_polyline(I.wobble(p, seed_value, 0.5), ink, 1.5 * s, true)
			I.line(ci, c + Vector2(-5, -9) * s, c + Vector2(5, -9) * s, I.TERRA, 2.0 * s, seed_value + 1)
		"snow_globe":
			I.wash_circle(ci, c + Vector2(0, -3) * s, 11 * s, I.SKY, seed_value, -1, 1.4)
			I.circle(ci, c + Vector2(0, -3) * s, 11 * s, ink, 1.5 * s, seed_value)
			I.wash_rect(ci, Rect2(c + Vector2(-9, 7) * s, Vector2(18, 6) * s), Color("#8a6d4f"), seed_value, 2.0)
			for i in 5:
				ci.draw_circle(c + Vector2(-6 + i * 3, -8 + (i % 3) * 4) * s, 1.0 * s, Color.WHITE)
		"plume":
			I.wash(ci, PackedVector2Array([c + Vector2(-6, 12) * s, c + Vector2(-8, -4) * s, c + Vector2(4, -14) * s, c + Vector2(6, 0) * s]), I.ROSE, seed_value, 2.0)
			I.line(ci, c + Vector2(-6, 13) * s, c + Vector2(4, -13) * s, ink, 1.4 * s, seed_value)
		"cactus":
			I.wash_rect(ci, Rect2(c + Vector2(-8, 4) * s, Vector2(16, 10) * s), I.TERRA, seed_value, 1.8)
			I.wash_circle(ci, c + Vector2(0, -4) * s, 6 * s, I.SAGE, seed_value + 1, 10 * s, 2.0)
			I.circle(ci, c + Vector2(0, -4) * s, 6 * s, ink, 1.4 * s, seed_value + 1, 10 * s)
		"lantern":
			I.wash_circle(ci, c + Vector2(0, 0), 14 * s, I.BUTTER, seed_value + 2, -1, 1.0)
			I.wash_rect(ci, Rect2(c + Vector2(-6, -8) * s, Vector2(12, 16) * s), I.BUTTER, seed_value, 2.0)
			I.rect(ci, Rect2(c + Vector2(-6, -8) * s, Vector2(12, 16) * s), ink, 1.5 * s, seed_value, 2)
			I.arc(ci, c + Vector2(0, -10) * s, 4 * s, 4 * s, PI, PI, ink, 1.4 * s, seed_value)
		"mustard":
			I.wash_circle(ci, c + Vector2(0, 4) * s, 14 * s, Color("#e0b23e"), seed_value, 8 * s, 1.8)
			I.circle(ci, c + Vector2(0, 4) * s, 14 * s, ink, 1.6 * s, seed_value, 8 * s)
			for side in [-1, 1]:
				I.line(ci, c + Vector2(side * 8, -2) * s, c + Vector2(side * 10, -9) * s, ink, 1.5 * s, seed_value + side)
				I.line(ci, c + Vector2(side * 10, -9) * s, c + Vector2(side * 4, -4) * s, ink, 1.5 * s, seed_value + side + 3)
				I.arc(ci, c + Vector2(side * 4, 1) * s, 2 * s, 1 * s, 0, PI, ink, 1.2 * s, seed_value + side + 5)
		"dragon_egg":
			I.wash_circle(ci, c, 9 * s, Color("#c8a46e"), seed_value, 12 * s, 1.8)
			I.circle(ci, c, 9 * s, ink, 1.6 * s, seed_value, 12 * s)
			for i in 4:
				ci.draw_circle(c + Vector2(-4 + (i % 2) * 7, -5 + i * 3) * s, 1.2 * s, Color("#7a5a33"))
		"st_star", "st_gold":
			_star(ci, c, 12 * s, I.GOLD if id == "st_gold" else I.BUTTER, seed_value)
			if id == "st_gold":
				_star(ci, c, 6 * s, Color("#fff1b8"), seed_value + 1)
		"st_heart":
			icon(ci, "gentle", c, s * 1.2, seed_value)
		"st_cloud":
			for i in 3:
				var at := c + Vector2(-7 + i * 7, -2 - (3 if i == 1 else 0)) * s
				I.wash_circle(ci, at, 6 * s, I.SKY, seed_value + i, -1, 1.6)
				I.circle(ci, at, 6 * s, ink, 1.3 * s, seed_value + i)
			for i in 3:
				I.line(ci, c + Vector2(-6 + i * 6, 6) * s, c + Vector2(-8 + i * 6, 12) * s, I.SKY.darkened(0.3), 1.4 * s, seed_value + 5 + i)
		"st_moon":
			icon(ci, "dark", c, s * 1.2, seed_value)
		"st_ship":
			var hull := PackedVector2Array([c + Vector2(-13, 2) * s, c + Vector2(13, 2) * s, c + Vector2(9, 10) * s, c + Vector2(-9, 10) * s])
			I.wash(ci, hull, Color("#8a6d4f"), seed_value, 2.0)
			hull.append(hull[0]); ci.draw_polyline(I.wobble(hull, seed_value, 0.5), ink, 1.5 * s, true)
			I.line(ci, c + Vector2(0, 2) * s, c + Vector2(0, -14) * s, ink, 1.5 * s, seed_value + 1)
			I.wash(ci, PackedVector2Array([c + Vector2(1, -13) * s, c + Vector2(11, -2) * s, c + Vector2(1, -1) * s]), Color("#f7f2e8"), seed_value + 2, 2.4)
			_star(ci, c + Vector2(-8, -10) * s, 3 * s, I.BUTTER, seed_value + 3)
		_:
			I.circle(ci, c, 10 * s, ink, 1.4 * s, seed_value)


## A tiny hand-drawn snapshot of what happened on an errand: the place, the adventurer,
## and the outcome marks (hearts when right, sweat when scared, a "?" when a talent was
## missing, a crash when the crossed-out talent showed up).
static func vignette(ci: CanvasItem, fr: Rect2, place: String, kind: String, look: Dictionary, sd: int, need := "") -> void:
	var tint := {"heights": I.SKY, "water": I.SKY, "dark": I.PLUM, "crowds": I.BUTTER,
		"critters": I.SAGE, "noise": I.TERRA}.get(place, I.BUTTER) as Color
	I.wash_rect(ci, fr, Color("#fffdf6"), sd, 2.0)
	I.wash_rect(ci, fr, tint, sd + 1, 0.55 if place != "dark" else 1.3)
	var ink := I.ink()
	var soft := I.INK_SOFT
	var ground := fr.end.y - 14
	var who := Vector2(fr.position.x + fr.size.x * 0.34, ground - 14)
	match place:
		"heights":  # a tall tower with a ladder, the adventurer up top
			var tw := Rect2(fr.end.x - 30, fr.position.y + 14, 20, ground - fr.position.y - 14)
			I.rect(ci, tw, soft, 1.3, sd + 2, 2)
			for k in 4:
				I.line(ci, Vector2(tw.position.x - 12, tw.position.y + 10 + k * 14), Vector2(tw.position.x - 2, tw.position.y + 10 + k * 14), soft, 1.0, sd + 3 + k)
			I.line(ci, Vector2(tw.position.x - 12, tw.position.y + 4), Vector2(tw.position.x - 12, ground), soft, 1.0, sd + 8)
			who = Vector2(fr.position.x + fr.size.x * 0.36, fr.position.y + 34)
			I.line(ci, Vector2(fr.position.x + 8, who.y + 16), Vector2(tw.position.x, who.y + 16), ink, 1.3, sd + 9)
		"water":  # waves and a little boat
			for k in 3:
				var y := ground - 4 + k * 6
				var pts := PackedVector2Array()
				for j in 9:
					pts.append(Vector2(fr.position.x + 4 + j * (fr.size.x - 8) / 8.0, y + (2.5 if j % 2 == 0 else -2.5)))
				ci.draw_polyline(I.wobble(pts, sd + 10 + k, 0.5), Color(I.SKY.darkened(0.3), 0.9), 1.4, true)
			var hull := PackedVector2Array([who + Vector2(-20, 12), who + Vector2(20, 12), who + Vector2(14, 20), who + Vector2(-14, 20), who + Vector2(-20, 12)])
			ci.draw_polyline(I.wobble(hull, sd + 14, 0.6), ink, 1.4, true)
		"dark":  # moon and stars
			I.arc(ci, fr.position + Vector2(fr.size.x - 18, 18), 9, 9, -1.2, 3.6, Color("#f3e7cf"), 2.0, sd + 15)
			for k in 4:
				var p := fr.position + Vector2(10 + k * 17, 12 + (k % 2) * 10)
				ci.draw_circle(p, 1.4, Color("#f3e7cf"))
		"crowds":  # a row of little heads
			for k in 7:
				var p := Vector2(fr.position.x + 8 + k * 12, ground + 2 + (k % 2) * 3)
				I.circle(ci, p, 4.5, soft, 1.1, sd + 20 + k)
		"critters":  # bugs with legs
			for k in 3:
				var p := Vector2(fr.position.x + 14 + k * 28, ground + 4 - (k % 2) * 6)
				I.circle(ci, p, 5, ink, 1.2, sd + 30 + k, 3.5)
				for j in 3:
					I.line(ci, p + Vector2(-4 + j * 4, 2), p + Vector2(-6 + j * 6, 7), ink, 0.9, sd + 33 + j)
		"noise":  # a bell with jagged lines
			var b := fr.position + Vector2(fr.size.x - 20, 22)
			I.arc(ci, b, 9, 10, PI, PI, ink, 1.5, sd + 40)
			I.line(ci, b + Vector2(-11, 0), b + Vector2(11, 0), ink, 1.5, sd + 41)
			for k in 3:
				var z := PackedVector2Array([b + Vector2(-16 - k * 4, -6 + k * 8), b + Vector2(-20 - k * 4, -2 + k * 8), b + Vector2(-24 - k * 4, -6 + k * 8)])
				ci.draw_polyline(z, I.CRIMSON, 1.2, true)
		_:  # a calm errand: sun and grass
			I.circle(ci, fr.position + Vector2(fr.size.x - 18, 18), 8, I.GOLD, 1.6, sd + 50)
			for k in 5:
				var g := Vector2(fr.position.x + 10 + k * 16, ground + 6)
				I.line(ci, g, g + Vector2(-2, -7), I.SAGE.darkened(0.3), 1.2, sd + 51 + k)
				I.line(ci, g, g + Vector2(3, -6), I.SAGE.darkened(0.3), 1.2, sd + 56 + k)
	if place != "heights" and place != "water":
		I.line(ci, Vector2(fr.position.x + 4, ground + 10), Vector2(fr.end.x - 4, ground + 10), soft, 1.0, sd + 60)
	face(ci, who, 0.36, look, sd, "grin" if kind == "right" else "worried")
	if need != "":  # what the errand was about, beside them (faint when it was missing)
		var at := who + Vector2(28, 6)
		if kind == "missing":
			icon(ci, need, at, 0.75, sd + 95, true)
		else:
			icon(ci, need, at, 0.75, sd + 95)
	var top := who + Vector2(0, -24)
	match kind:
		"right":
			icon(ci, "gentle", top + Vector2(-16, -4), 0.55, sd + 70)
			icon(ci, "gentle", top + Vector2(16, -10), 0.45, sd + 71)
		"fear":
			for k in 3:
				var d := top + Vector2(-14 + k * 14, 4 - (k % 2) * 6)
				I.wash_circle(ci, d, 2.4, I.SKY.darkened(0.2), sd + 72 + k, 3.4, 2.0)
		"missing":
			var q := top + Vector2(14, -6)
			I.arc(ci, q, 5, 5, -PI, PI * 1.4, ink, 1.6, sd + 76)
			I.line(ci, q + Vector2(1, 5), q + Vector2(0, 9), ink, 1.6, sd + 77)
			ci.draw_circle(q + Vector2(0, 13), 1.5, ink)
		_:  # avoid: a crash
			var c := top + Vector2(16, -4)
			for k in 6:
				var ang := k * TAU / 6.0
				I.line(ci, c + Vector2(cos(ang), sin(ang)) * 3, c + Vector2(cos(ang), sin(ang)) * 9, I.CRIMSON, 1.4, sd + 78 + k)
	I.rect(ci, fr.grow(-1), ink, 1.3, sd + 90, 0)


## Mustard, the Errand Desk cat (Laura's day 3 note). Sitting, eyes shut, tail curled.
static func cat(ci: CanvasItem, c: Vector2, s: float, sd: int) -> void:
	var fur := Color("#e0a948")
	var ink := I.ink()
	# body
	I.wash_circle(ci, c + Vector2(0, 14) * s, 24 * s, fur, sd, 26 * s, 2.0)
	I.circle(ci, c + Vector2(0, 14) * s, 24 * s, ink, 1.8, sd + 1, 26 * s)
	# tail
	I.arc(ci, c + Vector2(26, 34) * s, 14 * s, 8 * s, -PI * 0.9, PI * 1.1, ink, 2.0, sd + 2)
	# head
	var h := c + Vector2(0, -22) * s
	I.wash_circle(ci, h, 16 * s, fur, sd + 3, 14 * s, 2.0)
	I.circle(ci, h, 16 * s, ink, 1.8, sd + 4, 14 * s)
	for sx in [-1, 1]:
		var e := PackedVector2Array([h + Vector2(sx * 13, -6) * s, h + Vector2(sx * 11, -22) * s, h + Vector2(sx * 3, -13) * s])
		ci.draw_colored_polygon(e, fur)
		ci.draw_polyline(I.wobble(e, sd + 5, 0.4), ink, 1.6, true)
		# closed, content eyes
		I.arc(ci, h + Vector2(sx * 6, -1) * s, 3.5 * s, 2.5 * s, 0.2, PI - 0.4, ink, 1.4, sd + 6)
		# whiskers
		I.line(ci, h + Vector2(sx * 8, 5) * s, h + Vector2(sx * 22, 3) * s, ink, 0.9, sd + 7)
		I.line(ci, h + Vector2(sx * 8, 7) * s, h + Vector2(sx * 21, 9) * s, ink, 0.9, sd + 8)
	ci.draw_circle(h + Vector2(0, 4) * s, 1.8 * s, I.ROSE.darkened(0.3))
	# a few stripes
	for k in 3:
		I.line(ci, c + Vector2(-12 + k * 9, -2) * s, c + Vector2(-9 + k * 9, 8) * s, fur.darkened(0.3), 1.6, sd + 10 + k)


## Small doodles that echo Laura's morning note, pinned in the board's free corner (days 8-14).
static func board_prop(ci: CanvasItem, day_i: int, c: Vector2, sd: int, font: Font) -> void:
	var ink := I.ink()
	match day_i:
		7:  # the ship's lamps across the dock
			for k in 3:
				var p := c + Vector2(-40 + k * 40, -10 + (k % 2) * 14)
				I.wash_circle(ci, p, 18, I.BUTTER, sd + k, 18, 1.2)
				I.rect(ci, Rect2(p - Vector2(7, 10), Vector2(14, 20)), ink, 1.4, sd + 10 + k, 1)
				I.line(ci, p + Vector2(0, -10), p + Vector2(0, -18), ink, 1.2, sd + 20 + k)
			I.line(ci, c + Vector2(-66, 34), c + Vector2(66, 32), ink, 1.6, sd + 30)
		8:  # four pencils (one for luck)
			for k in 4:
				var a := c + Vector2(-46 + k * 26, 40)
				var b := a + Vector2(10, -78)
				I.line(ci, a, b, I.ink(), 7.0, sd + k, 0.3)
				I.line(ci, a, b, [I.BUTTER, I.SKY, I.ROSE, I.GOLD][k], 5.0, sd + 5 + k, 0.3)
				ci.draw_colored_polygon(PackedVector2Array([b, b + Vector2(4, -10), b + Vector2(-4, 0)]), Color("#e8cfa8"))
				ci.draw_line(b + Vector2(4, -10), b + Vector2(2.6, -6), ink, 2.0)
		9:  # Old Gus's dragon, logged in both sizes
			for k in 2:
				var s := 0.6 + k * 0.6
				var p := c + Vector2(-38 + k * 52, 14 - k * 10)
				I.wash_circle(ci, p, 14 * s, I.SAGE, sd + k, 10 * s, 1.6)
				I.circle(ci, p, 14 * s, ink, 1.4, sd + 2 + k, 10 * s)
				I.circle(ci, p + Vector2(15, -9) * s, 7 * s, ink, 1.4, sd + 4 + k)
				I.line(ci, p + Vector2(-14, 0) * s, p + Vector2(-26, -8) * s, ink, 1.4, sd + 6 + k)
				I.line(ci, p + Vector2(-2, -9) * s, p + Vector2(4, -20) * s, ink, 1.2, sd + 8 + k)
				I.line(ci, p + Vector2(4, -20) * s, p + Vector2(8, -9) * s, ink, 1.2, sd + 9 + k)
				ci.draw_circle(p + Vector2(17, -11) * s, 1.4 * s + 0.6, ink)
				if k == 1:  # the bigger one breathes a small, polite flame
					I.wash_circle(ci, p + Vector2(30, -12) * s, 5 * s, I.TERRA, sd + 11, 3 * s, 2.0)
			ci.draw_string(font, c + Vector2(-64, 60), "small · less small", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, I.INK_SOFT)
		10:  # the thank-you note she kept
			var r := Rect2(c - Vector2(56, 34), Vector2(112, 68))
			I.wash_rect(ci, r, Color("#fff8ea"), sd, 2.0)
			I.rect(ci, r, ink, 1.4, sd + 1, 2)
			ci.draw_string(font, r.position + Vector2(10, 30), "thank you,", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, I.ink())
			ci.draw_string(font, r.position + Vector2(22, 54), "Laura", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, I.ROSE.darkened(0.3))
		11:  # the 'people who smiled' column
			var r := Rect2(c - Vector2(56, 52), Vector2(112, 104))
			I.wash_rect(ci, r, Color("#fff8ea"), sd, 2.0)
			I.rect(ci, r, ink, 1.4, sd + 1, 2)
			ci.draw_string(font, r.position + Vector2(8, 20), "people who smiled", HORIZONTAL_ALIGNMENT_LEFT, 100, 13, I.INK_SOFT)
			for row in 3:
				for k in 5:
					var x := r.position.x + 14 + k * 8 + row * 0
					var y := r.position.y + 38 + row * 20
					if k < 4:
						I.line(ci, Vector2(x, y), Vector2(x, y + 14), ink, 1.3, sd + row * 9 + k)
					else:
						I.line(ci, Vector2(r.position.x + 10, y + 12), Vector2(r.position.x + 46, y + 2), ink, 1.3, sd + row * 9 + k)
		12:  # the crowded margin of stars
			for k in 9:
				var p := c + Vector2(-50 + (k % 3) * 46 + (k / 3) * 8, -40 + (k / 3) * 38)
				_star(ci, p, 11, I.GOLD if k % 4 != 0 else I.BUTTER, sd + k)
		17:  # the napkin Charlotte stamped
			var r := Rect2(c - Vector2(50, 40), Vector2(100, 80))
			I.wash_rect(ci, r, Color("#fffdf6"), sd, 2.0)
			I.rect(ci, r, ink, 1.2, sd + 1, 2)
			I.circle(ci, c + Vector2(0, 2), 33, I.CRIMSON, 2.4, sd + 2)
			ci.draw_string(font, c + Vector2(-24, 7), "LOGGED", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, I.CRIMSON)
		19:  # the pie 'for the Desk' (one slice missing)
			I.wash_circle(ci, c + Vector2(0, 10), 46, Color("#d9a46a"), sd, 22, 1.8)
			I.circle(ci, c + Vector2(0, 10), 46, ink, 1.8, sd + 1, 22)
			I.wash_circle(ci, c + Vector2(0, 4), 40, Color("#b8524a"), sd + 2, 17, 1.2)
			for k in 4:
				I.line(ci, c + Vector2(-30 + k * 18, -6), c + Vector2(-22 + k * 18, 14), Color("#e8c08a"), 3.0, sd + 3 + k)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 8), c + Vector2(40, -2), c + Vector2(44, 14)]), Color("#fbf7ee"))
			ci.draw_string(font, c + Vector2(-40, 58), "for the Desk", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, I.INK_SOFT)
		13, 20:  # the ship, ready to sail
			var hull := PackedVector2Array([c + Vector2(-56, 10), c + Vector2(56, 10), c + Vector2(40, 34), c + Vector2(-42, 34), c + Vector2(-56, 10)])
			I.wash(ci, hull, I.TERRA, sd, 1.6)
			ci.draw_polyline(I.wobble(hull, sd + 1, 0.6), ink, 1.8, true)
			I.line(ci, c + Vector2(0, 10), c + Vector2(0, -56), ink, 2.0, sd + 2)
			var sail := PackedVector2Array([c + Vector2(4, -52), c + Vector2(44, -4), c + Vector2(4, -4), c + Vector2(4, -52)])
			I.wash(ci, sail, Color("#fff8ea"), sd + 3, 2.0)
			ci.draw_polyline(I.wobble(sail, sd + 4, 0.6), ink, 1.6, true)
			for k in 3:
				I.arc(ci, c + Vector2(-50 + k * 40, 46), 10, 4, PI, PI, I.SKY.darkened(0.3), 1.4, sd + 5 + k)
