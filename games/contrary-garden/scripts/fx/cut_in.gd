class_name CutIn
extends RefCounted
## The ticket cut-in (Nero 15 Dec 00:55-01:01): ultimates in battle and big pulls at the Merch Stand share it.
## A slim concert ticket wipes in from one side, slams (white flash, shudder), holds with speed lines while the
## art pushes in, then its stub tears off and falls while the body zips away. One source: battle_screen calls
## this, so does the Merch Stand.
##
## Use: call CutIn.draw(self, t, opts) from _draw() every frame while 0 <= t < CutIn.DUR, and fire your own
## sounds / shake / particles on CutIn.beats(t_prev, t) ("wipe", "slam", "tear"). Drawing only, no state.
##
## opts (all optional except fonts):
##   art: Texture2D        painting shown in the ticket window; face_y: float (0 top..1 bottom) to crop on the eyes
##   col: Color            accent (type / rarity colour): print border, speed lines, title
##   dirx: float           1 = in from the left (yours), -1 = in from the right (rival)
##   theme: String         "yours" | "rival" | "pull_epic" | "pull_legend"
##   stamp: String         tag over the ticket ("YOUR ULTIMATE", "RIVAL ULTIMATE!", "★★★★★ LEGEND")
##   title: String         big name punched in under the ticket; line: String  typed under the title
##   info: String          printed line under the art ("ADMIT ONE · ROW 2 SEAT 19 · No. 004213")
##   stub: Array[String]   up to 3 lines printed up the stub (big, middle, small)
##   serial: int           seeds the barcode
##   fonts: {"metal": Font, "rocker": Font}
##   base: Transform2D     your canvas transform (offset/scale); view: Rect2 the area to dim (canvas units)
##   center: Vector2       ticket centre (canvas units), default (360, 560); title_y default center.y + 260
##   reduce_motion: bool

const DUR := 1.7
const SLAM := 0.16
const OUT := 0.22
const TILT := -0.17
const W := 690.0
const H := 300.0
const STUB := 150.0

const THEMES := {
	"yours": {"paper": Color("#f1e6cf"), "ink": Color("#2a1620"), "glow": Color("#7fe0b0"), "edge": Color("#080208"), "hazard": false},
	"rival": {"paper": Color("#1c0d14"), "ink": Color("#ff8a8a"), "glow": Color("#ff4a4a"), "edge": Color("#ff4a4a"), "hazard": true},
	"pull_epic": {"paper": Color("#ece0ff"), "ink": Color("#2a1640"), "glow": Color("#b48cff"), "edge": Color("#080208"), "hazard": false},
	"pull_legend": {"paper": Color("#f6dc8a"), "ink": Color("#3a2208"), "glow": Color("#ffd24a"), "edge": Color("#080208"), "hazard": false, "foil": true},
}

## Beats crossed between two times: "wipe" at 0, "slam" at SLAM, "tear" at DUR - OUT. Start t_prev at -1.
static func beats(t0: float, t1: float) -> Array:
	var out: Array = []
	if t0 < 0.0 and t1 >= 0.0:
		out.append("wipe")
	if t0 < SLAM and t1 >= SLAM:
		out.append("slam")
	if t0 < DUR - OUT and t1 >= DUR - OUT:
		out.append("tear")
	return out

## Where the ticket's trailing edge is (canvas units): a good place to stream particles from.
static func trail_point(t: float, opts: Dictionary) -> Vector2:
	var dirx: float = opts.get("dirx", 1.0)
	return _centre(t, opts) + Vector2(-dirx * 380.0, 0)

static func _centre(t: float, opts: Dictionary) -> Vector2:
	var dirx: float = opts.get("dirx", 1.0)
	var cen: Vector2 = opts.get("center", Vector2(360, 560))
	var e_in := clampf(t / SLAM, 0.0, 1.0)
	var e_out := clampf((t - (DUR - OUT)) / OUT, 0.0, 1.0)
	var slide := (1.0 - pow(1.0 - e_in, 3.0)) - 0.05 * sin(clampf((t - SLAM) / 0.2, 0.0, 1.0) * PI)
	return cen + Vector2(-dirx * 936.0 * (1.0 - slide) + dirx * 1008.0 * e_out * e_out, 0)

