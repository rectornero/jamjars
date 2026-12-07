extends Control
## Draws one room in pixel art and animates the last turn. All art comes from pix.gd (code-drawn).

const PX := preload("res://scripts/pix.gd")

signal cell_clicked(cell: Vector2i)

var b                      # rules.gd board
var tile := 64
var origin := Vector2.ZERO
var look := {"plate": "default", "cape": "default", "horns": "default"}
var show_fear := true
var reduce_motion := false
var high_contrast := false

var _hero_from := Vector2.ZERO
var _small_from := {}      # id -> Vector2 (grid)
var _anim := 1.0           # 0..1
var _anim_len := 0.12
var _time := 0.0
var _shake := 0.0
var _flash := {}           # Vector2i -> seconds left (refusal flash on a tile)
var _pops: Array = []      # [{pos: Vector2, text, t}]
var _parts: Array = []     # particles in screen pixels: {p, v, life, max, col, sz, kind}
var _squash := 0.0
var _won_t := -1.0


func set_board(nb) -> void:
	b = nb
	_fit()
	_hero_from = Vector2(b.hero)
	_small_from.clear()
	_anim = 1.0
	_flash.clear()
	_pops.clear()
	_parts.clear()
	_won_t = -1.0
	queue_redraw()


func _fit() -> void:
	if b == null:
		return
	var avail := size
	tile = 16 * clampi(int(floor(minf(avail.x / (b.w * 16.0), avail.y / (b.h * 16.0)))), 1, 5)
	origin = ((avail - Vector2(b.w, b.h) * tile) / 2.0).floor()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit()


func _gui_input(e: InputEvent) -> void:
	if b == null:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var g: Vector2 = ((e.position - origin) / float(tile)).floor()
		cell_clicked.emit(Vector2i(int(g.x), int(g.y)))
		accept_event()


func before_step() -> void:
	## Call just before rules.step(): remembers where everything was so the turn can be animated.
	_hero_from = _disp_hero()
	_small_from.clear()
	for m in b.smalls:
		_small_from[m.id] = Vector2(m.pos)


func after_step(events: Array) -> void:
	_anim = 0.0
	_anim_len = 0.12
	for e in events:
		match e.type:
			"move":
				_squash = 1.0
			"push":
				var c := _center(Vector2(e.to))
				_burst(c + Vector2(0, tile * 0.4), 8, Color("#c9bcd6"), 60.0, "dust")
			"lamp":
				if e.lit:
					_burst(_center(Vector2(e.at)) - Vector2(0, tile * 0.25), 14, Color("#ffd86b"), 120.0, "spark")
			"won":
				_won_t = 0.0
				_burst(_center(Vector2(b.exit_pos)), 60, Color("#ff9a3c"), 320.0, "confetti")
			"panic":
				_anim_len = 0.28
				_burst(_center(Vector2(e.path[0])) - Vector2(0, tile * 0.3), 10, Color("#9ec9ff"), 160.0, "sweat")
				_shake = 0.35
				_pop(Vector2(b.hero), "EEK!")
			"refuse":
				_flash[e.at] = 0.5
				for m in e.why:
					_flash[m.pos] = 0.5
			"frozen":
				_shake = 0.6
				_pop(Vector2(b.hero), "...!!")
			"jarred":
				_pop(Vector2(e.at), "Jarred.")
				_burst(_center(Vector2(e.at)) - Vector2(0, tile * 0.3), 16, Color("#ff7eb6"), 150.0, "spark")
			"cover":
				_pop(Vector2(e.at), "Out of sight.")
	if reduce_motion:
		_anim = 1.0
		_shake = 0.0
		_squash = 0.0
		_parts = _parts.filter(func(q): return q.kind == "confetti").slice(0, 12)


func _center(g: Vector2) -> Vector2:
	return _cell(g) + Vector2(tile, tile) * 0.5


