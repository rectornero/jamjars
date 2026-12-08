extends Control
## The diary (Nero, 7 Dec 22:15 "Sneak first, then they share it"; 22:41-22:42 you see them writing in it at the end
## of each day, and again after the night if there is one). Words: diary_text.gd. Numbers OK'd by Nero 23:02 UTC.
##   mode "beat":  the end of the day. They write; before trust they catch you looking and tuck it away (that hiding
##                 spot is where the next sneak starts); after trust they turn the page to you.
##   mode "read":  sneaking a read in their rest place: footsteps come closer the longer you stay, three distractions
##                 (each once, each weaker), put it back any time and keep what you read. Seen: closeness -10, a short
##                 honest talk, that diary locked for three evenings, and they remember it.
##   mode "shared": once close (closeness 80, 8 hearts) they hand it to you, and it opens freely from then on.
## Save keys (warm UI): save.diary[id] = {entries, read, shared, lock, seen, handed}; save.overflow[id][need].
## Owner: the warm UI thread.

signal finished
signal sound(sfx_name: String, pitch: float)

const T := preload("res://scripts/warm/diary_text.gd")
const N := preload("res://scripts/needs.gd")
const Talk := preload("res://scripts/warm/talk_card.gd")

var mode := "beat"
var id := ""
var who := ""
var player := "You"
var save: Dictionary = {}
var fonts: Dictionary = {}
var fscale := 1.0
var reduced := false
var on_save := Callable()        # main._save
var pages: Array = []            # beat: [{"light": "lamp"|"morning", "text": entry text}]

var _t := 0.0
var _page := 0
var _gauge := 0.0                # 0..1: their footsteps, coming back
var _stay := 0.0
var _used := 0                   # distractions used this read
var _shown: Array = []           # entry indexes shown in this read
var _ix := 0
var _busy := false
var _done := false
var _buttons: Array = []
var _warn := ""


# --- the diary's state in the save ---------------------------------------------------

static func state(sv: Dictionary, pid: String) -> Dictionary:
	if not (sv.get("diary") is Dictionary):
		sv["diary"] = {}
	var st: Dictionary = sv.diary.get(pid, {})
	for k in {"entries": [], "read": 0, "shared": false, "lock": -1, "seen": 0, "handed": false}:
		if not st.has(k):
			st[k] = {"entries": [], "read": 0, "shared": false, "lock": -1, "seen": 0, "handed": false}[k]
	sv.diary[pid] = st
	return st


static func can_share(sv: Dictionary, pid: String) -> bool:
	var nd: Dictionary = N.get_needs(sv, pid)
	return int(nd.get("closeness", 0)) >= T.SHARE_CLOSENESS and int((sv.get("hearts", {}) as Dictionary).get(pid, 0)) >= T.SHARE_HEARTS


## none (no diary yet for them) | empty | locked | handover | shared | sneak
static func mode_of(sv: Dictionary, pid: String) -> String:
	if not T.has(pid):
		return "none"
	var st := state(sv, pid)
	if bool(st.shared):
		return "shared"
	if can_share(sv, pid):
		return "handover"
	if int(st.lock) > int(sv.get("evenings", 0)):
		return "locked"
	if (st.entries as Array).is_empty():
		return "empty"
	return "sneak"


