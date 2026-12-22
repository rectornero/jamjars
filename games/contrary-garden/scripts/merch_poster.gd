extends Control
## The Merch Stand as a GIG POSTER (Nero 9 Dec 10:15 "evolve this interface", 10:34 "a concert poster
## can be tried"). Each banner is one poster: the 5★ is the HEADLINER, the next two are SUPPORT,
## the rest are the openers in small print. Swipe (or the arrows) between posters. Pulls are big
## ticket stubs; the Merch Table lists every item to take directly, no chance (Pick a Plant).
## Plugged into the kit as look.screen: the kit keeps the rules, the ceremony, results and odds.

const STARS := {"common": 3, "rare": 4, "epic": 5, "legend": 5}
const ORDER := {"common": 0, "rare": 1, "epic": 2, "legend": 3}
const PAPER := Color("#f3e6d3")
const PEACH := Color("#f4c7a1")
const LAV := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const INK := Color("#1a1320")
const BONE := Color("#efe3d3")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const VELVET := Color("#1c0d24")
const GOLD_C := Color("#f1cd72")

var panel
var hits: Array = []        # [Rect2, Callable]
var _press = null
var _press_at := Vector2.ZERO
var _drag := 0.0
var slide := 0.0            # poster slide offset while swiping / after a swap
var table_open := false
var table_scroll := 0.0
var toast := ""
var toast_t := 0.0
var age := 0.0
var _ft: Font
var _fa: Font
var _fb: Font
## 15 Dec (Nero 00:43-00:55): "the metal plaques feel outdated", "banner looks plain", "make the gacha place
## look all-too-amazing" in the new style. "forge" = sockets, pewter rails, gilded channels, iron tags, the
## headliner's full art on a stage with turning rays and a shine; "poster" = the 9 Dec gig poster (kept).
static var LOOK := "forge"
var _k := 1.0              # poster scale (landscape squeezes the 790 px tall layout)
var _o := Vector2.ZERO


func setup(p) -> void:
	panel = p
	_ft = panel.style.get("title_font") if panel.style.get("title_font") != null else ThemeDB.fallback_font
	_fa = panel.style.get("accent_font") if panel.style.get("accent_font") != null else _ft
	_fb = panel.style.get("font") if panel.style.get("font") != null else ThemeDB.fallback_font
	mouse_filter = Control.MOUSE_FILTER_STOP


var _tex_cache := {}
func _tex(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]


func refresh() -> void:
	queue_redraw()


func _process(dt: float) -> void:
	age += dt
	toast_t = maxf(0.0, toast_t - dt)
	if _press == null and absf(slide) > 0.5:
		slide = lerpf(slide, 0.0, minf(1.0, dt * 12.0))
	queue_redraw()


# --- data -------------------------------------------------------------------

func _pt() -> bool:
	return size.y > size.x


func _b() -> Dictionary:
	return panel.gacha.banners[panel.current]


func _lineup() -> Dictionary:
	var pool: Array = _b().pool.duplicate()
	# Nero 23:57: the table sells cards and skins for Merch coins (coins themselves are not on it)
	var coin_table: bool = panel.gacha.take_table.has("coins")
	if coin_table:
		pool = pool.filter(func(x): return not x.has("coins"))
	pool.sort_custom(func(a, b): return ORDER[a.rarity] > ORDER[b.rarity])
	var head: Dictionary = pool[0]
	var support: Array = []
	var rest: Array = []
	for i in range(1, pool.size()):
		if support.size() < 2 and ORDER[pool[i].rarity] >= 1:
			support.append(pool[i])
		else:
			rest.append(pool[i])
	return {"head": head, "support": support, "rest": rest}


func _cname(c: String) -> String:
	return panel._cname(c)


func _flip(d: int) -> void:
	var order: Array = panel.gacha.banner_order
	var i: int = order.find(panel.current)
	var j := (i + d + order.size()) % order.size()
	if j == i:
		return
	slide = -d * size.x * 0.6
	panel._select(order[j])


func _say(t: String) -> void:
	toast = t
	toast_t = 2.6


func _pull(c: String, n: int) -> void:
	var price: int = panel.gacha.pull_price(panel.current, c, n)
	if not panel.gacha.can_afford(c, price):
		_say("Not enough %s for that. Mulch comes from time passing, tending the plot and Card Run nights." % _cname(c) if c != "lumens" else "Not enough Lumens. They come only from your Artache wallet.")
		return
	panel._do_pull(c, n)


func _take(id: String, c: String) -> void:
	var price: int = panel.gacha.take_price(id, c)
	if not panel.gacha.can_afford(c, price):
		_say("Not enough %s yet (%d needed)." % [_cname(c), price])
		return
	table_open = false
	panel._do_take(id, c)


# --- input ------------------------------------------------------------------

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = e.position
			_press_at = e.position
			_drag = 0.0
		elif _press != null:
			var moved: float = (e.position - _press_at).length()
			var dx: float = e.position.x - _press_at.x
			_press = null
			if not table_open and absf(dx) > 70.0 and absf(dx) > absf(e.position.y - _press_at.y):
				_flip(-1 if dx > 0 else 1)
			elif moved < 14.0:
				# the button drawn last sits on top, so it wins the tap
				for hi in range(hits.size() - 1, -1, -1):
					var h: Array = hits[hi]
					if h[0].has_point(e.position):
						h[1].call()
						break
		accept_event()
	elif e is InputEventMouseButton and e.pressed and table_open:
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			table_scroll += 60.0
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			table_scroll = maxf(0.0, table_scroll - 60.0)
	elif e is InputEventMouseMotion and _press != null:
		var d: Vector2 = e.position - _press
		_press = e.position
		if table_open:
			table_scroll = maxf(0.0, table_scroll - d.y)
		elif absf(e.position.x - _press_at.x) > 14.0:
			slide = (e.position.x - _press_at.x) * 0.5
		accept_event()


# --- drawing helpers ----------------------------------------------------------

func _t(p: Vector2, s: String, f: Font, fs: int, col: Color, w := -1.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(f, p, s, align, w, fs, col)


func _fit(s: String, f: Font, fs: int, w: float) -> int:
	while fs > 10 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	return fs


func _stars(c: Vector2, n: int, r: float, col: Color) -> void:
	var gap := r * 2.4
	var x0 := c.x - (n - 1) * gap * 0.5
	for i in n:
		var p := Vector2(x0 + i * gap, c.y)
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI * 0.5 + k * PI / 5.0
			pts.append(p + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
		draw_colored_polygon(pts, col)
		pts.append(pts[0])
		draw_polyline(pts, INK, 1.5)


func _thorns(r: Rect2, col: Color) -> void:
	draw_rect(r, col, false, 4.0)
	var step := 26.0
	var x := r.position.x + 10.0
	while x < r.end.x - 8.0:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 5, r.position.y), Vector2(x + 5, r.position.y), Vector2(x, r.position.y + 9)]), col)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 5, r.end.y), Vector2(x + 5, r.end.y), Vector2(x, r.end.y - 9)]), col)
		x += step
	var y := r.position.y + 10.0
	while y < r.end.y - 8.0:
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x, y - 5), Vector2(r.position.x, y + 5), Vector2(r.position.x + 9, y)]), col)
		draw_colored_polygon(PackedVector2Array([Vector2(r.end.x, y - 5), Vector2(r.end.x, y + 5), Vector2(r.end.x - 9, y)]), col)
		y += step


func _art(id: String, r: Rect2, glow: Color) -> void:
	# 15 Dec (Nero 00:42): the finished mini card when there is one, fitted whole
	var th: Texture2D = panel._item_thumb(id) if panel.has_method("_item_thumb") else null
	if th != null:
		var tsz := th.get_size()
		var kk := minf(r.size.x / tsz.x, r.size.y / tsz.y)
		var ww := tsz * kk
		draw_texture_rect(th, Rect2(r.get_center() - ww * 0.5, ww), false)
		return
	var tex: Texture2D = panel._item_art(id)
	for i in 3:
		draw_circle(r.get_center() + Vector2(0, r.size.y * 0.12), r.size.x * (0.46 - i * 0.1), Color(glow, 0.16 + i * 0.1))
	if tex != null:
		var ts := tex.get_size()
		var k := minf(r.size.x / ts.x, r.size.y / ts.y)
		var w := ts * k
		draw_texture_rect(tex, Rect2(r.get_center() - w * 0.5, w), false)
	else:
		# a pennant, drawn: the item has no picture of its own
		var c := r.get_center()
		var pw := r.size.x * 0.46
		draw_line(c + Vector2(-pw * 0.6, -r.size.y * 0.34), c + Vector2(pw * 0.6, -r.size.y * 0.34), INK, 4.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-pw * 0.5, -r.size.y * 0.32), c + Vector2(pw * 0.5, -r.size.y * 0.32), c + Vector2(0, r.size.y * 0.36)]), glow)
		draw_polyline(PackedVector2Array([c + Vector2(-pw * 0.5, -r.size.y * 0.32), c + Vector2(pw * 0.5, -r.size.y * 0.32), c + Vector2(0, r.size.y * 0.36), c + Vector2(-pw * 0.5, -r.size.y * 0.32)]), INK, 3.0)


