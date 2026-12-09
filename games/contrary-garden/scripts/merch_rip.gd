extends Control
## The Seed Packet Rip: Contrary Garden's pull ceremony at the Merch Stand (Nero 9 Dec 09:53).
## A packet slams down; light in the TRUE rarity colour leaks from the crimp from the first frame
## (no fake-outs); swipe across it (or tap) to tear it; the haul bursts out, best last, and shouts.
## 5★: pyro, and a God of Destruction leans in to approve (they are kind metal fans).
## Skip always works. Reduce motion and direct takes keep the kit's calm ceremony instead.
## Plugged into the kit through look.ceremony (jj_gacha_panel._ceremony).

signal done

const STARS := {"common": 3, "rare": 4, "epic": 5, "legend": 5}
const RANK := {"common": 0, "rare": 1, "epic": 2, "legend": 3}
const PEACH := Color("#f4c7a1")
const LAV := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const INK := Color("#1a1320")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")

const SEED_SHOUTS := [
	"I WAS BORN IN A PACKET. I WILL DIE IN BATTLE.",
	"WHO OPENED ME? ...THANK YOU. NOW KNEEL.",
	"SOIL. WATER. WAR.",
	"THREE OF US. ONE ARMY.",
	"I SMELL A GARDEN. I SMELL CONQUEST.",
	"PLANT ME OR FACE ME.",
]
const GRIMGOR := {
	"common": "\"Fine. Take it. I have nine more.\"",
	"rare": "\"That one was my favourite. Was.\"",
	"epic": "\"No. Not that one. ...Fine. FINE.\"",
}
const GOD_LINES := ["NICE PULL.", "\\m/  RESPECT.", "GOOD TASTE, LITTLE ONE.", "THAT ONE ROCKS."]

var panel
var results: Array = []
var order: Array = []        # display order: best last
var best := "common"
var col := Color.WHITE
var multi := false

var phase := "drop"          # drop, ready, rip, burst, show, out
var pt := 0.0                # time in phase
var age := 0.0
var tear := 0.0              # swipe progress 0..1
var _drag_from = null
var _drag_max := 0.0
var parts: Array = []
var shake := 0.0
var flash := 0.0
var strip := {}              # the torn top strip in flight
var pk_alpha := 1.0
var pk_drop := 0.0           # extra y as the empty packet falls away
var items: Array = []        # [{node, r, landed}]
var spawned := 0
var spawn_t := 0.0
var god := 0.0
var god_line := ""
var line := ""
var banner_r := {}
var art_half := 0.0
var _ft: Font
var _fa: Font
var _crack: AudioStream
var _ended := false
var _pk_tex: Texture2D          # painted packet (art desk, CG-026); code-drawn when missing
var _tear_f := 0.15             # tear line as a fraction of the packet height
var _god_tex: Texture2D
var _god_eyes: Texture2D


func setup(p, res: Array, _taken := false) -> void:
	panel = p
	results = res
	multi = res.size() > 1
	order = res.duplicate()
	order.sort_custom(func(a, b): return RANK[a.rarity] < RANK[b.rarity])
	best = order[-1].rarity
	col = panel._rcol(best)
	banner_r = order[-1]
	_ft = panel.style.get("title_font") if panel.style.get("title_font") != null else ThemeDB.fallback_font
	_fa = panel.style.get("accent_font") if panel.style.get("accent_font") != null else _ft
	_crack = load("res://assets/audio/crack.wav") if ResourceLoader.exists("res://assets/audio/crack.wav") else null
	var pk := "res://assets/merch/rip/seed_packet_ten.png" if multi else "res://assets/merch/rip/seed_packet.png"
	if ResourceLoader.exists(pk):
		_pk_tex = load(pk)
		_tear_f = 0.14 if multi else 0.152
	if ResourceLoader.exists("res://assets/merch/rip/god_peek.png"):
		_god_tex = load("res://assets/merch/rip/god_peek.png")
		_god_eyes = load("res://assets/merch/rip/god_peek_eyes.png") if ResourceLoader.exists("res://assets/merch/rip/god_peek_eyes.png") else null
	mouse_filter = Control.MOUSE_FILTER_STOP
	var skip: Button = panel._button("Skip", _end, false, 14)
	skip.size = Vector2(96, 40)
	skip.name = "Skip"
	add_child(skip)
	_place_skip()
	god_line = GOD_LINES[randi() % GOD_LINES.size()]
	var b: Dictionary = order[-1]
	var own: String = str(panel.gacha.item(b.id).get("shout", "")) if panel.gacha != null else ""
	if own != "":
		line = own
	elif str(b.id).begins_with("seed_") or panel.gacha.item(b.id).has("seeds"):
		line = SEED_SHOUTS[randi() % SEED_SHOUTS.size()]
	elif b.rarity == "legend":
		line = "\"%s\"" % panel.look.get("lines", {}).get("legend", "I didn't hoard it. It hoarded me.")
	else:
		line = GRIMGOR.get(b.rarity, GRIMGOR.common)
	panel._play("toss")


