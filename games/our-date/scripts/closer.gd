extends Control
## "Closer": the small interactive beat played just before Lights Out.
## The room goes rose and warm, the vignette closes in, the date drifts closer and a heartbeat speeds up with each of
## three gestures (hand, hair or collar, lean in). Each gesture gets a narration line and a reaction in the date's own
## voice, then one last line ("the lamp is very far away"), a fade to warm black, and `finished` (once).
## Nothing is shown beyond a held hand and a lean. Reduced motion: no zoom, no shake, no pulsing scale.

signal finished
signal declined   # "Not tonight after all": always available, no cost

var reduced := false
var who_id := ""        # aria/matilda/wilhelm/martin/clem/delia/charlotte/mara
var who_name := ""
var player_name := ""
var bg_path := ""       # background texture path of the current place
var font_title: Font
var font_body: Font
var font_hand: Font

const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#5a3a6e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_WARM_BLACK := Color("#1c0b12")
const BPM := [72.0, 98.0, 126.0, 160.0]
const FIG_H := 1180.0               # the figure is drawn big: head to about the knee fills the screen
const FACE := Vector2(0.49, 0.15)   # face position on the figure texture (fraction)
const FACE_AT := Vector2(430, 168)  # where the face sits on screen
const LAMP := Vector2(1000, 196)

