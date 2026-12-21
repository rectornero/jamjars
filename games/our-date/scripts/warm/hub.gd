extends Control
## The evening page, built around the person ("the character is the interface", WARM-UI.md).
## They stand in their own room; everything you can do tonight sits on something of theirs around them.
## The page changes no rule: it only emits what you picked. warm.gd turns that into the game's own calls.
## Owner: the warm UI thread.
##
##   var hub = Hub.new(); hub.setup(ctx, fonts, reduced, text_scale, high_contrast); parent.add_child(hub)
##
## ctx = {
##   "id", "room" (which room to draw, usually the id), "name", "color", "player", "hearts",
##   "places": [{"id", "name", "line", "fav"}], "help": title, "rest": title,
##   "mini": {"name", "label", "used"},
##   "needs": [{"key", "label", "shared", "blurb", "value" 0..100}],
##   "gate": {"open", "has", "ended", "night", "max", "conds": [[label, met, hint], ...]},
##   "outfits": [ids], "outfit": id, "outfit_labels": {id: label},
##   "figures": {"neutral": path, "bright": ..., "flustered": ..., "dozing": ...},
##   "lines": {"hello": [...], "closed": "...", "open": "..."}   (optional, overrides the room's own)
##   "scene": "life" | "rest" | "together"   (which of their three places; scenes only, see scene_room.gd)
## }

signal go_out(place_id: String)
signal care(which: String)
signal minigame
signal night
signal outfit(outfit_id: String)
signal back
signal list_view
signal sound(sfx_name: String, pitch: float)
signal moved(scene: String)      # walked to another of their places (warm.gd remembers it)
signal night_at(place: String)   # where tonight's night happens (sent just before "night")
signal talked(scene: String)     # heard the talk about the thing near them in this place
signal diary_open                # their diary, in their rest place
signal log_open                  # the Ship's Log (clues, what they like, album, notes); Back comes here again
signal nook_heard(key: String, count: int)   # "<scene>_<thing>": a small thing in the picture said its line (scripts/warm/nooks.gd)

const Talk := preload("res://scripts/warm/talk_card.gd")
const Overflow := preload("res://scripts/warm/overflow.gd")
const Nooks := preload("res://scripts/warm/nooks.gd")

const Option := preload("res://scripts/warm/hub_option.gd")
const Figure := preload("res://scripts/warm/hub_figure.gd")
const Heart := preload("res://scripts/warm/heartbeat.gd")
## Every person is drawn as three places, one need each (WARM-UI.md, "The screen is the place").
const SCENE_ROOM := "res://scripts/warm/scene_room.gd"
## The earlier code-drawn rooms: their palettes, fonts and lines are still used by the scenes.
const ROOMS := {
	"clem": "res://scripts/warm/rooms/room_clem.gd",
	"delia": "res://scripts/warm/rooms/room_delia.gd",
	"charlotte": "res://scripts/warm/rooms/room_charlotte.gd",
	"mara": "res://scripts/warm/rooms/room_mara.gd",
	"wilhelm": "res://scripts/warm/rooms/room_wilhelm.gd",
	"martin": "res://scripts/warm/rooms/room_martin.gd",
	"matilda": "res://scripts/warm/rooms/room_matilda.gd",
	"aria": "res://scripts/warm/rooms/room_aria.gd",
}
const SCREEN := Rect2(12, 58, 1256, 652)
const POSTCARDS: bool = preload("res://scripts/warm/scenes.gd").POSTCARDS   # Q5: places as painted postcards
const WORDS := ["running low", "all right", "well looked after"]
## Q5 (13 Dec): how her places are shown. "A" postcards pinned on her board (recommended, the game's default),
## "B" one card at a time that you swipe through, "C" a note in her hand with the places written on it.
## B and C are previews for the Q5 card's screenshots (tests/q5_shots.gd); the game stays on A until Nero picks.
static var q5_mode := "A"
## Depth (Nero 14 Dec 12:49 UTC picked the paper theatre, "I don't like lens"): "A" = she stands inside the room
## behind its cut front layer, paper shadows, three planes drift with your pointer or the phone's tilt, the view
## leans in toward what you point at. "flat" = the old page (tests, and Reduce motion keeps planes still).
static var depth_mode := "A"
static var depth_pointer := Vector2.ZERO   # tests: a fixed pointer for the parallax (-1..1), ZERO = live

var ctx: Dictionary = {}
var _swipe: Array = []          # Q5 B: the place cards, one shown at a time
var _swipe_i := 0
var _swipe_count: Label = null
var _drag_from := Vector2.INF
var fonts: Dictionary = {}
var reduced := false
var fscale := 1.0
var contrast := false

var room: Control
var figure: Control
var front: Control
var near: Control                 # the cut front layer (depth A)
var overflow: ColorRect           # the soft world when her feelings overflow (scripts/warm/overflow.gd)
var _drift := Vector2.ZERO
var heart: Control
var card: Control
var options: Array = []          # in keyboard order
var spots: Array = []

var _th: Dictionary = {}
var _glow := 0.0
var _hot: Control = null
var _idle_until := 0.0
var _t := 0.0
var _mouse := Vector2.ZERO
var _calm := 0.0
var _calm_said := false
var _keys := false
var _hello_i := 0
var _skew: FontVariation
var _bold: FontVariation
## The small things (scripts/warm/nooks.gd): things in the painting that only answer a tap.
var nooks: Array = []
var ink: Control                  # the pink-pen ring around the thing you touched, and the hint dots
var _ink_r := Rect2()
var _ink_t := 0.0                 # 1 when drawn, down to 0 as it fades
var _glance_key := ""             # the thing she glanced at on her own, and until when that counts as shared
var _glance_until := -100.0
var _glance_next := 12.0
var _settle_at := -1.0           # when her glance comes home (a newer glance moves it)
var _pokes: Array = []            # when you last tapped her (three quick taps and she looks away)
var _nook_i := -1                 # the N key walks through the small things


static func has_room(room_id: String) -> bool:
	return ROOMS.has(room_id) and ResourceLoader.exists(ROOMS[room_id])


static func room_script(room_id: String) -> String:
	if ResourceLoader.exists(SCENE_ROOM) and load(SCENE_ROOM).has_scenes(room_id):
		return SCENE_ROOM
	return ROOMS[room_id]


func setup(p_ctx: Dictionary, p_fonts: Dictionary, p_reduced := false, p_scale := 1.0, p_contrast := false) -> void:
	ctx = p_ctx
	fonts = p_fonts
	reduced = p_reduced
	fscale = p_scale
	contrast = p_contrast
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	_skew = FontVariation.new()
	_skew.base_font = fonts.body
	_skew.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.18, 1), Vector2.ZERO)
	_bold = FontVariation.new()
	_bold.base_font = fonts.body
	_bold.variation_embolden = 0.9
	_build()


func fs(n: int) -> int:
	return int(round(n * fscale))


## Words written on the room's own things stop growing at 1.25 (they would no longer fit their object);
## the card beside them always uses the full size, and names the thing when the text is larger than that.
func fs_room(n: int) -> int:
	return int(round(n * minf(fscale, 1.25)))


