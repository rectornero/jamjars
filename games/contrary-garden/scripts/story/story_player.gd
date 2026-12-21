extends Control
## Plays one Greenhorn Trials scene (story thread, 10 Dec). Lives on the story screen's 720x1280 stage, so every
## child is in canvas pixels. Staging follows Starchasers (docs/vn-staging.md there): the speaker stands waist-up
## near the middle behind the box and is lit, the others dim; a mood change swaps the face (the rival busts'
## _won and _lost paintings). Cute metal, over the top: [slam TEXT] hits the screen with a shake and a flash,
## CGs fill the screen with a slow push-in, and the Skulled Ones talk in dark keyboard voices (story_voices.gd).
## Tap (or Space / Enter) types the line out, then moves on. AUTO plays on by itself, SKIP ends the scene,
## LOG shows the lines so far. Reduce motion turns off shake, flash and the push-in.

signal finished(flags: Dictionary)

const TW := preload("res://scripts/story/typewriter.gd")
## Story text boxes only (Nero 14 Dec 23:14: "what I wanted changed was the one in the text boxes in the story").
## Forged Album look: iron box with rivets, chrome name plaque (Pirata One), Barlow Semi Condensed lines.
const LetT := preload("res://scripts/ui/lettering.gd")
const IRON := Color("#2c2633")
const IRON_HI := Color("#9b8fa8")
const IRON_LO := Color("#07040a")
const VW := 720.0
const VH := 1280.0
const BONE := Color("#efe3d3")
const LILAC := Color("#c9a6dc")
const GOLD := Color("#f2c14e")
const PLUM := Color("#1c1124")
const INK := Color("#0c0710")

## Cast: display name, bust file stem (assets/battle/gardeners or assets/story/busts), plate colour.
const CAST := {
	"grimgor": {"name": "Grimgor", "bust": "res://assets/battle/gardeners/grimgor", "col": Color("#ff9a5a")},
	"vex": {"name": "Sister Vex", "bust": "res://assets/battle/gardeners/sister_vex", "col": Color("#f2c14e")},
	"kettlebrand": {"name": "Kettlebrand", "bust": "res://assets/battle/gardeners/kettlebrand", "col": Color("#b48cff")},
	"mildew": {"name": "Mother Mildew", "bust": "res://assets/battle/gardeners/mother_mildew", "col": Color("#a8e66a")},
	"vorga": {"name": "Mother Vorga", "bust": "res://assets/story/busts/vorga", "col": Color("#fff2c8")},
	"hush": {"name": "The Unbroken Hush", "bust": "res://assets/story/busts/hush", "col": Color("#9ab8ff")},
	"gran": {"name": "Gran", "bust": "res://assets/story/busts/gran", "col": Color("#e8b0c8")},
	"you": {"name": "", "bust": "", "col": Color("#a8e6cf")},
}
const FACE := {"smug": "_won", "bright": "_won", "hurt": "_lost", "sad": "_lost"}
## Until the art desk paints a background, these stand in (all painted, all ours).
const BG_FALLBACK := {"night_sky": "res://assets/story/bg/night_sky.jpg"}
const BG_DEFAULT := "res://assets/quiet/ui/plot_night_portrait.jpg"
## Dawn, storm, fog and glow versions are the base painting tinted in code (art request: paint them only if asked).
const BG_VARIANT := {"east_fence_dawn": ["east_fence_night", Color(1.15, 0.9, 0.85)], "east_fence_storm": ["east_fence_night", Color(0.6, 0.6, 0.85)],
	"north_chapel_dawn": ["north_chapel", Color(1.2, 1.0, 0.85)], "north_chapel_storm": ["north_chapel", Color(0.6, 0.6, 0.85)],
	"kettle_yard_glow": ["kettle_yard", Color(1.2, 0.85, 0.7)], "kettle_yard_boil": ["kettle_yard", Color(1.3, 0.7, 0.6)],
	"kettle_yard_dawn": ["kettle_yard", Color(1.1, 0.95, 0.9)], "the_damp_fog": ["the_damp", Color(0.85, 0.9, 0.95)],
	"the_damp_deep": ["the_damp", Color(0.6, 0.7, 0.65)], "the_damp_lantern": ["the_damp", Color(1.0, 1.1, 0.75)],
	"bone_altar_dawn": ["bone_altar", Color(1.2, 1.0, 0.9)]}
## Music beds until story tracks exist: the band backing loops, quiet.
const MUSIC_FALLBACK := {"story_grimgor": "back_pit", "story_vex": "back_epic", "story_kettle": "back_doom",
	"story_mildew": "back_grim", "story_boss": "back_pit", "story_low": "ambient"}
const SFX_FALLBACK := {"bell": "chord"}