func _burst(at: Vector2, n: int, col: Color, speed: float, kind: String) -> void:
	var palette := [Color("#ff9a3c"), Color("#bfe3c8"), Color("#c9a6dc"), Color("#ffd86b"), Color("#c2243b"), Color("#7b3fe4")]
	for i in n:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a)) * speed * randf_range(0.3, 1.0)
		if kind == "dust":
			v.y = -absf(v.y) * 0.3
		if kind in ["confetti", "sweat"]:
			v.y -= speed * 0.6
		var life := randf_range(0.4, 0.8) if kind != "confetti" else randf_range(1.0, 1.8)
		_parts.append({"p": at, "v": v, "life": life, "max": life, "kind": kind,
			"col": palette[i % palette.size()] if kind == "confetti" else col, "sz": tile / 16.0 * (2.0 if kind != "dust" else 3.0)})


func _pop(at: Vector2, text: String) -> void:
	_pops.append({"pos": at, "text": text, "t": 1.2})


func _process(delta: float) -> void:
	_time += delta
	if _anim < 1.0:
		_anim = minf(1.0, _anim + delta / _anim_len)
	_shake = maxf(0.0, _shake - delta)
	for k in _flash.keys():
		_flash[k] -= delta
		if _flash[k] <= 0:
			_flash.erase(k)
	for p in _pops:
		p.t -= delta
	_squash = maxf(0.0, _squash - delta * 8.0)
	if _won_t >= 0:
		_won_t += delta
	for q in _parts:
		q.life -= delta
		q.p += q.v * delta
		if q.kind in ["confetti", "sweat"]:
			q.v.y += 520.0 * delta
		else:
			q.v *= 0.9
	_parts = _parts.filter(func(q): return q.life > 0)
	_pops = _pops.filter(func(p): return p.t > 0)
	queue_redraw()


func _disp_hero() -> Vector2:
	if b == null:
		return Vector2.ZERO
	return _hero_from.lerp(Vector2(b.hero), _ease(_anim))


func _ease(x: float) -> float:
	return 1.0 - pow(1.0 - x, 3.0)


func _cell(p: Vector2) -> Vector2:
	return origin + p * tile