func _line(k: String, fallback: Variant = "") -> Variant:
	var mine: Dictionary = ctx.get("lines", {})
	if mine.has(k):
		return mine[k]
	return (_th.get("lines", {}) as Dictionary).get(k, fallback)


func _build() -> void:
	var rid := String(ctx.get("room", ctx.get("id", "")))
	room = load(room_script(rid)).new()
	room.ctx = ctx
	room.fonts = fonts
	room.reduced = reduced
	room.contrast = contrast
	add_child(room)
	_th = room.look()
	overflow = Overflow.new()
	overflow.reduced = reduced
	add_child(overflow)
	figure = Figure.new()
	figure.depth = depth_mode
	figure.setup(room, ctx.get("figures", {}), reduced)
	figure.noticed.connect(_on_noticed)
	if depth_mode == "A" and room.has_method("has_near") and room.has_near():
		var drop := Control.new()
		drop.name = "DepthShadow"
		drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		drop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		drop.draw.connect(func(): figure.paint_shadow(drop))
		add_child(drop)
	add_child(figure)
	if "painted" in room:
		room.painted = figure.painted()
	if depth_mode == "A" and room.has_method("has_near") and room.has_near():
		near = Control.new()
		near.mouse_filter = Control.MOUSE_FILTER_IGNORE
		near.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		near.draw.connect(func(): room.paint_near(near, true))
		add_child(near)
	front = Control.new()
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	front.draw.connect(func(): room.paint_front(front))
	add_child(front)
	nooks = []
	if room.has_method("scene") and room.has_method("painted_place") and room.painted_place():
		nooks = Nooks.of(rid, String(room.scene()))
	ink = Control.new()
	ink.name = "Ink"
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ink.draw.connect(_draw_ink)
	add_child(ink)
	_ink_t = 0.0
	_glance_next = _t + randf_range(Nooks.GLANCE_EVERY.x, Nooks.GLANCE_EVERY.y)
	_build_top()
	_build_spots()
	_build_options()
	heart = Heart.new()
	heart.position = _th.get("heart", Vector2(1172, 612))
	heart.setup(reduced)
	heart.scale = Vector2(0.8, 0.8)
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(heart)
	card = Card.new()
	card.hub = self
	add_child(card)
	_glow = 0.6 if _open() else 0.0
	var hellos: Array = _line("hello", [])
	if _open() and String(_line("open", "")) != "":
		_say(String(_line("open", "")), "", 7.0)
	elif String(ctx.get("yours_mode", "")) == "B" and String(ctx.get("yours_hello", "")) != "":   # she suggests your sort of place
		_say(String(ctx.yours_hello), "", 7.0)
	elif not hellos.is_empty():
		_hello_i = int(ctx.get("hearts", 0)) % hellos.size()
		_say(String(hellos[_hello_i]), "", 6.0)
	_refresh_heart()


func _open() -> bool:
	return bool(ctx.get("gate", {}).get("open", false))


# --- top bar -----------------------------------------------------------------------

func _chip_pal() -> Dictionary:
	var p: Dictionary = (_th.get("pal", {}) as Dictionary).duplicate()
	if not p.has("chip_ink"):
		p["chip_ink"] = "#efe6d6"
	return p


