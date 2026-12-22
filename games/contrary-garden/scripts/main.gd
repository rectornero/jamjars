extends Control
## Contrary Garden: screen, input, heavy metal effects. Rules live in garden.gd.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const BotT := preload("res://scripts/bot.gd")
const PL := preload("res://scripts/plant_lines.gd")
const L := preload("res://scripts/lines.gd")
const ShowT := preload("res://scripts/showdown.gd")
const StageT := preload("res://scripts/stage.gd")
const MerchT := preload("res://scripts/merch.gd")
const FeatT := preload("res://scripts/featured.gd")  # v0.14.4 weekly featured banners
const BSideT := preload("res://scripts/bsides_banner.gd")  # 17 Dec: B-Sides cards at the Merch Stand
const DeepT := preload("res://scripts/deep_cuts_banner.gd")  # 21 Dec: Deep Cuts cards on their own banner
const WardT := preload("res://scripts/skins.gd")  # Grimgor's Back-Room Wardrobe (cosmetic plant skins)
const SkinT := preload("res://scripts/ui/skin.gd")
const TutT := preload("res://scripts/tutorial.gd")
const ArmT := preload("res://scripts/armoury.gd")
const FxJ := preload("res://scripts/fx/juice.gd")   # v0.9.3 field juice (looks only)

# Pastel metal palette (Nero, 2026-12-07: keep it, it sharpens the oxymoron)
const C_SKY := Color("#e9dcf2")
const C_SKY2 := Color("#f7e3d7")
const C_SOIL := Color("#8a5a44")
const C_SOIL2 := Color("#7b4e3b")
const C_PATH := Color("#efe3d3")
const C_INK := Color("#1d1024")
const C_INK_SOFT := Color("#5a4466")
const C_BLOOD := Color("#c2243b")
const C_EMBER := Color("#ff9a3c")
const C_VOID := Color("#7b3fe4")
const C_MINT := Color("#bfe3c8")
const C_LILAC := Color("#c9a6dc")   # Thorn Lilac, Pastel Metal sheet addition
const C_SPECTRE := Color("#e6dcff")

var CELL := 82.0
var PLOT := Vector2(30, 128)   # UI overhaul layout (mockup ui-v1-1); portrait moves it (_layout_play)

var g: Garden
var metal: Font
var rocker: Font
var body: Font

var gesture := "baptise"
var seed_species := "daisy"
var hover := Vector2i(-1, -1)
var mode_gentle := false
var reduce_motion := false
var history: Array = []
var save := {"discovered": {}, "unlocked": D.STARTER_SPECIES.duplicate(), "greenhouse": false, "years": 0, "wins": 0,
	"best_touches": 0, "devotion": 0, "tends": 0, "rituals": [], "perfect": false, "perfect_grown": false,
	"latency": 0.0, "assist": false, "shouts_won": 0, "pixel": true, "gacha": {}, "skins": {}}
var oath := false             # Oath of Hurt (harder)
var shout                     # the Shout-Off after the Frost (showdown.gd)
var gacha                     # Jam Jar kit parody gacha (cosmetic pennants)
var mulch_got := 0            # Mulch earned by the year just finished
var arm_root: Control         # the Armoury overlay
var shed_root: Control        # the Shed: six minigames with plants from the plot
var ghost := false            # Ghost Year: the bot plays, you watch
var ghost_tainted := false    # v0.9: a Ghost Year you took over pays nothing at the end
var skin_off := false         # v0.9: true while drawing a Neighbour's plant (skins are yours only)
var ward_root: Control        # the Wardrobe picker (W)
var merch_root: Control       # the Merch Stand panel while it is open
var gallery_root: Control     # v0.9.2: the year's gallery, before the end card
var dig_mode := false         # v0.9.2: D: dig or fill furrows (free, not a gesture, not a touch)
var risk := {}                # v0.9.2: p -> {wilt, dies} for tonight, refreshed with the panel
var CISTERN_RECT := Rect2(212, 5, 128, 46)
var skin_preview := ""        # a skin being tried on in the Wardrobe (owned or not)
var ghost_t := 0.0
var bot
var fast := false             # fast nights: shows run three times quicker
var marks := {}               # Shed planning marks: cell -> 1 skull, 2 heart, 3 cross
var listen_k := 0
var herb_sp := "daisy"
var sil := false              # draw plants as black silhouettes (unknown Herbarium forms)
var spr := {}                 # models.json and tiles.json from the sprites thread (painted, faces on)
var sprite_anim := ""         # forces an animation row (the Shout-Off singer uses "lunge")
var fury_now := 0             # Fury level of the plant being drawn (painted model rocks harder)

# effects
var fx: Array = []
var shake := 0.0
var flash := 0.0
var flash_col := Color.WHITE
var anim_queue: Array = []
var anim_t := 0.0
var t_total := 0.0
var screen := "title"   # title, play, end, herbarium
var toast := ""
var toast_t := 0.0
var stamp := ""
var stamp_t := 0.0
var abstain_t := 0.0
var forecast := {}            # cell -> epitaph, for the grave forecast
var forecast_key := ""
var bang := {}                # cell -> time left of the headbang
var hitstop := 0.0
var flying: Array = []        # uprooted plants spinning off screen
var frosted := false          # corpse paint after the Long Frost
var pending_fights: Array = []

# ui nodes
var btns := {}
var seed_btns := {}
var seed_flow: HFlowContainer
var seed_keys := ""
var end_btn: Button
var listen_btn: Button
var herb_draw: Control
var herb_text: RichTextLabel
var perfect_root: Control
var perfect_draw: Control
var perfect_lbl: RichTextLabel
var perfect_btns: VBoxContainer
var tend_hold := 0.0
var holding := false
var abstain_btn: Button
var undo_btn: Button
var info: RichTextLabel
var side: RichTextLabel
var dispatch_lbl: RichTextLabel
var offer_box: HBoxContainer
var ui_root: Control
var title_root: Control
var end_root: Control
var herb_root: Control
var top: Control
var cv: CanvasItem

var audio := {}

func _ready() -> void:
	_fit_desktop_window()
	metal = load("res://assets/fonts/MetalMania-Regular.ttf")
	rocker = load("res://assets/fonts/NewRocker-Regular.ttf")
	body = load("res://assets/fonts/Inter.ttf")
	if ResourceLoader.exists("res://scripts/fx/backdrop.gd"):
		BackdropT = load("res://scripts/fx/backdrop.gd")
	if ResourceLoader.exists("res://scripts/fx/gallery_look.gd"):
		GalleryT = load("res://scripts/fx/gallery_look.gd")
	_load_save()
	_setup_buses()
	_load_audio()
	_load_sprites()
	_setup_gacha()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_ui()
	_show_title()

# ================================================================= save

## Tests run as a SceneTree script (godot -s); they get their own save so they never touch the player's.
static var SAVE_PATH: String = "user://contrary_garden.test.cfg" if (Engine.get_main_loop() != null and Engine.get_main_loop().get_script() != null) else "user://contrary_garden.cfg"

func _load_save() -> void:
	var cf := ConfigFile.new()
	var ok := cf.load(SAVE_PATH) == OK
	if not ok:
		ok = cf.load(SAVE_PATH + ".tmp") == OK  # a write cut short before its rename
	if ok and cf.has_section("save"):
		# v0.9: read every saved key, not only the defaults (tips, settings, trade codes were lost)
		for k in cf.get_section_keys("save"):
			var v = cf.get_value("save", k)
			if save.has(k):
				var dv = save[k]
				if (dv is int or dv is float) and (v is int or v is float):
					v = int(v) if dv is int else float(v)
				elif typeof(v) != typeof(dv):
					continue  # a damaged or hand-edited value: keep the default
			save[k] = v
	# older saves: starters added later (Amp Lily) were never unlocked; drop names no longer known
	var un: Array = []
	for sp in save.unlocked + D.STARTER_SPECIES:
		if sp is String and D.SPECIES.has(sp) and not sp in un:
			un.append(sp)
	save.unlocked = un
	save.rituals = save.rituals.filter(func(i): return i is int and i >= 0 and i < RITUALS.size())

## Written to a side file and renamed over the save, so a crash mid-write can't wipe it.
func _write_save() -> void:
	var cf := ConfigFile.new()
	for k in save.keys():
		cf.set_value("save", k, save[k])
	var tmp := SAVE_PATH + ".tmp"
	if cf.save(tmp) != OK or DirAccess.rename_absolute(tmp, SAVE_PATH) != OK:
		cf.save(SAVE_PATH)

func _setup_gacha() -> void:
	gacha = load("res://addons/jj_kit/jj_gacha.gd").new()
	gacha.wallet = load("res://addons/jj_kit/jj_lumens_stub.gd").open("contrary-garden")
	gacha.add_banner(MerchT.BANNER.duplicate(true))
	gacha.add_banner(WardT.BANNER.duplicate(true))
	gacha.add_banner(BSideT.banner())   # Nero 17 Dec: B-Sides cards come from the gacha
	gacha.add_banner(DeepT.banner())    # Nero 21 Dec 15:46: Deep Cuts get their own banner too
	sync_featured()
	gacha.from_dict(save.get("gacha", {}))
	gacha.greenhouse = save.greenhouse
	_hide_lumens()
	var tt: Dictionary = FeatT.TAKE_COINS.duplicate()
	tt["common"] = BSideT.TAKE_COMMON   # only B-Sides commons are cards; coin items never go on the table
	gacha.take_table = {"coins": tt}
	_sync_pulls()
	gacha.changed.connect(func(): _sync_pulls(); save["gacha"] = gacha.to_dict(); _write_save())

## The Merch Stand (template thread's themed panel with the look thread's art, Nero 14:44 "the
## gacha is so plain"). Ceremony: Rummage, Toss, Stake with true rarity, Unfurl, Results. Skip works.
func _show_merch() -> void:
	var snd := func(n: String):
		var path := "res://assets/audio/%s.wav" % n
		return load(path) if ResourceLoader.exists(path) else null
	var th = load("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/merch", {
		"banner": "merch_banner_grimgor",
		"fonts": {"title": metal, "accent": rocker},
		"colors": {"rarity": D.RARITY_COL},
		"lines": {"rummage": [
			"Grimgor digs through the crate. \"That's mine. That's also mine. Fine, take that one.\"",
			"\"I'm not hoarding. I'm curating.\"",
			"\"Careful, that one's been to three Frosts.\"",
			"Grimgor sniffs it, nods, and throws it over the fence.",
			"\"That one never fit me. Probably fits a rose.\"",
			"Grimgor holds something up to the light. \"Back-room stock. Don't ask which back room.\""],
			"legend": "I didn't hoard it. It hoarded me."},
		# Nero 15:34 "noisy": quiet paper sounds for card handling, commons silent, the big sounds kept for 4★/5★
		"sounds": {"rare": snd.call("fx/gacha_rare_0"), "epic": snd.call("fx/gacha_epic_0"), "legend": snd.call("fx/gacha_legend_0"), "toss": snd.call("card_flick"), "flip": snd.call("card_flip")},
	})
	th["ceremony"] = load("res://scripts/merch_rip.gd")
	th["screen"] = load("res://scripts/merch_poster.gd")   # v0.14.6: the stand as a gig poster (Nero 10:34)   # v0.14.3: the Seed Packet Rip (Nero 9 Dec 09:53)
	var st = load("res://addons/jj_kit/jj_settings.gd").new()
	st.set_value("reduce_motion", reduce_motion)
	var p = load("res://addons/jj_kit/jj_gacha_panel.gd").new()
	p.setup(gacha, st, {"font": body, "title_font": metal, "ink": C_INK}, {"mulch": "Mulch", "lumens": "Lumens", "coins": "Coins"}, th)
	p.portrait = portrait_ok   # v0.10.5: the stand turns upright on phones
	add_child(p)
	merch_root = p
	var back_slot := music_slot
	play_music("merch")
	p.closed.connect(func():
		p.queue_free()
		merch_root = null
		play_music(back_slot))

## v0.14.4: featured banners (scripts/featured.gd). Every banner's items are registered so owned
## ones always resolve; the stand lists only banners whose week has started (all when time is
## unchained), newest featured first. Ended ones stay open for good (the Pick a Plant shelf).
## Nero 23:57: coin items pay out Merch coins (once per copy pulled); a new 5★ card unlocks its
## species for duels at once (the Quiet Plot used to do this when you opened it).
func _sync_pulls() -> void:
	if gacha == null:
		return
	var seen: Dictionary = save.get("pull_seen", {})
	var add := 0
	for it in FeatT.all_items():
		var cnt: int = int(gacha.owned.get(it.id, {}).get("count", 0))
		if it.has("coins"):
			var was: int = int(seen.get(it.id, 0))
			if cnt > was:
				add += (cnt - was) * int(it.coins)
				seen[it.id] = cnt
		elif it.has("unlock") and cnt > 0:
			var sp := str(it.unlock)
			if not sp in save.unlocked and D.SPECIES.has(sp):
				save.unlocked.append(sp)
	save["pull_seen"] = seen
	# B-Sides cards owned at the stand, mirrored into the save so the deck builder can read them
	save["bsides"] = BSideT.owned_cards(gacha)
	save["deepcuts"] = DeepT.owned_cards(gacha)
	if add > 0:
		gacha.resources["coins"] = int(gacha.resources.get("coins", 0)) + add

func sync_featured() -> void:
	if gacha == null:
		return
	var unchained: bool = save.get("unchain_time", false)
	var shown: Array = []
	for b in FeatT.banners(Time.get_unix_time_from_system(), true):
		gacha.add_banner(b)   # registers items; no spotlight yet
	for b in FeatT.banners(Time.get_unix_time_from_system(), unchained):
		gacha.add_banner(b)
		shown.append(b.id)
	var order: Array = shown.duplicate()
	# B-Sides sits right after this week's banner (it never ends, so it never leads the stand)
	order.insert(mini(1, order.size()), BSideT.ID)
	order.insert(mini(2, order.size()), DeepT.ID)   # Deep Cuts right after the B-Sides
	for id in gacha.banner_order:
		# Nero 23:52-23:57: the garden is cut, so Grimgor's pennant-and-seed banner leaves the stand (dev Classic year keeps it)
		if id == "merch_stand" and not save.get("dev_classic", false):
			continue
		# 21 Dec (gacha thread): the Back-Room Wardrobe's skins are drawn over Quiet Plot models only
		# (dev Classic), never on cards or in duels, and it has no art: it leaves the stand too
		if id == "wardrobe" and not save.get("dev_classic", false):
			continue
		if not order.has(id) and FeatT.BANNERS.all(func(x): return x.id != id):
			order.append(id)
	gacha.banner_order = order
	_hide_lumens()

## QA 1.0 (P2-10): Lumens are a stub until the Artache wallet exists, so no price shows them.
## Flip LUMENS_LIVE when the wallet is real.
const LUMENS_LIVE := false
func _hide_lumens() -> void:
	if LUMENS_LIVE or gacha == null:
		return
	for id in gacha.banners:
		var b: Dictionary = gacha.banners[id]
		if b.has("cost") and b.cost.size() > 1:
			b.cost.erase("lumens")

## Owned pennants (or all, with the greenhouse open), for the Shout-Off fence.
func pennants() -> Array:
	var out: Array = []
	for it in MerchT.BANNER.pool:
		if gacha != null and gacha.owns(it.id):
			out.append(it)
	return out

func _unlocked() -> Array:
	return D.SPECIES_ORDER.duplicate() if save.greenhouse else save.unlocked

# ================================================================= audio

## QA 1.0 (10 Dec): one Settings with music, sound and voice volumes. Three buses under Master;
## every player that comes in on Master is a sound effect, songs and story music ask for Music,
## story voices for Voice. Volumes are 0..10 steps, saved.
const BUSES := ["Music", "SFX", "Voice"]
func _setup_buses() -> void:
	for b in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			var i := AudioServer.bus_count
			AudioServer.add_bus(i)
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, &"Master")
	# Sound pass (15 Dec): a "Duckable" bus under SFX for everyday sounds (hits, moves, flips), so a big
	# moment (an ultimate, a 5-star) can dip them, the music and the voices for a beat. Not in Settings:
	# it follows the SFX slider through SFX.
	if AudioServer.get_bus_index(&"Duckable") < 0:
		var di := AudioServer.bus_count
		AudioServer.add_bus(di)
		AudioServer.set_bus_name(di, &"Duckable")
		AudioServer.set_bus_send(di, &"SFX")
	for b in [&"Music", &"Voice"]:
		var bi := AudioServer.get_bus_index(b)
		if bi >= 0 and AudioServer.get_bus_effect_count(bi) == 0:
			AudioServer.add_bus_effect(bi, AudioEffectAmplify.new())
	# a brick-wall limiter on Master: when a big hit, a KO and a shout land on the same frame the mix
	# squashes for a moment instead of clipping (the 15 Dec recording clipped at 3 such frames)
	if AudioServer.get_bus_effect_count(0) == 0:
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -0.8
		lim.release = 0.12
		AudioServer.add_bus_effect(0, lim)
	if not get_tree().node_added.is_connected(_route_audio):
		get_tree().node_added.connect(_route_audio)
	apply_settings()

## Duck (sound pass 15 Dec): dip everyday sounds, music and voices by `db` for `hold` seconds, then let
## them back over `rel` seconds. The deepest call wins; stingers play on SFX and are not dipped.
var _duck := {"db": 0.0, "hold": 0.0, "rel": 0.3, "cur": 0.0}
func duck(db: float, hold := 0.4, rel := 0.5) -> void:
	if db < float(_duck.cur) - 0.5 or float(_duck.hold) <= 0.0:
		_duck.db = db
		_duck.rel = rel
	_duck.hold = maxf(float(_duck.hold), hold)

func _tick_duck(dt: float) -> void:
	var target := 0.0
	if float(_duck.hold) > 0.0:
		_duck.hold = float(_duck.hold) - dt
		target = float(_duck.db)
	var cur: float = _duck.cur
	if target < cur:
		cur = maxf(target, cur - dt * 120.0)                    # fast in (about 60 ms for -8 dB)
	else:
		cur = minf(target, cur + dt * absf(float(_duck.db)) / maxf(0.05, float(_duck.rel)))
	if absf(cur - float(_duck.cur)) < 0.001:
		return
	_duck.cur = cur
	var di := AudioServer.get_bus_index(&"Duckable")
	if di >= 0:
		AudioServer.set_bus_volume_db(di, cur)
	for b in [&"Music", &"Voice"]:
		var bi := AudioServer.get_bus_index(b)
		if bi >= 0 and AudioServer.get_bus_effect_count(bi) > 0:
			var fx = AudioServer.get_bus_effect(bi, 0)
			if fx is AudioEffectAmplify:
				fx.volume_db = cur

func _route_audio(n: Node) -> void:
	if (n is AudioStreamPlayer or n is AudioStreamPlayer2D) and n.bus == &"Master":
		n.bus = &"SFX"

## QA 1.0 (P1-1): background loops, one per place. Drop res://assets/music/<slot>.ogg (or .mp3) and
## it plays, looped, on the Music bus with a short crossfade; no file = silence (never a code drone:
## Nero 11:07 hated the looping bell). Slots: title, plot, battle, story_map, merch. The plot pauses
## its loop while a plant sings. design/suno-loops.md has the Suno prompts.
const MUSIC_SLOTS := ["title", "plot", "battle", "story_map", "merch"]
var music_a: AudioStreamPlayer
var music_slot := ""
func play_music(slot: String) -> void:
	if slot == music_slot:
		return
	music_slot = slot
	var st: AudioStream = null
	for ext in ["ogg", "mp3"]:
		var p := "res://assets/music/%s.%s" % [slot, ext]
		if slot != "" and ResourceLoader.exists(p):
			st = load(p)
			break
	if st is AudioStreamOggVorbis or st is AudioStreamMP3:
		st.loop = true
	var old := music_a
	if old != null:
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -40.0, 0.8)
		tw.tween_callback(old.queue_free)
	music_a = null
	if st == null:
		return
	music_a = AudioStreamPlayer.new()
	music_a.bus = &"Music"
	music_a.stream = st
	music_a.volume_db = -40.0
	add_child(music_a)
	music_a.play()
	create_tween().tween_property(music_a, "volume_db", -6.0, 0.8)

## Hush the loop under a song or cutscene (on) and bring it back (off).
func duck_music(on: bool) -> void:
	if music_a != null:
		create_tween().tween_property(music_a, "volume_db", -40.0 if on else -6.0, 0.4)

## Volume step 0..10 for a bus (default 8: a little headroom).
func vol(b: String) -> int:
	return clampi(int(save.get("vol_" + b.to_lower(), 8)), 0, 10)

func set_vol(b: String, v: int) -> void:
	save["vol_" + b.to_lower()] = clampi(v, 0, 10)
	_write_save()
	apply_settings()

## Text size 0 normal, 1 large, 2 larger; text speed 0 slow, 1 normal, 2 fast, 3 instant.
func text_size() -> int:
	return clampi(int(save.get("text_size", 1 if save.get("big_text", false) else 0)), 0, 2)

func text_speed() -> int:
	return clampi(int(save.get("text_speed", 1)), 0, 3)

## Letters a second for typed text at the reader's speed (base = the scene's own speed).
func cps(base: float) -> float:
	return base * [0.6, 1.0, 1.7, 1000.0][text_speed()]

func apply_settings() -> void:
	for b in BUSES:
		var i := AudioServer.get_bus_index(b)
		if i >= 0:
			var v := vol(b)
			AudioServer.set_bus_mute(i, v == 0)
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.001, v / 10.0)) + 1.9)   # 8/10 = 0 dB
	reduce_motion = bool(save.get("reduce_motion", false))
	big_text = text_size() > 0
	var QS = load("res://scripts/quiet/quiet_screen.gd")
	QS.TEXT_K = [1.18, 1.32, 1.48][text_size()]

func _load_audio() -> void:
	for n in ["chord", "riff", "ambient", "frost", "slam", "growl"]:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			var p := AudioStreamPlayer.new()
			p.stream = load(path)
			p.volume_db = -6.0 if n != "ambient" else -14.0
			add_child(p)
			audio[n] = p
	# 10 Dec (Nero 11:07: "a sound that gets repeated ad nauseam ... like a bell, one note, it loops
	# automatically"): the 8 s ambient drone looped forever on every screen. It no longer plays.

func _sfx(n: String) -> void:
	if audio.has(n) and is_instance_valid(audio[n]):
		audio[n].play()

# ================================================================= UI build

