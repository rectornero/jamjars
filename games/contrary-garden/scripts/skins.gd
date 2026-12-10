extends RefCounted
## Grimgor's Back-Room Wardrobe (minigames-spec v3, "Skins"): the second Merch Stand banner.
## Eleven cosmetic skins for YOUR plants. Pure looks: a skin never changes a number, a run or a
## fight, and never shows on a Neighbour's plants. Same rules as the pennants: printed odds,
## no pity, Mulch (from years and the Shed's games) or 1 Lumen a pull, "Take directly" works.
## Drawn in code over the painted models; no AI art. LIC-031: no aura teardrops, no gold or
## electric blue, no lightning; the fern's flames are small pastel tongues on the frond tips.

const BANNER := {
	"id": "wardrobe",
	"title": "Grimgor's Back-Room Wardrobe",
	"tagline": "Skins for your plants. Looks only. Grimgor says they were his. They were not his size.",
	"cost": {"mulch": 5, "lumens": 1},
	"pool": [
		{"id": "skin_tee", "name": "Tour Shirt", "rarity": "common", "species": "", "blurb": "A tiny black tee. The skull logo belongs to no band at all."},
		{"id": "skin_collar", "name": "Studded Collar", "rarity": "common", "species": "", "blurb": "Chrome studs on the stem. Polished on Sundays."},
		{"id": "skin_paint", "name": "Pastel Corpse Paint", "rarity": "common", "species": "", "blurb": "White face, lavender grief. Washes off. Won't."},
		{"id": "skin_vest", "name": "Denim Vest", "rarity": "common", "species": "", "blurb": "Patches for genres nobody has invented yet."},
		{"id": "skin_bandage", "name": "Mosh Bandage", "rarity": "common", "species": "", "blurb": "It has clearly been in the pit. It wants to go back."},
		{"id": "skin_chrome", "name": "Chrome Thistle", "rarity": "rare", "species": "thistle", "blurb": "The thistle in polished chrome. Thistle only."},
		{"id": "skin_bone", "name": "Bone Daisy", "rarity": "rare", "species": "daisy", "blurb": "Petals of bone, ivory and grey. Daisy only."},
		{"id": "skin_smoke", "name": "Stage Smoke", "rarity": "rare", "species": "", "blurb": "A low lavender fog that follows it around."},
		{"id": "skin_spot", "name": "Spotlight Rose", "rarity": "epic", "species": "rose", "blurb": "A pink spotlight finds it. Glitter falls. Rose only."},
		{"id": "skin_flame", "name": "Flaming Fern", "rarity": "epic", "species": "fern", "blurb": "Peach flames on the frond tips that never burn it. Fern only."},
		{"id": "skin_halo", "name": "Gods' Favourite", "rarity": "legend", "species": "", "blurb": "A halo of tiny skulls. The crowd chants its name."},
	],
}

const LAV := Color("#c9a6dc")
const PEACH := Color("#ffb38a")
const MINT := Color("#a8e6cf")
const BONE := Color("#efe3d3")
const INK := Color("#16101c")
const CHROME := Color("#d9e0ea")

static func item(id: String) -> Dictionary:
	for it in BANNER.pool:
		if it.id == id:
			return it
	var f: Dictionary = load("res://scripts/featured.gd").item(id)   # v0.14.4: featured outfits
	if f.get("skin", false):
		return f
	# story mode outfits (story thread, scripts/story/story_skins.gd)
	if ResourceLoader.exists("res://scripts/story/story_skins.gd"):
		var st: Dictionary = load("res://scripts/story/story_skins.gd").item(id)
		if st.get("skin", false):
			return st
	return {}

## Can this skin be worn by this species? (species-only skins say so on their card)
static func fits(id: String, species: String) -> bool:
	var it := item(id)
	return not it.is_empty() and (it.species == "" or it.species == species)

## Skins that recolour the whole model (a palette swap) rather than adding a piece.
static func palette(id: String) -> String:
	return {"skin_chrome": "chrome", "skin_bone": "bone", "skin_paint": "corpse"}.get(id, "")