## Per character: the opening line, three gestures [button, narration, mood, reaction], and the last line.
## {who} is the date's name, {name} the player's.
const BEATS := {
	"aria": {
		"intro": "The little cabin behind the Hall. A rug, two cups that don't match, and Aria, who has run out of things to straighten.",
		"g": [
			["Take {who}'s hand", "You take her hand. She looks down at it like a form that arrived without a cover letter.", "flustered",
				"Oh. Hello. Hello, hand. I had a whole welcome ready and it just... left. It's gone."],
			["Brush the hair from her face", "You tuck a stray strand behind her ear. Behind her, a banner pole slides over with a clatter. Nobody checks.", "bright",
				"Leave it. Leave the pole. I'm not straightening anything tonight. Look at me, not straightening."],
			["Lean in", "You lean in. She meets you exactly halfway, because Aria has never been late for anything in her life.", "flustered",
				"{name}, this isn't on the schedule. ...There is no schedule. It's under the rug. Don't look under the rug."]],
		"end": "The lamp is all the way across the cabin. Aria reaches it on the first try, and for once she doesn't say welcome."},
	"matilda": {
		"intro": "Your cabin. Her coat on your hook, her pack unpacked, and Matilda sitting very still, not counting the exits.",
		"g": [
			["Take {who}'s hand", "You take her hand: calluses from seven years of straps and grips. She lets you find every one.", "flustered",
				"That's my lockpick hand. Nobody holds the lockpick hand. ...Don't stop. That's an order."],
			["Tuck back the strand that falls in her eyes", "You tuck it back. She doesn't flinch. She notices she didn't flinch, and decides that's fine.", "bright",
				"I've seen sieges with less nerve than that. Carry on, soldier."],
			["Lean in", "You lean in. She glances at the door, once, out of habit. Then she forgets the door exists.", "flustered",
				"Door's locked. I locked it on the way in. I'm not apologising. It's tactical."]],
		"end": "There's a lamp and a lock, and Matilda knows exactly where both are. She deals with them in the right order."},
	"wilhelm": {
		"intro": "Two cups of chamomile cooling on the sill. Wilhelm sits on the very edge of the bunk, as if it might break.",
		"g": [
			["Take {who}'s hand", "You take his hand. It's the size of a dinner plate, and it's trembling a little, like the tea.", "flustered",
				"Careful. No, I mean me. I'm being careful. You can be however you like, {name}."],
			["Fix his collar", "You fix his collar. It didn't need fixing. He knows. He holds his breath like a man defusing something very small.", "bright",
				"Twenty years of armour and nobody ever did that. It's a tiny gesture. It's enormous."],
			["Lean in", "You lean in. He bends down slowly, as if you were porcelain, then laughs when you pull him the rest of the way.", "flustered",
				"Oh. You're not breakable at all. That's... good to know. That's very good to know."]],
		"end": "He sets both cups on the sill without spilling a drop. Then he reaches for the lamp, and for once he isn't careful about anything but you."},
	"martin": {
		"intro": "One lamp. A deck of cards face down on the table. Martin, for once in his life, without a plan.",
		"g": [
			["Take {who}'s hand", "You take his hand. His thumb finds your pulse out of pure habit, like he's reading a tell.", "flustered",
				"Your pulse is up. Mine's worse. A sensible man would fold. I'm all in, {name}."],
			["Straighten his good collar", "You straighten his good collar. He's been tugging it crooked all evening so someone would do exactly this.", "bright",
				"Caught. I rigged the collar. First con of my life that paid out better than the odds."],
			["Lean in", "You lean in. He doesn't calculate a thing. You can see him not calculating; it's all over his face.", "flustered",
				"No odds. No count. No bell. Just... yes. Sure thing. Very sure thing."]],
		"end": "The lamp is very far away. Martin reaches it anyway, and the last thing you hear is a whole deck of cards hitting the floor."},
	"clem": {
		"intro": "Her bunk over the galley. A patchwork quilt made of the back rooms' old curtains, a little chalkboard on the wall, wiped clean, and Clem, who has run out of jokes.",
		"g": [
			["Take {who}'s hand", "You take her hand. There's chalk dust in the creases and a bar-towel callus she is very proud of.", "flustered",
				"That's my pouring hand. Nobody holds the pouring hand. ...Keep holding it."],
			["Pull the ribbon from her ponytail", "You tug the ribbon loose. Her hair comes down, red-brown and everywhere, and she lets it.", "bright",
				"The band would say I look like a haystack. The band isn't here. Good."],
			["Lean in", "You lean in. She takes hold of your collar like she's about to throw you out of the bar, and doesn't.", "flustered",
				"No joke. No board. Just me. ...Come here and say something where I can see your face."]],
		"end": "The lamp is across the bunk. Clem reaches it, and the little board on the wall stays blank till morning. One mark. Nobody adds another."},
	"delia": {
		"intro": "Her bunk under the galley. A velvet case of nine forks in the order they came, one lamp she has moved three times, and Delia, who has run out of things to tidy.",
		"g": [
			["Take {who}'s hand", "You take her hand. There's a little callus where the fork stems rest, and the faint hum of the last one she struck, which she is very proud of.", "flustered",
				"That's my conducting hand. Nobody holds the conducting hand. ...Keep holding it."],
			["Take the pin out of her hair", "You slide the silver pin out and set it on the shelf by the fork case, as if it might mind. Her hair comes down past her shoulders.", "bright",
				"It's long. It's always been long. It's just usually being sensible."],
			["Lean in", "You lean in. She takes hold of your collar the way she'd straighten it, and doesn't straighten it.", "flustered",
				"Strike. Listen. ...Let it ring. I always forget that bit when it matters."]],
		"end": "The lamp is across the bunk. Delia leaves it lit, and it burns down on its own a little after midnight. Nobody gets up to trim it."},
	"charlotte": {
		"intro": "Her cabin. The beret on its hook, the giant match leaning in the corner, a bucket with a red ribbon by the bunk, and Charlotte, who has stopped yelling.",
		"g": [
			["Take {who}'s hand", "You take her hand. It's warm, warmer than hands should be, and she starts to apologise for it.", "flustered",
				"It's not that I wanted you to hold it. I just... Keep holding it."],
			["Take the beret off her head", "You lift the beret off and hang it on the hook. Her hair comes down, everywhere, with opinions.", "bright",
				"Without it I'm just a witch near a lot of open flames. ...Good. Stay near."],
			["Lean in", "You lean in. She takes hold of your collar like she's about to argue, and doesn't.", "flustered",
				"No yelling. No pages. Just me. ...Small. On purpose. Come here."]],
		"end": "The little flame on the shelf burns low and steady. Charlotte doesn't check it once. Nobody needs the bucket."},
	"mara": {
		"intro": "Her cabin. Medals on the wall, a pie-eating ribbon pinned up as proudly as the rest, the wraps laid on the shelf, and Mara, who for once is perfectly still.",
		"g": [
			["Take {who}'s hand", "You take her hand. The knuckles are scarred and warm, and her grip is careful, like she's holding something that matters.", "flustered",
				"That's my punching hand. It's never held anything this gently. ...Keep holding it."],
			["Untie the ribbon from her hair", "You tug the ribbon loose. Her hair comes down, a cheerful disaster, and she lets it.", "bright",
				"Nadir would say I look like I've lost a fight. I haven't. I've won one. Shh."],
			["Lean in", "You lean in. She stops you with one hand flat on your chest, very gently.", "flustered",
				"Wait. Can I? I'm asking. ...Yes. Okay. Come here."]],
		"end": "The lamp is across the cabin. Mara reaches it in one stride, and the last thing you hear is Gerald the Third falling off the shelf, face down, as tactful as a bear can be."},
	"_": {
		"intro": "One lamp, a quiet cabin, and {who}, sitting very close.",
		"g": [
			["Take {who}'s hand", "You take {who}'s hand. Neither of you lets go.", "flustered", "Oh. Hi. ...Hi."],
			["Brush the hair from {who}'s face", "You brush the hair back from {who}'s face. The room gets several degrees warmer.", "bright", "You did that on purpose."],
			["Lean in", "You lean in. {who} meets you halfway.", "flustered", "...Okay. Yes. Okay."]],
		"end": "The lamp is very far away. Someone reaches it anyway."},
}