func _owned_stamp(p: Vector2, id: String) -> void:
	if not panel.gacha.owns(id):
		return
	var o: Dictionary = panel.gacha.owned.get(id, {})
	var txt := "YOURS" + ((" ×%d" % int(o.count)) if int(o.get("count", 1)) > 1 else "")
	var w: float = _fa.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 18.0
	draw_set_transform(_o + p * _k, -0.18, Vector2(_k, _k))
	draw_rect(Rect2(-w * 0.5, -14, w, 26), Color(BLOOD, 0.9), false, 3.0)
	draw_string(_fa, Vector2(-w * 0.5, 5), txt, HORIZONTAL_ALIGNMENT_CENTER, w, 16, BLOOD)
	draw_set_transform(_o, 0.0, Vector2(_k, _k))


func _button(r: Rect2, label: String, cb: Callable, primary := false, enabled := true, fs := 20) -> void:
	draw_rect(r, (EMBER if primary else Color(VELVET.lightened(0.12))) if enabled else Color(VELVET, 0.7))
	draw_rect(r, INK if primary else Color(LAV, 0.8 if enabled else 0.3), false, 3.0)
	var f := _fit(label, _fa, fs, r.size.x - 16.0)
	draw_string(_fa, Vector2(r.position.x, r.get_center().y + f * 0.36), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, f, (INK if primary else BONE) if enabled else Color(BONE, 0.45))
	hits.append([r, cb])


## A ticket stub: perforated left edge, price in big letters.
func _ticket(r: Rect2, top: String, big: String, cb: Callable, enabled: bool, col: Color) -> void:
	var body := col if enabled else Color(col, 0.35)
	draw_rect(Rect2(r.position + Vector2(6, 8), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, body)
	var stub := r.size.x * 0.24
	var x := r.position.x + stub
	var y := r.position.y + 6.0
	while y < r.end.y - 4.0:
		draw_circle(Vector2(x, y), 3.0, VELVET)
		y += 12.0
	for s in [-1.0, 1.0]:
		draw_circle(Vector2(x, r.position.y if s < 0 else r.end.y), 10.0, VELVET)
	draw_rect(r, INK, false, 3.0)
	var sf := _fit("ADMIT", _fa, 16, stub - 10)
	draw_set_transform(Vector2(r.position.x + stub * 0.5, r.get_center().y), -PI / 2.0, Vector2.ONE)
	draw_string(_fa, Vector2(-r.size.y * 0.5, sf * 0.35), "ADMIT ONE" if "×1" in top else "ADMIT TEN", HORIZONTAL_ALIGNMENT_CENTER, r.size.y, sf, INK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var mw := r.size.x - stub - 16.0
	_t(Vector2(x + 8, r.position.y + r.size.y * 0.36), top, _fa, _fit(top, _fa, 18, mw), INK, mw)
	_t(Vector2(x + 8, r.position.y + r.size.y * 0.8), big, _ft, _fit(big, _ft, 34, mw), INK, mw)
	hits.append([r, cb])


# --- the screen ---------------------------------------------------------------

func _draw() -> void:
	hits.clear()
	if LOOK == "forge":
		_draw_forge()
		return
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), VELVET)
	# v0.15.0: the art desk's realistic night stall behind every banner (falls back on the hero)
	var bt: Texture2D = _tex(preload("res://scripts/featured.gd").styled("res://assets/merch/stall_backdrop.jpg"))
	var ba := 0.55
	if bt == null:
		bt = _tex(str(_b().get("hero", "")))
		ba = 0.22
	if bt != null:
		var bs := bt.get_size()
		var kk := maxf(W / bs.x, H / bs.y)
		draw_texture_rect(bt, Rect2((Vector2(W, H) - bs * kk) * 0.5, bs * kk), false, Color(1, 1, 1, ba))
	# spotlights
	for i in 2:
		var cx := W * (0.2 + 0.6 * i) + sin(age * 0.4 + i * 2.0) * W * 0.06
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 30, 0), Vector2(cx + 30, 0), Vector2(cx + W * 0.3, H), Vector2(cx - W * 0.3, H)]), Color(LAV, 0.05))
	var pt := _pt()
	# top bar: back, banner name count, wallet
	_button(Rect2(14, 14, 110, 56), "Back", func(): panel.closed.emit(), false, true, 20)
	var wx := W - 14.0
	for c in ["lumens", "coins", "mulch"]:
		if c == "lumens" and panel.gacha.banners.has(panel.current) and not c in panel.gacha.currencies(panel.current):
			continue   # QA 1.0: Lumens hidden while the wallet is a stub
		var txt := "%s  %d" % [_cname(c), panel.gacha.balance(c)]
		var w: float = _fa.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 30.0
		var r := Rect2(wx - w, 14, w, 56)
		draw_rect(r, Color(INK, 0.9))
		draw_rect(r, Color(MINT if c == "mulch" else (GOLD_C if c == "coins" else EMBER), 0.8), false, 2.0)
		_t(Vector2(r.position.x, r.get_center().y + 8), txt, _fa, 22, BONE, r.size.x)
		wx -= w + 10.0
	var order: Array = panel.gacha.banner_order
	var idx: int = order.find(panel.current)
	# the poster
	var pr: Rect2
	if pt:
		pr = Rect2(28, 92, W - 56, H * 0.62)
	else:
		pr = Rect2(130, 84, (H - 108) * 0.84, H - 108)
	pr.position.x += slide
	_poster(pr)
	# arrows and dots
	if order.size() > 1:
		var ay := pr.get_center().y
		_button(Rect2(maxf(4.0, pr.position.x - slide - (24 if pt else 120)), ay - 40, 48 if pt else 100, 80), "‹", func(): _flip(-1), false, true, 40)
		_button(Rect2(minf(W - (52 if pt else 104), pr.end.x - slide + (-24 if pt else 20)), ay - 40, 48 if pt else 100, 80), "›", func(): _flip(1), false, true, 40)
		var dy := pr.end.y + 22.0
		var dx0 := (pr.position.x - slide) + pr.size.x * 0.5 - (order.size() - 1) * 11.0
		for i in order.size():
			draw_circle(Vector2(dx0 + i * 22.0, dy), 6.0 if i == idx else 4.0, BONE if i == idx else Color(BONE, 0.35))
	# tickets
	var col: Rect2
	if pt:
		col = Rect2(28, pr.end.y + 44, W - 56, H - pr.end.y - 60)
	else:
		col = Rect2(pr.end.x - slide + 130, 96, W - (pr.end.x - slide) - 150, H - 120)
	_tickets(col)
	if table_open:
		_table()
	if toast_t > 0.0:
		var a := minf(1.0, toast_t * 2.0)
		var tw := minf(W - 40.0, _fb.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 40.0)
		var tr := Rect2(W * 0.5 - tw * 0.5, H - 110, tw, 52)
		draw_rect(tr, Color(INK, 0.95 * a))
		draw_rect(tr, Color(EMBER, a), false, 2.0)
		_t(Vector2(tr.position.x, tr.position.y + 33), toast, _fb, _fit(toast, _fb, 18, tw - 20), Color(BONE, a), tw)