static func draw(ci: CanvasItem, t: float, opts: Dictionary) -> void:
	var th: Dictionary = THEMES.get(str(opts.get("theme", "yours")), THEMES.yours)
	var col: Color = opts.get("col", Color("#f2c14e"))
	var dirx: float = opts.get("dirx", 1.0)
	var base: Transform2D = opts.get("base", Transform2D())
	var view: Rect2 = opts.get("view", Rect2(0, 0, 720, 1280))
	var cen: Vector2 = opts.get("center", Vector2(360, 560))
	var fonts: Dictionary = opts.get("fonts", {})
	var metal: Font = fonts.get("metal", ThemeDB.fallback_font)
	var rocker: Font = fonts.get("rocker", ThemeDB.fallback_font)
	var calm: bool = opts.get("reduce_motion", false)
	var glow: Color = th.glow
	var e_in := clampf(t / SLAM, 0.0, 1.0)
	var e_out := clampf((t - (DUR - OUT)) / OUT, 0.0, 1.0)
	var a := clampf(t / 0.06, 0.0, 1.0) * (1.0 - e_out * e_out)
	ci.draw_set_transform_matrix(base)
	# 1. the screen dims toward the accent, team-coloured rays turn behind everything
	var dark := col.darkened(0.7)
	ci.draw_rect(view, Color(dark.r * 0.4, dark.g * 0.4, dark.b * 0.4, 0.86 * a))
	for i in 18:
		var ang := float(i) / 18.0 * TAU + t * 0.6 * dirx
		ci.draw_colored_polygon(PackedVector2Array([cen, cen + Vector2.from_angle(ang - 0.07) * 1400.0, cen + Vector2.from_angle(ang + 0.07) * 1400.0]),
			Color(glow, (0.2 if i % 2 == 0 else 0.08) * a))
	# 2. the ticket: wipes in, overshoots, shudders after the slam, zips out
	var bc := _centre(t, opts)
	var scr := clampf(1.0 - (t - SLAM) / 0.5, 0.0, 1.0) if t >= SLAM else 0.0
	var shud := Vector2.ZERO if calm else Vector2(sin(t * 63.0), cos(t * 51.0)) * 5.0 * scr
	var band_t := base * Transform2D(TILT * dirx, bc + shud)
	var stub_t := base * Transform2D(TILT * dirx, _centre(minf(t, DUR - OUT), opts) + shud)
	ci.draw_set_transform_matrix(band_t)
	var BW := 1150.0
	for i in 22:
		var ly := -H / 2.0 - 60.0 + fmod(i * 47.7, H + 120.0)
		var speed := 1400.0 + fmod(i * 211.0, 900.0)
		var lx := (fmod(i * 173.0 + t * speed, BW) - BW / 2.0) * dirx
		var ll := 90.0 + fmod(i * 61.0, 160.0)
		ci.draw_line(Vector2(lx, ly), Vector2(lx - dirx * ll, ly), Color(col.lightened(0.5), (0.35 if i % 3 else 0.6) * a), 2.0 if i % 3 else 4.0)
	_ticket(ci, t, opts, th, col, dirx, a, e_out, band_t, stub_t, metal, rocker)
	ci.draw_set_transform_matrix(base)
	# cinema bars, slam flash, exit flash
	var bar := 120.0 * (1.0 - pow(1.0 - e_in, 2.0)) * (1.0 - e_out)
	ci.draw_rect(Rect2(view.position, Vector2(view.size.x, bar)), Color(0.02, 0.0, 0.03, a))
	ci.draw_rect(Rect2(view.position.x, view.end.y - bar, view.size.x, bar), Color(0.02, 0.0, 0.03, a))
	var fl := clampf(1.0 - (t - SLAM) / 0.12, 0.0, 1.0) if t >= SLAM else 0.0
	if fl > 0.0:
		ci.draw_rect(view, Color(1, 1, 1, 0.75 * fl))
	if e_out > 0.0:
		ci.draw_rect(view, Color(col.lightened(0.5), 0.5 * sin(e_out * PI)))
	# 3. the title punched in under the ticket, then the line typed under it
	var nm := str(opts.get("title", "")).to_upper()
	var ty: float = opts.get("title_y", cen.y + 260.0)
	var nt := clampf((t - 0.18) / 0.22, 0.0, 1.0)
	if nm != "" and nt > 0.0:
		var fs := fit(nm, metal, 78, 670.0)
		var ns := 1.0 + 0.6 * pow(1.0 - nt, 3.0) - 0.08 * sin(nt * PI)
		var na := a * nt
		ci.draw_set_transform_matrix(base * Transform2D(TILT * dirx * 0.6, Vector2(ns, ns), 0.0, Vector2(cen.x + (bc.x - cen.x) * 0.25, ty)))
		for o in [Vector2(-4, 0), Vector2(4, 0), Vector2(0, -4), Vector2(0, 6), Vector2(4, 6)]:
			text(ci, o, nm, metal, fs, Color(0.03, 0.01, 0.03, na), true)
		text(ci, Vector2.ZERO, nm, metal, fs, Color(col.lightened(0.45), na), true)
		ci.draw_set_transform_matrix(base)
	var line: String = opts.get("line", "")
	if line != "":
		var n := int(clampf((t - 0.3) * 48.0, 0, line.length()))
		var lf := fit(line, rocker, 30, 660.0)
		text(ci, Vector2(cen.x + 2, ty + 73), line.substr(0, n), rocker, lf, Color(0, 0, 0, 0.8 * a), true)
		text(ci, Vector2(cen.x, ty + 70), line.substr(0, n), rocker, lf, Color(opts.get("line_col", Color("#f6f1e7")), a), true)

