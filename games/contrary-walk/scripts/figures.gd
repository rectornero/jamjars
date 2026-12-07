extends RefCounted
## People of Linden Row, drawn by hand in code. feet = where the feet touch the ground.
## phase = walk cycle (radians), face = 1 right / -1 left, k = scale.

const K := preload("res://scripts/sketch.gd")

const LOOK := {
	"ned": {"coat": Color("#b9c7e8"), "dark": Color("#3b4252"), "skin": Color("#f3d2b8"), "h": 1.0, "hair": Color("#d9d4cf")},
	"pell": {"coat": Color("#f4b6c2"), "dark": Color("#5a3040"), "skin": Color("#f1d0bd"), "h": 0.92, "hair": Color("#e8e2ee")},
	"okafor": {"coat": Color("#fff4e4"), "dark": Color("#4a4440"), "skin": Color("#8a5a3c"), "h": 1.05, "hair": Color("#2a2020")},
	"rafi": {"coat": Color("#f2c46d"), "dark": Color("#3a3020"), "skin": Color("#c99470"), "h": 0.98, "hair": Color("#2b2222")},
	"fairweather": {"coat": Color("#cfe9c4"), "dark": Color("#21301f"), "skin": Color("#f6cdb2"), "h": 1.08, "hair": Color("#c8a46a")},
	"bea": {"coat": Color("#ffd3a8"), "dark": Color("#5a3a26"), "skin": Color("#e8b896"), "h": 0.66, "hair": Color("#7a4a2a")},
	"ruth": {"coat": Color("#e8c99a"), "dark": Color("#3a3428"), "skin": Color("#f0d0bc"), "h": 0.94, "hair": Color("#bdb6c4")},
	"dabney": {"coat": Color("#b6e0e6"), "dark": Color("#2a3a4a"), "skin": Color("#f3d6c4"), "h": 0.95, "hair": Color("#f4f0f4")},
	"constance": {"coat": Color("#c7b6e6"), "dark": Color("#352a4a"), "skin": Color("#f0cfb4"), "h": 1.0, "hair": Color("#3a2a2a")},
}

const COSMETIC_COLORS := {
	"flat_cap": Color("#9a8a7a"), "bobble_hat": Color("#e98fa8"), "sun_hat": Color("#f6e3a1"), "paper_crown": Color("#ffd65a"),
	"red_scarf": Color("#e0506a"), "striped_scarf": Color("#8fc7e8"), "bow_tie": Color("#7bb36a"),
	"umbrella": Color("#6a7fc7"), "daisies": Color("#ffffff"), "baguette": Color("#e7b676"), "lantern": Color("#ffcf6a"),
}


static func _col(id: String, key: String) -> Color:
	var base: Color = LOOK[id][key]
	var target := base.darkened(0.55) if key != "skin" else base.darkened(0.35)
	return base.lerp(Color(target.r, target.g, target.b * 1.1), K.dk * 0.85)