## Today's entry (or entries): what you did together, coloured by a need left very low or running over.
static func write(sv: Dictionary, pid: String, act: String) -> Array:
	if not T.has(pid):
		return []
	var st := state(sv, pid)
	var words: Dictionary = T.of(pid).entries
	var nd: Dictionary = N.get_needs(sv, pid)
	var kind: String = {"help": "help", "rest": "rest", "game": "game", "night": "date"}.get(act, "date")
	var streak := 0
	var fr: Dictionary = N.fray(sv, pid)
	for k in fr:
		streak = maxi(streak, int(fr[k]))
	var low := false
	for k in nd:
		if int(nd[k]) <= 15:
			low = true
	if streak >= 3:
		kind = "coping"
	elif low:
		kind = "fray"
	else:
		if not (sv.get("overflow") is Dictionary):
			sv["overflow"] = {}
		var ov: Dictionary = sv.overflow.get(pid, {})
		for k in nd:
			if int(nd[k]) >= 90 and not bool(ov.get(k, false)):
				ov[k] = true
				kind = "overflow"
				break
		sv.overflow[pid] = ov
	var out: Array = []
	var ev := int(sv.get("evenings", 0))
	out.append({"e": ev, "k": kind, "t": String(words.get(kind, words.date))})
	if act == "night" and words.has("night"):
		out.append({"e": ev, "k": "night", "t": String(words.night)})
	for x in out:
		(st.entries as Array).append(x)
	return out


# --- building the screen ---------------------------------------------------------------

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 40
	if mode == "read":
		var st := state(save, id)
		_ix = clampi(int(st.read), 0, maxi((st.entries as Array).size() - 1, 0))
		_shown.append(_ix)
		st.read = maxi(int(st.read), _ix + 1)   # what you read, you keep
		_build_read_buttons()
	elif mode == "shared":
		var st2 := state(save, id)
		_ix = maxi((st2.entries as Array).size() - 1, 0)
		_build_shared_buttons()
	sound.emit("rustle", 1.0)


func _btn(text: String, at: Vector2, cb: Callable, w := 230.0) -> Button:
	var b := Button.new()
	b.text = text
	b.position = at
	b.size = Vector2(w, 40)
	b.focus_mode = Control.FOCUS_ALL
	if fonts.has("body"):
		b.add_theme_font_override("font", fonts.body)
	b.add_theme_font_size_override("font_size", int(round(15 * fscale)))
	b.pressed.connect(cb)
	add_child(b)
	_buttons.append(b)
	return b


func _build_read_buttons() -> void:
	_btn("Read on", Vector2(830, 560), _read_on, 180.0)
	_btn("Put it back", Vector2(1020, 560), _put_back, 180.0)
	var ds: Array = T.DISTRACT.get(id, [])
	for i in ds.size():
		var b := _btn(String(ds[i]), Vector2(60 + i * 250, 620), _distract.bind(i), 240.0)
		b.tooltip_text = "Buys a little time. Each works once, and each a bit less than the last."


func _build_shared_buttons() -> void:
	_btn("‹ Earlier", Vector2(640, 600), func(): _turn(-1), 150.0)
	_btn("Later ›", Vector2(800, 600), func(): _turn(1), 150.0)
	_btn("Close", Vector2(1020, 600), _close, 160.0)


# --- reading -----------------------------------------------------------------------

func _entries() -> Array:
	return state(save, id).entries


func _turn(d: int) -> void:
	_ix = clampi(_ix + d, 0, maxi(_entries().size() - 1, 0))
	sound.emit("rustle", 1.1)
	queue_redraw()


func _read_on() -> void:
	if _busy:
		return
	var st := state(save, id)
	if _ix < _entries().size() - 1:
		_ix += 1
		_shown.append(_ix)
		st.read = maxi(int(st.read), _ix + 1)
		sound.emit("rustle", 1.05)
	_gauge += 0.08      # turning a page makes a sound too
	queue_redraw()


func _distract(i: int) -> void:
	if _busy or i >= _buttons.size():
		return
	var b: Button = _buttons[2 + i]
	b.disabled = true
	_gauge = maxf(0.0, _gauge - [0.35, 0.24, 0.15][mini(_used, 2)])
	_used += 1
	_warn = "...hm? What was that?"
	sound.emit("pop", 0.8)
	queue_redraw()


func _put_back() -> void:
	_save()
	_close()


