extends Control
## A person's room on the evening page ("the character is the interface", WARM-UI.md).
## A room paints itself in two passes (behind and in front of the person), says where the options and
## the need objects sit, and how the person stands when there is no painted figure yet.
## One file per person in scripts/warm/rooms/. Owner: the warm UI thread.
##
## Shared grammar every room follows:
##   Rest      = the room's own light, how steadily it burns        (need_v("rest"))
##   Closeness = a pair of their things, and how near they sit      (need_v("closeness"))
##   Intimacy  = small kept things that add up                      (need_v("intimacy"))
##   own needs = two objects of their trade                         (own_v(0), own_v(1))
##   the night = a second, warmer light somewhere in the room       (glow)

var ctx: Dictionary = {}
var fonts: Dictionary = {}       # title, body, hand
var reduced := false
var contrast := false
var t := 0.0
var glow := 0.0                  # 0..1, the gate light (eased by the hub)
var hot := ""                    # kind of the option under the pointer, "" = none
var hot_key := ""
var calm := 0.0                  # 0..1, how still the pointer has been for a while
var poke := 0.0                  # seconds since the room's toy was last touched (rooms may use it)
var _soft: GradientTexture2D
var _vig: GradientTexture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_soft = _radial(PackedFloat32Array([0.0, 0.55, 1.0]), PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.28), Color(1, 1, 1, 0)]))
	_vig = _radial(PackedFloat32Array([0.0, 0.62, 1.0]), PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.12), Color(0, 0, 0, 0.72)]))


func _radial(stops: PackedFloat32Array, cols: PackedColorArray) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = stops
	g.colors = cols
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	return tex


func _process(delta: float) -> void:
	if not reduced:
		t += delta
	poke += delta
	queue_redraw()


func _draw() -> void:
	paint_back(self)


# --- what a room overrides ----------------------------------------------------

## Colours, the option style, the caption box and the lines only this room says.
func look() -> Dictionary:
	return {}


## Where each option sits: {"go": [Rect2 x places], "help": Rect2, "rest": Rect2, "mini": Rect2, "night": Rect2}.
## A value may also be {"rect": Rect2, "tilt": radians}.
func layout(_place_count: int) -> Dictionary:
	return {}


## Hover areas of the need objects: {"rest": Rect2, "closeness": Rect2, "intimacy": Rect2, "own0": Rect2, "own1": Rect2}.
func need_spots() -> Dictionary:
	return {}


## Where the person stands: {"feet": Vector2, "h": px, "face": Rect2 (for "caught you looking")}.
func person() -> Dictionary:
	return {"feet": Vector2(640, 700), "h": 600.0}


func paint_back(_ci: CanvasItem) -> void:
	pass


func paint_front(_ci: CanvasItem) -> void:
	pass


## The stand-in figure, drawn in code until the art desk paints this person.
func paint_person(_ci: CanvasItem, _feet: Vector2, _h: float, _breath: float, _lean: float) -> void:
	pass


## A small toy in the room. Never changes a number. Return a line to show, or "".
func touch(_at: Vector2) -> String:
	return ""


func toy_rect() -> Rect2:
	return Rect2()


# --- needs ---------------------------------------------------------------------

func need_v(key: String, fallback := 0.55) -> float:
	for n in ctx.get("needs", []):
		if String(n.get("key", "")) == key:
			return clampf(float(n.get("value", 55)) / 100.0, 0.0, 1.0)
	return fallback


## Their two own needs, in the room's order: a key in `prefer[slot]` wins, the rest fill what is left.
func own_need(slot: int) -> Dictionary:
	var own: Array = []
	for n in ctx.get("needs", []):
		if not bool(n.get("shared", false)):
			own.append(n)
	var prefer: Array = look().get("own", [[], []])
	var picked: Array = [null, null]
	var rest: Array = []
	for n in own:
		var placed := false
		for s in 2:
			if picked[s] == null and String(n.get("key", "")) in (prefer[s] as Array):
				picked[s] = n
				placed = true
				break
		if not placed:
			rest.append(n)
	for s in 2:
		if picked[s] == null and not rest.is_empty():
			picked[s] = rest.pop_front()
	return picked[slot] if picked[slot] != null else {}


func own_v(slot: int, fallback := 0.55) -> float:
	var n := own_need(slot)
	return clampf(float(n.get("value", fallback * 100.0)) / 100.0, 0.0, 1.0) if not n.is_empty() else fallback


## 0..count things to draw for a 0..1 need.
func steps(v: float, count: int) -> int:
	return clampi(int(round(v * count)), 0, count)


# --- paint helpers -------------------------------------------------------------

func pal(k: String) -> Color:
	return Color(String(look().get("pal", {}).get(k, "#ff00ff")))


func vgrad(ci: CanvasItem, r: Rect2, a: Color, b: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([a, a, b, b]))


func hgrad(ci: CanvasItem, r: Rect2, a: Color, b: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([a, b, b, a]))