var m
var voices
var fonts := {}
## UI/UX pass 21 Dec: the scene's width in stage units. 720 on a phone; on a landscape window the
## scene spans the whole screen (story_screen calls relayout) instead of a phone column with blurred wings.
var pw := VW
var bg_wide: Texture2D
var reduce_motion := false
var scene := {}
var stack: Array = []          # [{steps, i}]
var flags := {}
var name_won := ""
var bg_tex: Texture2D
var bg_tint := Color(0.62, 0.58, 0.66)
var cg_tex: Texture2D
var cg_t := 0.0
var cg_on := 0.0               # 0..1 fade
var shown: Array = []          # cast keys on stage, in order
var speaker := ""
var lit := ""                 # the cast member lit on stage (the last one who spoke or was shown)
var mood := {}                 # cast key -> mood
var shake := 0.0
var flash := 0.0
var slam := {}                 # {text, t}
var card := {}                 # title card {kicker, title, t}
var t := 0.0
var auto := false
var auto_wait := 0.0
var waiting := ""              # "line", "choice", "slam", "card", "wait"
var wait_left := 0.0
var log_lines: Array = []
var log_open := false
var tex_cache := {}
var talk_bob := 0.0

var box: Control
var plate_art: Control   # draws the iron name plaque + chrome name over the box
var f_line: Font
var f_ital: Font
var f_bold: Font
var f_tag: Font
var plate: Label
var text: RichTextLabel
var nar_text: RichTextLabel
var more: Label
var choices: VBoxContainer
var btns: HBoxContainer
var log_panel: Panel
var log_text: RichTextLabel
var tween: Tween
var music: AudioStreamPlayer
var sfx: AudioStreamPlayer

func setup(main, voice_node, f: Dictionary) -> void:
	m = main
	voices = voice_node
	fonts = f
	size = Vector2(VW, VH)
	mouse_filter = Control.MOUSE_FILTER_STOP
	music = AudioStreamPlayer.new()
	music.bus = &"Music" if AudioServer.get_bus_index(&"Music") >= 0 else &"Master"   # Settings > Music
	add_child(music)
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	_build_ui()

func _load_box_fonts() -> void:
	LetT.setup("forged")
	f_line = LetT.F.body
	var it := FontVariation.new()
	it.base_font = f_line
	it.variation_transform = Transform2D(Vector2(1.0, 0.2), Vector2(0.0, 1.0), Vector2.ZERO)   # slant (Godot docs form)   # slanted for narration
	f_ital = it
	var bo := FontVariation.new()
	bo.base_font = f_line
	bo.variation_embolden = 0.7
	f_bold = bo
	f_tag = LetT.F.plaque

func _build_ui() -> void:
	_load_box_fonts()
	box = Panel.new()
	box.position = Vector2(20, 930)
	box.size = Vector2(680, 300)
	box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.draw.connect(_draw_box)
	add_child(box)
	plate_art = Control.new()
	plate_art.size = Vector2(VW, VH)
	plate_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate_art.draw.connect(_draw_plate)
	LetT.bind(plate_art)
	add_child(plate_art)
	plate = Label.new()
	plate.position = Vector2(30, 900)
	plate.add_theme_font_override("font", fonts.metal)
	plate.add_theme_font_size_override("font_size", 40)
	plate.add_theme_color_override("font_outline_color", INK)
	plate.add_theme_constant_override("outline_size", 12)
	plate.self_modulate = Color(1, 1, 1, 0)   # keeps the name for the log and tests; plate_art draws it
	add_child(plate)
	text = _rich(Vector2(50, 970), Vector2(620, 226), 33)
	nar_text = _rich(Vector2(50, 962), Vector2(620, 234), 32)
	nar_text.add_theme_color_override("default_color", Color("#d9c8e6"))
	more = Label.new()
	more.text = "▼"
	more.position = Vector2(654, 1190)
	more.add_theme_font_size_override("font_size", 24)
	more.add_theme_color_override("font_color", GOLD)
	add_child(more)
	choices = VBoxContainer.new()
	choices.position = Vector2(60, 560)
	choices.size = Vector2(600, 340)
	choices.add_theme_constant_override("separation", 16)
	add_child(choices)
	btns = HBoxContainer.new()
	btns.position = Vector2(400, 1236)
	btns.add_theme_constant_override("separation", 10)
	add_child(btns)
	for b in [["LOG", _toggle_log], ["AUTO", _toggle_auto], ["SKIP", _skip]]:
		var bt := Button.new()
		bt.text = b[0]
		bt.flat = true
		bt.focus_mode = Control.FOCUS_NONE
		bt.add_theme_font_override("font", f_tag)
		bt.add_theme_font_size_override("font_size", 22)
		bt.add_theme_color_override("font_color", LILAC)
		bt.add_theme_color_override("font_outline_color", INK)
		bt.add_theme_constant_override("outline_size", 6)
		bt.pressed.connect(b[1])
		btns.add_child(bt)
	log_panel = Panel.new()
	log_panel.position = Vector2(30, 110)
	log_panel.size = Vector2(660, 1080)
	log_panel.add_theme_stylebox_override("panel", _iron_style(Color(0.06, 0.035, 0.08, 0.97), IRON_HI, 3, 12))
	log_panel.visible = false
	add_child(log_panel)
	log_text = RichTextLabel.new()
	log_text.bbcode_enabled = true
	log_text.position = Vector2(24, 24)
	log_text.size = Vector2(612, 1030)
	log_text.scroll_following = true
	log_text.add_theme_font_override("normal_font", f_line)
	log_text.add_theme_font_override("italics_font", f_ital)
	log_text.add_theme_font_override("bold_font", f_bold)
	log_text.add_theme_font_size_override("normal_font_size", 26)
	log_text.add_theme_font_size_override("italics_font_size", 26)
	log_text.add_theme_font_size_override("bold_font_size", 26)
	log_panel.add_child(log_text)