func _place_skip() -> void:
	var s = get_node_or_null("Skip")
	if s != null:
		s.position = Vector2(size.x - 110, 14)


# --- layout ---------------------------------------------------------------

func _pk_size() -> Vector2:
	var w: float = minf(size.x * 0.52, size.y * 0.42)
	if multi:
		w *= 1.08
	var asp := 1.4
	if _pk_tex != null:
		asp = _pk_tex.get_size().y / _pk_tex.get_size().x
		w = minf(w, size.y * 0.56 / asp)
	return Vector2(w, w * asp)


func _pk_rect() -> Rect2:
	var s := _pk_size()
	var c := Vector2(size.x * 0.5, size.y * 0.52)
	var y := c.y - s.y * 0.5
	if phase == "drop":
		var k := clampf(pt / 0.42, 0.0, 1.0)
		y = lerpf(-s.y - 40.0, y, k * k)
	return Rect2(Vector2(c.x - s.x * 0.5, y + pk_drop), s)


func _tear_y(r: Rect2) -> float:
	return r.position.y + r.size.y * _tear_f


func _mouth() -> Vector2:
	var r := Rect2(Vector2(size.x * 0.5 - _pk_size().x * 0.5, size.y * 0.52 - _pk_size().y * 0.5), _pk_size())
	return Vector2(r.get_center().x, _tear_y(r))


func _focus() -> Vector2:
	return Vector2(size.x * 0.5, size.y * (0.40 if multi else 0.38))


func _card_size() -> Vector2:
	return Vector2(110, 165) if multi else Vector2(200, 300)


func _slot(i: int, n: int) -> Vector2:
	var cs := _card_size()
	if not multi:
		return _focus() - cs * 0.5
	var cols := mini(n, 5)
	var rows := int(ceil(n / 5.0))
	var gap := Vector2(14, 22)
	var w := cols * cs.x + (cols - 1) * gap.x
	var h := rows * cs.y + (rows - 1) * gap.y
	var o := _focus() - Vector2(w, h) * 0.5
	return o + Vector2((i % 5) * (cs.x + gap.x), int(i / 5) * (cs.y + gap.y))


# --- flow -----------------------------------------------------------------

func _process(dt: float) -> void:
	age += dt
	pt += dt
	_place_skip()
	match phase:
		"drop":
			if pt >= 0.42:
				_land()
		"ready":
			# the light leaks harder the rarer the packet (honest from the first frame)
			if randf() < dt * (4.0 + 7.0 * RANK[best]):
				var r := _pk_rect()
				_spark(Vector2(randf_range(r.position.x + 20, r.end.x - 20), _tear_y(r)), Vector2(randf_range(-60, 60), randf_range(-160, -60)), col, 0.7)
		"rip":
			pk_alpha = 1.0
			if pt >= 0.55:
				phase = "burst"
				pt = 0.0
				spawn_t = 0.0
		"burst":
			pk_drop += dt * 900.0 * clampf(pt, 0.0, 1.0)
			pk_alpha = maxf(0.0, pk_alpha - dt * 2.2)
			spawn_t -= dt
			if spawned < order.size() and spawn_t <= 0.0:
				_spawn(spawned)
				spawned += 1
				var last := spawned == order.size() - 1
				spawn_t = 0.14 if multi else 0.0
				if last and multi and RANK[best] >= 1:
					spawn_t = 0.6   # the best one waits a beat
			if spawned >= order.size() and pt > 0.5 and spawn_t <= -0.45:
				phase = "show"
				pt = 0.0
				if RANK[best] >= 2:
					panel._play("legend")
		"show":
			god = minf(1.0, god + dt * (1.4 if RANK[best] >= 2 else 0.0))
			if RANK[best] >= 2 and randf() < dt * 40.0:
				_pyro()
	shake = maxf(0.0, shake - dt)
	flash = maxf(0.0, flash - dt * 2.2)
	position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 14.0 * shake if shake > 0.0 else Vector2.ZERO
	if not strip.is_empty():
		strip.v.y += 1400.0 * dt
		strip.p += strip.v * dt
		strip.rot += strip.rs * dt
		if strip.p.y > size.y + 400:
			strip = {}
	_tick_parts(dt)
	queue_redraw()