func light(ci: CanvasItem, p: Vector2, radius: float, c: Color, a: float) -> void:
	if a <= 0.003:
		return
	ci.draw_texture_rect(_soft, Rect2(p - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, Color(c, a))


func pool(ci: CanvasItem, p: Vector2, rx: float, ry: float, c: Color, a: float) -> void:
	if a <= 0.003:
		return
	ci.draw_texture_rect(_soft, Rect2(p - Vector2(rx, ry), Vector2(rx, ry) * 2.0), false, Color(c, a))


func vignette(ci: CanvasItem, a := 1.0) -> void:
	ci.draw_texture_rect(_vig, Rect2(Vector2(-160, -120), Vector2(1600, 960)), false, Color(1, 1, 1, a))


func ell(ci: CanvasItem, c: Vector2, rx: float, ry: float, colr: Color, n := 28) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, colr)


func arc_pts(c: Vector2, rx: float, ry: float, a0: float, a1: float, n := 20) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / float(n))
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func quad(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, colr: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([a, b, c, d]), colr)


func rrect(ci: CanvasItem, r: Rect2, radius: float, colr: Color, border := Color(0, 0, 0, 0), bw := 0.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = colr
	sb.set_corner_radius_all(int(radius))
	sb.anti_aliasing = true
	if bw > 0.0:
		sb.border_color = border
		sb.set_border_width_all(int(bw))
	ci.draw_style_box(sb, r)


## A tapered limb from a to b with round ends.
func limb(ci: CanvasItem, a: Vector2, b: Vector2, wa: float, wb: float, colr: Color) -> void:
	var d := b - a
	if d.length() < 0.01:
		return
	var n := d.normalized().orthogonal()
	ci.draw_colored_polygon(PackedVector2Array([a + n * wa * 0.5, b + n * wb * 0.5, b - n * wb * 0.5, a - n * wa * 0.5]), colr)
	ci.draw_circle(a, wa * 0.5, colr)
	ci.draw_circle(b, wb * 0.5, colr)


func line(ci: CanvasItem, a: Vector2, b: Vector2, colr: Color, w := 1.5) -> void:
	ci.draw_line(a, b, colr, w, true)


func text(ci: CanvasItem, f: Font, at: Vector2, s: String, size: int, colr: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	ci.draw_string(f, at, s, align, width, size, colr)


func flicker(seed_f: float, speed := 7.0, depth := 0.12) -> float:
	if reduced:
		return 1.0
	return 1.0 - depth * (0.5 + 0.5 * sin(t * speed + seed_f) * sin(t * speed * 0.37 + seed_f * 2.1))


func flame(ci: CanvasItem, base: Vector2, h: float, colr: Color, a := 1.0, seed_f := 0.0) -> void:
	var sway := 0.0 if reduced else sin(t * 5.0 + seed_f) * h * 0.08
	var w := h * 0.34
	var tip := base + Vector2(sway, -h)
	var pts := PackedVector2Array([base + Vector2(-w, -h * 0.28), base + Vector2(-w * 0.55, -h * 0.02), base + Vector2(w * 0.55, -h * 0.02), base + Vector2(w, -h * 0.28), tip + Vector2(w * 0.25, h * 0.35), tip, tip + Vector2(-w * 0.3, h * 0.38)])
	ci.draw_colored_polygon(pts, Color(colr, a))
	ci.draw_circle(base + Vector2(0, -h * 0.26), w * 0.5, Color(colr.lightened(0.45), a))


func steam(ci: CanvasItem, base: Vector2, h: float, colr: Color, a: float, seed_f := 0.0) -> void:
	if a <= 0.01:
		return
	for k in 3:
		var pts := PackedVector2Array()
		for i in 9:
			var f := float(i) / 8.0
			var ph := (0.0 if reduced else t * 0.9) + seed_f + k * 1.7
			pts.append(base + Vector2((k - 1) * 7.0 + sin(f * 5.0 + ph) * 5.0 * f, -h * f))
		for i in 8:
			var f2 := float(i) / 8.0
			ci.draw_line(pts[i], pts[i + 1], Color(colr, a * (1.0 - f2) * 0.6), 2.0, true)


# --- the stand-in figure ---------------------------------------------------------

const Standin := preload("res://scripts/warm/hub_standin.gd")


## A flat adult shadow (eight heads tall, no face) that stands in until the art desk paints this person.
## See hub_standin.gd for what `s` takes. The hub lights it with person_lights().
func silhouette(ci: CanvasItem, feet: Vector2, h: float, s: Dictionary, breath := 0.0, lean := 0.0) -> void:
	Standin.draw(ci, feet, h, s, breath, lean)


## The lamps that fall on the person: [{"at": Vector2, "r": px, "c": Color, "a": 0..1}]. The hub clips
## them to the figure, so a stand-in gets its form from the room's own light and a painted figure gets a
## faint warm cast when the night light is on.
func person_lights(_is_painted: bool) -> Array:
	return []