var t := 0.0
var _done := false
var _phase := 0          # 0 gestures, 1 all three done (reading), 2 the last line, 3 fading out
var _phase_t := 0.0
var _fade_len := 1.3
var _count := 0
var _used: Array[bool] = [false, false, false]
var _cool := 0.0
var _bpm := 72.0
var _beat_phase := 0.0
var _beat := 0.0
var _ecg: Array[float] = []
var _zoom := 1.0
var _jolt := 0.0
var _vig := 1.8
var _warm := 0.0
var _lamp := 1.0
var _pops: Array = []
var _beats: Dictionary = {}
var _figs: Dictionary = {}
var _fig: Texture2D
var _fig_prev: Texture2D
var _mix := 1.0
var _bg: Texture2D
var _vig_tex: GradientTexture2D
var _rng := RandomNumberGenerator.new()

var _ui: Control
var _btn_box: VBoxContainer
var _btns: Array[Button] = []
var _hurry_btn: Button
var _prompt: Label
var _narr: Label
var _name_lbl: Label
var _line: Label
var _fade: ColorRect


func _f(f: Font) -> Font:
	return f if f != null else ThemeDB.fallback_font


func _who() -> String:
	if who_name != "":
		return who_name
	return who_id.capitalize() if who_id != "" else "them"


func _txt(s: String) -> String:
	return s.replace("{who}", _who()).replace("{name}", player_name if player_name != "" else "you")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.seed = 1452
	_beats = BEATS.get(who_id, BEATS["_"])
	if bg_path != "" and ResourceLoader.exists(bg_path):
		_bg = load(bg_path) as Texture2D
	_set_mood("flustered")
	_mix = 1.0
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	g.colors = PackedColorArray([Color(C_WARM_BLACK, 0.0), Color(C_WARM_BLACK, 0.0), Color(C_WARM_BLACK, 0.62), Color(C_WARM_BLACK, 0.96)])
	_vig_tex = GradientTexture2D.new()
	_vig_tex.gradient = g
	_vig_tex.fill = GradientTexture2D.FILL_RADIAL
	_vig_tex.fill_from = Vector2(0.5, 0.5)
	_vig_tex.fill_to = Vector2(1.0, 0.5)
	_vig_tex.width = 256
	_vig_tex.height = 256
	for i in 90:
		_ecg.append(0.0)
	_build_ui()