func _caught() -> void:
	_busy = true
	for b in _buttons:
		b.disabled = true
	var st := state(save, id)
	N.nudge(save, id, "closeness", -T.CAUGHT_CLOSENESS)
	st.lock = int(save.get("evenings", 0)) + T.LOCK_EVENINGS
	st.seen = int(st.seen) + 1
	_save()
	sound.emit("pop", 0.7)
	var tc := Talk.new()
	tc.setup(T.of(id).caught, who, player, "Caught", fonts, fscale, reduced)
	tc.finished.connect(_close)
	add_child(tc)


func _save() -> void:
	if on_save.is_valid():
		on_save.call()


func _close() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


func _gui_input(e: InputEvent) -> void:
	if mode == "beat" and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_beat_next()


func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if mode == "beat" and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		_beat_next()
	elif mode != "beat" and e.keycode == KEY_ESCAPE and not _busy:
		get_viewport().set_input_as_handled()
		if mode == "read":
			_put_back()
		else:
			_close()


func _beat_next() -> void:
	if _t < 0.6 and not reduced:
		return
	_page += 1
	_t = 0.0
	if _page >= pages.size():
		_close()
	else:
		sound.emit("rustle", 1.0)
		queue_redraw()


## The footsteps fill faster the longer you stay: the first lines are safe, the last are a gamble.
func _process(delta: float) -> void:
	_t += delta
	if mode == "read" and not _busy:
		_stay += delta
		_gauge += delta * (0.035 + 0.02 * _stay)
		if _gauge >= 1.0:
			_caught()
		elif _gauge > 0.72:
			_warn = "Footsteps on the stairs."
		elif _warn != "" and _gauge < 0.5 and _t > 2.0:
			_warn = ""
	queue_redraw()


# --- drawing ---------------------------------------------------------------------------

func _hand() -> Font:
	return fonts.get("hand", ThemeDB.fallback_font)


func _draw_book(text: String, head: String, warm: float) -> void:
	var book := Rect2(250, 120, 780, 420)
	draw_rect(book.grow(10), Color("#5a3a2a"))
	draw_rect(book, Color("#f3e6cc").lerp(Color("#fff1d8"), warm))
	draw_line(Vector2(640, 126), Vector2(640, 534), Color(0.4, 0.3, 0.25, 0.4), 2.0)
	for i in 11:
		draw_line(Vector2(670, 196 + i * 30), Vector2(1004, 196 + i * 30), Color(0.5, 0.6, 0.8, 0.18), 1.0)
		draw_line(Vector2(276, 196 + i * 30), Vector2(612, 196 + i * 30), Color(0.5, 0.6, 0.8, 0.18), 1.0)
	var f := _hand()
	draw_string(f, Vector2(280, 176), head, HORIZONTAL_ALIGNMENT_LEFT, 330, int(24 * fscale), Color("#7a4a5a"))
	draw_multiline_string(f, Vector2(676, 190), text.replace("{name}", player) + "\n— " + String(T.of(id).get("sign", "")),
		HORIZONTAL_ALIGNMENT_LEFT, 330, int(24 * fscale), 11, Color("#2b1d2e"))