func _land() -> void:
	phase = "ready"
	pt = 0.0
	shake = 0.3
	flash = 0.25
	var r := _pk_rect()
	for i in 14:
		var p := Vector2(randf_range(r.position.x - 20, r.end.x + 20), r.end.y)
		parts.append({"k": "dust", "p": p, "v": Vector2(randf_range(-160, 160), randf_range(-90, -20)), "life": 0.7, "max": 0.7, "c": Color(BONE, 0.35), "s": randf_range(10, 22), "rot": 0.0, "rs": 0.0})


func _rip() -> void:
	if phase != "ready":
		return
	phase = "rip"
	pt = 0.0
	var r := _pk_rect()
	var dir := 1.0 if tear >= 0.0 else -1.0
	strip = {"p": Vector2(r.position.x, r.position.y), "w": r.size.x, "h": _tear_y(r) - r.position.y, "v": Vector2(dir * 520.0, -820.0), "rot": 0.0, "rs": dir * 7.0}
	tear = 1.0
	shake = 0.25 + 0.12 * RANK[best]
	flash = 1.0
	if _crack != null:
		var a := AudioStreamPlayer.new()
		a.stream = _crack
		add_child(a)
		a.play()
		a.finished.connect(a.queue_free)
	panel._play(best)
	var m := Vector2(r.get_center().x, _tear_y(r))
	var n: int = 30 + 26 * RANK[best]
	for i in n:
		var ang := randf_range(-PI * 0.95, -PI * 0.05)
		var sp := randf_range(240, 760)
		var v := Vector2(cos(ang), sin(ang)) * sp
		match best:
			"common":
				_add("leaf", m, v, MINT.lerp(Color("#7fc08f"), randf()), 1.4, randf_range(8, 14))
			"rare":
				_add("petal", m, v * 0.7, LAV.lerp(BONE, randf() * 0.4), 1.8, randf_range(9, 15))
			"epic":
				_add("spark", m, v * 1.2, col.lerp(LAV, randf()), 0.9, 3)
			_:
				_add("spark", m, v * 1.25, EMBER.lerp(Color("#ffe08a"), randf()), 1.1, 3)
	if RANK[best] >= 2:
		for i in 5:
			_bolt(m + Vector2(randf_range(-60, 60), 0), m + Vector2(randf_range(-size.x * 0.4, size.x * 0.4), randf_range(-size.y * 0.45, -size.y * 0.2)))


func _spawn(i: int) -> void:
	var r: Dictionary = order[i]
	var cs := _card_size()
	var node: Control
	var art: Texture2D = panel._item_art(r.id)
	if not multi and art != null:
		var tr := TextureRect.new()
		tr.texture = art
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cs = Vector2(1, 1) * minf(size.x * 0.62, size.y * 0.36)
		art_half = cs.y * 0.5   # the seedling model is drawn small on its canvas
		tr.size = cs
		node = tr
	else:
		node = panel._card(r.rarity, r.name, true, cs, r.id)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.pivot_offset = cs * 0.5
	var to := _slot(i, order.size()) if multi or node is not TextureRect else _focus() - cs * 0.5
	node.position = _mouth() - cs * 0.5
	node.scale = Vector2(0.15, 0.15)
	node.rotation = randf_range(-0.6, 0.6)
	add_child(node)
	move_child(node, 0)   # under Skip
	var tw := create_tween().set_parallel()
	var dur := 0.42 if multi else 0.6
	tw.tween_property(node, "position", to, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE * (1.12 if i == order.size() - 1 and multi else 1.0), dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "rotation", 0.0, dur)
	items.append({"node": node, "r": r})
	var c: Color = panel._rcol(r.rarity)
	var land := to + cs * 0.5
	get_tree().create_timer(dur * 0.8).timeout.connect(func():
		if not is_inside_tree():
			return
		for k in 10 + 8 * RANK[r.rarity]:
			var a := randf() * TAU
			_add("spark", land, Vector2(cos(a), sin(a)) * randf_range(120, 380), c, 0.5, 2)
		if i == order.size() - 1:
			flash = 0.45 + 0.15 * RANK[best]
			shake = maxf(shake, 0.1 + 0.08 * RANK[best])
		elif RANK[r.rarity] >= 1:
			panel._play(r.rarity))


func _end() -> void:
	if _ended:
		return
	_ended = true
	set_process(false)
	done.emit()