func _poster(r0: Rect2) -> void:
	_k = minf(1.0, r0.size.y / 790.0)
	_o = r0.position
	var r := Rect2(Vector2.ZERO, r0.size / _k)
	draw_set_transform(_o, 0.0, Vector2(_k, _k))
	_poster_body(r)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _poster_body(r: Rect2) -> void:
	var b := _b()
	var lu := _lineup()
	draw_rect(Rect2(r.position + Vector2(10, 12), r.size), Color(0, 0, 0, 0.45))
	draw_rect(r, PAPER)
	# a faint rarity wash from the headliner
	var hc: Color = panel._rcol(lu.head.rarity)
	for i in 6:
		draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.16 + i * 8, r.size.x, r.size.y * 0.4 - i * 16), Color(hc, 0.05))
	_thorns(r.grow(-10), INK)
	var x := r.position.x
	var w := r.size.x
	var y := r.position.y + 50.0
	_t(Vector2(x, y), "GRIMGOR'S MERCH STAND PRESENTS", _fa, _fit("GRIMGOR'S MERCH STAND PRESENTS", _fa, 18, w - 60), Color(INK, 0.75), w)
	var title := str(b.title).to_upper()
	var tf := _fit(title, _ft, 56, w - 60)
	_t(Vector2(x + 3, y + 14 + tf + 3), title, _ft, tf, BLOOD, w)
	_t(Vector2(x, y + 14 + tf), title, _ft, tf, INK, w)
	y += 30 + tf
	# Nero 12:17: the 5★'s FULL ART is the banner, and the 4★ guests are framed windows laid over it.
	var head_art: Texture2D = panel._item_art(lu.head.id)
	var full: bool = head_art != null and head_art.get_size().x >= 300.0
	if full:
		var hw := w - 52.0
		var ar := Rect2(x + 26, y, hw, r.size.y * 0.55)
		_cover(head_art, ar, 0.18)
		draw_rect(ar, INK, false, 4.0)
		# HEADLINER ribbon across the top of the art
		var rb := Rect2(ar.position.x, ar.position.y + 10, 190, 34)
		draw_rect(rb, BLOOD)
		_t(Vector2(rb.position.x, rb.position.y + 25), "HEADLINER", _fa, 20, PAPER, rb.size.x)
		_owned_stamp(Vector2(ar.end.x - 70, ar.position.y + 40), lu.head.id)
		# guest windows over the lower corners
		var ws: float = hw * 0.34
		for i in lu.support.size():
			var it: Dictionary = lu.support[i]
			var sc: Color = panel._rcol(it.rarity)
			var wr := Rect2(ar.position.x + 14 if i == 0 else ar.end.x - 14 - ws, ar.end.y - ws * 1.08, ws, ws)
			draw_rect(Rect2(wr.position + Vector2(6, 8), wr.size), Color(0, 0, 0, 0.5))
			draw_rect(wr.grow(6), PAPER)
			draw_rect(wr, VELVET)
			var t: Texture2D = panel._item_art(it.id)
			if t != null and t.get_size().x >= 300.0:
				_cover(t, wr, 0.15)
			elif t != null:
				for k in 3:
					draw_circle(wr.get_center() + Vector2(0, ws * 0.08), ws * (0.42 - k * 0.1), Color(sc, 0.15 + k * 0.1))
				var ts := t.get_size()
				var kk := minf(wr.size.x / ts.x, wr.size.y / ts.y) * 1.15
				draw_texture_rect(t, Rect2(wr.get_center() - ts * kk * 0.5 + Vector2(0, ws * 0.06), ts * kk), false)
			else:
				_art(it.id, wr, sc)
			draw_rect(wr.grow(6), INK, false, 3.0)
			var tag := Rect2(wr.position.x - 6, wr.end.y - 4, wr.size.x + 12, 40)
			draw_rect(tag, INK)
			var nm := str(it.name).replace(" (new species)", "").replace(": 6 seeds", "").to_upper()
			_t(Vector2(tag.position.x, tag.position.y + 18), nm, _fa, _fit(nm, _fa, 15, tag.size.x - 8), PAPER, tag.size.x)
			_stars(Vector2(tag.get_center().x, tag.position.y + 30), STARS[it.rarity], 6.0, sc)
			var badge := "NEW SPECIES" if it.has("unlock") else ("SPECIAL GUEST" if i == 0 else "SPECIAL GUEST")
			var bw: float = _fa.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 14.0
			var br := Rect2(wr.get_center().x - bw * 0.5, wr.position.y - 18, bw, 22)
			draw_rect(br, BLOOD if it.has("unlock") else INK)
			_t(Vector2(br.position.x, br.position.y + 16), badge, _fa, 13, PAPER, bw)
			_owned_stamp(Vector2(wr.end.x - 30, wr.position.y + 26), it.id)
		y = ar.end.y + 52
		var hn := str(lu.head.name).to_upper()
		_t(Vector2(x, y), hn, _ft, _fit(hn, _ft, 32, w - 60), INK, w)
		_stars(Vector2(x + w * 0.5, y + 24), STARS[lu.head.rarity], 13.0, Color.WHITE if lu.head.rarity == "legend" else hc)
		y += 46
	else:
		y = _poster_classic(r, lu, x, w, y, hc)
	# openers, small print
	var rest: Array = lu.rest
	if not rest.is_empty():
		var names: Array = []
		for it in rest:
			var nm := str(it.name).replace("Pennant: ", "")
			var pk := nm.find("packet: ")
			names.append(nm.substr(pk + 8) if pk >= 0 else nm)
		var line := "ALSO ON THE BILL: " + ", ".join(names.slice(0, 6)) + ("  + %d more" % (names.size() - 6) if names.size() > 6 else "")
		_t(Vector2(x + 24, y + 14), line, _fb, _fit(line, _fb, 15, w - 48), Color(INK, 0.8), w - 48)
		y += 26
	# footer: odds + spotlight words
	var fy := r.end.y - 22.0
	var foot := "NO PITY · NO EXPIRY · ODDS: "
	for row in panel.gacha.odds_table(panel.current):
		foot += "%s %.0f%%  " % [row.shape, row.percent]
	_t(Vector2(x + 20, fy), foot, _fb, _fit(foot, _fb, 15, w - 140), Color(INK, 0.85), w - 120, HORIZONTAL_ALIGNMENT_LEFT)
	var orr := Rect2(r.end.x - 104, fy - 26, 84, 36)
	draw_rect(orr, INK)
	_t(Vector2(orr.position.x, orr.position.y + 25), "ODDS", _fa, 16, PAPER, orr.size.x)
	hits.append([Rect2(_o + orr.position * _k, orr.size * _k), func(): panel._show_odds()])
	var spot := ""
	if panel.gacha.highlight_state(panel.current) == "highlighted":
		spot = "ON NOW · %s · a shared spotlight, never a deadline" % str(b.highlight.get("label", ""))
	elif b.has("highlight"):
		spot = "STILL OPEN · banners never close"
	else:
		spot = "THE HOUSE STAND · always open"
	_t(Vector2(x, fy - 26), spot, _fa, _fit(spot, _fa, 15, w - 60), Color(BLOOD, 0.9), w)


func _tickets(col: Rect2) -> void:
	var g = panel.gacha
	var cur: Array = g.currencies(panel.current)
	var main_c: String = cur[0]
	var pt := _pt()
	if not g.pulls_enabled:
		_t(Vector2(col.position.x, col.position.y + 40), "Pulling is switched off here. Everything can be taken at the Merch Table.", _fb, 16, BONE, col.size.x)
	else:
		var th := 96.0 if pt else 110.0
		var gap := 14.0
		var tw := (col.size.x - gap) * 0.5 if pt else col.size.x
		for i in 2:
			var n: int = [1, 10][i]
			var price: int = g.pull_price(panel.current, main_c, n)
			var r := Rect2(col.position.x + (i * (tw + gap) if pt else 0.0), col.position.y + (0.0 if pt else i * (th + gap)), tw, th)
			_ticket(r, "PULL ×%d" % n, "%d %s" % [price, _cname(main_c).to_upper()], _pull.bind(main_c, n), g.can_afford(main_c, price), PEACH if i == 0 else LAV)
		var ly := col.position.y + (th + 14.0 if pt else 2 * (th + gap) + 4.0)
		if cur.size() > 1:
			var c2: String = cur[1]
			var bw := (col.size.x - gap) * 0.5
			for i in 2:
				var n: int = [1, 10][i]
				var price: int = g.pull_price(panel.current, c2, n)
				_button(Rect2(col.position.x + i * (bw + gap), ly, bw, 50), "×%d for %d %s" % [n, price, _cname(c2)], _pull.bind(c2, n), false, g.can_afford(c2, price), 18)
			ly += 64.0
		_button(Rect2(col.position.x, ly, col.size.x, 64), "THE MERCH TABLE: take anything directly", func(): table_open = true; table_scroll = 0.0, true, true, 20)
		ly += 76.0
		if ly + 40.0 < col.end.y:
			var note := "Taking is always cheaper than pulling. Pulling is for the show."
			_t(Vector2(col.position.x, ly + 20), note, _fb, _fit(note, _fb, 15, col.size.x), Color(LAV, 0.85), col.size.x)