func _draw() -> void:
	var f := _hand()
	match mode:
		"beat":
			if _page >= pages.size():
				return
			var pg: Dictionary = pages[_page]
			var morning := String(pg.get("light", "lamp")) == "morning"
			var a := 1.0 if reduced else clampf(_t / 0.5, 0.0, 1.0)
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.1, 0.06, 0.12, 0.55 * a) if not morning else Color(1.0, 0.86, 0.6, 0.35 * a))
			var lamp := Vector2(330, 260)
			for i in 7:
				draw_circle(lamp, 260.0 - i * 34.0, Color(1.0, 0.78, 0.45, 0.05 * a))
			var d: Dictionary = T.of(id)
			var shared := bool(state(save, id).shared)
			var line := "%s writes in her diary, %s." % [who, String(d.get("where", "by the lamp"))]
			if morning:
				line = "Morning light. %s is writing again, about the night, smiling at the page." % who
			draw_string(f, Vector2(0, 90), line, HORIZONTAL_ALIGNMENT_CENTER, 1280, int(30 * fscale), Color("#fff3e0") if not morning else Color("#3a2430"))
			if shared:
				_draw_book(String(pg.get("text", "")), "Evening %d" % int(save.get("evenings", 0)) if not morning else "The morning after", 1.0 if morning else 0.3)
				draw_string(f, Vector2(0, 600), "She turns the page so you can read it.", HORIZONTAL_ALIGNMENT_CENTER, 1280, int(24 * fscale), Color("#fff3e0") if not morning else Color("#3a2430"))
			else:
				# a closed little book and a pen at work; you can't read it from here
				var bk := Rect2(520, 250, 240, 170)
				draw_rect(bk.grow(6), Color("#5a3a2a"))
				draw_rect(bk, Color("#f3e6cc"))
				var px := 560.0 + fmod(_t * 120.0, 160.0) if not reduced else 620.0
				for i in 4:
					draw_line(Vector2(546, 290 + i * 26), Vector2(minf(px, 730.0) if i == int(_t * 0.75) % 4 else 730.0, 290 + i * 26), Color(0.3, 0.3, 0.45, 0.35), 2.0)
				draw_line(Vector2(px, 300 + (int(_t * 0.75) % 4) * 26 - 16), Vector2(px + 24, 300 + (int(_t * 0.75) % 4) * 26 - 50), Color("#2b1d2e"), 4.0)
				if _t > 2.0 or reduced:
					draw_string(f, Vector2(0, 520), "She catches you looking, closes it with a small smile, and tucks it away %s." % String(d.get("hide", "")), HORIZONTAL_ALIGNMENT_CENTER, 1280, int(26 * fscale), Color("#fff3e0") if not morning else Color("#3a2430"))
			draw_string(f, Vector2(0, 690), "click to go on", HORIZONTAL_ALIGNMENT_CENTER, 1280, int(20 * fscale), Color(1, 0.95, 0.85, 0.7) if not morning else Color(0.25, 0.15, 0.2, 0.7))
		"read":
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.08, 0.05, 0.1, 0.6))
			var es := _entries()
			var e: Dictionary = es[_ix] if _ix < es.size() else {"t": "", "e": 0}
			_draw_book(String(e.get("t", "")), "Evening %d" % int(e.get("e", 0)), 0.0)
			draw_string(f, Vector2(250, 100), "Her diary. %d of %d. She's only in the next room." % [_ix + 1, es.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * fscale), Color("#fff3e0"))
			# their footsteps, coming back along the floor toward the book
			var steps := int(floor(_gauge * 10.0))
			for i in 10:
				var c := Color(1.0, 0.55, 0.5, 0.9) if i < steps else Color(1, 1, 1, 0.12)
				var p := Vector2(80 + i * 62, 586 + (8 if i % 2 == 0 else -8))
				draw_circle(p, 9.0, c)
				draw_circle(p + Vector2(0, -15), 6.0, c)
			draw_string(f, Vector2(80, 560), "Footsteps", HORIZONTAL_ALIGNMENT_LEFT, -1, int(20 * fscale), Color("#fff3e0"))
			if _warn != "":
				draw_string(f, Vector2(0, 80), _warn, HORIZONTAL_ALIGNMENT_CENTER, 1280, int(28 * fscale), Color("#ffb0a0"))
		"shared":
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.12, 0.08, 0.1, 0.5))
			var es2 := _entries()
			if es2.is_empty():
				_draw_book("Nothing written yet. She says she'll write about tonight.", "", 0.4)
			else:
				var e2: Dictionary = es2[_ix]
				_draw_book(String(e2.get("t", "")), "Evening %d" % int(e2.get("e", 0)), 0.4)
			draw_string(f, Vector2(250, 100), "Her diary, handed to you. %d of %d." % [_ix + 1, maxi(es2.size(), 1)], HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * fscale), Color("#fff3e0"))