## Lay the scene out for a stage w units wide (VH tall): the box, its text, choices and buttons.
func relayout(w: float) -> void:
	pw = maxf(w, VW)
	size = Vector2(pw, VH)
	plate_art.size = Vector2(pw, VH)
	var bw := 680.0 if pw <= VW + 1.0 else minf(pw - 160.0, 1500.0)
	var bx := (pw - bw) / 2.0
	box.position = Vector2(bx, 930)
	box.size = Vector2(bw, 300)
	text.position = Vector2(bx + 30, 970)
	text.size = Vector2(bw - 60, 226)
	nar_text.position = Vector2(bx + 30, 962)
	nar_text.size = Vector2(bw - 60, 234)
	more.position = Vector2(bx + bw - 46, 1190)
	choices.position = Vector2((pw - 600.0) / 2.0, 560)
	btns.position = Vector2(bx + bw - 320, 1236)
	var lw := minf(pw - 60.0, 1100.0)
	log_panel.position = Vector2((pw - lw) / 2.0, 110)
	log_panel.size = Vector2(lw, 1080)
	log_text.size = Vector2(lw - 48, 1030)
	queue_redraw()
	box.queue_redraw()
	plate_art.queue_redraw()

func _rich(p: Vector2, s: Vector2, fs: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = false
	r.scroll_active = false
	r.position = p
	r.size = s
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", f_line)
	r.add_theme_font_override("bold_font", f_bold)
	r.add_theme_font_size_override("normal_font_size", fs)
	r.add_theme_font_size_override("bold_font_size", fs)
	r.add_theme_font_override("italics_font", f_ital)
	r.add_theme_font_size_override("italics_font_size", fs)
	r.add_theme_color_override("default_color", BONE)
	r.add_theme_color_override("font_outline_color", Color(INK, 0.9))
	r.add_theme_constant_override("outline_size", 7)
	r.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	r.add_theme_constant_override("shadow_offset_x", 0)
	r.add_theme_constant_override("shadow_offset_y", 3)
	r.add_theme_constant_override("shadow_outline_size", 8)
	add_child(r)
	return r

## Iron plate box for choices and the log: dark plum body, steel rim, hard drop shadow.
func _iron_style(bg: Color, rim: Color, bw: int, r: int) -> StyleBoxFlat:
	var s := _style(bg, rim, bw, r)
	s.shadow_color = Color(0, 0, 0, 0.7)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 6)
	s.set_content_margin_all(14)
	return s