## Draws one person. extra: {"hat":..,"neck":..,"hand":..} cosmetics for Ned.
static func person(ci: CanvasItem, id: String, feet: Vector2, k := 1.0, phase := 0.0, face := 1, extra := {}, s := 0) -> void:
	var L: Dictionary = LOOK[id]
	var h: float = 120.0 * L.h * k
	var ink := K.c("ink")
	var coat := _col(id, "coat")
	var dark := _col(id, "dark")
	var skin := _col(id, "skin")
	var hip := feet + Vector2(0, -h * 0.42)
	var sh := feet + Vector2(0, -h * 0.78)
	var head := feet + Vector2(face * 2 * k, -h * 0.9)
	var hr := 13.0 * k * (1.1 if id == "bea" else 1.0)
	var sw := sin(phase) * 0.45
	# legs
	for side in [-1, 1]:
		var ang: float = sw * side
		var knee := hip + Vector2(sin(ang) * h * 0.22, h * 0.22)
		var foot := hip + Vector2(sin(ang) * h * 0.38, h * 0.42)
		K.line(ci, hip + Vector2(side * 4 * k, 0), knee, dark, 5.0 * k, s + side * 3)
		K.line(ci, knee, foot, dark, 5.0 * k, s + side * 5)
		K.line(ci, foot, foot + Vector2(face * 9 * k, 0), ink, 4.0 * k, s + side * 7)
	# coat (a trapezoid)
	var cw := 17.0 * k
	var bw := 24.0 * k if id in ["pell", "constance", "dabney", "ruth"] else 21.0 * k
	var coat_pts := PackedVector2Array([sh + Vector2(-cw, 0), sh + Vector2(cw, 0), hip + Vector2(bw, h * 0.08), hip + Vector2(-bw, h * 0.08)])
	K.shape(ci, coat_pts, coat, ink, 2.2 * k, s + 20)
	if K.dk > 0.3:
		K.hatch(ci, Rect2(hip + Vector2(-bw * 0.2, -h * 0.34), Vector2(bw * 1.1, h * 0.4)), ink, K.dk * 0.6, s + 3)
	# details on the body
	match id:
		"okafor":
			K.rect(ci, Rect2(sh + Vector2(-cw * 0.7, h * 0.08), Vector2(cw * 1.4, h * 0.4)), Color("#ffffff").lerp(K.c("paper"), K.dk), ink, 1.5 * k, s + 40)
		"rafi":
			K.line(ci, sh + Vector2(-cw, 0), hip + Vector2(bw * 0.9, 0), Color("#8a5a3c"), 3.0 * k, s + 41)
			K.rect(ci, Rect2(hip + Vector2(bw * 0.4, -h * 0.06), Vector2(18 * k, 16 * k)), _col("rafi", "coat").darkened(0.3), ink, 1.8 * k, s + 42)
		"fairweather":
			_bow(ci, sh + Vector2(0, 5 * k), 5.0 * k, K.c("red"), ink, s + 43)
		"constance":
			K.line(ci, sh + Vector2(face * cw, h * 0.05), feet + Vector2(face * 44 * k, -h * 0.18), K.c("red"), 2.0 * k, s + 44)
	# arms
	for side in [-1, 1]:
		var a2: float = -sw * side * 0.8
		var hand := sh + Vector2(side * cw * 0.9 + sin(a2) * h * 0.2, h * 0.34)
		K.line(ci, sh + Vector2(side * cw * 0.85, 3 * k), hand, coat.darkened(0.15), 6.0 * k, s + 50 + side)
		K.circle(ci, hand, 3.5 * k, skin, ink, 1.2 * k, s + 52 + side, 8)
		if id == "ned" and side == face and extra.get("hand", "") != "":
			_hand_item(ci, extra.hand, hand, k, face, s)
		if id == "bea" and side == face:
			K.line(ci, hand, hand + Vector2(face * 6 * k, 4 * k), Color("#ffffff"), 3.0 * k, s + 60)
		if id == "pell" and side == face:
			K.line(ci, hand, hand + Vector2(face * 8 * k, 6 * k), Color("#8a8a9a"), 2.0 * k, s + 61)
	# neck cosmetic
	if id == "ned" and extra.get("neck", "") != "":
		_neck_item(ci, extra.neck, sh, k, face, s)
	# head
	K.circle(ci, head, hr, skin, ink, 2.0 * k, s + 70)
	# hair
	var hair := _col(id, "hair")
	match id:
		"pell", "constance", "dabney", "ruth":
			K.circle(ci, head + Vector2(-face * 6 * k, -6 * k), hr * 0.75, hair, ink, 1.5 * k, s + 71, 10)
		"bea":
			K.circle(ci, head + Vector2(-hr, 2 * k), 5 * k, hair, ink, 1.4 * k, s + 72, 8)
			K.circle(ci, head + Vector2(hr, 2 * k), 5 * k, hair, ink, 1.4 * k, s + 73, 8)
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -2 * k), head + Vector2(0, -hr - 3 * k), head + Vector2(hr, -2 * k)]), hair, ink, 1.4 * k, s + 74)
		_:
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -1 * k), head + Vector2(-hr * 0.4, -hr - 2 * k), head + Vector2(hr * 0.6, -hr - 1 * k), head + Vector2(hr, -3 * k)]), hair, ink, 1.4 * k, s + 75)
	# face: eye dots and a nose; Fairweather's smile gets wider as the Row darkens
	var ey := head + Vector2(face * 5 * k, -2 * k)
	ci.draw_circle(ey, 1.8 * k, ink)
	ci.draw_circle(ey + Vector2(-face * 7 * k, 0), 1.6 * k, ink)
	K.line(ci, head + Vector2(face * 9 * k, 0), head + Vector2(face * 13 * k, 4 * k), ink, 1.6 * k, s + 76)
	if id == "fairweather":
		var wide := 6.0 + K.dk * 7.0
		var smile := PackedVector2Array()
		for i in 7:
			var t := float(i) / 6.0
			smile.append(head + Vector2(face * 2 * k + (t - 0.5) * wide * k, 6 * k + sin(t * PI) * (2.0 + K.dk * 3.0) * k))
		ci.draw_polyline(smile, ink, 1.6 * k, true)
	else:
		K.line(ci, head + Vector2(face * 1 * k, 7 * k), head + Vector2(face * 6 * k, 7 * k), ink, 1.3 * k, s + 77)
	# hats
	match id:
		"pell":
			K.ellipse(ci, head + Vector2(0, -hr * 0.6), hr * 1.6, hr * 0.35, Color("#f6e3a1").lerp(Color("#5a5040"), K.dk), ink, 1.6 * k, s + 80)
			K.circle(ci, head + Vector2(0, -hr * 0.9), hr * 0.7, Color("#f6e3a1").lerp(Color("#5a5040"), K.dk), ink, 1.6 * k, s + 81, 10)
		"okafor":
			K.rect(ci, Rect2(head + Vector2(-hr * 0.8, -hr * 2.0), Vector2(hr * 1.6, hr * 1.2)), Color("#ffffff").lerp(K.c("paper"), K.dk), ink, 1.6 * k, s + 82)
		"rafi":
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -hr * 0.5), head + Vector2(hr, -hr * 0.5), head + Vector2(hr * 0.8, -hr * 1.2), head + Vector2(-hr * 0.8, -hr * 1.2)]), Color("#3b5aa0").lerp(Color("#1a2238"), K.dk), ink, 1.6 * k, s + 83)
			K.line(ci, head + Vector2(face * hr * 0.6, -hr * 0.5), head + Vector2(face * hr * 1.5, -hr * 0.4), ink, 3.0 * k, s + 84)
		"fairweather":
			var straw := Color("#f2dc8a").lerp(Color("#6a5a30"), K.dk)
			K.ellipse(ci, head + Vector2(0, -hr * 0.75), hr * 1.5, hr * 0.28, straw, ink, 1.6 * k, s + 85)
			K.rect(ci, Rect2(head + Vector2(-hr * 0.85, -hr * 1.5), Vector2(hr * 1.7, hr * 0.75)), straw, ink, 1.6 * k, s + 86)
			K.line(ci, head + Vector2(-hr * 0.85, -hr * 0.95), head + Vector2(hr * 0.85, -hr * 0.95), K.c("red"), 3.0 * k, s + 87)
		"ned":
			_hat(ci, extra.get("hat", ""), head, hr, k, face, s)


