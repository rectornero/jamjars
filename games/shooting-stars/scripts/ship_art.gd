extends RefCounted
## Every pulled ship is drawn in code (no AI, no references): a faction silhouette plus small per-ship parts.
## Ships face right. Size is about 110 x 60 at scale 1.

const D := preload("res://scripts/data.gd")


static func draw(ci: CanvasItem, ship_id: String, pos: Vector2, k: float = 1.0, t: float = 0.0, flip := false) -> void:
	var s: Dictionary = D.SHIPS.get(ship_id, D.SHIPS.contrary)
	var f: Dictionary = D.FACTIONS[s.faction]
	var hull: Color = f.hull
	var trim: Color = f.trim
	var glow: Color = f.glow
	var dir := -1.0 if flip else 1.0
	var P := func(x: float, y: float) -> Vector2: return pos + Vector2(x * dir, y) * k
	var poly := func(pts: Array, col: Color) -> void:
		var arr := PackedVector2Array()
		for p in pts: arr.append(P.call(p.x, p.y))
		ci.draw_colored_polygon(arr, col)
	var line := func(pts: Array, col: Color, w: float) -> void:
		var arr := PackedVector2Array()
		for p in pts: arr.append(P.call(p.x, p.y))
		ci.draw_polyline(arr, col, w * k, true)
	# Engine flame (flickers).
	var fl := 18.0 + 8.0 * sin(t * 30.0 + pos.x)
	poly.call([Vector2(-44, -8), Vector2(-44 - fl, 0), Vector2(-44, 8)], Color(glow, 0.85))
	poly.call([Vector2(-44, -4), Vector2(-44 - fl * 0.55, 0), Vector2(-44, 4)], Color(1, 1, 1, 0.9))
	match s.faction:
		"constellation":
			poly.call([Vector2(-46, -14), Vector2(30, -12), Vector2(58, 0), Vector2(30, 12), Vector2(-46, 14)], hull)
			poly.call([Vector2(-30, -12), Vector2(-6, -34), Vector2(8, -34), Vector2(0, -12)], hull.lightened(0.15))
			poly.call([Vector2(-30, 12), Vector2(-6, 34), Vector2(8, 34), Vector2(0, 12)], hull.lightened(0.15))
			line.call([Vector2(-46, 0), Vector2(56, 0)], trim, 2.0)
			_star(ci, P.call(10, 0), 7.0 * k, trim)
			if ship_id == "sloop":
				poly.call([Vector2(-10, -14), Vector2(4, -46), Vector2(16, -14)], trim.darkened(0.1))
			if ship_id == "form7b":
				ci.draw_rect(Rect2(P.call(-28 if not flip else 8, -8), Vector2(20, 16) * k), Color("#f4ead8"))
				line.call([Vector2(-24, -3), Vector2(-12, -3)], hull, 1.5)
				line.call([Vector2(-24, 2), Vector2(-14, 2)], hull, 1.5)
		"megistus":
			poly.call([Vector2(-48, -10), Vector2(-20, -24), Vector2(40, -10), Vector2(66, 0), Vector2(40, 10), Vector2(-20, 24), Vector2(-48, 10)], hull)
			line.call([Vector2(-48, -10), Vector2(-20, -24)], trim, 2.0)
			line.call([Vector2(-48, 10), Vector2(-20, 24)], trim, 2.0)
			line.call([Vector2(-48, -10), Vector2(-48, 10)], trim, 2.0)
			poly.call([Vector2(-40, -6), Vector2(-18, -16), Vector2(36, -6), Vector2(54, 0), Vector2(36, 6), Vector2(-18, 16), Vector2(-40, 6)], hull.lightened(0.14))
			line.call([Vector2(-20, -24), Vector2(40, -10), Vector2(66, 0), Vector2(40, 10), Vector2(-20, 24)], trim, 2.5)
			line.call([Vector2(-36, 0), Vector2(4, 0)], trim, 1.5)
			for i in 3:
				ci.draw_circle(P.call(-30 + i * 10, -10 + absf(i - 1) * 3), 2.2 * k, trim)
			poly.call([Vector2(-26, -24), Vector2(-14, -34), Vector2(-6, -22)], trim)
			poly.call([Vector2(-26, 24), Vector2(-14, 34), Vector2(-6, 22)], trim)
			poly.call([Vector2(10, -6), Vector2(26, 0), Vector2(10, 6)], trim)
			if ship_id == "collector":
				ci.draw_arc(P.call(-6, 0), 30 * k, -1.2, 1.2, 16, Color(trim, 0.8), 2.0 * k)
			if ship_id == "triumvirate":
				for i in 3:
					ci.draw_circle(P.call(-28 + i * 14, -14 + i * 0), 3.5 * k, trim)
		"gondola":
			poly.call([Vector2(-50, 6), Vector2(-40, 14), Vector2(48, 14), Vector2(64, -10), Vector2(52, 2), Vector2(-40, 2)], hull)
			for i in 6:
				var x := -36.0 + i * 14.0
				poly.call([Vector2(x, 2), Vector2(x + 7, 2), Vector2(x + 7, 14), Vector2(x, 14)], trim)
			line.call([Vector2(-50, 6), Vector2(-62, -12)], trim, 2.5)
			poly.call([Vector2(-8, 2), Vector2(-2, -22), Vector2(14, -22), Vector2(18, 2)], hull.lightened(0.2))
			if ship_id != "sprinter":
				ci.draw_arc(P.call(8, -30), 8 * k, PI, TAU, 10, trim, 2 * k)
			if ship_id == "duet":
				poly.call([Vector2(-36, -6), Vector2(-30, -20), Vector2(-20, -20), Vector2(-18, -6)], hull.lightened(0.2))
		"lantern":
			poly.call([Vector2(-44, -12), Vector2(36, -12), Vector2(52, 0), Vector2(36, 12), Vector2(-44, 12)], hull)
			ci.draw_rect(Rect2(P.call(-34 if not flip else 10, -10), Vector2(24, 20) * k), Color("#f4ead8"))
			var lp: Vector2 = P.call(20, -20)
			ci.draw_circle(lp, (9.0 + sin(t * 6.0)) * k, Color(glow, 0.35))
			ci.draw_circle(lp, 5.0 * k, glow)
			line.call([Vector2(20, -12), Vector2(20, -15)], trim, 2.0)
			if ship_id == "parcel":
				ci.draw_rect(Rect2(P.call(-4 if not flip else -14, 10), Vector2(18, 12) * k), Color("#b58a5a"))
			if ship_id == "express":
				for i in 3:
					ci.draw_circle(P.call(-20 + i * 12, -18), 3.0 * k, glow)
		"bootleg":
			poly.call([Vector2(-46, -12), Vector2(26, -14), Vector2(56, 2), Vector2(24, 14), Vector2(-46, 10)], hull)
			line.call([Vector2(-40, -4), Vector2(40, 4)], trim, 3.0)
			poly.call([Vector2(-14, -14), Vector2(-4, -40), Vector2(10, -14)], Color("#e9dcf2"))
			if ship_id == "jackpot":
				ci.draw_circle(P.call(30, 0), 9 * k, trim)
				ci.draw_circle(P.call(30, 0), 5 * k, hull)
			if ship_id == "rateup":
				for i in 3:
					poly.call([Vector2(-30 + i * 12, 8), Vector2(-24 + i * 12, -2), Vector2(-18 + i * 12, 8)], Color("#a6ff7a"))
		_:
			poly.call([Vector2(-44, -12), Vector2(40, -12), Vector2(58, 0), Vector2(40, 12), Vector2(-44, 12)], hull)
	# Cockpit glint.
	ci.draw_circle(P.call(28, -3), 4.0 * k, Color(1, 1, 1, 0.75))