## The dialogue box (box's own draw, local coords): iron frame with a bevel, rivets and corner
## spikes around a plum panel that darkens downwards, a steel hairline inside.
func _draw_box() -> void:
	var w := box.size.x
	var h := box.size.y
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0, 0, 0, 0)
	sh.shadow_color = Color(0, 0, 0, 0.6)
	sh.shadow_size = 18
	sh.shadow_offset = Vector2(0, 8)
	sh.set_corner_radius_all(14)
	box.draw_style_box(sh, Rect2(0, 0, w, h))
	# corner spikes (cute metal, small)
	for c: Vector2 in [Vector2(0, 0), Vector2(w, 0), Vector2(0, h), Vector2(w, h)]:
		var d := Vector2(-1.0 if c.x == 0 else 1.0, -1.0 if c.y == 0 else 1.0)
		var tip: Vector2 = c + d * 16.0
		box.draw_colored_polygon(PackedVector2Array([c + Vector2(-d.x * 22, 0), tip, c + Vector2(0, -d.y * 22)]), IRON_LO)
		box.draw_colored_polygon(PackedVector2Array([c + Vector2(-d.x * 17, -d.y * 2), tip - d * 3.0, c + Vector2(-d.x * 2, -d.y * 17)]), IRON.lerp(IRON_HI, 0.35))
	var rim := StyleBoxFlat.new()
	rim.bg_color = IRON
	rim.border_color = IRON_LO
	rim.set_border_width_all(2)
	rim.set_corner_radius_all(12)
	box.draw_style_box(rim, Rect2(0, 0, w, h))
	# bevel: light top edge, dark bottom edge on the iron rim
	box.draw_line(Vector2(12, 3), Vector2(w - 12, 3), Color(IRON_HI, 0.85), 2.0)
	box.draw_line(Vector2(3, 12), Vector2(3, h - 12), Color(IRON_HI, 0.4), 2.0)
	box.draw_line(Vector2(12, h - 3), Vector2(w - 12, h - 3), Color(IRON_LO, 0.9), 2.0)
	# the panel: plum, darker at the bottom
	var ip := Rect2(10, 10, w - 20, h - 20)
	var top := Color("#2a1838")
	var bot := Color("#0f0816")
	box.draw_polygon(PackedVector2Array([ip.position, Vector2(ip.end.x, ip.position.y), ip.end, Vector2(ip.position.x, ip.end.y)]),
		PackedColorArray([top, top, bot, bot]))
	# inner shadow under the top rim, steel hairline, lit lower lip
	box.draw_rect(Rect2(ip.position, Vector2(ip.size.x, 6)), Color(0, 0, 0, 0.35))
	box.draw_rect(ip.grow(-6), Color(IRON_HI, 0.22), false, 1.0)
	box.draw_line(Vector2(ip.position.x, ip.end.y - 1), Vector2(ip.end.x, ip.end.y - 1), Color(LILAC, 0.18), 1.0)
	# rivets in the rim
	for p in [Vector2(14, 14), Vector2(w - 14, 14), Vector2(14, h - 14), Vector2(w - 14, h - 14), Vector2(w / 2, h - 5), Vector2(w / 2 - 170, h - 5), Vector2(w / 2 + 170, h - 5)]:
		_rivet(box, p, 5.0)

func _rivet(ci: CanvasItem, p: Vector2, r: float) -> void:
	ci.draw_circle(p + Vector2(0, 1.5), r, Color(0, 0, 0, 0.6))
	ci.draw_circle(p, r, IRON.lerp(IRON_HI, 0.25))
	ci.draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.45, Color(IRON_HI.lerp(Color.WHITE, 0.4), 0.9))

## The speaker's name plaque: an iron tab over the box's top rim, the name in chrome Pirata One
## tinted by the speaker's colour.
func _draw_plate() -> void:
	if not plate.visible or plate.text == "":
		return
	var nm := plate.text
	var col: Color = plate.get_theme_color("font_color") if plate.has_theme_color_override("font_color") else LILAC
	var fs := 44
	var tw := LetT.width(LetT.F.display, nm, fs)
	var maxw := 520.0
	var x := box.position.x + 20.0
	var r := Rect2(x, 892, minf(tw, maxw) + 60, 62)
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color("#1a1320")
	sh.border_color = col.darkened(0.2)
	sh.set_border_width_all(3)
	sh.set_corner_radius_all(8)
	sh.shadow_color = Color(0, 0, 0, 0.65)
	sh.shadow_size = 8
	sh.shadow_offset = Vector2(0, 5)
	plate_art.draw_style_box(sh, r)
	plate_art.draw_line(r.position + Vector2(8, 4), Vector2(r.end.x - 8, r.position.y + 4), Color(IRON_HI, 0.7), 2.0)
	plate_art.draw_rect(Rect2(r.position.x + 26, r.end.y - 11, r.size.x - 52, 3), Color(col, 0.85))   # speaker colour bar
	plate_art.draw_line(Vector2(r.position.x + 8, r.end.y - 4), r.end - Vector2(8, 4), Color(col, 0.35), 2.0)
	_rivet(plate_art, Vector2(r.position.x + 13, r.get_center().y), 4.0)
	_rivet(plate_art, Vector2(r.end.x - 13, r.get_center().y), 4.0)
	LetT.draw(plate_art, Vector2(r.position.x + 30, r.position.y + 44), nm, LetT.F.display, fs, col.lerp(Color.WHITE, 0.15), 0, {"fit": maxw, "shine": not reduce_motion})