func _gui_input(e: InputEvent) -> void:
	var press: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
	if phase == "ready":
		if press and e.pressed:
			_drag_from = e.position
			_drag_max = 0.0
		elif press and not e.pressed and _drag_from != null:
			_drag_from = null
			_rip()   # a tap rips too; a short swipe finishes itself
		elif e is InputEventMouseMotion and _drag_from != null:
			var dx: float = e.position.x - _drag_from.x
			_drag_max = maxf(_drag_max, absf(dx))
			tear = clampf(dx / _pk_size().x, -1.0, 1.0)
			if absf(tear) >= 0.6:
				_drag_from = null
				_rip()
		accept_event()
	elif press and e.pressed:
		if phase == "burst":
			# hurry: everything lands now
			while spawned < order.size():
				_spawn(spawned)
				spawned += 1
			spawn_t = -1.0
			pt = maxf(pt, 0.5)
		elif phase == "show" and pt > 0.4:
			_end()
		accept_event()


# --- particles ------------------------------------------------------------

func _add(k: String, p: Vector2, v: Vector2, c: Color, life: float, s: float) -> void:
	parts.append({"k": k, "p": p, "v": v, "life": life, "max": life, "c": c, "s": s, "rot": randf() * TAU, "rs": randf_range(-6, 6)})


func _spark(p: Vector2, v: Vector2, c: Color, life: float) -> void:
	_add("spark", p, v, c, life, 2)


