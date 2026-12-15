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
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), VELVET)
	# v0.15.0: the art desk's realistic night stall behind every banner (falls back on the hero)
	var bt: Texture2D = _tex("res://assets/merch/stall_backdrop.jpg")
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
