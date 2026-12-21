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
##   warm.hub(id) -> bool                  the evening page in their own room (false: main draws its list page)
##   warm.place(id, place) -> Dictionary   a date place: the game's own, or their seaside spot / hot spring (shore.gd)
##   warm.place_line(id, place) -> String  their first line there
##   warm.diary_beat(id, act, then) -> bool  the end of the day: they write in their diary (true: it calls `then` after)

const Resort := preload("res://scripts/features/resort.gd")
const Plans := preload("res://scripts/features/plans.gd")
const Leanings := preload("res://scripts/features/leanings.gd")
const Portrait := preload("res://scripts/warm/warm_portrait.gd")
const Overflow := preload("res://scripts/warm/overflow.gd")
const Heart := preload("res://scripts/warm/heartbeat.gd")
const Choices := preload("res://scripts/warm/tactile_choices.gd")
const Light := preload("res://scripts/warm/warm_light.gd")
const Sfx := preload("res://scripts/warm/warm_sfx.gd")
const Note := preload("res://scripts/warm/note_card.gd")
const Hub := preload("res://scripts/warm/hub.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const O := preload("res://scripts/outfits.gd")
const Shore := preload("res://scripts/warm/shore.gd")
const Keep := preload("res://scripts/warm/keepsakes.gd")
const Diary := preload("res://scripts/warm/diary.gd")
const DiaryText := preload("res://scripts/warm/diary_text.gd")
const NightPlaces := preload("res://scripts/warm/night_places.gd")

## Small margin notes when they catch you looking. UI flourish, not dialogue.
const CAUGHT := ["caught you looking", "…hm?", "you're staring", "(a small smile)", "…what?"]

var main: Node
var sfx: Node
var portrait: Control
var overflow: ColorRect          # the soft world when her feelings overflow (overflow.gd)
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
	sfx.setup(0.0)   # master and sound volume are applied on the buses (settings sliders, main._apply_volume)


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
	overflow = Overflow.new()
	overflow.reduced = reduced()
	root.add_child(overflow)
	portrait = Portrait.new()
	portrait.position = Vector2(640, 14)
	portrait.size = Vector2(546, 940)
	portrait.pivot_offset = Vector2(273, 240)
	portrait.setup(load(_fig(id, "neutral")), id, reduced())
	portrait.noticed.connect(_on_noticed)
	root.add_child(portrait)
	light = Light.new()
	light.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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


# --- The evening page ("the character is the interface") ----------------------

## Which room someone's evening page uses, when it is not their own id (e.g. a guest borrowing a room).
var room_alias := {}
var hub_page: Control


## Called by main._pick_place right after _clear(). Builds the evening page in their own room and returns
## true; returns false (and main draws its list page) when they have no room yet or the player chose the
## list. The page changes no rule: every choice goes to main's own functions.
func hub(id: String) -> bool:
	if main == null or not D.CAST.has(id):
		return false
	var room_id := String(room_alias.get(id, id))
	if not Hub.has_room(room_id):
		return false
	if bool(main.save.get("hub_list", false)):
		_room_chip.call_deferred(id)
		return false
	hub_page = Hub.new()
	hub_page.setup(hub_ctx(id, room_id), {"title": main.f_title, "body": main.f_body, "hand": main.f_hand},
		reduced(), float(main.settings.get_value("text_scale")), bool(main.settings.get_value("high_contrast")))
	hub_page.go_out.connect(func(pid): main._start_date(id, pid))
	hub_page.care.connect(func(which): main._start_care(id, which))
	hub_page.minigame.connect(func(): main._minigame(id))
	hub_page.night_at.connect(func(pl):     # where the night happens (door_night.gd reads it)
		if not (main.save.get("night_place") is Dictionary):
			main.save["night_place"] = {}
		main.save.night_place[id] = pl)
	hub_page.night.connect(func(): main._start_night(id))
	hub_page.talked.connect(func(sc):
		if not (main.save.get("keepsakes_seen") is Dictionary):
			main.save["keepsakes_seen"] = {}
		var seen: Array = main.save.keepsakes_seen.get(id, [])
		if not seen.has(sc):
			seen.append(sc)
		main.save.keepsakes_seen[id] = seen
		main._save())
	hub_page.nook_heard.connect(func(key, count):     # the small things: which line comes next time (nothing else)
		if not (main.save.get("nooks") is Dictionary):
			main.save["nooks"] = {}
		var mine: Dictionary = main.save.nooks.get(id, {})
		mine[key] = count
		main.save.nooks[id] = mine
		main._save())
	hub_page.diary_open.connect(func(): open_diary(id))
	hub_page.log_open.connect(func(): main._open_log(func(): main._pick_place(id)))
	hub_page.outfit.connect(func(o): main._set_outfit(id, o))
	hub_page.back.connect(func(): main._pick_date())
	hub_page.list_view.connect(func():
		main.save["hub_list"] = true
		main._save()
		main._pick_place(id))
	hub_page.sound.connect(func(n, p): sfx.play(n, p))
	hub_page.moved.connect(func(sc):     # the place you were last in with them is where you find them next time
		if not (main.save.get("hub_scene") is Dictionary):
			main.save["hub_scene"] = {}
		main.save.hub_scene[id] = sc)
	main.root.add_child(hub_page)
	return true


## Everything the page shows, read from the game's own data. Nothing here writes to the save.
func hub_ctx(id: String, room_id := "") -> Dictionary:
	var c: Dictionary = D.CAST[id]
	var E = D.EXTRA[id]
	var save: Dictionary = main.save
	var places: Array = []
	for pid in D.PLACE_ORDER:
		var pl: Dictionary = D.PLACES[pid]
		places.append({"id": pid, "name": String(pl.name), "line": String(pl.get("line", "")), "fav": String(c.fav) == pid, "bg": String(pl.get("bg", ""))})
	var shore_names := {}
	var night_lines := {}
	for sid in Shore.IDS:          # their own seaside spot and hot spring (Nero 22:38)
		var sp: Dictionary = Shore.place(id, sid)
		if not sp.is_empty():
			places.append({"id": sid, "name": String(sp.name), "line": String(sp.line), "fav": false, "bg": String(sp.get("bg", ""))})
			shore_names[sid] = String(sp.name)
	for rid in Resort.open_places(save):   # the resort grows as the leave goes on (scripts/features/resort.gd)
		var rp: Dictionary = Resort.place(rid)
		places.append({"id": rid, "name": String(rp.name), "line": String(rp.line), "fav": Resort.loves(id, rid), "new": Resort.is_new(save, rid), "bg": String(rp.get("bg", ""))})
	var inv: Dictionary = Plans.invite(save, id)   # together: her plan for tonight goes at the top
	if not inv.is_empty():
		places.push_front({"id": Plans.ID, "name": String(inv.name), "line": String(inv.line), "fav": false, "new": true})
	var mine := Leanings.yours(save)   # your sort of place, from your guest card (scripts/features/leanings.gd)
	var yours_hello := ""
	for pl in places:
		if String(pl.id) == mine and mine != "":
			pl["yours"] = true
			yours_hello = Leanings.hello(save, id, String(pl.name))
	for npl in NightPlaces.PLACES:
		night_lines[npl] = String(NightPlaces.of(id, npl).open)
	var dst: Dictionary = Diary.state(save, id) if DiaryText.has(id) else {}
	var dmode := Diary.mode_of(save, id)
	var nd: Dictionary = N.get_needs(save, id)
	var needs: Array = []
	for n in N.defs(id):
		needs.append({"key": n.key, "label": n.label, "shared": n.shared, "blurb": String(n.get("blurb", "")), "value": int(nd.get(n.key, N.START))})
	var mi: Array = main.MINI.get(id, [])
	var used: bool = int(save.mg.get(id, -1)) == main.step(id) and main.step(id) < D.route(id).size()
	var nights := N.nights(save, id)
	var g: Dictionary = N.gate(id, save)
	var outfits: Array = O.list(id)
	var labels := {}
	for o in outfits:
		labels[o] = O.label(o)
	var figs := {}
	var wearing: String = main._outfit_of(id)
	for m in ["neutral", "bright", "flustered", "dozing"]:
		figs[m] = O.path(id, m, wearing)
	var consts: Dictionary = (E as Script).get_script_constant_map() if E is Script else {}
	return {
		"id": id, "room": room_id if room_id != "" else id, "name": String(c.name), "color": String(c.get("color", "#e8b45a")),
		"player": main._pname(), "hearts": main.hearts(id), "places": places,
		"yours_mode": Leanings.mark_mode, "yours_hello": yours_hello,
		"help": String(E.CARE.help.title), "rest": String(E.CARE.rest.title),
		"mini": {"name": String(mi[0]) if mi.size() > 0 else "", "label": String(mi[1]) if mi.size() > 1 else "", "used": used} if not mi.is_empty() else {},
		"needs": needs,
		"gate": {"open": bool(g.open), "has": N.opps(save, id) >= 1, "ended": nights >= N.STORY_NIGHTS, "night": nights + 1, "max": N.STORY_NIGHTS,
			"conds": N.conditions(id, save)},
		"outfits": outfits, "outfit": wearing, "outfit_labels": labels,
		"figures": figs,
		"lines": consts.get("HUB", {}),
		"scene": String((save.get("hub_scene", {}) as Dictionary).get(id, "together")) if save.get("hub_scene") is Dictionary else "together",
		"shore_names": shore_names, "night_lines": night_lines,
		"items": Keep.ITEMS.get(id, {}),
		"nooks_heard": nooks_heard(id),
		"seen": ((save.get("keepsakes_seen", {}) as Dictionary).get(id, []) as Array).duplicate() if save.get("keepsakes_seen") is Dictionary else [],
		"diary": {"mode": dmode, "count": (dst.get("entries", []) as Array).size(),
			"unread": maxi(0, (dst.get("entries", []) as Array).size() - int(dst.get("read", 0))), "hide": String(DiaryText.of(id).get("hide", ""))},
	}


## How many lines of each small thing you have heard, keyed "<scene>_<key>" (save.nooks[id]).
func nooks_heard(id: String) -> Dictionary:
	var all = main.save.get("nooks", {})
	if not (all is Dictionary) or not (all.get(id, {}) is Dictionary):
		return {}
	return (all.get(id, {}) as Dictionary).duplicate()


# --- Shore leave places and the diary -------------------------------------------------

## A date place in the game's own shape: one of the five, or their own seaside spot / hot spring.
func place(id: String, pid: String) -> Dictionary:
	if D.PLACES.has(pid):
		return D.PLACES[pid]
	if Resort.is_resort(pid):
		return Resort.place(pid)
	var sp: Dictionary = Shore.place(id, pid)
	return sp if not sp.is_empty() else D.PLACES[D.PLACE_ORDER[0]]


func place_line(id: String, pid: String) -> String:
	if D.PLACE_LINES.get(id, {}).has(pid):
		return String(D.PLACE_LINES[id][pid])
	if Resort.is_resort(pid):
		return Resort.line(id, pid)
	return String(Shore.place(id, pid).get("say", "..."))


## The end of the day (Nero 22:41-22:42): they write in their diary; after a night, again in the morning light.
## Returns false (nothing shown) for anyone without a diary yet, so main goes straight on.
func diary_beat(id: String, act: String, then: Callable) -> bool:
	if main == null or not DiaryText.has(id) or act == "declined":
		return false
	var es: Array = Diary.write(main.save, id, act)
	if es.is_empty():
		return false
	main._save()
	var pages: Array = []
	for i in es.size():
		pages.append({"light": "morning" if String(es[i].k) == "night" else "lamp", "text": String(es[i].t)})
	var d := Diary.new()
	d.mode = "beat"
	d.id = id
	d.who = String(D.CAST[id].name)
	d.player = main._pname()
	d.save = main.save
	d.fonts = {"title": main.f_title, "body": main.f_body, "hand": main.f_hand}
	d.fscale = float(main.settings.get_value("text_scale"))
	d.reduced = reduced()
	d.pages = pages
	d.sound.connect(func(n, p): sfx.play(n, p))
	d.finished.connect(then)
	main.root.add_child(d)
	return true


## Their diary from their rest place: the handover once they trust you, else a sneaked read, else a shared one.
func open_diary(id: String) -> void:
	var m := Diary.mode_of(main.save, id)
	var fonts := {"title": main.f_title, "body": main.f_body, "hand": main.f_hand}
	var sc := float(main.settings.get_value("text_scale"))
	if m == "handover":
		var st := Diary.state(main.save, id)
		var tc = load("res://scripts/warm/talk_card.gd").new()
		tc.setup(DiaryText.of(id).handover, String(D.CAST[id].name), main._pname(), "Her diary", fonts, sc, reduced())
		tc.finished.connect(func():
			st.shared = true
			st.handed = true
			main._save()
			open_diary(id))
		main.root.add_child(tc)
		return
	if not (m in ["sneak", "shared"]):
		return
	var d := Diary.new()
	d.mode = "read" if m == "sneak" else "shared"
	d.id = id
	d.who = String(D.CAST[id].name)
	d.player = main._pname()
	d.save = main.save
	d.fonts = fonts
	d.fscale = sc
	d.reduced = reduced()
	d.on_save = Callable(main, "_save")
	d.sound.connect(func(n, p): sfx.play(n, p))
	d.finished.connect(func(): main._pick_place(id))   # the page again, as it is now
	main.root.add_child(d)


## On main's list page: one chip back to the room.
func _room_chip(id: String) -> void:
	if main == null or main.root == null:
		return
	var b := Button.new()
	b.text = "Room view"
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", main.f_body)
	b.add_theme_font_size_override("font_size", main._fs(15))
	b.position = Vector2(1110, 678)
	b.tooltip_text = "Back to %s's room." % String(D.CAST[id].name)
	b.pressed.connect(func():
		main.save["hub_list"] = false
		main._save()
		main._pick_place(id))
	main.root.add_child(b)