func _style(bg: Color, border: Color, bw: int, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	s.shadow_color = Color(0, 0, 0, 0.6)
	s.shadow_size = 14
	return s

# ------------------------------------------------------------------ flow

func play(sc: Dictionary, f: Dictionary, player_name: String) -> void:
	scene = sc
	flags = f
	name_won = player_name
	stack = [{"steps": sc.get("steps", []), "i": 0}]
	shown.clear()
	mood.clear()
	speaker = ""
	lit = ""
	cg_tex = null
	cg_on = 0.0
	slam = {}
	card = {}
	log_lines.clear()
	log_open = false
	log_panel.visible = false
	auto = false
	bg_tex = _load_tex(BG_DEFAULT)
	bg_wide = null
	bg_tint = Color(0.62, 0.58, 0.66)
	visible = true
	_next()

func _next() -> void:
	waiting = ""
	choices.visible = false
	while true:
		if stack.is_empty():
			_end()
			return
		var top: Dictionary = stack[-1]
		if top.i >= top.steps.size():
			stack.pop_back()
			continue
		var s: Dictionary = top.steps[top.i]
		top.i += 1
		if _run(s):
			return

## Runs a step. True when it waits for the reader.
func _run(s: Dictionary) -> bool:
	match s.op:
		"title":
			card = {"kicker": s.kicker, "title": s.title, "t": 0.0}
			_show_box(false)
			waiting = "card"
			wait_left = 2.2
			_sfx("slam", -8.0)
			return true
		"nar":
			_say("", "", _fill(s.text))
			return true
		"line":
			var k := _cast_key(s.who)
			if s.mood != "":
				mood[k] = s.mood
			elif not mood.has(k):
				mood[k] = ""
			if CAST.has(k) and k != "you" and not k in shown:
				shown.append(k)
			_say(k, mood.get(k, ""), _fill(s.text), s.who)
			return true
		"choice":
			_show_choice(s.options)
			return true
		"if":
			stack.append({"steps": s.then if _cond(s.cond) else s["else"], "i": 0})
			return false
		"cmd":
			return _cmd(s.cmd, s.arg)
	return false

func _cmd(c: String, arg: String) -> bool:
	match c:
		"bg":
			bg_tint = Color(0.62, 0.58, 0.66)
			var key := arg
			if not _art("bg", key) and BG_VARIANT.has(key):
				bg_tint = Color(0.62, 0.58, 0.66) * BG_VARIANT[key][1]
				key = BG_VARIANT[key][0]
			var p := "res://assets/story/bg/%s.jpg" % key
			if not ResourceLoader.exists(p):
				p = "res://assets/story/bg/%s.png" % key
			if not ResourceLoader.exists(p):
				p = BG_FALLBACK.get(key, BG_DEFAULT)
			bg_tex = _load_tex(p)
			# a landscape painting of the same place (assets/story/bg_wide/<key>.jpg), used when the scene is wide
			bg_wide = _load_tex("res://assets/story/bg_wide/%s.jpg" % key)
		"cg":
			if arg == "off":
				cg_tex = null
			else:
				var p := "res://assets/story/cg/%s.jpg" % arg
				if not ResourceLoader.exists(p):
					p = "res://assets/story/cg/%s.png" % arg
				cg_tex = _load_tex(p) if ResourceLoader.exists(p) else null
				cg_t = 0.0
				if cg_tex != null:
					_flash(0.35)
		"show":
			var parts := arg.split(" ")
			var k := _cast_key(parts[0])
			if CAST.has(k) and not k in shown:
				shown.append(k)
			if parts.size() > 1:
				mood[k] = parts[1]
			if not k in shown:
				shown.append(k)
			lit = k
		"hide":
			shown.erase(_cast_key(arg))
		"shake":
			_shake(1.0)
		"flash":
			_flash(1.0)
		"sfx":
			_sfx(SFX_FALLBACK.get(arg, arg))
		"music":
			_music(arg)
		"wait":
			waiting = "wait"
			wait_left = float(arg)
			return true
		"slam":
			slam = {"text": _fill(arg), "t": 0.0}
			_show_box(false)
			_shake(1.4)
			_flash(0.8)
			_sfx("slam", 0.0)
			waiting = "slam"
			wait_left = 1.8
			return true
	return false

func _say(k: String, md: String, line: String, raw_who := "") -> void:
	speaker = k
	if k != "" and k in shown:
		lit = k
	_show_box(true)
	var nar := k == ""
	text.visible = not nar
	nar_text.visible = nar
	var lab: RichTextLabel = nar_text if nar else text
	lab.text = ("[i]%s[/i]" % line) if nar else line
	if nar:
		plate.text = ""
	else:
		var nm: String = CAST[k].name if CAST.has(k) else raw_who
		if k == "you":
			nm = name_won if name_won != "" else "Little Thirteen"
		plate.text = nm
		plate.add_theme_color_override("font_color", CAST[k].col if CAST.has(k) else LILAC)
	if md == "shout":
		_shake(0.5)
		lab.add_theme_font_size_override("normal_font_size", 38)
	else:
		var tk: int = [0, 3, 6][m.text_size()] if m != null and m.has_method("text_size") else 0   # Settings > Text size
		lab.add_theme_font_size_override("normal_font_size", (32 if nar else 33) + tk)
		lab.add_theme_font_size_override("italics_font_size", 32 + tk)
		lab.add_theme_font_size_override("bold_font_size", (32 if nar else 33) + tk)
	log_lines.append(("[color=#a08cb0][i]%s[/i][/color]" % line) if nar else ("[b]%s[/b]  %s" % [plate.text, line]))
	lab.visible_ratio = 0.0
	if tween != null:
		tween.kill()
	tween = create_tween()
	var base := 48.0 if md != "dark" else 34.0
	TW.add(tween, lab, m.cps(base) if m != null and m.has_method("cps") else base)   # Settings > Text speed
	if voices != null and not nar:
		voices.watch(lab, raw_who if raw_who != "" else k, md)
	waiting = "line"
	auto_wait = 0.0
	talk_bob = 0.0

func _typing() -> bool:
	var lab: RichTextLabel = nar_text if nar_text.visible else text
	return lab.visible_ratio < 1.0

func _finish_typing() -> void:
	if tween != null:
		tween.kill()
	text.visible_ratio = 1.0
	nar_text.visible_ratio = 1.0

func _show_box(on: bool) -> void:
	box.visible = on
	plate.visible = on
	text.visible = on and text.visible
	nar_text.visible = on and nar_text.visible
	more.visible = on
	if not on:
		text.visible = false
		nar_text.visible = false

func _show_choice(opts: Array) -> void:
	for ch in choices.get_children():
		ch.queue_free()
	for o in opts:
		var b := Button.new()
		b.text = o.text
		b.custom_minimum_size = Vector2(600, 84)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", f_line)
		b.add_theme_font_size_override("font_size", 32)
		b.add_theme_color_override("font_color", BONE)
		b.add_theme_color_override("font_hover_color", Color("#fff4d8"))
		b.add_theme_color_override("font_outline_color", INK)
		b.add_theme_constant_override("outline_size", 7)
		b.add_theme_stylebox_override("normal", _iron_style(Color("#231a2bf0"), IRON_HI, 3, 10))
		b.add_theme_stylebox_override("hover", _iron_style(Color("#33233ef2"), GOLD, 3, 10))
		b.add_theme_stylebox_override("pressed", _iron_style(Color("#412c4ef2"), GOLD, 4, 10))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(_pick.bind(o))
		choices.add_child(b)
	choices.visible = true
	waiting = "choice"

func _pick(o: Dictionary) -> void:
	for tg in o.tags:
		if tg.begins_with("flag:"):
			flags[tg.substr(5)] = true
		elif tg.begins_with("name:"):
			name_won = tg.substr(5)
			flags["name"] = name_won
	log_lines.append("[color=#f2c14e]> %s[/color]" % o.text)
	_sfx("q_tap", -6.0)
	stack.append({"steps": o.steps, "i": 0})
	_next()

func _cond(c: String) -> bool:
	if c.begins_with("!flag:"):
		return not flags.has(c.substr(6))
	if c.begins_with("flag:"):
		return flags.has(c.substr(5))
	return false

func _fill(s: String) -> String:
	var nm := name_won if name_won != "" else "Little Thirteen"
	return s.replace("{name}", nm).replace("{NAME}", nm.to_upper())

func _cast_key(who: String) -> String:
	var k := who.to_lower().strip_edges()
	if k.begins_with("sister"):
		return "vex"
	if k.begins_with("mother m"):
		return "mildew"
	if k.begins_with("mother v"):
		return "vorga"
	if k.begins_with("the unbroken"):
		return "hush"
	return k.split(" ")[0]

func _end() -> void:
	waiting = ""
	if voices != null:
		voices.watch(null, "")
	music.stop()
	visible = false
	finished.emit(flags)

func _skip() -> void:
	# a skip still applies the default (first) option of every choice left, so flags stay sensible
	_finish_typing()
	stack.clear()
	_end()

func _toggle_auto() -> void:
	auto = not auto
	btns.get_child(1).add_theme_color_override("font_color", GOLD if auto else LILAC)

func _toggle_log() -> void:
	log_open = not log_open
	log_panel.visible = log_open
	log_text.text = "\n\n".join(log_lines)

func advance() -> void:
	if log_open:
		_toggle_log()
		return
	match waiting:
		"line":
			if _typing():
				_finish_typing()
			else:
				_next()
		"slam", "card", "wait":
			if wait_left > 0.35:
				wait_left = 0.0

func _gui_input(e: InputEvent) -> void:
	if not visible:
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
		advance()
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		advance()
		get_viewport().set_input_as_handled()

# ------------------------------------------------------------------ juice

func _shake(a: float) -> void:
	if not reduce_motion:
		shake = maxf(shake, a)

func _flash(a: float) -> void:
	if not reduce_motion:
		flash = maxf(flash, a)

func _sfx(n: String, db := -4.0) -> void:
	var p := "res://assets/audio/%s.wav" % n
	if ResourceLoader.exists(p):
		sfx.stream = load(p)
		sfx.volume_db = db
		sfx.play()

func _music(key: String) -> void:
	var p := "res://assets/story/music/%s.ogg" % key
	if not ResourceLoader.exists(p):
		p = "res://assets/audio/%s.wav" % MUSIC_FALLBACK.get(key, "ambient")
	if not ResourceLoader.exists(p):
		return
	var s = load(p)
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	elif s is AudioStreamOggVorbis:
		s.loop = true
	music.stream = s
	music.volume_db = -16.0
	music.play()

func _art(kind: String, key: String) -> bool:
	return ResourceLoader.exists("res://assets/story/%s/%s.jpg" % [kind, key]) or ResourceLoader.exists("res://assets/story/%s/%s.png" % [kind, key])

func _load_tex(p: String) -> Texture2D:
	if p == "":
		return null
	if not tex_cache.has(p):
		tex_cache[p] = load(p) if ResourceLoader.exists(p) else null
	return tex_cache[p]

func _bust(k: String) -> Texture2D:
	if not CAST.has(k) or CAST[k].bust == "":
		return null
	var stem: String = CAST[k].bust
	var suf: String = FACE.get(mood.get(k, ""), "")
	var tx := _load_tex(stem + suf + ".png")
	return tx if tx != null else _load_tex(stem + ".png")

func _process(dt: float) -> void:
	if not visible:
		return
	t += dt
	cg_t += dt
	talk_bob += dt
	shake = maxf(0.0, shake - dt * 2.2)
	flash = maxf(0.0, flash - dt * 2.5)
	cg_on = move_toward(cg_on, 1.0 if cg_tex != null else 0.0, dt * 2.5)
	if not slam.is_empty():
		slam.t += dt
	if not card.is_empty():
		card.t += dt
	if waiting in ["slam", "card", "wait"]:
		wait_left -= dt
		if wait_left <= 0.0:
			if waiting == "slam":
				slam = {}
			if waiting == "card":
				card = {}
			_next()
	elif waiting == "line" and auto and not _typing():
		auto_wait += dt
		if auto_wait > 1.4:
			_next()
	more.modulate.a = 0.0 if waiting != "line" or _typing() else 0.6 + 0.4 * sin(t * 5.0)
	var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 14.0
	position = sh
	queue_redraw()
	if plate_art != null:
		plate_art.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-20, -20, pw + 40, VH + 40), INK)
	var bt := Color(minf(bg_tint.r, 1.0), minf(bg_tint.g, 1.0), minf(bg_tint.b, 1.0))
	if pw > VW + 1.0 and bg_wide != null:
		_cover(bg_wide, Rect2(0, 0, pw, VH), bt)
	elif pw > VW + 1.0 and bg_tex != null:
		# no landscape painting yet: the place, dimmed, across the window, and the painting whole in the
		# middle with soft edges (a portrait painting cropped to 16:9 lost two thirds of it, blurred)
		_cover(bg_tex, Rect2(0, 0, pw, VH), Color(bt.r * 0.55, bt.g * 0.52, bt.b * 0.6))
		var ts := Vector2(bg_tex.get_width(), bg_tex.get_height())
		var bw := VH * ts.x / ts.y
		var bx := (pw - bw) / 2.0
		draw_texture_rect(bg_tex, Rect2(bx, 0, bw, VH), false, bt)
		var ink0 := Color(0.03, 0.01, 0.05, 0.0)
		var ink1 := Color(0.03, 0.01, 0.05, 0.75)
		for sd in [0, 1]:
			var x0: float = bx if sd == 0 else bx + bw
			var x1: float = x0 + (70.0 if sd == 0 else -70.0)
			draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, VH), Vector2(x0, VH)]), PackedColorArray([ink1, ink0, ink0, ink1]))
	elif bg_tex != null:
		_cover(bg_tex, Rect2(0, 0, pw, VH), bt)
	# busts: speaker lit in the middle, others dim to the sides
	var others: Array = shown.filter(func(k): return k != lit)
	for i in others.size():
		var x := 150.0 if i % 2 == 0 else pw - 150.0
		if pw > VW + 1.0:
			x = pw * (0.24 if i % 2 == 0 else 0.76)
		_draw_bust(others[i], Vector2(x, 960), 0.78, Color(0.42, 0.38, 0.48), i % 2 == 1)
	if lit in shown:
		var talking := speaker == lit and _typing()
		var bob := 0.0 if reduce_motion or not talking else absf(sin(talk_bob * 9.0)) * 6.0
		var dim := Color.WHITE if speaker == lit or speaker == "you" else Color(0.82, 0.8, 0.86)
		_draw_bust(lit, Vector2(pw / 2, 960 - bob), 1.0, dim, false)
	if cg_on > 0.0 and cg_tex != null:
		var z := 1.0 if reduce_motion else 1.0 + minf(cg_t, 14.0) * 0.006
		var w := pw * z
		var h := VH * z
		draw_rect(Rect2(-20, -20, pw + 40, VH + 40), Color(0, 0, 0, cg_on))
		if pw > VW + 1.0:
			_cover(cg_tex, Rect2(0, 0, pw, VH), Color(0.3, 0.27, 0.34, cg_on))
			var ts := Vector2(cg_tex.get_width(), cg_tex.get_height())
			var ch := VH * z
			var cw := minf(ch * ts.x / ts.y, pw * z)
			ch = cw * ts.y / ts.x
			draw_texture_rect(cg_tex, Rect2((pw - cw) / 2, (VH - ch) / 2 - 40, cw, ch), false, Color(1, 1, 1, cg_on))
		else:
			_cover(cg_tex, Rect2((pw - w) / 2, (VH - h) / 2 - 80, w, h), Color(1, 1, 1, cg_on))
		draw_rect(Rect2(0, 840, pw, VH - 840), Color(0, 0, 0, 0.35 * cg_on))
	if not card.is_empty():
		_draw_card()
	if not slam.is_empty():
		_draw_slam()
	if flash > 0.0:
		draw_rect(Rect2(-20, -20, pw + 40, VH + 40), Color(1, 0.96, 0.9, flash * 0.6))

