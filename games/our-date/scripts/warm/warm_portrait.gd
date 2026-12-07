extends Control
## Warm, alive character portrait: breathing, cursor lean, shy glance, blush overlay.
## Draws the figure itself in _draw so it can be offset and tilted. Clicks pass through.

signal noticed

# Face centre (roughly the nose) per character, normalized texture coords (0..1),
# measured from the 458x998 neutral figures.
const FACE := {
	"wilhelm": Vector2(0.4454, 0.1092),
	"martin": Vector2(0.4913, 0.1764),
	"matilda": Vector2(0.5022, 0.1222),
	"aria": Vector2(0.4825, 0.1453),
	"clem": Vector2(0.4585, 0.2956),
	"delia": Vector2(0.4803, 0.2625),
	"charlotte": Vector2(0.5000, 0.1503),
	"mara": Vector2(0.5, 0.1002),
}
# Per-mood overrides (some moods are framed or posed differently).
const FACE_MOOD := {
	"wilhelm_bright": Vector2(0.4760, 0.1082),
	"wilhelm_flustered": Vector2(0.4956, 0.1413),
	"wilhelm_dozing": Vector2(0.4694, 0.1202),
	"martin_bright": Vector2(0.4651, 0.1202),
	"martin_flustered": Vector2(0.4694, 0.1653),
	"martin_dozing": Vector2(0.4760, 0.1834),
	"matilda_bright": Vector2(0.6354, 0.1162),
	"matilda_flustered": Vector2(0.5109, 0.1222),
	"matilda_dozing": Vector2(0.5066, 0.1273),
	"aria_bright": Vector2(0.4978, 0.1323),
	"aria_flustered": Vector2(0.4563, 0.1693),
	"aria_dozing": Vector2(0.4738, 0.1293),
	"clem_flustered": Vector2(0.4476, 0.3006),
	"delia_flustered": Vector2(0.4782, 0.2675),
	"charlotte_dozing": Vector2(0.5131, 0.1523),
	"mara_dozing": Vector2(0.5227, 0.1011),
}
# Cheek offset from the face centre and cheek ellipse radii, in units of figure height.
const CHEEK_OFFSET := Vector2(0.020, 0.007)
const CHEEK_RADIUS := Vector2(0.012, 0.0065)
const FLUSH_RADIUS := Vector2(0.040, 0.030)

const ROSE := Color("#e46b8a")
const BLUSH := Color("#ff8fa3")
const LAMP := Color("#ffd9a0")
const AMBER := Color("#f2a65a")
const GOLD := Color("#e8b45a")
const PAPER := Color("#f5e9d4")

var _tex: Texture2D
var _prev_tex: Texture2D
var _fade := 1.0
var _id := ""
var _face := Vector2(0.5, 0.15)
var _reduced := false

var _blush := 0.0          # tweened base blush
var _shy := 0.0            # temporary extra blush from being noticed / flustered
var _t := 0.0
var _lean := Vector2.ZERO  # smoothed px offset
var _lean_tilt := 0.0      # smoothed degrees
var _hop := 0.0            # px, negative = up
var _squash := Vector2.ONE
var _react_tilt := 0.0     # degrees
var _glance := 0.0         # degrees
var _dozing := false
var _sway := 0.0           # 0..1 amount of dozing sway
var _hover := 0.0
var _last_notice := -100.0
var _particles: Array = [] # {p, v, life, max, kind, size}
var _spawn_acc := 0.0
var _blush_tw: Tween
var _react_tw: Tween
var _glance_tw: Tween
var _soft: GradientTexture2D
var _xf := Transform2D.IDENTITY
var _face_local := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.55, Color(1, 1, 1, 0.45))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	_soft.width = 64
	_soft.height = 64