func _build_top() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	if room.has_method("painted_place") and room.painted_place():   # a bright painting: a soft dusk band keeps the words readable
		var g := Gradient.new()
		g.set_color(0, Color(0.05, 0.03, 0.06, 0.8))
		g.set_color(1, Color(0.05, 0.03, 0.06, 0.0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		gt.width = 4
		gt.height = 64
		var band := TextureRect.new()
		band.texture = gt
		band.stretch_mode = TextureRect.STRETCH_SCALE
		band.position = Vector2.ZERO
		band.size = Vector2(1280, 120)
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(band)
	var ink := Color(String(_chip_pal().chip_ink))
	var head := Label.new()
	head.text = "An evening with %s" % String(ctx.get("name", ""))
	head.add_theme_font_override("font", fonts.title)
	head.add_theme_font_size_override("font_size", fs(22))
	head.add_theme_color_override("font_color", ink)
	head.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	head.add_theme_constant_override("shadow_offset_y", 2)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.position = Vector2(290, 6)
	head.size = Vector2(700, 30)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(head)
	var sub := Label.new()
	sub.text = String(_th.get("title", ""))
	sub.add_theme_font_override("font", fonts.body)
	sub.add_theme_font_size_override("font_size", fs(14))
	sub.add_theme_color_override("font_color", Color(ink, 0.85))
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	sub.add_theme_constant_override("shadow_offset_y", 1)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(290, 6.0 + (fonts.title as Font).get_height(fs(22)) - 2.0)
	sub.size = Vector2(700, 20)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sub)


# --- the need objects ----------------------------------------------------------------

func _build_spots() -> void:
	var where: Dictionary = room.need_spots()
	var conds: Array = ctx.get("gate", {}).get("conds", [])
	for k in ["rest", "closeness", "own0", "own1", "intimacy"]:
		if not where.has(k):
			continue
		var n: Dictionary = {}
		if k.begins_with("own"):
			n = room.own_need(int(k.substr(3)))
		else:
			for d in ctx.get("needs", []):
				if String(d.get("key", "")) == k:
					n = d
		if n.is_empty():
			continue
		var s := Spot.new()
		s.hub = self
		s.position = (where[k] as Rect2).position
		s.size = (where[k] as Rect2).size
		var v := float(n.get("value", 55))
		s.card_a = "%s: %s" % [String(n.get("label", k)), WORDS[0 if v < 34.0 else (1 if v < 67.0 else 2)]]
		var blurb := String(n.get("blurb", ""))
		var ci := 0 if k == "rest" else (1 if k == "closeness" else (2 if k.begins_with("own") else -1))
		if ci >= 0 and ci < conds.size():
			blurb += ("\n" if blurb != "" else "") + ("Enough for a night together." if bool(conds[ci][1]) else "Not enough yet for a night together.")
		s.card_b = blurb
		add_child(s)
		spots.append(s)


# --- the options -----------------------------------------------------------------------

func _slot(o: Control, v: Variant) -> void:
	var r: Rect2 = v.rect if v is Dictionary else v
	o.position = r.position
	o.size = r.size
	if v is Dictionary:
		o.tilt = float(v.get("tilt", 0.0))
		if v.has("string"):
			o.string_to = (v.string as Vector2) - r.position
		if v.has("drift"):
			o.drift = v.drift


func _opt(kind: String, key: String, style: String) -> Control:
	var o := Option.new()
	o.kind = kind
	o.key = key
	o.style = style
	o.pal = _chip_pal() if style in ["chip", "plain"] else _th.get("pal", {})
	o.reduced = reduced
	o.contrast = contrast
	var fkey := String(_th.get("font", "hand"))
	if style in ["chip", "plain"]:
		o.f_main = fonts.body
		o.size_main = fs(15)
	else:
		o.f_main = _bold if fkey == "bold" else fonts.get(fkey, fonts.body)
		o.size_main = fs_room(int(_th.get("size", 22)))
	o.f_small = fonts.body
	o.size_small = fs_room(int(_th.get("small", 11)))
	o.hover_changed.connect(_on_hover.bind(o))
	o.pressed.connect(_on_pressed.bind(o))
	return o


func _caps(s: String) -> String:
	return s.to_upper() if bool(_th.get("caps", false)) else s


func _build_options() -> void:
	var places: Array = ctx.get("places", [])
	var lay: Dictionary = room.layout(places.size())
	var style := String(_th.get("style", "chalk"))
	var name := String(ctx.get("name", "them"))
	var slots: Array = lay.get("go", [])
	var mode := q5_mode if POSTCARDS else ""
	var cards: Array = _postcard_slots(slots) if mode != "" else []
	if mode in ["B", "C"] and not cards.is_empty():
		var area: Rect2 = cards[0].rect
		for cd in cards:
			area = area.merge(cd.rect)
		cards = _swipe_slots(area, cards.size()) if mode == "B" else _note_slots(area, cards.size())
	_swipe.clear()
	for i in mini(places.size(), slots.size()):
		var pl: Dictionary = places[i]
		var o := _opt("go", String(pl.id), ("line" if mode == "C" else "postcard") if mode != "" else style)
		if mode != "":
			_slot(o, cards[i])
			var bgp := String(pl.get("bg", ""))
			o.thumb = load(bgp) if bgp != "" and ResourceLoader.exists(bgp) else null
			o.f_hand = fonts.get("hand", fonts.body)
			o.size_main = fs_room(26 if mode == "C" else 20)
			if mode == "B":
				o.visible = i == 0
				o.gui_input.connect(_swipe_drag)
				_swipe.append(o)
		else:
			_slot(o, slots[i])
		o.title = _caps(String(pl.name))
		o.note = "favourite" if bool(pl.get("fav", false)) else ("new tonight" if bool(pl.get("new", false)) else "")
		o.quiet = style == "spot" and mode == ""   # the place names are written on the board in the picture
		o.card_a = String(pl.get("line", ""))
		o.card_b = "Take %s out. Closeness grows; it costs a little rest.%s" % [name, "  Their favourite place: one more heart." if bool(pl.get("fav", false)) else ""]
		if bool(pl.get("yours", false)) and String(ctx.get("yours_mode", "")) == "A":   # your sort of place (leanings.gd)
			if mode == "A":
				o.yours = true   # a pink pen star on the postcard
			elif o.note == "":
				o.note = "your sort"
			o.card_b += "  Your sort of place, from your guest card: closeness grows a little more."
		if String(pl.id) == "plan":   # she planned tonight (scripts/features/plans.gd)
			o.note = "her surprise"
			o.card_b = "%s has planned tonight and won't say where. Go along with it." % name
		_add(o)
	if mode == "B" and _swipe.size() > 1:
		_swipe_controls()
	if lay.has("help"):
		_build_help(lay, style)
	if lay.has("rest"):
		_build_rest(lay, style)
	if lay.has("mini"):
		_build_mini(lay, style)
	for nk in ["night", "night_seaside", "night_springs"]:
		if lay.has(nk):
			_build_night(lay, style, nk)
	if lay.has("item"):
		_build_item(lay, style)
	if lay.has("diary"):
		_build_diary(lay, style)
	for ex in lay.get("exits", []):
		var e := _opt("move", String(ex.scene), style)
		_slot(e, ex)
		e.title = String(ex.title)
		e.over = "WALK TO"
		e.card_a = String(ex.get("line", ex.title))
		e.card_b = String(ex.get("what", ""))
		_add(e)
	_build_corner(name)


## Q5 (13 Dec): the places become painted postcards pinned in two columns over where the room's list was.
## Same count and order as the room's own slots, so keys and focus order stay as they were.
func _postcard_slots(slots: Array) -> Array:
	var out: Array = []
	if slots.is_empty():
		return out
	var u: Rect2 = (slots[0].rect if slots[0] is Dictionary else slots[0])
	for sl in slots:
		u = u.merge(sl.rect if sl is Dictionary else sl)
	var n := slots.size()
	var cols := 3 if n > 6 else (2 if n > 3 else 1)   # 7+ places: a third column keeps the cards big enough to read
	var rows := int(ceil(n / float(cols)))
	var gap := 12.0
	var cw := 150.0 if cols < 3 else 136.0
	var top := clampf(u.position.y - 10.0, SCREEN.position.y + 60.0, 400.0)
	var bottom := minf(maxf(u.end.y + 20.0, top + 300.0), SCREEN.end.y - 70.0)
	var ch := clampf((bottom - top - gap * (rows - 1)) / rows, 64.0, 112.0)
	cw = minf(cw, ch * 1.55)
	var w := cols * cw + (cols - 1) * gap
	var left := u.get_center().x - w * 0.5
	if figure and cols > 2:   # the wider board steps right rather than cover her
		left = maxf(left, (figure.body() as Rect2).end.x + 12.0)
	left = clampf(left, SCREEN.position.x + 80.0, SCREEN.end.x - 80.0 - w)
	for i in n:
		var col := i % cols
		var row := i / cols
		var tilt: float = [-0.035, 0.025, 0.04, -0.02, 0.015, -0.04][i % 6]
		out.append({"rect": Rect2(left + col * (cw + gap), top + row * (ch + gap), cw, ch), "tilt": tilt})
	return out


## Q5 B: one big card where the postcards were, the others stacked behind it.
func _swipe_slots(area: Rect2, n: int) -> Array:
	var w := minf(area.size.x, 290.0)
	var h := minf(area.size.y - 40.0, w * 0.82)
	var r := Rect2(area.get_center().x - w * 0.5, area.position.y + 6.0, w, h)
	var paper := Paper.new()
	paper.kind = "stack"
	paper.rect = r
	paper.count = n
	add_child(paper)
	var out: Array = []
	for i in n:
		out.append({"rect": r, "tilt": -0.02})
	return out


## Q5 B: arrows either side and "2 of 7" under the card; dragging the card sideways turns it too.
func _swipe_controls() -> void:
	var r := Rect2(_swipe[0].position, _swipe[0].size)
	for d in [-1, 1]:
		var a := _opt("swipe", str(d), "line")
		a.f_hand = fonts.get("hand", fonts.body)
		a.size_main = fs_room(40)
		a.title = "‹" if d < 0 else "›"
		a.card_a = "Another place."
		_slot(a, Rect2((r.position.x - 46.0) if d < 0 else (r.end.x + 8.0), r.get_center().y - 26.0, 38.0, 52.0))
		_add(a)
	_swipe_count = Label.new()
	_swipe_count.add_theme_font_override("font", fonts.get("hand", fonts.body))
	_swipe_count.add_theme_font_size_override("font_size", fs_room(22))
	_swipe_count.add_theme_color_override("font_color", Color("#fbf3e4"))
	_swipe_count.add_theme_color_override("font_outline_color", Color(0.16, 0.1, 0.2, 0.85))
	_swipe_count.add_theme_constant_override("outline_size", 6)
	_swipe_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_swipe_count.position = Vector2(r.position.x, r.end.y + 16.0)
	_swipe_count.size = Vector2(r.size.x, 30.0)
	_swipe_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_swipe_count)
	_turn(0)