func _bolt(a: Vector2, b: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		var q := a.lerp(b, t)
		if i > 0 and i < 8:
			q += Vector2(randf_range(-26, 26), randf_range(-16, 16))
		pts.append(q)
	parts.append({"k": "bolt", "pts": pts, "p": a, "v": Vector2.ZERO, "life": 0.35, "max": 0.35, "c": col.lerp(BONE, 0.4), "s": 4, "rot": 0.0, "rs": 0.0})


func _pyro() -> void:
	for side in [0.06, 0.94]:
		var p := Vector2(size.x * side + randf_range(-30, 30), size.y + 10)
		var c := EMBER.lerp(Color("#ffe08a"), randf()) if best == "legend" else col.lerp(EMBER, randf() * 0.6)
		_add("flame", p, Vector2(randf_range(-40, 40), randf_range(-900, -560)), c, randf_range(0.6, 1.0), randf_range(14, 26))


func _tick_parts(dt: float) -> void:
	var keep: Array = []
	for q in parts:
		q.life -= dt
		if q.life <= 0.0:
			continue
		var g := 0.0
		match q.k:
			"leaf": g = 520.0; q.v *= 1.0 - 1.2 * dt
			"petal": g = 160.0; q.v *= 1.0 - 2.0 * dt
			"spark": g = 380.0
			"dust": g = -20.0; q.v *= 1.0 - 3.0 * dt; q.s += dt * 30.0
			"flame": g = 200.0; q.s *= 1.0 - 0.9 * dt
		q.v.y += g * dt
		q.p += q.v * dt
		q.rot += q.rs * dt
		keep.append(q)
	parts = keep


# --- drawing --------------------------------------------------------------

func _draw() -> void:
	var dim := clampf(age / 0.3, 0.0, 1.0)
	draw_rect(Rect2(-position, size), Color(INK, 0.96 * dim))
	var lit := phase in ["rip", "burst", "show"]
	if lit:
		_draw_rays(_focus() if phase != "rip" else _mouth(), 1.0)
	if phase == "rip" or (phase == "burst" and pk_alpha > 0.0):
		_draw_column()
	if phase == "show" or (phase == "burst" and RANK[best] >= 2):
		_draw_god()
	if pk_alpha > 0.0:
		_draw_packet(_pk_rect(), pk_alpha)
	if not strip.is_empty():
		_draw_strip()
	_draw_parts()
	_draw_texts()
	if flash > 0.0:
		draw_rect(Rect2(-position, size), Color(col.lerp(Color.WHITE, 0.5), 0.55 * flash))


func _draw_rays(c: Vector2, k: float) -> void:
	var n := 14
	var rr := maxf(size.x, size.y)
	for i in n:
		var a := age * 0.35 + TAU * i / n
		var w := 0.09
		var pts := PackedVector2Array([c, c + Vector2(cos(a - w), sin(a - w)) * rr, c + Vector2(cos(a + w), sin(a + w)) * rr])
		draw_colored_polygon(pts, Color(col, 0.09 * k))
	for i in 5:
		draw_circle(c, 220.0 - i * 38.0, Color(col, 0.05 + i * 0.03))


func _draw_column() -> void:
	var m := _mouth()
	var a := 1.0 if phase == "rip" else pk_alpha
	var w := _pk_size().x * (0.45 + 0.25 * sin(age * 30.0) * 0.1)
	for i in 4:
		var ww := w * (1.0 - i * 0.22)
		var pts := PackedVector2Array([m + Vector2(-ww * 0.35, 0), m + Vector2(ww * 0.35, 0), Vector2(m.x + ww, -20), Vector2(m.x - ww, -20)])
		draw_colored_polygon(pts, Color(col.lerp(Color.WHITE, i * 0.25), (0.18 + i * 0.12) * a))


func _draw_packet(r: Rect2, a: float) -> void:
	var tremble := Vector2.ZERO
	if phase == "ready" and RANK[best] >= 2:
		tremble = Vector2(sin(age * 47.0), cos(age * 39.0)) * (1.5 + RANK[best])
	r.position += tremble
	var ty := _tear_y(r)
	# shadow and glow
	draw_rect(Rect2(r.position + Vector2(10, 14), r.size), Color(0, 0, 0, 0.35 * a))
	var pulse := 0.5 + 0.5 * sin(age * 6.0)
	for i in 4:
		var g := 26.0 - i * 6.0
		draw_rect(r.grow(g * (0.6 + 0.4 * pulse)), Color(col, 0.06 * a * (1 + RANK[best] * 0.5)))
	# body below the tear line
	var body := Rect2(Vector2(r.position.x, ty), Vector2(r.size.x, r.end.y - ty))
	if _pk_tex != null:
		var ts := _pk_tex.get_size()
		draw_texture_rect_region(_pk_tex, body, Rect2(0, ts.y * _tear_f, ts.x, ts.y * (1.0 - _tear_f)), Color(1, 1, 1, a))
		if phase in ["drop", "ready"]:
			var lift2 := Vector2(tear * 10.0, -absf(tear) * 16.0)
			draw_texture_rect_region(_pk_tex, Rect2(r.position + lift2, Vector2(r.size.x, ty - r.position.y)), Rect2(0, 0, ts.x, ts.y * _tear_f), Color(1, 1, 1, a))
			var lw2: float = 5.0 + 4.0 * pulse + 40.0 * absf(tear) + 2.0 * RANK[best]
			draw_line(Vector2(r.position.x + 14, ty), Vector2(r.end.x - 14, ty), Color(col, 0.35 * a), lw2 * 2.2)
			draw_line(Vector2(r.position.x + 14, ty), Vector2(r.end.x - 14, ty), Color(col.lerp(Color.WHITE, 0.5), 0.9 * a), lw2 * 0.6)
		return
	draw_rect(body, Color(PEACH, a))
	# thorn border
	var inset := body.grow(-10)
	_thorn_line(inset.position, Vector2(inset.end.x, inset.position.y), a)
	_thorn_line(Vector2(inset.end.x, inset.position.y), inset.end, a)
	_thorn_line(inset.end, Vector2(inset.position.x, inset.end.y), a)
	_thorn_line(Vector2(inset.position.x, inset.end.y), inset.position, a)
	draw_rect(body, Color(INK, a), false, 4.0)
	# label
	var lab := Rect2(Vector2(r.position.x + r.size.x * 0.12, ty + r.size.y * 0.08), Vector2(r.size.x * 0.76, r.size.y * 0.56))
	draw_rect(lab, Color(LAV, a))
	draw_rect(lab, Color(INK, a), false, 3.0)
	var fs := int(r.size.x * 0.085)
	draw_string(_fa, Vector2(lab.position.x, lab.position.y + fs + 8), "GRIMGOR'S", HORIZONTAL_ALIGNMENT_CENTER, lab.size.x, fs, Color(INK, a))
	var big := int(r.size.x * 0.17)
	draw_string(_ft, Vector2(lab.position.x, lab.end.y - 14), "TEN-PACK" if multi else "SEEDS", HORIZONTAL_ALIGNMENT_CENTER, lab.size.x, int(big * (0.72 if multi else 1.0)), Color(INK, a))
	_skull(lab.get_center() + Vector2(0, -r.size.y * 0.01), r.size.x * 0.17, a)
	var small := int(r.size.x * 0.05)
	draw_string(_fa, Vector2(r.position.x, r.end.y - 22), "HANDS OFF  •  NET WT: SOME", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, small, Color(INK, 0.8 * a))
	# crimped top strip (lifts as you swipe)
	if phase in ["drop", "ready"]:
		var lift := Vector2(tear * 10.0, -absf(tear) * 16.0)
		_crimp(Rect2(r.position + lift, Vector2(r.size.x, ty - r.position.y)), a)
		# the light leaking from the tear line, in the true colour
		var lw: float = 5.0 + 4.0 * pulse + 40.0 * absf(tear) + 2.0 * RANK[best]
		draw_line(Vector2(r.position.x + 4, ty), Vector2(r.end.x - 4, ty), Color(col, 0.35 * a), lw * 2.2)
		draw_line(Vector2(r.position.x + 4, ty), Vector2(r.end.x - 4, ty), Color(col.lerp(Color.WHITE, 0.5), 0.9 * a), lw * 0.6)


func _crimp(r: Rect2, a: float) -> void:
	var dark := PEACH.darkened(0.16)
	var pts := PackedVector2Array()
	var teeth := 14
	pts.append(Vector2(r.position.x, r.end.y))
	for i in teeth + 1:
		var x := r.position.x + r.size.x * i / teeth
		pts.append(Vector2(x, r.position.y + (0.0 if i % 2 == 0 else 10.0)))
	pts.append(Vector2(r.end.x, r.end.y))
	draw_colored_polygon(pts, Color(dark, a))
	var k := r.position.x + 8.0
	while k < r.end.x - 4.0:
		draw_line(Vector2(k, r.position.y + 14), Vector2(k, r.end.y - 4), Color(INK, 0.25 * a), 2.0)
		k += 9.0
	pts.append(pts[0])
	draw_polyline(pts, Color(INK, a), 3.0)


func _draw_strip() -> void:
	var s: Dictionary = strip
	var xf := Transform2D(s.rot, s.p + Vector2(s.w, s.h) * 0.5)
	draw_set_transform_matrix(xf)
	if _pk_tex != null:
		var ts := _pk_tex.get_size()
		draw_texture_rect_region(_pk_tex, Rect2(-Vector2(s.w, s.h) * 0.5, Vector2(s.w, s.h)), Rect2(0, 0, ts.x, ts.y * _tear_f))
	else:
		_crimp(Rect2(-Vector2(s.w, s.h) * 0.5, Vector2(s.w, s.h)), 1.0)
	draw_set_transform_matrix(Transform2D())


func _thorn_line(a: Vector2, b: Vector2, al: float) -> void:
	var d := b - a
	var n := int(d.length() / 22.0)
	var nrm := d.normalized().orthogonal()
	draw_line(a, b, Color(INK, 0.7 * al), 2.0)
	for i in n:
		var p := a + d * (i + 0.5) / n
		draw_colored_polygon(PackedVector2Array([p - d.normalized() * 4, p + d.normalized() * 4, p + nrm * 7]), Color(INK, 0.7 * al))


func _skull(c: Vector2, rr: float, a: float) -> void:
	# goat skull: the Skulled Ones' mark
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 12:
			var t := i / 11.0
			var ang := lerpf(-PI * 0.5, PI * 0.9, t)
			var rad := rr * (0.55 + 0.45 * t)
			pts.append(c + Vector2(s * (rr * 0.45 + cos(ang) * rad * 0.6 + t * rr * 0.5), -rr * 0.55 + sin(ang) * rad * 0.5 - t * rr * 0.2))
		draw_polyline(pts, Color(INK, a), rr * 0.2)
	draw_circle(c, rr * 0.62, Color(BONE, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-rr * 0.42, rr * 0.2), c + Vector2(rr * 0.42, rr * 0.2), c + Vector2(rr * 0.2, rr * 0.95), c + Vector2(-rr * 0.2, rr * 0.95)]), Color(BONE, a))
	for s in [-1.0, 1.0]:
		draw_circle(c + Vector2(s * rr * 0.26, -rr * 0.02), rr * 0.17, Color(INK, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, rr * 0.25), c + Vector2(-rr * 0.07, rr * 0.42), c + Vector2(rr * 0.07, rr * 0.42)]), Color(INK, a))