func setup(tex: Texture2D, id: String, reduced: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_id = id
	_reduced = reduced
	_tex = tex
	_prev_tex = null
	_fade = 1.0
	_update_face()
	queue_redraw()


func set_texture(tex: Texture2D) -> void:
	if tex == _tex:
		return
	_prev_tex = _tex
	_tex = tex
	_update_face()
	if _reduced or _prev_tex == null:
		_fade = 1.0
		_prev_tex = null
	else:
		_fade = 0.0
		var tw := create_tween()
		tw.tween_property(self, "_fade", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func(): _prev_tex = null)
	queue_redraw()


func set_blush(level: float) -> void:
	level = clampf(level, 0.0, 1.0)
	if _blush_tw:
		_blush_tw.kill()
	if _reduced or not is_inside_tree():
		_blush = level
		queue_redraw()
		return
	_blush_tw = create_tween()
	_blush_tw.tween_property(self, "_blush", level, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func react(kind: String) -> void:
	_dozing = kind == "dozing"
	if _react_tw:
		_react_tw.kill()
	if kind == "flustered":
		_bump_shy(0.12)
	if _reduced:
		_hop = 0.0
		_squash = Vector2.ONE
		_react_tilt = 0.0
		return
	_react_tw = create_tween()
	match kind:
		"bright":
			_react_tw.tween_property(self, "_squash", Vector2(1.02, 0.975), 0.08)
			_react_tw.tween_property(self, "_hop", -16.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_react_tw.parallel().tween_property(self, "_squash", Vector2(0.99, 1.015), 0.16)
			_react_tw.tween_property(self, "_hop", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_react_tw.parallel().tween_property(self, "_squash", Vector2(1.015, 0.985), 0.2)
			_react_tw.tween_property(self, "_squash", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"flustered":
			var away := -signf(_mouse_dir().x) if absf(_mouse_dir().x) > 1.0 else 1.0
			_react_tw.set_parallel(true)
			_react_tw.tween_property(self, "_squash", Vector2(0.975, 0.97), 0.18).set_trans(Tween.TRANS_SINE)
			_react_tw.tween_property(self, "_react_tilt", 2.6 * away, 0.22).set_trans(Tween.TRANS_SINE)
			_react_tw.tween_property(self, "_hop", 4.0, 0.18)
			_react_tw.chain().tween_interval(0.6)
			_react_tw.chain().set_parallel(true)
			_react_tw.tween_property(self, "_squash", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)
			_react_tw.tween_property(self, "_react_tilt", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
			_react_tw.tween_property(self, "_hop", 0.0, 0.9)
		_:
			_react_tw.set_parallel(true)
			_react_tw.tween_property(self, "_squash", Vector2.ONE, 0.4)
			_react_tw.tween_property(self, "_react_tilt", 0.0, 0.5)
			_react_tw.tween_property(self, "_hop", 0.0, 0.4)


func _update_face() -> void:
	var key := ""
	if _tex and _tex.resource_path != "":
		key = _tex.resource_path.get_file().get_basename()
	if FACE_MOOD.has(key):
		_face = FACE_MOOD[key]
	elif FACE.has(_id):
		_face = FACE[_id]


func _bump_shy(amount: float) -> void:
	_shy = minf(_shy + amount, 0.35)


func _mouse_dir() -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	return get_global_mouse_position() - get_global_transform() * (_xf * _face_local)


func _process(delta: float) -> void:
	_t += delta
	_shy = move_toward(_shy, 0.0, delta * 0.035)
	_sway = move_toward(_sway, 1.0 if _dozing else 0.0, delta * 0.6)
	var visible_now := is_visible_in_tree()
	# Cursor lean and shy glance.
	var target_lean := Vector2.ZERO
	var target_tilt := 0.0
	if visible_now:
		var local_mouse := get_local_mouse_position()
		var face_pt := _xf * _face_local
		var d := local_mouse - face_pt
		var inside := Rect2(Vector2(-200, -200), size + Vector2(400, 400)).has_point(local_mouse)
		if inside and not _reduced:
			target_lean = Vector2(clampf(d.x / 420.0, -1.0, 1.0) * 10.0, clampf(d.y / 600.0, -1.0, 1.0) * 4.0)
			target_tilt = clampf(d.x / 420.0, -1.0, 1.0) * 1.5
		var near := d.length() < maxf(70.0, size.y * 0.11)
		_hover = _hover + delta if near else 0.0
		if _hover > 1.2 and _t - _last_notice > 6.0:
			_last_notice = _t
			_hover = 0.0
			_bump_shy(0.15)
			if not _reduced:
				_glance_away(-signf(d.x) if absf(d.x) > 2.0 else 1.0)
			noticed.emit()
	var k := 1.0 - exp(-delta * 3.0)
	_lean = _lean.lerp(target_lean, k)
	_lean_tilt = lerpf(_lean_tilt, target_tilt, k)
	_update_particles(delta)
	queue_redraw()


func _glance_away(dir: float) -> void:
	if _glance_tw:
		_glance_tw.kill()
	_glance_tw = create_tween()
	_glance_tw.tween_property(self, "_glance", 2.4 * dir, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_glance_tw.tween_interval(1.1)
	_glance_tw.tween_property(self, "_glance", 0.0, 1.2).set_trans(Tween.TRANS_SINE)


func _level() -> float:
	return clampf(_blush + _shy, 0.0, 1.0)


func _update_particles(delta: float) -> void:
	var lvl := _level()
	if not _reduced and lvl > 0.6 and is_visible_in_tree():
		_spawn_acc += delta * lerpf(0.8, 3.2, (lvl - 0.6) / 0.4)
		while _spawn_acc >= 1.0:
			_spawn_acc -= 1.0
			var fh := _fig_size().y
			var side := 1.0 if randf() < 0.5 else -1.0
			var p := _xf * (_face_local + Vector2(side * fh * randf_range(0.04, 0.075), fh * randf_range(-0.03, 0.02)))
			var life := randf_range(1.4, 2.2)
			_particles.append({"p": p, "v": Vector2(side * randf_range(2, 9), randf_range(-26, -16)),
				"life": life, "max": life, "kind": 0 if randf() < 0.65 else 1, "size": randf_range(5.0, 8.5),
				"ph": randf() * TAU})
	for i in range(_particles.size() - 1, -1, -1):
		var q: Dictionary = _particles[i]
		q.life -= delta
		if q.life <= 0.0:
			_particles.remove_at(i)
			continue
		q.p += q.v * delta + Vector2(sin(_t * 3.0 + q.ph) * 6.0 * delta, 0)


func _fig_size() -> Vector2:
	if _tex == null:
		return Vector2(size.y * 0.46, size.y)
	var ts := _tex.get_size()
	var s := minf(size.x / ts.x, size.y / ts.y)
	return ts * s


func _draw() -> void:
	if _tex == null:
		return
	var fs := _fig_size()
	var breath := 0.0 if _reduced else (sin(_t * TAU / 4.0) * 0.5 + 0.5)
	var sway_deg := sin(_t * TAU / 6.5) * 1.3 * _sway
	var tilt := deg_to_rad(_lean_tilt + _react_tilt + _glance + (0.0 if _reduced else sway_deg))
	var off := _lean + Vector2(0, _hop + (2.0 * _sway if not _reduced else 0.0))
	var sc := _squash * Vector2(1.0, 1.0 + 0.006 * breath)
	var feet := Vector2(size.x * 0.5, size.y) + off
	var mid := Vector2(0, -fs.y * 0.5)
	_xf = Transform2D(0.0, feet) * Transform2D(0.0, mid) * Transform2D(tilt, Vector2.ZERO) \
		* Transform2D(0.0, -mid) * Transform2D.IDENTITY.scaled(sc)
	var rect := Rect2(Vector2(-fs.x * 0.5, -fs.y), fs)
	_face_local = rect.position + _face * fs
	draw_set_transform_matrix(_xf)
	if _prev_tex and _fade < 1.0:
		var pfs := _prev_tex.get_size() * minf(size.x / _prev_tex.get_width(), size.y / _prev_tex.get_height())
		draw_texture_rect(_prev_tex, Rect2(Vector2(-pfs.x * 0.5, -pfs.y), pfs), false, Color(1, 1, 1, 1.0 - _fade))
		draw_texture_rect(_tex, rect, false, Color(1, 1, 1, _fade))
	else:
		draw_texture_rect(_tex, rect, false)
	_draw_blush(fs.y)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_particles()


func _soft_ellipse(c: Vector2, r: Vector2, col: Color) -> void:
	if _soft:
		draw_texture_rect(_soft, Rect2(c - r, r * 2.0), false, col)


func _draw_blush(fh: float) -> void:
	var lvl := _level()
	if lvl <= 0.01:
		return
	var f := _face_local
	var pulse := 0.0 if _reduced else sin(_t * 2.2) * 0.04
	# faint warm flush over the face
	var flush := LAMP.lerp(BLUSH, 0.55)
	flush.a = 0.16 * lvl
	_soft_ellipse(f + Vector2(0, fh * 0.004), FLUSH_RADIUS * fh, flush)
	# two cheek patches, layered for a soft core
	var cr := CHEEK_RADIUS * fh * (0.85 + 0.35 * lvl)
	for side: float in [-1.0, 1.0]:
		var c := f + Vector2(side * CHEEK_OFFSET.x * fh, CHEEK_OFFSET.y * fh)
		var outer := BLUSH
		outer.a = clampf(0.55 * lvl + pulse, 0.0, 1.0)
		_soft_ellipse(c, cr * 1.6, outer)
		var core := ROSE
		core.a = clampf(0.45 * lvl + pulse, 0.0, 1.0)
		_soft_ellipse(c, cr, core)
		if lvl > 0.55:
			# tiny shy hatch lines, hand-drawn feel
			var ink := ROSE.darkened(0.15)
			ink.a = (lvl - 0.55) * 1.4
			for j in 3:
				var x := c.x + (j - 1) * cr.x * 0.55
				draw_line(Vector2(x + cr.x * 0.18, c.y - cr.y * 0.45), Vector2(x - cr.x * 0.18, c.y + cr.y * 0.45), ink, 1.3, true)
	if _reduced and lvl > 0.75:
		var fh2 := fh * 0.07
		_draw_heart(f + Vector2(fh2, -fh2), 6.0, Color(ROSE, 0.8))


func _draw_particles() -> void:
	for q in _particles:
		var a: float = clampf(q.life / q.max, 0.0, 1.0)
		a = minf(a * 1.6, 1.0) * minf((q.max - q.life) * 4.0, 1.0)
		if q.kind == 0:
			var glow := BLUSH
			glow.a = 0.25 * a
			_soft_ellipse(q.p, Vector2.ONE * q.size * 1.8, glow)
			_draw_heart(q.p, q.size, Color(ROSE.lerp(BLUSH, 0.3), a))
		else:
			_draw_sparkle(q.p, q.size * 0.8, Color(LAMP, a), _t * 2.0 + q.ph)


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var t := TAU * i / 24.0
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		pts.append(c + Vector2(x, -y) * (s / 16.0))
	draw_colored_polygon(pts, col)
	var hl := PAPER
	hl.a = col.a * 0.7
	draw_circle(c + Vector2(-s * 0.42, -s * 0.38), s * 0.16, hl)


func _draw_sparkle(c: Vector2, s: float, col: Color, rot: float) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var r := s if i % 2 == 0 else s * 0.28
		var a := rot * 0.3 + TAU * i / 8.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, col)