## The Merch Table: every item on this poster, take it directly (the Pick a Plant shelf).
func _table() -> void:
	if LOOK == "forge":
		_table_forge()
		return
	# Nero 15:33 ("when I buy Gala Diva, a random card comes off the pack"): the table covers the
	# poster, so the poster's PULL tickets underneath must not take the tap
	hits.clear()
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(VELVET, 0.94))
	var r := Rect2(20, 84, W - 40, H - 104) if _pt() else Rect2(W * 0.18, 40, W * 0.64, H - 60)
	draw_rect(r, PAPER)
	_thorns(r.grow(-8), INK)
	_t(Vector2(r.position.x, r.position.y + 54), "THE MERCH TABLE", _ft, 40, INK, r.size.x)
	var sub := "%s · no chance, fixed prices%s" % [str(_b().title), "  ·  you have %d coins" % panel.gacha.balance("coins") if panel.gacha.take_table.has("coins") else ""]
	_t(Vector2(r.position.x, r.position.y + 84), sub, _fa, _fit(sub, _fa, 18, r.size.x - 40), BLOOD, r.size.x)
	_button(Rect2(r.end.x - 120, r.position.y + 14, 100, 50), "Close", func(): table_open = false, false, true, 18)
	var coin_table: bool = panel.gacha.take_table.has("coins")
	var pool: Array = _b().pool.duplicate()
	if coin_table:
		pool = pool.filter(func(x): return not x.has("coins"))
	pool.sort_custom(func(a, b): return ORDER[a.rarity] > ORDER[b.rarity])
	var row_h := 104.0
	var top := r.position.y + 104.0
	var bottom := r.end.y - 20.0
	table_scroll = clampf(table_scroll, 0.0, maxf(0.0, pool.size() * row_h - (bottom - top)))
	var g = panel.gacha
	for i in pool.size():
		var it: Dictionary = pool[i]
		var y := top + i * row_h - table_scroll
		if y + row_h < top or y > bottom:
			continue
		var rr := Rect2(r.position.x + 24, y, r.size.x - 48, row_h - 10)
		if y < top or rr.end.y > bottom:
			continue
		var c: Color = panel._rcol(it.rarity)
		draw_rect(rr, Color(c, 0.22))
		draw_rect(rr, Color(INK, 0.6), false, 2.0)
		_art(it.id, Rect2(rr.position + Vector2(6, 4), Vector2(rr.size.y - 8, rr.size.y - 8)), c)
		var tx := rr.position.x + rr.size.y + 8
		var nw := rr.size.x * 0.5 - rr.size.y
		_t(Vector2(tx, rr.position.y + 36), str(it.name), _fa, _fit(str(it.name), _fa, 20, nw), INK, nw, HORIZONTAL_ALIGNMENT_LEFT)
		_stars(Vector2(tx + 8 + (STARS[it.rarity] - 1) * 7.2, rr.position.y + 62), STARS[it.rarity], 7.0, Color.WHITE if it.rarity == "legend" else c)
		var bx := rr.position.x + rr.size.x * 0.5
		var bw := (rr.size.x * 0.5 - 18.0) * 0.5
		if g.owns(it.id) and g.owned.has(it.id):
			_t(Vector2(bx, rr.position.y + 40), g.seal(it.id) + ("  ×%d" % int(g.owned[it.id].count) if int(g.owned[it.id].count) > 1 else ""), _fa, 18, BLOOD, rr.size.x * 0.5 - 10)
			var cur0: String = "coins" if coin_table else g.currencies(panel.current)[0]
			var p0: int = g.take_price(it.id, cur0)
			_button(Rect2(bx + 6, rr.position.y + 50, rr.size.x * 0.5 - 18, 36), "Another for %d %s" % [p0, _cname(cur0)], _take.bind(it.id, cur0), false, g.can_afford(cur0, p0), 15)
		else:
			var j := 0
			for cc in (["coins"] if coin_table else g.currencies(panel.current)):
				var price: int = g.take_price(it.id, cc)
				_button(Rect2(bx + j * (bw + 6), rr.position.y + 16, bw, rr.size.y - 32), "%d %s" % [price, _cname(cc)], _take.bind(it.id, cc), j == 0, g.can_afford(cc, price), 18)
				j += 1


## A texture filling a rect (cropped, not squashed); bias picks how high the crop sits (0 = top).
func _cover(t: Texture2D, r: Rect2, bias := 0.5) -> void:
	var ts := t.get_size()
	var k := maxf(r.size.x / ts.x, r.size.y / ts.y)
	var src := r.size / k
	var off := Vector2((ts.x - src.x) * 0.5, (ts.y - src.y) * bias)
	draw_texture_rect_region(t, r, Rect2(off, src))


## Posters whose headliner has no full painting (the house stand, the Wardrobe): art, then the guests.
func _poster_classic(r: Rect2, lu: Dictionary, x: float, w: float, y: float, hc: Color) -> float:
	_t(Vector2(x, y + 22), "HEADLINER", _fa, 20, BLOOD, w)
	var hh := r.size.y * 0.32
	var ar := Rect2(x + w * 0.2, y + 26, w * 0.6, hh)
	_art(lu.head.id, ar, hc)
	_owned_stamp(Vector2(ar.end.x - 10, ar.position.y + 30), lu.head.id)
	y = ar.end.y + 6
	var hn := str(lu.head.name).to_upper()
	_t(Vector2(x, y + 28), hn, _ft, _fit(hn, _ft, 32, w - 60), INK, w)
	_stars(Vector2(x + w * 0.5, y + 50), STARS[lu.head.rarity], 13.0, Color.WHITE if lu.head.rarity == "legend" else hc)
	y += 74
	if not lu.support.is_empty():
		_t(Vector2(x, y + 16), "WITH SPECIAL GUESTS", _fa, 16, BLOOD, w)
		y += 22
		var sw: float = (w - 60.0) / lu.support.size()
		var sh := r.size.y * 0.15
		for i in lu.support.size():
			var it: Dictionary = lu.support[i]
			var sx: float = x + 30 + i * sw
			var sc: Color = panel._rcol(it.rarity)
			var sr := Rect2(sx + sw * 0.2, y, sw * 0.6, sh)
			_art(it.id, sr, sc)
			_owned_stamp(Vector2(sr.end.x, sr.position.y + 20), it.id)
			var nm := str(it.name).to_upper()
			_t(Vector2(sx, sr.end.y + 20), nm, _fa, _fit(nm, _fa, 18, sw - 10), INK, sw)
			_stars(Vector2(sx + sw * 0.5, sr.end.y + 38), STARS[it.rarity], 8.0, sc)
		y += sh + 50
	return y


# --- 15 Dec: the forge look ----------------------------------------------------------------
# One UI language with the battle (card frame v2 + iron tags): round pewter sockets, pewter rails,
# gilded titles in dark punched channels, iron tags with black metal text, symbols before words.

const GOLD_FACE := Color("#f1cd72")
const PEW_HI := Color("#d2c3cb")
const PEW_MID := Color("#9c8a96")
const PEW_LO := Color("#5d5459")
const PEW_EDGE := Color("#22161d")
const NIGHT := Color("#140c18")


func _f_gold(c: Vector2, s: String, f: Font, fs: int, w := -1.0) -> void:
	# gilded letters centred on c.x, baseline c.y
	if w > 0.0:
		fs = _fit(s, f, fs, w)
	var o := c - Vector2(4000, 0)
	draw_string_outline(f, o + Vector2(1, 2.4), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(3, fs / 6), Color(0.05, 0.02, 0.02, 0.85))
	draw_string_outline(f, o, s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(2, fs / 9), Color("#2a1608"))
	draw_string(f, o + Vector2(0, 1.3), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#7a4f1a"))
	draw_string(f, o, s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, GOLD_FACE)
	draw_string(f, o + Vector2(0, -0.7), s, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#fff1c4", 0.35))


## A dark punched channel holding gilded words; returns its rect.
func _f_chan(c: Vector2, s: String, f: Font, fs: int, maxw := 99999.0) -> Rect2:
	fs = _fit(s, f, fs, maxw - 24.0)
	var tw: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(c.x - tw * 0.5 - 12.0, c.y - fs * 0.5 - 6.0, tw + 24.0, fs + 12.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.06, 0.96)
	sb.set_corner_radius_all(6)
	sb.border_color = Color(1, 1, 1, 0.18)
	sb.border_width_bottom = 1
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 3
	draw_style_box(sb, r)
	draw_line(r.position + Vector2(6, 2), Vector2(r.end.x - 6, r.position.y + 2), Color(0, 0, 0, 0.8), 2.0)
	_f_gold(Vector2(c.x, c.y + fs * 0.36), s, f, fs)
	return r


func _f_socket(c: Vector2, d: float, glow := 0.0) -> void:
	if glow > 0.0:
		for i in 4:
			draw_circle(c, d * (0.5 + 0.06 * (i + 1)), Color(GOLD_FACE, glow * (0.16 - i * 0.035)))
	draw_circle(c + Vector2(0, 4), d * 0.5, Color(0, 0, 0, 0.45))
	draw_circle(c, d * 0.36, Color("#1a0f17"))
	draw_circle(c + Vector2(-d * 0.06, -d * 0.06), d * 0.24, Color("#2f2130"))
	var t := _tex("res://assets/merch/ui/socket_ring.png")
	if t != null:
		draw_texture_rect(t, Rect2(c - Vector2(d, d) * 0.5, Vector2(d, d)), false)
	else:
		draw_arc(c, d * 0.43, 0, TAU, 40, PEW_MID, d * 0.12)


## A pewter bar (rail) with a bevel.
func _f_rail(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(0, 0, 0, 0.45))
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	draw_polygon(pts, PackedColorArray([PEW_HI, PEW_HI, PEW_LO, PEW_LO]))
	draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.4, r.size.x, 1.5), Color(PEW_MID, 0.6))
	draw_rect(r, PEW_EDGE, false, 2.0)
	draw_line(r.position + Vector2(2, 2), Vector2(r.end.x - 2, r.position.y + 2), Color(1, 1, 1, 0.5), 1.0)


