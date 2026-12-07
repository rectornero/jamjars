extends Node
## Warm UI facade. main.gd calls these few hooks; everything else lives in scripts/warm/.
## Owner: the warm UI thread. Guide and licence notes: WARM-UI.md.
##
##   warm.build_date(root, id, bond)      the figure that leans and blushes, lamp light, your heartbeat
##   warm.make_choices(root)              the paper-card choices (tap, hold, drag closer)
##   warm.show_choices(opts, on_pick)     opts = [[text, hearts, steps, {"feel": "hold"|"drag"|"tap", "gate": "...", "met": bool}?], ...]
##   warm.set_mood(texture_path, mood)    cross-fade + a small reaction
##   warm.hearts(n)                       heartbeat thump, chime, a little more blush
##   warm.note(root, title, body, accent, on_close)   sealed handwritten note

const Portrait := preload("res://scripts/warm/warm_portrait.gd")
const Heart := preload("res://scripts/warm/heartbeat.gd")
const Choices := preload("res://scripts/warm/tactile_choices.gd")
const Light := preload("res://scripts/warm/warm_light.gd")
const Sfx := preload("res://scripts/warm/warm_sfx.gd")
const Note := preload("res://scripts/warm/note_card.gd")

## Small margin notes when they catch you looking. UI flourish, not dialogue.
const CAUGHT := ["caught you looking", "…hm?", "you're staring", "(a small smile)", "…what?"]

var main: Node
var sfx: Node
var portrait: Control
var heart: Control
var light: Control
var choices: VBoxContainer

var _id := ""
var _mood := "neutral"
var _bond := 0.0          # 0..1, how far the route has come
var _gained := 0          # hearts gained on this screen
var _hold := 0.0          # live warmth from a hold or a drag, 0..1
var _close := 0.0         # 0..1, how close they stand (grows with touch choices)
var _beat_until := 0      # msec: the heartbeat can be heard until then
var _caught := 0
var _heart_named := false


func _ready() -> void:
	sfx = Sfx.new()
	add_child(sfx)
	apply_volume()
	if main != null and main.get("settings") != null and main.settings.has_signal("changed"):
		main.settings.changed.connect(apply_volume)


func apply_volume() -> void:
	var v := 0.8
	if main != null and main.get("settings") != null:
		v = float(main.settings.get_value("master_volume"))
	sfx.setup(linear_to_db(maxf(v, 0.0001)))


func reduced() -> bool:
	return main != null and main.has_method("_reduced") and bool(main._reduced())


func _alive(n) -> bool:
	return n != null and is_instance_valid(n) and not n.is_queued_for_deletion()


# --- Date screen ---------------------------------------------------------

func build_date(root: Control, id: String, bond: float) -> Control:
	_id = id
	_bond = clampf(bond, 0.0, 1.0)
	_gained = 0
	_hold = 0.0
	_close = 0.0
	_mood = "neutral"
	# Closer than the old full-length figure: near enough to see a blush.
	portrait = Portrait.new()
	portrait.position = Vector2(640, 14)
	portrait.size = Vector2(546, 940)
	portrait.pivot_offset = Vector2(273, 240)
	portrait.setup(load(_fig(id, "neutral")), id, reduced())
	portrait.noticed.connect(_on_noticed)
	root.add_child(portrait)
	light = Light.new()
	light.set_anchors_preset(Control.PRESET_FULL_RECT)
	light.setup(reduced())
	root.add_child(light)
	# Your own heart, resting on the corner of the page.
	heart = Heart.new()
	heart.position = Vector2(1146, 446)
	heart.z_index = 5
	heart.setup(reduced())
	heart.beat.connect(_on_beat)
	root.add_child(heart)
	if not _heart_named and main != null:
		# say once whose heart it is, then let it speak for itself
		_heart_named = true
		var cap := Label.new()
		cap.text = "your heart"
		cap.add_theme_font_override("font", main.f_hand)
		cap.add_theme_font_size_override("font_size", main._fs(22))
		cap.add_theme_color_override("font_color", Color("#f5e9d4"))
		cap.add_theme_color_override("font_outline_color", Color("#22152f"))
		cap.add_theme_constant_override("outline_size", 6)
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cap.position = Vector2(1136, 428)
		cap.rotation_degrees = 0.0 if reduced() else -5.0
		cap.z_index = 5
		root.add_child(cap)
		var tw := cap.create_tween()
		tw.tween_interval(6.0)
		tw.tween_property(cap, "modulate:a", 0.0, 1.2)
		tw.tween_callback(cap.queue_free)
	_refresh()
	return portrait


func _fig(id: String, m: String) -> String:
	var p := "res://assets/figures/%s_%s.png" % [id, m]
	return p if ResourceLoader.exists(p) else "res://assets/figures/%s_neutral.png" % id