func _draw_bust(k: String, foot: Vector2, s: float, col: Color, flip: bool) -> void:
	var tx := _bust(k)
	if tx == null:
		return
	var w := 640.0 * s
	var h := w * tx.get_height() / tx.get_width()
	var r := Rect2(foot.x - w / 2, foot.y - h, w, h)
	if flip:
		draw_set_transform(Vector2(foot.x * 2, 0), 0.0, Vector2(-1, 1))
	draw_texture_rect(tx, r, false, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _cover(tx: Texture2D, r: Rect2, col: Color) -> void:
	var ts := Vector2(tx.get_width(), tx.get_height())
	var sc := maxf(r.size.x / ts.x, r.size.y / ts.y)
	var src_size := r.size / sc
	var src := Rect2((ts - src_size) / 2, src_size)
	draw_texture_rect_region(tx, r, src, col)

func _draw_card() -> void:
	var a := clampf(card.t / 0.4, 0.0, 1.0) * clampf((2.2 - card.t) / 0.4 + 0.3, 0.0, 1.0)
	draw_rect(Rect2(-20, -20, pw + 40, VH + 40), Color(0, 0, 0, 0.55 * a))
	_text_c(fonts.rocker, str(card.kicker).to_upper(), Vector2(pw / 2, 560), 28, Color(LILAC, a))
	var sc := 1.0 + maxf(0.0, 0.25 - card.t) * 2.0
	_text_c(fonts.metal, card.title, Vector2(pw / 2, 650), int(72 * sc), Color(BONE, a), 14)
	draw_rect(Rect2(pw / 2 - 160 * a, 680, 320 * a, 3), Color(GOLD, a))

func _draw_slam() -> void:
	var st: float = slam.t
	var s := 2.6 - minf(st / 0.12, 1.0) * 1.6 + (sin(st * 30.0) * 0.06 * maxf(0.0, 0.5 - st) if not reduce_motion else 0.0)
	var a := clampf((1.8 - st) / 0.3, 0.0, 1.0)
	draw_rect(Rect2(-20, -20, pw + 40, VH + 40), Color(0.1, 0, 0.05, 0.45 * a))
	# rays
	for i in 18:
		var ang := i * TAU / 18.0 + st * 0.6
		var p1 := Vector2(pw / 2, 600)
		var p2 := p1 + Vector2.from_angle(ang) * 900.0
		var p3 := p1 + Vector2.from_angle(ang + 0.08) * 900.0
		draw_colored_polygon(PackedVector2Array([p1, p2, p3]), Color(1, 0.4, 0.3, 0.12 * a))
	var txt: String = slam.text
	var fs := int(clampf(1100.0 / maxf(6.0, txt.length()), 60.0, 120.0) * s)
	_text_c(fonts.metal, txt, Vector2(pw / 2 + 6, 640 + 8), fs, Color(0, 0, 0, 0.8 * a), 0)
	_text_c(fonts.metal, txt, Vector2(pw / 2, 640), fs, Color(Color("#ff5a4a").lerp(BONE, 0.25), a), 18)

func _text_c(f: Font, s: String, p: Vector2, fs: int, col: Color, outline := 8) -> void:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if w > pw - 40:
		fs = int(fs * (pw - 40) / w)
		w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if outline > 0:
		draw_string_outline(f, Vector2(p.x - w / 2, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, Color(INK, col.a))
	draw_string(f, Vector2(p.x - w / 2, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