func _label(parent: Node, text: String, font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

## Every button in the game goes through here, so every screen wears the Pastel Metal kit
## (look/ui: riveted bone plates; kind "primary" = ember plate, "chip" = dark top-bar square).
func _button(parent: Node, text: String, size: int = 22, kind: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE  # v0.9: Enter/Space must not re-press the last button
	b.add_theme_font_override("font", metal if kind == "primary" else rocker)
	b.add_theme_font_size_override("font_size", size)
	SkinT.style_button(b, kind)
	if kind != "chip":
		b.custom_minimum_size = Vector2(0, 44)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	parent.add_child(b)
	return b

func _rich(parent: Node, size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_override("normal_font", body)
	r.add_theme_font_override("bold_font", rocker)
	r.add_theme_font_override("italics_font", body)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size + 1)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_color_override("default_color", C_INK)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

# ================================================================= HUD (UI overhaul, 7 Dec)
# Layout (ui-overhaul/mockups/ui-v1-1-play.png): top bar with the day, the 40-night track and the
# Shed icons; the garden on the left; the plant card and the fence letter on the right; the six
# gesture plates, today's pips, Abstain and Bring the Night along the bottom.

const TOPBAR_H := 56.0
var GBAR_Y := 632.0
var RCOL := Vector2(598, 64)
const RCOL_W := 664.0
const SHED := [
	["listen", "Listen", "Free and unlimited: click a plant to hear what it thinks of you. Touches nothing. (L)"],
	["herb", "Herbarium", "Every species, its forms, trait, wild riddle and anthem. (H)"],
	["armoury", "Armoury", "Madam Kettlebrand's stall: sell evolved plants for Mulch, buy seed crates. (K)"],
	["duel", "Games", "Six quick minigames played with a plant from your garden. They pay Mulch and never touch the garden. (T)"],
	["gear", "Settings", "Text size, motion, plant style, the Oath."],
	["help", "Help", "The field manual, and the First Week again. (F1)"],
]

var shed_btns := {}
var card: PanelContainer
var card_draw: Control
var card_cell := Vector2i(-1, -1)
var full_btn: Button
var letter: PanelContainer
var letter_box: VBoxContainer
var seed_box: VBoxContainer
var dusk_box: VBoxContainer
var dusk_lbl: RichTextLabel
var commission_lbl: RichTextLabel
var pips: Control
var hud_fx: Control
# v0.9.3 look modules (scripts/fx/*.gd). Each is optional: without its file the older drawing is used.
var BackdropT = null   # seasonal sky and far scenery behind the field
var GalleryT = null    # the Year's Gallery stage
var night_prev := {}
var tonight_fights: Array = []   # the Struggle as tonight will really play it (cached with night_prev)
var night_key := ""
var inspect_root: Control
var inspect_tex: TextureRect
var inspect_lbl: RichTextLabel
var inspect_name: Label
var inspect_sp := ""
var settings_root: Control
var help_root: Control
var tut
var big_text := false
var gentle_check: CheckButton

func _ui_size(n: int) -> int:
	return n + (3 if big_text else 0)

func _build_ui() -> void:
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(ui_root)
	big_text = save.get("big_text", false)

	# --- the Shed: free, always there, never touches a plant
	var shed := HBoxContainer.new()
	shed_bar = shed
	shed.add_theme_constant_override("separation", 6)
	shed.position = Vector2(1262 - SHED.size() * 64, 3)
	ui_root.add_child(shed)
	for s in SHED:
		var b := _button(shed, s[1], 11, "chip")
		b.icon = SkinT.icon(s[0])
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 24)
		b.custom_minimum_size = Vector2(58, 50)
		b.tooltip_text = s[2]
		shed_btns[s[0]] = b
	shed_btns.listen.pressed.connect(_pick_gesture.bind("listen"))
	listen_btn = shed_btns.listen
	shed_btns.herb.pressed.connect(_show_herbarium)
	shed_btns.armoury.pressed.connect(_show_armoury)
	shed_btns.duel.pressed.connect(show_duel)
	shed_btns.gear.pressed.connect(_show_settings)
	shed_btns.help.pressed.connect(_show_help)

	# --- gesture plates
	for i in D.GESTURE_ORDER.size():
		var k: String = D.GESTURE_ORDER[i]
		var b := _button(ui_root, D.GESTURES[k].label, 16)
		b.icon = SkinT.icon(k)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 28)
		b.position = Vector2(20 + i * 130, GBAR_Y + 6)
		b.size = Vector2(122, 78)
		b.custom_minimum_size = b.size
		b.tooltip_text = "%s (%d)" % [D.GESTURES[k].help, i + 1]
		b.pressed.connect(_pick_gesture.bind(k))
		b.draw.connect(_draw_plate.bind(b, k, i + 1))
		btns[k] = b

	pips = Control.new()
	pips.position = Vector2(808, GBAR_Y + 2)
	pips.size = Vector2(140, 86)
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.draw.connect(_draw_pips)
	ui_root.add_child(pips)
	undo_btn = _button(ui_root, "Undo", 13, "chip")
	undo_btn.position = Vector2(838, GBAR_Y + 58)
	undo_btn.size = Vector2(80, 26)
	undo_btn.custom_minimum_size = undo_btn.size
	undo_btn.tooltip_text = "Gentle mode: take back today's last gesture. (Ctrl+Z)"
	undo_btn.pressed.connect(_undo)

	# portrait only: flips the slot under the garden between the plant card and the fence letter
	slot_btn = _button(ui_root, "Card / Letter", 13, "chip")
	slot_btn.size = Vector2(118, 40)
	slot_btn.custom_minimum_size = slot_btn.size
	slot_btn.visible = false
	slot_btn.pressed.connect(func(): slot_card = not slot_card; _refresh())

	abstain_btn = _button(ui_root, "Abstain", 26, "primary")
	abstain_btn.position = Vector2(956, GBAR_Y + 6)
	abstain_btn.size = Vector2(156, 78)
	abstain_btn.custom_minimum_size = abstain_btn.size
	abstain_btn.tooltip_text = "Do nothing at all today. Three per season, and only before your first gesture. The most metal move. (A)"
	abstain_btn.pressed.connect(_do_abstain)
	end_btn = _button(ui_root, "Bring the\nNight", 20)
	end_btn.position = Vector2(1120, GBAR_Y + 6)
	end_btn.size = Vector2(142, 78)
	end_btn.custom_minimum_size = end_btn.size
	end_btn.tooltip_text = "End the day: the Struggle, thirst, anthems, evolutions. Needs at least one gesture. (Enter)"
	end_btn.pressed.connect(_end_day)

	# --- the plant card
	card = SkinT.make_panel("paper", 20)
	card.position = RCOL
	card.size = Vector2(RCOL_W, 318)
	card.custom_minimum_size = card.size
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(card)
	card_draw = Control.new()
	card_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_draw.draw.connect(_draw_card)
	card.add_child(card_draw)
	full_btn = _button(card_draw, "Full model  (I)", 15)
	full_btn.position = Vector2(0, 148)
	full_btn.size = Vector2(256, 40)
	full_btn.custom_minimum_size = Vector2(256, 40)
	full_btn.pressed.connect(func(): _show_inspect(card_cell))
	info = _rich(card_draw, _ui_size(14))
	info.position = Vector2(292, 116)
	info.size = Vector2(332, 90)
	info.custom_minimum_size = Vector2(332, 0)

	# --- the fence letter (dispatch, neighbours' plans, offers) / seed bag / Dusk
	letter = SkinT.make_panel("dark", 20)
	letter.position = RCOL + Vector2(0, 332)
	letter.size = Vector2(RCOL_W, 230)
	letter.custom_minimum_size = letter.size
	ui_root.add_child(letter)
	var stack := Control.new()
	stack.mouse_filter = Control.MOUSE_FILTER_PASS
	letter.add_child(stack)
	letter_box = VBoxContainer.new()
	letter_box.add_theme_constant_override("separation", 6)
	letter_box.size = Vector2(RCOL_W - 40, 190)
	stack.add_child(letter_box)
	commission_lbl = _rich(letter_box, _ui_size(14))
	commission_lbl.add_theme_color_override("default_color", Color("#e9dcf2"))
	dispatch_lbl = _rich(letter_box, _ui_size(15))
	dispatch_lbl.add_theme_color_override("default_color", Color("#efe3d3"))
	side = _rich(letter_box, _ui_size(13))
	side.add_theme_color_override("default_color", C_LILAC)
	offer_box = HBoxContainer.new()
	offer_box.add_theme_constant_override("separation", 8)
	letter_box.add_child(offer_box)

	seed_box = VBoxContainer.new()
	seed_box.size = Vector2(RCOL_W - 40, 190)
	seed_box.add_theme_constant_override("separation", 8)
	stack.add_child(seed_box)
	_label(seed_box, "Seed bag: pick what to Sow", rocker, 18, C_EMBER)
	seed_flow = HFlowContainer.new()
	seed_flow.custom_minimum_size = Vector2(RCOL_W - 40, 0)
	seed_flow.add_theme_constant_override("h_separation", 6)
	seed_flow.add_theme_constant_override("v_separation", 6)
	seed_box.add_child(seed_flow)
	var sh := _rich(seed_box, 13)
	sh.add_theme_color_override("default_color", C_LILAC)
	sh.text = "Sowing ripples the whole 3 by 3 around the seed: sow away from plants you want still. Purple seeds are flowers."

	dusk_box = VBoxContainer.new()
	dusk_box.size = Vector2(RCOL_W - 40, 190)
	dusk_box.add_theme_constant_override("separation", 4)
	stack.add_child(dusk_box)
	var dt := _label(dusk_box, "Dusk", metal, 30, Color("#f1d6ff"))
	dt.add_theme_color_override("font_shadow_color", C_BLOOD)
	dt.add_theme_constant_override("shadow_offset_x", 2)
	dt.add_theme_constant_override("shadow_offset_y", 2)
	dusk_lbl = _rich(dusk_box, _ui_size(15))
	dusk_lbl.add_theme_color_override("default_color", Color("#efe3d3"))

	hud_fx = Control.new()
	hud_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_fx.draw.connect(_draw_hud_fx)
	ui_root.add_child(hud_fx)

	tut = TutT.new()
	tut.setup(self)
	ui_root.add_child(tut)

	_build_title()
	_build_end()
	_build_herbarium()
	_build_perfect()
	_build_inspect()
	_build_settings()
	_build_help()
	top = Control.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	top.draw.connect(_draw_top)

## A gesture plate's extras: key number, the 3x3 ripple shape, and the selected outline.
func _draw_plate(b: Button, k: String, n: int) -> void:
	var on := k == gesture and screen == "play"
	if on:
		b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), C_VOID, false, 4.0)
	b.draw_string(metal, Vector2(9, 22), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, C_INK_SOFT)
	var rip: Array = D.GESTURES[k].ripple
	for y in 3:
		for x in 3:
			var o := Vector2i(x - 1, y - 1)
			var col := Color("#d8cbe0")
			if o in rip:
				col = C_VOID
			if o == Vector2i.ZERO:
				col = C_INK if not (o in rip) else C_BLOOD
			b.draw_rect(Rect2(Vector2(b.size.x - 30 + x * 8, 8 + y * 8), Vector2(7, 7)), col)

func _draw_pips() -> void:
	if g == null:
		return
	var w := pips.size.x
	var t := "Gestures today"
	pips.draw_string(rocker, Vector2(0, 18), t, HORIZONTAL_ALIGNMENT_CENTER, w, 15, C_LILAC)
	for i in GardenT.MAX_GESTURES:
		var c := Vector2(w / 2 - 30 + i * 30, 36)
		var used := i < g.gestures_today
		pips.draw_circle(c, 11, C_EMBER if used else Color(0, 0, 0, 0))
		pips.draw_arc(c, 11, 0, TAU, 24, Color("#efe3d3") if i == 0 else C_LILAC, 2.0)
	if not mode_gentle:
		var s := "1 owed · 2 Encores" if g.gestures_today == 0 else ("%d more allowed" % (GardenT.MAX_GESTURES - g.gestures_today) if g.gestures_today < GardenT.MAX_GESTURES else "all spent: Dusk")
		pips.draw_string(rocker, Vector2(0, 68), s, HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color("#9e8aae"))