## A pewter frame around a picture: four rails, knobs on the corners.
func _f_frame(r: Rect2, t := 14.0) -> void:
	_f_rail(Rect2(r.position.x - t, r.position.y - t, r.size.x + t * 2.0, t))
	_f_rail(Rect2(r.position.x - t, r.end.y, r.size.x + t * 2.0, t))
	_f_rail(Rect2(r.position.x - t, r.position.y, t, r.size.y))
	_f_rail(Rect2(r.end.x, r.position.y, t, r.size.y))
	for q in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var c: Vector2 = q + (Vector2(-t, -t) * 0.5 if q == r.position else (Vector2(t, -t) * 0.5 if q.y == r.position.y else (Vector2(t, t) * 0.5 if q == r.end else Vector2(-t, t) * 0.5)))
		draw_circle(c + Vector2(0, 2), t * 0.95, Color(0, 0, 0, 0.5))
		draw_circle(c, t * 0.95, PEW_LO)
		draw_circle(c - Vector2(t, t) * 0.12, t * 0.75, PEW_MID)
		draw_circle(c - Vector2(t, t) * 0.3, t * 0.28, Color(1, 1, 1, 0.55))
		draw_arc(c, t * 0.95, 0, TAU, 20, PEW_EDGE, 2.0)


## The iron tag of the showcase (clipped right corners, punched hole on the left, brushed).
func _f_tag(tr: Rect2, hole := true) -> void:
	var c := 12.0
	var pts := PackedVector2Array([tr.position, Vector2(tr.end.x - c, tr.position.y), Vector2(tr.end.x, tr.position.y + c),
		Vector2(tr.end.x, tr.end.y - c), Vector2(tr.end.x - c, tr.end.y), Vector2(tr.position.x, tr.end.y)])
	var sh := PackedVector2Array()
	for q in pts:
		sh.append(q + Vector2(3, 4))
	draw_colored_polygon(sh, Color(0, 0, 0, 0.45))
	var top := Color("#a39aa0")
	var bot := Color("#5d5459")
	draw_polygon(pts, PackedColorArray([top, top, top.lerp(bot, 0.3), bot, bot, bot]))
	var yy := tr.position.y + 5.0
	while yy < tr.end.y - 3.0:
		draw_line(Vector2(tr.position.x + 3, yy), Vector2(tr.end.x - 6, yy), Color(1, 1, 1, 0.05), 1.0)
		yy += 4.0
	var ring := pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, Color(0.12, 0.08, 0.1, 0.95), 2.5)
	draw_line(tr.position + Vector2(3, 3), Vector2(tr.end.x - c - 2, tr.position.y + 3), Color(1, 1, 1, 0.35), 1.5)
	if hole:
		var hc := Vector2(tr.position.x + 16.0, tr.position.y + tr.size.y / 2.0)
		draw_circle(hc, 7.0, Color(0.05, 0.02, 0.04))
		draw_arc(hc, 8.5, 0, TAU, 16, Color("#c9bcc2"), 2.0)


func _f_ink(p: Vector2, s: String, fs: int, w: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	fs = _fit(s, _ft, fs, w)
	draw_string(_ft, p + Vector2(0, 1), s, align, w, fs, Color(1, 1, 1, 0.3))
	draw_string(_ft, p, s, align, w, fs, Color("#211419"))


## The gold back arrow in a socket.
func _f_back(c: Vector2, d: float) -> void:
	_f_socket(c, d)
	var k := d / 80.0
	var pts := PackedVector2Array()
	for q in [Vector2(-17, 0), Vector2(-2, -14), Vector2(-2, -6), Vector2(8, -6), Vector2(16, -1), Vector2(18, 10), Vector2(10, 4), Vector2(-2, 5), Vector2(-2, 14)]:
		pts.append(c + q * k)
	var o := pts.duplicate()
	o.append(pts[0])
	draw_polyline(o, Color("#120a0e"), 5.0 * k)
	draw_colored_polygon(pts, Color("#e9bd4f"))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3]]), Color("#fff1c4", 0.8), 1.6 * k)
	hits.append([Rect2(c - Vector2(d, d) * 0.55, Vector2(d, d) * 1.1), func(): panel.closed.emit()])


func _f_chevron(c: Vector2, d: float, dir: int, cb: Callable) -> void:
	_f_socket(c, d)
	var k := d / 80.0
	var pts := PackedVector2Array([c + Vector2(-6 * dir, -14) * k, c + Vector2(8 * dir, 0) * k, c + Vector2(-6 * dir, 14) * k])
	draw_polyline(pts, Color("#120a0e"), 9.0 * k)
	draw_polyline(pts, Color("#e9bd4f"), 5.0 * k)
	hits.append([Rect2(c - Vector2(d, d) * 0.6, Vector2(d, d) * 1.2), cb])


## Turning rays from a point (the stage light behind the headliner).
func _f_rays(c: Vector2, rad: float, col: Color, n := 18) -> void:
	for i in n:
		var a := age * 0.12 + i * TAU / n
		var w := TAU / n * 0.32
		draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a - w), sin(a - w)) * rad, c + Vector2(cos(a + w), sin(a + w)) * rad]),
			Color(col, 0.07 + 0.04 * sin(age * 1.3 + i)))


func _f_motes(r: Rect2, n: int, col: Color) -> void:
	for i in n:
		var sx := fmod(float(i) * 0.6180339, 1.0)
		var sp := 18.0 + fmod(float(i) * 7.31, 24.0)
		var y := r.end.y - fmod(age * sp + i * 53.0, r.size.y)
		var x := r.position.x + sx * r.size.x + sin(age * 0.9 + i) * 10.0
		var a := 0.25 + 0.55 * absf(sin(age * 1.7 + i * 1.3))
		var s := 1.4 + fmod(float(i) * 1.7, 2.4)
		draw_circle(Vector2(x, y), s * 2.2, Color(col, a * 0.18))
		draw_circle(Vector2(x, y), s, Color(col.lerp(Color.WHITE, 0.6), a))


## A diagonal shine passing across a rect every few seconds.
func _f_shine(r: Rect2, period := 4.5) -> void:
	var t := fmod(age, period) / 1.1
	if t > 1.0:
		return
	var x := lerpf(r.position.x - r.size.y, r.end.x + 40.0, t)
	var band := PackedVector2Array([Vector2(x, r.end.y), Vector2(x + 60, r.end.y), Vector2(x + 60 + r.size.y * 0.6, r.position.y), Vector2(x + r.size.y * 0.6, r.position.y)])
	var box := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	for poly in Geometry2D.intersect_polygons(band, box):
		draw_colored_polygon(poly, Color(1, 1, 1, 0.16 * sin(t * PI)))


