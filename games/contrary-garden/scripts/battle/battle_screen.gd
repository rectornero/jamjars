extends Control
## The Card Run as a grid auto-battle (Nero 10 Dec 11:22-11:32). Rules: battle_rules.gd.
## Drawn on a 720 x 1280 portrait canvas, scaled to fit (letterboxed on a landscape PC).

const D := preload("res://scripts/data.gd")
const DeckB := preload("res://scripts/ui/deck_builder.gd")
const B := preload("res://scripts/battle/battle_rules.gd")

const VW := 720.0
const VH := 1280.0
# Fitted to the art desk's battle board (assets/battle/board_portrait.png, drawn 60 px up).
const CELL := 110.0
const GX := 91.0
const RIVAL_Y := 126.0
const YOU_Y := 664.0
const HAND_Y := 1066.0
const BOARD_UP := 60.0
var TICK := 0.55   # seconds per fight tick; the garden war fights slower (Nero 18:33: show the struggle)
const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const MINT := Color("#bfe3c8")
const GOLD := Color("#ffd36b")
const BLOOD := Color("#c2243b")
## UX audit P2 (Nero 17 Dec 19:18): whose plant is whose must not rest on green vs red, which
## merge for red-green colour-blind players. Yours = cool sky, rival = warm red (blue vs red stays
## apart in every common colour-blindness), and every side cue also has a SHAPE: rival bars are
## hatched, won pips carry a tick and lost pips a cross. SIDE_CUES false = the 0.18.36 look.
const YOU_COL := Color("#6cd4ff")
const RIVAL_COL := Color("#ff5a4a")
static var SIDE_CUES := true
const LILAC := Color("#c9a6dc")
const WATER := Color("#7fc8ff")
const TYPE_COL := D.BAND_COL

## The line each plant belts out in its ultimate (blunt metal lyrics; the music does the sugar).
const ULT_LINE := {
	"daisy": "RISE! THE DAWN DEVOURS YOU!",
	"fern": "SLOWLY, SLOWLY, ALL WILL KNEEL!",
	"thistle": "THORNS OF WAR! NO RETREAT!",
	"rose": "ENCORE! YOUR BLOOD, MY STAGE!",
	"moss": "THE FLOOR REMEMBERS EVERY BODY!",
	"nightshade": "NIGHT FALLS ON YOUR HOUSE!",
	"pitcher": "INTO THE PIT! INTO ME!",
	"dandelion": "A THOUSAND SEEDS! A THOUSAND WARS!",
	"flytrap": "TAKE OFF THE MASK! SEE THE TEETH!",
	"snowdrop": "THE LAST DANCE IS ON THIN ICE!",
	"cactus": "COME AT ME! ALL OF YOU! NOW!",
	"sunflower": "THE SUN BURNS FOR MY KIN!",
	"strangler_fig": "HOLD STILL! THE ROOTS DECIDE!",
	"burdock": "HIT ME AGAIN! I DARE YOU!",
	"clover": "ALL OF US! LOUDER! NOW!",
	"bindweed": "NO SONG FOR YOU TONIGHT!",
}

var m
var R
var k := 1.0
var off := Vector2.ZERO
var phase := "pick"          # pick, plant, rival, fight, round, over
var sel := -1
var pend := Vector2i(-1, -1)    # the square a plant is previewed on (tap again to plant it)
var info := ""
var rival_id := "grimgor"
var arch := "epic"
var t_phase := 0.0
var tex := {}
# fight replay
var units := {}              # uid -> {side, pos, sp, sp2, stage, hp, max, dead, lunge, flash, dir}
var events: Array = []
var ev_i := 0
var clock := 0.0
var cut := {}                # the ultimate cutscene playing: {sp, name, t}
var cut_seen := {}
var banner := {}             # {text, col, t}
var ogc := {}                # the Overgod cinematic (Nero 22:52 "super duper awesome cool")
const OGC_LEN := 7.2
# juice
var fx: Array = []
var bits: Array = []
var insp: Array = []          # Nero 13:11: a board plant being inspected [side, pos]
var acts: Array = []  # painted spell actors on the board (Nero 12:52)
var floaters: Array = []
var kick_fx: Array = []   # giants take room: plants flying back to the hand
var aims: Array = []          # telegraph: who is about to hit whom (0.45 s line before the prop lands)
var recap := {}               # this round's numbers for the end-of-round card
var SPEED_R := Rect2(VW - 214, 1202, 92, 70)
var SKIP_R := Rect2(VW - 114, 1202, 96, 70)
## Water vial (Nero 10:45-10:46: water is core, wobbling liquid in a container, vertical on the right).
var water_shown := -1.0          # eased level the vial shows
var slosh := 0.0                 # wobble energy: kicks on every change
var water_shown_r := -1.0        # the rival's vial (mirrored on the left)
var slosh_r := 0.0
var rain_fill := 0.0             # >0 while the round's refill rains into the vials
var vial_shake := 0.0            # dry rattle when a card costs more than you have
var drips: Array = []            # drops flying from the vial to a played card's square
## Card activations (Nero 10:45 "various card activation effects"): the card flies to its square,
## then a per-kind effect plays before the old particles.
var casts: Array = []
var shows: Array = []         # Nero 11:39: a played card stays full screen a moment, then burns {id, t}
const SHOW_HOLD := 0.55
const SHOW_BURN := 0.6
var shake := 0.0
var freeze := 0.0      # hit-stop seconds left
var cflash := {}       # {col, t, dark, at}: the screen flash of a card's impact
var flash := 0.0
var rival_new: Array = []    # squares the rival just planted (pop in)
var sfx := {}
var reward := 0
## B-SIDES pacing option (card 17 Dec, waiting on Nero): a win with a band also gives the next B-Sides card
## of that band you don't own (earned, set order, no chance). Off until Nero picks it.
static var BSIDES_WIN_GIFT := false
var gift_card := ""
## Skulled One gardeners (Nero 12:17 idea 12): rival busts with won/lost faces, and your own gardener
## built from the art desk's parts kit (outfit, skull, hat, tool), saved as save.gardener.
const RIVAL_ART := {"grimgor": "grimgor", "vex": "sister_vex", "kettlebrand": "kettlebrand", "mildew": "mother_mildew"}
const PARTS := {"outfit": 4, "skull": 3, "hat": 4, "tool": 3}
const PART_NAMES := {"outfit": ["Leather Jacket", "Overalls", "Lace Choir Robe", "Rose Breastplate"],
	"skull": ["Ember Eyes", "Goat Skull", "Fanged, Nose Ring"],
	"hat": ["Straw Hat and Rose", "Thorn Iron Crown", "Toadstool Cap", "Daisy Crown"],
	"tool": ["Thorn Shears", "Skull Pitchfork", "Horned Watering Can"]}
var wardrobe := false
## Story mode hooks (story thread, scripts/story/): set `story` before open().
## story = {rival, arch?, rival_deck?, hand?, no_mulch?}. With arch set the band pick is skipped.
## match_over fires when a match ends; in story mode close() and PLAY AGAIN go back to m.show_story().
signal match_over(info: Dictionary)
## Lane clash beats for the story (design/story-lane-clash.md): "turn_1".."turn_4", "rival_combo_ready",
## "combo" (the rival lands its payoff), "your_combo", "fight" (SHOWDOWN! pressed).
signal battle_event(name: String)
var story := {}
var tally := {}
## Friend battles by code (Nero 12:17 idea 13): your code carries your band, gardener and Headliner.
## A friend pastes it and fights a bot that plays your band with your look. Offline, no server.
var friend := {}             # {arch, g:{outfit,skull,hat,tool}, hl:{sp,big}} while a friend's code is loaded
var friends_open := false
## Nero 13:24: pick a card on a big readable list, THEN place it on the board.
var pmode := "cards"          # cards (the list), board (look at the gardens), place (a card is chosen), strip (fan hand on the board)
## UX feel pass (14 Dec, Q1 option B, recommended while Nero decides): the board and a fanned hand share one
## screen; drag a card onto a glowing square (or tap card, tap square); press and hold a card to see it big.
static var FAN_HAND := true
func _home() -> String:
	return "strip" if FAN_HAND else "cards"
## Nero 13:48: the hand is ONE focused card, fully dressed, swipe for the others.
var focus_i := 0
var slide := 0.0              # swipe slide offset, eases back to 0
const CARD_F := Rect2(160, 118, 400, 600)
const PLAY_R := Rect2(262, 1104, 444, 74)
const OUTFIT_R := Rect2(160, 1008, 400, 40)
const WardT := preload("res://scripts/skins.gd")
const FeatT := preload("res://scripts/featured.gd")
const LIST_TOP := 104.0
const LIST_BOT := 1100.0
const SEE_R := Rect2(14, 1104, 236, 74)
const CARDS_R := Rect2(14, 1066, VW - 28, 120)
const CHANGE_R := Rect2(VW - 168, 1080, 140, 92)
## Rival barks (story thread's scripts/story/rival_lines.gd), typed out with keyboard-voice blips
var bark := {}               # {text, t, shown}
var voices: Node = null
var friend_msg := ""
const FRIEND_R := Rect2(VW - 196, 1170, 172, 86)
const GARD_R := Rect2(86, 14, 60, 60)
const HL_R := Rect2(24, 1170, VW - 232, 86)
const RIVAL_FACE_R := Rect2(VW - 168, 6, 160, 160)
var boff := Vector2.ZERO
## PC wide layout (Nero 14 Dec 19:28, option 2): the board keeps its phone size in the middle; the
## canvas units left over at each side (wing) hold the two gardeners, big, the rival's line and the
## forecast. A phone (or any window narrower than ~16:10) has no wings and is unchanged.
var wing := 0.0
var wr := 0.0        # right wing (canvas units); equals wing unless the PC layout is on
var vh_full := 1280.0
## Nero 01:14-01:15 (UI spec 6 as picked): on a wide window the board sits left of centre at its full
## height above the hand, the hand fans wide UNDER the board (never over it), the rival stands in the gap
## and a full-height inspector fills the right wing. PC_V2 false keeps the centred phone canvas + wings.
static var PC_V2 := true
var pc_on := false
## HORIZONTAL battle (Nero 20 Dec 11:26 "test a horizontal layout with cards well spread out, both on pc
## and mobile"): on any landscape window the board fills the whole height at the left, all three rows
## of each garden kept, and the hand lies open in a grid on the right, every card whole, never overlapped.
## "side" = this layout; "" = the older PC layout (board, fan under it, inspector wing).
static var LAND := "wide"   # Nero 12:10 rejected "side" (board left, hand right): one screen, hand along the bottom
var land_on := false
## The match is played sideways on one screen (Settings > Battle: Sideways, the default).
func _one_screen() -> bool:
	# phones turn sideways for it; a PC only when its window is landscape (a portrait window keeps 3 rows)
	var vs := get_viewport_rect().size
	var land_ok := OS.has_feature("mobile") or (vs.y > 0.0 and vs.x / vs.y > 1.45)
	return LAND == "wide" and str(m.save.get("battle_view", "side")) == "side" and land_ok
func _wide_land() -> bool:
	return land_on and LAND == "wide"
## Lanes for a sideways match, by the window's shape: the garden runs edge to edge with beds of their
## natural shape (Nero 13:12 "Why are you still cutting side space???", 13:13 "extend the garden").
func _land_cols() -> int:
	var vs := get_viewport_rect().size
	var r := vs.x / maxf(vs.y, 1.0)
	return 8 if r < 2.0 else 10
const WIDE_M := 64.0          # side margin of the full-width garden (the water vials stand there)
var wide_cw := 0.0            # cell width of the full-width garden (canvas units), solved each frame

const LAND_TOP := 250.0      # the hand grid starts under the rival's line and the hint
func _pc() -> bool:
	return pc_on
func _insp_w() -> float:
	if land_on:
		return 0.0
	return minf(640.0, wr * 0.6)
func _gap_w() -> float:
	return wr - _insp_w()
func _wide() -> bool:
	return wing >= 470.0 and not land_on
var shown_round := 0
var shown_weather := "clear"
var shots: Array = []        # attack props in flight
## GARDEN WAR fight feel (Nero 14 Dec 18:33-18:37): wrestlers grapple at the fence and throw plant parts,
## shooters aim and snipe seeds that pop like confetti, supporters call light from the sky, plants shout
## (keyboard voices: small for buds, rough for grown plants), the fallen curse (metal, never vulgar) and a
## bedmate may answer; after the fight a plant that leaves respawns as a bud and walks off, sulking.
var war_beams: Array = []
var shouts: Array = []       # {uid, p, text, t, life, side, small, shown, wk}
var shout_cd := 0.0
var walkers: Array = []      # buds leaving after the fight
var war_sprites: Array = []  # painted one-shot sprites (art desk 3, battle/fight/): seed bursts, dew blooms, huffs
## Painted parts a wrestler pinches off each kind of plant (battle/fight/wrestle/wr_<part>.png)
const WR_PART := {"thistle": ["thistle", "leaf"], "cactus": ["cactus", "bark"], "moss": ["moss", "root"], "rose": ["petals", "vine"],
	"flytrap": ["leaf", "vine"], "fern": ["leaf", "root"], "pitcher": ["leaf", "vine"], "daisy": ["petals", "leaf"],
	"sunflower": ["petals", "leaf"], "nightshade": ["petals", "leaf"], "dandelion": ["leaf", "root"], "snowdrop": ["petals", "leaf"]}
var skull_live := [70, 70]
var skull_shake := [0.0, 0.0]
var pvoice: Array = []
const CURSES := ["CURSE YOUR ROOTS!", "MAY YOUR SOIL TURN TO ASH!", "THE MULCH REMEMBERS!", "DARKNESS TAKE YOUR PETALS!",
	"I RETURN IN THE ENCORE!", "AVENGE ME, BEDMATES!", "APHIDS UPON YOUR HOUSE!", "MY RIFF... ENDS... HERE...",
	"BURY ME IN DISTORTION!", "THE FROST WILL FIND YOU!"]
const REPLIES := ["YOUR RIFF LIVES ON!", "I'LL FINISH YOUR SOLO!", "FOR THE FALLEN!", "REST IN MULCH, LEGEND!",
	"THEY'LL PAY IN PETALS!", "I'VE GOT THIS ONE!", "HOLD ON, I'M COMING!"]
const CRIES := {"wrestler": ["GET IN THE PIT!", "COME HERE, WEED!", "HOLD THE FENCE!", "NOT ONE INCH!", "FEEL THE THORNS!", "GRAPPLE!"],
	"shooter": ["TARGET LOCKED!", "SEED IN THE CHAMBER!", "SMILE FOR THE CONFETTI!", "LINED UP!", "DON'T MOVE..."],
	"supporter": ["LIGHT FROM ABOVE!", "RISE, KIN!", "THE SUN HAS YOUR BACK!", "BREATHE, BUD!"],
	"breach": ["OVER THE FENCE!", "SKULL TIME!", "KNOCK KNOCK!", "STRAIGHT FOR THE SKULL!"]}
const SULKS := ["Fine. FINE. I'll be in the compost.", "You'll miss my riffs!", "This garden has no taste!", "I'm telling the bees.",
	"Don't water me. I'm leaving.", "Worst. Gig. Ever.", "Keep your soil, I'm going solo!", "Call me for the reunion tour.",
	"Hmph. My roots hurt.", "I was carrying this band!"]
## Nero 13:15 fight centre stage: B clash zone, C live scoreboard, D pyro/smoke/lasers, E projectile spectacle
var slowmo := 0.0            # real seconds of slow motion left (kills)
var board_live := {}         # {dmg:[0,0], ko:[0,0], chain_side, chain_n, chain_t, call, call_t, call_col}
var pyro: Array = []         # flame jets, smoke puffs, laser sweeps, confetti {kind,t,life,x,...}
var clashes: Array = []      # clash bursts in the middle {p,t,big}
var clang_t := -9.0          # last CLANG! call (one at a time, not on every blow)
var kos: Array = []          # 20 Dec fights: knocked-out plants flying off (or giants toppling) {u, o, v, t, spin}
## Nero 20 Dec 14:57 "better melee fights are needed": how each melee plant's blow lands
const MELEE_FX := {"thistle": "stab", "cactus": "stab", "nettle": "stab", "rose": "slash", "burdock": "slash",
	"bindweed": "slash", "clover": "slash", "flytrap": "chomp", "moss": "slam", "strangler_fig": "slam",
	"pitcher": "slam", "elder_oak": "slam"}
## 21 Dec fight feel pass (Nero "and more": melee, effects, juice, sound). The fight effects were sized for
## the old 110 px portrait squares; on the full-width board a square is ~2.2x that, so blows, marks, knocks,
## particles and numbers looked tiny and brawlers stood on top of their target. FEEL false = the 0.18.46 look.
static var FEEL := true
var stamps: Array = []       # big local call-outs on the board {p, s, col, t, life, rot}: K.O., FIGHT!
## True for a point over the garden beds (card plays, fights), false for the hand, vial and header.
func _on_board(v: Vector2) -> bool:
	if R == null or not FEEL:
		return false
	var br := _cell(0, Vector2i.ZERO)
	for s0 in 2:
		for c0 in [Vector2i(0, 0), Vector2i(B.COLS - 1, 0), Vector2i(0, B.ROWS - 1), Vector2i(B.COLS - 1, B.ROWS - 1)]:
			br = br.merge(_cell(s0, c0))
	return br.grow(40.0).has_point(v)
## How much bigger fight effects draw on this board than on the 110 px portrait squares (1 in portrait).
func _fxk() -> float:
	if not FEEL or R == null:
		return 1.0
	return clampf(_cell(0, Vector2i.ZERO).size.x / 126.0, 1.0, 2.6)
## A damage number: big, outlined, coloured by who took it (gold = the rival's plant, red = yours).
func _dmg(at: Vector2, amt: int, to_side: int, big := false, heal := false) -> void:
	if not FEEL:
		_float(at, ("+%d" if heal else "-%d") % amt, MINT if heal else Color("#ff8a8a"), big)
		return
	var fk := _fxk()
	var p := at
	var col := MINT if heal else (Color("#ffd75a") if to_side == 1 else Color("#ff4a3a"))
	# blows landing on the same plant in quick succession add up on ONE number that pops again
	# (-1 -1 -2 reads as -4), instead of a cloud of small numbers
	for f in floaters:
		if f.get("dmg", false) and f.col == col and float(f.t) < 0.45 and (f.p as Vector2).distance_to(p) < 70.0 * fk:
			f.amt = int(f.amt) + amt
			f.s = ("+%d" if heal else "-%d") % int(f.amt)
			f.t = 0.0
			f.big = f.big or big
			return
	floaters.append({"p": p, "s": ("+%d" if heal else "-%d") % amt, "col": col, "t": 0.0, "big": big, "dmg": true,
		"amt": amt, "vx": randf_range(-1.0, 1.0) * 40.0 * fk, "rot": randf_range(-0.12, 0.12)})
## A stamp: a word slammed onto the board, popping in big and settling.
func _stamp(at: Vector2, s: String, col: Color, life := 0.9, size := 1.0) -> void:
	stamps.append({"p": at, "s": s, "col": col, "t": 0.0, "life": life, "rot": randf_range(-0.14, 0.06), "size": size})
	if stamps.size() > 4:
		stamps.pop_front()
## A plant goes down: K.O. slammed where it stood (gold when the rival loses one, red when you do) and the crowd.
func _ko_stamp(to: Dictionary) -> void:
	if not FEEL or phase != "fight":
		return
	var fk := _fxk()
	_stamp(_upos(to) + Vector2(0, -70.0 * fk), "K.O.", Color("#ffd75a") if int(to.side) == 1 else Color("#ff4a3a"), 0.85, 0.9)
	_sfx("crowd", 0.04, -2.0)
var fans: Array = []         # the skeleton fan crowd in the middle (painted, battle/stage/fan<n>_<pose>.png)
var surfers: Array = []      # crowd-surfers riding across on KOs
const FAN_BASE := 646.0
## 15 Dec redesign spec section 2 (option A): the gardens much closer, 1.2x, a thorn rail between.
static var CLOSE_V2 := true
var MID_Y: float:
	get:
		return _mid_y()
var hits: Array = []         # impact bursts
## Nero 15 Dec ("animate melees"): melee plants leap into the rival garden, stick to their target and brawl
## there, then walk home; shots lock onto their target; supporters send a visible light to who they help.
## Looks only: who hits whom and for how much still comes from battle_rules.
static var BRAWL := true
var links: Array = []        # supporter -> plant light ribbons {a uid, b uid, t, kind}
var shields: Array = []      # shield bubbles {uid, t}
## How each plant attacks: its prop and its motion.
const STYLE := {"thistle": "throw", "rose": "whip", "fern": "scythe", "daisy": "flare", "moss": "fist",
	"nightshade": "spit", "pitcher": "jaws", "dandelion": "darts",
	"flytrap": "jaws", "snowdrop": "darts", "cactus": "throw", "sunflower": "flare",
	"strangler_fig": "fist", "burdock": "throw", "clover": "flare", "bindweed": "whip"}
const STYLE_DUR := {"throw": 0.42, "whip": 0.26, "scythe": 0.3, "flare": 0.22, "fist": 0.34, "spit": 0.4, "jaws": 0.3, "darts": 0.24}
## Each plant's hit pop: particle kind, colours, count.
const POP := {
	"thistle": ["chunk", [Color("#d8e0a0"), Color("#9c6ad6"), Color("#6a7a2a")], 12],
	"rose": ["chunk", [Color("#c2243b"), Color("#ff6b8a"), Color("#7a1a2a")], 14],
	"fern": ["chunk", [Color("#7fb069"), Color("#a8d08a"), Color("#3a5a2a")], 12],
	"daisy": ["spark", [Color("#fff8e8"), Color("#f2c14e"), Color("#ffffff")], 18],
	"moss": ["dirt", [Color("#5a3a2a"), Color("#7fb069"), Color("#3a2a1a")], 16],
	"nightshade": ["drop", [Color("#9c5cd6"), Color("#5a2a8a"), Color("#c89cff")], 14],
	"pitcher": ["drop", [Color("#a8c84a"), Color("#6a8a2a"), Color("#d8e88a")], 14],
	"dandelion": ["spark", [Color("#ffffff"), Color("#f6f1e7"), Color("#f2c14e")], 20],
	"flytrap": ["chunk", [Color("#c2243b"), Color("#b6e35a"), Color("#f2e14e")], 14],
	"snowdrop": ["spark", [Color("#ffffff"), Color("#cfe6ff"), Color("#9ec9ff")], 18],
	"cactus": ["chunk", [Color("#6f9a4a"), Color("#e0447a"), Color("#d8e0a0")], 14],
	"sunflower": ["spark", [Color("#f2a93b"), Color("#ffe08a"), Color("#5a3a1a")], 18],
	"strangler_fig": ["dirt", [Color("#8a6a4a"), Color("#5a7a3a"), Color("#3a2a1a")], 16],
	"burdock": ["chunk", [Color("#b0507a"), Color("#6a8a3a"), Color("#e88ab0")], 14],
	"clover": ["spark", [Color("#f2f2e6"), Color("#5aa84a"), Color("#e0a0c0")], 18],
	"bindweed": ["chunk", [Color("#4a6a4a"), Color("#e8e0f0"), Color("#9c7ac8")], 14],
}
const PROP := {"thistle": "thistle_burr", "rose": "rose_whip", "fern": "fern_scythe", "daisy": "daisy_flare", "moss": "moss_fist",
	"nightshade": "nightshade_berry", "pitcher": "pitcher_jaws", "dandelion": "dandelion_seeds",
	"flytrap": "flytrap_bite", "snowdrop": "snowdrop_icicle", "cactus": "cactus_needles", "sunflower": "sunflower_seed",
	"strangler_fig": "moss_fist", "burdock": "thistle_burr", "clover": "daisy_flare", "bindweed": "rose_whip",
	# DEEP CUTS plants (21 Dec)
	"bellflower": "daisy_flare", "mandrake": "nightshade_berry"}
## Duel band plants with no painting yet borrow a look until the art desk paints them (Nero 19:31 card).
const SP_STAND_IN := {"strangler_fig": "pitcher", "burdock": "thistle", "clover": "daisy", "bindweed": "nightshade",
	"elder_oak": "strangler_fig", "nettle": "burdock",
	# DEEP CUTS plants (21 Dec)
	"bellflower": "snowdrop", "mandrake": "nightshade"}
var shown_score := [0, 0]     # the canvas offset this frame (with shake)

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false

func open() -> void:
	visible = true
	phase = "pick"
	sel = -1
	info = ""
	var keys: Array = B.RIVALS.keys()
	rival_id = keys[randi() % keys.size()]
	if not story.is_empty():
		rival_id = str(story.get("rival", rival_id))
		if story.has("puzzle"):
			# story puzzles: the leader names the band (no pick screen)
			var ld := str(story.puzzle.get("leader", ""))
			start(ld.substr(3) if ld.begins_with("ld_") else str(story.get("arch", "doom")))
			return
		if story.has("arch"):
			start(str(story.arch))
			return
	queue_redraw()

func close() -> void:
	visible = false
	if not story.is_empty() and m.has_method("show_story"):
		story = {}
		m.show_story()
		return
	if m.has_meta("battle_back"):
		# opened from the top of the Quiet Plot (Nero 14:35): go back there
		m.remove_meta("battle_back")
		m.show_quiet()
		return
	m._show_title()

## Rival difficulty (Nero 14:59): Settings "Rival" Easy/Normal/Hard; until set, Easy for the first 3 matches.
func difficulty() -> int:
	if m.save.has("difficulty"):
		return clampi(int(m.save.difficulty), 0, 2)
	return 0 if int(m.save.get("battles_played", 0)) < 3 else 1

## Nero 23:49 (card B "card looks"): the highest tier each species has reached in the Quiet Plot
## dresses its card: Final = gold frame, Titan / Colossus = that tier's painting, God = the God art, animated.
var gtier := {}
func _grown_tiers() -> void:
	gtier = {}
	var q: Dictionary = m.save.get("quiet", {}) if m != null else {}
	for k in q.get("seen", {}):
		var bits := str(k).split(":")
		if bits.size() == 2 and bits[1].begins_with("L") and bits[1].substr(1).is_valid_int():
			gtier[bits[0]] = maxi(int(gtier.get(bits[0], 0)), int(bits[1].substr(1)))
	for sp in q.get("stats", {}).get("finals", {}):
		gtier[sp] = maxi(int(gtier.get(sp, 0)), 2)
	for sp in m.save.get("card_wins", {}) if m != null else {}:
		gtier[sp] = maxi(int(gtier.get(sp, 0)), look_tier(int(m.save.card_wins[sp])))
	for sp in DEV_GTIER:
		gtier[sp] = DEV_GTIER[sp]
static var DEV_GTIER := {}   # tests: species -> tier
## Wins with a plant sown that dress its card: Final 2, Titan 5, Colossus 10, God 20 (Nero 23:52 showcase).
const LOOK_WINS := [0, 0, 2, 5, 10, 20]
static func look_tier(wins: int) -> int:
	var t := 0
	for i in LOOK_WINS.size():
		if i >= 2 and wins >= LOOK_WINS[i]:
			t = i
	return t

func start(a: String) -> void:
	_grown_tiers()
	gig_cast.clear()
	gig = {}
	arch = a
	# one-screen sideways battle (Nero 20 Dec 12:10): two rows a side; upright keeps three
	B.ROWS = 2 if _one_screen() else 3
	B.COLS = _land_cols() if _one_screen() else 5
	B.SHARED = _one_screen()   # Nero 12:20 "Make the shared row": the two front rows are one middle row
	R = B.new()
	R.level = difficulty()
	match_name = ""
	match_text = ""
	# Nero 13:30: battles always use the banner species at full strength; owning one is cosmetic
	var owned: Array = B.SWAP.keys()
	R.player_arch = a
	var hl := {}
	var cands := _headliners()
	var pick: int = int(m.save.get("headliner_i", 0))
	if pick > 0 and pick <= cands.size() and not story.get("no_headliner", false) and bool(m.save.get("dev_classic", false)):
		hl = cands[pick - 1]
	m.save["battle_arch"] = a
	var rdeck: Array = story.get("rival_deck", [])
	if not friend.is_empty():
		R.rival_arch = friend.arch
		rdeck = B.archetype_deck(friend.arch, B.SWAP.keys())
	# Nero 18:09 14 Dec: "The lane clash is the whole problem... chaotic was fun." The Card Run grid auto-battle
	# is back as the game. The lane clash stays in the code, off: only Dev tools > Settings "Lane clash" turns it
	# on (save key lane_clash_dev, so a 0.18 save's old match_mode never switches it on by itself).
	B.SHOWDOWN = str(m.save.get("lane_clash_dev", "off")) == "on" and story.is_empty()
	# Nero 19:09: the 0.18.5 long game (garden war, combos, fight feel) is off; dev row "Long game" only
	B.LONG_GAME = str(m.save.get("long_game_dev", "off")) == "on" and story.is_empty()
	# Card Run switches (Nero 19:26), Settings > Try; never in story battles
	B.STICKY = false   # Nero 22:52: "sticky plants would be imbalanced, remove" (code kept)
	B.FIRST_TO_5 = bool(m.save.get("sw_five", false)) and story.is_empty()
	# Settings > Battle > Wins (1-5); the old "First to 5" switch reads as 5
	B.WINS = 0 if not story.is_empty() else clampi(int(m.save.get("wins_needed", 5 if B.FIRST_TO_5 else 3)), 1, 5)
	B.FIRST_TO_5 = B.WINS >= 5   # five wins keeps the longer God hold of the old switch
	B.KEEP_DRAW = bool(m.save.get("sw_draw2", false)) and story.is_empty()
	B.PATCHES = bool(m.save.get("sw_patches", false)) and story.is_empty()
	var ln: Dictionary = story.get("lane", {}) if story.get("lane", null) is Dictionary else {}
	if B.SHOWDOWN and not ln.is_empty():
		if ln.has("you_band"):
			R.player_arch = str(ln.you_band)
			m.save["battle_arch"] = R.player_arch
		if ln.has("band") and friend.is_empty():
			R.rival_arch = str(ln.band)
		R.fixed_decks = [false, story.has("rival_deck")]
		R.deck_extra = [ln.get("you_extra", []), ln.get("rival_extra", [])]
		R.no_combo = bool(ln.get("no_combo_cards", false))
		R.stack_combo = [0, int(ln.get("stack_combo_by", 0))]
		R.altar_lane = int(ln.get("altar_lane", -1))
		arch = R.player_arch
	# Nero 00:02-00:03: Duels use the deck you built for the band (up to 3 borrowed cards); story keeps starters
	var pdeck: Array = DeckB.deck_for(m.save, a) if story.is_empty() and not B.SHOWDOWN and not B.LONG_GAME else B.archetype_deck(a, owned)
	R.setup(randi() % 1000000, rival_id, pdeck, rdeck, hl)
	if story.get("puzzle", null) is Dictionary:
		R.setup_puzzle(story.puzzle, rival_id)
		R.rec.append("STORY %s (puzzle)" % str(story.get("id", "?")))
	if not friend.is_empty() and not friend.hl.is_empty():
		R.side[1].headliner = {"sp": friend.hl.sp, "big": friend.hl.big, "played": false}
		R.side[1].hand.push_front("hl_" + str(friend.hl.sp))
	if story.has("hand"):
		R.side[0].hand = (story.hand as Array).duplicate()
		# logs thread 23:22: the round-1 header showed the deck's hand; say what is really played
		R.rec.append("STORY %s | hand you (story): %s" % [str(story.get("id", story.get("stage", "?"))), ", ".join(R.side[0].hand)])
	elif not story.is_empty():
		R.rec.append("STORY %s" % str(story.get("id", story.get("stage", "?"))))
	tally = {"merges": 0, "giants": 0, "lost": 0, "ults": 0}
	rival_combo_said = false
	combo_was = false
	sd_adv = false
	lane_rev_on = false
	banner_wait = {}
	if B.SHOWDOWN:
		battle_event.emit.call_deferred("turn_1")
	phase = "plant"
	pmode = _home()
	sel = -1
	shown_round = 0
	shown_score = [0, 0]
	round_res = []
	shown_weather = R.weather
	cut_seen.clear()
	banner = {}
	drag = {}
	peek_card = ""
	undo_stack.clear()
	info = "Round 1. Drag a card onto a glowing square (hold a card to read it). Then FIGHT!" if FAN_HAND else "Round 1. Swipe through your cards, PLAY one, then tap a glowing square. Then FIGHT!"
	if R.phase == "patches":
		info = "Before round 1: drag your band's three patches onto any of your squares (free, they stay all match). Then START ROUND."
	if _sd():
		info = "Turn 1 of 4. Plant, then NEXT TURN. On turn 4 every lane clashes: win 3 of 5 lanes."
	bark = {}
	_bark("start")
	_sfx("q_open")
	queue_redraw()

# ------------------------------------------------------------------ helpers

func _tex(rel: String) -> Texture2D:
	if not tex.has(rel):
		var p := "res://assets/" + rel
		tex[rel] = load(p) if ResourceLoader.exists(p) else null
	return tex[rel]

## Sound pass (15 Dec, Nero 01:05 "We just need it to sound good"). tools/fight_sfx.py writes loudness-
## matched sounds with variants to assets/audio/fx/<name>_0.wav, _1...; a name found there wins over the
## old assets/audio/<name>.wav. The mix lives here: MIX is each sound's level in dB (files are all the
## same loudness). A variant never repeats twice in a row, pitch wobbles by pv, and the same sound
## started again within 3 frames is dropped (ten seeds landing at once read as one big pop, not a buzz).
## Everyday sounds play on the Duckable bus; STINGERS play on SFX and dip the rest (main.duck).
const MIX := {
	"hit_doom": -5.0, "hit_grim": -5.0, "hit_pit": -5.0, "hit_epic": -6.0, "hit_big": -3.0, "ko": -4.0,
	"rip": -10.0, "swish": -12.0, "conf_pop": -13.0, "shot_throw": -12.0, "shot_whip": -12.0, "shot_scythe": -13.0,
	"shot_flare": -13.0, "shot_fist": -12.0, "shot_spit": -12.0, "shot_jaws": -11.0, "shot_darts": -13.0,
	"mv_leap": -10.0, "mv_burrow": -9.0, "mv_burst": -7.0, "mv_swing": -10.0, "mv_morph": -9.0,
	"mv_dash": -10.0, "mv_hop": -11.0, "mv_fling": -10.0, "mv_land": -9.0,
	"sup_heal": -10.0, "sup_shield": -9.0,
	"ult_in": -4.0, "ult_slam_you": 3.0, "ult_slam_rival": 3.0, "ult_tear": -9.0, "fight_bell": -6.0,
	# the older sounds, brought into line (they were made at very different loudness)
	"q_tap": -6.0, "q_open": -3.0, "q_lift": -6.0, "slam": -10.0, "riff": -12.0, "chord": -12.0,
	"crowd": -10.0, "growl": -6.0, "crack": -6.0, "frost": -11.0, "cast_ring": -12.0, "card_flick": -4.0,
	"cast_slash": -9.0, "cast_column_big": -9.0, "legend_moment": -8.0,
}
const STINGERS := ["ult_slam_you", "ult_slam_rival", "hit_big", "legend_moment", "lane/overgod_roar", "lane/god_rise"]
var _sfx_last := {}
func _sfx(n: String, pv := 0.06, db := 0.0, pitch := 1.0) -> void:
	if not sfx.has(n):
		var streams: Array = []
		for i in 6:
			var fp := "res://assets/audio/fx/%s_%d.wav" % [n, i]
			if not ResourceLoader.exists(fp):
				break
			streams.append(load(fp))
		if streams.is_empty():
			var p := "res://assets/audio/%s.wav" % n
			if ResourceLoader.exists(p):
				streams.append(load(p))
		if streams.is_empty():
			sfx[n] = null
			return
		# AudioStreamRandomizer: picks a variant per play, never the same twice running, and keeps the
		# tails of earlier plays ringing (swapping .stream on the player would cut them)
		var rz := AudioStreamRandomizer.new()
		rz.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS if streams.size() >= 2 else AudioStreamRandomizer.PLAYBACK_RANDOM
		for st in streams:
			rz.add_stream(-1, st)
		var pl := AudioStreamPlayer.new()
		pl.stream = rz
		pl.max_polyphony = 4
		pl.bus = &"SFX" if n in STINGERS else (&"Duckable" if AudioServer.get_bus_index(&"Duckable") >= 0 else &"SFX")
		add_child(pl)
		sfx[n] = pl
	var a = sfx[n]
	if a == null:
		return
	var now := Engine.get_process_frames()    # frames, not wall time, so recorded clips behave the same
	if now - int(_sfx_last.get(n, -1000)) < 3:
		return
	_sfx_last[n] = now
	a.volume_db = float(MIX.get(n, -4.0)) + db
	a.pitch_scale = pitch
	(a.stream as AudioStreamRandomizer).random_pitch = 1.0 + pv
	a.play()
	if n in STINGERS and m != null and m.has_method("duck"):
		m.duck(-7.0 if n.begins_with("ult_") else -4.0, 0.5, 0.6)

func _ult_song(sp: String) -> void:
	# Nero 11:30: ultimates are sung (Suno, J-pop that drops heavy). Slot: assets/battle/ult/<sp>.ogg|mp3.
	for ext in ["ogg", "mp3", "wav"]:
		var p := "res://assets/battle/ult/%s.%s" % [sp, ext]
		if ResourceLoader.exists(p):
			var pl := AudioStreamPlayer.new()
			pl.stream = load(p)
			add_child(pl)
			pl.play()
			pl.finished.connect(pl.queue_free)
			return
	# sound pass 15 Dec: no song file = no fallback; the ticket cut-in has its own whoosh, slam and tear
	# (legend_moment, 4.4 s and very bright, used to play under it on every first ultimate)

## Outfits (skins) owned for a species: the focused card shows the worn one and lets you swap.
func _worn(sp: String) -> Dictionary:
	var id: String = m.save.get("skins", {}).get(sp, "")
	if id == "" or m.gacha == null or not m.gacha.owns(id):
		return {}
	return WardT.item(id)

func _outfits(sp: String) -> Array:
	var out: Array = [""]
	if m.gacha == null:
		return out
	var pool: Array = FeatT.all_items() + WardT.BANNER.pool
	for it in pool:
		if it.get("skin", false) and str(it.get("species", "")) in ["", sp] and m.gacha.owns(it.id) and not (it.id in out):
			out.append(it.id)
	return out

## Banner species you don't own fight at full strength but wear a plain look (Nero 13:30).
func _owned(sp: String) -> bool:
	return not B.SWAP.has(sp) or sp in m.save.get("unlocked", []) or m.save.get("greenhouse", false)

func _model(sp: String, sp2: String, stage: int) -> Texture2D:
	if SP_STAND_IN.has(sp) and _tex("models/%s_S.png" % sp) == null:
		sp = SP_STAND_IN[sp]
	if sp2 != "":
		var key: String = D.cross_key(sp, sp2).replace("+", "_")
		var f := _tex("quiet/fusions/%s_model.png" % key)
		if f != null:
			return f
	if stage >= 3:
		var g := _tex("quiet/tiers/%s_t%d.png" % [sp, stage])
		if g != null:
			return g
	var wm := _worn(sp)
	if stage >= 1 and sp2 == "" and str(wm.get("model", "")) != "" and ResourceLoader.exists(str(wm.model)):
		return load(str(wm.model))
	if B.is_flower(sp):
		return _tex("models/flowers_%s_%s.png" % [sp, "S" if stage == 0 else "BL"])
	return _tex("models/%s_%s.png" % [sp, ["S", "B", "BF", "BF", "BF", "BF"][stage]])

func _art(sp: String, stage: int) -> Texture2D:
	if not _owned(sp):
		return null
	if SP_STAND_IN.has(sp) and _tex("merch/cards/%s.jpg" % sp) == null:
		sp = SP_STAND_IN[sp]
	var wk := _worn(sp)
	if stage < 3 and str(wk.get("art", "")) != "" and ResourceLoader.exists(str(wk.art)):
		return load(str(wk.art))
	if stage >= 5:
		for ext in ["png", "jpg"]:
			var t := _tex("quiet/tiers/%s_t5_cg.%s" % [sp, ext])
			if t != null:
				return t
	return _tex("merch/cards/%s.jpg" % sp)

func _sap(sp: String) -> Array:
	var s: Dictionary = D.SPECIES.get(sp, D.SPECIES.daisy)
	return [s.leaf, s.petal, s.heart]

## Field look (Nero 10:44 "why aren't we using 2.5D and some solids?"): FIELD_25D draws each grid as
## raised soil beds in gentle perspective (far rows smaller and flatter), with visible front faces.
static var FIELD_25D := true
## Nero 06:37 15 Dec "Why are the fields having two different sizes?": each grid tapered on its own
## (0.86..1.0), so the rival front row was wide and yours narrow at the fence. Now every row the same size.
static var ROW_K := [0.95, 0.95, 0.95]      # screen row 0 (far) .. 2 (near) of each grid (was [0.86, 0.93, 1.0])
const FLAT := 0.80                    # foreshortening of a bed's top face
const LIP := 16.0                     # the bed's visible front face at full scale
# Painted beds (art desk 3, 14 Dec, battle/field/bed_*.png 512x420): soil top x55-465 y70-245,
# wooden front y245-381. The cell is the soil top; the front hangs below it.
const BED_SOIL := Rect2(55, 70, 410, 175)
const BED_FRONT := 136.0
const FLAT_BED := 0.52
var _bed_ok := -1
func _beds() -> bool:
	if _bed_ok < 0:
		_bed_ok = 1 if ResourceLoader.exists("res://assets/battle/field/bed_empty.png") else 0
	return _bed_ok == 1 and FIELD_25D
func _cellw() -> float:
	if _wide_land() and wide_cw > 0.0:
		return wide_cw
	return CELL * (1.2 if CLOSE_V2 and _beds() and (not _wide() or _pc()) else 1.0)

## One grid's height in beds mode: three rows of soil and fronts.
func _grid_h() -> float:
	var h := 0.0
	for i in B.ROWS:
		var cwi: float = _cellw() * ROW_K[i] - 6.0
		h += cwi * FLAT_BED + cwi * BED_FRONT / BED_SOIL.size.x * 0.82 + 4.0
	return h

func _close() -> bool:
	return CLOSE_V2 and FIELD_25D and _beds() and (not _wide() or _pc())

## Top of the rival grid / your grid (the old RIVAL_Y / YOU_Y when the gardens are apart).
## Nero 20 Dec 14:57 "You need to scale UI up quite a bit": in the full-width garden the top bar, forecast,
## names, hint, buttons and plant labels are drawn WIDE_UI times bigger (the board already fills the width).
const WIDE_UI := 1.35
func _uik() -> float:
	return WIDE_UI if _wide_land() else 1.0
## the top bar and forecast are drawn scaled about the top centre; a tap there maps back through this
func _hdr_v(v: Vector2) -> Vector2:
	if not _wide_land():
		return v
	return Vector2(VW / 2.0 + (v.x - VW / 2.0) / WIDE_UI, v.y / WIDE_UI)
func _hdr_xf_on() -> void:
	draw_set_transform(boff + Vector2(VW / 2.0 * k * (1.0 - WIDE_UI), 0.0), 0.0, Vector2(k * WIDE_UI, k * WIDE_UI))

func _ry() -> float:
	if _wide_land():
		return 300.0   # under the (scaled) top bar and forecast plaque
	if not _close():
		return RIVAL_Y
	var gh := _grid_h()
	return 124.0 + (996.0 - 124.0 - (gh * 2.0 + 22.0)) / 2.0 - 10.0

func _yy() -> float:
	if _wide_land() and B.SHARED:
		# your front row IS the rival's front row: the shared row in the middle of one garden
		var cw0: float = _cellw() * ROW_K[0] - 6.0
		return _ry() + 6.0 + cw0 * FLAT_BED + cw0 * BED_FRONT / BED_SOIL.size.x * 0.82 + 4.0
	if not _close():
		return YOU_Y
	return _ry() + 10.0 + _grid_h() + 22.0 - 4.0

func _mid_y() -> float:
	if _wide_land() and B.SHARED:
		return _yy() + 4.0 + (_cellw() * ROW_K[0] - 6.0) * FLAT_BED * 0.5
	if not _close():
		return 522.0
	return _ry() + 10.0 + _grid_h() + 11.0

func _cell(side: int, p: Vector2i) -> Rect2:
	if FIELD_25D and _beds():
		var sr2: int = (B.ROWS - 1 - p.y) if side == 1 else p.y
		var top2: float = (_ry() + 10.0) if side == 1 else (_yy() + 4.0)
		for i in sr2:
			var cwi: float = _cellw() * ROW_K[i] - 6.0
			top2 += cwi * FLAT_BED + cwi * BED_FRONT / BED_SOIL.size.x * 0.82 + 4.0
		var kk2: float = ROW_K[sr2]
		var cw2 := _cellw() * kk2
		var x02 := VW / 2.0 - cw2 * B.COLS / 2.0
		return Rect2(x02 + p.x * cw2 + 3.0, top2, cw2 - 6.0, (cw2 - 6.0) * FLAT_BED)
	if FIELD_25D:
		var sr: int = (B.ROWS - 1 - p.y) if side == 1 else p.y
		var top: float = (RIVAL_Y + 6.0) if side == 1 else (YOU_Y - 4.0)
		for i in sr:
			top += CELL * FLAT * ROW_K[i] + LIP * ROW_K[i] + 2.0
		var kk: float = ROW_K[sr]
		var cw := CELL * kk
		var x0 := VW / 2.0 - cw * B.COLS / 2.0
		return Rect2(x0 + p.x * cw + 3.0, top, cw - 6.0, CELL * FLAT * kk)
	if side == 1:
		return Rect2(GX + p.x * CELL, RIVAL_Y + (B.ROWS - 1 - p.y) * CELL, CELL - 8, CELL - 8)
	return Rect2(GX + p.x * CELL, YOU_Y + p.y * CELL, CELL - 8, CELL - 8)

func _card_rect(i: int, n: int) -> Rect2:
	if FAN_HAND and pmode == "strip":
		return _fan_rect(i, n)
	var w := 94.0
	var gap := minf(8.0, (VW - 16 - n * w) / maxf(n - 1, 1))
	var tot := n * w + (n - 1) * gap
	var x := (VW - tot) / 2.0 + i * (w + gap)
	return Rect2(x, HAND_Y - 6 + (-18.0 if i == sel else 0.0), w, 141)

## The fanned hand: cards overlap a little, tilt out from the centre and the chosen one rises.
static var FAN_W := 226.0
static var FAN_H := 334.0
static var FAN_Y := 880.0
## Hand readability (Nero 23:19 "cards in hand are still pretty hard to read"): "fan" = the overlapped
## fan, "rows" = every card whole in two rows, "tiles" = big plant/effect tiles with the name across.
## Tall phones have empty bands above and below the 720x1280 frame; the hand drops into the bottom one.
static var HAND_LAYOUT := "fan"
var band := 0.0
func _hand_drop() -> float:
	return clampf(band - 8.0, 0.0, 220.0) if (HAND_LAYOUT != "fan" or HAND_DROP) else 0.0
static var HAND_DROP := true   # Nero 23:42 picked A: the fan moved down
func _grid_rect(i: int, n: int) -> Rect2:
	var y0 := 904.0
	var y1 := 1280.0 + _hand_drop() - 84.0
	# the water vial stands on the right edge down to about y 1000: rows clear it
	var xr := VW - 74.0
	var tiles := HAND_LAYOUT == "tiles"
	var cols := maxi(3, ceili(n / 2.0)) if not tiles else maxi(4, ceili(n / 2.0))
	if n <= cols - 1 and not tiles:
		cols = maxi(n, 1)
	var rows := ceili(float(n) / cols)
	var gap := 10.0
	var w := (xr - 14.0 - (cols - 1) * gap) / cols
	var asp := (334.0 / 226.0) if not tiles else 1.18
	var h := w * asp
	if h * rows + gap * (rows - 1) > y1 - y0:
		h = (y1 - y0 - gap * (rows - 1)) / rows
		w = h / asp
	var row := i / cols
	var in_row := mini(cols, n - row * cols)
	var tot := in_row * w + (in_row - 1) * gap
	var x := (14.0 + xr - tot) / 2.0 + (i % cols) * (w + gap)
	var y := y0 + row * (h + gap)
	var rr := Rect2(x, y, w, h)
	if i == sel:
		rr = rr.grow(6).grow_individual(0, 6, 0, -6)
	return rr

## Nero 01:06 "cards should show by default, we can add a hide button": the hand is always open;
## a pewter socket at the fan's top-right hides it (gold down-chevron) or brings it back (up-chevron + count).
var hand_hidden := false
func _hide_c() -> Vector2:
	if land_on:
		return Vector2(-9999.0, -9999.0)   # the hand is never in the way here: no hide socket
	if _pc():
		return Vector2(VW + 60.0, PC_FAN_Y + 10.0)
	return Vector2(FAN_RIGHT - 30.0, FAN_Y + _hand_drop() - 30.0)
## spec 7: the fan ends by x FAN_RIGHT so FIGHT keeps its own corner on tall phones
static var FAN_RIGHT := 560.0

func _fan_rect(i: int, n: int) -> Rect2:
	if HAND_LAYOUT != "fan":
		return _grid_rect(i, n)
	if land_on:
		return _land_rect(i, n)
	var left := 18.0
	var right := FAN_RIGHT if HAND_DROP else VW - 18.0
	if _pc():
		left = -wing + 40.0
		right = VW + 20.0
	var step := minf(FAN_W + 8.0, (right - left - FAN_W) / maxf(n - 1, 1))
	var tot := (n - 1) * step + FAN_W
	var c := float(i) - (n - 1) / 2.0
	var x := left + (right - left - tot) / 2.0 + i * step
	if _pc():
		# under the board, never over it; the chosen (or hovered) card lifts, the inspector shows it
		var lift := 60.0 if (i == sel or i == hover_i) else 0.0
		return Rect2(x, PC_FAN_Y + c * c * 2.0 - lift, FAN_W, FAN_H)
	# Nero 10:45 "cards are still small": hand cards are 22% of the screen wide (like the big portrait
	# card games); the fan ducks 44 px while a card is chosen or dragged so the near row stays clear
	var duck := 44.0 if (sel >= 0 or not drag.is_empty()) else 0.0
	var y := FAN_Y + c * c * 2.5 + duck + _hand_drop()
	if i == sel:
		# the chosen card pops up at 1.5x so its name and numbers read easily (Nero 10:42 "big enough?")
		var big := Vector2(FAN_W, FAN_H) * 1.12
		var cx := clampf(x + FAN_W / 2.0, big.x / 2.0 + 8.0, VW - big.x / 2.0 - 8.0)
		return Rect2(cx - big.x / 2.0, 1198.0 + _hand_drop() - big.y, big.x, big.y)
	return Rect2(x, y, FAN_W, FAN_H)
const PC_FAN_Y := 1012.0
## The open hand of the horizontal layout: two rows (three past 10 cards), as big as the right side allows,
## the pointed or chosen card lifts and grows a little.
const LAND_HAND_H := 330.0   # the one-screen layout's hand row (card height + lift room)
static var HAND_RISE := 120.0   # wide hand cards reach this far up over the near beds (0 = old size)
static var HAND_GAP := 0.5      # widest gap between hand cards, in card widths (was 1.4)
func _land_rect(i: int, n: int) -> Rect2:
	if _wide_land():
		# one row along the bottom, between AUTO (left) and FIGHT (right), every card whole
		var l0 := -wing + 96.0 + 62.0 * WIDE_UI
		var l1 := VW + wr - 400.0
		# Nero 21 Dec 15:55 "cards in hand are too small": the cards stand taller than the hand row and
		# rise over the near beds' front planks (HAND_RISE units); with a card chosen a square still wins
		# the tap (sq_first / on_sq), so planting on the near row is unaffected.
		var hh := LAND_HAND_H - 36.0 + HAND_RISE
		var ww := hh * FAN_W / FAN_H
		var g := minf(ww * HAND_GAP, (l1 - l0 - n * ww) / maxf(n - 1, 1))   # spread out across the row
		if g < 4.0:
			g = 4.0
			ww = (l1 - l0 - g * (n - 1)) / n
			hh = ww * FAN_H / FAN_W
		var tt := n * ww + (n - 1) * g
		var rr2 := Rect2((l0 + l1 - tt) / 2.0 + i * (ww + g), vh_full - hh - 12.0, ww, hh)
		if i == sel or i == hover_i:
			rr2 = rr2.grow(8).grow_individual(0, 26, 0, -26)
		return rr2
	var x0 := VW + 30.0
	var x1 := VW + wr - 30.0
	var y0 := LAND_TOP
	var y1 := vh_full - 124.0
	var rows := 1 if n <= 4 else (2 if n <= 10 else 3)
	var cols := maxi(1, ceili(float(n) / rows))
	var gap := 18.0
	var asp := FAN_H / FAN_W
	var w := minf(FAN_W * 1.25, (x1 - x0 - gap * (cols - 1)) / cols)
	var h := w * asp
	if h * rows + gap * (rows - 1) > y1 - y0:
		h = (y1 - y0 - gap * (rows - 1)) / rows
		w = h / asp
	var row := i / cols
	var in_row := mini(cols, n - row * cols)
	var tot := in_row * w + (in_row - 1) * gap
	var gh := rows * h + (rows - 1) * gap
	var x := (x0 + x1 - tot) / 2.0 + (i % cols) * (w + gap)
	var y := y0 + (y1 - y0 - gh) / 2.0 + row * (h + gap)
	var rr := Rect2(x, y, w, h)
	if i == sel or i == hover_i:
		rr = rr.grow(10).grow_individual(0, 14, 0, -14)
	return rr
var hover_i := -1
func _fan_angle(i: int, n: int) -> float:
	if land_on:
		return 0.0
	if _pc():
		return 0.0 if (i == sel or i == hover_i) else deg_to_rad(clampf((float(i) - (n - 1) / 2.0) * 2.0, -4.0, 4.0))
	return 0.0 if (i == sel or HAND_LAYOUT != "fan") else deg_to_rad((float(i) - (n - 1) / 2.0) * 4.0)

var FIGHT_R := Rect2(VW - 214, 1202, 196, 70)
var bury_ok := Vector2i(-1, -1)   # a 3+ water card with no target: second tap buries it
var fight_warned := false          # FIGHT with no fighter: second press goes anyway

func _has_fighter() -> bool:
	for q in R.plants(0):
		if not B.is_flower(R.at(0, q).sp):
			return true
	return false
const BACK_R := Rect2(12, 14, 60, 60)
## 15 Dec UI redesign (spec section 1, option A "forged rail"; unpicked by Nero, so behind a flag):
## back socket, your crest, tug-of-war pips, the round in a socket, rival crest, weather icon.
static var HDR_V2 := true
## Nero 01:06 "I mean C": the floating header (no rail, no dark bar, a soft fade). "A" keeps the forged rail.
static var HDR_STYLE := "A"   # "C" built, held: Nero 01:07 "No, wait"
const HDR_BACK_C := Vector2(48, 56)
var round_res: Array = []   # per finished round: 0 you won, 1 rival won, 2 draw (header C pips)
var UNDO_R := Rect2(VW - 330, 1206, 104, 62)

func _t(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	draw_string_outline(font, Vector2(x, pos.y + 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(3, fs / 7), Color(0, 0, 0, 0.6 * col.a))
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _fit(s: String, font: Font, fs: int, w: float) -> int:
	while fs > 12 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	return fs

func _panel(r: Rect2, col: Color, a := 0.92, rad := 12) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.05, 0.11, a)
	sb.set_corner_radius_all(rad)
	sb.border_color = Color(col, 0.9)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 6
	draw_style_box(sb, r)

## A painted nine-slice (art desk battle-ui, 14 Dec): the corners keep their shape at sc of their
## painted size, the edges and the middle stretch. m = [left, top, right, bottom] in source pixels.
func _nine(t: Texture2D, r: Rect2, mg: Array, sc: float, mod := Color.WHITE) -> void:
	var ts := t.get_size()
	var sx := [0.0, mg[0], ts.x - mg[2], ts.x]
	var sy := [0.0, mg[1], ts.y - mg[3], ts.y]
	var dl := minf(mg[0] * sc, r.size.x * 0.45)
	var dr := minf(mg[2] * sc, r.size.x * 0.45)
	var dt := minf(mg[1] * sc, r.size.y * 0.45)
	var db := minf(mg[3] * sc, r.size.y * 0.45)
	var dx := [r.position.x, r.position.x + dl, r.end.x - dr, r.end.x]
	var dy := [r.position.y, r.position.y + dt, r.end.y - db, r.end.y]
	for j in 3:
		for i in 3:
			var src := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			var dst := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if dst.size.x > 0.5 and dst.size.y > 0.5:
				draw_texture_rect_region(t, dst, src, mod)

## side colour for anything that says "yours" or "theirs"
func _side_col(side: int) -> Color:
	if not SIDE_CUES:
		return MINT if side == 0 else Color("#ff6b6b")
	return YOU_COL if side == 0 else RIVAL_COL

## a tick (won) or a cross (lost) drawn over a round pip: the result reads without colour
func _pip_mark(c: Vector2, h: float, won: bool) -> void:
	var ink := Color(0.04, 0.02, 0.03, 0.9)
	var hi := Color(1, 0.97, 0.9, 0.95)
	if won:
		var pts := PackedVector2Array([c + Vector2(-h * 0.7, 0), c + Vector2(-h * 0.15, h * 0.55), c + Vector2(h * 0.75, -h * 0.6)])
		draw_polyline(pts, ink, h * 0.55)
		draw_polyline(pts, hi, h * 0.28)
	else:
		for d in [Vector2(1, 1), Vector2(1, -1)]:
			draw_line(c - d * h * 0.6, c + d * h * 0.6, ink, h * 0.55)
			draw_line(c - d * h * 0.6, c + d * h * 0.6, hi, h * 0.28)

func _bar(r: Rect2, u: float, col: Color, hatch := false) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.01, 0.03, 0.85)
	sb.set_corner_radius_all(int(r.size.y / 2) + 1)
	draw_style_box(sb, r.grow(1.5))
	if u > 0.0:
		var f := StyleBoxFlat.new()
		f.bg_color = col
		f.set_corner_radius_all(int(r.size.y / 2))
		var fr := Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * clampf(u, 0, 1)), r.size.y))
		draw_style_box(f, fr)
		if hatch:
			# rival bars: dark diagonal hatching, so the side reads without colour
			var x := fr.position.x + 2.0
			while x < fr.end.x - 2.0:
				draw_line(Vector2(x, fr.end.y - 1.0), Vector2(minf(x + fr.size.y * 0.8, fr.end.x - 1.0), fr.position.y + 1.0), Color(0.05, 0.02, 0.04, 0.55), 2.0)
				x += 6.0

# ------------------------------------------------------------------ loop

func _process(dt: float) -> void:
	tip_t = maxf(0.0, tip_t - dt)
	_xp_notes()
	if pmode != "place" or sel < 0:
		pend = Vector2i(-1, -1)
	# Nero 15 Dec 10:41 "says tap again but no action available": a "tap again" hint only stands while
	# its play is still waiting and possible
	if R != null and info.contains("Tap the square again"):
		var hand2: Array = R.side[0].hand
		var live := sel >= 0 and sel < hand2.size() and phase == "plant"
		if live and pend.x >= 0:
			live = R.can_play(0, str(hand2[sel]), pend) and R.at(0, pend).is_empty()
		elif live and bury_ok.x >= 0:
			live = R.can_play(0, str(hand2[sel]), bury_ok)
		else:
			live = false
		if not live:
			info = ""
			pend = Vector2i(-1, -1)
			bury_ok = Vector2i(-1, -1)
	if not visible:
		return
	if not payoff_beat.is_empty():
		payoff_beat.t = float(payoff_beat.t) + dt
		if float(payoff_beat.t) > 1.2:
			payoff_beat = {}
	lane_flash = maxf(0.0, lane_flash - dt * 0.8)
	# hit-stop: the world holds for a few frames on a card's impact (only the flash keeps going)
	if freeze > 0.0:
		freeze -= dt
		if not cflash.is_empty():
			cflash.t += dt
		queue_redraw()
		return
	if not cflash.is_empty():
		cflash.t += dt
		if cflash.t > 0.55:
			cflash = {}
	_tick_stage(dt)
	if slowmo > 0.0:
		slowmo -= dt
		if not m.reduce_motion:
			dt *= 0.3
	var want_f := 1.0 if (phase == "plant" and pmode == "strip" and sel >= 0 and drag.is_empty() and not m.reduce_motion) else 0.0
	if phase == "plant" and pmode == "strip" and sel >= 0 and drag.is_empty() and m.reduce_motion:
		want_f = 1.0
	focus_a = move_toward(focus_a, want_f, dt * 5.0)
	hint_t -= dt
	if hint_t <= 0.0:
		hint_t = 0.3
		hint_i = _suggest()
	_tick_bark(dt)
	slide = lerpf(slide, 0.0, minf(1.0, dt * 14.0))
	var sz := size if size.x > 0 else Vector2(VW, VH)
	k = minf(sz.x / VW, sz.y / VH)
	off = (sz - Vector2(VW, VH) * k) / 2.0
	wing = off.x / k if k > 0.0 else 0.0
	band = off.y / k if k > 0.0 else 0.0
	wr = wing
	vh_full = VH
	pc_on = false
	land_on = false
	if LAND != "" and str(m.save.get("battle_view", "side")) == "side" and sz.y > 0 and sz.x / sz.y > 1.45 and phase not in ["pick", "over"]:
		pc_on = true
		land_on = true
		if LAND == "wide":
			# one screen, full width: the garden runs edge to edge (as many lanes as the match has, beds
			# of their natural shape), the hand in one row along the bottom. The bed size and the zoom
			# depend on each other, so solve them together (converges in a few steps).
			var aspect := sz.x / sz.y
			if wide_cw <= 0.0:
				wide_cw = CELL * 1.2
			var bot2 := 0.0
			for _it in 16:
				bot2 = _yy() + _grid_h() + 34.0 + LAND_HAND_H
				var cw_units := aspect * bot2   # canvas width in units
				wide_cw = (cw_units - 2.0 * WIDE_M) / (B.COLS * ROW_K[0])
			bot2 = _yy() + _grid_h() + 34.0 + LAND_HAND_H
			k = sz.y / bot2
			wing = (sz.x / k - VW) / 2.0
			off = Vector2(wing * k, 0.0)
			wr = wing
			band = 0.0
			vh_full = bot2
		else:
			var bot := _yy() + _grid_h() + 84.0   # the water count sits under the vial
			k = sz.y / bot
			off = Vector2(0.0, 0.0)
			wing = 0.0
			wr = sz.x / k - VW
			band = 0.0
			vh_full = bot
	elif PC_V2 and sz.y > 0 and sz.x / sz.y > 1.45 and phase != "pick" and not (phase == "over" and OVER_V2):
		var k2 := sz.y * 0.74 / 1000.0
		var off2 := Vector2(sz.x * 0.37 - VW * k2 / 2.0, 4.0)
		if off2.x / k2 >= 470.0:
			k = k2
			off = off2
			wing = off.x / k
			wr = (sz.x - off.x) / k - VW
			band = 0.0
			vh_full = sz.y / k
			pc_on = true
	if m.save.has("hand_layout"):
		HAND_LAYOUT = str(m.save.hand_layout)
	FIGHT_R = Rect2(VW - 214, 1202 + _hand_drop(), 196, 70)
	UNDO_R = Rect2(VW - 330, 1206 + _hand_drop(), 104, 62)
	SPEED_R = Rect2(VW - 214, 1202, 92, 70)
	SKIP_R = Rect2(VW - 114, 1202, 96, 70)
	if _wide_land():
		FIGHT_R = Rect2(VW + wr - 372.0, vh_full - LAND_HAND_H / 2.0 - 62.0, 340, 124)
		UNDO_R = Rect2(VW + wr - 300.0, FIGHT_R.position.y - 104.0, 196, 86)
		SPEED_R = Rect2(VW / 2.0 - 186.0, vh_full - 150.0, 170, 118)
		SKIP_R = Rect2(VW / 2.0 + 16.0, vh_full - 150.0, 170, 118)
	elif land_on:
		FIGHT_R = Rect2(VW + wr - 290.0, vh_full - 104.0, 260, 92)
		UNDO_R = Rect2(FIGHT_R.position.x - 170.0, vh_full - 90.0, 140, 62)
	elif pc_on:
		var gx := VW + _gap_w() / 2.0
		FIGHT_R = Rect2(gx - 130.0, vh_full - 130.0, 260, 92)
		UNDO_R = Rect2(gx - 70.0, vh_full - 212.0, 140, 62)
	t_phase += dt
	if not show.is_empty():
		show.t = float(show.t) + dt
		show.ft = float(show.ft) + dt
		if phase != "plant" or sel < 0 or not drag.is_empty():
			show = {}
	if not press.is_empty() and drag.is_empty() and press.card >= 0:
		press.t += dt
		if press.t > 0.45 and phase == "plant" and press.card < R.side[0].hand.size():
			peek_card = R.side[0].hand[press.card]
	_tick_water(dt)
	_tick_auto(dt)
	for c in casts:
		c.t += dt
		if c.t >= 0.0 and not c.fired:
			c.fired = true
			_played_fx(c.what, c.s, c.p, c.id)
			_card_impact(c.kind, c.s, c.p)
			_spell_act(c.id, c.s, c.p)
			# Nero 13:10: no full-screen card; the card flies to its square and the show happens there
	for sh2 in shows:
		sh2.t += dt
		if sh2.t >= SHOW_HOLD and not sh2.ash:
			sh2.ash = true
			_sfx("q_lift", 0.1)
	shows = shows.filter(func(x): return x.t < SHOW_HOLD + SHOW_BURN)
	casts = casts.filter(func(c): return c.t < 1.5)
	shake = maxf(0.0, shake - dt * 2.5)
	hype = maxf(0.0, hype - dt * 0.5)
	flash = maxf(0.0, flash - dt * 3.0)
	for f in fx:
		f.t += dt
		f.v.y += f.g * dt
		f.p += f.v * dt
		f.rot += f.vr * dt
	fx = fx.filter(func(f): return f.t < f.life)
	_tick_acts(dt)
	for b in bits:
		b.t += dt
		if b.t > 0.7:
			b.vy += 260.0 * dt
			b.p.y += b.vy * dt
	bits = bits.filter(func(b): return b.t < 2.8)
	for f in floaters:
		f.t += dt
	floaters = floaters.filter(func(f): return f.t < (0.85 if f.get("dmg", false) else 1.7))
	for st in stamps:
		st.t += dt
	stamps = stamps.filter(func(st): return st.t < float(st.life))
	if R != null and not _sd() and R.side.size() == 2:
		for s4 in 2:
			var kl: Array = R.side[s4].get("kicked", [])
			for kk in kl:
				var c0 := _cell(s4, kk.from).get_center()
				if kk.get("swallow", false):
					var gc := _foot_rect(s4, kk.by).get_center()
					kick_fx.append({"s": s4, "from": c0, "sp": str(kk.sp), "t": -0.15 * kick_fx.size(), "to": gc})
					_float(gc + Vector2(0, -60), "SWALLOWED  +%d HP" % int(kk.hp), MINT)
					shake = maxf(shake, 0.35)
				else:
					kick_fx.append({"s": s4, "from": c0, "sp": str(kk.sp), "t": -0.15 * kick_fx.size()})
					_float(c0 + Vector2(0, -40), "TO HAND  +%d" % int(kk.water), Color("#8fd0ff"))
			if not kl.is_empty():
				kl.clear()
				_sfx("q_tap", 0.6)
	for f in kick_fx:
		f.t += dt
	kick_fx = kick_fx.filter(func(f): return f.t < 0.8)
	for a2 in aims:
		a2.t += dt
	aims = aims.filter(func(a2): return a2.t < 0.45)
	if not banner.is_empty():
		banner.t += dt
	if not ogc.is_empty():
		_tick_overgod(dt)
	for sh in shots:
		var u_prev := clampf(sh.t / sh.dur, 0.0, 1.0)
		sh.t += dt
		# shots follow a target that moved (an invader brawling in the other garden)
		if BRAWL and not sh.get("landed", false) and units.has(sh.to) and not units[sh.to].dead:
			sh.b = _upos(units[sh.to])
		var u_now := clampf(sh.t / sh.dur, 0.0, 1.0)
		var ya: float = sh.a.y + (sh.b.y - sh.a.y) * u_prev
		var yb: float = sh.a.y + (sh.b.y - sh.a.y) * u_now
		if (ya - MID_Y) * (yb - MID_Y) <= 0.0 and not sh.get("crossed", false):
			sh.crossed = true
			sh.cross_x = sh.a.x + (sh.b.x - sh.a.x) * u_now
			sh.cross_c = clock
			_check_clash(sh)
			_knock_fans(float(sh.cross_x), bool(sh.big))
		if sh.t >= sh.dur and not sh.get("landed", false):
			sh.landed = true
			if sh.get("skull", false):
				_skull_land(sh)
			else:
				_impact(sh)
	shots = shots.filter(func(sh): return sh.t < sh.dur + 0.15)
	for h in hits:
		h.t += dt
	hits = hits.filter(func(h): return h.t < float(h.get("life", 0.3)))
	for ko in kos:
		ko.t += dt
	kos = kos.filter(func(ko): return ko.t < 1.1)
	_tick_war(dt)
	_tick_combos()
	if phase == "fight":
		_tick_brawl(dt)
	elif phase == "gig":
		_tick_gig(dt)
	for u in units.values():
		u.grip = maxf(0.0, float(u.get("grip", 0.0)) - dt * 1.5)
		u.act = maxf(0.0, u.get("act", 0.0) - dt * 1.6)
		u.lunge = maxf(0.0, u.lunge - dt * 4.0)
		u.flash = maxf(0.0, u.flash - dt * 4.0)
	log_copied = maxf(0.0, log_copied - dt)
	if phase == "plant" and _sd():
		var cr := _combo_ready()
		if cr and not combo_was:
			_sfx("lane/combo_ready", 0.0)
		combo_was = cr
	if phase == "plant":
		var key := hash([R.side[0].grid, R.side[1].grid, R.side[0].water, R.side[1].water, R.side[0].hand.size()])
		if key != fc_key:
			fc_key = key
			fc = R.forecast()
			fc_t = 0.0
		fc_t += dt
	match phase:
		"rival":
			if t_phase > 1.1:
				if sd_adv:
					sd_adv = false
					_sd_turn_ui()
				elif _sd() and not _last_turn():
					_sd_next_turn()
				else:
					_begin_fight()
		"fight":
			_fight_tick(dt)
		"round":
			if lane_rev_on:
				var k := int(floor((t_phase - LANE_T0) / LANE_STEP))
				while lane_rev < mini(k, B.COLS - 1):
					lane_rev += 1
					_lane_reveal(lane_rev)
				if not banner_wait.is_empty() and t_phase > LANE_T0 + LANE_STEP * B.COLS:
					banner = banner_wait
					banner.t = 0.0
					banner_wait = {}
					_sfx("crowd" if int(R.winner) == 0 else "growl", 0.03)
			if t_phase > 2.2 + (LANE_T0 + LANE_STEP * B.COLS if lane_rev_on else 0.0) and ogc.is_empty():
				lane_rev_on = false
				_after_round()
	queue_redraw()

# ------------------------------------------------------------------ input

## Input: mouse events only (phones emulate them from touch; taking both double-fired taps in 0.16.1).
## Nero 12:24: drag a card onto a square to play it; a tap still selects, a long press shows the card big.
var press := {}              # {v, card, t}
var drag := {}               # {card, v}
var peek_card := ""          # the card shown big while held
## Nero 15 Dec 00:15 "When you tap on a card, maybe it could go to center screen in a more clean way,
## and show its coolness": a tapped hand card flies to the middle of the screen. Tap anywhere to send
## it back (it stays chosen, so the squares still glow). SHOWCASE_STYLE: "stage" = card + ribbons
## under it, "tags" = card left + iron tags on chains, "flip" = card turns over to show its back.
static var SHOWCASE := true
## Nero 06:48 "make the card go center and move the tags as a flip: it's a better card showcase":
## "flip_tags" = the card flies to the centre, big; tap it and it turns over, and its back carries
## the iron tags inside the same frame (name, one tag per fact; stats stay in the spine's sockets).
static var SHOWCASE_STYLE := "flip_tags"   # was "tags" (Nero 00:23 B)
var back_face := false   # _draw_card_spine draws an iron plate in the art window instead of the art
var show := {}
## the transform a hand card is drawn under (fan cards are tilted), so card parts can add their own
var card_xf := Transform2D()
var card_xf_on := false
## Nero 11:42 suggested card: the bot's own pick for you glows light gold (Settings "Card hint")
var hint_i := -1
var focus_a := 0.0   # the fade behind a chosen card
var hint_t := 0.0
const HINT_GOLD := Color("#ffe7a3")
var undo_stack: Array = []
var hype := 0.0              # the crowd's excitement

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		accept_event()
		return
	if e is InputEventMouseMotion and press.is_empty() and _pc() and phase == "plant" and pmode == "strip" and not hand_hidden:
		var hv: Vector2 = (e.position - off) / k
		var hi := -1
		var hn: int = R.side[0].hand.size()
		for i in hn:
			if _card_rect(i, hn).has_point(hv):
				hi = i
		hover_i = hi
	if e is InputEventMouseMotion and not press.is_empty():
		var v: Vector2 = (e.position - off) / k
		if press.card >= 0 and phase == "plant" and (drag.size() > 0 or v.distance_to(press.v) > 14.0):
			drag = {"card": press.card, "v": v}
			peek_card = ""
			sel = press.card
		accept_event()
		return
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	var v2: Vector2 = (e.position - off) / k
	if e.pressed:
		var ci := -1
		if phase == "plant" and pmode == "strip" and not hand_hidden and v2.distance_to(_hide_c()) >= 34.0 and v2.distance_to(_auto_c()) >= 36.0 and not FIGHT_R.has_point(v2) and not (UNDO_R.has_point(v2) and not undo_stack.is_empty()):
			var hand: Array = R.side[0].hand
			var sq_first := sel >= 0 and not _cell_under(v2).is_empty() and not _fan_rect(sel, hand.size()).grow(-60).has_point(v2)
			for i in hand.size():
				if not sq_first and _card_rect(i, hand.size()).has_point(v2):
					ci = i   # the last (top-most) card under the finger wins
		press = {"v": v2, "card": ci, "t": 0.0}
		return
	# released
	peek_card = ""
	if not drag.is_empty():
		var c: int = drag.card
		drag = {}
		press = {}
		_drop_card(c, v2)
		return
	var was := press
	press = {}
	if not was.is_empty() and phase == "plant" and pmode == "cards" and not wardrobe and not friends_open and absf(v2.x - was.v.x) > 60.0:
		_swipe(-1 if v2.x > was.v.x else 1)
		return
	if not was.is_empty() and was.t < 0.45:
		_tap(was.v)

func _cell_under(v: Vector2) -> Array:
	for s2 in 2:
		for y in B.ROWS:
			for x in B.COLS:
				if _cell(s2, Vector2i(x, y)).grow(4).has_point(v):
					return [s2, R.anchor(s2, Vector2i(x, y))]
	return []

## Giants take room (Nero 22:52): the rect a plant stands on (all the squares a Colossus or God covers).
func _foot_rect(s: int, p: Vector2i) -> Rect2:
	var r := _cell(s, p)
	if R == null or _sd():
		return r
	# Nero 20 Dec "a God reverted to a 1-space plant as still a God": the fight is worked out before it
	# is shown, so a God that falls (or drops back to a Seedling) had already lost its squares while
	# the replay still drew it as a God. During the replay the squares come from the fight's start.
	var fk := Vector3i(s, p.x, p.y)
	if phase == "fight" and fight_foot.has(fk):
		for q in fight_foot[fk]:
			r = r.merge(_cell(s, q))
		return r
	for q in R.foot(s, p):
		r = r.merge(_cell(s, q))
	return r

func _drop_card(i: int, v: Vector2) -> void:
	var hit := _cell_under(v)
	if hit.is_empty():
		sel = -1
		_sfx("q_tap", 0.3)
		return
	sel = i
	# Nero 14:08: a drop is the decision. The tap-twice preview (reach and damage first) is for taps only,
	# so a dragged plant lands at once instead of stopping at the glowing preview square.
	pend = hit[1]
	insp = []
	_tap(_cell(hit[0], hit[1]).get_center())
	pend = Vector2i(-1, -1)

## Nero 01:28 "auto best move": AUTO plays your cards the way the strongest CPU would (greedy, smarts 2),
## one at a time with the usual animations; every move can be undone. You still press FIGHT.
var auto_run := false
var auto_t := 0.0
func _auto_c() -> Vector2:
	if _wide_land():
		return Vector2(-wing + 96.0, vh_full - LAND_HAND_H / 2.0)
	if land_on:
		return Vector2(VW + 60.0, vh_full - 58.0)
	if _pc():
		return Vector2(VW + _gap_w() / 2.0, vh_full - 270.0)
	return Vector2(FAN_RIGHT + 64.0, FAN_Y + _hand_drop() - 30.0)

func _tick_auto(dt: float) -> void:
	if not auto_run:
		return
	if phase != "plant" or R == null or R.phase == "patches" or not drag.is_empty():
		auto_run = false
		return
	auto_t -= dt
	if auto_t > 0.0:
		return
	auto_t = 0.65
	var bm: Dictionary = R.best_move(0, 2)
	if bm.is_empty():
		auto_run = false
		info = "Best moves played. Press FIGHT!" if _has_fighter() else "Nothing worth playing. Press FIGHT!"
		return
	var id: String = R.side[0].hand[int(bm.i)]
	var p: Vector2i = bm.p
	var foe: bool = str(B.card(id).get("target", "")).begins_with("foe") and not R.fallback(0, id)
	var snap := _snapshot()
	var what: String = R.play(0, int(bm.i), p)
	if what == "":
		auto_run = false
		return
	undo_stack.append(snap)
	_played(what, 1 if foe else 0, p, id)
	sel = -1
	hover_i = -1
	info = "AUTO: %s." % str(B.card(id).name)

func _draw_auto() -> void:
	if phase != "plant" or R.phase == "patches" or _sd():
		return
	var c := _auto_c()
	var u := _uik() * (1.25 if _wide_land() else 1.0)
	_socket(c, 66.0 * u)
	if auto_run:
		draw_arc(c, 36.0 * u, 0, TAU, 32, Color(GOLD, 0.6 + 0.4 * sin(t_phase * 8.0)), 3.0 * u)
	_gild(c + Vector2(0, 7 * u), "AUTO", m.rocker, int(17 * u), true)

func _snapshot() -> Dictionary:
	return {"side": R.side.duplicate(true), "uid": R.next_uid, "rec": R.rec.size()}

func undo() -> void:
	auto_run = false
	if undo_stack.is_empty() or phase != "plant":
		return
	var snap: Dictionary = undo_stack.pop_back()
	R.side = snap.side
	R.next_uid = snap.uid
	# logs thread 15:28: undone plays leave the match log too
	if snap.has("rec") and R.rec.size() > int(snap.rec):
		R.rec.resize(int(snap.rec))
	sel = -1
	info = "Undone."
	_sfx("q_tap", 0.1)

## RESIGN (Nero 20 Dec "Also add a resign option"): the back arrow during a match asks first; RESIGN
## hands the rival the match (the usual end screen, a loss), PLAY ON closes the plate.
var resign_ask := false
const RS_R := Rect2(90, 470, 540, 300)
const RS_YES := Rect2(120, 666, 220, 78)
const RS_NO := Rect2(380, 666, 220, 78)

func _back() -> void:
	if phase == "plant" and R != null and R.phase != "over":
		resign_ask = true
		_buzz(12)
		return
	close()

func _draw_resign() -> void:
	draw_rect(Rect2(-4000, -4000, 9000, 9000), Color(0.02, 0.0, 0.03, 0.72))
	_panel(RS_R, Color("#ff6b6b"), 0.97, 18)
	_t(Vector2(RS_R.get_center().x, RS_R.position.y + 70), "RESIGN THIS MATCH?", m.metal, 38, BONE, true)
	var rn: String = str(B.RIVALS.get(rival_id, {}).get("name", "The rival")) if B.RIVALS.has(rival_id) else "The rival"
	_t(Vector2(RS_R.get_center().x, RS_R.position.y + 124), "%s takes it. It counts as a loss." % rn, m.rocker, 22, Color(BONE, 0.85), true)
	draw_rect(RS_YES.grow(-3), Color(0.3, 0.05, 0.06, 0.95))
	_panel(RS_YES, Color("#ff6b6b"), 0.0, 14)
	_t(RS_YES.get_center() + Vector2(0, 11), "RESIGN", m.metal, 30, BONE, true)
	draw_rect(RS_NO.grow(-3), Color(0.05, 0.16, 0.1, 0.95))
	_panel(RS_NO, MINT, 0.0, 14)
	_t(RS_NO.get_center() + Vector2(0, 11), "PLAY ON", m.metal, 30, BONE, true)

func _tap(v: Vector2) -> void:
	if resign_ask:
		resign_ask = false
		if RS_YES.grow(6).has_point(v):
			_sfx("q_tap")
			sel = -1
			R.resign(0)
			_after_round()
		else:
			_sfx("q_tap", 0.1)
		return
	if phase == "gig":
		gig.t = maxf(float(gig.t), GIG_LEN)   # tap skips the after-show
		return
	if not ogc.is_empty():
		ogc.t = maxf(float(ogc.t), OGC_LEN - 0.45)   # tap skips to the end of the Overgod rising
		return
	if not show.is_empty() and _wide_land():
		# Nero 20 Dec 14:57: the card big in the middle, its back beside it; PLAY starts targeting
		var wr3 := _show_wide_rects()
		if (wr3[2] as Rect2).grow(8).has_point(v) and float(show.t) > 0.2:
			var hid := str(show.id)
			var why := _unplayable(hid)
			if why != "":
				_tip(why.capitalize() + ".", "Can't play it yet", (wr3[2] as Rect2).get_center() + Vector2(-200, -240))
				vial_shake = 1.0
				_sfx("q_tap", 0.3)
				return
			show = {}
			info = "Tap a glowing square to plant %s. Tap the card again to put it back." % B.card(hid).name
			_sfx("q_tap")
			return
		if ((wr3[0] as Rect2).has_point(v) or (wr3[1] as Rect2).has_point(v)) and float(show.t) > 0.3:
			return   # reading the card: taps on it do nothing
		show = {}
		sel = -1   # tapped outside: the card goes back to the hand, not chosen
		_sfx("q_tap", 0.15)
		return
	if not show.is_empty():
		if SHOWCASE_STYLE in ["flip", "flip_tags"] and _show_rect().has_point(v) and float(show.t) > 0.3:
			show.back = not bool(show.back)
			show.ft = 0.0
			_sfx("q_tap", 0.1)
			return
		show = {}   # the card goes back to the hand, still chosen
		_sfx("q_tap", 0.15)
		return
	if sel < 0 and drag.is_empty() and _tap_lane(v):
		return
	if wardrobe:
		_tap_wardrobe(v)
		return
	if friends_open:
		_tap_friends(v)
		return
	if phase == "pick" and _pick_v2():
		var wk := 1.2 if _pick_wide() else 1.0
		if v.distance_to(_pk_back()) < 44.0 * wk:
			_sfx("q_tap")
			close()
			return
		if v.distance_to(_pk_friend()) < 38.0 * wk:
			friends_open = true
			friend_msg = ""
			_sfx("q_open")
			return
		var you_hit := v.distance_to(_pk_you()) < 38.0
		if _pick_wide():
			var sw := _pk_side_w()
			you_hit = Rect2(_pk_l(), 470.0, sw, minf(sw, 460.0)).has_point(v)
		if you_hit:
			wardrobe = true
			_sfx("q_open")
			return
		var bids: Array = B.ARCHETYPES.keys()
		if PICK_STYLE == "banners":
			if v.distance_to(_pk_pen()) < 36.0 * wk or _pk_deck().has_point(v):
				_sfx("q_open")
				m.show_decks(_pick_band())
				return
			if _pk_fight().grow(8).has_point(v):
				start(_pick_band())
				return
			for i in bids.size():
				if _ban_rect(i).has_point(v):
					if str(bids[i]) == _pick_band():
						start(str(bids[i]))
					else:
						pick_sel = str(bids[i])
						_sfx("q_tap", 0.1)
					return
			return
		for i in bids.size():
			if v.distance_to(_pick_pen(i)) < 30.0 or _pick_tag(i).has_point(v):
				_sfx("q_open")
				m.show_decks(str(bids[i]))
				return
			if _pick_card(i).has_point(v):
				start(bids[i])
				return
		return
	if phase == "pick" and FRIEND_R.has_point(v):
		friends_open = true
		friend_msg = ""
		_sfx("q_open")
		return
	if phase == "pick" and HL_R.has_point(v) and not bool(m.save.get("dev_classic", false)):
		_sfx("q_open")
		m.show_decks(str(m.save.get("battle_arch", "doom")))
		return
	if phase == "pick" and HL_R.has_point(v):
		var n := _headliners().size()
		if n > 0:
			m.save["headliner_i"] = (int(m.save.get("headliner_i", 0)) + 1) % (n + 1)
			m._write_save()
			_sfx("q_tap", 0.15)
		return
	if phase == "pick" and GARD_R.grow(10).has_point(v):
		wardrobe = true
		_sfx("q_open")
		return
	if LABELS and phase in ["plant", "rival"] and sel < 0 and drag.is_empty():
		var lb := _label_hit(v)
		if lb != "":
			if lb != "*":
				_tip(lb)
			_sfx("q_tap", 0.1)
			return
	if HDR_V2 and phase in ["plant", "fight", "over"] and not (phase == "over" and OVER_V2) and _hdr_v(v).y < 112.0 and not _sd() and (not _wide_land() or absf(v.x - VW / 2.0) < VW / 2.0 * WIDE_UI):
		var ht := _hdr_hit(_hdr_v(v))
		if ht != "":
			if ht == "back" and phase in ["plant", "over"]:
				_sfx("q_tap")
				_back()
			elif ht != "back":
				_tip(ht)
			return
	if BACK_R.has_point(v) and phase in ["pick", "plant", "over"] and not (phase == "over" and _over_wide()):
		_sfx("q_tap")
		_back()
		return
	match phase:
		"pick":
			var ids: Array = B.ARCHETYPES.keys()
			for i in ids.size():
				if _arch_rect(i).has_point(v):
					start(ids[i])
					return
		"plant":
			_tap_plant(v)
		"fight":
			if not cut.is_empty():
				cut.t = maxf(cut.t, 99.0)
			elif SPEED_R.grow(6).has_point(v):
				m.save["fight_speed"] = 1 if int(m.save.get("fight_speed", 1)) == 2 else 2
				_sfx("q_tap", 0.1)
				_buzz(15)
			elif SKIP_R.grow(6).has_point(v):
				clock += 99.0
				_buzz(15)
		"round":
			t_phase = 99.0
		"over":
			if OVER_V2 and R.overgod < 0 and not _sd():
				if v.distance_to(_over_back_c()) < 46.0:
					_sfx("q_tap")
					_back()
					return
				if match_text != "" and _over_log_r().has_point(v):
					DisplayServer.clipboard_set(match_text)
					log_copied = 3.0
					_sfx("q_tap")
					_buzz(15)
					return
				if _over_again_r().grow(6).has_point(v):
					if not story.is_empty():
						close()
					else:
						open()
				return
			if LOG_R.has_point(v):
				DisplayServer.clipboard_set(match_text)
				log_copied = 3.0
				_sfx("q_tap")
				_buzz(15)
				return
			if Rect2(VW / 2 - 150, 1040, 300, 80).has_point(v):
				if not story.is_empty():
					close()
				else:
					open()

func _row_rect(i: int, n: int) -> Rect2:
	var h := minf(150.0, (LIST_BOT - LIST_TOP) / maxf(n, 1))
	return Rect2(18, LIST_TOP + i * h, VW - 36, h - 8)

func _any_playable() -> bool:
	for id in R.side[0].hand:
		if B.cost(id) <= R.side[0].water:
			return true
	return false

func _tap_plant(v: Vector2) -> void:
	var hand: Array = R.side[0].hand
	if pmode == "strip" and v.distance_to(_auto_c()) < 36.0 * _uik() * (1.25 if _wide_land() else 1.0) and not _sd() and R.phase != "patches":
		auto_run = not auto_run
		auto_t = 0.0
		sel = -1
		show = {}
		_sfx("q_tap")
		return
	if pmode == "strip" and v.distance_to(_hide_c()) < 34.0:
		hand_hidden = not hand_hidden
		sel = -1
		show = {}
		_sfx("q_tap")
		return
	if UNDO_R.has_point(v) and not undo_stack.is_empty():
		undo()
		pmode = _home()
		return
	if pmode == "cards" and not FIGHT_R.has_point(v):
		if SEE_R.has_point(v):
			pmode = "board"
			_sfx("q_tap")
			return
		if PLAY_R.has_point(v) or CARD_F.has_point(v):
			_choose_focus()
			return
		if v.x < 140 and v.y > 200 and v.y < 720:
			_swipe(-1)
			return
		if v.x > VW - 140 and v.y > 200 and v.y < 720:
			_swipe(1)
			return
		if OUTFIT_R.has_point(v) and focus_i < hand.size() and B.card(hand[focus_i]).has("species"):
			var fsp: String = B.card(hand[focus_i]).species
			var outs := _outfits(fsp)
			if outs.size() > 1:
				var sk: Dictionary = m.save.get("skins", {})
				var cur: int = outs.find(str(sk.get(fsp, "")))
				sk[fsp] = outs[(cur + 1) % outs.size()]
				m.save["skins"] = sk
				m._write_save()
				_sfx("riff", 0.05)
			return
		for i in hand.size():
			if false and _row_rect(i, hand.size()).has_point(v):
				var cd := B.card(hand[i])
				if B.cost(hand[i]) > R.side[0].water:
					info = "Not enough water for %s this round." % cd.name
					vial_shake = 1.0
					_float(v, "NEED %d WATER" % B.cost(hand[i]), WATER)
					_sfx("q_tap", 0.3)
					return
				sel = i
				pmode = "place"
				info = "Tap a glowing square to play %s." % cd.name
				if R.fallback(0, hand[i]):
					info = "%s has no target: tap an empty square of yours to bank +1 water for next round." % cd.name
				_sfx("q_tap")
				return
		return
	if pmode == "board" and CARDS_R.has_point(v):
		pmode = "cards"
		_sfx("q_tap")
		return
	if pmode == "place" and CHANGE_R.has_point(v):
		pmode = "cards"
		sel = -1
		_sfx("q_tap")
		return
	var top := -1
	# Nero 14:29 "why can't I plant Pitcher Plant on the back row?": the chosen card pops up over the
	# lower half of your back row, so a tap there toggled the card off. With a card chosen, a square wins.
	var on_sq := sel >= 0 and not _cell_under(v).is_empty() and not _fan_rect(sel, hand.size()).grow(-60).has_point(v)
	if pmode == "strip" and not hand_hidden and not on_sq and not FIGHT_R.has_point(v) and not (UNDO_R.has_point(v) and not undo_stack.is_empty()):
		for i in hand.size():
			if _card_rect(i, hand.size()).has_point(v):
				top = i
	for i in hand.size():
		if pmode == "strip" and i == top:
			var from := _fan_rect(i, hand.size())
			var from_a := _fan_angle(i, hand.size())
			sel = -1 if sel == i else i
			insp = []
			show = {}
			if sel >= 0 and SHOWCASE and ((HAND_LAYOUT == "fan" and not _pc()) or _wide_land()):
				show = {"id": str(hand[i]), "t": 0.0, "from": from, "a": from_a, "back": false, "ft": 0.0}
				_sfx("q_open", 0.1)
			if sel >= 0:
				var cd := B.card(hand[i])
				info = "%s (%d water): %s" % [cd.name, cd.cost, cd.text]
				if cd.cost > R.side[0].water:
					info = "Not enough water for %s this round." % cd.name
					vial_shake = 1.0
				elif R.fallback(0, hand[i]):
					info = "%s has no target. Play it on an empty square of yours to bank +1 water for next round." % cd.name
			_sfx("q_tap")
			return
	if UNDO_R.has_point(v) and not undo_stack.is_empty():
		undo()
		return
	if FIGHT_R.has_point(v) and R.phase == "patches":
		# Nero 22:52: patches have a phase of their own; START ROUND brings the hand back
		R.end_patches()
		sel = -1
		undo_stack.clear()
		info = "Round 1. Drag a card onto a glowing square (hold a card to read it). Then FIGHT!"
		_sfx("slam", 0.02)
		return
	if FIGHT_R.has_point(v):
		# logs thread 15:49: four round-1 losses with an empty board; warn once per round
		if not _has_fighter() and not fight_warned and not (_sd() and not _last_turn()):
			fight_warned = true
			_float(FIGHT_R.get_center() + Vector2(-120, -70), "NO FIGHTERS ON YOUR SIDE", Color("#ff9a8a"), false)
			info = "No fighters on your side: you lose this round at once. Plant a fighter, or press FIGHT! again to go anyway."
			_sfx("q_tap", 0.3)
			_buzz(20)
			return
		fight_warned = false
		sel = -1
		undo_stack.clear()
		_sfx("slam", 0.02)
		if _sd() and _last_turn():
			battle_event.emit("fight")
			_bark("fight")
		var before: Array = []
		for p in R.plants(1):
			before.append(p)
		var rh_before: Array = R.side[1].hand.duplicate()
		if R.rival_last():
			R.bot_plan(1)
		sd_adv = false
		if _sd() and not _last_turn():
			# grey-box order: on turns 1-3 the rival plants FIRST, so the next turn starts now and the
			# rival's moves for it are what the "rival" beat shows
			R.next_turn()
			sd_adv = true
		if _sd():
			for hid in rh_before:
				if _payoff_id(str(hid)) and R.side[1].hand.count(hid) < rh_before.count(hid):
					_payoff_moment(str(hid), 1)
					break
		rival_new.clear()
		for p in R.plants(1):
			if not (p in before):
				rival_new.append(p)
		phase = "rival"
		t_phase = 0.0
		info = ("%s plants..." % _rname()) if not rival_new.is_empty() else ("%s holds back." % _rname())
		return
	# Nero 13:11: with no card chosen, tapping a plant shows it in the inspect panel
	if sel < 0:
		for s3 in 2:
			for y3 in B.ROWS:
				for x3 in B.COLS:
					var p3: Vector2i = R.anchor(s3, Vector2i(x3, y3))
					if _cell(s3, Vector2i(x3, y3)).grow(4).has_point(v) and not R.at(s3, p3).is_empty():
						insp = [] if insp == [s3, p3] else [s3, p3]
						_sfx("q_tap")
						return
		if not insp.is_empty():
			insp = []
			return
	for s in 2:
		for y in B.ROWS:
			for x in B.COLS:
				var p := Vector2i(x, y)
				if not _cell(s, p).has_point(v):
					continue
				p = R.anchor(s, p)
				if sel >= 0:
					var id: String = hand[sel]
					var fb: bool = R.fallback(0, id)
					var foe: bool = str(B.card(id).get("target", "")).begins_with("foe") and not fb
					var none: bool = str(B.card(id).get("target", "")) == "none" and not fb
					if (s == 1) != foe and not none:
						_refuse(s, p, "PLAY IT ON THE RIVAL'S SIDE" if foe else "PLAY IT ON YOUR SIDE")
						return
					# Nero 13:48 + 14:30: a plant shows its reach and damage first; tap again to confirm
					if B.POSITIONS and s == 0 and (id.begins_with("sow_") or id.begins_with("hl_")) and R.direct(0, id, p) and R.can_play(0, id, p) and R.at(0, p).is_empty() and not B.is_flower(B.card(id).species) and pend != p:
						pend = p
						var pv: Dictionary = R.preview(0, p, B.card(id).species, 1 if id.begins_with("hl_") else 0)
						var rs := B.reach(B.card(id).species)
						info = "%s row, %s: %s Hits for %d%s. Tap the square again to plant." % [B.ROW_NAME[p.y].capitalize(), B.REACH_NAME[rs].capitalize(), B.REACH_HELP[rs], pv.atk, (" (%+d for the row)" % pv.row) if pv.row != 0 else ""]
						_sfx("q_tap")
						return
					pend = Vector2i(-1, -1)
					# logs thread 15:49: a 3+ water card dropped where it does nothing gets buried; ask first
					if not foe and B.cost(id) >= 3 and R.can_play(0, id, p) and not R.direct(0, id, p) and bury_ok != p:
						bury_ok = p
						var why2 := "%s HAS NO TARGET HERE" % str(B.card(id).name).to_upper()
						_float(_cell(s, p).get_center() + Vector2(0, -30), "TAP AGAIN TO BANK IT", Color("#ffd27a"), false)
						info = "%s. Banking it spends %d water for 1 water next round. Tap the square again if you mean it." % [why2.capitalize(), B.cost(id)]
						_sfx("q_tap", 0.3)
						return
					bury_ok = Vector2i(-1, -1)
					var snap := _snapshot()
					var what: String = R.play(0, sel, p)
					if what != "":
						undo_stack.append(snap)
						_played(what, 1 if foe else 0, p, id)
						if _sd() and _payoff_id(id):
							_payoff_moment(id, 0)
						sel = -1
						pmode = "strip" if FAN_HAND else ("cards" if _any_playable() else "board")
						focus_i = 0
						info = "Play another card, or FIGHT!" if _any_playable() else "Out of water. Press FIGHT!"
					else:
						_refuse(s, p, _why_not(id, s, p))
					return
				var c: Dictionary = R.at(s, p)
				if c.is_empty():
					if R.tile(p) != "":
						info = "%s: %s" % [B.TILES[R.tile(p)].name, B.TILES[R.tile(p)].help]
					elif R.side[s].graves.has(p):
						info = "Pot of Shame. " + B.GRAVE_HELP
					if LABELS and info != "" and (R.tile(p) != "" or R.side[s].graves.has(p)):
						_tip(info)   # the ribbon line is small: special squares explain themselves big
					return
				if not c.is_empty():
					var st: Dictionary = R.stats(s, p)
					var u: Dictionary = B.UNIT[c.sp]
					info = "%s (%s, %s). %d health, %d attack. %s" % [B.display_name(c), B.STAGES[c.stage], D.TYPES[D.SPECIES[c.sp].type].name, st.hp, st.atk, u.help]
					if c.get("guest", false):
						info = "Guest of the Standing Ovation: leaves after this round's fight. " + info
					if u.has("ult"):
						info += " Ultimate %s: %s" % [u.ult, u.ult_help]
				return

## UX audit P7 (Nero 17 Dec 19:18): every element that had no on-screen meaning explains itself
## when tapped (the header crests, pips and weather already did): the forecast plaque and both
## water vials. LABELS false = 0.18.36 behaviour.
static var LABELS := true
## the main toast is drawn under the battle, so labels get their own plate on top of the board.
## Nero 19:31 "the square looks so bad": TIP_STYLE "tag" iron tag + gilded title / "note" parchment
## pinned under the thing tapped / "enamel" black enamel plate, gold rim, icon in a pewter socket.
static var TIP_STYLE := "enamel"
var tip := ""
var tip_title := ""
var tip_icon := ""
var tip_at := Vector2(-1, -1)
var tip_t := 0.0
func _tip(s: String, ttl := "", at := Vector2(-1, -1), icon := "") -> void:
	if ttl == "" and s.find(": ") > 0 and s.find(": ") < 34:
		ttl = s.substr(0, s.find(": "))
		s = s.substr(s.find(": ") + 2)
	tip = s
	tip_title = ttl
	tip_at = at
	tip_icon = icon
	tip_t = clampf(2.0 + s.length() / 25.0, 3.0, 8.0)

func _draw_tip() -> void:
	if tip_t <= 0.0 or tip == "":
		return
	var a := minf(1.0, tip_t * 3.0)
	var fs := 21
	var w := 560.0
	var ico := _tex(tip_icon) if tip_icon != "" else null
	var padl := 26.0 + (70.0 if TIP_STYLE == "enamel" and ico != null else 0.0) + (62.0 if TIP_STYLE == "tag" else 0.0)
	var bw := w - padl - 26.0
	var bh: float = m.body.get_multiline_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, bw, fs).y
	var th := 40.0 if tip_title != "" else 0.0
	var h := bh + th + 34.0
	var y := 236.0
	if tip_at.x >= 0.0:
		y = tip_at.y + 28.0
		if y + h > MID_Y + 330.0:
			y = tip_at.y - h - 28.0
	y = clampf(y, 120.0, VH - h - 40.0)
	var x := clampf((tip_at.x if tip_at.x >= 0.0 else VW / 2.0) - w / 2.0, 14.0, VW - 14.0 - w)
	var r := Rect2(x, y, w, h)
	var ink := Color(BONE, a)
	match TIP_STYLE:
		"tag":
			_iron_tag(r, a, false)
			ink = Color(0.05, 0.02, 0.04, a)
		"note":
			var bt := _tex("battle/ui/bubble_9slice.png")
			if tip_at.x >= 0.0:
				# a little tail up to the thing tapped
				var tx := clampf(tip_at.x, r.position.x + 30.0, r.end.x - 30.0)
				var up := tip_at.y < r.position.y
				var ty := r.position.y if up else r.end.y
				draw_colored_polygon(PackedVector2Array([Vector2(tx - 16, ty), Vector2(tx + 16, ty), Vector2(tx, ty + (-22.0 if up else 22.0))]), Color("#f1e4c8", a))
			if bt != null:
				_nine(bt, Rect2(r.position, r.size + Vector2(0, 30)), [80, 40, 40, 75], 0.42, Color(1, 1, 1, a))
			else:
				var sb0 := StyleBoxFlat.new()
				sb0.bg_color = Color("#f1e4c8", a)
				sb0.set_corner_radius_all(14)
				draw_style_box(sb0, r)
			ink = Color("#2a1a2a", a)
		_:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.05, 0.02, 0.04, 0.97 * a)
			sb.border_color = Color("#e8c15e", a)
			sb.set_border_width_all(3)
			sb.set_corner_radius_all(6)
			sb.shadow_color = Color(0, 0, 0, 0.55 * a)
			sb.shadow_size = 10
			draw_style_box(sb, r)
			draw_rect(r.grow(-7), Color("#e8c15e", 0.35 * a), false, 1.0)
			for q in [r.position + Vector2(12, 12), Vector2(r.end.x - 12, r.position.y + 12), Vector2(r.position.x + 12, r.end.y - 12), r.end - Vector2(12, 12)]:
				draw_circle(q, 3.5, Color("#8a7a52", a))
				draw_circle(q - Vector2(1, 1), 1.4, Color(1, 1, 1, 0.6 * a))
			if ico != null:
				var c := Vector2(r.position.x + 52.0, r.position.y + minf(r.size.y / 2.0, 56.0))
				_socket(c, 66.0)
				draw_texture_rect(ico, Rect2(c - Vector2(22, 22), Vector2(44, 44)), false, Color(1, 1, 1, a))
	var ty0 := r.position.y + 17.0
	if tip_title != "":
		if TIP_STYLE == "note":
			_t(Vector2(r.position.x + padl, ty0 + 24.0), tip_title.to_upper(), m.metal, 24, Color("#5a1a22", a), false)
		else:
			_gild(Vector2(r.position.x + padl + m.metal.get_string_size(tip_title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x / 2.0, ty0 + 25.0), tip_title.to_upper(), m.metal, 26, true)
	draw_multiline_string(m.body, Vector2(r.position.x + padl, ty0 + th + fs), tip, HORIZONTAL_ALIGNMENT_LEFT, bw, fs, -1, ink)

func _rival_vial_wide() -> Rect2:
	return Rect2(-wing + WIDE_M / 2.0 - 20.0, _ry() + 20.0, 40, (_grid_h() - 10.0) * 0.8)
func _vial_rect(who: int) -> Rect2:
	if who == 0:
		return VIAL
	if _wide_land():
		return _rival_vial_wide()
	if CLOSE_V2 and _beds() and (not _wide() or _pc()):
		return Rect2(4, _ry() + 20.0, 40, (_grid_h() - 10.0) * 0.8)
	return Rect2(VW - VIAL.end.x, VIAL.position.y - 520, VIAL.size.x, VIAL.size.y * 0.7)

func _label_hit(v: Vector2) -> String:
	if R == null or R.side.size() < 2:
		return ""
	if _vial_rect(0).grow(8).has_point(v):
		_tip("%d left this round. A card costs the number in its blue drop. It refills to %d next round." % [int(R.side[0].water), int(R.water_for(R.round_i + 1))], "Your water", Vector2(_vial_rect(0).position.x - 200, _vial_rect(0).position.y + 10), "battle/cards_ui/badge_cost.png")
		return "*"
	if _vial_rect(1).grow(8).has_point(v):
		_tip("%d left. The rival spends it on their own cards." % int(R.side[1].water), "%s's water" % _rname(), Vector2(_vial_rect(1).end.x + 200, _vial_rect(1).position.y + 10), "battle/cards_ui/badge_cost.png")
		return "*"
	if phase == "plant" and not fc.is_empty() and Rect2(40, 126, 640, 100).has_point(_hdr_v(v)):
		var l: Array = fc.get("left", [0, 0])
		var h: Array = fc.get("hp", [0, 0])
		_tip("You'd end with %d plants standing (sprout) and %d health (leaf); %s with %d and %d. It changes as you play." % [int(l[0]), int(h[0]), _rname(), int(l[1]), int(h[1])], "If you fight now", Vector2(360, 196), "battle/cards_ui/icon_grow.png")
		return "*"
	return ""

## Nero 14:29 ("why can't I plant Pitcher Plant on the back row? on the Heap Stack?"): a refused play
## always says why, on the square itself and in the info line.
func _why_not(id: String, s: int, p: Vector2i) -> String:
	var cd := B.card(id)
	if _payoff_locked(id):
		return "NEEDS " + _payoff_needs(id) + " PLAYED FIRST"
	if B.cost(id) > int(R.side[0].water):
		return "NEED %d WATER (YOU HAVE %d)" % [B.cost(id), int(R.side[0].water)]
	var ss := s
	var t: String = R.tile(p)
	var c: Dictionary = R.at(ss, p)
	if id.begins_with("sow_") or id.begins_with("hl_"):
		if c.is_empty():
			if t != "" and not bool(B.TILES[t].plant):
				return "%s: NOTHING CAN BE SOWN HERE" % str(B.TILES[t].name).to_upper()
			if R.side[ss].weeds.has(p):
				return "WEEDS: BLOCKED THIS ROUND"
		else:
			if c.sp != str(cd.get("species", "")):
				return "TAKEN: ONLY ITS TWIN MERGES HERE"
			if int(c.stage) >= 5:
				return "ALREADY A GOD"
			if str(c.get("sp2", "")) != "":
				return "A HYBRID CAN'T MERGE"
			return "THE HEADLINER CAN'T MERGE"
	if R.has_target(0, id):
		return "NOT A TARGET FOR %s" % str(cd.name).to_upper()
	return "BANK IT ON AN EMPTY SQUARE OF YOURS"

func _refuse(s: int, p: Vector2i, why: String) -> void:
	var w2: float = m.rocker.get_string_size(why, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x / 2.0 + 16.0
	var at := _cell(s, p).get_center() + Vector2(0, -30)
	at.x = clampf(at.x, w2, VW - w2)
	_float(at, why, Color("#ff9a8a"), false)
	info = why.capitalize() + "."
	_sfx("q_tap", 0.3)
	_buzz(20)
	if why.begins_with("NEED"):
		vial_shake = 1.0

func _played(what: String, s: int, p: Vector2i, id: String) -> void:
	var to := _cell(s, p).get_center()
	var from := Vector2(VW / 2.0, 1100.0)
	if FAN_HAND and pmode == "strip" and sel >= 0 and sel < R.side[0].hand.size() + 1:
		from = _fan_rect(sel, R.side[0].hand.size() + 1).get_center()
	if not drag.is_empty():
		from = drag.v
	var cost := B.cost(id)
	for i in cost:
		drips.append({"t": -i * 0.06, "a": _vial_top(), "b": to})
	if m.reduce_motion:
		_played_fx(what, s, p, id)
		return
	casts.append({"what": what, "s": s, "p": p, "id": id, "t": -0.24, "fired": false, "from": from, "to": to, "kind": _cast_kind(what, id)})
	_sfx("q_tap", 0.12)

## Nero 12:55-12:56: a card landing must feel like a high-quality card game: hit-stop, an impact
## frame, a screen flash (light for growth/water/frost, dark for slash/vines/dirt), shake, bloom, and a
## punchy sound of its own (assets/audio/cast_<kind>.wav, tools/cast_sfx.py).
const DARK_KINDS := ["slash", "vines", "dirt"]
func _card_impact(kind: String, s: int, p: Vector2i) -> void:
	var big := kind == "column_big"
	cflash = {"col": CAST_TINT.get(kind, BONE), "t": 0.0, "dark": kind in DARK_KINDS, "at": _cell(s, p).get_center(), "big": big}
	_sfx("cast_" + kind, 0.04)
	if m.reduce_motion:
		return
	freeze = 0.11 if big else 0.07
	shake = maxf(shake, 0.75 if big else (0.5 if kind in DARK_KINDS else 0.32))
	_buzz(45 if big else 25)

func _draw_flash() -> void:
	if cflash.is_empty():
		return
	var u: float = clampf(float(cflash.t) / 0.55, 0.0, 1.0)
	var col: Color = cflash.col
	var at: Vector2 = cflash.at
	var calm := 0.5 if m.reduce_motion else 1.0
	var vr := Rect2(-boff / k, get_viewport_rect().size / k + Vector2(4, 4))
	if freeze > 0.0 and not m.reduce_motion:
		# the impact frame: a held beat of light or dark with soft tapered streaks at the square
		var hot := col.lerp(Color.WHITE, 0.55)
		if cflash.dark:
			draw_rect(vr, Color(0.01, 0.0, 0.02, 0.62))
		else:
			draw_rect(vr, Color(hot, 0.22))
		var n := 10 if cflash.big else 8
		for i in n:
			var a := TAU * (i + 0.5 * (i % 2)) / float(n) + float(cflash.t) * 2.0
			var ln := (300.0 if i % 2 == 0 else 190.0) * (1.4 if cflash.big else 1.0)
			var w := 0.11 if i % 2 == 0 else 0.07
			var tip := at + Vector2.from_angle(a) * ln
			var base_c := Color(Color.WHITE if not cflash.dark else col.lightened(0.2), 0.75)
			draw_polygon(PackedVector2Array([at + Vector2.from_angle(a - w) * 30.0, tip, at + Vector2.from_angle(a + w) * 30.0]),
				PackedColorArray([base_c, Color(col, 0.0), base_c]))
		for i in 6:
			var rr := 26.0 + i * 16.0
			draw_circle(at, rr, Color(hot if i < 2 else col, 0.5 - i * 0.07))
		draw_circle(at, 18.0, Color.WHITE)
		return
	var e := pow(1.0 - u, 2.0) * calm
	if cflash.dark:
		draw_rect(vr, Color(0.02, 0.0, 0.03, 0.42 * e))
		# tinted vignette closing in from the edges
		for i in 6:
			var g := 70.0 * (6 - i)
			draw_rect(Rect2(vr.position, Vector2(vr.size.x, g)), Color(col.darkened(0.3), 0.05 * e))
			draw_rect(Rect2(vr.position.x, vr.end.y - g, vr.size.x, g), Color(col.darkened(0.3), 0.05 * e))
		draw_circle(at, 60.0 + 90.0 * u, Color(col, 0.35 * e))
	else:
		draw_rect(vr, Color(col.lerp(Color.WHITE, 0.4), 0.16 * e))
		for i in 5:
			draw_circle(at, (80.0 + 200.0 * u) * (1.0 - i * 0.17), Color(col.lerp(Color.WHITE, 0.3), 0.09 * e))
	# a shockwave ring
	draw_arc(at, 40.0 + 360.0 * u, 0, TAU, 64, Color(col.lerp(Color.WHITE, 0.5), 0.8 * (1.0 - u) * calm), 6.0 * (1.0 - u) + 1.0)
	if cflash.big:
		draw_arc(at, 20.0 + 520.0 * u, 0, TAU, 64, Color(GOLD, 0.6 * (1.0 - u) * calm), 4.0)

## Nero 12:52: spells get real painted 2D props and characters that act on the board for a moment.
## Art by GPT Images through art desk 3 (assets/battle/spells/<id>/). Each entry: the frames it cycles,
## where it stands (beside or on the square, or mid-board), how it moves, its effect sprite and how long.
const SPELL_ART := {
	"overgrow": {"frames": ["gnome_a", "gnome_b"], "fps": 3.0, "at": "beside", "h": 230.0, "move": "bob", "fx": "growth_burst", "fx_mode": "rise", "fx_at": 0.55, "life": 1.9},
	"ripen": {"frames": ["cauldron_a", "cauldron_b"], "fps": 5.0, "at": "beside", "h": 200.0, "move": "bubble", "fx": "ripe_orb", "fx_mode": "lob", "fx_at": 0.7, "life": 2.0},
	"baptise": {"frames": ["choirboy_a", "choirboy_b", "choirboy_c"], "seq": true, "fps": 2.4, "at": "beside", "h": 220.0, "move": "bob", "fx": "water_drops", "fx_mode": "rain", "fx_at": 0.85, "life": 1.9},
	"mosh": {"frames": ["mosher1_a", "mosher1_b"], "frames2": ["mosher2_a", "mosher2_b"], "fps": 6.0, "at": "pair", "h": 200.0, "move": "jump", "fx": "dust_cloud", "fx_mode": "puff", "fx_at": 0.3, "life": 2.0},
	"fuse": {"frames": ["vines_a", "vines_b", "vines_c"], "seq": true, "fps": 3.2, "at": "on", "h": 240.0, "move": "sway", "fx": "weld_spark", "fx_mode": "flash", "fx_at": 0.95, "life": 1.8},
	"anthem": {"frames": ["amp_a", "amp_b"], "fps": 4.0, "at": "beside", "h": 190.0, "move": "thump", "fx": "note_puffs", "fx_mode": "float", "fx_at": 0.35, "life": 2.0},
	"seed_burst": {"frames": ["sack_a", "sack_b"], "seq": true, "fps": 2.0, "at": "mid", "h": 220.0, "move": "shake", "fx": "seeds", "fx_mode": "spray", "fx_at": 0.5, "life": 1.9},
	"frost": {"frames": ["wolf_a", "wolf_b"], "seq": true, "fps": 1.6, "at": "beside", "h": 130.0, "move": "bob", "fx": "ice_block", "fx_mode": "flash", "fx_at": 0.75, "life": 1.9},
	"uproot": {"frames": ["hand_a", "hand_b", "hand_c"], "seq": true, "fps": 2.6, "at": "on", "h": 220.0, "move": "rise", "fx": "dirt_clods", "fx_mode": "spray", "fx_at": 0.8, "life": 1.8},
	"reaper": {"frames": ["reaper_a", "reaper_b", "reaper_c"], "seq": true, "fps": 2.6, "at": "beside", "h": 220.0, "move": "bob", "fx": "petal_swirl", "fx_mode": "float", "fx_at": 0.8, "life": 1.9},
	"black_hail": {"frames": ["cloud_a", "cloud_b"], "seq": true, "fps": 1.8, "at": "above", "h": 210.0, "move": "sway", "fx": "hailstone", "fx_mode": "rain", "fx_at": 0.6, "life": 2.0},
	"weeds": {"frames": ["weeds_a", "weeds_b"], "seq": true, "fps": 2.2, "at": "on", "h": 200.0, "move": "rise", "fx": "", "fx_mode": "", "fx_at": 9.0, "life": 1.8},
}

func _spell_act(id: String, s: int, p: Vector2i) -> void:
	if not SPELL_ART.has(id) or m.reduce_motion:
		return
	var a: Dictionary = SPELL_ART[id]
	if _tex("battle/spells/%s/%s.png" % [id, a.frames[0]]) == null:
		return
	var r := _cell(s, p)
	var c := r.get_center()
	var at := Vector2(c.x, r.end.y)
	var flip := false
	match a.at:
		"beside":
			# stand on the side with more room, facing the square
			# the painted actors face right: one standing right of the square is mirrored to face it
			flip = c.x > VW / 2.0
			at = Vector2(c.x + (r.size.x * 1.05 if flip else -r.size.x * 1.05), r.end.y + 6.0)
		"mid":
			var row_mid := _cell(s, Vector2i(B.COLS / 2, 1))
			at = Vector2(VW / 2.0, row_mid.end.y)
		"pair":
			at = Vector2(c.x, r.end.y + 4.0)
		"above":
			at = Vector2(c.x, r.position.y - 20.0)
	acts.append({"id": id, "t": 0.0, "at": at, "sq": c, "flip": flip, "fxd": false, "s": s, "z": minf((1.3 if s == 1 else 1.0) * _fxk(), 2.2)})

func _tick_acts(dt: float) -> void:
	for a in acts:
		a.t += dt
		var d: Dictionary = SPELL_ART[a.id]
		if not a.fxd and a.t >= d.fx_at:
			a.fxd = true
			_act_fx(a, d)
	acts = acts.filter(func(a): return a.t < float(SPELL_ART[a.id].life))

func _act_fx(a: Dictionary, d: Dictionary) -> void:
	if d.fx == "":
		return
	var tx := _tex("battle/spells/%s/%s.png" % [a.id, d.fx])
	if tx == null:
		return
	var sq: Vector2 = a.sq
	var n := 1
	match d.fx_mode:
		"rain", "puff", "float": n = 3
		"spray": n = 7
	for i in n:
		var f := {"p": sq, "v": Vector2.ZERO, "t": 0.0, "life": 0.9, "col": Color.WHITE, "sz": 2.6, "tex": tx, "rot": 0.0, "vr": 0.0, "g": 0.0, "kind": "tex"}
		match d.fx_mode:
			"rise":
				f.p = sq + Vector2(0, 10); f.v = Vector2(0, -60); f.sz = 3.4; f.life = 1.0
			"lob":
				f.p = a.at + Vector2(0, -110); f.v = (sq - f.p) / 0.5 + Vector2(0, -260); f.g = 1040.0; f.sz = 1.8; f.life = 0.55; f.vr = 4.0
			"rain":
				f.p = sq + Vector2(randf_range(-30, 30), -90 - i * 26); f.v = Vector2(0, 220); f.sz = 1.6; f.life = 0.6
			"puff":
				f.p = a.at + Vector2(randf_range(-70, 70), -10); f.v = Vector2(randf_range(-40, 40), -30); f.sz = 2.2; f.life = 1.1
			"flash":
				f.sz = 3.6; f.life = 0.5; f.vr = 2.0
			"float":
				f.p = a.at + Vector2(randf_range(-20, 20), -90); f.v = Vector2(randf_range(-30, 30) + (40 if a.flip else -40), -90); f.sz = 1.8; f.life = 1.3; f.vr = randf_range(-1, 1)
			"spray":
				f.p = a.at + Vector2(0, -90); f.v = Vector2.from_angle(randf_range(-PI * 0.9, -PI * 0.1)) * randf_range(260, 420); f.g = 620.0; f.sz = 1.3; f.life = 1.0; f.vr = randf_range(-6, 6)
		f.sz *= 1.5
		fx.append(f)

func _draw_acts() -> void:
	for a in acts:
		var d: Dictionary = SPELL_ART[a.id]
		var t: float = a.t
		if t < 0.0:
			continue
		var life: float = d.life
		# pop in with overshoot, pop out shrinking
		var sc := 1.0
		if t < 0.22:
			var q := t / 0.22
			sc = 1.0 + 0.18 * sin(q * PI) - (1.0 - q) * (1.0 - q)
		elif t > life - 0.28:
			sc = clampf((life - t) / 0.28, 0.0, 1.0)
		var alpha := clampf((life - t) / 0.2, 0.0, 1.0)
		var fr: Array = d.frames
		var fi := int(t * d.fps)
		fi = mini(fi, fr.size() - 1) if d.get("seq", false) else fi % fr.size()
		var off2 := Vector2.ZERO
		var rot := 0.0
		var sq := Vector2(1, 1)
		match d.move:
			"bob": off2.y = -absf(sin(t * 6.0)) * 6.0
			"bubble": sq = Vector2(1.0 + sin(t * 18.0) * 0.03, 1.0 - sin(t * 18.0) * 0.03)
			"jump": off2.y = -absf(sin(t * 9.0)) * 26.0
			"sway": rot = sin(t * 5.0) * 0.06
			"thump": sq = Vector2.ONE * (1.0 + maxf(0.0, sin(t * 25.0)) * 0.06)
			"shake": off2.x = sin(t * 40.0) * (3.0 if t > 0.35 else 0.0)
			"rise": off2.y = (1.0 - clampf(t / 0.35, 0.0, 1.0)) * 40.0
		var heads := [[fr, Vector2.ZERO, a.flip]]
		if d.at == "pair":
			heads = [[fr, Vector2(-80, 0), false], [d.frames2, Vector2(80, 0), true]]
		for hi in heads.size():
			var h: Array = heads[hi]
			var frames: Array = h[0]
			var tx := _tex("battle/spells/%s/%s.png" % [a.id, frames[fi % frames.size()]])
			if tx == null:
				continue
			var hh: float = d.h * float(a.get("z", 1.0))
			var ww := hh * tx.get_width() / float(tx.get_height())
			var o2 := off2
			if d.move == "jump" and hi == 1:
				o2.y = -absf(sin(t * 9.0 + 1.4)) * 26.0
			var base: Vector2 = a.at + h[1] + o2
			# ground shadow
			draw_set_transform(boff + base * k, 0.0, Vector2(k * sc, k * sc * 0.28))
			draw_circle(Vector2.ZERO, ww * 0.34, Color(0, 0, 0, 0.35 * alpha))
			var xs := -1.0 if h[2] else 1.0
			draw_set_transform(boff + base * k, rot, Vector2(k * sc * sq.x * xs, k * sc * sq.y))
			draw_texture_rect(tx, Rect2(-ww / 2.0, -hh, ww, hh), false, Color(1, 1, 1, alpha))
		draw_set_transform(boff, 0.0, Vector2(k, k))

## ---- Nero 13:15: the centre of the board becomes a stage during fights ----
## B: shots from both sides that cross the middle together collide in a clash burst; two ultimates in
##    flight at once lock into a tug-of-war beam. C: a forged-iron scoreboard tallies damage and KOs live,
##    calls hit chains and KOs in metal type. D: pyro jets, smoke and laser sweeps on big moments.
## E: projectiles fly bigger with glowing trails; a kill drops into slow motion for a beat.
func _check_clash(sh: Dictionary) -> void:
	for o in shots:
		if o == sh or o.get("side", 0) == sh.get("side", 0) or not o.get("crossed", false):
			continue
		if absf(float(o.get("cross_c", -9.0)) - float(sh.cross_c)) < 0.35:
			var at := Vector2((float(o.cross_x) + float(sh.cross_x)) / 2.0, MID_Y)
			var big: bool = sh.big or o.big
			clashes.append({"p": at, "t": 0.0, "big": big, "ca": TYPE_COL[D.SPECIES[sh.sp].type], "cb": TYPE_COL[D.SPECIES[o.sp].type]})
			_emit(at, 30 if big else 18, "spark", [GOLD, BONE, TYPE_COL[D.SPECIES[sh.sp].type], TYPE_COL[D.SPECIES[o.sp].type]], 420, 60, 0.9)
			_sfx("cast_slash", 0.08)
			shake = maxf(shake, 0.35)
			if not m.reduce_motion:
				freeze = maxf(freeze, 0.06)
			_stage_call("CLASH!", BONE)
			return

func _score_hit(side: int, amt: int, big: bool, kill: bool) -> void:
	if board_live.is_empty():
		return
	board_live.dmg[side] += amt
	board_live.pop[side] = 1.0
	if board_live.chain_side == side and clock - float(board_live.chain_t) < 1.4:
		board_live.chain_n += 1
	else:
		board_live.chain_side = side
		board_live.chain_n = 1
	board_live.chain_t = clock
	if kill:
		board_live.ko[side] += 1
		if not FEEL:
			_stage_call("KO!", Color("#ff5a4a") if side == 1 else GOLD)   # FEEL: the K.O. stamp on the plant says it
		if not m.reduce_motion and surfers.size() < 2:
			surfers.append({"t": 0.0, "dir": 1.0 if side == 0 else -1.0})
		_stage_fx("pyro", Color("#ff8a3a"))
		_stage_fx("smoke", BONE)
		if not m.reduce_motion:
			slowmo = 0.45
	elif int(board_live.chain_n) >= 3:
		_stage_call("%dx CHAIN!" % int(board_live.chain_n), GOLD if side == 0 else Color("#ff7a8a"))
	elif big:
		_stage_fx("smoke", BONE)

func _stage_call(txt: String, col: Color) -> void:
	if board_live.is_empty():
		return
	board_live.call = txt
	board_live.call_t = 0.0
	board_live.call_col = col

func _stage_fx(kind: String, col: Color) -> void:
	if m.reduce_motion and kind != "smoke":
		return
	match kind:
		"pyro":
			for x in [46.0, VW - 46.0]:
				pyro.append({"kind": "flame", "t": 0.0, "life": 0.9, "x": x, "col": col})
			_sfx("cast_column_big", 0.1)
		"smoke":
			for i in 5:
				pyro.append({"kind": "smoke", "t": -i * 0.05, "life": 1.6, "x": randf_range(120, VW - 120), "y": MID_Y + randf_range(-30, 40), "col": col, "vx": randf_range(-30, 30)})
		"lasers":
			for i in 4:
				pyro.append({"kind": "laser", "t": -i * 0.08, "life": 1.1, "x": 0.0 if i % 2 == 0 else VW, "col": col.lerp(Color.WHITE, 0.2 * (i / 2))})
		"confetti":
			pyro.append({"kind": "burst", "t": 0.0, "life": 1.0, "x": VW / 2.0, "col": col})
			for i in 40:
				pyro.append({"kind": "confetti", "t": 0.0, "life": 2.2, "x": randf_range(80, VW - 80), "y": MID_Y - 40, "vx": randf_range(-160, 160), "vy": randf_range(-520, -220), "col": [GOLD, Color("#ff6b8a"), LILAC, MINT][i % 4], "r": randf() * TAU})

func _tick_stage(dt: float) -> void:
	for c in clashes:
		c.t += dt
	clashes = clashes.filter(func(c): return c.t < 0.6)
	for f in pyro:
		f.t += dt
		if f.kind == "confetti" and f.t > 0.0:
			f.vy += 700.0 * dt
			f.x += f.vx * dt
			f.y += f.vy * dt
			f.r += dt * 6.0
	pyro = pyro.filter(func(f): return f.t < f.life)
	for fa in fans:
		fa.t += dt
		if fa.st == "fly":
			fa.vy += 1500.0 * dt
			fa.y += fa.vy * dt
			fa.x = clampf(fa.x + fa.vx * dt, 140.0, VW - 140.0)
			fa.rot += fa.vr * dt
			if fa.y >= 0.0 and fa.vy > 0.0:
				fa.y = 0.0
				fa.st = "idle"
				fa.rot = 0.0
				fa.t = 0.0
		elif hype > 0.3 or (not board_live.is_empty() and float(board_live.call_t) < 0.8):
			fa.st = "cheer"
		else:
			fa.st = "idle"
	for su in surfers:
		su.t += dt
	surfers = surfers.filter(func(su): return su.t < 2.4)
	if not board_live.is_empty():
		board_live.call_t += dt
		for i in 2:
			board_live.pop[i] = maxf(0.0, float(board_live.pop[i]) - dt * 3.0)

## Nero 06:31 15 Dec "Remove the little skeletons from the center: they reduce readability": the
## mid-board skeleton fans and crowd surfers are off (code kept; true brings them back)
static var MID_FANS := false

func _make_fans() -> void:
	fans.clear()
	surfers.clear()
	if not MID_FANS or _tex("battle/stage/fan1_idle.png") == null:
		return
	var xs := [158.0, 226.0, 292.0, 428.0, 494.0, 562.0]
	for i in xs.size():
		fans.append({"n": 1 + (i * 3 + 1) % 4, "x": xs[i] + randf_range(-8, 8), "x0": xs[i], "y": 0.0, "vy": 0.0, "vx": 0.0, "rot": 0.0, "vr": 0.0, "st": "idle", "t": randf() * 3.0, "flip": i >= 3})

func _knock_fans(x: float, big: bool) -> void:
	if m.reduce_motion:
		return
	for fa in fans:
		if fa.st != "fly" and absf(float(fa.x) - x) < (90.0 if big else 46.0):
			fa.st = "fly"
			fa.vy = -randf_range(520, 760) * (1.3 if big else 1.0)
			fa.vx = randf_range(-120, 120)
			fa.vr = randf_range(-9, 9)
			fa.y = -0.01
			_sfx("q_lift", 0.2)

func _draw_fans() -> void:
	if phase not in ["fight", "round"] or fans.is_empty():
		return
	for su in surfers:
		var tx := _tex("battle/stage/crowd_surf.png")
		if tx == null:
			continue
		var u: float = su.t / 2.4
		var x: float = lerpf(-120.0, VW + 120.0, u) if su.dir > 0 else lerpf(VW + 120.0, -120.0, u)
		var hh := 86.0
		var ww := hh * tx.get_width() / float(tx.get_height())
		var y := FAN_BASE - 22.0 - absf(sin(su.t * 7.0)) * 8.0
		draw_set_transform(boff + Vector2(x, y) * k, sin(su.t * 5.0) * 0.08, Vector2(k * (1.0 if su.dir > 0 else -1.0), k))
		draw_texture_rect(tx, Rect2(-ww / 2.0, -hh, ww, hh), false)
	draw_set_transform(boff, 0.0, Vector2(k, k))
	for fa in fans:
		var pose: String = fa.st
		var tx2 := _tex("battle/stage/fan%d_%s.png" % [int(fa.n), pose])
		if tx2 == null:
			continue
		var hh2 := 76.0
		var ww2 := hh2 * tx2.get_width() / float(tx2.get_height())
		var bob := 0.0
		match pose:
			"idle": bob = -absf(sin(float(fa.t) * 4.2)) * 4.0
			"cheer": bob = -absf(sin(float(fa.t) * 11.0)) * 12.0
		var base := Vector2(float(fa.x), FAN_BASE + float(fa.y) + bob)
		if pose != "fly":
			draw_set_transform(boff + Vector2(base.x, FAN_BASE) * k, 0.0, Vector2(k, k * 0.25))
			draw_circle(Vector2.ZERO, ww2 * 0.3, Color(0, 0, 0, 0.35))
		draw_set_transform(boff + base * k, float(fa.rot), Vector2(k * (-1.0 if fa.flip else 1.0), k))
		draw_texture_rect(tx2, Rect2(-ww2 / 2.0, -hh2, ww2, hh2), false)
	draw_set_transform(boff, 0.0, Vector2(k, k))

## The day's weather plays across the middle during the fight (painted: rain streaks, fog bank).
func _draw_stage_weather() -> void:
	match shown_weather:
		"rain":
			var tx := _tex("battle/stage/rain_streaks.png")
			if tx == null:
				return
			var hh := 300.0
			var ww := hh * tx.get_width() / float(tx.get_height())
			var off3 := fmod(t_phase * 520.0, hh)
			for col in range(int(VW / ww) + 2):
				for row in 3:
					draw_texture_rect(tx, Rect2(col * ww - 30.0 + fmod(t_phase * 40.0, ww * 0.2), 300.0 + row * hh - hh + off3, ww, hh), false, Color(0.8, 0.9, 1.0, 0.35))
		"fog":
			var tx2 := _tex("battle/stage/fog_bank.png")
			if tx2 == null:
				return
			var ww2 := 1100.0
			var hh2 := ww2 * tx2.get_height() / float(tx2.get_width())
			for i in 2:
				var x := fmod(t_phase * (24.0 + i * 14.0), ww2) - ww2 + i * 300.0
				for j in 2:
					draw_texture_rect(tx2, Rect2(x + j * ww2, MID_Y - hh2 * 0.5 + i * 60.0, ww2, hh2), false, Color(1, 1, 1, 0.32 - i * 0.08))

const SCORE_R := Rect2(196, 404, 328, 104)
## Nero 06:01 15 Dec "move the recap away from the center towards the top": the iron scoreboard
## hangs under the header (where the forecast tag sits while planting); calls stay mid-board
const SCORE_TOP := Rect2(196, 124, 328, 104)
func _draw_stage_back() -> void:
	if phase == "gig":
		_draw_gig_back()
	if phase not in ["fight", "round", "gig"] or board_live.is_empty():
		return
	_draw_stage_weather()
	_draw_fans()
	# laser sweeps from the top corners across the middle
	for f in pyro:
		if f.kind != "laser" or f.t < 0.0:
			continue
		var u: float = f.t / f.life
		var a := sin(u * PI)
		var src := Vector2(f.x, 96)
		var ang: float = (PI * 0.5 + (0.9 - 1.5 * u) * (1.0 if f.x < 1.0 else -1.0))
		var tip := src + Vector2.from_angle(ang) * 900.0
		draw_line(src, tip, Color(f.col, 0.18 * a), 26.0)
		draw_line(src, tip, Color(f.col, 0.5 * a), 8.0)
		draw_line(src, tip, Color(1, 1, 1, 0.7 * a), 2.0)
	# smoke under the shots
	for f in pyro:
		if f.kind != "smoke" or f.t < 0.0:
			continue
		var u2: float = f.t / f.life
		var r := 30.0 + 70.0 * u2
		var spf := _tex("battle/stage/smoke_puff.png")
		if spf != null:
			var sz2 := r * 2.2
			draw_texture_rect(spf, Rect2(Vector2(f.x + f.vx * f.t, f.y - 30.0 * f.t) - Vector2(sz2, sz2) / 2.0, Vector2(sz2, sz2 * spf.get_height() / float(spf.get_width()))), false, Color(1, 1, 1, 0.55 * (1.0 - u2)))
			continue
		draw_circle(Vector2(f.x + f.vx * f.t, f.y - 30.0 * f.t), r, Color(0.75, 0.68, 0.78, 0.22 * (1.0 - u2)))
		draw_circle(Vector2(f.x + f.vx * f.t + r * 0.4, f.y - 30.0 * f.t + 8.0), r * 0.7, Color(0.85, 0.78, 0.86, 0.16 * (1.0 - u2)))

func _draw_stage_front() -> void:
	if phase not in ["fight", "round", "gig"] or board_live.is_empty():
		return
	# ultimates in flight from both sides at once: a tug of war of two beams meeting in the middle
	var bigs := [null, null]
	for sh in shots:
		if sh.big and sh.t < sh.dur:
			bigs[int(sh.side)] = sh
	if bigs[0] != null and bigs[1] != null:
		var mid := Vector2(VW / 2.0 + sin(t_phase * 9.0) * 40.0, MID_Y)
		for i in 2:
			var sh2: Dictionary = bigs[i]
			var c2: Color = TYPE_COL[D.SPECIES[sh2.sp].type]
			draw_line(sh2.a, mid, Color(c2, 0.35), 22.0)
			draw_line(sh2.a, mid, Color(c2.lerp(Color.WHITE, 0.5), 0.9), 6.0)
		draw_circle(mid, 26.0 + 6.0 * sin(t_phase * 30.0), Color(1, 1, 1, 0.9))
	# clash bursts
	for c in clashes:
		var u: float = c.t / 0.6
		var rr: float = (40.0 if not c.big else 70.0) * (0.4 + u) * _fxk()
		draw_circle(c.p, rr * 0.6, Color(1, 1, 1, 0.8 * (1.0 - u)))
		draw_arc(c.p, rr, 0, TAU, 40, Color(c.ca, 1.0 - u), 5.0)
		draw_arc(c.p, rr * 1.35, 0, TAU, 40, Color(c.cb, 0.8 * (1.0 - u)), 3.0)
		for i in 8:
			var d := Vector2.from_angle(i * TAU / 8.0 + 0.3)
			draw_line(c.p + d * rr * 0.7, c.p + d * rr * 1.8, Color(GOLD, 1.0 - u), 3.0)
	# flame jets from the fence posts
	for f in pyro:
		if f.kind != "flame":
			continue
		var u3: float = f.t / f.life
		var h := 260.0 * sin(minf(1.0, u3 * 3.0) * PI * 0.5) * (1.0 - u3 * 0.5)
		var base := Vector2(f.x, 660.0)
		var fj := _tex("battle/stage/flame_jet.png")
		if fj != null:
			var fw := 70.0
			var fh := fw * fj.get_height() / float(fj.get_width())
			var grow := clampf(u3 * 5.0, 0.0, 1.0) * (1.0 - maxf(0.0, u3 - 0.6) / 0.4 * 0.7)
			var vis := fh * grow
			draw_set_transform(boff + base * k, sin(t_phase * 31.0) * 0.03, Vector2(k * (1.0 + 0.06 * sin(t_phase * 47.0)), k))
			draw_texture_rect_region(fj, Rect2(-fw / 2.0, -vis, fw, vis), Rect2(0, fj.get_height() * (1.0 - grow), fj.get_width(), fj.get_height() * grow), Color(1, 1, 1, clampf((f.life - f.t) / 0.25, 0, 1)))
			draw_set_transform(boff, 0.0, Vector2(k, k))
			continue
		for j in 5:
			var w := (34.0 - j * 6.0) * (1.0 + 0.15 * sin(t_phase * 40.0 + j))
			var hh := h * (1.0 - j * 0.14)
			var col: Color = [Color("#ff3a1a"), Color("#ff7a1a"), Color("#ffb43a"), Color("#ffe48a"), Color.WHITE][j]
			draw_colored_polygon(PackedVector2Array([base + Vector2(-w, 0), base + Vector2(sin(t_phase * 23.0 + j) * 8.0, -hh), base + Vector2(w, 0)]), Color(col, 0.85 * (1.0 - u3 * 0.7)))
	var cft := _tex("battle/stage/confetti.png")
	for f in pyro:
		if f.kind == "burst" and cft != null:
			var u4: float = f.t / f.life
			var sz4 := 160.0 + 420.0 * u4
			draw_texture_rect(cft, Rect2(Vector2(f.x, MID_Y) - Vector2(sz4, sz4) / 2.0, Vector2(sz4, sz4)), false, Color(1, 1, 1, 1.0 - u4 * u4))
	for f in pyro:
		if f.kind == "confetti" and f.t >= 0.0:
			draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(f.r, Vector2(f.x, f.y)))
			draw_rect(Rect2(-6, -3 * absf(cos(f.r * 2.0)) - 1, 12, 6 * absf(cos(f.r * 2.0)) + 2), Color(f.col, clampf((f.life - f.t) / 0.4, 0, 1)))
			draw_set_transform(boff, 0.0, Vector2(k, k))
	# the iron scoreboard
	var r := SCORE_TOP
	var plq := _tex("battle/stage/scoreboard.png")
	if plq != null:
		_nine(plq, r.grow(14), [110, 84, 110, 72], 0.42)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.05, 0.09, 0.92)
		sb.set_corner_radius_all(14)
		sb.border_color = Color("#8d8086")
		sb.set_border_width_all(5)
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 8
		draw_style_box(sb, r)
		for q in [r.position + Vector2(12, 12), Vector2(r.end.x - 12, r.position.y + 12), Vector2(r.position.x + 12, r.end.y - 12), r.end - Vector2(12, 12)]:
			draw_circle(q, 5.0, Color("#3b3438"))
			draw_circle(q + Vector2(-1, -1), 2.5, Color("#b8a8b0"))
	var cx := r.get_center().x
	draw_line(Vector2(cx, r.position.y + 16), Vector2(cx, r.end.y - 16), Color("#5a4a58"), 3.0)
	for i in 2:
		var xx := r.position.x + r.size.x * (0.25 if i == 0 else 0.75)
		var pc: float = board_live.pop[i]
		_t(Vector2(xx, r.position.y + 28), "YOU" if i == 0 else _rname().to_upper(), m.rocker, _fit("YOU" if i == 0 else _rname().to_upper(), m.rocker, 15, r.size.x * 0.45), Color(BONE, 0.85), true)
		_gild(Vector2(xx, r.position.y + 70 - pc * 6.0), str(int(board_live.dmg[i])), m.metal, int(40 + pc * 12.0), true)
		_t(Vector2(xx, r.end.y - 10), "KO %d" % int(board_live.ko[i]), m.rocker, 14, Color("#ff7a6a") if i == 1 else GOLD, true)
	# the call: CLASH!, KO!, 3x CHAIN!, ultimate names
	var ct: float = board_live.call_t
	if str(board_live.call) != "" and ct < 1.1:
		var pop := 1.0 + 0.5 * maxf(0.0, 1.0 - ct * 6.0)
		var a := clampf((1.1 - ct) / 0.3, 0.0, 1.0)
		var txt: String = board_live.call
		var fs := int(_fit(txt, m.metal, 58, VW - 120) * pop)
		var at := Vector2(VW / 2.0, SCORE_R.end.y + 50)
		draw_string_outline(m.metal, at - Vector2(4000, 0), txt, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, 10, Color(0.05, 0.0, 0.04, 0.9 * a))
		draw_string(m.metal, at - Vector2(4000, 0), txt, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color(board_live.call_col, a))

## Which activation a play gets.
func _cast_kind(what: String, id: String) -> String:
	if what in ["titan", "colossus", "god", "headliner"]:
		return "column_big"
	if what in ["merge", "grow"] or id in ["overgrow", "ripen"]:
		return "column"
	if what == "fuse":
		return "orbit"
	if what in ["water"] or id == "baptise":
		return "rain"
	if what == "frost":
		return "frost"
	if what == "weeds":
		return "vines"
	if what in ["uproot", "reaper", "hail"]:
		return "slash"
	if id in ["mosh", "anthem"]:
		return "waves"
	if what in ["sow", "burst"]:
		return "seed"
	return "ring"

func _played_fx(what: String, s: int, p: Vector2i, id: String) -> void:
	var r := _cell(s, p)
	var c: Dictionary = R.at(s, p)
	if s == 0 and not tally.is_empty():
		if what in ["merge", "titan", "colossus", "god", "fuse"]:
			tally.merges += 1
		tally.giants = maxi(int(tally.giants), int(c.get("stage", 0)))
	var sp: String = c.get("sp", "moss")
	var cols := _sap(sp)
	var big := what in ["titan", "colossus", "god", "fuse"]
	if _sd():
		# lane clash merge sounds, one per stage reached (sound thread, assets/audio/lane)
		match what:
			"merge", "grow":
				_sfx("lane/merge_final" if int(c.get("stage", 0)) >= 2 else "lane/merge_grown", 0.04)
			"titan":
				_sfx("lane/merge_titan", 0.0)
			"colossus":
				_sfx("lane/merge_colossus", 0.0)
			"god":
				_sfx("lane/god_rise", 0.0)
	match what:
		"sow", "burst":
			_emit(r.get_center(), 16, "chunk", cols, 260, 260)
			_sfx("q_sow")
		"merge", "grow":
			_emit(r.get_center(), 30, "chunk", cols, 360, 300)
			_sfx("q_merge")
			_float(r.get_center(), _merge_label(c), GOLD)
		"headliner":
			_emit(r.get_center(), 60, "spark", [GOLD, BONE, Color("#ffd9a0")], 420, 200, 1.2)
			_emit(r.get_center(), 24, "chunk", cols, 320, 260)
			shake = 0.4
			flash = 0.4
			hype = 1.0
			_sfx("crowd", 0.03)
			_call_big(r, "HEADLINER!")
		"titan", "colossus", "god":
			_emit(r.get_center(), 70 + 30 * (c.stage - 3), "chunk", cols, 520, 360, 1.4)
			_splat(cols, 4 + 2 * (c.stage - 3))
			shake = 0.6 + 0.2 * (c.stage - 3)
			flash = 0.6
			_sfx("q_titan")
			_call_big(r, what.to_upper() + "!")
		"fuse":
			_emit(r.get_center(), 60, "chunk", cols + _sap(c.get("sp2", "daisy")), 460, 320, 1.2)
			_splat(cols, 4)
			shake = 0.5
			_sfx("q_fuse")
			_call_big(r, "FUSED WITH %s!" % str(c.get("sp2", "")).replace("_", " ").to_upper())
		"patch":
			_emit(r.get_center(), 30, "spark", [GOLD, Color("#c9a86a"), BONE], 300, 120, 1.0)
			_float(r.get_center(), str(B.card(id).get("name", "PATCH")).to_upper() + "!", GOLD, true)
			_sfx("q_feed")
		"water":
			_emit(r.get_center(), 24, "drop", [WATER, Color("#c8ecff")], 240, 200)
			_sfx("q_water")
		"bank":
			_float(Vector2(120, 1190), "+1 WATER NEXT ROUND", WATER)
			_sfx("q_water")
		"weeds":
			_emit(r.get_center(), 18, "chunk", [Color("#4f6b3a"), Color("#2f4a24")], 220, 200)
			_sfx("q_sow")
		"frost":
			_emit(r.get_center(), 28, "spark", [Color("#cfefff"), WATER], 260, 60)
			_sfx("frost", 0.02)
		"uproot", "reaper", "hail":
			_emit(r.get_center(), 40, "chunk", [Color("#5a3a2a"), Color("#8a6a4a"), BONE], 400, 300)
			shake = 0.45
			_sfx("crack")
		_:
			_emit(r.get_center(), 18, "spark", [GOLD, BONE], 240, 120)
			_sfx("q_feed")
	if big:
		_sfx("crowd", 0.04)
	info = "%s." % B.card(id).name

## A big card moment (a giant, a fusion, the Headliner): stamped over its square (FEEL), else the old float.
func _call_big(r: Rect2, txt: String) -> void:
	if FEEL and not m.reduce_motion:
		_stamp(r.get_center() - Vector2(0, r.size.y * 0.55), txt, GOLD, 1.1, 0.75)
	else:
		_float(r.get_center(), txt, GOLD, true)

func _emit(at: Vector2, n: int, kind: String, cols: Array, speed: float, up := 0.0, sz := 1.0) -> void:
	if m.reduce_motion:
		n = int(ceil(n * 0.3))
	# 21 Dec fight feel: on the big full-width board a fight's sparks, chunks and dirt scale with the squares
	# (speed, lift, size and gravity together, so every arc is the same shape, just bigger)
	var gk := _fxk() if (phase == "fight" or _on_board(at)) else 1.0
	speed *= gk
	up *= gk
	sz *= gk
	for i in n:
		var v := Vector2.from_angle(randf() * TAU) * speed * randf_range(0.35, 1.0)
		v.y -= up * randf_range(0.6, 1.0)
		var t: Texture2D = null
		if kind == "chunk":
			t = _tex("quiet/juice/frag_%s_%d.png" % [["leaf", "petal", "stem"][i % 3], 1 + i % 8])
		fx.append({"p": at, "v": v, "t": 0.0, "life": randf_range(0.6, 1.2), "col": cols[i % cols.size()], "sz": sz * randf_range(0.6, 1.3),
			"kind": kind, "rot": randf() * TAU, "vr": randf_range(-9, 9), "tex": t, "g": (0.0 if kind == "spark" else (380.0 if kind == "conf" else 900.0)) * gk})

func _splat(cols: Array, n: int) -> void:
	if m.reduce_motion:
		return
	for i in n:
		bits.append({"p": Vector2(randf_range(0.1, 0.9) * VW, randf_range(0.15, 0.7) * VH), "t": -i * 0.05, "vy": 0.0,
			"col": cols[i % cols.size()], "rot": randf() * TAU, "sz": randf_range(70, 130),
			"tex": _tex("quiet/juice/frag_%s_%d.png" % [["leaf", "petal", "stem"][i % 3], 1 + randi() % 8])})

func _float(at: Vector2, s: String, col: Color, big := false) -> void:
	floaters.append({"p": at, "s": s, "col": col, "t": 0.0, "big": big})

# ------------------------------------------------------------------ fight replay

# ------------------------------------------------------------------ Showdown (14 Dec)

func _sd() -> bool:
	return B.SHOWDOWN

func _turn() -> int:
	if R == null:
		return 0
	var t = R.get("turn")
	return int(t) if t != null else 0

func _last_turn() -> bool:
	if R != null and R.has_method("is_last_turn"):
		return bool(R.is_last_turn())
	return true

## Turns 1-3: the rival has planted; the next setup turn starts (more water, 2 new cards).
func _sd_next_turn() -> void:
	if R.has_method("next_turn"):
		R.next_turn()
	_sd_turn_ui()

## The new setup turn on screen (the rules already moved to it).
func _sd_turn_ui() -> void:
	phase = "plant"
	t_phase = 0.0
	pmode = _home()
	sel = -1
	fight_warned = false
	bury_ok = Vector2i(-1, -1)
	undo_stack.clear()
	var tn := _turn()
	battle_event.emit("turn_%d" % tn)
	if bark.is_empty():
		_bark("turn")
	if not rival_combo_said and R.has_method("combo_ready") and bool(R.combo_ready(1)):
		rival_combo_said = true
		_bark("rival_combo_ready")
		battle_event.emit("rival_combo_ready")
	info = "Turn %d of 4. More water and 2 new cards. %s" % [tn, "Last turn: press SHOWDOWN! to clash every lane." if _last_turn() else "Plant, then NEXT TURN."]
	_float(Vector2(VW / 2, 640), "TURN %d / 4" % tn, GOLD, true)
	_sfx("q_grow")

func _lane_tot(s: int) -> Array:
	if R != null and R.has_method("lane_totals"):
		return R.lane_totals(s)
	return []

func _combo_card(id: String) -> bool:
	return R != null and R.has_method("combo_card") and bool(R.combo_card(id))

func _combo_ready() -> bool:
	return R != null and R.has_method("combo_ready") and bool(R.combo_ready(0))

const SDC := preload("res://scripts/battle/showdown_cards.gd")
var rival_combo_said := false   # the rival's "my hand is glowing" bark fires once a match
var combo_was := false  # the COMBO! glow was already on (combo_ready plays once when it lights)
var sd_adv := false     # the rules already moved to the next setup turn (the rival planted first)
var payoff_beat := {}   # {"name": String, "t": float, "s": int}: the full-screen payoff moment
var lane_flash := 0.0

func _payoff_id(id: String) -> bool:
	for b in SDC.COMBO:
		if str(SDC.COMBO[b].payoff) == id:
			return true
	return false

## A payoff whose pieces aren't played yet: the rules say so (guarded, the rules worker adds it).
func _payoff_locked(id: String) -> bool:
	return _sd() and _payoff_id(id) and R != null and R.has_method("payoff_locked") and bool(R.payoff_locked(0, id))

func _payoff_needs(id: String) -> String:
	for b in SDC.COMBO:
		if str(SDC.COMBO[b].payoff) == id:
			var nms: Array = []
			for pc in SDC.COMBO[b].pieces:
				nms.append(str(B.card(str(pc)).get("name", pc)).replace("Sow ", "").to_upper())
			return " + ".join(nms)
	return ""

func _payoff_moment(id: String, s: int) -> void:
	payoff_beat = {"name": str(B.card(id).get("name", id)).to_upper(), "t": 0.0, "s": s}
	_bark("combo" if s == 1 else "your_combo")
	battle_event.emit("combo" if s == 1 else "your_combo")
	lane_flash = 1.0
	hype = 1.0
	_sfx("lane/combo_payoff", 0.0)
	_sfx("crowd")
	_buzz(40)

## The payoff beat: a dark fade, the card's name huge in gold, who played it under it.
func _draw_payoff_beat() -> void:
	if payoff_beat.is_empty():
		return
	var t: float = float(payoff_beat.t)
	var a := clampf(t / 0.18, 0.0, 1.0) * clampf((1.2 - t) / 0.3, 0.0, 1.0)
	draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.04, 0.78 * a))
	var nm: String = str(payoff_beat.name)
	var sc := 1.0 + 0.25 * maxf(0.0, 1.0 - t / 0.25)
	var fs := int(_fit(nm, m.metal, 84, VW - 60) * sc)
	var y := VH * 0.42
	draw_rect(Rect2(0, y - fs * 1.1, VW, fs * 1.6), Color(GOLD, 0.12 * a))
	_t(Vector2(VW / 2.0, y), nm, m.metal, fs, Color(GOLD, a), true)
	var who := "YOUR COMBO!" if int(payoff_beat.s) == 0 else "%s'S COMBO!" % _rname().to_upper()
	_t(Vector2(VW / 2.0, y + 56), who, m.rocker, 30, Color(BONE, a), true)

## Showdown combo spells have no painted art yet: a code-drawn face in the band colour with the
## band's mark (root, horns, note, skull) big in the window.
func _sd_face(ar: Rect2, id: String, dim: Color) -> bool:
	if not SDC.NEW_SPELLS.has(id) or _spell_art(id) != null:
		return false   # painted art (art desk 3, 17:36) wins over the code face
	var band: String = str(SDC.NEW_SPELLS[id].get("combo", "doom"))
	var bc: Color = TYPE_COL.get(band, LILAC)
	var top := Color(bc.darkened(0.25), 1.0) * dim
	var bot := Color(bc.darkened(0.85), 1.0) * dim
	top.a = 1.0
	bot.a = 1.0
	draw_polygon(PackedVector2Array([ar.position, Vector2(ar.end.x, ar.position.y), ar.end, Vector2(ar.position.x, ar.end.y)]),
		PackedColorArray([top, top, bot, bot]))
	var c := ar.get_center() + Vector2(0, -ar.size.y * 0.06)
	var g := minf(ar.size.x, ar.size.y) * 0.34
	draw_circle(c, g * 1.25, Color(0, 0, 0, 0.28))
	var gc := Color(1.0, 0.93, 0.75, 0.92) * dim
	gc.a = 0.92
	var w := maxf(2.0, g * 0.16)
	match str(SDC.COMBO_MARK.get(band, "")):
		"root":
			draw_line(c + Vector2(0, -g), c + Vector2(0, g * 0.4), gc, w * 1.4)
			for k2 in 3:
				var dx := (k2 - 1) * g * 0.6
				draw_line(c + Vector2(0, g * 0.3), c + Vector2(dx, g), gc, w)
				draw_line(c + Vector2(dx, g), c + Vector2(dx * 1.3, g * 1.15), gc, w * 0.6)
			draw_circle(c + Vector2(0, -g), w * 1.1, gc)
		"horns":
			for sg in [-1.0, 1.0]:
				var pts := PackedVector2Array()
				for k2 in 9:
					var f := k2 / 8.0
					pts.append(c + Vector2(sg * (g * 0.25 + g * 0.65 * sin(f * 1.6)), g * 0.6 - f * g * 1.6))
				draw_polyline(pts, gc, w * 1.2)
			draw_circle(c + Vector2(0, g * 0.6), g * 0.35, gc)
		"note":
			draw_circle(c + Vector2(-g * 0.35, g * 0.6), g * 0.3, gc)
			draw_line(c + Vector2(-g * 0.08, g * 0.6), c + Vector2(-g * 0.08, -g), gc, w)
			draw_line(c + Vector2(-g * 0.08, -g), c + Vector2(g * 0.6, -g * 0.55), gc, w * 1.3)
		"skull":
			draw_circle(c + Vector2(0, -g * 0.15), g * 0.75, gc)
			draw_rect(Rect2(c + Vector2(-g * 0.4, g * 0.35), Vector2(g * 0.8, g * 0.45)), gc)
			var hol := Color(bc.darkened(0.85), 1.0)
			draw_circle(c + Vector2(-g * 0.3, -g * 0.15), g * 0.2, hol)
			draw_circle(c + Vector2(g * 0.3, -g * 0.15), g * 0.2, hol)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, g * 0.1), c + Vector2(-g * 0.1, g * 0.3), c + Vector2(g * 0.1, g * 0.3)]), hol)
			for k2 in 3:
				draw_line(c + Vector2((k2 - 1) * g * 0.22, g * 0.45), c + Vector2((k2 - 1) * g * 0.22, g * 0.8), hol, maxf(1.0, w * 0.4))
		_:
			draw_circle(c, g * 0.5, gc)
	return true

## Showdown: tapping a lane plaque explains it in the info line.
func _tap_lane(v: Vector2) -> bool:
	if not _sd() or phase != "plant" or wardrobe or friends_open or pmode == "cards":
		return false
	var mine := _lane_tot(0)
	var theirs := _lane_tot(1)
	if mine.size() < B.COLS or theirs.size() < B.COLS:
		return false
	for x in B.COLS:
		var cx: float = _cell(0, Vector2i(x, 0)).get_center().x
		if Rect2(cx - 50, MID_Y - 30, 100, 48).has_point(v):
			info = "Lane %d: your %d/%d ATK/HP vs theirs %d/%d. Win 3 of 5 lanes." % [x + 1, int(mine[x].get("atk", 0)), int(mine[x].get("hp", 0)), int(theirs[x].get("atk", 0)), int(theirs[x].get("hp", 0))]
			_sfx("q_tap", 0.15)
			return true
	return false

## Plant phase: each column is a lane; a plaque on the fence shows your ATK/HP against the rival's there.
func _draw_lane_totals() -> void:
	var mine := _lane_tot(0)
	var theirs := _lane_tot(1)
	if mine.size() < B.COLS or theirs.size() < B.COLS:
		return
	for x in B.COLS:
		var cx: float = _cell(0, Vector2i(x, 0)).get_center().x
		var a: Dictionary = mine[x]
		var b: Dictionary = theirs[x]
		var pa: int = int(a.get("atk", 0)) + int(a.get("hp", 0))
		var pb: int = int(b.get("atk", 0)) + int(b.get("hp", 0))
		var col := LILAC
		if pa > pb:
			col = MINT
		elif pa < pb:
			col = Color("#ff6b6b")
		var r := Rect2(cx - 50, MID_Y - 30, 100, 48).grow(6.0 * lane_flash)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.06, 0.03, 0.08, 0.88).lerp(Color(GOLD.darkened(0.5), 0.95), lane_flash * 0.6)
		sb.border_color = Color(col, 0.95 if pa + pb > 0 else 0.4).lerp(GOLD, lane_flash)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(10)
		draw_style_box(sb, r)
		_t(Vector2(cx, r.position.y + 20), "%d/%d" % [int(a.get("atk", 0)), int(a.get("hp", 0))], m.metal, 20, col if pa + pb > 0 else Color(BONE, 0.5), true)
		_t(Vector2(cx, r.position.y + 40), "vs %d/%d" % [int(b.get("atk", 0)), int(b.get("hp", 0))], m.rocker, 15, Color("#ff9a9a"), true)

## End screen: who took each of the five lanes.
func _draw_lane_result(y: float) -> void:
	var lanes: Array = R.last_round.get("lanes", []) if R.last_round is Dictionary else []
	if lanes.size() < B.COLS:
		return
	var n := [0, 0]
	for l in lanes:
		if int(l) < 2:
			n[int(l)] += 1
	_t(Vector2(VW / 2, y - 14), "LANES %d - %d" % [n[0], n[1]], m.metal, 30, BONE, true)
	for x in B.COLS:
		var c := Vector2(VW / 2 + (x - 2) * 120.0, y + 40)
		var l: int = int(lanes[x])
		var col: Color = [MINT, Color("#ff6b6b"), LILAC][clampi(l, 0, 2)]
		draw_circle(c, 34, Color(0.06, 0.03, 0.08, 0.9))
		draw_arc(c, 34, 0, TAU, 32, col, 4.0)
		_t(c + Vector2(0, 7), ["YOU", "THEM", "DRAW"][clampi(l, 0, 2)], m.rocker, 17, col, true)

var fight_foot := {}   # Vector3i(side, x, y) -> squares each giant covered as the fight began
func _begin_fight() -> void:
	fight_foot.clear()
	for s0 in 2:
		for p0 in R.plants(s0):
			var ft: Array = R.foot(s0, p0)
			if ft.size() > 1:
				fight_foot[Vector3i(s0, p0.x, p0.y)] = ft
	R.fight()
	units.clear()
	for u in R.start_units:
		units[u.uid] = {"side": u.side, "pos": u.pos, "sp": u.sp, "sp2": u.get("sp2", ""), "stage": u.stage, "hp": u.hp, "max": u.hp,
			"dead": false, "lunge": 0.0, "flash": 0.0, "dir": Vector2.ZERO, "sw": [], "ice_end": 0.0, "spd": int(u.spd),
			"uid": u.uid, "off": Vector2.ZERO, "hop": {}, "foe": -1, "knock": Vector2.ZERO}
	events = R.log.duplicate()
	_gig_note(R.start_units)
	TICK = 0.8 if B.war() else 0.55
	shouts.clear()
	war_beams.clear()
	links.clear()
	shields.clear()
	shout_cd = 0.0
	if B.war():
		var sh0: Array = R.last_round.get("skull_hit", [0, 0]) if R.last_round is Dictionary else [0, 0]
		skull_live = [int(R.skull[0]) + int(sh0[0]), int(R.skull[1]) + int(sh0[1])]
	# Nero 14:33 ("it was targetless for a while"): every fighter shows a wind-up bar to its next swing,
	# so a slow or chilled plant reads as waiting, not lost
	for e in events:
		if e.kind in ["hit", "ult", "ult_hit"] and units.has(e.get("from", -1)):
			var sw: Array = units[e.from].sw
			if sw.is_empty() or int(sw.back()) != int(e.t):
				sw.append(int(e.t))
	recap = {"dmg": [0, 0], "kills": [0, 0], "ults": [0, 0], "top": ["", ""], "top_dmg": [0, 0]}
	board_live = {"dmg": [0, 0], "ko": [0, 0], "chain_side": -1, "chain_n": 0, "chain_t": 0.0, "call": "", "call_t": 9.0, "call_col": GOLD, "pop": [0.0, 0.0]}
	pyro.clear()
	clashes.clear()
	kos.clear()
	_make_fans()
	var by_uid := {}
	for u in R.start_units:
		by_uid[u.uid] = u
	var per := {}
	for e in events:
		var fu: Dictionary = by_uid.get(e.get("from", -1), {})
		var tu: Dictionary = by_uid.get(e.get("to", -1), {})
		if e.kind in ["hit", "ult_hit", "pierce", "thorns"] and not fu.is_empty():
			recap.dmg[fu.side] += int(e.get("amt", 0))
			per[fu.uid] = int(per.get(fu.uid, 0)) + int(e.get("amt", 0))
		elif e.kind == "die" and not tu.is_empty():
			recap.kills[1 - int(tu.side)] += 1
		elif e.kind == "ult" and not fu.is_empty():
			recap.ults[fu.side] += 1
	for uid in per:
		var u3: Dictionary = by_uid[uid]
		if per[uid] > recap.top_dmg[u3.side]:
			recap.top_dmg[u3.side] = per[uid]
			recap.top[u3.side] = u3.sp
	if not tally.is_empty():
		var mine := {}
		for u in R.start_units:
			if u.side == 0:
				mine[u.uid] = true
				tally.giants = maxi(int(tally.giants), int(u.stage))
		for e in R.log:
			if e.kind == "ult" and mine.has(e.get("from", -1)):
				tally.ults += 1
			elif e.kind == "die" and mine.has(e.get("to", -1)):
				tally.lost += 1
	ev_i = 0
	clock = 0.0
	cut = {}
	phase = "fight"
	t_phase = 0.0
	info = ""
	_sfx("fight_bell", 0.0)   # sound pass 15 Dec: was the 2.6 s riff every round
	if FEEL and not m.reduce_motion:
		# 21 Dec fight feel: the bell isn't dead air any more: FIGHT! slams onto the board and every plant
		# squats and springs up ready, kicking dust off its bed
		var fk := _fxk()
		var c0 := _cell(0, Vector2i(0, 0)).get_center()
		var c1 := _cell(0, Vector2i(B.COLS - 1, 0)).get_center()
		_stamp(Vector2((c0.x + c1.x) * 0.5, _mid_y()), "FIGHT!", GOLD, 0.95, 1.7)
		shake = maxf(shake, 0.3)
		for u in units.values():
			u.sq = Vector2(1.22, 0.8)
			u.knock = Vector2(0, -34.0 * fk)
			_emit(_hpos(u) + Vector2(0, 30.0 * fk), 6, "dirt", [Color("#5a3a2a"), Color("#7a5a3a")], 150, 90, 0.8)

## How far a fighter is into its wind-up to the next swing (0..1), or -1 when it never swings again.
func _windup(u: Dictionary) -> float:
	var now := clock / TICK
	var prev := 0.0
	for tt in u.get("sw", []):
		if float(tt) > now:
			return clampf((now - prev) / maxf(float(tt) - prev, 0.01), 0.0, 1.0)
		prev = float(tt)
	return -1.0

func _upos(u: Dictionary) -> Vector2:
	return _cell(u.side, u.pos).get_center() + u.get("off", Vector2.ZERO) + u.get("knock", Vector2.ZERO)

## A plant's own square (where it stands between brawls).
func _hpos(u: Dictionary) -> Vector2:
	return _cell(u.side, u.pos).get_center()

## Fight speed, remembered between battles: 1x or 2x (the SKIP button jumps to the end).
func _speed() -> float:
	return 2.0 if int(m.save.get("fight_speed", 1)) == 2 else 1.0

func _fight_tick(dt: float) -> void:
	if not cut.is_empty():
		cut.t += dt
		if cut.t < _cut_len():
			return
		cut = {}
	# long fights speed up after 10 s, so a stalemate never drags (up to 4x)
	clock += dt * _speed() * minf(4.0, 1.0 + maxf(0.0, clock - (18.0 if B.war() else 10.0)) / 4.0)
	while ev_i < events.size() and events[ev_i].t * TICK <= clock:
		var e: Dictionary = events[ev_i]
		ev_i += 1
		_play_event(e)
		if not cut.is_empty():
			return
	var last_t: float = events.back().t * TICK if not events.is_empty() else 0.0
	if ev_i >= events.size() and clock > last_t + 0.8 and (not _away() or clock > last_t + 3.0):
		_end_round()

## Rows and reach (Nero 14:30, option C): row names beside your garden while placing a plant, and
## for the previewed square the rival plant it would hit (red), the splash (orange) and its damage.
func _draw_reach_preview(id: String) -> void:
	var cd := B.card(id)
	if not B.POSITIONS or not cd.has("species") or B.is_flower(cd.species):
		return
	var sp: String = cd.species
	for y in B.ROWS:
		var rr := _cell(0, Vector2i(0, y))
		var bonus := B.row_bonus(sp, y)
		var lbl: String = B.ROW_NAME[y] + ("  %+d" % bonus if bonus != 0 else "")
		var col := MINT if bonus > 0 else (Color("#ff8a7a") if bonus < 0 else Color(BONE, 0.7))
		draw_set_transform(boff + Vector2(rr.position.x - 18, rr.get_center().y) * k, -PI / 2.0, Vector2(k, k))
		_t(Vector2.ZERO + Vector2(0, 5), lbl, m.rocker, 13, col, true)
		draw_set_transform(boff, 0.0, Vector2(k, k))
	# Nero 15 Dec 10:41 "says tap again but no action available": only while that play is still possible
	if pend.x < 0 or not R.can_play(0, id, pend) or not R.at(0, pend).is_empty():
		return
	var pv: Dictionary = R.preview(0, pend, sp, 1 if id.begins_with("hl_") else 0)
	var a := _cell(0, pend).get_center()
	var pulse := 0.6 + 0.4 * sin(t_phase * 8.0)
	draw_rect(_cell(0, pend).grow(4), Color(GOLD, 0.95), false, 5.0)
	if pv.main.x >= 0:
		var b := _cell(1, pv.main)
		draw_line(a, b.get_center(), Color("#ff4a4a", 0.8 * pulse), 4.0)
		draw_rect(b.grow(2), Color("#ff3030", 0.22 * pulse))
		draw_rect(b.grow(3), Color("#ff3030", 0.95), false, 4.0)
		var bd := Rect2(b.end.x - 46, b.position.y + 4, 42, 26)
		draw_rect(bd, Color(0.1, 0.02, 0.04, 0.92))
		draw_rect(bd, Color("#ff3030"), false, 2.0)
		_t(bd.get_center() + Vector2(0, 7), "-%d" % pv.atk, m.rocker, 20, Color("#ff8a7a"), true)
	if pv.splash.x >= 0:
		var c2 := _cell(1, pv.splash)
		draw_rect(c2.grow(3), Color("#ff9a3c", 0.9), false, 3.0)
		var bd2 := Rect2(c2.end.x - 40, c2.position.y + 4, 36, 24)
		draw_rect(bd2, Color(0.1, 0.04, 0.02, 0.92))
		draw_rect(bd2, Color("#ff9a3c"), false, 2.0)
		_t(bd2.get_center() + Vector2(0, 6), "-%d" % maxi(1, (int(pv.atk) + 1) / 2), m.rocker, 17, Color("#ffb07a"), true)
	var rs := B.reach(sp)
	var tag := Rect2(a.x - 70, _cell(0, pend).end.y + 4, 140, 24)
	draw_rect(tag, Color(0.08, 0.03, 0.08, 0.92))
	draw_rect(tag, Color(GOLD, 0.9), false, 1.5)
	_t(tag.get_center() + Vector2(0, 6), "%s · TAP AGAIN" % B.REACH_NAME[rs], m.rocker, 13, GOLD, true)

## Fuse preview: a gold link to the touching partner, or "+ ROSE FROM DECK" when it pulls one.
func _draw_fuse_hint(p: Vector2i, rr: Rect2) -> void:
	var q: Vector2i = R._fuse_partner(0, p)
	var hsp: String = R.fuse_from_hand(0, p)
	if hsp != "":
		# MOSH combo (Nero 18:27): both cards in hand, full strength
		var tag0 := Rect2(rr.position.x - 14, rr.position.y - 4, rr.size.x + 28, 40)
		draw_rect(tag0, Color("#2a1a2a", 0.94))
		draw_rect(tag0, Color("#ff7a4a"), false, 2.5)
		_t(tag0.get_center() + Vector2(0, -3), "MOSH COMBO", m.rocker, 13, Color("#ff9a6a"), true)
		_t(tag0.get_center() + Vector2(0, 13), "+" + hsp.to_upper() + " FROM HAND", m.rocker, 12, GOLD, true)
		return
	if q.x >= 0:
		var a := rr.get_center()
		var b := _cell(0, q).get_center()
		draw_line(a, b, Color(GOLD, 0.95), 6.0)
		draw_circle(a.lerp(b, 0.5), 15, Color("#2a1a2a"))
		draw_circle(a.lerp(b, 0.5), 15, GOLD, false, 3.0)
		_t(a.lerp(b, 0.5) + Vector2(0, 7), "+", m.rocker, 22, GOLD, true)
	else:
		var sp: String = R._fuse_pull(0, p)
		if sp != "":
			var tag := Rect2(rr.position.x - 4, rr.position.y + 2, rr.size.x + 8, 24)
			draw_rect(tag, Color("#2a1a2a", 0.92))
			_t(tag.get_center() + Vector2(0, 6), "+" + sp.replace("_", " ").to_upper() + " (DECK)", m.rocker, 13, GOLD, true)

func _play_event(e: Dictionary) -> void:
	var to: Dictionary = units.get(e.get("to", -1), {})
	var fr: Dictionary = units.get(e.get("from", -1), {})
	if e.has("hp") and not to.is_empty() and not (e.kind in ["hit", "ult_hit", "dive", "surf"] and not fr.is_empty()):
		to.hp = e.hp
	if e.kind == "dive" and not fr.is_empty():
		_float(_upos(fr) + Vector2(0, -56), "STAGE DIVE!", Color("#ff7a4a"), true)
		shake = maxf(shake, 0.35)
	match e.kind:
		"tag":
			# B-SIDES: a squatter, the Plague Clock or Match Point acting on this plant as the fight starts
			if not to.is_empty():
				# 17 Dec look-over: several B-Sides tags fire on the same tick as the combo banner; let them
				# pop one after another (0.35 s apart) so the fight start reads on a phone
				var wait := 0
				for fl in floaters:
					if fl.get("tag", false) and float(fl.t) < 0.35:
						wait += 1
				_float(_upos(to) + Vector2(0, -70), str(e.txt), Color(str(e.get("col", "#ffd36b"))))
				floaters[-1]["tag"] = true
				floaters[-1]["t"] = -0.35 * wait
		"bind":
			if not to.is_empty():
				_emit(_upos(to), 12, "chunk", [Color("#4a6a4a"), Color("#9c7ac8")], 160, 60, 0.8)
				_float(_upos(to) + Vector2(0, -40), "BOUND", Color("#c8a8ff"))
		"patch":
			if not to.is_empty():
				_emit(_upos(to), 16, "spark", [GOLD, Color("#c9a86a")], 200, 60, 0.9)
				_float(_upos(to) + Vector2(0, -64), str(e.name).to_upper(), Color("#ffd98a"), true)
		"hit", "ult_hit", "dive", "surf":
			if B.war() and e.kind == "hit" and not fr.is_empty() and not to.is_empty():
				_war_hit(e, fr, to)
			elif BRAWL and e.kind in ["hit", "ult_hit"] and not fr.is_empty() and not to.is_empty() and B.reach(str(fr.sp)) == "melee" and not m.reduce_motion:
				_brawl_hit(e, fr, to)
			elif not fr.is_empty() and not to.is_empty():
				# Nero 12:14: over-the-top attacks with animated props, and clear who does what
				fr.lunge = 1.0
				fr.dir = (_upos(to) - _upos(fr)).normalized()
				fr.act = 1.0
				aims.append({"a": _upos(fr), "b": _upos(to), "t": 0.0, "side": fr.side})
				var big: bool = e.kind in ["ult_hit", "dive"]
				shots.append({"sp": fr.sp, "a": _upos(fr), "b": _upos(to), "t": 0.0, "dur": STYLE_DUR.get(STYLE.get(fr.sp, "throw"), 0.34) * (1.25 if big else 1.0),
					"to": e.to, "hp": e.hp, "amt": e.amt, "big": big, "side": fr.side, "kill": false})
				_sfx("shot_" + str(STYLE.get(fr.sp, "throw")), 0.08, 2.0 if big else 0.0)
			elif not to.is_empty():
				_impact({"b": _upos(to), "to": e.to, "hp": e.hp, "amt": e.amt, "sp": to.sp, "big": false, "kill": false})
		"pit":
			# Mosh Pit trait: a kill gives +1 attack for the match (balance thread asked for it to show)
			if not to.is_empty():
				_emit(_upos(to), 14, "spark", [Color("#ff5a3a"), GOLD], 220, 60, 0.8)
				_float(_upos(to) + Vector2(0, -54), "MOSH PIT +1 ATK", Color("#ff7a4a"), true)
		"pierce":
			# fern's reach goes through: the plant behind the target takes half
			if not to.is_empty():
				_impact({"b": _upos(to), "to": e.to, "hp": e.hp, "amt": e.amt, "sp": fr.get("sp", to.sp) if not fr.is_empty() else to.sp, "big": false, "kill": false})
				_float(_upos(to) + Vector2(0, -40), "PIERCE", Color("#ffb08a"))
		"thorns":
			if not to.is_empty():
				to.flash = 1.0
				_emit(_upos(to), 8, "chunk", [Color("#7a8a3a"), BONE], 220, 120, 0.6)
				_dmg(_upos(to) + Vector2(randf_range(-14, 14), -30.0 * _fxk()), int(e.amt), int(to.side))
		"ult":
			if not fr.is_empty():
				var key := "%d:%s" % [fr.side, fr.sp]
				if not cut_seen.has(key) and not m.reduce_motion:
					cut_seen[key] = true
					cut = {"sp": fr.sp, "stage": fr.stage, "name": e.name, "side": fr.side, "t": 0.0}
					_bark("ult" if fr.side == 1 else "your_ult")
					_ult_song(fr.sp)
				else:
					_float(_upos(fr) + Vector2(0, -50), str(e.name).to_upper() + "!", GOLD, true)
					_sfx("chord", 0.05)
				fr.lunge = 1.0
				fr.dir = Vector2(0, -1 if fr.side == 0 else 1)
				_emit(_upos(fr), 40, "spark", [GOLD, BONE, TYPE_COL[D.SPECIES[fr.sp].type]], 420, 0, 1.2)
				shake = 0.5
				_stage_fx("lasers", TYPE_COL[D.SPECIES[fr.sp].type])
				_stage_fx("pyro", GOLD)
				_stage_call(str(e.name).to_upper() + "!", TYPE_COL[D.SPECIES[fr.sp].type].lerp(Color.WHITE, 0.3))
		"breach", "overrun":
			var o: int = int(e.get("side", 1))
			if not fr.is_empty():
				fr.lunge = 1.0
				fr.dir = (_skull_pos(o) - _upos(fr)).normalized()
				fr.act = 1.0
				shots.append({"war": "breach", "skull": true, "sp": fr.sp, "a": _upos(fr), "b": _skull_pos(o), "t": 0.0, "dur": 0.7,
					"to": -1, "hp": 0, "amt": int(e.amt), "o": o, "side": fr.side, "big": false, "kill": false})
				_shout(fr, "breach", 0.45)
			else:
				skull_live[o] = maxi(0, int(skull_live[o]) - int(e.amt))
		"die":
			if B.war():
				_curse(int(e.get("to", -1)))
			for sh in shots:
				if sh.to == e.to:
					sh.kill = true
					return
			if not to.is_empty():
				to.dead = true
				_ko_stamp(to)
				_emit(_upos(to), 60, "chunk", _sap(to.sp), 520, 340, 1.3)
				_splat(_sap(to.sp), 3)
				shake = 0.45
				flash = 0.25
				_sfx("ko", 0.06)
		"heal":
			if not to.is_empty():
				if B.war():
					war_beams.append({"p": _upos(to), "t": 0.0})
					_war_sprite("heal/dew_bloom", _upos(to), 0.9, 60.0, 170.0)
					_war_sprite("heal/leaf_whirl", _upos(to), 0.9, 120.0, 150.0, 5.0)
				if B.war() and not fr.is_empty() and fr != to:
					fr.act = 1.0
					_shout(fr, "supporter", 0.2)
				if BRAWL and not B.war():
					_support_fx(fr, to, "heal", int(e.amt))
				else:
					_emit(_upos(to), 12, "spark", [MINT, Color("#e8ffe8")], 160, 80)
					_float(_upos(to) + Vector2(0, -30), "+%d" % e.amt, MINT)
		"poisoned":
			if not to.is_empty():
				_emit(_upos(to), 4, "drop", [Color("#9c5cd6"), Color("#5a2a8a")], 120, 60, 0.7)
		"poison":
			if not to.is_empty():
				_emit(_upos(to), 10, "drop", [Color("#9c5cd6"), Color("#5a2a8a")], 200, 140)
		"shield":
			if not to.is_empty():
				_emit(_upos(to), 10, "spark", [Color("#9ad08a"), BONE], 140, 40)
				if BRAWL:
					_support_fx(fr, to, "shield", int(e.get("amt", 0)))
		"ward":
			if not to.is_empty():
				_float(_upos(to) + Vector2(0, -40), "SPARED!", LILAC)
		"chill":
			# snowdrop chill / Frostbite / Frost card: the plant waits; show the ice and say how long
			if not to.is_empty():
				to.ice_end = maxf(float(to.get("ice_end", 0.0)), clock) + float(e.amt) * TICK
				_emit(_upos(to), 10 + 4 * int(e.amt), "spark", [Color("#d8f4ff"), Color("#8fd0ff")], 160, 40, 0.8)
				if clock - float(to.get("chill_said", -9.0)) > 0.5 or int(e.amt) >= 3:
					to.chill_said = clock
					_float(_upos(to) + Vector2(0, -58), ("FROZEN %d" if int(e.amt) >= 3 else "CHILLED +%d") % int(e.amt), Color("#bfe8ff"), int(e.amt) >= 3)
				if int(e.amt) >= 3:
					_sfx("frost", 0.02)

func _impact(sh: Dictionary) -> void:
	var to: Dictionary = units.get(sh.to, {})
	if to.is_empty():
		return
	to.hp = sh.hp
	to.flash = 1.0
	var big: bool = sh.big
	var k2 := (2.0 + clampf(sh.amt / 6.0, 0.0, 2.0)) if big else 0.5
	# Nero 12:23: every plant's hit pops in its own way
	var pop: Array = POP.get(sh.sp, ["spark", [BONE, GOLD], 10])
	_emit(sh.b, int(pop[2] * (2.5 if big else 1.0)), pop[0], pop[1], 300 if big else 200, 160, 1.3 if big else 0.9)
	hits.append({"p": sh.b, "t": 0.0, "big": big, "rot": randf() * TAU, "col": TYPE_COL[D.SPECIES[sh.sp].type], "shape": STYLE.get(sh.sp, "throw")})
	_emit(sh.b, int(12 * k2), "chunk", _sap(to.sp), 320 * maxf(k2, 0.8) * 0.7, 220, 0.9 if big else 0.6)
	if big:
		hype = 1.0
		_emit(sh.b, 20, "spark", [BONE, GOLD], 380, 40, 1.0)
		shake = maxf(shake, 0.4)
	match str(sh.get("war", "")):
		"snipe":
			_emit(sh.b, 24, "conf", [GOLD, Color("#ff6b8a"), LILAC, MINT, Color("#8fd0ff")], 320, 280, 1.0)
			_war_sprite("shoot/seed_burst", sh.b, 0.55, 40.0, 190.0)
		"brawl":
			# Nero 15 Dec: melee plants brawl in the rival garden and rip pieces off
			_throw_parts(sh.b, str(to.sp), 2 if big else 1, 0.55)
			_emit(sh.b + Vector2(0, 20), 8, "dirt", [Color("#5a3a2a"), Color("#3a2a1a")], 260, 200, 0.9)
			var kd: Vector2 = (sh.b - sh.a).normalized()
			# 21 Dec fight feel: heavier blows knock further, shake more and hold longer
			var wt := clampf(float(sh.amt) / 6.0, 0.0, 1.0) if FEEL else 0.0
			to.knock = kd * (34.0 if big else 22.0) * _fxk() * (1.0 + 0.5 * wt)
			shake = maxf(shake, (0.3 if big else 0.22) + 0.12 * wt)
			# Nero 20 Dec 14:57 "better melee fights": the blow lands with its own mark, the target reels
			# back, the world holds for a beat, and two plants trading blows strike sparks off each other
			var fx: String = MELEE_FX.get(str(sh.sp), "slash")
			var hc: Color = TYPE_COL[D.SPECIES[sh.sp].type].lerp(Color.WHITE, 0.35)
			hits.append({"p": sh.b + Vector2(0, -10), "t": 0.0, "big": big, "rot": kd.angle(), "col": hc, "shape": fx, "life": 0.42 if big else 0.34})
			hits.append({"p": sh.b, "t": 0.0, "big": big, "rot": 0.0, "col": hc, "shape": "ring", "life": 0.3})
			_emit(sh.b, 14 if big else 9, "spark", [Color.WHITE, hc, GOLD], 360, 40, 0.8)
			to.recoil = 1.0
			to.rdir = signf(kd.x) if absf(kd.x) > 0.15 else (1.0 if int(to.uid) % 2 == 0 else -1.0)
			if not m.reduce_motion:
				freeze = maxf(freeze, (0.09 if big else 0.05) + 0.05 * wt)
			var fr: Dictionary = units.get(int(sh.get("from", -1)), {})
			if not fr.is_empty() and int(to.get("foe", -1)) == int(fr.get("uid", -2)):
				var mid: Vector2 = _upos(fr).lerp(_upos(to), 0.5) + Vector2(0, -24)
				clashes.append({"p": mid, "t": 0.0, "big": big, "ca": TYPE_COL[D.SPECIES[fr.sp].type], "cb": TYPE_COL[D.SPECIES[to.sp].type]})
				_emit(mid, 16, "spark", [GOLD, BONE, Color.WHITE], 380, 60, 0.8)
				if big or clock - clang_t > 1.6:
					clang_t = clock
					_float(mid + Vector2(0, -20), "CLANG!", BONE)
		"grapple":
			# pinched off and thrown across the screen
			_throw_parts(sh.b, str(to.sp), 2)
			_emit(sh.b, 2, "chunk", _sap(to.sp), 860, 640, 2.2)
			_emit(sh.a.lerp(sh.b, 0.5), 6, "dirt", [Color("#5a3a2a"), Color("#3a2a1a")], 260, 220, 0.9)
	if BRAWL and not sh.has("war"):
		# a ranged shot that lands: the target blinks white and a ring snaps shut on it
		hits.append({"p": sh.b, "t": 0.0, "big": big, "rot": 0.0, "col": Color("#ff5050") if int(sh.get("side", 0)) == 1 else GOLD, "shape": "ring"})
		if B.reach(str(sh.sp)) in ["ranged", "lob"]:
			_emit(sh.b, 10, "conf", [GOLD, Color("#ff6b8a"), LILAC, MINT, Color("#8fd0ff")], 260, 220, 0.9)
	_dmg(sh.b + Vector2(randf_range(-14, 14), -40.0 * _fxk()), int(sh.amt), int(to.side), big)
	_score_hit(int(sh.get("side", 0)), int(sh.amt), big, bool(sh.kill))
	# layered: the band's own hit, a sub boom under big ones, torn fibre in a brawl, a confetti pop on a snipe
	_sfx("hit_" + str(D.SPECIES[sh.sp].type), 0.08, 1.5 if big else 0.0)
	if big:
		_sfx("hit_big", 0.04)
	if str(sh.get("war", "")) == "brawl":
		_sfx("rip", 0.12)
	elif BRAWL and not sh.has("war") and B.reach(str(sh.sp)) in ["ranged", "lob"]:
		_sfx("conf_pop", 0.1)
	if sh.kill:
		hype = maxf(hype, 0.7)
		to.dead = true
		if not m.reduce_motion and phase == "fight":
			# 20 Dec fights: a knocked-out plant is sent flying (a giant topples over) instead of blinking out
			var kv: Vector2 = (sh.b - sh.a) if sh.has("a") else Vector2(0, -1)
			var kx: float = signf(kv.x) if absf(kv.x) > 4.0 else (1.0 if randf() < 0.5 else -1.0)
			var kf := _fxk()
			kos.append({"u": to.duplicate(), "o": _roam(to), "v": Vector2(kx * 280.0, -640.0) * kf, "g": 1500.0 * kf, "t": 0.0, "spin": kx,
				"giant": int(to.stage) >= 3})
		_ko_stamp(to)
		_emit(sh.b, 60, "chunk", _sap(to.sp), 520, 340, 1.3)
		_splat(_sap(to.sp), 3)
		shake = 0.5
		flash = 0.25
		_sfx("ko", 0.06)

func _prop(name: String) -> Texture2D:
	for ext in ["png", "webp"]:
		var t := _tex("battle/props/%s.%s" % [name, ext])
		if t != null:
			return t
	return null

func _draw_shots() -> void:
	for sh in shots:
		if sh.has("war"):
			_draw_war_shot(sh)
			continue
		_bw_lock(sh)
		var u := clampf(sh.t / sh.dur, 0.0, 1.0)
		var a: Vector2 = sh.a
		var b: Vector2 = sh.b
		var st: String = STYLE.get(sh.sp, "throw")
		var sc := 2.0 if sh.big else 0.85   # Nero 12:19: plain attacks stay small, ultimates go big
		var col: Color = TYPE_COL[D.SPECIES[sh.sp].type]
		var tex := _prop(PROP.get(sh.sp, ""))
		match st:
			"throw", "spit":
				var h := -150.0 * sc
				var p := a.lerp(b, u) + Vector2(0, h * 4.0 * u * (1.0 - u))
				for i in 6:
					var uu := maxf(0.0, u - i * 0.04)
					var pp := a.lerp(b, uu) + Vector2(0, h * 4.0 * uu * (1.0 - uu))
					draw_circle(pp, (10 - i) * sc * 0.8, Color(col if st == "throw" else Color("#9c5cd6"), 0.25 - i * 0.035))
				if tex != null:
					draw_set_transform(boff + p * k, u * 14.0, Vector2(k, k) * sc)
					draw_texture_rect(tex, Rect2(-40, -40, 80, 80), false)
					draw_set_transform(boff, 0.0, Vector2(k, k))
				elif st == "throw":
					draw_circle(p, 18 * sc, Color("#6a7a2a"))
					for i in 10:
						var d := Vector2.from_angle(i * TAU / 10.0 + u * 14.0)
						draw_line(p + d * 14 * sc, p + d * 30 * sc, Color("#d8e0a0"), 3.0 * sc)
					draw_circle(p, 11 * sc, Color("#9c6ad6"))
				else:
					draw_circle(p, 15 * sc, Color("#3a1a5a"))
					draw_circle(p + Vector2(-4, -5) * sc, 5 * sc, Color(1, 1, 1, 0.6))
					draw_circle(p + Vector2(0, 16) * sc, 5 * sc, Color("#9c5cd6"))
			"whip":
				var reach := sin(minf(u * 1.3, 1.0) * PI * 0.5)
				var pts := PackedVector2Array()
				var n := 18
				var nrm := (b - a).orthogonal().normalized()
				for i in n + 1:
					var f := float(i) / n * reach
					pts.append(a.lerp(b, f) + nrm * sin(f * PI * 2.0 + u * 8.0) * 30.0 * (1.0 - f) * sc)
				draw_polyline(pts, Color("#3a5a2a"), 9.0 * sc)
				draw_polyline(pts, Color("#6a9a4a"), 4.0 * sc)
				for i in range(2, pts.size(), 3):
					draw_line(pts[i], pts[i] + nrm * 12 * sc, Color("#e8d8c8"), 3.0)
				draw_circle(pts[pts.size() - 1], 14 * sc, Color("#c2243b"))
				if tex != null:
					draw_set_transform(boff + pts[pts.size() - 1] * k, (b - a).angle(), Vector2(k, k) * sc)
					draw_texture_rect(tex, Rect2(-60, -16, 120, 32), false)
					draw_set_transform(boff, 0.0, Vector2(k, k))
			"scythe", "jaws":
				var p := a.lerp(b, minf(u * 1.4, 1.0))
				var ang := (b - a).angle()
				if tex != null:
					draw_set_transform(boff + p * k, ang + (u - 0.5) * 3.0, Vector2(k, k) * sc)
					draw_texture_rect(tex, Rect2(-50, -50, 100, 100), false)
					draw_set_transform(boff, 0.0, Vector2(k, k))
				else:
					var r := 46.0 * sc
					var c1 := Color("#9fd27a") if st == "scythe" else Color("#c25a7a")
					draw_arc(p, r, ang - 1.4 + u * 2.4, ang + 0.2 + u * 2.4, 20, c1, 10.0 * sc)
					draw_arc(p, r * 0.8, ang - 1.2 + u * 2.4, ang + u * 2.4, 16, Color(1, 1, 1, 0.7), 3.0 * sc)
			"flare", "darts":
				var n2 := 3 if st == "darts" else 5
				for i in n2:
					var off2 := Vector2.from_angle((b - a).angle() + PI / 2) * (i - (n2 - 1) / 2.0) * 16.0 * sc
					var uu := clampf(u * 1.2 - i * 0.05, 0.0, 1.0)
					var p := a.lerp(b, uu) + off2 * (1.0 - uu)
					var dirv := (b - a).normalized()
					if st == "flare":
						draw_circle(p, 9 * sc, Color("#fff4c8"))
						draw_circle(p, 5 * sc, Color("#f2c14e"))
						draw_line(p, p - dirv * 40 * sc, Color(1, 0.95, 0.7, 0.5), 6.0 * sc)
					else:
						draw_line(p - dirv * 22 * sc, p, Color("#e8e0c8"), 3.0 * sc)
						draw_circle(p - dirv * 24 * sc, 7 * sc, Color(1, 1, 1, 0.6))
			"fist":
				var rise := sin(minf(u * 1.2, 1.0) * PI * 0.5)
				var base := b + Vector2(0, 44)
				var p := base + Vector2(0, -70 * rise * sc)
				draw_colored_polygon(PackedVector2Array([base + Vector2(-26, 0) * sc, p + Vector2(-20, 10) * sc, p + Vector2(20, 10) * sc, base + Vector2(26, 0) * sc]), Color("#4a6a2a"))
				if tex != null:
					draw_set_transform(boff + p * k, 0.0, Vector2(k, k) * sc)
					draw_texture_rect(tex, Rect2(-40, -50, 80, 80), false)
					draw_set_transform(boff, 0.0, Vector2(k, k))
				else:
					draw_circle(p, 26 * sc, Color("#5f8a48"))
					for i in 4:
						draw_circle(p + Vector2(-15 + i * 10, -18) * sc, 8 * sc, Color("#7fb069"))
				if randf() < 0.5:
					_emit(base, 1, "dirt", [Color("#5a3a2a")], 160, 160, 0.7)
	for h in hits:
		var a2: float = 1.0 - h.t / float(h.get("life", 0.3))
		if a2 <= 0.0:
			continue
		if _draw_melee_hit(h, a2):
			continue
		if h.get("shape", "") == "ring":
			var rq: float = h.t / 0.3
			var rk := sqrt(_fxk())
			draw_arc(h.p, lerpf(58.0, 22.0, rq) * rk, 0, TAU, 32, Color(h.col, a2), 5.0 * rk)
			draw_arc(h.p, lerpf(20.0, 46.0, rq) * rk, 0, TAU, 32, Color(1, 1, 1, a2 * 0.9), 3.0 * rk)
			continue
		var tex2 := _prop("impact_burst")
		var r2: float = (40.0 + 80.0 * h.t / 0.3) * (1.6 if h.big else 1.0)
		var hc: Color = h.get("col", Color(1, 1, 1))
		if not h.big:
			r2 *= 0.55
		if tex2 != null:
			draw_set_transform(boff + h.p * k, h.rot, Vector2(k, k))
			draw_texture_rect(tex2, Rect2(-r2, -r2, r2 * 2, r2 * 2), false, Color(Color(1, 1, 1).lerp(hc, 0.55), a2))
			draw_set_transform(boff, 0.0, Vector2(k, k))
		else:
			var star := PackedVector2Array()
			for i in 16:
				star.append(h.p + Vector2.from_angle(h.rot + i * TAU / 16.0) * (r2 if i % 2 == 0 else r2 * 0.45))
			draw_colored_polygon(star, Color(1, 0.95, 0.8, 0.75 * a2))

func _end_round() -> void:
	var was: Array = shown_score.duplicate()
	shown_score = R.score.duplicate()
	round_res.append(0 if int(shown_score[0]) > int(was[0]) else (1 if int(shown_score[1]) > int(was[1]) else 2))
	if B.war() and R.last_round is Dictionary:
		var gi := 0
		for g in R.last_round.get("gone", []):
			var wk := {"side": int(g.side), "pos": g.pos, "sp": str(g.sp), "t": -0.25 - gi * 0.5,
				"dx": (-1.0 if int(g.pos.x) < 2 else 1.0), "uid": int(g.uid)}
			walkers.append(wk)
			shouts.append({"uid": -1, "wk": wk, "p": Vector2.ZERO, "text": SULKS[randi() % SULKS.size()], "t": wk.t - 0.55,
				"life": 2.6, "side": wk.side, "small": true, "shown": 0})
			gi += 1
	if LEAVE and not B.war():
		_beaten_leave()
	phase = "round"
	t_phase = 0.0
	var w: int = int(R.last_round.get("winner", R.winner)) if R.last_round is Dictionary else int(R.winner)
	w = clampi(w, 0, 2)
	lane_rev_on = false
	if R.overgod >= 0:
		_bark("overgod")
		if _sd():
			banner = {"text": "THE OVERGOD RISES", "col": GOLD, "t": 0.0}
			_sfx("legend_moment", 0.0)
			_sfx("lane/overgod_roar", 0.0)
		else:
			_start_overgod()
	else:
		banner = {"text": ["ROUND WON!", "ROUND LOST", "DRAW"][w], "col": [MINT, BLOOD, LILAC][w], "t": 0.0}
		if w < 2:
			_bark("round_lost" if w == 0 else "round_won")
		var lanes: Array = R.last_round.get("lanes", []) if R.last_round is Dictionary else []
		if _sd() and lanes.size() == B.COLS:
			# lane-by-lane showdown: each lane lights up in turn, the tally counts, then the banner
			banner.text = ["LANES WON!", "LANES LOST", "LANES TIED"][w]
			banner_wait = banner
			banner = {}
			lane_rev_on = true
			lane_rev = -1
		else:
			_sfx("crowd" if w == 0 else "growl", 0.03)
	if w == 0 or R.overgod == 0:
		_stage_fx("confetti", GOLD)
		_stage_fx("pyro", GOLD)
	if not recap.is_empty():
		recap.why = _round_why(w)
	units.clear()

## Lane clash facts for the story stars (story thread): lanes, combos, God, poison, empty lanes.
func _sd_facts() -> Dictionary:
	var f := {}
	var ln: Array = R.last_round.get("lanes", []) if R.last_round is Dictionary else []
	f["lanes"] = [ln.count(0), ln.count(1)]
	f["lanes_won"] = ln.count(0)
	f["lanes_lost"] = ln.count(1)
	for s in 2:
		var e = SDC.COMBO.get(R.band_of(s), {})
		var got: bool = e is Dictionary and str(e.get("payoff", "")) in R.side[s].get("played", [])
		if s == 0:
			f["combo"] = got
		else:
			f["rival_combo"] = 1 if got else 0
	f["god"] = int(tally.get("giants", 0)) >= 5
	var poisoned := 0
	var lanes_with := {}
	for u in R.start_units:
		if int(u.side) != 0 or B.is_flower(str(u.sp)):
			continue
		lanes_with[int(u.pos.x)] = true
		if int(u.get("poison", 0)) > 0:
			poisoned += 1
	f["poisoned"] = poisoned
	f["empty_lanes"] = B.COLS - lanes_with.size()
	return f

## Lane-by-lane showdown reveal (lane-clash thread: one lane at a time, the others dimmed, a tally).
const LANE_T0 := 0.35
const LANE_STEP := 0.6
var lane_rev_on := false
var lane_rev := -1
var banner_wait := {}

func _lane_reveal(x: int) -> void:
	var lanes: Array = R.last_round.get("lanes", [])
	var l: int = int(lanes[x])
	if x == 0 or lanes.slice(0, x).count(l) == 0:
		if l < 2:
			_bark("lane_won" if l == 1 else "lane_lost")
	_sfx("lane/lane_tick", 0.05)
	if l == 0:
		_sfx("lane/lane_won", 0.0)
		_buzz(18)
	elif l == 1:
		_sfx("lane/lane_lost", 0.0)

func _lane_x(x: int) -> float:
	return (_cell(0, Vector2i(x, 0)).get_center().x + _cell(1, Vector2i(x, 0)).get_center().x) / 2.0

func _draw_lane_reveal() -> void:
	if not lane_rev_on:
		return
	var lanes: Array = R.last_round.get("lanes", [])
	if lanes.size() < B.COLS:
		return
	var cur := lane_rev
	var done := t_phase > LANE_T0 + LANE_STEP * B.COLS
	# dim every lane but the one being called
	if not done:
		for s in 2:
			for y in B.ROWS:
				for x in B.COLS:
					if x != cur:
						draw_rect(_cell(s, Vector2i(x, y)).grow(3), Color(0.02, 0.0, 0.04, 0.55))
	var n := [0, 0]
	for x in mini(cur + 1, B.COLS):
		var l: int = int(lanes[x])
		if l < 2:
			n[l] += 1
		var col: Color = [MINT, Color("#ff6b6b"), LILAC][clampi(l, 0, 2)]
		var age := t_phase - (LANE_T0 + LANE_STEP * x)
		var pop := 1.0 + 0.45 * clampf(1.0 - age * 4.0, 0.0, 1.0)
		var c := Vector2(_lane_x(x), MID_Y)
		draw_circle(c, 36 * pop, Color(0.06, 0.03, 0.08, 0.92))
		draw_arc(c, 36 * pop, 0, TAU, 32, col, 5.0)
		_t(c + Vector2(0, 7), ["YOU", "THEM", "DRAW"][clampi(l, 0, 2)], m.rocker, int(18 * pop), col, true)
	var tr := Rect2(VW / 2 - 130, 92, 260, 56)
	var tb := StyleBoxFlat.new()
	tb.bg_color = Color(0.08, 0.04, 0.06, 0.92)
	tb.border_color = GOLD
	tb.set_border_width_all(3)
	tb.set_corner_radius_all(12)
	draw_style_box(tb, tr)
	_t(tr.get_center() + Vector2(0, 12), "LANES %d - %d" % [n[0], n[1]], m.metal, 34, BONE, true)

## One plain line on why the round went the way it did (Nero 14:41: "I often lose, but idk why").
func _round_why(w: int) -> String:
	var fighters := [0, 0]
	var fell := [0, 0]
	var froze := 0
	var side_of := {}
	for u in R.start_units:
		side_of[u.uid] = u.side
		if not B.is_flower(u.sp):
			fighters[u.side] += 1
	for e in events:
		if e.kind == "die" and side_of.has(e.get("to", -1)):
			fell[side_of[e.to]] += 1
		elif e.kind == "chill" and side_of.get(e.get("to", -1), 1) == 0:
			froze += int(e.amt)
	var hp: Array = R.last_round.get("hp", [0, 0])
	if R.overgod >= 0:
		return ""
	if B.war():
		# GARDEN WAR: the round goes to whoever hit the other Skulled One harder
		var sk: Array = R.last_round.get("skull_hit", [0, 0])
		var tail := ""
		var ng: int = 0
		for g in R.last_round.get("gone", []):
			if int(g.side) == 0:
				ng += 1
		if ng > 0:
			tail = " %d of yours walked off after a second defeat." % ng
		if int(sk[0]) == 0 and int(sk[1]) == 0:
			return "Nobody got through the fence." + tail
		return "You hit their Skulled One for %d, they hit yours for %d. Open columns let fighters through.%s" % [int(sk[1]), int(sk[0]), tail]
	if fighters[0] == 0:
		return "No fighters planted: flowers help, but can't win a round."
	if fighters[1] == 0:
		return "They had no fighters on the field."
	var best: String = str(recap.top[mini(w, 1)]).replace("_", " ")
	if w == 1:
		if fighters[0] <= 2 and fighters[1] >= 3:
			return "They had %d fighters to your %d. Keep 3 fighters while you grow a giant." % [fighters[1], fighters[0]]
		if fell[0] >= fighters[0]:
			var why := "All your fighters fell. Their %s hit hardest." % best if best != "" else "All your fighters fell."
			if froze >= 4:
				why += " You were frozen %d ticks." % froze
			return why
		return "Time ran out: they kept more health (%d vs your %d)." % [hp[1], hp[0]]
	if w == 0:
		if fell[1] >= fighters[1]:
			return "Every rival fighter fell. Your %s led the way." % best if best != "" else "Every rival fighter fell."
		return "Time ran out: you kept more health (%d vs %d)." % [hp[0], hp[1]]
	return "Even health when time ran out."

## Forecast (Nero 14:59, card A): while you plant, who would win if the fight started now, and why.
var fc := {}
var fc_key := 0
var fc_t := 0.0
const FC_R := Rect2(130, 472, 460, 74)

func _draw_forecast() -> void:
	if _close():
		_draw_forecast_tag()
		return
	var r := FC_R if not _wide() else Rect2(-wing / 2.0 - FC_R.size.x / 2.0, 330, FC_R.size.x, FC_R.size.y)
	var a := clampf(fc_t * 4.0, 0.0, 1.0)
	var w: int = int(fc.winner)
	var col: Color = [MINT, Color("#ff6b6b"), LILAC][w]
	var pq := _tex("battle/ui/plaque_glass_9slice.png")
	if pq != null:
		_nine(pq, r.grow(4), [40, 40, 40, 40], 0.5, Color(1, 1, 1, 0.9 * a))
	else:
		_panel(r, col, 0.9 * a, 14)
	_t(Vector2(r.position.x + 18, r.position.y + 30), "IF YOU FIGHT NOW:", m.rocker, 15, Color(BONE, 0.75 * a), false)
	var head: String = ["YOU WIN THE ROUND", "YOU LOSE THE ROUND", "A DRAW"][w]
	if not _has_fighter():
		head = "NO FIGHTERS: YOU LOSE"
	if int(fc.get("overgod", -1)) == 0:
		head = "YOUR OVERGOD RISES"
	elif int(fc.get("overgod", -1)) == 1:
		head = "THEIR OVERGOD RISES"
	_t(Vector2(r.position.x + 300, r.position.y + 32), head, m.metal, 24, Color(col, a), true)
	var left: Array = fc.left
	var hp: Array = fc.hp
	var line := "fighters standing %d vs %d   health left %d vs %d" % [left[0], left[1], hp[0], hp[1]]
	_t(Vector2(r.get_center().x, r.position.y + 54), line, m.rocker, 15, Color(BONE, a), true)
	# tug bar: your share of the health left
	var tot := maxf(1.0, float(hp[0]) + float(hp[1]))
	var br := Rect2(r.position.x + 24, r.end.y - 12, r.size.x - 48, 6)
	draw_rect(br, Color(Color("#ff6b6b"), 0.85 * a))
	draw_rect(Rect2(br.position, Vector2(br.size.x * float(hp[0]) / tot, br.size.y)), Color(MINT, 0.95 * a))

## Spec 3 (option A): the forecast as an iron tag in symbols, above the rival's garden (the gap between
## the gardens is too small for it once they sit close): [crest][fighters][health]  VERDICT  [crest][fighters][health].
## Nero 17 Dec 19:31 "the plaque looks pretty bad": FC_STYLE "tag" (0.18.37) / "board" enamel scoreboard,
## big numbers on each side and the verdict in the middle / "tug" the verdict over a tug-of-war bar of
## health left / "big" the rusted tag kept, everything at twice the size.
static var FC_STYLE := "board"
func _fc_head() -> String:
	var head: String = ["YOU WIN", "YOU LOSE", "DRAW"][int(fc.winner)]
	if not _has_fighter():
		head = "NO FIGHTERS"
	if int(fc.get("overgod", -1)) == 0:
		head = "OVERGOD!"
	elif int(fc.get("overgod", -1)) == 1:
		head = "THEIR OVERGOD"
	return head

func _enamel(r: Rect2, a: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.02, 0.04, 0.95 * a)
	sb.border_color = Color("#e8c15e", a)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.5 * a)
	sb.shadow_size = 8
	draw_style_box(sb, r)
	draw_rect(r.grow(-6), Color("#e8c15e", 0.3 * a), false, 1.0)
	for q in [r.position + Vector2(11, 11), Vector2(r.end.x - 11, r.position.y + 11), Vector2(r.position.x + 11, r.end.y - 11), r.end - Vector2(11, 11)]:
		draw_circle(q, 3.2, Color("#8a7a52", a))
		draw_circle(q - Vector2(1, 1), 1.3, Color(1, 1, 1, 0.6 * a))

func _fc_icon(rel: String, c: Vector2, sz: float, a: float) -> void:
	var t := _tex(rel)
	if t != null:
		draw_texture_rect(t, Rect2(c - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), false, Color(1, 1, 1, a))

func _draw_forecast_v3(r: Rect2, a: float) -> void:
	var head := _fc_head()
	var win: bool = int(fc.winner) == 0 and _has_fighter()
	var left: Array = fc.left
	var hp: Array = fc.hp
	var crest := ["battle/cards_ui/badge_%s.png" % arch, "battle/cards_ui/badge_%s.png" % _rarch()]
	match FC_STYLE:
		"board":
			r = Rect2(40, r.position.y, VW - 80, 92)
			_enamel(r, a)
			var cy := r.position.y + 50.0
			for sd in 2:
				var sgn := 1.0 if sd == 0 else -1.0
				var ex := r.position.x + 44.0 if sd == 0 else r.end.x - 44.0
				_fc_icon(crest[sd], Vector2(ex, cy), 50.0, a)
				var nx := ex + sgn * 58.0
				_fc_icon("battle/cards_ui/icon_grow.png", Vector2(nx, cy - 2), 30.0, a)
				_t(Vector2(nx + sgn * 30.0, cy + 12), str(left[sd]), m.metal, 32, Color(_side_col(sd), a), true)
				_fc_icon("battle/cards_ui/stat_hp.png", Vector2(nx + sgn * 70.0, cy - 2), 30.0, a)
				_t(Vector2(nx + sgn * 104.0, cy + 12), str(hp[sd]), m.metal, 32, Color(_side_col(sd), a), true)
			_t(Vector2(r.get_center().x, r.position.y + 27), "IF YOU FIGHT NOW", m.rocker, 16, Color(BONE, 0.85 * a), true)
			var hs := _fit(head, m.metal, 34, 210)
			_gild(Vector2(r.get_center().x, cy + 18), head, m.metal, hs, win)
		"tug":
			r = Rect2(60, r.position.y, VW - 120, 92)
			_enamel(r, a)
			_t(Vector2(r.position.x + 24, r.position.y + 30), "IF YOU FIGHT NOW", m.rocker, 16, Color(BONE, 0.85 * a), false)
			_gild(Vector2(r.end.x - 24 - m.metal.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x / 2.0, r.position.y + 36), head, m.metal, 30, win)
			var br := Rect2(r.position.x + 70, r.position.y + 52, r.size.x - 140, 24)
			var tot := maxf(1.0, float(hp[0]) + float(hp[1]))
			var u := float(hp[0]) / tot if tot > 1.0 or hp[0] > 0 else 0.5
			draw_rect(br.grow(2), Color(0, 0, 0, 0.8 * a))
			draw_rect(Rect2(br.position, Vector2(br.size.x * u, br.size.y)), Color(YOU_COL, a))
			var rr := Rect2(br.position + Vector2(br.size.x * u, 0), Vector2(br.size.x * (1.0 - u), br.size.y))
			draw_rect(rr, Color(RIVAL_COL, a))
			var x := rr.position.x + 3.0
			while x < rr.end.x - 3.0:
				draw_line(Vector2(x, rr.end.y - 1), Vector2(minf(x + 14.0, rr.end.x - 1), rr.position.y + 1), Color(0.05, 0.02, 0.04, 0.5 * a), 2.0)
				x += 9.0
			_t(Vector2(br.position.x + 10, br.position.y + 20), "%d health · %d standing" % [int(hp[0]), int(left[0])], m.rocker, 17, Color(0.04, 0.02, 0.03, a), false)
			var rt := "%d standing · %d health" % [int(left[1]), int(hp[1])]
			_t(Vector2(br.end.x - 10 - m.rocker.get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x, br.position.y + 20), rt, m.rocker, 17, Color(0.04, 0.02, 0.03, a), false)
			_fc_icon(crest[0], Vector2(r.position.x + 38, br.get_center().y), 46.0, a)
			_fc_icon(crest[1], Vector2(r.end.x - 38, br.get_center().y), 46.0, a)
		_:
			r = Rect2(40, r.position.y - 4, VW - 80, 100)
			_iron_tag(r, a, true)
			var ink := Color(0.04, 0.02, 0.03, a)
			var cy2 := r.position.y + 54.0
			for sd in 2:
				var x0 := r.position.x + 74.0 if sd == 0 else r.end.x - 196.0
				_fc_icon("battle/cards_ui/icon_grow.png", Vector2(x0 + 14, cy2), 34.0, a)
				_t(Vector2(x0 + 50, cy2 + 13), str(left[sd]), m.metal, 36, ink, true)
				_fc_icon("battle/cards_ui/stat_hp.png", Vector2(x0 + 92, cy2), 34.0, a)
				_t(Vector2(x0 + 132, cy2 + 13), str(hp[sd]), m.metal, 36, ink, true)
			_t(Vector2(r.get_center().x, r.position.y + 26), "IF YOU FIGHT NOW", m.metal, 18, ink, true)
			var hs2 := _fit(head, m.rocker, 30, 170)
			var hw: float = m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs2).x
			var ch := Rect2(r.get_center().x - hw / 2.0 - 12.0, cy2 - 20.0, hw + 24.0, 38.0)
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.07, 0.04, 0.06, 0.96 * a)
			csb.set_corner_radius_all(5)
			draw_style_box(csb, ch)
			_gild(Vector2(r.get_center().x, cy2 + 11.0), head, m.rocker, hs2, win)

func _draw_forecast_tag() -> void:
	if _wide_land():
		_hdr_xf_on()
		_draw_forecast_tag_in()
		draw_set_transform(boff, 0.0, Vector2(k, k))
		return
	_draw_forecast_tag_in()
func _draw_forecast_tag_in() -> void:
	var a := clampf(fc_t * 4.0, 0.0, 1.0)
	var top := 130.0
	var r := Rect2(100, top, 520, minf(88.0, _ry() + 4.0 - top))
	if r.size.y < 56.0:
		r.size.y = 56.0
	if FC_STYLE != "tag":
		_draw_forecast_v3(r, a)
		return
	_iron_tag(r, a, true)
	var w: int = int(fc.winner)
	var head: String = ["YOU WIN", "YOU LOSE", "DRAW"][w]
	if not _has_fighter():
		head = "NO FIGHTERS"
	if int(fc.get("overgod", -1)) == 0:
		head = "OVERGOD!"
	elif int(fc.get("overgod", -1)) == 1:
		head = "THEIR OVERGOD"
	var left: Array = fc.left
	var hp: Array = fc.hp
	var cy := r.position.y + r.size.y * (0.38 if _tag_art() else 0.42)
	var ink := Color(0.04, 0.02, 0.03, a)
	for sd in 2:
		var x0 := r.position.x + (60.0 if _tag_art() else 40.0) if sd == 0 else r.end.x - (172.0 if _tag_art() else 156.0)
		var cr := _tex("battle/cards_ui/badge_%s.png" % (arch if sd == 0 else _rarch()))
		if cr != null:
			draw_texture_rect(cr, Rect2(Vector2(x0, cy - 20), Vector2(40, 40)), false, Color(1, 1, 1, a))
		var sp := _tex("battle/cards_ui/icon_grow.png")
		if sp != null:
			draw_texture_rect(sp, Rect2(Vector2(x0 + 44, cy - 12), Vector2(24, 24)), false, Color(1, 1, 1, a))
		_t(Vector2(x0 + 76, cy + 9), str(left[sd]), m.metal, 24, ink, false)
		var lf := _tex("battle/cards_ui/stat_hp.png")
		if lf != null:
			draw_texture_rect(lf, Rect2(Vector2(x0 + 92, cy - 13), Vector2(26, 26)), false, Color(1, 1, 1, a))
		_t(Vector2(x0 + 120, cy + 9), str(hp[sd]), m.metal, 24, ink, false)
	# verdict in the gilded channel, in the middle
	var hs := _fit(head, m.rocker, 22, 120)
	var hw: float = m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	var ch := Rect2(r.get_center().x - hw / 2.0 - 9.0, cy - 15.0, hw + 18.0, 28.0)
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.07, 0.04, 0.06, 0.96 * a)
	csb.set_corner_radius_all(5)
	draw_style_box(csb, ch)
	draw_line(Vector2(ch.position.x + 4, ch.end.y), Vector2(ch.end.x - 4, ch.end.y), Color(1, 1, 1, 0.35 * a), 1.0)
	_gild(Vector2(r.get_center().x, cy + 8.0), head, m.rocker, hs, w != 1)
	_t(Vector2(r.get_center().x, r.end.y - (19.0 if _tag_art() else 8.0)), "IF YOU FIGHT NOW  ·  TAP", m.metal, 16, Color(0.04, 0.02, 0.03, a), true)

## Nero 14:57: every match is recorded; the end screen copies it so it can be pasted into the chat.
## Files: user://match_logs/<time>.txt, the newest 20 kept.
const LOG_R := Rect2(720 / 2 - 170, 1140, 340, 62)
var match_text := ""
var log_copied := 0.0

var match_name := ""

## Saved after every round (Nero 15:14: all logs, automatically), so a quit match keeps its log too.
func _save_match_log() -> void:
	var ver := str(ProjectSettings.get_setting("application/config/version", ""))
	match_text = R.match_log(ver)
	if match_name == "":
		match_name = "%s_%s" % [Time.get_datetime_string_from_system().replace(":", "-"), rival_id]
	load("res://scripts/battle/match_logs.gd").save(match_name, match_text)

func _after_round() -> void:
	banner = {}
	if R.phase != "over":
		_save_match_log()
		match_text = ""
	if R.phase == "over" and GIG and gig.is_empty() and not gig_cast.is_empty():
		_start_gig()
		return
	if R.phase == "over":
		phase = "over"
		t_phase = 0.0
		reward = 8 if R.winner == 0 else 3
		if R.overgod == 0:
			reward = 20
		if story.get("no_mulch", false):
			reward = 0
		if m.gacha != null and reward > 0:
			m.gacha.add_resource("mulch", reward)
		gift_card = _bsides_gift() if R.winner == 0 and story.is_empty() else ""
		_sfx("legend_moment" if R.winner == 0 else "growl", 0.0)
		m.save["battles_played"] = int(m.save.get("battles_played", 0)) + 1   # the Quiet Plot tutorial watches this
		if R.winner == 0:
			var cw: Dictionary = m.save.get("card_wins", {})
			for sp in R.side[0].get("sown", {}):
				cw[sp] = int(cw.get(sp, 0)) + 1
			m.save["card_wins"] = cw
			_grown_tiers()
		_save_match_log()
		var info := {"winner": R.winner, "score": R.score.duplicate(), "overgod": R.overgod, "rival": rival_id, "arch": arch}
		info.merge(tally)
		if _sd():
			info.merge(_sd_facts(), true)
		if not R.puzzle.is_empty():
			info.merge(R.puzzle_facts(), true)
		match_over.emit(info)
		_bark("match_won" if R.winner == 1 else ("match_lost" if R.winner == 0 else "round_won"))
		return
	phase = "plant"
	fight_warned = false
	bury_ok = Vector2i(-1, -1)
	pmode = _home()
	shown_round = R.round_i
	shown_weather = R.weather
	t_phase = 0.0
	var grew: int = R.last_round.grew.size()
	if R.underdog == 0:
		_float(Vector2(VW / 2, 900), "COMEBACK: +3 WATER, SEEDLINGS START GROWN", WATER, true)
	elif R.underdog == 1:
		_float(Vector2(VW / 2, 300), "%s GETS A COMEBACK BOOST" % _rname().to_upper(), Color("#ff9a9a"), true)
	info = "Round %d. %s %s: %s" % [R.round_i + 1, ("%d survivors grew. " % grew) if grew > 0 else "", B.WEATHER[R.weather].name, B.WEATHER[R.weather].help]
	for s in 2:
		for p in R.plants(s):
			if R.at(s, p).uid in R.last_round.grew:
				_float(_cell(s, p).get_center() + Vector2(0, -36), "GREW!", MINT)
				_emit(_cell(s, p).get_center(), 10, "chunk", _sap(R.at(s, p).sp), 220, 220)
	_sfx("q_grow")

# ------------------------------------------------------------------ draw

func _arch_rect(i: int) -> Rect2:
	return Rect2(24 + (i % 2) * 342, 300 + (i / 2) * 430, 330, 410)

## Headliner candidates: the best plant of each battle species in your Quiet Plot.
func _headliners() -> Array:
	var best := {}
	var q: Dictionary = m.save.get("quiet", {})
	for e in q.get("cells", []):
		var pc: Dictionary = e.get("p", {})
		var sp: String = str(pc.get("species", ""))
		if sp == "" or not B.UNIT.has(sp) or B.is_flower(sp) or pc.has("fusion"):
			continue
		var f: String = str(pc.get("form", "S"))
		var lv: int = 0 if f == "S" else (1 if f in ["A", "B", "BL"] else 2)
		if pc.has("tier"):
			lv = int(pc.tier)
		if not best.has(sp) or lv > int(best[sp]):
			best[sp] = lv
	var out: Array = []
	for sp in best:
		out.append({"sp": sp, "lv": best[sp], "big": int(best[sp]) >= 2})
	out.sort_custom(func(a, b): return a.lv > b.lv)
	return out

func _bark(event: String) -> void:
	if not friend.is_empty() or not ResourceLoader.exists("res://scripts/story/rival_lines.gd"):
		return
	var line: String = load("res://scripts/story/rival_lines.gd").line(rival_id, event)
	if line == "":
		return
	bark = {"text": line, "t": 0.0, "shown": 0}
	if voices == null and ResourceLoader.exists("res://scripts/story/story_voices.gd"):
		voices = load("res://scripts/story/story_voices.gd").new()
		add_child(voices)

func _tick_bark(dt: float) -> void:
	if bark.is_empty():
		return
	bark.t += dt
	var n := mini(int(bark.t * 34.0), str(bark.text).length())
	while bark.shown < n:
		bark.shown += 1
		if voices != null and bark.shown % 2 == 1 and not m.reduce_motion:
			voices.blip(rival_id, str(bark.text)[bark.shown - 1], "", false)
	if bark.t > 1.0 + str(bark.text).length() / 34.0 + 1.8:
		bark = {}

var bark_right := true
func _draw_bark(anchor: Vector2) -> void:
	if bark.is_empty() or peek_card != "" or not show.is_empty():
		return   # a held card is read in peace (the bubble used to sit on top of it)
	var txt: String = str(bark.text).substr(0, int(bark.shown))
	# 17 Dec look-over: the parchment was always 430x86, so a one-word bark ("Hm.") sat as a speck in a big
	# empty sheet over the rival's garden. Size it to the whole line (measured once, so it doesn't grow
	# while typing), keep the tail end fixed, and read bigger.
	var fs := 22
	var full := str(bark.text)
	var one: float = m.body.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var w := clampf(one + 40.0, 170.0, 430.0)
	var hh: float = m.body.get_multiline_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, w - 32, fs, 3).y
	var r := Rect2(anchor, Vector2(w, clampf(hh + 34.0, 62.0, 110.0)))
	if bark_right:
		r.position.x = anchor.x + 430.0 - w
	var bt := _tex("battle/ui/bubble_9slice.png")
	if bt != null:
		# painted parchment; the tail is part of the bottom edge, so the box grows down to hold it
		if bark_right:
			# the rival sits on the right now: mirror the parchment so its tail points at them
			draw_set_transform(boff + Vector2(r.get_center().x, 0) * k, 0.0, Vector2(-k, k))
			_nine(bt, Rect2(Vector2(-r.size.x / 2, r.position.y), r.size + Vector2(0, 30)), [80, 40, 40, 75], 0.42)
			draw_set_transform(boff, 0.0, Vector2(k, k))
		else:
			_nine(bt, Rect2(r.position, r.size + Vector2(0, 30)), [80, 40, 40, 75], 0.42)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.96, 0.92, 0.86, 0.96)
		sb.set_corner_radius_all(18)
		sb.border_color = Color("#2a1a2a")
		sb.set_border_width_all(3)
		draw_style_box(sb, r)
		draw_colored_polygon(PackedVector2Array([r.position + Vector2(24, r.size.y - 2), r.position + Vector2(56, r.size.y - 2), r.position + Vector2(10, r.size.y + 26)]), Color(0.96, 0.92, 0.86, 0.96))
	draw_multiline_string(m.body, r.position + Vector2(16, 34), txt, HORIZONTAL_ALIGNMENT_LEFT, w - 32, fs, 3, Color("#2a1a2a"))

func _rname() -> String:
	return "Your friend" if not friend.is_empty() else str(B.RIVALS[rival_id].name)

func _rarch() -> String:
	return str(friend.arch) if not friend.is_empty() else str(B.RIVALS[rival_id].arch)

func my_code() -> String:
	var hl := {}
	var cands := _headliners()
	var pick: int = int(m.save.get("headliner_i", 0))
	if pick > 0 and pick <= cands.size():
		hl = {"sp": cands[pick - 1].sp, "big": cands[pick - 1].big}
	var d := {"a": str(m.save.get("battle_arch", "epic")), "g": _gardener(), "h": hl}
	var raw := JSON.stringify(d)
	var b64 := Marshalls.utf8_to_base64(raw).replace("=", "").replace("+", "-").replace("/", "_")
	return "CGB-%s-%04X" % [b64, hash(raw) & 0xFFFF]

static func read_code(code: String) -> Dictionary:
	code = code.strip_edges().replace(" ", "").replace("\n", "")
	if not code.begins_with("CGB-"):
		return {}
	var parts := code.split("-")
	if parts.size() < 3:
		return {}
	var body := "-".join(parts.slice(1, parts.size() - 1)).replace("-", "+").replace("_", "/")
	while body.length() % 4 != 0:
		body += "="
	var raw := Marshalls.base64_to_utf8(body)
	if raw == "" or ("%04X" % [hash(raw) & 0xFFFF]) != parts[parts.size() - 1]:
		return {}
	var d = JSON.parse_string(raw)
	if not (d is Dictionary) or not B.ARCHETYPES.has(str(d.get("a", ""))):
		return {}
	var g: Dictionary = d.get("g", {}) if d.get("g", {}) is Dictionary else {}
	var gg := {}
	for k2 in PARTS:
		gg[k2] = clampi(int(g.get(k2, 1)), 1, PARTS[k2])
	var hl := {}
	var h = d.get("h", {})
	if h is Dictionary and B.UNIT.has(str(h.get("sp", ""))) and not B.is_flower(str(h.get("sp", ""))):
		hl = {"sp": str(h.sp), "big": bool(h.get("big", false))}
	return {"arch": str(d.a), "g": gg, "hl": hl}

func _draw_friends() -> void:
	_overlay_bg()
	_t(Vector2(VW / 2, 92), "FRIEND BATTLES", m.metal, 48, Color("#f1d6ff"), true)
	draw_multiline_string(m.body, Vector2(50, 140), "Send your code to a friend. When they paste it, they fight a bot that plays your band, wears your gardener and brings your Headliner. No internet needed.", HORIZONTAL_ALIGNMENT_CENTER, VW - 100, 18, 4, BONE)
	_draw_you(Rect2(VW / 2 - 130, 240, 260, 260))
	var code := my_code()
	_panel(Rect2(40, 520, VW - 80, 120), LILAC, 0.9, 14)
	draw_multiline_string(m.body, Vector2(60, 552), code, HORIZONTAL_ALIGNMENT_CENTER, VW - 120, 15, 4, GOLD)
	_panel(Rect2(VW / 2 - 200, 660, 400, 80), GOLD, 0.95, 20)
	_t(Vector2(VW / 2, 712), "COPY MY CODE", m.metal, 32, BONE, true)
	_panel(Rect2(VW / 2 - 240, 790, 480, 80), MINT, 0.95, 20)
	_t(Vector2(VW / 2, 842), "PASTE A FRIEND'S CODE", m.metal, 30, BONE, true)
	if friend_msg != "":
		draw_multiline_string(m.body, Vector2(50, 910), friend_msg, HORIZONTAL_ALIGNMENT_CENTER, VW - 100, 20, 3, MINT)
	if not friend.is_empty():
		_panel(Rect2(VW / 2 - 200, 1000, 400, 70), BLOOD, 0.9, 20)
		_t(Vector2(VW / 2, 1046), "BACK TO THE BOT", m.rocker, 24, BONE, true)
	_t(Vector2(VW / 2, 1220), "DONE", m.metal, 40, BONE, true)

func _tap_friends(v: Vector2) -> void:
	if v.y > 1150:
		friends_open = false
		_sfx("q_tap")
		return
	if Rect2(VW / 2 - 200, 660, 400, 80).has_point(v):
		DisplayServer.clipboard_set(my_code())
		friend_msg = "Copied. Paste it in any chat to a friend."
		_sfx("q_tap")
	elif Rect2(VW / 2 - 240, 790, 480, 80).has_point(v):
		var f := read_code(DisplayServer.clipboard_get())
		if f.is_empty():
			friend_msg = "No friend code on the clipboard. Copy the whole CGB-... code first."
			_sfx("growl", 0.05)
		else:
			friend = f
			friend_msg = "Loaded: a %s band%s. Pick your band to fight them." % [B.ARCHETYPES[f.arch].name, (" with Headliner " + str(D.SPECIES[f.hl.sp].common).capitalize()) if not f.hl.is_empty() else ""]
			_sfx("crowd", 0.03)
	elif not friend.is_empty() and Rect2(VW / 2 - 200, 1000, 400, 70).has_point(v):
		friend = {}
		friend_msg = "Back to the house rivals."
		_sfx("q_tap")

func _gardener() -> Dictionary:
	var g: Dictionary = m.save.get("gardener", {})
	var out := {}
	for k2 in PARTS:
		out[k2] = clampi(int(g.get(k2, 1)), 1, PARTS[k2])
	return out

## Your gardener, layered outfit > skull > hat > tool on one canvas. flip faces it left.
## Nero 12:49: the busts' straight bottom cut must not show: the lowest third melts away in slices.
func _draw_bust(t: Texture2D, r: Rect2, tint: Color) -> void:
	var ts := t.get_size()
	var cut := 0.66
	draw_texture_rect_region(t, Rect2(r.position, Vector2(r.size.x, r.size.y * cut)), Rect2(Vector2.ZERO, Vector2(ts.x, ts.y * cut)), tint)
	var n := 14
	for i in n:
		var f0 := cut + (1.0 - cut) * float(i) / n
		var f1 := cut + (1.0 - cut) * float(i + 1) / n
		var a := pow(1.0 - (float(i) + 0.5) / n, 1.6)
		draw_texture_rect_region(t, Rect2(r.position.x, r.position.y + r.size.y * f0, r.size.x, r.size.y * (f1 - f0)), Rect2(0, ts.y * f0, ts.x, ts.y * (f1 - f0)), Color(tint, tint.a * a))

func _draw_you(r: Rect2, flip := false, tint := Color.WHITE) -> void:
	var g := _gardener()
	if flip:
		draw_set_transform(boff + Vector2(r.get_center().x, 0) * k, 0.0, Vector2(-k, k))
		r = Rect2(Vector2(-r.size.x / 2, r.position.y), r.size)
	for part in ["outfit", "skull", "hat", "tool"]:
		var t := _tex("battle/gardeners/parts/%s_%d.png" % [part, g[part]])
		if t != null:
			_draw_bust(t, r, tint)
	if flip:
		draw_set_transform(boff, 0.0, Vector2(k, k))

## The rival's bust: mood "" (plain), "won" or "lost" (falls back to plain while a face is being painted).
func _draw_rival(r: Rect2, mood := "", tint := Color.WHITE, flip := false) -> void:
	if flip:
		draw_set_transform(boff + Vector2(r.get_center().x, 0) * k, 0.0, Vector2(-k, k))
		r = Rect2(Vector2(-r.size.x / 2, r.position.y), r.size)
	_draw_rival_body(r, mood, tint)
	if flip:
		draw_set_transform(boff, 0.0, Vector2(k, k))

func _draw_rival_body(r: Rect2, mood := "", tint := Color.WHITE) -> void:
	if not friend.is_empty():
		for part in ["outfit", "skull", "hat", "tool"]:
			var pt := _tex("battle/gardeners/parts/%s_%d.png" % [part, friend.g[part]])
			if pt != null:
				_draw_bust(pt, r, tint if mood != "lost" else Color(0.7, 0.66, 0.75))
		return
	var base: String = RIVAL_ART.get(rival_id, "")
	if base == "":
		return
	var t: Texture2D = null
	if mood != "":
		t = _tex("battle/gardeners/%s_%s.png" % [base, mood])
	if t == null:
		t = _tex("battle/gardeners/%s.png" % base)
	if t != null:
		_draw_bust(t, r, tint)

func _overlay_bg() -> void:
	var bgt := _tex("battle/overlay_bg.jpg")
	if bgt != null:
		draw_texture_rect(bgt, Rect2(0, 0, VW, VH), false)
		draw_rect(Rect2(0, 0, VW, VH), Color(0.03, 0.01, 0.05, 0.55))
	else:
		draw_rect(Rect2(0, 0, VW, VH), Color(0.03, 0.01, 0.05, 0.92))

## B-SIDES: what the rules did off the fight (Elder Oak climbs, the seed wakes, ivy creeps, an egg hatches,
## a surfer comes back, water carried into this round) pops over its square, or over the water vial.
func _xp_notes() -> void:
	if R == null or not B.EXPANSION or R.xp_notes.is_empty():
		return
	var i := 0
	for n in R.xp_notes:
		var s: int = int(n.s)
		var p: Vector2i = n.p
		var at: Vector2
		if p.x >= 0:
			at = _cell(s, p).get_center() + Vector2(0, -36 - 26 * (i % 2))
		else:
			var vr: Rect2 = VIAL if s == 0 else (_rival_vial_wide() if _wide_land() else Rect2(4, _ry() + 20.0, 40, 200))
			at = Vector2(clampf(vr.get_center().x, 90.0, VW - 90.0), vr.position.y - 20)
		var col: Color = Color("#9fdcff") if str(n.txt).ends_with("WATER") else (GOLD if s == 0 else Color("#ff9a8a"))
		_float(at, str(n.txt), col, bool(n.get("big", false)))
		i += 1
	R.xp_notes.clear()

## B-SIDES: a Thousand-Year Seed asleep in the soil says when it wakes.
func _draw_seed_tag(s: int, p: Vector2i, r: Rect2) -> void:
	var c: Dictionary = R.at(s, p)
	if c.is_empty() or not c.get("dormant", false):
		return
	var tag := Rect2(r.position.x + 4, r.end.y - 30, r.size.x - 8, 24)
	draw_rect(tag, Color("#140c18", 0.88))
	draw_rect(tag, Color("#c9a86a"), false, 2.0)
	var wk := int(c.get("wake", 2))
	var txt := "WAKES NEXT ROUND" if wk <= R.round_i + 1 else "WAKES IN ROUND %d" % (wk + 1)
	_t(tag.get_center() + Vector2(0, 6), txt, m.rocker, _fit(txt, m.rocker, 13, tag.size.x - 6), Color("#e8d0a0"), true)

## B-SIDES squatters (Crowd Surfer, Lullaby, Cuckoo Egg, Ivy Creep): a name tag on the rival square they hold,
## until the art desk paints them (hook: battle/squat_<kind>.png, drawn over the square).
func _draw_squat(s: int, p: Vector2i, r: Rect2) -> void:
	if not B.EXPANSION:
		return
	_draw_seed_tag(s, p, r)
	if not R.squat(s).has(p):
		return
	var e: Dictionary = R.squat(s)[p]
	var k := str(e.k)
	var t := _tex("battle/squat_%s.png" % k)
	if t != null:
		# painted prop (512 square, lifted 24 px in its canvas): keep its aspect and stand it on the square
		# like a plant, feet just above the name tag (the bed rect is flat, so filling it squashed the prop)
		var pw := minf(r.size.x * 1.05, CELL * 1.1)
		var bob := sin(t_phase * 2.0 + p.x * 1.7 + s) * 1.5
		draw_texture_rect(t, Rect2(r.get_center().x - pw / 2, r.end.y - 22 - pw + bob, pw, pw), false)
	var col: Color = {"surfer": Color("#ff7a4a"), "lullaby": Color("#c8a8ff"), "cuckoo": Color("#e8d8a0"), "ivy": Color("#7fd08a")}.get(k, GOLD)
	var tag := Rect2(r.position.x + 4, r.end.y - 30, r.size.x - 8, 24)
	draw_rect(tag, Color("#140c18", 0.88))
	draw_rect(tag, col, false, 2.0)
	_t(tag.get_center() + Vector2(0, 6), str(B.SQUAT_NAME.get(k, k)).to_upper(), m.rocker, 13, col, true)

const EFFECT_ICON := {"overgrow": "icon_grow", "ripen": "icon_merge", "baptise": "icon_heal", "mosh": "icon_attack",
	"fuse": "icon_fuse", "anthem": "icon_charge", "seed_burst": "icon_grow", "weeds": "icon_bury", "frost": "icon_freeze",
	"uproot": "icon_uproot", "deep_graft": "icon_grow", "crowning_night": "headliner_star", "wall_of_death": "icon_fuse",
	"circle_pit": "icon_attack", "harmony": "icon_heal", "grand_chorus": "icon_charge", "spore_cloud": "icon_bury", "rot_bloom": "icon_bury",
	"last_call": "icon_uproot", "standing_ovation": "icon_grow", "hollow_crown": "icon_uproot",
	"xp_seed_vault": "icon_grow", "xp_rain_barrel": "icon_heal", "xp_sun_gap": "icon_grow", "xp_compost_heap": "icon_bury",
	"xp_thousand_year_seed": "icon_grow", "xp_face_off": "icon_attack", "xp_crowd_surfer": "icon_attack", "xp_encore_riff": "icon_attack",
	"xp_merch_run": "icon_charge", "xp_stage_invasion": "icon_uproot", "xp_setlist": "icon_grow", "xp_lullaby": "icon_freeze",
	"xp_verse": "icon_heal", "xp_chorus": "icon_heal", "xp_bridge": "icon_charge", "xp_match_point": "icon_attack",
	"xp_hex_mirror": "icon_poison", "xp_second_pressing": "icon_merge", "xp_drought": "icon_bury", "xp_cuckoo_egg": "icon_bury",
	"xp_plague_clock": "icon_poison", "xp_ivy_creep": "icon_poison",
	# card quality pass (21 Dec): every card says what it does on the spine; before, these fell back to the
	# music-note charge icon (or the grave for rival cards), and the poison icon was never used
	"death_wall": "icon_attack", "choir_harmony": "icon_heal", "blight_spores": "icon_poison", "rot_patch": "icon_poison",
	"graft": "icon_merge", "iron_bark": "icon_heal", "stage_dive": "icon_attack", "chorus_line": "icon_grow",
	"reaper": "icon_uproot", "black_hail": "icon_uproot",
	"ld_doom": "icon_grow", "ld_pit": "icon_attack", "ld_epic": "icon_charge", "ld_grim": "icon_poison",
	"pt_root_bed": "icon_grow", "pt_twin_bed": "icon_fuse", "pt_deep_roots": "icon_heal", "pt_mosh_floor": "icon_attack",
	"pt_spike_pit": "icon_attack", "pt_crowd_surf": "icon_attack", "pt_encore": "icon_charge", "pt_choir_loft": "icon_heal",
	"pt_sprout_bed": "icon_grow", "pt_creeping_rot": "icon_poison", "pt_lone_shadow": "icon_attack", "pt_venom_well": "icon_poison",
	# DEEP CUTS (21 Dec)
	"dc_late_bloom": "icon_grow", "dc_rootstock": "icon_heal", "dc_transplant": "icon_merge", "dc_deep_well": "icon_heal", "dc_heartroot": "icon_heal", "dc_pilgrimage": "icon_grow", "dc_shove": "icon_uproot", "dc_headbang": "icon_attack", "dc_pit_call": "icon_charge", "dc_trophy_belt": "icon_attack", "dc_pit_opener": "icon_attack", "dc_king_of_the_pit": "icon_attack", "dc_reprise": "icon_grow", "dc_last_note": "icon_charge", "dc_cover_version": "icon_fuse", "dc_backing_vocals": "icon_heal", "dc_reunion_tour": "icon_grow", "dc_bad_review": "icon_bury", "dc_unplugged": "icon_freeze", "dc_seed_of_rot": "icon_poison", "dc_bootleg_tape": "icon_merge", "dc_drop_tuning": "icon_uproot"}

## One hand card as a big readable row: the card face on the left, name, cost and the full text.
func _draw_row(r: Rect2, id: String, on: bool) -> void:
	var cd := B.card(id)
	var ok: bool = B.cost(id) <= R.side[0].water
	_panel(r, GOLD if on else (LILAC if ok else Color(0.4, 0.35, 0.45)), 0.95, 16)
	var ch := r.size.y - 12
	_draw_card(Rect2(r.position + Vector2(8, 6), Vector2(ch * 2.0 / 3.0, ch)), id, on)
	var x := r.position.x + 18 + ch * 2.0 / 3.0
	var tw := r.end.x - x - (160 if on else 16)
	var nm: String = str(cd.name).replace("Sow ", "")
	_t(Vector2(x, r.position.y + 34), nm, m.metal, _fit(nm, m.metal, 30, tw - 70), GOLD if ok else Color(BONE, 0.5))
	# cost as water drops at the right of the name
	for k2 in B.cost(id):
		var c := Vector2(r.position.x + x - r.position.x + tw - 10 - k2 * 18, r.position.y + 24)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -11), c + Vector2(7, 2), c + Vector2(0, 9), c + Vector2(-7, 2)]), WATER if ok else Color(0.3, 0.35, 0.4))
	var kind := _frame_kind(id)
	var tag: String = {"plant": "PLANT", "spell": "SPELL", "blight": "HITS THE RIVAL", "god": "DEATH GOD" if not cd.get("headliner", false) else "HEADLINER"}[kind]
	if cd.has("species") and not cd.get("headliner", false):
		var u: Dictionary = B.base_stats(cd.species)   # lane clash: grey-box numbers
		tag = "FLOWER, NEVER DIES" if B.is_flower(cd.species) else "PLANT  %d HP  %d ATK  %s" % [u.hp, u.atk, str(D.SPECIES[cd.species].type).to_upper()]
	_t(Vector2(x, r.position.y + 56), tag, m.rocker, 15, MINT if ok else Color(MINT, 0.5))
	var ic: String = EFFECT_ICON.get(id, "headliner_star" if cd.get("headliner", false) else "")
	if ic != "":
		var it := _tex("battle/cards_ui/%s.png" % ic)
		if it != null:
			draw_texture_rect(it, Rect2(Vector2(x + tw - 46, r.position.y + 34), Vector2(44, 44)), false, Color(1, 1, 1) if ok else Color(1, 1, 1, 0.5))
	var txt: String = str(cd.text)
	if not ok:
		txt = "Needs %d water (you have %d). " % [B.cost(id), R.side[0].water] + txt
	var lines := int((r.size.y - 70) / 21.0)
	draw_multiline_string(m.body, Vector2(x, r.position.y + 80), txt, HORIZONTAL_ALIGNMENT_LEFT, tw - (54 if ic != "" else 0), 17, maxi(lines, 1), BONE if ok else Color(BONE, 0.55))

func _draw_focus() -> void:
	draw_rect(Rect2(0, 92, VW, 1094), Color(0.04, 0.02, 0.06, 0.97))
	var hand: Array = R.side[0].hand
	if hand.is_empty():
		_t(Vector2(VW / 2, 500), "No cards left. Press FIGHT!", m.metal, 34, BONE, true)
		return
	focus_i = clampi(focus_i, 0, hand.size() - 1)
	var id: String = hand[focus_i]
	var cd := B.card(id)
	var ok: bool = B.cost(id) <= R.side[0].water
	# neighbours peek in at the sides: tap or swipe to move
	if focus_i > 0:
		_draw_card(Rect2(-40 + slide * 0.3, 260, 160, 240), hand[focus_i - 1], false)
		_t(Vector2(44, 540), "<", m.metal, 56, Color(BONE, 0.8), true)
	if focus_i < hand.size() - 1:
		_draw_card(Rect2(VW - 120 + slide * 0.3, 260, 160, 240), hand[focus_i + 1], false)
		_t(Vector2(VW - 44, 540), ">", m.metal, 56, Color(BONE, 0.8), true)
	var cr := Rect2(CARD_F.position + Vector2(slide, 0), CARD_F.size)
	var glow := 0.5 + 0.5 * sin(t_phase * 3.0)
	var kind := _frame_kind(id)
	var kcol: Color = {"plant": MINT, "spell": Color("#8fc7ff"), "blight": Color("#9be36a"), "god": GOLD}[kind]
	if cd.has("species") and not cd.get("headliner", false):
		kcol = TYPE_COL[D.SPECIES[cd.species].type]
	var inner := Rect2(cr.position + Vector2(38 * cr.size.x / 512.0, 10), Vector2(cr.size.x * 436.0 / 512.0, cr.size.y - 20))
	var gsb := StyleBoxFlat.new()
	gsb.bg_color = Color(0, 0, 0, 0)
	gsb.set_corner_radius_all(26)
	gsb.shadow_color = Color(kcol, 0.35 + 0.25 * glow)
	gsb.shadow_size = 26
	draw_style_box(gsb, inner)
	_draw_card(cr, id, false)
	# big cost gem number over the frame's gem
	var gc: Vector2 = cr.position + Vector2(84 * cr.size.x / 512.0, 82 * cr.size.y / 768.0)
	draw_circle(gc, 34, Color("#1d4f8f") if ok else Color(0.25, 0.25, 0.3))
	draw_arc(gc, 34, 0, TAU, 28, Color("#bfe3ff"), 4.0)
	_cost_gem_state(gc, 34, ok)
	_t(gc + Vector2(0, 17), str(B.cost(id)), m.metal, 46, BONE, true)
	# type crest top-right for plants, effect icon for spells
	var crest: Texture2D = null
	if cd.get("headliner", false):
		crest = _tex("battle/cards_ui/headliner_star.png")
	elif cd.has("species"):
		crest = _tex("battle/cards_ui/badge_%s.png" % D.SPECIES[cd.species].type)
	elif EFFECT_ICON.has(id):
		crest = _tex("battle/cards_ui/%s.png" % EFFECT_ICON[id])
	if crest != null:
		draw_texture_rect(crest, Rect2(cr.end.x - 96, cr.position.y + 8, 88, 88), false)
	# stat chips for fighters: heart + sword with big numbers
	if cd.has("species") and not B.is_flower(cd.species):
		var u: Dictionary = B.base_stats(cd.species)   # lane clash: grey-box numbers
		var hpv: int = int(round(u.hp * (B.MULT[1] if cd.get("headliner", false) else 1.0)))
		var atv: int = int(round(u.atk * (B.MULT[1] if cd.get("headliner", false) else 1.0)))
		_stat_chip(Vector2(cr.position.x - 14, cr.end.y - 70), "icon_heal", str(hpv), Color("#e0566b"))
		_stat_chip(Vector2(cr.end.x - 112, cr.end.y - 70), "icon_attack", str(atv), Color("#f2a33a"))
	elif cd.has("species"):
		_stat_chip(Vector2(cr.position.x - 14, cr.end.y - 70), "icon_charge", "AURA", GOLD)
	# what it is and what it does
	var nm: String = str(cd.name).replace("Sow ", "")
	_t(Vector2(VW / 2, 768), nm.to_upper(), m.metal, _fit(nm.to_upper(), m.metal, 40, VW - 40), GOLD if ok else Color(BONE, 0.6), true)
	var chips: Array = []
	if cd.get("headliner", false):
		chips = ["HEADLINER", "ONCE PER MATCH", "STAYS GROWN"]
	elif cd.has("species"):
		var u2: Dictionary = B.UNIT[cd.species]
		chips = [str(D.SPECIES[cd.species].type).to_upper() + " BAND"]
		chips.append("FLOWER: NEVER DIES" if B.is_flower(cd.species) else "ULT: " + str(u2.get("ult", "")).to_upper())
		if not B.is_flower(cd.species) and B.POSITIONS:
			var rs := B.reach(cd.species)
			chips.append(B.REACH_NAME[rs] + (": FRONT +1" if rs in ["melee", "pierce"] else ": BACK +1"))
		chips.append("MERGE ON ITS TWIN")
	else:
		var tg: String = str(cd.get("target", ""))
		chips = [{"foe_plant": "ON A RIVAL PLANT", "foe_soil": "ON RIVAL SOIL", "foe_flower": "ON A RIVAL FLOWER", "none": "ANYWHERE", "soil": "ON YOUR SOIL", "patch": "ON ANY SQUARE OF YOURS"}.get(tg, "ON YOUR PLANT")]
		if cd.get("env", false):
			chips.append("DEATH GOD")
		if SHORT.has(id):
			chips.append(SHORT[id])
	var cx := 0.0
	var widths: Array = []
	for c in chips:
		widths.append(m.rocker.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24)
		cx += widths.back() + 8
	var x0 := VW / 2 - (cx - 8) / 2
	for i in chips.size():
		var rr := Rect2(x0, 786, widths[i], 30)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(kcol, 0.22)
		sb.border_color = Color(kcol, 0.9)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(15)
		draw_style_box(sb, rr)
		_t(rr.get_center() + Vector2(0, 6), chips[i], m.rocker, 15, BONE, true)
		x0 += widths[i] + 8
	var txt: String = str(cd.text)
	if not ok:
		txt = "Needs %d water (you have %d). " % [B.cost(id), R.side[0].water] + txt
	if _payoff_locked(id):
		txt = "LOCKED: NEEDS %s played first. " % _payoff_needs(id) + txt
	draw_multiline_string(m.body, Vector2(40, 850), txt, HORIZONTAL_ALIGNMENT_CENTER, VW - 80, 19, 6, BONE if ok else Color(BONE, 0.6))
	# outfit (skins): the card art wears it; tap to swap
	if cd.has("species"):
		var outs := _outfits(cd.species)
		if outs.size() > 1:
			var wid: String = m.save.get("skins", {}).get(cd.species, "")
			var wname: String = WardT.item(wid).get("name", "None") if wid != "" else "Plain"
			_panel(OUTFIT_R, Color("#d38cff"), 0.9, 18)
			_t(OUTFIT_R.get_center() + Vector2(0, 7), "OUTFIT: %s  (tap to change)" % wname, m.rocker, 17, Color("#f1d6ff"), true)
	# hand dots
	for i in hand.size():
		var dc := Vector2(VW / 2 + (i - (hand.size() - 1) / 2.0) * 26, 1074)
		draw_circle(dc, 8 if i == focus_i else 5, GOLD if i == focus_i else Color(LILAC, 0.6))
	_panel(SEE_R, MINT, 0.92, 18)
	_t(SEE_R.get_center() + Vector2(0, 8), "SEE GARDENS", m.rocker, 20, BONE, true)
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color("#c9962e") if ok else Color("#3a3440")
	sb2.set_corner_radius_all(22)
	sb2.border_color = BONE if ok else Color(LILAC, 0.5)
	sb2.set_border_width_all(3)
	draw_style_box(sb2, PLAY_R)
	_t(PLAY_R.get_center() + Vector2(0, 14), ("PLAY  " + nm.to_upper()) if ok else "NEED %d WATER" % B.cost(id), m.metal, _fit("PLAY  " + nm.to_upper(), m.metal, 36, PLAY_R.size.x - 30), Color("#2a1a1a") if ok else Color(BONE, 0.6), true)

func _stat_chip(p: Vector2, icon: String, val: String, col: Color) -> void:
	var r := Rect2(p, Vector2(126, 62))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.03, 0.08, 0.95)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(31)
	draw_style_box(sb, r)
	var it := _tex("battle/cards_ui/%s.png" % icon)
	if it != null:
		draw_texture_rect(it, Rect2(p + Vector2(4, 4), Vector2(54, 54)), false)
	_t(Vector2(p.x + 92, p.y + 46), val, m.metal, 40 if val.length() <= 2 else 22, BONE, true)

func _choose_focus() -> void:
	var hand: Array = R.side[0].hand
	if focus_i >= hand.size():
		return
	var id: String = hand[focus_i]
	var cd := B.card(id)
	if B.cost(id) > R.side[0].water:
		_float(PLAY_R.get_center(), "NEED %d WATER" % B.cost(id), WATER)
		_sfx("q_tap", 0.3)
		return
	sel = focus_i
	pmode = "place"
	info = "Tap a glowing square to play %s." % cd.name
	if R.fallback(0, id):
		info = "%s has no target: tap an empty square of yours to bank +1 water for next round." % cd.name
	_sfx("q_tap")

func _swipe(d: int) -> void:
	var n: int = R.side[0].hand.size()
	var ni := clampi(focus_i + d, 0, maxi(n - 1, 0))
	if ni != focus_i:
		focus_i = ni
		slide = 160.0 * d
		_sfx("q_tap", 0.15)

func _draw_cardlist() -> void:
	draw_rect(Rect2(0, 92, VW, 1094), Color(0.04, 0.02, 0.06, 0.93))
	var hand: Array = R.side[0].hand
	if hand.is_empty():
		_t(Vector2(VW / 2, 500), "No cards left. Press FIGHT!", m.metal, 34, BONE, true)
	for i in hand.size():
		_draw_row(_row_rect(i, hand.size()), hand[i], false)
	_panel(SEE_R, MINT, 0.92, 18)
	_t(SEE_R.get_center() + Vector2(0, 9), "SEE THE GARDENS", m.rocker, 22, BONE, true)
	_t(Vector2(SEE_R.end.x + 20, SEE_R.get_center().y + 7), "Tap a card to play it", m.rocker, 18, Color(LILAC, 0.9))

func _draw_wardrobe() -> void:
	_overlay_bg()
	_t(Vector2(VW / 2, 92), "YOUR GARDENER", m.metal, 48, Color("#f1d6ff"), true)
	_t(Vector2(VW / 2, 130), "A Skulled One who gardens in secret. Dress them up.", m.rocker, 18, MINT, true)
	var glow := 0.5 + 0.5 * sin(t_phase * 2.0)
	draw_circle(Vector2(VW / 2, 420), 230, Color(0.45, 0.2, 0.55, 0.18 + 0.08 * glow))
	_draw_you(Rect2(VW / 2 - 240, 170, 480, 480))
	var g := _gardener()
	var i := 0
	for part in PARTS:
		var y := 690 + i * 112
		_panel(Rect2(40, y, VW - 80, 96), LILAC, 0.9, 18)
		_t(Vector2(VW / 2, y + 34), part.to_upper(), m.rocker, 18, Color(LILAC, 0.9), true)
		_t(Vector2(VW / 2, y + 74), PART_NAMES[part][g[part] - 1], m.metal, 30, GOLD, true)
		_t(Vector2(84, y + 64), "<", m.metal, 48, BONE, true)
		_t(Vector2(VW - 84, y + 64), ">", m.metal, 48, BONE, true)
		i += 1
	_t(Vector2(VW / 2, 1220), "DONE", m.metal, 40, BONE, true)

func _tap_wardrobe(v: Vector2) -> void:
	if v.y > 1150:
		wardrobe = false
		_sfx("q_tap")
		return
	var i := 0
	for part in PARTS:
		var y := 690 + i * 112
		if v.y >= y and v.y <= y + 96:
			var g := _gardener()
			var d := -1 if v.x < VW / 2 else 1
			g[part] = (g[part] - 1 + d + PARTS[part]) % PARTS[part] + 1
			m.save["gardener"] = g
			m._write_save()
			_sfx("q_tap", 0.15)
			return
		i += 1

func _draw() -> void:
	if not visible:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.04))
	var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 12.0 if not m.reduce_motion else Vector2.ZERO
	boff = off + sh * k
	draw_set_transform(boff, 0.0, Vector2(k, k))
	if _wide() or land_on:
		_draw_wings_back()
	var board := _tex("battle/board_portrait.png")
	var bg := board if board != null and phase not in ["pick", "over"] else _tex("quiet/ui/plot_backdrop_portrait.png")
	if band > 4.0 and not _wide() and bg != null:
		# tall phones: the backdrop runs on into the bands above and below the frame (no black bars)
		var fb: Texture2D = _tex("battle/field/field_back.jpg") if (bg == board and _beds()) else bg
		if fb != null:
			draw_texture_rect_region(fb, Rect2(0, -band, VW, band + 2), Rect2(0, 0, fb.get_size().x, 2), Color(0.55, 0.5, 0.58))
			draw_texture_rect_region(fb, Rect2(0, VH - 2, VW, band + 2), Rect2(0, fb.get_size().y - 2, fb.get_size().x, 2), Color(0.55, 0.5, 0.58))
			# 15 Dec: the cel night backdrop has a moon near the top, and the 1.5x copy showed a second one
			# in the tall-phone band: the field backdrop now runs on as its own edge rows only
			if fb != _tex("battle/field/field_back.jpg"):
				draw_texture_rect(fb, Rect2(-VW * 0.25, -band, VW * 1.5, VH + band * 2.0), false, Color(0.4, 0.36, 0.44))
			else:
				# a night-sky fade: the backdrop's own edge colour darkening into the phone's edge
				var ec := _edge_cols(fb)
				var dk := Color("#07040a")
				draw_polygon(PackedVector2Array([Vector2(0, -band), Vector2(VW, -band), Vector2(VW, 16), Vector2(0, 16)]),
					PackedColorArray([dk, dk, ec[0], ec[0]]))
				draw_polygon(PackedVector2Array([Vector2(0, VH - 2), Vector2(VW, VH - 2), Vector2(VW, VH + band), Vector2(0, VH + band)]),
					PackedColorArray([ec[1], ec[1], dk, dk]))
	if (bg == board and _wide_land()) or (phase == "pick" and _pick_wide()) or (phase == "over" and _over_wide()):
		pass   # one garden across the whole screen: the full-width backdrop is already down, no phone column
	elif bg == board and bg != null and _beds() and _tex("battle/field/field_back.jpg") != null:
		draw_rect(Rect2(0, 15, VW, VH - 15), Color("#140c18"))
		draw_rect(Rect2(0, 0, VW, 16), _edge_cols(_tex("battle/field/field_back.jpg"))[0])
		draw_texture_rect(_tex("battle/field/field_back.jpg"), Rect2(0, 15, VW, VH), false)
	elif bg == board and bg != null:
		draw_rect(Rect2(0, 0, VW, VH), Color("#140c18"))
		draw_texture_rect(bg, Rect2(0, -BOARD_UP, VW, VH), false)
	elif bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VW, VH), false, Color(0.55, 0.5, 0.58))
	else:
		draw_rect(Rect2(0, 0, VW, VH), Color("#241830"))
	if phase == "pick":
		_draw_pick()
	elif phase == "over":
		_draw_over()
	else:
		_draw_board()
	if phase == "plant" and pmode == "cards" and not wardrobe and not friends_open:
		_draw_focus()
	_draw_stage_back()
	_draw_shots()
	_draw_fx()
	_draw_stage_front()
	if phase == "gig":
		_draw_gig_front()
	# the centre stage owns the middle during the fight: the rival's lines wait for the round's end
	if cut.is_empty() and phase not in ["pick", "fight", "gig"] and focus_a < 0.5:
		# the card view fills the middle: the rival talks under the card text, never over the card
		var focus_view: bool = phase == "plant" and pmode == "cards" and not wardrobe and not friends_open
		var ba := Vector2(150, 200) if phase == "over" else (Vector2(140, 935) if focus_view else Vector2(118, 372))
		if _wide() and phase != "over" and not focus_view:
			ba = Vector2(VW + wing / 2.0 - 215.0, 150)   # over the rival's head in the right wing
			if _pc():
				ba = Vector2(VW + _gap_w() / 2.0 - 215.0, 40)
		if land_on and phase != "over" and not focus_view:
			ba = Vector2(VW + 40.0, 24)
			if _wide_land():
				ba = Vector2(VW + 20.0, 96)
		_draw_bark(ba)
	if phase not in ["pick", "over"]:
		_draw_shows()
	# beaten plants walk out over the round recap, through the backstage
	for wk in walkers:
		if wk.get("leave", false):
			_draw_leaver(wk)
	if wardrobe:
		_draw_wardrobe()
	if friends_open:
		_draw_friends()
	if not cut.is_empty():
		if land_on:
			# horizontal layout: the cut-in plays in the middle of the whole screen, the rest dimmed
			var ca := clampf(float(cut.t) * 5.0, 0.0, 1.0) * clampf((2.6 - float(cut.t)) * 4.0, 0.0, 1.0)
			draw_rect(Rect2(-wing, 0, VW + wing + wr, vh_full) if _wide_land() else Rect2(0, 0, VW + wr, vh_full), Color(0.02, 0.0, 0.03, 0.7 * ca))
			var ob := boff
			if not _wide_land():
				boff += Vector2(wr / 2.0 * k, 0.0)   # the old board-left layout: centre on the whole screen
			draw_set_transform(boff, 0.0, Vector2(k, k))
			_draw_cut()
			boff = ob
			draw_set_transform(boff, 0.0, Vector2(k, k))
		else:
			_draw_cut()
	if _sd():
		_draw_payoff_beat()
	if not ogc.is_empty():
		_draw_overgod()
	if resign_ask:
		_draw_resign()
	if flash > 0.0:
		draw_rect(Rect2(0, 0, VW, VH), Color(1, 0.95, 0.85, flash * 0.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## --- the redesign's shared pieces (spec "one UI language") ---
## A round pewter socket (the ring cropped from frame v2's top socket) with a dark recess.
func _socket(c: Vector2, d: float) -> void:
	var r := d / 2.0
	draw_circle(c + Vector2(0, 3), r * 0.98, Color(0, 0, 0, 0.55))
	for i in 6:
		draw_circle(c, r * 0.64 * (1.0 - i * 0.13), Color("#140b12").lerp(Color("#3a2b38"), i / 5.0))
	var ring := _tex("battle/ui/socket_ring.png")
	if ring != null:
		draw_texture_rect(ring, Rect2(c - Vector2(r, r), Vector2(d, d)), false)
	else:
		draw_arc(c, r * 0.82, 0, TAU, 32, Color("#9c8a96"), r * 0.3)

## A pewter rail (the bar the header and the divider hang on).
func _rail(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 3), r.size), Color(0, 0, 0, 0.5))
	var top := Color("#d2c3cb")
	var mid := Color("#9c8a96")
	var bot := Color("#5d5459")
	var my := r.position.y + r.size.y * 0.4
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, my), Vector2(r.position.x, my)]), PackedColorArray([top, top, mid, mid]))
	draw_polygon(PackedVector2Array([Vector2(r.position.x, my), Vector2(r.end.x, my), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([mid, mid, bot, bot]))
	draw_rect(r, Color("#22161d"), false, 2.0)
	draw_line(r.position + Vector2(2, 2), Vector2(r.end.x - 2, r.position.y + 2), Color(1, 1, 1, 0.5), 1.0)

## The gilded back arrow (mock-tools BACK_SVG) inside a socket.
func _back_arrow(c: Vector2, s: float) -> void:
	var k := s / 40.0
	var o := c - Vector2(20, 20) * k
	var pts := PackedVector2Array()
	var raw := [Vector2(6, 20), Vector2(19, 8), Vector2(19, 15)]
	for i in 9:
		var t := (i + 1) / 9.0
		raw.append(_bez(Vector2(19, 15), Vector2(26, 15), Vector2(33, 17), Vector2(35, 26), t))
	for i in 9:
		var t := (i + 1) / 9.0
		raw.append(_bez(Vector2(35, 26), Vector2(31, 22), Vector2(26, 22), Vector2(19, 23), t))
	raw.append(Vector2(19, 32))
	var cols := PackedColorArray()
	for q in raw:
		pts.append(o + q * k)
		var yy: float = (q.y - 8.0) / 24.0
		cols.append(Color("#fff3b8").lerp(Color("#f0c95a"), clampf(yy / 0.45, 0, 1)) if yy < 0.45 else Color("#f0c95a").lerp(Color("#a8721c"), clampf((yy - 0.45) / 0.3, 0, 1)))
	var ring := pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, Color("#120a0e"), 2.6 * k, true)
	draw_polygon(pts, cols)

func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return a * u * u * u + b * 3.0 * u * u * t + c * 3.0 * u * t * t + d * t * t * t

## Where the v2 header's pieces sit (shared by drawing and taps).
func _hdr_pips(side: int) -> Array:
	var n := B.to_win()
	var xs: Array = []
	if n == 4:
		for i in n:
			xs.append(186.0 + i * 36.0 if side == 0 else 534.0 - i * 36.0)
	else:
		for i in n:
			var t := float(i) / maxf(1.0, n - 1.0)
			xs.append(lerpf(186.0, 302.0, t) if side == 0 else lerpf(534.0, 418.0, t))
	return xs

func _draw_header_v2() -> void:
	# a dark band fading into the board (solid while the board still sits high: spec section 2 moves it)
	# Nero 01:14: no dark band ("useless, takes space"): the rail and sockets float over the scene,
	# with only a soft shadow under the rail
	var y := 56.0
	draw_rect(Rect2(40, y + 6, 640, 10), Color(0, 0, 0, 0.28))
	_rail(Rect2(40, y - 8, 640, 16))
	_socket(HDR_BACK_C, 80.0)
	_back_arrow(HDR_BACK_C, 48.0)
	var mine := _tex("battle/cards_ui/badge_%s.png" % arch)
	var theirs := _tex("battle/cards_ui/badge_%s.png" % _rarch())
	if mine != null:
		draw_texture_rect(mine, Rect2(Vector2(131 - 31, y - 31), Vector2(62, 62)), false)
	if theirs != null:
		draw_texture_rect(theirs, Rect2(Vector2(589 - 31, y - 31), Vector2(62, 62)), false)
	for sd in 2:
		var xs := _hdr_pips(sd)
		for i in xs.size():
			var won: bool = i < int(shown_score[sd])
			var pt := _tex("battle/ui/pip_%s_64.png" % (("won" if sd == 0 else "lost") if won else "empty"))
			var c := Vector2(xs[i], y)
			if pt != null:
				draw_texture_rect(pt, Rect2(c - Vector2(17, 17), Vector2(34, 34)), false)
			else:
				draw_circle(c, 15, (MINT if sd == 0 else BLOOD) if won else Color(0.1, 0.06, 0.12))
			if won and SIDE_CUES:
				_pip_mark(c, 9.0, sd == 0)
	var rc := Vector2(360, y + 4)
	_socket(rc, 104.0)
	_gild(rc + Vector2(0, 17), str(shown_round + 1), m.rocker, 50, true)
	var wc := Vector2(672, y)
	var wi := _tex("battle/weather/weather_%s.png" % shown_weather)
	if wi != null:
		draw_texture_rect(wi, Rect2(wc - Vector2(38, 38), Vector2(76, 76)), false)
	else:
		# clear night: a gold crescent until the art desk paints weather_clear.png
		# a gold crescent drawn as a shape (no dark disc now that the header floats over the scene)
		# built as disc minus offset disc (the old hand-made outline crossed itself: "Invalid polygon data" every frame)
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 32:
			var d := Vector2.from_angle(TAU * i / 32.0)
			outer.append(wc + d * 24.0)
			inner.append(wc + Vector2(10, -7) + d * 21.0)
		for cres in Geometry2D.clip_polygons(outer, inner):
			if not Geometry2D.is_polygon_clockwise(cres):
				draw_colored_polygon(cres, Color("#f1cd72"))

## The spine's third socket on cards without a health number (spells, flowers). UX audit 17 Dec + UI thread
## 21 Dec: the grey pewter cap read as meaningless. SOCKET_FILL "cap" = that cap (0.18.46), "empty" = a dark
## enamel recess, "target" = where the card goes: YOU (sky blue), RIVAL (red), ANY (gold).
static var SOCKET_FILL := "target"
## Short spine names for long card names (12+ letters were condensed to half width and shrunk, so a hand of
## REAPER'S VISIT and FROST had names of very different sizes). The full name stays on the back and in the tag.
static var SPINE_SHORT := true
const SPINE_NAME := {"hollow_crown": "CROWN", "pt_creeping_rot": "ROT", "pt_encore": "ENCORE", "xp_compost_heap": "COMPOST",
	"xp_crowd_surfer": "SURFER", "xp_plague_clock": "PLAGUE", "death_wall": "DEATH WALL", "ld_grim": "LANTERN",
	"ripen": "RIPENING", "sow_flytrap": "FLYTRAP", "sow_pitcher": "PITCHER", "sow_strangler_fig": "STRANGLER",
	"reaper": "REAPER", "sow_requiem_orchid": "ORCHID", "xp_stage_invasion": "INVASION", "xp_second_pressing": "PRESSING",
	"standing_ovation": "OVATION", "xp_thousand_year_seed": "1000-YR SEED"}
func _socket_fill(c: Vector2, rad: float, id: String) -> void:
	if SOCKET_FILL == "cap":
		_pewter_cap(c, rad)
		return
	draw_circle(c, rad, Color(0.05, 0.025, 0.045))
	draw_arc(c, rad * 0.86, PI * 1.05, PI * 1.95, 16, Color(0, 0, 0, 0.6), maxf(1.0, rad * 0.14))
	draw_arc(c, rad * 0.86, PI * 0.1, PI * 0.9, 16, Color(1, 1, 1, 0.08), maxf(1.0, rad * 0.08))
	var cd := B.card(id)
	if SOCKET_FILL != "target" or cd.has("species"):
		return
	var tg := str(cd.get("target", ""))
	var word := "YOU"
	var col := YOU_COL
	if tg.begins_with("foe"):
		word = "RIVAL"
		col = RIVAL_COL
	elif tg == "none":
		word = "ANY"
		col = GOLD
	draw_arc(c, rad * 0.8, 0, TAU, 28, Color(col, 0.85), maxf(1.5, rad * 0.1))
	var fs := _fit(word, m.rocker, int(rad * 0.95), rad * 1.78)
	_tout(c + Vector2(0, fs * 0.36), word, m.rocker, fs, col)

func _pewter_cap(c: Vector2, rad: float) -> void:
	var a := Color("#d2c3cb")
	var b := Color("#5d5459")
	var steps := 8
	draw_circle(c, rad, Color("#22161d"))
	for i in steps:
		var t := float(i) / steps
		# light centre pulled up-left: a dome lit from above
		draw_circle(c - Vector2(rad, rad) * 0.18 * t, rad * (1.0 - t) * 0.92, b.lerp(a, t))
	draw_circle(c - Vector2(rad, rad) * 0.38, rad * 0.16, Color(1, 1, 1, 0.55))
	draw_arc(c, rad, 0, TAU, 24, Color(0.08, 0.05, 0.07, 0.9), maxf(1.0, rad * 0.12))

func _draw_hide_socket(n: int) -> void:
	var c := _hide_c()
	_socket(c, 56.0)
	var g := Color("#f3cf62")
	var d := -1.0 if hand_hidden else 1.0   # down = hide, up = show
	var ch := PackedVector2Array([c + Vector2(-11, -5 * d - (6 if hand_hidden else 0)), c + Vector2(0, 6 * d - (6 if hand_hidden else 0)), c + Vector2(11, -5 * d - (6 if hand_hidden else 0))])
	draw_polyline(ch, Color(0, 0, 0, 0.6), 6.0)
	draw_polyline(ch, g, 3.5)
	if hand_hidden:
		_gild(c + Vector2(0, 18), str(n), m.rocker, 18, true)

func _hdr_back_c() -> Vector2:
	return Vector2(48, 50) if HDR_STYLE == "C" else HDR_BACK_C

func _draw_header_c() -> void:
	# a soft fade only, so the board shows through (Nero: "without the blue frame", floating)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(VW, 0), Vector2(VW, 132), Vector2(0, 132)]),
		PackedColorArray([Color("#140c18", 0.88), Color("#140c18", 0.88), Color("#140c18", 0.0), Color("#140c18", 0.0)]))
	var bc := _hdr_back_c()
	_socket(bc, 74.0)
	_back_arrow(bc, 44.0)
	for sd in 2:
		var cr := _tex("battle/cards_ui/badge_%s.png" % (arch if sd == 0 else _rarch()))
		var c := Vector2(254, 42) if sd == 0 else Vector2(466, 42)
		if cr != null:
			draw_texture_rect(cr, Rect2(c - Vector2(28, 28), Vector2(56, 56)), false)
	_gild(Vector2(360, 66), str(shown_round + 1), m.rocker, 64, true)
	# one row of pips, one per round: green won, red lost, the round being played rings gold
	var n := B.rounds()
	for i in n:
		var c := Vector2(360.0 + (i - (n - 1) / 2.0) * 30.0, 100.0)
		var kind := "empty"
		if i < round_res.size():
			kind = ["won", "lost", "empty"][int(round_res[i])]
		var pt := _tex("battle/ui/pip_%s_64.png" % kind)
		if pt != null:
			draw_texture_rect(pt, Rect2(c - Vector2(12, 12), Vector2(24, 24)), false)
		else:
			draw_circle(c, 11, MINT if kind == "won" else (BLOOD if kind == "lost" else Color(0.1, 0.06, 0.12)))
		if SIDE_CUES and kind != "empty":
			_pip_mark(c, 6.5, kind == "won")
		if i < round_res.size() and int(round_res[i]) == 2:
			draw_line(c - Vector2(6, 0), c + Vector2(6, 0), Color(BONE, 0.8), 2.0)
		if i == round_res.size() and i == shown_round and phase != "over":
			var pa := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 260.0)
			draw_arc(c, 14.5, 0, TAU, 24, Color("#f3cf62", pa), 2.5)
			draw_arc(c, 17.0, 0, TAU, 24, Color("#f3cf62", 0.25 * pa), 3.0)
	var wc := Vector2(670, 50)
	var wi := _tex("battle/weather/weather_%s.png" % shown_weather)
	if wi != null:
		draw_texture_rect(wi, Rect2(wc - Vector2(36, 36), Vector2(72, 72)), false)
	else:
		draw_circle(wc, 22, Color("#f1cd72"))
		draw_circle(wc + Vector2(9, -6), 19, Color("#1c1220"))

func _hdr_hit(v: Vector2) -> String:
	if HDR_STYLE == "C":
		if v.distance_to(_hdr_back_c()) < 46.0:
			return "back"
		if v.distance_to(Vector2(670, 50)) < 40.0:
			var wx2: Dictionary = B.WEATHER[shown_weather]
			return "%s: %s" % [wx2.name, wx2.help]
		if v.distance_to(Vector2(254, 42)) < 34.0:
			return "You: %s band" % B.ARCHETYPES[arch].name
		if v.distance_to(Vector2(466, 42)) < 34.0:
			return "%s · %s band" % [_rname(), B.ARCHETYPES[_rarch()].name]
		if v.x > 160.0 and v.x < 560.0:
			return "Round %d · first to %d wins · you %d, rival %d" % [shown_round + 1, B.to_win(), int(shown_score[0]), int(shown_score[1])]
		return ""
	if v.distance_to(HDR_BACK_C) < 48.0:
		return "back"
	if v.distance_to(Vector2(672, 56)) < 40.0:
		var wx: Dictionary = B.WEATHER[shown_weather]
		return "%s: %s" % [wx.name, wx.help]
	if v.distance_to(Vector2(131, 56)) < 34.0:
		return "You: %s band" % B.ARCHETYPES[arch].name
	if v.distance_to(Vector2(589, 56)) < 34.0:
		return "%s · %s band" % [_rname(), B.ARCHETYPES[_rarch()].name]
	if v.distance_to(Vector2(360, 60)) < 52.0 or (v.x > 160.0 and v.x < 560.0):
		return "Round %d · first to %d wins" % [shown_round + 1, B.to_win()]
	return ""

func _draw_back() -> void:
	_panel(BACK_R, LILAC, 0.9, 30)
	_t(BACK_R.get_center() + Vector2(0, 11), "<", m.metal, 34, BONE, true)

## UI spec 4 (option A): the band pick is four frame-v2 band cards with an iron deck tag + pen socket under each.
## PICK_V2 false keeps the old panels.
static var PICK_V2 := true
const PICK_FACE := {"doom": "fern", "pit": "thistle", "epic": "daisy", "grim": "nightshade"}
func _pick_v2() -> bool:
	return PICK_V2 and (PICK_STYLE == "banners" or not _wide())
## UI/UX pass 21 Dec: on a landscape window the band pick spreads over the whole screen (the old wide pick
## was the 2x2 phone panel in a centre column with the gardeners standing in empty wings).
func _pick_wide() -> bool:
	return PICK_V2 and PICK_STYLE == "banners" and _wide()
func _pk_l() -> float:
	return -wing + 40.0
func _pk_r() -> float:
	return VW + wing - 40.0
func _pk_side_w() -> float:
	return clampf((_pk_r() - _pk_l()) * 0.17, 260.0, 420.0)
func _pk_back() -> Vector2:
	return Vector2(_pk_l() + 44.0, 62.0) if _pick_wide() else Vector2(48, 50)
func _pk_you() -> Vector2:
	return Vector2(_pk_l() + _pk_side_w() / 2.0, 1000.0) if _pick_wide() else PICK_YOU_C
func _pk_friend() -> Vector2:
	return Vector2(_pk_r() - 44.0, 62.0) if _pick_wide() else PICK_FRIEND_C
func _pk_mid() -> Rect2:
	# the banner hall between the two gardeners
	var l := _pk_l() + _pk_side_w() + 30.0
	return Rect2(l, 0.0, _pk_r() - _pk_side_w() - 30.0 - l, VH)
func _pk_line() -> Rect2:
	if not _pick_wide():
		return BAN_LINE
	var md := _pk_mid()
	return Rect2(md.position.x + 30.0, 1032.0, md.size.x - 60.0, 64.0)
func _pk_deck() -> Rect2:
	if not _pick_wide():
		return BAN_DECK
	var md := _pk_mid()
	return Rect2(md.get_center().x - 300.0, 1128.0, 520.0, 64.0)
func _pk_pen() -> Vector2:
	if not _pick_wide():
		return BAN_PEN
	var d := _pk_deck()
	return Vector2(d.end.x + 50.0, d.get_center().y)
func _pk_fight() -> Rect2:
	if not _pick_wide():
		return BAN_FIGHT
	return Rect2(_pk_r() - _pk_side_w() / 2.0 - 160.0, 1100.0, 320.0, 122.0)
func _pk_ban_top() -> float:
	return 300.0 if _pick_wide() else BAN_TOP
func _pick_card(i: int) -> Rect2:
	return Rect2(44 + (i % 2) * 330, 236 + (i / 2) * 508, 310, 458)
func _pick_pen(i: int) -> Vector2:
	var r := _pick_card(i)
	return Vector2(r.position.x + 286, r.end.y + 26)
func _pick_tag(i: int) -> Rect2:
	var r := _pick_card(i)
	return Rect2(r.position.x, r.end.y + 6, 250, 40)
const PICK_FRIEND_C := Vector2(672, 40)
const PICK_YOU_C := Vector2(130, 50)

func _channel(c: Vector2, txt: String, fs: int, maxw := 9999.0) -> void:
	var hs := _fit(txt, m.rocker, fs, maxw)
	var hw: float = m.rocker.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	var ch := Rect2(c.x - hw / 2.0 - 12.0, c.y - hs * 0.62, hw + 24.0, hs * 1.24)
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.07, 0.04, 0.06, 0.96)
	csb.set_corner_radius_all(6)
	draw_style_box(csb, ch)
	draw_line(Vector2(ch.position.x + 4, ch.position.y + 1), Vector2(ch.end.x - 4, ch.position.y + 1), Color(0, 0, 0, 0.8), 1.5)
	draw_line(Vector2(ch.position.x + 4, ch.end.y), Vector2(ch.end.x - 4, ch.end.y), Color(1, 1, 1, 0.3), 1.0)
	_gild(Vector2(c.x, c.y + hs * 0.36), txt, m.rocker, hs, true)

func _draw_pick_v2() -> void:
	_socket(Vector2(48, 50), 74.0)
	_back_arrow(Vector2(48, 50), 44.0)
	# you (tap: wardrobe) and friends' code duels, both in sockets
	_socket(PICK_YOU_C, 64.0)
	_draw_you(Rect2(PICK_YOU_C - Vector2(30, 34), Vector2(60, 60)))
	_socket(PICK_FRIEND_C, 60.0)
	_gild(PICK_FRIEND_C + Vector2(0, 8), "VS", m.rocker, 22, true)
	_t(PICK_FRIEND_C + Vector2(-64, 6), "friends" if friend.is_empty() else "loaded!", m.rocker, 14, GOLD if not friend.is_empty() else MINT, true)
	_channel(Vector2(370, 50), "CHOOSE YOUR BAND", 36, 360)
	_t(Vector2(360, 112), "Tonight's rival", m.body, 18, BONE, true)
	_channel(Vector2(360, 146), _rname().to_upper(), 28, 300)
	_t(Vector2(238, 202), "first to", m.body, 16, Color(BONE, 0.8), true)
	for i in B.to_win():
		var pt := _tex("battle/ui/pip_empty_64.png")
		var c := Vector2(296 + i * 40, 196)
		if pt != null:
			draw_texture_rect(pt, Rect2(c - Vector2(15, 15), Vector2(30, 30)), false)
	_draw_rival(Rect2(570, 72, 140, 140))
	var rc := _tex("battle/cards_ui/badge_%s.png" % _rarch())
	if rc != null:
		_socket(Vector2(560, 120), 50.0)
		draw_texture_rect(rc, Rect2(Vector2(560, 120) - Vector2(18, 18), Vector2(36, 36)), false)
	var ids: Array = B.ARCHETYPES.keys()
	var last := str(m.save.get("battle_arch", ""))
	var ds: Dictionary = m.save.get("decks", {})
	for i in ids.size():
		var a: Dictionary = B.ARCHETYPES[ids[i]]
		var r := _pick_card(i)
		var u := r.size.x / 226.0
		if str(ids[i]) == last:
			var gl := StyleBoxFlat.new()
			gl.bg_color = Color(0, 0, 0, 0)
			gl.set_corner_radius_all(int(18 * u))
			gl.shadow_color = Color(GOLD, 0.55 + 0.2 * sin(t_phase * 2.5))
			gl.shadow_size = 16
			draw_style_box(gl, r.grow(-4))
		var ar := Rect2(r.position + Vector2(38, 29) * u, Vector2(175, 291) * u)
		draw_rect(ar, Color(0.05, 0.03, 0.06))
		var art := _art(PICK_FACE[a.type], 0)
		if art != null:
			# cover-fit the art in the window
			var ts := art.get_size()
			var sc := maxf(ar.size.x / ts.x, ar.size.y / ts.y)
			var src := Rect2((ts - ar.size / sc) / 2.0, ar.size / sc)
			draw_texture_rect_region(art, ar, src)
		var fr := _tex("battle/cards_ui/frame_v2.png")
		if fr != null:
			draw_texture_rect(fr, r, false)
		var badge := _tex("battle/cards_ui/badge_%s.png" % a.type)
		var gsk := r.position + Vector2(122.75, 18.0) * u
		draw_circle(gsk, 12.0 * u, Color(0.05, 0.03, 0.05))
		if badge != null:
			var sz := 12.0 * u * 1.95
			draw_texture_rect(badge, Rect2(gsk - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), false)
		# band name: up the spine, and gilded in a channel at the foot of the art
		var nm := str(a.name).to_upper()
		draw_set_transform(boff + (r.position + Vector2(20.5, 190) * u) * k, -PI / 2.0, Vector2(k, k))
		_t(Vector2(0, 8), nm, m.rocker, _fit(nm, m.rocker, 20, 150 * u), BONE, true)
		draw_set_transform(boff, 0.0, Vector2(k, k))
		_channel(Vector2(ar.get_center().x, ar.end.y - 26), nm, 26, ar.size.x - 30)
		# the deck tag + pen
		var tg := _pick_tag(i)
		_iron_tag(tg, 1.0)
		var saved = ds.get(ids[i], null)
		var mine: bool = saved is Array and DeckB.valid(m.save, str(ids[i]), saved) == ""
		var n: int = (saved as Array).size() if mine else DeckB.deck_for(m.save, str(ids[i])).size()
		var tt := ("MY DECK · %d" if mine else "STARTER · %d") % n
		_t(Vector2(tg.position.x + (56 if _tag_art() else 34), tg.position.y + 27), tt, m.metal, 17, Color(0.04, 0.02, 0.03), false)
		_socket(_pick_pen(i), 46.0)
		var pc := _pick_pen(i)
		draw_line(pc + Vector2(-8, 8), pc + Vector2(7, -7), Color("#120a0e"), 6.0)
		draw_line(pc + Vector2(-8, 8), pc + Vector2(7, -7), Color("#f0c95a"), 3.5)
		draw_colored_polygon(PackedVector2Array([pc + Vector2(-8, 8), pc + Vector2(-11, 11), pc + Vector2(-5, 10)]), Color("#fff3b8"))
	_t(Vector2(360, 1268), "Tap a band to play. The pen edits its deck.", m.body, 17, Color(BONE, 0.75), true)

## Nero 01:14 picked option B "This!!": four banners hanging from a pewter rail. "cards" keeps option A.
static var PICK_STYLE := "banners"
var pick_sel := ""
const BAN_W := 156.0
const BAN_TOP := 262.0
const BAN_H := 520.0
func _ban_rect(i: int) -> Rect2:
	var ids: Array = B.ARCHETYPES.keys()
	var low := 40.0 if str(ids[i]) == _pick_band() else 0.0
	if _pick_wide():
		var md := _pk_mid()
		var n := ids.size()
		var gap := 34.0
		var bw := minf((md.size.x - gap * (n - 1)) / n, 440.0)
		var x0 := md.get_center().x - (bw * n + gap * (n - 1)) / 2.0
		return Rect2(x0 + i * (bw + gap), _pk_ban_top(), bw, 650.0 + low)
	return Rect2(40 + i * 168, BAN_TOP, BAN_W, BAN_H + low)
func _pick_band() -> String:
	if pick_sel == "":
		pick_sel = str(m.save.get("battle_arch", "doom"))
		if not B.ARCHETYPES.has(pick_sel):
			pick_sel = "doom"
	return pick_sel
const BAN_LINE := Rect2(50, 906, 620, 54)
const BAN_DECK := Rect2(50, 974, 450, 54)
const BAN_PEN := Vector2(552, 1001)
const BAN_FIGHT := Rect2(250, 1066, 220, 84)

func _draw_pick_banners() -> void:
	if _pick_wide():
		_draw_pick_head_wide()
	else:
		_draw_pick_head()
	_draw_pick_hall()

func _draw_pick_head_wide() -> void:
	var bk := _pk_back()
	_socket(bk, 84.0)
	_back_arrow(bk, 50.0)
	var fc := _pk_friend()
	_socket(fc, 72.0)
	_gild(fc + Vector2(0, 10), "VS", m.rocker, 26, true)
	_t(fc + Vector2(-80, 10), "friends" if friend.is_empty() else "loaded!", m.rocker, 20, GOLD if not friend.is_empty() else MINT, true)
	var cx := VW / 2.0
	_channel(Vector2(cx, 66), "CHOOSE YOUR BAND", 52, 900)
	# tonight's line: rival, then the round pips
	var an := str(B.ARCHETYPES[_rarch()].name)
	var tl := "Tonight: %s and %s %s deck  ·  first to" % [_rname(), "an" if an.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "a", an]
	_t(Vector2(cx, 158), tl, m.body, 26, BONE, true)
	var lw: float = m.body.get_string_size(tl, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	for i in B.to_win():
		var pt := _tex("battle/ui/pip_empty_64.png")
		var c := Vector2(cx + lw / 2.0 + 30.0 + i * 42, 149)
		if pt != null:
			draw_texture_rect(pt, Rect2(c - Vector2(17, 17), Vector2(34, 34)), false)
	# you on the left, the rival on the right, both big and facing the hall
	var sw := _pk_side_w()
	var s := minf(sw, 460.0)
	var yr := Rect2(_pk_l() + sw / 2.0 - s / 2.0, 470.0, s, s)
	var rr := Rect2(_pk_r() - sw / 2.0 - s / 2.0, 300.0, s, s)
	_draw_you(yr)
	_draw_rival(rr, "", Color.WHITE, true)
	_wing_plate(Vector2(yr.get_center().x, yr.end.y - s * 0.1), "YOU", "tap to change your look", YOU_COL)
	_wing_plate(Vector2(rr.get_center().x, rr.end.y - s * 0.1), _rname().to_upper(), "%s band" % B.ARCHETYPES[_rarch()].name, RIVAL_COL.lerp(Color.WHITE, 0.25))
	var rc := _tex("battle/cards_ui/badge_%s.png" % _rarch())
	if rc != null:
		var bc := Vector2(rr.end.x - 30.0, rr.position.y + 40.0)
		_socket(bc, 70.0)
		draw_texture_rect(rc, Rect2(bc - Vector2(25, 25), Vector2(50, 50)), false)

func _draw_pick_head() -> void:
	_socket(Vector2(48, 50), 74.0)
	_back_arrow(Vector2(48, 50), 44.0)
	_socket(PICK_YOU_C, 64.0)
	_draw_you(Rect2(PICK_YOU_C - Vector2(30, 34), Vector2(60, 60)))
	_socket(PICK_FRIEND_C, 60.0)
	_gild(PICK_FRIEND_C + Vector2(0, 8), "VS", m.rocker, 22, true)
	_t(PICK_FRIEND_C + Vector2(-64, 6), "friends" if friend.is_empty() else "loaded!", m.rocker, 14, GOLD if not friend.is_empty() else MINT, true)
	_channel(Vector2(370, 50), "CHOOSE YOUR BAND", 36, 360)
	_t(Vector2(360, 112), "Tonight's rival", m.body, 18, BONE, true)
	_channel(Vector2(360, 146), _rname().to_upper(), 28, 300)
	_t(Vector2(238, 202), "first to", m.body, 16, Color(BONE, 0.8), true)
	for i in B.to_win():
		var pt := _tex("battle/ui/pip_empty_64.png")
		var c := Vector2(296 + i * 40, 196)
		if pt != null:
			draw_texture_rect(pt, Rect2(c - Vector2(15, 15), Vector2(30, 30)), false)
	_draw_rival(Rect2(570, 72, 140, 140))
	var rc := _tex("battle/cards_ui/badge_%s.png" % _rarch())
	if rc != null:
		_socket(Vector2(560, 120), 50.0)
		draw_texture_rect(rc, Rect2(Vector2(560, 120) - Vector2(18, 18), Vector2(36, 36)), false)

func _draw_pick_hall() -> void:
	# the rail the banners hang from
	var btop := _pk_ban_top()
	if _pick_wide():
		var r0 := _ban_rect(0)
		var r3 := _ban_rect(B.ARCHETYPES.size() - 1)
		_rail(Rect2(r0.position.x - 20.0, btop - 14, r3.end.x - r0.position.x + 40.0, 16))
	else:
		_rail(Rect2(30, BAN_TOP - 12, 660, 14))
	var ids: Array = B.ARCHETYPES.keys()
	var selb := _pick_band()
	for i in ids.size():
		var a: Dictionary = B.ARCHETYPES[ids[i]]
		var r := _ban_rect(i)
		var on := str(ids[i]) == selb
		var tip := 46.0
		var body := r.size.y - tip
		var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + body),
			Vector2(r.get_center().x, r.end.y), Vector2(r.position.x, r.position.y + body)])
		# drop shadow
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(5, 8))
		draw_colored_polygon(sh, Color(0, 0, 0, 0.45))
		if on:
			var gl := PackedVector2Array()
			for q in pts:
				gl.append(r.get_center() + (q - r.get_center()) * 1.06)
			draw_colored_polygon(gl, Color(GOLD, 0.25 + 0.15 * sin(t_phase * 2.5)))
		# pewter edge, then the art filling the banner (cover-fit through UVs)
		var edge := PackedVector2Array()
		for q in pts:
			edge.append(r.get_center() + (q - r.get_center()) * Vector2(1.0 + 8.0 / r.size.x, 1.0 + 8.0 / r.size.y))
		draw_colored_polygon(edge, Color("#d2c3cb") if on else Color("#7d6f78"))
		var art := _art(PICK_FACE[a.type], 0)
		if art != null:
			var ts := art.get_size()
			var sc := maxf(r.size.x / ts.x, r.size.y / ts.y)
			var srcs := r.size / sc
			var so := (ts - srcs) / 2.0
			so.y = minf(so.y, ts.y * 0.04)
			var uvs := PackedVector2Array()
			for q in pts:
				uvs.append((so + (q - r.position) / sc) / ts)
			var dim := Color(1, 1, 1) if on else Color(0.72, 0.68, 0.74)
			draw_polygon(pts, PackedColorArray([dim, dim, dim, dim, dim]), uvs, art)
		else:
			draw_colored_polygon(pts, TYPE_COL[a.type].darkened(0.6))
		# chains up to the rail
		for cx in [r.position.x + 22, r.end.x - 22]:
			draw_line(Vector2(cx, btop - 6), Vector2(cx, r.position.y + 6), Color("#9c8a96"), 3.0)
		# crest socket on top
		var big := 1.0 + float(_pick_wide()) * 0.35
		var cc := Vector2(r.get_center().x, r.position.y + 14 * big)
		_socket(cc, 62.0 * big)
		var bt := _tex("battle/cards_ui/badge_%s.png" % a.type)
		if bt != null:
			draw_texture_rect(bt, Rect2(cc - Vector2(22, 22) * big, Vector2(44, 44) * big), false)
		var nm := str(a.name).to_upper()
		_channel(Vector2(r.get_center().x, r.position.y + body - 30 * big), nm, int(22 * big * (1.25 if _pick_wide() else 1.0)), r.size.x - 10)
	var sa: Dictionary = B.ARCHETYPES[selb]
	var bl := _pk_line()
	var bd := _pk_deck()
	var tfs := 26 if _pick_wide() else 19
	_iron_tag(bl, 1.0)
	var how := str(sa.how).to_upper()
	_t(Vector2(bl.position.x + 56, bl.position.y + bl.size.y * 0.63), how, m.metal, _fit(how, m.metal, tfs, bl.size.x - 100), Color(0.04, 0.02, 0.03), false)
	_iron_tag(bd, 1.0)
	var ds: Dictionary = m.save.get("decks", {})
	var saved = ds.get(selb, null)
	var mine: bool = saved is Array and DeckB.valid(m.save, selb, saved) == ""
	var n: int = (saved as Array).size() if mine else DeckB.deck_for(m.save, selb).size()
	var dt := ("MY DECK · %d CARDS" if mine else "STARTER DECK · %d CARDS") % n
	_t(Vector2(bd.position.x + 56, bd.position.y + bd.size.y * 0.63), dt, m.metal, _fit(dt, m.metal, tfs, bd.size.x - 90), Color(0.04, 0.02, 0.03), false)
	var pen := _pk_pen()
	var ps := 1.25 if _pick_wide() else 1.0
	_socket(pen, 62.0 * ps)
	draw_line(pen + Vector2(-10, 10) * ps, pen + Vector2(9, -9) * ps, Color("#120a0e"), 7.0 * ps)
	draw_line(pen + Vector2(-10, 10) * ps, pen + Vector2(9, -9) * ps, Color("#f0c95a"), 4.0 * ps)
	var bf := _pk_fight()
	var fi := _tex("battle/ui/fight_idle.png")
	if fi != null:
		var gl2 := _tex("battle/ui/fight_glow.png")
		if gl2 != null:
			draw_texture_rect(gl2, bf.grow(6), false, Color(1, 1, 1, 0.45 + 0.55 * (0.5 + 0.5 * sin(t_phase * 4.0))))
		draw_texture_rect(fi, bf, false)
	else:
		_panel(bf, GOLD, 0.95, 16)
		_t(bf.get_center() + Vector2(0, 14), "FIGHT!", m.metal, 40, GOLD, true)

func _draw_pick() -> void:
	if _pick_v2() and PICK_STYLE == "banners":
		_draw_pick_banners()
		return
	if _pick_v2():
		_draw_pick_v2()
		return
	if _wide():
		_draw_wing_gardeners("", 0.0)
	_draw_back()
	_panel(GARD_R, LILAC, 0.9, 30)
	_draw_you(GARD_R.grow(4))
	_t(Vector2(GARD_R.get_center().x, GARD_R.end.y + 18), "YOU", m.rocker, 14, GOLD, true)
	_draw_rival(Rect2(VW - 136, 8, 128, 128))
	_t(Vector2(VW / 2, 120), "CHOOSE YOUR BAND", m.metal, 44, Color("#f1d6ff"), true)
	_t(Vector2(VW / 2, 176), "Tonight: %s and a %s deck" % [_rname(), B.ARCHETYPES[_rarch()].name], m.rocker, 24, MINT, true)
	_t(Vector2(VW / 2, 222), ("First to 4 rounds, or empty their Skulled One. Survivors stay and grow." if B.war() else "Best of 5 rounds. Survivors grow. A God that lives wins outright."), m.body, 17, BONE, true)
	var ids: Array = B.ARCHETYPES.keys()
	var face := {"doom": "fern", "pit": "thistle", "epic": "daisy", "grim": "nightshade"}
	for i in ids.size():
		var a: Dictionary = B.ARCHETYPES[ids[i]]
		var r := _arch_rect(i)
		var col: Color = TYPE_COL[a.type]
		var art := _art(face[a.type], 0)
		if art != null:
			draw_texture_rect(art, r, false, Color(0.85, 0.85, 0.85))
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.55), Vector2(r.size.x, r.size.y * 0.45)), Color(0.05, 0.02, 0.07, 0.8))
		draw_rect(r, col, false, 3.0)
		var badge := _tex("battle/cards_ui/badge_%s.png" % a.type)
		if badge != null:
			draw_texture_rect(badge, Rect2(r.position + Vector2(10, 10), Vector2(76, 76)), false)
		_t(Vector2(r.get_center().x, r.position.y + r.size.y * 0.55 + 46), a.name.to_upper(), m.metal, 40, col, true)
		_t(Vector2(r.get_center().x, r.position.y + r.size.y * 0.55 + 76), D.TYPES[a.type].name + " band", m.rocker, 20, BONE, true)
		draw_multiline_string(m.body, Vector2(r.position.x + 14, r.position.y + r.size.y * 0.55 + 106), a.how, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 28, 17, 3, BONE)
	_panel(FRIEND_R, MINT, 0.92, 18)
	_t(Vector2(FRIEND_R.get_center().x, FRIEND_R.position.y + 38), "FRIENDS", m.metal, 28, BONE, true)
	_t(Vector2(FRIEND_R.get_center().x, FRIEND_R.position.y + 66), "loaded!" if not friend.is_empty() else "codes", m.rocker, 16, GOLD if not friend.is_empty() else MINT, true)
	# Nero 15 Dec 23:45 "Champions ... breaks the game": the headliner strip is now the deck builder door
	# (Nero 00:02-00:03). The headliner code stays for dev Classic year.
	if bool(m.save.get("dev_classic", false)):
		var cands := _headliners()
		var pick: int = clampi(int(m.save.get("headliner_i", 0)), 0, cands.size())
		_panel(HL_R, GOLD, 0.92, 18)
		_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 30), "HEADLINER FROM YOUR GARDEN", m.rocker, 16, GOLD)
		if cands.is_empty():
			_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 64), "Grow plants in the Quiet Plot to bring one along.", m.body, 17, BONE)
		elif pick == 0:
			_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 66), "None. Tap to pick one of %d." % cands.size(), m.metal, 24, BONE)
		else:
			var hc: Dictionary = cands[pick - 1]
			var mt := _model(hc.sp, "", mini(int(hc.lv), 2))
			if mt != null:
				draw_texture_rect(mt, Rect2(HL_R.end.x - 96, HL_R.position.y - 22, 92, 92), false)
			var lvn: String = B.STAGES[clampi(int(hc.lv), 0, 5)]
			_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 66), "%s (%s in the garden)%s" % [str(D.SPECIES[hc.sp].common).capitalize(), lvn, "  +1 ATK aura" if hc.big else ""], m.metal, 22, BONE)
	else:
		_panel(HL_R, GOLD, 0.92, 18)
		_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 32), "YOUR DECKS", m.rocker, 16, GOLD)
		var ds: Dictionary = m.save.get("decks", {})
		var parts: Array = []
		for b in ["doom", "pit", "epic", "grim"]:
			if ds.has(b):
				parts.append(str(B.ARCHETYPES[b].name))
		var sub := ("Built: " + ", ".join(parts)) if not parts.is_empty() else "Starter decks. Tap to build your own."
		_t(Vector2(HL_R.position.x + 20, HL_R.position.y + 66), sub, m.body, _fit(sub, m.body, 19, HL_R.size.x - 220), BONE)
		var er := Rect2(HL_R.end.x - 186, HL_R.position.y + 14, 170, 58)
		_panel(er, GOLD, 0.95, 12)
		_t(er.get_center() + Vector2(0, 8), "EDIT DECKS", m.rocker, 20, GOLD, true)

func _draw_board() -> void:
	# header
	var hb := _tex("battle/ui/battle_header_bar.png")
	if HDR_V2 and not _sd() and _wide_land():
		pass   # full-width garden: the top bar is drawn after the plants (Nero 14:57 "always on top")
	elif HDR_V2 and not _sd():
		if HDR_STYLE == "C":
			_draw_header_c()
		else:
			_draw_header_v2()
	elif hb != null:
		_nine(hb, Rect2(0, 0, VW, 96), [150, 30, 150, 30], 0.55)
	else:
		draw_rect(Rect2(0, 0, VW, 92), Color(0.08, 0.05, 0.1, 0.92))
		draw_line(Vector2(0, 92), Vector2(VW, 92), Color("#6a5a72"), 3.0)
	if not (HDR_V2 and not _sd()):
		_draw_back()
		_t(Vector2(96, 46), ("TURN %d/4" % maxi(1, _turn())) if _sd() else ("ROUND %d" % (shown_round + 1)), m.metal, 34, Color("#f1d6ff"))
		var wx: Dictionary = B.WEATHER[shown_weather]
		_t(Vector2(98, 78), "%s band vs %s  ·  %s" % [B.ARCHETYPES[arch].name, _rname(), wx.name], m.rocker, 16, MINT)
		var wi := _tex("battle/weather/weather_%s.png" % shown_weather)
		if wi != null:
			draw_texture_rect(wi, Rect2(VW - 284, 22, 48, 48), false)
		var pe := _tex("battle/ui/pip_empty_64.png")
		if _sd():
			_t(Vector2(VW - 130, 54), "SHOWDOWN" if _last_turn() else "LANE CLASH", m.metal, 24, GOLD, true)
		var npip := B.rounds()
		var psp := minf(44.0, 176.0 / maxf(1.0, npip - 1.0))   # the long game's 7 pips fit where 5 did
		var pr := minf(19.0, psp * 0.46)
		var px0 := VW - 54.0 - psp * (npip - 1)
		for i in (0 if _sd() else npip):
			var c := Vector2(px0 + i * psp, 46)
			if pe != null:
				draw_texture_rect(pe, Rect2(c - Vector2(pr, pr), Vector2(pr, pr) * 2.0), false)
			else:
				draw_circle(c, 15, Color(0.1, 0.06, 0.12))
				draw_arc(c, 15, 0, TAU, 28, BONE, 2.0)
		var pip := 0
		for s in (0 if _sd() else 2):
			for n in shown_score[s]:
				var pc := Vector2(px0 + pip * psp, 46)
				var pt := _tex("battle/ui/pip_%s_64.png" % ("won" if s == 0 else "lost"))
				if pt != null:
					draw_texture_rect(pt, Rect2(pc - Vector2(pr, pr), Vector2(pr, pr) * 2.0), false)
				else:
					draw_circle(pc, 11, MINT if s == 0 else BLOOD)
				pip += 1
		_t(Vector2(VW / 2, 116), "%s  ·  %s BAND" % [_rname().to_upper(), B.ARCHETYPES[_rarch()].name.to_upper()], m.rocker, 18, Color("#ff9a9a"), true)
	# grids
	for s in 2:
		var tint := Color("#5c3c3c") if s == 1 else Color("#6e4634")
		for sr in B.ROWS:
			var y: int = (B.ROWS - 1 - sr) if s == 1 else sr
			for x in B.COLS:
				var p := Vector2i(x, y)
				var r := _cell(s, p)
				if FIELD_25D:
					_draw_bed(s, p, r)
					_draw_tile(s, p, r)
					if R.side[s].weeds.has(p):
						var w2 := _tex("quiet/juice/frag_leaf_%d.png" % (1 + (x + y) % 8))
						for kx in 3:
							if w2 != null:
								draw_texture_rect(w2, Rect2(r.position + Vector2(10 + kx * 26, 20 + (kx % 2) * 14), Vector2(36, 36)), false, Color("#3f5a2a"))
					_draw_squat(s, p, r)
					continue
				var sb := StyleBoxFlat.new()
				sb.bg_color = tint
				sb.set_corner_radius_all(10)
				sb.border_color = Color(0, 0, 0, 0.55)
				sb.set_border_width_all(2)
				sb.shadow_color = Color(0, 0, 0, 0.35)
				sb.shadow_size = 3
				draw_style_box(sb, r)
				var soil := _tex("battle/soil_%s.png" % ("rival" if s == 1 else "you"))
				if soil != null:
					draw_texture_rect_region(soil, r.grow(-2), Rect2(Vector2((x * 37 + y * 61) % 3, (x * 13 + y * 29) % 3) * soil.get_width() / 6.0, Vector2(soil.get_width(), soil.get_height()) * 0.5))
				else:
					draw_rect(Rect2(r.position + Vector2(8, 8), r.size - Vector2(16, 16)), Color(1, 1, 1, 0.03))
				_draw_tile(s, p, r)
				if R.side[s].weeds.has(p):
					var w := _tex("quiet/juice/frag_leaf_%d.png" % (1 + (x + y) % 8))
					for kx in 3:
						if w != null:
							draw_texture_rect(w, Rect2(r.position + Vector2(10 + kx * 28, 30 + (kx % 2) * 18), Vector2(40, 40)), false, Color("#3f5a2a"))
				_draw_squat(s, p, r)
		# fence
	var fence := _tex("battle/fence.png")
	var on_board := _tex("battle/board_portrait.png") != null
	if B.SHARED and _wide_land():
		pass   # one shared garden: no fence, the middle row belongs to whoever plants there
	elif _close():
		# spec 2: a dark band hides the painted fence, a pewter rail with thorns on its top edge divides the gardens
		var my := MID_Y
		draw_rect(Rect2(0, my - 11.0, VW, 22.0), Color("#140c18", 0.85))
		var rr := Rect2(30, my - 7.0, 660, 14)
		var x := rr.position.x + 22.0
		while x < rr.end.x - 10.0:
			draw_colored_polygon(PackedVector2Array([Vector2(x - 6, rr.position.y + 1), Vector2(x, rr.position.y - 12), Vector2(x + 6, rr.position.y + 1)]), Color("#8d7f88"))
			draw_line(Vector2(x - 1, rr.position.y - 10), Vector2(x - 4, rr.position.y), Color(1, 1, 1, 0.35), 1.0)
			x += 44.0
		_rail(rr)
	elif on_board:
		pass
	elif fence != null:
		draw_texture_rect(fence, Rect2(0, YOU_Y - 58, VW, 48), false)
	else:
		draw_rect(Rect2(0, YOU_Y - 34, VW, 14), Color("#3c3446"))
	for x in (range(0, int(VW), 26) if fence == null and not on_board else []):
		draw_colored_polygon(PackedVector2Array([Vector2(x, YOU_Y - 26), Vector2(x + 10, YOU_Y - 44), Vector2(x + 20, YOU_Y - 26), Vector2(x + 20, YOU_Y - 14), Vector2(x, YOU_Y - 14)]), Color("#4a4056"))
	# targets for the selected card
	if phase == "plant" and sel >= 0 and sel < R.side[0].hand.size():
		var id: String = R.side[0].hand[sel]
		if B.cost(id) <= R.side[0].water:
			var foe: bool = str(B.card(id).get("target", "")).begins_with("foe") and not R.fallback(0, id)
			var pulse := 0.5 + 0.5 * sin(t_phase * 6.0)
			for p in R.targets(0, id):
				if not FIELD_25D:
					draw_rect(_cell(1 if foe else 0, p).grow(-2), Color(GOLD, 0.35 + 0.4 * pulse), false, 4.0)
	# plants
	if phase == "fight":
		# Nero 23:41 "plants overlap in views": draw far squares first (painter's order), then every
		# bar and name tag on top, so a plant in front never hides behind the one behind it
		var live: Array = units.values().filter(func(u2): return not u2.dead)
		live.sort_custom(func(a2, b2): return _foot_rect(a2.side, a2.pos).end.y + _roam(a2).y < _foot_rect(b2.side, b2.pos).end.y + _roam(b2).y)
		for u in live:
			_draw_hop_shadow(u)
			var off2: Vector2 = u.dir * sin(u.lunge * PI) * 26.0 * _fxk() + _roam(u)
			var gp := sin(clampf(float(u.get("grip", 0.0)), 0.0, 1.0) * PI)
			if gp > 0.0:
				# locked in a grapple: lean into the fence and strain
				off2 += u.get("gdir", Vector2.ZERO) * 0.62 * gp + Vector2(sin(t_phase * 47.0 + u.pos.x), cos(t_phase * 39.0)) * 3.0 * gp
			var act: float = u.get("act", 0.0)
			if act > 0.0:
				var rc := _cell(u.side, u.pos)
				rc.position += _roam(u)
				var colA: Color = _side_col(u.side)
				draw_set_transform(boff + (rc.get_center() + Vector2(0, 40)) * k, 0.0, Vector2(k, k * 0.4))
				draw_arc(Vector2.ZERO, 50, 0, TAU, 32, Color(colA, act), 6.0)
				draw_circle(Vector2.ZERO, 46, Color(colA, 0.18 * act))
				draw_set_transform(boff, 0.0, Vector2(k, k))
			off2 += u.get("sx", Vector2.ZERO)
			# Nero 20 Dec 14:57 "moving underground makes everything disappear": every plant stays in
			# sight while it moves (vis is only kept for old saves of the code path)
			var rot: float = float(u.get("rot", 0.0))
			var sq: Vector2 = u.get("sq", Vector2.ONE)
			for gi in u.get("trail", []).size():
				# speed ghosts behind a plant on the move
				var tg: Vector2 = u.trail[gi]
				_draw_plant(u.side, u.pos, u.sp, u.sp2, u.stage, tg, 0.0, 1.0, 1.0, rot, sq, 0.1 + 0.07 * gi)
			_draw_plant(u.side, u.pos, u.sp, u.sp2, u.stage, off2, u.flash, 1.0 + 0.12 * act, 1.0, rot, sq)
		_draw_kos()
		for u in live:
			var act: float = u.get("act", 0.0)
			if act > 0.3:
				var rc2 := _cell(u.side, u.pos)
				rc2.position += _roam(u)
				var nm: String = D.SPECIES[u.sp].common.to_upper()
				var fw: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 14
				var tr := Rect2(rc2.get_center().x - fw / 2, rc2.position.y - 18, fw, 22)
				_panel(tr, _side_col(u.side), 0.9 * act, 8)
				_t(Vector2(rc2.get_center().x, tr.position.y + 16), nm, m.rocker, 15, Color(BONE, act), true)
			var r := _foot_rect(u.side, u.pos)
			r.position += _roam(u)
			if not B.is_flower(u.sp):
				var iced: bool = clock < float(u.get("ice_end", 0.0))
				if iced:
					var ia := clampf((float(u.ice_end) - clock) / TICK, 0.35, 1.0)
					draw_circle(r.get_center() + Vector2(0, -6), r.size.x * 0.42, Color(0.75, 0.9, 1.0, 0.26 * ia))
					draw_arc(r.get_center() + Vector2(0, -6), r.size.x * 0.42, 0, TAU, 36, Color(0.86, 0.96, 1.0, 0.75 * ia), 3.0)
				var uk := _uik()
				_bar(Rect2(r.position.x + 12, r.end.y - 16 * uk, r.size.x - 24, 9 * uk), float(u.hp) / maxf(u.max, 1), _side_col(u.side), SIDE_CUES and u.side == 1)
				var wind := _windup(u)
				if wind >= 0.0:
					var wr := Rect2(r.position.x + 18, r.end.y - 5, r.size.x - 36, 4)
					draw_rect(wr, Color(0.02, 0.01, 0.03, 0.7))
					draw_rect(Rect2(wr.position, Vector2(wr.size.x * wind, wr.size.y)), Color("#8fd0ff") if iced else Color(GOLD, 0.9))
	elif phase == "gig":
		_draw_gig_plants()
	else:
		var order: Array = []
		for s in 2:
			for p in R.plants(s):
				order.append([s, p])
		order.sort_custom(func(a2, b2): return _foot_rect(a2[0], a2[1]).end.y < _foot_rect(b2[0], b2[1]).end.y)
		for sp_ in order:
			var s: int = sp_[0]
			var p: Vector2i = sp_[1]
			var c: Dictionary = R.at(s, p)
			var pop := 1.0
			if phase == "rival" and s == 1 and p in rival_new:
				pop = clampf(t_phase * 3.0 - rival_new.find(p) * 0.25, 0.0, 1.0)
			_draw_plant(s, p, c.sp, c.sp2, c.stage, Vector2.ZERO, 0.0, pop)
		for s in 2:
			for p in R.plants(s):
				var c: Dictionary = R.at(s, p)
				var r := _foot_rect(s, p)
				if not _sd() and R.one_root(s, p):
					# One Root (balance thread 16:44): the tallest Overgrowth plant glows with roots under it
					var gl := 0.55 + 0.25 * sin(clock * 3.0 + p.x)
					var ctr := Vector2(r.get_center().x, r.end.y - 14)
					for i in 3:
						draw_arc(ctr, r.size.x * (0.36 + i * 0.07), PI * 0.05, PI * 0.95, 20, Color(Color("#9be36a"), gl * (0.7 - i * 0.2)), 3.0 - i)
					_t(Vector2(r.get_center().x, r.end.y + 12), "ONE ROOT +%d%%" % int(round(100.0 * B.ONE_ROOT_K * int(c.stage))), m.rocker, int(12 * _uik()), Color("#c8f59a"), true)
				_draw_merge_pips(r, c, p, s)
				if c.get("hl", false):
					# the Headliner wears a gold star on its square
					var star := _tex("battle/cards_ui/headliner_star.png")
					if star != null:
						draw_texture_rect(star, Rect2(r.position + Vector2(-4, -4), Vector2(40, 40)), false)
					else:
						var sc := Vector2(r.position.x + 16, r.position.y + 16)
						var pts := PackedVector2Array()
						for j in 10:
							pts.append(sc + Vector2.from_angle(-PI / 2 + j * PI / 5) * (12.0 if j % 2 == 0 else 5.0))
						draw_colored_polygon(pts, GOLD)
				if c.get("guest", false):
					# Standing Ovation's crowd: a lilac guest tag so it reads as leaving after this round
					var gt := Rect2(r.get_center().x - 34, r.end.y - 24, 68, 20)
					draw_rect(gt, Color("#140c18", 0.85))
					draw_rect(gt, LILAC, false, 1.5)
					_t(Vector2(gt.get_center().x, gt.end.y - 5), "GUEST", m.rocker, 12, LILAC, true)
				elif c.get("hl", false) and c.stage >= 1:
					_t(Vector2(r.get_center().x, r.end.y - 6), "HEADLINER", m.rocker, int(12 * _uik()), GOLD, true)
				elif c.stage >= 1:
					var lbl: String = B.STAGES[c.stage]
					if _wide_land():
						_t(Vector2(r.get_center().x + 1, r.end.y - 4), lbl, m.rocker, int(13 * WIDE_UI), Color(0, 0, 0, 0.8), true)
					_t(Vector2(r.get_center().x, r.end.y - 6), lbl, m.rocker, int(13 * _uik()), GOLD if c.stage >= 3 else BONE, true)
	_draw_spot_beams()
	_draw_patches()
	if B.war() and phase != "fight":
		_draw_war_marks()
	# the gardeners watch from beside the fence (rival left, you right), with won/lost faces after a round
	var mood := ""
	if phase == "round" and not R.last_round.is_empty():
		mood = ["lost", "won", ""][int(R.last_round.winner)]
	var hop := absf(sin(t_phase * 8.0)) * 10.0 * hype
	# Nero 12:49: the gardeners sit on the diagonal: the rival up by its beds on the right, you down
	# by yours on the left, both facing in
	if _wide_land():
		_draw_wide_gardeners(mood, hop)
	elif land_on and phase != "plant":
		_draw_land_gardeners(mood, hop)
	if _wide():
		_draw_wing_gardeners(mood, hop)
	elif _wide_land():
		pass   # the gardeners stand in the top corners (above); nothing mid-garden
	elif _close():
		# spec 2: round busts in sockets at the rail's ends (rival right, you left). Not in the full-width
		# garden (Nero 20 Dec 14:59-15:00 "no idea what the leader drawing on the garden center is for",
		# "the purply metal plate looks bad"): the rail's ends sat mid-garden; the gardeners are in the corners.
		var my := MID_Y
		_socket(Vector2(40, my), 86.0)
		_socket(Vector2(680, my), 86.0)
		_draw_you(Rect2(40 - 40, my - 44 - hop * 0.3, 80, 80))
		_draw_rival(Rect2(680 - 40, my - 44 - hop * 0.3, 80, 80), mood, Color.WHITE, true)
	else:
		_draw_rival(Rect2(VW - 180, 360 - hop, 180, 180), mood, Color.WHITE, true)
		_draw_you(Rect2(-8, 452 - hop, 172, 172))
	_draw_skulls()
	# info strip, water, hand, fight button
	if phase in ["plant", "rival"]:
		if phase == "plant" and pmode == "strip":
			pass   # the info line is drawn over the crowd, below
		elif not (phase == "plant" and pmode == "cards"):
			_panel(Rect2(14, 1002, VW - 28, 58), LILAC, 0.9)
			draw_multiline_string(m.body, Vector2(26, 1024), info, HORIZONTAL_ALIGNMENT_LEFT, VW - 52, 15, 2, BONE)
		var hand: Array = R.side[0].hand
		if phase == "plant" and pmode == "place" and sel >= 0 and sel < hand.size():
			# glowing squares where the chosen card can go
			var id: String = hand[sel]
			_draw_targets(id)
			_draw_row(CARDS_R, id, true)
			_panel(CHANGE_R, LILAC, 0.95, 16)
			_t(CHANGE_R.get_center() + Vector2(0, 9), "CHANGE", m.rocker, 22, BONE, true)
		elif phase == "plant" and pmode == "strip":
			for i in hand.size():
				if hand_hidden:
					break
				if i != sel and not (not drag.is_empty() and drag.card == i):
					_draw_fan_card(i, hand)
			_draw_hide_socket(hand.size())
			_draw_auto()
			# Nero 11:54: while a card is chosen the rest of the screen fades; only its targets stay lit
			if focus_a > 0.01:
				draw_rect(Rect2(-boff / k, get_viewport_rect().size / k + Vector2(4, 4)), Color(0.02, 0.0, 0.04, 0.62 * focus_a))
			if sel >= 0 and sel < hand.size() and drag.is_empty():
				_draw_targets(hand[sel])
		elif phase == "plant" and pmode == "board":
			_panel(CARDS_R, GOLD, 0.92, 20)
			_t(CARDS_R.get_center() + Vector2(0, 14), "MY CARDS (%d)" % hand.size(), m.metal, 40, GOLD, true)
		elif phase == "rival":
			for i in hand.size():
				_draw_card(_card_rect(i, hand.size()), hand[i], false)
		# undo
		if not undo_stack.is_empty() and phase == "plant":
			if BTN_FORGED:
				_forge_btn(UNDO_R, "UNDO", Color("#4a3a52"), int(minf(UNDO_R.size.y * 0.42, 34.0)), 0.5)
			else:
				_panel(UNDO_R, LILAC, 0.92, 18)
				_t(UNDO_R.get_center() + Vector2(0, 9), "UNDO", m.rocker, 22, BONE, true)
		for i in (0 if FAN_HAND else R.water_for(R.round_i)):
			var c := Vector2(36 + i * 34, 1222)
			var full: bool = i < R.side[0].water
			var dtx := _tex("battle/ui/drop_%s_48.png" % ("full" if full else "empty"))
			if dtx != null:
				draw_texture_rect(dtx, Rect2(c - Vector2(16, 20), Vector2(32, 38)), false)
			else:
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -16), c + Vector2(11, 2), c + Vector2(0, 13), c + Vector2(-11, 2)]), WATER if full else Color(0.2, 0.25, 0.3, 0.8))
		if not FAN_HAND:
			_t(Vector2(36, 1256), "WATER %d" % R.side[0].water, m.rocker, 16, WATER)
		var on := phase == "plant"
		var fi := _tex("battle/ui/fight_idle.png")
		if fi != null and not _sd() and R.phase != "patches":
			# painted button; its glow breathes while you can press it, and it sinks while pressed
			var held: bool = on and not press.is_empty() and FIGHT_R.has_point(press.v)
			var fr := FIGHT_R.grow(6)
			if on and not held:
				var gl := _tex("battle/ui/fight_glow.png")
				if gl != null:
					draw_texture_rect(gl, fr, false, Color(1, 1, 1, 0.45 + 0.55 * (0.5 + 0.5 * sin(t_phase * 4.0))))
			var ft := _tex("battle/ui/fight_pressed.png") if held else fi
			draw_texture_rect(ft, fr.grow(-3.0 if held else 0.0), false, Color.WHITE if on else Color(0.45, 0.4, 0.45, 0.9))
		else:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#96203a") if on else Color("#3a2a3a")
			sb.set_corner_radius_all(22)
			sb.border_color = GOLD
			sb.set_border_width_all(4)
			sb.shadow_color = Color(BLOOD, 0.6 * (0.5 + 0.5 * sin(t_phase * 4.0)))
			sb.shadow_size = 14
			draw_style_box(sb, FIGHT_R)
			var fl := "START ROUND" if R.phase == "patches" else "FIGHT!"
			if _sd():
				fl = "SHOWDOWN!" if _last_turn() else "NEXT TURN"
				if _last_turn():
					sb.bg_color = Color("#b8263f") if on else Color("#3a2a3a")
				else:
					sb.bg_color = Color("#2d5a3a") if on else Color("#3a2a3a")
			_t(FIGHT_R.get_center() + Vector2(0, 13), fl, m.metal, _fit(fl, m.metal, 44, FIGHT_R.size.x - 16), BONE, true)
	elif phase == "fight":
		_draw_speed_skip()
	elif phase == "round":
		_draw_recap()
	# the crowd (Nero 12:17 idea 14): bounces on big hits and ultimates
	var crowd := _tex("battle/crowd/crowd_%s.png" % ("b" if hype > 0.3 and fmod(t_phase * 6.0, 1.0) < 0.5 else "a"))
	if crowd != null and not (FAN_HAND and phase in ["plant", "rival"]):
		var cy := 930.0 - hype * 14.0 * absf(sin(t_phase * 12.0))
		if _wide_land():
			# one screen: the crowd fills the whole bottom edge under the garden (where the hand sits while planting)
			var chh := 160.0
			var cw2 := chh * 720.0 / 160.0
			var cx := -wing
			var cy2 := vh_full - chh - 6.0 - hype * 18.0 * absf(sin(t_phase * 12.0))
			while cx < VW + wr:
				draw_texture_rect(crowd, Rect2(cx, cy2, cw2, chh), false, Color(0.62, 0.55, 0.68, 0.95))
				cx += cw2 - 2.0
			if phase == "fight":
				_draw_speed_skip()   # the buttons stay on top of the crowd
		else:
			draw_texture_rect(crowd, Rect2(0, cy, VW, 74), false, Color(0.62, 0.55, 0.68, 0.95))
	if HDR_V2 and not _sd() and _wide_land():
		# Nero 20 Dec 14:57 "the top bar should always be on top, or the plants will cover it", and bigger
		_hdr_xf_on()
		if HDR_STYLE == "C":
			_draw_header_c()
		else:
			_draw_header_v2()
		draw_set_transform(boff, 0.0, Vector2(k, k))
	_draw_vial()
	# the chosen card sits on top of everything at the bottom (crowd included)
	if phase == "plant" and pmode == "strip" and sel >= 0 and sel < R.side[0].hand.size() and (drag.is_empty() or drag.card != sel) and show.is_empty():
		_draw_fan_card(sel, R.side[0].hand)
	# fan hand: the info sits on the fence between the two gardeners, so no square is ever covered
	var foc: bool = not _pc() and phase == "plant" and pmode == "strip" and sel >= 0 and sel < R.side[0].hand.size() and drag.is_empty() and peek_card == ""
	if _sd() and phase in ["plant", "rival"] and not foc:
		_draw_lane_totals()
	elif phase == "plant" and pmode == "strip" and not foc and insp.is_empty() and drag.is_empty() and not fc.is_empty():
		_draw_forecast()
	if _sd() and phase == "plant" and pmode == "strip" and drag.is_empty() and sel < 0 and _combo_ready():
		var pu := 0.5 + 0.5 * sin(t_phase * 5.0)
		var tr := Rect2(VW / 2 - 80, FAN_Y - 58, 160, 42)
		var tb := StyleBoxFlat.new()
		tb.bg_color = Color(0.12, 0.06, 0.02, 0.92)
		tb.border_color = GOLD
		tb.set_border_width_all(3)
		tb.set_corner_radius_all(14)
		tb.shadow_color = Color(GOLD, 0.35 + 0.4 * pu)
		tb.shadow_size = 12
		draw_style_box(tb, tr)
		_t(tr.get_center() + Vector2(0, 11), "COMBO!", m.metal, 30, GOLD, true)
	if not show.is_empty():
		pass
	elif foc:
		_draw_tap_focus(R.side[0].hand[sel])
	elif phase == "plant" and not insp.is_empty() and sel < 0 and not R.at(insp[0], insp[1]).is_empty():
		_draw_inspect_plant(insp[0], insp[1])
	elif phase == "plant" and pmode == "strip" and info != "" and drag.is_empty():
		var ir := Rect2(168, 548, VW - 336, 92)
		if _close():
			# spec 3: the hint is an iron tag, never over a garden: under your garden on a phone,
			# in the gap beside the board on PC
			var tr := Rect2(16, _yy() + _grid_h() + 30.0, VW - 32, 58)
			if _wide_land():
				# the hint sits under your name, between your corner and the top bar: plain text on a soft
				# dark backing (Nero 15:00: no purple metal plate), WIDE_UI bigger
				var hx := -wing + 14.0 + _wide_gs() + 12.0
				var hr := Rect2(hx, 112.0, (-VW / 2.0 * (WIDE_UI - 1.0) - 24.0) - hx, _ry() - 124.0)
				var hsb := StyleBoxFlat.new()
				hsb.bg_color = Color(0.03, 0.01, 0.05, 0.86)
				hsb.set_corner_radius_all(16)
				draw_style_box(hsb, hr)
				var hfs := 24
				while hfs > 16 and m.body.get_multiline_string_size(info, HORIZONTAL_ALIGNMENT_LEFT, hr.size.x - 28.0, hfs).y > hr.size.y - 14.0:
					hfs -= 1
				draw_multiline_string(m.body, hr.position + Vector2(14, 10 + hfs), info, HORIZONTAL_ALIGNMENT_LEFT, hr.size.x - 28.0, hfs, -1, BONE)
				tr = Rect2()
			elif land_on:
				tr = Rect2(VW + 30, 140, minf(wr - 60, 900.0), 64)
			elif _pc():
				tr = Rect2(VW + 24, 640, _gap_w() - 48, 96)
			elif tr.end.y > FAN_Y + _hand_drop() - 4.0:
				tr = Rect2(16, MID_Y - 29.0, VW - 32, 58)
			if tr.size.x > 0.0:
				_iron_tag(tr, 1.0)
				var tx := tr.position.x + (56.0 if _tag_art() else 34.0)
				draw_multiline_string(m.metal, Vector2(tx, tr.position.y + (24 if tr.size.y < 80 else 34)), info, HORIZONTAL_ALIGNMENT_LEFT, tr.end.x - tx - 34.0, 17, 3, Color(0.04, 0.02, 0.03))
		else:
			var pq := _tex("battle/ui/plaque_glass_9slice.png")
			if pq != null:
				_nine(pq, ir.grow(6), [40, 40, 40, 40], 0.5, Color(1, 1, 1, 0.94))
			else:
				_panel(ir, LILAC, 0.9, 14)
			draw_multiline_string(m.body, ir.position + Vector2(12, 22), info, HORIZONTAL_ALIGNMENT_CENTER, ir.size.x - 24, 15, 4, BONE)
	# dragging a card: it follows the finger, the square under it lights up with what will happen
	if not drag.is_empty() and phase == "plant" and drag.card < R.side[0].hand.size():
		var id: String = R.side[0].hand[drag.card]
		var hit := _cell_under(drag.v)
		if not hit.is_empty():
			var fb: bool = R.fallback(0, id)
			var foe: bool = str(B.card(id).get("target", "")).begins_with("foe") and not fb
			var ok: bool = (hit[0] == 1) == foe and R.can_play(0, id, hit[1])
			var rr := _cell(hit[0], hit[1])
			draw_rect(rr.grow(4), Color(MINT if ok else BLOOD, 0.9), false, 5.0)
			if ok:
				_t(Vector2(rr.get_center().x, rr.position.y - 8), _preview(id, hit[0], hit[1]), m.metal, 26, GOLD, true)
		var cr := Rect2(drag.v - Vector2(FAN_W * 0.4, FAN_H * 0.95), Vector2(FAN_W, FAN_H) * 0.8)
		_draw_card(cr, id, true)
	if _pc() and not land_on and phase in ["plant", "rival", "fight", "over"]:
		_draw_inspector()
	_draw_flash()
	_draw_lane_reveal()
	if not show.is_empty():
		_draw_showcase()
	if peek_card != "":
		_draw_peek(peek_card)
	_draw_tip()
	if not banner.is_empty():
		var a := clampf(banner.t * 4.0, 0.0, 1.0)
		var sc := 1.0 + 0.35 * (1.0 - a)
		draw_rect(Rect2(0, 530, VW, 120), Color(0, 0, 0, 0.6 * a))
		var fs := _fit(banner.text, m.metal, int(70 * sc), VW - 40)
		_t(Vector2(VW / 2, 616), banner.text, m.metal, fs, Color(banner.col, a), true)

## End-of-round card under the banner: damage, knockouts, ultimates, and each side's best plant.
func _draw_recap() -> void:
	if recap.is_empty():
		_t(Vector2(VW / 2, 1100), "tap to go on", m.rocker, 18, Color(LILAC, 0.8), true)
		return
	var a := clampf((t_phase - 0.35) * 4.0, 0.0, 1.0)
	if a <= 0.0:
		return
	var why: String = str(recap.get("why", ""))
	var r := Rect2(70, 1010 + (1.0 - a) * 30.0, VW - 140, 170 + (44 if why != "" else 0))
	_panel(r, LILAC, 0.95 * a, 18)
	var cols := [r.position.x + r.size.x * 0.3, r.position.x + r.size.x * 0.75]
	_t(Vector2(cols[0], r.position.y + 30), "YOU", m.metal, 26, Color(MINT, a), true)
	_t(Vector2(cols[1], r.position.y + 30), "RIVAL", m.metal, 26, Color("#ff8a7a", a), true)
	var rows := [["damage", recap.dmg], ["knockouts", recap.kills], ["ultimates", recap.ults]]
	for i in rows.size():
		var y: float = r.position.y + 62 + i * 28
		_t(Vector2(r.position.x + 18, y), rows[i][0], m.rocker, 18, Color(BONE, 0.7 * a), false)
		for sd in 2:
			_t(Vector2(cols[sd], y), str(rows[i][1][sd]), m.rocker, 24, Color(BONE, a), true)
	for sd in 2:
		if recap.top[sd] != "":
			_t(Vector2(cols[sd], r.position.y + 156), "best: " + str(recap.top[sd]).replace("_", " "), m.rocker, 16, Color(GOLD, a), true)
	if why != "":
		var wr := Rect2(r.position.x + 10, r.end.y - 44, r.size.x - 20, 36)
		_panel(wr, GOLD, 0.9 * a, 12)
		var fs := 18 if m.rocker.get_string_size(why, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x < wr.size.x - 24 else 14
		_t(Vector2(wr.get_center().x, wr.position.y + 25), why, m.rocker, fs, Color(BONE, a), true)
	_t(Vector2(VW / 2, r.end.y + 26), "tap to go on", m.rocker, 16, Color(LILAC, 0.8 * a), true)

## A short buzz on phones (off in Settings with reduce motion or haptics off).
func _buzz(ms: int) -> void:
	if m.save.get("haptics_off", false) or not OS.has_feature("mobile"):
		return
	Input.vibrate_handheld(ms)

## Glowing squares where a card can go, plus a plant's reach preview.
func _draw_targets(id: String) -> void:
	var fb: bool = R.fallback(0, id)
	var foe: bool = str(B.card(id).get("target", "")).begins_with("foe") and not fb
	var pulse := 0.55 + 0.45 * sin(t_phase * 6.0)
	for y in B.ROWS:
		for x in B.COLS:
			var p := Vector2i(x, y)
			if R.can_play(0, id, p):
				var rr := _cell(1 if foe else 0, p)
				draw_rect(rr.grow(2), Color(MINT, 0.14 * pulse))
				var rune := _tex("battle/ui/play_here_rune_256.png")
				if _beds():
					var sx := rr.size.x / BED_SOIL.size.x
					var sy := rr.size.y / BED_SOIL.size.y
					var dst := Rect2(rr.position - BED_SOIL.position * Vector2(sx, sy), Vector2(512.0 * sx, 420.0 * sy))
					draw_texture_rect(_tex("battle/field/bed_glow.png"), dst, false, Color(1, 1, 1, 0.4 + 0.4 * pulse))
					draw_rect(rr, Color(MINT, 0.10 * pulse))
				elif rune != null:
					draw_texture_rect(rune, rr.grow(6), false, Color(1, 1, 1, 0.55 + 0.45 * pulse))
				else:
					draw_rect(rr.grow(3), Color(MINT, 0.9 * pulse), false, 4.0)
				if id == "fuse" and not fb:
					_draw_fuse_hint(p, rr)
	_draw_reach_preview(id)

## One card of the fanned hand, tilted about its centre; unaffordable cards sit dimmed.
func _draw_fan_card(i: int, hand: Array) -> void:
	var r := _fan_rect(i, hand.size())
	var a := _fan_angle(i, hand.size())
	var c := r.get_center()
	card_xf = Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(a, c)
	card_xf_on = true
	draw_set_transform_matrix(card_xf)
	var lr := Rect2(-r.size / 2.0, r.size)
	if i != sel and ((B.war() and _mosh_card(str(hand[i]))) or (not B.war() and R.combo_lit(0, str(hand[i])))):
		# MOSH combo: Fuse and the plant it can take from your hand glow orange together
		var mb := StyleBoxFlat.new()
		mb.bg_color = Color(0, 0, 0, 0)
		mb.shadow_color = Color("#ff7a3a", 0.55 + 0.3 * sin(t_phase * 6.0))
		mb.shadow_size = 20
		mb.set_corner_radius_all(20)
		draw_style_box(mb, lr.grow(-2))
	if i == hint_i and i != sel and drag.is_empty():
		# suggested card: a soft light-gold halo that breathes
		var hb := StyleBoxFlat.new()
		hb.bg_color = Color(0, 0, 0, 0)
		hb.shadow_color = Color(HINT_GOLD, 0.5 + 0.3 * sin(t_phase * 3.0))
		hb.shadow_size = 22
		hb.set_corner_radius_all(20)
		draw_style_box(hb, lr.grow(-2))
	if i == sel:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.shadow_color = Color(GOLD, 0.55 + 0.25 * sin(t_phase * 5.0))
		sb.shadow_size = 18
		sb.set_corner_radius_all(10)
		draw_style_box(sb, lr.grow(-4))
	else:
		draw_rect(Rect2(lr.position + Vector2(4, 6), lr.size), Color(0, 0, 0, 0.35))
	if HAND_LAYOUT == "tiles":
		_draw_hand_tile(lr, str(hand[i]), i == sel)
	else:
		_draw_card(lr, hand[i], i == sel)
	if _sd() and _combo_card(str(hand[i])):
		if _combo_ready():
			var cg := StyleBoxFlat.new()
			cg.bg_color = Color(0, 0, 0, 0)
			cg.border_color = Color(GOLD, 0.6 + 0.4 * sin(t_phase * 5.0))
			cg.set_border_width_all(4)
			cg.set_corner_radius_all(18)
			cg.shadow_color = Color(GOLD, 0.3 + 0.3 * sin(t_phase * 5.0))
			cg.shadow_size = 14
			draw_style_box(cg, lr.grow(3))
		var mc := lr.position + Vector2(68, 24)
		draw_circle(mc, 15, Color(0.12, 0.06, 0.02, 0.95))
		draw_arc(mc, 15, 0, TAU, 24, GOLD, 2.5)
		_t(mc + Vector2(0, 6), "C", m.metal, 18, GOLD, true)
	if B.EXPANSION:
		_xp_hand_ribbon(lr, str(hand[i]))
	# Nero 20 Dec 14:57 "Make it clearer which cards you cannot use": a dark veil and the reason on it
	var why := _unplayable(str(hand[i])) if phase == "plant" else ""
	if why != "" and i != sel:
		var vb := StyleBoxFlat.new()
		vb.bg_color = Color(0.03, 0.0, 0.05, 0.62)
		vb.set_corner_radius_all(14)
		draw_style_box(vb, lr)
		var bw := lr.size.x * 0.94
		var lines := why.split(" ", false)
		var bh := lr.size.y * (0.26 if lines.size() > 2 else 0.15)
		var br := Rect2(lr.get_center().x - bw / 2.0, lr.get_center().y - bh / 2.0, bw, bh)
		draw_rect(br, Color(0.16, 0.02, 0.05, 0.92))
		draw_rect(br, Color("#ff5a4a"), false, maxf(2.0, lr.size.x * 0.014))
		var top := " ".join(lines.slice(0, 2)) if lines.size() > 2 else why
		var bot := " ".join(lines.slice(2)) if lines.size() > 2 else ""
		var fs := _fit(top, m.metal, int(lr.size.x * 0.17), bw - 12.0)
		if bot == "":
			_t(br.get_center() + Vector2(0, fs * 0.36), top, m.metal, fs, Color("#ffd0c8"), true)
		else:
			fs = mini(fs, _fit(bot, m.metal, int(lr.size.x * 0.17), bw - 12.0))
			_t(br.get_center() + Vector2(0, -2), top, m.metal, fs, Color("#ffd0c8"), true)
			_t(br.get_center() + Vector2(0, fs * 0.9), bot, m.metal, fs, Color("#ffd0c8"), true)
	if i == hint_i and i != sel and drag.is_empty():
		var hl := StyleBoxFlat.new()
		hl.bg_color = Color(0, 0, 0, 0)
		hl.border_color = Color(HINT_GOLD, 0.75 + 0.25 * sin(t_phase * 3.0))
		hl.set_border_width_all(3)
		hl.set_corner_radius_all(20)
		draw_style_box(hl, lr.grow(2))
	card_xf_on = false
	draw_set_transform(boff, 0.0, Vector2(k, k))

## B-SIDES on a hand card: KEEP cards say so, and the three song cards show how far the song has got.
func _xp_hand_ribbon(lr: Rect2, id: String) -> void:
	# the fan shows ~85 px of each card, so the tags stay short
	var song: Array = R.side[0].get("song", [])
	var txt := ""
	var col := GOLD
	match id:
		"xp_verse":
			txt = "SONG 1" if not "verse" in song else "SUNG"
		"xp_chorus":
			txt = "SONG 2"
			col = GOLD if "verse" in song else Color(BONE, 0.7)
		"xp_bridge":
			var full: bool = "verse" in song and "chorus" in song
			txt = "READY!" if full else "KEEP %d/2" % (int("verse" in song) + int("chorus" in song))
			col = Color("#7fd08a") if full else GOLD
		"xp_match_point":
			txt = "NOW x2!" if R.xp_match_point() else "KEEP"
			col = Color("#ff7a4a") if R.xp_match_point() else GOLD
		_:
			if id in B.XP_KEEP:
				txt = "KEEP"
	if txt == "":
		return
	var rr := Rect2(lr.position + Vector2(6, -24), Vector2(74, 22))
	draw_rect(rr, Color("#140c18", 0.92))
	draw_rect(rr, col, false, 2.0)
	_t(rr.get_center() + Vector2(0, 5), txt, m.rocker, _fit(txt, m.rocker, 14, 68), col, true)

## What a drop here will do, in one or two words.
func _preview(id: String, s: int, p: Vector2i) -> String:
	if R.fallback(0, id):
		return "+1 WATER"
	var c: Dictionary = R.at(s, p)
	if id.begins_with("sow_"):
		if c.is_empty():
			return "SOW"
		return "MERGE!" if c.stage < 2 else "MERGE (GIANT)"
	if id.begins_with("hl_"):
		return "HEADLINER!"
	return str(B.card(id).name).to_upper()

## The card the bot itself would play for you now (same scoring as bot_plan, no dice), or -1.
## Nero 11:41 "focus on card on tap": the chosen card's name and what it does, big, on the fence.
## Nero 13:11 "a way to focus on the card and read the values and effect": the inspect panel fills the
## middle of the board (between the two gardens): big painted stat badges on the left, the name in metal,
## the band and reach, then the full effect, ultimate and reach rules in readable text.
const INSP_R := Rect2(56, 400, 592, 244)   # stops short of your water vial and its number (Nero 14:10)
func _draw_tap_focus(id: String) -> void:
	var fd := _focus_data(id)
	_draw_inspect(fd.nm, fd.sub, fd.stats, fd.lines)

func _focus_data(id: String) -> Dictionary:
	var cd := B.card(id)
	var stats: Array = [["cost" if int(cd.cost) <= R.side[0].water else "cost_dry", str(int(cd.cost)), "WATER"]]
	var nm: String = str(cd.name).replace("Sow ", "")
	var sub := ""
	var lines: Array = []
	if cd.has("species"):
		var sp: String = cd.species
		var u: Dictionary = B.UNIT[sp]
		var st := 1 if id.begins_with("hl_") else 0
		stats.append(["atk", str(int(round(u.atk * B.MULT[st]))), "ATTACK"])
		stats.append(["hp", str(int(round(u.hp * B.MULT[st]))), "HEALTH"])
		sub = str(B.ARCHETYPES[str(D.SPECIES[sp].type)].name).to_upper() + " BAND"
		_insp_plant_lines(sp, lines)
		if cd.get("headliner", false):
			lines.push_front(["HEADLINER", str(cd.text)])
	else:
		var tg: String = str(cd.get("target", ""))
		sub = {"foe_plant": "SPELL · ON A RIVAL PLANT", "foe_soil": "SPELL · ON RIVAL SOIL", "foe_flower": "SPELL · ON A RIVAL FLOWER", "none": "SPELL · ANYWHERE", "soil": "SPELL · ON YOUR SOIL", "giant": "SPELL · ON YOUR GIANT", "patch": "PATCH · ON ANY SQUARE OF YOURS"}.get(tg, "SPELL · ON YOUR PLANT")
		var txt := str(cd.text)
		if cd.has("leader"):
			sub = sub.replace("SPELL", "LEADER")
			txt = txt.replace(" Back in your hand every round.", "")
		lines.append(["EFFECT", card_fact(txt)])
		if cd.has("leader"):
			lines.append(["LEADER", "Always in your hand: it comes back every round."])
		if id in B.XP_KEEP:
			lines.append(["KEEP", "Stays in your hand from round to round until you play it."])
		if _payoff_locked(id):
			lines.push_front(["LOCKED", "NEEDS " + _payoff_needs(id) + " played first."])
		if int(cd.cost) > R.side[0].water:
			lines.append(["", "Not enough water this round."])
		elif R.fallback(0, id):
			lines.append(["NO TARGET", "Play it on an empty square of yours to bank +1 water for next round."])
	for cb in B.combos_of(id):
		# duel combos (Nero 19:20): say what the pair does, and light it when the partner is here
		lines.push_front(["COMBO · " + str(cb.name) + (" · READY" if R.combo_lit(0, id) else ""), str(cb.text)])
	return {"nm": nm, "sub": sub, "stats": stats, "lines": lines}

func _insp_plant_lines(sp: String, lines: Array) -> void:
	var u: Dictionary = B.UNIT[sp]
	if B.is_flower(sp):
		lines.append([ab_name(str(u.ab)), card_fact(str(u.get("help", "")).replace("Never dies. ", ""))])
		lines.append(["FLOWER", "Never fights and is never hit. Only a God card (Reaper's Visit, Black Hail) can take it."])
		return
	var hd := ab_name(str(u.ab))
	var hb := card_fact(str(u.get("help", "")))
	if hb.to_upper().begins_with(hd + ": "):
		hb = card_fact(hb.substr(hd.length() + 2))   # "First Light: sown in round 1..." under a FIRST LIGHT head
	lines.append([hd, hb])
	if str(u.get("ult", "")) != "":
		lines.append(["ULT " + str(u.ult).to_upper(), str(u.get("ult_help", ""))])
	if B.POSITIONS:
		var rs := B.reach(sp)
		lines.append([B.REACH_NAME[rs], str(B.REACH_HELP[rs]) + (" +1 attack in the front row, +25% health in the back row." if rs in ["melee", "pierce"] else " +1 attack in the back row.")])

func _draw_inspect_plant(s: int, p: Vector2i) -> void:
	var c: Dictionary = R.at(s, p)
	var st: Dictionary = R.stats(s, p)
	var nm: String = str(D.SPECIES[c.sp].common) if D.SPECIES[c.sp].has("common") else str(c.sp).capitalize()
	if str(c.get("sp2", "")) != "":
		nm += " + " + str(D.SPECIES[c.sp2].get("common", c.sp2))
	var sub := "%s · %s · %s" % ["YOURS" if s == 0 else "RIVAL", str(B.STAGES[int(c.stage)]).to_upper(), str(B.ARCHETYPES[str(D.SPECIES[c.sp].type)].name).to_upper() + " BAND"]
	var stats: Array = [["atk", str(int(st.atk)), "ATTACK"], ["hp", str(int(st.hp)), "HEALTH"]]
	var lines: Array = []
	_insp_plant_lines(c.sp, lines)
	if int(c.get("frost", 0)) > 0:
		lines.push_front(["FROZEN", "Skips its next attack."])
	# mark the plant being read
	var r := _cell(s, p).grow(5)
	draw_rect(r, Color(GOLD, 0.9), false, 3.0 + sin(t_phase * 8.0))
	_draw_inspect(nm, sub, stats, lines)

func _draw_inspect(nm: String, sub: String, stats: Array, lines: Array) -> void:
	var ir := INSP_R
	var pq := _tex("battle/ui/plaque_glass_9slice.png")
	if pq != null:
		_nine(pq, ir.grow(6), [40, 40, 40, 40], 0.5, Color(1, 1, 1, 0.98))
	else:
		_panel(ir, LILAC, 0.96, 14)
	draw_rect(ir.grow(-10), Color(0.05, 0.02, 0.07, 0.55))
	# stat column
	var by := ir.position.y + 56.0
	var step := (ir.size.y - 50.0) / maxf(1.0, stats.size())
	for st2 in stats:
		var bc := Vector2(ir.position.x + 62.0, by)
		_stat_badge(st2[0], bc, 30.0, "", true)
		_gild(bc + Vector2(0, 12), str(st2[1]), m.metal, 36, true)
		_t(bc + Vector2(0, 50), st2[2], m.rocker, 12, Color(BONE, 0.85), true)
		by += step
	# name, sub line, body
	var tx := ir.position.x + 130.0
	var tw := ir.end.x - tx - 18.0
	var NM := nm.to_upper()
	_gild(Vector2(tx + tw / 2.0, ir.position.y + 46), NM, m.metal, _fit(NM, m.metal, 36, tw), true)
	_t(Vector2(tx + tw / 2.0, ir.position.y + 74), sub, m.rocker, 15, LILAC.lerp(Color.WHITE, 0.4), true)
	var y := ir.position.y + 100.0
	for ln in lines:
		var head: String = ln[0]
		var body: String = ln[1]
		var fs := 17
		var hcol := 118.0 if head != "" else 0.0
		if head != "" and m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x > hcol - 8:
			# a long head (a combo name) gets its own line instead of running into the text
			_t(Vector2(tx, y + 15), head, m.rocker, _fit(head, m.rocker, 14, tw), GOLD)
			y += 20.0
			hcol = 0.0
		elif head != "":
			_t(Vector2(tx, y + 15), head, m.rocker, _fit(head, m.rocker, 14, hcol - 8), GOLD)
		var bw := tw - hcol
		var h: float = m.body.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, bw, fs).y
		draw_multiline_string(m.body, Vector2(tx + hcol, y + 15), body, HORIZONTAL_ALIGNMENT_LEFT, bw, fs, 4, BONE)
		y += maxf(22.0, h) + 5.0
		if y > ir.end.y - 20.0:
			break

func _suggest() -> int:
	if phase != "plant" or R == null or not m.save.get("suggest_card", true):
		return -1
	var best := -1
	var best_v := 0.0
	var hand: Array = R.side[0].hand
	for i in hand.size():
		var id: String = hand[i]
		if int(B.card(id).cost) > R.side[0].water:
			continue
		for p in R.targets(0, id):
			var v: float = R._value(0, id, p)
			if v > best_v:
				best_v = v
				best = i
	return best

func _show_rect() -> Rect2:
	var bot := FAN_Y + _hand_drop() - 30.0
	match SHOWCASE_STYLE:
		"tags":
			return Rect2(26, 150, 316, 316 * 334.0 / 226.0)
		"flip", "flip_tags":
			if SHOWCASE_STYLE == "flip":
				var h0 := minf(600.0, bot - 160.0)
				return Rect2(VW / 2.0 - h0 * 226.0 / 334.0 / 2.0, 140, h0 * 226.0 / 334.0, h0)
			# Nero 07:53 "Perfect card structure. Make it a little bigger ... It can occupy most of the
			# screen": nearly the full width, the hints under it
			# the spine's gems and name banner stick out ~27 card units on the left (SPINE_STYLE "out")
			var w := minf(VW - (130.0 if SPINE_STYLE == "out" else 40.0), (VH - 250.0) * 226.0 / 334.0)
			var h := w * 334.0 / 226.0
			var xo := 34.0 if SPINE_STYLE == "out" else 0.0
			return Rect2(VW / 2.0 - w / 2.0 + xo, maxf(70.0, (VH - h) / 2.0 - 40.0), w, h)
	return Rect2(VW / 2.0 - 165, 112, 330, 330 * 334.0 / 226.0)

func _ease_back(x: float) -> float:
	var c1 := 1.4
	return 1.0 + (c1 + 1.0) * pow(x - 1.0, 3.0) + c1 * pow(x - 1.0, 2.0)

## the wide layout's card inspect: [front, back, PLAY] in canvas units
func _show_wide_rects() -> Array:
	var h := vh_full - 290.0
	var w := h * 226.0 / 334.0
	var gap := w * 0.2   # the back's spine gems stick out on its left: keep them clear of the front
	var y := 40.0
	var fr := Rect2(VW / 2.0 - gap / 2.0 - w + w * 0.06, y, w, h)
	var bk := Rect2(VW / 2.0 + gap / 2.0 + w * 0.06, y, w, h)
	var pl := Rect2(VW / 2.0 - 220.0, y + h + 28.0, 440.0, 124.0)
	return [fr, bk, pl]

## why a hand card can't be played now ("" = it can): not enough water, or a payoff card whose setup
## hasn't been played (cards with no target bank water on any square, so they always can)
func _unplayable(id: String) -> String:
	if R == null:
		return ""
	if _payoff_locked(id):
		return "NEEDS " + _payoff_needs(id) + " FIRST"
	if B.cost(id) > int(R.side[0].water):
		return "NEED %d WATER" % B.cost(id)
	return ""

func _draw_showcase_wide() -> void:
	var id: String = show.id
	var t: float = show.t
	var e := clampf(t / 0.34, 0.0, 1.0)
	var ez := _ease_back(e)
	var rr := _show_wide_rects()
	var to: Rect2 = rr[0]
	var bkr: Rect2 = rr[1]
	var plr: Rect2 = rr[2]
	var fr: Rect2 = show.from
	var rc := fr.get_center().lerp(to.get_center(), ez)
	var rs := fr.size.lerp(to.size, clampf(ez, 0.0, 1.2))
	var bc := _card_col(id)
	draw_rect(Rect2(-wing, -band, VW + wing + wr, maxf(VH, vh_full) + band * 2.0), Color(0.02, 0.0, 0.03, 0.8 * clampf(e * 1.5, 0.0, 1.0)))
	var la := clampf((t - 0.15) / 0.4, 0.0, 1.0)
	if la > 0.0:
		var mc := Vector2(VW / 2.0, to.get_center().y)
		for i in 14:
			var a0 := t * 0.25 + TAU * i / 14.0
			var L := to.size.y * 1.3
			draw_colored_polygon(PackedVector2Array([mc, mc + Vector2.from_angle(a0 - 0.06) * L, mc + Vector2.from_angle(a0 + 0.06) * L]),
				Color(bc.lerp(Color(1, 0.95, 0.8), 0.4), 0.06 * la))
	# the back slides out from behind the front once the front has landed
	var ba := clampf((t - 0.22) / 0.3, 0.0, 1.0)
	if ba > 0.0:
		var be := _ease_back(ba)
		var bcen := to.get_center().lerp(bkr.get_center(), be)
		card_xf = Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(0.0, bcen)
		card_xf_on = true
		draw_set_transform_matrix(card_xf)
		var lb := Rect2(-bkr.size / 2.0, bkr.size)
		back_face = true
		_draw_card(lb, id, false)
		back_face = false
		_back_tags(lb, id)
		card_xf_on = false
		draw_set_transform(boff, 0.0, Vector2(k, k))
	card_xf = Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(lerpf(float(show.a), 0.0, e), rc)
	card_xf_on = true
	draw_set_transform_matrix(card_xf)
	var lr := Rect2(-rs / 2.0, rs)
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0, 0, 0, 0)
	sh.set_corner_radius_all(22)
	sh.shadow_color = Color(bc.lerp(GOLD, 0.5), 0.55 * la)
	sh.shadow_size = 30
	draw_style_box(sh, lr.grow(-4))
	_draw_card(lr, id, false)
	card_xf_on = false
	draw_set_transform(boff, 0.0, Vector2(k, k))
	# PLAY (or why not)
	var pa := clampf((t - 0.3) / 0.25, 0.0, 1.0)
	if pa <= 0.0:
		return
	var why := _unplayable(id)
	var pb := StyleBoxFlat.new()
	pb.set_corner_radius_all(26)
	pb.set_border_width_all(5)
	if why == "":
		pb.bg_color = Color(Color("#2d6a3a"), pa)
		pb.border_color = Color(GOLD, pa)
		pb.shadow_color = Color(GOLD, 0.45 * pa * (0.6 + 0.4 * sin(t * 4.0)))
		pb.shadow_size = 18
	else:
		pb.bg_color = Color(Color("#3a2a3a"), pa)
		pb.border_color = Color(Color("#7a6a72"), pa)
	draw_style_box(pb, plr)
	if why == "":
		_t(plr.get_center() + Vector2(0, 22), "PLAY", m.metal, 64, Color(BONE, pa), true)
	else:
		_t(plr.get_center() + Vector2(0, -4), "CAN'T PLAY", m.metal, 44, Color(Color("#b8a8b0"), pa), true)
		_t(plr.get_center() + Vector2(0, 40), why, m.rocker, _fit(why, m.rocker, 30, plr.size.x - 30), Color(Color("#ff8a7a"), pa), true)
	_t(Vector2(VW / 2.0, plr.end.y + 40), "tap outside to put it back", m.body, 26, Color(BONE, 0.6 * pa), true)

func _draw_showcase() -> void:
	if _wide_land():
		_draw_showcase_wide()
		return
	var id: String = show.id
	var t: float = show.t
	var e := clampf(t / 0.34, 0.0, 1.0)
	var ez := _ease_back(e)
	var to := _show_rect()
	var fr: Rect2 = show.from
	var rc := fr.get_center().lerp(to.get_center(), ez)
	var rs := fr.size.lerp(to.size, clampf(ez, 0.0, 1.2))
	var ang := lerpf(float(show.a), 0.0, e) + (sin(t * 1.7) * 0.012 if e >= 1.0 else 0.0)
	var bc := _card_col(id)
	# the board steps back
	draw_rect(Rect2(-wing, -band, VW + wing + wr, maxf(VH, vh_full) + band * 2.0), Color(0.02, 0.0, 0.03, 0.74 * clampf(e * 1.5, 0.0, 1.0)))
	# stage light behind the card: slow turning beams in the card's colour, and a soft halo
	var la := clampf((t - 0.15) / 0.4, 0.0, 1.0)
	if la > 0.0:
		for i in 14:
			var a0 := t * 0.25 + TAU * i / 14.0
			var L := to.size.y * 1.1
			draw_colored_polygon(PackedVector2Array([rc, rc + Vector2.from_angle(a0 - 0.07) * L, rc + Vector2.from_angle(a0 + 0.07) * L]),
				Color(bc.lerp(Color(1, 0.95, 0.8), 0.4), 0.07 * la))
		for i in 6:
			draw_circle(rc, to.size.x * (0.75 - i * 0.08), Color(bc, 0.035 * la))
	# the card itself (flip style: it turns over to its back)
	var flipping := SHOWCASE_STYLE in ["flip", "flip_tags"] and e >= 1.0
	var fx := 1.0
	var back := false
	if flipping:
		var ft := clampf(float(show.ft) / 0.32, 0.0, 1.0)
		var want: bool = bool(show.back)
		var f := ft if want else 1.0 - ft
		if float(show.t) - float(show.ft) < 0.01 and not want:
			f = 0.0
		fx = absf(cos(PI * f))
		back = f > 0.5
	card_xf = Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(ang, rc) * Transform2D(0.0, Vector2(maxf(fx, 0.02), 1.0), 0.0, Vector2.ZERO)
	card_xf_on = true
	draw_set_transform_matrix(card_xf)
	var lr := Rect2(-rs / 2.0, rs)
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0, 0, 0, 0)
	sh.set_corner_radius_all(22)
	sh.shadow_color = Color(bc.lerp(GOLD, 0.5), 0.55 * la)
	sh.shadow_size = 26
	draw_style_box(sh, lr.grow(-4))
	if back and SHOWCASE_STYLE == "flip_tags":
		back_face = true
		_draw_card(lr, id, false)
		back_face = false
		_back_tags(lr, id)
	elif back:
		_draw_card_back(lr, id)
	else:
		_draw_card(lr, id, false)
		# one bright sweep as it lands
		var sw := clampf((t - 0.3) / 0.55, 0.0, 1.0)
		if sw > 0.0 and sw < 1.0:
			var sx0 := lr.position.x - lr.size.x * 0.4 + lr.size.x * 1.8 * sw
			var pts := PackedVector2Array([Vector2(sx0, lr.position.y), Vector2(sx0 + lr.size.x * 0.18, lr.position.y), Vector2(sx0 - lr.size.x * 0.22, lr.end.y), Vector2(sx0 - lr.size.x * 0.4, lr.end.y)])
			var clip := PackedVector2Array()
			for q in pts:
				clip.append(Vector2(clampf(q.x, lr.position.x, lr.end.x), q.y))
			draw_colored_polygon(clip, Color(1, 0.96, 0.82, 0.22 * sin(sw * PI)))
	card_xf_on = false
	draw_set_transform(boff, 0.0, Vector2(k, k))
	# the words
	var ia := clampf((t - 0.25) / 0.3, 0.0, 1.0)
	if ia <= 0.0:
		return
	var fd := _focus_data(id)
	match SHOWCASE_STYLE:
		"tags":
			_show_tags(fd, to, ia, bc)
		"flip", "flip_tags":
			_t(Vector2(VW / 2.0, to.end.y + 34), "TAP THE CARD TO TURN IT BACK" if back else "TAP THE CARD TO FLIP IT", m.rocker, 16, Color(GOLD, ia * (0.6 + 0.4 * sin(t * 3.0))), true)
		_:
			_show_ribbons(fd, to, ia, bc)
	var tay := FAN_Y + _hand_drop() - 6
	if SHOWCASE_STYLE == "flip_tags":
		tay = to.end.y + 64.0
	_t(Vector2(VW / 2.0, tay), "tap outside the card to put it back", m.body, 15, Color(BONE, 0.55 * ia), true)

## A: the name in gilded metal under the card, then each fact on a ribbon of the card's colour.
func _show_ribbons(fd: Dictionary, to: Rect2, ia: float, bc: Color) -> void:
	var y := to.end.y + 22.0
	var NM := str(fd.nm).to_upper()
	_gild(Vector2(VW / 2.0, y + 30), NM, m.metal, _fit(NM, m.metal, 40, VW - 120), true)
	_t(Vector2(VW / 2.0, y + 56), str(fd.sub), m.rocker, 15, Color(bc.lerp(Color.WHITE, 0.35), ia), true)
	y += 72.0
	var bot := FAN_Y + _hand_drop() - 30.0
	var x0 := 70.0
	var w := VW - 140.0
	for ln in fd.lines:
		var head: String = ln[0]
		var body: String = ln[1]
		var fs := 17
		var bh: float = m.body.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, w - 30.0, fs).y
		var h := bh + (30.0 if head != "" else 12.0)
		if y + h > bot:
			break
		var rr := Rect2(x0, y, w, h)
		draw_polygon(PackedVector2Array([rr.position, Vector2(rr.end.x, rr.position.y), rr.end, Vector2(rr.position.x, rr.end.y)]),
			PackedColorArray([Color(bc.darkened(0.6), 0.85 * ia), Color(bc.darkened(0.7), 0.0), Color(bc.darkened(0.7), 0.0), Color(bc.darkened(0.6), 0.85 * ia)]))
		draw_rect(Rect2(x0, y, 4, h), Color(GOLD, 0.9 * ia))
		var ty := y + 6.0
		if head != "":
			_t(Vector2(x0 + 18, ty + 14), head, m.rocker, _fit(head, m.rocker, 15, w - 30), Color(GOLD, ia))
			ty += 22.0
		draw_multiline_string(m.body, Vector2(x0 + 18, ty + 14), body, HORIZONTAL_ALIGNMENT_LEFT, w - 30.0, fs, 5, Color(BONE, ia))
		y += h + 8.0

## B (Nero 00:23 pick, 00:24 notes): short iron tags hanging off the card's right edge on chains, one
## fact per tag (its first sentence), the stats under the tags. Painted tag: battle/cards_ui/tag_iron.png.
## Card quality pass (21 Dec): a tag shows the WHOLE rule. Only the rarity / kind words that the sub line
## already says ("Thorn.", "Gold.", "Patch.", "Leader.") and "Keep." (its own KEEP tag) come off the front.
const FACT_PREFIX := ["Thorn. ", "Gold. ", "Silver. ", "Patch. ", "Leader. ", "Keep. ", "Support: "]
static func card_fact(body: String) -> String:
	var b := body.strip_edges()
	var again := true
	while again:
		again = false
		for pf in FACT_PREFIX:
			if b.begins_with(pf):
				b = b.substr(pf.length()).strip_edges()
				again = true
	if b.length() > 0:
		b = b.substr(0, 1).to_upper() + b.substr(1)
	return b

## Ability names on a plant's tags, where the rules id would mislead (fern "slow" grows faster each hit).
const AB_NAME := {"slow": "UNFURL", "sun": "SUNLIGHT", "roots": "FIRST LIGHT", "elder": "ELDER RINGS", "sting": "LATE STING",
	"amp": "AMP", "riot": "RIOT", "hush": "HUSH", "ballad": "BALLAD", "ward": "REQUIEM"}
static func ab_name(ab: String) -> String:
	return str(AB_NAME.get(ab, ab.to_upper()))

func _short_fact(body: String) -> String:
	var b := body.strip_edges()
	var cut := b.find(". ")
	if cut > 0:
		b = b.substr(0, cut + 1)
	# no asides on a tag: "(+2 attack for the match)" and the like go
	var rx := RegEx.create_from_string("\\s*\\([^)]*\\)")
	b = rx.sub(b, "", true)
	var colon := b.find(": ")
	if colon > 0 and colon < 30 and "+" in b.substr(0, colon):
		b = b.substr(colon + 2).capitalize().substr(0, 1) + b.substr(colon + 3)   # "Thistle + Riot Poppy: every..." -> "Every..."
	return b

func _iron_tag(tr: Rect2, ia: float, rust := false) -> void:
	var tex := _tex("battle/cards_ui/tag_iron.png")
	if rust and _tex("battle/cards_ui/tag_rust.png") != null:
		# Nero 01:14 "could be rusted, would look cooler" (the forecast tag)
		tex = _tex("battle/cards_ui/tag_rust.png")
	if tex != null:
		# art desk tag (15 Dec): ring + thorn corners in the slices; title recess painted out (we punch our own)
		_nine(tex, tr, [112, 46, 90, 44], 0.45, Color(1, 1, 1, ia))
		return
	# a stamped iron tag: clipped right corners, a punched hole with a ring on the left, bevelled edge
	var c := 12.0
	var pts := PackedVector2Array([tr.position, Vector2(tr.end.x - c, tr.position.y), Vector2(tr.end.x, tr.position.y + c),
		Vector2(tr.end.x, tr.end.y - c), Vector2(tr.end.x - c, tr.end.y), Vector2(tr.position.x, tr.end.y)])
	var sh := PackedVector2Array()
	for q in pts:
		sh.append(q + Vector2(3, 4))
	draw_colored_polygon(sh, Color(0, 0, 0, 0.45 * ia))
	var top := Color("#a39aa0")
	var bot := Color("#5d5459")
	draw_polygon(pts, PackedColorArray([Color(top, ia), Color(top, ia), Color(top.lerp(bot, 0.3), ia), Color(bot, ia), Color(bot, ia), Color(bot, ia)]))
	# brushed lines
	var yy := tr.position.y + 5.0
	while yy < tr.end.y - 3.0:
		draw_line(Vector2(tr.position.x + 3, yy), Vector2(tr.end.x - 6, yy), Color(1, 1, 1, 0.05 * ia), 1.0)
		yy += 4.0
	var ring := pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, Color(0.12, 0.08, 0.1, 0.95 * ia), 2.5)
	draw_line(tr.position + Vector2(3, 3), Vector2(tr.end.x - c - 2, tr.position.y + 3), Color(1, 1, 1, 0.35 * ia), 1.5)
	var hc := Vector2(tr.position.x + 16.0, tr.position.y + tr.size.y / 2.0)
	draw_circle(hc, 7.0, Color(0.05, 0.02, 0.04, ia))
	draw_arc(hc, 8.5, 0, TAU, 16, Color("#c9bcc2", ia), 2.0)
	for q in [Vector2(tr.end.x - 10, tr.position.y + 10), Vector2(tr.end.x - 10, tr.end.y - 10)]:
		draw_circle(q, 3.0, Color("#3a3036", ia))
		draw_circle(q - Vector2(0.8, 0.8), 1.2, Color(1, 1, 1, 0.5 * ia))

## PC inspector wing (Nero 01:14 "bigger card inspection", 01:15 layout): the chosen or hovered hand card,
## big, with its iron tags at full wing width under it, and the stats.
func _draw_inspector() -> void:
	var x0 := VW + _gap_w() + 30.0
	var w := _insp_w() - 60.0
	var id := ""
	var hand: Array = R.side[0].hand
	if phase == "plant" and sel >= 0 and sel < hand.size():
		id = str(hand[sel])
	elif phase == "plant" and hover_i >= 0 and hover_i < hand.size():
		id = str(hand[hover_i])
	elif peek_card != "":
		id = peek_card
	if id == "" and phase != "plant":
		return
	if id == "":
		_t(Vector2(x0 + w / 2.0, 400), "Point at a card", m.rocker, 30, Color(GOLD, 0.7), true)
		_t(Vector2(x0 + w / 2.0, 440), "to read it here.", m.body, 22, Color(BONE, 0.6), true)
		return
	var fd := _focus_data(id)
	var NM := str(fd.nm).to_upper()
	_gild(Vector2(x0 + w / 2.0, 62), NM, m.metal, _fit(NM, m.metal, 52, w), true)
	_t(Vector2(x0 + w / 2.0, 96), str(fd.sub), m.rocker, 20, Color(_card_col(id).lerp(Color.WHITE, 0.35)), true)
	var ch := 520.0
	var cw := ch * 226.0 / 334.0
	var cr := Rect2(x0 + w / 2.0 - cw / 2.0, 116, cw, ch)
	var gl := StyleBoxFlat.new()
	gl.bg_color = Color(0, 0, 0, 0)
	gl.set_corner_radius_all(24)
	gl.shadow_color = Color(_card_col(id).lerp(GOLD, 0.5), 0.45)
	gl.shadow_size = 22
	draw_style_box(gl, cr.grow(-4))
	_draw_card(cr, id, B.cost(id) <= R.side[0].water)
	var y := cr.end.y + 24.0
	var ink := Color(0.04, 0.02, 0.03)
	for ln in fd.lines:
		var head: String = ln[0]
		var body: String = card_fact(str(ln[1]))
		var fs := 20
		var tw := w - 110.0
		var bh: float = m.metal.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs).y
		var h := bh + (44.0 if head != "" else 20.0) + 10.0
		if y + h > vh_full - 120.0:
			break
		var tr := Rect2(x0, y, w, h)
		_iron_tag(tr, 1.0)
		var ty := y + 10.0
		var tx := x0 + (60.0 if _tag_art() else 34.0)
		if head != "":
			var hs := _fit(head, m.rocker, 22, tw - 12.0)
			var hw: float = m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
			var chn := Rect2(tx - 8.0, ty - 1.0, hw + 16.0, 30.0)
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.07, 0.04, 0.06, 0.96)
			csb.set_corner_radius_all(5)
			draw_style_box(csb, chn)
			_gild(Vector2(tx + hw / 2.0, ty + 22.0), head, m.rocker, hs, true)
			ty += 34.0
		draw_multiline_string(m.metal, Vector2(tx, ty + 16), body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1, ink)
		y += h + 10.0
	var n2: int = fd.stats.size()
	for i in n2:
		var st: Array = fd.stats[i]
		var sx := x0 + w * (i + 0.5) / n2
		_stat_badge(st[0], Vector2(sx, vh_full - 80.0), 30.0, str(st[1]), true)
		_t(Vector2(sx, vh_full - 30.0), st[2], m.rocker, 15, Color(BONE, 0.8), true)

func _tag_art() -> bool:
	return _tex("battle/cards_ui/tag_iron.png") != null

func _show_tags(fd: Dictionary, to: Rect2, ia: float, bc: Color) -> void:
	var x0 := to.end.x + 30.0
	var w := VW - x0 - 16.0
	var y := to.position.y
	var NM := str(fd.nm).to_upper()
	_gild(Vector2(x0 + w / 2.0, y + 26), NM, m.metal, _fit(NM, m.metal, 32, w), true)
	_t(Vector2(x0 + w / 2.0, y + 50), str(fd.sub), m.rocker, 13, Color(bc.lerp(Color.WHITE, 0.35), ia), true)
	y += 66.0
	var bot := to.end.y - 4.0
	var ink := Color(0.13, 0.08, 0.1, ia)
	for ln in fd.lines:
		var head: String = ln[0]
		var body: String = card_fact(str(ln[1]))
		var fs := 16
		var tw := w - (96.0 if _tag_art() else 54.0)
		var bh: float = m.metal.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs).y
		var h := bh + (36.0 if head != "" else 16.0) + (10.0 if _tag_art() else 0.0)
		if y + h > bot:
			break
		var tr := Rect2(x0, y, w, h)
		# the chain: links from the card edge to the tag's ring
		var a := Vector2(to.end.x - 6.0, clampf(y + h / 2.0, to.position.y + 30.0, to.end.y - 30.0))
		var b := Vector2(x0 + (12.0 if _tag_art() else 16.0), y + h / 2.0)
		var n := int(a.distance_to(b) / 8.0)
		var ctex := _tex("battle/cards_ui/tag_chain.png")
		if ctex != null:
			# painted chain (art desk 15 Dec): one tileable link period, laid along the line
			var ch := 12.0
			var cw := 266.0 * ch / 184.0
			var d := a.distance_to(b)
			draw_set_transform(a, (b - a).angle(), Vector2.ONE)
			var xx := 0.0
			while xx < d:
				var seg := minf(cw, d - xx)
				draw_texture_rect_region(ctex, Rect2(xx, -ch / 2.0, seg, ch), Rect2(0, 0, 266.0 * seg / cw, 184), Color(1, 1, 1, ia))
				xx += cw
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			n = -1
		for i in n + 1:
			var q := a.lerp(b, float(i) / maxf(n, 1)) + Vector2(0, sin(float(i) / maxf(n, 1) * PI) * 5.0)
			if i % 2 == 0:
				draw_arc(q, 3.6, 0, TAU, 10, Color("#c9bcc2", ia), 1.8)
			else:
				draw_line(q - Vector2(3.5, 0), q + Vector2(3.5, 0), Color("#9a8f95", ia), 2.4)
		_iron_tag(tr, ia)
		var ty := y + (9.0 if _tag_art() else 6.0)
		var tx := x0 + (54.0 if _tag_art() else 32.0)
		# Nero 00:28 "Black and metal work": every word on a tag is black, in the metal lettering,
		# stamped into the iron (a light lower edge where the punch pushed the metal)
		if head != "":
			# Nero 00:30 "titles don't read well": the heavy rock lettering, plain black, a touch bigger
			# Nero 00:32 "tag titles still not clear / use a gold": gilded title in a dark punched channel,
			# the same treatment as the card's name on the spine
			var hs := _fit(head, m.rocker, 18, tw - 12.0)
			var hw: float = m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
			var ch := Rect2(tx - 8.0, ty - 1.0, hw + 16.0, 25.0)
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.07, 0.04, 0.06, 0.96 * ia)
			csb.set_corner_radius_all(5)
			draw_style_box(csb, ch)
			draw_line(Vector2(ch.position.x + 4, ch.position.y + 1), Vector2(ch.end.x - 4, ch.position.y + 1), Color(0, 0, 0, 0.8 * ia), 1.5)
			draw_line(Vector2(ch.position.x + 4, ch.end.y), Vector2(ch.end.x - 4, ch.end.y), Color(1, 1, 1, 0.35 * ia), 1.0)
			_gild(Vector2(tx + hw / 2.0, ty + 18.0), head, m.rocker, hs, true)
			ty += 28.0
		draw_multiline_string(m.metal, Vector2(tx, ty + 14), body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1, Color(1, 1, 1, 0.25 * ia))
		draw_multiline_string(m.metal, Vector2(tx, ty + 13), body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1, Color(0.04, 0.02, 0.03, ia))
		y += h + 10.0
	# the stats under the tags
	var n2: int = fd.stats.size()
	var sy := y + 36.0
	for i in n2:
		var st: Array = fd.stats[i]
		var sx := x0 + w * (i + 0.5) / n2
		_stat_badge(st[0], Vector2(sx, sy), 26.0, str(st[1]), true)
		_t(Vector2(sx, sy + 46.0), st[2], m.rocker, 12, Color(BONE, 0.8 * ia), true)

## The back's art window: dark forged iron in the card's colour, brushed, with a soft light from the top.
func _back_plate(ar: Rect2, bc: Color) -> void:
	var top := bc.darkened(0.72)
	var bot := Color(0.05, 0.03, 0.05)
	draw_polygon(PackedVector2Array([ar.position, Vector2(ar.end.x, ar.position.y), ar.end, Vector2(ar.position.x, ar.end.y)]),
		PackedColorArray([top, top, bot, bot]))
	var yy := ar.position.y + 3.0
	while yy < ar.end.y:
		draw_line(Vector2(ar.position.x, yy), Vector2(ar.end.x, yy), Color(1, 1, 1, 0.022), 1.0)
		yy += 5.0
	for i in 5:
		draw_circle(Vector2(ar.get_center().x, ar.position.y), ar.size.x * (0.7 - i * 0.12), Color(bc, 0.03))

## Flip showcase (Nero 06:48): the iron tags hang inside the card's back, on one chain down the left.
## Drawn in the card's own space (under card_xf), after the frame.
var tag_fs := 0   # the text size the last card back settled on (tests read it)
func _back_tags(r: Rect2, id: String) -> void:
	var u := r.size.x / 226.0
	var win := Rect2(r.position + Vector2(38.0, 29.0) * u, Vector2(175.0, 291.0) * u)
	var fd := _focus_data(id)
	var bc := _card_col(id)
	var ia := 1.0
	var x0 := win.position.x + 4.0 * u
	var w := win.size.x - 8.0 * u
	var cx := win.get_center().x
	var y := win.position.y + 10.0 * u
	var NM := str(fd.nm).to_upper()
	var ns := _fit(NM, m.metal, int(21.0 * u), w - 14.0 * u)
	_gild(Vector2(cx, y + ns * 0.8), NM, m.metal, ns, true)
	y += ns * 0.8 + 6.0 * u
	var sub := str(fd.sub)
	var rk := DeckB.rarity(id)
	if rk != "":
		sub = "%s · %s" % [str(DeckB.RARE_NAME[rk]).to_upper(), sub]
	_t(Vector2(cx, y + 8.0 * u), sub, m.rocker, int(maxf(11.0, 7.5 * u)), Color(bc.lerp(Color.WHITE, 0.45), ia), true)
	y += 18.0 * u
	var tags: Array = []
	var art := _tag_art()
	var tpad := 72.0 if art else 40.0
	# card quality pass (21 Dec): whole rules on the tags; the text shrinks (down to 70%) until every tag fits
	var fs := int(maxf(14.0, 11.8 * u))
	var fs_min := int(maxf(12.0, 8.4 * u))
	var y0 := y
	while true:
		tags.clear()
		y = y0
		var hs := int(maxf(13.0, fs * 1.1))
		var all_in := true
		for ln in fd.lines:
			var head: String = ln[0]
			var body: String = card_fact(str(ln[1]))
			var tw := w - tpad - 10.0
			var bh: float = m.metal.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, tw, fs).y
			var h := bh + (hs + 22.0 if head != "" else 14.0) + (6.0 if art else 0.0)
			if y + h > win.end.y - 6.0 * u:
				all_in = false
				break
			tags.append([Rect2(x0, y, w, h), head, body])
			y += h + 6.0 * u
		if all_in or fs <= fs_min:
			break
		fs -= 1
	tag_fs = fs
	# the chain: from the window's top edge down through every tag's ring
	if not tags.is_empty():
		var ccx := x0 + (12.0 if art else 16.0)
		var last: Rect2 = tags[tags.size() - 1][0]
		var ctex := _tex("battle/cards_ui/tag_chain.png")
		var a := Vector2(ccx, win.position.y + 2.0)
		var b := Vector2(ccx, last.get_center().y)
		if ctex != null:
			var ch := 12.0
			var cw := 266.0 * ch / 184.0
			var d := a.distance_to(b)
			var base := card_xf
			draw_set_transform_matrix(base * Transform2D(PI / 2.0, a))
			var xx := 0.0
			while xx < d:
				var seg := minf(cw, d - xx)
				draw_texture_rect_region(ctex, Rect2(xx, -ch / 2.0, seg, ch), Rect2(0, 0, 266.0 * seg / cw, 184), Color(1, 1, 1, ia))
				xx += cw
			draw_set_transform_matrix(base)
		else:
			draw_line(a, b, Color("#9a8f95", ia), 2.4)
	for tg in tags:
		var tr: Rect2 = tg[0]
		var head: String = tg[1]
		var body: String = tg[2]
		_iron_tag(tr, ia)
		var ty := tr.position.y + (9.0 if art else 6.0)
		var tx := tr.position.x + tpad
		var tw2 := tr.end.x - tx - 10.0
		if head != "":
			var hs := _fit(head, m.rocker, int(maxf(13.0, fs * 1.1)), tw2 - 12.0)
			var hw: float = m.rocker.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
			var chr := Rect2(tx - 6.0, ty - 1.0, hw + 12.0, hs + 8.0)
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.07, 0.04, 0.06, 0.96 * ia)
			csb.set_corner_radius_all(5)
			draw_style_box(csb, chr)
			draw_line(Vector2(chr.position.x + 4, chr.end.y), Vector2(chr.end.x - 4, chr.end.y), Color(1, 1, 1, 0.35 * ia), 1.0)
			_gild(Vector2(tx + hw / 2.0, ty + hs * 0.95), head, m.rocker, hs, true)
			ty += hs + 11.0
		draw_multiline_string(m.metal, Vector2(tx, ty + fs + 1), body, HORIZONTAL_ALIGNMENT_LEFT, tw2, fs, -1, Color(1, 1, 1, 0.25 * ia))
		draw_multiline_string(m.metal, Vector2(tx, ty + fs), body, HORIZONTAL_ALIGNMENT_LEFT, tw2, fs, -1, Color(0.04, 0.02, 0.03, ia))

## C: the back of the card is a forged plate: stats in a row, then every fact engraved.
func _draw_card_back(r: Rect2, id: String) -> void:
	var u := r.size.x / 226.0
	var bc := _card_col(id)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.06, 0.1)
	sb.set_corner_radius_all(int(20 * u))
	draw_style_box(sb, r.grow(-3.0 * u))
	var pfr := _tex("battle/cards_ui/frame_iron.png")
	var inner := Rect2(r.position + Vector2(40.0, 25.0) * u, Vector2(182.0, 290.0) * u)
	draw_rect(inner, Color(bc.darkened(0.78), 1.0))
	for i in 9:
		draw_line(Vector2(inner.position.x, inner.position.y + inner.size.y * (i + 0.5) / 9.0), Vector2(inner.end.x, inner.position.y + inner.size.y * (i + 0.5) / 9.0), Color(1, 1, 1, 0.025), 1.0)
	if pfr != null:
		draw_texture_rect(pfr, r, false)
	var fd := _focus_data(id)
	var cx := inner.get_center().x
	var y := inner.position.y + 26.0 * u
	var NM := str(fd.nm).to_upper()
	_gild(Vector2(cx, y), NM, m.metal, _fit(NM, m.metal, int(26 * u), inner.size.x - 16.0 * u), true)
	_t(Vector2(cx, y + 18.0 * u), str(fd.sub), m.rocker, int(maxf(10.0, 9.0 * u)), bc.lerp(Color.WHITE, 0.35), true)
	y += 44.0 * u
	var n: int = fd.stats.size()
	for i in n:
		var st: Array = fd.stats[i]
		var px := inner.position.x + inner.size.x * (i + 0.5) / n
		_stat_badge(st[0], Vector2(px, y), 15.0 * u, str(st[1]), true)
	y += 26.0 * u
	draw_line(Vector2(inner.position.x + 12.0 * u, y), Vector2(inner.end.x - 12.0 * u, y), Color(GOLD, 0.5), 1.5)
	y += 8.0 * u
	var w := inner.size.x - 20.0 * u
	for ln in fd.lines:
		var head: String = ln[0]
		var body: String = ln[1]
		var fs := int(maxf(11.0, 7.6 * u))
		var bh: float = m.body.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
		var h := bh + (fs + 6.0 if head != "" else 2.0)
		if y + h > inner.end.y - 6.0 * u:
			break
		if head != "":
			_t(Vector2(inner.position.x + 10.0 * u, y + fs), head, m.rocker, fs, GOLD)
			y += fs + 6.0
		draw_multiline_string(m.body, Vector2(inner.position.x + 10.0 * u, y + fs), body, HORIZONTAL_ALIGNMENT_LEFT, w, fs, 4, BONE)
		y += bh + 8.0

func _draw_peek(id: String) -> void:
	draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0, 0.6))
	var r := Rect2(VW / 2 - 170, 200, 340, 510)
	_draw_card(r, id, true)
	var cd := B.card(id)
	_panel(Rect2(40, 730, VW - 80, 190), GOLD, 0.95)
	_t(Vector2(VW / 2, 772), str(cd.name).to_upper(), m.metal, 34, GOLD, true)
	draw_multiline_string(m.body, Vector2(62, 808), str(cd.text), HORIZONTAL_ALIGNMENT_CENTER, VW - 124, 18, 5, BONE)

func _draw_tile(s: int, p: Vector2i, r: Rect2) -> void:
	var t: String = R.tile(p)
	var painted_bed := _beds() and _bed_art(s, p) != null
	if R.tile(p) == "spotlight":
		# a pool of stage light on the soil (the beam itself is drawn over the plants)
		var pc := r.get_center() + Vector2(0, 6)
		draw_set_transform(boff + pc * k, 0.0, Vector2(k, k * 0.45))
		for i in 4:
			draw_circle(Vector2.ZERO, r.size.x * (0.55 - i * 0.1), Color(1.0, 0.93, 0.7, 0.08 + 0.03 * i))
		draw_set_transform(boff, 0.0, Vector2(k, k))
	if painted_bed:
		return
	if _grave_shown(s, p):
		var g := _tex("battle/tiles/tile_grave.png")
		if g != null:
			draw_texture_rect(g, r, false)
		else:
			var c := r.get_center() + Vector2(0, 8)
			draw_rect(Rect2(c + Vector2(-16, -20), Vector2(32, 34)), Color("#8a8294"))
			draw_circle(c + Vector2(0, -20), 16, Color("#8a8294"))
			draw_line(c + Vector2(-9, -12), c + Vector2(9, -12), Color("#3a3240"), 3.0)
	if t == "":
		return
	var tx := _tex("battle/tiles/tile_%s.png" % t)
	var pulse := 0.5 + 0.5 * sin(t_phase * 2.0 + p.x)
	if tx != null:
		draw_texture_rect(tx, r, false)
	else:
		var c := r.get_center()
		match t:
			"altar":
				draw_circle(c, 46, Color(0.8, 0.85, 1.0, 0.12 + 0.1 * pulse))
				draw_rect(Rect2(c + Vector2(-34, 8), Vector2(68, 22)), Color("#d8cbb8"))
				draw_rect(Rect2(c + Vector2(-26, -4), Vector2(52, 14)), Color("#ece2d2"))
				draw_circle(c + Vector2(0, -18), 9, Color("#f4f0ff"))
			"pond":
				draw_set_transform(boff + c * k, 0.0, Vector2(k, k * 0.62))
				draw_circle(Vector2.ZERO, 46, Color("#3f5f98"))
				draw_circle(Vector2(0, -4), 38, Color("#6f96d2"))
				draw_arc(Vector2.ZERO, 14 + 24 * pulse, 0, TAU, 24, Color(1, 1, 1, 0.4 * (1.0 - pulse)), 2.0)
				draw_set_transform(boff, 0.0, Vector2(k, k))
			"spotlight":
				pass   # real light: the pool above and the beam in _draw_spot_beams
			"amp":
				draw_rect(Rect2(c + Vector2(-30, -36), Vector2(60, 72)), Color("#1c1420"))
				draw_rect(Rect2(c + Vector2(-30, -36), Vector2(60, 72)), Color("#6a5a72"), false, 3.0)
				draw_circle(c + Vector2(0, -8), 16 + 2 * pulse, Color("#3a2e40"))
				draw_circle(c + Vector2(0, 22), 7, Color("#3a2e40"))
			"compost":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-44, 30), c + Vector2(-20, -14), c + Vector2(10, -20), c + Vector2(44, 30)]), Color("#4a3020"))
				for i in 3:
					draw_circle(c + Vector2(-18 + i * 18, -28 - 10 * fmod(t_phase + i * 0.3, 1.0)), 5, Color(1, 1, 1, 0.15))
			"hedge":
				for i in 7:
					draw_circle(c + Vector2(-36 + i * 12, 6 + (i % 2) * 8), 18, Color("#2f4a24").lerp(Color("#4f6b3a"), float(i % 3) / 2.0))
				for i in 9:
					var d := Vector2.from_angle(i * 0.7)
					draw_line(c + d * 24, c + d * 38, Color("#d8cbb8"), 2.0)
	_t(Vector2(r.get_center().x, r.position.y + 16), B.TILES[t].name.to_upper(), m.rocker, 11, Color(GOLD, 0.85), true)

## One raised soil bed: drop shadow, a darker front face with a lit rim, then the soil top.
## Nero 12:41: special squares are painted solid beds of their own (pond overflowing into the void,
## a raised grave block, thorns bursting up, a lit stage bed, an altar plinth), not flat stickers.
const BED_ART := {"pond": "pond", "hedge": "thorns", "spotlight": "spotlight", "altar": "altar"}
var bed_rise := {}   # when a thorn bed first showed up (they burst up out of the soil)
## Nero 20 Dec 15:17 "Broken vases sometimes show up too soon": the rules work the whole fight out
## before it plays, so a square's Pot of Shame exists from the first tick. Show it only once the plant
## standing there has actually fallen in the replay.
func _grave_shown(s: int, p: Vector2i) -> bool:
	if not R.side[s].graves.has(p) or not R.at(s, p).is_empty():
		return false
	if phase == "fight":
		for u in units.values():
			if int(u.side) == s and u.pos == p and not u.dead:
				return false
	return true

func _bed_key(s: int, p: Vector2i) -> String:
	if _grave_shown(s, p):
		return "grave"
	return BED_ART.get(R.tile(p), "")

func _bed_art(s: int, p: Vector2i) -> Texture2D:
	var key := _bed_key(s, p)
	return _tex("battle/field/bed_%s.png" % key) if key != "" else null

func _shared_sq(p: Vector2i) -> bool:
	return B.SHARED and p.y == 0
func _draw_bed(s: int, p: Vector2i, r: Rect2) -> void:
	if _shared_sq(p) and s == 1:
		return   # the shared row is one row of beds: drawn once, with yours
	if _shared_sq(p):
		_draw_bed_inner(s, p, r)
		# whose square it is: a glowing rim in the owner's colour (sky blue you, red the rival), gold when free
		var own := 0 if not R.at(0, p).is_empty() else (1 if not R.at(1, p).is_empty() else -1)
		var rc: Color = [YOU_COL, RIVAL_COL, Color(GOLD, 0.55)][own if own >= 0 else 2]
		draw_rect(r.grow(2.0), Color(rc, 0.9 if own >= 0 else 0.5), false, 4.0)
		return
	_draw_bed_inner(s, p, r)

func _draw_bed_inner(s: int, p: Vector2i, r: Rect2) -> void:
	if _beds():
		var bt := _tex("battle/field/bed_%s.png" % ("rival" if s == 1 else "empty"))
		var sx := r.size.x / BED_SOIL.size.x
		var sy := r.size.y / BED_SOIL.size.y
		var dst := Rect2(r.position - BED_SOIL.position * Vector2(sx, sy), Vector2(512.0 * sx, 420.0 * sy))
		draw_texture_rect(bt, Rect2(dst.position + Vector2(5, 9), dst.size), false, Color(0, 0, 0, 0.35))
		var sp := _bed_art(s, p)
		if sp == null:
			draw_texture_rect(bt, dst, false)
			return
		if _bed_key(s, p) == "thorns":
			draw_texture_rect(bt, dst, false)
			var key := "%d,%d,%d" % [s, p.x, p.y]
			var now := Time.get_ticks_msec() / 1000.0
			if not bed_rise.has(key):
				bed_rise[key] = now
			var rise := clampf((now - float(bed_rise[key])) / 0.7, 0.0, 1.0)
			rise = 1.0 - pow(1.0 - rise, 3.0)
			if m.reduce_motion:
				rise = 1.0
			# taller than a bed (brambles rise above the rim): anchored by the bottom
			var full_h := dst.size.y * sp.get_height() / 420.0
			var h := sp.get_height() * rise
			draw_texture_rect_region(sp, Rect2(dst.position.x, dst.end.y - full_h * rise, dst.size.x, full_h * rise), Rect2(0, 0, sp.get_width(), h))
			return
		var fh := dst.size.y * sp.get_height() / 420.0
		draw_texture_rect(sp, Rect2(dst.position.x, dst.end.y - fh, dst.size.x, fh), false)
		return
	var kk := r.size.x / (CELL - 6.0)
	var lip := LIP * kk
	draw_rect(Rect2(r.position + Vector2(4, 8), r.size + Vector2(0, lip)), Color(0, 0, 0, 0.45))
	var soil := _tex("battle/soil_%s.png" % ("rival" if s == 1 else "you"))
	var front := Rect2(r.position.x, r.end.y, r.size.x, lip)
	if soil != null:
		draw_texture_rect_region(soil, front, Rect2(0, soil.get_height() * 0.7, soil.get_width() * 0.5, soil.get_height() * 0.1), Color(0.42, 0.33, 0.36))
	else:
		draw_rect(front, Color("#3a2620"))
	draw_rect(Rect2(front.position, Vector2(front.size.x, 2)), Color(1, 0.85, 0.7, 0.18))
	draw_rect(Rect2(front.position.x, front.end.y - 3, front.size.x, 3), Color(0, 0, 0, 0.35))
	if soil != null:
		draw_texture_rect_region(soil, r, Rect2(Vector2((p.x * 37 + p.y * 61) % 3, (p.x * 13 + p.y * 29) % 3) * soil.get_width() / 6.0, Vector2(soil.get_width(), soil.get_height()) * 0.5), Color(1.06, 1.0, 1.0) if s == 0 else Color(0.95, 0.9, 0.92))
	else:
		draw_rect(r, Color("#6e4634") if s == 0 else Color("#5c3c3c"))
	# light from the top: a soft highlight on the far edge, a shade on the near edge of the top face
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color(1, 0.9, 0.8, 0.22))
	draw_rect(Rect2(r.position.x, r.end.y - 6, r.size.x, 6), Color(0, 0, 0, 0.18))
	draw_rect(r, Color(0, 0, 0, 0.5), false, 1.5)

## Nero 14:29 "colossus doesn't evolve to god": past Final a merge only adds a point, so say how far it is.
func _merge_label(c: Dictionary) -> String:
	var st := int(c.get("stage", 0))
	if st < 2 or st >= 5:
		return B.STAGES[st].to_upper() + "!"
	var gg: String = R.god_gate(0, c) if st == 4 else ""
	if gg != "" and int(c.get("pts", 0)) >= B.giant_need(c):
		return "GOD NEEDS " + gg
	return "%s %d/%d" % [B.STAGES[st + 1].to_upper(), int(c.get("pts", 0)), B.giant_need(c)]

## Nero 12:41 "spotlight should be actual light": a stage beam slanting down from above onto the
## square, in soft layers, with dust drifting through it and a slow flicker.
func _draw_spot_beams() -> void:
	for s in 2:
		for y in B.ROWS:
			for x in B.COLS:
				var p := Vector2i(x, y)
				if R.tile(p) != "spotlight":
					continue
				var r := _cell(s, p)
				var c := r.get_center() + Vector2(0, 4)
				var src := Vector2(c.x + 46.0 * (1 if x < B.COLS / 2 else -1), r.position.y - 150.0)
				var fl := 0.9 + 0.1 * sin(t_phase * 7.0 + x) * sin(t_phase * 3.1)
				for i in 5:
					var wb := r.size.x * (0.62 - i * 0.1)
					var wt := 6.0 + (4 - i) * 2.0
					var a := (0.05 + 0.03 * i) * fl
					draw_colored_polygon(PackedVector2Array([src + Vector2(-wt, 0), src + Vector2(wt, 0), c + Vector2(wb, 0), c + Vector2(-wb, 0)]), Color(1.0, 0.94, 0.72, a))
				draw_circle(src, 9.0, Color(1.0, 0.97, 0.85, 0.85 * fl))
				draw_circle(src, 16.0, Color(1.0, 0.94, 0.72, 0.25 * fl))
				for j in 7:
					var u := fmod(t_phase * 0.12 + j * 0.143, 1.0)
					var dp := src.lerp(c, u) + Vector2(sin(t_phase * 0.9 + j * 2.1) * r.size.x * 0.25 * u, 0)
					draw_circle(dp, 1.6, Color(1, 1, 0.9, 0.55 * sin(u * PI)))

## Merge points toward the next giant stage, as pips at the top of the square (Final, Titan, Colossus).
func _draw_merge_pips(r: Rect2, c: Dictionary, p := Vector2i(-1, -1), sd := 0) -> void:
	var st := int(c.get("stage", 0))
	# balance thread 14:46: a God needs the Altar for GOD_HOLD fights; say where it stands
	if st >= 5 and p.x >= 0 and c.get("sp2", "") == "" and not B.is_flower(str(c.get("sp", ""))):
		if R.on_altar(sd, p):
			_t(Vector2(r.get_center().x, r.position.y + 14), "OVERGOD %d/%d" % [int(c.get("god_fights", 0)), (3 if B.FIRST_TO_5 else B.GOD_HOLD)], m.rocker, 13, GOLD, true)
		else:
			_t(Vector2(r.get_center().x, r.position.y + 14), "NO ALTAR", m.rocker, 12, Color(BONE, 0.8), true)
		return
	if st < 2 or st >= 5 or c.get("sp2", "") != "" or c.get("hl", false) or B.is_flower(str(c.get("sp", ""))):
		return
	var need: int = B.giant_need(c)
	var have := int(c.get("pts", 0))
	var w := 14.0
	var x0 := r.get_center().x - (need * w + (need - 1) * 4.0) / 2.0
	for i in need:
		var q := Rect2(x0 + i * (w + 4.0), r.position.y + 4, w, 8)
		draw_rect(q, GOLD if i < have else Color(0.1, 0.05, 0.1, 0.75))
		draw_rect(q, Color(GOLD, 0.9), false, 1.5)
	if st == 4 and have >= need - 1:
		_t(Vector2(r.get_center().x, r.position.y + 28), "GOD NEXT", m.rocker, 13, GOLD, true)

static var BASE_BOOST := true
## Nero 16 Dec "New fern too big": per-species size on the board (wire_cel crops models to their
## alpha box, so the art desk's smaller canvas alone would not show)
static var SP_SCALE := {}   # 20 Dec: fern v5 is drawn at the normal size (was {"fern": 0.8} for v4)
var alpha_fracs := {}
## how much of a model's canvas its painting fills: Vector2(width, height) of the alpha box, 0..1 (cached)
func _alpha_frac(t: Texture2D) -> Vector2:
	var key := t.resource_path if t.resource_path != "" else str(t.get_rid())
	if alpha_fracs.has(key):
		return alpha_fracs[key]
	var v := Vector2.ONE
	var img := t.get_image()
	if img != null:
		if img.is_compressed():
			img.decompress()
		var ur := img.get_used_rect()
		if ur.size.x > 0 and img.get_width() > 0:
			v = Vector2(float(ur.size.x) / img.get_width(), float(ur.size.y) / img.get_height())
	alpha_fracs[key] = v
	return v

func _draw_plant(s: int, p: Vector2i, sp: String, sp2: String, stage: int, o: Vector2, fl: float, pop := 1.0, big := 1.0, rot := 0.0, sq := Vector2.ONE, alpha := 1.0) -> void:
	var r := _foot_rect(s, p)
	var wide := r.size.x > _cell(s, p).size.x * 1.4
	var t := _model(sp, sp2, stage)
	if pop <= 0.0:
		return
	var grow: float = [0.85, 0.74, 0.82, 1.0, 1.15, 1.3][stage] * (0.4 + 0.6 * pop)
	var bob := sin(t_phase * 2.2 + p.x * 1.3 + s) * 2.5
	# the 192 px models stand in the lower middle of their canvas; giants fill theirs
	# Nero 20 Dec "a God ... as still a 1-space plant": species with no painted giant ladder yet (the
	# B-Sides and Thorn plants) drew their Titan/Colossus/God at plain plant size; they now take the
	# giant's size with their Final art until the art desk paints quiet/tiers/<sp>_t3..t5
	var giant := stage >= 3 and sp2 == ""
	var bk: float = (_cell(s, p).size.x / (CELL - 6.0)) if FIELD_25D else 1.0
	# Nero 15:07 (first God): giants stay inside their own bed, a God only a little wider than it
	# Nero 23:41 "plants overlap": models 1.6 squares at most (was 1.95), drawn back to front
	var w: float = CELL * 1.6 * minf(grow, 0.92 * (0.4 + 0.6 * pop)) * big * bk
	if giant:
		w = CELL * [1.0, 1.0, 1.0, 1.02, 1.08, 1.14][stage] * (0.4 + 0.6 * pop) * big * bk
		if B.GIANT_FOOT and not _sd():
			# Nero 22:52 "should scale in dimension": a Titan 1.3 squares, Colossus and God fill their squares
			w = (CELL * 1.3 * bk) if not wide else r.size.x * (1.0 if stage == 4 else 1.08)
			w *= (0.4 + 0.6 * pop) * big
	# Nero 15 Dec 10:41 "some base plants are a little small to be properly recognised": seedlings and
	# buds whose painting fills little of its canvas are drawn up to 1.45x, so every base plant stands
	# at least ~2/3 (seedling) / ~4/5 (bud) of its box tall, never wider than 1.5 squares
	if not giant and t != null and stage <= 2 and BASE_BOOST:
		var fr2 := _alpha_frac(t)
		var want: float = [0.64, 0.74, 0.88][stage]
		var boost := clampf(want / maxf(0.2, fr2.y), 1.0, 1.6)   # 20 Dec "some sprites are small": cap 1.4 -> 1.6
		boost = minf(boost, maxf(1.0, CELL * 1.5 * bk / maxf(1.0, w * fr2.x)))
		w *= boost
	if not giant and stage >= 2:
		# 20 Dec: the fern's seedling and bud were already the smallest on the board; only its Final shrinks
		w *= float(SP_SCALE.get(sp, 1.0)) if sp2 == "" else 1.0
	var foot := Vector2(r.get_center().x, r.end.y - (14.0 if FIELD_25D else 8.0) * bk) + o + Vector2(0, bob)
	var rr := Rect2(foot - Vector2(w / 2, w * (0.98 if giant else 0.97)), Vector2(w, w))
	draw_set_transform(boff + (foot + Vector2(0, -2)) * k, 0.0, Vector2(k, k * 0.35))
	draw_circle(Vector2.ZERO, (r.size.x * 0.42) if wide else CELL * 0.32 * grow, Color(0, 0, 0, 0.35 * alpha))
	draw_set_transform(boff, 0.0, Vector2(k, k))
	if t != null:
		# rival plants face you: mirror around the foot (20 Dec fights: leans, squash and stretch pivot on the foot too)
		draw_set_transform(boff + foot * k, rot, Vector2((-k if s == 1 else k) * sq.x, k * sq.y))
		var plain := Color(1, 1, 1) if _owned(sp) else Color(0.62, 0.6, 0.68)
		# 15 Dec: keep the painting's aspect (cel tiers are not square): fit in the box, feet on the foot
		var ts := t.get_size()
		var tr := Rect2(rr.position - foot, rr.size)
		if ts.x > 0 and ts.y > 0 and absf(ts.x / ts.y - 1.0) > 0.02:
			var fk := minf(rr.size.x / ts.x, rr.size.y / ts.y)
			var d := ts * fk
			tr = Rect2(Vector2(-d.x / 2.0, tr.end.y - d.y), d)
		var tint := plain.lerp(Color(1, 0.5, 0.5), fl)
		tint.a = alpha
		draw_texture_rect(t, tr, false, tint)
		if fl > 0.55:
			# 20 Dec fights: a hit blinks the plant white for a frame or two
			draw_texture_rect(t, tr, false, Color(1, 1, 1, (fl - 0.55) * 1.6 * alpha))
		draw_set_transform(boff, 0.0, Vector2(k, k))
	else:
		draw_circle(foot + Vector2(0, -w * 0.4), w * 0.3, D.SPECIES[sp].petal)
	if sp2 != "":
		draw_arc(foot + Vector2(0, -w * 0.45), w * 0.5, 0, TAU, 30, Color(GOLD, 0.5), 2.0)

## Card face (Nero 12:22: nice, easy to understand). Art desk frames in assets/battle/cards_ui/
## (512x768: art 92,102-423,430; ribbon 70,435-445,498; text plate 80,530-435,665; gem 84,82 r30).
const SHORT := {"overgrow": "+1 STAGE", "ripen": "+2 MERGES", "baptise": "+7 HEALTH", "mosh": "SCAR, +4 HEALTH", "fuse": "FUSE 2",
	"anthem": "+3 ATK, ULT NOW", "seed_burst": "2 DAISIES", "weeds": "BLOCK SQUARE", "frost": "FREEZE 4", "uproot": "PULL UP",
	"reaper": "FLOWER OR SEEDLING", "black_hail": "SMALL ONES IN LANE",
	"deep_graft": "+1 STAGE", "crowning_night": "CROWN A GOD", "wall_of_death": "SWAP LANES", "circle_pit": "HIT TWICE",
	"harmony": "+1/+1 ALL", "grand_chorus": "+N/+N ALL", "spore_cloud": "POISON LANE", "rot_bloom": "HALVE POISONED",
	"last_call": "CLEAR 1 / ROUND", "standing_ovation": "FILL WITH DAISIES", "hollow_crown": "STEAL A PLANT",
	"xp_seed_vault": "FIND A PLANT", "xp_rain_barrel": "+3 WATER NEXT", "xp_sun_gap": "+1/+2 STAGES", "xp_compost_heap": "FLOWERS TO WATER",
	"xp_thousand_year_seed": "GOD IN ROUND 3", "xp_face_off": "+3/+3 WHILE FACED", "xp_crowd_surfer": "SLAM 5, COMES BACK", "xp_encore_riff": "SCAR, 2 IF NOT FIRST",
	"xp_merch_run": "DRAW 2, -2 WATER", "xp_stage_invasion": "SWAP WITH BIGGEST", "xp_setlist": "FIND NEW KIND", "xp_lullaby": "SLEEP 2 TICKS",
	"xp_verse": "SONG 1: +3 HP", "xp_chorus": "SONG 2: DAISY", "xp_bridge": "SONG 3: +3/+3", "xp_match_point": "x2 ON MATCH PT",
	"xp_hex_mirror": "POISON 2x ATTACK", "xp_second_pressing": "LAST CARD BACK", "xp_drought": "RIVAL -4 WATER", "xp_cuckoo_egg": "HATCHES FOR YOU",
	"xp_plague_clock": "POISON 3,6,9", "xp_ivy_creep": "CREEPS, POISONS",
	# card quality pass 21 Dec: the duel cards and leaders had no short line (stale ones above matched to the rules)
	"graft": "+1 STAGE, MERGE", "iron_bark": "HALF DAMAGE", "stage_dive": "SLAM AT START", "death_wall": "SCAR ALL",
	"choir_harmony": "+1/+1 PER KIND", "chorus_line": "SEEDLING COPY", "blight_spores": "3 LANES: LATE, NO ULT", "rot_patch": "ROT 3 LANES",
	"ld_doom": "+1 STAGE", "ld_pit": "SCAR, +3 HEALTH", "ld_epic": "DAISY + CHARGE", "ld_grim": "POISON A GROUP",
	# DEEP CUTS (21 Dec)
	"dc_late_bloom": "+1 STAGE NEXT", "dc_rootstock": "+HEALTH FOR GOOD", "dc_transplant": "SWAP ENDS, +1 STAGE", "dc_deep_well": "WATER = STRENGTH", "dc_heartroot": "UP AGAIN EVERY FIGHT", "dc_pilgrimage": "TO THE ALTAR", "dc_shove": "SHOVE BACK", "dc_headbang": "SCAR, +3 PER KNOCKOUT", "dc_pit_call": "DRAW PER CARD", "dc_trophy_belt": "SCAR PER KNOCKOUT", "dc_pit_opener": "ALL HIT, EVERY FIGHT", "dc_king_of_the_pit": "KING", "dc_reprise": "DAISIES ON POTS", "dc_last_note": "FALL = CHARGE", "dc_cover_version": "COPY ACROSS", "dc_backing_vocals": "FLOWERS x2", "dc_reunion_tour": "THE FALLEN RETURN", "dc_bad_review": "RIVAL DISCARDS", "dc_unplugged": "-2 ATTACK FOR GOOD", "dc_seed_of_rot": "POISON EVERY FIGHT", "dc_bootleg_tape": "COPY RIVAL CARD", "dc_drop_tuning": "ALL RIVALS SHRINK"}

## Spell art, with stand-ins until the art desk paints the leaders and Rot Patch (never lane-clash art).
const ART_STAND_IN := {"pt_root_bed": "overgrow", "pt_twin_bed": "ripen", "pt_deep_roots": "overgrow", "pt_mosh_floor": "mosh",
	"pt_spike_pit": "fuse", "pt_crowd_surf": "mosh", "pt_encore": "anthem", "pt_choir_loft": "seed_burst", "pt_sprout_bed": "seed_burst",
	"pt_creeping_rot": "weeds", "pt_lone_shadow": "frost", "pt_venom_well": "black_hail",
	"graft": "overgrow", "iron_bark": "baptise", "stage_dive": "mosh", "death_wall": "fuse",
	"choir_harmony": "anthem", "chorus_line": "seed_burst", "blight_spores": "weeds", "rot_patch": "weeds", "ld_doom": "overgrow", "ld_pit": "mosh", "ld_epic": "anthem", "ld_grim": "black_hail",
	"last_call": "reaper", "standing_ovation": "seed_burst", "hollow_crown": "uproot",
	# B-SIDES (16 Dec): stand-ins until the art desk paints battle/cards/xp_*.jpg
	"xp_seed_vault": "graft", "xp_rain_barrel": "baptise", "xp_sun_gap": "overgrow", "xp_compost_heap": "overgrow",
	"xp_thousand_year_seed": "overgrow", "xp_face_off": "mosh", "xp_crowd_surfer": "stage_dive", "xp_encore_riff": "mosh",
	"xp_merch_run": "fuse", "xp_stage_invasion": "uproot", "xp_setlist": "seed_burst", "xp_lullaby": "frost",
	"xp_verse": "anthem", "xp_chorus": "seed_burst", "xp_bridge": "choir_harmony", "xp_match_point": "anthem",
	"xp_hex_mirror": "blight_spores", "xp_second_pressing": "uproot", "xp_drought": "weeds", "xp_cuckoo_egg": "rot_patch",
	"xp_plague_clock": "black_hail", "xp_ivy_creep": "rot_patch",
	# DEEP CUTS (21 Dec): stand-ins until the art lane paints battle/cards/dc_*.jpg
	"dc_late_bloom": "overgrow", "dc_rootstock": "baptise", "dc_transplant": "graft", "dc_deep_well": "xp_rain_barrel", "dc_heartroot": "iron_bark", "dc_pilgrimage": "ripen", "dc_shove": "uproot", "dc_headbang": "mosh", "dc_pit_call": "xp_merch_run", "dc_trophy_belt": "xp_encore_riff", "dc_pit_opener": "stage_dive", "dc_king_of_the_pit": "last_call", "dc_reprise": "xp_chorus", "dc_last_note": "anthem", "dc_cover_version": "fuse", "dc_backing_vocals": "choir_harmony", "dc_reunion_tour": "standing_ovation", "dc_bad_review": "xp_drought", "dc_unplugged": "frost", "dc_seed_of_rot": "blight_spores", "dc_bootleg_tape": "xp_second_pressing", "dc_drop_tuning": "black_hail"}
func _spell_art(id: String) -> Texture2D:
	var t := _tex("battle/cards/%s.jpg" % id)
	if t == null and ART_STAND_IN.has(id):
		t = _tex("battle/cards/%s.jpg" % ART_STAND_IN[id])
	return t

func _frame_kind(id: String) -> String:
	var cd := B.card(id)
	if cd.get("headliner", false) or cd.has("leader"):
		return "god"
	if cd.has("species"):
		return "plant"
	if cd.get("env", false):
		return "god"
	if str(cd.get("target", "")).begins_with("foe"):
		return "blight"
	return "spell"

## Card look (Nero 11:13 "image is not clear, nor are stats"): "spine" = full-bleed painted art with
## cost, attack and health stacked down the left edge (they stay readable when the fan overlaps the
## cards), a band-coloured frame and the band crest or effect icon; "frame" = the 10 Dec framed card.
static var CARD_STYLE := "spine"
## Nero 15 Dec 00:15 "The bottom line is redundant and useless": no effect word on the card's bottom
## plaque; the art runs on through the plaque's window instead (the effect is read in the showcase).
static var CARD_PLAQUE := false
## frame v2 sockets: stat badge radius in card units (the socket ring is ~15 units)
static var SOCKET_R := 26.0
## Nero 15 Dec 06:47 "Make cards more readable: bigger names and number slots": the spine's numbers
## are drawn this much bigger than a plain badge's, and the name runs taller (condensed, not shrunk).
static var CARD_NUM_K := 1.3
static var CARD_NAME_PX := 27.0
## Nero 07:52 "They don't stick out enough. Maybe they shouldn't be inside the card?": SPINE_STYLE
## "in" = 0.18.27 (in the frame's sockets), "out" = big enamel gems and a name banner that stick out past
## the card's left edge, "plate" = inside, on bone-white plates with black numbers and letters.
static var SPINE_STYLE := "out"
func _sp_x() -> float:
	return 4.0 if SPINE_STYLE == "out" else 20.5
func _sp_r() -> float:
	return 31.0 if SPINE_STYLE == "out" else SOCKET_R
func _sp_y(i: int) -> float:
	if SPINE_STYLE == "out":
		return [58.0, 214.0, 282.0][i]
	return [65.5, 217.0, 276.0][i]
## one number on the spine, in the chosen style
func _spine_num(kind: String, c: Vector2, rr: float, val: String, ok: bool) -> void:
	match SPINE_STYLE:
		"out":
			# a black enamel disc with a gold rim under the painted badge, so it reads off any art
			draw_circle(c + Vector2(1.5, 3.0) * rr / 30.0, rr * 1.1, Color(0, 0, 0, 0.5))
			draw_circle(c, rr * 1.06, Color(0.05, 0.02, 0.04, 0.97))
			draw_arc(c, rr * 1.06, 0, TAU, 32, Color("#e8c15e") if ok else Color("#6d6066"), maxf(2.0, rr * 0.09))
			_stat_badge(kind, c, rr * 0.92, val, ok, 1.35)
		"plate":
			var en: Color = {"cost": Color("#3d7fd6"), "cost_dry": Color("#6d6066"), "atk": Color("#d9542c"), "hp": Color("#3f9a4a")}.get(kind, Color.WHITE)
			draw_circle(c + Vector2(1.5, 3.0) * rr / 30.0, rr * 1.02, Color(0, 0, 0, 0.5))
			draw_circle(c, rr, Color(0.06, 0.03, 0.05))
			draw_arc(c, rr * 0.9, 0, TAU, 32, en if ok else en.darkened(0.5), maxf(2.5, rr * 0.16))
			draw_circle(c, rr * 0.8, Color("#f4e8cc") if ok else Color("#b8ae9c"))
			var fs := int(rr * (1.3 if val.length() < 2 else 1.0))
			draw_string(m.metal, c + Vector2(-4000, fs * 0.36), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#140a08"))
		_:
			_stat_badge(kind, c, rr, val, ok, CARD_NUM_K)

func _draw_card(r: Rect2, id: String, on: bool) -> void:
	if CARD_STYLE == "spine":
		_draw_card_spine(r, id, on)
		return
	var cd := B.card(id)
	var ok: bool = int(cd.cost) <= R.side[0].water
	var fz := r.size.x / 512.0
	var fr := r
	var sx := fr.size.x / 512.0
	var sy := fr.size.y / 768.0
	var R2 := func(x0: float, y0: float, x1: float, y1: float) -> Rect2:
		return Rect2(fr.position + Vector2(x0 * sx, y0 * sy), Vector2((x1 - x0) * sx, (y1 - y0) * sy))
	var art: Texture2D = null
	if cd.has("species"):
		art = _art(cd.species, 0)
	else:
		art = _spell_art(id)
	var dim := Color(1, 1, 1) if ok else Color(0.45, 0.45, 0.5)
	if on:
		draw_rect(r.grow(6), Color(GOLD, 0.35))
	var aw: Rect2 = R2.call(92, 102, 423, 500)
	if art != null:
		draw_texture_rect(art, aw, false, dim)
	elif not _sd_face(aw, id, dim):
		draw_rect(aw, Color("#3c2a4a"))
	var frame := _tex("battle/cards_ui/card_frame_%s.png" % _frame_kind(id))
	if frame != null:
		draw_texture_rect(frame, fr, false, dim)
	else:
		draw_rect(r, GOLD if on else Color("#a99ab4"), false, 3.0)
	# name on the ribbon
	var nm: String = str(cd.name).replace("Sow ", "").to_upper()
	var small := r.size.x < 160.0
	var rb: Rect2 = R2.call(70, 435, 445, 498)
	if small:
		# hand-size cards: the ribbon is too thin to read, so the name sits on a dark band across the card
		rb = Rect2(r.position.x - 2, rb.position.y - 3, r.size.x + 4, 19)
		draw_rect(rb, Color(0.08, 0.03, 0.08, 0.9))
		draw_rect(rb, Color(GOLD, 0.6) if ok else Color(LILAC, 0.4), false, 1.5)
		_t(Vector2(rb.get_center().x, rb.get_center().y + 5), nm, m.rocker, maxi(11, _fit(nm, m.rocker, 15, rb.size.x - 4)), BONE if ok else Color(BONE, 0.55), true)
	else:
		_t(Vector2(rb.get_center().x, rb.get_center().y + rb.size.y * 0.22), nm, m.rocker, _fit(nm, m.rocker, int(rb.size.y * 0.55), rb.size.x - 10), Color("#2a1a1a"), true)
	# plate: stats for plants, the short effect for spells
	var tp: Rect2 = R2.call(80, 530, 435, 665)
	var line := ""
	if cd.has("species"):
		var u: Dictionary = B.base_stats(cd.species)   # lane clash: grey-box numbers
		var mk: float = B.MULT[1] if cd.get("headliner", false) else 1.0
		line = ("BUFFS" if B.is_flower(cd.species) else "%d HP  %d ATK" % [int(round(u.hp * mk)), int(round(u.atk * mk))])
	else:
		line = SHORT.get(id, "")
	if small:
		tp = Rect2(r.position.x + 3, rb.end.y + 3, r.size.x - 6, r.end.y - rb.end.y - 8)
		draw_rect(tp, Color(0.08, 0.03, 0.08, 0.75))
	var fs := _fit(line, m.rocker, int(tp.size.y * 0.34), tp.size.x - 8)
	if small:
		fs = maxi(12, _fit(line, m.rocker, 15, tp.size.x - 2))
	_t(Vector2(tp.get_center().x, tp.get_center().y + fs * 0.35), line, m.rocker, fs, (GOLD if small else BONE) if ok else Color(BONE, 0.5), true)
	if cd.has("species") and r.size.x < 300:
		var bcol: Color = TYPE_COL[D.SPECIES[cd.species].type]
		draw_circle(Vector2(aw.end.x - 40 * fz, aw.position.y + 40 * fz), 30 * fz, Color(bcol, 0.95))
		draw_arc(Vector2(aw.end.x - 40 * fz, aw.position.y + 40 * fz), 30 * fz, 0, TAU, 20, BONE, maxf(1.0, 4 * fz))
	# cost in the gem
	var gc: Vector2 = fr.position + Vector2(84 * sx, 82 * sy)
	if frame == null:
		draw_circle(gc, 30 * sx, Color("#2a5a9a"))
	_cost_gem_state(gc, 30 * sx, ok)
	_t(gc + Vector2(0, 30 * sx * 0.45), str(cd.cost), m.metal, int(maxf(16, 46 * sx)), BONE if ok else Color(BONE, 0.5), true)

## A hand tile (HAND_LAYOUT "tiles"): one colour field per kind, the plant's own model (or the
## effect icon) big in the middle, cost top-left, the name straight across the bottom, numbers beside it.
func _draw_hand_tile(r: Rect2, id: String, on: bool) -> void:
	var cd := B.card(id)
	var ok: bool = int(cd.cost) <= R.side[0].water and not _payoff_locked(id)
	var kind := _frame_kind(id)
	var bc := _card_col(id)
	var field: Color = {"plant": bc.darkened(0.25), "spell": Color("#5b3f8f"), "blight": Color("#8f2f3a"), "god": Color("#9a7420")}.get(kind, bc)
	if not ok:
		field = field.lerp(Color(0.2, 0.18, 0.22), 0.65)
	var sb := StyleBoxFlat.new()
	sb.bg_color = field
	sb.set_corner_radius_all(int(r.size.x * 0.1))
	sb.border_color = GOLD if on else Color("#1a0d16")
	sb.set_border_width_all(4 if on else 3)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 5
	draw_style_box(sb, r)
	# a soft light behind the subject, so every silhouette pops off its field
	var ctr := r.position + Vector2(r.size.x * 0.5, r.size.y * 0.44)
	for j in 6:
		draw_circle(ctr, r.size.x * (0.46 - j * 0.06), Color(1, 1, 1, 0.05 if ok else 0.02))
	var dim := Color(1, 1, 1) if ok else Color(0.55, 0.52, 0.58)
	var sub := Rect2(r.position + Vector2(r.size.x * 0.06, r.size.y * 0.08), Vector2(r.size.x * 0.88, r.size.y * 0.66))
	if cd.has("species"):
		var t := _model(str(cd.species), "", 2)
		if t != null:
			var ts := t.get_size()
			var sc := minf(sub.size.x / ts.x, sub.size.y / ts.y) * 1.25
			var ds := ts * sc
			draw_texture_rect(t, Rect2(Vector2(sub.get_center().x - ds.x / 2.0, sub.end.y - ds.y * 0.92), ds), false, dim)
	else:
		var ic := _tex("battle/cards_ui/%s.png" % EFFECT_ICON.get(id, "icon_bury" if kind == "blight" else "icon_charge"))
		if ic != null:
			var s2 := minf(sub.size.x, sub.size.y) * 0.86
			draw_texture_rect(ic, Rect2(sub.get_center() - Vector2(s2, s2) / 2.0, Vector2(s2, s2)), false, dim)
	# name band across the bottom, always horizontal
	var nb := Rect2(r.position.x + 4, r.end.y - r.size.y * 0.24, r.size.x - 8, r.size.y * 0.24 - 4)
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color(0.06, 0.03, 0.06, 0.92)
	nsb.set_corner_radius_all(int(r.size.x * 0.07))
	draw_style_box(nsb, nb)
	var nm: String = str(cd.name).replace("Sow ", "").to_upper()
	var fs := maxi(12, _fit(nm, m.rocker, int(nb.size.y * 0.42), nb.size.x - 8))
	_t(Vector2(nb.get_center().x, nb.position.y + fs + 2), nm, m.rocker, fs, (Color("#f1cd72") if ok else Color("#9c8a6a")), true)
	var sub_t := ""
	if cd.has("species"):
		var un: Dictionary = B.UNIT[cd.species]
		var mk: float = B.MULT[1] if cd.get("headliner", false) else 1.0
		sub_t = "BUFFS" if B.is_flower(cd.species) else "%d ATK  %d HP" % [int(round(un.atk * mk)), int(round(un.hp * mk))]
	else:
		sub_t = str(SHORT.get(id, "")).to_upper()
	var fs2 := maxi(10, _fit(sub_t, m.rocker, int(nb.size.y * 0.30), nb.size.x - 8))
	_t(Vector2(nb.get_center().x, nb.end.y - 6), sub_t, m.rocker, fs2, BONE if ok else Color(BONE, 0.5), true)
	_stat_badge("cost" if ok else "cost_dry", r.position + Vector2(r.size.x * 0.17, r.size.x * 0.17), r.size.x * 0.13, str(cd.cost), ok)

## The band a card belongs to ("" = none, e.g. patches): plants by species, then the deck pools, then
## leaders (ld_<band>), B-Sides cards (their own band) and cards found only in the long-game decks.
func _card_band(id: String) -> String:
	var cd := B.card(id)
	if cd.has("species"):
		return str(D.SPECIES[cd.species].type)
	var bd := DeckB.band_of(id)
	if bd != "":
		return bd
	if cd.has("leader"):
		return str(cd.leader)
	if str(cd.get("band", "")) != "":
		return str(cd.band)
	for b in B.LONG_DECKS:
		if id in B.LONG_DECKS[b]:
			return str(b)
	return ""

func _card_col(id: String) -> Color:
	var cd := B.card(id)
	if cd.has("species"):
		return TYPE_COL[D.SPECIES[cd.species].type]
	# Nero 15 Dec 00:09: one colour per band on every card, spells too
	var bd := _card_band(id)
	if bd != "":
		return TYPE_COL[bd]
	return Color("#ff6a6a") if _frame_kind(id) == "blight" else Color("#c9a6ff")

## Nero 00:24 "make rare frames, the animated version": a card wears the rarest frame you own for its
## plant. shiny / alt come from your pulls (save.pressings, Merch Stand variants), gold from the card's
## looks (Final or more from duel wins). Painted frames battle/cards_ui/frame_v2[_gold|_shiny|_alt].png
## (Nano Banana retouches of the GPT frame); without them the iron frame is tinted in code.
static var DEV_RARE := {}     # species -> "gold" | "shiny" | "alt", for stills
var rare_cache := {}
func _rare_of(sp: String) -> String:
	if DEV_RARE.has(sp):
		return str(DEV_RARE[sp])
	if rare_cache.is_empty():
		rare_cache["_"] = true
		var rank := {"shiny": 3, "alt": 2}
		for pr in m.save.get("pressings", []):
			var it: Dictionary = FeatT.item(str(pr.get("id", "")))
			var psp := str(it.get("species", it.get("unlock", "")))
			var v := str(pr.get("var", "common"))
			if psp != "" and rank.has(v) and int(rank[v]) > int(rank.get(str(rare_cache.get(psp, "")), 0)):
				rare_cache[psp] = v
	if rare_cache.has(sp):
		return str(rare_cache[sp])
	return "gold" if int(gtier.get(sp, 0)) >= 2 else ""

func _frame_tex(rare: String) -> Texture2D:
	var v2 := _tex("battle/cards_ui/frame_v2%s.png" % (("_" + rare) if rare != "" else ""))
	if v2 != null:
		return v2
	var v2b := _tex("battle/cards_ui/frame_v2.png")
	return v2b if v2b != null else _tex("battle/cards_ui/frame_iron.png")

func _draw_card_spine(r: Rect2, id: String, on: bool) -> void:
	var locked := _payoff_locked(id)
	var cd := B.card(id)
	var ok: bool = int(cd.cost) <= R.side[0].water and not locked
	var u := r.size.x / 226.0
	var bc := _card_col(id)
	var dim := Color(1, 1, 1) if ok else Color(0.5, 0.48, 0.55)
	if on:
		var gsb := StyleBoxFlat.new()
		gsb.bg_color = Color(0, 0, 0, 0)
		gsb.set_corner_radius_all(int(22 * u))
		gsb.shadow_color = Color(GOLD, 0.55)
		gsb.shadow_size = int(16 * u)
		draw_style_box(gsb, r)
	# the frame: band colour, dark inner line
	var sb := StyleBoxFlat.new()
	sb.bg_color = bc.darkened(0.55) if ok else Color(0.18, 0.15, 0.2)
	sb.set_corner_radius_all(int(20 * u))
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = int(6 * u)
	# the painted frame's top edge sits 14 px down (its gem socket stands above it)
	var rare := _rare_of(str(cd.species)) if cd.has("species") else ""
	# Nero 15 Dec 10:41 rarity by strength: Silver / Gold / Thorn own the frame's metal. A common card's
	# garden-tier "gold" look gives way (gold now means Gold rarity); alt and shiny pressings stay.
	var rk := DeckB.rarity(id)
	if rk != "":
		rare = rk
	elif rare == "gold":
		rare = ""
	var has_pf := _frame_tex(rare) != null
	draw_style_box(sb, Rect2(r.position + Vector2(2, 14) * u, r.size - Vector2(4, 16) * u) if has_pf else r)
	# the painted art, full bleed (the painterly card art, not the small plot model)
	var art: Texture2D = null
	if cd.has("species"):
		art = _tex("merch/cards/%s.jpg" % cd.species)
		if art == null:
			art = _art(cd.species, 0)
	else:
		art = _spell_art(id)
	var gt: int = int(gtier.get(str(cd.get("species", "")), 0)) if cd.has("species") else 0
	var cut: Texture2D = null
	if gt >= 5:
		for ext in ["png", "jpg"]:
			var g5 := _tex("quiet/tiers/%s_t5_cg.%s" % [cd.species, ext])
			if g5 != null:
				art = g5
				break
	elif gt >= 3:
		cut = _tex("quiet/tiers/%s_t%d.png" % [cd.species, gt])
	var ar := r.grow(-5.0 * u)
	var art_map: Array = []
	# Nero 11:42 "frames look bland": the art desk's painted iron frame (452x668 = 2x the card); the
	# art shows through its window, the spine and the name plaque are solid iron
	var pfr := _frame_tex(rare)
	var painted_rare := rare != "" and _tex("battle/cards_ui/frame_v2_%s.png" % rare) != null
	# 15 Dec 00:35 the art desk's frame v2 (Nano Banana retouch of frame_iron): no plaque, no inner line,
	# round sockets on the spine for water / attack / health and a crest socket on top
	var fv2 := pfr != null and pfr.resource_path.contains("frame_v2")
	if fv2:
		ar = Rect2(r.position + Vector2(38.0, 29.0) * u, Vector2(175.0, 291.0) * u)
	elif pfr != null:
		# Nero 00:30 "bottom of the card is still weird": no plaque, the art runs down to the slim edge
		ar = Rect2(r.position + Vector2(40.0, 25.0) * u, Vector2(182.0, 298.0 if not CARD_PLAQUE else 266.0) * u)
	if back_face:
		_back_plate(ar, bc)
	elif art != null:
		var ts := art.get_size()
		var want := ar.size.x / ar.size.y
		var src := Rect2(Vector2.ZERO, ts)
		if ts.x / ts.y > want:
			src = Rect2((ts.x - ts.y * want) / 2.0, 0, ts.y * want, ts.y)
		else:
			src = Rect2(0, 0, ts.x, ts.x / want)
		draw_texture_rect_region(art, ar, src, dim if cut == null else dim * Color(0.42, 0.36, 0.46))
		art_map = [art, ar, src, dim if cut == null else dim * Color(0.42, 0.36, 0.46)]
		if cut != null:
			# Titan / Colossus: the tier's own cut-out painting stands in front of the dimmed card art
			var cs2 := cut.get_size()
			var sc2 := minf(ar.size.x / cs2.x, ar.size.y / cs2.y) * 1.08
			var dsz := cs2 * sc2
			draw_texture_rect(cut, Rect2(Vector2(ar.get_center().x - dsz.x / 2.0, ar.end.y - dsz.y), dsz), false, dim)
		if gt >= 5 and ok:
			# God: a slow shine sweeps across the art
			var ph := fmod(t_phase * 0.45 + float(id.hash() % 100) / 100.0, 1.0) * 1.8 - 0.4
			var sx0 := ar.position.x + ar.size.x * ph
			var sw2 := ar.size.x * 0.22
			var pts := PackedVector2Array([Vector2(sx0, ar.position.y), Vector2(sx0 + sw2, ar.position.y), Vector2(sx0 + sw2 - ar.size.x * 0.3, ar.end.y), Vector2(sx0 - ar.size.x * 0.3, ar.end.y)])
			var clip := PackedVector2Array()
			for pt in pts:
				clip.append(Vector2(clampf(pt.x, ar.position.x, ar.end.x), pt.y))
			draw_colored_polygon(clip, Color(1.0, 0.95, 0.75, 0.16))
	elif not _sd_face(ar, id, dim):
		draw_rect(ar, Color("#3c2a4a"))
	# shade the bottom and the left spine so the numbers and the name always read
	var bh := ar.size.y * (0.18 if pfr != null else 0.30)
	draw_polygon(PackedVector2Array([Vector2(ar.position.x, ar.end.y - bh), Vector2(ar.end.x, ar.end.y - bh), ar.end, Vector2(ar.position.x, ar.end.y)]),
		PackedColorArray([Color(0.03, 0.01, 0.04, 0.0), Color(0.03, 0.01, 0.04, 0.0), Color(0.03, 0.01, 0.04, 0.9), Color(0.03, 0.01, 0.04, 0.9)]))
	var sw := 66.0 * u
	if pfr == null:
		draw_polygon(PackedVector2Array([ar.position, Vector2(ar.position.x + sw, ar.position.y), Vector2(ar.position.x + sw, ar.end.y), Vector2(ar.position.x, ar.end.y)]),
			PackedColorArray([Color(0.03, 0.01, 0.04, 0.55), Color(0.03, 0.01, 0.04, 0.0), Color(0.03, 0.01, 0.04, 0.0), Color(0.03, 0.01, 0.04, 0.55)]))
	if pfr != null:
		var fmod_c := Color(1, 1, 1) if ok else Color(0.6, 0.56, 0.62)
		if not painted_rare:
			if rare == "gold":
				fmod_c = fmod_c * Color("#ffd98a")
			elif rare == "alt":
				fmod_c = fmod_c * Color("#9a7fc0")
			elif rare == "shiny":
				fmod_c = fmod_c * Color("#e8f4ff")
		if gt >= 5 and ok:
			var gl2 := StyleBoxFlat.new()
			gl2.bg_color = Color(0, 0, 0, 0)
			gl2.set_corner_radius_all(int(20 * u))
			gl2.shadow_color = Color(GOLD, 0.45 + 0.3 * sin(t_phase * 3.0))
			gl2.shadow_size = int(14 * u)
			draw_style_box(gl2, r.grow(-2.0 * u))
		draw_texture_rect(pfr, r, false, fmod_c)
		if ok and rare != "":
			_rare_fx(r, u, rare, id)
		# Nero 00:32 "the double border effect is weird": no inlaid line inside the frame any more.
		# Nero 00:31: the band crest sits IN the frame's top socket (centre 123.5,16 units, hole r ~10.5)
		var sk_t := ""
		if cd.has("species"):
			sk_t = str(D.SPECIES[cd.species].type)
		else:
			sk_t = _card_band(id)
		var sk_tex: Texture2D = null
		if cd.get("headliner", false):
			sk_tex = _tex("battle/cards_ui/headliner_star.png")
		elif sk_t != "":
			sk_tex = _tex("battle/cards_ui/badge_%s.png" % sk_t)
		var gsk := r.position + (Vector2(122.75, 18.0) if fv2 else Vector2(123.5, 16.0)) * u
		var gsr := (12.0 if fv2 else 10.8) * u
		draw_circle(gsk, gsr, Color(0.05, 0.03, 0.05))
		if sk_tex != null:
			var sz := gsr * 1.95
			draw_texture_rect(sk_tex, Rect2(gsk - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), false, Color(1, 1, 1) if ok else Color(0.55, 0.55, 0.55))
		else:
			_pewter_cap(gsk, gsr * 0.92)   # bandless cards (patches): a capped socket, not an empty hole
		# set into the iron: a dark lip on top, a light catch on the bottom edge
		draw_arc(gsk, gsr, PI * 1.05, PI * 1.95, 14, Color(0, 0, 0, 0.7), maxf(1.0, 1.8 * u))
		draw_arc(gsk, gsr, PI * 0.15, PI * 0.85, 14, Color(1, 0.95, 0.9, 0.35), maxf(1.0, 1.2 * u))
	else:
		_draw_iron_frame(r, bc, ok, u)
	# left spine: cost, attack, health
	var gx := r.position.x + (_sp_x() if fv2 else 30.0 if pfr != null else 36.0) * u
	var pb := pfr != null
	var gc := Vector2(gx, r.position.y + (_sp_y(0) if fv2 else 38.0 if pb else 40.0) * u)
	if fv2:
		_spine_num("cost" if ok else "cost_dry", gc, _sp_r() * u, str(cd.cost), ok)
	else:
		_stat_badge("cost" if ok else "cost_dry", gc, (30.0 if pb else 34.0) * u, str(cd.cost), ok)
	var spine_bot := r.end.y - 126.0 * u
	var name_x := r.position.x + sw + (r.size.x - sw) / 2.0
	var eff := ""
	if cd.has("species"):
		var un: Dictionary = B.UNIT[cd.species]
		var mk: float = B.MULT[1] if cd.get("headliner", false) else 1.0
		if B.is_flower(cd.species):
			var fc := Vector2(gx, r.position.y + 217.0 * u) if fv2 else Vector2(gx, r.end.y - 56.0 * u)
			spine_bot = fc.y - 32.0 * u
			draw_circle(fc, 28.0 * u, Color("#2a6a3a"))
			draw_arc(fc, 28.0 * u, 0, TAU, 24, MINT, maxf(2.0, 3.0 * u))
			_tout(fc + Vector2(0, 8.0 * u), "BUFF", m.rocker, int(15 * u), MINT)
			if fv2:
				_socket_fill(Vector2(gx, r.position.y + 276.0 * u), (SOCKET_R - 3.0) * u, id)
		else:
			var hy := r.end.y - (42.0 if pb else 54.0) * u
			var ay := hy - (64.0 if pb else 78.0) * u
			var br := (28.0 if pb else 34.0) * u
			var sa := str(int(round(un.atk * mk)))
			var sh2 := str(int(round(un.hp * mk)))
			if STAT_ICONS_V2 and STAT_LAYOUT == "foot":
				# attack + health side by side on an iron plate over the art's bottom left
				var py := r.end.y - 66.0 * u
				var pl := Rect2(r.position.x + 6.0 * u, py - 30.0 * u, 120.0 * u, 60.0 * u)
				var psb := StyleBoxFlat.new()
				psb.bg_color = Color(0.09, 0.06, 0.08, 0.93)
				psb.border_color = Color("#8d8086")
				psb.set_border_width_all(maxi(1, int(2 * u)))
				psb.set_corner_radius_all(int(14 * u))
				draw_style_box(psb, pl)
				_stat_badge("atk", Vector2(pl.position.x + 32.0 * u, py), 24.0 * u, sa, ok)
				_stat_badge("hp", Vector2(pl.position.x + 89.0 * u, py), 24.0 * u, sh2, ok)
				spine_bot = pl.position.y - 6.0 * u
			elif STAT_ICONS_V2 and STAT_LAYOUT == "corners":
				var cy := r.end.y - 50.0 * u
				_stat_badge("atk", Vector2(gx, cy), 27.0 * u, sa, ok)
				_stat_badge("hp", Vector2(r.end.x - 30.0 * u, cy), 27.0 * u, sh2, ok)
				spine_bot = cy - 36.0 * u
			elif STAT_ICONS_V2 and fv2:
				# frame v2: attack and health sit in the spine's own sockets
				ay = r.position.y + _sp_y(1) * u
				hy = r.position.y + _sp_y(2) * u
				_spine_num("atk", Vector2(gx, ay), _sp_r() * u, sa, ok)
				_spine_num("hp", Vector2(gx, hy), _sp_r() * u, sh2, ok)
				spine_bot = ay - (_sp_r() + 3.0) * u
			elif STAT_ICONS_V2:
				# the spine, evenly spaced: cost at the top, attack and health at the bottom, same size
				hy = r.end.y - 46.0 * u
				ay = hy - 70.0 * u
				_stat_badge("atk", Vector2(gx, ay), 27.0 * u, sa, ok)
				_stat_badge("hp", Vector2(gx, hy), 27.0 * u, sh2, ok)
				spine_bot = ay - 38.0 * u
			else:
				_stat_badge("atk", Vector2(gx, ay), br, sa, ok)
				_stat_badge("hp", Vector2(gx, hy), br, sh2, ok)
				spine_bot = ay - br * 1.15
		var abn: String = ab_name(str(un.get("ab", ""))) if str(un.get("ab", "")) != "" else ""
		if abn == "":
			abn = str(B.REACH_NAME.get(B.reach(cd.species), ""))
		eff = abn
		var crest := _tex("battle/cards_ui/badge_%s.png" % D.SPECIES[cd.species].type)
		if cd.get("headliner", false):
			crest = _tex("battle/cards_ui/headliner_star.png")
		if crest != null and pfr == null:
			var cc := Vector2(r.end.x - 34.0 * u, r.position.y + 34.0 * u)
			draw_circle(cc, 26.0 * u, Color(0.08, 0.04, 0.08, 0.9))
			draw_texture_rect(crest, Rect2(cc - Vector2(22, 22) * u, Vector2(44, 44) * u), false)
			draw_arc(cc, 26.0 * u, 0, TAU, 24, bc, maxf(1.5, 3.0 * u))
	else:
		eff = str(SHORT.get(id, "")).to_upper()
		if true:
			var ic := _tex("battle/cards_ui/%s.png" % EFFECT_ICON.get(id, "icon_bury" if _frame_kind(id) == "blight" else "icon_charge"))
			if ic != null:
				# on the spine, so a covered spell still says what it does
				var cc2 := Vector2(gx, r.end.y - 92.0 * u)
				if fv2:
					# in the attack socket, no ring of our own: the frame's socket rims it
					cc2 = Vector2(gx, r.position.y + 217.0 * u)
					spine_bot = cc2.y - (SOCKET_R + 3.0) * u
					draw_circle(cc2, 14.0 * u, Color(0.06, 0.03, 0.06, 0.95))
					draw_texture_rect(ic, Rect2(cc2 - Vector2(17, 17) * u, Vector2(34, 34) * u), false)
					# spec 7: the empty health socket gets a domed pewter cap, so it reads as made on purpose
					_socket_fill(Vector2(gx, r.position.y + 276.0 * u), (SOCKET_R - 3.0) * u, id)
				else:
					draw_circle(cc2, 30.0 * u, Color(0.08, 0.04, 0.08, 0.92))
					draw_texture_rect(ic, Rect2(cc2 - Vector2(25, 25) * u, Vector2(50, 50) * u), false)
					draw_arc(cc2, 30.0 * u, 0, TAU, 24, bc, maxf(1.5, 3.0 * u))
	var nm: String = str(cd.name).replace("Sow ", "").to_upper()
	if SPINE_SHORT and SPINE_NAME.has(id) and not back_face:
		nm = str(SPINE_NAME[id])   # card quality pass 21 Dec: long names squeezed tiny on the spine
	# name plate: an iron bar with band enamel under the name
	var np := Rect2(r.position.x + sw - 2.0 * u, r.end.y - 40.0 * u, r.size.x - sw - 10.0 * u, 30.0 * u)
	if pfr != null:
		np = Rect2()
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color(bc.darkened(0.72), 0.9)
	nsb.border_color = Color("#6d6066")
	nsb.set_border_width_all(maxi(1, int(2 * u)))
	nsb.set_corner_radius_all(int(7 * u))
	if np.size.x > 0.0:
		draw_style_box(nsb, np)
		draw_line(np.position + Vector2(8, 3) * u, Vector2(np.end.x - 8 * u, np.position.y + 3 * u), Color(bc, 0.6), maxf(1.0, 1.5 * u))
	# Nero 12:38: the name sits ON the left iron frame as raised metal letters, inside the spine,
	# never overflowing (shrinks, then shortens), so an overlapped hand card still says what it is
	var top := r.position.y + (_sp_y(0) + _sp_r() + 3.0 if fv2 else 72.0 if pb else 80.0) * u
	var avail := spine_bot - top
	if avail > 30.0 * u:
		var sfs := _fit(nm, m.rocker, int(maxf(13.0, 20.0 * u)), avail)
		var cx := 1.0
		if fv2:
			# tall letters, squeezed along the spine rather than shrunk (down to 55% wide)
			sfs = int(maxf(15.0, CARD_NAME_PX * (1.22 if SPINE_STYLE == "out" else 1.0) * u))
			var w0: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
			if w0 * 0.55 > avail:
				sfs = _fit(nm, m.rocker, sfs, avail / 0.55)
				w0 = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
			cx = minf(1.0, avail / maxf(1.0, w0))
		var snm := nm
		while snm.length() > 3 and m.rocker.get_string_size(snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x * cx > avail + 0.5:   # +0.5: cx = avail / w0 rounds a hair over and cut "HEX MIRR."
			snm = snm.substr(0, snm.length() - 2) + "."
		var tw: float = m.rocker.get_string_size(snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x * cx
		var sx := r.position.x + (_sp_x() * u + sfs * 0.34 if fv2 else (22.0 if pb else 18.0) * u + sfs * 0.36)
		var sy := spine_bot - (avail - tw) / 2.0
		var base := card_xf if card_xf_on else Transform2D(0.0, Vector2(k, k), 0.0, boff)
		draw_set_transform_matrix(base * Transform2D(-PI / 2.0, Vector2(cx, 1.0), 0.0, Vector2(sx, sy)))
		# Nero 12:51 "left side name" unclear: a dark engraved channel under gilded letters
		var ch := Rect2(-5.0 / cx, -sfs - 1, (tw + 10.0) / cx, sfs + 8)
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.06, 0.03, 0.05, 0.88)
		csb.border_color = Color("#8d8086", 0.7)
		csb.set_border_width_all(1)
		csb.set_corner_radius_all(4)
		if fv2 and SPINE_STYLE == "out":
			ch = ch.grow_individual(3.0 / cx, 3.0, 3.0 / cx, 2.0)
			csb.bg_color = Color(0.04, 0.02, 0.03, 0.97)
			csb.border_color = Color("#e8c15e") if ok else Color("#6d6066")
			csb.set_border_width_all(2)
			csb.shadow_color = Color(0, 0, 0, 0.5)
			csb.shadow_size = 4
		elif fv2 and SPINE_STYLE == "plate":
			ch = ch.grow_individual(2.0 / cx, 2.0, 2.0 / cx, 1.0)
			csb.bg_color = Color("#f4e8cc") if ok else Color("#b8ae9c")
			csb.border_color = Color(0.06, 0.03, 0.05)
			csb.set_border_width_all(2)
		draw_style_box(csb, ch)
		if fv2 and SPINE_STYLE == "plate":
			draw_string(m.rocker, Vector2(0, 0), snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color("#140a08"))
		else:
			draw_string_outline(m.rocker, Vector2(0.8, 1.6), snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, 3, Color(0.03, 0.01, 0.02, 0.9))
			draw_string(m.rocker, Vector2(0, 1.0), snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color("#7a4f1a") if ok else Color("#4e4030"))
			draw_string(m.rocker, Vector2(0, 0), snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color("#f1cd72") if ok else Color("#9c8a6a"))
			draw_string(m.rocker, Vector2(0, -0.6), snm, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color("#fff1c4", 0.35))
		draw_set_transform_matrix(base)
	# Nero 12:48: the name on the iron plaque is gilded relief in the metal font, not white text
	# Nero 12:50: the name lives on the spine only; the bottom plaque says what the card DOES
	var gx2 := r.position.x + 134.0 * u if pb else name_x
	var gw := 158.0 * u if pb else r.size.x - sw - 14.0 * u
	var plq := eff if eff != "" else nm
	if CARD_PLAQUE or pfr == null:
		_gild(Vector2(gx2, r.end.y - 17.0 * u), plq, m.metal, _fit(plq, m.metal, int(22 * u), gw), ok)
	elif false and not art_map.is_empty():
		# the plaque becomes a second window on the art: the painting continues below the frame's bar
		var a_ar: Rect2 = art_map[1]
		var a_src: Rect2 = art_map[2]
		var pw := Rect2(r.position + Vector2(45.0, 286.5) * u, Vector2(161.0, 27.0) * u)
		var sy := a_src.size.y / a_ar.size.y
		var sxx := a_src.size.x / a_ar.size.x
		var ps := Rect2(a_src.position + (pw.position - a_ar.position) * Vector2(sxx, sy), pw.size * Vector2(sxx, sy))
		var tsz: Vector2 = art_map[0].get_size()
		if ps.end.y > tsz.y:
			ps.position.y = maxf(0.0, tsz.y - ps.size.y)
		draw_texture_rect_region(art_map[0], pw, ps, art_map[3])
		draw_rect(pw, Color(0.05, 0.02, 0.05, 0.85), false, maxf(1.0, 1.6 * u))
	if locked:
		_draw_lock(r.position + Vector2(192.0, 250.0) * u, 16.0 * u)

## Nero 15 Dec 00:08 "Why do we have a shield for attack?": attack is a THORN BURST (ember spikes,
## it hurts), health is a LEAF (green, it lives). Different shape AND colour, so the two never mix
## up at hand size. Drawn in code until the painted stat_{atk,hp}.png land (Nero 00:17 "well insert all symbols", like the drop).
static var STAT_ICONS_V2 := true
## Where the numbers sit (options shown to Nero 15 Dec): "spine" = cost, attack, health down the
## left edge, evenly spaced; "foot" = attack + health side by side on a plate at the bottom left;
## "corners" = cost top left, attack bottom left, health bottom right.
static var STAT_LAYOUT := "spine"

func _stat_icon2(kind: String, c: Vector2, rr: float, val: String, ok: bool, fk := 1.0) -> void:
	# Nero 00:17: paint them set into the frame like the water drop (battle/cards_ui/stat_{atk,hp}.png)
	var ptex := _tex("battle/cards_ui/stat_%s.png" % kind)
	var dark := Color(0.06, 0.02, 0.05, 0.95)
	if ptex != null:
		draw_texture_rect(ptex, Rect2(c - Vector2(rr, rr) * 1.25, Vector2(rr, rr) * 2.5), false, Color(1, 1, 1) if ok else Color(0.6, 0.58, 0.62))
	elif kind == "atk":
		# a burst of thorns: 9 long spikes, ember enamel, black iron edge
		var pts := PackedVector2Array()
		var n := 9
		for i in n * 2:
			var a := -PI / 2.0 + PI * i / n
			pts.append(c + Vector2.from_angle(a) * rr * (1.22 if i % 2 == 0 else 0.74))
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(1.5, 3) * rr / 30.0)
		draw_colored_polygon(sh, Color(0, 0, 0, 0.5))
		draw_colored_polygon(pts, dark)
		var inner := PackedVector2Array()
		for q in pts:
			inner.append(c + (q - c) * 0.84)
		var ember := Color("#e0542a") if ok else Color("#6a4a44")
		draw_colored_polygon(inner, ember)
		draw_circle(c, rr * 0.66, ember.darkened(0.25))
		draw_circle(c + Vector2(-rr * 0.2, -rr * 0.24), rr * 0.18, Color(1, 0.9, 0.7, 0.25))
	else:
		# a leaf: pointed at both ends, tilted, with a midrib and veins
		var pts := PackedVector2Array()
		var n := 32
		var rot := -0.5
		for i in n:
			var t := TAU * i / n
			var x := sin(t) * rr * 0.92 * pow(absf(cos(t)) * 0.0 + 1.0, 1.0)
			var y := -cos(t) * rr * 1.28
			x *= pow(absf(sin(t)), 0.35)
			pts.append(c + Vector2(x, y).rotated(rot))
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(1.5, 3) * rr / 30.0)
		draw_colored_polygon(sh, Color(0, 0, 0, 0.5))
		draw_colored_polygon(pts, dark)
		var inner := PackedVector2Array()
		for q in pts:
			inner.append(c + (q - c) * 0.86)
		var green := Color("#3f9a4a") if ok else Color("#4a5a4c")
		draw_colored_polygon(inner, green)
		var a0 := c + Vector2(0, rr * 1.05).rotated(rot)
		var a1 := c + Vector2(0, -rr * 1.05).rotated(rot)
		draw_line(a0, a1, Color(green.darkened(0.45), 0.8), maxf(1.0, rr * 0.07))
		draw_line(a0, a0 + Vector2(0, rr * 0.35).rotated(rot), dark, maxf(1.5, rr * 0.12))
		draw_circle(c + Vector2(-rr * 0.25, -rr * 0.4).rotated(rot), rr * 0.16, Color(0.9, 1, 0.8, 0.22))
	var fs := int(rr * (1.25 if val.length() < 2 else 1.0) * fk)
	var p := c + Vector2(0, fs * 0.36)
	draw_string_outline(m.metal, p - Vector2(4000, 0), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(4, int(fs * 0.3)), Color(0.04, 0.01, 0.03, 0.97))
	draw_string(m.metal, p - Vector2(4000, 0), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#fff4e2") if ok else Color(0.7, 0.66, 0.68))

## The rare frames move (Nero 00:24 "the animated version"): gold = a glint running round the frame and
## twinkling sparks; shiny = a rainbow sheen sliding across; alt = the enamel inlay breathing.
func _rare_fx(r: Rect2, u: float, rare: String, id: String) -> void:
	var ph := t_phase + float(absi(id.hash()) % 100) / 37.0
	var win := Rect2(r.position + Vector2(41.0, 26.0) * u, Vector2(179.0, 263.0) * u)
	match rare:
		"gold":
			var per := 2.0 * (r.size.x + r.size.y)
			var d := fmod(ph * 160.0 * u, per)
			var q := r.position
			if d < r.size.x:
				q += Vector2(d, 0)
			elif d < r.size.x + r.size.y:
				q += Vector2(r.size.x, d - r.size.x)
			elif d < 2.0 * r.size.x + r.size.y:
				q += Vector2(r.size.x - (d - r.size.x - r.size.y), r.size.y)
			else:
				q += Vector2(0, r.size.y - (d - 2.0 * r.size.x - r.size.y))
			q = q.lerp(r.get_center(), 0.02)
			for k2 in 4:
				draw_circle(q, (9.0 - k2 * 2.0) * u, Color(1.0, 0.9, 0.55, 0.12 + 0.12 * k2))
			for k2 in 3:
				var sp: Vector2 = [r.position + Vector2(20, 18) * u, Vector2(r.end.x - 16 * u, r.position.y + 60 * u), Vector2(r.end.x - 20 * u, r.end.y - 22 * u)][k2]
				var tw := maxf(0.0, sin(ph * 2.3 + k2 * 2.1))
				if tw > 0.2:
					var L := 9.0 * u * tw
					draw_line(sp - Vector2(L, 0), sp + Vector2(L, 0), Color(1, 0.95, 0.7, 0.9 * tw), maxf(1.0, 1.6 * u))
					draw_line(sp - Vector2(0, L), sp + Vector2(0, L), Color(1, 0.95, 0.7, 0.9 * tw), maxf(1.0, 1.6 * u))
		"shiny":
			var sw := r.size.x * 0.32
			var x0 := r.position.x + fmod(ph * 90.0 * u, r.size.x + sw * 2.0) - sw
			var sk := r.size.y * 0.3
			for k2 in 3:
				var xa := x0 + k2 * sw / 3.0
				var pts := PackedVector2Array([Vector2(xa, r.position.y), Vector2(xa + sw / 3.0, r.position.y), Vector2(xa + sw / 3.0 - sk, r.end.y), Vector2(xa - sk, r.end.y)])
				for i in pts.size():
					pts[i].x = clampf(pts[i].x, r.position.x + 4 * u, r.end.x - 4 * u)
				if pts[1].x - pts[0].x > 0.5 or pts[2].x - pts[3].x > 0.5:
					draw_colored_polygon(pts, Color(Color.from_hsv(fmod(ph * 0.15 + k2 * 0.18, 1.0), 0.5, 1.0), 0.12))
		"alt":
			var a := 0.35 + 0.35 * sin(ph * 2.0)
			draw_rect(win.grow(-1.5 * u), Color(0.75, 0.4, 1.0, a), false, maxf(1.5, 3.0 * u))
			draw_rect(win.grow(1.5 * u), Color(0.95, 0.5, 0.3, a * 0.6), false, maxf(1.0, 1.5 * u))

## A small padlock: a payoff whose combo pieces aren't played yet.
func _draw_lock(c: Vector2, h: float) -> void:
	draw_circle(c, h * 1.6, Color(0.05, 0.02, 0.06, 0.85))
	draw_arc(c + Vector2(0, -h * 0.25), h * 0.55, PI, TAU, 12, GOLD, maxf(1.5, h * 0.22))
	draw_rect(Rect2(c + Vector2(-h * 0.8, -h * 0.25), Vector2(h * 1.6, h * 1.2)), GOLD)
	draw_circle(c + Vector2(0, h * 0.3), h * 0.2, Color(0.05, 0.02, 0.06))

## Nero 11:42 "the frames look bland": a forged-iron frame, bevelled, with the band colour as an
## inlaid line, thorn brackets on the corners and a small band gem on the top edge.
const IRON_D := Color("#241c21")
const IRON_M := Color("#4a3f45")
const IRON_L := Color("#a3949b")
func _draw_iron_frame(r: Rect2, bc: Color, ok: bool, u: float) -> void:
	var band := bc if ok else Color(bc.darkened(0.45), 0.85)
	var th := 9.0 * u
	var rad := int(20 * u)
	# iron body
	var ib := StyleBoxFlat.new()
	ib.bg_color = Color(0, 0, 0, 0)
	ib.border_color = IRON_M
	ib.set_border_width_all(maxi(3, int(th)))
	ib.set_corner_radius_all(rad)
	draw_style_box(ib, r)
	# bevel: light outer top-left edge, dark inner edge
	var hi := StyleBoxFlat.new()
	hi.bg_color = Color(0, 0, 0, 0)
	hi.border_color = Color(IRON_L, 0.8)
	hi.set_border_width_all(maxi(1, int(1.6 * u)))
	hi.set_corner_radius_all(rad)
	draw_style_box(hi, r)
	var dk := StyleBoxFlat.new()
	dk.bg_color = Color(0, 0, 0, 0)
	dk.border_color = IRON_D
	dk.set_border_width_all(maxi(1, int(2.0 * u)))
	dk.set_corner_radius_all(maxi(2, rad - int(th)))
	draw_style_box(dk, r.grow(-th + 1.0 * u))
	# inlaid band line with a soft glow
	var gl := StyleBoxFlat.new()
	gl.bg_color = Color(0, 0, 0, 0)
	gl.border_color = Color(band, 0.35)
	gl.set_border_width_all(maxi(2, int(5 * u)))
	gl.set_corner_radius_all(maxi(2, rad - int(4 * u)))
	draw_style_box(gl, r.grow(-3.5 * u))
	var bl := StyleBoxFlat.new()
	bl.bg_color = Color(0, 0, 0, 0)
	bl.border_color = band
	bl.set_border_width_all(maxi(1, int(2.2 * u)))
	bl.set_corner_radius_all(maxi(2, rad - int(4 * u)))
	draw_style_box(bl, r.grow(-4.5 * u))
	# thorn brackets on the four corners
	var corners := [[r.position, Vector2(1, 1)], [Vector2(r.end.x, r.position.y), Vector2(-1, 1)], [Vector2(r.position.x, r.end.y), Vector2(1, -1)], [r.end, Vector2(-1, -1)]]
	for cc in corners:
		var o: Vector2 = cc[0]
		var d: Vector2 = cc[1]
		var L := 30.0 * u
		var w := 7.0 * u
		var arm1 := PackedVector2Array([o + Vector2(4, 4) * d * u, o + Vector2(L, 4 * u) * d, o + Vector2(L - w, 4 * u + w) * d, o + Vector2(4 * u + w, 4 * u + w) * d])
		var arm2 := PackedVector2Array([o + Vector2(4, 4) * d * u, o + Vector2(4 * u + w, 4 * u + w) * d, o + Vector2(4 * u + w, L - w) * d, o + Vector2(4 * u, L) * d])
		draw_colored_polygon(arm1, IRON_D)
		draw_colored_polygon(arm2, IRON_D)
		# the thorn, pointing into the card
		var tb := o + Vector2(4 * u + w, 4 * u + w) * d
		draw_colored_polygon(PackedVector2Array([tb + Vector2(0, 5 * u) * d, tb + Vector2(13, 13) * d * u, tb + Vector2(5 * u, 0) * d]), IRON_D)
		draw_polyline(PackedVector2Array([o + Vector2(L, 4 * u) * d, o + Vector2(4, 4) * d * u, o + Vector2(4 * u, L) * d]), IRON_L, maxf(1.0, 1.4 * u))
		draw_circle(o + Vector2(11, 11) * d * u, 3.2 * u, band)
		draw_circle(o + Vector2(11, 11) * d * u - Vector2(1, 1) * u, 1.2 * u, Color(1, 1, 1, 0.6))
	# a small band gem on the top edge, set in an iron diamond
	var gcx := r.position.x + r.size.x * 0.62
	var gp := Vector2(gcx, r.position.y + 4.5 * u)
	var dm := 11.0 * u
	draw_colored_polygon(PackedVector2Array([gp + Vector2(0, -dm), gp + Vector2(dm * 1.6, 0), gp + Vector2(0, dm), gp + Vector2(-dm * 1.6, 0)]), IRON_D)
	draw_colored_polygon(PackedVector2Array([gp + Vector2(0, -dm * 0.55), gp + Vector2(dm * 0.9, 0), gp + Vector2(0, dm * 0.55), gp + Vector2(-dm * 0.9, 0)]), band)
	draw_circle(gp + Vector2(-2, -2) * u, 1.6 * u, Color(1, 1, 1, 0.7))

## Stat badges in the game's forged-iron style: painted art from the art desk when it exists
## (battle/cards_ui/badge_<kind>.png, empty centre), else iron drawn in code: a riveted iron rim with
## thorn spurs around an enamel centre (water drop for cost, spiked crest for attack, thorned heart for
## health). The number is gilded metal lettering.
const BADGE_ENAMEL := {"cost": Color("#1f5fae"), "cost_dry": Color("#3a3340"), "atk": Color("#8e1f18"), "hp": Color("#9c1838")}
func _stat_badge(kind: String, c: Vector2, rr: float, val: String, ok: bool, fk := 1.0) -> void:
	if STAT_ICONS_V2 and kind in ["atk", "hp"]:
		_stat_icon2(kind, c, rr, val, ok, fk)
		return
	var tex := _tex("battle/cards_ui/badge_%s.png" % kind)
	var iron := Color("#3b3438")
	var rim := Color("#8d8086")
	var en: Color = BADGE_ENAMEL[kind]
	if tex != null:
		draw_texture_rect(tex, Rect2(c - Vector2(rr, rr) * 1.25, Vector2(rr, rr) * 2.5), false)
	else:
		var pts := PackedVector2Array()
		var n := 28
		for i in n:
			var a := -PI / 2.0 + TAU * i / n
			var k := 1.0
			match kind:
				"cost", "cost_dry":
					# a drop: pointed top
					var t := absf(wrapf(a + PI / 2.0, -PI, PI)) / PI
					k = 1.0 + 0.55 * pow(1.0 - t, 4.0)
				"atk":
					# a crest: flat top shoulders, pointed bottom
					# a spiked iron star: four blades
					k = 1.0 + 0.42 * pow(absf(cos(2.0 * a)), 6.0)
				"hp":
					# a heart: two lobes up, point down
					var t3 := absf(wrapf(a - PI / 2.0, -PI, PI)) / PI
					k = 1.0 + 0.3 * pow(1.0 - t3, 3.0) - 0.18 * pow(1.0 - absf(wrapf(a + PI / 2.0, -PI, PI)) / PI, 6.0)
			pts.append(c + Vector2.from_angle(a) * rr * k * (0.95 if kind != "cost" else 0.9))
		# thorn spurs on the iron
		for i in 6:
			var a2 := -PI / 2.0 + TAU * (i + 0.5) / 6.0
			var b := c + Vector2.from_angle(a2) * rr * 0.92
			var tip := c + Vector2.from_angle(a2 + 0.12) * rr * 1.22
			draw_colored_polygon(PackedVector2Array([b + Vector2.from_angle(a2 + PI / 2.0) * rr * 0.1, tip, b - Vector2.from_angle(a2 + PI / 2.0) * rr * 0.1]), Color("#2a2427"))
		var shadow := PackedVector2Array()
		for q in pts:
			shadow.append(q + Vector2(2, 4) * rr / 34.0)
		draw_colored_polygon(shadow, Color(0, 0, 0, 0.55))
		draw_colored_polygon(pts, iron)
		var ring := pts.duplicate()
		ring.append(pts[0])
		draw_polyline(ring, rim, maxf(1.5, rr * 0.08))
		var inner := PackedVector2Array()
		for q in pts:
			inner.append(c + (q - c) * 0.74)
		draw_colored_polygon(inner, en if ok or kind == "cost_dry" else en.darkened(0.4))
		draw_circle(c + Vector2(-rr * 0.22, -rr * 0.26), rr * 0.16, Color(1, 1, 1, 0.28))
		var ir := inner.duplicate()
		ir.append(inner[0])
		draw_polyline(ir, Color(0, 0, 0, 0.6), maxf(1.0, rr * 0.05))
		for i in 4:
			var rv := c + Vector2.from_angle(PI / 4.0 + i * PI / 2.0) * rr * 0.86
			draw_circle(rv, rr * 0.07, Color("#c9bcc2"))
			draw_circle(rv + Vector2(-0.3, -0.3) * rr * 0.03, rr * 0.03, Color(1, 1, 1, 0.7))
		if kind == "cost_dry":
			var cr := PackedVector2Array([c + Vector2(-0.1, -0.6) * rr, c + Vector2(0.06, -0.2) * rr, c + Vector2(-0.08, 0.1) * rr, c + Vector2(0.14, 0.5) * rr])
			draw_polyline(cr, Color(0.85, 0.78, 0.7, 0.8), maxf(1.0, rr * 0.06))
	# gilded number: dark outline, warm gold fill, a light top edge
	var fs := int(rr * (1.3 if val.length() < 2 else 1.05) * fk)
	var p := c + Vector2(0, fs * 0.36)
	if tex != null and kind.begins_with("cost"):
		p.y += rr * 0.2     # the painted drop's glass sits low
	draw_string_outline(m.metal, p - Vector2(4000, 0), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(3, int(fs * 0.22)), Color(0.05, 0.02, 0.04, 0.95))
	draw_string(m.metal, p - Vector2(4000, 0) + Vector2(0, 1.5), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#7a4a12") if ok else Color(0.35, 0.32, 0.35))
	draw_string(m.metal, p - Vector2(4000, 0), val, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#ffe3a0") if ok else Color(0.75, 0.72, 0.75))

## The played card, big in the middle for a beat; then it burns from the bottom up: a charred edge with
## an ember line eats the card, ash and sparks lift off, and it is gone.
func _draw_shows() -> void:
	for sh in shows:
		var t: float = sh.t
		var pop := clampf(t / 0.14, 0.0, 1.0)
		var w := VW * 0.62 * (0.85 + 0.15 * (1.0 - pow(1.0 - pop, 3.0)))
		var h := w * FAN_H / FAN_W
		var cen := Vector2(VW / 2.0, VH * 0.45)
		var r := Rect2(cen - Vector2(w, h) / 2.0, Vector2(w, h))
		var dim := 0.45 * pop * clampf((SHOW_HOLD + SHOW_BURN - t) / 0.3, 0.0, 1.0)
		draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.03, dim))
		var b := clampf((t - SHOW_HOLD) / SHOW_BURN, 0.0, 1.0)
		if b >= 1.0:
			continue
		if b <= 0.0:
			_draw_card(r, sh.id, false)
			continue
		# the char line: a ragged edge rising from the bottom
		var top := r.end.y - (r.size.y + 40.0) * b
		var edge := PackedVector2Array()
		var n := 14
		for i in n + 1:
			var x := r.position.x + r.size.x * i / n
			var j := sin(i * 2.3 + t * 9.0) * 10.0 + sin(i * 5.1) * 8.0
			edge.append(Vector2(x, clampf(top + j, r.position.y - 2, r.end.y + 2)))
		_draw_card_burning(r, sh.id, top + 18.0)
		var glow := edge.duplicate()
		draw_polyline(glow, Color(1.0, 0.45, 0.1, 0.9), 9.0)
		draw_polyline(glow, Color(1.0, 0.85, 0.45, 1.0), 3.0)
		var char := PackedVector2Array()
		for q in edge:
			char.append(q + Vector2(0, -14))
		draw_polyline(char, Color(0.05, 0.02, 0.02, 0.85), 8.0)
		for i in 16:
			var px := r.position.x + fmod(i * 47.0 + t * 30.0, r.size.x)
			var py := top - fmod(t * 260.0 + i * 37.0, 160.0)
			draw_circle(Vector2(px, py), 2.0 + (i % 3), Color(1.0, 0.6 + 0.1 * (i % 3), 0.2, 0.8 * (1.0 - b * 0.6)))
			draw_circle(Vector2(px + 9, py - 20), 3.0, Color(0.2, 0.18, 0.2, 0.6 * (1.0 - b)))

## The part of a card above the burn line (art, frame, the badges still above it).
func _draw_card_burning(r: Rect2, id: String, clip: float) -> void:
	if clip <= r.position.y + 4.0:
		return
	var cd := B.card(id)
	var u := r.size.x / 226.0
	var bc := _card_col(id)
	var rc := Rect2(r.position, Vector2(r.size.x, minf(r.size.y, clip - r.position.y)))
	var sb := StyleBoxFlat.new()
	sb.bg_color = bc.darkened(0.55)
	sb.set_corner_radius_all(int(20 * u))
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	draw_style_box(sb, rc)
	var art: Texture2D = _tex("merch/cards/%s.jpg" % cd.species) if cd.has("species") else _spell_art(id)
	var ar := r.grow(-5.0 * u)
	if art != null:
		var ts := art.get_size()
		var want := ar.size.x / ar.size.y
		var src := Rect2(0, 0, ts.x, ts.x / want) if ts.x / ts.y <= want else Rect2((ts.x - ts.y * want) / 2.0, 0, ts.y * want, ts.y)
		var f := clampf((clip - ar.position.y) / ar.size.y, 0.0, 1.0)
		if f > 0.0:
			draw_texture_rect_region(art, Rect2(ar.position, Vector2(ar.size.x, ar.size.y * f)), Rect2(src.position, Vector2(src.size.x, src.size.y * f)))
	var fl := StyleBoxFlat.new()
	fl.bg_color = Color(0, 0, 0, 0)
	fl.set_corner_radius_all(int(20 * u))
	fl.corner_radius_bottom_left = 0
	fl.corner_radius_bottom_right = 0
	fl.border_color = bc
	fl.set_border_width_all(maxi(2, int(5 * u)))
	fl.border_width_bottom = 0
	draw_style_box(fl, rc)
	var gx := r.position.x + 36.0 * u
	if r.position.y + 76.0 * u < clip:
		_stat_badge("cost", Vector2(gx, r.position.y + 40.0 * u), 34.0 * u, str(cd.cost), true)
	if cd.has("species") and not B.is_flower(cd.species):
		var un: Dictionary = B.UNIT[cd.species]
		var ay := r.end.y - 132.0 * u
		if ay + 36.0 * u < clip:
			_stat_badge("atk", Vector2(gx, ay), 34.0 * u, str(int(un.atk)), true)

## Text with a dark outline, for numbers and names over painted art.
## Gilded letters raised from an iron plate: a cast shadow, a dark bronze body, a gold face and a
## bright top edge. Dimmed to old brass when the card can't be paid for.
func _gild(p: Vector2, s2: String, f: Font, fs: int, ok: bool) -> void:
	fs = maxi(10, fs)
	var o := p - Vector2(4000, 0)
	var face := Color("#f1cd72") if ok else Color("#9c8a6a")
	var body := Color("#7a4f1a") if ok else Color("#4e4030")
	var hi := Color("#fff1c4") if ok else Color("#c0b298")
	draw_string_outline(f, o + Vector2(1, 2.2), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(3, fs / 6), Color(0.05, 0.02, 0.02, 0.85))
	draw_string_outline(f, o, s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(2, fs / 9), Color("#2a1608"))
	draw_string(f, o + Vector2(0, 1.2), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, body)
	draw_string(f, o, s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, face)
	draw_string(f, o + Vector2(0, -0.6), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color(hi, 0.35))

func _tout(p: Vector2, s2: String, f: Font, fs: int, col: Color) -> void:
	fs = maxi(9, fs)
	var w := maxf(2.0, fs * 0.16)
	draw_string_outline(f, p - Vector2(4000, 0), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, int(w * 2.0), Color(0.04, 0.01, 0.05, 0.95))
	draw_string(f, p - Vector2(4000, 0), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, col)

## 21 Dec fight feel: a damage number pops in big with a white flash, hops up, then sinks and fades.
func _draw_dmg(f: Dictionary) -> void:
	var fk := _fxk()
	var t: float = f.t
	var amt: int = int(f.get("amt", 1))
	var fs0: float = (24.0 + 3.5 * minf(float(amt), 8.0)) * fk * (1.25 if f.big else 1.0)
	var pop := 1.0
	if t < 0.07:
		pop = lerpf(1.8, 0.88, t / 0.07)
	elif t < 0.17:
		pop = lerpf(0.88, 1.0, (t - 0.07) / 0.1)
	var a := clampf((0.85 - t) / 0.25, 0.0, 1.0)
	var fsz := maxi(8, int(fs0 * pop))
	var sink := maxf(0.0, t - 0.5)
	var fp: Vector2 = f.p + Vector2(float(f.get("vx", 0.0)) * t, -46.0 * fk * minf(t / 0.16, 1.0) + 60.0 * fk * sink * sink)
	var font: Font = m.metal
	var s: String = f.s
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	draw_set_transform(boff + fp * k, float(f.get("rot", 0.0)), Vector2(k, k))
	if f.big:
		var star := PackedVector2Array()
		for i in 14:
			star.append(Vector2.from_angle(i * TAU / 14.0 + 0.2) * (fs0 * (0.95 if i % 2 == 0 else 0.62)) * Vector2(1.25, 0.9))
		draw_colored_polygon(star, Color(0.12, 0.02, 0.05, 0.85 * a))
		draw_polyline(star + PackedVector2Array([star[0]]), Color(f.col, a), 3.0 * fk)
	var base := Vector2(-w / 2.0, fsz * 0.36)
	draw_string_outline(font, base + Vector2(0, fsz * 0.06), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, maxi(4, fsz / 5), Color(0, 0, 0, 0.55 * a))
	draw_string_outline(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, maxi(4, fsz / 6), Color(0.07, 0.02, 0.05, a))
	draw_string(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(f.col, a))
	if t < 0.08:
		draw_string(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1, 1, 1, a * (1.0 - t / 0.08)))
	draw_set_transform(boff, 0.0, Vector2(k, k))

## 21 Dec fight feel: K.O. and FIGHT! slammed onto the board: in at 2.4x, a dark jagged plate, settles, fades.
func _draw_stamps() -> void:
	for st in stamps:
		var t: float = st.t
		var fk := _fxk()
		var pop := 1.0
		if t < 0.1:
			pop = lerpf(2.4, 0.9, t / 0.1)
		elif t < 0.2:
			pop = lerpf(0.9, 1.0, (t - 0.1) / 0.1)
		var a := clampf((float(st.life) - t) / 0.25, 0.0, 1.0) * clampf(t / 0.04, 0.0, 1.0)
		var fsz := maxi(10, int(44.0 * fk * float(st.size) * pop))
		var font: Font = m.metal
		var s: String = st.s
		var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		draw_set_transform(boff + (st.p as Vector2) * k, float(st.rot), Vector2(k, k))
		var hw := w * 0.5 + fsz * 0.45
		var hh := fsz * 0.62
		var plate := PackedVector2Array([Vector2(-hw, -hh), Vector2(-hw * 0.3, -hh * 1.12), Vector2(hw, -hh * 0.9),
			Vector2(hw * 1.06, hh * 0.2), Vector2(hw * 0.92, hh), Vector2(hw * 0.1, hh * 1.1), Vector2(-hw * 1.04, hh * 0.86)])
		draw_colored_polygon(plate, Color(0.08, 0.02, 0.06, 0.88 * a))
		draw_polyline(plate + PackedVector2Array([plate[0]]), Color(st.col, a), 4.0 * fk)
		var base := Vector2(-w / 2.0, fsz * 0.36)
		draw_string_outline(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, maxi(4, fsz / 6), Color(0, 0, 0, a))
		draw_string(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(st.col, a))
		if t < 0.1:
			draw_string(font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1, 1, 1, a * (1.0 - t / 0.1)))
		draw_set_transform(boff, 0.0, Vector2(k, k))

func _draw_fx() -> void:
	_draw_casts()
	_draw_acts()
	_draw_war_back()
	_draw_support()
	for f in fx:
		var a: float = 1.0 - f.t / f.life
		if f.tex != null:
			var s: float = 34.0 * f.sz
			var sh: float = s * f.tex.get_height() / maxf(1.0, f.tex.get_width())
			draw_set_transform(boff + f.p * k, f.rot, Vector2(k, k))
			draw_texture_rect(f.tex, Rect2(-s / 2, -sh / 2, s, sh), false, Color(f.col, a))
			draw_set_transform(boff, 0.0, Vector2(k, k))
		elif f.kind == "spark":
			draw_circle(f.p, 4.0 * f.sz * a + 1, Color(f.col, a))
		elif f.kind == "conf":
			draw_set_transform(boff + f.p * k, f.rot, Vector2(k, k))
			draw_rect(Rect2(-6, -3.5 * absf(cos(f.rot * 2.0)) - 1, 12, 7 * absf(cos(f.rot * 2.0)) + 2), Color(f.col, minf(1.0, a * 2.0)))
			draw_set_transform(boff, 0.0, Vector2(k, k))
		else:
			draw_circle(f.p, 5.0 * f.sz, Color(f.col, a))
	for b in bits:
		if b.t < 0.0 or b.tex == null:
			continue
		var a := clampf(2.8 - b.t, 0.0, 1.0)
		var sc := 1.0 + maxf(0.0, 0.25 - b.t) * 2.0
		draw_set_transform(boff + b.p * k, b.rot, Vector2(k, k) * sc)
		draw_texture_rect(b.tex, Rect2(-b.sz / 2 + 4, -b.sz / 2 + 6, b.sz, b.sz), false, Color(0, 0, 0, 0.35 * a))
		draw_texture_rect(b.tex, Rect2(-b.sz / 2, -b.sz / 2, b.sz, b.sz), false, Color(b.col, a))
		draw_set_transform(boff, 0.0, Vector2(k, k))
	for f in floaters:
		if f.t < 0.0:
			continue   # a staggered call-out still waiting its turn
		if f.get("dmg", false):
			_draw_dmg(f)
			continue
		# pop in big, hold, then drift and fade: numbers stay readable for a beat (feel pass)
		var a: float = clampf((1.7 - f.t) / 0.6, 0.0, 1.0)
		var pop := 1.0 + maxf(0.0, 0.18 - f.t) * 3.0
		var fl_k := minf(_fxk(), 1.7)   # 21 Dec fight feel: call-outs as big on the wide board as on a phone
		var fsz := int((40 if f.big else 28) * pop * fl_k)
		# long lines (COMEBACK: ...) shrink to fit the board instead of running off both edges
		fsz = mini(fsz, int(_fit(str(f.s), m.metal if f.big else m.rocker, fsz, (VW - 40) * fl_k)))
		var fp: Vector2 = f.p + Vector2(0, -22.0 * minf(f.t, 0.3) / 0.3 - 30.0 * maxf(0.0, f.t - 0.9))
		_t(fp + Vector2(2, 3), f.s, m.metal if f.big else m.rocker, fsz, Color(0, 0, 0, 0.7 * a), true)
		_t(fp, f.s, m.metal if f.big else m.rocker, fsz, Color(f.col, a), true)
	for f in kick_fx:
		if f.t < 0.0:
			continue
		var u := clampf(f.t / 0.8, 0.0, 1.0)
		if f.has("to"):
			# swallowed: the plant is pulled into the giant, shrinking and spinning
			var sp2: Vector2 = f.from.lerp(f.to, u * u)
			var sc2 := 1.0 - u
			var mt := _model(str(f.sp), "", 0)
			if mt != null and sc2 > 0.02:
				var sz2 := CELL * 0.9 * sc2
				draw_set_transform(boff + sp2 * k, u * 6.0, Vector2(k, k))
				draw_texture_rect(mt, Rect2(-sz2 / 2, -sz2 / 2, sz2, sz2), false, Color(1, 1, 1, 1.0 - u * 0.4))
				draw_set_transform(boff, 0.0, Vector2(k, k))
			draw_circle(f.to, 20.0 + 40.0 * u, Color(MINT, 0.25 * (1.0 - u)))
			continue
		var to := Vector2(VW * 0.5, VH - 150) if f.s == 0 else Vector2(VW - 90, 250)
		var fp: Vector2 = f.from.lerp(to, u * u) + Vector2(0, -120.0 * sin(u * PI))
		var ct := _tex("merch/cards/%s.jpg" % f.sp)
		var cw := 58.0 * (1.0 + 0.3 * sin(u * PI))
		var cr := Rect2(fp - Vector2(cw, cw * 1.5) * 0.5, Vector2(cw, cw * 1.5))
		draw_set_transform(boff + fp * k, (u - 0.5) * 0.6 * (1.0 if f.s == 0 else -1.0), Vector2(k, k))
		cr.position -= fp
		draw_rect(cr.grow(3), Color(GOLD, 1.0 - u * 0.5))
		if ct != null:
			draw_texture_rect(ct, cr, false, Color(1, 1, 1, 1.0 - u * 0.5))
		draw_set_transform(boff, 0.0, Vector2(k, k))
	for a2 in aims:
		var u2: float = a2.t / 0.45
		var col: Color = Color("#ff5050") if a2.side == 1 else GOLD
		var ap: Vector2 = a2.a
		var bp: Vector2 = a2.b
		var tip: Vector2 = ap.lerp(bp, minf(1.0, u2 * 2.5))
		draw_line(ap, tip, Color(col, 0.55 * (1.0 - u2)), 4.0)
		draw_arc(bp, 26.0 + 10.0 * (1.0 - u2), 0, TAU, 24, Color(col, 0.8 * (1.0 - u2)), 3.0)
	_draw_stamps()
	_draw_shouts()

## The card flies to its square (0.24 s), then each kind of card has its own look for 0.9 s.
## Nero 13:11: "I sometimes fail to see which plot is affected": the target square gets a bright
## pulsing outline with corner brackets from the moment the card leaves the hand until well after it lands,
## a trail follows the card, and a ground ring lingers.
func _draw_target_mark(c: Dictionary) -> void:
	var r := _cell(c.s, c.p).grow(5)
	var t: float = c.t
	var col: Color = CAST_TINT.get(c.kind, GOLD).lerp(Color.WHITE, 0.35)
	var a := 1.0 if t < 1.0 else clampf((1.5 - t) / 0.5, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(t_phase * 14.0)
	draw_rect(r, Color(col, (0.16 + 0.12 * pulse) * a))
	draw_rect(r, Color(col, 0.95 * a), false, 3.0 + 2.0 * pulse)
	var g := 6.0 + 4.0 * pulse
	var L := minf(r.size.x, r.size.y) * 0.32
	for cx in [0, 1]:
		for cy in [0, 1]:
			var q := Vector2(r.position.x - g if cx == 0 else r.end.x + g, r.position.y - g if cy == 0 else r.end.y + g)
			var sx := 1.0 if cx == 0 else -1.0
			var sy := 1.0 if cy == 0 else -1.0
			draw_polyline(PackedVector2Array([q + Vector2(0, L * sy), q, q + Vector2(L * sx, 0)]), Color(Color.WHITE, a), 4.0)
	if t >= 0.0:
		var u := clampf(t / 1.2, 0.0, 1.0)
		draw_arc(r.get_center(), r.size.x * (0.4 + u * 0.5), 0, TAU, 48, Color(col, (1.0 - u) * 0.8), 3.0)

func _draw_casts() -> void:
	for c in casts:
		_draw_target_mark(c)
	for c in casts:
		var to: Vector2 = c.to
		if c.t < 0.0:
			# a glowing trail from the hand to the square
			var u0: float = 1.0 + c.t / 0.24
			for j in 8:
				var uj := clampf(u0 - j * 0.05, 0.0, 1.0)
				var ej := uj * uj * (3.0 - 2.0 * uj)
				var pj: Vector2 = c.from.lerp(to, ej) + Vector2(0, -90.0 * sin(PI * ej))
				draw_circle(pj, 16.0 - j * 1.6, Color(CAST_TINT.get(c.kind, GOLD).lerp(Color.WHITE, 0.4), 0.5 - j * 0.055))
			var u: float = 1.0 + c.t / 0.24
			var e: float = u * u * (3.0 - 2.0 * u)
			var pos: Vector2 = c.from.lerp(to, e) + Vector2(0, -90.0 * sin(PI * e))
			var sz := lerpf(1.0, 0.35 * minf(_fxk(), 2.0), e)
			draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(e * 0.6, pos))
			var cr := Rect2(-Vector2(FAN_W, FAN_H) * sz / 2.0, Vector2(FAN_W, FAN_H) * sz)
			_draw_card(cr, c.id, true)
			draw_set_transform(boff, 0.0, Vector2(k, k))
			continue
		var t: float = c.t
		var a := clampf(1.0 - t / 0.9, 0.0, 1.0)
		var cw := CELL * 0.5
		# 21 Dec fight feel: every activation drawn about its square at the board's scale (cell-sized on the
		# wide board instead of a portrait-sized speck)
		var cs := _fxk()
		draw_set_transform(boff + to * k * (1.0 - cs), 0.0, Vector2(k * cs, k * cs))
		_cast_glow(c.kind, to, t, a, cw)
		match c.kind:
			"column", "column_big":
				var big: bool = c.kind == "column_big"
				var h := (520.0 if big else 300.0) * minf(1.0, t * 5.0)
				var w := (cw * (1.6 if big else 1.0)) * (1.0 - t * 0.6)
				draw_rect(Rect2(to.x - w / 2.0, to.y - h, w, h), Color(GOLD, 0.35 * a))
				draw_rect(Rect2(to.x - w / 5.0, to.y - h, w / 2.5, h), Color(1, 1, 0.9, 0.55 * a))
				for i in (3 if big else 2):
					draw_arc(to, cw * (0.4 + t * 3.0 + i * 0.5), 0, TAU, 40, Color(GOLD, a * 0.8), 5.0 - i)
			"orbit":
				for i in 2:
					var ang := t * 14.0 + i * PI
					var rad := cw * 1.6 * (1.0 - minf(1.0, t * 2.2))
					draw_circle(to + Vector2.from_angle(ang) * rad, 12.0, Color([GOLD, Color("#c89cff")][i], a))
				draw_arc(to, cw * t * 3.0, 0, TAU, 40, Color(GOLD, a), 7.0)
			"rain":
				for i in 8:
					var x := to.x - cw + fmod(i * 37.0, cw * 2.0)
					var y := to.y - 160.0 + fmod(t * 520.0 + i * 41.0, 170.0)
					draw_line(Vector2(x, y), Vector2(x, y + 22), Color(WATER.lightened(0.25), a), 5.0)
				draw_set_transform(boff + to * k, 0.0, Vector2(k, k * 0.4) * cs)
				for i in 3:
					draw_arc(Vector2.ZERO, cw * (0.3 + fmod(t * 2.0 + i * 0.33, 1.0)) * 1.4, 0, TAU, 32, Color(WATER.lightened(0.25), a), 6.0)
				draw_set_transform(boff + to * k * (1.0 - cs), 0.0, Vector2(k * cs, k * cs))
			"frost":
				for i in 6:
					var d := Vector2.from_angle(i * TAU / 6.0 + 0.3)
					var l := cw * 1.3 * minf(1.0, t * 6.0)
					draw_line(to, to + d * l, Color("#e8f8ff", a), 4.0)
					draw_line(to + d * l * 0.55, to + d * l * 0.55 + d.rotated(0.7) * l * 0.3, Color("#cfefff", a), 2.5)
					draw_line(to + d * l * 0.55, to + d * l * 0.55 + d.rotated(-0.7) * l * 0.3, Color("#cfefff", a), 2.5)
				var fr := _cell(c.s, c.p)
				draw_rect(Rect2(to + (fr.position - to) / cs, fr.size / cs), Color(0.75, 0.9, 1.0, 0.35 * a))
			"vines":
				for i in 4:
					var st := to + Vector2(-cw + i * cw * 0.66, cw * 0.6)
					var pts := PackedVector2Array()
					for j in 9:
						var u2 := j / 8.0 * minf(1.0, t * 3.0)
						pts.append(st + Vector2(sin(u2 * 7.0 + i) * 14.0, -u2 * cw * 1.8))
					draw_polyline(pts, Color("#2f4a1a", a), 11.0)
					draw_polyline(pts, Color("#8fd65a", a), 6.0)
			"slash":
				var sw := minf(1.0, t * 5.0)
				draw_arc(to + Vector2(-10, 10), cw * 1.4, -2.4, -2.4 + 2.6 * sw, 24, Color(1, 1, 1, a), 7.0)
				draw_arc(to + Vector2(-10, 10), cw * 1.25, -2.4, -2.4 + 2.6 * sw, 24, Color(BLOOD, a), 4.0)
			"waves":
				for i in 3:
					var rr := cw * (0.5 + fmod(t * 2.4 + i * 0.33, 1.0) * 1.6)
					draw_arc(to, rr, -2.4, -0.7, 16, Color("#ff6b8a", a), 7.0)
					draw_arc(to, rr, 0.7, 2.4, 16, Color("#ff6b8a", a), 7.0)
			"seed":
				var fall := minf(1.0, t * 4.0)
				draw_circle(to + Vector2(0, -80.0 * (1.0 - fall)), 11.0, Color("#e0b070", a))
				if fall >= 1.0:
					draw_set_transform(boff + (to + Vector2(0, 18) * cs) * k, 0.0, Vector2(k, k * 0.4) * cs)
					draw_arc(Vector2.ZERO, cw * (t - 0.25) * 3.0, 0, TAU, 32, Color("#e0b070", a), 7.0)
					draw_set_transform(boff + to * k * (1.0 - cs), 0.0, Vector2(k * cs, k * cs))
			"dirt":
				draw_set_transform(boff + (to + Vector2(0, 18) * cs) * k, 0.0, Vector2(k, k * 0.4) * cs)
				draw_arc(Vector2.ZERO, cw * t * 3.0, 0, TAU, 32, Color("#b08a5a", a), 9.0)
				draw_set_transform(boff + to * k * (1.0 - cs), 0.0, Vector2(k * cs, k * cs))
			_:
				draw_arc(to, cw * t * 3.0, 0, TAU, 40, Color(BONE, a), 7.0)
		draw_set_transform(boff, 0.0, Vector2(k, k))

const CAST_TINT := {"column": Color("#ffd27a"), "column_big": Color("#ffe9a8"), "orbit": Color("#c89cff"), "rain": Color("#6fc8ff"), "frost": Color("#d8f4ff"), "vines": Color("#8fd65a"), "slash": Color("#ff4a5a"), "waves": Color("#ff6b8a"), "seed": Color("#e0b070"), "dirt": Color("#b08a5a"), "ring": Color("#f2e6cf")}
## Shared under-layer for every activation: a soft bloom on the square and a burst of sparks,
## so even the small kinds read at phone size.
func _cast_glow(kind: String, to: Vector2, t: float, a: float, cw: float) -> void:
	var tint: Color = CAST_TINT.get(kind, BONE)
	var bloom := minf(1.0, t * 6.0)
	for i in 4:
		draw_circle(to, cw * (0.5 + i * 0.28) * bloom, Color(tint, 0.10 * a))
	draw_circle(to, cw * 0.35 * bloom, Color(1, 1, 1, 0.22 * a * (1.0 - bloom * 0.5)))
	var n := 14 if kind == "column_big" else 10
	for i in n:
		var d := Vector2.from_angle(i * TAU / n + float(i % 3) * 0.4)
		var r := cw * (0.3 + t * (1.8 + float(i % 4) * 0.35))
		var sp := to + d * r + Vector2(0, -40.0 * t)
		var sz := 5.0 * (1.0 - t / 0.9) + 1.0
		draw_circle(sp, sz, Color(tint.lightened(0.3), a))
		draw_line(sp, sp - d * sz * 3.0, Color(tint, a * 0.6), sz * 0.8)

# ------------------------------------------------------------------ the water vial
var VIAL: Rect2:
	get:
		if _wide_land():
			return Rect2(VW + wr - WIDE_M / 2.0 - 20.0, _yy() + 14.0, 40, _grid_h() - 10.0)
		if CLOSE_V2 and _beds() and (not _wide() or _pc()):
			var y0 := _yy() + 4.0
			return Rect2(VW - 44, y0 + 10.0, 40, _grid_h() - 10.0)
		return Rect2(VW - 46, 668, 34, 300)
func _vial_top() -> Vector2:
	return Vector2(VIAL.get_center().x, VIAL.position.y + 20)

func _tick_water(dt: float) -> void:
	if R == null or R.side.is_empty():
		return
	var w := float(R.side[0].water)
	if water_shown < 0.0:
		water_shown = w
	if w > water_shown + 0.5:
		rain_fill = 1.0
		_sfx("q_water", 0.2)
	rain_fill = maxf(0.0, rain_fill - dt * 0.9)
	if R.side.size() > 1:
		var wr := float(R.side[1].water)
		if water_shown_r < 0.0:
			water_shown_r = wr
		if absf(water_shown_r - wr) > 0.01:
			slosh_r = minf(1.0, slosh_r + dt * 3.0)
		water_shown_r = move_toward(water_shown_r, wr, dt * 6.0)
		slosh_r = maxf(0.0, slosh_r - dt * 0.7)
	if absf(water_shown - w) > 0.01:
		slosh = minf(1.0, slosh + dt * 3.0)
	water_shown = move_toward(water_shown, w, dt * 6.0)
	slosh = maxf(0.0, slosh - dt * 0.7)
	vial_shake = maxf(0.0, vial_shake - dt * 2.0)
	for d in drips:
		d.t += dt
	drips = drips.filter(func(d): return d.t < 0.5)

## A tall glass vial on the right edge: wobbling water, one tick per point, the count on top.
## While a card is chosen the part it would spend glows; drops fly out to the square on play.
func _draw_vial() -> void:
	if R == null or phase not in ["plant", "rival"]:
		return
	if R.side.size() > 1:
		_draw_one_vial(1)
	_draw_one_vial(0)

func _draw_one_vial(who: int) -> void:
	var mx := float(R.water_for(R.round_i))
	var full := maxf(mx, 1.0)
	var vr := VIAL
	var water_shown: float = self.water_shown if who == 0 else water_shown_r
	var slosh: float = self.slosh if who == 0 else slosh_r
	if who == 1:
		vr = Rect2(VW - VIAL.end.x, VIAL.position.y - 520, VIAL.size.x, VIAL.size.y * 0.7)
		if CLOSE_V2 and _beds() and (not _wide() or _pc()):
			vr = Rect2(4, _ry() + 20.0, 40, (_grid_h() - 10.0) * 0.8)
		if _wide_land():
			vr = _rival_vial_wide()
	else:
		vr.position.x += sin(t_phase * 60.0) * 4.0 * vial_shake
	var inner := vr.grow(-5)
	# glass back and rim
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.1, 0.7)
	sb.set_corner_radius_all(16)
	sb.border_color = Color(BONE, 0.65)
	sb.set_border_width_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 6
	draw_style_box(sb, vr)
	# liquid: a polygon whose top edge wobbles
	var lv := clampf(water_shown / full, 0.0, 1.0)
	var sy := inner.end.y - inner.size.y * lv
	var amp := 2.0 + 7.0 * slosh
	if lv > 0.02:
		var pts := PackedVector2Array()
		for i in 9:
			var x := inner.position.x + inner.size.x * i / 8.0
			var wy := sy + sin(t_phase * 5.0 + i * 0.9) * amp * minf(1.0, lv * 4.0)
			pts.append(Vector2(x, clampf(wy, inner.position.y, inner.end.y - 3.0)))
		pts.append(Vector2(inner.end.x, inner.end.y))
		pts.append(Vector2(inner.position.x, inner.end.y))
		draw_colored_polygon(pts, Color("#3f7fd0", 0.92))
		draw_polyline(pts.slice(0, 9), Color("#cfefff", 0.9), 2.5)
		for i in 3:
			var by := inner.end.y - fmod(t_phase * 60.0 + i * 70.0, inner.end.y - sy + 1.0)
			draw_circle(Vector2(inner.position.x + 6 + i * 8, by), 2.5, Color(1, 1, 1, 0.35))
	# what the chosen card would spend: that band glows and blinks
	var hand: Array = R.side[0].hand
	if who == 0 and phase == "plant" and sel >= 0 and sel < hand.size():
		var cst := float(B.cost(hand[sel]))
		var after := maxf(0.0, water_shown - cst)
		var ay := inner.end.y - inner.size.y * clampf(after / full, 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(t_phase * 8.0)
		if cst <= water_shown:
			draw_rect(Rect2(inner.position.x, sy, inner.size.x, ay - sy), Color(1, 1, 1, 0.25 * pulse))
			draw_line(Vector2(inner.position.x - 6, ay), Vector2(inner.end.x + 6, ay), Color(GOLD, 0.9), 2.0)
		else:
			draw_rect(inner, Color(BLOOD, 0.2 * pulse))
	# ticks, one per point of this round's water
	for i in range(1, int(mx)):
		var ty := inner.end.y - inner.size.y * i / full
		draw_line(Vector2(vr.position.x + 2, ty), Vector2(vr.position.x + 10, ty), Color(BONE, 0.55), 2.0)
	# glass shine
	draw_rect(Rect2(vr.position.x + 6, vr.position.y + 14, 4, vr.size.y - 40), Color(1, 1, 1, 0.18))
	# the count on a little cap
	# Nero 14:10: the count sits under the vial, where the eye lands after reading the level
	var cap := Rect2(vr.position.x - 10, vr.end.y + 4, vr.size.x + 20, 40)
	if BTN_FORGED:
		# UI/UX pass 21 Dec: the count sits in a pewter socket (the one UI language), not a blue box
		var sc := Vector2(vr.get_center().x, vr.end.y + 28.0)
		_socket(sc, 58.0)
		_tout(sc + Vector2(0, 11), "%d" % R.side[who].water, m.metal, 32, WATER.lightened(0.25))
		cap = Rect2(sc.x - 30.0, sc.y - 24.0, 60.0, 50.0)
	else:
		_panel(cap, WATER, 0.95, 12)
		_t(cap.get_center() + Vector2(0, 12), "%d" % R.side[who].water, m.metal, 34, WATER, true)
	if B.EXPANSION:
		_xp_vial_chips(who, cap)
	# the round's refill: rain falls into the open top
	if rain_fill > 0.0:
		for i in 7:
			var x := inner.position.x + 3 + fmod(i * 9.0, inner.size.x - 6)
			var yy := vr.position.y - 120 + fmod((1.0 - rain_fill) * 600.0 + i * 37.0, 150.0)
			if yy < sy:
				draw_line(Vector2(x, yy), Vector2(x, yy + 14), Color(WATER.lightened(0.3), rain_fill), 3.0)
	if who == 1:
		return
	# drops in flight to the square that spent them
	for d in drips:
		if d.t < 0.0:
			continue
		var u := clampf(d.t / 0.45, 0.0, 1.0)
		var pos: Vector2 = d.a.lerp(d.b, u) + Vector2(0, -120.0 * sin(PI * u))
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -10), pos + Vector2(7, 2), pos + Vector2(0, 8), pos + Vector2(-7, 2)]), Color(WATER, 1.0 - u * 0.5))

## B-SIDES under a water vial: water already promised to next round (Rain Barrel, Merch Run, Drought)
## and, under the rival's, the Plague Clock's next bite.
func _xp_vial_chips(who: int, cap: Rect2) -> void:
	var rows: Array = []
	var dw := int(R.side[who].get("next_w", 0)) - int(R.side[who].get("debt", 0))
	if dw != 0:
		rows.append(["NEXT %+d" % dw, Color("#9fdcff") if dw > 0 else Color("#ff8a7a")])
	var pl := int(R.side[1 - who].get("plague", -1))
	if pl >= 0:
		rows.append(["PLAGUE %d" % (3 * (R.round_i - pl + 1)), Color("#c08ae8")])
	var y := cap.end.y + 4.0
	for rw in rows:
		var w := 78.0
		var x := clampf(cap.get_center().x - w / 2.0, 2.0, VW - w - 2.0)
		var rr := Rect2(x, y, w, 24)
		draw_rect(rr, Color("#140c18", 0.9))
		draw_rect(rr, rw[1], false, 2.0)
		_t(rr.get_center() + Vector2(0, 6), str(rw[0]), m.rocker, 13, rw[1], true)
		y += 28.0

## Lit gem = you can pay: a soft breathing halo. Dry gem = you can't: dulled, with a crack.
func _cost_gem_state(gc: Vector2, rr: float, ok: bool) -> void:
	if ok:
		var br := 0.5 + 0.5 * sin(t_phase * 3.0 + gc.x * 0.05)
		draw_arc(gc, rr * 1.12, 0, TAU, 28, Color("#9fdcff", 0.35 + 0.35 * br), maxf(2.0, rr * 0.16))
		draw_circle(gc + Vector2(-rr * 0.35, -rr * 0.4), rr * 0.18, Color(1, 1, 1, 0.55))
	else:
		draw_circle(gc, rr * 0.95, Color(0.12, 0.1, 0.12, 0.62))
		var w := maxf(1.5, rr * 0.08)
		var c := Color(0.85, 0.78, 0.7, 0.75)
		var pts := PackedVector2Array([gc + Vector2(-rr * 0.2, -rr * 0.85), gc + Vector2(rr * 0.05, -rr * 0.3), gc + Vector2(-rr * 0.12, rr * 0.05), gc + Vector2(rr * 0.25, rr * 0.6)])
		draw_polyline(pts, c, w)
		draw_line(pts[1], pts[1] + Vector2(rr * 0.4, -rr * 0.1), c, w * 0.7)

## Ultimate cutscene: the plant's painted art full screen, its ultimate's name, the line it belts out.
## Ultimate look: "poster" (feel pass, 14 Dec) or "full" (the 10 Dec full-screen art).
static var ULT_STYLE := "slash"
const POSTER_W := 470.0
const POSTER_H := 640.0

func _cut_len() -> float:
	return CUT_LEN if ULT_STYLE == "slash" else 2.6

func _draw_cut() -> void:
	if ULT_STYLE == "slash":
		_draw_cut_slash()
		return
	if ULT_STYLE == "poster":
		_draw_cut_poster()
		return
	var t: float = cut.t
	var a := clampf(t * 5.0, 0.0, 1.0) * clampf((2.6 - t) * 4.0, 0.0, 1.0)
	draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.03, 0.88 * a))
	var art := _tex("battle/ult/%s.jpg" % cut.sp) if _owned(cut.sp) else null
	if art == null:
		art = _art(cut.sp, cut.stage)
	if art != null:
		var z := 1.05 + t * 0.06
		var h := VH * 0.78 * z
		var w := h * art.get_width() / maxf(art.get_height(), 1)
		var x := VW / 2 - w / 2 + (1.0 - clampf(t * 3.0, 0, 1)) * (220 if cut.side == 0 else -220)
		draw_texture_rect(art, Rect2(x, 90 - (z - 1.05) * 200, w, h), false, Color(1, 1, 1, a))
	# slash bands
	var col: Color = TYPE_COL[D.SPECIES[cut.sp].type]
	var sw := clampf(t * 4.0, 0, 1)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 930), Vector2(VW * sw, 900), Vector2(VW * sw, 1010), Vector2(0, 1040)]), Color(col, 0.85 * a))
	_t(Vector2(VW / 2, 990), str(cut.name).to_upper(), m.metal, _fit(str(cut.name).to_upper(), m.metal, 64, VW - 40), Color(BONE, a), true)
	var line: String = ULT_LINE.get(cut.sp, "")
	if line != "":
		var n := int(clampf((t - 0.4) * 28.0, 0, line.length()))
		_t(Vector2(VW / 2, 1090), line.substr(0, n), m.rocker, _fit(line, m.rocker, 30, VW - 60), Color(GOLD, a), true)
	var who := "YOUR %s" % D.SPECIES[cut.sp].common.to_upper() if cut.side == 0 else "%s'S %s" % [_rname().to_upper(), D.SPECIES[cut.sp].common.to_upper()]
	_t(Vector2(VW / 2, 70), who, m.rocker, 24, Color(BONE, a), true)

## Gig poster slam: the painted art lands as a torn gig poster with the plant's name, holds while
## the line is sung, then rips in two and bursts into its own pop (petals, needles, frost) at the board.
func _draw_cut_poster() -> void:
	var t: float = cut.t
	var a := clampf(t * 6.0, 0.0, 1.0) * clampf((2.6 - t) * 3.0, 0.0, 1.0)
	draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.03, 0.62 * a))
	var col: Color = TYPE_COL[D.SPECIES[cut.sp].type]
	var art := _tex("battle/ult/%s.jpg" % cut.sp) if _owned(cut.sp) else null
	if art == null:
		art = _art(cut.sp, cut.stage)
	if art == null:
		# the rival's (or a not-yet-owned) plant: never a blank poster
		art = _tex("battle/ult/%s.jpg" % cut.sp)
	var drop := clampf(t / 0.22, 0.0, 1.0)
	var sc := lerpf(1.7, 1.0, drop * drop)
	var rot := deg_to_rad(-7.0 if cut.side == 0 else 7.0) * (0.6 + 0.4 * drop)
	var cen := Vector2(VW / 2.0, 560.0)
	if drop >= 1.0 and not cut.get("slam", false):
		cut.slam = true
		shake = maxf(shake, 0.6)
		_sfx("riff", 0.0)
		_buzz(40)
	var tear := clampf((t - 1.75) / 0.5, 0.0, 1.0)
	if tear > 0.0 and not cut.get("torn", false):
		cut.torn = true
		var pop: Array = POP.get(cut.sp, ["spark", [BONE, GOLD], 10])
		_emit(cen, 60, pop[0], pop[1] + [col], 620, 0, 1.4)
		_emit(cen, 30, "spark", [GOLD, BONE], 520, 0, 1.0)
		_buzz(30)
	var breathe := 1.0 + 0.015 * sin(t * 9.0)
	for half in 2:
		var dirx := -1.0 if half == 0 else 1.0
		var off2 := Vector2(dirx * 260.0 * tear * tear, 120.0 * tear * tear)
		var hr := rot + dirx * 0.5 * tear
		var ha := a * (1.0 - tear)
		if ha <= 0.0:
			continue
		draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, boff) * Transform2D(hr, Vector2(sc, sc) * breathe, 0.0, cen + off2))
		_draw_poster_half(half, art, col, ha, tear)
	draw_set_transform(boff, 0.0, Vector2(k, k))
	var line: String = ULT_LINE.get(cut.sp, "")
	if line != "" and tear < 1.0:
		var n := int(clampf((t - 0.35) * 28.0, 0, line.length()))
		var la := a * (1.0 - tear)
		_t(Vector2(VW / 2 + 2, 963), line.substr(0, n), m.rocker, _fit(line, m.rocker, 30, VW - 60), Color(0, 0, 0, 0.7 * la), true)
		_t(Vector2(VW / 2, 960), line.substr(0, n), m.rocker, _fit(line, m.rocker, 30, VW - 60), Color(GOLD, la), true)
	var who := "YOUR %s" % D.SPECIES[cut.sp].common.to_upper() if cut.side == 0 else "%s'S %s" % [_rname().to_upper(), D.SPECIES[cut.sp].common.to_upper()]
	_t(Vector2(VW / 2, 70), who, m.rocker, 24, Color(BONE, a), true)

## One half (0 left, 1 right) of the poster, drawn around (0,0). A jagged rip runs down the middle.
func _draw_poster_half(half: int, art: Texture2D, col: Color, a: float, tear: float) -> void:
	var W := POSTER_W
	var H := POSTER_H
	var x0 := -W / 2.0 if half == 0 else 0.0
	var x1 := 0.0 if half == 0 else W / 2.0
	# the rip: the same zigzag for both halves so they fit together
	var rip := PackedVector2Array()
	for i in 13:
		var y := -H / 2.0 + H * i / 12.0
		rip.append(Vector2((9.0 if i % 2 == 0 else -9.0) * (1.0 if i % 3 else 0.6), y))
	var top := PackedVector2Array()
	for i in 9:
		var x := lerpf(x0, x1, i / 8.0)
		top.append(Vector2(x, -H / 2.0 + (6.0 if (i + half) % 2 == 0 else -4.0)))
	var poly := PackedVector2Array()
	if half == 0:
		poly.append_array(top)
		for i in rip.size():
			poly.append(rip[i])
		poly.append(Vector2(x0, H / 2.0))
	else:
		poly.append(rip[0])
		poly.append_array(top)
		poly.append(Vector2(x1, H / 2.0))
		for i in range(rip.size() - 1, -1, -1):
			poly.append(rip[i])
	# shadow, paper
	var shp := PackedVector2Array()
	for q in poly:
		shp.append(q + Vector2(10, 14))
	draw_colored_polygon(shp, Color(0, 0, 0, 0.5 * a))
	draw_colored_polygon(poly, Color(0.91, 0.86, 0.77, a))
	# art window, cut at the rip line (x=0) for each half
	if art != null:
		var ar := Rect2(-W / 2.0 + 20, -H / 2.0 + 22, W - 40, H * 0.70)
		var aw := float(art.get_width())
		var ah := float(art.get_height())
		var src_h := minf(ah, aw * ar.size.y / ar.size.x)
		var src := Rect2(0, ah * 0.04, aw, src_h)
		var gap := 9.0 * minf(1.0, tear * 8.0)
		var hx0 := maxf(ar.position.x, x0 + (0.0 if half == 0 else gap))
		var hx1 := minf(ar.end.x, x1 - (gap if half == 0 else 0.0))
		var u0 := (hx0 - ar.position.x) / ar.size.x
		var u1 := (hx1 - ar.position.x) / ar.size.x
		draw_texture_rect_region(art, Rect2(hx0, ar.position.y, hx1 - hx0, ar.size.y), Rect2(src.position.x + src.size.x * u0, src.position.y, src.size.x * (u1 - u0), src.size.y), Color(1, 1, 1, a))
	# the band with the plant's name
	var band := Rect2(-W / 2.0 + 20, -H / 2.0 + 22 + H * 0.70 + 6, W - 40, H * 0.30 - 50)
	var bgap := 9.0 * minf(1.0, tear * 8.0)
	var bx0 := maxf(band.position.x, x0 + (0.0 if half == 0 else bgap))
	var bx1 := minf(band.end.x, x1 - (bgap if half == 0 else 0.0))
	draw_rect(Rect2(bx0, band.position.y, bx1 - bx0, band.size.y), Color(0.11, 0.05, 0.09, a))
	draw_rect(Rect2(bx0, band.position.y, bx1 - bx0, 5), Color(col, a))
	if tear <= 0.0:
		var nm := str(cut.name).to_upper()
		if half == 0:
			pass
		else:
			# text drawn once, from the right half's pass, across the whole band
			var sp: String = D.SPECIES[cut.sp].common.to_upper()
			_t(Vector2(0, band.position.y + 62), sp, m.metal, _fit(sp, m.metal, 64, band.size.x - 20), Color(col.lightened(0.25), a), true)
			_t(Vector2(0, band.position.y + 104), nm + "  ·  LIVE", m.rocker, _fit(nm + "  ·  LIVE", m.rocker, 26, band.size.x - 20), Color(BONE, a), true)

## UI/UX pass 21 Dec: the match end in the forged-iron look (it was flat lilac panels and a "<" box), and
## on a landscape window spread over the whole screen with the two gardeners facing off at the sides.
static var OVER_V2 := true
## UNDO, 1x/2x and SKIP as forged buttons (false = the old flat lilac boxes)
static var BTN_FORGED := true
func _over_wide() -> bool:
	return OVER_V2 and _wide()
## the area the result is laid out in (canvas units): the phone canvas, or the whole landscape window
func _over_area() -> Rect2:
	if _over_wide():
		return Rect2(-wing, 0.0, VW + wing * 2.0, VH)
	return Rect2(0.0, 0.0, VW, VH)
func _over_back_c() -> Vector2:
	var a := _over_area()
	return Vector2(a.position.x + (84.0 if _over_wide() else 50.0), 56.0)
func _over_again_r() -> Rect2:
	var a := _over_area()
	if _over_wide():
		return Rect2(a.get_center().x - 200.0, 1010.0, 400.0, 124.0)
	return Rect2(VW / 2 - 170, 1080, 340, 104)
func _over_log_r() -> Rect2:
	if _over_wide():
		var a := _over_area()
		return Rect2(a.end.x - 420.0, 1180.0, 380.0, 64.0)
	return Rect2(VW / 2 - 170, 1200, 340, 60)

## A forged button: pewter rim, a hot enamel face, gilded words (PLAY AGAIN and friends).
func _forge_btn(r: Rect2, txt: String, face: Color, fs: int, lit := 1.0) -> void:
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0, 0, 0, 0.5)
	sh.set_corner_radius_all(int(r.size.y * 0.22))
	draw_style_box(sh, Rect2(r.position + Vector2(4, 7), r.size))
	var rim := StyleBoxFlat.new()
	rim.bg_color = Color("#9c8a96")
	rim.set_corner_radius_all(int(r.size.y * 0.22))
	rim.border_color = Color("#22161d")
	rim.set_border_width_all(3)
	draw_style_box(rim, r)
	draw_line(r.position + Vector2(r.size.y * 0.22, 4), Vector2(r.end.x - r.size.y * 0.22, r.position.y + 4), Color("#efe4ea", 0.8), 2.0)
	var inr := r.grow(-9.0)
	var top := face.lightened(0.18)
	var bot := face.darkened(0.45)
	var my := inr.position.y + inr.size.y * 0.5
	var cr := inr.size.y * 0.18
	var fb := StyleBoxFlat.new()
	fb.bg_color = bot
	fb.set_corner_radius_all(int(cr))
	draw_style_box(fb, inr)
	var ft := StyleBoxFlat.new()
	ft.bg_color = top
	ft.corner_radius_top_left = int(cr)
	ft.corner_radius_top_right = int(cr)
	draw_style_box(ft, Rect2(inr.position, Vector2(inr.size.x, my - inr.position.y)))
	draw_rect(Rect2(inr.position.x + 6, my - 2, inr.size.x - 12, 4), Color(face, 0.9))
	if lit > 0.0:
		draw_rect(Rect2(inr.position.x + 10, inr.position.y + 5, inr.size.x - 20, 3), Color(1, 1, 1, 0.22 * lit))
	# rivets
	for cx in [r.position.x + 16.0, r.end.x - 16.0]:
		draw_circle(Vector2(cx, r.get_center().y), 5.0, Color("#22161d"))
		draw_circle(Vector2(cx - 1, r.get_center().y - 1), 3.6, Color("#d2c3cb"))
	var f2 := _fit(txt, m.metal, fs, inr.size.x - 40)
	_gild(Vector2(r.get_center().x, r.get_center().y + f2 * 0.36), txt, m.metal, f2, true)

func _draw_over() -> void:
	if OVER_V2 and R.overgod < 0 and not _sd():
		_draw_over_v2()
		return
	_draw_back()
	var won: bool = R.winner == 0
	if R.overgod >= 0:
		# the night sky: an Overgod too big to fit on screen
		draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.02, 0.08, 0.9))
		for i in 60:
			var sp := Vector2(fmod(i * 97.3, VW), fmod(i * 53.7, VH * 0.6))
			draw_circle(sp, 1.0 + (i % 3), Color(1, 1, 1, 0.4 + 0.4 * sin(t_phase * 2.0 + i)))
		var god := ""
		for p in R.plants(R.overgod):
			if R.at(R.overgod, p).stage == 5:
				god = R.at(R.overgod, p).sp
		var art := _art(god if god != "" else "daisy", 5)
		if art != null:
			var h := VH * 1.9
			var w := h * art.get_width() / maxf(art.get_height(), 1)
			var rise := clampf(t_phase / 3.0, 0, 1)
			draw_texture_rect(art, Rect2(VW / 2 - w / 2, VH * 0.9 - h * 0.55 * rise, w, h), false, Color(0.7, 0.75, 1.0, 0.85))
		_t(Vector2(VW / 2, 200), "THE OVERGOD RISES", m.metal, 58, GOLD, true)
		_t(Vector2(VW / 2, 250), ("Your" if R.overgod == 0 else _rname() + "'s") + " Plant God lived. The sky is theirs now.", m.rocker, 20, BONE, true)
	else:
		_t(Vector2(VW / 2, 420), "VICTORY!" if won else ("DEFEAT" if R.winner == 1 else "A DRAW"), m.metal, 96, MINT if won else BLOOD, true)
		if _sd():
			_t(Vector2(VW / 2, 470), "the showdown against %s" % _rname(), m.rocker, 26, BONE, true)
		else:
			_t(Vector2(VW / 2, 490), "%d - %d against %s" % [R.score[0], R.score[1], _rname()], m.rocker, 30, BONE, true)
	if _sd():
		_draw_lane_result(118.0)
	# the two gardeners face off: the rival gloats or sulks, yours cheers or slumps
	var bob := sin(t_phase * 3.0) * 6.0
	_draw_rival(Rect2(VW - 330, 500 + (bob if R.winner == 1 else 0.0), 320, 320), "won" if R.winner == 1 else ("lost" if won else ""), Color.WHITE, true)
	_draw_you(Rect2(10, 560 + (bob if won else 0.0), 320, 320), false, Color(1, 1, 1) if won or R.winner == 2 else Color(0.7, 0.66, 0.75))
	_panel(Rect2(VW / 2 - 190, 880, 380, 110), GOLD)
	_t(Vector2(VW / 2, 930), "+%d Mulch" % reward, m.metal, 46, GOLD, true)
	_t(Vector2(VW / 2, 972), "for the Merch Stand", m.rocker, 18, BONE, true)
	if gift_card != "":
		var gt := "B-SIDE EARNED: " + str(B.card(gift_card).get("name", gift_card)).to_upper()
		_t(Vector2(VW / 2, 860), gt, m.rocker, _fit(gt, m.rocker, 22, VW - 40), Color("#7fd08a"), true)
	_panel(Rect2(VW / 2 - 150, 1040, 300, 80), LILAC)
	_t(Vector2(VW / 2, 1094), "PLAY AGAIN", m.metal, 40, BONE, true)
	if match_text != "":
		_panel(LOG_R, GOLD if log_copied > 0.0 else LILAC, 0.9, 14)
		_t(LOG_R.get_center() + Vector2(0, 9), "COPIED: PASTE IT IN THE CHAT" if log_copied > 0.0 else "COPY MATCH LOG", m.rocker, 22 if log_copied <= 0.0 else 18, BONE, true)

func _draw_over_v2() -> void:
	var a := _over_area()
	var wide := _over_wide()
	var cx := a.get_center().x
	var won: bool = R.winner == 0
	var draw_game: bool = R.winner == 2
	var hot := Color("#ffd36b") if won else (BONE if draw_game else Color("#ff5a4a"))
	# a slow fan of light behind the title: gold for a win, a cold red one for a loss
	var tc := Vector2(cx, 300.0 if wide else 330.0)
	var nr := 18
	for i in nr:
		var a0 := t_phase * (0.12 if not m.reduce_motion else 0.0) + TAU * i / nr
		var ray := PackedVector2Array([tc, tc + Vector2.from_angle(a0) * 1400.0, tc + Vector2.from_angle(a0 + TAU / nr * 0.45) * 1400.0])
		draw_colored_polygon(ray, Color(hot, 0.07 if won else 0.04))
	draw_circle(tc, 230.0, Color(hot, 0.06))
	# back socket
	var bc := _over_back_c()
	var bs := 1.15 if wide else 1.0
	_socket(bc, 74.0 * bs)
	_back_arrow(bc, 44.0 * bs)
	# title
	var title := "VICTORY!" if won else ("DEFEAT" if R.winner == 1 else "A DRAW")
	var tfs := 150 if wide else 112
	var ty := 290.0 if wide else 330.0
	if won:
		_gild(Vector2(cx, ty), title, m.metal, tfs, true)
	else:
		_tout(Vector2(cx, ty), title, m.metal, tfs, hot)
	# the score as round pips: yours left, the rival's right
	var sy := ty + (70.0 if wide else 64.0)
	var pw := _tex("battle/ui/pip_won_64.png")
	var pl := _tex("battle/ui/pip_lost_64.png")
	var pe := _tex("battle/ui/pip_empty_64.png")
	var need := B.to_win()
	var ps := 44.0 if wide else 38.0
	var gap := ps + 8.0
	var mid_w := 150.0 if wide else 120.0
	_tout(Vector2(cx, sy + ps * 0.36), "%d - %d" % [R.score[0], R.score[1]], m.metal, int(ps * 1.15), BONE)
	for sd in [0, 1]:
		for i in need:
			var got: bool = i < int(R.score[sd])
			var c := Vector2(cx - mid_w / 2.0 - ps / 2.0 - i * gap, sy) if sd == 0 else Vector2(cx + mid_w / 2.0 + ps / 2.0 + i * gap, sy)
			var tx: Texture2D = (pw if sd == 0 else pl) if got else pe
			if tx != null:
				draw_texture_rect(tx, Rect2(c - Vector2(ps, ps) / 2.0, Vector2(ps, ps)), false)
			else:
				draw_circle(c, ps * 0.4, (YOU_COL if sd == 0 else RIVAL_COL) if got else Color(0.1, 0.06, 0.12))
			if got and SIDE_CUES:
				_pip_mark(c, ps * 0.26, sd == 0)
	_t(Vector2(cx, sy + ps + 26.0), "against %s, %s band" % [_rname(), B.ARCHETYPES[_rarch()].name], m.rocker, 26 if wide else 22, BONE, true)
	# the two gardeners face off: the rival gloats or sulks, yours cheers or slumps
	var bob := sin(t_phase * 3.0) * 6.0 if not m.reduce_motion else 0.0
	var gs := minf(560.0, a.size.x * 0.24) if wide else 300.0
	var yr: Rect2
	var rr: Rect2
	if wide:
		yr = Rect2(a.position.x + a.size.x * 0.15 - gs / 2.0, 420.0 + (bob if won else 0.0), gs, gs)
		rr = Rect2(a.end.x - a.size.x * 0.15 - gs / 2.0, 420.0 + (bob if R.winner == 1 else 0.0), gs, gs)
	else:
		yr = Rect2(14, 560 + (bob if won else 0.0), gs, gs)
		rr = Rect2(VW - 14 - gs, 520 + (bob if R.winner == 1 else 0.0), gs, gs)
	_draw_rival(rr, "won" if R.winner == 1 else ("lost" if won else ""), Color.WHITE, true)
	_draw_you(yr, false, Color(1, 1, 1) if won or draw_game else Color(0.7, 0.66, 0.75))
	if wide:
		_wing_plate(Vector2(yr.get_center().x, yr.end.y - gs * 0.08), "YOU", "%s band" % B.ARCHETYPES[arch].name, YOU_COL)
		_wing_plate(Vector2(rr.get_center().x, rr.end.y - gs * 0.08), _rname().to_upper(), "%s band" % B.ARCHETYPES[_rarch()].name, RIVAL_COL.lerp(Color.WHITE, 0.25))
	# the reward in a socket, as on the Merch Stand
	var mc := Vector2(cx, 640.0 if wide else 870.0)
	var md := 150.0 if wide else 130.0
	_socket(mc, md)
	_gild(mc + Vector2(0, md * 0.12), "+%d" % reward, m.metal, int(md * 0.34), true)
	_tout(mc + Vector2(0, md * 0.5 + 30.0), "MULCH", m.rocker, 30 if wide else 26, GOLD)
	_t(mc + Vector2(0, md * 0.5 + 60.0), "for the Merch Stand", m.body, 22 if wide else 19, BONE, true)
	if gift_card != "":
		var gt := "B-SIDE EARNED: " + str(B.card(gift_card).get("name", gift_card)).to_upper()
		_tout(mc + Vector2(0, -md * 0.5 - 26.0), gt, m.rocker, _fit(gt, m.rocker, 28 if wide else 22, (700.0 if wide else VW - 40)), Color("#7fd08a"))
	_forge_btn(_over_again_r(), "PLAY AGAIN" if story.is_empty() else "CONTINUE", Color("#8f1d24"), 50 if wide else 44)
	if match_text != "":
		var lr := _over_log_r()
		_forge_btn(lr, "COPIED: PASTE IT IN THE CHAT" if log_copied > 0.0 else "COPY MATCH LOG", Color("#4a3a52") if log_copied <= 0.0 else Color("#6b5a20"), 24, 0.6)

# ------------------------------------------------------------------ GARDEN WAR fight feel (Nero 14 Dec 18:33-18:37)

## Where each Skulled One sits: you bottom-left, the rival top-right (the busts beside the fence).
func _skull_pos(s: int) -> Vector2:
	return Vector2(78, 538) if s == 0 else Vector2(VW - 90, 450)

## A swing in the war: wrestlers lock up at the fence, shooters aim and snipe.
func _war_hit(e: Dictionary, fr: Dictionary, to: Dictionary) -> void:
	var a := _upos(fr)
	var b := _upos(to)
	fr.act = 1.0
	var base := {"sp": fr.sp, "a": a, "b": b, "t": 0.0, "to": e.to, "hp": e.hp, "amt": e.amt, "big": false, "side": fr.side, "kill": false}
	if B.role(str(fr.sp)) == "shooter":
		base["war"] = "snipe"
		base["dur"] = 0.8
		_shout(fr, "shooter", 0.1)
	else:
		base["war"] = "grapple"
		base["dur"] = 0.62
		fr.grip = 1.0
		fr.gdir = (b - a) * 0.5
		to.grip = 1.0
		to.gdir = (a - b) * 0.5
		_shout(fr, "wrestler", 0.12)
	shots.append(base)
	_sfx("q_tap", 0.3)

func _draw_war_shot(sh: Dictionary) -> void:
	var u := clampf(sh.t / sh.dur, 0.0, 1.0)
	var a: Vector2 = sh.a
	var b: Vector2 = sh.b
	var col: Color = TYPE_COL[D.SPECIES[sh.sp].type]
	var rc: Color = Color("#ff5050") if int(sh.side) == 1 else GOLD
	match str(sh.war):
		"brawl":
			# dust cloud and strain lines once the invader has landed on its target
			var pre: float = sh.get("pre", 0.0)
			if sh.t < pre:
				return
			var q := clampf((sh.t - pre) / maxf(sh.dur - pre, 0.01), 0.0, 1.0)
			var s3 := sin(q * PI)
			var mid := a.lerp(b, 0.55)
			draw_circle(mid, 22.0 + 18.0 * s3, Color(Color("#c8a878"), 0.16 * s3))
			if q < 0.62:
				# wind-up: tension lines gather on the striker
				var w := q / 0.62
				for i in 5:
					var d := Vector2.from_angle(i * TAU / 5.0 + q * 3.0)
					draw_line(a + d * lerpf(60.0, 26.0, w), a + d * lerpf(74.0, 34.0, w), Color(col.lerp(Color.WHITE, 0.4), 0.7 * w), 3.0)
			else:
				# the blow: speed streaks along the strike
				var w2 := (q - 0.62) / 0.38
				var dv := (b - a).normalized()
				var nv := Vector2(-dv.y, dv.x)
				for i in 4:
					var o := nv * (float(i) - 1.5) * 12.0
					var tip := a.lerp(b, 0.35 + 0.65 * w2) + o
					draw_line(tip - dv * (40.0 + 30.0 * w2), tip, Color(1, 1, 1, 0.75 * (1.0 - absf(float(i) - 1.5) / 2.5)), 4.0 - absf(float(i) - 1.5))
		"snipe":
			var aim := 0.62
			if u < aim:
				# the scope closes on a real target
				var k2 := u / aim
				var rr := lerpf(74.0, 24.0, k2 * k2)
				draw_line(a, b, Color(rc, 0.18 + 0.3 * k2), 2.0)
				draw_arc(b, rr, 0, TAU, 36, Color(rc, 0.95), 3.0)
				draw_arc(b, rr * 0.55, 0, TAU, 24, Color(rc, 0.5), 2.0)
				for i in 4:
					var d := Vector2.from_angle(i * PI / 2.0 + k2 * 0.8)
					draw_line(b + d * (rr - 10.0), b + d * (rr + 14.0), rc, 3.0)
				draw_circle(b, 3.5, rc)
			else:
				var k3 := (u - aim) / (1.0 - aim)
				var p := a.lerp(b, k3)
				var dv := (b - a).normalized()
				var bt := _tex("battle/fight/shoot/seed_bullet.png")
				if bt != null:
					draw_set_transform(boff + p * k, dv.angle(), Vector2(k, k))
					draw_texture_rect(bt, Rect2(-46, -22, 68, 32), false)
					draw_set_transform(boff, 0.0, Vector2(k, k))
					return
				draw_line(p, p - dv * 54.0, Color(1, 0.95, 0.75, 0.55), 5.0)
				draw_circle(p, 9.0, Color("#6a4a2a"))
				draw_circle(p, 6.0, col.lerp(Color("#c89a5a"), 0.5))
				draw_circle(p + Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.8))
				draw_arc(b, 24.0, 0, TAU, 24, Color(rc, 0.7 * (1.0 - k3)), 2.0)
		"grapple":
			var mid := a.lerp(b, 0.5)
			var s2 := sin(u * PI)
			draw_circle(mid, 26.0 + 16.0 * s2, Color(col, 0.16 * s2))
			for i in 7:
				var d := Vector2.from_angle(i * TAU / 7.0 + u * 7.0)
				draw_line(mid + d * (16.0 + 22.0 * s2), mid + d * (28.0 + 34.0 * s2), Color(BONE, 0.75 * s2), 3.0)
			if u > 0.45 and u < 0.75:
				_t(mid + Vector2(0, -44), "PINCH!" if int(sh.amt) % 2 == 0 else "CLINCH!", m.rocker, 18, Color(BONE, s2), true)
			if randf() < 0.3:
				_emit(mid + Vector2(randf_range(-20, 20), 10), 1, "dirt", [Color("#5a3a2a")], 200, 180, 0.7)
		"breach":
			# over the fence, straight at the rival Skulled One
			var h := -240.0
			var p := a.lerp(b, u) + Vector2(0, h * 4.0 * u * (1.0 - u))
			for i in 6:
				var uu := maxf(0.0, u - i * 0.04)
				draw_circle(a.lerp(b, uu) + Vector2(0, h * 4.0 * uu * (1.0 - uu)), (12 - i) * 1.1, Color(col, 0.3 - i * 0.045))
			var tex := _prop(PROP.get(sh.sp, ""))
			if tex != null:
				draw_set_transform(boff + p * k, u * 12.0, Vector2(k, k))
				draw_texture_rect(tex, Rect2(-36, -36, 72, 72), false)
				draw_set_transform(boff, 0.0, Vector2(k, k))
			else:
				draw_circle(p, 16.0, col)
				draw_circle(p, 9.0, BONE)

func _skull_land(sh: Dictionary) -> void:
	var o: int = int(sh.o)
	skull_live[o] = maxi(0, int(skull_live[o]) - int(sh.amt))
	skull_shake[o] = 1.0
	var p := _skull_pos(o)
	_emit(p, 30, "spark", [BLOOD, GOLD, BONE], 340, 80, 1.2)
	_float(p + Vector2(0, -80), "-%d" % int(sh.amt), Color("#ff6a6a"), true)
	shake = maxf(shake, 0.3)
	_sfx("crack", 0.1)

## Skulled One health under each bust.
func _draw_skulls() -> void:
	if not B.war() or phase in ["pick", "over"]:
		return
	for i in 2:
		var c := _skull_pos(i)
		var w := 156.0
		var r := Rect2(clampf(c.x - w / 2.0, 6.0, VW - 6.0 - w), c.y + (90.0 if i == 0 else 92.0), w, 26)
		r.position += Vector2(sin(t_phase * 60.0) * 5.0 * skull_shake[i], 0)
		var col: Color = MINT if i == 0 else Color("#ff6b6b")
		_panel(r.grow(3), col, 0.95, 8)
		_bar(Rect2(r.position + Vector2(30, 6), Vector2(r.size.x - 38, 14)), float(skull_live[i]) / maxf(1.0, float(B.SKULL_HP)), col)
		draw_circle(r.position + Vector2(15, 13), 9.0, BONE)
		draw_circle(r.position + Vector2(12, 12), 2.2, Color("#1a0d14"))
		draw_circle(r.position + Vector2(18, 12), 2.2, Color("#1a0d14"))
		draw_rect(Rect2(r.position + Vector2(11, 17), Vector2(8, 4)), Color("#1a0d14"))
		_t(r.position + Vector2(r.size.x / 2.0 + 15, 20), "%d / %d" % [int(skull_live[i]), B.SKULL_HP], m.metal, 17, Color("#fff4e0"), true)

func _shout(u: Dictionary, kind: String, chance: float) -> void:
	if shout_cd > 0.0 or randf() > chance or shouts.size() >= 3 or m.reduce_motion:
		return
	var pool: Array = CRIES.get(kind, [])
	if pool.is_empty():
		return
	shout_cd = 1.4
	_say(u, str(pool[randi() % pool.size()]), 0.0)

func _say(u: Dictionary, text: String, delay: float) -> void:
	var uid := -1
	for k2 in units.keys():
		if units[k2] == u:
			uid = int(k2)
	shouts.append({"uid": uid, "p": _upos(u), "text": text, "t": -delay, "life": 2.0, "side": int(u.side),
		"small": int(u.stage) <= 0, "shown": 0})

## The fallen curse; sometimes a bedmate answers.
func _curse(uid: int) -> void:
	var u: Dictionary = units.get(uid, {})
	if u.is_empty() or B.is_flower(str(u.sp)):
		return
	var n_side := 0
	for s2 in shouts:
		if int(s2.side) == int(u.side):
			n_side += 1
	if n_side >= 2 or randf() > 0.7:
		return
	_say(u, str(CURSES[randi() % CURSES.size()]), 0.35)
	if randf() < 0.45:
		var mates: Array = []
		for v in units.values():
			if v != u and not v.dead and int(v.side) == int(u.side) and not B.is_flower(str(v.sp)):
				mates.append(v)
		if not mates.is_empty():
			_say(mates[randi() % mates.size()], str(REPLIES[randi() % REPLIES.size()]), 1.5)

func _tick_war(dt: float) -> void:
	shout_cd = maxf(0.0, shout_cd - dt)
	for i in 2:
		skull_shake[i] = maxf(0.0, skull_shake[i] - dt * 2.5)
	if B.war() and phase != "fight" and R != null:
		skull_live = [int(R.skull[0]), int(R.skull[1])]
	for ws in war_sprites:
		ws.t += dt
		ws.rot += float(ws.vr) * dt
	war_sprites = war_sprites.filter(func(ws): return ws.t < ws.life)
	for wk in walkers:
		if wk.get("leave", false):
			continue
		if wk.t >= 0.45 and fmod(wk.t, 0.9) < dt:
			_war_sprite("walkoff/huff_puff", _cell(int(wk.side), wk.pos).get_center() + Vector2(wk.dx * maxf(0.0, wk.t - 0.45) * 140.0 - wk.dx * 40.0, -10), 0.6, 50.0, 90.0, 0.0, wk.dx < 0.0)
	for bm in war_beams:
		bm.t += dt
	war_beams = war_beams.filter(func(bm): return bm.t < 1.0)
	for wk in walkers:
		wk.t += dt
	walkers = walkers.filter(func(wk): return wk.t < (LEAVE_LIFE if wk.get("leave", false) else 3.6))
	for s2 in shouts:
		s2.t += dt
		if s2.t < 0.0:
			continue
		var txt: String = s2.text
		var n := mini(int(s2.t * 30.0), txt.length())
		while int(s2.shown) < n:
			s2.shown += 1
			var ch := txt[int(s2.shown) - 1]
			if ch in " .,!?'" or int(s2.shown) % 2 == 0:
				continue
			_pblip(bool(s2.small), ch, int(s2.uid) if s2.get("wk") == null else int(s2.wk.uid))
	shouts = shouts.filter(func(s2): return s2.t < float(s2.life) + float(s2.text.length()) / 30.0)

## Keyboard voices (Nero 18:37): buds squeak small, grown plants growl rough. tools/plant_voices.py.
func _pblip(small: bool, ch: String, seed: int) -> void:
	if pvoice.is_empty():
		for i in 3:
			var p := AudioStreamPlayer.new()
			p.bus = &"Voice" if AudioServer.get_bus_index(&"Voice") >= 0 else &"Master"
			add_child(p)
			pvoice.append(p)
	var code := ch.unicode_at(0)
	var file := "bud" if small else ("rough" if absi(seed) % 2 == 0 else "rough2")
	var path := "res://assets/battle/voices/kv_%s_%d.wav" % [file, code % 3]
	if not ResourceLoader.exists(path):
		return
	var steps := [0, 3, 5, 7, 3, 0, -2]
	var semis := float(steps[code % steps.size()]) + float(absi(seed) % 5) - 2.0
	for p in pvoice:
		if not p.playing:
			p.stream = load(path)
			p.volume_db = -9.0 if small else -7.0
			p.pitch_scale = pow(2.0, semis / 12.0) * randf_range(0.985, 1.015)
			p.play()
			return

## Light from the sky on healed plants, and the buds walking off (drawn under the numbers).
func _draw_war_back() -> void:
	for ws in war_sprites:
		var u: float = ws.t / ws.life
		var sz: float = lerpf(ws.s0, ws.s1, 1.0 - pow(1.0 - u, 3.0))
		var a := clampf((1.0 - u) * 2.5, 0.0, 1.0)
		draw_set_transform(boff + ws.p * k, ws.rot, Vector2(k * (-1.0 if ws.flip else 1.0), k))
		draw_texture_rect(ws.tex, Rect2(-sz / 2.0, -sz / 2.0, sz, sz), false, Color(1, 1, 1, a))
		draw_set_transform(boff, 0.0, Vector2(k, k))
	for bm in war_beams:
		var a: float = clampf(1.0 - bm.t / 1.0, 0.0, 1.0) * clampf(bm.t / 0.12, 0.0, 1.0)
		var p: Vector2 = bm.p
		var top := Vector2(p.x, -20)
		var sbt := _tex("battle/fight/heal/sunbeam.png")
		if sbt != null:
			draw_texture_rect(sbt, Rect2(p.x - 70, -20, 140, p.y + 60), false, Color(1, 1, 1, a))
			continue
		draw_colored_polygon(PackedVector2Array([top + Vector2(-22, 0), top + Vector2(22, 0), p + Vector2(58, 26), p + Vector2(-58, 26)]), Color(1.0, 0.95, 0.7, 0.22 * a))
		draw_colored_polygon(PackedVector2Array([top + Vector2(-8, 0), top + Vector2(8, 0), p + Vector2(24, 20), p + Vector2(-24, 20)]), Color(1.0, 1.0, 0.92, 0.35 * a))
		draw_set_transform(boff + (p + Vector2(0, 30)) * k, 0.0, Vector2(k, k * 0.35))
		draw_arc(Vector2.ZERO, 56.0 + 20.0 * bm.t, 0, TAU, 32, Color(1, 0.92, 0.6, 0.8 * a), 5.0)
		draw_set_transform(boff, 0.0, Vector2(k, k))
		for i in 7:
			var f := fmod(bm.t * 1.6 + i * 0.143, 1.0)
			var q := top.lerp(p, f) + Vector2(sin(i * 2.3 + bm.t * 5.0) * 26.0 * f, 0)
			draw_circle(q, 3.0 + 2.0 * f, Color(1, 1, 0.85, 0.8 * a))
	for wk in walkers:
		if wk.get("leave", false):
			continue
		if wk.t < 0.0:
			continue
		var pop := clampf(wk.t / 0.45, 0.0, 1.0)
		var walk := maxf(0.0, wk.t - 0.45)
		var off := Vector2(wk.dx * walk * 140.0, -absf(sin(walk * 9.0)) * 9.0)
		var c := _cell(int(wk.side), wk.pos).get_center() + off
		if wk.t < 0.5:
			if wk.t < 0.05:
				_emit(c, 14, "spark", [Color("#e8ffe8"), MINT], 160, 60, 0.8)
		var wf := _tex("battle/fight/walk/%s_walk_%s.png" % [wk.sp, "a" if int(walk * 6.0) % 2 == 0 else "b"])
		if wf != null and walk > 0.0:
			var ws2 := 110.0
			draw_set_transform(boff + (c + Vector2(0, 14)) * k, 0.0, Vector2(k * (1.0 if wk.dx > 0.0 else -1.0), k))
			draw_texture_rect(wf, Rect2(-ws2 / 2.0, -ws2 + 30, ws2, ws2), false)
			draw_set_transform(boff, 0.0, Vector2(k, k))
		else:
			_draw_plant(int(wk.side), wk.pos, str(wk.sp), "", 0, off + Vector2(0, 10), 0.0, pop, 0.8)
		# a little rain cloud over the sulking bud
		var cc := c + Vector2(0, -78)
		var cl := _tex("battle/fight/walkoff/sulky_cloud.png")
		if cl != null:
			draw_texture_rect(cl, Rect2(cc - Vector2(40, 40), Vector2(80, 80)), false, Color(1, 1, 1, pop))
			continue
		for j in 3:
			draw_circle(cc + Vector2(-16 + j * 16, -4 * (j % 2)), 13.0, Color("#4a4250", 0.9 * pop))
		for j in 3:
			var ry := fmod(wk.t * 2.5 + j * 0.33, 1.0)
			draw_line(cc + Vector2(-12 + j * 12, 10 + ry * 26), cc + Vector2(-14 + j * 12, 18 + ry * 26), Color("#8fb0d0", 0.8 * pop), 2.0)

func _draw_shouts() -> void:
	for s2 in shouts:
		if s2.t < 0.0 or int(s2.shown) <= 0:
			continue
		var p: Vector2 = s2.p
		if s2.get("wk") != null and s2.wk.get("leave", false):
			p = _cell(int(s2.wk.side), s2.wk.pos).get_center() + _leave_off(s2.wk) + Vector2(0, -40)
		elif s2.get("wk") != null:
			var wk: Dictionary = s2.wk
			var walk := maxf(0.0, float(wk.t) - 0.45)
			p = _cell(int(wk.side), wk.pos).get_center() + Vector2(wk.dx * walk * 140.0, -60)
		elif units.has(int(s2.uid)) and not units[int(s2.uid)].dead:
			p = _upos(units[int(s2.uid)])
		var end_t: float = float(s2.life) + float(s2.text.length()) / 30.0
		var a := clampf((end_t - float(s2.t)) / 0.3, 0.0, 1.0)
		var txt: String = str(s2.text).substr(0, int(s2.shown))
		var fs := 17 if s2.small else 19
		var font: Font = m.rocker
		var w := font.get_string_size(str(s2.text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 22.0
		var r := Rect2(clampf(p.x - w / 2.0, 8.0, VW - 8.0 - w), p.y - 120.0, w, 36)
		var bg := Color("#f6eedc", 0.96 * a) if s2.small else Color("#efe2c8", 0.97 * a)
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(12)
		sb.border_color = Color("#2a1a2a", a)
		sb.set_border_width_all(3)
		draw_style_box(sb, r)
		var tx := clampf(p.x, r.position.x + 14.0, r.end.x - 14.0)
		draw_colored_polygon(PackedVector2Array([Vector2(tx - 8, r.end.y - 2), Vector2(tx + 8, r.end.y - 2), Vector2(tx, r.end.y + 14)]), bg)
		_t(Vector2(r.position.x + 11, r.position.y + 25), txt, font, fs, Color("#2a1a2a", a))

## GARDEN WAR marks between fights: each plant's role, its scar, and the combos that light it
## (THE LINE column, twins, choir, lone blight). Nero 18:27: "Combos should be rewarded" and visible.
func _draw_war_marks() -> void:
	var pulse := 0.6 + 0.4 * sin(t_phase * 4.0)
	for s in 2:
		for x in B.COLS:
			if R.trio(s, x):
				var top := _cell(s, Vector2i(x, 0))
				var bot := _cell(s, Vector2i(x, B.ROWS - 1))
				var col := top.merge(bot).grow(4)
				draw_rect(col, Color(GOLD, 0.10 * pulse))
				draw_rect(col, Color(GOLD, 0.85 * pulse), false, 4.0)
				var lr := Rect2(col.get_center().x - 46, (col.position.y - 22) if s == 0 else (col.end.y - 2), 92, 22)
				_panel(lr, GOLD, 0.95, 8)
				_t(lr.get_center() + Vector2(0, 6), "THE LINE", m.rocker, 14, Color("#2a1a12"), true)
		for p in R.plants(s):
			var c: Dictionary = R.at(s, p)
			var r := _cell(s, p)
			var ro := B.role(str(c.sp))
			_role_glyph(ro, r.position + Vector2(16, 16), 11.0, MINT if s == 0 else Color("#ff8a8a"))
			if int(c.get("downs", 0)) > 0:
				for j in int(c.downs):
					var q := Vector2(r.end.x - 18 - j * 10, r.position.y + 10)
					draw_line(q, q + Vector2(8, 16), Color("#ff4a4a"), 3.0)
			if B.is_flower(str(c.sp)):
				continue
			var cb: Dictionary = R.combo_bonus(s, p)
			var tag := ""
			var tc := GOLD
			if cb.pair:
				tag = "TWINS x%.1f" % B.PAIR_K
				tc = Color("#c8b27a")
			elif int(cb.choir) > 0:
				tag = "CHOIR +%d" % int(cb.choir)
				tc = Color("#9fd0ff")
			elif cb.blight:
				tag = "LONE +%d/+%d" % [B.BLIGHT_ATK, B.BLIGHT_HP]
				tc = Color("#c58aff")
				draw_circle(r.get_center(), r.size.x * 0.46, Color(tc, 0.10 * pulse))
			if tag != "":
				var tw: float = m.rocker.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 12
				var tr := Rect2(r.get_center().x - tw / 2, r.position.y - 4, tw, 18)
				_panel(tr, tc, 0.9, 6)
				_t(tr.get_center() + Vector2(0, 5), tag, m.rocker, 12, Color("#1a0d14"), true)

## Code-drawn role marks: wrestler = fist, shooter = crosshair, supporter = sun.
func _role_glyph(ro: String, c: Vector2, rr: float, col: Color) -> void:
	draw_circle(c, rr + 3, Color(0.06, 0.03, 0.08, 0.85))
	match ro:
		"wrestler":
			draw_rect(Rect2(c - Vector2(rr * 0.6, rr * 0.35), Vector2(rr * 1.2, rr * 0.9)), col)
			for i in 3:
				draw_circle(c + Vector2(-rr * 0.4 + i * rr * 0.4, -rr * 0.4), rr * 0.24, col)
		"shooter":
			draw_arc(c, rr * 0.7, 0, TAU, 20, col, 2.0)
			draw_line(c - Vector2(rr, 0), c + Vector2(rr, 0), col, 2.0)
			draw_line(c - Vector2(0, rr), c + Vector2(0, rr), col, 2.0)
		_:
			draw_circle(c, rr * 0.42, col)
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0)
				draw_line(c + d * rr * 0.6, c + d * rr, col, 2.0)

func _mosh_card(id: String) -> bool:
	if not R.mosh_ready(0):
		return false
	if id == "fuse":
		return true
	if not id.begins_with("sow_"):
		return false
	for p in R.plants(0):
		if R.fuse_from_hand(0, p) == id.substr(4):
			return true
	return false

func _war_sprite(name: String, p: Vector2, life: float, s0: float, s1: float, vr := 0.0, flip := false) -> void:
	if m.reduce_motion and s1 > 120.0:
		return
	var t := _tex("battle/fight/%s.png" % name)
	if t != null:
		war_sprites.append({"tex": t, "p": p, "t": 0.0, "life": life, "s0": s0, "s1": s1, "rot": randf() * TAU if vr != 0.0 else 0.0, "vr": vr, "flip": flip})

## Painted plant parts (art desk 3) pinched off in a grapple, thrown across the screen.
func _throw_parts(p: Vector2, sp: String, n: int, sc := 1.0) -> void:
	var opts: Array = WR_PART.get(sp, ["leaf", "bark"])
	for i in n:
		var t := _tex("battle/fight/wrestle/wr_%s.png" % opts[i % opts.size()])
		if t == null:
			continue
		var v := Vector2(randf_range(-1.0, 1.0) * 760.0, -randf_range(520.0, 820.0))
		fx.append({"p": p, "v": v, "t": 0.0, "life": randf_range(1.1, 1.5), "col": Color.WHITE, "sz": randf_range(2.0, 2.6),
			"kind": "part", "rot": randf() * TAU, "vr": randf_range(-11, 11), "tex": t, "g": 1300.0})
		fx.back().sz *= sc

## ---- PC wide layout helpers (wing art and the big gardeners) ----
## The garden behind the board, stretched across the whole window and dimmed, so the sides read as the
## same place; a soft shadow sets the board apart.
var _edge_cache := {}
## average colour of a texture's top and bottom rows (cached), for seamless tall-phone bands
func _edge_cols(t: Texture2D) -> Array:
	var key := t.resource_path
	if _edge_cache.has(key):
		return _edge_cache[key]
	var im := t.get_image()
	var res := [Color("#140c18"), Color("#140c18")]
	if im != null:
		if im.is_compressed():
			im.decompress()
		for e in 2:
			var y := 0 if e == 0 else im.get_height() - 1
			var acc := Color(0, 0, 0, 0)
			var n := 0
			for x in range(0, im.get_width(), 8):
				acc += im.get_pixel(x, y)
				n += 1
			res[e] = Color(acc.r / n, acc.g / n, acc.b / n)
	_edge_cache[key] = res
	return res

func _draw_speed_skip() -> void:
	var fast := _speed() > 1.0
	var u := _uik() * (1.3 if _wide_land() else 1.0)
	if BTN_FORGED:
		# UI/UX pass 21 Dec: forged buttons like PLAY AGAIN (were flat lilac boxes); 2x glows gold
		_forge_btn(SPEED_R, "2x" if fast else "1x", Color("#8a6a1c") if fast else Color("#4a3a52"), int(34 * u), 1.0 if fast else 0.5)
		_forge_btn(SKIP_R, "SKIP", Color("#4a3a52"), int(26 * u), 0.5)
		return
	_panel(SPEED_R, GOLD if fast else LILAC, 0.95, 18)
	_t(SPEED_R.get_center() + Vector2(0, 12 * u), "2x" if fast else "1x", m.metal, int(34 * u), GOLD if fast else BONE, true)
	_panel(SKIP_R, LILAC, 0.95, 18)
	_t(SKIP_R.get_center() + Vector2(0, 9 * u), "SKIP", m.rocker, int(24 * u), BONE, true)

func _draw_wings_back() -> void:
	var t := _tex("battle/field/field_back.jpg")
	if t == null:
		t = _tex("battle/board_portrait.png")
	var full := Rect2(-wing, 0, VW + wing + wr, vh_full)
	if t != null:
		var ts := t.get_size()
		var sh := ts.x * full.size.y / full.size.x
		var tint := Color(0.42, 0.38, 0.46)
		if _wide_land():
			tint = Color(0.78, 0.74, 0.82)
		elif (phase == "pick" and _pick_wide()) or (phase == "over" and _over_wide()):
			tint = Color(0.6, 0.56, 0.64)   # one hall across the screen, a touch darker so the banners lead
		draw_texture_rect_region(t, full, Rect2(0, ts.y * 0.62 - sh / 2.0, ts.x, sh), tint)
	else:
		draw_rect(full, Color("#140c18"))
	if _wide_land() or (phase == "pick" and _pick_wide()) or (phase == "over" and _over_wide()):
		return   # one garden across the whole screen: no board column, no side shading
	var dark := Color(0.02, 0.0, 0.04, 0.0)
	var edge := Color(0.02, 0.0, 0.04, 0.55)
	for sd in [-1.0, 1.0]:
		var x0: float = 0.0 if sd < 0.0 else VW
		var x1: float = x0 + 70.0 * sd
		draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, VH), Vector2(x0, VH)]), PackedColorArray([edge, dark, dark, edge]))
	draw_rect(Rect2(-wing, 0, wing, vh_full), Color(0.02, 0.0, 0.04, 0.12))
	draw_rect(Rect2(VW, 0, wr, vh_full), Color(0.02, 0.0, 0.04, 0.12))
	if _pc() and not land_on:
		# the inspector wing: a dark panel at full height
		var ix := VW + _gap_w()
		draw_rect(Rect2(ix, -4, wr - _gap_w() + 8, vh_full + 8), Color(0.03, 0.015, 0.04, 0.9))
		draw_line(Vector2(ix, 0), Vector2(ix, vh_full), Color("#5d5459"), 3.0)

## You stand in the left wing, the rival in the right one, both facing the board, with a name plate.
func _draw_wing_gardeners(mood: String, hop: float) -> void:
	var s := minf(wing * 0.86, 560.0)
	var rr := Rect2(VW + wing / 2.0 - s / 2.0, 330.0 - hop, s, s)
	if _pc():
		var s2 := minf(_gap_w() * 0.9, 440.0)
		rr = Rect2(VW + _gap_w() / 2.0 - s2 / 2.0, 120.0 - hop, s2, s2)
	var yr := Rect2(-wing / 2.0 - s / 2.0, 470.0 - hop, s, s)
	_draw_rival(rr, mood, Color.WHITE, true)
	_draw_you(yr)
	_wing_plate(Vector2(rr.get_center().x, rr.position.y + rr.size.y * 0.8), _rname().to_upper(), "%s band" % B.ARCHETYPES[_rarch()].name, Color("#ff9a9a"))
	_wing_plate(Vector2(yr.get_center().x, yr.position.y + s * 0.8), "YOU", "%s band" % B.ARCHETYPES[arch].name, MINT)

## Horizontal layout, while the hand is put away (fight, round recap): the two gardeners stand big on the
## right, the rival high and you low, facing the board, each with a name plate.
func _draw_land_gardeners(mood: String, hop: float) -> void:
	var s := minf(wr * 0.42, vh_full * 0.5)
	var rr := Rect2(VW + wr * 0.72 - s / 2.0, 40.0 - hop, s, s)
	var yr := Rect2(VW + wr * 0.30 - s / 2.0, vh_full * 0.42 - hop, s, s)
	_draw_rival(rr, mood, Color.WHITE, true)
	_draw_you(yr)
	_wing_plate(Vector2(rr.get_center().x, rr.end.y - s * 0.12), _rname().to_upper(), "%s band" % B.ARCHETYPES[_rarch()].name, Color("#ff9a9a"))
	_wing_plate(Vector2(yr.get_center().x, yr.end.y - s * 0.12), "YOU", "%s band" % B.ARCHETYPES[arch].name, MINT)

## One-screen layout: the rival stands right of the board, high; you stand left of it, low; both above
## the hand row, facing the board.
func _draw_wide_gardeners(mood: String, hop: float) -> void:
	# full-width garden: you in the top-left corner, the rival in the top-right one, plates beside them
	var s := _wide_gs()
	var yr := Rect2(-wing + 14.0, 8.0 - hop, s, s)
	var rr := Rect2(VW + wr - 14.0 - s, 8.0 - hop, s, s)
	_draw_you(yr)
	_draw_rival(rr, mood, Color.WHITE, true)
	# Nero 20 Dec 15:00 "the purply metal plate looks bad": the names stand on their own now, no plate
	var room := (-VW / 2.0 * (WIDE_UI - 1.0) - 24.0) - (yr.end.x + 18.0)   # up to the scaled top bar
	if room > 120.0:
		_corner_name(Vector2(yr.end.x + 18.0, 58.0), room, "YOU", "%s band" % B.ARCHETYPES[arch].name, YOU_COL, false)
		_corner_name(Vector2(rr.position.x - 18.0, 58.0), room, _rname().to_upper(), "%s band" % B.ARCHETYPES[_rarch()].name, RIVAL_COL.lerp(Color.WHITE, 0.25), true)

func _wide_gs() -> float:
	return clampf(_ry() - 110.0, 120.0, 190.0)

## a name and its band in the top corner, gilded text with a dark halo (no plate)
func _corner_name(at: Vector2, room: float, nm: String, sub: String, col: Color, right: bool) -> void:
	var fs := _fit(nm, m.metal, int(44 * WIDE_UI / 1.35), room)
	var w: float = m.metal.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x: float = at.x - w if right else at.x
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 3)]:
		draw_string(m.metal, Vector2(x, at.y) + o, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.03, 0.0, 0.05, 0.85))
	draw_string(m.metal, Vector2(x, at.y), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	var ss := 24
	var w2: float = m.rocker.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x
	var x2: float = at.x - w2 if right else at.x
	draw_string(m.rocker, Vector2(x2, at.y + 34) + Vector2(1, 2), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, Color(0.03, 0.0, 0.05, 0.85))
	draw_string(m.rocker, Vector2(x2, at.y + 34), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, BONE)

func _corner_plate(r: Rect2, nm: String, sub: String, col: Color) -> void:
	var pq := _tex("battle/ui/plaque_glass_9slice.png")
	if pq != null:
		_nine(pq, r, [40, 40, 40, 40], 0.5, Color(1, 1, 1, 0.94))
	else:
		_panel(r, col, 0.9, 14)
	_t(Vector2(r.get_center().x, r.position.y + 36), nm, m.metal, _fit(nm, m.metal, 30, r.size.x - 30), col, true)
	_t(Vector2(r.get_center().x, r.position.y + 61), sub, m.rocker, 16, BONE, true)

func _wing_plate(top: Vector2, nm: String, sub: String, col: Color) -> void:
	var r := Rect2(top.x - 170.0, top.y, 340.0, 78.0)
	var pq := _tex("battle/ui/plaque_glass_9slice.png")
	if pq != null:
		_nine(pq, r, [40, 40, 40, 40], 0.5, Color(1, 1, 1, 0.94))
	else:
		_panel(r, col, 0.9, 14)
	_t(Vector2(r.get_center().x, r.position.y + 38), nm, m.metal, _fit(nm, m.metal, 32, r.size.x - 30), col, true)
	_t(Vector2(r.get_center().x, r.position.y + 64), sub, m.rocker, 17, BONE, true)

## Duel combos (Nero 19:20): when a pair goes off, it is loud.
var combos_shown := 0
func _tick_combos() -> void:
	if R == null:
		return
	if R.combo_log.size() < combos_shown:
		combos_shown = 0
	while combos_shown < R.combo_log.size():
		var cbe: Dictionary = R.combo_log[combos_shown]
		combos_shown += 1
		var mine: bool = int(cbe.s) == 0
		var col: Color = Color("#ff9a4a") if mine else Color("#ff5a6a")
		_float(Vector2(VW / 2.0, 640), "COMBO! " + str(cbe.name), col, true)
		var p: Vector2i = cbe.p
		if p.x >= 0:
			_emit(_cell(int(cbe.s), p).get_center(), 46, "spark", [col, GOLD, BONE], 460, 120, 1.3)
		flash = maxf(flash, 0.3)
		shake = maxf(shake, 0.35)
		hype = 1.0
		_sfx("legend_moment", 0.0)
		_buzz(60)


## PATCHES switch (Nero 19:26): a small forged plaque in the top-left corner of each patched square.
func _draw_patches() -> void:
	if not B.PATCHES or B.SHOWDOWN:
		return
	for s in 2:
		var pt: Dictionary = R.side[s].get("patches", {})
		for q in pt.keys():
			var r := _cell(s, q)
			var nm: String = str(B.PATCH_CARDS.get(pt[q], {}).get("short", "PATCH"))
			var w := 14.0 + nm.length() * 9.0
			var box := Rect2(r.position + Vector2(4, 4), Vector2(w, 22))
			draw_rect(box, Color(0.1, 0.06, 0.04, 0.85))
			draw_rect(box, GOLD if s == 0 else Color("#c87a7a"), false, 2.0)
			_t(box.position + Vector2(w / 2.0, 17), nm, m.rocker, 13, GOLD if s == 0 else Color("#ffb0a0"), true)

# ------------------------------------------------------------------ the Overgod rising (Nero 22:52)

## Nero 22:52: "Overgod super duper awesome cool animation". 7 seconds, tap skips:
## 0-1.3 the world stops: dark, a gold pillar bursts up from the Altar, the God glows, rings, the board shakes;
## 1.3 white flash and a roar; 1.3-4.2 a night sky in the band's colour, rotating god rays and a crown halo,
## the God rises from below and towers; 2.6+ THE OVERGOD RISES slams in letter by letter with shockwaves,
## lightning on both sides, pyro and confetti; then its name on a ribbon; 6.4+ fade to the result screen.
func _start_overgod() -> void:
	var s: int = R.overgod
	var sp := "daisy"
	var at := Vector2(VW / 2.0, 700.0)
	# Nero 20 Dec "Overgod image pre battle end sometimes is wrong": it took the first God found (or
	# the last when none stood on the Altar), flowers included. Now: the God that earned it, a fighter
	# on the Altar with the most God fights, before any other God
	var best := -1
	for p in R.plants(s):
		var c: Dictionary = R.at(s, p)
		if int(c.stage) != 5:
			continue
		var v := int(c.get("god_fights", 0)) * 10 + (100 if R.on_altar(s, p) else 0) + (0 if B.is_flower(c.sp) else 1000)
		if v > best:
			best = v
			sp = str(c.sp)
			at = _foot_rect(s, p).get_center()
	ogc = {"t": 0.0, "side": s, "sp": sp, "at": at, "beats": []}
	_sfx("slam", 0.0)

func _ogc_beat(n: String, t: float) -> bool:
	if float(ogc.t) >= t and not (n in ogc.beats):
		ogc.beats.append(n)
		return true
	return false

func _tick_overgod(dt: float) -> void:
	ogc.t = float(ogc.t) + dt
	var t: float = ogc.t
	if t < 1.3:
		shake = maxf(shake, 0.25 + t * 0.5)
	if _ogc_beat("thud2", 0.65):
		_sfx("slam", 0.0)
	if _ogc_beat("flash", 1.3):
		flash = 1.0
		shake = 1.2
		_sfx("lane/overgod_roar", 0.0)
		_sfx("lane/god_rise", 0.0)
		_buzz(60)
	if _ogc_beat("title", 2.6):
		_sfx("legend_moment", 0.0)
		_stage_fx("pyro", GOLD)
	if _ogc_beat("crowd", 3.4):
		_sfx("crowd", 0.0)
		_stage_fx("confetti", GOLD)
	if _ogc_beat("name", 4.6):
		_sfx("riff", 0.0)
	if t >= OGC_LEN:
		ogc = {}

func _draw_overgod() -> void:
	var t: float = ogc.t
	var sp: String = ogc.sp
	var at: Vector2 = ogc.at
	var tint: Color = TYPE_COL.get(str(D.SPECIES[sp].type), GOLD)
	var calm: bool = m.reduce_motion
	var out := clampf((OGC_LEN - t) / 0.8, 0.0, 1.0)   # the last 0.8 s fade into the result screen
	# 1) the world stops
	if t < 1.6:
		var u := clampf(t / 1.3, 0.0, 1.0)
		draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.04, 0.78 * u))
		var pw := 30.0 + 90.0 * u * u
		var top := at.y - (at.y + 60.0) * clampf(t / 0.5, 0.0, 1.0)
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - pw, at.y + 30), Vector2(at.x + pw, at.y + 30), Vector2(at.x + pw * 0.45, top), Vector2(at.x - pw * 0.45, top)]), Color(1.0, 0.85, 0.45, 0.35 * u))
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - pw * 0.3, at.y + 30), Vector2(at.x + pw * 0.3, at.y + 30), Vector2(at.x + pw * 0.12, top), Vector2(at.x - pw * 0.12, top)]), Color(1, 0.97, 0.85, 0.7 * u))
		for i in 4:
			var ru := fmod(t * 1.4 + i * 0.25, 1.0)
			draw_set_transform(boff + at * k, 0.0, Vector2(k, k * 0.42))
			draw_arc(Vector2.ZERO, 30.0 + ru * 260.0, 0, TAU, 48, Color(GOLD, (1.0 - ru) * 0.8 * u), 5.0)
			draw_set_transform(boff, 0.0, Vector2(k, k))
		for p in R.plants(int(ogc.side)):
			var c: Dictionary = R.at(int(ogc.side), p)
			if int(c.stage) == 5:
				_draw_plant(int(ogc.side), p, c.sp, c.sp2, c.stage, Vector2(0, -sin(t * 30.0) * 2.0 * u), u * 0.0, 1.0, 1.0 + 0.12 * u)
		# sparks pulled up the pillar
		for i in 26:
			var su := fmod(t * (0.8 + fmod(i * 0.37, 0.6)) + i * 0.071, 1.0)
			var sx := at.x + sin(i * 2.3 + t * 3.0) * (20.0 + 40.0 * (1.0 - su))
			draw_circle(Vector2(sx, at.y - su * (at.y + 40.0)), 2.0 + (i % 3), Color(1, 0.9, 0.6, (1.0 - su) * u))
	if t < 1.3:
		return
	# 2) the night sky
	var v := clampf((t - 1.3) / 0.25, 0.0, 1.0) * out
	for i in 24:
		var k0 := float(i) / 24.0
		var k1 := float(i + 1) / 24.0
		var c0 := Color(0.02, 0.01, 0.08).lerp(tint.darkened(0.55), pow(k0, 1.6))
		var c1 := Color(0.02, 0.01, 0.08).lerp(tint.darkened(0.55), pow(k1, 1.6))
		draw_polygon(PackedVector2Array([Vector2(0, VH * k0), Vector2(VW, VH * k0), Vector2(VW, VH * k1), Vector2(0, VH * k1)]),
			PackedColorArray([Color(c0, v), Color(c0, v), Color(c1, v), Color(c1, v)]))
	for i in 90:
		var stp := Vector2(fmod(i * 97.3, VW), fmod(i * 53.7, VH * 0.75))
		draw_circle(stp, 0.8 + (i % 3) * 0.7, Color(1, 1, 1, v * (0.35 + 0.45 * sin(t * 2.5 + i))))
	var cen := Vector2(VW / 2.0, VH * 0.42)
	# rotating god rays
	var rot := 0.0 if calm else t * 0.25
	for i in 16:
		var a0 := rot + i * TAU / 16.0
		draw_colored_polygon(PackedVector2Array([cen, cen + Vector2.from_angle(a0 - 0.07) * 1400.0, cen + Vector2.from_angle(a0 + 0.07) * 1400.0]), Color(tint.lightened(0.5), 0.07 * v))
	# the crown halo: gilded rings and spikes behind the God
	var hu := clampf((t - 1.6) / 0.9, 0.0, 1.0)
	var hr := 250.0 * (0.6 + 0.4 * (1.0 - pow(1.0 - hu, 3.0)))
	draw_arc(cen, hr, 0, TAU, 96, Color(GOLD, 0.85 * v * hu), 6.0)
	draw_arc(cen, hr * 0.9, 0, TAU, 96, Color(GOLD, 0.45 * v * hu), 2.0)
	draw_arc(cen, hr * 1.12, 0, TAU, 96, Color(tint.lightened(0.3), 0.4 * v * hu), 3.0)
	for i in 24:
		var a1 := -rot * 0.6 + i * TAU / 24.0
		var l1 := (34.0 if i % 2 == 0 else 18.0) * hu
		draw_colored_polygon(PackedVector2Array([cen + Vector2.from_angle(a1 - 0.05) * hr, cen + Vector2.from_angle(a1 + 0.05) * hr, cen + Vector2.from_angle(a1) * (hr + l1)]), Color(GOLD, 0.9 * v))
	# the God rises from below and towers
	var gt: Texture2D = _tex("quiet/tiers/%s_t5.png" % sp)
	if gt == null:
		# no painted God yet (or the rival's species you don't own): its God CG, else its board model
		for ext in ["png", "jpg"]:
			if gt == null:
				gt = _tex("quiet/tiers/%s_t5_cg.%s" % [sp, ext])
		if gt == null:
			gt = _model(sp, "", 5)
	if gt != null:
		var ru2 := clampf((t - 1.4) / 1.6, 0.0, 1.0)
		ru2 = 1.0 - pow(1.0 - ru2, 3.0)
		var gw := VW * (1.0 + 0.08 * clampf((t - 3.0) / 4.0, 0.0, 1.0))
		var gh := gw * gt.get_height() / maxf(1.0, gt.get_width())
		var gy := VH + 40.0 - (VH * 0.5 + gh * 0.55) * ru2
		var gr := Rect2(VW / 2.0 - gw / 2.0, gy, gw, gh)
		# rim glow: the same painting, gold, a little bigger, behind
		for g2 in 3:
			draw_texture_rect(gt, gr.grow(10.0 + g2 * 8.0), false, Color(1.0, 0.82, 0.4, 0.12 * v))
		draw_texture_rect(gt, gr, false, Color(1, 1, 1, v))
	# lightning on both sides
	if not calm and t > 2.4 and t < 6.2:
		for side_i in 2:
			var flick := fmod(t * 3.1 + side_i * 0.47, 1.0)
			if flick < 0.18:
				var x0 := 40.0 if side_i == 0 else VW - 40.0
				var pts := PackedVector2Array()
				var yy := 0.0
				var xx := x0
				var rs := int(t * 7.0) + side_i * 13
				while yy < VH * 0.55:
					pts.append(Vector2(xx, yy))
					yy += 40.0 + fmod(rs * 37.0, 30.0)
					xx = x0 + sin(rs * 1.7 + yy) * 45.0
					rs += 1
				draw_polyline(pts, Color(0.85, 0.8, 1.0, 0.9 * v), 4.0)
				draw_polyline(pts, Color(1, 1, 1, v), 1.5)
	# 3) the title, letter by letter
	var title := "THE OVERGOD RISES"
	var fs := 62
	var tw: float = m.metal.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if tw > VW - 30.0:
		fs = int(fs * (VW - 30.0) / tw)
		tw = m.metal.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x: float = VW / 2.0 - tw / 2.0
	var ty := 170.0
	for i in title.length():
		var ch := title[i]
		var cw: float = m.metal.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var lt := t - 2.6 - i * 0.055
		if lt > 0.0 and ch != " ":
			var sc := 1.0 + (0.0 if calm else 1.6 * exp(-lt * 14.0))
			var la := clampf(lt * 8.0, 0.0, 1.0) * out
			var cp := Vector2(x + cw / 2.0, ty)
			_t(cp + Vector2(3, 4), ch, m.metal, int(fs * sc), Color(0, 0, 0, 0.7 * la), true)
			_t(cp, ch, m.metal, int(fs * sc), Color(GOLD.lerp(Color.WHITE, clampf(1.0 - lt * 3.0, 0.0, 1.0)), la), true)
			if lt < 0.35 and not calm:
				draw_arc(cp + Vector2(0, -fs * 0.3), 10.0 + lt * 160.0, 0, TAU, 24, Color(1, 0.95, 0.8, (0.35 - lt) * 2.0 * out), 3.0)
		x += cw
	# 4) the name ribbon
	var nu := clampf((t - 4.6) / 0.35, 0.0, 1.0) * out
	if nu > 0.0:
		var nm := ("%s, Plant God of Destruction" % str(D.SPECIES[sp].common).capitalize()).to_upper()
		var rb := Rect2(VW / 2.0 - (VW / 2.0 - 30.0) * nu, 214.0, (VW - 60.0) * nu, 46.0)
		draw_rect(rb, Color(0.1, 0.02, 0.1, 0.85 * nu))
		draw_rect(rb, Color(GOLD, nu), false, 2.0)
		_t(Vector2(VW / 2.0, 246.0), nm, m.rocker, _fit(nm, m.rocker, 24, VW - 90.0), Color(BONE, nu), true)
		var who := "Your God lived. The sky is yours." if int(ogc.side) == 0 else "%s's God lived. The sky is theirs." % _rname()
		_t(Vector2(VW / 2.0, 292.0), who, m.rocker, 20, Color(tint.lightened(0.5), nu), true)
	if t > OGC_LEN - 1.0:
		_t(Vector2(VW / 2.0, VH - 40.0), "tap to go on", m.rocker, 16, Color(BONE, 0.6 * out), true)

# ------------------------------------------------------------------ BRAWLS (Nero 15 Dec 00:38)

## The offset a plant is drawn at while it roams (leaping, brawling, knocked back).
func _roam(u: Dictionary) -> Vector2:
	return u.get("off", Vector2.ZERO) + u.get("knock", Vector2.ZERO)

## Anyone still out in the other garden (the round waits for them to walk home).
func _away() -> bool:
	for u in units.values():
		if not u.dead and (not u.get("hop", {}).is_empty() or u.get("off", Vector2.ZERO).length() > 1.0):
			return true
	return false

## Where an invader stands to fight a target: in front of it, on the fence side, a little to one side
## so two invaders on one plant don't stand inside each other.
func _brawl_spot(fr: Dictionary, to: Dictionary) -> Vector2:
	var toward := 1.0 if int(to.side) == 1 else -1.0   # rival garden is on top: you stand below it
	if FEEL:
		# 21 Dec fight feel: stand BESIDE the target (on the side you came from), not on top of it, so both
		# plants, both health bars and the blow between them read; sized to the square
		var cr := _cell(int(to.side), to.pos)
		var dx: float = _hpos(fr).x - _hpos(to).x
		var lr: float = signf(dx) if absf(dx) > 8.0 else (1.0 if int(fr.get("uid", 0)) % 2 == 0 else -1.0)
		return _hpos(to) + to.get("off", Vector2.ZERO) + Vector2(lr * cr.size.x * 0.4, toward * cr.size.y * 0.18)
	var slot := float(int(fr.get("uid", 0)) % 3 - 1) * 26.0
	return _hpos(to) + to.get("off", Vector2.ZERO) + Vector2(slot, toward * 34.0)

## Nero 00:46 "make each animation feel unique": every melee plant crosses in its own way.
## leap: a high jump. burrow: sinks, a mound runs under the soil, bursts up. swing: rides its vine across.
## morph: melts to a puddle of sap, slides over, grows back. dash: a low charge with a dust trail.
## bounce: three snapping hops. fling: hurls itself like a burr, spinning dirt.
## Nero 20 Dec 14:57 "moving underground makes everything disappear and is bad": burrow (moss, strangler
## fig) and morph (pitcher) are retired. charge = a heavy stomping run that cracks the soil where it lands;
## slide = a squashed skid on a trail of sap. Both stay in sight the whole way.
const MOVE := {"thistle": "leap", "moss": "charge", "rose": "swing", "pitcher": "slide", "cactus": "dash",
	"flytrap": "bounce", "strangler_fig": "charge", "burdock": "fling", "nettle": "dash", "elder_oak": "charge",
	"bindweed": "swing", "clover": "bounce"}
const MOVE_DUR := {"leap": 1.0, "burrow": 1.5, "swing": 1.1, "morph": 1.5, "dash": 0.8, "bounce": 1.3, "fling": 0.9,
	"charge": 1.05, "slide": 1.0}
const MOVE_SFX := {"charge": "dash", "slide": "morph"}

func _hop_to(u: Dictionary, goal_off: Vector2) -> float:
	var from: Vector2 = u.get("off", Vector2.ZERO)
	var d := from.distance_to(goal_off)
	if d < 14.0:
		u.off = goal_off
		u.hop = {}
		return 0.0
	var mv: String = MOVE.get(str(u.sp), "leap")
	var dur := clampf(0.16 + d / 1500.0, 0.2, 0.4) * float(MOVE_DUR[mv])
	var h := 40.0 + d * 0.28
	if mv == "fling":
		h *= 1.7
	elif mv == "swing":
		h *= 0.6
	u.hop = {"a": from, "b": goal_off, "t": 0.0, "dur": dur, "h": h, "mv": mv, "home": goal_off.length() < 1.0}
	# each crossing has its own sound (sound pass 15 Dec); walking home is the same move, quieter.
	# bounce plays one snap per hop from _tick_brawl instead.
	if mv != "bounce":
		_sfx("mv_" + str(MOVE_SFX.get(mv, mv)), 0.06, -5.0 if goal_off.length() < 1.0 else 0.0)
	if mv == "charge":
		_emit(_hpos(u) + from + Vector2(0, 28), 12, "dirt", [Color("#5a3a2a"), Color("#3a2a1a"), Color("#7a5a3a")], 220, 120, 1.0)
	elif mv == "slide":
		_emit(_hpos(u) + from + Vector2(0, 20), 8, "drop", _sap(str(u.sp)), 160, 80, 0.8)
	u.trail = []
	return dur

## Where a travelling plant is along its way, and how much of it shows (0 = hidden underground).
func _hop_pose(u: Dictionary, hp: Dictionary, q: float) -> void:
	var a: Vector2 = hp.a
	var b: Vector2 = hp.b
	var e2 := q * q * (3.0 - 2.0 * q)
	var arc := 4.0 * q * (1.0 - q)
	u.vis = 1.0
	u.spin = 0.0
	u.rot = 0.0
	u.sq = Vector2.ONE
	var dx: float = signf((b - a).x) if absf((b - a).x) > 4.0 else 0.0
	match str(hp.get("mv", "leap")):
		"leap":
			u.off = a.lerp(b, e2) + Vector2(0, -float(hp.h) * arc)
		"fling":
			u.off = a.lerp(b, q) + Vector2(0, -float(hp.h) * arc)
			u.spin = q
		"swing":
			# hangs under its vine: a low swooping arc
			u.off = a.lerp(b, e2) + Vector2(0, -float(hp.h) * arc)
		"bounce":
			var hops := 3.0
			var qq := fmod(q * hops, 1.0)
			u.off = a.lerp(b, q) + Vector2(0, -float(hp.h) * 0.45 * 4.0 * qq * (1.0 - qq))
		"dash":
			u.off = a.lerp(b, q * q)
		"burrow":
			u.off = a.lerp(b, e2)
			u.vis = clampf(1.0 - q / 0.18, 0.0, 1.0) + clampf((q - 0.82) / 0.18, 0.0, 1.0)
		"morph":
			u.off = a.lerp(b, e2)
			u.vis = clampf(1.0 - q / 0.25, 0.05, 1.0) if q < 0.5 else clampf((q - 0.75) / 0.25, 0.05, 1.0)
		"charge":
			# heavy steps: a stomp bob, leaning into the run
			u.off = a.lerp(b, e2) + Vector2(0, -absf(sin(q * PI * 4.0)) * 12.0)
			u.rot = dx * 0.22 * sin(q * PI)
			u.sq = Vector2(1.0 + 0.06 * absf(cos(q * PI * 4.0)), 1.0 - 0.06 * absf(cos(q * PI * 4.0)))
		"slide":
			# squashed low and skidding
			u.off = a.lerp(b, e2)
			var sl := sin(q * PI)
			u.sq = Vector2(1.0 + 0.28 * sl, 1.0 - 0.3 * sl)
			u.rot = dx * 0.12 * sl
	match str(hp.get("mv", "leap")):
		"leap", "fling", "dash":
			# lean the way it flies
			u.rot = dx * (0.3 if hp.mv == "dash" else 0.18) * sin(q * PI)
			u.sq = Vector2(0.9, 1.12) if q < 0.5 else Vector2(1.0, 1.0)
			if hp.mv == "fling":
				u.rot = q * TAU * (dx if dx != 0.0 else 1.0)

## A melee swing: leap to the target (once; it stays on it until one of them goes down), lock up, rip.
func _brawl_hit(e: Dictionary, fr: Dictionary, to: Dictionary) -> void:
	var big: bool = e.kind == "ult_hit"
	fr.foe = int(e.to)
	fr.act = 1.0
	var spot := _brawl_spot(fr, to)
	var travel := _hop_to(fr, spot - _hpos(fr))
	var a := spot
	var b := _upos(to)
	fr.dir = (b - a).normalized()
	shots.append({"war": "brawl", "sp": fr.sp, "a": a, "b": b, "t": 0.0, "dur": travel + (0.42 if big else 0.32), "pre": travel,
		"to": e.to, "from": fr.get("uid", -1), "hp": e.hp, "amt": e.amt, "big": big, "side": fr.side, "kill": false})

func _tick_brawl(dt: float) -> void:
	# 20 Dec fights: wind-up, strike and recoil poses (offset "sx", lean "rot", squash "sq")
	var want_sx := {}
	for sh in shots:
		if sh.get("war", "") != "brawl" or sh.get("landed", false):
			continue
		var pre: float = sh.get("pre", 0.0)
		if float(sh.t) < pre:
			continue
		var fr: Dictionary = units.get(int(sh.get("from", -1)), {})
		if fr.is_empty() or not fr.get("hop", {}).is_empty():
			continue
		var q := clampf((float(sh.t) - pre) / maxf(float(sh.dur) - pre, 0.01), 0.0, 1.0)
		var dv: Vector2 = fr.get("dir", Vector2.ZERO)
		var dx: float = signf(dv.x) if absf(dv.x) > 0.15 else 0.0
		var big: bool = sh.get("big", false)
		var fk := _fxk()
		var pull := (22.0 if big else 15.0) * fk
		if q < 0.62:
			var w := q / 0.62
			w = w * w * (3.0 - 2.0 * w)
			want_sx[fr.uid] = -dv * pull * w
			fr.sq = Vector2(1.0 + 0.14 * w, 1.0 - 0.13 * w)
			fr.rot = -dx * 0.2 * w
		else:
			var w2 := sqrt((q - 0.62) / 0.38)
			want_sx[fr.uid] = dv * lerpf(-pull, (34.0 if big else 26.0) * fk, w2)
			if FEEL and not sh.get("swished", false):
				# 21 Dec fight feel: the blow whips through the air before it lands (a smear and a swish)
				sh.swished = true
				var sp0: Vector2 = _upos(fr) + fr.get("sx", Vector2.ZERO) + Vector2(0, -26.0 * fk)
				hits.append({"p": sp0.lerp(sh.b, 0.45), "t": 0.0, "big": big, "rot": dv.angle(), "col": TYPE_COL[D.SPECIES[fr.sp].type].lerp(Color.WHITE, 0.5),
					"shape": "smear", "life": 0.2, "flip": dx if dx != 0.0 else 1.0})
				_sfx("swish", 0.08, 1.5 if big else 0.0, 0.85 if big else 1.0)
			fr.sq = Vector2(0.88, 1.15)
			fr.rot = dx * 0.3 * w2
		fr.striking = true
	for u in units.values():
		var tgt: Vector2 = want_sx.get(u.uid, Vector2.ZERO)
		u.sx = u.get("sx", Vector2.ZERO).lerp(tgt, minf(1.0, dt * (40.0 if want_sx.has(u.uid) else 12.0)))
		u.recoil = maxf(0.0, float(u.get("recoil", 0.0)) - dt * 4.0)
		if not want_sx.has(u.uid) and u.get("hop", {}).is_empty():
			u.sq = u.get("sq", Vector2.ONE).lerp(Vector2(1.0 - 0.08 * u.recoil, 1.0 + 0.04 * u.recoil), minf(1.0, dt * 10.0))
			u.rot = lerpf(float(u.get("rot", 0.0)), float(u.get("rdir", 1.0)) * 0.3 * sin(u.recoil * PI * 0.5), minf(1.0, dt * 16.0))
	for u in units.values():
		u.knock = u.get("knock", Vector2.ZERO).lerp(Vector2.ZERO, minf(1.0, dt * 9.0))
		var hp: Dictionary = u.get("hop", {})
		if not hp.is_empty():
			hp.t += dt
			var q := clampf(hp.t / hp.dur, 0.0, 1.0)
			_hop_pose(u, hp, q)
			var mv: String = hp.get("mv", "leap")
			if mv == "bounce" and int(q * 3.0) >= int(hp.get("hops", 0)) and q < 1.0:
				hp.hops = int(q * 3.0) + 1
				_sfx("mv_hop", 0.05, -5.0 if hp.get("home", false) else 0.0, 1.0 + 0.06 * float(hp.hops))
			var g: Vector2 = _hpos(u) + u.off + Vector2(0, 30)
			# speed ghosts: the last few places it was, drawn faint behind it
			var tr: Array = u.get("trail", [])
			tr.append(u.off)
			while tr.size() > 4:
				tr.pop_front()
			u.trail = tr
			if mv == "charge" and fmod(q * 4.0, 1.0) < 0.2 and randf() < 0.8:
				_emit(g, 3, "dirt", [Color("#8a6a4a"), Color("#5a3a2a")], 160, 90, 0.8)
			elif mv == "slide" and randf() < 0.6:
				_emit(g - Vector2(0, 6), 1, "drop", _sap(str(u.sp)), 60, 20, 0.7)
			if mv == "dash" and randf() < 0.7:
				_emit(g, 2, "dirt", [Color("#8a6a4a"), Color("#5a3a2a")], 120, 60, 0.7)
			elif mv == "burrow" and q > 0.15 and q < 0.85 and randf() < 0.6:
				_emit(g, 2, "dirt", [Color("#5a3a2a"), Color("#3a2a1a")], 150, 140, 0.8)
			elif mv == "fling" and randf() < 0.3:
				_emit(_hpos(u) + u.off, 1, "dirt", [Color("#7a5a3a")], 120, 40, 0.6)
			if q >= 1.0:
				u.off = hp.b
				u.hop = {}
				u.vis = 1.0
				u.spin = 0.0
				u.rot = 0.0
				u.sq = Vector2(1.18, 0.84)   # lands with a squash
				u.trail = []
				var land: Vector2 = _hpos(u) + u.off + Vector2(0, 30)
				_emit(land, 8, "dirt", [Color("#5a3a2a"), Color("#7a5a3a")], 180, 90, 0.8)
				_sfx("mv_burst" if mv == "burrow" else "mv_land", 0.07, -5.0 if hp.get("home", false) else 0.0)
				if mv == "burrow" or mv == "charge":
					_emit(land, 22, "dirt", [Color("#5a3a2a"), Color("#3a2a1a"), Color("#7a5a3a")], 320, 300, 1.2)
					shake = maxf(shake, 0.2)
					if not hp.get("home", false):
						hits.append({"p": land - Vector2(0, 4), "t": 0.0, "big": false, "rot": 0.0, "col": Color("#c8a878"), "shape": "slam", "life": 0.45})
				elif mv == "slide":
					_emit(land - Vector2(0, 10), 12, "drop", _sap(str(u.sp)), 220, 140, 0.9)
				elif mv == "morph":
					_emit(land - Vector2(0, 20), 12, "drop", _sap(str(u.sp)), 200, 160, 0.9)
				if hp.b.length() > 1.0 and units.has(int(u.get("foe", -1))):
					var f: Dictionary = units[int(u.foe)]
					u.grip = 1.0
					u.gdir = (_upos(f) - _upos(u)) * 0.5
					f.grip = 1.0
					f.gdir = (_upos(u) - _upos(f)) * 0.3
			continue
		if u.dead or u.get("off", Vector2.ZERO).length() <= 1.0:
			continue
		# out in the other garden: stay while the target stands and swings are left, else walk home
		var foe: Dictionary = units.get(int(u.get("foe", -1)), {})
		var busy := false
		for sh in shots:
			if sh.get("war", "") == "brawl" and int(sh.get("from", -2)) == int(u.get("uid", -1)) and not sh.get("landed", false):
				busy = true
		if busy:
			continue
		if foe.is_empty() or foe.dead or _windup(u) < 0.0:
			_hop_to(u, Vector2.ZERO)
		elif not foe.get("hop", {}).is_empty() or foe.get("off", Vector2.ZERO).length() > 1.0:
			# the target itself went brawling: follow it
			var goal := _brawl_spot(u, foe) - _hpos(u)
			if goal.distance_to(u.off) > 30.0:
				_hop_to(u, goal)
	for l in links:
		l.t += dt
	links = links.filter(func(l): return l.t < 0.9)
	for sd in shields:
		sd.t += dt
	shields = shields.filter(func(sd): return sd.t < 1.0)

## A shadow stays on the ground under a leaping plant, so the jump reads as a jump.
## 20 Dec fights: a melee blow's mark. Returns false for shapes it doesn't draw.
func _draw_melee_hit(h: Dictionary, a2: float) -> bool:
	var shape: String = h.get("shape", "")
	if not shape in ["slash", "stab", "chomp", "slam", "smear"]:
		return false
	var q: float = 1.0 - a2
	var c: Color = h.get("col", BONE)
	var sc := (1.45 if h.big else 1.0) * _fxk()
	var p: Vector2 = h.p
	var ang: float = h.rot
	match shape:
		"smear":
			# 21 Dec fight feel: the swing's motion smear, a crescent that sweeps open and thins out
			var R0 := 46.0 * sc
			var sweep := clampf(q * 2.2, 0.15, 1.0)
			var fl: float = h.get("flip", 1.0)
			var a0 := ang - fl * 1.25
			var a1 := a0 + fl * 2.5 * sweep
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			var cb := p - Vector2.from_angle(ang) * R0 * 0.28
			for i in 13:
				var aa := lerpf(a0, a1, float(i) / 12.0)
				outer.append(p + Vector2.from_angle(aa) * R0)
				inner.append(cb + Vector2.from_angle(aa) * R0 * 0.86)
			inner.reverse()
			var poly := outer + inner
			draw_colored_polygon(poly, Color(c, 0.55 * a2))
			draw_polyline(outer, Color(1, 1, 1, 0.9 * a2), 3.0 * sc * a2 + 1.0)
		"slash":
			# three claw arcs swept across the target
			var sweep := clampf(q * 3.0, 0.0, 1.0)
			for i in 3:
				var o := Vector2.from_angle(ang + PI / 2.0) * (float(i) - 1.0) * 14.0 * sc
				var a0 := ang - 2.2
				draw_arc(p + o, 34.0 * sc, a0, a0 + 2.4 * sweep, 16, Color(c, a2), 7.0 * sc * a2 + 1.0)
				draw_arc(p + o, 34.0 * sc, a0, a0 + 2.4 * sweep, 16, Color(1, 1, 1, a2), 2.5 * sc)
		"stab":
			# spikes punch through: streaks along the blow and a star where it lands
			for i in 5:
				var d := Vector2.from_angle(ang + (float(i) - 2.0) * 0.32)
				var l := (30.0 + 46.0 * clampf(q * 3.0, 0.0, 1.0)) * sc * (1.0 if i != 2 else 1.35)
				draw_line(p - d * 6.0, p + d * l, Color(c, a2), 5.0 * sc * a2 + 1.0)
				draw_line(p - d * 6.0, p + d * l * 0.85, Color(1, 1, 1, a2), 2.0)
			var star := PackedVector2Array()
			for i in 12:
				star.append(p + Vector2.from_angle(ang + i * TAU / 12.0) * (22.0 if i % 2 == 0 else 8.0) * sc * (0.6 + q))
			draw_colored_polygon(star, Color(1, 1, 0.9, 0.85 * a2))
		"chomp":
			# two toothed jaws snap shut on the target
			var close := clampf(q * 3.5, 0.0, 1.0)
			var gap := lerpf(40.0, 4.0, close) * sc
			var w := 46.0 * sc
			for side in [-1.0, 1.0]:
				var y0: float = p.y + side * gap
				draw_arc(Vector2(p.x, y0 + side * 18.0 * sc), w, (-PI if side > 0 else 0.0) + 0.35, (0.0 if side > 0 else PI) - 0.35, 18, Color(c, a2), 6.0 * sc)
				for t in 5:
					var tx: float = p.x + (float(t) - 2.0) * w * 0.36
					draw_colored_polygon(PackedVector2Array([Vector2(tx - 7.0 * sc, y0), Vector2(tx + 7.0 * sc, y0), Vector2(tx, y0 - side * 14.0 * sc)]), Color(1, 1, 0.95, a2))
			if close >= 1.0:
				draw_circle(p, 26.0 * sc * a2, Color(1, 1, 1, 0.5 * a2))
		"slam":
			# a ground shockwave: a flat ring racing out and cracks in the soil
			var g := p + Vector2(0, 30)
			draw_set_transform(boff + g * k, 0.0, Vector2(k, k * 0.38))
			draw_arc(Vector2.ZERO, (30.0 + 90.0 * q) * sc, 0, TAU, 40, Color(c, a2), 8.0 * a2 + 1.0)
			draw_arc(Vector2.ZERO, (18.0 + 60.0 * q) * sc, 0, TAU, 40, Color(1, 1, 1, 0.7 * a2), 3.0)
			draw_set_transform(boff, 0.0, Vector2(k, k))
			for i in 6:
				var d := Vector2.from_angle(i * TAU / 6.0 + 0.4)
				d.y *= 0.38
				var l := (24.0 + 40.0 * clampf(q * 2.0, 0.0, 1.0)) * sc
				var m1 := g + d * l * 0.5 + Vector2(d.y, -d.x) * 6.0
				draw_polyline(PackedVector2Array([g + d * 10.0, m1, g + d * l]), Color(0.1, 0.06, 0.03, 0.85 * a2), 3.0)
	return true

## 20 Dec fights: knocked-out plants fly off spinning; giants topple and sink instead.
func _draw_kos() -> void:
	for ko in kos:
		var u: Dictionary = ko.u
		var t: float = ko.t
		var al := clampf(1.0 - t / 1.1, 0.0, 1.0)
		if ko.giant:
			var tip := clampf(t / 0.6, 0.0, 1.0)
			_draw_plant(u.side, u.pos, u.sp, u.sp2, u.stage, ko.o + Vector2(0, 30.0 * tip * tip), 0.6 * al, 1.0, 1.0, float(ko.spin) * 1.35 * tip * tip, Vector2.ONE, al)
		else:
			var o: Vector2 = ko.o + ko.v * t + Vector2(0, 0.5 * float(ko.get("g", 1500.0)) * t * t)
			_draw_plant(u.side, u.pos, u.sp, u.sp2, u.stage, o, 0.8 * al, 1.0, 1.0, float(ko.spin) * t * 9.0, Vector2(0.9, 0.9), al)
			if t < 0.25:
				var pc := _cell(u.side, u.pos).get_center() + o
				var rk := _fxk()
				draw_arc(pc, (30.0 + 120.0 * t) * rk, 0, TAU, 24, Color(1, 1, 1, (0.25 - t) * 3.0), 4.0 * rk)

func _draw_hop_shadow(u: Dictionary) -> void:
	var hp: Dictionary = u.get("hop", {})
	if hp.is_empty():
		return
	var q := clampf(float(hp.t) / float(hp.dur), 0.0, 1.0)
	var mv: String = hp.get("mv", "leap")
	var g: Vector2 = _hpos(u) + u.off + Vector2(0, 34)
	if mv in ["leap", "fling", "swing", "bounce"]:
		g = _hpos(u) + (hp.a as Vector2).lerp(hp.b, q) + Vector2(0, 34)
	var lift: float = clampf((g.y - 34.0 - (_hpos(u) + u.off).y) / 200.0, 0.0, 1.0)
	match mv:
		"burrow":
			# a mound of soil running under the ground, cracking as it goes
			if q > 0.1 and q < 0.9:
				draw_set_transform(boff + g * k, 0.0, Vector2(k, k * 0.45))
				draw_circle(Vector2.ZERO, 30.0, Color("#3a2a1a"))
				draw_circle(Vector2(-6, -8), 22.0, Color("#5a3a2a"))
				draw_set_transform(boff, 0.0, Vector2(k, k))
				for i in 3:
					var cx: Vector2 = g + Vector2(-16 + i * 16, -4)
					draw_line(cx, cx + Vector2(sin(i * 2.1 + q * 9.0) * 8.0, -9), Color("#1a120a"), 2.0)
			return
		"morph":
			# a sap puddle sliding over
			var pa := 1.0 - clampf(absf(q - 0.5) * 4.0 - 0.6, 0.0, 1.0)
			var col: Color = _sap(str(u.sp))[0]
			draw_set_transform(boff + g * k, 0.0, Vector2(k, k * 0.35))
			draw_circle(Vector2.ZERO, 34.0 + 6.0 * sin(q * 20.0), Color(col, 0.85 * pa))
			draw_circle(Vector2(-10, -8), 12.0, Color(1, 1, 1, 0.4 * pa))
			draw_set_transform(boff, 0.0, Vector2(k, k))
			return
		"swing":
			# the vine it rides, anchored on its home square
			var anchor: Vector2 = _hpos(u) + (hp.a as Vector2) + Vector2(0, -10)
			var hand: Vector2 = _hpos(u) + u.off + Vector2(0, -50)
			var pts := PackedVector2Array()
			for i in 13:
				var f := float(i) / 12.0
				pts.append(anchor.lerp(hand, f) + Vector2(0, 40.0 * sin(f * PI)))
			draw_polyline(pts, Color("#2a4a1a"), 7.0)
			draw_polyline(pts, Color("#5a8a3a"), 3.0)
			for i in range(2, 12, 3):
				draw_circle(pts[i], 5.0, Color("#c2243b"))
	draw_set_transform(boff + g * k, 0.0, Vector2(k, k * 0.3))
	draw_circle(Vector2.ZERO, 40.0 - 14.0 * lift, Color(0, 0, 0, 0.4 - 0.2 * lift))
	draw_set_transform(boff, 0.0, Vector2(k, k))

## Support made clear: light travels from the supporter to the plant it helps, a sunbeam falls on it,
## and the number is big and green. A shield shows as a bubble around the plant.
func _support_fx(fr: Dictionary, to: Dictionary, kind: String, amt: int) -> void:
	var p := _upos(to)
	var self_help: bool = fr.is_empty() or fr == to
	if not self_help:
		fr.act = 1.0
		links.append({"a": int(fr.get("uid", -1)), "b": int(to.get("uid", -1)), "t": 0.0, "kind": kind})
	if kind == "heal":
		if not m.reduce_motion:
			war_beams.append({"p": p, "t": 0.0})
		_war_sprite("heal/leaf_whirl" if self_help else "heal/dew_bloom", p, 0.8, 60.0, 150.0, 4.0 if self_help else 0.0)
		_emit(p, 14, "spark", [MINT, Color("#e8ffe8"), Color("#fff6b0")], 170, 120)
		_dmg(p + Vector2(0, -44.0 * _fxk()), amt, int(to.side), false, true)
		_sfx("sup_heal", 0.03)
	else:
		shields.append({"uid": int(to.get("uid", -1)), "t": 0.0})
		_sfx("sup_shield", 0.04)
		_float(p + Vector2(0, -44), "SHIELD +%d" % amt, Color("#bfe8a8"), false)

func _draw_support() -> void:
	if phase != "fight":
		return
	for l in links:
		var fa: Dictionary = units.get(int(l.a), {})
		var fb: Dictionary = units.get(int(l.b), {})
		if fa.is_empty() or fb.is_empty():
			continue
		var a := _upos(fa) + Vector2(0, -30)
		var b := _upos(fb) + Vector2(0, -30)
		var u: float = l.t / 0.9
		var al := clampf((1.0 - u) * 2.5, 0.0, 1.0)
		var col: Color = MINT if l.kind == "heal" else Color("#bfe8a8")
		var lift := -minf(160.0, a.distance_to(b) * 0.45)
		var pts := PackedVector2Array()
		var head := clampf(u * 2.4, 0.0, 1.0)
		for i in 21:
			var f := float(i) / 20.0 * head
			pts.append(a.lerp(b, f) + Vector2(0, lift * 4.0 * f * (1.0 - f)))
		if pts.size() >= 2:
			draw_polyline(pts, Color(col, 0.35 * al), 12.0)
			draw_polyline(pts, Color(1, 1, 0.9, 0.85 * al), 4.0)
		var hp2 := a.lerp(b, head) + Vector2(0, lift * 4.0 * head * (1.0 - head))
		draw_circle(hp2, 11.0, Color(1, 1, 0.85, al))
		draw_circle(hp2, 20.0, Color(col, 0.35 * al))
	for sd in shields:
		var su: Dictionary = units.get(int(sd.uid), {})
		if su.is_empty() or su.dead:
			continue
		var c := _upos(su) + Vector2(0, -24)
		var q: float = sd.t
		var al2 := clampf((1.0 - q) * 3.0, 0.0, 1.0) * clampf(q / 0.12, 0.0, 1.0)
		var rr := 62.0 + 6.0 * sin(q * 12.0)
		draw_circle(c, rr, Color(0.75, 0.95, 0.7, 0.14 * al2))
		draw_arc(c, rr, 0, TAU, 40, Color(0.85, 1.0, 0.8, 0.9 * al2), 4.0)
		draw_arc(c + Vector2(-18, -20), rr * 0.45, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.8 * al2), 4.0)

## Ranged shots: a reticle in the shooter's colour locks onto the real target while the shot flies.
func _bw_lock(sh: Dictionary) -> void:
	if not BRAWL or B.war() or B.reach(str(sh.sp)) == "melee":
		return
	var u := clampf(sh.t / sh.dur, 0.0, 1.0)
	var b: Vector2 = sh.b
	var rc: Color = Color("#ff5050") if int(sh.get("side", 0)) == 1 else GOLD
	var rr := lerpf(56.0, 26.0, u * u)
	draw_arc(b, rr, 0, TAU, 32, Color(rc, 0.95), 3.0)
	for i in 4:
		var d := Vector2.from_angle(i * PI / 2.0 + u * 1.2)
		draw_line(b + d * (rr - 9.0), b + d * (rr + 12.0), rc, 3.0)
	draw_line(sh.a, b, Color(rc, 0.18), 2.0)

# ------------------------------------------------------------------ ULTIMATE CUT-IN "slash" (Nero 15 Dec 00:55)
## Nero: "make better ultimate cut-ins", "they feel ehh". The poster was one slow beat: a small framed
## painting drops, sits still for two seconds, tears. The slash is a fighting-game cut-in in three beats:
## a colour wipe from the plant's side, the face slammed full width in a tilted band with speed lines and
## the ultimate's name punched in, then a zip out with a flash back to the board. 1.7 s, tap skips.
## Old looks stay: ULT_STYLE "poster" or "full".
const CUT_LEN := CutIn.DUR
## Where the face sits in each 768x1152 ult painting (0 top .. 1 bottom), so the band crops on the eyes.
const FACE_Y := {"thistle": 0.2, "moss": 0.2, "rose": 0.17, "pitcher": 0.24, "cactus": 0.22, "flytrap": 0.2,
	"daisy": 0.2, "dandelion": 0.2, "fern": 0.2, "nightshade": 0.2, "snowdrop": 0.2, "sunflower": 0.18,
	"strangler_fig": 0.2, "burdock": 0.2, "clover": 0.2, "bindweed": 0.2}
const CUT_TILT := -0.17
## Each band's ultimate slam sits in its own key (pitch ratio): doom lowest, epic highest.
const ULT_KEY := {"doom": 0.89, "grim": 0.94, "pit": 1.0, "epic": 1.06}

func _draw_cut_slash() -> void:
	var t: float = cut.t
	var sp: String = cut.sp
	var col: Color = TYPE_COL[D.SPECIES[sp].type]
	var rival := int(cut.side) == 1
	var art := _tex("battle/ult/%s.jpg" % sp)
	if art == null:
		art = _art(sp, cut.stage)
	var who := ("%s'S %s" % [_rname().to_upper(), D.SPECIES[sp].common.to_upper()]) if rival else ("YOUR %s" % D.SPECIES[sp].common.to_upper())
	var serial := absi(hash(sp + str(cut.side) + str(cut.name))) % 1000000
	var opts := {"art": art, "face_y": float(FACE_Y.get(sp, 0.2)), "col": col, "dirx": -1.0 if rival else 1.0,
		"theme": "rival" if rival else "yours", "stamp": "RIVAL ULTIMATE!" if rival else "YOUR ULTIMATE",
		"title": str(cut.name), "line": str(ULT_LINE.get(sp, "")), "line_col": BONE,
		"info": "ADMIT ONE   ·   ROW %d   SEAT %d   ·   No. %06d" % [1 + serial % 9, 1 + (serial / 9) % 40, serial],
		"stub": [who, "ULTIMATE  ·  LIVE", "No. %06d" % serial], "serial": serial,
		"fonts": {"metal": m.metal, "rocker": m.rocker}, "base": Transform2D(0.0, Vector2(k, k), 0.0, boff),
		"view": Rect2(-wing, 0, VW + wing + wr, vh_full) if _wide_land() else Rect2(-wing, 0, VW + wing * 2.0, VH),
		"center": Vector2(VW / 2.0, vh_full * 0.4 if _wide_land() else 560.0), "title_y": vh_full * 0.62 if _wide_land() else 820.0,
		"reduce_motion": m.reduce_motion}
	for beat in CutIn.beats(float(cut.get("t_prev", -1.0)), t):
		match beat:
			# sound pass 15 Dec: whoosh in, one slam with a single chord strike (bright for yours, a dark
			# power chord for the rival's, pitched by band), the stub tears. The Shout-Off song phrase
			# (call_<band>) ran on long past the 1.7 s ticket, so it is gone from here.
			"wipe":
				_sfx("ult_in", 0.04)
			"slam":
				shake = maxf(shake, 0.55)
				_sfx("ult_slam_you" if int(cut.side) == 0 else "ult_slam_rival", 0.0, 0.0, ULT_KEY.get(str(D.SPECIES[sp].type), 1.0))
				_buzz(45)
			"tear":
				_sfx("ult_tear", 0.05)
	cut.t_prev = t
	CutIn.draw(self, t, opts)
	draw_set_transform(boff, 0.0, Vector2(k, k))
	# the plant's own pop streams through
	if t > CutIn.SLAM and t < CutIn.DUR - 0.3 and randf() < 0.55:
		var pop: Array = POP.get(sp, ["spark", [BONE, GOLD], 10])
		_emit(CutIn.trail_point(t, opts) + Vector2(0, randf_range(-120, 120)), 2, pop[0], pop[1], 300, 0, 1.0)

# ------------------------------------------------------------------ THE AFTER-SHOW (Nero 15 Dec 06:36)
## "All the plants sing together at the end of the fight, a metal concert because they all enjoy fighting":
## every plant sown in the match, from both sides, comes back on its square at the highest stage it reached
## (giants stay giant) and they play one big gig: headbanging on the beat, stage lights, pyro, confetti, the
## crowd going off, shouted lyrics. Then the result screen. Tap skips. Sound is code-made noise and hits,
## no tunes (Suno songs come with the Showcase work). Looks only; GIG false turns it off.
static var GIG := true
const GIG_LEN := 7.0
const GIG_BPM := 150.0
const GIG_LINES := ["WE FOUGHT! WE GROW!", "NO GRUDGES IN THE PIT!", "ONE MORE ROUND!", "THORNS UP!", "ROOTS AND RIFFS!",
	"THAT WAS A GOOD BRAWL!", "SAME TIME NEXT SEASON?", "LOUDER, COMPOST!", "THE GARDEN NEVER SLEEPS!", "HAIL THE SOIL!"]
var gig_cast := {}    # "side:x,y" -> {side, pos, sp, sp2, stage}: the biggest plant that ever stood on each square
var gig := {}         # {t, beat}

## Every fight start: remember every plant on the board at its biggest.
func _gig_note(us: Array) -> void:
	for u in us:
		if B.is_flower(str(u.sp)) and false:
			continue
		var key := "%d:%d,%d" % [int(u.side), int(u.pos.x), int(u.pos.y)]
		var old: Dictionary = gig_cast.get(key, {})
		if old.is_empty() or int(u.stage) >= int(old.stage):
			gig_cast[key] = {"side": int(u.side), "pos": u.pos, "sp": str(u.sp), "sp2": str(u.get("sp2", "")), "stage": int(u.stage)}

func _start_gig() -> void:
	phase = "gig"
	t_phase = 0.0
	gig = {"t": 0.0, "beat": -1, "said": 0}
	shots.clear()
	walkers.clear()
	units.clear()
	var i := 0
	for key in gig_cast:
		var g: Dictionary = gig_cast[key]
		units[9000 + i] = {"side": g.side, "pos": g.pos, "sp": g.sp, "sp2": g.sp2, "stage": g.stage, "hp": 1, "max": 1, "dead": false,
			"lunge": 0.0, "flash": 0.0, "dir": Vector2.ZERO, "sw": [], "uid": 9000 + i, "off": Vector2.ZERO, "knock": Vector2.ZERO,
			"in": 0.25 + 0.06 * i}
		i += 1
	_sfx("riff", 0.0)
	_sfx("crowd", 0.03)

func _tick_gig(dt: float) -> void:
	gig.t += dt
	var t: float = gig.t
	var beat := int(floor(maxf(0.0, t - 1.0) * GIG_BPM / 60.0))
	if t >= 1.0 and beat != int(gig.beat):
		gig.beat = beat
		# kick on every beat, the big hit and pyro on the one, the crowd every bar and a half
		if beat % 2 == 0:
			_sfx("hit_doom", 0.04)
		if beat % 4 == 0:
			_sfx("slam", 0.03)
			if not m.reduce_motion:
				_stage_fx("pyro", [GOLD, Color("#ff6a3a"), LILAC][(beat / 4) % 3])
				shake = maxf(shake, 0.18)
			_emit(Vector2(randf_range(60, VW - 60), 140), 26, "conf", [GOLD, Color("#ff6b8a"), LILAC, MINT, Color("#8fd0ff")], 380, 120, 1.0)
		if beat % 6 == 3:
			_sfx("crowd", 0.05)
		if beat % 8 == 6 and not m.reduce_motion:
			_stage_fx("lasers", [Color("#ff4a8a"), Color("#7fd08a"), Color("#9b8cff")][(beat / 8) % 3])
		# shouted lyrics: a plant from either side belts a line now and then
		if beat % 5 == 2 and int(gig.said) < 5:
			var us: Array = units.values()
			if not us.is_empty():
				var u: Dictionary = us[randi() % us.size()]
				shout_cd = 0.0
				_say(u, str(GIG_LINES[randi() % GIG_LINES.size()]), 0.0)
				gig.said = int(gig.said) + 1
	for u in units.values():
		if t >= float(u.get("in", 0.0)) and not u.get("popped", false):
			u.popped = true
			_emit(_cell(int(u.side), u.pos).get_center(), 14, "spark", [GOLD, BONE, MINT], 220, 160, 0.9)
	if t >= GIG_LEN:
		gig.t = GIG_LEN
		units.clear()
		shouts.clear()
		_after_round()

func _gig_beat() -> float:
	return maxf(0.0, float(gig.get("t", 0.0)) - 1.0) * GIG_BPM / 60.0

func _draw_gig_plants() -> void:
	var t: float = gig.get("t", 0.0)
	var bt := _gig_beat()
	var live: Array = units.values()
	live.sort_custom(func(a2, b2): return _cell(a2.side, a2.pos).end.y < _cell(b2.side, b2.pos).end.y)
	for u in live:
		var pop := clampf((t - float(u.get("in", 0.0))) / 0.35, 0.0, 1.0)
		if pop <= 0.0:
			continue
		# headbang on the beat: down hard on the beat, rise between; each column slightly off for life
		var ph := fmod(bt + float(u.pos.x) * 0.12 * (1.0 if int(u.side) == 0 else -1.0), 1.0)
		var bang := (1.0 - ph) * (1.0 - ph)
		var amp := 4.0 if m.reduce_motion else 12.0
		var o := Vector2(sin(bt * PI * 0.5 + u.pos.x) * (2.0 if m.reduce_motion else 6.0), -(1.0 - bang) * amp + bang * 3.0)
		var big := 1.0 + 0.06 * bang * (0.0 if m.reduce_motion else 1.0)
		_draw_plant(int(u.side), u.pos, str(u.sp), str(u.sp2), int(u.stage), o, 0.0, pop * (1.0 + 0.04 * bang), big)
		if int(u.stage) >= 1 and pop >= 1.0:
			var r := _cell(int(u.side), u.pos)
			_t(Vector2(r.get_center().x, r.end.y - 6), B.STAGES[int(u.stage)], m.rocker, 13, GOLD if int(u.stage) >= 3 else BONE, true)

## Lights behind the plants: two sweeping spot beams per garden, coloured with the beat.
func _draw_gig_back() -> void:
	var t: float = gig.get("t", 0.0)
	var a := clampf(t / 0.8, 0.0, 1.0) * clampf((GIG_LEN - t) / 0.4, 0.0, 1.0)
	var bt := _gig_beat()
	var cols := [Color("#ff4a8a"), Color("#7fd08a"), Color("#9b8cff"), GOLD]
	for i in 4:
		var src := Vector2(80.0 + i * (VW - 160.0) / 3.0, 60.0)
		var sw := sin(t * (0.9 if m.reduce_motion else 1.7) + i * 1.3) * 0.55
		var ang := PI / 2.0 + sw
		var tip := src + Vector2.from_angle(ang) * 1200.0
		var c: Color = cols[(i + int(bt / 4.0)) % cols.size()]
		var w := 70.0
		var n := Vector2.from_angle(ang).orthogonal()
		draw_colored_polygon(PackedVector2Array([src - n * 6.0, src + n * 6.0, tip + n * w, tip - n * w]), Color(c, 0.16 * a))
		draw_colored_polygon(PackedVector2Array([src - n * 2.0, src + n * 2.0, tip + n * w * 0.35, tip - n * w * 0.35]), Color(c, 0.14 * a))

## In front: the crowd at the bottom edge (heads and raised horns jumping on the beat), the title plate.
func _draw_gig_front() -> void:
	var t: float = gig.get("t", 0.0)
	var a := clampf(t / 0.5, 0.0, 1.0) * clampf((GIG_LEN - t) / 0.4, 0.0, 1.0)
	var bt := _gig_beat()
	# crowd silhouettes
	var base_y := VH - 40.0
	for i in 26:
		var x := -wing + (VW + wing * 2.0) * (float(i) + 0.5) / 26.0 + sin(i * 7.3) * 8.0
		var jump := 0.0 if m.reduce_motion else absf(sin((bt + i * 0.37) * PI)) * 14.0
		var y := base_y - jump + fmod(i * 13.7, 18.0)
		var dark := Color(0.06, 0.02, 0.08, 0.95 * a)
		draw_circle(Vector2(x, y - 46.0), 16.0, dark)
		draw_rect(Rect2(x - 20.0, y - 32.0, 40.0, 80.0), dark)
		if i % 3 != 1:
			# horns up
			var hx := x + (12.0 if i % 2 == 0 else -12.0)
			draw_line(Vector2(hx, y - 26.0), Vector2(hx + (8.0 if i % 2 == 0 else -8.0), y - 92.0 - jump * 0.5), dark, 9.0)
			draw_line(Vector2(hx + (8.0 if i % 2 == 0 else -8.0), y - 92.0 - jump * 0.5), Vector2(hx + (2.0 if i % 2 == 0 else -2.0), y - 112.0 - jump * 0.5), dark, 4.0)
			draw_line(Vector2(hx + (8.0 if i % 2 == 0 else -8.0), y - 92.0 - jump * 0.5), Vector2(hx + (14.0 if i % 2 == 0 else -14.0), y - 110.0 - jump * 0.5), dark, 4.0)
		if i % 5 == 2:
			# a lighter
			draw_circle(Vector2(x - 14.0, y - 104.0 - jump), 4.0, Color(1.0, 0.8, 0.3, 0.9 * a))
	# title plate
	var pa := a * clampf((t - 0.2) / 0.3, 0.0, 1.0)
	if pa > 0.0:
		var won := int(R.winner) == 0
		var title := "THE AFTER-SHOW"
		var sub := ("YOU WON %d-%d" if won else "%s WON %d-%d" % [_rname().to_upper(), 0, 0]) if R.winner >= 0 else "A DRAW"
		if won:
			sub = "YOU WON %d-%d" % [int(R.score[0]), int(R.score[1])]
		elif R.winner == 1:
			sub = "%s WON %d-%d" % [_rname().to_upper(), int(R.score[1]), int(R.score[0])]
		var sc := 1.0 + (0.0 if m.reduce_motion else 0.04 * (1.0 - fmod(bt, 1.0)))
		var c := SCORE_TOP.get_center()   # the plate hangs over the scoreboard, the gardens stay clear
		var pl := Rect2(c.x - 250, c.y - 58, 500, 116)
		draw_set_transform(boff + c * k, 0.0, Vector2(k * sc, k * sc))
		pl.position -= c
		draw_rect(pl.grow(5), Color(0.03, 0.01, 0.03, 0.92 * pa))
		draw_rect(pl, Color(0.12, 0.05, 0.1, 0.92 * pa))
		draw_rect(pl, Color(GOLD, pa), false, 3.0)
		_t(Vector2(0, -6), title, m.metal, _fit(title, m.metal, 52, 470), Color(GOLD, pa), true)
		_t(Vector2(0, 36), sub, m.rocker, 24, Color(BONE, pa), true)
		draw_set_transform(boff, 0.0, Vector2(k, k))
	if t > 1.2:
		_t(Vector2(VW / 2.0, VH - 160.0), "TAP TO SKIP", m.rocker, 18, Color(BONE, 0.6 * a), true)

# ------------------------------------------------------------------ BEATEN PLANTS LEAVE (Nero 15 Dec 06:38-06:39)
## "Make them leave when beaten: they walk away at the end of battle, complaining, without reverting to
## sapling if it's not a mechanic. If they do, they just stay as sapling." A plant the rules remove walks off
## in the form it fought in (giants stay giant): yours limp down into the backstage strip between the garden
## and your hand and out the nearest side; the rival's walk out along their own row. Plants the rules turn
## back into a seedling (Overgrowth, Deep Roots) stay put. Looks only; LEAVE false turns it off.
static var LEAVE := true
const LEAVE_LIFE := 4.6
const LEAVE_SPEED := 190.0

func _beaten_leave() -> void:
	var gi := 0
	var spoke := 0
	var list: Array = units.values().filter(func(u): return u.dead and not B.is_flower(str(u.sp)))
	list.sort_custom(func(a2, b2): return int(a2.side) < int(b2.side))
	for u in list:
		var c: Dictionary = R.at(int(u.side), u.pos)
		if not c.is_empty() and str(c.get("sp", "")) == str(u.sp):
			continue   # the rules kept it (back to a seedling): it stays
		var wk := {"leave": true, "side": int(u.side), "pos": u.pos, "sp": str(u.sp), "sp2": str(u.get("sp2", "")), "stage": int(u.stage),
			"t": -gi * 0.35, "dx": -1.0 if int(u.pos.x) < 2 else 1.0, "uid": int(u.get("uid", -1))}
		walkers.append(wk)
		if spoke < 3 and randf() < 0.75:
			shouts.append({"uid": -1, "wk": wk, "p": Vector2.ZERO, "text": SULKS[randi() % SULKS.size()], "t": wk.t - 0.2,
				"life": 2.4, "side": wk.side, "small": int(u.stage) <= 0, "shown": 0})
			spoke += 1
		gi += 1

## The backstage: the strip between your garden's near row and the top of your hand.
func _backstage_y() -> float:
	var gb := _cell(0, Vector2i(0, B.ROWS - 1)).end.y
	var ht := FAN_Y + _hand_drop()
	return clampf((gb + ht) / 2.0 + 24.0, gb + 20.0, ht + 40.0)

## Where a leaving plant is, relative to its square's centre.
func _leave_off(wk: Dictionary) -> Vector2:
	var t: float = maxf(0.0, float(wk.t))
	var home := _cell(int(wk.side), wk.pos).get_center()
	var drop := 0.0
	if int(wk.side) == 0:
		drop = _backstage_y() - (home.y + _cell(0, wk.pos).size.y * 0.4)
	var down := clampf(t / 0.6, 0.0, 1.0)
	var walk := maxf(0.0, t - 0.6)
	var hop := -absf(sin(walk * 7.0)) * 7.0
	return Vector2(float(wk.dx) * walk * LEAVE_SPEED, drop * (down * down * (3.0 - 2.0 * down)) + hop)

func _draw_leaver(wk: Dictionary) -> void:
	if float(wk.t) < 0.0:
		return
	var off := _leave_off(wk)
	var t: float = wk.t
	var a := clampf((LEAVE_LIFE - t) / 0.4, 0.0, 1.0)
	var on_strip := int(wk.side) == 0 and t > 0.3
	# smaller in the backstage so it never hides the hand; a limp tilts the step
	var sc := lerpf(1.0, 0.72, clampf((t - 0.2) / 0.5, 0.0, 1.0)) if on_strip else 1.0
	_draw_plant(int(wk.side), wk.pos, str(wk.sp), str(wk.sp2), int(wk.stage), off, 0.0, a, sc)
	# a little rain cloud over the sulker
	var head := _cell(int(wk.side), wk.pos).get_center() + off + Vector2(0, -72.0 * sc - 10.0 * int(wk.stage))
	var cl := _tex("battle/fight/walkoff/sulky_cloud.png")
	if cl != null:
		draw_texture_rect(cl, Rect2(head - Vector2(34, 34), Vector2(68, 68)), false, Color(1, 1, 1, 0.9 * a))
	else:
		for j in 3:
			draw_circle(head + Vector2(-14 + j * 14, -3 * (j % 2)), 11.0, Color("#4a4250", 0.9 * a))


## B-SIDES pacing option: the first B-Sides card of the band you won with that you don't own yet, earned.
func _bsides_gift() -> String:
	if not BSIDES_WIN_GIFT or not B.EXPANSION or m.gacha == null:
		return ""
	var BS = load("res://scripts/bsides_banner.gd")
	for cid in B.EXPANSION_CARDS.get(arch, []):
		if not m.gacha.owns(BS.item_id(cid)):
			m.gacha.grant_earned(BS.item_id(cid))
			return cid
	return ""