func _turn(by: int) -> void:
	if _swipe.is_empty():
		return
	_swipe_i = posmod(_swipe_i + by, _swipe.size())
	for i in _swipe.size():
		_swipe[i].visible = i == _swipe_i
	if _swipe_count:
		_swipe_count.text = "%d of %d   ·   swipe for more" % [_swipe_i + 1, _swipe.size()]


func _swipe_drag(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if e.pressed:
		_drag_from = e.global_position
	elif _drag_from != Vector2.INF:
		var dx: float = e.global_position.x - _drag_from.x
		_drag_from = Vector2.INF
		if absf(dx) > 40.0:
			sound.emit("rustle", 1.0)
			_turn(-1 if dx > 0.0 else 1)
			get_viewport().set_input_as_handled()


## Q5 C: a note in her hand pinned where the postcards were, one written line per place.
func _note_slots(area: Rect2, n: int) -> Array:
	var r := area.grow_individual(10.0, 6.0, 10.0, 10.0)
	r.size.x = maxf(r.size.x, 300.0)
	var paper := Paper.new()
	paper.kind = "note"
	paper.rect = r
	paper.ink = Color(String(ctx.get("color", "#b5436a")))
	paper.head = "Where to tonight?"
	paper.sign = "— " + String(ctx.get("name", ""))
	paper.font = fonts.get("hand", fonts.body)
	paper.size_head = fs_room(26)
	add_child(paper)
	var top := r.position.y + 50.0
	var lh := minf(42.0, (r.size.y - 50.0 - 40.0) / maxf(1.0, n))
	paper.rule = lh
	var out: Array = []
	for i in n:
		out.append({"rect": Rect2(r.position.x + 22.0, top + i * lh, r.size.x - 44.0, lh), "tilt": 0.0})
	return out


func _build_help(lay: Dictionary, style: String) -> void:
	var h := _opt("help", "", style)
	_slot(h, lay.help)
	h.over = "HELP"
	h.title = _caps(String(ctx.get("help", "Help")))
	h.card_a = "Look after their own life tonight."
	h.card_b = "Raises their own needs a lot. Closeness a little."
	_add(h)


func _build_rest(lay: Dictionary, style: String) -> void:
	var r := _opt("rest", "", style)
	_slot(r, lay.rest)
	r.over = "REST"
	r.title = _caps(String(ctx.get("rest", "Rest")))
	r.card_a = "Let them rest tonight."
	r.card_b = "Raises their rest a lot. Closeness a little."
	_add(r)


func _build_mini(lay: Dictionary, style: String) -> void:
	var mi: Dictionary = ctx.get("mini", {})
	var m := _opt("mini", "", style)
	_slot(m, lay.mini)
	m.over = "TOGETHER"
	m.title = _caps(String(mi.get("name", "A game")))
	m.blocked = bool(mi.get("used", false))
	m.card_a = ("Already played %s this week." % String(mi.get("name", "it"))) if m.blocked else String(mi.get("label", ""))
	m.card_b = "Ask again after your next date." if m.blocked else "A small game together. Closeness grows a little."
	_add(m)


func _build_night(lay: Dictionary, style: String, nk := "night") -> void:
	var g: Dictionary = ctx.get("gate", {})
	var where := String(ctx.get("scene", "rest")) if nk == "night" else nk.substr(6)
	var n := _opt("night", where, style)
	_slot(n, lay[nk])
	n.boxed = true
	n.over = "THE NIGHT"
	if nk != "night" and _open():    # their seaside spot or their hot spring
		var spot := String(ctx.get("shore_names", {}).get(where, where.capitalize()))
		n.title = _caps("Or: %s" % spot)
		n.lit = 0.6
		n.card_a = "Spend the night at %s instead." % spot
		n.card_b = String(ctx.get("night_lines", {}).get(where, ""))
		_add(n)
		return
	if bool(g.get("ended", false)):
		n.title = _caps("Your story has its ending")
		n.blocked = true
		n.card_a = "Your story together has reached its ending."
		n.card_b = "Every evening is still yours to spend with them."
	elif _open():
		n.title = _caps("Stay the night")
		n.note = "%d of %d" % [int(g.get("night", 1)), int(g.get("max", 10))]
		n.lit = 1.0
		n.card_a = String(_line("open", "Opportunity %d of %d is ready." % [int(g.get("night", 1)), int(g.get("max", 10))]))
		n.voice = String(_line("open", "")) != ""
		n.card_b = "Here, tonight: %s  Opportunity %d of %d; afterwards their rest and their own life need looking after again." % [String(ctx.get("night_lines", {}).get(where, "")), int(g.get("night", 1)), int(g.get("max", 10))]
	else:
		n.title = _caps("Stay the night")
		n.note = "not yet"
		n.blocked = true
		var said := ""
		var parts: PackedStringArray = []
		for c in g.get("conds", []):
			parts.append("%s: %s" % [String(c[0]), "ready" if bool(c[1]) else "not yet"])
			if said == "" and not bool(c[1]):
				said = String(c[2])
		n.voice = said != ""
		n.card_a = said if said != "" else "All three are ready. Finish an evening together to earn opportunity %d of %d." % [int(g.get("night", 1)), int(g.get("max", 10))]
		if n.card_a == "":
			n.card_a = String(_line("closed", "Not tonight."))
		n.card_b = "  ·  ".join(parts)
	_add(n)


## A thing close to them: touch it and it opens a talk with a memory (keepsakes.gd).
func _build_item(lay: Dictionary, style: String) -> void:
	var it: Dictionary = ctx.get("items", {}).get(String(ctx.get("scene", "")), {})
	if it.is_empty():
		return
	var o := _opt("item", String(ctx.get("scene", "")), style)
	_slot(o, lay.item)
	o.title = String(it.get("name", "Something of theirs"))
	var heard: bool = (ctx.get("seen", []) as Array).has(String(ctx.get("scene", "")))
	o.note = "heard" if heard else ""
	o.card_a = "Something of %s's. Ask about it." % String(ctx.get("name", "theirs"))
	o.card_b = "You've heard this one. They'll tell it again." if heard else "A memory of theirs. It changes nothing; it's for knowing them."
	_add(o)


## Their diary: sneak a read (risky), or read it freely once they've handed it to you (diary.gd).
func _build_diary(lay: Dictionary, style: String) -> void:
	var d: Dictionary = ctx.get("diary", {})
	var m := String(d.get("mode", "none"))
	var o := _opt("diary", "", style)
	_slot(o, lay.diary)
	o.title = "Her diary" if m != "shared" else "Her diary (yours to read)"
	match m:
		"empty":
			o.blocked = true
			o.card_a = "Closed. You haven't seen her write in it yet."
		"locked":
			o.blocked = true
			o.card_a = "It isn't where it was. She's moved it, for now."
			o.card_b = "After you were seen reading it. It comes back in a few evenings."
		"handover":
			o.lit = 1.0
			o.card_a = "She's holding it, as if she wants to give you something."
		"shared":
			o.card_a = "She gave it to you to read. %d entries." % int(d.get("count", 0))
		_:
			o.card_a = "Left %s. She's only in the next room." % String(d.get("hide", "on the side"))
			o.card_b = "Read it while she's away? %d new. The longer you stay, the closer her footsteps." % int(d.get("unread", 0))
	_add(o)


## The common corner: the same place in every room.
func _build_corner(name: String) -> void:
	var outfits: Array = ctx.get("outfits", [])
	var x := 1262.0
	var lv := _opt("list", "", "chip")
	lv.title = "List view"
	lv.size = Vector2(fs(96), 30)
	x -= lv.size.x
	lv.position = Vector2(x, 14)
	lv.card_a = "The plain list of tonight's choices."
	lv.card_b = "You can come back to the room from there."
	if not outfits.is_empty():
		var w := _opt("wear", "", "chip")
		var cur := String(ctx.get("outfit", ""))
		w.title = "Wearing: %s" % ("Usual" if cur == "" else String(ctx.get("outfit_labels", {}).get(cur, cur.capitalize())))
		w.size = Vector2(fs(210), 30)
		x -= w.size.x + 8.0
		w.position = Vector2(x, 14)
		w.card_a = "Change what %s wears on a date." % name
		w.card_b = "%d to choose from. Press to try the next one." % (outfits.size() + 1)
		_add(w)
	_add(lv)
	var b := _opt("back", "", "plain")
	b.title = "‹  Ask someone else"
	b.position = Vector2(18, 12)
	b.size = Vector2(fs(178), 34)
	b.card_a = "Back to the Ship's Log."
	_add(b)
	var hint := _opt("hint", "", "chip")       # names every thing in the picture at once (Tab does the same)
	hint.title = "Show what I can touch"
	hint.position = Vector2(18, 676)
	hint.size = Vector2(fs(200), 30)
	hint.card_a = "Names everything in the picture you can touch."
	hint.card_b = "Tab and the number keys work too." + (" N tries the small things around %s." % name if not nooks.is_empty() else "")
	_add(hint)
	var lg := _opt("log", "", "chip")
	lg.title = "Ship's Log"
	lg.position = Vector2(18, 50)
	lg.size = Vector2(fs(118), 30)
	lg.card_a = "Clues, what %s likes, your moments, notes and calls." % name
	lg.card_b = "Back brings you here again."
	_add(lg)
	var num := 1
	for o in options:
		if o.kind in ["go", "help", "rest", "mini", "night", "move", "item", "diary"]:
			o.num = num
			num += 1


func _add(o: Control) -> void:
	_grow(o)
	add_child(o)
	options.append(o)


## A long name (or bigger text) gets a bigger slot: lists grow to the right, loose things about their middle.
func _grow(o: Control) -> void:
	if o.style in ["chip", "plain", "spot", "postcard", "line"]:
		return
	var want: Vector2 = o.wanted()
	var r := Rect2(o.position, o.size)
	var w := maxf(r.size.x, minf(want.x, r.size.x * 1.6))
	var hh := r.size.y
	if o.style != "chalk" or o.boxed:   # chalk lines on a board keep their row; the words shrink instead
		hh = maxf(r.size.y, minf(want.y, r.size.y * 1.5))
	if is_equal_approx(w, r.size.x) and is_equal_approx(hh, r.size.y):
		return
	var from_left: bool = o.style in ["chalk", "tag"]
	var pos := Vector2(r.position.x if from_left else r.get_center().x - w * 0.5, r.get_center().y - hh * 0.5)
	pos.x = clampf(pos.x, 6.0, 1274.0 - w)
	pos.y = clampf(pos.y, 60.0, 716.0 - hh)
	if o.string_to != Vector2.INF:
		o.string_to += r.position - pos
	o.position = pos
	o.size = Vector2(w, hh)


# --- what the pointer and the keys do ---------------------------------------------------

func _on_hover(on: bool, o: Control) -> void:
	if on:
		_hot = o
		room.hot = o.kind
		room.hot_key = o.key
		figure.busy = true
		figure.look_toward(o.position.x + o.size.x * 0.5)
		match o.kind:
			"go": figure.set_mood("bright" if o.note != "" else "neutral")
			"mini": figure.set_mood("bright" if not o.blocked else "neutral")
			"rest": figure.set_mood("dozing")
			"night": figure.set_mood("flustered" if _open() else "neutral")
			_: figure.set_mood("neutral")
		if o.kind == "night" and _open():
			sound.emit("hum", 1.0)
			heart.thump(1)
			overflow.hold_on()
		_card_for(o)
	elif _hot == o:
		_hot = null
		room.hot = ""
		room.hot_key = ""
		figure.busy = false
		figure.look_home()
		figure.set_mood("neutral")
		card.fade()
		overflow.let_go()
	_refresh_heart()


func _on_pressed(o: Control) -> void:
	if o.blocked:
		sound.emit("rustle", 0.9)
		_card_for(o)
		return
	sound.emit("pop", 1.0)
	match o.kind:
		"go": go_out.emit(o.key)
		"help": care.emit("help")
		"rest": care.emit("rest")
		"mini": minigame.emit()
		"night":
			night_at.emit(o.key)
			night.emit()
		"item": _talk(o)
		"diary": diary_open.emit()
		"move": go_to(o.key)
		"swipe": _turn(int(o.key))
		"back": back.emit()
		"list": list_view.emit()
		"log": log_open.emit()
		"hint": _toggle_keys(o)
		"wear":
			var all: Array = [""] + (ctx.get("outfits", []) as Array)
			outfit.emit(String(all[(all.find(String(ctx.get("outfit", ""))) + 1) % all.size()]))


func _talk(o: Control) -> void:
	var it: Dictionary = ctx.get("items", {}).get(o.key, {})
	if it.is_empty():
		return
	card.fade()
	var tc := Talk.new()
	tc.setup(it.get("steps", []), String(ctx.get("name", "")), String(ctx.get("player", "You")), String(it.get("name", "")), fonts, fscale, reduced)
	tc.mood.connect(func(m): figure.set_mood(m))
	tc.finished.connect(func():
		figure.set_mood("neutral")
		var seen: Array = ctx.get("seen", [])
		if not seen.has(o.key):
			seen.append(o.key)
		ctx["seen"] = seen
		o.note = "heard"
		o.queue_redraw()
		talked.emit(o.key))
	add_child(tc)


## Walk to another of their places: the page is built again around it.
func go_to(scene: String) -> void:
	ctx["scene"] = scene
	moved.emit(scene)
	for c in get_children():
		remove_child(c)
		c.queue_free()
	options.clear()
	spots.clear()
	_hot = null
	_keys = false
	_build()


func _card_for(o: Control) -> void:
	var second: String = o.card_b
	if fscale > 1.25 and o.style != "spot" and o.kind in ["go", "help", "rest", "mini", "night", "move"]:
		second = "%s.%s" % [String(o.title).capitalize() if bool(_th.get("caps", false)) else o.title, (" " + second) if second != "" else ""]
	card.show_for(o.card_a, second, Rect2(o.position, o.size), o.voice)


func _on_noticed() -> void:
	var quips: Array = _line("caught", ["...hm?"])
	sound.emit("pop", 1.15)
	heart.thump(2)
	figure.set_mood("flustered")
	overflow.pulse(2.4)
	_say(String(quips[randi() % quips.size()]), "", 3.2)


## The person says something, beside their face.
func _say(a: String, b := "", seconds := 5.0) -> void:
	if a == "":
		return
	card.show_for(a, b, figure.head(), true)
	_idle_until = _t + seconds


func _refresh_heart() -> void:
	var bond := clampf(float(ctx.get("hearts", 0)) / 18.0, 0.0, 1.0)
	var lvl := 0.14 + bond * 0.2 + (0.2 if _open() else 0.0)
	if _hot != null and _hot.kind == "night" and _open():
		lvl += 0.35
	heart.set_level(clampf(lvl, 0.0, 1.0))


func _gui_input(e: InputEvent) -> void:
	# a click that no option took: the person, or the small toy in their room
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var at: Vector2 = e.position
		if (room.toy_rect() as Rect2).has_point(at):
			var said := String(room.touch(at))
			sound.emit("pop", 0.9)
			if said != "":
				_say(said, "", 4.0)
		elif figure.body().has_point(at):
			if not _poked():
				var hellos: Array = _line("hello", [])
				if not hellos.is_empty():
					_hello_i = (_hello_i + 1) % hellos.size()
					heart.thump(1)
					_say(String(hellos[_hello_i]), "", 5.0)
		elif not nook_at(at).is_empty():
			touch_nook(nook_at(at), at)
		else:
			_paper_tap(at)
		accept_event()


func _unhandled_key_input(e: InputEvent) -> void:
	if not is_visible_in_tree() or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.keycode == KEY_ESCAPE:
		back.emit()
		get_viewport().set_input_as_handled()
		return
	if e.keycode >= KEY_1 and e.keycode <= KEY_9:
		for o in options:
			if o.num == e.keycode - KEY_0:
				o.grab_focus()
				o.choose()
				get_viewport().set_input_as_handled()
				return
	if e.keycode == KEY_N and not nooks.is_empty():   # the small things, one by one, for keys and switches
		_nook_i = (_nook_i + 1) % nooks.size()
		var n: Dictionary = nooks[_nook_i]
		touch_nook(n, (n.rect as Rect2).get_center())
		get_viewport().set_input_as_handled()
		return
	if e.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		_show_keys()
		if get_viewport().gui_get_focus_owner() == null and not options.is_empty():
			options[0].grab_focus()
			get_viewport().set_input_as_handled()


func _toggle_keys(o: Control) -> void:
	_keys = not _keys
	for x in options:
		if x.kind != "hint":
			x.show_num = _keys
			x.queue_redraw()
	o.title = "Hide the names" if _keys else "Show what I can touch"
	o.queue_redraw()
	ink.queue_redraw()


func _show_keys() -> void:
	if _keys:
		return
	_keys = true
	for o in options:
		o.show_num = true
	ink.queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	var want := 0.0
	if _open():
		want = 1.0 if (_hot != null and _hot.kind == "night") else 0.6
	_glow = want if reduced else lerpf(_glow, want, clampf(delta * 2.5, 0.0, 1.0))
	room.glow = _glow
	# how still the pointer has been: some rooms answer stillness
	var mp := get_local_mouse_position()
	var moved := mp.distance_to(_mouse)
	_mouse = mp
	_calm = clampf(_calm + (delta / 4.0 if moved < 1.5 else -delta * 3.0 - moved * 0.004), 0.0, 1.0)
	room.calm = _calm
	if _calm >= 1.0 and not _calm_said and _hot == null and _t > _idle_until:
		_calm_said = true
		var still := String(_line("still", ""))
		if still != "":
			_say(still, "", 5.0)
	if _hot == null and _t > _idle_until and card.shown():
		card.fade()
	front.queue_redraw()
	_depth(delta, mp)
	_small_things(delta)


## Depth A, the paper theatre: three planes (the room far, her in the middle, the cut front layer near) slide
## against each other with the pointer or the phone's tilt, so she stands inside the room, not on it. When you
## point at a thing, the view leans in toward it a little (Danganronpa's camera, in paper); a tap anywhere in
## the room flexes the paper and she glances there.
const PLANES := {"room": 2.0, "her": 7.0, "near": 12.0}
var _lean_in := 0.0
var _lean_at := Vector2(640, 360)
var _flex := 0.0
var _flex_at := Vector2(640, 360)

func _depth(delta: float, mp: Vector2) -> void:
	if depth_mode == "A" and not reduced:
		var aim := depth_pointer
		if aim == Vector2.ZERO:
			var acc := Input.get_accelerometer()
			if acc.length() > 0.5:
				aim = Vector2(clampf(acc.x / 4.0, -1.0, 1.0), clampf(-acc.y / 9.8 + 0.6, -1.0, 1.0))
			else:
				aim = Vector2(clampf((mp.x - 640.0) / 640.0, -1.0, 1.0), clampf((mp.y - 360.0) / 360.0, -1.0, 1.0))
		_drift = _drift.lerp(aim, clampf(delta * 2.0, 0.0, 1.0)) if depth_pointer == Vector2.ZERO else aim
		var want := 1.0 if (_hot != null and _hot.style != "postcard" and _hot.kind != "go") else 0.0
		if _hot != null and want > 0.0:
			_lean_at = _hot.position + _hot.size * 0.5
		_lean_in = want if depth_pointer != Vector2.ZERO else lerpf(_lean_in, want, clampf(delta * 2.6, 0.0, 1.0))
		_flex = maxf(0.0, _flex - delta * 3.0)
		var lean := (_lean_at - Vector2(640, 360)) * 0.035 * _lean_in
		for pl in [["room", room], ["her", figure], ["near", near], ["her", get_node_or_null("DepthShadow")]]:
			var c: Control = pl[1]
			if c == null:
				continue
			var depth_k: float = PLANES[pl[0]]
			var z := 1.0 + 0.004 * depth_k * _lean_in + (0.012 if pl[0] != "her" else 0.0)
			var bump := sin(_flex * PI) * 0.0012 * depth_k * (1.0 if pl[0] != "her" else 0.0)
			c.pivot_offset = (_flex_at if _flex > 0.0 else Vector2(640, 360))
			c.scale = Vector2(z + bump, z - bump * 0.5)
			c.position = -_drift * Vector2(depth_k, depth_k * 0.4) - lean * depth_k / 8.0
		var drop := get_node_or_null("DepthShadow")
		if drop != null:
			drop.position += Vector2(_drift.x * 3.0, 0)
			drop.queue_redraw()


## Depth A: a tap on the painting that no option took: the paper flexes there and she glances at it.
func _paper_tap(at: Vector2) -> void:
	if depth_mode != "A":
		return
	_flex = 1.0
	_flex_at = at
	sound.emit("rustle", 1.1)
	if not figure.body().has_point(at):
		figure.look_toward(at.x)
		get_tree().create_timer(1.4).timeout.connect(func():
			if is_instance_valid(figure) and _hot == null:
				figure.look_home())



# --- the small things (scripts/warm/nooks.gd) ----------------------------------------------
## Things in the painting that are not options. A tap flexes the paper there, a pink-pen ring circles the thing,
## she glances at it and says her line about it. Nothing is counted or collected; no lens here (lens = overflow only).

func nook_at(at: Vector2) -> Dictionary:
	for n in nooks:
		if (n.rect as Rect2).has_point(at):
			return n
	return {}


func touch_nook(n: Dictionary, at: Vector2) -> void:
	var r: Rect2 = n.rect
	var id := String(ctx.get("id", ""))
	if depth_mode == "A":
		_flex = 1.0
		_flex_at = at
	sound.emit(String(n.get("sfx", "rustle")), float(n.get("pitch", 1.0)))
	_ink_r = r
	_ink_t = 1.0
	figure.look_toward(r.get_center().x)
	var shared := _glance_key == String(n.key) and _t < _glance_until
	_glance_key = ""
	if shared:     # you tapped the very thing she had just looked at
		var ss: Array = Nooks.seen(id)
		heart.thump(1)
		figure.set_mood("bright")
		_say(String(ss[randi() % ss.size()]), "", 4.5)
	else:
		var heard: Dictionary = ctx.get("nooks_heard", {})
		var hk := "%s_%s" % [String(room.scene()), String(n.key)]   # one count per thing per place, across evenings
		var count := int(heard.get(hk, 0))
		var lines := Nooks.lines_for(n, int(ctx.get("hearts", 0)))
		if lines.is_empty():
			return
		figure.set_mood(String(n.get("mood", "neutral")))
		_say(String(lines[count % lines.size()]), "", 5.0)
		heard[hk] = count + 1
		ctx["nooks_heard"] = heard
		nook_heard.emit(hk, count + 1)
	_settle_later(3.2)


## After a glance: she looks back at you and her face settles, unless something newer took her attention.
func _settle_later(seconds: float) -> void:
	_settle_at = _t + seconds


## Three quick taps on her: she looks away from your hand, flustered. True when that happened.
func _poked() -> bool:
	_pokes.append(_t)
	while not _pokes.is_empty() and _t - float(_pokes[0]) > 2.5:
		_pokes.pop_front()
	if _pokes.size() < 3:
		return false
	_pokes.clear()
	var lines: Array = Nooks.fuss(String(ctx.get("id", "")))
	sound.emit("pop", 1.25)
	heart.thump(1)
	figure.set_mood("flustered")
	var away := -1.0 if get_local_mouse_position().x >= figure.feet.x else 1.0
	figure.look_toward(figure.feet.x + away * 520.0)
	_say(String(lines[randi() % lines.size()]), "", 3.5)
	_settle_later(2.2)
	return true


## Left alone for a while, she glances at one of her small things on her own (not with Reduce motion).
func _small_things(delta: float) -> void:
	if _settle_at >= 0.0 and _t >= _settle_at:
		_settle_at = -1.0
		if _hot == null:
			figure.look_home()
			figure.set_mood("neutral")
	if _ink_t > 0.0:
		_ink_t = maxf(0.0, _ink_t - delta / (2.6 if not reduced else 1.6))
		ink.queue_redraw()
	if reduced or nooks.is_empty() or _hot != null or _t < _idle_until or card.shown() or _t < _glance_next:
		return
	var n: Dictionary = nooks[randi() % nooks.size()]
	_glance_key = String(n.key)
	_glance_until = _t + 4.0
	_glance_next = _t + randf_range(Nooks.GLANCE_EVERY.x, Nooks.GLANCE_EVERY.y)
	figure.look_toward((n.rect as Rect2).get_center().x)
	_settle_later(1.8)


## Pink pen: a loose hand-drawn ring around the thing you touched (drawn in, held, faded), and with "Show what
## I can touch" on, a small pen dot on each of the small things.
func _draw_ink() -> void:
	var pink := Color("#e0789a")
	if _keys:
		for n in nooks:
			var c := (n.rect as Rect2).get_center()
			ink.draw_circle(c, 7.0, Color(pink, 0.28))
			ink.draw_arc(c, 7.0, 0.0, TAU, 18, Color("#c25478", 0.9), 2.0, true)
	if _ink_t <= 0.0:
		return
	var r := _ink_r
	var c2 := r.get_center()
	var rx := r.size.x * 0.5 + 10.0
	var ry := r.size.y * 0.5 + 8.0
	var drawn := clampf((1.0 - _ink_t) / 0.18, 0.0, 1.0) if not reduced else 1.0
	var alpha := clampf(_ink_t / 0.35, 0.0, 1.0)
	var seed_f := r.position.x * 0.013 + r.position.y * 0.007
	var pts := PackedVector2Array()
	var steps := 40
	var sweep := TAU * 1.08 * drawn          # a pen ring overshoots its start a little
	for i in steps + 1:
		var a := -2.2 + sweep * i / float(steps)
		var wob := 1.0 + 0.045 * sin(a * 3.0 + seed_f) + 0.025 * sin(a * 7.0 + seed_f * 2.0)
		var grow := 1.0 + 0.06 * (a + 2.2) / TAU
		pts.append(c2 + Vector2(cos(a) * rx * wob * grow, sin(a) * ry * wob * grow))
	if pts.size() >= 2:
		ink.draw_polyline(pts, Color(0.1, 0.02, 0.06, 0.35 * alpha), 4.5, true)
		ink.draw_polyline(pts, Color(pink, 0.95 * alpha), 2.6, true)


# --- a spot over a need object: no action, only what it is and how it stands -------------

class Spot extends Control:
	var hub: Control
	var card_a := ""
	var card_b := ""

	func _init() -> void:
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_PASS
		mouse_default_cursor_shape = Control.CURSOR_HELP

	func _ready() -> void:
		mouse_entered.connect(func(): _on(true))
		mouse_exited.connect(func(): _on(has_focus()))
		focus_entered.connect(func(): _on(true))
		focus_exited.connect(func(): _on(false))

	func _on(v: bool) -> void:
		if v:
			hub.card.show_for(card_a, card_b, Rect2(position, size), false)
			hub._idle_until = hub._t + 60.0
		else:
			hub._idle_until = 0.0
			hub.card.fade()
		queue_redraw()

	func _draw() -> void:
		if has_focus():
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.7), false, 2.0)