## A recoloured copy of a model image: "chrome" (cool, high-contrast grey) or "bone" (ivory greys).
static func recolour(img: Image, kind: String) -> Image:
	var out := img.duplicate() as Image
	if out.is_compressed():
		out.decompress()
	out.convert(Image.FORMAT_RGBA8)
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a < 0.02:
				continue
			var l := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
			var n: Color
			if kind == "chrome":
				var s := clampf((l - 0.5) * 1.6 + 0.5, 0.0, 1.0)
				n = Color(s * 0.9 + 0.06, s * 0.93 + 0.06, s + 0.04)
				# keep the faces readable: dark ink stays dark
				if l < 0.18:
					n = Color(l, l, l * 1.1)
			elif kind == "corpse":
				# corpse paint: pale bone skin, lavender in the shadows, ink stays ink
				var s := clampf(l * 0.8 + 0.3, 0.0, 1.0)
				n = Color(s, s * 0.97, s)
				if l < 0.36:
					n = Color(LAV.r * (l + 0.35), LAV.g * (l + 0.3), LAV.b * (l + 0.4))
				if l < 0.14:
					n = Color(l, l * 0.8, l * 1.1)
			else:
				var s := clampf(l * 1.15 + 0.08, 0.0, 1.0)
				n = Color(s, s * 0.95, s * 0.86)
				if l < 0.18:
					n = Color(l * 0.9, l * 0.85, l * 0.8)
			n.a = c.a
			out.set_pixel(x, y, n)
	return out

## Behind the model (spotlight cone, smoke's back layer). X maps model space (192 canvas) to the screen.
static func draw_back(cv: CanvasItem, id: String, X: Callable, used: Rect2, t: float, still: bool) -> void:
	match id:
		"skin_spot":
			var top: Vector2 = X.call(Vector2(96, used.position.y - 120))
			var l: Vector2 = X.call(Vector2(used.position.x - 18, 188))
			var r: Vector2 = X.call(Vector2(used.end.x + 18, 188))
			cv.draw_colored_polygon(PackedVector2Array([top, r, l]), Color("#ffb3d9", 0.16))
			cv.draw_colored_polygon(PackedVector2Array([top, top.lerp(r, 0.9), top.lerp(l, 0.9)]), Color("#ffd6ec", 0.1))
			var f: Vector2 = X.call(Vector2(96, 186))
			var w: float = (r - l).length() * 0.5
			_ellipse(cv, f, w, w * 0.22, Color("#ffb3d9", 0.28))
		"skin_smoke":
			_smoke(cv, X, used, t, still, 0.18)

## Over the model.
## The plant's own body inside the painted area (final forms carry a tall aura above their heads,
## so torso pieces anchor from the feet by stage, not from the top of the picture).
static func body_rect(used: Rect2, form: String) -> Rect2:
	var hh := 70.0 if form == "S" else (105.0 if form in ["A", "B", "BL"] else 132.0)
	hh = minf(hh, used.size.y)
	var w := minf(used.size.x, hh * 0.78)
	return Rect2(96.0 - w / 2.0, 186.0 - hh, w, hh)

