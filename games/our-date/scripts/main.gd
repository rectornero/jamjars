extends Control
## Contrary Quest: Our Date. One script, screens built in code.
## Flow: age gate -> title -> (name) -> pick a date -> pick a place -> the date -> (Lights Out) -> result card.
## Nothing runs on the real clock: an evening is a turn, and nothing decays while you're away.

const D := preload("res://scripts/data.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const LightsOut := preload("res://scripts/lights_out.gd")
const Closer := preload("res://scripts/closer.gd")
const LN := preload("res://scripts/last_night.gd")
const LogBook := preload("res://scripts/log_book.gd")
const LogBoard := preload("res://scripts/ui/log_board.gd")   # the Ship's Log front spread: tags, seals, postcards
const Warm := preload("res://scripts/warm/warm.gd")  # warm UI facade (scripts/warm/, see WARM-UI.md)
const N := preload("res://scripts/needs.gd")
const WarmNight := preload("res://scripts/warm_night.gd")
const DoorNight := preload("res://scripts/door_night.gd")
const Resort := preload("res://scripts/features/resort.gd")   # the resort places that open as the leave goes on
const Stages := preload("res://scripts/features/stages.gd")   # talks by relationship stage (data/talks.json)
const Arcs := preload("res://scripts/features/arcs.gd")   # her own story, one chapter per night together
const CrewDays := preload("res://scripts/features/crew_days.gd")   # every fourth day the crew goes out together
const Jealousy := preload("res://scripts/features/jealousy.gd")   # seeing two of the four: warm, said, let go
const Plans := preload("res://scripts/features/plans.gd")   # together: now and then she plans the evening
const YourNotes := preload("res://scripts/features/your_notes.gd")   # a note under her door; her answer on the phone
const Pillow := preload("res://scripts/features/pillow.gd")   # pillow talk on the black, before the morning
const Booth := preload("res://scripts/features/booth.gd")   # the photo booth at the Lantern Market
const Weather := preload("res://scripts/features/weather.gd")   # rainy evenings
const KissPlace := preload("res://scripts/features/kiss_place.gd")   # back where you first kissed, she notices
const O := preload("res://scripts/outfits.gd")  # date outfits from the art desk (assets/figures/outfits/<id>/)
## v1.4 features (scripts/features/, see DECISIONS.md "v1.4 breakfast, mysteries, gifts, calendar, milestones, callbacks, album")
const Breakfast := preload("res://scripts/features/breakfast.gd")    # shared crew breakfast before each evening
const Mysteries := preload("res://scripts/features/mysteries.gd")    # one small mystery per date (Clues page)
const Gifts := preload("res://scripts/features/gifts.gd")            # found gifts, tastes you discover
const Calendar := preload("res://scripts/features/calendar.gd")      # resort calendar: birthdays and crew nights
const Milestones := preload("res://scripts/features/milestones.gd")  # first kiss, small tiff, ten evenings
const Callbacks := preload("res://scripts/features/callbacks.gd")    # quotes your earlier choices back
const Album := preload("res://scripts/features/album.gd")            # moments album page on the shelf
const Profile := preload("res://scripts/features/profile.gd")        # your guest card: questions at the start, personal lines later
## v1.5 closeness (see DECISIONS.md "v1.5 closeness: messages, calls, notes, questions, glimpses, photos")
const Pocket := preload("res://scripts/features/pocket.gd")          # messages between evenings: the crew's Pier Post and private notes
const Calls := preload("res://scripts/features/calls.gd")            # late calls: a date rings your bunk some nights
const Notes := preload("res://scripts/features/notes.gd")            # notes under your door, some mornings
const CardAsks := preload("res://scripts/features/card_asks.gd")      # Q4: they ask the rest of your guest card on dates
const Leanings := preload("res://scripts/features/leanings.gd")       # your card steers places, finds, her flirting, her gift back
const Asks := preload("res://scripts/features/asks.gd")              # they ask about you; weeks later they remember
const Glimpses := preload("res://scripts/features/glimpses.gd")      # someone doing their own thing, seen from the date picker
const Voices := preload("res://scripts/features/voices.gd")          # keyboard voices + typewriter (stages thread)
const Photos := preload("res://scripts/features/photos.gd")          # photos they send after some evenings and milestones
## Things to do together: one per character, once per route step, never advances the route.
const MINI := {
	"aria": ["In Step", "Dance with Aria on the shore", preload("res://scripts/minigames/aria.gd")],
	"matilda": ["Hold Still", "Let Matilda teach you to pick a lock", preload("res://scripts/minigames/matilda.gd")],
	"wilhelm": ["Two Cups", "Make chamomile with Wilhelm", preload("res://scripts/minigames/wilhelm.gd")],
	"martin": ["Sure Things", "Play Martin at higher-or-lower (loser makes breakfast)", preload("res://scripts/minigames/martin.gd")],
	"clem": ["Last Orders", "Pour the crew's orders with Clem, and spot the one that's secretly a coded message", preload("res://scripts/minigames/clem.gd")],
	"delia": ["Let It Ring", "Keep a tuning fork's note steady with Delia on the dock", preload("res://scripts/minigames/delia.gd")],
	"charlotte": ["Small On Purpose", "Keep a small flame steady with Charlotte in the spell room", preload("res://scripts/minigames/charlotte.gd")],
	"mara": ["Gerald's Rhythm", "Find the sandbag's swing with Mara on the training deck", preload("res://scripts/minigames/mara.gd")],
}
const ENDING_KEYS := ["friends", "door", "stay_tender", "stay_playful", "stay_bold", "story_rest", "story_closeness", "story_own", "story_intimacy", "story_plain", "coda_rest", "coda_closeness", "coda_own", "coda_intimacy", "mystery"]
## A small keepsake from each night together; it stays in your pocket until the next evening (and on the shelf for good).
const KEEPS := {
	"aria": ["a lilac hair ribbon", "a barley-tea leaf pressed in a treaty note", "her spare Hall key", "a banner tassel", "a doodled heart on a form", "her warm shawl", "a cup that doesn't match yours", "a dried shore flower", "a 'CLOSED' sign in her writing", "her handwriting on your palm"],
	"matilda": ["a bent hairpin she swears is lucky", "a brass button from her old coat", "her second-best lockpick", "a boot lace tied in a bow", "a folded map with an X on your cabin", "her scarf, still warm", "a key to nothing in particular", "a pebble from the shore she skipped twice", "an Empire medal she's done with", "a note: 'Stay. That's an order.'"],
	"wilhelm": ["a chamomile flower behind your ear", "a carved wooden bird", "a mended sleeve", "a tea tin with your name scratched on", "a smooth whetstone", "his spare gloves, far too big", "a third cup", "a pressed sprig from the galley pot", "a brass ring he made at the bench", "a note: 'Same time. Same kettle.'"],
	"martin": ["the ribbon from his bell", "a playing card: the queen of hearts", "a candle stub, still warm", "a pocket psalter with a pressed flower", "a lucky coin he won't bet with", "his scarf, smelling of incense", "a bet slip that just says 'you'", "a cufflink he swears he'll come back for", "a chess piece: the king", "a note: 'Sure thing. Always.'"],
	"clem": ["a stub of chalk, worn to a nub", "a chalk mark on the back of your hand", "a back-rooms coaster, the sun crossed out", "her ponytail ribbon", "a lost-property sock (she wants it back)", "a bar towel with a red stripe", "a specials list that spells your name", "a slate square with one mark on it", "a joke on a napkin, scored 'three'", "a note: 'Tab's open. Never settle it.'"],
	"delia": ["a little brass fork tuned to the ship's hum", "a shell chime, tuned to your laugh", "a sprig of shore moss from her dock garden", "her baton (she'll want it back by five)", "the hall log's Tuesday page: LET IT BE TIRED", "a fork-shaped dent on your arm, fading", "a pressed flower from the Little Gardens", "a teacup that plays one note", "a wobbly fork, kept in the middle of the case", "a note: 'Strike, listen, let it ring. Back by six.'"],
	"charlotte": ["a scorched page from the spell room", "a slip from her jar that just says 'you'", "a straw beret, slightly singed", "a normal-sized match in a paper sleeve", "her lemon soap (she doesn't use it)", "a pebble she skipped seven times", "a paper boat with a burnt corner", "a red ribbon from the bucket", "a glass lantern with a tiny flame inside", "a note: 'Small. On purpose. Stay.'"],
	"mara": ["a hand-wrap with your name inside, in pen", "a tin ring from the ring toss", "half a lemon sweet, saved for you", "her hair ribbon", "a dented medal for 'most enthusiastic'", "a button off Gerald's old cover", "a paper boat from Lantern Night", "an orange from the dock, slightly bruised", "a napkin with a gym drawn on it", "a note: 'Loud for everyone. Still for you.'"],
}

const SAVE := "user://our_date.json"
const VERSION := "1.9.5"
const ONE_GAME := true          # Nero 10 Dec 18:52: Dates and Evenings with the crew are one game (false = the two old doors)
const CARD_COLS := 4         # the date picker: two rows of four cards (v1.3, eight dates)

const C_NIGHT := Color("#22152f")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_SOFT := Color("#cdb8de")

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")
const LetterBox := preload("res://scripts/ui/letter_box.gd")
const SaveIO := preload("res://scripts/save_io.gd")
const Buses := preload("res://scripts/audio_buses.gd")
const Bridges := preload("res://scripts/features/bridges.gd")   # one line on the day card that carries the last part of the day over
const DayCard := preload("res://scripts/ui/day_card.gd")
## Story flow (UX pass 10 Dec): a short card opens the morning and the evening of each day. Claude's lines.
const MORNING_MOODS := ["gulls on the rail, steam on the springs", "the sea flat as a plate, someone singing in the galley",
	"sun on the deck, and coffee already going round", "a breeze off the water, towels drying on every rail",
	"the bell for breakfast, rung twice because nobody came", "salt on the windows, bread in the oven"]
const EVENING_MOODS := ["the lanterns are coming on along the shore", "the sky goes pink over the pier",
	"the market lights up, one stall at a time", "the springs steam in the cool air", "the sea goes quiet and dark blue"]
## Where the letter-paper box sits: beside her (left, away from her figure) or centred full width.
var letter_beside := false   # Nero 10 Dec 10:30: full width, "more readable"

var settings
var gacha
var save := {}
var root: Control
var music: AudioStreamPlayer
var _music_key := ""

# date state
var _date_id := ""
var _place := ""
var _scene: Dictionary = {}
var _queue: Array = []
var _gained := 0
var _finale_choice := ""
var _box: Control
var _name_lbl: Label
var _text_lbl: RichTextLabel
var _figure: Control
var warm
var _choices: VBoxContainer
var _waiting_choice := false
var _replay := false
var _mini_title := ""
var _last_key := ""
var _kind := ""   # route, quiet, epilogue, friends, help, rest, night
var _story_end := ""
var _story_coda := ""
var _earned: Array = []
var _new_leave_armed := false
var voices   # keyboard voices + typewriter for the date box (scripts/features/voices.gd)
var _shelf_back := Callable()   # where the Ship's Log's Back goes: the title, the evening picker or a room
var _gift_found := ""   # found on tonight's way back, shown on the result card
var _personal := false   # this scene already had its one personal line (a callback or a guest-card line)
var _photo: Dictionary = {}   # a photo sent tonight (Photos.after_evening), shown on the result card


func _ready() -> void:
	settings = S.new()
	settings.path = "user://our_date_settings.cfg"
	settings.load_settings()
	settings.changed.connect(_apply_volume)
	_load()
	gacha = G.new(int(save.get("seed", 1)))
	gacha.wallet = W.open("our-date")
	for b in D.banners():
		for it in b.pool:
			it.name = it.name.replace("{name}", _pname())
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	Buses.ensure()
	music = AudioStreamPlayer.new()
	music.bus = Buses.bus("Music")
	add_child(music)
	warm = Warm.new()
	warm.main = self
	add_child(warm)
	voices = Voices.new()   # stages thread: keyboard voices
	add_child(voices)
	_apply_volume()
	mouse_filter = Control.MOUSE_FILTER_PASS   # taps on the scene fall through to _unhandled_input (advance the text)
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	var args := OS.get_cmdline_user_args()
	if args.has("--shot"):
		return  # tests/shots.gd drives the screens
	_age_gate()


# --- Save -------------------------------------------------------------------

func _load() -> void:
	save = {"name": "", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": randi() % 100000 + 1}
	var d = SaveIO.read_json(SAVE)   # falls back to the .bak if the save is broken
	if d is Dictionary:
		save.merge(d, true)
	save["save_version"] = SaveIO.VERSION


func _save() -> void:
	if gacha != null:
		save["gacha"] = gacha.to_dict()
	SaveIO.write_json(SAVE, save)   # .tmp, then rename; the old save stays as .bak


func _pname() -> String:
	var n: String = save.get("name", "")
	return n if n != "" else "Stargazer"


func hearts(id: String) -> int:
	return int(save.hearts.get(id, 0))


func step(id: String) -> int:
	return int(save.step.get(id, 0))


## Your style with this person so far: the tone you picked most (ties: tender, playful, bold).
func tone(id: String) -> String:
	var t: Dictionary = save.tones.get(id, {})
	var best := "tender"
	var bv := -1
	for k in ["tender", "playful", "bold"]:
		var v := int(t.get(k, 0))
		if v > bv:
			bv = v
			best = k
	return best


func ending_name(id: String, key: String) -> String:
	var E = D.EXTRA[id]
	if key == "friends":
		return E.FRIENDS_NAME
	if key == "door":
		return E.NOT_YET
	if key.begins_with("stay_"):
		return E.CODAS[key.substr(5)].name
	if key == "story_plain":
		return E.PLAIN_ENDING.name
	if key.begins_with("story_"):
		return E.FOCUS_ENDINGS[key.substr(6)].name
	if key.begins_with("coda_"):
		return E.CONTRARY_CODAS[key.substr(5)].name
	if key == "mystery":
		return Mysteries.ending_name(id)
	return ""


func found_count() -> int:
	var n := 0
	for id in D.ORDER:
		n += (save.found.get(id, []) as Array).size()
	return n


# --- Builders ---------------------------------------------------------------

func _fs(n: int) -> int:
	return settings.font_size(n)


func _reduced() -> bool:
	return settings.get_value("reduce_motion")


func _clear() -> void:
	_transition_out()
	for c in root.get_children():
		c.queue_free()


## Screen changes (UX pass 10 Dec): the last frame of the old screen is laid over the new one and
## leaves in the chosen style. "dissolve" melts through a soft lantern glow, "page" lifts away like a
## turned page, "sweep" is a band of night sky with sparkles. Reduce motion gives a short plain fade.
var transition := "dissolve"   # Nero 10 Dec 13:33 picked "A · Warm dissolve"
var _tr_layer: CanvasLayer
var _tr_at := -1.0


## Opens a part of the day once: "morning" before the first morning screen, "evening" before the picker.
## The card lands on top of the screen that is built in the same call (added at the end of the frame).
func _day_card(part: String, n: int) -> void:
	var key := "%d:%s" % [n, part]
	if String(save.get("day_card", "")) == key or DisplayServer.get_name() == "headless":
		return
	save["day_card"] = key
	var title := "Day %d" % n if part == "morning" else "Evening %d" % n
	var line := "morning on Halcyon Shore" if part == "morning" else "the evening is yours"
	var moods: Array = MORNING_MOODS if part == "morning" else EVENING_MOODS
	var mood: String = moods[n % moods.size()]
	if part == "evening" and Weather.rain(save):
		line = "rain tonight"
		mood = "the lanterns hiss under the awnings, and the springs are warmer than ever"
	var bridge: String = Bridges.morning(save) if part == "morning" else Bridges.evening(save)
	if bridge != "":
		line = bridge
	var dc: Control = DayCard.new()
	var add := func():
		if not is_instance_valid(root):
			return
		root.add_child(dc)
		dc.setup(part, title, line, mood, {"title": f_title, "hand": f_hand, "body": f_body}, _reduced())
	add.call_deferred()


func _transition_out() -> void:
	if root == null or root.get_child_count() == 0 or not is_inside_tree() or DisplayServer.get_name() == "headless" or transition == "none":
		return
	var now := Time.get_ticks_msec() / 1000.0
	if is_instance_valid(_tr_layer) and now - _tr_at < 0.08:   # two clears in one moment: keep the first snapshot
		return
	if is_instance_valid(_tr_layer):
		_tr_layer.queue_free()
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return
	_tr_at = now
	_tr_layer = CanvasLayer.new()
	_tr_layer.layer = 90
	add_child(_tr_layer)
	var shot := TextureRect.new()
	shot.texture = ImageTexture.create_from_image(img)
	shot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shot.stretch_mode = TextureRect.STRETCH_SCALE
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tr_layer.add_child(shot)
	var layer := _tr_layer
	var tw := create_tween()
	tw.bind_node(layer)
	if _reduced():
		tw.tween_property(shot, "modulate:a", 0.0, 0.18)
	elif transition == "page":
		var vs := get_viewport().get_visible_rect().size
		shot.pivot_offset = Vector2(vs.x, vs.y)
		var gm := GradientTexture2D.new()
		var g := Gradient.new()
		g.set_color(0, Color(0.08, 0.04, 0.12, 0.55))
		g.set_color(1, Color(0.08, 0.04, 0.12, 0.0))
		gm.gradient = g
		gm.width = 70
		gm.height = 4
		var et := TextureRect.new()
		et.texture = gm
		et.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		et.stretch_mode = TextureRect.STRETCH_SCALE
		et.size = Vector2(70, vs.y)
		et.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shot.add_child(et)
		et.position = Vector2(vs.x, 0)
		tw.set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(shot, "position:x", -vs.x * 1.08, 0.6)
		tw.tween_property(shot, "rotation", deg_to_rad(-4.0), 0.6)
	elif transition == "sweep":
		var sw: Control = preload("res://scripts/ui/night_sweep.gd").new()
		sw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tr_layer.add_child(sw)
		sw.shot = shot
		tw.tween_property(sw, "p", 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:   # dissolve through a warm lantern glow
		var glow := ColorRect.new()
		glow.color = Color(1.0, 0.81, 0.63, 0.0)
		glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tr_layer.add_child(glow)
		var leak: TextureRect = null
		if ResourceLoader.exists("res://assets/ui/glow_leak.jpg"):   # the lantern light leak (art desk), added on top
			leak = TextureRect.new()
			leak.texture = load("res://assets/ui/glow_leak.jpg")
			leak.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			leak.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			leak.stretch_mode = TextureRect.STRETCH_SCALE
			leak.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			leak.material = mat
			leak.modulate = Color(1, 1, 1, 0)
			_tr_layer.add_child(leak)
		tw.set_parallel(true)
		tw.tween_property(shot, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(glow, "color:a", 0.18 if leak else 0.26, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if leak:
			tw.tween_property(leak, "modulate:a", 0.7, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.chain().tween_property(glow, "color:a", 0.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		if leak:
			tw.tween_property(leak, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(layer.queue_free)


func _bg(path: String, dim := 0.0) -> void:
	var t := TextureRect.new()
	t.texture = load(path)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(t)
	if dim > 0.0:
		var r := ColorRect.new()
		r.color = Color(C_NIGHT, dim)
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(r)


func _fill(col: Color) -> void:
	var r := ColorRect.new()
	r.color = col
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(r)


func _label(t: String, size := 18, font: Font = null, col := C_PAPER) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font if font else f_body)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _panel_box(col := C_PAPER, radius := 14, border := C_ROSE) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.content_margin_left = 18; sb.content_margin_right = 18
	sb.content_margin_top = 10; sb.content_margin_bottom = 10
	if settings.get_value("high_contrast"):
		sb.bg_color = col.darkened(0.15) if col.get_luminance() > 0.5 else col
		sb.border_color = C_INK
		sb.set_border_width_all(3)
	return sb


func _button(t: String, cb: Callable, primary := false, size := 20) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(size))
	var base := C_ROSE if primary else C_PAPER
	var n := _panel_box(base, 22, C_ROSE.darkened(0.25) if primary else C_ROSE)
	var h := _panel_box(base.lightened(0.12), 22, C_GOLD)
	var p := _panel_box(base.darkened(0.12), 22, C_GOLD)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	var fc := C_PAPER if primary else C_INK
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fc)
	b.pressed.connect(cb)
	return b


func _center_column(width := 520, y := 0.5) -> VBoxContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.offset_top = (y - 0.5) * 720.0 * 2.0 if y > 0.5 else 0.0
	root.add_child(cc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(width, 0)
	cc.add_child(v)
	return v


func _music(key: String) -> void:
	if key == _music_key:
		return
	_music_key = key
	var path: String = {"home": "res://assets/music/music_home.ogg", "date": "res://assets/music/music_tender.ogg",
		"night": "res://assets/music/music_lantern.ogg"}.get(key, "")
	if path == "":
		music.stop()
		return
	var st = load(path)
	if st is AudioStreamOggVorbis:
		st.loop = true
	music.stream = st
	music.play()


func _apply_volume() -> void:
	Buses.apply(settings)   # master, music, sound, voices and ambience are buses (settings sliders)
	if music != null:
		music.volume_db = 0.0
	if voices:
		voices.speed = float(settings.get_value("text_speed"))


# --- Age gate ---------------------------------------------------------------

func _age_gate() -> void:
	_clear()
	_music("")
	_fill(C_NIGHT)
	var v := _center_column(720)
	var t := _label("Contrary Quest: Our Place", 40, f_title, C_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var r := _label("FOR ADULTS ONLY (18+)", 26, f_title, C_ROSE)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(r)
	var body := _label("A dating game with flirting, innuendo and romance. Intimate moments happen off screen, and nothing explicit is shown.\n\nEveryone you can date is a grown adult in Contrary Quest canon, and so are you.\n\nThis story is off the record: nothing here changes Contrary Quest: Starchasers.", 19)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(body)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 18)
	h.add_child(_button("I'm 18 or older: come aboard", _title, true, 20))
	h.add_child(_button("I'm under 18: leave", func(): get_tree().quit(), false, 18))
	v.add_child(h)


# --- Title ------------------------------------------------------------------

func _title() -> void:
	_clear()
	_shelf_back = Callable()
	_music("home")
	_bg("res://assets/bg/beach_night.jpg", 0.55)
	var v := _center_column(560, 0.55)
	var t := _label("Contrary Quest", 30, f_title, C_SOFT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var t2 := _label("Our Place", 64, f_title, C_PAPER)
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t2.add_theme_color_override("font_outline_color", C_ROSE)
	t2.add_theme_constant_override("outline_size", 6)
	v.add_child(t2)
	var sub := _label("Shore leave at a seaside resort with hot springs. Make friends. Somebody might say yes.", 22, f_hand, C_PAPER)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var started: bool = int(save.get("evenings", 0)) > 0
	if ONE_GAME:
		v.add_child(_button(("Continue" if started else "Begin shore leave"), _begin, true, 22))
	else:
		v.add_child(_button(("Continue dating" if started else "Dates (18+ romance)"), _begin, true, 22))
	if not ONE_GAME:   # one game: the crew lives in the afternoons now; the old door stays in the code, hidden
		v.add_child(_button("Evenings with the crew (friends)", _crew_evenings, true, 20))
	v.add_child(_button("Keepsake Capsule (free parody gacha)", _open_gacha))
	v.add_child(_button("Your shelf and memories", _shelf))
	v.add_child(_button("Settings", _settings))
	v.add_child(_button("Credits and licences", _credits))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(_button("Quit", func(): get_tree().quit(), false, 16))
	v.add_child(hb)
	var ver := _label("v%s · a Jam Jar by Artache · With AI. For People." % VERSION, 13, f_body, C_SOFT)
	ver.autowrap_mode = TextServer.AUTOWRAP_OFF
	ver.position = Vector2(16, 690)
	root.add_child(ver)


## The friendship layer (ported from Our Place): its own screens, save and music. Everyone is friendship only there.
func _crew_evenings() -> void:
	_clear()
	_box = null
	_music("")
	var pr = load("res://scripts/place/place_root.gd").new()
	pr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(pr)
	pr.exit.connect(func():
		_music_key = "-"
		_title())


## One game (Nero 10 Dec 18:52, two visits 18:58): friends by day, dates at night. Once a day, after breakfast,
## the afternoon on the Contrary (the old Evenings-with-the-crew screens, in afternoon mode). Skippable at once.
func _afternoon_due() -> bool:
	return ONE_GAME and str(save.get("afternoon_day", "")) != Breakfast.day_key(save) and str(save.get("breakfast_day", "")) == Breakfast.day_key(save)


func _afternoon(ev: int) -> void:
	_clear()
	_box = null
	_music("")
	var pr = load("res://scripts/place/place_root.gd").new()
	pr.host_save = save
	pr.host_gacha = gacha   # one Keepsake Capsule: the afternoon pays Postcards
	pr.day = ev
	pr.shot_mode = DisplayServer.get_name() == "headless"
	pr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(pr)
	pr.exit.connect(func():
		save["afternoon_day"] = Breakfast.day_key(save)
		_music_key = "-"
		_save()
		_pick_date())


func _begin() -> void:
	if save.get("name", "") == "":
		_name_entry()
	elif Profile.due(save) and int(save.get("evenings", 0)) == 0:
		_guest_card(true)
	else:
		_pick_date()


func _name_entry() -> void:
	_clear()
	_bg("res://assets/bg/galley.jpg", 0.55)
	# the crew roster on a sheet of the letter paper (1.0 review: text sat straight on the busy painting)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	var sheet := PanelContainer.new()
	var paper: StyleBox = LetterBox.paper_style("res://assets/ui/log_paper.png", 60, 60)
	if paper == null or settings.get_value("high_contrast"):
		paper = _panel_box(C_PAPER, 8, C_ROSE)
	paper.content_margin_left = 56; paper.content_margin_right = 56
	paper.content_margin_top = 40; paper.content_margin_bottom = 40
	sheet.add_theme_stylebox_override("panel", paper)
	sheet.custom_minimum_size = Vector2(640, 0)
	sheet.rotation = deg_to_rad(-0.4)
	cc.add_child(sheet)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	sheet.add_child(v)
	v.add_child(_label("The Contrary · crew roster", 34, f_hand, C_ROSE.darkened(0.15)))
	v.add_child(_label("You're the newest crewmate aboard the Contrary, signed on just in time for shore leave: the ship is tied up at the pier of Halcyon Springs, a seaside resort with hot springs, and the whole crew is on holiday.", 20, f_body, C_INK))
	v.add_child(_label("What does the crew call you?", 22, f_body, C_INK))
	var le := LineEdit.new()
	le.placeholder_text = "Stargazer"
	le.max_length = 16
	le.add_theme_font_override("font", f_hand)
	le.add_theme_font_size_override("font_size", _fs(36))
	le.add_theme_color_override("font_color", C_INK)
	le.add_theme_color_override("font_placeholder_color", Color(C_INK, 0.35))
	le.add_theme_color_override("caret_color", C_ROSE)
	var line := StyleBoxFlat.new()   # written on a ruled line, no box
	line.bg_color = Color(1, 1, 1, 0)
	line.border_color = Color(C_ROSE, 0.7)
	line.border_width_bottom = 2
	line.content_margin_left = 6; line.content_margin_bottom = 2
	for st in ["normal", "focus", "read_only"]:
		le.add_theme_stylebox_override(st, line)
	v.add_child(le)
	var go := func():
		save.name = le.text.strip_edges() if le.text.strip_edges() != "" else "Stargazer"
		for b in gacha.banners.values():
			for it in b.pool:
				it.name = it.name.replace("Stargazer", save.name)
		_save()
		_guest_card(true)
	le.text_submitted.connect(func(_t): go.call())
	v.add_child(_button("Sign the crew roster", go, true))
	le.grab_focus.call_deferred()


## Your guest card (scripts/features/profile.gd). first: the new-game questionnaire; otherwise opened from the log.
func _guest_card(first: bool, nudge := false) -> void:
	_clear()
	_music("home")
	var gc: Control = Profile.make(save, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced(), "edit": not first, "nudge": nudge})
	root.add_child(gc)
	gc.finished.connect(func():
		_save()
		if first or nudge:
			_pick_date()
		else:
			_shelf())


## Messages between evenings (scripts/features/pocket.gd): the crew's Pier Post and private notes from the dates.
func _pocket() -> void:
	_clear()
	_music("home")
	var ps: Control = Pocket.make(save, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
	root.add_child(ps)
	ps.finished.connect(func():
		_save()
		_pick_date())


# --- Pick a date ------------------------------------------------------------

func _pick_date() -> void:
	_clear()
	_music("home")
	_bg("res://assets/bg/bridge.jpg", 0.6)
	var unch: bool = save.get("unchained", false)
	var ev := int(save.evenings) + 1
	if ev > LN.LEAVE_NIGHTS and not unch:
		_leave_over()
		return
	# the morning, in order: a late call (the night before), a note under the door, breakfast, then the picker
	YourNotes.deliver(save)   # the note you left last night: her answer is on your phone now (no screen of its own)
	var late := Calls.due(save)   # some nights a date rings before the morning (pick up, or let it ring for a voicemail)
	if late != "":
		_day_card("morning", ev)
		var lc: Control = Calls.make(save, late, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
		root.add_child(lc)
		lc.finished.connect(func(_answered: bool):
			_save()
			_pick_date())
		return
	var note := Notes.morning(save)   # some mornings a note under your door (at most one a morning, before breakfast)
	if not note.is_empty():
		_day_card("morning", ev)
		var nv: Control = Notes.make(save, note, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
		root.add_child(nv)
		nv.finished.connect(func():
			_save()
			_pick_date())
		return
	if Breakfast.due(save):   # once a day, before the evening is picked (skippable)
		_day_card("morning", ev)
		var bf: Control = Breakfast.make(save, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
		bf.plan_d.lines.append_array(Profile.lines(save, "", "breakfast"))   # the crew mention your guest card, every other morning
		# one closeness line at most a breakfast: last night's caller first (it's about last night), else someone
		# you left to it on an earlier day smiles (that one keeps for a later breakfast)
		var close_l: Array = Calls.breakfast_steps(save)
		if close_l.is_empty():
			close_l = Glimpses.breakfast_line(save)
		bf.plan_d.lines.append_array(close_l)
		root.add_child(bf)
		bf.finished.connect(func():
			_save()
			_pick_date())
		return
	if CrewDays.crew_due(save):   # every fourth day, after breakfast: a crew outing (optional; never uses the evening)
		var cd: Control = CrewDays.make_day(save, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
		root.add_child(cd)
		cd.finished.connect(func():
			save["afternoon_day"] = Breakfast.day_key(save)   # the outing is this day's afternoon
			_save()
			_pick_date())
		return
	if _afternoon_due():   # one game: after breakfast (or the crew outing), two visits with the crew on the ship
		_afternoon(ev)
		return
	if Profile.nudge_due(save):   # once, from evening 3, if guest-card pages were left for later
		_guest_card(false, true)
		return
	_day_card("evening", ev)
	var book := LogBook.new()
	book.font_hand = f_hand
	book.page_no = ev
	book.ribbon_x = 1249.0 if _card_cols() < 4 else 936.0   # five cards: keep the ribbon off the cards
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(book)
	var head := _label(("Ship's Log · evening %d (time unchained). Who will you ask out?" % ev) if unch else ("Ship's Log · evening %d of %d. Who will you ask out?" % [ev, LN.LEAVE_NIGHTS]), 26, f_title, C_PAPER)
	if Weather.rain(save):
		head.text = head.text.replace(". Who will", ", rain tonight. Who will")
	head.position = Vector2(30, 18)
	head.size = Vector2(900, 40)
	root.add_child(head)
	if unch:
		var lb := _button("Spend the last night now", _last_night, false, 14)
		lb.position = Vector2(1010, 24)
		root.add_child(lb)
	else:
		var ub := _button("Unchain time", func():
			save.unchained = true
			_save()
			_pick_date(), false, 14)
		ub.tooltip_text = "Removes the %d-evening limit. You choose when the last night happens." % LN.LEAVE_NIGHTS
		ub.position = Vector2(1080, 24)
		root.add_child(ub)
	var cal_b := _button(Calendar.button_label(save), func(): root.add_child(Calendar.make_page(save)), false, 14)
	cal_b.tooltip_text = Calendar.button_tooltip(save)
	root.add_child(cal_b)
	cal_b.position = Vector2((1000.0 if unch else 1070.0) - cal_b.get_combined_minimum_size().x, 24)
	# eight dates: two rows of four compact cards between the heading and the bottom bar (64..676)
	# rows of cards, each row centred, so five dates sit three over two (girls' version) and eight sit four over four
	var grid := VBoxContainer.new()
	grid.name = "Cards"
	grid.position = Vector2(48, 64)
	grid.custom_minimum_size = Vector2(1184, 0)
	grid.add_theme_constant_override("separation", 12)
	root.add_child(grid)
	var cols := _card_cols()
	var row: HBoxContainer
	for i in D.ORDER.size():
		if i % cols == 0:
			row = HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 14)
			grid.add_child(row)
		row.add_child(_date_card(D.ORDER[i]))
	_bottom_bar()


## Cards per row: at most CARD_COLS, and never more rows than two when it can be helped.
func _card_cols() -> int:
	return clampi(ceili(D.ORDER.size() / 2.0), 1, CARD_COLS)


## The date picker's bottom bar, laid out left to right so nothing overlaps at any text size:
## [Back to title] [In your pocket: ...] ........ [glimpse chips] [Pocket slate] [Postcards · Lumens]
## The right-hand group is placed first; the keepsake line takes what is left and trims (full text in its tooltip).
func _bottom_bar() -> void:
	const Y := 682.0
	const GAP := 12.0
	var back := _button("Back to title", _title, false, 14)
	back.position = Vector2(30, Y)
	root.add_child(back)
	var logb := _button("Ship's Log", func(): _open_log(_pick_date), false, 14)   # shelf, clues, album, what they like, notes
	logb.name = "ShipsLog"
	logb.tooltip_text = "Your keepsakes and memories: clues, what they like, the moments album, notes, calls and your guest card."
	logb.position = Vector2(30 + back.get_combined_minimum_size().x + GAP, Y)
	root.add_child(logb)
	var postc := _label("Postcards: %d   ·   Lumens: %d" % [gacha.balance("postcards"), gacha.balance("lumens")], 16, f_body, C_SOFT)
	postc.autowrap_mode = TextServer.AUTOWRAP_OFF
	root.add_child(postc)
	var right := 1240.0 - postc.get_combined_minimum_size().x
	postc.position = Vector2(right, Y + 6)
	if Pocket.has_any(save):   # messages between evenings (scripts/features/pocket.gd): optional, they wait
		var slate: Button = Pocket.button(save, _fs(100) / 100.0)
		slate.name = "PocketSlate"
		slate.pressed.connect(_pocket)
		root.add_child(slate)
		right -= GAP + slate.get_combined_minimum_size().x
		slate.position = Vector2(right, Y)
	var gl := Glimpses.make_strip(save, _glimpse, _fs(100) / 100.0)   # today's glimpses: an eye and a name each (title in the tooltip)
	root.add_child(gl)
	if gl.visible:
		right -= GAP + gl.get_combined_minimum_size().x
		gl.position = Vector2(right, Y)
	var pk: Dictionary = save.get("pocket", {})
	if not pk.is_empty() and int(pk.get("evening", -1)) == int(save.evenings):
		var full := "In your pocket: %s, from last night with %s." % [pk.item, D.CAST[pk.id].name]
		var pl := _label(full, 17, f_hand, C_ROSE.lightened(0.3))
		pl.name = "PocketLine"
		pl.autowrap_mode = TextServer.AUTOWRAP_OFF
		pl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		pl.clip_text = true
		pl.tooltip_text = full
		pl.mouse_filter = Control.MOUSE_FILTER_PASS
		var x0 := logb.position.x + logb.get_combined_minimum_size().x + 2.0 * GAP
		pl.position = Vector2(x0, Y + 4)
		pl.size = Vector2(maxf(0.0, right - GAP - x0), pl.get_combined_minimum_size().y)
		root.add_child(pl)


## Glimpses (scripts/features/glimpses.gd): join in (closeness +4) or leave them to it. Neither uses up the evening.
func _glimpse(g: Dictionary) -> void:
	var gv: Control = Glimpses.make(save, g, {"text_scale": float(settings.get_value("text_scale")), "reduced": _reduced()})
	root.add_child(gv)
	gv.finished.connect(func(_joined: bool):
		_save()
		_pick_date())


func _leave_over() -> void:
	_bg("res://assets/bg/beach_night.jpg", 0.5)
	var v := _center_column(720)
	var t := _label("Shore leave ends tomorrow.", 40, f_title, C_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var b := _label("%d evenings gone. One night left on Halcyon Shore, and everyone you spent them with will be there." % LN.LEAVE_NIGHTS, 20, f_hand, C_PAPER)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	v.add_child(_button("Spend the last night", _last_night, true, 22))
	v.add_child(_button("Unchain time: keep the leave going", func():
		save.unchained = true
		_save()
		_pick_date(), false, 18))
	v.add_child(_button("Back to title", _title, false, 16))


func _last_night() -> void:
	var pk: Array = LN.pick(save.ended, save.hearts, D.ORDER)
	_last_key = pk[0]
	_date_id = pk[1]
	_place = "shore"
	_gained = 0
	_finale_choice = ""
	_scene = LN.scene(_last_key, _date_id, D.CAST[_date_id].name)
	_queue = _scene.steps.duplicate()
	_build_date_screen()
	_music("night")
	_advance()


func _leave_end() -> void:
	var key := _last_key
	_last_key = ""
	var lf: Array = save.get("leave_found", [])
	if not lf.has(key):
		lf.append(key)
	save["leave_found"] = lf
	_log_add("Last night of shore leave no. %d: %s." % [int(save.get("leaves", 1)), LN.NAMES[key]])
	_save()
	_clear()
	_music("home")
	_bg("res://assets/bg/beach_night.jpg", 0.6)
	var v := _center_column(720)
	var st := _label(LN.NAMES[key].to_upper(), 42, f_title, C_ROSE)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_theme_color_override("font_outline_color", C_PAPER)
	st.add_theme_constant_override("outline_size", 5)
	if not _reduced():
		st.rotation_degrees = -3
	v.add_child(st)
	var l := _label("The end of shore leave no. %d. %d evenings, %d of %d shore leave endings found, %d of %d route endings." % [int(save.get("leaves", 1)), int(save.evenings), lf.size(), LN.ORDER.size(), found_count(), D.ORDER.size() * ENDING_KEYS.size()], 18, f_hand, C_PAPER)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	h.add_child(_button("Start a new shore leave", func():
		_new_leave_armed = true
		_new_leave(), true))
	h.add_child(_button("Your shelf", _shelf, false, 16))
	h.add_child(_button("Copy log card", func(): DisplayServer.clipboard_set("Contrary Quest: Our Place · shore leave %d · %s" % [int(save.get("leaves", 1)), LN.NAMES[key]]), false, 16))
	v.add_child(h)


func _date_card(id: String) -> Control:
	## A compact card: the figure on the left, name, title, pitch, hearts, next evening and buttons on the right.
	var c: Dictionary = D.CAST[id]
	var cols := _card_cols()
	var rows: int = ceili(float(D.ORDER.size()) / cols)
	var cw: float = floorf((1184.0 - 14.0 * (cols - 1)) / cols)   # 285 for four a row, 385 for three
	var roomy := cols < 4   # wider cards: a bigger figure and a readable pitch
	var fw := 120.0 if roomy else 92.0
	var chh: float = floorf((612.0 - 12.0 * (rows - 1)) / rows)              # 300 for two rows
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(cw, chh)
	p.size = p.custom_minimum_size
	p.clip_contents = true
	var sb := _panel_box(Color(1, 1, 1, 0.28), 10, Color(c.color))
	sb.content_margin_left = 10; sb.content_margin_right = 12
	sb.content_margin_top = 6; sb.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", sb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	p.add_child(hb)
	var fig := TextureRect.new()
	fig.texture = load(O.path(id, "bright" if hearts(id) >= 6 else "neutral", _outfit_of(id)))
	fig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fig.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fig.custom_minimum_size = Vector2(fw, 0)
	fig.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 4)
	left.custom_minimum_size = Vector2(fw, 0)
	left.add_child(fig)
	hb.add_child(left)
	var nk := _unread_note(id)
	if nk >= 0:   # under the figure, so the right-hand column keeps its height
		var nb := _card_button("♥ A note", func(): _show_note(id, nk), false, 13)
		nb.tooltip_text = "A note under your door"
		left.add_child(nb)
	var iw: float = cw - 22.0 - 6.0 - fw
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.custom_minimum_size = Vector2(iw, 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(v)
	var nsz := 24
	while nsz > 14 and f_title.get_string_size(c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(nsz)).x > iw:
		nsz -= 1   # long names at large text step down instead of being cut
	var nm := _label(c.name, nsz, f_title, C_INK)
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	nm.clip_text = true
	v.add_child(nm)
	v.add_child(_label(c.title, 14, f_body, Color(c.color).darkened(0.35)))
	var big: bool = float(settings.get_value("text_scale")) > 1.01
	if not big:   # QA: at larger text the pitch pushes the buttons off the card; it stays as a tooltip
		var pitch := _label(c.pitch, 14 if roomy else 12, f_body, C_INK)
		pitch.custom_minimum_size = Vector2(iw, 0)
		v.add_child(pitch)
	else:
		p.tooltip_text = c.pitch
	var hr := _hearts_row(id)
	hr.add_theme_font_size_override("font_size", _fs(13))
	if big:   # twelve hearts wrap at larger text: say the number instead
		hr.text = "♥ %d" % hearts(id)
	v.add_child(hr)
	var ended: String = save.ended.get(id, "")
	var note := ("Ending: %s" % ending_name(id, save.ending.get(id, ""))) if ended != "" else ("Next: %s" % _next_title(id))
	v.add_child(_label(note, 13, f_hand, C_INK))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(_card_button("Ask %s out" % c.name, func(): _pick_place(id), true, 15))
	return p


func _card_button(t: String, cb: Callable, primary: bool, size: int) -> Button:
	## A picker-card button: slimmer padding than _button, and it wraps instead of widening the card.
	var b := _button(t, cb, primary, size)
	for k in ["normal", "hover", "pressed", "focus"]:
		var sb: StyleBoxFlat = b.get_theme_stylebox(k).duplicate()
		sb.content_margin_left = 6; sb.content_margin_right = 6
		sb.content_margin_top = 5; sb.content_margin_bottom = 5
		b.add_theme_stylebox_override(k, sb)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b


func _unread_note(id: String) -> int:
	var k := step(id) - 1
	if k < 0 or k >= D.notes(id).size():
		return -1
	var read: Array = save.get("notes_read", [])
	return -1 if read.has("%s_%d" % [id, k]) else k


func _show_note(id: String, k: int) -> void:
	var read: Array = save.get("notes_read", [])
	read.append("%s_%d" % [id, k])
	save["notes_read"] = read
	_save()
	# a sealed, handwritten note: break the wax heart, it writes itself
	warm.note(root, "For %s" % _pname(), _txt(D.notes(id)[k]), Color(D.CAST[id].color), _pick_date)


func _next_title(id: String) -> String:
	var r: Array = D.route(id)
	var st := step(id)
	if st == r.size() and save.ended.get(id, "") == "stay":
		return D.epilogue(id).title + " (together)"
	if st >= r.size():
		return "another evening"
	if r[st].get("finale", false) and hearts(id) < D.FINALE_HEARTS:
		return "the last evening. %d of %d hearts: below that, you stay friends" % [hearts(id), D.FINALE_HEARTS]
	return r[st].title


func _hearts_row(id: String) -> Label:
	var l := _label(_hearts_text(id), 18, f_body, C_ROSE)
	l.tooltip_text = "%d hearts" % hearts(id)
	return l


func _hearts_text(id: String) -> String:
	var h := hearts(id)
	var shown: int = min(h, 12)
	var s := ""
	for i in 12:
		s += "♥" if i < shown else "♡"
	return s + ("  +%d" % (h - 12) if h > 12 else "")


func _pick_place(id: String) -> void:
	_date_id = id
	_clear()
	if warm.hub(id): return  # the evening page in their own room (scripts/warm/hub.gd); the list below is the fallback
	var c: Dictionary = D.CAST[id]
	var E = D.EXTRA[id]
	_bg(c.banner, 0.6)
	var head := _label("An evening with %s. What will you do?" % c.name, 28, f_title, C_PAPER)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.position = Vector2(40, 22)
	root.add_child(head)
	var outfits: Array = O.list(id)
	if not outfits.is_empty():
		var row := HBoxContainer.new()
		row.position = Vector2(650, 26)
		row.add_theme_constant_override("separation", 6)
		root.add_child(row)
		row.add_child(_label("Wearing:", 15, f_body, C_PAPER))
		for o in [""] + outfits:
			var on: bool = _outfit_of(id) == o
			var ob := _button(("Usual" if o == "" else O.label(o)) + (" ✓" if on else ""), func(): _set_outfit(id, o), on, 14)
			row.add_child(ob)
	var scr := ScrollContainer.new()
	scr.position = Vector2(40, 72)
	scr.size = Vector2(590, 600)
	scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scr)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(570, 0)
	v.add_theme_constant_override("separation", 7)
	scr.add_child(v)
	v.add_child(_label("Take %s out (a date)" % c.name, 18, f_title, C_GOLD))
	var places := HFlowContainer.new()
	places.add_theme_constant_override("h_separation", 8)
	places.add_theme_constant_override("v_separation", 8)
	places.custom_minimum_size = Vector2(570, 0)
	v.add_child(places)
	for pid in D.PLACE_ORDER + Resort.open_places(save):
		var pl: Dictionary = warm.place(id, pid)
		var fav: bool = c.fav == pid or Resort.loves(id, pid)
		var mine: bool = pid == Leanings.yours(save) and Leanings.mark_mode == "A"
		var b := _button(pl.name + (" ♥" if fav else "") + (" ✦" if mine else ""), func(): _start_date(id, pid), fav, 17)
		b.tooltip_text = pl.line + ("  (their favourite: +1 heart)" if fav else "") + ("  (your sort of place: a little more closeness)" if mine else "")
		places.add_child(b)
	v.add_child(_label("Look after them", 18, f_title, C_GOLD))
	var hb := _button("Help: %s" % E.CARE.help.title, func(): _start_care(id, "help"), false, 17)
	hb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	hb.tooltip_text = "Raises their own needs a lot. Closeness a little."
	v.add_child(hb)
	var rb := _button("Let them rest: %s" % E.CARE.rest.title, func(): _start_care(id, "rest"), false, 17)
	rb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	rb.tooltip_text = "Raises their rest a lot. Closeness a little."
	v.add_child(rb)
	var mi: Array = MINI[id]
	var used: bool = int(save.mg.get(id, -1)) == step(id) and step(id) < D.route(id).size()
	var mb := _button(("Do something together: %s" % mi[1]) if not used else "Already played %s this week. Ask again after your next date." % mi[0], func(): _minigame(id), false, 17)
	mb.disabled = used
	mb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(mb)
	v.add_child(_label("Together", 18, f_title, C_GOLD))
	var g: Dictionary = N.gate(id, save)
	var nb := _button(("♥ Spend the night together: opportunity %d of %d" % [N.nights(save, id) + 1, N.STORY_NIGHTS]) if g.open else ("Your story together has reached its ending" if N.nights(save, id) >= N.STORY_NIGHTS else "Spend the night together: no opportunity yet"), func(): _start_night(id), g.open, 18)
	nb.disabled = not g.open
	nb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(nb)
	for l in g.lines:
		var ll := _label(("✓ " if l[1] else "○ ") + String(l[0]), 14, f_hand, Color(C_PAPER, 0.95) if l[1] else C_SOFT)
		ll.custom_minimum_size = Vector2(560, 0)
		v.add_child(ll)
	# their life, on the right
	var lp := "res://scripts/warm/life_%s.gd" % id
	if ResourceLoader.exists(lp):
		var panel = load(lp).new()
		panel.position = Vector2(650, 70)
		panel.size = Vector2(590, 590)
		panel.setup(id, N.get_needs(save, id), N.defs(id), g)
		root.add_child(panel)
	else:
		_needs_panel(id, Vector2(660, 80))
	var back := _button("Ask someone else", _pick_date, false, 16)
	back.position = Vector2(40, 680)
	root.add_child(back)


func _needs_panel(id: String, at: Vector2) -> void:
	## Fallback life panel: their needs as warm bars, with what each means in their life.
	var pc := PanelContainer.new()
	pc.position = at
	pc.custom_minimum_size = Vector2(570, 0)
	pc.add_theme_stylebox_override("panel", _panel_box(Color(C_PAPER, 0.92), 14, Color(D.CAST[id].color)))
	root.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	v.add_child(_label("%s's life this week" % D.CAST[id].name, 22, f_title, C_INK))
	var nd: Dictionary = N.get_needs(save, id)
	for n in N.defs(id):
		var val := int(nd.get(n.key, N.START))
		v.add_child(_label("%s%s" % [n.label, "  (everyone)" if n.shared else ""], 17, f_body, C_INK))
		var bar := ProgressBar.new()
		bar.max_value = 100
		bar.value = val
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(530, 14)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(D.CAST[id].color)
		fill.set_corner_radius_all(7)
		var bgs := StyleBoxFlat.new()
		bgs.bg_color = Color(C_INK, 0.12)
		bgs.set_corner_radius_all(7)
		bar.add_theme_stylebox_override("fill", fill)
		bar.add_theme_stylebox_override("background", bgs)
		v.add_child(bar)
		v.add_child(_label(String(n.get("blurb", "")), 14, f_hand, Color(C_INK, 0.7)))
	v.add_child(_label("One evening, one person. Whoever you don't see tonight gets a little more tired and a little lonelier.", 14, f_hand, C_ROSE.darkened(0.3)))


func _start_care(id: String, which: String) -> void:
	_date_id = id
	_place = D.CAST[id].fav
	_gained = 0
	_finale_choice = ""
	_kind = which
	_personal = false
	_scene = D.EXTRA[id].CARE[which]
	# extra steps, in order: calendar beat, mystery clue, the evening, milestone
	_queue = Mysteries.extra_steps(save, id, which, N.nights(save, id)) + _scene.steps.duplicate()
	var ms_steps: Array = Milestones.check(save, id, which).get("steps", [])
	_queue = Calendar.wrap(save, id, _queue) + ms_steps
	_build_date_screen()
	_advance()


func _start_night(id: String) -> void:
	_date_id = id
	_place = "hall" if id == "aria" else D.CAST[id].fav
	_gained = 0
	_finale_choice = ""
	_kind = "night"
	_story_end = ""
	_story_coda = ""
	var E = D.EXTRA[id]
	var all: Array = (E.ASKS as Array) + (E.ASKS_MORE as Array)
	var n := N.nights(save, id)
	var ask: Array = (all[n % all.size()] as Array).duplicate(true)
	for st in ask:
		if st[0] == "c":
			for o in st[1]:
				o[1] = 0   # the night itself is the bond; asking can't be farmed for hearts
	# extra steps, in order: calendar beat (no hearts on a night), mystery clue, one personal line, the ask
	_scene = {"title": "Opportunity %d of %d" % [n + 1, N.STORY_NIGHTS], "steps": Mysteries.extra_steps(save, id, "night", n) + _personal_line(id, "night:%d" % n) + ask + [["night"]]}
	_queue = _scene.steps.duplicate()
	_queue = Calendar.wrap(save, id, _queue, false)
	_build_date_screen()
	_advance()


# --- Together (minigames) ---------------------------------------------------

func _minigame(id: String) -> void:
	_date_id = id
	_place = D.CAST[id].fav
	_gained = 0
	_finale_choice = ""
	_mini_title = MINI[id][0]
	_clear()
	_box = null
	_music("date")
	var g: Control = MINI[id][2].new()
	g.reduced = _reduced()
	g.who_name = D.CAST[id].name
	g.font_title = f_title
	g.font_body = f_body
	g.font_hand = f_hand
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(g)
	g.finished.connect(func(score: int): _mini_done(id, score))


func _mini_done(id: String, score: int) -> void:
	save.mg[id] = step(id)
	_gained = clampi(score, 0, 3)
	save.hearts[id] = hearts(id) + _gained
	_earned = N.evening(save, id, "game")
	save.evenings = int(save.evenings) + 1
	_photo = Photos.after_evening(save, id, "game")
	Pocket.after_evening(save, {"id": id, "act": "game", "game": _mini_title})
	var pc := D.POSTCARDS_BASE + _gained
	gacha.add_resource("postcards", pc)
	_save()
	if warm.diary_beat(id, "game", func():
		_result_card(id, pc)
		_mini_title = ""): return  # warm UI: they write in their diary first
	_result_card(id, pc)
	_mini_title = ""


## One personal line per scene, at most: a callback to an earlier choice if one fits, otherwise a line about
## your guest card (scripts/features/profile.gd). Sets _personal so a later moment in the same scene (the gift) stays quiet.
func _personal_line(id: String, context: String, callbacks := true, profile := true) -> Array:
	var out: Array = Asks.remember_steps(save, id) if profile and (context.begins_with("date") or context.begins_with("night")) else []   # they bring your answer back, 6+ evenings later
	if out.is_empty() and callbacks:
		out = Callbacks.extra_steps(save, id, context)
	if out.is_empty() and profile:
		out = Profile.lines(save, id, context)
	_personal = not out.is_empty()
	return out


# --- The date ---------------------------------------------------------------

func _start_date(id: String, place: String) -> void:
	var plan_steps: Array = []
	if place == Plans.ID:   # "<Name>'s plan" on her room board: she picks the place and has set something up
		var pl := Plans.take(save, id)
		place = String(pl.get("place", D.CAST[id].fav))
		plan_steps = pl.get("steps", [])
	_date_id = id
	_place = place
	_gained = 0
	_date_log = []
	_finale_choice = ""
	var r: Array = D.route(id)
	var st := step(id)
	var ended: String = save.ended.get(id, "")
	var fav_bonus: int = D.FAV_BONUS if D.CAST[id].fav == place else 0
	if st < r.size() and r[st].get("finale", false) and hearts(id) + fav_bonus < D.FINALE_HEARTS:
		_scene = D.EXTRA[id].FRIENDS
		_finale_choice = "friends"
		_kind = "friends"
	elif st < r.size():
		_scene = r[st]
		_kind = "route"
	elif st == r.size() and ended == "stay":
		_scene = D.epilogue(id)
		_kind = "epilogue"
	else:
		_scene = D.QUIET_EVENING
		_kind = "quiet"
	_queue = []
	_queue.append(["n", warm.place(id, place).line])
	_queue.append_array(Weather.steps(save, id, place))   # a rainy evening: the place under the rain, and her line
	_queue.append(["s", "neutral", warm.place_line(id, place)])
	if D.CAST[id].fav == place:
		_queue.append(["heart", D.FAV_BONUS])
	_queue.append_array(Resort.extra_steps(save, id, place))   # a resort place she loves (+1), or the one she avoids (why, once)
	_queue.append_array(plan_steps)
	_queue.append_array(Booth.steps(save, id, place))   # at the Lantern Market: a strip for the album (three each)
	_queue.append_array(KissPlace.steps(save, id, place))   # back where your first kiss was (twice each)
	# relationship stage (scripts/features/stages.gd): a greeting in the tone of where you are, then a talk that plays once
	_queue.append_array(Stages.steps(save, id, "greet"))
	if _kind != "friends":
		_queue.append_array(Leanings.place_steps(save, id, place))   # your sort of place (from your guest card): why she thought of you
		_queue.append_array(Leanings.steps(save, id, int(save.evenings)))   # her gift back, or a flirt line in the style your card asked for
		_queue.append_array(Arcs.steps(save, id))   # the next chapter of her story, if a night together opened one
		_queue.append_array(Jealousy.steps(save, id))   # the crew day, or the other one you're seeing (at most one beat)
		_queue.append_array(Stages.steps(save, id, "talk"))
	# extra steps, in order: calendar beat, (arrival), mystery clue, one personal line, the evening, milestone
	_queue.append_array(Mysteries.extra_steps(save, id, "date", N.nights(save, id)))
	_queue.append_array(_personal_line(id, "date:%d" % step(id), _kind in ["route", "epilogue"], _kind != "friends"))
	if _kind in ["quiet", "epilogue"] or (_kind == "route" and not _scene.get("finale", false)):
		# now and then they ask about you (no hearts, no wrong answer): their own questions and the rest of your guest
		# card (Q4) take turns, so neither waits for the other to run out
		var ev := int(save.evenings)
		var ask: Array = []
		if CardAsks.goes_first(save, id, ev):
			ask = CardAsks.steps(save, id, ev)
		if ask.is_empty():
			ask = Asks.steps(save, id, ev)
		if ask.is_empty() and Asks.question(save, id, ev).is_empty():
			ask = CardAsks.steps(save, id, ev)
		_queue.append_array(ask)
	_queue.append_array(_scene.steps)
	if _kind in ["quiet", "epilogue"] or (_kind == "route" and not _scene.get("finale", false)):   # not after a finale's big question
		_queue.append_array(Stages.steps(save, id, "goodnight"))
	var ms: Dictionary = Milestones.check(save, id, "date")
	var ms_steps: Array = ms.get("steps", [])
	if String(ms.get("key", "")) == "kiss":
		KissPlace.note(save, id, place)   # remember where (kiss_place.gd)
	_queue = Calendar.wrap(save, id, _queue) + ms_steps
	_build_date_screen()
	_advance()


func _build_date_screen() -> void:
	_clear()
	_music("date")
	_bg(warm.place(_date_id, _place).bg, 0.1)
	_figure = warm.build_date(root, _date_id, float(hearts(_date_id)) / float(D.FINALE_HEARTS))
	_set_mood("neutral")
	var title := _label("%s  ·  %s" % [D.CAST[_date_id].name, _scene.title], 20, f_title, C_PAPER)
	title.position = Vector2(30, 20)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.add_theme_color_override("font_outline_color", C_NIGHT)
	title.add_theme_constant_override("outline_size", 5)
	root.add_child(title)
	var hr := _hearts_row(_date_id)
	hr.autowrap_mode = TextServer.AUTOWRAP_OFF
	hr.position = Vector2(30, 52)
	hr.add_theme_color_override("font_outline_color", C_PAPER)
	hr.add_theme_constant_override("outline_size", 4)
	hr.name = "HeartsRow"
	root.add_child(hr)
	var lb: Control = LetterBox.new()   # letter paper (Nero 10 Dec 10:03, option A)
	var lw := 690.0 if letter_beside else 1160.0   # beside: ends left of her skirt (Nero 10:09 "still overlaps")
	lb.high_contrast = settings.get_value("high_contrast")
	lb.reduced = _reduced()
	lb.colors = {D.CAST[_date_id].name: Color(D.CAST[_date_id].color)}
	lb.default_color = C_ROSE
	lb.busy_fn = func() -> bool: return voices.busy() or _waiting_choice   # the "go on" mark waits for the line and hides during a choice
	root.add_child(lb)
	lb.setup(34.0 if letter_beside else 60.0, lw, 704.0, f_body, f_hand, _fs(22), 30, "tap to go on" if OS.has_feature("mobile") else "click, Space or Enter")
	lb.enter()
	lb.add_options(["hide", "auto", "log", "skip"], f_hand)
	lb.option.connect(_date_option)
	lb.ticked.connect(_date_tick)
	_box = lb
	_name_lbl = lb.name_lbl
	_text_lbl = lb.text_lbl
	_hidden = false
	_auto = bool(save.get("auto_read", false))
	_skip = false
	_auto_wait = 0.0
	lb.pens.auto.on = _auto
	for n in [title, hr]:
		n.add_to_group("date_ui")
	if Weather.rain(save) and _kind != "night":   # rain over the date, and its sound, very quiet
		root.add_child(Weather.make_fx())
		var rs: AudioStream = warm.sfx.loop_stream("rain") if warm and warm.sfx else null
		if rs:
			var rp := AudioStreamPlayer.new()
			rp.bus = Buses.bus("Ambience")
			rp.stream = rs
			rp.volume_db = -26.0
			rp.autoplay = true
			root.add_child(rp)
	_choices = warm.make_choices(root)
	var skip := _button("Leave the date", _leave_date, false, 14)
	skip.position = Vector2(1100, 16)
	skip.add_to_group("date_ui")
	root.add_child(skip)


func _outfit_of(id: String) -> String:
	var o := String((save.get("outfits", {}) as Dictionary).get(id, ""))
	return o if O.has(id, o) else ""


## On their own seaside or hot-spring date they dress for the place when a set for it exists.
const SHORE_WEAR := {"seaside": ["beach", "seaside"], "springs": ["springs"]}


## What they wear right now: a pajama set around a night together, else the chosen outfit.
func _wearing(id: String) -> String:
	if _kind == "night":
		var pj := O.pajama(id, false, N.nights(save, id))
		if pj != "":
			return pj
	if _kind != "night" and _date_id == id and SHORE_WEAR.has(_place):   # barefoot by the water (Nero 8 Dec 10:46)
		for o in SHORE_WEAR[_place]:
			if O.has(id, o):
				return o
	return _outfit_of(id)


func _set_outfit(id: String, o: String) -> void:
	if not save.has("outfits"):
		save["outfits"] = {}
	save.outfits[id] = o
	_save()
	_pick_place(id)


func _set_mood(m: String) -> void:
	var p := O.path(_date_id, m, _wearing(_date_id))
	warm.set_mood(p, m)
	if not _reduced():
		_figure.modulate = Color(1, 1, 1, 0.75)
		create_tween().tween_property(_figure, "modulate", Color.WHITE, 0.18)


func _gui_input(e: InputEvent) -> void:
	pass


func _unhandled_input(e: InputEvent) -> void:
	if _box == null or not is_instance_valid(_box):
		return
	if is_instance_valid(_log_view):
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_L, KEY_SPACE, KEY_ENTER]):
			get_viewport().set_input_as_handled()
			_close_log()
		return
	if _hidden:   # any tap or key brings the paper back, and does nothing else
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventScreenTouch and e.pressed):
			get_viewport().set_input_as_handled()
			_set_hidden(false)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		get_viewport().set_input_as_handled()
		_set_hidden(true)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
		get_viewport().set_input_as_handled()
		_date_option("log")
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_H, KEY_A, KEY_L, KEY_S]:
		get_viewport().set_input_as_handled()
		_date_option({KEY_H: "hide", KEY_A: "auto", KEY_L: "log", KEY_S: "skip"}[e.keycode])
		return
	if _waiting_choice:
		return
	var go := false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		go = true
	elif e is InputEventKey and e.pressed and not e.echo and (e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
		go = true
	if go:
		get_viewport().set_input_as_handled()
		if _skip:   # a tap stops skipping
			_set_skip(false)
			return
		if voices.busy():   # stages thread: a click while a line types shows it whole
			voices.finish()
			return
		_advance()


## The pink-pen options on the date's letter paper (Nero 10 Dec 10:30).
## hide: the paper and the date's UI step aside to look at the scene; any tap brings them back (also
## right-click or H). auto: lines go on by themselves after a reading pause (A; remembered). log: the
## lines of this date so far (L or wheel up). skip: hurry to the next choice (S; a tap stops it).
var _hidden := false
var _auto := false
var _skip := false
var _auto_wait := 0.0
var _date_log: Array = []
var _log_view: Control


func _date_option(k: String) -> void:
	if _box == null or not is_instance_valid(_box):
		return
	match k:
		"hide":
			_set_hidden(true)
		"auto":
			_auto = not _auto
			save["auto_read"] = _auto
			_save()
			_auto_wait = 0.0
			_box.pens.auto.on = _auto
		"log":
			_open_date_log()
		"skip":
			_set_skip(not _skip)


func _set_hidden(on: bool) -> void:
	_hidden = on
	var nodes: Array = [_box, _choices] + get_tree().get_nodes_in_group("date_ui")
	for n in nodes:
		if n == null or not is_instance_valid(n):
			continue
		if _reduced():
			n.visible = not on
			continue
		n.visible = true
		var tw := create_tween()
		tw.tween_property(n, "modulate:a", 0.0 if on else 1.0, 0.22).set_trans(Tween.TRANS_SINE)
		if on:
			tw.tween_callback(func(): if is_instance_valid(n) and _hidden: n.visible = false)


func _set_skip(on: bool) -> void:
	_skip = on
	if is_instance_valid(_box):
		_box.pens.skip.on = on


## Auto and skip run from the date screen's clock.
func _date_tick(dt: float) -> void:
	if _box == null or not is_instance_valid(_box) or _hidden or is_instance_valid(_log_view):
		return
	if _waiting_choice:
		if _skip:
			_set_skip(false)   # skipping stops at a choice
		return
	if _skip:
		if _queue.is_empty() or not (String(_queue[0][0]) in ["n", "s", "y", "heart"]):
			_set_skip(false)   # and before the date's end or a big moment
			return
		_auto_wait += dt
		if _auto_wait >= 0.09:
			_auto_wait = 0.0
			if voices.busy():
				voices.finish()
			_advance()
		return
	if _auto:
		if voices.busy():
			_auto_wait = 0.0
			return
		_auto_wait += dt
		var n := _text_lbl.get_parsed_text().length() if _text_lbl else 0
		if _auto_wait >= (1.1 + n * 0.035) / maxf(float(settings.get_value("auto_speed")), 0.25):
			_auto_wait = 0.0
			_advance()


func _open_date_log() -> void:
	if is_instance_valid(_log_view) or _date_log.is_empty():
		return
	_log_view = preload("res://scripts/ui/date_log.gd").new()
	_log_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(_log_view)
	_log_view.setup(_date_log, {D.CAST[_date_id].name: Color(D.CAST[_date_id].color)}, C_ROSE, f_body, f_hand, _fs(20), _reduced())
	_log_view.closed.connect(_close_log)


func _close_log() -> void:
	if is_instance_valid(_log_view):
		_log_view.leave()
	_log_view = null


func _txt(s: String) -> String:
	return s.replace("{name}", _pname())


func _advance() -> void:
	if _queue.is_empty():
		_end_date()
		return
	var st: Array = _queue.pop_front()
	match st[0]:
		"n":
			_mark_remembered(st)
			_date_log.append(["", _txt(st[1])])
			_name_lbl.text = ""
			_text_lbl.text = "[i]%s[/i]" % _txt(st[1])
			_figure.modulate = Color(1, 1, 1, 0.85)
			_type("", "")
		"s":
			_date_log.append([D.CAST[_date_id].name, _txt(st[2])])
			_name_lbl.text = D.CAST[_date_id].name
			_mark_remembered(st)
			_set_mood(st[1])
			var spill := _overflow_next or (st.size() > 3 and st[3] is Dictionary and bool(st[3].get("overflow", false)))
			_overflow_next = false
			if spill and is_instance_valid(warm.overflow):
				warm.overflow.pulse(3.2)     # her feelings overflow: the world goes soft behind her
			_text_lbl.text = _txt(st[2])
			_type(_date_id, st[1])
		"y":
			_mark_remembered(st)
			_date_log.append([_pname(), _txt(st[1])])
			_name_lbl.text = _pname()
			_text_lbl.text = _txt(st[1])
			_figure.modulate = Color(1, 1, 1, 0.8)
			_type("", "")
		"heart":
			_add_hearts(int(st[1]), "Favourite place")
			_advance()
		"night":
			_closer()
		"c":
			_show_choices(st[1])
		"stay":
			if _replay:
				var e: String = save.ended.get(_date_id, "door")
				_finale_choice = e
				if e == "stay":
					_lights_out()
				else:
					_queue = _scene.door.duplicate()
					_advance()
			else:
				_show_finale_choice(st[1], st[2])


## Stages thread: type the line in the speaker's keyboard voice (narration and you type silently).
func _type(who: String, mood: String) -> void:
	voices.reduced = _reduced()
	voices.enabled = bool(save.get("voice_blips", true))
	voices.type_line(_text_lbl, who, mood)


func _add_hearts(n: int, why := "") -> void:
	if n <= 0 or _replay:
		return
	_gained += n
	warm.hearts(n)
	save.hearts[_date_id] = hearts(_date_id) + n
	var hr = root.get_node_or_null("HeartsRow")
	if hr:
		hr.text = _hearts_text(_date_id)
	var pop := _label(("+%d ♥" % n) + (("  " + why) if why != "" else ""), 26, f_title, C_ROSE)
	pop.add_theme_color_override("font_outline_color", C_PAPER)
	pop.add_theme_constant_override("outline_size", 6)
	pop.autowrap_mode = TextServer.AUTOWRAP_OFF
	pop.position = Vector2(760, 440)
	root.add_child(pop)
	var tw := create_tween()
	if _reduced():
		tw.tween_interval(1.0)
	else:
		tw.tween_property(pop, "position:y", 360.0, 1.0)
		tw.parallel().tween_property(pop, "modulate:a", 0.0, 1.0).set_delay(0.4)
	tw.tween_callback(pop.queue_free)


## Q4: the pink-pen "she remembered" note on the letter while a line uses your answers (marked {"remembered": true}).
func _mark_remembered(st: Array) -> void:
	if _box == null or not is_instance_valid(_box) or not _box.has_method("set_remembered"):
		return
	var on: bool = st.size() > 3 and st[0] == "s" and st[3] is Dictionary and bool(st[3].get("remembered", false))
	_box.set_remembered(String(D.CAST[_date_id].name) if on else "")


func _show_choices(opts: Array) -> void:
	_waiting_choice = true
	_mark_remembered([])
	_name_lbl.text = _pname()
	_text_lbl.text = "[i]What do you do?[/i]"
	var meta = (opts[0] as Array)[3] if not opts.is_empty() and (opts[0] as Array).size() > 3 else null
	if meta is Dictionary and (meta.has("ask") or meta.has("card")) and not _date_log.is_empty():
		_name_lbl.text = String(_date_log[-1][0])   # a question about you: her question stays on the letter
		_text_lbl.text = String(_date_log[-1][1])
	var order := opts.duplicate()
	order.shuffle()  # the warmest answer isn't always first
	warm.show_choices(order, _choose)  # paper cards: tap, hold or drag closer


func _choose(o: Array) -> void:
	for c in _choices.get_children():
		c.queue_free()
	_waiting_choice = false
	if not _replay:
		Callbacks.record(save, _date_id, Callbacks.scene_key(_kind, step(_date_id), N.nights(save, _date_id)), o[0])
	if not _replay and o.size() > 3 and o[3] is Dictionary and o[3].has("ask"):
		Asks.answer(save, _date_id, str(o[3].ask), str(o[3].opt))   # they'll bring it up again weeks later
	if not _replay and o.size() > 3 and o[3] is Dictionary and o[3].has("card"):
		CardAsks.answer(save, _date_id, str(o[3].card), str(o[3].opt))   # it goes on your guest card
	_add_hearts(int(o[1]))
	if int(o[1]) > 0 and not _replay:
		var tn: String = D.EXTRA[_date_id].TONES.get(o[0], "")
		if tn != "":
			var td: Dictionary = save.tones.get(_date_id, {})
			td[tn] = int(td.get(tn, 0)) + 1
			save.tones[_date_id] = td
	var steps: Array = o[2]
	_queue = steps + _queue
	_queue.push_front(["y", o[0]])
	_advance()


var _overflow_next := false


func _show_finale_choice(yes: String, no: String) -> void:
	_waiting_choice = true
	if is_instance_valid(warm.overflow):
		warm.overflow.hold_on()          # the last-night question: only her, until you answer
	_name_lbl.text = _pname()
	_text_lbl.text = "[i]Your answer.[/i]"
	for c in _choices.get_children():
		c.queue_free()
	var by := _button(yes, func(): _finale("stay"), true, 22)
	var bn := _button(no, func(): _finale("door"), false, 20)
	_choices.add_child(by)
	_choices.add_child(bn)


func _finale(which: String) -> void:
	for c in _choices.get_children():
		c.queue_free()
	_waiting_choice = false
	_finale_choice = which
	if is_instance_valid(warm.overflow):
		warm.overflow.let_go()
	_add_hearts(2)
	if which == "stay":
		_queue = []
		_closer()
	else:
		_queue = _scene.door.duplicate()
		_overflow_next = true            # her first words after the kiss at the door
		_advance()


func _closer() -> void:
	_clear()
	_box = null
	_music("night")
	var c = Closer.new()
	c.reduced = _reduced()
	c.who_id = _date_id
	c.who_name = D.CAST[_date_id].name
	c.player_name = _pname()
	c.bg_path = warm.place(_date_id, _place).bg
	c.font_title = f_title
	c.font_body = f_body
	c.font_hand = f_hand
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	c.finished.connect(_lights_out)
	c.declined.connect(_declined)


## "Not tonight after all": always allowed, never costs a heart.
func _declined() -> void:
	_build_date_screen()
	if _kind == "night":
		_kind = "declined"
		_queue = [["s", "neutral", "Another night, then. I'd like that. ...Stay for one more cup? Just the cup."], ["n", "You stay for the cup. It's a very good cup."]]
	else:
		_finale_choice = "door"
		_queue = _scene.door.duplicate()
	_advance()


func _lights_out() -> void:
	_clear()
	_box = null
	_music("night")
	var lo := DoorNight.new()
	lo.night_no = N.nights(save, _date_id) + int(save.get("evenings", 0))
	lo.reduced = _reduced()
	lo.who = D.CAST[_date_id].name
	lo.who_id = _date_id
	lo.font_title = f_title
	lo.font_body = f_body
	lo.font_hand = f_hand
	lo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _kind == "night" and not _replay:   # every other night, a short talk in the dark before the morning
		var pt: Dictionary = Pillow.talk_for(save, _date_id, N.nights(save, _date_id) + 1)
		if not pt.is_empty():
			lo.hold_morning = true
			lo.before_morning.connect(func():
				var pv: Control = Pillow.make(pt, _date_id, {"text_scale": _fs(100) / 100.0})
				lo.add_child(pv)
				pv.finished.connect(func():
					pv.queue_free()
					lo.resume()))
	root.add_child(lo)
	lo.finished.connect(func():
		_build_date_screen()
		if _kind == "night":
			var ns: Array = D.EXTRA[_date_id].NIGHTS
			var cnt := N.nights(save, _date_id)
			var keep: String = KEEPS[_date_id][cnt % 10]
			_queue = (ns[cnt % ns.size()] as Array).duplicate() + [["n", "You keep something from last night: %s." % keep]]
			if cnt + 1 >= N.STORY_NIGHTS:
				var se: Dictionary = N.story_end(save, _date_id)
				_story_end = se.end
				_story_coda = se.coda
				var E2 = D.EXTRA[_date_id]
				var fe: Dictionary = E2.PLAIN_ENDING if _story_end == "plain" else E2.FOCUS_ENDINGS[_story_end]
				_queue += [["n", "— %s —" % fe.name]] + (fe.steps as Array).duplicate() + _personal_line(_date_id, "ending")
				_queue += Mysteries.ending_beat(save, _date_id)
				if _story_coda != "":
					var cd: Dictionary = E2.CONTRARY_CODAS[_story_coda]
					_queue += [["n", "— %s —" % cd.name]] + (cd.steps as Array).duplicate()
			_advance()
			return
		var tn := tone(_date_id)
		if _replay:
			var ek: String = save.ending.get(_date_id, "stay_tender")
			tn = ek.substr(5) if ek.begins_with("stay_") else "tender"
		var coda: Dictionary = D.EXTRA[_date_id].CODAS[tn]
		_queue = _scene.after.duplicate() + ([] if _replay else _personal_line(_date_id, "ending")) + [["n", "— %s —" % coda.name]] + coda.steps.duplicate()
		_advance())


func _leave_date() -> void:
	_box = null
	_last_key = ""
	if not _replay and _gained > 0:
		save.hearts[_date_id] = max(0, hearts(_date_id) - _gained)   # QA: leaving a date keeps no hearts
		_gained = 0
	_waiting_choice = false
	Calendar.rollback(save)     # the beat and the milestone come back next evening
	Milestones.rollback(save)
	if _replay:
		_replay = false
		_shelf()
		return
	_pick_date()


func _end_date() -> void:
	if _gift_offer(): return   # a gift from your pocket first, once per evening
	_box = null
	if _last_key != "":
		_leave_end()
		return
	if _replay:
		_replay = false
		_shelf()
		return
	var id := _date_id
	var mq := Mysteries.commit(save, id)
	if mq != "":
		_log_add(mq)
	var r: Array = D.route(id)
	var st := step(id)
	var was_route := _kind in ["route", "friends", "epilogue"]
	var act: String = {"help": "help", "rest": "rest", "night": "night", "declined": "declined"}.get(_kind, "date")
	if _kind == "night":
		var keep: String = KEEPS[id][N.nights(save, id) % 10]
		var nn: Dictionary = save.get("nights", {})
		nn[id] = int(nn.get(id, 0)) + 1
		save["nights"] = nn
		var op: Dictionary = save.get("opps", {})
		op[id] = 0   # the opportunity is spent; refill it by looking after them
		save["opps"] = op
		save.hearts[id] = hearts(id) + N.NIGHT_HEARTS_GAIN
		_gained += N.NIGHT_HEARTS_GAIN
		save["pocket"] = {"id": id, "item": keep, "evening": int(save.evenings) + 1}
		var kp: Array = save.get("night_keeps", [])
		kp.append("%s: %s" % [D.CAST[id].name, keep])
		save["night_keeps"] = kp
		if _story_end != "":
			var sk := "story_" + _story_end
			save.ending[id] = sk
			if save.ended.get(id, "") == "":
				save.ended[id] = "stay"
			var sfl: Array = save.found.get(id, [])
			if not sfl.has(sk):
				sfl.append(sk)
			if _story_coda != "" and not sfl.has("coda_" + _story_coda):
				sfl.append("coda_" + _story_coda)
			save.found[id] = sfl
	_earned = N.evening(save, id, act)
	_gift_found = Gifts.find_after(save, act)
	if was_route:
		save.step[id] = st + 1
	if _finale_choice != "":
		save.ended[id] = _finale_choice
		var key := _finale_choice
		if key == "stay":
			key = "stay_" + tone(id)
		if key == "friends":
			save.step[id] = r.size() + 1   # no romantic epilogue after the friends ending
		save.ending[id] = key
		var fl: Array = save.found.get(id, [])
		if not fl.has(key):
			fl.append(key)
		save.found[id] = fl
	save.evenings = int(save.evenings) + 1
	Milestones.settle(save)   # a milestone played tonight goes to the album with this evening's number
	if act == "date":
		Album.add(save, id, "first_date")
	if _kind == "night" or _finale_choice == "stay":
		Album.add(save, id, "first_night")
	if _story_end != "":
		Album.add(save, id, "story_end", "%s: %s" % [D.CAST[id].name, ending_name(id, "story_" + _story_end)])
	_photo = Photos.after_evening(save, id, act)   # after the milestone is in the album, so a first kiss can bring the springs photo
	save.dates = int(save.dates) + 1
	Pocket.after_evening(save, {"id": id, "act": act, "place": warm.place(id, _place).name, "finale": _finale_choice, "story": _story_end})
	var pc := D.POSTCARDS_BASE + _gained
	gacha.add_resource("postcards", pc)
	_save()
	if warm.diary_beat(id, act, func(): _result_card(id, pc)): return  # warm UI: they write in their diary first
	_result_card(id, pc)


func _book(bg: String, page: int) -> void:
	_bg(bg, 0.65)
	var book := LogBook.new()
	book.font_hand = f_hand
	book.page_no = page
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(book)


func _page(x: float, w: float, y := 84.0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = Vector2(x, y)
	v.size = Vector2(w, 560)
	v.custom_minimum_size = Vector2(w, 0)
	v.add_theme_constant_override("separation", 10)
	root.add_child(v)
	return v


func _ink(t: String, size := 18, font: Font = null, col := C_INK) -> Label:
	var l := _label(t, size, font, col)
	l.custom_minimum_size = Vector2(500, 0)
	return l


func _log_add(text: String) -> void:
	var lg: Array = save.get("log", [])
	lg.append(text)
	while lg.size() > 40:
		lg.pop_front()
	save["log"] = lg


func _result_card(id: String, pc: int) -> void:
	_clear()
	_music("home")
	var c: Dictionary = D.CAST[id]
	Breakfast.note_evening(save, id, "game" if _mini_title != "" else _kind, _finale_choice)
	var en := ending_name(id, save.ending.get(id, "")) if _finale_choice != "" else ""
	var stamp := (_mini_title.to_upper() + ": %d of 3" % _gained) if _mini_title != "" else (en.to_upper() if en != "" else "")
	if stamp == "" and _kind in ["night", "declined", "help", "rest"]:
		stamp = {"night": "A NIGHT TOGETHER", "declined": "ANOTHER NIGHT, THEN", "help": "A HELPING HAND", "rest": "TUCKED IN EARLY"}[_kind]
	if stamp == "":
		stamp = "STAYED THE NIGHT" if _finale_choice == "stay" else ("GOODNIGHT KISS" if _finale_choice == "door" else ("A LOVELY EVENING" if _gained >= 4 else ("A NICE EVENING" if _gained >= 2 else "A QUIET EVENING")))
	var what := _mini_title if _mini_title != "" else String(_scene.get("title", "an evening"))
	var entry := "Evening %d. %s and %s, %s: %s. %s" % [int(save.evenings), _pname(), c.name, warm.place(id, _place).name, what, stamp.capitalize()]
	_log_add(entry)
	_save()
	_book(warm.place(id, _place).bg, int(save.evenings))
	var head := _label("Ship's Log · shore leave no. %d" % int(save.get("leaves", 1)), 26, f_title, C_PAPER)
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	root.add_child(head)
	# left page: the log so far, newest last
	var lp := _page(60, 560)
	lp.add_child(_ink("Entries", 26, f_title, C_PLUM))
	var lg: Array = save.get("log", [])
	var from: int = max(0, lg.size() - 8)
	for k in range(from, lg.size()):
		var last: bool = k == lg.size() - 1
		lp.add_child(_ink(("♥ " if last else "") + String(lg[k]), 19 if last else 17, f_hand, C_ROSE.darkened(0.25) if last else Color(C_INK, 0.75)))
	# right page: tonight
	var rp := _page(680, 520, 96)
	var st := _label(stamp, 36, f_title, C_ROSE)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.custom_minimum_size = Vector2(520, 0)
	st.add_theme_color_override("font_outline_color", C_PAPER)
	st.add_theme_constant_override("outline_size", 4)
	rp.add_child(st)
	if not _reduced():
		st.pivot_offset = Vector2(260, 24)
		st.rotation_degrees = -4
	rp.add_child(_ink("+%d hearts tonight with %s (%d in all)" % [_gained, c.name, hearts(id)], 21, f_body))
	if en != "":
		rp.add_child(_ink("Ending found: %s. %d of %d route endings found; a new shore leave from your shelf finds the others." % [en, found_count(), D.ORDER.size() * ENDING_KEYS.size()], 18, f_hand, C_ROSE.darkened(0.3)))
	rp.add_child(_ink("+%d Postcards (%d for the evening, %d for the hearts). The Keepsake Capsule takes them." % [pc, D.POSTCARDS_BASE, _gained], 16, f_body, Color(C_INK, 0.7)))
	if not _earned.is_empty():
		var en_names: Array = []
		for e in _earned:
			en_names.append(D.CAST[e].name)
		rp.add_child(_ink("♥ A new opportunity for a night together: %s." % ", ".join(en_names), 19, f_hand, C_ROSE.darkened(0.25)))
		_earned = []
	if _gift_found != "":
		rp.add_child(_ink(Gifts.found_text(_gift_found), 17, f_hand, C_PLUM))
		_gift_found = ""
	if not _photo.is_empty():
		rp.add_child(Photos.make_note(_photo, _fs(100) / 100.0))   # "Mara sent you a photo: ...", their line, and Look at it
		_photo = {}
	if Pocket.has_new(save):
		rp.add_child(_ink(Pocket.lit_text(save), 17, f_hand, C_PLUM))
	if _kind == "night":
		rp.add_child(_ink("Opportunity %d of %d spent. Look after their rest and their life to earn the next." % [N.nights(save, id), N.STORY_NIGHTS], 16, f_body, Color(C_INK, 0.75)))
	if was_note_for(id):
		rp.add_child(_ink("A note will be under your door.", 20, f_hand, C_ROSE.darkened(0.2)))
	var left: int = LN.LEAVE_NIGHTS - int(save.evenings)
	if not save.get("unchained", false):
		rp.add_child(_ink(("%d evenings of shore leave left." % left) if left > 0 else "Shore leave ends tomorrow. One night left.", 18, f_hand, C_PLUM))
	var card := "Contrary Quest: Our Place · " + entry
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(_button("Another evening", _pick_date, true))
	if _kind != "declined" and YourNotes.can_write(save, id):
		var nb := _button("Leave %s a note" % c.name, func(): pass, false, 16)
		nb.name = "LeaveNote"
		nb.pressed.connect(_note_pick.bind(id, nb))
		h.add_child(nb)
	h.add_child(_button("Copy log card", func(): DisplayServer.clipboard_set(card), false, 16))
	h.add_child(_button("Title", _title, false, 16))
	rp.add_child(h)


## A note under her door (your_notes.gd): three to pick from, in the tone of where you are. Her answer comes on the
## phone next morning. The button turns into a small line once it's done.
func _note_pick(id: String, btn: Button) -> void:
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.55)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.name = "NoteVeil"
	root.add_child(veil)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.add_child(cc)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.custom_minimum_size = Vector2(620, 0)
	cc.add_child(col)
	col.add_child(_label("A note for %s, under her door" % D.CAST[id].name, 24, f_title, C_PAPER))
	for k in 3:
		var line: String = YourNotes.options(save, id)[k]
		col.add_child(_button("\"%s\"" % line, func():
			YourNotes.write(save, id, k)
			_save()
			veil.queue_free()
			btn.text = "Note left under her door"
			btn.disabled = true, false, 17))
	col.add_child(_button("Not tonight", veil.queue_free, false, 15))


## Gifts (scripts/features/gifts.gd): at the end of an evening, offer something from your pocket. Once per evening per person.
## give(..., false) leaves the heart to _add_hearts, so it pops, counts toward Postcards, and leaving a date keeps no hearts.
func _gift_offer() -> bool:
	if _replay or _last_key != "" or _box == null or not is_instance_valid(_box) or not Gifts.should_offer(save, _date_id, _kind):
		return false
	_waiting_choice = true
	var pk: Control = Gifts.make_picker(save, _date_id, _fs(100) / 100.0)
	root.add_child(pk)
	pk.picked.connect(func(item: String):
		pk.queue_free()
		_waiting_choice = false
		if item == "":
			Gifts.pass_tonight(save, _date_id)
			_end_date()
			return
		var r: Dictionary = Gifts.give(save, _date_id, item, false)
		_add_hearts(int(r.hearts), "A gift they love")
		_queue = (r.steps as Array).duplicate() + ([] if _personal else _personal_line(_date_id, "gift", false))   # they give one back, if tonight had no personal line yet
		_advance())
	return true


func was_note_for(id: String) -> bool:
	return _unread_note(id) >= 0


func _replay_scene(id: String, k: int) -> void:
	_replay = true
	_date_id = id
	_place = D.CAST[id].fav
	_gained = 0
	_finale_choice = ""
	var rr: Array = D.route(id)
	_scene = rr[k] if k < rr.size() else D.epilogue(id)
	if k == rr.size() - 1 and save.ended.get(id, "") == "friends":
		_scene = D.EXTRA[id].FRIENDS
	_queue = _scene.steps.duplicate()
	_build_date_screen()
	_advance()


# --- Gacha, shelf, settings, credits -----------------------------------------

func _open_gacha(to_shelf := false) -> void:
	_clear()
	_music("home")
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	for b in gacha.banners.values():
		b["art"] = load("res://assets/bg/beach.jpg")
	panel.setup(gacha, settings, {"font": f_body, "title_font": f_title, "accent_font": f_title}, {"postcards": "Postcards", "lumens": "Lumens"})
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(panel)
	panel.closed.connect(func():
		_save()
		if to_shelf:
			_shelf()
		else:
			_title())


## The Ship's Log (the shelf) from anywhere in an evening: its Back returns there.
func _open_log(back: Callable) -> void:
	_new_leave_armed = false
	_shelf_back = back
	_shelf()


func _shelf() -> void:
	_clear()
	_book("res://assets/bg/galley.jpg", 99)
	var head := _label("Ship's Log · your keepsakes and memories", 26, f_title, C_PAPER)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.position = Vector2(30, 18)
	root.add_child(head)
	# Q5 follow-up (21 Dec): keepsakes, endings and memories pinned in the book, not listed (scripts/ui/log_board.gd)
	var board := LogBoard.new()
	board.name = "LogBoard"
	board.setup(_board_ctx())
	root.add_child(board)
	board.replay.connect(_replay_scene)
	var nl := _button("Yes, start a new shore leave" if _new_leave_armed else "Start a new shore leave", _new_leave, _new_leave_armed, 14)   # armed: the board says what resets
	nl.name = "NewLeave"
	# top right of the screen, like "Unchain time" on the evening picker; wraps when it asks "Are you sure?"
	var nl_f: Font = nl.get_theme_font("font")
	var nl_room := 1240.0 - 24.0 - (30.0 + head.get_combined_minimum_size().x)
	var nl_w := minf(nl_f.get_string_size(nl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nl.get_theme_font_size("font_size")).x + 48.0, nl_room)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nl.custom_minimum_size = Vector2(nl_w, 0)
	root.add_child(nl)
	nl.size = nl.get_combined_minimum_size()
	nl.position = Vector2(1240.0 - nl.size.x, maxf(6.0, 34.0 - nl.size.y * 0.5))
	var back := _button("Back", func():
		_new_leave_armed = false
		if _shelf_back.is_valid():
			_shelf_back.call()
		else:
			_title(), false, 16)
	back.position = Vector2(30, 682)
	root.add_child(back)
	# Log pages (v1.4 and v1.5 features) beside Back: one row when it fits, else a second row above it
	var items: Array = [_label("Log pages:", 16, f_hand, C_PAPER)]
	items[0].autowrap_mode = TextServer.AUTOWRAP_OFF
	items.append(_button("Notes (%d)" % Notes.kept(save).size(), _notes, false, 16))
	items.append(_button(Calls.log_label(save), func():
		var vp: Control = Calls.make_voicemail_page(save, {"text_scale": _fs(100) / 100.0, "reduced": _reduced()})
		root.add_child(vp)
		vp.closed.connect(func():
			_save()
			_shelf()), false, 16))
	items.append(_button("Clues", _clues, false, 16))
	items.append(_button("What they like", _gift_page, false, 16))
	var cal_b := _button("Calendar", func(): root.add_child(Calendar.make_page(save)), false, 16)
	cal_b.tooltip_text = Calendar.button_tooltip(save)
	items.append(cal_b)
	items.append(_button("Moments album (%d)" % Album.moments(save).size(), _album, false, 16))
	items.append(_button("Guest card", func(): _guest_card(false), false, 16))
	items.append(_button("Keepsake Capsule", func(): _open_gacha(true), false, 16))
	# Q5 follow-up (21 Dec): the log pages are coloured index tabs in pen, not a row of grey pills
	var tab_cols := ["#f2c6d0", "#c9dcef", "#d9ccec", "#f3dcb4", "#cfe5d2", "#f2c6d0", "#e7d3c1", "#d9ccec"]
	if not settings.get_value("high_contrast"):
		for i in range(1, items.size()):
			_tab_style(items[i], Color(tab_cols[(i - 1) % tab_cols.size()]))
	var rows := _flow_rows(items, Vector2(130, 682), 1250.0, 10.0, 6.0)
	if rows < 682.0:
		items[0].add_theme_color_override("font_color", C_INK)   # the first row sits on the log's paper


## A log page's index tab: coloured card with a darker top edge, the name in pen.
func _tab_style(b: Button, col: Color) -> void:
	b.add_theme_font_override("font", f_hand)
	b.add_theme_font_size_override("font_size", _fs(21))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col.lightened(0.12) if st in ["hover", "pressed"] else col
		sb.set_corner_radius_all(3)
		sb.corner_radius_bottom_left = 9
		sb.corner_radius_bottom_right = 9
		sb.border_width_top = 4
		sb.border_color = col.darkened(0.25) if st != "focus" else Color("#e8b45a")
		if st == "focus":
			sb.draw_center = false
			sb.set_border_width_all(2)
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 0 if st == "focus" else 2
		sb.shadow_offset = Vector2(1, 2)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		b.add_theme_stylebox_override(st, sb)
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(cn, C_INK)


## What the Ship's Log board shows (scripts/ui/log_board.gd): everything the old lists said, as data.
func _board_ctx() -> Dictionary:
	var ks: Array = []
	for b in gacha.banners.values():
		for it in b.pool:
			var rr: Dictionary = G.RARITIES[it.rarity]
			ks.append({"name": it.name, "shape": rr.shape, "word": rr.word, "rarity": it.rarity, "own": gacha.owns(it.id), "blurb": it.get("blurb", "")})
	var lf: Array = save.get("leave_found", [])
	var lv: Array = []
	for k in LN.ORDER:
		lv.append({"name": LN.NAMES[k], "found": lf.has(k), "hint": LN.HINTS[k]})
	var dates: Array = []
	for id in D.ORDER:
		var e: String = save.ended.get(id, "")
		var rl: int = D.route(id).size()
		var chs: Array = []
		for k in min(step(id), rl + (0 if e == "friends" else 1)):
			var scn: Dictionary = D.route(id)[k] if k < rl else D.epilogue(id)
			chs.append({"k": k, "title": scn.title})
		var fl: Array = save.found.get(id, [])
		var ends: Array = []
		for k in ENDING_KEYS:
			ends.append({"name": ending_name(id, k), "found": fl.has(k)})
		var places: Array = []
		for scn in ["together", "life", "rest"]:
			var pth := "res://assets/scenes/%s_%s.png" % [id, scn]
			if ResourceLoader.exists(pth):
				places.append(pth)
		if places.is_empty():
			places.append("res://assets/art/banner_%s.jpg" % id)
		dates.append({"id": id, "name": D.CAST[id].name, "color": D.CAST[id].color, "hearts": hearts(id), "step": step(id),
			"total": rl, "ending": ending_name(id, save.ending.get(id, "")) if e != "" else "", "thumb": places[0], "places": places,
			"chapters": chs, "slots": rl + (0 if e == "friends" else 1), "endings": ends, "milestones": Milestones.list(save, id)})
	return {"fonts": {"title": f_title, "body": f_body, "hand": f_hand}, "scale": _fs(100) / 100.0, "reduced": _reduced(),
		"keepsakes": ks, "leave": lv, "leave_hint": "Tap a seal to read it. Each one is a different way the whole shore leave can end.",
		"dates": dates, "found": found_count(), "found_max": D.ORDER.size() * ENDING_KEYS.size(),
		"evenings": int(save.evenings), "leave_no": int(save.get("leaves", 1)), "player": _pname(),
		"ask": "Start again? Hearts and routes reset; keepsakes, Postcards and endings stay. Back keeps everything as it is." if _new_leave_armed else ""}


## Lays controls out left to right in rows that end at max_x, the last row's top at bottom_left.y; more rows go
## above it. Rows are HBoxContainers named "Row0", "Row1" (top first). Returns the top of the first row.
func _flow_rows(items: Array, bottom_left: Vector2, max_x: float, sep: float, row_gap: float) -> float:
	for it in items:   # measured in the tree, with their fonts
		root.add_child(it)
	var lines := _wrap_rows(items, max_x - bottom_left.x, sep)
	if lines.size() > 1:   # balance the rows: the narrowest width that still needs no more rows
		var total := 0.0
		for it in items:
			total += (it as Control).get_combined_minimum_size().x + sep
		var w := total / lines.size()
		while w < max_x - bottom_left.x:
			var try_l := _wrap_rows(items, w, sep)
			if try_l.size() <= lines.size():
				lines = try_l
				break
			w += 8.0
	var hs: Array = []
	for ln in lines:
		var h := 0.0
		for it in ln:
			h = maxf(h, (it as Control).get_combined_minimum_size().y)
		hs.append(h)
	var y := bottom_left.y
	var tops: Array = []
	for i in range(lines.size() - 1, -1, -1):
		tops.push_front(y)
		if i > 0:
			y -= float(hs[i - 1]) + row_gap
	for i in lines.size():
		var row := HBoxContainer.new()
		row.name = "Row%d" % i
		row.add_theme_constant_override("separation", int(sep))
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.position = Vector2(bottom_left.x, float(tops[i]))
		root.add_child(row)
		for it in lines[i]:
			(it as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
			it.reparent(row, false)
	return float(tops[0])


func _wrap_rows(items: Array, width: float, sep: float) -> Array:
	var lines: Array = [[]]
	var x := 0.0
	for it in items:
		var w: float = (it as Control).get_combined_minimum_size().x
		if not (lines[-1] as Array).is_empty() and x + w > width:
			lines.append([])
			x = 0.0
		(lines[-1] as Array).append(it)
		x += w + sep
	return lines


## Clues page (scripts/features/mysteries.gd): it draws its own log book.
func _clues() -> void:
	_clear()
	_bg("res://assets/bg/galley.jpg", 0.65)
	root.add_child(Mysteries.make_page(save, {"title": f_title, "body": f_body, "hand": f_hand, "fs": _fs}))
	var back := _button("Back", _shelf, false, 16)
	back.position = Vector2(30, 682)
	root.add_child(back)


## "What they like" (scripts/features/gifts.gd): the code-drawn tastes spread; it closes itself.
func _gift_page() -> void:
	_clear()
	var pg: Control = Gifts.make_page(save, _fs(100) / 100.0)
	root.add_child(pg)
	pg.closed.connect(_shelf)


## Moments album (scripts/features/album.gd): 8 moments a spread, its own Earlier/Later buttons.
func _album() -> void:
	_clear()
	_bg("res://assets/bg/galley.jpg", 0.65)
	root.add_child(Album.make_page(save, 0, _fs(100) / 100.0))
	var back := _button("Back", _shelf, false, 16)
	back.position = Vector2(30, 682)
	root.add_child(back)


## Notes under your door (scripts/features/notes.gd): four to a spread, newest first, its own Earlier / Later.
func _notes() -> void:
	_clear()
	_bg("res://assets/bg/galley.jpg", 0.65)
	root.add_child(Notes.make_page(save, {"text_scale": _fs(100) / 100.0}))
	var back := _button("Back", _shelf, false, 16)
	back.position = Vector2(30, 682)
	root.add_child(back)


func _new_leave() -> void:
	if not _new_leave_armed:
		_new_leave_armed = true
		_shelf()
		return
	_new_leave_armed = false
	for k in ["hearts", "step", "ended", "ending", "tones", "mg"]:
		save[k] = {}
	save["evenings"] = 0
	save["unchained"] = false
	save["notes_read"] = []
	save["leaves"] = int(save.get("leaves", 1)) + 1
	Callbacks.reset(save)   # picks and callbacks start over with the routes; the album, clues and tastes stay
	_save()
	_pick_date()


func _settings() -> void:
	# one sheet of the letter paper, three small groups, pink-pen sliders (1.0 review P2; Nero: no long bland lists)
	_clear()
	_bg("res://assets/bg/galley.jpg", 0.6)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	var sheet := PanelContainer.new()
	var paper: StyleBox = LetterBox.paper_style("res://assets/ui/letter_paper.png", 60, 40)
	if paper == null or settings.get_value("high_contrast"):
		paper = _panel_box(C_PAPER, 8, C_ROSE)
	paper.content_margin_left = 54; paper.content_margin_right = 54
	paper.content_margin_top = 34; paper.content_margin_bottom = 30
	sheet.add_theme_stylebox_override("panel", paper)
	sheet.custom_minimum_size = Vector2(1080, 0)
	cc.add_child(sheet)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	sheet.add_child(v)
	v.add_child(_label("Settings", 40, f_hand, C_ROSE.darkened(0.15)))
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 60)
	v.add_child(cols)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	left.add_child(_label("Reading", 22, f_title, C_INK))
	_pen_slider(left, "Text size", "text_scale", 1.0, 1.5, 0.25, func(x): return "%d%%" % int(round(x * 100)), true)
	_pen_slider(left, "Text speed", "text_speed", 0.5, 2.0, 0.25, func(x): return "slow" if x < 0.8 else ("quick" if x > 1.3 else "gentle"))
	_pen_slider(left, "Auto-read pace", "auto_speed", 0.5, 2.0, 0.25, func(x): return "slow" if x < 0.8 else ("quick" if x > 1.3 else "gentle"))
	left.add_child(_label("Comfort", 22, f_title, C_INK))
	_pen_toggle(left, "Reduce motion", "reduce_motion")
	_pen_toggle(left, "High contrast", "high_contrast", true)
	right.add_child(_label("Sound", 22, f_title, C_INK))
	for row in [["Everything", "master_volume"], ["Music", "music_volume"], ["Sounds", "sound_volume"], ["Voices", "voices_volume"], ["Sea and rain", "ambience_volume"]]:
		_pen_slider(right, row[0], row[1], 0.0, 1.0, 0.05, func(x): return "off" if x <= 0.0 else "%d%%" % int(round(x * 100)))
	right.add_child(_label("Odds are always shown in the Keepsake Capsule. That one isn't a setting.", 14, f_body, Color(C_INK, 0.6)))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 24)
	v.add_child(foot)
	var nm: Control = LetterBox.PenButton.new()
	nm.setup("log", "change your name", f_hand, 24)
	nm.pressed.connect(func():
		save.name = ""
		_name_entry())
	foot.add_child(nm)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(sp)
	foot.add_child(_button("Back", _title, true))


## A row on the settings sheet: handwritten name, a pink-pen slider with the painted heart as its knob, the value.
## rebuild: the page is built again after a change (text size changes every label).
func _pen_slider(parent: Control, title: String, key: String, lo: float, hi: float, step: float, fmt: Callable, rebuild := false) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var l := _label(title, 26, f_hand, C_INK)
	l.custom_minimum_size = Vector2(150, 0)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo; sl.max_value = hi; sl.step = step
	sl.value = float(settings.get_value(key))
	sl.custom_minimum_size = Vector2(220, 30)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color(C_ROSE, 0.25)
	track.content_margin_top = 2; track.content_margin_bottom = 2
	track.set_corner_radius_all(2)
	var fill := track.duplicate()
	fill.bg_color = Color("#e0789a")
	sl.add_theme_stylebox_override("slider", track)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	if ResourceLoader.exists("res://assets/ui/pen_heart.png"):
		var knob := _knob_tex()
		sl.add_theme_icon_override("grabber", knob)
		sl.add_theme_icon_override("grabber_highlight", knob)
	row.add_child(sl)
	var val := _label(fmt.call(sl.value), 22, f_hand, C_ROSE.darkened(0.2))
	val.custom_minimum_size = Vector2(70, 0)
	row.add_child(val)
	sl.value_changed.connect(func(x: float):
		val.text = fmt.call(x)
		if not rebuild:
			settings.set_value(key, x))
	if rebuild:
		sl.drag_ended.connect(func(_c: bool):
			settings.set_value(key, sl.value)
			_settings())


var _knob: Texture2D
func _knob_tex() -> Texture2D:
	if _knob == null:
		var img: Image = (load("res://assets/ui/pen_heart.png") as Texture2D).get_image()
		img.resize(26, 26, Image.INTERPOLATE_LANCZOS)
		_knob = ImageTexture.create_from_image(img)
	return _knob


func _pen_toggle(parent: Control, title: String, key: String, rebuild := false) -> void:
	var on := bool(settings.get_value(key))
	var b: Control = LetterBox.PenButton.new()
	b.setup("close" if on else "hide", "%s: %s" % [title.to_lower(), "on" if on else "off"], f_hand, 26)
	b.on = on
	b.pressed.connect(func():
		settings.set_value(key, not bool(settings.get_value(key)))
		_settings())
	parent.add_child(b)


func _credits() -> void:
	_clear()
	_fill(C_NIGHT)
	var v := _center_column(900)
	v.add_child(_label("Credits and licences", 30, f_title, C_GOLD))
	v.add_child(_label("Contrary Quest: Our Place (Our Date + Our Place), a Jam Jar by Artache Creative Studio. Directed by Nero; built by Claude.\n\nCharacters, figures, banners and backdrops: Contrary Quest: Starchasers art team (AI-generated under Nero's art direction, the redesigned crew). Music: the Starchasers in-house soundtrack. Off-screen night scene: drawn in code.\n\nFonts: Cinzel, Nunito and Caveat, SIL Open Font License 1.1. Engine: Godot Engine (MIT licence, (c) Godot Engine contributors).\n\nOriginal crew designs grew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki; the crew shown here are the studio's own redesigns (Starchasers v3).\n\nMade with AI-generated art. No real money, ever. Odds always shown.", 17))
	v.add_child(_button("Back", _title, true))