# --- the card: what a thing is, in a line or two ----------------------------------------------

class Card extends Control:
	var hub: Control
	var a := ""
	var b := ""
	var voice := false
	var _alpha := 0.0
	var _want := 0.0
	const W := 400.0
	const PAD := 14.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 20
		modulate.a = 0.0

	func shown() -> bool:
		return _want > 0.5

	func fade() -> void:
		_want = 0.0

	func show_for(p_a: String, p_b: String, anchor: Rect2, p_voice: bool) -> void:
		if p_a == "" and p_b == "":
			fade()
			return
		a = p_a
		b = p_b
		voice = p_voice
		_want = 1.0
		var fa: Font = hub.fonts.get("hand", hub._skew) if voice else hub.fonts.body
		var sa: int = hub.fs(22 if voice else 17)
		var sb: int = hub.fs(14)
		var one := fa.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, sa).x
		var two := (hub.fonts.body as Font).get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, sb).x if b != "" and not b.contains("\n") else 0.0
		var natural := clampf(maxf(one, two) + 2.0, 150.0, W)
		# the widest card that finds a free spot wins; a narrower, taller card may fit beside a face
		var best_cost := INF
		for w in [natural, minf(natural, 330.0), minf(natural, 260.0)]:
			var ha := fa.get_multiline_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, w, sa).y if a != "" else 0.0
			var hb := (hub.fonts.body as Font).get_multiline_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, w, sb).y if b != "" else 0.0
			var sz := Vector2(w + PAD * 2.0, ha + hb + (6.0 if a != "" and b != "" else 0.0) + PAD * 2.0)
			var spot := _place(anchor, sz)
			var cost: float = spot[1] + (natural - w) * 0.25
			if cost < best_cost:
				best_cost = cost
				size = sz
				position = spot[0]
		queue_redraw()

	func _place(anchor: Rect2, sz: Vector2) -> Array:
		size = sz
		var face: Rect2 = hub.figure.head()
		var tries := [
			Vector2(anchor.end.x + 14.0, anchor.position.y + anchor.size.y * 0.5 - size.y * 0.5),
			Vector2(anchor.end.x + 14.0, anchor.position.y),
			Vector2(anchor.end.x + 14.0, anchor.end.y - size.y),
			Vector2(anchor.position.x - size.x - 14.0, anchor.position.y + anchor.size.y * 0.5 - size.y * 0.5),
			Vector2(anchor.position.x - size.x - 14.0, anchor.position.y),
			Vector2(anchor.position.x + anchor.size.x * 0.5 - size.x * 0.5, anchor.end.y + 12.0),
			Vector2(anchor.position.x + anchor.size.x * 0.5 - size.x * 0.5, anchor.position.y - size.y - 12.0),
		]
		var best := Vector2.INF
		var best_cost := INF
		for p in tries:
			var q := Vector2(clampf(p.x, hub.SCREEN.position.x, hub.SCREEN.end.x - size.x), clampf(p.y, hub.SCREEN.position.y, hub.SCREEN.end.y - size.y))
			var r := Rect2(q, size)
			var cost := q.distance_to(p)
			if r.intersects(anchor.grow(-2.0)):
				cost += 800.0
			if r.intersects(face) and not anchor.intersects(face):
				cost += 300.0
			if r.intersects((hub.figure.body() as Rect2).grow(-0.04 * hub.figure.h)):
				cost += 90.0
			for o in hub.options:
				if o != hub._hot and r.intersects(Rect2(o.position, o.size)):
					cost += 40.0
			for sp in hub.spots:
				if r.intersects(Rect2(sp.position, sp.size)) and not anchor.intersects(Rect2(sp.position, sp.size)):
					cost += 22.0
			if cost < best_cost:
				best_cost = cost
				best = q
		return [best, best_cost]

	func _process(delta: float) -> void:
		_alpha = _want if hub.reduced else move_toward(_alpha, _want, delta * (7.0 if _want > _alpha else 4.0))
		modulate.a = _alpha

	func _draw() -> void:
		# warm letter paper (Nero's Q1 pick for every text box): cream, ink, a rose pen edge
		var bg := Color("#fbf3e4")
		var ink := Color("#3a2a44")
		var edge := Color("#e46b8a")
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(bg, 1.0 if hub.contrast else 0.97)
		sb.set_corner_radius_all(4)
		sb.border_color = Color(edge, 0.95 if hub.contrast else 0.6)
		sb.set_border_width_all(2 if hub.contrast else 1)
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_size = 8
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var w := size.x - PAD * 2.0
		var y := PAD
		var fa: Font = hub.fonts.get("hand", hub._skew) if voice else hub.fonts.body
		var sa: int = hub.fs(22 if voice else 17)
		var sbz: int = hub.fs(14)
		if a != "":
			draw_multiline_string(fa, Vector2(PAD, y + fa.get_ascent(sa)), a, HORIZONTAL_ALIGNMENT_LEFT, w, sa, -1, ink)
			y += fa.get_multiline_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, w, sa).y + 6.0
		if b != "":
			var fb: Font = hub.fonts.body
			draw_multiline_string(fb, Vector2(PAD, y + fb.get_ascent(sbz)), b, HORIZONTAL_ALIGNMENT_LEFT, w, sbz, -1, Color(ink, 0.72))