static func _bow(ci: CanvasItem, c: Vector2, r: float, col: Color, ink: Color, s: int) -> void:
	K.shape(ci, PackedVector2Array([c, c + Vector2(-r, -r * 0.6), c + Vector2(-r, r * 0.6)]), col, ink, 1.4, s)
	K.shape(ci, PackedVector2Array([c, c + Vector2(r, -r * 0.6), c + Vector2(r, r * 0.6)]), col, ink, 1.4, s + 1)


static func _hat(ci: CanvasItem, hat: String, head: Vector2, hr: float, k: float, face: int, s: int) -> void:
	var ink := K.c("ink")
	var col: Color = COSMETIC_COLORS.get(hat, Color("#7d8aa6")).lerp(Color("#2a2a30"), K.dk * 0.7)
	match hat:
		"bobble_hat":
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -hr * 0.3), head + Vector2(hr, -hr * 0.3), head + Vector2(hr * 0.7, -hr * 1.3), head + Vector2(-hr * 0.7, -hr * 1.3)]), col, ink, 1.6 * k, s + 90)
			K.circle(ci, head + Vector2(0, -hr * 1.5), hr * 0.35, Color("#ffffff").lerp(col, 0.3), ink, 1.4 * k, s + 91, 9)
		"sun_hat":
			K.ellipse(ci, head + Vector2(0, -hr * 0.6), hr * 1.8, hr * 0.32, col, ink, 1.6 * k, s + 92)
			K.circle(ci, head + Vector2(0, -hr * 0.95), hr * 0.75, col, ink, 1.6 * k, s + 93, 10)
		"paper_crown":
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -hr * 0.5), head + Vector2(hr, -hr * 0.5), head + Vector2(hr, -hr * 1.5), head + Vector2(hr * 0.5, -hr * 1.0), head + Vector2(0, -hr * 1.6), head + Vector2(-hr * 0.5, -hr * 1.0), head + Vector2(-hr, -hr * 1.5)]), col, ink, 1.6 * k, s + 94)
		_:  # Ned's own flat cap (also the "flat_cap" cosmetic, in a new colour)
			K.shape(ci, PackedVector2Array([head + Vector2(-hr, -hr * 0.35), head + Vector2(hr * 1.0, -hr * 0.35), head + Vector2(face * hr * 1.7, -hr * 0.2), head + Vector2(hr * 0.6, -hr * 1.05), head + Vector2(-hr * 0.8, -hr * 1.0)]), col, ink, 1.6 * k, s + 95)