static func draw_front(cv: CanvasItem, id: String, X: Callable, used: Rect2, t: float, still: bool, form := "AF") -> void:
	var body := body_rect(used, form)
	var top := body.position.y
	var h := body.size.y
	var cx := body.get_center().x
	var w := body.size.x
	match id:
		"skin_tee":
			var y0 := top + h * 0.56
			var y1 := top + h * 0.78
			var hw := w * 0.16
			_poly(cv, X, [Vector2(cx - hw, y0), Vector2(cx + hw, y0), Vector2(cx + hw * 1.15, y1), Vector2(cx - hw * 1.15, y1)], INK)
			_poly(cv, X, [Vector2(cx - hw, y0), Vector2(cx - hw * 1.7, y0 + h * 0.06), Vector2(cx - hw * 1.3, y0 + h * 0.1), Vector2(cx - hw * 0.9, y0 + h * 0.05)], INK)
			_poly(cv, X, [Vector2(cx + hw, y0), Vector2(cx + hw * 1.7, y0 + h * 0.06), Vector2(cx + hw * 1.3, y0 + h * 0.1), Vector2(cx + hw * 0.9, y0 + h * 0.05)], INK)
			# a made-up skull logo: no band, no letters
			var sk := Vector2(cx, (y0 + y1) * 0.5)
			var r := hw * 0.42
			_circ(cv, X, sk, r, BONE)
			_poly(cv, X, [sk + Vector2(-r * 0.6, r * 0.6), sk + Vector2(r * 0.6, r * 0.6), sk + Vector2(r * 0.4, r * 1.3), sk + Vector2(-r * 0.4, r * 1.3)], BONE)
			_circ(cv, X, sk + Vector2(-r * 0.38, 0), r * 0.26, INK)
			_circ(cv, X, sk + Vector2(r * 0.38, 0), r * 0.26, INK)
			_poly(cv, X, [sk + Vector2(-r * 1.4, -r * 0.9), sk + Vector2(-r * 0.7, -r * 0.5), sk + Vector2(-r * 1.0, -r * 0.2)], LAV)
			_poly(cv, X, [sk + Vector2(r * 1.4, -r * 0.9), sk + Vector2(r * 0.7, -r * 0.5), sk + Vector2(r * 1.0, -r * 0.2)], LAV)
		"skin_collar":
			var y := top + h * 0.6
			var hw := w * 0.17
			_poly(cv, X, [Vector2(cx - hw, y - 4), Vector2(cx + hw, y - 4), Vector2(cx + hw, y + 4), Vector2(cx - hw, y + 4)], INK)
			for i in 5:
				var p := Vector2(cx - hw + (i + 0.5) * hw * 2.0 / 5.0, y)
				_poly(cv, X, [p + Vector2(-2.6, 3), p + Vector2(0, -6), p + Vector2(2.6, 3)], CHROME)
		"skin_paint":
			# the palette does the face; a few lavender tear-streaks under it
			for i in 3:
				var p := Vector2(cx + (i - 1) * w * 0.22, top + h * 0.34)
				_poly(cv, X, [p + Vector2(-2.5, 0), p + Vector2(2.5, 0), p + Vector2(0, 14)], Color(LAV, 0.75))
		"skin_vest":
			var y0 := top + h * 0.52
			var y1 := top + h * 0.8
			var hw := w * 0.2
			_poly(cv, X, [Vector2(cx - hw, y0), Vector2(cx - hw * 0.25, y0), Vector2(cx - hw * 0.3, y1), Vector2(cx - hw * 1.1, y1)], Color("#6f86ad"))
			_poly(cv, X, [Vector2(cx + hw * 0.25, y0), Vector2(cx + hw, y0), Vector2(cx + hw * 1.1, y1), Vector2(cx + hw * 0.3, y1)], Color("#6f86ad"))
			var pc := [MINT, LAV, PEACH, BONE]
			for i in 4:
				var p := Vector2(cx + (-1 if i % 2 == 0 else 1) * hw * 0.62, y0 + (y1 - y0) * (0.28 + 0.42 * (i / 2)))
				_poly(cv, X, [p + Vector2(-5, -5), p + Vector2(5, -5), p + Vector2(5, 5), p + Vector2(-5, 5)], pc[i])
				_poly(cv, X, [p + Vector2(-2, -3), p + Vector2(2, -3), p + Vector2(0, 3)], INK)
		"skin_bandage":
			var hc := Vector2(cx + w * 0.18, top + h * 0.12)
			var a := Vector2(14, -6)
			var b := Vector2(5, 12)
			_poly(cv, X, [hc - a - b * 0.3, hc + a - b * 0.3, hc + a + b * 0.3, hc - a + b * 0.3], Color("#f3c9b6"))
			_poly(cv, X, [hc - b - a * 0.3, hc - b + a * 0.3, hc + b + a * 0.3, hc + b - a * 0.3], Color("#f3c9b6"))
			_circ(cv, X, hc, 2.6, Color("#e0605e", 0.8))
		"skin_chrome":
			var k := fmod(t * 0.35, 1.6) - 0.3 if not still else 0.4
			var sx := used.position.x + used.size.x * k
			_poly(cv, X, [Vector2(sx, top), Vector2(sx + 10, top), Vector2(sx - 30, top + h), Vector2(sx - 40, top + h)], Color(1, 1, 1, 0.22))
			_star(cv, X.call(Vector2(cx + w * 0.22, top + h * 0.18)), 6.0 + (0.0 if still else 2.0 * sin(t * 5.0)), Color(1, 1, 1, 0.9))
		"skin_bone":
			_star(cv, X.call(Vector2(cx - w * 0.25, top + h * 0.15)), 4.0, Color(BONE, 0.7))
		"skin_smoke":
			_smoke(cv, X, used, t + 1.7, still, 0.24)
		"skin_spot":
			for i in 9:
				var ph := fmod(t * 0.4 + i * 0.137, 1.0) if not still else (i * 0.11)
				var p := Vector2(used.position.x + fmod(i * 37.0, used.size.x), used.position.y - 20 + ph * (used.size.y + 20))
				_star(cv, X.call(p), 2.4, Color(["#ffd6ec", "#fff3b0", "#c9a6dc"][i % 3], 1.0 - ph * 0.6))
		"skin_flame":
			# small peach tongues on the frond tips; flicker, never a body aura
			var uw := used.size.x
			var ut := used.position.y
			var uh := used.size.y
			var tips := [Vector2(used.position.x + uw * 0.12, ut + uh * 0.3), Vector2(96 - uw * 0.16, ut + uh * 0.06),
				Vector2(96 + uw * 0.16, ut + uh * 0.06), Vector2(used.end.x - uw * 0.12, ut + uh * 0.3)]
			for i in tips.size():
				var p: Vector2 = tips[i]
				var f := 1.0 if still else 0.8 + 0.3 * sin(t * 11.0 + i * 1.9)
				_poly(cv, X, [p + Vector2(-6, 2), p + Vector2(0, -18 * f), p + Vector2(6, 2)], Color(PEACH, 0.9))
				_poly(cv, X, [p + Vector2(-3, 2), p + Vector2(0, -9 * f), p + Vector2(3, 2)], Color("#fff0e0", 0.95))
		"gala_diva":
			# Bloodmoon Gala (featured 5★): black thorn-lace gown, skull pearls, a crimson veil
			var g0 := top + h * 0.5
			var gw := w * 0.34
			_poly(cv, X, [Vector2(cx - gw * 0.55, g0), Vector2(cx + gw * 0.55, g0), Vector2(cx + gw * 1.25, top + h), Vector2(cx - gw * 1.25, top + h)], Color(INK, 0.92))
			for i in 7:
				var lx := cx - gw * 1.1 + i * gw * 0.37
				_poly(cv, X, [Vector2(lx - 3, top + h - 2), Vector2(lx, top + h - 10), Vector2(lx + 3, top + h - 2)], Color("#7a1f3d"))
			for i in 5:
				var a := PI * (0.15 + 0.7 * i / 4.0)
				var p := Vector2(cx + cos(a) * gw * 0.6, g0 - h * 0.06 + sin(a) * h * 0.08)
				_circ(cv, X, p, 3.2, BONE)
				_circ(cv, X, p + Vector2(-0.9, -0.3), 0.8, INK)
				_circ(cv, X, p + Vector2(0.9, -0.3), 0.8, INK)
			var sway := 0.0 if still else sin(t * 1.6) * 3.0
			_poly(cv, X, [Vector2(cx - w * 0.3, top + h * 0.02), Vector2(cx + w * 0.3, top + h * 0.02), Vector2(cx + w * 0.42 + sway, top + h * 0.42), Vector2(cx - w * 0.42 + sway, top + h * 0.42)], Color("#c0123c", 0.38))
			_poly(cv, X, [Vector2(cx - w * 0.32, top), Vector2(cx + w * 0.32, top), Vector2(cx + w * 0.28, top + 4), Vector2(cx - w * 0.28, top + 4)], INK)
		"skin_halo":
			var hc := Vector2(96, used.position.y + 2)
			for i in 6:
				var a := float(i) / 6.0 * TAU + (0.0 if still else t * 0.9)
				var p := hc + Vector2(cos(a) * maxf(28.0, w * 0.42), sin(a) * 8.0)
				var front := sin(a) > 0.0
				var r := 6.0 if front else 4.6
				_circ(cv, X, p, r, Color(BONE, 1.0 if front else 0.7))
				_circ(cv, X, p + Vector2(-r * 0.38, 0), r * 0.26, INK)
				_circ(cv, X, p + Vector2(r * 0.38, 0), r * 0.26, INK)