func _f_stars(c: Vector2, n: int, r: float, col: Color) -> void:
	var gap := r * 2.5
	var x0 := c.x - (n - 1) * gap * 0.5
	for i in n:
		var p := Vector2(x0 + i * gap, c.y)
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI * 0.5 + k * PI / 5.0
			pts.append(p + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
		var o := pts.duplicate()
		o.append(pts[0])
		draw_polyline(o, Color("#2a1608"), 3.0)
		draw_colored_polygon(pts, col)


func _f_wallet(right: float, y: float) -> void:
	var x := right
	for c in ["mulch", "coins", "lumens"]:
		if c == "lumens" and not c in panel.gacha.currencies(panel.current):
			continue
		var n := str(panel.gacha.balance(c))
		var d := 70.0
		var cc := Vector2(x - d * 0.5, y)
		_f_socket(cc, d)
		_f_gold(cc + Vector2(0, 6), n, _fa, 24, d * 0.55)
		var nm := _cname(c).to_upper()
		var ic: Texture2D = _tex("res://assets/merch/coins/coin_1.png") if c == "coins" else null
		if ic != null:
			draw_texture_rect(ic, Rect2(cc + Vector2(d * 0.18, -d * 0.56), Vector2(26, 26)), false)
		_t(Vector2(cc.x - 50, y + d * 0.5 + 14), nm, _fa, _fit(nm, _fa, 13, 100), Color(MINT if c == "mulch" else (GOLD_C if c == "coins" else EMBER), 0.95), 100)
		x -= d + 16.0


func _draw_forge() -> void:
	var W := size.x
	var H := size.y
	var pt := _pt()
	var b := _b()
	var lu := _lineup()
	var hc: Color = panel._rcol(lu.head.rarity)
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	# full-colour scene: the stall at night, warm, not washed out
	var bt: Texture2D = _tex(preload("res://scripts/featured.gd").styled("res://assets/merch/stall_backdrop.jpg"))
	if bt != null:
		var bs := bt.get_size()
		var kk := maxf(W / bs.x, H / bs.y) * (1.04 + 0.02 * sin(age * 0.2))
		draw_texture_rect(bt, Rect2((Vector2(W, H) - bs * kk) * 0.5, bs * kk), false, Color(0.78, 0.74, 0.82))
	# vignette top and bottom so the metal reads
	for i in 10:
		draw_rect(Rect2(0, 0, W, 130 - i * 9), Color(NIGHT, 0.12))
		draw_rect(Rect2(0, H - 260 + i * 22, W, 260 - i * 22), Color(NIGHT, 0.09))
	var head_art: Texture2D = panel._item_art(lu.head.id)
	# layout
	var hero: Rect2
	var col: Rect2
	if pt:
		hero = Rect2(44, 236, W - 88, H * 0.41)
		col = Rect2(28, hero.end.y + 166, W - 56, H - hero.end.y - 176)
	else:
		var hh := H - 320.0
		hero = Rect2(150, 176, minf(hh * 1.4, W * 0.56), hh)
		col = Rect2(hero.end.x + 120, 170, W - hero.end.x - 150, H - 190)
	hero.position.x += slide
	# light: rays + motes behind the hero
	_f_rays(hero.get_center(), maxf(W, H) * 0.9, GOLD_FACE.lerp(hc, 0.4))
	_f_motes(Rect2(0, 100, W, H - 100), 46, GOLD_FACE.lerp(hc, 0.3))
	# top: back, wallet, title
	_f_back(Vector2(52, 56), 80)
	_f_wallet(W - 18.0, 56)
	var cx := hero.get_center().x
	_t(Vector2(cx - 300, hero.position.y - 98), "GRIMGOR'S MERCH STAND", _fa, 18, Color(LAV, 0.95), 600)
	_f_chan(Vector2(cx, hero.position.y - 54), str(b.title).to_upper(), _ft, 52 if pt else 58, hero.size.x + 40.0)
	# the hero: the headliner's full painting, slowly pushed in, in a pewter frame
	draw_rect(Rect2(hero.position + Vector2(10, 16), hero.size), Color(0, 0, 0, 0.55))
	if head_art != null and head_art.get_size().x >= 300.0:
		var ts := head_art.get_size()
		var k := maxf(hero.size.x / ts.x, hero.size.y / ts.y) * (1.04 + 0.03 * sin(age * 0.35))
		var src := hero.size / k
		var off := Vector2((ts.x - src.x) * 0.5 + sin(age * 0.23) * src.x * 0.015, (ts.y - src.y) * 0.2)
		draw_texture_rect_region(head_art, hero, Rect2(off, src))
	else:
		draw_rect(hero, Color("#241628"))
		_art(lu.head.id, hero.grow(-30), hc)
	_f_shine(hero)
	_f_frame(hero, 16.0)
	# crest socket on the top rail: the headliner's rarity star
	var sc := Vector2(cx, hero.end.y + 8)
	_f_socket(sc, 70, 0.6 + 0.4 * sin(age * 2.0))
	_f_stars(sc + Vector2(0, 2), 1, 17.0, Color.WHITE if lu.head.rarity == "legend" else hc.lerp(GOLD_FACE, 0.3))
	# HEADLINER plate on the frame's top-left
	_f_chan(Vector2(hero.position.x + 96, hero.position.y + 26), "HEADLINER", _fa, 20)
	# guests: their finished mini cards, tilted over the lower corners, breathing
	var gw: float = hero.size.x * (0.27 if pt else 0.22)
	for i in lu.support.size():
		var it: Dictionary = lu.support[i]
		var th: Texture2D = panel._item_thumb(it.id) if panel.has_method("_item_thumb") else null
		var gh := gw * 1.48
		var gc := Vector2(hero.position.x + gw * 0.55 if i == 0 else hero.end.x - gw * 0.55, hero.end.y - gh * 0.28 + sin(age * 1.4 + i * 2.0) * 4.0)
		var rot := (-0.09 if i == 0 else 0.09) + sin(age * 0.8 + i) * 0.015
		draw_set_transform(gc, rot, Vector2.ONE)
		var gr := Rect2(-gw * 0.5, -gh * 0.5, gw, gh)
		draw_rect(Rect2(gr.position + Vector2(6, 10), gr.size), Color(0, 0, 0, 0.5))
		if th != null:
			var tsz := th.get_size()
			var kk := minf(gr.size.x / tsz.x, gr.size.y / tsz.y)
			draw_texture_rect(th, Rect2(-tsz * kk * 0.5, tsz * kk), false)
		else:
			draw_rect(gr, Color("#241628"))
			_art(it.id, gr.grow(-8), panel._rcol(it.rarity))
			draw_rect(gr, PEW_MID, false, 5.0)
		var badge := "NEW SPECIES" if it.has("unlock") else "SPECIAL GUEST"
		_f_chan(Vector2(0, -gh * 0.5 - 4), badge, _fa, 14, gw + 30.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if g_owns(it.id):
			_f_owned(gc + Vector2(0, gh * 0.5 + 2))
	# the headliner's name under the hero
	var ny := hero.end.y + 72.0
	var hn := str(lu.head.name).replace(" (new species)", "").to_upper()
	_f_chan(Vector2(cx, ny), hn, _ft, 36, hero.size.x * 0.56)
	var sub := "NEW SPECIES" if lu.head.has("unlock") else ""
	_f_stars(Vector2(cx, ny + 40), STARS[lu.head.rarity], 11.0, Color.WHITE if lu.head.rarity == "legend" else hc.lerp(GOLD_FACE, 0.3))
	if sub != "":
		_f_chan(Vector2(hero.position.x + 96, hero.position.y + 64), sub, _fa, 17)   # 21 Dec: off the guest card
	if g_owns(lu.head.id):
		_f_owned(Vector2(hero.end.x - 70, hero.position.y + 34))
	else:
		var cc := _collected()
		if cc.y > 1:
			_f_chan(Vector2(hero.end.x - 96, hero.position.y + 26), "%d / %d YOURS" % [cc.x, cc.y], _fa, 18)
	# arrows and banner sockets
	var order: Array = panel.gacha.banner_order
	var idx: int = order.find(panel.current)
	if order.size() > 1:
		var ay := hero.get_center().y
		_f_chevron(Vector2(maxf(30.0, hero.position.x - slide - (8 if pt else 70)), ay), 62 if pt else 80, -1, func(): _flip(-1))
		_f_chevron(Vector2(minf(W - 30.0, hero.end.x - slide + (8 if pt else 62)), ay), 62 if pt else 80, 1, func(): _flip(1))
		var dy := ny + 66.0
		var dx0 := cx - slide - (order.size() - 1) * 15.0
		for i in order.size():
			var c := Vector2(dx0 + i * 30.0, dy)
			draw_circle(c, 8.0, PEW_EDGE)
			draw_circle(c, 6.0, GOLD_FACE if i == idx else PEW_LO)
			if i == idx:
				draw_circle(c, 11.0 + sin(age * 3.0), Color(GOLD_FACE, 0.25))
	_f_pulls(col, pt)
	if table_open:
		_table()
	if toast_t > 0.0:
		var a := minf(1.0, toast_t * 2.0)
		var tw := minf(W - 40.0, _fb.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 60.0)
		var tr := Rect2(W * 0.5 - tw * 0.5, H - 116, tw, 56)
		draw_set_transform(Vector2(0, (1.0 - a) * 20.0), 0.0, Vector2.ONE)
		_f_tag(tr)
		_f_ink(Vector2(tr.position.x + 34, tr.position.y + 35), toast, 18, tw - 46)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func g_owns(id: String) -> bool:
	return panel.gacha.owns(id)


func _f_owned(c: Vector2) -> void:
	var r := _f_chan(c, "YOURS", _fa, 15)
	draw_rect(r.grow(1), Color(MINT, 0.6), false, 1.5)


## The pull plates: PULL ×1 pewter, PULL ×10 red lacquer (the FIGHT! button's metal), then the Merch Table tag.
func _f_pulls(col: Rect2, pt: bool) -> void:
	var g = panel.gacha
	var cur: Array = g.currencies(panel.current)
	var main_c: String = cur[0]
	var y := col.position.y
	if not g.pulls_enabled:
		var tr := Rect2(col.position.x, y, col.size.x, 64)
		_f_tag(tr)
		_f_ink(Vector2(tr.position.x + 34, tr.position.y + 40), "Pulling is off here. Everything can be taken at the Merch Table.", 18, tr.size.x - 46)
		y += 80.0
	else:
		var gap := 18.0
		var bh := 112.0 if pt else 124.0
		var bw := (col.size.x - gap) * 0.5 if pt else col.size.x
		for i in 2:
			var n: int = [1, 10][i]
			var price: int = g.pull_price(panel.current, main_c, n)
			var ok: bool = g.can_afford(main_c, price)
			var r := Rect2(col.position.x + (i * (bw + gap) if pt else 0.0), y + (0.0 if pt else i * (bh + gap)), bw, bh)
			_f_plate(r, i == 1, ok, "PULL ×%d" % n, "%d %s" % [price, _cname(main_c).to_upper()])
			hits.append([r, _pull.bind(main_c, n)])
			# GUARANTEES: a ten-pull always holds a 4★ or better while one is left to find
			if n == 10 and _pity_n("rare") > 0 and _pity_n("rare") <= 10 and g.pity_live(panel.current, "rare"):
				_f_chan(Vector2(r.get_center().x, r.position.y + 4), "4★ OR BETTER INSIDE", _fa, 15, r.size.x - 40.0)
		y += (bh + gap) if pt else 2.0 * (bh + gap)
		if cur.size() > 1:
			var c2: String = cur[1]
			var w2 := (col.size.x - gap) * 0.5
			for i in 2:
				var n: int = [1, 10][i]
				var price: int = g.pull_price(panel.current, c2, n)
				var r2 := Rect2(col.position.x + i * (w2 + gap), y, w2, 54)
				_f_tag(r2)
				_f_ink(Vector2(r2.position.x + 34, r2.position.y + 35), "×%d for %d %s" % [n, price, _cname(c2)], 18, w2 - 46)
				hits.append([r2, _pull.bind(c2, n)])
			y += 68.0
	if g.pulls_enabled and not g.pity(panel.current).is_empty():
		var gr := Rect2(col.position.x, y + 8.0, col.size.x, 84.0 if pt else 104.0)
		_f_guarantee(gr)
		y += gr.size.y + 20.0
	# the Merch Table: an iron tag with a gilded title
	var tr := Rect2(col.position.x, y, col.size.x, 62 if pt else 92)
	_f_tag(tr)
	_f_chan(Vector2(tr.position.x + 34 + 150, tr.position.y + 32), "THE MERCH TABLE", _fa, 24, 300)
	if pt:
		_f_ink(Vector2(tr.position.x + 350, tr.position.y + 38), "No chance, fixed prices.", 17, tr.size.x - 360)
	else:
		_f_ink(Vector2(tr.position.x + 34, tr.position.y + 76), "Take anything directly. No chance, fixed prices.", 18, tr.size.x - 50)
	hits.append([tr, func(): table_open = true; table_scroll = 0.0])
	y += tr.size.y + 12.0
	# odds and the spotlight, small, as one tag
	var foot := ("Guarantees never expire · " if not g.pity(panel.current).is_empty() else "No expiry · ")
	for row in panel.gacha.odds_table(panel.current):
		foot += "%s %.0f%%  " % [row.shape, row.percent]
	if y + 46.0 <= col.end.y + 10.0:
		var fr := Rect2(col.position.x, y, col.size.x, 46)
		_f_tag(fr)
		_f_ink(Vector2(fr.position.x + 34, fr.position.y + 30), foot, 16, fr.size.x - 130)
		var oc := Vector2(fr.end.x - 46, fr.get_center().y)
		_f_socket(oc, 56)
		_f_gold(oc + Vector2(0, 6), "%", _fa, 22)
		hits.append([Rect2(oc - Vector2(30, 30), Vector2(60, 60)), func(): panel._show_odds()])


func _pity_n(rar: String) -> int:
	return int(panel.gacha.pity(panel.current).get(rar, 0))


## Cards and outfits of this banner you own / all of them (coins don't count).
func _collected() -> Vector2i:
	var n := 0
	var have := 0
	for it in _b().pool:
		if it.get("once", false):
			n += 1
			if g_owns(it.id):
				have += 1
	return Vector2i(have, n)


## GUARANTEES (Nero 21 Dec 15:55): one string of beads per guarantee, one bead per pull since the last
## hit; the last bead is the guaranteed pull, a gold socket that pulses when it is the next one.
func _f_guarantee(r: Rect2) -> void:
	var g = panel.gacha
	var p: Dictionary = g.pity(panel.current)
	var rows: Array = p.keys()
	rows.sort_custom(func(a, b): return ORDER[a] > ORDER[b])
	draw_rect(Rect2(r.position + Vector2(4, 8), r.size), Color(0, 0, 0, 0.45))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1b0f1c")
	sb.set_corner_radius_all(8)
	sb.border_color = Color(GOLD_FACE, 0.55)
	sb.set_border_width_all(2)
	draw_style_box(sb, r)
	_f_chan(Vector2(r.position.x + 118, r.position.y), "GUARANTEED", _fa, 16)
	# the odds stay printed on the face (kit rule) even where the footer has no room: tap for the table
	var ot := ""
	for row in g.odds_table(panel.current):
		ot += "%s %.0f%%  " % [row.shape, row.percent]
	var orr := _f_chan(Vector2(r.end.x - 150, r.position.y), "ODDS  " + ot.strip_edges(), _fa, 15, 280)
	hits.append([orr.grow(8), func(): panel._show_odds()])
	var top := r.position.y + 16.0
	var rh := (r.size.y - 22.0) / maxf(1.0, rows.size())
	for k in rows.size():
		var rar: String = rows[k]
		var n := int(p[rar])
		var left: int = g.pity_left(panel.current, rar)
		var live: bool = g.pity_live(panel.current, rar)
		var done := n - left
		var cy := top + (k + 0.5) * rh
		var rc: Color = GOLD_FACE if rar == "legend" else panel._rcol(rar)
		var lab := "%d★%s" % [STARS[rar], "" if rar == "legend" else "+"]
		_f_gold(Vector2(r.position.x + 44, cy + 8), lab, _ft, 24, 64)
		var x0 := r.position.x + 86.0
		var x1 := r.end.x - 150.0
		var sp := (x1 - x0) / float(n)
		var rad := minf(sp * 0.34, rh * 0.3)
		for i in n:
			var c := Vector2(x0 + (i + 0.5) * sp, cy)
			var last := i == n - 1
			var rr := rad * (1.45 if last else 1.0)
			draw_circle(c + Vector2(0, 2), rr, Color(0, 0, 0, 0.5))
			draw_circle(c, rr, PEW_EDGE)
			if not live:
				draw_circle(c, rr * 0.7, Color(MINT, 0.55))
			elif i < done:
				draw_circle(c, rr * 0.72, rc.darkened(0.15))
				draw_circle(c - Vector2(rr, rr) * 0.22, rr * 0.28, Color(1, 1, 1, 0.45))
			elif last:
				var glow := 0.5 + 0.5 * sin(age * 4.0) if left == 1 else 0.25
				draw_circle(c, rr * 1.5, Color(rc, 0.18 * glow))
				draw_circle(c, rr * 0.72, Color("#2f2130"))
				_f_stars(c + Vector2(0, 1), 1, rr * 0.62, rc if left == 1 else rc.darkened(0.35))
			else:
				draw_circle(c, rr * 0.66, Color("#2f2130"))
			draw_arc(c, rr, 0, TAU, 18, GOLD_FACE if last else PEW_MID, 2.0 if last else 1.5)
		var txt := "ALL YOURS" if not live else ("NEXT PULL!" if left == 1 else "IN %d PULLS" % left)
		var fs := _fit(txt, _fa, 20, 136)
		draw_string_outline(_fa, Vector2(r.end.x - 144, cy + fs * 0.36), txt, HORIZONTAL_ALIGNMENT_CENTER, 136, fs, 5, Color(0.03, 0.01, 0.02))
		draw_string(_fa, Vector2(r.end.x - 144, cy + fs * 0.36), txt, HORIZONTAL_ALIGNMENT_CENTER, 136, fs, (MINT if not live else (GOLD_FACE if left == 1 else Color("#fff3df"))))


func _f_plate(r: Rect2, lacquer: bool, ok: bool, top: String, big: String) -> void:
	draw_rect(Rect2(r.position + Vector2(4, 8), r.size), Color(0, 0, 0, 0.4))
	var inner := r.grow(-12)
	var a := Color("#a3142a") if lacquer else Color("#3a2535")
	var z := Color("#4a0610") if lacquer else Color("#1a0f18")
	draw_polygon(PackedVector2Array([inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]),
		PackedColorArray([a, a, z, z]))
	# gloss on the upper half
	draw_rect(Rect2(inner.position + Vector2(6, 4), Vector2(inner.size.x - 12, inner.size.y * 0.36)), Color(1, 1, 1, 0.10 if lacquer else 0.05))
	_f_frame(inner, 12.0)
	if not ok:
		draw_rect(inner, Color(0, 0, 0, 0.5))
	if top == "" and big == "":
		return
	var cx := r.get_center().x
	_f_gold(Vector2(cx, r.position.y + r.size.y * 0.44), top, _ft, 34, r.size.x - 50)
	var col := Color("#fff3df") if ok else Color("#a99a9a")
	var fs := _fit(big, _fa, 20, r.size.x - 60)
	draw_string_outline(_fa, Vector2(r.position.x, r.position.y + r.size.y * 0.76), big, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, 5, Color(0.05, 0.02, 0.03, 0.9))
	draw_string(_fa, Vector2(r.position.x, r.position.y + r.size.y * 0.76), big, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, col)
	if lacquer and ok:
		_f_shine(r.grow(-10), 3.2)


func _table_forge() -> void:
	hits.clear()
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(NIGHT, 0.9))
	var r := Rect2(36, 110, W - 72, H - 150) if _pt() else Rect2(W * 0.2, 60, W * 0.6, H - 100)
	draw_rect(Rect2(r.position + Vector2(8, 14), r.size), Color(0, 0, 0, 0.5))
	draw_rect(r, Color("#1d121c"))
	_f_frame(r, 16.0)
	_f_back(Vector2(52, 56) if _pt() else Vector2(r.position.x - 70, r.position.y + 40), 80)
	hits.pop_back()
	hits.append([Rect2(Vector2(12, 16), Vector2(84, 84)) if _pt() else Rect2(r.position + Vector2(-112, -2), Vector2(84, 84)), func(): table_open = false])
	_f_chan(Vector2(r.get_center().x, r.position.y + 6), "THE MERCH TABLE", _ft, 40, r.size.x - 40)
	var coin_table: bool = panel.gacha.take_table.has("coins")
	var sub := "%s · no chance, fixed prices" % str(_b().title)
	_t(Vector2(r.position.x, r.position.y + 62), sub, _fa, _fit(sub, _fa, 18, r.size.x - 40), Color(LAV, 0.95), r.size.x)
	var pool: Array = _b().pool.duplicate()
	if coin_table:
		pool = pool.filter(func(x): return not x.has("coins"))
	pool.sort_custom(func(a, b): return ORDER[a.rarity] > ORDER[b.rarity])
	var top := r.position.y + 88.0
	var bottom := r.end.y - 16.0
	# few items: give each one more room (the item is the focus)
	var row_h := clampf((bottom - top) / maxf(1.0, pool.size()), 236.0, 420.0) if _pt() else clampf((bottom - top) / maxf(1.0, pool.size()), 210.0, 330.0)
	table_scroll = clampf(table_scroll, 0.0, maxf(0.0, pool.size() * row_h - (bottom - top)))
	var g = panel.gacha
	for i in pool.size():
		var it: Dictionary = pool[i]
		var y := top + i * row_h - table_scroll
		var rr := Rect2(r.position.x + 18, y, r.size.x - 36, row_h - 16)
		if y < top - 1.0 or rr.end.y > bottom:
			continue
		# Nero 01:14: the item is the focus: frameless and big, its painting fills the left of the row
		_f_tag(rr, false)
		var aw := rr.size.x * 0.5
		var ar := Rect2(rr.position + Vector2(4, 4), Vector2(aw, rr.size.y - 8))
		var bare: Texture2D = _bare_art(it.id)
		if bare != null:
			_cover(bare, ar, 0.22)
		else:
			_art(it.id, ar, panel._rcol(it.rarity))
		# the painting melts into the iron on its right edge
		var fade := Rect2(ar.end.x - 70, ar.position.y, 70, ar.size.y)
		var tg := Color("#8e858b")
		draw_polygon(PackedVector2Array([fade.position, Vector2(fade.end.x, fade.position.y), fade.end, Vector2(fade.position.x, fade.end.y)]),
			PackedColorArray([Color(tg, 0.0), tg, tg, Color(tg, 0.0)]))
		var c: Color = panel._rcol(it.rarity)
		var tx := ar.end.x + 6
		var nw := rr.end.x - tx - 14
		var nm := str(it.name).replace(" (new species)", "").to_upper()
		_f_ink(Vector2(tx, rr.position.y + 40), nm, 22, nw)
		if it.has("unlock"):
			_t(Vector2(tx, rr.position.y + 62), "NEW SPECIES", _fa, 13, Color("#7a1424"), nw, HORIZONTAL_ALIGNMENT_LEFT)
		elif it.has("card"):
			var bnm: String = {"doom": "OVERGROWTH", "pit": "MOSH", "epic": "CHOIR", "grim": "BLIGHT"}.get(str(it.get("band", "")), "")
			_t(Vector2(tx, rr.position.y + 62), "B-SIDES CARD · " + bnm, _fa, 13, Color("#7a1424"), nw, HORIZONTAL_ALIGNMENT_LEFT)
		_f_stars(Vector2(tx + 10 + (STARS[it.rarity] - 1) * 8.0, rr.position.y + 84), STARS[it.rarity], 8.5, Color.WHITE if it.rarity == "legend" else c.lerp(GOLD_FACE, 0.3))
		var curs: Array = ["coins"] if coin_table else g.currencies(panel.current)
		if g.owns(it.id) and g.owned.has(it.id):
			_f_owned(Vector2(rr.end.x - 60, rr.position.y + 22))
			if it.has("card"):
				continue   # a deck card you own: a second copy does nothing (decks hold up to 2 of any owned card)
			curs = [curs[0]]
		var n := curs.size()
		var ph := minf((rr.end.y - 10.0 - (rr.position.y + 104.0)) / n, 96.0)
		var py := rr.end.y - 14.0 - ph * n
		for j in n:
			var cc: String = curs[j]
			var price: int = g.take_price(it.id, cc)
			var pr := Rect2(tx, py + j * ph, nw, ph - (6 if n > 1 else 0))
			_f_price(pr, cc, price, g.can_afford(cc, price), j == 0)
			hits.append([pr, _take.bind(it.id, cc)])


## The item's own painting with no frame (Nero 01:14 "frameless, bigger"): the species card art or banner art.
func _bare_art(id: String) -> Texture2D:
	var it: Dictionary = panel.gacha.item(id)
	var path := str(it.get("art", ""))
	if path.contains("/banners/") or path.ends_with("_full.jpg"):
		return _tex(path)
	var sp := str(it.get("seeds", it.get("species", "")))
	if sp == "" and id.begins_with("seed_"):
		sp = id.substr(5)
	if sp != "" and ResourceLoader.exists("res://assets/merch/cards/%s.jpg" % sp):
		return _tex("res://assets/merch/cards/%s.jpg" % sp)
	var t: Texture2D = panel._item_art(id)
	return t if t != null and t.get_size().x >= 300.0 else null


## A price plate: the currency's coin icon and the number, lacquer when it is the main way to pay.
func _f_price(r: Rect2, cur: String, price: int, ok: bool, lacquer: bool) -> void:
	_f_plate(r, lacquer, ok, "", "")
	var icon: Texture2D = _tex("res://assets/merch/coins/coin_1.png") if cur == "coins" else _tex("res://assets/merch/ui/icon_%s.png" % cur)
	var num := str(price)
	var fs := int(clampf(r.size.y * 0.42, 22, 44))
	var tw: float = _ft.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var isz := fs * 1.25
	var total := tw + (isz + 10.0 if icon != null else 0.0)
	var x0 := r.get_center().x - total * 0.5
	var cy := r.get_center().y
	if icon != null:
		draw_texture_rect(icon, Rect2(x0, cy - isz * 0.5, isz, isz), false, Color.WHITE if ok else Color(0.6, 0.6, 0.6))
		x0 += isz + 10.0
	else:
		var nm := _cname(cur).to_upper()
		_t(Vector2(r.position.x, r.end.y - 16), nm, _fa, 13, Color("#fff3df", 0.8), r.size.x)
		cy -= 6.0
	_f_gold(Vector2(x0 + tw * 0.5, cy + fs * 0.36), num, _ft, fs)
