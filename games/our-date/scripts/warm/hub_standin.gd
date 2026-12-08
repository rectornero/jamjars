extends RefCounted
## The stand-in figure for someone the art desk has not painted yet: one adult shadow, eight heads tall,
## no face, at most one detail in colour. Drawn in code and lit by the room's own lamps (hub_figure.gd
## clips that light to this shape). It is a placeholder on purpose: it should read as "a grown woman is
## standing here", never as a portrait.
## Owner: the warm UI thread.
##
## `s`: tone (shadow colour), accent (the one detail), side (+1 = they favour the right),
##      pose "hips" | "cup" | "table" | "bar",  hair_style "bun" | "beret" | "pinned" | "ponytail",
##      wear "jacket" | "coat" | "bib" | "apron",  wraps (hand wraps), cloth (bar cloth on a shoulder),
##      sw / ww / hw (half widths of shoulders, waist, hips, in body heights).

const ARMS := {
	# pose: [[elbow, wrist] on their right (viewer's left), [elbow, wrist] on their left]
	"hips": [[Vector2(-0.192, 0.672), Vector2(-0.108, 0.598)], [Vector2(0.192, 0.672), Vector2(0.108, 0.598)]],
	"cup": [[Vector2(-0.106, 0.668), Vector2(-0.03, 0.708)], [Vector2(0.106, 0.668), Vector2(0.03, 0.708)]],
	"table": [[Vector2(-0.178, 0.668), Vector2(-0.1, 0.6)], [Vector2(0.132, 0.652), Vector2(0.14, 0.52)]],
	"bar": [[Vector2(-0.152, 0.63), Vector2(-0.05, 0.585)], [Vector2(0.152, 0.63), Vector2(0.05, 0.585)]],
}


static var _warned := {}


## Fill a polygon; when it cannot be triangulated, say which shape (once) and draw nothing for it.
static func fill(ci: CanvasItem, pts: PackedVector2Array, colr: Color, label := "") -> void:
	if Geometry2D.triangulate_polygon(pts).is_empty():
		if not _warned.has(label):
			_warned[label] = true
			push_warning("hub_standin: shape '%s' does not triangulate" % label)
		return
	ci.draw_colored_polygon(pts, colr)


## A closed (or open) smooth curve through `pts`.
static func smooth(pts: Array, closed := true, steps := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	if n < 3:
		for p in pts:
			out.append(p)
		return out
	var spans := n if closed else n - 1
	for i in spans:
		var p0: Vector2 = pts[(i - 1 + n) % n] if closed else pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[(i + 1) % n] if closed else pts[mini(i + 1, n - 1)]
		var p3: Vector2 = pts[(i + 2) % n] if closed else pts[mini(i + 2, n - 1)]
		for k in steps:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(k) / float(steps)))
	if not closed:
		out.append(pts[n - 1])
	return out


## A soft tube along `path` (already in screen pixels) with a width at every point: limbs with a little shape.
static func tube(ci: CanvasItem, path: Array, widths: Array, colr: Color) -> void:
	var mid := smooth(path, false, 5)
	var n := mid.size()
	if n < 2:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in n:
		var f := float(i) / float(n - 1) * float(path.size() - 1)
		var k := mini(int(f), path.size() - 2)
		var w := lerpf(float(widths[k]), float(widths[k + 1]), smoothstep(0.0, 1.0, f - k)) * 0.5
		var d: Vector2 = (mid[mini(i + 1, n - 1)] - mid[maxi(i - 1, 0)]).normalized()
		var o := d.orthogonal() * w
		left.append(mid[i] + o)
		right.append(mid[i] - o)
	right.reverse()
	left.append_array(right)
	fill(ci, left, colr, "tube")
	ci.draw_circle(mid[0], float(widths[0]) * 0.5, colr)
	ci.draw_circle(mid[n - 1], float(widths[widths.size() - 1]) * 0.5, colr)