func set_mood(tex_path: String, m: String) -> void:
	if not _alive(portrait):
		return
	_mood = m
	portrait.set_texture(load(tex_path))
	portrait.react(m)
	_refresh()


func _refresh() -> void:
	var flustered := 1.0 if _mood == "flustered" else 0.0
	if _alive(portrait):
		var base := clampf(_bond * 0.2 + _gained * 0.07 + flustered * 0.3, 0.0, 0.75)
		portrait.set_blush(clampf(maxf(base, _hold * 0.95), 0.0, 1.0))
	if _alive(heart):
		heart.set_level(clampf(0.12 + _bond * 0.25 + _gained * 0.08 + _hold * 0.6 + flustered * 0.2, 0.0, 1.0))
	if _alive(light):
		light.set_warmth(clampf(0.25 + _bond * 0.3 + _gained * 0.06 + _hold * 0.35, 0.0, 1.0))


func _step_closer(amount: float) -> void:
	_close = clampf(_close + amount, 0.0, 1.0)
	if not _alive(portrait):
		return
	var s := 1.0 + 0.09 * _close
	if reduced():
		portrait.scale = Vector2(s, s)
	else:
		create_tween().tween_property(portrait, "scale", Vector2(s, s), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func hearts(n: int) -> void:
	if n <= 0:
		return
	_gained += n
	_beat_until = Time.get_ticks_msec() + 3500
	sfx.play("chime", 1.0 + 0.06 * float(n - 1))
	if _alive(heart):
		heart.thump(n)
	_refresh()


func _on_beat() -> void:
	if Time.get_ticks_msec() < _beat_until:
		sfx.play("thump")


func _on_noticed() -> void:
	sfx.play("pop", 1.15)
	_beat_until = Time.get_ticks_msec() + 2200
	if _alive(heart):
		heart.thump(1)
	if main == null or not _alive(portrait):
		return
	var l := Label.new()
	l.text = CAUGHT[_caught % CAUGHT.size()]
	_caught += 1
	l.add_theme_font_override("font", main.f_hand)
	l.add_theme_font_size_override("font_size", main._fs(26))
	l.add_theme_color_override("font_color", Color("#f5e9d4"))
	l.add_theme_color_override("font_outline_color", Color("#22152f"))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = portrait.position + Vector2(40, 96)
	l.rotation_degrees = 0.0 if reduced() else -4.0
	l.z_index = 4
	portrait.get_parent().add_child(l)
	var tw := l.create_tween()
	if not reduced():
		tw.tween_property(l, "position:y", l.position.y - 22.0, 2.2)
		tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(1.4)
	else:
		tw.tween_interval(2.2)
	tw.tween_callback(l.queue_free)


# --- Choices ----------------------------------------------------------------

func make_choices(root: Control) -> VBoxContainer:
	choices = Choices.new()
	choices.setup({"body": main.f_body, "hand": main.f_hand, "title": main.f_title}, reduced(), Callable(main, "_fs"))
	choices.position = Vector2(80, 150)
	choices.size = Vector2(620, 300)
	choices.warmth.connect(_on_warmth)
	root.add_child(choices)
	return choices


func show_choices(opts: Array, on_pick: Callable) -> void:
	if not _alive(choices):
		return
	var cb := func(o):
		_picked(o)
		on_pick.call(o)
	choices.show_options(opts, cb, Callable(main, "_txt"))
	# keep the stack above the page, however tall the cards are
	var h: float = choices.get_combined_minimum_size().y
	choices.position.y = clampf(486.0 - h, 8.0, 150.0)
	sfx.play("rustle")


func _picked(o) -> void:
	var feel := "tap"
	if o is Array and o.size() > 0:
		feel = Choices.kind_for(str(o[0]))
		if o.size() > 3 and o[3] is Dictionary and o[3].has("feel"):
			feel = str(o[3].feel)
	sfx.play("pop")
	if feel != "tap":
		_step_closer(0.34)
		_beat_until = Time.get_ticks_msec() + 3000
		if _alive(heart):
			heart.thump(1)
	_hold = 0.0
	_refresh()


func _on_warmth(level: float) -> void:
	if level > 0.0:
		_beat_until = Time.get_ticks_msec() + 1500
	var q := snappedf(level, 0.1)
	if q == _hold:
		return
	if _hold == 0.0 and q > 0.0:
		sfx.play("hum")
	_hold = q
	_refresh()


# --- Notes -----------------------------------------------------------------

func note(root: Control, title: String, body: String, accent: Color, on_close: Callable) -> void:
	var nc := Note.new()
	root.add_child(nc)
	nc.sound.connect(func(n): sfx.play(n))
	nc.show_note(title, body, accent, reduced(), on_close)