static func _neck_item(ci: CanvasItem, it: String, sh: Vector2, k: float, face: int, s: int) -> void:
	var ink := K.c("ink")
	var col: Color = COSMETIC_COLORS.get(it, Color.WHITE).lerp(Color("#2a2a30"), K.dk * 0.6)
	match it:
		"bow_tie":
			_bow(ci, sh + Vector2(0, 3 * k), 7.0 * k, col, ink, s + 100)
		_:
			K.rect(ci, Rect2(sh + Vector2(-15 * k, -4 * k), Vector2(30 * k, 9 * k)), col, ink, 1.6 * k, s + 101)
			K.rect(ci, Rect2(sh + Vector2(-face * 10 * k, 4 * k), Vector2(8 * k, 24 * k)), col, ink, 1.6 * k, s + 102)
			if it == "striped_scarf":
				for i in 3:
					K.line(ci, sh + Vector2(-face * 10 * k, (9 + i * 6) * k), sh + Vector2(-face * 10 * k + 8 * k, (9 + i * 6) * k), Color.WHITE, 1.5 * k, s + 103 + i)


static func _hand_item(ci: CanvasItem, it: String, hand: Vector2, k: float, face: int, s: int) -> void:
	var ink := K.c("ink")
	var col: Color = COSMETIC_COLORS.get(it, Color.WHITE).lerp(Color("#2a2a30"), K.dk * 0.5)
	match it:
		"umbrella":
			K.line(ci, hand + Vector2(0, -6 * k), hand + Vector2(face * 6 * k, 46 * k), ink, 2.5 * k, s + 110)
			K.shape(ci, PackedVector2Array([hand + Vector2(-2 * k, -6 * k), hand + Vector2(4 * k, 26 * k), hand + Vector2(-8 * k, 20 * k)]), col, ink, 1.4 * k, s + 111)
		"baguette":
			K.shape(ci, PackedVector2Array([hand + Vector2(-4 * k, -30 * k), hand + Vector2(4 * k, -30 * k), hand + Vector2(6 * k, 16 * k), hand + Vector2(-2 * k, 16 * k)]), col, ink, 1.6 * k, s + 112)
		"daisies":
			K.line(ci, hand, hand + Vector2(face * 4 * k, -22 * k), Color("#7bb36a"), 2.0 * k, s + 113)
			for i in 3:
				K.circle(ci, hand + Vector2(face * (2 + i * 4) * k, (-24 + i * 4) * k), 4 * k, col, ink, 1.2 * k, s + 114 + i, 7)
		"lantern":
			K.line(ci, hand, hand + Vector2(0, 8 * k), ink, 1.5 * k, s + 117)
			K.rect(ci, Rect2(hand + Vector2(-6 * k, 8 * k), Vector2(12 * k, 16 * k)), col, ink, 1.6 * k, s + 118)
			ci.draw_circle(hand + Vector2(0, 16 * k), (6.0 + K.dk * 10.0) * k, Color(1, 0.85, 0.4, 0.15 + K.dk * 0.2))


## Pudding (Constance's dog) or Ned's companion pup (cosmetic). Digging = little earth flicks.
static func dog(ci: CanvasItem, feet: Vector2, k := 1.0, face := 1, phase := 0.0, col := Color("#e8c79a"), s := 0) -> void:
	var ink := K.c("ink")
	col = col.lerp(col.darkened(0.6), K.dk * 0.8)
	var body := feet + Vector2(0, -16 * k)
	K.ellipse(ci, body, 18 * k, 9 * k, col, ink, 1.8 * k, s)
	for i in 4:
		var x := (-12 + i * 8) * k
		K.line(ci, body + Vector2(x, 5 * k), feet + Vector2(x + sin(phase + i) * 3 * k, 0), ink, 2.2 * k, s + i)
	var hd := body + Vector2(face * 18 * k, -8 * k)
	K.circle(ci, hd, 8 * k, col, ink, 1.8 * k, s + 9, 10)
	K.ellipse(ci, hd + Vector2(-face * 3 * k, -4 * k), 3 * k, 6 * k, col.darkened(0.25), ink, 1.4 * k, s + 10)
	ci.draw_circle(hd + Vector2(face * 3 * k, -1 * k), 1.4 * k, ink)
	ci.draw_circle(hd + Vector2(face * 8 * k, 1 * k), 1.8 * k, ink)
	K.line(ci, body + Vector2(-face * 18 * k, -2 * k), body + Vector2(-face * 26 * k, -10 * k + sin(phase * 3) * 4 * k), ink, 2.0 * k, s + 11)