## The plant card: painted bust, name, type, bars; or the picked gesture when no plant is under the cursor.
func _draw_card() -> void:
	if g == null:
		return
	var cd := card_draw
	var p := card_cell
	var c: Dictionary = g.at(p) if p.x >= 0 else {}
	full_btn.visible = c.get("type", "") == "plant"
	if c.get("type", "") == "plant":
		var spd: Dictionary = D.SPECIES[c.species]
		var r := Rect2(0, 0, 256, 140)
		cd.draw_rect(r.grow(3), C_INK)
		cd.draw_rect(r, Color("#2a1630"))
		var tex := bust_for(c.species, c.form)
		if tex != null:
			cd.draw_texture_rect(tex, r, false)
		var x := 276.0
		var nm := GardenT.form_name(c)
		var fs := 28 if nm.length() < 22 else 22
		cd.draw_string(metal, Vector2(x, 26), nm, HORIZONTAL_ALIGNMENT_LEFT, 336, fs, C_INK)
		var ty: String = D.TYPES[spd.type].name
		cd.draw_string(rocker, Vector2(x, 48), "%s · %s (%s)" % [spd.common, ty, spd.genre.to_lower()], HORIZONTAL_ALIGNMENT_LEFT, 336, 14, C_INK_SOFT)
		var rows: Array = []
		if GardenT.is_flower(c):
			rows.append(["Bloom", float(c.still) / max(1, spd.adult) if c.form == "S" else 1.0, "%d/%d" % [c.still, spd.adult] if c.form == "S" else ("hush" if c.touched else "plays"), C_MINT])
			rows.append(["Water", float(c.water) / 6.0, str(c.water), Color("#9ec9ff")])
		else:
			var need := g.still_needed(c)
			rows.append(["Stillness", 1.0 if GardenT.stage(c) >= 2 else float(c.still) / max(1, need), "MAX" if GardenT.stage(c) >= 2 else "%d/%d" % [c.still, need], C_MINT])
			rows.append(["Water", float(c.water) / 6.0, str(c.water), Color("#9ec9ff")])
		var y := 64.0
		for row in rows:
			cd.draw_string(rocker, Vector2(x, y + 12), row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK)
			var br := Rect2(x + 84, y, 200, 14)
			cd.draw_rect(br, Color("#d8cbe0"))
			cd.draw_rect(Rect2(br.position, Vector2(br.size.x * clampf(row[1], 0, 1), br.size.y)), row[3])
			cd.draw_rect(br, C_INK, false, 2.0)
			cd.draw_string(rocker, Vector2(x + 294, y + 12), row[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK)
			y += 24
		if not GardenT.is_flower(c):
			var fy := y + 2
			cd.draw_string(rocker, Vector2(x, fy + 4), "Fury", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK)
			for i in 3:
				var pc := Vector2(x + 92 + i * 22, fy)
				cd.draw_circle(pc, 8, C_BLOOD if i < c.get("fury", 0) else Color(0, 0, 0, 0))
				cd.draw_arc(pc, 8, 0, TAU, 20, C_INK, 2.0)
			cd.draw_string(rocker, Vector2(x + 170, fy + 4), "Scars", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK)
			for i in mini(c.scars, 5):
				var rc := Vector2(x + 222 + i * 18, fy)
				cd.draw_circle(rc, 6, C_LILAC)
				cd.draw_arc(rc, 6, 0, TAU, 16, C_INK, 2.0)
			if c.scars == 0:
				cd.draw_string(rocker, Vector2(x + 222, fy + 4), "none", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C_INK_SOFT)
		cd.draw_line(Vector2(0, 196), Vector2(cd.size.x, 196), Color(C_LILAC, 0.8), 2.0)
	elif gesture != "" and gesture != "listen" and D.GESTURES.has(gesture):
		var ic := SkinT.icon(gesture)
		if ic:
			cd.draw_texture_rect(ic, Rect2(4, 4, 80, 80), false)
		cd.draw_string(metal, Vector2(104, 46), D.GESTURES[gesture].label, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, C_INK)
		cd.draw_string(rocker, Vector2(104, 74), "Hover a square to see what it disturbs.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK_SOFT)
	elif gesture == "listen":
		var ic2 := SkinT.icon("listen")
		cd.draw_circle(Vector2(44, 44), 40, C_GRAVE_UI)
		if ic2:
			cd.draw_texture_rect(ic2, Rect2(14, 14, 60, 60), false)
		cd.draw_string(metal, Vector2(104, 46), "Listen", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, C_INK)
		cd.draw_string(rocker, Vector2(104, 74), "Free. Click any plant to hear it. Touches nothing.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK_SOFT)

const C_GRAVE_UI := Color("#1c0d24")

## Dusk markers on the plot (evolutions, thirst, deaths) and the glow on Bring the Night.
func _draw_hud_fx() -> void:
	if g == null or screen != "play" or not anim_queue.is_empty():
		return
	var dusk := _is_dusk()
	if dusk and not night_prev.is_empty():
		var pulse := 0.5 + 0.5 * sin(t_total * 3.0) if not reduce_motion else 0.8
		for p in night_prev.get("evolve", []):
			var cc := PLOT + Vector2(p) * CELL + Vector2(CELL, CELL) / 2
			hud_fx.draw_arc(cc, CELL * 0.44, 0, TAU, 32, Color(C_MINT, 0.6 + 0.4 * pulse), 4.0)
		for p in night_prev.get("thirsty", []):
			var cc := PLOT + Vector2(p) * CELL + Vector2(CELL, CELL) / 2
			for i in 12:
				var a0 := TAU * i / 12.0
				hud_fx.draw_arc(cc, CELL * 0.42, a0, a0 + TAU / 24.0, 4, Color("#9ec9ff"), 4.0)
	if dusk or (g.gestures_today > 0 and tut != null and tut.wants("night")):
		var r := Rect2(end_btn.position, end_btn.size).grow(5)
		var a := 0.55 + 0.45 * sin(t_total * 4.0) if not reduce_motion else 1.0
		hud_fx.draw_rect(r, Color(C_VOID, a), false, 5.0)
	if tut != null:
		tut.draw_marks(hud_fx)

func _is_dusk() -> bool:
	return g != null and g.gestures_today >= GardenT.MAX_GESTURES and not ghost and not g.over

## Tonight's events, from the build thread's g.night_preview() (it simulates the real night on a copy).
func _update_night_preview() -> void:
	if g == null or not g.has_method("night_preview"):
		return
	var k := "%d|%d|%d|%d|%d|%d|%d" % [g.day, g.gestures_today, g.touches, history.size(), g.abstains, g.plant_count(), hash(g.snapshot())]
	if k == night_key:
		return
	night_key = k
	night_prev = g.night_preview()
	tonight_fights = g.tonight_contests() if g.has_method("tonight_contests") else g.contests()

func _tonight_text(p: Vector2i) -> String:
	if night_prev.is_empty():
		return ""
	var out: Array = []
	for f in night_prev.get("fights", []):
		if f[0] == p or f[1] == p:
			var other: Vector2i = f[1] if f[0] == p else f[0]
			var who := "a plant over the fence" if other.x < 0 else GardenT.form_name(g.at(other))
			var fav: Vector2i = f[2]
			var lean := "even" if fav.x < 0 else ("favoured" if fav == p else "the underdog")
			out.append("fights %s (%s)" % [who, lean])
	if p in night_prev.get("evolve", []):
		out.append("[color=#3f8a5a]evolves if left still[/color]")
	if p in night_prev.get("thirsty", []):
		out.append("[color=#3a6fb0]runs dry[/color]")
	for d in night_prev.get("deaths", []):
		if d.pos == p:
			out.append("[color=#c2243b]dies (%s)[/color]" % d.cause)
	if p in night_prev.get("anthems", []):
		out.append("plays its anthem")
	return "" if out.is_empty() else "[b]Tonight:[/b] " + ", ".join(out) + "."

func _dusk_text() -> String:
	var np := night_prev
	var fights: Array = np.get("fights", [])
	var t := "All %d gestures spent. The Shed is still open: Listen, plan marks (right-click), the Herbarium, the Armoury.\n" % GardenT.MAX_GESTURES
	var parts: Array = []
	for f in fights:
		var a := GardenT.form_name(g.at(f[0]))
		var b: String = "the fence" if f[1].x < 0 else GardenT.form_name(g.at(f[1]))
		parts.append("%s vs %s" % [a, b])
	t += "[color=#ff8a9a][b]Fights %d[/b][/color]  %s\n" % [fights.size(), ", ".join(parts.slice(0, 3)) + (" ..." if parts.size() > 3 else "")]
	t += "[color=#bfe3c8][b]Evolutions %d[/b][/color]   [color=#9ec9ff][b]Thirsty %d[/b][/color]   [color=#ff9a3c][b]Deaths %d[/b][/color]   [color=#c9a6dc][b]Anthems %d[/b][/color]\n" % [
		np.get("evolve", []).size(), np.get("thirsty", []).size(), np.get("deaths", []).size(), np.get("anthems", []).size()]
	t += "Press [b]Bring the Night[/b] when ready."
	return t

func _overlay_root(with_panel := true) -> Control:
	var r := ColorRect.new()
	r.color = Color(0.11, 0.05, 0.14, 0.94)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(r)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.add_child(cc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(760, 0)
	cc.add_child(v)
	overlay_vs.append(v)
	if with_panel:
		# the thorn panel sits behind the content and follows its size
		var pnl := Panel.new()
		pnl.add_theme_stylebox_override("panel", SkinT.panel("dark"))
		pnl.show_behind_parent = true
		pnl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(pnl)
		v.resized.connect(func(): pnl.custom_minimum_size = (v.size + Vector2(72, 60)).min(get_viewport_rect().size - Vector2(4, 4)))
	return r

# ================================================================= title
var title_grid: GridContainer
var shed_bar: HBoxContainer
var slot_btn: Button
var overlay_vs: Array = []     # every _overlay_root content box, narrowed to the phone in portrait
var overlay_w := {}            # its designed min width
var slot_card := true         # portrait: show the plant card (true) or the fence letter in the slot

## Classic year layout: landscape as designed (1280 x 720), or portrait on phones (720 wide).
func _layout_play() -> void:
	if shed_bar == null:
		return
	var W: float = 720.0 if portrait else 1280.0
	var H: float = maxf(1280.0, get_viewport_rect().size.y) if portrait else 720.0
	if portrait:
		CELL = 98.0
		PLOT = Vector2(16, 182)
		GBAR_Y = H - 172.0
		RCOL = Vector2(28, PLOT.y + CELL * D.SIZE + 12)
		CISTERN_RECT = Rect2(16, 58, 128, 46)
		shed_bar.position = Vector2(W - 8 - SHED.size() * 64, 56)
	else:
		CELL = 82.0
		PLOT = Vector2(30, 128)
		GBAR_Y = 632.0
		RCOL = Vector2(598, 64)
		CISTERN_RECT = Rect2(212, 5, 128, 46)
		shed_bar.position = Vector2(1262 - SHED.size() * 64, 3)
	for i in D.GESTURE_ORDER.size():
		var b: Button = btns[D.GESTURE_ORDER[i]]
		var pw: float = floorf((696.0 - 6.0 * (D.GESTURE_ORDER.size() - 1)) / D.GESTURE_ORDER.size())
		b.position = Vector2((12 + i * (pw + 6)) if portrait else (20 + i * 130), GBAR_Y + 6)
		b.size = Vector2(pw if portrait else 122, 78)
		b.custom_minimum_size = b.size
	var row2 := GBAR_Y + 88.0
	pips.position = Vector2(12, row2 - 4) if portrait else Vector2(808, GBAR_Y + 2)
	undo_btn.position = Vector2(160, row2 + 48) if portrait else Vector2(838, GBAR_Y + 58)
	slot_btn.position = Vector2(160, row2 + 2)
	slot_btn.visible = portrait
	abstain_btn.position = Vector2(290, row2) if portrait else Vector2(956, GBAR_Y + 6)
	end_btn.position = Vector2(460, row2) if portrait else Vector2(1120, GBAR_Y + 6)
	end_btn.size = Vector2(240 if portrait else 142, 78)
	end_btn.custom_minimum_size = end_btn.size
	card.position = RCOL
	letter.position = RCOL if portrait else RCOL + Vector2(0, 332)
	if g != null:
		_refresh()

# ---- portrait on phones (Nero 8 Dec 12:10-12:11: "portrait instead of landscape, for the entire game,
# on mobile"). Screens that have a portrait layout (title, Card Run) switch the phone to portrait and
# the canvas to 720 wide; screens not redone yet turn it back to landscape while they are open.
var portrait := false
# PC wide layout (Nero 14 Dec 19:21 "give the PC version a proper layout"): PC builds are landscape
# again and every screen uses the width (the battle keeps its board in the middle with the gardeners
# in the side wings). Phones stay portrait; "-- --portrait" still shows the phone layout on a PC.
var portrait_ok := OS.has_feature("mobile") or "--portrait" in OS.get_cmdline_user_args()

# Exported PC build started without --resolution: open a 16:9 window that fills most of the screen
# (1600x900 on a 1080p screen) and centre it; with --portrait, a 9:16 one (540x960).
func _fit_desktop_window() -> void:
	if OS.has_feature("mobile") or not OS.has_feature("template"):
		return
	if "--resolution" in OS.get_cmdline_args() or DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		return
	var scr := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var sz: Vector2i
	if portrait_ok:
		var h := mini(960, int(scr.size.y * 0.9))
		sz = Vector2i(int(h * 9.0 / 16.0), h)
	else:
		var w := mini(int(scr.size.x * 0.85), int(scr.size.y * 0.85 * 16.0 / 9.0))
		sz = Vector2i(w, int(w * 9.0 / 16.0))
	DisplayServer.window_set_size(sz)
	DisplayServer.window_set_position(scr.position + (scr.size - sz) / 2)

func _want_portrait() -> bool:
	# Nero 20 Dec 11:26 "sticking to vertical seems like a bad idea": a phone turns sideways for the
	# battle itself (band pick stays upright) unless Settings > Battle is Upright
	if OS.has_feature("mobile") and _vis(battle_root) and str(save.get("battle_view", "side")) == "side" \
			and str(battle_root.LAND) != "" and str(battle_root.phase) != "pick":
		return false
	# v0.10.5: every screen has a portrait layout now, so a phone stays upright for the whole game
	# (Nero 12:11: "For the entire game", "On mobile"). PC builds are wide (14 Dec 19:21).
	return portrait_ok

func _vis(r) -> bool:
	return r != null and is_instance_valid(r) and r.visible

func _apply_portrait(on: bool) -> void:
	portrait = on
	get_tree().root.content_scale_size = Vector2i(720, 1280) if on else Vector2i(1280, 720)
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT if on else DisplayServer.SCREEN_LANDSCAPE)
	_layout_title()
	_layout_play()
	for v in overlay_vs:
		if not is_instance_valid(v):
			continue
		if not overlay_w.has(v):
			overlay_w[v] = v.custom_minimum_size.x
		v.custom_minimum_size.x = minf(overlay_w[v], 640.0) if on else overlay_w[v]
		v.size = Vector2.ZERO
	if inspect_tex != null:
		inspect_tex.position = Vector2(24, 76)
		inspect_tex.size = Vector2(672, 448) if on else Vector2(840, 560)
		var iv: Control = inspect_name.get_parent()
		iv.position = Vector2(24, 540) if on else Vector2(888, 76)
		iv.size = Vector2(672, 600) if on else Vector2(370, 600)
		inspect_name.custom_minimum_size.x = 672.0 if on else 370.0
		inspect_lbl.custom_minimum_size.x = 630.0 if on else 330.0
	if herb_draw != null:
		herb_draw.custom_minimum_size = Vector2(640, 600) if on else Vector2(1180, 300)
		herb_text.custom_minimum_size.x = 620.0 if on else 1100.0
	if _vis(merch_root) and merch_root.has_method("set_portrait"):
		merch_root.set_portrait(on)
	if perfect_row != null:
		perfect_row.vertical = on
		perfect_row.alignment = BoxContainer.ALIGNMENT_CENTER
		perfect_lbl.custom_minimum_size.x = 640.0 if on else 1100.0
		perfect_draw.custom_minimum_size = Vector2(600, 420)
	_fit_gallery()

func _layout_title() -> void:
	if title_grid == null:
		return
	title_grid.columns = 2 if portrait else 3
	title_grid.position = Vector2(44, 660) if portrait else Vector2(56, 430)
	var big := [Vector2(340, 70), Vector2(300, 70), Vector2(300, 70), Vector2(340, 54), Vector2(300, 54), Vector2(300, 54), Vector2(340, 54), Vector2(300, 54), Vector2(340, 54), Vector2(300, 54)]
	var kids := title_grid.get_children()
	for i in kids.size():
		kids[i].custom_minimum_size = Vector2(308, 74 if i < 2 else 62) if portrait else big[mini(i, big.size() - 1)]
	title_grid.size = Vector2.ZERO
	if gentle_check != null:
		gentle_check.position = Vector2(392, 996) if portrait else Vector2(60, 656)

func _build_title() -> void:
	title_root = Control.new()
	title_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_root.mouse_filter = Control.MOUSE_FILTER_STOP
	title_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_root.draw.connect(_draw_title_bg)
	add_child(title_root)
	var grid := GridContainer.new()
	title_grid = grid
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	grid.position = Vector2(56, 440)
	title_root.add_child(grid)
	# v0.10 (Nero 8 Dec 2026): the Card Run is the main mode; the classic year stays as it was
	var b0 := _button(grid, "Play the Card Run", 30, "primary")
	b0.custom_minimum_size = Vector2(340, 70)
	b0.tooltip_text = "Pick one of three cards each touch, build your deck, keep a rich garden alive for three weekly gigs."
	b0.pressed.connect(show_cards)
	var bq := _button(grid, "The Quiet Plot", 26, "primary")
	bq.custom_minimum_size = Vector2(300, 70)
	bq.tooltip_text = "A slow garden with no hurry: plants grow by the minute, even while you're away, bands sing on their own, nothing can die."
	bq.pressed.connect(show_quiet)
	# v0.13 (Nero 17:27 "Drop the classic year, we keep the roguelite"): the classic year, its
	# tutorial and the Ghost Year leave the title. The code stays; Dev tools in the Quiet Plot can
	# bring the buttons back (save key dev_classic).
	var classic: bool = save.get("dev_classic", false)
	var b1 := _button(grid, "Classic year (the puzzle)", 19)
	b1.visible = classic
	b1.custom_minimum_size = Vector2(300, 70)
	b1.tooltip_text = "The original 40-day garden: stillness, ripples, the Struggle and the Shout-Off. Hard."
	b1.pressed.connect(_begin_from_title)
	var fw := _button(grid, "The First Week (tutorial)", 19)
	fw.custom_minimum_size = Vector2(300, 70)
	fw.tooltip_text = "Sister Vex teaches you the classic year over the fence, a few days at a time. About five minutes, skippable."
	fw.pressed.connect(func(): _start(true); tut.begin())
	fw.visible = classic
	var gy := _button(grid, "Watch a Ghost Year", 18)
	gy.custom_minimum_size = Vector2(340, 54)
	gy.tooltip_text = "A careful ghost gardener plays a whole year in about a minute. Press F for faster, click to stop. Nothing it finds is saved."
	gy.pressed.connect(_start_ghost)
	gy.visible = classic
	var sh := _button(grid, "The Shed (minigames)", 18)
	sh.custom_minimum_size = Vector2(300, 54)
	sh.tooltip_text = "Six quick games with a plant from your plot, and the Wardrobe. They pay Mulch and never touch a garden."
	sh.pressed.connect(show_shed)
	var ms := _button(grid, "Merch Stand", 18)
	ms.custom_minimum_size = Vector2(300, 54)
	ms.tooltip_text = "A free parody gacha: seed packets for the Quiet Plot and fence pennants. Odds printed, everything also takeable directly. Pay with Mulch from your gardens."
	ms.pressed.connect(_show_merch)
	var pp := _button(grid, "The Perfect Plant", 18)
	pp.custom_minimum_size = Vector2(340, 54)
	pp.tooltip_text = "Optional. One pot that loves being touched. It does nothing."
	pp.pressed.connect(_show_perfect)
	var st := _button(grid, "Settings", 18)
	st.custom_minimum_size = Vector2(300, 54)
	st.pressed.connect(_show_settings)
	gentle_check = CheckButton.new()
	gentle_check.text = "Gentle year (undo allowed)"
	gentle_check.button_pressed = save.get("gentle", save.years == 0)
	gentle_check.add_theme_font_override("font", rocker)
	gentle_check.add_theme_font_size_override("font_size", 17)
	gentle_check.add_theme_color_override("font_color", C_PATH)
	gentle_check.add_theme_color_override("font_hover_color", Color("#f1d6ff"))
	gentle_check.add_theme_color_override("font_pressed_color", C_PATH)
	gentle_check.position = Vector2(60, 650)
	gentle_check.toggled.connect(func(on): save["gentle"] = on; _write_save())
	title_root.add_child(gentle_check)
	gentle_check.visible = classic
	# 10 Dec (Nero 10:46): the new title sits on top; the old one shows again only with the
	# classic year switched on in Dev tools
	title_hero = load("res://scripts/ui/title_hero.gd").new()
	title_root.add_child(title_hero)
	title_hero.setup(self)
	title_hero.visible = not classic

## v0.9: true while a full-screen overlay owns the keys. With ui_only, the I/F1/Esc overlays
## (inspect, help, settings) don't count, so their own keys still close them.
func _overlay_open(ui_only := false, skip_end := false) -> bool:
	var roots := [shed_root, arm_root, herb_root, perfect_root, ward_root, merch_root, gallery_root]
	if not skip_end:
		roots.append(end_root)
	if not ui_only:
		roots += [inspect_root, help_root, settings_root]
	for r in roots:
		if r != null and is_instance_valid(r) and r.visible:
			return true
	return false

## UI keys (I: full model of the plant under the cursor or on the card; F1: field manual).
func _shortcut_input(e: InputEvent) -> void:
	if screen != "play" or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if _overlay_open(true):
		return
	if e.keycode == KEY_I:
		if inspect_root.visible:
			inspect_root.visible = false
		else:
			help_root.visible = false
			_show_inspect(hover if hover.x >= 0 else card_cell)
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_F1:
		inspect_root.visible = false
		_show_help()
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_ESCAPE and (inspect_root.visible or help_root.visible or settings_root.visible):
		inspect_root.visible = false
		help_root.visible = false
		settings_root.visible = false
		get_viewport().set_input_as_handled()

func _begin_from_title() -> void:
	_start(gentle_check.button_pressed)
	# a first year starts with the First Week (skippable); after that only on request
	if not save.get("week_done", false) and save.years == 0:
		tut.begin()

var title_panel: StyleBox
var title_hero: Control
func _draw_title_bg() -> void:
	var c := title_root
	var w := c.size.x
	var h := c.size.y
	var horizon := 660.0 if portrait else 404.0
	for i in 20:
		var t := float(i) / 20
		c.draw_rect(Rect2(0, horizon * t, w, horizon / 20 + 1), C_SKY.lerp(C_SKY2, t))
	c.draw_rect(Rect2(0, horizon, w, h - horizon), C_SOIL)
	for i in 14:
		c.draw_rect(Rect2(0, horizon + 40 + i * 22, w, 2), Color(C_SOIL2, 0.5))
	# the fence along the horizon (the sprites thread's tile, 2x nearest)
	var ft: Texture2D = _paint("res://assets/tiles_painted/fence_strip.png")
	if ft != null:
		var x := 0.0
		while x < w:
			c.draw_texture_rect(ft, Rect2(x, horizon - 34, 123, 45), false)
			x += 123
	# the hero: a painted sheet in a thorn frame
	# v0.8: the hero sheet cycles through every species, 7 s each, with a short crossfade
	var cyc := t_total / 7.0
	var idx := int(cyc) % D.SPECIES_ORDER.size()
	var fade := clampf((cyc - floorf(cyc) - 0.88) / 0.12, 0.0, 1.0)
	var sheet := _paint("res://assets/concept/sheet_%s.webp" % D.SPECIES_ORDER[idx])
	if sheet != null:
		var r := Rect2(150, 382, 420, 280) if portrait else Rect2(660, 36, 570, 380)
		if title_panel == null:
			title_panel = SkinT.panel("dark", 0)  # made once, not a new StyleBox every frame
		title_panel.draw(c.get_canvas_item(), r.grow(14))
		c.draw_texture_rect(sheet, r, false)
		if fade > 0.0:
			var nxt := _paint("res://assets/concept/sheet_%s.webp" % D.SPECIES_ORDER[(idx + 1) % D.SPECIES_ORDER.size()])
			if nxt != null:
				c.draw_texture_rect(nxt, r, false, Color(1, 1, 1, fade))
	# v0.8: your grandest known form of each plant, rocking on the soil (silhouettes until met)
	var keep_cv = cv
	cv = c
	for i in D.PLANTS.size():
		var spn: String = D.PLANTS[i]
		var best := "S"
		for f in ["A", "B", "AF", "BF", "W"]:
			if _known(D.SPECIES[spn].forms[f]):
				best = f
		var pc := {"type": "plant", "species": spn, "form": best, "graft": "", "scars": 1 if best.ends_with("F") else 0, "water": 2, "still": 0}
		sil = best == "S" and not _known(D.SPECIES[spn].forms["S"]) and save.years == 0
		var ppos := Vector2(60 + (i % 6) * 120, h - 150 + (i / 6) * 110) if portrait else Vector2(792 + i * 84, 672)
		_draw_plant(ppos, pc, 1.12, 0.0 if reduce_motion else sin(t_total * 2.1 + i * 1.3) * 0.09)
		sil = false
	cv = keep_cv
	# the logo
	for o in [Vector2(5, 5), Vector2.ZERO]:
		var col := C_BLOOD if o != Vector2.ZERO else C_INK
		c.draw_string(metal, Vector2(56, 140) + o, "Contrary", HORIZONTAL_ALIGNMENT_LEFT, -1, 104, col)
		c.draw_string(metal, Vector2(56, 236) + o, "Garden", HORIZONTAL_ALIGNMENT_LEFT, -1, 104, col)
	c.draw_string(rocker, Vector2(62, 292), "My Grass Looks Darker", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, C_BLOOD)
	c.draw_string(body, Vector2(64, 326), "The only enemy in this garden is the gardener.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, C_INK_SOFT)
	if save.years > 0:
		c.draw_string(rocker, Vector2(64, 360), "Years tended %d · Commissions won %d" % [save.years, save.wins], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C_INK_SOFT)

func _build_end() -> void:
	end_root = _overlay_root()
	end_root.visible = false

# ================================================================= settings and help
func _build_settings() -> void:
	settings_root = _overlay_root()
	settings_root.visible = false
	var v: VBoxContainer = settings_root.get_child(0).get_child(0)
	v.custom_minimum_size = Vector2(620, 0)
	var t := _label(v, "Settings", metal, 48, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var toggles := [
		["Swear the Oath of Hurt (2 Abstains a season, crueller summer and winter)", oath, func(on): oath = on],
		["Open the greenhouse (unlock every seed and form now)", save.greenhouse, func(on): save.greenhouse = on; gacha.unlock_all(on); _write_save()],
		["Reduce motion (no shaking or flashing)", reduce_motion, func(on): reduce_motion = on; save["reduce_motion"] = on; _write_save()],
		["Painted plants (off: the hand-drawn vector plants)", save.get("pixel", true), func(on): save["pixel"] = on; _write_save()],
		["Large text", big_text, func(on): big_text = on; save["big_text"] = on; _write_save(); _apply_text_size()],
		["First-time tips from Sister Vex", save.get("tips", true), func(on): save["tips"] = on; _write_save()],
	]
	for tg in toggles:
		var cb := CheckButton.new()
		cb.text = tg[0]
		cb.button_pressed = tg[1]
		cb.add_theme_font_override("font", rocker)
		cb.add_theme_font_size_override("font_size", 18)
		cb.add_theme_color_override("font_color", Color("#efe3d3"))
		cb.add_theme_color_override("font_hover_color", Color("#f1d6ff"))
		cb.add_theme_color_override("font_pressed_color", Color("#efe3d3"))
		cb.toggled.connect(tg[2])
		v.add_child(cb)
	var b := _button(v, "Done", 20)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size = Vector2(180, 48)
	b.pressed.connect(func(): settings_root.visible = false)

func _show_settings() -> void:
	settings_root.visible = true
	move_child(settings_root, get_child_count() - 1)
	move_child(top, get_child_count() - 1)

func _apply_text_size() -> void:
	for r in [info, dispatch_lbl, dusk_lbl]:
		r.add_theme_font_size_override("normal_font_size", _ui_size(15))
		r.add_theme_font_size_override("bold_font_size", _ui_size(16))
		r.add_theme_font_size_override("italics_font_size", _ui_size(15))
	_refresh()

func _build_help() -> void:
	help_root = _overlay_root()
	help_root.visible = false
	var v: VBoxContainer = help_root.get_child(0).get_child(0)
	v.custom_minimum_size = Vector2(900, 0)
	var t := _label(v, "Field Manual: the Classic Year", metal, 48, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var how := _rich(v, 16)
	how.add_theme_color_override("default_color", Color("#efe3d3"))
	how.text = "[color=#ff9a3c]This is the old Classic Year mode, kept as an extra. The Quiet Plot, Card Battles and Story have their own How it works in Settings.[/color]\n[b]Every day[/b] you owe one gesture and may add two more (Encores). Every gesture disturbs the squares in its shape (the little grid on each plate), and a disturbed plant loses its [b]stillness[/b].\n[b]Plants grow up only when left still.[/b] Adults need a [b]scar[/b] for their final form: scars come from losing a fight and living.\n[b]Touching plants fight each night.[/b] The red bolts on the plot are tonight's fights, pointing at the loser.\n[b]The Cistern[/b] (top left) fills with rain every night, and every grave drains 2 into it. Press [b]D[/b] to dig [b]furrows[/b] for free: each night they pour it into the plants beside them without touching them. Grown plants drink less; final forms beside a furrow drink nothing.\n[b]Bands:[/b] touching plants of one type band together (chain link): Mosh +1 power, Overgrowth drinks 1 less, Blight +1 stillness, Choir shares water.\n[b]Abstain[/b] skips a whole day, three per season. [b]Flowers[/b] never fight; left alone in bloom they play anthems for the plants beside them, and once a year breed two different adults within 2 steps into a [b]hybrid[/b] seed.\n[b]The Long Frost[/b] (night 40) kills every seedling. Keep your [b]commission[/b] alive through it. Then the Gods of Death stage a [b]Shout-Off[/b].\n[b]The Shed[/b] (top right) is free and never touches a plant: Listen, the Herbarium, the Armoury, the Games (minigames that pay Mulch) and the Wardrobe (skins, looks only).\n\n[color=#c9a6dc]Keys: 1-6 gestures · Enter Bring the Night · A Abstain · L Listen · H Herbarium · K Armoury · T Games · W Wardrobe · D dig furrows · I full model · F fast nights · right-click a planning mark · Space sings in the Shout-Off[/color]"
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	var rw := _button(row, "Replay the First Week", 18)
	rw.pressed.connect(func(): help_root.visible = false; tut.begin())
	var b := _button(row, "Back to the garden", 18)
	b.pressed.connect(func(): help_root.visible = false)

func _show_help() -> void:
	help_root.visible = true
	move_child(help_root, get_child_count() - 1)
	move_child(top, get_child_count() - 1)

# ================================================================= the full model (Inspect)
func _build_inspect() -> void:
	inspect_root = ColorRect.new()
	inspect_root.color = C_GRAVE_UI
	inspect_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	inspect_root.mouse_filter = Control.MOUSE_FILTER_STOP
	inspect_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	inspect_root.visible = false
	add_child(inspect_root)
	inspect_tex = TextureRect.new()
	inspect_tex.position = Vector2(24, 76)
	inspect_tex.size = Vector2(840, 560)
	inspect_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspect_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspect_root.add_child(inspect_tex)
	var back := _button(inspect_root, "Back to the garden", 17)
	back.position = Vector2(24, 14)
	back.size = Vector2(210, 48)
	back.pressed.connect(func(): inspect_root.visible = false)
	var v := VBoxContainer.new()
	v.position = Vector2(888, 76)
	v.size = Vector2(370, 600)
	v.add_theme_constant_override("separation", 12)
	inspect_root.add_child(v)
	inspect_name = _label(v, "", metal, 40, Color("#f1d6ff"))
	inspect_name.autowrap_mode = TextServer.AUTOWRAP_WORD
	inspect_name.custom_minimum_size = Vector2(370, 0)
	inspect_name.add_theme_color_override("font_shadow_color", C_BLOOD)
	inspect_name.add_theme_constant_override("shadow_offset_x", 3)
	inspect_name.add_theme_constant_override("shadow_offset_y", 3)
	var pn := SkinT.make_panel("dark", 20)
	v.add_child(pn)
	inspect_lbl = _rich(pn, 16)
	inspect_lbl.add_theme_color_override("default_color", Color("#efe3d3"))
	inspect_lbl.custom_minimum_size = Vector2(330, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var prev := _button(row, "Previous", 16)
	prev.pressed.connect(func(): _inspect_step(-1))
	var nxt := _button(row, "Next species", 16)
	nxt.pressed.connect(func(): _inspect_step(1))

func _inspect_step(d: int) -> void:
	var order: Array = D.SPECIES_ORDER
	var i := order.find(inspect_sp)
	inspect_sp = order[(i + d + order.size()) % order.size()]
	_fill_inspect({}, Vector2i(-1, -1))

## Full painted model of a plant (or of a species from the Herbarium): the v3 sheet large, its record beside it.
func _show_inspect(p: Vector2i, species: String = "") -> void:
	var c: Dictionary = g.at(p) if (g != null and p.x >= 0) else {}
	if c.get("type", "") != "plant" and species == "":
		return
	inspect_sp = c.species if not c.is_empty() else species
	_fill_inspect(c, p)
	inspect_root.visible = true
	move_child(inspect_root, get_child_count() - 1)
	move_child(top, get_child_count() - 1)

func _fill_inspect(c: Dictionary, p: Vector2i) -> void:
	var spd: Dictionary = D.SPECIES[inspect_sp]
	var path := "res://assets/concept/sheet_%s.webp" % inspect_sp
	inspect_tex.texture = load(path) if ResourceLoader.exists(path) else null
	var tp: Dictionary = D.TYPES[spd.type]
	if c.is_empty():
		inspect_name.text = spd.common.capitalize()
		inspect_lbl.text = "[b]%s[/b] · %s · %s\n\n%s" % [tp.name, spd.genre, spd.kind, ("[b]Trait, %s:[/b] %s" % [spd.trait_name, spd.trait_help]) if spd.kind != "flower" else ("[b]Anthem, %s:[/b] %s" % [spd.anthem_name, spd.anthem_help])]
		return
	inspect_name.text = GardenT.form_name(c)
	var t := "[b]%s[/b] · %s (%s)\n" % [spd.common.capitalize(), tp.name, spd.genre.to_lower()]
	if GardenT.is_flower(c):
		t += "Water %d · %s\n[b]Anthem, %s:[/b] %s" % [c.water, "bud, %d/%d still nights" % [c.still, spd.adult] if c.form == "S" else ("silenced today" if c.touched else "in bloom"), spd.anthem_name, spd.anthem_help]
	else:
		var stg: String = ["seedling", "adult", "final form"][clampi(GardenT.stage(c), 0, 2)]
		t += "%s · stillness %d/%d · water %d\nWins %d · Scars %d · Fury %d · Power %d\n" % [stg.capitalize(), c.still, g.still_needed(c), c.water, c.get("wins", 0), c.scars, c.get("fury", 0), g.power(c)]
		t += "[i]%s: %s[/i]\n" % [spd.trait_name, spd.trait_help]
		var tn := _tonight_text(p)
		if tn != "":
			t += "\n" + tn
	inspect_lbl.text = t

func _build_herbarium() -> void:
	herb_root = _overlay_root()
	herb_root.visible = false
	var v: VBoxContainer = herb_root.get_child(0).get_child(0)
	v.custom_minimum_size = Vector2(1180, 0)
	var t := _label(v, "The Herbarium", metal, 48, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tabs := HFlowContainer.new()
	tabs.alignment = FlowContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("h_separation", 4)
	tabs.add_theme_constant_override("v_separation", 4)
	v.add_child(tabs)
	for sp in D.SPECIES_ORDER + ["crosses"]:
		var b := _button(tabs, "Hybrids" if sp == "crosses" else D.SPECIES[sp].common.capitalize(), 15)
		b.add_theme_font_override("font", rocker)
		b.pressed.connect(func(): herb_sp = sp; _fill_herbarium())
	herb_draw = Control.new()
	herb_draw.custom_minimum_size = Vector2(1180, 300)
	overlay_w[v] = 1180.0
	herb_draw.draw.connect(_draw_herb)
	v.add_child(herb_draw)
	herb_text = _rich(v, 15)
	herb_text.add_theme_color_override("default_color", Color("#f3e8f7"))
	herb_text.custom_minimum_size = Vector2(1100, 0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	var fm := _button(row, "Full painted model", 18)
	fm.pressed.connect(func(): if herb_sp != "crosses": _show_inspect(Vector2i(-1, -1), herb_sp))
	var b := _button(row, "Close", 20)
	b.pressed.connect(func(): herb_root.visible = false)

# ================================================================= the Perfect Plant
# Optional meme grind (Nero 7 Dec; research page section XI). It grows only while you tend it:
# no timers, no growth while away, no streaks, no reminders, nothing for sale, no chance,
# no effect on runs. "Open the greenhouse" offers "Perfect it now"; only a hand-tended one gets the Grown seal.

const RITUALS := [
	["Hum at it", 30, 2], ["Compliment its thorns", 250, 3], ["Polish every leaf", 2000, 3],
	["Sing it a power ballad", 15000, 4], ["Light forty candles", 120000, 4], ["Kneel in reverent silence", 1000000, 5],
	["Write it a sonnet", 8000000, 5], ["Hire a choir of goats", 60000000, 6], ["Name a moon after it", 400000000, 6],
]
const PERFECTION := 1000000000

var perfect_row: BoxContainer   # v0.10.5: plant beside the rituals, or above them in portrait

func _build_perfect() -> void:
	perfect_root = _overlay_root()
	perfect_root.visible = false
	var v: VBoxContainer = perfect_root.get_child(0).get_child(0)
	v.custom_minimum_size = Vector2(1100, 0)
	var t := _label(v, "The Perfect Plant", metal, 52, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := BoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	v.add_child(row)
	perfect_row = row
	perfect_draw = Control.new()
	perfect_draw.custom_minimum_size = Vector2(600, 420)
	perfect_draw.mouse_filter = Control.MOUSE_FILTER_STOP
	perfect_draw.draw.connect(_draw_perfect)
	perfect_draw.gui_input.connect(_perfect_input)
	perfect_draw.tooltip_text = "Click, tap or hold to tend. It loves it. It is the only one that does."
	row.add_child(perfect_draw)
	perfect_btns = VBoxContainer.new()
	perfect_btns.add_theme_constant_override("separation", 4)
	row.add_child(perfect_btns)
	perfect_lbl = _rich(v, 15)
	perfect_lbl.add_theme_color_override("default_color", Color("#f3e8f7"))
	perfect_lbl.custom_minimum_size = Vector2(1100, 0)
	var b := _button(v, "Leave it be", 20)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func(): perfect_root.visible = false; holding = false; _write_save())

func _show_perfect() -> void:
	perfect_root.visible = true
	_fill_perfect()

func _perfect_mult() -> int:
	var m := 1
	for i in save.rituals.size():
		m *= RITUALS[save.rituals[i]][2]
	return m

func _fill_perfect() -> void:
	for ch in perfect_btns.get_children():
		ch.queue_free()
	_label(perfect_btns, "Rituals (paid in Devotion)", rocker, 18, C_EMBER)
	for i in RITUALS.size():
		var r: Array = RITUALS[i]
		var owned: bool = i in save.rituals
		var b := _button(perfect_btns, ("%s  x%d" % [r[0], r[2]]) + ("   (done)" if owned else "   %s" % _num(r[1])), 15)
		b.add_theme_font_override("font", rocker)
		b.disabled = owned or save.devotion < r[1] or (i > 0 and not (i - 1) in save.rituals)
		b.pressed.connect(func():
			if save.devotion >= r[1] and not i in save.rituals:
				save.devotion -= r[1]
				save.rituals.append(i)
				_write_save()
				_sfx("chord")
				_fill_perfect())
	if save.greenhouse and not save.perfect:
		var pn := _button(perfect_btns, "Perfect it now (greenhouse)", 15)
		pn.pressed.connect(func(): save.tends = PERFECTION; save.perfect = true; _write_save(); _fill_perfect())
	_perfect_text()

func _perfect_text() -> void:
	var d := _digits()
	var line := ""
	if d >= 1:
		line = PL.PERFECT_PLANT[mini(d, PL.PERFECT_PLANT.size()) - 1]
	if save.perfect:
		line = PL.PERFECT_PLAQUE + ("   [b]GROWN[/b] (tended by hand)" if save.perfect_grown else "")
	perfect_lbl.text = "[center]Tends: [b]%s[/b]   ·   Devotion: [b]%s[/b]   ·   each tend x%d   ·   Perfection at %s\n[i]%s[/i]\nIt grows only while you tend it. No timers, nothing while you are away, nothing for sale, no effect on any garden.[/center]" % [_num(save.tends), _num(save.devotion), _perfect_mult(), _num(PERFECTION), line]

func _num(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

func _digits() -> int:
	return int(floor(log(maxf(1.0, float(save.tends))) / log(10.0)))

func _tend(times: int = 1) -> void:
	if save.perfect:
		return
	var before := _digits()
	var add := _perfect_mult() * times
	save.tends = mini(PERFECTION, save.tends + add)
	save.devotion += add
	if save.tends >= PERFECTION:
		save.perfect = true
		save.perfect_grown = true
		_sfx("riff")
		_kick(18)
		_flash(C_SPECTRE, 0.6)
		_write_save()
		_fill_perfect()
	elif _digits() > before:
		_sfx("slam")
		_kick(10)
		_burst(Vector2(640, 330), "ember", 40)
		_fill_perfect()
	else:
		_perfect_text()
	var pc := perfect_draw.global_position + Vector2(300, 220)
	_burst(pc + Vector2(randf_range(-30, 30), randf_range(-60, 0)), "spark", 3, C_LILAC)

func _perfect_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		holding = e.pressed
		if e.pressed:
			_tend()
			tend_hold = 0.0
		else:
			_write_save()
	elif e is InputEventScreenTouch:
		holding = e.pressed
		if e.pressed:
			_tend()

func _draw_perfect() -> void:
	cv = perfect_draw
	var d := _digits()
	var base := Vector2(300, 380)
	# the pot: black, riveted, with a plaque
	var pot := PackedVector2Array([base + Vector2(-70, -40), base + Vector2(70, -40), base + Vector2(52, 30), base + Vector2(-52, 30)])
	cv.draw_colored_polygon(pot, C_INK)
	for i in 5:
		cv.draw_circle(base + Vector2(-50 + i * 25, -30), 3, Color("#c8c2cf"))
	cv.draw_rect(Rect2(base + Vector2(-34, -16), Vector2(68, 22)), Color("#c8c2cf"))
	cv.draw_string(rocker, base + Vector2(-30, 0), "PERFECT" if save.perfect else "PLANT", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C_INK)
	var c := {"species": "daisy", "graft": "", "form": "S" if d < 1 else ("B" if d < 3 else "BF"), "scars": mini(3, d / 3), "still": 0, "type": "plant"}
	var sc := 1.6 + d * 0.22
	var top := base + Vector2(0, -40 - (16.0 + 28.0) * sc)
	# moons orbit from 10^6, a fire ring from 10^4, extra horns every power of ten
	if d >= 4:
		for i in 14:
			var a := float(i) / 14 * TAU + t_total
			var p := top + Vector2.from_angle(a) * (90 + d * 6)
			cv.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 0), p + Vector2(0, -18), p + Vector2(5, 0)]), Color(C_EMBER, 0.8))
	if d >= 6:
		for i in d - 5:
			var a := t_total * 0.6 + i * TAU / maxf(1, d - 5)
			var mp := top + Vector2.from_angle(a) * Vector2(150, 60)
			cv.draw_circle(mp, 10, Color("#f4f6fb"))
			cv.draw_circle(mp + Vector2(4, -2), 9, Color(0.11, 0.05, 0.14))
	for i in mini(d, 9):
		var dir := 1.0 if i % 2 == 0 else -1.0
		var h0 := top + Vector2(dir * (14 + i * 5), -6 - i * 3)
		cv.draw_colored_polygon(PackedVector2Array([h0, h0 + Vector2(dir * 14, -22 - i * 2), h0 + Vector2(dir * 4, -4)]), Color("#efe6d6"))
	var bounce := 1.0 if not holding else 1.0 - absf(sin(t_total * 18.0)) * 0.05
	_draw_plant(base + Vector2(0, -40), c, sc * bounce, sin(t_total * 2.0) * 0.05)
	if save.perfect:
		var w := metal.get_string_size("PERFECT", HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
		cv.draw_string(metal, Vector2(300 - w / 2, 70), "PERFECT", HORIZONTAL_ALIGNMENT_LEFT, -1, 64, C_EMBER)

# ================================================================= flow

func _show_title() -> void:
	# story lessons send you into the Quiet Plot; closing it returns to the story map
	if save.get("story_return", false):
		save.erase("story_return")
		show_story()
		return
	screen = "title"
	play_music("title")
	title_root.visible = true
	var classic: bool = save.get("dev_classic", false)
	if title_grid != null:
		for b in title_grid.get_children():
			if b is Button and b.text in ["Classic year (the puzzle)", "The First Week (tutorial)", "Watch a Ghost Year"]:
				b.visible = classic
	if gentle_check != null:
		gentle_check.visible = classic
	if title_hero != null:
		title_hero.visible = not classic
	end_root.visible = false
	herb_root.visible = false
	ui_root.visible = false
	if story_root != null:
		story_root.visible = false
	if showcase_root != null:
		showcase_root.visible = false
	queue_redraw()

func _start(gentle: bool) -> void:
	mode_gentle = gentle
	shout = null
	mulch_got = 0
	g = GardenT.new()
	g.discovered = save.discovered.duplicate()
	frosted = false
	ghost = false
	ghost_tainted = false
	marks.clear()
	dig_mode = false      # dig mode no longer carries into the next year
	forecast_key = ""
	g.setup(randi() % 1000000, _unlocked(), oath)
	history.clear()
	gesture = "baptise"
	seed_species = "daisy"
	title_root.visible = false
	ui_root.visible = true
	screen = "play"
	_sfx("slam")
	_burst(PLOT + Vector2(CELL * 3, CELL * 3), "lightning", 1)
	_refresh()

func _start_ghost() -> void:
	_start(false)
	ghost = true
	ghost_tainted = true
	bot = BotT.new()
	bot.greedy = true
	g.discovered = {}
	_toast("A Ghost Year. A careful dead gardener plays; you watch. F: faster. Click or Esc: stop.")

func _ghost_step() -> void:
	var made: Array = bot.play_day(g)
	if made.is_empty():
		_abstain_fx()
	else:
		for m in made:
			var center := PLOT + Vector2(m.p) * CELL + Vector2(CELL, CELL) / 2
			_burst(center, "spark", 10, C_EMBER)
			for q in g.ripple_squares(m.g, m.p):
				bang[q] = 0.35
		_stamp(D.GESTURES[made[-1].g].label)
	_after_night()

func _pick_gesture(k: String) -> void:
	gesture = k
	dig_mode = false
	_refresh()

## v0.9.2 (Nero's pick "Both"): the year's gallery. Before the end card, your survivors stand on
## the stage at full size, grandest first, with the full painted sheet of the best one. Click to go on.
func _show_gallery() -> void:
	if ghost or g == null:
		return
	var alive: Array = []
	for c in g.cells:
		if c.type == "plant":
			alive.append(c)
	if alive.is_empty():
		return
	alive.sort_custom(func(a, b): return GardenT.stage(a) * 10 + mini(a.scars, 3) + (5 if a.form == "W" else 0) > GardenT.stage(b) * 10 + mini(b.scars, 3) + (5 if b.form == "W" else 0))
	alive = alive.slice(0, 5)
	if gallery_root == null:
		gallery_root = Control.new()
		gallery_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		gallery_root.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(gallery_root)
		gallery_root.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed:
				gallery_root.visible = false)
		# the stage is drawn at 1280 x 720 on a child; on a portrait phone it is scaled to the width
		gallery_view = Control.new()
		gallery_view.size = Vector2(1280, 720)
		gallery_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gallery_root.add_child(gallery_view)
		gallery_view.draw.connect(func(): _draw_gallery())
		gallery_root.draw.connect(_draw_gallery_bg)
	_fit_gallery()
	gallery_view.set_meta("plants", alive)
	gallery_view.set_meta("t0", t_total)
	move_child(gallery_root, get_child_count() - 1)
	gallery_root.visible = true
	gallery_root.queue_redraw()
	gallery_view.queue_redraw()

var gallery_view: Control

func _draw_gallery_bg() -> void:
	if portrait:
		gallery_root.draw_rect(Rect2(Vector2.ZERO, gallery_root.size), Color("#0d0712"))

## Portrait: show the middle 1180 px of the 1280-wide gallery stage across the phone's width.
func _fit_gallery() -> void:
	if gallery_view == null:
		return
	if portrait:
		var k := 720.0 / 1180.0
		gallery_view.scale = Vector2(k, k)
		gallery_view.position = Vector2(-50.0 * k, (get_viewport_rect().size.y - 720.0 * k) / 2.0)
	else:
		gallery_view.scale = Vector2.ONE
		gallery_view.position = Vector2.ZERO

func _draw_gallery() -> void:
	var gc := gallery_view
	var plants: Array = gc.get_meta("plants", [])
	if plants.is_empty():
		return
	if GalleryT != null:
		GalleryT.draw(gc, self, plants, float(gc.get_meta("t0", t_total)))
		return
	for i in 20:
		var tt := float(i) / 20
		gc.draw_rect(Rect2(0, 720 * tt, 1280, 37), Color("#2c1a3a").lerp(Color("#0d0712"), tt))
	var ttl := "THE YEAR'S GALLERY"
	gc.draw_string(metal, Vector2(640 - metal.get_string_size(ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x / 2, 58), ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#f1d6ff"))
	var best: Dictionary = plants[0]
	var sheet := _paint("res://assets/concept/sheet_%s.webp" % best.species)
	if sheet:
		var sr := Rect2(400, 82, 480, 320)
		gc.draw_rect(sr.grow(5), C_INK)
		gc.draw_texture_rect(sheet, sr, false)
		gc.draw_rect(sr.grow(5), C_EMBER, false, 3.0)
	# the survivors on the stage, grandest first
	gc.draw_rect(Rect2(0, 600, 1280, 120), Color("#140b1a"))
	var keep = cv
	cv = gc
	var n := plants.size()
	for i in n:
		var x := 640.0 + (i - (n - 1) / 2.0) * 240.0
		var c: Dictionary = plants[i]
		_draw_plant(Vector2(x, 604), c, 1.6 if i > 0 else 1.9, 0.0 if reduce_motion else sin(t_total * 2.0 + i) * 0.05)
		var nm := GardenT.form_name(c)
		var fs := 15
		var w := rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		gc.draw_rect(Rect2(x - w / 2 - 6, 618, w + 12, 24), Color(C_INK, 0.85))
		gc.draw_string(rocker, Vector2(x - w / 2, 636), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C_EMBER if i == 0 else Color("#f1d6ff"))
	cv = keep
	var hint := "Click or Space for the judges' verdict"
	gc.draw_string(body, Vector2(640 - body.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2, 690), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#cbb8d6"))

## v0.9.2: toggle furrow digging (the Cistern chip in the top bar, or D).
func _toggle_dig() -> void:
	if ghost or g == null or g.over:
		return
	dig_mode = not dig_mode
	_toast("Dig mode: click empty soil to dig a furrow, a furrow to fill it. Free, and touches nothing. D or a gesture to stop." if dig_mode else "Back to gestures.")
	_refresh()

func _pick_seed(sp: String) -> void:
	if g.seeds.get(sp, 0) > 0:
		seed_species = sp
		gesture = "sow"
	_refresh()

func _do_abstain() -> void:
	if screen != "play" or not anim_queue.is_empty():
		return
	_note_fights()
	if g.abstain():
		_sfx("riff")
		_abstain_fx()
		_react("abstain")
		_after_night()

func _undo() -> void:
	if not mode_gentle or history.is_empty() or g == null or g.over:
		return
	g.restore(history.pop_back())
	_toast("Undone. The Gods of Death look away, politely.")
	_refresh()

func _cell_at(pos: Vector2) -> Vector2i:
	var q := (pos - PLOT) / CELL
	var p := Vector2i(floori(q.x), floori(q.y))
	return p if g and g.inside(p) else Vector2i(-1, -1)

func _gui_input(e: InputEvent) -> void:
	if screen != "play":
		return
	if e is InputEventMouseMotion:
		var p := _cell_at(e.position)
		if p != hover:
			hover = p
			if p.x >= 0 and g.at(p).type == "plant" and not GardenT.is_flower(g.at(p)) and growl_t <= 0.0 and gesture != "listen":
				_sfx("growl")
				growl_t = 0.5
			_refresh()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		var p := _cell_at(e.position)
		if p.x >= 0:
			marks[p] = (marks.get(p, 0) + 1) % 4
			if marks[p] == 0:
				marks.erase(p)
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if ghost:
			ghost = false
			_toast("The ghost stops. The garden is yours now, for what it's worth. Nothing it found was saved.")
			_refresh()
			return
		if not anim_queue.is_empty():
			anim_queue.pop_front()
			anim_t = 0.0
			return
		if CISTERN_RECT.has_point(e.position):
			_toggle_dig()
			return
		var p := _cell_at(e.position)
		if p.x < 0:
			return
		if dig_mode:
			var whyd := g.can_dig(p)
			if whyd != "":
				_toast(whyd)
				return
			history.append(g.snapshot())  # v0.9.3: Undo takes back a dig, and no longer eats later furrows
			g.dig(p)
			var cc := PLOT + Vector2(p) * CELL + Vector2(CELL, CELL) / 2
			_burst(cc, "smoke", 8, Color("#7b4e3b"))
			_sfx("chord")
			_refresh()
			return
		if gesture == "listen":
			_listen(p)
			return
		var why := g.can_do(gesture, p, seed_species)
		if why != "":
			_toast(why)
			return
		var snap := g.snapshot()
		var center := PLOT + Vector2(p) * CELL + Vector2(CELL, CELL) / 2
		_gesture_fx(gesture, center, p)
		g.act(gesture, p, seed_species)
		history.append(snap)
		for q in g.ripple_squares(gesture, p):
			bang[q] = 0.35
		if g.gestures_today >= 2:
			_encore_fx(g.gestures_today, center)
		else:
			_stamp(D.GESTURES[gesture].label)
			_react("raise" if gesture == "stone" else gesture)
		if gesture == "sow" and g.seeds.get(seed_species, 0) <= 0:
			gesture = "baptise"
		_refresh()  # Dusk: after the third gesture the player ends the day themselves (UI thread)

func _unhandled_key_input(e: InputEvent) -> void:
	# v0.9.3: Esc closes the Merch Stand (the kit's panel has no keys of its own)
	if merch_root != null and is_instance_valid(merch_root) and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		merch_root.emit_signal("closed")
		get_viewport().set_input_as_handled()
		return
	if gallery_root != null and gallery_root.visible and e is InputEventKey and e.pressed and not e.echo \
			and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]:
		gallery_root.visible = false
		get_viewport().set_input_as_handled()
		return
	# v0.8: the Shed's games also open from the title and the year's end (last year's survivors)
	if screen in ["title", "end"] and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_T \
			and not _overlay_open(false, true) and save.get("dev_classic", false):   # Nero 18:55: Shed hidden
		show_shed()
		return
	if screen in ["title", "end", "play"] and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_W \
			and not _overlay_open(false, true) and not (ghost and screen == "play") and anim_queue.is_empty():
		show_wardrobe()
		return
	if screen != "play" or not (e is InputEventKey) or not e.pressed:
		return
	if herb_root.visible and e.keycode in [KEY_H, KEY_ESCAPE]:
		herb_root.visible = false
		return
	if _overlay_open():
		return  # v0.9: keys no longer leak through the Shed, Armoury, Herbarium and the rest
	var keys := {KEY_1: "baptise", KEY_2: "sever", KEY_3: "sow", KEY_4: "stone", KEY_5: "uproot", KEY_6: "coax", KEY_L: "listen"}
	if e.keycode == KEY_T and not ghost and anim_queue.is_empty():
		show_shed()
		return
	if e.keycode == KEY_K and not ghost and anim_queue.is_empty():
		_show_armoury()
		return
	if e.keycode == KEY_D and not ghost:
		_toggle_dig()
		return
	if e.keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_L]:
		dig_mode = false
	if e.keycode == KEY_F:
		fast = not fast
		_toast("Fast nights on." if fast else "Fast nights off.")
		return
	if e.keycode == KEY_ESCAPE and ghost:
		ghost = false
		_refresh()
		return
	if ghost:
		return
	if e.keycode == KEY_H:
		if herb_root.visible:
			herb_root.visible = false
		else:
			_show_herbarium()
	elif e.keycode == KEY_ENTER or e.keycode == KEY_E:
		_end_day()
	elif keys.has(e.keycode):
		_pick_gesture(keys[e.keycode])
	elif e.keycode == KEY_A:
		_do_abstain()
	elif e.keycode == KEY_Z and e.ctrl_pressed:
		_undo()
	elif e.keycode == KEY_SPACE and not anim_queue.is_empty():
		anim_queue.pop_front()
		anim_t = 0.0

func _listen(p: Vector2i) -> void:
	var c := g.at(p)
	if c.type == "grave":
		_toast("The grave of the %s says nothing. It has said everything it needed to.\n%s" % [c.name, c.epitaph])
		return
	if c.type != "plant":
		_toast("You listen to the %s. It is %s." % ["stone" if c.type == "stone" else "soil", "smug" if c.type == "stone" else "waiting"])
		return
	listen_k += 1
	_toast("%s: \"%s\"" % [GardenT.form_name(c), g.plant_talk(p, listen_k)])
	bang[p] = 0.35
	if listen_k % 4 == 0:
		_react("listen")

func _encore_fx(n: int, at: Vector2) -> void:
	_stamp("ENCORE!" if n == 3 else "ENCORE")
	_kick(8 if n == 3 else 4)
	if n == 3:
		_sfx("riff")
		fx.append({"kind": "firering", "pos": at, "vel": Vector2.ZERO, "life": 0.9, "max": 0.9, "size": 50.0, "col": C_EMBER})
	_react("encore")

func _note_fights() -> void:
	pending_fights = g.tonight_contests() if g.has_method("tonight_contests") else g.contests()

func _after_night() -> void:
	history.clear()  # v0.9: undo never reaches back across a night
	if not reduce_motion:
		FxJ.night(self, pending_fights, CISTERN_RECT.get_center())
	for e in pending_fights:
		if e.winner == -1 or e.has("border"):
			continue
		var a := PLOT + Vector2(e.a) * CELL + Vector2(CELL, CELL) / 2
		var b := PLOT + Vector2(e.b) * CELL + Vector2(CELL, CELL) / 2
		_burst(a.lerp(b, 0.5), "spark", 10, C_EMBER)
		lunges[e.a] = {"t": 0.4, "dir": (b - a).normalized()}
		lunges[e.b] = {"t": 0.4, "dir": (a - b).normalized()}
		var loser: Vector2i = e.b if e.winner == 0 else e.a
		fx.append({"kind": "slash", "pos": PLOT + Vector2(loser) * CELL + Vector2(CELL, CELL) / 2, "vel": Vector2.ZERO, "life": 0.25, "max": 0.25, "size": 22.0, "col": C_BLOOD})
	if not pending_fights.is_empty():
		_kick(6)
	pending_fights = []
	for d in g.deaths:
		var c := PLOT + Vector2(d.pos) * CELL + Vector2(CELL, CELL) / 2
		_burst(c, "smoke", 14)
		_burst(c, "shard", 10)
	# v0.9.2: what helped or hurt whom tonight, as words rising off the plants
	var per := {}
	for sy in g.synergies:
		var n: int = per.get(sy.pos, 0)
		per[sy.pos] = n + 1
		if n >= 3:
			continue
		var sc := PLOT + Vector2(sy.pos) * CELL + Vector2(CELL / 2, 18)
		fx.append({"kind": "word", "pos": sc, "vel": Vector2(0, -26), "life": 2.2, "max": 2.2, "size": 11.0,
			"col": Color("#bfe3c8") if sy.good else Color("#ff9aa8"), "text": sy.text, "delay": 0.25 + n * 0.45})
	# anthems: rings from each playing flower to the plants it lifts
	var order := 0
	for a in g.anthems:
		var fc := PLOT + Vector2(a.pos) * CELL + Vector2(CELL, CELL) / 2
		var ac: Color = {"amp_lily": C_LILAC, "riot_poppy": C_EMBER, "hush_tulip": C_SPECTRE, "ballad_iris": C_VOID, "requiem_orchid": Color("#efe3d3")}.get(a.species, C_LILAC)
		for q in g.anthem_targets(a.pos):
			var qc := PLOT + Vector2(q) * CELL + Vector2(CELL, CELL) / 2
			fx.append({"kind": "ring", "pos": qc, "vel": Vector2.ZERO, "life": 0.5, "max": 0.5, "size": 28.0, "col": ac, "delay": order * 0.06})
			order += 1
		_burst(fc, "ember" if a.species == "riot_poppy" else "spark", 6, ac)
	# breeding: pollen arcs and a seed meteor
	for x in g.crosses:
		var fc := PLOT + Vector2(x.pos) * CELL + Vector2(CELL, CELL) / 2
		_burst(fc, "spark", 18, D.SPECIES[x.flower].petal)
		fx.append({"kind": "meteor", "pos": fc + Vector2(-30, -130), "vel": Vector2(100, 433), "life": 0.3, "max": 0.3, "size": 4.0, "col": C_EMBER, "delay": 0.3})
		_kick(2)
		var parts: PackedStringArray = x.key.split("+")
		var tl: String = PL.CROSS_LINES[(g.day + parts.size()) % PL.CROSS_LINES.size()]
		_toast(tl.format({"flower": GardenT.form_name(g.at(x.pos)), "a": D.SPECIES[parts[0]].common, "b": D.SPECIES[parts[1]].common, "hybrid": x.name}) + "\nA %s seed is in your bag." % x.name)
		if x.first and not ghost and not ghost_tainted:
			save.discovered[x.name] = true
		_react("pollinate")
	for ev in g.events:
		anim_queue.append(ev)
		if ev.first and not ghost and not ghost_tainted:
			save.discovered[ev.name] = true
			# a first final or wild form unlocks the next species for good
			if ev.form.ends_with("F") or ev.form == "W":
				for sp in D.UNLOCK_ORDER:
					if not sp in save.unlocked:
						save.unlocked.append(sp)
						_toast("New seed unlocked forever: %s." % D.SPECIES[sp].common)
						break
	if not g.events.is_empty():
		anim_t = 0.0
		_sfx("riff")
		var ev0: Dictionary = g.events[0]
		_react("wild" if ev0.get("wild", false) else ("bloom" if ev0.form == "BL" else "evolve"))
	elif not g.deaths.is_empty():
		_react("death")
	if g.day_in_season() == 1 and g.day > 1:
		_burst(Vector2(640, 360), "lightning", 2)
	elif not g.over:
		_burst(Vector2(randf_range(760, 1240), 30), "lightning", 1)
		_kick(3)
	if g.over and (ghost or ghost_tainted):
		_sfx("frost")
		_frost_fx()
		_show_shout_later()
	elif g.over:
		save.years += 1
		mulch_got = MerchT.mulch_for_year(g.touches, g.won)
		gacha.add_resource("mulch", mulch_got)
		if g.won:
			save.wins += 1
			if save.best_touches == 0 or g.touches < save.best_touches:
				save.best_touches = g.touches
		_write_save()
		_sfx("frost")
		_frost_fx()
		_show_shout_later()
	elif not g.events.is_empty():
		_write_save()
	_refresh()

func _show_shout_later() -> void:
	await get_tree().create_timer(2.2 if anim_queue.is_empty() else 5.0).timeout
	while not anim_queue.is_empty():
		await get_tree().create_timer(0.3).timeout
	_start_shout()

## The dawn after the Frost: the Gods of Death summon you to the fence (showdown-spec.md v2).
func _start_shout() -> void:
	shout = ShowT.new()
	shout.setup(g, 1 if g.oath else 0)
	screen = "shout"
	ui_root.visible = false
	for r in [shed_root, arm_root, herb_root, inspect_root, help_root, settings_root, ward_root]:
		if r != null and is_instance_valid(r):
			r.visible = false
	skin_preview = ""
	if merch_root != null and is_instance_valid(merch_root):
		merch_root.queue_free()
	merch_root = null
	var stg = StageT.new()
	add_child(stg)
	stg.setup(self, shout, ghost)
	stg.finished.connect(func():
		stg.queue_free()
		if shout.won() and not ghost and not ghost_tainted:
			save.shouts_won += 1
			_write_save()
		_show_end())

func _show_end() -> void:
	screen = "end"
	_show_gallery()
	for ch in end_root.get_child(0).get_child(0).get_children():
		ch.queue_free()
	var v: VBoxContainer = end_root.get_child(0).get_child(0)
	v.custom_minimum_size = Vector2(640 if portrait else 1000, 0)
	overlay_w[v] = 1000.0
	var head := "The Commission Stands" if g.won else "The Frost Has Spoken"
	if ghost:
		head = "The Ghost's Year Ends"
	var t := _label(v, head, metal, 56, C_EMBER if g.won else Color("#cfe3ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var r: Dictionary = g.result()
	var stamp_k := "MEDDLER"
	if g.touches < 30:
		stamp_k = "UNTOUCHED"
	elif g.touches < 45:
		stamp_k = "HANDS OF STONE"
	elif g.touches < 60:
		stamp_k = "ASCETIC"
	var st := _label(v, "%d TOUCH%s · %s" % [g.touches, "" if g.touches == 1 else "ES", stamp_k], metal, 34, C_BLOOD if stamp_k == "MEDDLER" else Color("#f1d6ff"))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rr := _rich(v, 16)
	rr.add_theme_color_override("default_color", Color("#f3e8f7"))
	var txt := "[center]Commission: [b]%s[/b] %s\nSurvivors %d · Final forms %d · Wild forms %d · Graves %d · Abstains %d%s\n[i]%s[/i]\n\n" % [
		g.commission.name, "survived the Frost." if g.won else "did not survive.", r.alive, r.grand, r.wild, r.graves, g.abstained,
		"  · Oath of Hurt" if g.oath else "", PL.TOUCH_STAMPS.get(stamp_k, "")]
	# the three judges, each with their own taste
	var scores := {
		"vorga": 2 if r.scars >= 6 else (1 if r.scars >= 2 else 0),
		"hush": 2 if r.unbeaten >= 2 else (1 if r.unbeaten == 1 else 0),
		"seldom": 2 if (r.wild > 0 or "(" in r.rarest) else (1 if r.grand > 0 else 0),
	}
	for id in ["vorga", "hush", "seldom"]:
		var j: Dictionary = L.JUDGES[id]
		var lvl: String = ["low", "mid", "high"][scores[id]]
		var lines: Array = j.get(lvl, [""])
		txt += "[b]%s[/b] [color=#ffb38a](%s)[/color]\n\"%s\"\n" % [L.SPEAKERS[id].name, j.taste, lines[g.seed_code % lines.size()]]
	if shout != null:
		var sv: String = shout.verdict()
		txt += "\n[font_size=30][b][color=%s]%s[/color][/b][/font_size]\nCommission %s · Shout-Off vs %s %s %d - %d%s\n" % [
			"#ff9a3c" if sv == "MASTER CARETAKER" else "#f1d6ff", sv, "met" if g.won else "failed", ShowT.RIVALS[shout.rival_id].name,
			"won" if shout.won() else "lost", shout.wins(), shout.losses(), " (Let them sing)" if shout.assist else ""]
	if mulch_got > 0:
		txt += "\n[color=#bfe3c8]+%d Mulch: %d touches%s. Spend it at the Merch Stand on the title.[/color]\n" % [mulch_got, g.touches, ", commission met" if g.won else ""]
	txt += "\nYear code %d · Years tended %d · Commissions won %d%s[/center]" % [g.seed_code, save.years, save.wins, (" · Fewest touches in a won year: %d" % save.best_touches) if save.best_touches > 0 else ""]
	rr.text = txt
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var b := _button(row, "Begin another year", 24)
	b.pressed.connect(func(): end_root.visible = false; _start(mode_gentle))
	var cp := _button(row, "Copy result card", 18)
	cp.pressed.connect(func(): DisplayServer.clipboard_set(_result_card()); _toast("Result card copied. Paste it anywhere; it spoils nothing."))
	var b2 := _button(row, "Back to the gate", 18)
	b2.pressed.connect(func(): end_root.visible = false; _show_title())
	end_root.visible = true
	ui_root.visible = false

## Spoiler-free text card (the Fence ring, cheap part only): skull pips per day.
func _result_card() -> String:
	var r: Dictionary = g.result()
	var s := "Contrary Garden · year %d%s\n" % [g.seed_code, " · Oath of Hurt" if g.oath else ""]
	s += "%s · %d touches · %d alive · %d final · %d wild · %d graves\n" % ["Commission stands" if g.won else "Commission failed", g.touches, r.alive, r.grand, r.wild, r.graves]
	if shout != null:
		s += "%s · Shout-Off %d - %d\n" % [shout.verdict(), shout.wins(), shout.losses()]
	s += "The only enemy in this garden is the gardener."
	return s

# ================================================================= the Armoury

func _mulch() -> int:
	return int(gacha.resources.get("mulch", 0)) if gacha != null else 0

## The Shed (minigames-spec v3): six quick games played with a plant from the plot. Pays Mulch,
## never touches the run. Callable from the play screen and the title screen.
func show_shed() -> void:
	if ghost and screen == "play":
		return  # v0.9: a Ghost Year is watched, not played with
	if shed_root == null:
		shed_root = load("res://scripts/minigames/shed_hub.gd").new()
		add_child(shed_root)
		shed_root.setup(self)
	move_child(shed_root, get_child_count() - 1)
	shed_root.open()

## v0.9: Grimgor's Back-Room Wardrobe (W, or from the Shed): choose each species' skin.
func show_wardrobe() -> void:
	if ward_root == null:
		ward_root = load("res://scripts/wardrobe_screen.gd").new()
		add_child(ward_root)
		ward_root.setup(self)
	move_child(ward_root, get_child_count() - 1)
	ward_root.open()

func show_wardrobe_for(sp: String) -> void:
	show_wardrobe()
	ward_root.species = sp
	ward_root.queue_redraw()

## Nero 14 Dec 23:52 (card A): the Quiet Plot is cut to a Showcase of your plants, dressed by duel wins.
var showcase_root: Control
func show_showcase() -> void:
	if showcase_root == null:
		showcase_root = load("res://scripts/ui/showcase.gd").new()
		add_child(showcase_root)
		showcase_root.setup(self)
	move_child(showcase_root, get_child_count() - 1)
	screen = "showcase"
	play_music("plot")
	title_root.visible = false
	ui_root.visible = false
	showcase_root.open()
	queue_redraw()

## Deck builder (Nero 15 Dec 00:02-00:03): opened from the Duels band pick, drawn over the battle screen.
var decks_root: Control
func show_decks(b: String) -> void:
	if decks_root == null:
		decks_root = load("res://scripts/ui/deck_builder.gd").new()
		add_child(decks_root)
		decks_root.setup(self)
		decks_root.on_close = func():
			if battle_root != null:
				battle_root.queue_redraw()
	move_child(decks_root, get_child_count() - 1)
	decks_root.open(b)

## v0.10: the Card Run (scripts/cards/), the main mode since Nero's patch plan of 8 Dec 2026.
var cards_root: Control
var battle_root: Control
func show_cards() -> void:
	# 10 Dec (Nero 11:22-11:27): the Card Run is now a grid auto-battle against a bot.
	# The old solo run stays reachable with the dev flag dev_old_cards.
	if not save.get("dev_old_cards", false):
		save["battles_opened"] = int(save.get("battles_opened", 0)) + 1   # the Quiet Plot tutorial watches this
		play_music("battle")
		if battle_root == null:
			battle_root = load("res://scripts/battle/battle_screen.gd").new()
			add_child(battle_root)
			battle_root.setup(self)
		move_child(battle_root, get_child_count() - 1)
		screen = "cards"
		title_root.visible = false
		ui_root.visible = false
		battle_root.open()
		queue_redraw()
		return
	if cards_root == null:
		cards_root = load("res://scripts/cards/card_screen.gd").new()
		add_child(cards_root)
		cards_root.setup(self)
	move_child(cards_root, get_child_count() - 1)
	screen = "cards"
	title_root.visible = false
	ui_root.visible = false
	cards_root.open()
	queue_redraw()

## v0.11: the Quiet Plot (scripts/quiet/), the slow peaceful garden (Nero 8 Dec 13:16).
var quiet_root: Control
func show_quiet() -> void:
	if quiet_root == null:
		quiet_root = load("res://scripts/quiet/quiet_screen.gd").new()
		add_child(quiet_root)
		quiet_root.setup(self)
	move_child(quiet_root, get_child_count() - 1)
	screen = "quiet"
	play_music("plot")
	title_root.visible = false
	ui_root.visible = false
	quiet_root.open()
	queue_redraw()

## QA 1.0: the one Settings lives on the Quiet Plot's iron panel. From the title it opens over the
## garden and its Close comes back to the title.
func open_settings() -> void:
	show_quiet()
	quiet_root.panel = "settings"
	quiet_root.set_meta("settings_back", true)
	# Nero 21 Dec 15:55 "from settings, I can still get to the old garden": with the Quiet Plot retired
	# (dev_classic off) Settings is its own screen: no plot behind it, nothing leads into the garden.
	quiet_root.solo_settings = not bool(save.get("dev_classic", false))
	if quiet_root.solo_settings:
		quiet_root.away_lines.clear()
		play_music("title")
	quiet_root.queue_redraw()

## Story mode (story thread owns scripts/story/): lazy-loaded like the battle screen.
var story_root: Control
func show_story() -> void:
	if not ResourceLoader.exists("res://scripts/story/story_screen.gd"):
		_show_title()
		return
	if story_root == null:
		story_root = load("res://scripts/story/story_screen.gd").new()
		add_child(story_root)
		story_root.setup(self)
	move_child(story_root, get_child_count() - 1)
	screen = "story"
	play_music("story_map")
	title_root.visible = false
	ui_root.visible = false
	if battle_root != null:
		battle_root.visible = false
	story_root.visible = true
	story_root.open()
	queue_redraw()

## Kept for callers from before the Shed (UI thread, title): opens the Shed.
func show_duel() -> void:
	show_shed()

func _show_armoury() -> void:
	if g == null or g.over or ghost:
		return
	if arm_root == null:
		arm_root = load("res://scripts/armoury_screen.gd").new()
		add_child(arm_root)
		arm_root.setup(self)
	arm_root.open()

func _show_herbarium() -> void:
	herb_root.visible = true
	_fill_herbarium()

func _known(n: String) -> bool:
	return save.greenhouse or save.discovered.has(n) or (g != null and g.discovered.has(n) and not ghost)

func _beaten_by(t: String) -> String:
	for k in D.BEATS:
		if D.BEATS[k] == t:
			return D.TYPES[k].name
	return ""

func _fill_herbarium() -> void:
	herb_draw.queue_redraw()
	if herb_sp == "crosses":
		var txt := "[center][b]Hybrids[/b]: bred by flowers. A blooming flower left alone with two different adult plants within 2 steps of it (diagonals count) gives you one hybrid seed, once a year. The hybrid grows as the first plant, with the other's colours, the higher power, the lower thirst and [b]both[/b] traits.\n\n"
		var found := 0
		for i in D.PLANTS.size():
			for j in range(i + 1, D.PLANTS.size()):
				var key := D.cross_key(D.PLANTS[i], D.PLANTS[j])
				var nm := D.cross_name(key)
				var k := _known(nm)
				if k:
					found += 1
				txt += "%s x %s = [b]%s[/b]      " % [D.PLANTS[i], D.PLANTS[j], nm if k else "? ? ?"]
				if (j - i) % 3 == 0:
					txt += "\n"
		txt += "\n\n%d of 15 hybrids bred.\n\n[b]Metal types[/b]: Mosh beats Choir, Choir beats Blight, Blight beats Overgrowth, Overgrowth beats Mosh. In a Struggle, a plant gets +1 power against a type it beats and -1 against a type that beats it. A hybrid of two types takes the better one.\n[i]%s[/i][/center]" % [found, D.RING_LINES.pit]
		herb_text.text = txt
		return
	var sp: Dictionary = D.SPECIES[herb_sp]
	var tp: Dictionary = D.TYPES[sp.type]
	var txt := "[center][b]%s[/b] · common %s · [b]Type: %s[/b] (%s) · beats %s, falls to %s\n" % [sp.forms.S, sp.common, tp.name, sp.genre.to_lower(), D.TYPES[D.BEATS[sp.type]].name, _beaten_by(sp.type)]
	if sp.kind == "flower":
		txt += "A flower. It never fights. Bud to bloom after %d still nights. Thirst %d.\n[b]Anthem, %s:[/b] %s Played every night it is left untouched; a touch silences it till dawn.\nIn bloom, it breeds two different adult plants within 2 steps of it into a hybrid seed, once a year." % [sp.adult, sp.thirst, sp.anthem_name, sp.anthem_help]
	else:
		txt += "Power %d · thirst %d · %d still nights to adult, %d more to its final form.\n[b]Trait, %s:[/b] %s\n" % [sp.base, sp.thirst, sp.adult, sp.final, sp.trait_name, sp.trait_help]
		var wn: String = sp.forms.W
		txt += "[b]Wild form:[/b] %s  [i]\"%s\"[/i]\n" % [wn if _known(wn) else "? ? ?", PL.WILD_RIDDLES.get(herb_sp, "")]
		if _known(wn):
			txt += "Condition: %s Unscarred only. On arrival: %s\n" % [sp.wild_help, sp.arrive_help]
		txt += "Adults turn to the [b]A[/b] form beside a stone, the [b]B[/b] form otherwise; Coax flips it. Final forms come to the scarred."
	txt += "[/center]"
	herb_text.text = txt

## The species' forms as drawings: known in colour, unknown as black silhouettes.
func _draw_herb() -> void:
	cv = herb_draw
	if herb_sp == "crosses":
		var i := 0
		for a in D.PLANTS:
			if i >= 6:
				break
			var b: String = D.PLANTS[(D.PLANTS.find(a) + 1) % D.PLANTS.size()]
			var key := D.cross_key(a, b)
			var parts := key.split("+")
			var c := {"species": parts[0], "graft": parts[1], "form": "BF", "scars": 1, "still": 0, "type": "plant"}
			sil = not _known(D.cross_name(key))
			var cp := Vector2(110 + i * 190, 190) if not portrait else Vector2(110 + (i % 3) * 210, 200 + (i / 3) * 280)
			_draw_plant(cp, c, 1.6, 0.0)
			sil = false
			var nm: String = D.cross_name(key) if _known(D.cross_name(key)) else "? ? ?"
			var w := rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			cv.draw_string(rocker, Vector2(cp.x - w / 2, cp.y + 32), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f1d6ff"))
			i += 1
		return
	var sp: Dictionary = D.SPECIES[herb_sp]
	var keys: Array = sp.forms.keys()
	# the full painted model (concept sheet v3) on the left, the forms on the right
	var sheet := _paint("res://assets/concept/sheet_%s.webp" % herb_sp)
	var left := 0.0
	if sheet != null:
		var any_known := false
		for k in keys:
			if k == "S" or _known(sp.forms[k]):
				any_known = true
		var sr := Rect2(0, 4, 438, 292) if not portrait else Rect2(20, 4, 600, 400)
		cv.draw_texture_rect(sheet, sr, false, Color.WHITE if any_known else Color(0.12, 0.08, 0.16))
		cv.draw_rect(sr, Color("#c9a6dc"), false, 2.0)
		left = 452.0 if not portrait else 0.0
	var step := ((1180.0 - left) if not portrait else 640.0) / keys.size()
	var fy := 236.0 if not portrait else 540.0
	for i in keys.size():
		var k: String = keys[i]
		var n: String = sp.forms[k]
		var c := {"species": herb_sp, "graft": "", "form": k, "scars": 1 if k.ends_with("F") else 0, "still": 0, "type": "plant", "touched": false}
		var known := k == "S" or _known(n)
		sil = not known
		var x := left + step * (i + 0.5)
		var hsc := (2.4 if keys.size() <= 2 else 1.5) if left > 0 else 1.7
		if portrait:
			hsc = 1.6 if keys.size() <= 2 else 0.95
		_draw_plant(Vector2(x, fy), c, hsc, sin(t_total * 2.0 + i) * 0.05)
		sil = false
		var label := n if known else "? ? ?"
		var w := rocker.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, step - 8, 15).x
		cv.draw_string(rocker, Vector2(x - minf(w, step - 8) / 2, fy + 26), label, HORIZONTAL_ALIGNMENT_LEFT, step - 8, 15 if not portrait else 12, Color("#f1d6ff") if known else Color("#8a7a96"))

func _react(event: String) -> void:
	var r := g.reaction(event)
	if not r.is_empty():
		_toast("%s: %s" % [g.neighbour_name(r[0]), r[1]])

func _stamp(t: String) -> void:
	stamp = t.to_upper()
	stamp_t = 0.6

func _end_day() -> void:
	if screen != "play" or ghost or not anim_queue.is_empty() or g.gestures_today == 0:
		return
	_note_fights()
	if g.end_day():
		_after_night()

func _toast(s: String) -> void:
	toast = s
	toast_t = clampf(1.5 + s.length() / 30.0, 2.6, 7.0)

# ================================================================= refresh

## Fury aura (Nero 14:05; look spec "Fury aura", licensing LIC-031): a crown of curved red
## thorns rising from the soil, a blood glow on the ground and a faint dome. Grows with Fury.
func _draw_fury_aura(foot: Vector2, n: int, seed_i: int) -> void:
	var a := 1.0 if reduce_motion else 0.85 + 0.15 * sin(t_total * 4.2 + seed_i)
	var off := Vector2.ZERO
	cv.draw_circle(foot + Vector2(0, -26), 30.0 + n * 3.0, Color(C_BLOOD, 0.22 * a))
	var ell := PackedVector2Array()
	for i in 20:
		var ang := float(i) / 20.0 * TAU
		ell.append(foot + Vector2(cos(ang) * (24 + n * 4), sin(ang) * 6))
	cv.draw_colored_polygon(ell, Color(C_BLOOD, 0.55 * a))
	var spikes: int = [0, 5, 9, 13][n]
	var h: float = [0.0, 12.0, 18.0, 28.0][n]
	for i in spikes:
		var t := (float(i) + 0.5) / spikes
		var x := (t - 0.5) * (44.0 + n * 8.0)
		var lean := (t - 0.5) * 1.2
		var hh: float = h * (0.75 + 0.25 * sin(i * 2.3 + seed_i)) * a
		var b0 := foot + off + Vector2(x - 3, 2)
		var b1 := foot + off + Vector2(x + 3, 2)
		var tip := foot + off + Vector2(x + lean * hh * 0.6, -hh)
		var mid := foot + off + Vector2(x + lean * hh * 0.2 + 2.5, -hh * 0.5)
		var pts := PackedVector2Array([b0, mid + Vector2(-2, 0), tip, mid + Vector2(2, 0), b1])
		cv.draw_colored_polygon(pts, C_BLOOD)
		pts.append(pts[0])
		cv.draw_polyline(pts, C_INK, 1.2)
	# grinder sparks, thrown sideways, falling under gravity (from 2 Fury)
	if n >= 2 and not reduce_motion and randf() < (0.08 if n == 2 else 0.22):
		var dir := -1.0 if randf() < 0.5 else 1.0
		fx.append({"kind": "spark", "pos": foot + Vector2(dir * 10, -8), "vel": Vector2(dir * randf_range(120, 220), randf_range(-160, -60)), "life": 0.6, "max": 0.6, "size": 2.0, "col": C_EMBER, "grav": Vector2(0, 400)})

func _draw_sigil(r: Rect2, c: Dictionary) -> void:
	var i := 0
	for t in GardenT.types_of(c):
		var pc := r.position + Vector2(10 + i * 14, r.size.y - 24)
		cv.draw_circle(pc, 6.5, Color(D.TYPES[t].tint, 0.85))
		cv.draw_arc(pc, 6.5, 0, TAU, 14, C_INK, 1.2)
		cv.draw_string(rocker, pc + Vector2(-3.5, 4.5), D.TYPES[t].sigil, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, C_INK)
		i += 1

func _seed_tip(k: String) -> String:
	if "+" in k:
		var p := k.split("+")
		return "Hybrid %s: grows as a %s with the %s's colours, the higher power, the lower thirst and both traits." % [D.cross_name(k), D.SPECIES[p[0]].common, D.SPECIES[p[1]].common]
	var sp: Dictionary = D.SPECIES[k]
	if sp.kind == "flower":
		return "%s (flower, %s). Never fights. %s: %s" % [sp.common.capitalize(), sp.genre.to_lower(), sp.anthem_name, sp.anthem_help]
	return "%s (%s). Power %d, thirst %d. %s: %s" % [sp.common.capitalize(), sp.genre.to_lower(), sp.base, sp.thirst, sp.trait_name, sp.trait_help]

func _refresh() -> void:
	if g == null:
		queue_redraw()
		return
	_update_night_preview()
	risk = g.risk_forecast() if not g.over else {}
	var dusk := _is_dusk()
	for k in btns:
		var b: Button = btns[k]
		b.disabled = ghost or (dusk and k != "listen")
		b.position.y = GBAR_Y + (1 if k == gesture else 6)
		b.queue_redraw()
	listen_btn.add_theme_color_override("font_color", C_EMBER if gesture == "listen" else C_LILAC)
	pips.queue_redraw()
	if hover.x >= 0 and g.at(hover).type != "empty":
		card_cell = hover
	elif card_cell.x >= 0 and g.at(card_cell).type == "empty":
		card_cell = Vector2i(-1, -1)
	if hover.x >= 0 and g.at(hover).type == "empty":
		card_cell = Vector2i(-1, -1)
	card_draw.queue_redraw()
	letter_box.visible = not dusk and gesture != "sow"
	seed_box.visible = not dusk and gesture == "sow"
	if portrait and card != null:
		# one slot under the garden: the plant card, or the letter when it matters (Dusk, seed bag)
		var show_card := slot_card and card_cell.x >= 0 and not dusk and gesture != "sow"
		card.visible = show_card
		letter.visible = not show_card
	elif card != null:
		card.visible = true
		letter.visible = true
	dusk_box.visible = dusk
	if dusk:
		dusk_lbl.text = _dusk_text()
	hud_fx.queue_redraw()
	var un := _unlocked()
	var keys: Array = []
	for sp in D.SPECIES_ORDER:
		if sp in un or g.seeds.get(sp, 0) > 0:
			keys.append(sp)
	for k in g.seeds.keys():
		if "+" in k and g.seeds[k] > 0:
			keys.append(k)
	var ks := ",".join(keys)
	if ks != seed_keys:
		seed_keys = ks
		for ch in seed_flow.get_children():
			ch.queue_free()
		seed_btns.clear()
		for k in keys:
			var b := _button(seed_flow, "", 14)
			b.add_theme_font_override("font", rocker)
			b.custom_minimum_size = Vector2(0, 40)
			b.pressed.connect(_pick_seed.bind(k))
			b.tooltip_text = _seed_tip(k)
			seed_btns[k] = b
	for k in seed_btns:
		var b: Button = seed_btns[k]
		var n: int = g.seeds.get(k, 0)
		b.text = "%s %d" % [D.seed_label(k).capitalize(), n]
		b.disabled = n <= 0 or ghost
		b.add_theme_color_override("font_color", C_BLOOD if (k == seed_species and gesture == "sow") else (C_VOID if D.is_flower(k) else C_INK))
	abstain_btn.text = "Abstain x%d" % g.abstains
	abstain_btn.disabled = g.abstains <= 0 or g.gestures_today > 0 or ghost
	end_btn.disabled = g.gestures_today == 0 or ghost
	end_btn.text = "Bring the\nNight"
	undo_btn.visible = mode_gentle
	undo_btn.disabled = history.is_empty()

	# grave forecast for the hovered gesture (same rules as the night)
	var fk := "%s|%s|%s|%d|%d|%d" % [gesture, hover, seed_species, g.day, history.size(), g.touches]
	if fk != forecast_key:
		forecast_key = fk
		forecast = {}
		if hover.x >= 0 and gesture != "listen" and not ghost and g.can_do(gesture, hover, seed_species) == "":
			for d in g.forecast(gesture, hover, seed_species).deaths:
				forecast[d.pos] = d.epitaph
	# the plant card's text: the plant under the cursor (it stays after the cursor leaves the plot),
	# otherwise the picked gesture's help
	var t := ""
	var c: Dictionary = g.at(card_cell) if card_cell.x >= 0 else {}
	var is_plant: bool = c.get("type", "") == "plant"
	info.position = Vector2(0, 202) if is_plant else Vector2(0, 100)
	info.size.x = RCOL_W - 40
	info.custom_minimum_size.x = RCOL_W - 40
	if not is_plant:
		if gesture == "listen":
			t = "Click any plant to hear what it thinks of you. Listening is free and unlimited, and it never disturbs anything."
		else:
			t = D.GESTURES[gesture].help
			if gesture == "sow":
				t += "\nSeed: [b]%s[/b] (pick another in the seed bag below)." % D.seed_label(seed_species)
		match c.get("type", ""):
			"grave":
				t = "[b]Here lies the %s.[/b]\n[i]%s[/i]" % [c.name, c.epitaph]
			"stone":
				t = "[b]A stone.[/b] Plants beside a stone take their first adult form. Two stones beside a plant shelter it from ripples."
			"furrow":
				t = "[b]A furrow.[/b] Each night it pours the Cistern into the plants beside it, 1 water each, without touching them. Final forms beside a furrow drink nothing. Cistern: %d/%d." % [g.cistern, g.CISTERN_MAX]
		if dig_mode:
			t = "[b]Dig mode.[/b] Click empty soil to dig a furrow, or a furrow to fill it. Free: no gesture, no touch. Rain fills the Cistern every night (spring most, summer least), and every grave drains %d into it. Press D or pick a gesture to stop." % g.GRAVE_WATER
	elif GardenT.is_flower(c):
		var spd: Dictionary = D.SPECIES[c.species]
		var state := "A bud: blooms after %d still nights." % spd.adult if c.form == "S" else ("Silenced today: no anthem tonight." if c.touched else "In bloom: plays tonight.")
		t = "%s Never fights. Drinks %d tonight.\n[b]%s:[/b] %s" % [state, g.thirst(c), spd.anthem_name, spd.anthem_help]
	else:
		var spd: Dictionary = D.SPECIES[c.species]
		var nxt := ""
		if GardenT.stage(c) == 0:
			nxt = "becomes [b]%s[/b] when still long enough" % spd.forms[g.adult_branch(card_cell)]
		elif GardenT.stage(c) == 1:
			if c.scars >= 1:
				nxt = "becomes [b]%s[/b] when still long enough" % spd.forms[c.form + "F"]
			elif g.wild_ready(card_cell, c) and _known(spd.forms.W):
				nxt = "unscarred and strange: it will turn WILD"
			elif g.wild_ready(card_cell, c):
				nxt = "unscarred... something stirs in it"
			else:
				nxt = "its final form needs a scar (lose a fight and live)"
		else:
			nxt = "final form reached"
		var extra := ""
		if c.get("amp", 0) > 0: extra += " +1 power (Wall of Sound)."
		if c.get("riot", 0) > 0: extra += " +1 Fury (Riot)."
		if c.get("veil", 0) > 0: extra += " Drinks 1 less (Black Veil)."
		if c.get("ballad", 0) > 0: extra += " +1 stillness (Slow Ballad)."
		if g.sheltered(card_cell): extra += " Sheltered by stones."
		if c.trim > 0: extra += " Severed: not fighting."
		match c.get("band", ""):
			"pit": extra += " [color=#%s]Mosh band:[/color] +1 power." % D.BAND_COL.pit.to_html(false)
			"doom": extra += " [color=#%s]Overgrowth band:[/color] drinks 1 less." % D.BAND_COL.doom.to_html(false)
			"grim": extra += " [color=#%s]Blight band:[/color] +1 stillness each still night." % D.BAND_COL.grim.to_html(false)
			"epic": extra += " [color=#%s]Choir band:[/color] shares water with a dry bandmate." % D.BAND_COL.epic.to_html(false)
		if c.get("by_furrow", false): extra += " Beside a furrow (Cistern %d)." % g.cistern
		extra += " Drinks %d tonight." % g.thirst(c)
		var rk: Dictionary = risk.get(card_cell, {})
		if rk.get("dies", false): extra += " [color=#c2243b][b]Dies tonight[/b] unless you change something.[/color]"
		elif rk.get("wilt", 0) > 0: extra += " [color=#ff9a3c]Wilts tonight[/color] (two wilts and it dies)."
		t = "[color=#7b3fe4][b]Next:[/b][/color] %s.%s" % [nxt, extra]
		var tn := _tonight_text(card_cell)
		if tn != "":
			t += "\n" + tn
		var tr := ""
		for k in GardenT.traits(c):
			for sx in D.PLANTS:
				if D.SPECIES[sx].trait == k:
					tr += "%s: %s " % [D.SPECIES[sx].trait_name, D.SPECIES[sx].trait_help]
		if tr != "":
			t += "\n[i]%s[/i]" % tr.strip_edges()
	if not forecast.is_empty():
		t += "\n[color=#c2243b][b]Grave forecast:[/b] this gesture ends with %d death%s tonight.[/color]" % [forecast.size(), "" if forecast.size() == 1 else "s"]
	info.text = t

	commission_lbl.text = "[color=#ff9a3c]Commission:[/color] [b]%s[/b] alive after the Long Frost.   [color=#9e8aae]touches %d · Mulch %d%s[/color]" % [
		g.commission.name, g.touches, _mulch(), " · Oath of Hurt" if g.oath else ""]
	var s := ""
	for n in g.neighbours:
		s += ("\n" if s != "" else "") + g.plan_text(n)
	side.text = s

	for ch in offer_box.get_children():
		ch.queue_free()
	if not g.offer.is_empty():
		_label(offer_box, "Sister Vex offers 2 %s seeds for one Abstain." % D.SPECIES[g.offer.species].common, rocker, 15, C_PATH)
		var y := _button(offer_box, "Take", 16)
		y.disabled = ghost
		y.pressed.connect(func(): if g.take_offer(): _refresh())
		var no := _button(offer_box, "Decline", 16)
		no.pressed.connect(func(): g.decline_offer(); _refresh())

	var dsp := g.dispatch()
	dispatch_lbl.text = "[color=#ff9a3c][b]%s, over the fence[/b][/color]\n[i]\"%s\"[/i]" % [g.neighbour_name(dsp[0]), dsp[1]]
	queue_redraw()

# ================================================================= effects

func _process(dt: float) -> void:
	_tick_duck(dt)
	if portrait_ok and _want_portrait() != portrait:
		_apply_portrait(not portrait)
	if screen == "title" and title_root != null and title_root.visible:
		title_root.queue_redraw()
	t_total += dt
	if holding and perfect_root and perfect_root.visible:
		tend_hold += dt
		while tend_hold >= 0.1:
			tend_hold -= 0.1
			_tend()
	if perfect_root and perfect_root.visible:
		perfect_draw.queue_redraw()
	if herb_root and herb_root.visible:
		herb_draw.queue_redraw()
	if hitstop > 0:
		hitstop -= dt
		queue_redraw()
		if top:
			top.queue_redraw()
		return
	for f in flying:
		f.t += dt
		f.pos += f.vel * dt
		f.vel.y += 900 * dt
	flying = flying.filter(func(f): return f.t < 1.4)
	var alive: Array = []
	for p in fx:
		if p.get("delay", 0.0) > 0:
			p.delay -= dt
			alive.append(p)
			continue
		p.life -= dt
		if p.life > 0:
			p.pos += p.vel * dt
			p.vel += p.get("grav", Vector2.ZERO) * dt
			p.vel *= p.get("drag", 1.0)
			alive.append(p)
	fx = alive
	shake = maxf(0.0, shake - dt * 30.0)
	flash = maxf(0.0, flash - dt * 2.5)
	if toast_t > 0:
		toast_t -= dt
	stamp_t = maxf(0.0, stamp_t - dt)
	abstain_t = maxf(0.0, abstain_t - dt)
	if g != null and screen == "play":
		for y in D.SIZE:
			for x in D.SIZE:
				var q := Vector2i(x, y)
				var want := 1.0 if (hover.x >= 0 and (q == hover or _in_preview(q)) and gesture != "listen") else 0.0
				var cur: float = snarls.get(q, 0.0)
				cur = move_toward(cur, want, dt / 0.12)
				if cur <= 0.0:
					snarls.erase(q)
				else:
					snarls[q] = cur
	if g != null and screen == "play":
		for y in D.SIZE:
			for x in D.SIZE:
				var q := Vector2i(x, y)
				var c := g.at(q)
				var want := 1.0 if (c.type == "plant" and (c.get("fury", 0) + c.get("riot", 0) > 0 or lunges.has(q))) else 0.0
				var cur: float = move_toward(faces.get(q, 0.0), want, dt / 0.12)
				if cur <= 0.0:
					faces.erase(q)
				else:
					faces[q] = cur
	for k in lunges.keys():
		lunges[k].t -= dt
		if lunges[k].t <= 0:
			lunges.erase(k)
	growl_t = maxf(0.0, growl_t - dt)
	for k in bang.keys():
		bang[k] -= dt
		if bang[k] <= 0:
			bang.erase(k)
	if ghost and screen == "play" and not g.over and anim_queue.is_empty():
		ghost_t += dt
		if ghost_t >= (0.22 if fast else 0.8):
			ghost_t = 0.0
			_ghost_step()
	if not anim_queue.is_empty():
		var before := anim_t
		anim_t += dt * (3.0 if fast else (1.6 if ghost else 1.0))
		if before < 0.55 and anim_t >= 0.55:
			var ev: Dictionary = anim_queue[0]
			_evolve_fx(ev)
		# v0.9.2 (Nero's pick "Both"): a form seen for the first time holds its full art until you click
		var ev0: Dictionary = anim_queue[0]
		if ev0.get("first", false) and not ghost and anim_t >= 2.15 and before < 2.15 + 0.0001:
			anim_t = 2.15
		if anim_t > 2.6:
			anim_queue.pop_front()
			anim_t = 0.0
	if screen == "play" and randf() < dt * 3.0:
		# drifting embers, always
		fx.append({"kind": "ember", "pos": Vector2(randf_range(0, 1280), 730), "vel": Vector2(randf_range(-10, 10), randf_range(-40, -20)), "life": 9.0, "max": 9.0, "size": randf_range(1.5, 3.0), "col": C_EMBER})
	queue_redraw()
	if top:
		top.queue_redraw()
	if gallery_root != null and gallery_root.visible:
		gallery_root.queue_redraw()
		gallery_view.queue_redraw()

func _hit(sec: float) -> void:
	hitstop = minf(sec, 0.06) if reduce_motion else sec

func _kick(amount: float) -> void:
	if not reduce_motion:
		shake = maxf(shake, amount)

func _flash(c: Color, a: float) -> void:
	if not reduce_motion:
		flash_col = c
		flash = a

func _burst(at: Vector2, kind: String, n: int, col: Color = C_EMBER) -> void:
	for i in n:
		var a := randf() * TAU
		var sp := randf_range(60, 260)
		var p := {"kind": kind, "pos": at, "vel": Vector2.from_angle(a) * sp, "life": randf_range(0.5, 1.1), "size": randf_range(2, 5), "col": col}
		match kind:
			"spark":
				p.grav = Vector2(0, 400)
			"ember":
				p.vel = Vector2.from_angle(a) * sp * 0.4 + Vector2(0, -60)
				p.life = randf_range(0.8, 1.6)
			"shard":
				p.grav = Vector2(0, 600)
				p.rot = randf() * TAU
				p.col = col
			"smoke":
				p.vel *= 0.25
				p.life = randf_range(0.8, 1.4)
				p.size = randf_range(8, 16)
				p.col = Color(0.25, 0.2, 0.3, 0.6)
			"lightning":
				p.vel = Vector2.ZERO
				p.life = 0.35
				p.seed = randi()
				p.pos = at
			"ring":
				p.vel = Vector2.ZERO
				p.life = 0.6
		p.max = p.life
		fx.append(p)

func _gesture_fx(k: String, at: Vector2, cell: Vector2i) -> void:
	_sfx("chord")
	var order := 0
	for q in g.ripple_squares(k, cell):
		var cc := PLOT + Vector2(q) * CELL + Vector2(CELL, CELL) / 2
		var ringc := Color("#bfe3c8") if k == "baptise" else C_BLOOD
		fx.append({"kind": "ring", "pos": cc, "vel": Vector2.ZERO, "life": 0.45, "max": 0.45, "size": 30.0, "col": ringc, "delay": order * 0.06})
		order += 1
	match k:
		"baptise":
			_burst(at, "spark", 24, Color("#9fd8ff"))
			_burst(at, "smoke", 6, Color("#f7c9b0"))
			_kick(4)
			_hit(0.05)
			_toast("Baptised in holy water. It hisses.")
		"sever":
			fx.append({"kind": "slash", "pos": at, "vel": Vector2.ZERO, "life": 0.3, "max": 0.3, "size": 50.0, "col": C_BLOOD})
			_burst(at, "shard", 10, Color("#7fb069"))
			_burst(at, "spark", 12, C_EMBER)
			_kick(8)
			_hit(0.09)
		"sow":
			fx.append({"kind": "meteor", "pos": at + Vector2(-60, -260), "vel": Vector2(200, 866), "life": 0.3, "max": 0.3, "size": 6.0, "col": C_EMBER})
			_burst(at, "ember", 26)
			_burst(at, "smoke", 6, Color("#7b4e3b"))
			_kick(6)
			_hit(0.06)
			fx.append({"kind": "firering", "pos": at, "vel": Vector2.ZERO, "life": 0.7, "max": 0.7, "size": 36.0, "col": C_EMBER})
		"stone":
			_burst(at, "smoke", 14)
			_burst(at, "shard", 12, Color("#8d8296"))
			_kick(12)
			_hit(0.1)
			_sfx("slam")
		"uproot":
			var uc := g.at(cell)
			if uc.type == "plant":
				flying.append({"c": uc.duplicate(true), "pos": at + Vector2(0, 16), "vel": Vector2(randf_range(-260, 260), -620), "t": 0.0})
			_burst(at, "shard", 18, C_SOIL)
			_hit(0.09)
			_burst(at, "smoke", 8)
			_kick(8)
		"coax":
			for i in 14:
				var a := float(i) / 14.0 * TAU
				fx.append({"kind": "rune", "pos": at + Vector2.from_angle(a) * 34, "vel": Vector2.from_angle(a + PI / 2) * 60, "life": 0.9, "max": 0.9, "size": 7.0, "col": C_VOID})
	if not reduce_motion:
		FxJ.gesture(self, k, at, cell)

func _abstain_fx() -> void:
	abstain_t = 2.0
	for y in D.SIZE:
		for x in D.SIZE:
			if g.at(Vector2i(x, y)).type == "plant":
				var c := PLOT + Vector2(x, y) * CELL + Vector2(CELL, CELL) / 2
				for i in 4:
					fx.append({"kind": "ember", "pos": c + Vector2(randf_range(-14, 14), 0), "vel": Vector2(randf_range(-8, 8), randf_range(-50, -25)), "life": 2.0, "max": 2.0, "size": 2.5, "col": C_EMBER})
	_flash(C_EMBER, 0.4)
	_burst(Vector2(PLOT.x + CELL * 3, PLOT.y + CELL * 3), "lightning", 1)
	fx.append({"kind": "firering", "pos": PLOT + Vector2(CELL * 3, CELL * 3), "vel": Vector2.ZERO, "life": 1.6, "max": 1.6, "size": CELL * 3.3, "col": C_EMBER})
	for y in D.SIZE:
		for x in D.SIZE:
			bang[Vector2i(x, y)] = 2.0
	_kick(14)
	_hit(0.15)
	if not reduce_motion:
		FxJ.shock(fx, PLOT + Vector2(CELL * 3, CELL * 3), CELL * 3.6, C_EMBER, 0.8)
	_toast("ABSTAINED. The garden holds its breath.")

func _evolve_fx(ev: Dictionary) -> void:
	var at := PLOT + Vector2(ev.pos) * CELL + Vector2(CELL, CELL) / 2
	_burst(Vector2(640, 330), "lightning", 3)
	_burst(Vector2(640, 330), "ember", 60)
	_burst(Vector2(640, 330), "shard", 30, D.SPECIES[ev.species].petal)
	fx.append({"kind": "ring", "pos": Vector2(640, 330), "vel": Vector2.ZERO, "life": 0.8, "max": 0.8, "size": 260.0, "col": C_EMBER})
	_burst(at, "ember", 20)
	# each sub-genre evolves in its own way (sub-genre thread, metal-genres.json)
	match ev.species:
		"daisy":
			for i in 24:
				fx.append({"kind": "spark", "pos": Vector2(440 + i * 17, 600), "vel": Vector2(0, -randf_range(500, 800)), "life": 0.9, "max": 0.9, "size": 3.0, "col": Color("#f2c14e"), "grav": Vector2(0, 300)})
		"thistle":
			_burst(Vector2(640, 430), "shard", 40, D.SPECIES.thistle.petal)
			_kick(22)
		"rose":
			for i in 3:
				fx.append({"kind": "ring", "pos": Vector2(640, 380), "vel": Vector2.ZERO, "life": 1.0, "max": 1.0, "size": 120.0 + i * 70, "col": C_BLOOD, "delay": i * 0.15})
		"moss":
			_burst(Vector2(640, 430), "smoke", 30)
		"nightshade":
			_flash(Color("#dff3ff"), 0.5)
			for i in 60:
				fx.append({"kind": "snow", "pos": Vector2(randf_range(300, 980), randf_range(-100, 200)), "vel": Vector2(randf_range(-20, 20), randf_range(80, 160)), "life": 2.5, "max": 2.5, "size": randf_range(2, 4), "col": Color.WHITE})
		"riot_poppy":
			_burst(Vector2(640, 430), "ember", 50)
		"ballad_iris":
			for i in 16:
				fx.append({"kind": "ember", "pos": Vector2(randf_range(380, 900), 640), "vel": Vector2(randf_range(-6, 6), randf_range(-90, -50)), "life": 2.4, "max": 2.4, "size": 3.0, "col": C_EMBER})
	_flash(C_SPECTRE, 0.6)
	_kick(18)
	_hit(0.15)
	_sfx("slam")
	if not reduce_motion:
		FxJ.evolve(self, ev, at)

func _frost_fx() -> void:
	frosted = true
	_flash(Color("#dff3ff"), 0.6)
	if not reduce_motion:
		FxJ.glints(fx, Vector2(640, 360), 36, Color("#dff3ff"), 600.0, 2.5)
	for i in 90:
		fx.append({"kind": "snow", "pos": Vector2(randf_range(0, 1280), randf_range(-200, 0)), "vel": Vector2(randf_range(-20, 20), randf_range(60, 140)), "life": 6.0, "max": 6.0, "size": randf_range(2, 4), "col": Color.WHITE})
	_kick(14)

# ================================================================= drawing

func _draw() -> void:
	cv = self
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	cv.draw_set_transform(off)
	_draw_backdrop()
	if g != null and screen not in ["title", "cards"]:
		_draw_header()
		_draw_neighbours()
		_draw_plot()
		_draw_telegraph()
		_draw_hover()
	cv.draw_set_transform(Vector2.ZERO)

## Drawn above every button: effects, the evolution show, flashes and toasts.
func _draw_top() -> void:
	cv = top
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	cv.draw_set_transform(off)
	_draw_fx()
	if not anim_queue.is_empty():
		_draw_evolution(anim_queue[0], anim_t)
	for f in flying:
		cv.draw_set_transform(f.pos + off, f.t * 9.0, Vector2.ONE)
		_draw_plant(Vector2.ZERO, f.c, 1.0, 0.0)
	cv.draw_set_transform(Vector2.ZERO)
	if screen == "play" and anim_queue.is_empty():
		for q in forecast.keys():
			var gc := PLOT + Vector2(q) * CELL + Vector2(CELL / 2, 14)
			cv.draw_rect(Rect2(gc + Vector2(-9, -6), Vector2(18, 18)), Color("#d9d2e3"))
			cv.draw_circle(gc + Vector2(0, -6), 9, Color("#d9d2e3"))
			cv.draw_string(metal, gc + Vector2(-5, 9), "x", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C_BLOOD)
	if abstain_t > 0:
		var a := minf(1.0, abstain_t) * minf(1.0, (2.0 - abstain_t) * 3.0)
		cv.draw_rect(Rect2(Vector2.ZERO, size), Color(0.11, 0.05, 0.14, 0.6 * a))
		var w := metal.get_string_size("ABSTAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 110).x
		cv.draw_string(metal, Vector2(size.x / 2 - w / 2, 390), "ABSTAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 110, Color(C_EMBER, a))
		for i in 24:
			var ang := float(i) / 24 * TAU + t_total
			var base := Vector2(size.x / 2, 350) + Vector2.from_angle(ang) * Vector2(300, 120)
			cv.draw_colored_polygon(PackedVector2Array([base + Vector2(-6, 0), base + Vector2(0, -26 * a), base + Vector2(6, 0)]), Color(C_EMBER, a * 0.8))
	if stamp_t > 0:
		var a2 := minf(1.0, stamp_t * 3.0)
		var fs := int(70 + (0.6 - stamp_t) * 40)
		var w2 := metal.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		cv.draw_string(metal, Vector2(PLOT.x + CELL * 3 - w2 / 2, PLOT.y + CELL * 3 + 20), stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(C_INK, a2))
	if flash > 0:
		cv.draw_rect(Rect2(Vector2.ZERO, size), Color(flash_col, flash * 0.6))
	var covered := false
	for ov in [herb_root, end_root, inspect_root, perfect_root, arm_root, shed_root]:
		if ov != null and is_instance_valid(ov) and ov.visible:
			covered = true
	if toast_t > 0 and toast != "" and not covered:
		# v0.8: over the bottom of the dispatch panel, so it never hides the plot or a Neighbour strip
		var maxw := 580.0
		var sz := body.get_multiline_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, maxw, 16)
		var tc := Vector2(size.x / 2, GBAR_Y - 20) if portrait else Vector2(930, 606)
		var r := Rect2(Vector2(tc.x - minf(sz.x, maxw) / 2 - 14, tc.y - sz.y - 16), Vector2(minf(sz.x, maxw) + 28, sz.y + 16))
		var ta := minf(1.0, toast_t * 2.0)
		cv.draw_rect(r, Color(C_INK, 0.9 * ta))
		cv.draw_rect(r, Color(C_LILAC, ta), false, 2.0)
		cv.draw_multiline_string(body, r.position + Vector2(14, 24), toast, HORIZONTAL_ALIGNMENT_LEFT, maxw, 16, -1, Color(0.95, 0.91, 0.97, ta))

func _draw_backdrop() -> void:
	var h := size.y
	if BackdropT != null:
		BackdropT.draw(cv, self)
	else:
		var bands := 24
		for i in bands:
			var t := float(i) / bands
			cv.draw_rect(Rect2(0, h * t, size.x, h / bands + 1), C_SKY.lerp(C_SKY2, t))
	# thorny frame
	for side_i in 2:
		var x := 8.0 if side_i == 0 else size.x - 8.0
		var pts := PackedVector2Array()
		for i in 60:
			pts.append(Vector2(x + sin(i * 0.7) * 4, i * 12.5))
		cv.draw_polyline(pts, Color(C_INK, 0.55), 3.0)
		for i in 30:
			var y := i * 25.0 + 8
			var dir := 1.0 if side_i == 0 else -1.0
			cv.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + dir * 12, y + 4), Vector2(x, y + 7)]), Color(C_INK, 0.55))

func _draw_header() -> void:
	# the top bar: Grave Velvet band with a thorn fringe
	cv.draw_rect(Rect2(0, 0, size.x, TOPBAR_H), C_GRAVE_UI)
	cv.draw_rect(Rect2(0, TOPBAR_H - 3, size.x, 3), C_INK)
	var x := 0.0
	while x < size.x:
		cv.draw_colored_polygon(PackedVector2Array([Vector2(x, TOPBAR_H), Vector2(x + 6, TOPBAR_H + 9), Vector2(x + 12, TOPBAR_H)]), C_INK)
		x += 26
	if not portrait:
		cv.draw_string(metal, Vector2(20, 31), "Contrary Garden", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#f1d6ff"))
		cv.draw_string(rocker, Vector2(22, 49), "My Grass Looks Darker", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, C_EMBER)
	var day := g.day if g.day <= D.YEAR_DAYS else D.YEAR_DAYS
	var d := "Day %d · %s" % [day, g.season_name()]
	if ghost:
		d += " · Ghost Year"
	var cx := 330.0 if portrait else 560.0
	var dw := metal.get_string_size(d, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
	cv.draw_string(metal, Vector2(cx - dw / 2, 28), d, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, C_PATH)
	# the 40-night track: one tick a night, coloured by season, ending in the Frost skull
	var seasons := [C_MINT, C_SKY2, C_EMBER, Color("#9ec9ff")]
	var tw := 8.0
	var x0 := cx - (D.YEAR_DAYS * (tw + 2)) / 2 - 12
	for i in D.YEAR_DAYS:
		var col: Color = seasons[mini(3, i * 4 / D.YEAR_DAYS)]
		var now := i + 1 == day
		var h := 14.0 if now else 8.0
		cv.draw_rect(Rect2(x0 + i * (tw + 2), 50 - h, tw, h), col if i + 1 < day or now else Color(col, 0.3))
		if now:
			cv.draw_rect(Rect2(x0 + i * (tw + 2) - 1, 50 - h - 1, tw + 2, h + 2), Color("#f1d6ff"), false, 2.0)
	var sk := SkinT.icon("skull")
	var ex := x0 + D.YEAR_DAYS * (tw + 2) + 4
	if sk:
		cv.draw_texture_rect(sk, Rect2(ex, 34, 18, 18), false)
	cv.draw_string(rocker, Vector2(ex + 22, 50), "Frost in %d" % maxi(0, D.YEAR_DAYS - day), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#9ec9ff"))
	_draw_cistern()
	# the bottom bar behind the gesture plates
	cv.draw_rect(Rect2(0, GBAR_Y, size.x, size.y - GBAR_Y), C_GRAVE_UI)
	cv.draw_rect(Rect2(0, GBAR_Y, size.x, 3), C_INK)

func _draw_neighbours() -> void:
	for n in g.neighbours:
		for i in D.SIZE:
			var r: Rect2
			if n.side == "east":
				r = Rect2(PLOT + Vector2(CELL * D.SIZE + 12, CELL * i), Vector2(CELL * 0.62, CELL))
			else:
				r = Rect2(PLOT + Vector2(CELL * i, -CELL * 0.62 - 12), Vector2(CELL, CELL * 0.62))
			var nt := _tile("soil_moss" if n.id == "vex" else "soil_deep") if not spr.get("tiles", {}).is_empty() else null
			if nt != null:
				cv.draw_texture_rect(nt, r.grow(-3), false, Color(0.78, 0.72, 0.86) if n.id == "vex" else Color(0.9, 0.78, 0.74))
			else:
				cv.draw_rect(r.grow(-3), Color("#d9c7e3") if n.id == "vex" else Color("#d8b8b0"))
			var c: Dictionary = n.border[i]
			if c.type == "plant":
				skin_off = true
				_draw_plant(r.get_center() + Vector2(0, 10), c, 0.62, 0.0)
				skin_off = false
		# fence
		var a: Vector2
		var b: Vector2
		if n.side == "east":
			a = PLOT + Vector2(CELL * D.SIZE + 6, -6)
			b = a + Vector2(0, CELL * D.SIZE + 12)
		else:
			a = PLOT + Vector2(-6, -6)
			b = a + Vector2(CELL * D.SIZE + 12, 0)
		if spr.get("tiles", {}).is_empty():
			cv.draw_line(a, b, C_INK, 3)
			var steps := 18
			for k in steps + 1:
				var p := a.lerp(b, float(k) / steps)
				cv.draw_line(p + Vector2(-4, -4), p + Vector2(4, 4), C_INK, 2)
		# names: Vex inside the left end of her strip, Grimgor just above his (UI thread layout)
		var lw := rocker.get_string_size(n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		if n.side == "east":
			# along the top of his strip, written downwards so it stays clear of the side panel
			cv.draw_set_transform(PLOT + Vector2(CELL * D.SIZE + 12 + CELL * 0.62 - 6, 4), PI / 2.0)
			cv.draw_rect(Rect2(Vector2(-2, -14), Vector2(lw + 8, 19)), Color(C_INK, 0.72))
			cv.draw_string(rocker, Vector2(2, 0), n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#efe3d3"))
			cv.draw_set_transform(Vector2.ZERO)
		else:
			var label_pos := PLOT + Vector2(6, -CELL * 0.62 - 12 + 17)
			cv.draw_rect(Rect2(label_pos + Vector2(-4, -14), Vector2(lw + 8, 19)), Color(C_INK, 0.72))
			cv.draw_string(rocker, label_pos, n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#efe3d3"))

func _draw_plot() -> void:
	var frame := Rect2(PLOT - Vector2(6, 6), Vector2(CELL * D.SIZE + 12, CELL * D.SIZE + 12))
	var painted: bool = not spr.get("tiles", {}).is_empty()
	if painted:
		_draw_hedge_frame()
	else:
		cv.draw_rect(frame, Color("#5d8c4f"))
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var r := Rect2(PLOT + Vector2(x, y) * CELL, Vector2(CELL, CELL)).grow(-2)
			var c := g.at(p)
			if painted:
				var tt := _tile(_ground_for(p, c))
				cv.draw_texture_rect(tt, Rect2(PLOT + Vector2(x, y) * CELL, Vector2(CELL, CELL)), false)
			else:
				cv.draw_rect(r, C_SOIL if (x + y) % 2 == 0 else C_SOIL2)
			var center := r.get_center()
			match c.type:
				"furrow":
					_draw_furrow(r, p)
				"stone":
					if painted:
						cv.draw_texture_rect(_tile_file(spr.tiles.objects.stone), Rect2(PLOT + Vector2(x, y) * CELL, Vector2(CELL, CELL)), false)
					else:
						_draw_stone(center)
				"grave":
					if painted:
						cv.draw_texture_rect(_tile_file(spr.tiles.objects.grave), Rect2(PLOT + Vector2(x, y) * CELL, Vector2(CELL, CELL)), false)
					else:
						_draw_grave(center, c)
				"plant":
					# a fighter's stance: rocking side to side on the beat, like a boxer
					var sway := 0.0 if reduce_motion else sin(t_total * 2.1 + float(x * 7 + y * 3)) * 0.09
					var pos := center + Vector2(0, 30)
					if lunges.has(p) and not reduce_motion:
						var lt: float = 1.0 - lunges[p].t / 0.4
						pos += lunges[p].dir * sin(lt * PI) * 16.0
						sway += lunges[p].dir.x * sin(lt * PI) * 0.25
					var sc := 1.0
					if bang.has(p) and not reduce_motion:
						sc = 1.0 - absf(sin(bang[p] / 0.35 * PI)) * 0.15
					elif GardenT.stage(c) >= 1 and not reduce_motion:
						# adults nod on the beat, finals headbang lightly, each with its own offset
						var beat := sin(t_total * 4.2 + float(x * 7 + y * 3))
						sc = 1.0 - maxf(0.0, beat) * (0.03 if GardenT.stage(c) == 1 else 0.07)
					snarl = snarls.get(p, 0.0)
					if snarl > 0.0 and not reduce_motion and hover.x >= 0 and hover != p:
						sway += clampf(float(hover.x - p.x), -1.0, 1.0) * 0.18 * snarl  # raises its weapon toward your hand
					elif snarl > 0.0 and hover == p:
						sc *= 1.0 + 0.06 * snarl
					rage = faces.get(p, 0.0)
					var fury_n: int = mini(3, c.get("fury", 0) + c.get("riot", 0))
					if fury_n > 0 and not GardenT.is_flower(c):
						_draw_fury_aura(pos, fury_n, x * 7 + y * 3)
					fury_now = fury_n
					FxJ.shadow(cv, pos, sc)
					_draw_plant(pos, c, sc, sway)
					fury_now = 0
					snarl = 0.0
					rage = 0.0
					_draw_badges(r, c, p)
			if marks.has(p):
				var mc := r.position + Vector2(r.size.x - 12, r.size.y - 26)
				match marks[p]:
					1:
						cv.draw_circle(mc, 6, Color("#f4f6fb"))
						cv.draw_circle(mc + Vector2(-2, -1), 1.5, C_INK)
						cv.draw_circle(mc + Vector2(2, -1), 1.5, C_INK)
					2:
						cv.draw_circle(mc + Vector2(-3, -2), 3.5, C_BLOOD)
						cv.draw_circle(mc + Vector2(3, -2), 3.5, C_BLOOD)
						cv.draw_colored_polygon(PackedVector2Array([mc + Vector2(-6.5, -1), mc + Vector2(6.5, -1), mc + Vector2(0, 7)]), C_BLOOD)
					3:
						cv.draw_line(mc + Vector2(-6, -6), mc + Vector2(6, 6), Color("#f4f6fb"), 3)
						cv.draw_line(mc + Vector2(6, -6), mc + Vector2(-6, 6), Color("#f4f6fb"), 3)

func _in_preview(p: Vector2i) -> bool:
	if not D.GESTURES.has(gesture):
		return false
	if hover.x < 0 or g.can_do(gesture, hover, seed_species) != "":
		return false
	if gesture == "baptise" and p == hover:
		return false
	return p in g.ripple_squares(gesture, hover) and not (p != hover and g.sheltered(p))

func _draw_badges(r: Rect2, c: Dictionary, p: Vector2i) -> void:
	_draw_sigil(r, c)
	if GardenT.is_flower(c):
		for i in c.water:
			cv.draw_circle(r.position + Vector2(8 + i * 9, 9), 3.2, Color("#8fd0ff"))
		if c.water - g.thirst(c) < 0:
			cv.draw_circle(r.position + Vector2(8 + c.water * 9, 9), 4.0, C_BLOOD, false, 2.0)
		var ft := "%d/%d" % [c.still, D.SPECIES[c.species].adult] if c.form == "S" else ("hush" if c.touched else "anthem")
		var crossing: bool = c.form == "BL" and g.cross_preview(p) != ""  # v0.9.5: two different adults within reach of a singing flower
		if crossing:
			ft = "CROSS"
		cv.draw_string(body, r.position + Vector2(r.size.x - 50, r.size.y - 6), ft, HORIZONTAL_ALIGNMENT_RIGHT, 48, 12, C_MINT if crossing else Color("#ffe9d6"))
		if c.form == "BL" and not c.touched and not reduce_motion:
			var ph := fmod(t_total * 0.8, 1.0)
			cv.draw_arc(r.get_center(), r.size.x * (0.3 + ph * 0.25), 0, TAU, 24, Color(C_LILAC, 0.5 * (1.0 - ph)), 2.0)
		_draw_risk(r, p)
		return
	# Fury horns, top centre: peach, ember, blood
	var fury: int = c.get("fury", 0)
	for i in fury:
		var hc: Color = [Color("#ffb38a"), C_EMBER, C_BLOOD][i]
		var o := r.position + Vector2(r.size.x / 2 - 10 + i * 10, 14)
		cv.draw_colored_polygon(PackedVector2Array([o, o + Vector2(3, -10), o + Vector2(5, 0)]), hc)
	# v0.9.2 payoff, bottom right: what it becomes and when (Nero: "I don't know the payoff")
	var left: int = maxi(0, g.still_needed(c) - c.still)
	var txt := "ADULT IN %d" % left if GardenT.stage(c) == 0 else ("FINAL IN %d" % left if c.scars >= 1 else ("NEEDS A SCAR" if left == 0 else "FINAL %d+SCAR" % left))
	if GardenT.stage(c) == 2:
		txt = "FINAL FORM"
	if left == 0 and GardenT.stage(c) == 0:
		txt = "GROWS TONIGHT"
	elif left == 0 and GardenT.stage(c) == 1 and c.scars >= 1:
		txt = "FINAL TONIGHT"
	if GardenT.stage(c) == 1 and c.scars < 1 and g.wild_ready(p, c):
		cv.draw_string(metal, r.position + Vector2(4, r.size.y - 18), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, C_LILAC)
	var pfs := 10
	var tw: float = body.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, pfs).x
	while tw > r.size.x - 8 and pfs > 7:  # v0.9.3: never wider than its own square
		pfs -= 1
		tw = body.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, pfs).x
	cv.draw_rect(Rect2(r.end.x - tw - 6, r.end.y - 15, tw + 5, 14), Color(C_INK, 0.72))
	cv.draw_string(body, Vector2(r.end.x - tw - 3, r.end.y - 4), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, pfs, C_EMBER if "TONIGHT" in txt else Color("#ffe9d6"))
	_draw_risk(r, p)
	if c.get("band", "") != "":
		_draw_band_links(r, p, c)
	# water drops, top left; red if it will go thirsty tonight
	var danger: bool = c.water - g.thirst(c) < 0
	for i in c.water:
		cv.draw_circle(r.position + Vector2(8 + i * 9, 9), 3.2, Color("#8fd0ff"))
	if danger:
		cv.draw_circle(r.position + Vector2(8 + c.water * 9, 9), 4.0, C_BLOOD, false, 2.0)
	# scars, top right: red slashes
	for i in c.scars:
		var o := r.position + Vector2(r.size.x - 10 - i * 8, 6)
		cv.draw_line(o, o + Vector2(-5, 9), C_BLOOD, 2.5)
	if g.sheltered(p):
		cv.draw_arc(r.get_center(), r.size.x * 0.46, PI * 1.1, PI * 1.9, 12, Color("#cfc6d8"), 2.0)

## v0.9.2: the Cistern chip in the top bar: a barrel with its level; click or D for dig mode.
func _draw_cistern() -> void:
	var r := CISTERN_RECT
	cv.draw_rect(r, Color(C_INK, 0.55))
	cv.draw_rect(r, C_EMBER if dig_mode else Color("#8fd0ff", 0.7), false, 2.0)
	var br := Rect2(r.position + Vector2(6, 6), Vector2(22, 34))
	cv.draw_rect(br, Color("#3a2a2a"))
	var lv := float(g.cistern) / g.CISTERN_MAX
	cv.draw_rect(Rect2(br.position.x, br.end.y - br.size.y * lv, br.size.x, br.size.y * lv), Color("#8fd0ff"))
	for yy in [br.position.y + 8, br.end.y - 8]:
		cv.draw_line(Vector2(br.position.x - 1, yy), Vector2(br.end.x + 1, yy), C_INK, 2.0)
	cv.draw_rect(br, C_INK, false, 2.0)
	cv.draw_string(rocker, r.position + Vector2(34, 19), "Cistern %d/%d" % [g.cistern, g.CISTERN_MAX], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#cfe9ff"))
	var fl := "DIGGING %d/%d" % [g.furrow_count(), g.MAX_FURROWS] if dig_mode else "D: furrows %d/%d" % [g.furrow_count(), g.MAX_FURROWS]
	cv.draw_string(body, r.position + Vector2(34, 37), fl, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, C_EMBER if dig_mode else Color("#efe3d3", 0.8))

## A furrow: a dark trench with channels toward the plants it waters, wet while the Cistern lasts.
func _draw_furrow(r: Rect2, p: Vector2i) -> void:
	var c := r.get_center()
	var wet: bool = g.cistern > 0
	var ditch := Color("#3b2418")
	var water := Color("#8fd0ff", 0.85 if wet else 0.0)
	cv.draw_rect(Rect2(c - Vector2(14, 14), Vector2(28, 28)), ditch)
	for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q: Vector2i = p + o
		if g.inside(q) and g.at(q).type == "plant":
			var end := c + Vector2(o) * (r.size.x / 2)
			cv.draw_line(c, end, ditch, 10.0)
			if wet:
				cv.draw_line(c, end, water, 4.0)
	if wet:
		cv.draw_rect(Rect2(c - Vector2(10, 10), Vector2(20, 20)), water)
		if not reduce_motion:
			var ph := fmod(t_total * 0.9 + p.x * 0.3, 1.0)
			cv.draw_line(c + Vector2(-8, -6 + ph * 12), c + Vector2(-2, -6 + ph * 12), Color(1, 1, 1, 0.6), 2.0)
	cv.draw_rect(Rect2(c - Vector2(14, 14), Vector2(28, 28)), C_INK, false, 2.0)

## v0.9.2: tonight's risk, from the same rules the night uses: DIES TONIGHT, WILTS TONIGHT,
## or a standing "wilting" when it already has one wilt and is safe tonight.
func _draw_risk(r: Rect2, p: Vector2i) -> void:
	var f: Dictionary = risk.get(p, {})
	var c := g.at(p)
	var txt := ""
	var col := Color("#ffd0d0")
	if f.get("dies", false):
		txt = "DIES TONIGHT"
		col = C_BLOOD
	elif f.get("wilt", 0) > 0:
		txt = "WILTS TONIGHT"
		col = C_EMBER
	elif c.get("wilt", 0) > 0:
		txt = "wilting"
		col = Color("#b07a8a")
	if txt == "":
		return
	var rfs := 10
	var w: float = body.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, rfs).x
	while w > r.size.x - 10 and rfs > 7:  # v0.9.3: never wider than its own square
		rfs -= 1
		w = body.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, rfs).x
	var pos := Vector2(r.get_center().x - w / 2, r.position.y + 30)
	var pulse := 1.0 if reduce_motion or txt == "wilting" else 0.75 + 0.25 * sin(t_total * 6.0)
	cv.draw_rect(Rect2(pos - Vector2(4, 11), Vector2(w + 8, 15)), Color(col, 0.85 * pulse))
	cv.draw_string(body, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, rfs, Color("#fff4ee"))

## v0.9.2: a band (same-type plants touching) shows as a type-coloured chain link across the
## border they share. What the band does is on the plant card.
func _draw_band_links(r: Rect2, p: Vector2i, c: Dictionary) -> void:
	var col: Color = D.BAND_COL.get(c.band, C_LILAC)
	for q in g.band_mates(p):
		if q.x < p.x or q.y < p.y:
			continue  # each link once
		var d := Vector2(q - p)
		var mid := r.get_center() + d * (CELL / 2.0) + Vector2(0, 8 if d.x != 0 else 0)
		var along := d * 7.0
		for k in [-1.0, 1.0]:
			var o: Vector2 = mid + along * 0.6 * k
			var pts := PackedVector2Array()
			for i in 13:
				var a := float(i) / 12.0 * TAU
				pts.append(o + Vector2(cos(a) * (8.0 if d.x != 0 else 5.0), sin(a) * (5.0 if d.x != 0 else 8.0)))
			cv.draw_polyline(pts, Color(C_INK, 0.8), 5.0)
			cv.draw_polyline(pts, col, 2.5)

func _draw_stone(at: Vector2) -> void:
	var pts := PackedVector2Array([at + Vector2(-22, 20), at + Vector2(-26, -2), at + Vector2(-12, -24), at + Vector2(10, -26), at + Vector2(24, -6), at + Vector2(22, 20)])
	cv.draw_colored_polygon(pts, Color("#a59cb0"))
	cv.draw_colored_polygon(PackedVector2Array([at + Vector2(-12, -24), at + Vector2(10, -26), at + Vector2(4, -10), at + Vector2(-10, -12)]), Color("#cbc3d4"))
	cv.draw_polyline(pts + PackedVector2Array([pts[0]]), C_INK, 2.0)
	# a little rune
	cv.draw_line(at + Vector2(-4, -6), at + Vector2(4, 8), C_INK_SOFT, 2)
	cv.draw_line(at + Vector2(4, -6), at + Vector2(-2, 2), C_INK_SOFT, 2)

## Which painted ground a square shows (sprites thread README): soil and deep soil in a checker,
## wet after a good watering, cracked under a plant about to evolve, moss beside moss, frost after
## the Long Frost.
func _ground_for(p: Vector2i, c: Dictionary) -> String:
	if frosted:
		return "frost"
	if c.type == "plant" and c.get("water", 0) >= 3:
		return "soil_wet"
	if c.type == "plant" and c.get("scars", 0) > 0 and c.get("fury", 0) > 0:
		return "scorched"
	for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q: Vector2i = p + o
		if g.inside(q) and g.at(q).type == "plant" and g.at(q).species == "moss" and (p.x * 3 + p.y) % 3 == 0:
			return "soil_moss"
	return "soil" if (p.x + p.y) % 2 == 0 else "soil_deep"

## Painted frame: hedge on the open sides (west and south), the fence strip on the Neighbours'
## sides (north to Vex, east to Grimgor), thin enough to leave their border strips clear.
func _draw_hedge_frame() -> void:
	var hedge := _tile_file(spr.tiles.strips.hedge)
	var fence := _tile_file(spr.tiles.strips.fence)
	var w := CELL * D.SIZE
	var th := 22.0
	var seg := CELL / 2.0
	for i in D.SIZE * 2:
		cv.draw_texture_rect(hedge, Rect2(PLOT.x + i * seg, PLOT.y + w, seg, th), false)
	for i in D.SIZE * 2:
		cv.draw_set_transform(Vector2(PLOT.x, PLOT.y + i * seg), PI / 2.0)
		cv.draw_texture_rect(hedge, Rect2(0, 0, seg, th), false)
	cv.draw_set_transform(Vector2.ZERO)
	cv.draw_texture_rect(hedge, Rect2(PLOT.x - th, PLOT.y + w, th, th), false)
	for i in D.SIZE * 2:
		cv.draw_texture_rect(fence, Rect2(PLOT.x + i * seg, PLOT.y - 12, seg, 14), false)
	for i in D.SIZE * 2:
		cv.draw_set_transform(Vector2(PLOT.x + w + 12, PLOT.y + i * seg), PI / 2.0)
		cv.draw_texture_rect(fence, Rect2(0, 0, seg, 14), false)
	cv.draw_set_transform(Vector2.ZERO)

func _draw_grave(at: Vector2, c: Dictionary) -> void:
	var r := Rect2(at + Vector2(-18, -20), Vector2(36, 42))
	cv.draw_rect(Rect2(r.position + Vector2(0, 14), Vector2(36, 28)), Color("#d9d2e3"))
	cv.draw_circle(r.position + Vector2(18, 16), 18, Color("#d9d2e3"))
	# tiny skull
	cv.draw_circle(at + Vector2(0, 0), 7, C_INK_SOFT)
	cv.draw_circle(at + Vector2(-3, -1), 2, Color("#d9d2e3"))
	cv.draw_circle(at + Vector2(3, -1), 2, Color("#d9d2e3"))
	cv.draw_line(at + Vector2(-8, -5), at + Vector2(-12, -11), C_INK_SOFT, 2)
	cv.draw_line(at + Vector2(8, -5), at + Vector2(12, -11), C_INK_SOFT, 2)

# ---- plant look v2 (look thread, 7 Dec 13:37: "built for fighting"). Shapes are ported from the
# Plant Index SVG sketches: a 140 x 160 box, stem foot at (70, 150), head near (70, 58).
const C_BONE := Color("#efe3d3")
const C_BLADE := Color("#3f6b3a")
const C_CHROME := Color("#c9c4e8")
var _o := Vector2.ZERO
var _kk := 0.4
var _sw := 0.0
var snarl := 0.0              # 0..1: raises its weapon at the cursor, thorns bristle
var face_a := 1.0             # 0..1: face visibility (faces on by default, Nero 14:03)
var rage := 0.0               # 0..1: Fury or a fight opens the mouth
var faces := {}               # cell -> rage amount, eased over 120 ms
var snarls := {}              # cell -> snarl amount, eased over 120 ms
var lunges := {}              # cell -> {t, dir}: a lunge with the weapon in the Struggle
var growl_t := 0.0

func _k(col: Color) -> Color:
	return Color(0.16, 0.1, 0.2, col.a) if sil else col

func _P(x: float, y: float) -> Vector2:
	return _o + Vector2((x - 70.0) + (150.0 - y) * _sw, y - 150.0) * _kk

func _pts(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, a.size(), 2):
		out.append(_P(a[i], a[i + 1]))
	return out

func _poly(a: Array, fill: Color, line := true) -> void:
	var p := _pts(a)
	cv.draw_colored_polygon(p, fill)
	if line:
		p.append(p[0])
		cv.draw_polyline(p, C_INK, maxf(1.0, 2.2 * _kk))

func _circ(x: float, y: float, r: float, fill: Color, line := true) -> void:
	cv.draw_circle(_P(x, y), r * _kk, fill)
	if line:
		cv.draw_arc(_P(x, y), r * _kk, 0, TAU, 20, C_INK, maxf(1.0, 2.2 * _kk))

func _rot(x: float, y: float, cx: float, cy: float, deg: float) -> Array:
	var v := Vector2(x - cx, y - cy).rotated(deg_to_rad(deg))
	return [cx + v.x, cy + v.y]

## A shape rotated around (cx, cy), given as flat [x, y, ...].
func _rpoly(a: Array, cx: float, cy: float, deg: float, fill: Color) -> void:
	var b: Array = []
	for i in range(0, a.size(), 2):
		b.append_array(_rot(a[i], a[i + 1], cx, cy, deg))
	_poly(b, fill)

## The face (Nero 7 Dec 14:03: "I like them the most with faces: they are funnier").
## Every plant scowls by default; Fury and fights open the mouth wider (rage), hover bares the fangs.
func _face(cx: float, cy: float, s: float, fangs: int = 2, eye := C_EMBER) -> void:
	if sil or face_a <= 0.01:
		return
	var sn := clampf(snarl + rage, 0.0, 1.0)
	if rage > 0.01:
		for d in [-1.0, 1.0]:
			cv.draw_circle(_P(cx + d * 7 * s, cy - 2 * s), 7.0 * s * _kk, Color(eye, 0.35 * rage * face_a))
	for d in [-1.0, 1.0]:
		var e := _pts([cx + d * 12 * s, cy - 5 * s, cx + d * 3 * s, cy - 1 * s, cx + d * 11 * s, cy + 1.5 * s])
		cv.draw_colored_polygon(e, Color(eye, face_a))
		cv.draw_line(_P(cx + d * 15 * s, cy - (11 - sn * 2) * s), _P(cx + d * 3 * s, cy - (4 - sn * 2) * s), Color(C_INK, face_a), maxf(1.5, 4.0 * s * _kk))
	if fangs <= 0:
		return
	var mo := 4.0 + sn * 5.0
	cv.draw_colored_polygon(_pts([cx - 9 * s, cy + 6 * s, cx + 9 * s, cy + 6 * s, cx + 6 * s, cy + (6 + mo) * s, cx - 6 * s, cy + (6 + mo) * s]), Color(Color("#120a1c"), face_a))
	var fx_: Array = [0.0] if fangs == 1 else [-5.0, 5.0]
	for f in fx_:
		cv.draw_colored_polygon(_pts([cx + (f - 2.5) * s, cy + 6 * s, cx + (f + 2.5) * s, cy + 6 * s, cx + f * s, cy + (11 + sn * 3) * s]), Color(C_BONE, face_a))

func _stem(top_y: float, col := C_BLADE, thorns := true) -> void:
	cv.draw_line(_P(70, 150), _P(70, top_y), _k(col), maxf(2.0, 6.0 * _kk))
	if not thorns:
		return
	var y := 140.0
	var d := 1.0
	var tl := 9.0 + snarl * 5.0
	while y > top_y + 10:
		_poly([70 + d * 2, y, 70 + d * tl, y - 7, 70 + d * 2, y - 5], _k(C_BONE))
		d = -d
		y -= 15.0

func _blade(y: float, d: float, col := C_BLADE) -> void:
	_poly([70, y, 70 + d * 10, y - 10, 70 + d * 15, y - 6, 70 + d * 23, y - 15, 70 + d * 27, y - 9, 70 + d * 42, y - 20, 70 + d * 26, y - 1, 70 + d * 10, y + 3], _k(col))

func _rivet(x: float, y: float) -> void:
	_circ(x, y, 3.2, _k(C_CHROME))

func _horns(y: float, big := 1.0) -> void:
	for d in [-1.0, 1.0]:
		var g := big if d < 0 else 1.0
		_poly([70 + d * 14, y, 70 + d * 30 * g, y - 12 * g, 70 + d * 42 * g, y - 40 * g, 70 + d * 38 * g, y - 18 * g, 70 + d * 24, y + 6], _k(C_BONE))
		if not sil:
			for r in 3:
				var t := 0.3 + r * 0.2
				cv.draw_line(_P(70 + d * (14 + 20 * t * g), y - 14 * t * g), _P(70 + d * (24 + 16 * t * g), y - 10 * t * g + 4), C_INK, maxf(1.0, 1.5 * _kk))

func _chain(y: float) -> void:
	for i in 3:
		cv.draw_arc(_P(62 + i * 8, y), 4.0 * _kk, 0, TAU, 10, _k(C_CHROME), maxf(1.0, 2.0 * _kk))

func _aura(col: Color, cy: float = 58.0) -> void:
	if sil:
		return
	var pts := PackedVector2Array()
	var n := 18
	var fl := 0.0 if reduce_motion else sin(t_total * 9.0) * 3.0
	for i in n * 2:
		var a := float(i) / (n * 2) * TAU + (0.0 if reduce_motion else t_total * 0.4)
		var r := (60.0 + fl) if i % 2 == 0 else 46.0
		pts.append(_P(70 + cos(a) * r, cy + sin(a) * r))
	cv.draw_colored_polygon(pts, Color(col, 0.32))

func _armour(y: float) -> void:
	_poly([58, y, 82, y, 86, y + 14, 70, y + 20, 54, y + 14], _k(Color("#5a4466")))
	_rivet(62, y + 6)
	_rivet(78, y + 6)

## The plant itself: every one has a face that means it and a weapon.
func _load_sprites() -> void:
	for k in ["models", "tiles"]:
		var path: String = {"models": "res://assets/models/models.json", "tiles": "res://assets/tiles_painted/tiles.json"}[k]
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			spr[k] = d

func _tile(name: String) -> CanvasTexture:
	var file: String = spr.get("tiles", {}).get("tiles", {}).get(name, "")
	return _paint("res://assets/tiles_painted/" + file) if file != "" else null

func _tile_file(file: String) -> CanvasTexture:
	return _paint("res://assets/tiles_painted/" + file)

## Painted small models from the sprites thread (Nero 14:44: drop pixel art, small models are
## simplified versions of the full model). One image per form, 192x192, feet at (96, 186); every
## motion is done here in code: boxer rock, lunge, squash on hits, droop for wilt, anthem pulse.
## Drawn as a textured quad so it composes with whatever transform the caller set (stage, Shed).
## Returns false to fall back to the code-drawn plant.
func _draw_sprite(base: Vector2, c: Dictionary, sc: float, sway: float) -> bool:
	var mdl: Dictionary = spr.get("models", {})
	if mdl.is_empty() or not save.get("pixel", true):
		return false
	var flower: bool = D.SPECIES[c.species].kind == "flower"
	var key: String = c.form if not flower else ("S" if c.form == "S" else "BL")
	var file: String = mdl.get("flowers" if flower else "models", {}).get(c.species, {}).get(key, "")
	if file == "":
		file = mdl.get("models", {}).get(c.species, {}).get(key, "")
	if file == "" and flower:
		# v0.9: models.json keeps the painted flowers flat under models.flowers ("riot_poppy_BL")
		file = str(mdl.get("models", {}).get("flowers", {}).get("%s_%s" % [c.species, key], ""))
	if file == "":
		return false
	var tex := _paint("res://assets/models/" + file)
	if tex == null:
		return false
	var sk := skin_for(c)
	var own_model: String = str(FeatT.item(sk).get("model", "")) if sk != "" else ""
	if own_model != "" and c.get("form", "S") != "S" and ResourceLoader.exists(own_model):
		# v0.14.8: a featured outfit with its own painted model (art desk) replaces the plant's
		tex = _paint(own_model)
		sk = ""
	if WardT.palette(sk) != "":
		var rt := _paint_recoloured("res://assets/models/" + file, WardT.palette(sk))
		if rt != null:
			tex = rt
	if lift_tex != null:
		tex = lift_tex   # 13 Dec: the painted "yanked out" pose while it's carried (quiet plot drag)
	var k := 0.58 * sc
	var sx := 1.0
	var sy := 1.0
	var skew := 0.0
	var rot := sway * 0.6
	var off := Vector2.ZERO
	var mod := Color.WHITE
	var an := sprite_anim
	if an == "":
		if not flower and c.get("wilt", 0) > 0:
			an = "wilt"
		elif not flower and (fury_now > 0 or rage > 0.5):
			an = "fury"
		elif snarl > 0.5:
			an = "hover"
	var t := t_total + base.x * 0.013
	match an:
		"lunge":
			off = Vector2(14, -2)
			rot += 0.12
			sx = 1.06
			sy = 0.96
		"hit":
			sx = 1.1
			sy = 0.88
			mod = Color(1.0, 0.72, 0.78)
		"wilt":
			sy = 0.9
			skew = 0.12
			mod = Color(0.82, 0.74, 0.9)
		"fury":
			if not reduce_motion:
				rot += sin(t * 9.0) * 0.03
				sy = 1.0 + 0.03 * absf(sin(t * 9.0))
		"hover":
			sy = 1.04
	if flower and c.form != "S":
		if c.get("touched", false):
			mod = Color(0.7, 0.66, 0.78)
		elif not reduce_motion:
			var pulse := 1.0 + 0.04 * maxf(0.0, sin(t * 4.2))
			sx *= pulse
			sy *= pulse
	if sil:
		mod = Color(0.16, 0.1, 0.2)
	if reduce_motion:
		rot = 0.0
	var foot := Vector2(96, 186)
	var corners := [Vector2(0, 0), Vector2(192, 0), Vector2(192, 192), Vector2(0, 192)]
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cs := cos(rot)
	var sn := sin(rot)
	for q in corners:
		var v: Vector2 = (q - foot) * Vector2(k * sx, k * sy)
		v.x += v.y * skew
		pts.append(base + off * sc + Vector2(v.x * cs - v.y * sn, v.x * sn + v.y * cs))
		uvs.append(q / 192.0)
	var X := func(q: Vector2) -> Vector2:
		var v: Vector2 = (q - foot) * Vector2(k * sx, k * sy)
		v.x += v.y * skew
		return base + off * sc + Vector2(v.x * cs - v.y * sn, v.x * sn + v.y * cs)
	var used := Rect2()
	if sk != "":
		used = _used_rect("res://assets/models/" + file)
		WardT.draw_back(cv, sk, X, used, t_total, reduce_motion)
	cv.draw_polygon(pts, PackedColorArray([mod, mod, mod, mod]), uvs, tex)
	if sk != "":
		WardT.draw_front(cv, sk, X, used, t_total, reduce_motion, key)
	return true

var lift_tex: CanvasTexture   # set by the Quiet Plot only while a plain plant is dragged
## v0.9: the skin this plant wears ("" for none): yours only, owned, fitting, never on silhouettes.
func skin_for(c: Dictionary) -> String:
	if sil or skin_off or gacha == null or c.is_empty():
		return ""
	if skin_preview != "" and ward_root != null and ward_root.visible:
		return skin_preview if WardT.fits(skin_preview, c.species) else ""  # "none" tries on bare
	var id: String = save.get("skins", {}).get(c.get("species", ""), "")
	if id == "" or not gacha.owns(id) or not WardT.fits(id, c.species):
		return ""
	return id

var used_rects := {}
## The painted area of a model (in its 192 canvas), so skins sit on the plant, not the air.
func _used_rect(path: String) -> Rect2:
	if not used_rects.has(path):
		var r := Rect2(48, 70, 96, 116)
		var tx: Texture2D = load(path)
		if tx != null:
			var img := tx.get_image()
			if img != null:
				if img.is_compressed():
					img.decompress()
				var u := img.get_used_rect()
				if u.size.x > 8:
					var f := 192.0 / img.get_width()
					r = Rect2(Vector2(u.position) * f, Vector2(u.size) * f)
		used_rects[path] = r
	return used_rects[path]

## A recoloured copy of a model (Chrome Thistle, Bone Daisy), made once and kept.
func _paint_recoloured(path: String, kind: String) -> CanvasTexture:
	var key := path + "#" + kind
	if not paint_tex.has(key):
		var ct: CanvasTexture = null
		var tx: Texture2D = load(path) if ResourceLoader.exists(path) else null
		if tx != null and tx.get_image() != null:
			var img := WardT.recolour(tx.get_image(), kind)
			img.generate_mipmaps()
			ct = CanvasTexture.new()
			ct.diffuse_texture = ImageTexture.create_from_image(img)
			ct.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		paint_tex[key] = ct
	return paint_tex[key]

func _draw_plant(base: Vector2, c: Dictionary, sc: float, sway: float) -> void:
	if _draw_sprite(base, c, sc, sway):
		return
	var sp: Dictionary = D.SPECIES[c.species]
	if sp.kind == "flower":
		_draw_flower(base, c, sc, sway)
		return
	var st := GardenT.stage(c)
	var petal: Color = sp.petal
	var heart: Color = sp.heart
	if c.get("graft", "") != "":
		heart = D.SPECIES[c.graft].petal
	var form: String = c.form
	var wild: bool = form == "W"
	var a_form: bool = form.begins_with("A")
	if st >= 1 and a_form:
		petal = petal.lerp(C_CHROME, 0.3)
	elif st >= 1 and not wild:
		petal = petal.lerp(Color("#ffb38a"), 0.2)
	if st == 2 and not wild:
		petal = petal.lerp(Color("#2b1d40") if a_form else C_BLOOD, 0.35)
	var eye := C_EMBER
	var keep_face := face_a
	var keep_rage := rage
	if wild:
		face_a = 1.0
		rage = 1.0  # wild forms roar, always
		petal = petal.lerp(Color("#2a1a33"), 0.65)
		heart = heart.lerp(Color("#2a1a33"), 0.5)
		eye = C_SPECTRE
	petal = _k(petal)
	heart = _k(heart)
	_o = base
	_sw = sway
	_kk = sc * (0.44 if st == 0 else (0.5 if st == 1 else 0.54))
	if st == 0:
		# seedling: small, round, scowling. Never cute.
		# seedling: armed and hunched, no face. Never cute.
		_sw += 0.12
		_stem(104, C_BLADE, false)
		_poly([72, 132, 72 + 16 + snarl * 6, 120, 72, 125], _k(C_BONE))
		_blade(130, -1.0)
		_blade(122, 1.0)
		for i in 5:
			_rpoly([66, 84, 70, 72 - snarl * 4, 74, 84], 70, 96, -60.0 + i * 30.0, _k(C_BONE))
		_circ(70, 96, 15, petal)
		_face(70, 97, 0.85, 1, eye)
		face_a = keep_face
		rage = keep_rage
		return
	if st == 2:
		_aura(C_LILAC if wild else (C_VOID if a_form else C_EMBER), 58 if c.species != "moss" else 100)
	var ws := 1.25 if wild else 1.0   # one oversized weapon
	match c.species:
		"daisy":
			_stem(85)
			_blade(118, -1.0)
			_blade(104, 1.0)
			if st == 2:
				_chain(96)
				_horns(50, 1.4 if wild else 1.0)
			var n := 12
			for i in n:
				var deg := float(i) * 360.0 / n + (0.0 if reduce_motion or sil else sin(t_total * 3.0) * 4.0)
				_rpoly([65, 46, 70, 58 - (58 - 4) * ws, 75, 46], 70, 58, deg, petal if i % 2 == 0 else petal.lerp(C_INK, 0.15))
			_circ(70, 58, 18, _k(Color("#2b1d40")).lerp(heart, 0.2))
			_face(70, 58, 0.95, 2, eye)
		"fern":
			_stem(60)
			for i in 4:
				var y := 136.0 - i * 20.0
				var d := 1.0 if i % 2 == 1 else -1.0
				var w := (1.35 if wild and i == 1 else 1.0)
				_poly([70, y, 70 + d * 30 * w, y - 4 * w, 70 + d * 40 * w, y - 28 * w, 70 + d * 34 * w, y - 24 * w, 70 + d * 32 * w, y - 29 * w, 70 + d * 26 * w, y - 24 * w, 70 + d * 23 * w, y - 28 * w, 70 + d * 17 * w, y - 22 * w, 70 + d * 6, y - 8], petal)
			# the whip curl, with a face in its eye
			var pts := PackedVector2Array()
			for i in 16:
				var a := PI * 0.5 + float(i) / 15.0 * PI * 1.6
				pts.append(_P(84 + cos(a) * 16 * ws, 52 - sin(a) * 16 * ws))
			cv.draw_polyline(pts, C_INK, maxf(2.0, 10.0 * _kk))
			cv.draw_polyline(pts, petal, maxf(1.5, 6.0 * _kk))
			if st == 2:
				_chain(110)
				_horns(36, 1.4 if wild else 1.0)
				_armour(88)
			_circ(84, 52, 11 * ws, heart.darkened(0.3))
			_face(84, 52, 0.6 * ws, 2, eye)
		"thistle":
			_stem(60)
			_blade(132, -1.0)
			_blade(126, 1.0)
			_poly([48, 108, 52, 82, 88, 82, 92, 108, 70, 114], _k(C_BLADE))
			for r in [[56, 90], [70, 88], [84, 90], [58, 104], [82, 104]]:
				_rivet(r[0], r[1])
			if st == 2:
				_horns(48, 1.4 if wild else 1.0)
			var spikes := 14
			for i in spikes:
				var deg := float(i) * 360.0 / spikes + (0.0 if reduce_motion or sil else t_total * 20.0 * (1.0 if st == 2 else 0.0))
				var reach := 14.0 if not (wild and i < 4) else 2.0
				_rpoly([70, 58, 64, reach, 76, reach], 70, 58, deg, petal)
			_circ(70, 58, 22 * ws, _k(C_BLADE))
			_face(70, 58, 1.05 * ws, 2, eye)
		"rose":
			_stem(70)
			_blade(126, -1.0)
			_poly([72, 120, 98, 118, 94, 126, 104, 130, 94, 134], _k(C_BLADE))
			if st == 2:
				_horns(30, 1.4 if wild else 1.0)
				_chain(108)
			_poly([52, 84, 88, 84, 88, 93, 52, 93], C_INK, false)
			for x in [58.0, 66.0, 74.0, 82.0]:
				_rivet(x, 88.5)
			var gape := 4.0 + snarl * 8.0
			var j := ws
			# the jaw: two petal lips lined with thorn fangs
			var upper: Array = []
			for i in 11:
				var t := float(i) / 10.0
				upper.append_array([70 + (t - 0.5) * 72 * j, 58 - gape / 2 - sin(t * PI) * 50 * j])
			var lower: Array = []
			for i in 11:
				var t := float(i) / 10.0
				lower.append_array([70 + (t - 0.5) * 68 * j, 62 + gape / 2 + sin(t * PI) * 26 * j])
			_poly(lower, petal.lerp(Color("#ffd6dd"), 0.25))
			for i in 7:
				var x := 70 + (float(i) / 6.0 - 0.5) * 56 * j
				_poly([x - 4, 62 + gape / 2, x + 4, 62 + gape / 2, x, 54 + gape / 2], _k(C_BONE))
			_poly(upper, petal)
			for i in 8:
				var x := 70 + (float(i) / 7.0 - 0.5) * 62 * j
				_poly([x - 4, 58 - gape / 2, x + 4, 58 - gape / 2, x, 67 - gape / 2], _k(C_BONE))
			_face(70, 33 * j + 58 * (1 - j) - 3, 1.0, 0, eye)
		"moss":
			_poly([8, 146, 132, 146, 120, 154, 20, 154], _k(C_SOIL2), false)
			var body: Array = []
			for i in 13:
				var t := float(i) / 12.0
				var a := PI + t * PI
				body.append_array([70 + cos(a) * 50, 146 + sin(a) * 74])
			_poly(body, petal.lerp(_k(C_BLADE), 0.4))
			for s in [[44, 110, 9], [96, 104, 8], [62, 132, 7], [88, 132, 6]]:
				_circ(s[0], s[1], s[2], heart, false)
			_circ(18 - (6 if wild else 0), 122, 13 * (1.5 if wild else 1.0), heart)
			_circ(122, 120, 13, heart)
			for r in [[30, 118], [110, 116]]:
				_rivet(r[0], r[1])
			# spiked crown
			for i in 5:
				var x := 48.0 + i * 11.0
				var h := 22.0 if i == 2 else 14.0
				_poly([x - 5, 76, x, 76 - h * (1.5 if st == 2 else 1.0), x + 5, 76], _k(C_CHROME))
			if st == 2:
				_horns(80, 1.4 if wild else 1.0)
			_face(70, 100, 1.2, 2, eye)
		"nightshade":
			var arch := PackedVector2Array()
			for i in 13:
				var t := float(i) / 12.0
				arch.append(_P(24 + t * 92, 46 - sin(t * PI) * 22))
			cv.draw_line(_P(70, 150), _P(70, 30), _k(C_BLADE), maxf(2.0, 6.0 * _kk))
			cv.draw_polyline(arch, _k(C_BLADE), maxf(2.0, 6.0 * _kk))
			_poly([72, 128, 80, 121, 72, 123], _k(C_BONE))
			_poly([68, 110, 60, 103, 68, 105], _k(C_BONE))
			if st == 2:
				_chain(126)
				_horns(18, 1.4 if wild else 1.0)
			var bells := [[24.0, 50.0, 1.0], [116.0, 50.0, 1.0], [70.0, 30.0, 1.0]]
			if wild:
				bells[0][2] = 1.4
			for b in bells:
				var x: float = b[0]
				var y: float = b[1]
				var s: float = b[2]
				var swing := 0.0 if reduce_motion or sil else sin(t_total * 2.5 + x) * 3.0
				x += swing
				_poly([x - 16 * s, y + 40 * s, x - 15 * s, y + 18 * s, x - 8 * s, y + 6 * s, x, y + 4 * s, x + 8 * s, y + 6 * s, x + 15 * s, y + 18 * s, x + 16 * s, y + 40 * s, x + 21 * s, y + 46 * s, x - 21 * s, y + 46 * s], petal)
				for i in 4:
					_poly([x + (-14 + i * 8) * s, y + 46 * s, x + (-11 + i * 8) * s, y + (53 + snarl * 3) * s, x + (-8 + i * 8) * s, y + 46 * s], _k(C_BONE))
				if not sil and face_a > 0.01:
					for d in [-1.0, 1.0]:
						cv.draw_colored_polygon(_pts([x + d * 9 * s, y + 26 * s, x + d * 2 * s, y + 29 * s, x + d * 8 * s, y + 31 * s]), Color(C_SPECTRE if wild else C_EMBER, face_a))
	# scars become rivets, armour on the stem
	for i in mini(c.get("scars", 0), 3):
		_rivet(74, 140 - i * 12)
	if frosted and not sil:
		_corpse_paint(70, 58 if c.species != "moss" else 100, 1.0)
	face_a = keep_face
	rage = keep_rage

func _corpse_paint(cx: float, cy: float, s: float) -> void:
	for d in [-1.0, 1.0]:
		cv.draw_line(_P(cx + d * 7 * s, cy - 14 * s), _P(cx + d * 7 * s, cy + 10 * s), Color("#f4f6fb"), maxf(1.5, 3.0 * _kk))
	cv.draw_line(_P(cx - 10 * s, cy - 12 * s), _P(cx + 10 * s, cy - 12 * s), Color("#f4f6fb"), maxf(1.5, 2.0 * _kk))

## Flowers are stage gear disguised as flowers (look thread, flower-look.md).
func _draw_flower(base: Vector2, c: Dictionary, sc: float, sway: float) -> void:
	var sp: Dictionary = D.SPECIES[c.species]
	var petal: Color = _k(sp.petal)
	var heart: Color = _k(sp.heart)
	var stem := _k(Color("#5d8c4f"))
	var bloom: bool = c.form == "BL"
	var silenced: bool = bloom and c.get("touched", false)
	if silenced:
		petal = petal.lerp(C_INK_SOFT, 0.4)
		heart = heart.lerp(C_INK_SOFT, 0.4)
	var hgt := (18.0 if not bloom else 30.0) * sc
	var top := base + Vector2(sin(sway) * hgt, -hgt)
	cv.draw_line(base, top, stem, 3.0 * sc)
	for dir in [-1.0, 1.0]:
		var lp := base.lerp(top, 0.3)
		cv.draw_colored_polygon(PackedVector2Array([lp, lp + Vector2(dir * 12, -10) * sc, lp + Vector2(dir * 4, 2) * sc]), stem)
	# thorned stems: they don't fight, but they're not soft either
	for i in 3:
		var tp := base.lerp(top, 0.2 + i * 0.22)
		var d := 1.0 if i % 2 == 0 else -1.0
		cv.draw_colored_polygon(PackedVector2Array([tp, tp + Vector2(d * 6, -4) * sc, tp + Vector2(0, -3) * sc]), _k(Color("#efe3d3")))
	if not bloom:
		var dk := petal.lerp(C_INK, 0.3)
		cv.draw_circle(top, 5.5 * sc, dk)
		cv.draw_colored_polygon(PackedVector2Array([top + Vector2(-5, -1) * sc, top + Vector2(0, -13) * sc, top + Vector2(5, -1) * sc]), dk)
		cv.draw_polyline(PackedVector2Array([top + Vector2(-5, 0) * sc, top + Vector2(0, -13) * sc, top + Vector2(5, 0) * sc]), C_INK, 1.5)
		# a spiked bud
		for d in [-1.0, 1.0]:
			for k in 2:
				var sp0 := top + Vector2(d * 5.0, -2.0 - k * 5.0) * sc
				cv.draw_colored_polygon(PackedVector2Array([sp0, sp0 + Vector2(d * 5.0, -1.5) * sc, sp0 + Vector2(0, -3.0) * sc]), _k(Color("#efe3d3")))
		if not sil:
			# and a scowl (faces on, Nero 14:03)
			for d in [-1.0, 1.0]:
				cv.draw_colored_polygon(PackedVector2Array([top + Vector2(d * 4.2, -2.5) * sc, top + Vector2(d * 1.0, -1.0) * sc, top + Vector2(d * 3.8, -0.2) * sc]), C_EMBER)
				cv.draw_line(top + Vector2(d * 5, -5) * sc, top + Vector2(d * 1.2, -2.6) * sc, C_INK, maxf(1.0, 1.4 * sc))
			cv.draw_colored_polygon(PackedVector2Array([top + Vector2(-1.2, 2) * sc, top + Vector2(1.2, 2) * sc, top + Vector2(0, 4.5) * sc]), Color("#efe3d3"))
		return
	var fold := 0.6 if silenced else 1.0
	var pulse := 1.0 if (silenced or reduce_motion or sil) else 1.0 + 0.04 * maxf(0.0, sin(t_total * 4.2))
	var R := 15.0 * sc * fold * pulse
	match c.species:
		"amp_lily":
			for i in 6:
				var a := float(i) / 6.0 * TAU + (0.3 if silenced else 0.0)
				var tip := top + Vector2.from_angle(a) * R * 1.3
				var l := top + Vector2.from_angle(a - 0.35) * R * 0.5
				var r := top + Vector2.from_angle(a + 0.35) * R * 0.5
				cv.draw_colored_polygon(PackedVector2Array([l, tip, r]), petal)
				cv.draw_polyline(PackedVector2Array([l, tip, r]), C_INK, 1.5)
				cv.draw_line(top, tip, _k(C_LILAC), 1.0)
			cv.draw_circle(top, R * 0.55, C_INK)
			cv.draw_arc(top, R * 0.42, 0, TAU, 16, _k(Color("#3a2a4a")), 1.5)
			cv.draw_circle(top, R * 0.16 * (1.08 if pulse > 1.0 else 1.0), _k(Color("#f1d6ff")))
		"riot_poppy":
			for i in 4:
				var a := float(i) / 4.0 * TAU + PI / 4
				var pts := PackedVector2Array([top])
				for k in 7:
					var aa := a - 0.7 + k * 0.233
					var rr := R * (1.25 if k % 2 == 0 else 1.0)
					pts.append(top + Vector2.from_angle(aa) * rr)
				cv.draw_colored_polygon(pts, petal if i % 2 == 0 else petal.lerp(_k(C_EMBER), 0.45))
				cv.draw_polyline(pts, C_INK, 1.2)
			cv.draw_circle(top, R * 0.38, C_INK)
			for k in 8:
				cv.draw_circle(top + Vector2.from_angle(k * TAU / 8) * R * 0.38, 1.8 * sc, _k(Color("#c9c4e8")))
		"hush_tulip":
			var cup := PackedVector2Array([top + Vector2(-R * 0.8, -R * 0.2), top + Vector2(-R * 0.55, -R * 1.1), top + Vector2(-R * 0.15, -R * 0.6), top + Vector2(0, -R * 1.2), top + Vector2(R * 0.15, -R * 0.6), top + Vector2(R * 0.55, -R * 1.1), top + Vector2(R * 0.8, -R * 0.2), top + Vector2(0, R * 0.5)])
			cv.draw_colored_polygon(cup, petal)
			cv.draw_polyline(cup + PackedVector2Array([cup[0]]), _k(Color("#c9c4e8")), 1.5)
			var vs := 0.0 if (reduce_motion or sil) else sin(t_total * 2.1) * 3.0
			var side := 1.0 if silenced else 0.0
			var veil := PackedVector2Array([top + Vector2(-R * 0.85, -R * 0.3), top + Vector2(R * 0.85, -R * 0.3), top + Vector2(R * 1.0 + vs + side * 12, R * 1.6), top + Vector2(-R * 1.0 + vs + side * 12, R * 1.6)])
			cv.draw_colored_polygon(veil, Color(_k(Color("#f1d6ff")), 0.45))
			for k in 6:
				cv.draw_circle(veil[3].lerp(veil[2], k / 5.0), 1.3 * sc, C_INK)
		"ballad_iris":
			for i in 3:
				var a := -PI / 2 + (i - 1) * 0.55
				var bend := 0.8 if silenced else 0.0
				var tip := top + Vector2.from_angle(a + bend) * R * 1.4
				var l := top + Vector2.from_angle(a - 0.25) * R * 0.4
				var r := top + Vector2.from_angle(a + 0.25) * R * 0.4
				cv.draw_colored_polygon(PackedVector2Array([l, tip, r]), petal)
				cv.draw_polyline(PackedVector2Array([l, tip, r]), C_INK, 1.2)
				if not silenced:
					var fl := 0.0 if (reduce_motion or sil) else sin(t_total * 6.0 + i) * 1.5
					cv.draw_colored_polygon(PackedVector2Array([tip + Vector2(-2.5, 0), tip + Vector2(fl, -8 * sc), tip + Vector2(2.5, 0)]), _k(C_EMBER))
			for i in 3:
				var a := PI / 2 + (i - 1) * 0.9
				var p0 := top + Vector2.from_angle(a) * R * 1.1
				var pick := PackedVector2Array([top + Vector2.from_angle(a - 0.5) * R * 0.3, p0, top + Vector2.from_angle(a + 0.5) * R * 0.3])
				cv.draw_colored_polygon(pick, petal.lerp(_k(Color("#e9dcf2")), 0.4))
				cv.draw_line(top, p0, _k(Color("#ffb38a")), 2.0)
			cv.draw_circle(top, R * 0.2, heart)
		"requiem_orchid":
			var arch := PackedVector2Array()
			for k in 11:
				var a := PI + k * PI / 10.0
				arch.append(top + Vector2(cos(a) * R * 1.2, sin(a) * R * 1.4 - R * 0.2))
			arch.append(top + Vector2(R * 1.2, R * 0.3))
			arch.append(top + Vector2(-R * 1.2, R * 0.3))
			if not sil and not silenced:
				cv.draw_circle(top + Vector2(0, -R * 0.4), R * 1.3, Color(C_VOID, 0.18))
			cv.draw_colored_polygon(arch, petal)
			cv.draw_polyline(arch + PackedVector2Array([arch[0]]), C_INK, 1.5)
			cv.draw_line(top + Vector2(0, -R * 1.5), top + Vector2(0, R * 0.2), heart, 1.2)
			if silenced:
				cv.draw_colored_polygon(PackedVector2Array([top + Vector2(-R, -R * 0.2), top + Vector2(0, -R * 0.9), top + Vector2(R, -R * 0.2), top + Vector2(0, R * 0.6)]), petal.lerp(C_INK_SOFT, 0.3))
			else:
				var nod := 0.0 if (reduce_motion or sil) else maxf(0.0, sin(t_total * 2.1)) * 2.0
				var sk := top + Vector2(0, R * 0.35 + nod)
				cv.draw_circle(sk, R * 0.42, _k(Color("#efe3d3")))
				cv.draw_circle(sk + Vector2(-R * 0.16, -R * 0.05), R * 0.1, C_INK)
				cv.draw_circle(sk + Vector2(R * 0.16, -R * 0.05), R * 0.1, C_INK)
				for dir in [-1.0, 1.0]:
					cv.draw_arc(sk + Vector2(dir * R * 0.45, -R * 0.3), R * 0.2, PI, TAU, 6, _k(Color("#efe3d3")), 2.0)
	if silenced:
		var m := base.lerp(top, 0.55)
		cv.draw_line(m + Vector2(-6, -6), m + Vector2(6, 6), C_INK, 2.5)
		cv.draw_line(m + Vector2(6, -6), m + Vector2(-6, 6), C_INK, 2.5)

func _draw_telegraph() -> void:
	# tonight's fights: a red bolt from winner to loser (cached: the Neighbours move first at night)
	for e in tonight_fights:
		var a := PLOT + Vector2(e.a) * CELL + Vector2(CELL, CELL) / 2
		var b: Vector2
		if e.has("border"):
			b = (PLOT + Vector2(CELL * D.SIZE + 12 + CELL * 0.31, CELL * e.bi + CELL / 2)) if e.border == "grimgor" else (PLOT + Vector2(CELL * e.bi + CELL / 2, -12 - CELL * 0.31))
		else:
			b = PLOT + Vector2(e.b) * CELL + Vector2(CELL, CELL) / 2
		var col := Color("#ffffff", 0.6) if e.winner == -1 else (C_BLOOD if e.diff >= 3 else Color("#ff7a59"))
		var from := a if e.winner != 1 else b
		var to := b if e.winner != 1 else a
		var mid := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * 6
		cv.draw_polyline(PackedVector2Array([from.lerp(to, 0.25), mid, from.lerp(to, 0.75)]), col, 3.0)
		for side_k in ["ta", "tb"]:
			var m: int = e.get(side_k, 0)
			if m != 0:
				var at_p: Vector2 = a if side_k == "ta" else b
				cv.draw_string(rocker, at_p.lerp(a.lerp(b, 0.5), 0.5) + Vector2(-10, -6), "+1" if m > 0 else "-1", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ffd6a0") if m > 0 else Color("#cfc6d8"))
		if e.winner != -1:
			var dirv := (to - from).normalized()
			var tip := from.lerp(to, 0.75)
			cv.draw_colored_polygon(PackedVector2Array([tip, tip - dirv * 9 + dirv.orthogonal() * 6, tip - dirv * 9 - dirv.orthogonal() * 6]), col)

func _draw_hover() -> void:
	if not D.GESTURES.has(gesture):
		return
	if hover.x < 0 or not anim_queue.is_empty():
		return
	var ok := g.can_do(gesture, hover, seed_species) == ""
	for q in g.ripple_squares(gesture, hover):
		var r := Rect2(PLOT + Vector2(q) * CELL, Vector2(CELL, CELL)).grow(-4)
		var c := g.at(q)
		var shielded: bool = q != hover and g.sheltered(q)
		var col := Color("#cfc6d8") if shielded else C_BLOOD
		if not shielded:
			var pulse := 0.5 + 0.5 * sin(t_total * TAU / 0.6)
			cv.draw_rect(r, Color(C_LILAC, 0.18 + 0.17 * pulse))
		var dash := 8.0
		for side_i in 4:
			var p0: Vector2 = [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)][side_i]
			var p1: Vector2 = [r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y), r.position][side_i]
			var L := p0.distance_to(p1)
			var k := 0.0
			while k < L:
				cv.draw_line(p0.lerp(p1, k / L), p0.lerp(p1, minf(k + dash, L) / L), col, 2.0)
				k += dash * 2
		if c.type == "plant" and not shielded and not (gesture == "baptise" and q == hover):
			cv.draw_rect(Rect2(r.position + Vector2(2, r.size.y - 34), Vector2(66, 30)), Color(C_INK, 0.75))
			cv.draw_string(body, r.position + Vector2(6, r.size.y - 20), "%d -> 0" % c.still, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd6dd"))
			cv.draw_string(body, r.position + Vector2(6, r.size.y - 7), "+1 Fury", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffb38a"))
	var hr := Rect2(PLOT + Vector2(hover) * CELL, Vector2(CELL, CELL)).grow(-2)
	cv.draw_rect(hr, Color(1, 1, 1, 0.9) if ok else Color(0.2, 0.2, 0.2, 0.5), false, 3.0)

func _draw_fx() -> void:
	for p in fx:
		if p.get("delay", 0.0) > 0:
			continue
		var k: float = p.life / p.max
		var col: Color = p.col
		match p.kind:
			"word":
				var tx: String = p.text
				var ww: float = body.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				var a := minf(1.0, k * 2.0)
				cv.draw_rect(Rect2(p.pos - Vector2(ww / 2 + 4, 11), Vector2(ww + 8, 15)), Color(C_INK, 0.75 * a))
				cv.draw_string(body, p.pos - Vector2(ww / 2, 0), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(col, a))
			"spark":
				cv.draw_line(p.pos, p.pos - p.vel * 0.03, Color(col, k), 2.0)
			"ember":
				cv.draw_circle(p.pos, p.size * 1.8, Color(col, k * 0.25))
				cv.draw_circle(p.pos, p.size, Color(col, k))
			"shard":
				var rot: float = p.get("rot", 0.0) + (1.0 - k) * 8.0
				var s: float = p.size * 1.6
				cv.draw_colored_polygon(PackedVector2Array([p.pos + Vector2.from_angle(rot) * s, p.pos + Vector2.from_angle(rot + 2.4) * s * 0.6, p.pos + Vector2.from_angle(rot + 3.9) * s * 0.7]), Color(col, k))
			"smoke":
				cv.draw_circle(p.pos, p.size * (2.0 - k), Color(col, col.a * k))
			"ring":
				cv.draw_arc(p.pos, p.size * (1.4 - k * 0.6), 0, TAU, 40, Color(col, k), 3.0)
			"firering":
				for i in 12:
					var a := float(i) / 12 * TAU
					var rr: float = p.size * (1.3 - k * 0.5)
					var base: Vector2 = p.pos + Vector2.from_angle(a) * rr
					if k < 0.05:
						continue
					cv.draw_colored_polygon(PackedVector2Array([base + Vector2(-4, 0), base + Vector2(0, -14 * k), base + Vector2(4, 0)]), Color(C_EMBER, k))
			"meteor":
				for i in 6:
					cv.draw_circle(p.pos - p.vel.normalized() * i * 10, p.size * (1.0 - i * 0.14), Color(C_EMBER, 0.9 - i * 0.14))
			"slash":
				cv.draw_line(p.pos + Vector2(-p.size, p.size * 0.6), p.pos + Vector2(p.size, -p.size * 0.6), Color(col, k), 6.0 * k + 1)
			"rune":
				cv.draw_string(metal, p.pos, "x", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(col, k))
			"snow":
				cv.draw_circle(p.pos, p.size, Color(1, 1, 1, minf(1.0, k * 2.0)))
			"lightning":
				var rng := RandomNumberGenerator.new()
				rng.seed = p.seed
				var pts := PackedVector2Array()
				var x: float = p.pos.x
				var y := 0.0
				while y < p.pos.y + 40:
					pts.append(Vector2(x, y))
					y += rng.randf_range(18, 40)
					x += rng.randf_range(-26, 26)
				cv.draw_polyline(pts, Color(C_VOID, k * 0.6), 9.0)
				cv.draw_polyline(pts, Color(1, 1, 1, k), 3.0)
			_:
				FxJ.draw_particle(cv, p, k)  # petal, drop, glint, soul, homing, dust, shock, note

var paint_tex := {}

## A painted asset (cut-in bust or concept sheet) with linear filtering, whatever the node's filter.
func _paint(path: String) -> CanvasTexture:
	if not paint_tex.has(path):
		var ct: CanvasTexture = null
		if ResourceLoader.exists(path):
			ct = CanvasTexture.new()
			ct.diffuse_texture = load(path)
			ct.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		paint_tex[path] = ct
	return paint_tex[path]

## The painted bust of a species (Fury variant for final and wild forms, when there is one).
func bust_for(species: String, form: String) -> CanvasTexture:
	if form in ["AF", "BF", "W"]:
		var f := _paint("res://assets/cutins/bust_%s_fury.webp" % species)
		if f != null:
			return f
	return _paint("res://assets/cutins/bust_%s.webp" % species)

## Evolution cut-in (look spec "Painted cut-ins"): a slanted band slides in on the right two
## thirds with the painted bust of the new form; void for A, flame for B, Spectre-edged black for wild.
func _draw_cutin_band(ev: Dictionary, t: float, a: float) -> void:
	var tin := clampf((t - 0.55) / 0.12, 0, 1)
	var ease_in := 1.0 - pow(1.0 - tin, 3)
	var dx := (1.0 - ease_in) * 900.0
	var y0 := 205.0 if not portrait else 300.0
	var y1 := 585.0 if not portrait else 680.0
	var sl := (y1 - y0) * tan(deg_to_rad(15))
	var x0 := (470.0 if not portrait else -40.0) + dx
	var form: String = ev.form
	var c1 := Color("#7b3fe4")
	var c2 := Color("#2b1d40")
	if form == "W":
		c1 = Color("#1d1024")
		c2 = Color("#0f0814")
	elif form.begins_with("B") and form != "BL":
		c1 = Color("#c2243b")
		c2 = Color("#ff9a3c")
	elif form == "BL":
		c1 = Color("#c9a6dc")
		c2 = Color("#5a4466")
	var pts := PackedVector2Array([Vector2(x0 + sl, y0), Vector2(1300 + dx, y0), Vector2(1300 + dx - sl, y1), Vector2(x0, y1)])
	cv.draw_polygon(pts, PackedColorArray([Color(c1, a), Color(c2, a), Color(c2, a), Color(c1, a)]))
	var edge := C_SPECTRE if form == "W" else Color("#f1d6ff")
	cv.draw_line(pts[0], pts[3], Color(edge, a), 4.0)
	cv.draw_line(pts[0], pts[1], Color(C_INK, a), 3.0)
	cv.draw_line(pts[3], pts[2], Color(C_INK, a), 3.0)
	var bust := bust_for(ev.species, form)
	if bust != null:
		var w := 760.0
		var h := w * 360.0 / 640.0
		var pos := Vector2((520.0 if not portrait else -20.0) + dx, (y0 + y1) / 2.0 - h / 2.0 + 10.0)
		var pulse := 1.0 + (0.0 if reduce_motion else maxf(0.0, 0.06 - (t - 0.67) * 0.2))
		var r := Rect2(pos - Vector2(w, h) * (pulse - 1.0) / 2.0, Vector2(w, h) * pulse)
		cv.draw_texture_rect(bust, r, false, Color(1, 1, 1, a))

func _draw_evolution(ev: Dictionary, t: float) -> void:
	var dim := clampf(t / 0.3, 0, 1) * (1.0 - clampf((t - 2.2) / 0.4, 0, 1))
	cv.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.03, 0.12, 0.92 * dim))
	var painted := bust_for(ev.species, ev.form) != null
	if t >= 0.55 and painted:
		_draw_cutin_band(ev, t, dim)
	var center := Vector2(300, 470) if (painted and t >= 0.55) else Vector2(640, 430)
	var ecx := size.x / 2.0
	if portrait:
		center = Vector2(ecx, 1000)
	var fake := {"species": ev.species, "form": ev.form, "scars": 1, "still": 0}
	var before_form: String = "S" if ev.form.length() == 1 else ev.form.substr(0, 1)
	var before := {"species": ev.species, "form": before_form, "scars": 0}
	var grow := clampf((t - 0.55) / 0.5, 0, 1)
	if t < 0.55:
		var quiver := 0.0 if reduce_motion else sin(t * 70.0) * 0.08 * (t / 0.55)
		_draw_plant(center, before, 2.4, quiver)
	else:
		_draw_plant(center, fake, 2.4 + (1.0 - grow) * 1.2, 0.0)
	if t > 0.6:
		var a := clampf((t - 0.6) / 0.25, 0, 1) * dim
		var title: String = ev.name
		var fs := 58 if not portrait else 40
		var w := metal.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		cv.draw_string(metal, Vector2(ecx - w / 2, 150), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#f1d6ff", a))
		var sub := "common %s · %s%s" % [D.SPECIES[ev.species].common, D.SPECIES[ev.species].genre.to_lower(), "   ·   WILD FORM" if ev.get("wild", false) else ""]
		var w2 := body.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		cv.draw_string(body, Vector2(ecx - w2 / 2, 182), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#e9dcf2", a))
		if ev.first:
			var nf := "NEW FORM PRESSED INTO THE HERBARIUM"
			var w3 := rocker.get_string_size(nf, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			cv.draw_string(rocker, Vector2(ecx - w3 / 2, 622 if not portrait else 1090), nf, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(C_EMBER, a))
		if ev.has("seed"):
			var sd := "+1 seed in your bag: %s" % D.seed_label(ev.seed)
			var w4 := body.get_string_size(sd, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			cv.draw_string(body, Vector2(ecx - w4 / 2, 648 if not portrait else 1116), sd, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(C_MINT, a))
		var hint := "click to continue"
		cv.draw_string(body, Vector2(ecx - 40, 672 if not portrait else 1140), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#cbb8d6", a * 0.8))
	# v0.9.2: the first time, the full painted sheet takes the stage and stays until you click
	if ev.first and not ghost and t >= 1.4:
		var sheet := _paint("res://assets/concept/sheet_%s.webp" % ev.species)
		if sheet:
			var sa := clampf((t - 1.4) / 0.5, 0, 1) * dim
			var sr := Rect2(20, 230, size.x - 40, (size.x - 40) / 1.5) if portrait else Rect2(560, 205, 600, 400)
			cv.draw_rect(sr.grow(6), Color(C_INK, sa))
			cv.draw_texture_rect(sheet, sr, false, Color(1, 1, 1, sa))
			cv.draw_rect(sr.grow(6), Color(C_EMBER, sa), false, 3.0)
			if t >= 2.1:
				var pulse := 1.0 if reduce_motion else 0.7 + 0.3 * sin(t_total * 4.0)
				cv.draw_string(rocker, Vector2(sr.position.x, sr.end.y + 34), "Click or Space when you've had your look.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f1d6ff", sa * pulse))