static func _ticket(ci: CanvasItem, t: float, opts: Dictionary, th: Dictionary, col: Color, dirx: float, a: float, tear: float,
		band_t: Transform2D, stub_t: Transform2D, metal: Font, rocker: Font) -> void:
	var x0 := -W / 2.0
	var x1 := W / 2.0
	var y0 := -H / 2.0
	var y1 := H / 2.0
	var nx := (x1 - STUB) if dirx > 0.0 else (x0 + STUB)
	var body := Rect2(x0, y0, nx - x0, H) if dirx > 0.0 else Rect2(nx, y0, x1 - nx, H)
	var stub := Rect2(nx, y0, x1 - nx, H) if dirx > 0.0 else Rect2(x0, y0, nx - x0, H)
	var ink := Color(th.ink, a)
	var serial: int = opts.get("serial", 0)
	# the stamp over the top edge
	var stamp: String = opts.get("stamp", "")
	if stamp != "":
		var sw: float = metal.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 36.0
		var sr := Rect2((x0 + 60.0) if dirx > 0.0 else (x1 - STUB - 20.0 - sw), y0 - 52.0, sw, 46.0)
		ci.draw_rect(sr.grow(4), Color(0.03, 0.01, 0.03, a))
		ci.draw_rect(sr, Color(th.glow, a))
		if th.hazard:
			for j in int(sr.size.x / 22.0) + 2:
				var hx := sr.position.x + j * 22.0
				ci.draw_colored_polygon(PackedVector2Array([Vector2(hx, sr.end.y), Vector2(hx + 8, sr.end.y), Vector2(minf(hx + 14, sr.end.x), sr.end.y - 7), Vector2(minf(hx + 6, sr.end.x), sr.end.y - 7)]), Color(0.03, 0.01, 0.03, a))
		text(ci, Vector2(sr.get_center().x, sr.end.y - 12), stamp, metal, 30, Color(0.03, 0.01, 0.03, a), true)
	if tear <= 0.0:
		_paper(ci, poly(Rect2(x0, y0, W, H), 14.0, nx), th, a)
	else:
		_paper(ci, poly(body, 14.0), th, a)
	# the art in a print border
	var ar := Rect2(body.position.x + 16, y0 + 16, body.size.x - 32, H - 70)
	ci.draw_rect(ar.grow(5), Color(col, a))
	var art: Texture2D = opts.get("art", null)
	if art != null:
		var aw := float(art.get_width())
		var ah := float(art.get_height())
		var push := 1.0 + 0.08 * clampf((t - SLAM) / (DUR - 0.4), 0.0, 1.0)
		var src_w := aw / push
		var src_h := minf(ah, src_w * ar.size.y / ar.size.x)
		var fy: float = float(opts.get("face_y", 0.2)) * ah
		var sx := (aw - src_w) / 2.0 + dirx * 10.0 * t
		var sy := clampf(fy - src_h * 0.42, 0.0, ah - src_h)
		ci.draw_texture_rect_region(art, ar, Rect2(sx, sy, src_w, src_h), Color(1, 1, 1, a))
	if th.get("foil", false):
		# a foil glint sweeping across the legend ticket
		var gx := ar.position.x + fmod(t * 700.0, ar.size.x + 300.0) - 150.0
		ci.draw_colored_polygon(PackedVector2Array([Vector2(gx, ar.position.y), Vector2(gx + 60, ar.position.y), Vector2(gx + 10, ar.end.y), Vector2(gx - 50, ar.end.y)]), Color(1, 1, 0.9, 0.35 * a))
	ci.draw_rect(ar, Color(0.03, 0.01, 0.03, a), false, 3.0)
	var info: String = opts.get("info", "")
	if info != "":
		text(ci, Vector2(ar.get_center().x, y1 - 20), info, rocker, fit(info, rocker, 20, ar.size.x), ink, true)
	if tear <= 0.0:
		var yy := y0 + 22.0
		while yy < y1 - 20.0:
			ci.draw_circle(Vector2(nx, yy), 3.2, Color(th.edge if th.hazard else Color(0.03, 0.01, 0.03), 0.8 * a))
			yy += 13.0
	# the stub: in the ticket's space while attached, then falling on its own
	var space := band_t
	if tear > 0.0:
		var c := stub.get_center()
		space = stub_t * Transform2D(dirx * 0.9 * tear, c + Vector2(-dirx * 30.0 * tear, 380.0 * tear * tear)) * Transform2D(0.0, -c)
		ci.draw_set_transform_matrix(space)
		_paper(ci, poly(stub, 14.0), th, a)
	var bx0 := stub.end.x - 34.0 if dirx > 0.0 else stub.position.x + 10.0
	var by := y0 + 22.0
	var i := 0
	while by < y1 - 22.0:
		var bt := 2.0 + float((serial >> (i % 20)) & 3)
		ci.draw_rect(Rect2(bx0, by, 24.0, bt), ink)
		by += bt + 2.0 + float(i % 3)
		i += 1
	var lines: Array = opts.get("stub", [])
	var tx := (stub.position.x + stub.end.x - 34.0) / 2.0 if dirx > 0.0 else (stub.position.x + 34.0 + stub.end.x) / 2.0
	ci.draw_set_transform_matrix(space * Transform2D(-PI / 2.0, Vector2(tx, 0.0)))
	var L := H - 44.0
	var big_col := col.lightened(0.2) if th.paper.get_luminance() < 0.4 else col.darkened(0.35)
	if lines.size() > 0:
		text(ci, Vector2(0, -26), str(lines[0]), metal, fit(str(lines[0]), metal, 34, L), Color(big_col, a), true)
	if lines.size() > 1:
		text(ci, Vector2(0, 8), str(lines[1]), rocker, fit(str(lines[1]), rocker, 20, L), ink, true)
	if lines.size() > 2:
		text(ci, Vector2(0, 38), str(lines[2]), rocker, fit(str(lines[2]), rocker, 18, L), ink, true)
	ci.draw_set_transform_matrix(band_t)