# --- shape helpers in model space ---------------------------------------------

static func _poly(cv: CanvasItem, X: Callable, pts: Array, col: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(X.call(p))
	cv.draw_colored_polygon(out, col)

static func _circ(cv: CanvasItem, X: Callable, c: Vector2, r: float, col: Color) -> void:
	var a: Vector2 = X.call(c)
	var b: Vector2 = X.call(c + Vector2(r, 0))
	cv.draw_circle(a, maxf(0.6, (b - a).length()), col)

static func _ell(cv: CanvasItem, X: Callable, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var out := PackedVector2Array()
	for i in 20:
		var a := float(i) / 20.0 * TAU
		out.append(X.call(c + Vector2(cos(a) * rx, sin(a) * ry)))
	cv.draw_colored_polygon(out, col)

static func _ellipse(cv: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var out := PackedVector2Array()
	for i in 20:
		var a := float(i) / 20.0 * TAU
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	cv.draw_colored_polygon(out, col)

static func _star(cv: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.25, -r * 0.25), p + Vector2(r, 0), p + Vector2(r * 0.25, r * 0.25),
		p + Vector2(0, r), p + Vector2(-r * 0.25, r * 0.25), p + Vector2(-r, 0), p + Vector2(-r * 0.25, -r * 0.25)]), col)

static func _smoke(cv: CanvasItem, X: Callable, used: Rect2, t: float, still: bool, a: float) -> void:
	for i in 5:
		var ph := 0.0 if still else sin(t * 0.7 + i * 1.3)
		var p := Vector2(used.position.x - 14 + i * (used.size.x + 28) / 4.0 + ph * 6.0, 182 - (i % 2) * 6)
		_ell(cv, X, p, 26 + (i % 3) * 6, 9, Color(LAV, a))