func _draw_parts() -> void:
	for q in parts:
		var f: float = q.life / q.max
		var c: Color = q.c
		c.a *= minf(1.0, f * 2.0)
		match q.k:
			"leaf", "petal":
				var s: float = q.s
				var u := Vector2(cos(q.rot), sin(q.rot))
				var v := u.orthogonal() * (0.45 if q.k == "leaf" else 0.7)
				draw_colored_polygon(PackedVector2Array([q.p + u * s, q.p + v * s, q.p - u * s, q.p - v * s]), c)
			"spark":
				draw_line(q.p, q.p - q.v * 0.03, c, q.s)
			"bolt":
				draw_polyline(q.pts, Color(c, c.a * 0.4), 10.0)
				draw_polyline(q.pts, c, 3.0)
			"dust":
				draw_circle(q.p, q.s, c)
			"flame":
				var s: float = q.s
				draw_colored_polygon(PackedVector2Array([q.p + Vector2(0, -s * 1.8), q.p + Vector2(s * 0.6, 0), q.p + Vector2(0, s * 0.5), q.p + Vector2(-s * 0.6, 0)]), c)


func _draw_god() -> void:
	# A God of Destruction leans in from the right edge. Huge, horned, delighted.
	var k := god if phase == "show" else 0.0
	if k <= 0.0:
		return
	var e := 1.0 - pow(1.0 - k, 3.0)
	if _god_tex != null:
		_draw_god_painted(e, k)
		return
	var rr := minf(size.x * 0.24, size.y * 0.2)
	var c := Vector2(size.x + rr * 1.1 - e * rr * 1.8, size.y - rr * 0.5)
	var body := Color("#2b1d36")
	# shoulders
	draw_circle(c + Vector2(rr * 0.4, rr * 1.5), rr * 1.3, body)
	# horns: long, curling back
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 16:
			var t := i / 15.0
			var ang := lerpf(PI * 1.1, PI * 2.3, t) if s < 0 else lerpf(-0.1, -1.3, t)
			var base := c + Vector2(s * rr * 0.55, -rr * 0.6)
			pts.append(base + Vector2(cos(ang) * rr * (0.4 + t * 0.9) * (1 if s > 0 else 1), sin(ang) * rr * (0.4 + t * 0.9)) + Vector2(s * t * rr * 0.6, -t * rr * 0.4))
		draw_polyline(pts, body, rr * 0.28)
		draw_polyline(pts, Color(col, 0.35), rr * 0.05)
	draw_circle(c, rr, body)
	draw_rect(Rect2(c + Vector2(-rr * 0.55, 0), Vector2(rr * 1.1, rr * 0.95)), body)
	# eyes: glow in the pull's colour
	var blink := 1.0 if fmod(age, 3.1) > 0.12 else 0.15
	for s in [-1.0, 1.0]:
		var ep := c + Vector2(s * rr * 0.36, -rr * 0.05)
		for i in 4:
			draw_circle(ep, rr * (0.32 - i * 0.06), Color(col, 0.18 + i * 0.15))
		draw_rect(Rect2(ep - Vector2(rr * 0.14, rr * 0.05 * blink), Vector2(rr * 0.28, rr * 0.1 * blink)), Color.WHITE)
	# a grin
	draw_arc(c + Vector2(0, rr * 0.35), rr * 0.35, 0.3, PI - 0.3, 12, Color(col, 0.8), 4.0)
	# the bubble
	if k >= 1.0:
		var fs := int(maxf(20.0, rr * 0.2))
		var tw := _fa.get_string_size(god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var bp := Vector2(maxf(30.0, c.x - rr * 1.25 - tw), c.y - rr * 0.75)
		var br := Rect2(bp - Vector2(16, fs + 10), Vector2(tw + 32, fs + 26))
		draw_rect(br, BONE)
		draw_rect(br, INK, false, 3.0)
		draw_colored_polygon(PackedVector2Array([br.end - Vector2(30, 0), br.end - Vector2(8, 0), br.end + Vector2(18, 26)]), BONE)
		draw_string(_fa, bp, god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)


func _draw_texts() -> void:
	var w := size.x
	if phase == "ready":
		var r := _pk_rect()
		var y := r.end.y + 56.0
		var a := 0.6 + 0.4 * sin(age * 5.0)
		draw_string_outline(_ft, Vector2(0, y), "SWIPE TO RIP", HORIZONTAL_ALIGNMENT_CENTER, w, 34, 8, Color(INK, a))
		draw_string(_ft, Vector2(0, y), "SWIPE TO RIP", HORIZONTAL_ALIGNMENT_CENTER, w, 34, Color(col.lerp(BONE, 0.3), a))
		var ax := w * 0.5 + sin(age * 4.0) * r.size.x * 0.32
		var ay := _tear_y(r) - 26.0
		draw_colored_polygon(PackedVector2Array([Vector2(ax + 18, ay), Vector2(ax - 6, ay - 14), Vector2(ax - 6, ay + 14)]), Color(BONE, a))
		draw_string(_fa, Vector2(0, y + 34), "or tap", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(BONE, 0.6))
	if phase == "show" or (phase == "burst" and spawned >= order.size()):
		var b: Dictionary = banner_r
		var cs := _card_size()
		var base_y := (_slot(order.size() - 1, order.size()).y + cs.y + 40.0) if multi else (_focus().y + maxf(cs.y * 0.5, art_half) + 44.0)
		if multi:
			base_y = _slot(order.size() - 1, order.size()).y + cs.y * 1.12 + 44.0
		var bc: Color = panel._rcol(b.rarity)
		var nm := str(b.name).to_upper()
		var fs := 30 if not multi else 24
		draw_string_outline(_ft, Vector2(0, base_y), nm, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 8, INK)
		draw_string(_ft, Vector2(0, base_y), nm, HORIZONTAL_ALIGNMENT_CENTER, w, fs, bc.lerp(BONE, 0.2))
		_stars(Vector2(w * 0.5, base_y + 30), STARS[b.rarity], bc, b.rarity == "legend")
		if b.get("new", false):
			draw_string(_fa, Vector2(0, base_y + 78), "NEW", HORIZONTAL_ALIGNMENT_CENTER, w, 20, MINT)
		# the shout
		var sy := (_slot(0, order.size()).y - 34.0) if multi else (_focus().y - maxf(cs.y * 0.5, art_half * 0.6) - 30.0)
		var sz := 22
		var t := line
		var tw := minf(w - 60.0, _fa.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + 36.0)
		var br := Rect2(Vector2(w * 0.5 - tw * 0.5, sy - sz - 12), Vector2(tw, sz + 26))
		var pop := clampf(pt * 6.0, 0.0, 1.0) if phase == "show" else 0.0
		if pop > 0.0:
			draw_rect(br, Color(BONE, pop))
			draw_rect(br, Color(INK, pop), false, 3.0)
			draw_string(_fa, Vector2(br.position.x, sy), t, HORIZONTAL_ALIGNMENT_CENTER, br.size.x, sz, Color(INK, pop))
		if phase == "show" and pt > 0.6:
			var a := 0.55 + 0.45 * sin(age * 4.0)
			draw_string(_fa, Vector2(0, size.y - 40), "tap to continue", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(BONE, a))


func _stars(c: Vector2, n: int, color: Color, legend: bool) -> void:
	var gap := 40.0
	var x0 := c.x - (n - 1) * gap * 0.5
	for i in n:
		var p := Vector2(x0 + i * gap, c.y)
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI * 0.5 + k * PI / 5.0
			var rad := 16.0 if k % 2 == 0 else 7.0
			pts.append(p + Vector2(cos(a), sin(a)) * rad)
		var pop := clampf((pt - i * 0.08) * 6.0, 0.0, 1.0) if phase == "show" else 1.0
		if pop <= 0.0:
			continue
		var big := PackedVector2Array()
		for q in pts:
			big.append(p + (q - p) * (1.0 + 0.35 * pop) * pop)
		draw_colored_polygon(big, INK)
		var sm := PackedVector2Array()
		for q in pts:
			sm.append(p + (q - p) * pop)
		draw_colored_polygon(sm, Color.WHITE if legend else color)


## The painted God of Destruction (art desk, CG-026): leans in from the right edge, eyes glow in the
## pull's colour, and says something kind. The Gods of Destruction are metal fans.
func _draw_god_painted(e: float, k: float) -> void:
	var gs := minf(size.x * 0.78, size.y * 0.5)
	var p := Vector2(size.x - gs * (0.2 + 0.72 * e), size.y - gs * 0.84)
	var r := Rect2(p, Vector2(gs, gs))
	draw_texture_rect(_god_tex, r, false)
	if _god_eyes != null:
		var pulse := 0.65 + 0.35 * sin(age * 5.0)
		draw_texture_rect(_god_eyes, r, false, Color(col, pulse))
		draw_texture_rect(_god_eyes, r.grow(3), false, Color(col.lerp(Color.WHITE, 0.4), 0.35 * pulse))
	if k >= 1.0:
		var fs := int(maxf(20.0, gs * 0.05))
		var tw := _fa.get_string_size(god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var bp := Vector2(maxf(30.0, p.x + gs * 0.05 - tw), p.y + gs * 0.42)
		var br := Rect2(bp - Vector2(16, fs + 10), Vector2(tw + 32, fs + 26))
		draw_rect(br, BONE)
		draw_rect(br, INK, false, 3.0)
		draw_colored_polygon(PackedVector2Array([br.end - Vector2(30, 0), br.end - Vector2(8, 0), br.end + Vector2(18, 26)]), BONE)
		draw_string(_fa, bp, god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