func _draw() -> void:
	if b == null:
		return
	var font := get_theme_default_font()
	var sh := Vector2.ZERO
	if _shake > 0 and not reduce_motion:
		sh = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 6.0 * _shake
	draw_set_transform(sh)
	var px := tile / 16.0
	# floor and walls
	for y in b.h:
		for x in b.w:
			var p := Vector2i(x, y)
			var r := Rect2(_cell(Vector2(p)), Vector2(tile, tile))
			if b.walls.has(p):
				if _is_void(p):
					continue
				_wall(r, p, px)
			else:
				var c := Color("#e9dcf2") if (x + y) % 2 == 0 else Color("#e2d2ee")
				if high_contrast:
					c = Color("#f3e8f7")
				draw_rect(r, c)
				if (x * 7 + y * 13) % 5 == 0:
					draw_rect(Rect2(r.position + Vector2(5, 9) * px, Vector2(2, 1) * px), Color("#d3c0e3"))
				if (x * 3 + y * 11) % 7 == 0:
					draw_rect(Rect2(r.position + Vector2(11, 4) * px, Vector2(1, 1) * px), Color("#d3c0e3"))
	# Wellbreaker's Night: darkness over every square no lamp reaches
	if b.dark:
		for y in b.h:
			for x in b.w:
				var q := Vector2i(x, y)
				if not b.is_wall(q) and not b.lit(q):
					draw_rect(Rect2(_cell(Vector2(q)), Vector2(tile, tile)), Color(0.08, 0.04, 0.14, 0.55))
	# fear zones
	if show_fear and not b.dark:
		for m in b.smalls:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q: Vector2i = m.pos + Vector2i(dx, dy)
					if b.is_wall(q):
						continue
					_hatch(Rect2(_cell(Vector2(q)), Vector2(tile, tile)), px)
	for k in _flash:
		draw_rect(Rect2(_cell(Vector2(k)), Vector2(tile, tile)), Color(0.76, 0.14, 0.23, 0.45 * _flash[k] / 0.5))
	# exit
	draw_texture_rect(PX.tex(PX.EXIT), Rect2(_cell(Vector2(b.exit_pos)), Vector2(tile, tile)), false)
	# objects
	for p in b.lamps:
		var r := Rect2(_cell(Vector2(p)), Vector2(tile, tile))
		if b.lamps[p]:
			var glow := 0.18 + 0.04 * sin(_time * 3.0)
			draw_circle(r.get_center() + Vector2(0, -4 * px), tile * 0.9, Color(1, 0.85, 0.42, glow))
		draw_texture_rect(PX.tex(PX.LAMP_ON if b.lamps[p] else PX.LAMP_OFF), r, false)
	for p in b.crates:
		var r := Rect2(_cell(Vector2(p)), Vector2(tile, tile))
		draw_texture_rect(PX.tex(PX.CRATE), r, false)
		if b.crates[p] != "":
			draw_string(font, r.position + Vector2(tile - 9 * px, 6 * px), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, int(5 * px), Color("#f3e8f7"))
	for p in b.jars:
		var r := Rect2(_cell(Vector2(p)), Vector2(tile, tile))
		if b.jars[p] != "":
			draw_texture_rect(PX.tex(PX.SMALL[b.jars[p]]), Rect2(r.position + Vector2(0, 1 * px), r.size), false)
		draw_texture_rect(PX.tex(PX.JAR), r, false, Color(1, 1, 1, 0.85))
	# small things (they bob, because they are alive and that is the problem)
	for m in b.smalls:
		var gp := Vector2(m.pos)
		if _small_from.has(m.id):
			gp = (_small_from[m.id] as Vector2).lerp(gp, _ease(_anim))
		var bob: float = 0.0 if reduce_motion else round(sin(_time * 4.0 + m.id) * 0.6) * px
		var r := Rect2(_cell(gp) + Vector2(0, bob), Vector2(tile, tile))
		var frame: Array = PX.SMALL[m.kind]
		if PX.SMALL_B.has(m.kind) and not reduce_motion and int(_time * (8.0 if m.kind == "moth" else 4.0) + m.id) % 2 == 1:
			frame = PX.SMALL_B[m.kind]
		draw_texture_rect(PX.tex(frame), r, false)
		if m.kind in ["ant", "ladybug", "moth"]:
			draw_arc(r.get_center() + Vector2(0, 1.5 * px), 3.5 * px, 0, TAU, 16, Color(0.76, 0.14, 0.23, 0.35), 1.0 * px)
	# Hornwall
	var hp := _disp_hero()
	var dread: int = b.dread(b.hero)
	var scared: bool = dread <= 2 or b.state == "frozen" or _anim < 1.0 and _anim_len > 0.2
	var jitter := Vector2.ZERO
	if not reduce_motion:
		if dread <= 2 or b.state == "frozen":
			jitter = Vector2(round(sin(_time * 40.0)) * px * (0.5 if dread == 2 else 1.0), 0)
		else:
			jitter = Vector2(0, round(sin(_time * 2.5)) * px * 0.5)
	var sq := 0.0 if reduce_motion else _squash * 0.12
	var hr := Rect2(_cell(hp) + jitter + Vector2(tile * sq * 0.5, tile * sq), Vector2(tile * (1.0 - sq), tile * (1.0 - sq)))
	draw_rect(Rect2(hr.position + Vector2(3 * px, 15 * px), Vector2(10 * px, 1 * px)), Color(0.11, 0.06, 0.14, 0.25))
	var tex: Texture2D = PX.cast("wellbreaker", "ember", "grey", "notched") if b.dark else PX.hero(scared, look.plate, look.cape, look.horns)
	if b.facing.x < 0:
		draw_texture_rect(tex, Rect2(hr.position + Vector2(tile, 0), Vector2(-tile, tile)), false)
	else:
		draw_texture_rect(tex, hr, false)
	if scared:
		var sw := Vector2(0, fmod(_time * 6.0, 3.0) * px) if not reduce_motion else Vector2.ZERO
		draw_texture_rect(PX.tex(PX.SWEAT), Rect2(hr.position + sw, hr.size), false)
	# ladybugs like him. That is worse.
	if not reduce_motion:
		for m in b.smalls:
			if m.kind == "ladybug" and b.dread(b.hero) <= 4:
				var ph := fmod(_time * 0.8 + m.id * 0.37, 1.0)
				var hp2 := _cell(Vector2(m.pos)) + Vector2(tile * 0.55, tile * (0.35 - ph * 0.4))
				_heart(hp2, px * 0.6, Color(1, 0.49, 0.71, 1.0 - ph))
	for q in _parts:
		var al: float = clampf(q.life / q.max * 1.5, 0.0, 1.0)
		var c: Color = q.col
		c.a = al
		var sz: float = q.sz
		if q.kind == "confetti":
			draw_rect(Rect2(q.p, Vector2(sz, sz * 1.6)), c)
		else:
			draw_rect(Rect2(q.p - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), c)
	if _won_t >= 0 and not reduce_motion:
		var r := tile * (0.5 + _won_t * 6.0)
		draw_arc(_center(Vector2(b.exit_pos)), r, 0, TAU, 48, Color(1, 0.85, 0.42, maxf(0.0, 0.6 - _won_t)), px * 2)
	# pop words
	for p in _pops:
		var at: Vector2 = _cell(p.pos) + Vector2(tile * 0.5, -6 - (1.2 - p.t) * 18.0)
		var fs := int(maxf(14.0, 4.5 * px))
		var wdt := font.get_string_size(p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(font, at - Vector2(wdt / 2, 0), p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color("#1d1024"))
		draw_string(font, at - Vector2(wdt / 2, 0), p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#f7e3d7"))
	draw_set_transform(Vector2.ZERO)
	if b.state == "frozen":
		var band := Rect2(0, size.y * 0.5 - 40, size.x, 80)
		draw_rect(band, Color(0.11, 0.05, 0.14, 0.85))
		var msg := "FROZEN STIFF  ·  Z to take it back  ·  R to start again"
		var fs := 30
		var wd := font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, Vector2((size.x - wd) / 2, size.y * 0.5 + 10), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#9ec9ff"))


func _heart(at: Vector2, s: float, c: Color) -> void:
	for pt in [Vector2(-1, -1), Vector2(1, -1), Vector2(-2, 0), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(2, 0), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(0, 2)]:
		draw_rect(Rect2(at + pt * s * 2, Vector2(s * 2, s * 2)), c)


func _is_void(p: Vector2i) -> bool:
	## A wall cell with no floor next to it is void (not drawn).
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var q := p + Vector2i(dx, dy)
			if q.x >= 0 and q.y >= 0 and q.x < b.w and q.y < b.h and not b.walls.has(q):
				return false
	return true


func _wall(r: Rect2, p: Vector2i, px: float) -> void:
	draw_rect(r, Color("#5a4466"))
	var mortar := Color("#3e2d4a")
	var top := Color("#7a6288")
	for row in 4:
		var y := r.position.y + row * 4 * px
		draw_rect(Rect2(r.position.x, y, tile, px), mortar)
		var off := (8 if (row + p.y) % 2 == 0 else 0) * px
		for bx in [0.0, 8.0]:
			var x := r.position.x + fmod(bx * px + off, float(tile))
			draw_rect(Rect2(x, y, px, 4 * px), mortar)
		draw_rect(Rect2(r.position.x, y + px, tile, px * 0.999), Color(top, 0.25))
	if not b.walls.has(p + Vector2i(0, 1)):
		draw_rect(Rect2(r.position.x, r.end.y - 2 * px, tile, 2 * px), Color("#1d1024"))


func _hatch(r: Rect2, px: float) -> void:
	draw_rect(r, Color(0.76, 0.14, 0.23, 0.08))
	var c := Color(0.76, 0.14, 0.23, 0.22 if not high_contrast else 0.45)
	for i in range(0, 16, 4):
		draw_line(r.position + Vector2(i, 0) * px, r.position + Vector2(0, i) * px, c, px * 0.6)
		draw_line(r.position + Vector2(16, i) * px, r.position + Vector2(i, 16) * px, c, px * 0.6)