static func _poly(ci: CanvasItem, xf: Transform2D, pts: Array, colr: Color, mirror := true, steps := 6, label := "poly") -> void:
	var all: Array = []
	for p in pts:
		all.append(xf * (p as Vector2))
	if mirror:
		for i in range(pts.size() - 1, -1, -1):
			var p: Vector2 = pts[i]
			if absf(p.x) > 0.0001:
				all.append(xf * Vector2(-p.x, p.y))
	fill(ci, smooth(all, true, steps), colr, label)


static func draw(ci: CanvasItem, feet: Vector2, h: float, s: Dictionary, breath := 0.0, lean := 0.0) -> void:
	var tone: Color = s.get("tone", Color("#2a2422"))
	var accent: Color = s.get("accent", Color("#e0a03a"))
	var soft := Color(tone.lightened(0.09), 0.9)
	var side := float(s.get("side", 1.0))
	var pose := String(s.get("pose", "hips"))
	var wear := String(s.get("wear", "jacket"))
	var hs := String(s.get("hair_style", "bun"))
	var sw := float(s.get("sw", 0.102))
	var ww := float(s.get("ww", 0.066))
	var hw := float(s.get("hw", 0.096))
	var b := breath * 0.003
	var xf := Transform2D(Vector2(h, 0), Vector2(lean * 0.035 * h, -h), feet)
	# the head turns a little further than the body leans
	var pivot := Vector2(0, 0.862)
	var hf := xf * Transform2D(-lean * 0.07 - float(s.get("tilt", 0.0)), pivot) * Transform2D(0.0, -pivot + Vector2(0, b))

	# --- legs ---
	var wide := pose == "hips"
	var booted := wear == "jacket" or wear == "coat"
	for sx: float in [-1.0, 1.0]:
		var kx := 0.066 if wide else (0.04 if sx == side else 0.05)
		var ax := 0.082 if wide else (0.03 if sx == side else 0.062)
		var thigh := 0.096 if wear == "jacket" else 0.09
		var path := [xf * Vector2(sx * 0.05, 0.53), xf * Vector2(sx * lerpf(0.05, kx, 0.5), 0.41), xf * Vector2(sx * kx, 0.285),
			xf * Vector2(sx * lerpf(kx, ax, 0.45), 0.19), xf * Vector2(sx * ax, 0.055)]
		var lw := [thigh * h, thigh * 0.86 * h, 0.062 * h, (0.062 if booted else 0.056) * h, (0.044 if booted else 0.034) * h]
		tube(ci, path, lw, tone)
		var toe := sx * (0.042 if (wide or sx != side) else 0.026)
		_poly(ci, xf, [Vector2(sx * (ax - 0.027), 0.062), Vector2(sx * (ax + 0.027), 0.062), Vector2(sx * (ax + 0.012) + toe, 0.014),
			Vector2(sx * ax + toe, 0.0), Vector2(sx * (ax - 0.028), 0.0), Vector2(sx * (ax - 0.034), 0.02)], tone, false, 4, "foot")

	# --- hair that falls behind the shoulders ---
	if hs == "ponytail":
		tube(ci, [hf * Vector2(-side * 0.02, 0.985), hf * Vector2(-side * 0.082, 0.975), hf * Vector2(-side * 0.108, 0.9), hf * Vector2(-side * 0.094, 0.81)],
			[0.05 * h, 0.062 * h, 0.05 * h, 0.012 * h], tone)

	# --- shoulders, chest, waist, hips: one piece ---
	_poly(ci, xf, [Vector2(0.0, 0.852 + b), Vector2(0.03, 0.85 + b), Vector2(0.064, 0.834 + b), Vector2(sw - 0.012, 0.816 + b), Vector2(sw, 0.79 + b),
		Vector2(sw - 0.01, 0.745 + b), Vector2(sw - 0.016, 0.705), Vector2(ww + 0.008, 0.668), Vector2(ww, 0.635),
		Vector2(lerpf(ww, hw, 0.62), 0.588), Vector2(hw, 0.538), Vector2(hw - 0.006, 0.498), Vector2(0.0, 0.488)], tone, true, 6, "torso")

	# --- clothes that change the outline ---
	match wear:
		"coat":       # long and narrow, belted: a column, not a bell
			_poly(ci, xf, [Vector2(0.0, 0.648), Vector2(ww + 0.006, 0.642), Vector2(hw + 0.004, 0.545), Vector2(hw + 0.012, 0.4), Vector2(hw + 0.019, 0.226),
				Vector2(0.0, 0.218)], tone, true, 6, "coat")
		"bib", "apron":
			_poly(ci, xf, [Vector2(0.0, 0.648), Vector2(ww + 0.004, 0.642), Vector2(hw + 0.01, 0.545), Vector2(hw + 0.026, 0.36), Vector2(hw + 0.033, 0.166),
				Vector2(0.0, 0.156)], tone, true, 6, "apron")
		"jacket":     # cropped, square at the shoulder
			_poly(ci, xf, [Vector2(0.0, 0.853 + b), Vector2(0.034, 0.852 + b), Vector2(sw - 0.006, 0.82 + b), Vector2(sw + 0.004, 0.79 + b), Vector2(sw - 0.004, 0.7),
				Vector2(ww + 0.014, 0.612), Vector2(ww + 0.012, 0.598), Vector2(0.0, 0.596)], tone, true, 6, "jacket")

	# --- arms ---
	var arms: Array = ARMS.get(pose, ARMS.hips)
	var thick := 1.08 if wear == "coat" else (1.04 if wear == "jacket" else 1.0)
	var hands: Array = []
	for i in 2:
		var sx := -1.0 if i == 0 else 1.0
		var pair: Array = arms[i] if side > 0.0 else arms[1 - i]
		var e0: Vector2 = pair[0]
		var w0: Vector2 = pair[1]
		var sh: Vector2 = xf * Vector2(sx * (sw - 0.014), 0.792 + b)
		var el: Vector2 = xf * Vector2(sx * absf(e0.x), e0.y + b * 0.5)
		var wr: Vector2 = xf * Vector2(sx * absf(w0.x), w0.y + (b * 0.5 if pose == "cup" else 0.0))
		tube(ci, [sh, sh.lerp(el, 0.5) + Vector2(sx * 0.004 * h, 0), el], [0.058 * thick * h, 0.05 * thick * h, 0.042 * thick * h], tone)
		tube(ci, [el, el.lerp(wr, 0.5), wr], [0.042 * thick * h, 0.038 * thick * h, 0.028 * h], tone)
		var dir := (wr - el).normalized()
		hands.append(wr + dir * 0.016 * h)
		if bool(s.get("wraps", false)):
			tube(ci, [el.lerp(wr, 0.45), wr + dir * 0.012 * h], [0.04 * h, 0.034 * h], Color(accent, accent.a * 0.9))
			ci.draw_circle(wr + dir * 0.018 * h, 0.021 * h, Color(accent, accent.a * 0.9))
		elif pose == "cup":
			ci.draw_circle(wr + dir * 0.012 * h, 0.017 * h, tone)
		else:
			tube(ci, [wr, wr + dir * 0.034 * h], [0.03 * h, 0.02 * h], tone)
	if pose == "cup":     # two hands make one small bowl
		var bowl: Vector2 = xf * Vector2(0.0, 0.7 + b * 0.5)
		fill(ci, smooth([bowl + Vector2(-0.04, -0.012) * h, bowl + Vector2(-0.03, 0.014) * h, bowl + Vector2(0, 0.022) * h,
			bowl + Vector2(0.03, 0.014) * h, bowl + Vector2(0.04, -0.012) * h, bowl + Vector2(0.0, 0.0)], true, 4), tone, "bowl")

	# --- seams, a shade lighter: just enough to say what they wear ---
	match wear:
		"coat":
			ci.draw_polyline(smooth([xf * Vector2(side * 0.012, 0.842 + b), xf * Vector2(side * 0.02, 0.74), xf * Vector2(side * 0.014, 0.64), xf * Vector2(side * 0.022, 0.4), xf * Vector2(side * 0.026, 0.224)], false, 5), soft, 0.004 * h, true)
			ci.draw_line(xf * Vector2(-ww - 0.006, 0.636), xf * Vector2(ww + 0.006, 0.636), soft, 0.008 * h, true)
			ci.draw_line(xf * Vector2(side * 0.02, 0.634), xf * Vector2(side * 0.034, 0.56), soft, 0.008 * h, true)
			if pose != "cup":
				for sx: float in [-1.0, 1.0]:
					ci.draw_line(xf * Vector2(sx * 0.012, 0.842 + b), xf * Vector2(sx * 0.05, 0.76), soft, 0.004 * h, true)
		"bib":
			ci.draw_polyline(PackedVector2Array([xf * Vector2(-0.03, 0.846 + b), xf * Vector2(-0.046, 0.772 + b), xf * Vector2(0.046, 0.772 + b), xf * Vector2(0.03, 0.846 + b)]), soft, 0.005 * h, true)
			ci.draw_line(xf * Vector2(-0.046, 0.772 + b), xf * Vector2(-ww + 0.004, 0.642), soft, 0.004 * h, true)
			ci.draw_line(xf * Vector2(0.046, 0.772 + b), xf * Vector2(ww - 0.004, 0.642), soft, 0.004 * h, true)
			ci.draw_line(xf * Vector2(-ww - 0.004, 0.64), xf * Vector2(ww + 0.004, 0.64), soft, 0.009 * h, true)
		"apron":
			ci.draw_line(xf * Vector2(-ww - 0.004, 0.64), xf * Vector2(ww + 0.004, 0.64), soft, 0.009 * h, true)
			ci.draw_line(xf * Vector2(-side * 0.03, 0.64), xf * Vector2(-side * 0.052, 0.575), soft, 0.006 * h, true)
		"jacket":
			ci.draw_line(xf * Vector2(-ww - 0.01, 0.606), xf * Vector2(ww + 0.01, 0.606), soft, 0.011 * h, true)
			ci.draw_polyline(smooth([xf * Vector2(side * 0.004, 0.846 + b), xf * Vector2(side * 0.01, 0.74), xf * Vector2(side * 0.006, 0.612)], false, 4), soft, 0.004 * h, true)

	# --- neck, head ---
	ci.draw_colored_polygon(PackedVector2Array([hf * Vector2(-0.022, 0.9), hf * Vector2(0.022, 0.9), xf * Vector2(0.028, 0.845 + b), xf * Vector2(-0.028, 0.845 + b)]), tone)
	_poly(ci, hf, [Vector2(0.0, 1.0), Vector2(0.03, 0.993), Vector2(0.0445, 0.966), Vector2(0.046, 0.936), Vector2(0.04, 0.905), Vector2(0.025, 0.884), Vector2(0.0, 0.875)], tone, true, 6, "head")

	# --- hair ---
	match hs:
		"bun":        # tied up tight, a knot on top, two wisps that got away
			_poly(ci, hf, [Vector2(0.0, 1.008), Vector2(0.034, 1.0), Vector2(0.05, 0.97), Vector2(0.05, 0.94), Vector2(0.044, 0.93), Vector2(0.0, 0.95)], tone, true, 6, "hair bun")
			var knot: Vector2 = hf * Vector2(side * 0.004, 1.026)
			fill(ci, smooth([knot + Vector2(-0.03, 0.006) * h, knot + Vector2(-0.02, -0.02) * h, knot + Vector2(0.004, -0.03) * h, knot + Vector2(0.027, -0.018) * h, knot + Vector2(0.03, 0.008) * h, knot + Vector2(0.0, 0.02) * h], true, 5), tone, "knot")
			tube(ci, [knot + Vector2(side * 0.022, -0.004) * h, knot + Vector2(side * 0.04, 0.004) * h, knot + Vector2(side * 0.046, 0.026) * h], [0.012 * h, 0.009 * h, 0.003 * h], tone)
		"beret":      # a bob to the jaw, and the beret pulled to one side
			_poly(ci, hf, [Vector2(0.0, 1.006), Vector2(0.04, 0.996), Vector2(0.058, 0.958), Vector2(0.063, 0.915), Vector2(0.059, 0.878), Vector2(0.044, 0.862), Vector2(0.032, 0.878), Vector2(0.0, 0.9)], tone, true, 6, "hair bob")
			var bc: Vector2 = hf * Vector2(side * 0.014, 0.994)
			var bt := Transform2D(-0.2 * side, bc)
			var cap: Array = []
			for p in [Vector2(-0.07, 0.006), Vector2(-0.058, -0.02), Vector2(-0.02, -0.036), Vector2(0.03, -0.034), Vector2(0.066, -0.014), Vector2(0.074, 0.008), Vector2(0.04, 0.018), Vector2(-0.03, 0.018)]:
				cap.append(bt * ((p as Vector2) * h))
			fill(ci, smooth(cap, true, 5), tone, "beret")
			ci.draw_line(bt * (Vector2(0.004, -0.034) * h), bt * (Vector2(0.01, -0.048) * h), tone, 0.006 * h, true)
			ci.draw_polyline(smooth([bt * (Vector2(-0.062, 0.012) * h), bt * (Vector2(0.0, 0.02) * h), bt * (Vector2(0.066, 0.01) * h)], false, 4), Color(accent, accent.a * 0.75), 0.005 * h, true)
		"pinned":     # pinned up for work, one loose strand, a small brass pin
			_poly(ci, hf, [Vector2(0.0, 1.008), Vector2(0.036, 1.0), Vector2(0.052, 0.968), Vector2(0.052, 0.936), Vector2(0.046, 0.918), Vector2(0.0, 0.95)], tone, true, 6, "hair pinned")
			var bun: Vector2 = hf * Vector2(-side * 0.032, 0.994)
			fill(ci, smooth([bun + Vector2(-0.034, 0.004) * h, bun + Vector2(-0.024, -0.024) * h, bun + Vector2(0.002, -0.034) * h, bun + Vector2(0.03, -0.02) * h, bun + Vector2(0.034, 0.008) * h, bun + Vector2(0.0, 0.024) * h], true, 5), tone, "pinned bun")
			tube(ci, [hf * Vector2(side * 0.044, 0.962), hf * Vector2(side * 0.057, 0.92), hf * Vector2(side * 0.05, 0.878)], [0.012 * h, 0.01 * h, 0.003 * h], tone)
			var p0: Vector2 = bun + Vector2(-0.044, 0.012) * h
			var p1: Vector2 = bun + Vector2(0.05, -0.014) * h
			ci.draw_line(p0, p1, accent, 0.0045 * h, true)
			for k in 3:
				var g: Vector2 = p0.lerp(p1, 0.72 + k * 0.1)
				ci.draw_line(g, g + Vector2(0.004, -0.014) * h, accent, 0.004 * h, true)
				ci.draw_line(g, g + Vector2(0.013, 0.004) * h, accent, 0.004 * h, true)
		_:            # ponytail: a full fringe and a tie in their colour
			_poly(ci, hf, [Vector2(0.0, 1.01), Vector2(0.038, 1.0), Vector2(0.056, 0.966), Vector2(0.056, 0.93), Vector2(0.046, 0.915), Vector2(0.0, 0.955)], tone, true, 6, "hair fringe")
			var tie: Vector2 = hf * Vector2(-side * 0.054, 0.985)
			ci.draw_circle(tie, 0.012 * h, accent)
	if bool(s.get("cloth", false)):   # a bar cloth over one shoulder
		var c0: Vector2 = xf * Vector2(-side * 0.05, 0.846 + b)
		ci.draw_colored_polygon(PackedVector2Array([c0, xf * Vector2(-side * 0.09, 0.82 + b), xf * Vector2(-side * 0.098, 0.7), xf * Vector2(-side * 0.06, 0.708)]), Color(accent.lerp(Color.WHITE, 0.45), accent.a * 0.85))