static func _star(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := i * PI / 4.0
		var rr := r if i % 2 == 0 else r * 0.4
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(pts, col)


## Renders one ship to an Image-backed texture (for cards and lists).
static func icon(ship_id: String, size := Vector2i(160, 100)) -> Texture2D:
	return null


## A Megimander's flagship (boss, faces left): a long black hull with gold trim, three crowns for the three rulers,
## gun decks and a gold shield arc.
static func flagship(ci: CanvasItem, pos: Vector2, t: float, hurt: float) -> void:
	var gold := Color("#e3b341")
	var hull := Color("#15121a").lerp(Color(0.6, 0.2, 0.2), hurt * 0.5)
	var P := func(x: float, y: float) -> Vector2: return pos + Vector2(-x, y)
	var poly := func(pts: Array, col: Color) -> void:
		var arr := PackedVector2Array()
		for p in pts: arr.append(P.call(p.x, p.y))
		ci.draw_colored_polygon(arr, col)
	var fl := 30.0 + 10.0 * sin(t * 25.0)
	for y in [-40.0, 0.0, 40.0]:
		poly.call([Vector2(-150, y - 12), Vector2(-150 - fl, y), Vector2(-150, y + 12)], Color("#ffd36b"))
	poly.call([Vector2(-150, -70), Vector2(-60, -110), Vector2(120, -60), Vector2(200, 0), Vector2(120, 60), Vector2(-60, 110), Vector2(-150, 70)], hull)
	poly.call([Vector2(-130, -46), Vector2(-50, -80), Vector2(110, -40), Vector2(170, 0), Vector2(110, 40), Vector2(-50, 80), Vector2(-130, 46)], hull.lightened(0.12))
	var rim := PackedVector2Array()
	for p in [Vector2(-150, -70), Vector2(-60, -110), Vector2(120, -60), Vector2(200, 0), Vector2(120, 60), Vector2(-60, 110), Vector2(-150, 70), Vector2(-150, -70)]:
		rim.append(P.call(p.x, p.y))
	ci.draw_polyline(rim, gold, 4.0, true)
	for i in 5:
		ci.draw_rect(Rect2(P.call(-90 + i * 40, -20) - Vector2(10, 0), Vector2(14, 8)), gold)
		ci.draw_rect(Rect2(P.call(-90 + i * 40, 14) - Vector2(10, 0), Vector2(14, 8)), gold)
	for i in 3:
		var c: Vector2 = P.call(-40 + i * 50, -96 + absf(i - 1) * 14)
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-12, 8), c + Vector2(-12, -6), c + Vector2(-6, 0), c + Vector2(0, -10), c + Vector2(6, 0), c + Vector2(12, -6), c + Vector2(12, 8)]), gold)
	ci.draw_arc(pos, 210.0, PI * 0.6, PI * 1.4, 32, Color(1, 0.82, 0.3, 0.35 + 0.15 * sin(t * 3.0)), 6.0)