## A ticket outline: a rect with concave corner bites (cr) and, at x = nx, half-round notches top and bottom.
static func poly(r: Rect2, cr: float, nx := INF) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var arcs: Array = [[Vector2(r.position.x, r.position.y), PI / 2.0, 0.0]]
	if nx != INF:
		arcs.append([Vector2(nx, r.position.y), PI, 0.0])
	arcs.append([Vector2(r.end.x, r.position.y), PI, PI / 2.0])
	arcs.append([Vector2(r.end.x, r.end.y), PI * 1.5, PI])
	if nx != INF:
		arcs.append([Vector2(nx, r.end.y), 0.0, -PI])
	arcs.append([Vector2(r.position.x, r.end.y), 0.0, -PI / 2.0])
	for ac in arcs:
		for i in 7:
			pts.append(ac[0] + Vector2.from_angle(lerpf(ac[1], ac[2], i / 6.0)) * cr)
	return pts

static func _paper(ci: CanvasItem, p: PackedVector2Array, th: Dictionary, a: float) -> void:
	var sh := PackedVector2Array()
	for q in p:
		sh.append(q + Vector2(10, 14))
	ci.draw_colored_polygon(sh, Color(0, 0, 0, 0.45 * a))
	var closed := p.duplicate()
	closed.append(p[0])
	ci.draw_polyline(closed, Color(th.glow, 0.45 * a), 16.0)
	ci.draw_colored_polygon(p, Color(th.paper, a))
	ci.draw_polyline(closed, Color(th.edge, a), 5.0)

static func text(ci: CanvasItem, pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	ci.draw_string_outline(font, Vector2(x, pos.y + 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(3, fs / 7), Color(0, 0, 0, 0.6 * col.a))
	ci.draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

static func fit(s: String, font: Font, fs: int, w: float) -> int:
	while fs > 12 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	return fs