func _build_ui() -> void:
	_ui = Control.new()
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	# the words, bottom left
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(C_PAPER, 0.93)
	sb.border_color = C_ROSE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(36, 508)
	panel.custom_minimum_size = Vector2(808, 192)
	panel.size = panel.custom_minimum_size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	_narr = _mk_label(_txt(_beats["intro"]), _f(font_hand), 25, C_PLUM)
	v.add_child(_narr)
	_name_lbl = _mk_label("", _f(font_title), 19, C_ROSE.darkened(0.15))
	v.add_child(_name_lbl)
	_line = _mk_label("", _f(font_body), 21, C_INK)
	v.add_child(_line)
	# the gestures, right column
	_btn_box = VBoxContainer.new()
	_btn_box.position = Vector2(884, 262)
	_btn_box.custom_minimum_size = Vector2(360, 0)
	_btn_box.add_theme_constant_override("separation", 14)
	_ui.add_child(_btn_box)
	_prompt = _mk_label("What do you do?", _f(font_hand), 30, C_PAPER)
	_prompt.custom_minimum_size = Vector2(360, 0)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_color_override("font_outline_color", Color(C_WARM_BLACK, 0.8))
	_prompt.add_theme_constant_override("outline_size", 6)
	_btn_box.add_child(_prompt)
	var gs: Array = _beats["g"]
	for i in gs.size():
		var gi: Array = gs[i]
		var b := _mk_button(_txt(gi[0]), 20)
		b.custom_minimum_size = Vector2(360, 58)
		var idx := i
		b.pressed.connect(func(): _gesture(idx))
		_btn_box.add_child(b)
		_btns.append(b)
	var nb := _mk_button("Not tonight after all", 16)
	nb.position = Vector2(30, 18)
	nb.custom_minimum_size = Vector2(240, 38)
	nb.pressed.connect(func():
		if _done:
			return
		_done = true
		declined.emit()
		queue_free())
	_ui.add_child(nb)
	_hurry_btn = _mk_button("Hurry ›", 16)
	_hurry_btn.position = Vector2(1132, 662)
	_hurry_btn.custom_minimum_size = Vector2(112, 38)
	_hurry_btn.pressed.connect(_hurry)
	_ui.add_child(_hurry_btn)
	_fade = ColorRect.new()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(C_WARM_BLACK, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func _mk_label(s: String, f: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(760, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _box(col: Color, border: Color, alpha := 1.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, alpha)
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(22)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _mk_button(s: String, size: int) -> Button:
	var b := Button.new()
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_override("font", _f(font_body))
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", _box(C_PAPER, C_ROSE))
	b.add_theme_stylebox_override("hover", _box(C_PAPER.lightened(0.12), C_GOLD))
	b.add_theme_stylebox_override("pressed", _box(C_PAPER.darkened(0.12), C_GOLD))
	b.add_theme_stylebox_override("focus", _box(C_PAPER.lightened(0.12), C_GOLD))
	b.add_theme_stylebox_override("disabled", _box(Color(0.55, 0.48, 0.52), Color(0.62, 0.55, 0.6), 0.45))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_INK)
	b.add_theme_color_override("font_disabled_color", Color(0.93, 0.88, 0.9, 0.6))
	return b


func _set_mood(m: String) -> void:
	var key := "%s_%s" % [who_id, m]
	if not _figs.has(key):
		var p := "res://assets/figures/%s.png" % key
		_figs[key] = load(p) as Texture2D if ResourceLoader.exists(p) else null
	var tex: Texture2D = _figs[key]
	if tex == null or tex == _fig:
		return
	_fig_prev = _fig
	_fig = tex
	_mix = 0.0


func _gesture(i: int) -> void:
	if _phase != 0 or i < 0 or i >= _used.size() or _used[i] or _cool > 0.0:
		return
	_used[i] = true
	_count += 1
	_cool = 0.3
	_btns[i].disabled = true
	var gi: Array = _beats["g"][i]
	_narr.text = _txt(gi[1])
	_name_lbl.text = _who()
	_line.text = "“%s”" % _txt(gi[3])
	_set_mood(gi[2])
	_jolt = 1.0
	_pop_hearts(4 + _count)
	if _count >= 3:
		_phase = 1
		_phase_t = 0.0
		_prompt.text = "(click to go on)"


func _final() -> void:
	if _phase >= 2:
		return
	_phase = 2
	_phase_t = 0.0
	_narr.text = _txt(_beats["end"])
	_name_lbl.text = ""
	_line.text = ""
	_btn_box.visible = false


func _hurry() -> void:
	if _done:
		return
	var a: float = _fade.color.a
	_phase = 3
	_fade_len = 0.45
	_phase_t = a * _fade_len


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


func _advance_click() -> void:
	match _phase:
		1:
			_final()
		2, 3:
			_hurry()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_advance_click()


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k: Key = (e as InputEventKey).keycode
	if k != KEY_SPACE and k != KEY_ENTER and k != KEY_KP_ENTER:
		return
	get_viewport().set_input_as_handled()
	if _phase == 0:
		for i in _used.size():
			if not _used[i]:
				_gesture(i)
				return
	_advance_click()


func _face_pos() -> Vector2:
	return FACE_AT


func _pop_hearts(n: int) -> void:
	var c := _face_pos() + Vector2(150, 40)
	for i in n:
		var p := c + Vector2(_rng.randf_range(-170, 120), _rng.randf_range(-90, 60))
		var v := Vector2(_rng.randf_range(-40, 40), _rng.randf_range(-120, -70))
		if reduced:
			v = Vector2.ZERO
		_pops.append({"p": p, "v": v, "life": 0.0, "s": _rng.randf_range(9.0, 17.0), "d": i * 0.06})


func _process(delta: float) -> void:
	t += delta
	_phase_t += delta
	_cool -= delta
	var target: float = BPM[mini(_count, 3)]
	if _phase >= 2:
		target = 172.0
	_bpm = lerpf(_bpm, target, 1.0 - exp(-delta * 2.5))
	_beat_phase += delta * _bpm / 60.0
	var fr := fposmod(_beat_phase, 1.0)
	var lub := exp(-fr * 10.0)
	var dub := 0.65 * exp(-(fr - 0.24) * 10.0) if fr >= 0.24 else 0.0
	_beat = maxf(lub, dub)
	_ecg.pop_front()
	_ecg.append(_beat)
	var zt := 1.0
	if not reduced:
		zt = 1.0 + 0.055 * _count + minf(t * 0.006, 0.05)
		if _phase >= 2:
			zt += minf(_phase_t * 0.05, 0.2)
	_zoom = lerpf(_zoom, zt, 1.0 - exp(-delta * 2.0))
	var vt := 1.8 - 0.2 * _count
	if _phase >= 2:
		vt -= 0.5 * minf(_phase_t / 2.5, 1.0)
	_vig = lerpf(_vig, maxf(vt, 1.05), 1.0 - exp(-delta * 1.8))
	_warm = lerpf(_warm, _count / 3.0, 1.0 - exp(-delta * 2.0))
	_jolt = maxf(_jolt - delta * 3.0, 0.0)
	_mix = minf(_mix + delta * 4.0, 1.0)
	for p in _pops:
		p.life += delta
		if p.life > p.d:
			p.p += p.v * delta
	_pops = _pops.filter(func(p): return p.life < 1.5 + p.d)
	match _phase:
		1:
			if _phase_t > 3.6:
				_final()
		2:
			if _phase_t > 1.7:
				_lamp = maxf(_lamp - delta * 4.0, 0.0)
			if _phase_t > 3.0:
				_phase = 3
				_phase_t = 0.0
				_fade_len = 1.3
		3:
			var a := clampf(_phase_t / _fade_len, 0.0, 1.0)
			_fade.color.a = a
			_ui.modulate.a = 1.0 - a
			if _phase_t >= _fade_len:
				_finish()
	queue_redraw()


func _heart_pts(c: Vector2, s: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(c + Vector2(16.0 * pow(sin(a), 3), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * s / 16.0)
	return pts


func _draw() -> void:
	var full := Rect2(0, 0, 1280, 720)
	var dim: float = 1.0
	if _phase >= 2:
		dim = 1.0 - 0.35 * clampf(_phase_t / 3.0, 0.0, 1.0) if _phase == 2 else 0.65
	# the room, dimmed and gone rose
	if _bg:
		var bgc := Color(0.46, 0.33, 0.40).lerp(Color(0.56, 0.32, 0.38), _warm) * Color(dim, dim, dim)
		draw_texture_rect(_bg, full, false, bgc)
	else:
		draw_rect(full, Color("#3a2034"))
	draw_rect(full, Color(0.80, 0.26, 0.42, 0.14 + 0.10 * _warm + 0.04 * _beat))
	# the lamp, very far away
	draw_set_transform(LAMP * -2.0, 0.0, Vector2(3, 3))
	_draw_lamp()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# a rose glow behind the date, beating
	var face := _face_pos()
	var gc := face + Vector2(0, 150)
	for i in 8:
		draw_circle(gc, 400.0 - i * 46.0, Color(1.0, 0.45, 0.62, (0.025 + 0.03 * _beat) * (0.6 + 0.6 * _warm)))
	# the date, drifting closer
	var sh := Vector2.ZERO
	if not reduced and _jolt > 0.0:
		sh = Vector2(sin(t * 55.0) * 5.0 * _jolt, -sin(_jolt * PI) * 8.0)
	var fcol: Color = Color(1, 1, 1).lerp(Color(0.62, 0.42, 0.48), (1.0 - dim) / 0.35)
	# Safety (QA 17:12): no close-up of a face. We frame two hands and the lamp instead.
	_draw_hands(sh, fcol)
	# the vignette closes in
	var vs := Vector2(1280, 720) * _vig
	draw_texture_rect(_vig_tex, Rect2(Vector2(600, 340) - vs / 2.0, vs), false)
	# little hearts
	for p in _pops:
		if p.life < p.d:
			continue
		var k: float = (p.life - p.d) / 1.5
		var al := 1.0 - k
		var s: float = p.s * (1.0 if reduced else (0.6 + 0.4 * minf(k * 5.0, 1.0)))
		draw_colored_polygon(_heart_pts(p.p, s), Color(1.0, 0.5, 0.66, al))
	# the heartbeat
	var hc := Vector2(1186, 64)
	var hs := 22.0 * (1.0 if reduced else 1.0 + 0.25 * _beat)
	for i in 4:
		draw_circle(hc, 30.0 + i * 9.0, Color(1.0, 0.45, 0.6, 0.10 * _beat))
	draw_colored_polygon(_heart_pts(hc, hs + 3.0), Color(C_WARM_BLACK, 0.5))
	draw_colored_polygon(_heart_pts(hc, hs), C_ROSE.lerp(Color(1.0, 0.82, 0.88), _beat * 0.55))
	var bf := _f(font_body)
	draw_string(bf, Vector2(1100, 122), "%d bpm" % roundi(_bpm), HORIZONTAL_ALIGNMENT_CENTER, 172, 18, Color(C_PAPER, 0.92))
	if not reduced:
		var line := PackedVector2Array()
		for i in _ecg.size():
			line.append(Vector2(1100 + i * 172.0 / _ecg.size(), 150 - _ecg[i] * 18.0))
		draw_polyline(line, Color(1.0, 0.6, 0.72, 0.85), 2.0, true)


func _draw_fig(tex: Texture2D, face: Vector2, sh: Vector2, col: Color) -> void:
	var sz := Vector2(FIG_H * tex.get_width() / tex.get_height(), FIG_H) * _zoom
	var pos := face - FACE * sz + sh
	draw_texture_rect(tex, Rect2(pos, sz), false, col)


func _draw_hands(sh: Vector2, tint: Color) -> void:
	## Two hands reaching for each other, closer with every gesture. Code-drawn, no faces.
	var gap: float = lerpf(230.0, 18.0, clampf(_warm, 0.0, 1.0))
	var c := Vector2(430, 430) + sh
	var tones: Array = [Color(0.96, 0.80, 0.70), Color(0.86, 0.66, 0.54)]
	for side in 2:
		var dir := -1.0 if side == 0 else 1.0
		var col: Color = (tones[side] as Color) * tint
		var base := c + Vector2(dir * (gap * 0.5 + 150.0), 40.0)
		var palm := c + Vector2(dir * (gap * 0.5 + 40.0), 0.0)
		# sleeve and wrist
		draw_line(base + Vector2(dir * 120.0, 30.0), base, Color(col.darkened(0.45), col.a), 46.0)
		draw_line(base, palm, Color(col, col.a), 38.0)
		# palm and fingers, pointing at the other hand
		draw_circle(palm, 34.0, Color(col, col.a))
		for f in 4:
			var fy := -24.0 + f * 16.0
			var tip := palm + Vector2(-dir * (40.0 + (6.0 if f == 1 or f == 2 else 0.0)), fy)
			draw_line(palm + Vector2(-dir * 10.0, fy), tip, Color(col, col.a), 13.0)
			draw_circle(tip, 6.5, Color(col, col.a))
		draw_line(palm + Vector2(0, -26), palm + Vector2(-dir * 22.0, -44.0), Color(col, col.a), 14.0)


func _draw_lamp() -> void:
	## A little oil lamp on a far shelf. In the last line, it goes out.
	for i in 7:
		draw_circle(LAMP + Vector2(0, -8), 150.0 - i * 21.0, Color(1.0, 0.72, 0.4, 0.045 * _lamp))
	var brass := Color(0.78, 0.56, 0.3)
	draw_rect(Rect2(LAMP + Vector2(-16, 14), Vector2(32, 6)), brass.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([LAMP + Vector2(-12, 14), LAMP + Vector2(12, 14), LAMP + Vector2(8, 4), LAMP + Vector2(-8, 4)]), brass)
	var glass := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		glass.append(LAMP + Vector2(cos(a) * 9.0, sin(a) * 14.0 - 10.0))
	draw_colored_polygon(glass, Color(1.0, 0.92, 0.8, 0.25 + 0.35 * _lamp))
	draw_circle(LAMP + Vector2(0, -8), 4.0, Color(1.0, 0.82, 0.45, _lamp))
	draw_circle(LAMP + Vector2(0, -10), 2.0, Color(1.0, 0.97, 0.85, _lamp))
	draw_rect(Rect2(LAMP + Vector2(-5, -28), Vector2(10, 4)), brass.darkened(0.2))