## Q5 B and C: the paper behind the places (cards stacked behind the swipe card, or her note).
class Paper extends Control:
	var kind := "note"
	var rect := Rect2()
	var count := 1
	var ink := Color("#b5436a")
	var head := ""
	var sign := ""
	var font: Font = null
	var size_head := 26
	var rule := 42.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if kind == "stack":
			for k in mini(count - 1, 2):
				var off := Vector2(14.0 + 10.0 * k, 6.0 + 4.0 * k) * (1.0 if k == 0 else -1.0)
				draw_set_transform(rect.get_center(), (0.05 + 0.02 * k) * (1.0 if k == 0 else -1.0), Vector2.ONE)
				var r := Rect2(-rect.size * 0.5 + off, rect.size)
				draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.25))
				draw_rect(r, Color("#efe3cf").darkened(0.06 * k))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		draw_set_transform(rect.get_center(), -0.025, Vector2.ONE)
		var r := Rect2(-rect.size * 0.5, rect.size)
		draw_rect(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.3))
		draw_rect(r, Color("#fbf3e4"))
		var y := r.position.y + 50.0
		while y + rule < r.end.y - 30.0:
			draw_line(Vector2(r.position.x + 14.0, y + rule * 0.5 + 12.0), Vector2(r.end.x - 14.0, y + rule * 0.5 + 12.0), Color("#9fb6d6", 0.35), 1.0)
			y += rule
		draw_rect(Rect2(-34.0, r.position.y - 10.0, 68.0, 22.0), Color("#f2c6d2", 0.8))   # washi tape
		if font:
			draw_string(font, Vector2(r.position.x + 20.0, r.position.y + 36.0), head, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40.0, size_head, ink)
			draw_string(font, Vector2(r.position.x + 20.0, r.end.y - 12.0), sign, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 40.0, int(size_head * 0.85), ink)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
