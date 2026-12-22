extends RefCounted
## Card Run as a GRID AUTO-BATTLE against a bot (Nero 10 Dec 11:22-11:27, cards 11:25 + 11:27).
##
## A match is best of 5 rounds (first to 3). Each round: both gardeners play cards onto their own
## 5 x 3 grid (row 0 touches the fence), then the fight plays itself. Survivors GROW a stage, like
## in the Quiet Plot, so keeping a plant alive is worth it. Sow a plant on its twin to MERGE it up,
## fuse two grown neighbours into their hybrid, and charge ULTIMATES by fighting.
## Alternate hard win (licence CG-031): raise a PLANT GOD (stage 5) and keep it alive through
## GOD_HOLD fights: its Overgod rises in the night sky and the match is yours.
##
## Pure rules, no drawing: battle_screen.gd shows it, tests/battle_test.gd and battle_sim.gd check it.

const D := preload("res://scripts/data.gd")
## DEEP CUTS, the second expansion set (21 Dec): its cards, rules hooks and bot values live in deep_cuts.gd
const DC := preload("res://scripts/battle/deep_cuts.gd")
static var DEEP_CUTS := true

## Nero 20 Dec 13:13 "use the extra horizontal space to extend the garden": the one-screen sideways
## battle plays more lanes (8 on 16:9, 10 on a phone's 20:9); upright keeps 5.
static var COLS := 5
## Nero 20 Dec 12:10 "it must be all in the same screen": the one-screen sideways battle plays
## two rows a side (front + back, the middle row dropped); the upright layout keeps three.
static var ROWS := 3
const ROUNDS := 5
const TO_WIN := 3
const HAND_START := 5
const HAND_DRAW := 3
const HAND_MAX := 7

## LONG GAME (Nero 18:10-18:11 14 Dec: "a longer game... more cards, more mana ramp"; 25-card decks; every band
## has a leader): best of 7 (first to 4), water 3 -> 10, 25-card decks with at most 2 copies of a card, you keep
## your hand and draw 3 each round, and your band's LEADER card is in your hand every round (once per round).
## Off = the 0.17 best of 5 exactly (tests/classic_digest.gd sets it false).
static var LONG_GAME := false   # Nero 19:09 14 Dec: off, dev row "Long game" only
const LONG_ROUNDS := 7
const LONG_TO_WIN := 4
const LONG_WATER := [3, 4, 5, 6, 7, 8, 10]
const LONG_HAND_MAX := 10
## FIRST TO 5 (Nero 22:53 "a 5 wins needed mode"): a Settings > Try switch; best of nine.
static var FIRST_TO_5 := false
## WINS NEEDED (Nero 20 Dec 13:14 "an option that changes the number of needed wins, up to 5"): Settings > Battle
## "Wins to take the match" 1-5 (save.wins_needed). 0 = the default (best of 5, or FIRST_TO_5). A match is best of
## 2 x wins - 1 rounds; story matches keep the default.
static var WINS := 0
static func rounds() -> int:
	if LONG_GAME:
		return LONG_ROUNDS
	if WINS > 0:
		return WINS * 2 - 1
	return 9 if FIRST_TO_5 else ROUNDS
static func to_win() -> int:
	if LONG_GAME:
		return LONG_TO_WIN
	if WINS > 0:
		return WINS
	return 5 if FIRST_TO_5 else TO_WIN
static func hand_max() -> int:
	return LONG_HAND_MAX if LONG_GAME else HAND_MAX

## GARDEN WAR (Nero 18:17-18:19 14 Dec: "each turn is kind of a progress reset"; survivors stay, a first defeat
## scars, a second one removes; wrestlers on the fence, shooters as light help, back-lane supporters; damage
## that gets through hits the rival Skulled One, never the back row). Needs LONG_GAME.
## Roles: wrestlers only fight from the front of their own column and hit the rival front of the same column;
## a wrestler behind another waits and steps up when it falls. Shooters hit the weakest rival column front
## from anywhere. Supporters (flowers, Sunflower) never attack and are never targeted; their auras cover
## their whole column. Nobody hits a plant that stands behind another one. When a column has no rival front,
## the wrestler there BREACHES: it hits the rival Skulled One instead. When one side has no wrestlers or
## shooters left standing, every attacker of the other side hits the rival Skulled One once (OVERRUN).
## A column with a wrestler in front, a shooter in the middle and a supporter at the back is a TRIO.
## The match ends when a Skulled One reaches 0, or after round 7 (more Skulled One health wins).
static var WAR := true
static func war() -> bool:
	return WAR and LONG_GAME and not SHOWDOWN
static var SKULL_HP := 70
static var TRIO_ATK := 2   # THE LINE (Nero 18:27): wrestler + shooter + supporter in one column
static var TRIO_HP := 4
## COMBOS (Nero 18:27), war only. Overgrowth: a doom plant with a twin (merged on a twin, or the same kind
## elsewhere in your garden) fights x PAIR_K; a doom plant with no twin fights x LONE_K.
static var PAIR_K := 1.5
static var LONE_K := 1.0
## Choir: an Epic plant gets +1 health (and +1 attack per 2) for every kind of plant in your garden past the first.
static var CHOIR_CAP := 1
static var CHOIR_HP := 1
static var CHOIR_ATK_EVERY := 0   # +1 attack per this many kinds (0 = none)
## CHOIR REWORK (Nero 22 Dec 15:23 "Rework them, then rebalance"). The usefulness sims (21 Dec) showed one-fight
## health and ultimate charge never changed who wins; bodies on the board and lasting effects did. These cards now
## last the match, fire at once or reach further. Tunables for tests/choir_card_sim.gd (SET=...).
static var ANTHEM_KEEP := 50        # Anthem: the plant starts every later fight this charged (CHARGE_MAX = full)
static var HUSH_HP := 3             # Hush Tulip: + health (+1 more once the tulip is Grown)
static var BALLAD_START := 100      # Ballad Iris: the plants it lifts start every fight this charged
static var BAPTISE_HP := 7          # Baptise: + health for the match on the plant ...
static var BAPTISE_NEAR := 3        # ... and on each plant touching it
static var HARMONY_CAP := 2         # Harmony: kinds counted, up to this; per kind, for the match:
static var HARMONY_HP := 1          # ... + health
static var HARMONY_ATK := 1         # ... + attack
static var VERSE_HP := 3            # Verse: + health for the match on the plant and each plant touching it
static var LULLABY_ROUNDS := 3      # Lullaby: fights it stays for
static var LULLABY_WAIT := 2        # Lullaby: ticks the rival plants in its lane or touching it wait
static var BRIDGE_HALF := 1         # The Bridge: +attack and +health for the match without the song ...
static var BRIDGE_FULL := 3         # ... and with Verse and Chorus played earlier
static var MP_HP_K := 2.0           # Match Point: health multiplier on match point (attack doubles too)
static var MP_OTHER_ATK := 2        # Match Point: + attack this round on any other round
static var ENCORE_START := 100      # Encore Stage patch: a plant there starts every fight this charged ...
static var ENCORE_ATK := 3          # ... and fights with this much more attack
static var ANTHEM_ATK := 3          # Anthem: + attack for the match
static var BALLAD_ATK := 2          # Ballad Iris: + attack to the plants it lifts
static var ROSE_DIVA := 1           # Rose: + attack whenever an ally falls
static var EPIC_KIN_CAP := 0        # Choir band: an Epic plant gets +1 health per other Epic plant of yours, up to this

## Blight: a Grim plant with nothing touching it gets +BLIGHT_ATK attack and +BLIGHT_HP health.
static var BLIGHT_ATK := 2
static var BLIGHT_HP := 3
## Rot Patch: rots an empty rival square for ROT_ROUNDS rounds; rival plants in that lane and the lanes beside it
## start fights poisoned (Blight rework 22 Dec: one column of a 2-row board held 1-2 plants, worth +0.8 a copy).
static var ROT_ROUNDS := 3
static var ROT_POISON := 3
static var SURVIVOR_CLIMB := true
const ROLE := {"thistle": "wrestler", "moss": "wrestler", "cactus": "wrestler", "pitcher": "wrestler", "rose": "wrestler",
	"flytrap": "wrestler", "fern": "wrestler", "nightshade": "shooter", "dandelion": "shooter", "snowdrop": "shooter",
	"daisy": "shooter", "sunflower": "supporter", "strangler_fig": "wrestler", "burdock": "wrestler", "clover": "shooter", "bindweed": "shooter",
	"bellflower": "shooter", "mandrake": "shooter"}
const ROLE_NAME := {"wrestler": "WRESTLER", "shooter": "SHOOTER", "supporter": "SUPPORTER"}
const ROLE_HELP := {"wrestler": "Fights on the fence: from the front of its column it hits the rival front of the same column. Behind another plant it waits its turn. An open column lets it hit the rival Skulled One.",
	"shooter": "Light help from anywhere: hits the weakest rival plant on the fence.",
	"supporter": "Never attacks and is never hit. Lifts every plant in its column."}
## Flower abilities that reach every plant of yours in the flower's lane and the lanes beside it (not only the
## squares it touches). Card rework 22 Dec: Amp Lily. Other bands' threads may add theirs.
const LANE_FLOWERS := ["amp", "hush", "ballad"]   # Choir rework adds Hush Tulip and Ballad Iris
## Squares of side s a flower at p lifts: touching ones, or its lane and the lanes beside it for LANE_FLOWERS.
func flower_reach(s: int, p: Vector2i, sp: String) -> Array:
	var out: Array = around(p)
	if str(UNIT[sp].ab) in LANE_FLOWERS:
		for y in ROWS:
			for x in range(p.x - 1, p.x + 2):
				var q := Vector2i(x, y)
				if q != p and inside(q) and not (q in out):
					out.append(q)
	return out

static func role(sp: String) -> String:
	if is_flower(sp):
		return "supporter"
	return str(ROLE.get(sp, "wrestler"))

## Band leaders: one per band, always in hand, back every round. Art: assets/battle/cards/ld_<band>.jpg.
const LEADERS := {
	"ld_doom": {"name": "Old Root", "cost": 3, "target": "plant", "leader": "doom",
		"text": "Leader. A plant of yours climbs one stage; on a Final or bigger plant it counts as a merge. Back in your hand every round."},
	"ld_pit": {"name": "Pit Boss", "cost": 1, "target": "plant", "leader": "pit",
		"text": "Leader. A plant of yours takes a scar (+2 attack for the rest of the match) and gets +3 health this round. Back in your hand every round."},
	"ld_epic": {"name": "Choirmaster", "cost": 3, "target": "none", "leader": "epic",
		"text": "Leader. A daisy seedling sprouts on an empty square of yours, and every plant of yours starts the next fight with its ultimate a quarter charged. Back in your hand every round."},
	"ld_grim": {"name": "Black Lantern", "cost": 0, "target": "foe_plant", "leader": "grim",
		"text": "Leader. A rival plant and every rival plant touching it start the next fight poisoned (1 a tick for 6 ticks). Back in your hand every round."},
}

## 25-card band decks for the long game: at most 2 copies of any card (Nero 18:11 "make it 25").
const LONG_DECKS := {
	# roles (GARDEN WAR): every deck has wrestlers (W), shooters (S) and supporters (flowers, Sunflower)
	"doom": ["sow_fern", "sow_fern", "sow_pitcher", "sow_pitcher", "sow_sunflower", "sow_sunflower", "sow_daisy", "sow_daisy",
		"sow_dandelion", "sow_amp_lily", "sow_amp_lily", "sow_requiem_orchid", "sow_requiem_orchid", "sow_hush_tulip", "overgrow",
		"overgrow", "ripen", "ripen", "baptise", "baptise", "anthem", "anthem", "uproot", "frost", "reaper"],
	"pit": ["sow_thistle", "sow_thistle", "sow_dandelion", "sow_dandelion", "sow_cactus", "sow_cactus", "sow_rose", "sow_rose",
		"sow_daisy", "sow_nightshade", "sow_riot_poppy", "sow_riot_poppy", "sow_amp_lily", "fuse", "fuse", "mosh", "mosh", "overgrow",
		"overgrow", "anthem", "anthem", "frost", "uproot", "baptise", "weeds"],
	"epic": ["sow_daisy", "sow_daisy", "sow_rose", "sow_rose", "sow_flytrap", "sow_flytrap", "sow_dandelion", "sow_dandelion",
		"sow_hush_tulip", "sow_hush_tulip", "sow_ballad_iris", "sow_ballad_iris", "seed_burst", "seed_burst", "anthem", "anthem",
		"baptise", "baptise", "overgrow", "mosh", "frost", "reaper", "sow_amp_lily", "sow_sunflower", "sow_requiem_orchid"],
	"grim": ["sow_moss", "sow_moss", "sow_nightshade", "sow_nightshade", "sow_snowdrop", "sow_snowdrop", "sow_cactus", "sow_cactus",
		"sow_pitcher", "rot_patch", "rot_patch", "frost", "frost", "uproot", "uproot", "reaper", "reaper", "black_hail", "black_hail",
		"sow_requiem_orchid", "sow_requiem_orchid", "sow_riot_poppy", "sow_amp_lily", "overgrow", "baptise"],
}
const MAX_TICKS := 90
const CHARGE_MAX := 100
const GOD_HOLD := 2
const STAGES := ["Seedling", "Grown", "Final", "Titan", "Colossus", "God"]
const MULT := [1.0, 1.6, 2.3, 3.2, 4.4, 5.2]
## Merge points a Final+ plant needs to climb to the next giant tier.
const GIANT_PTS := [0, 0, 1, 1, 1]
## Balance thread 16:00: cheap Gods only for Overgrowth (doom) plants; the other bands climb slower.
const GIANT_PTS_SLOW := [0, 0, 1, 2, 4]

static func giant_need(c: Dictionary) -> int:
	var st := clampi(int(c.get("stage", 0)), 0, 4)
	return GIANT_PTS[st] if SHOWDOWN or type_of(c) == "doom" else GIANT_PTS_SLOW[st]

## Battle numbers per species. hp/atk are the seedling's; spd = ticks between actions.
const UNIT := {
	"daisy": {"hp": 6, "atk": 2, "spd": 3, "cost": 2, "ab": "martyr", "ult": "Dawn Burst",
		"help": "When it dies, plants touching it heal 3 and get +1 attack.", "ult_help": "Heals every ally 3."},
	"fern": {"hp": 7, "atk": 2, "spd": 3, "cost": 2, "ab": "slow", "ult": "Frond Lash",
		"help": "+1 attack every time it attacks (up to +5). Sown in round 1 or 2 it arrives Grown.", "ult_help": "Hits the whole enemy front row."},
	"thistle": {"hp": 9, "atk": 3, "spd": 3, "cost": 2, "ab": "thorns", "ult": "Burr Charge",
		"help": "Whoever hits it takes 1 back.", "ult_help": "Hits its target for triple damage."},
	"rose": {"hp": 7, "atk": 2, "spd": 2, "cost": 3, "ab": "diva", "ult": "Encore Slash",
		"help": "+1 attack whenever an ally dies.", "ult_help": "Hits two enemies for double damage."},
	"moss": {"hp": 12, "atk": 3, "spd": 4, "cost": 2, "ab": "taunt", "ult": "Overgrowth",
		"help": "Enemies in its column and the two beside it must hit the moss first. Sown on a Pot of Shame it arrives one stage up.", "ult_help": "Shields every plant touching it for 4."},
	"nightshade": {"hp": 7, "atk": 3, "spd": 3, "cost": 2, "ab": "poison", "ult": "Nightfall",
		"help": "Its hits poison (1 a tick for 3 ticks). +2 attack with nobody touching it.", "ult_help": "Poisons every enemy for 3."},
	"pitcher": {"hp": 10, "atk": 2, "spd": 3, "cost": 2, "ab": "digest", "ult": "Swallow",
		"help": "Heals 1 every time it hits.", "ult_help": "Swallows the weakest enemy below half health."},
	"dandelion": {"hp": 4, "atk": 1, "spd": 1, "cost": 1, "ab": "fast", "ult": "Seed Storm",
		"help": "Acts every tick.", "ult_help": "Hits every enemy for 1."},
	"flytrap": {"hp": 6, "atk": 2, "spd": 3, "cost": 2, "ab": "snap", "ult": "Masked Feast",
		"help": "Bites a second time when its target is below half health.", "ult_help": "Bites its target for triple damage."},
	"snowdrop": {"hp": 4, "atk": 1, "spd": 2, "cost": 1, "ab": "chill", "ult": "Frostbite",
		"help": "Its hits slow the target by 1 tick.", "ult_help": "The 2 nearest enemies wait 2 ticks."},
	"cactus": {"hp": 10, "atk": 2, "spd": 4, "cost": 2, "ab": "taunt", "ult": "Needle Wall",
		"help": "Enemies in its column and the two beside it must hit it first; whoever hits it takes 1 back.", "ult_help": "Shields every plant touching it for 4."},
	"sunflower": {"hp": 9, "atk": 2, "spd": 3, "cost": 2, "ab": "sun", "ult": "Solar Flare",
		"help": "Each time it attacks, the most hurt ally heals 1.", "ult_help": "Heals every ally 3."},
	# Duel band plants (Nero 19:31 card): art desk paints them; stand-in art until then.
	"strangler_fig": {"hp": 12, "atk": 2, "spd": 4, "cost": 2, "ab": "roots", "ult": "Strangle",
		"help": "Thorn. First Light: sown in round 1 it bursts out as a Colossus, in round 2 a Titan, in round 3 a Final, later Grown. When it's hit, the plants touching it heal 1.", "ult_help": "Hits its target for double damage and holds it for 2 ticks."},
	"burdock": {"hp": 9, "atk": 2, "spd": 3, "cost": 2, "ab": "grudge", "ult": "Burr Barrage",
		"help": "+1 attack every time it takes a hit (up to +4).", "ult_help": "Hits every enemy in its target's column."},
	"clover": {"hp": 4, "atk": 1, "spd": 3, "cost": 1, "ab": "huddle", "ult": "Lucky Leaf",
		"help": "+1 attack for every plant of yours touching it.", "ult_help": "Heals itself and every plant touching it 3."},
	"bindweed": {"hp": 10, "atk": 4, "spd": 3, "cost": 2, "ab": "bind", "ult": "Choking Vines",
		"help": "The plant it hits can't charge its ultimate for the rest of the fight.", "ult_help": "Every enemy in its column loses its charge and is bound."},
	# B-SIDES expansion plants (16 Dec): art desk paints them; stand-in art until then.
	"elder_oak": {"hp": 12, "atk": 3, "spd": 4, "cost": 3, "ab": "elder", "ult": "Ring Slam",
		"help": "Gold. Arrives Grown. At the start of every round it climbs one stage on its own, past Final too (it counts as a merge).", "ult_help": "Hits its target for triple damage."},
	"nettle": {"hp": 5, "atk": 3, "spd": 2, "cost": 3, "ab": "sting", "ult": "Sting Swarm",
		"help": "Gold. Sown after another card this round, it arrives Final.", "ult_help": "Hits two enemies for double damage."},
	# DEEP CUTS plants (21 Dec): stand-in art until the art lane paints them.
	"bellflower": {"hp": 8, "atk": 2, "spd": 3, "cost": 2, "ab": "toll", "ult": "Death Knell",
		"help": "Gold. Every time another plant of yours falls, the bell tolls: every plant of yours heals 3.", "ult_help": "Every rival plant loses its charge and takes 2."},
	"mandrake": {"hp": 6, "atk": 2, "spd": 3, "cost": 2, "ab": "scream", "ult": "Root Scream",
		"help": "Gold. As the fight starts it screams: rival plants in its lane wait 1 tick.", "ult_help": "Rival plants in its lane and the lanes beside it wait 2 ticks."},
	"amp_lily": {"hp": 3, "atk": 0, "spd": 0, "cost": 0, "ab": "amp", "help": "Never dies. Plants of yours in its lane and the lanes beside it get +2 attack (+3 once it is Grown)."},
	"riot_poppy": {"hp": 3, "atk": 0, "spd": 0, "cost": 0, "ab": "riot", "help": "Never dies. Plants touching it get +1 attack and -1 health (+2 attack once it is Grown). Free to sow."},
	"hush_tulip": {"hp": 3, "atk": 0, "spd": 0, "cost": 0, "ab": "hush", "help": "Never dies. Your plants in its lane and the lanes beside it get +3 health (+4 once it is Grown)."},
	"ballad_iris": {"hp": 3, "atk": 0, "spd": 0, "cost": 0, "ab": "ballad", "help": "Your plants in its lane and the lanes beside it get +2 attack, start every fight with their ultimate fully charged, and charge it twice as fast."},
	"requiem_orchid": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "ward", "help": "Plants touching it survive their first deadly hit with 1 health."},
}

## Nero 15 Dec 10:41 rarity by strength (10:47 "Let's call it Thorn"): card id -> "silver" | "gold" | "thorn",
## commons left out. Gold: at most 2 copies in a deck; Thorn: 1, and every band's starter holds one.
## The balance thread fills the table from card-power sims; Nero 10:46 "Make Overgrowth card gold".
## RARITY (Nero 15 Dec 10:41-12:01): rarity follows strength. Common (not listed) = fair for its cost, Silver a little
## above, Gold clearly above (at most 2 Gold copies per deck), Thorn far above (at most 1 per deck; every starter has one).
## Thorns are themed on timing: Strangler Fig is best early, Last Call and Hollow Crown late, Standing Ovation any time.
## a played Thorn stays out of a reshuffle when true; Nero 20 Dec 13:24 picked "Reshuffle everything" (false)
static var THORN_ONCE := false
const RARITY := {
	"sow_strangler_fig": "thorn", "last_call": "thorn", "standing_ovation": "thorn", "hollow_crown": "thorn",
	"overgrow": "gold", "sow_thistle": "gold", "sow_daisy": "gold", "sow_moss": "gold",
	"sow_fern": "silver", "sow_pitcher": "silver", "graft": "silver", "sow_dandelion": "silver", "sow_cactus": "silver",
	"sow_clover": "silver", "sow_flytrap": "silver", "sow_nightshade": "silver",
	# B-SIDES expansion (16 Dec): 2 common, 2 silver, 1 gold, 1 Thorn per band
	"xp_sun_gap": "silver", "xp_compost_heap": "silver", "sow_elder_oak": "gold", "xp_thousand_year_seed": "thorn",
	"xp_encore_riff": "silver", "xp_merch_run": "silver", "sow_nettle": "gold", "xp_stage_invasion": "thorn",
	"xp_lullaby": "silver", "xp_chorus": "silver", "xp_bridge": "gold", "xp_match_point": "thorn",
	"xp_drought": "silver", "xp_cuckoo_egg": "silver", "xp_plague_clock": "gold", "xp_ivy_creep": "thorn",
	# DEEP CUTS (21 Dec): 2 common, 2 silver, 1 gold, 1 Thorn per band (same table as deep_cuts.gd RARITY)
	"dc_transplant": "silver", "dc_deep_well": "silver", "dc_heartroot": "gold", "dc_pilgrimage": "thorn",
	"dc_pit_call": "silver", "dc_trophy_belt": "silver", "dc_pit_opener": "gold", "dc_king_of_the_pit": "thorn",
	"dc_cover_version": "silver", "dc_backing_vocals": "silver", "sow_bellflower": "gold", "dc_reunion_tour": "thorn",
	"dc_seed_of_rot": "silver", "dc_bootleg_tape": "silver", "sow_mandrake": "gold", "dc_drop_tuning": "thorn",
}

const SPELLS := {
	"overgrow": {"name": "Overgrow", "cost": 2, "target": "plant",
		"text": "A plant grows one stage and gets +2 attack and +2 health this round. On a Final or bigger plant it counts as a merge."},
	"ripen": {"name": "Long Ripening", "cost": 3, "target": "giant",
		"text": "A Final or bigger plant counts two merges at once. The road to a God."},
	"baptise": {"name": "Baptise", "cost": 0, "target": "plant",
		"text": "For the rest of the match: +7 health here and +3 on each plant touching it."},
	"mosh": {"name": "Mosh", "cost": 0, "target": "plant",
		"text": "A plant takes a scar (+2 attack for the rest of the match) and gets +4 health this round."},
	"fuse": {"name": "Fuse", "cost": 2, "target": "plant",
		"text": "A plant fuses with a plant of another kind touching it. Nothing touching? It pulls one from your deck. Both skills, both bodies."},
	"anthem": {"name": "Anthem", "cost": 0, "target": "plant",
		"text": "A plant gets +3 attack for the rest of the match, unleashes its ultimate on its first move, and starts every later fight with its ultimate half charged."},
	"seed_burst": {"name": "Seed Burst", "cost": 3, "target": "none",
		"text": "Two daisy seedlings pop up on empty squares of your garden."},
	# Thorns (Nero 15 Dec 11:24-12:01)
	"last_call": {"name": "Last Call", "cost": 1, "target": "none",
		"text": "Thorn. The rival loses one plant for every round already played, weakest first. Flowers stay. Round 1 does nothing."},
	"standing_ovation": {"name": "Standing Ovation", "cost": 3, "target": "none",
		"text": "Thorn. Daisies fill every empty square of your garden. The crowd leaves after this round's fight."},
	"hollow_crown": {"name": "Hollow Crown", "cost": 8, "target": "foe_plant",
		"text": "Thorn. Steal any rival plant: it moves to the same square of your garden (or your nearest free one) and fights for you."},
	# Duel band cards (Nero 19:31 card): Overgrowth, Mosh, Choir, Blight.
	"graft": {"name": "Graft", "cost": 1, "target": "plant",
		"text": "Take a cutting from a copy of the plant still in your deck (the copy stays): the plant climbs one stage. It counts as a merge."},
	"iron_bark": {"name": "Iron Bark", "cost": 1, "target": "plant",
		"text": "A Final or bigger plant takes half damage in the next fight."},
	"stage_dive": {"name": "Stage Dive", "cost": 0, "target": "plant",
		"text": "When the fight starts, a plant slams the rival plant across from it for its attack."},
	"death_wall": {"name": "Wall of Death", "cost": 1, "target": "plant",
		"text": "Every fighter of yours takes a scar: +2 attack for the rest of the match."},
	"choir_harmony": {"name": "Harmony", "cost": 2, "target": "plant",
		"text": "For the rest of the match, every plant of yours gets +1 attack and +1 health for each different kind you have (up to +2 and +2)."},
	"chorus_line": {"name": "Chorus Line", "cost": 2, "target": "plant",
		"text": "A seedling copy of one of your plants pops up on an empty square touching it."},
	"blight_spores": {"name": "Spore Cloud", "cost": 1, "target": "foe_plant",
		"text": "Every rival plant in one lane and the lanes beside it starts the next fight 3 ticks late, poisoned (2), and can't charge its ultimate in that fight."},
	"rot_patch": {"name": "Rot Patch", "cost": 1, "target": "foe_soil",
		"text": "Rot an empty square in the rival's garden for 3 rounds: nothing grows there, and rival plants in that lane and the lanes beside it start every fight poisoned (3)."},
	"weeds": {"name": "Weeds", "cost": 1, "target": "foe_soil",
		"text": "Weeds choke an empty square in the rival's garden: nothing can be sown there for a round."},
	"frost": {"name": "Frost", "cost": 1, "target": "foe_plant",
		"text": "A rival plant starts the next fight frozen: it waits 4 ticks and loses its charge."},
	# Environment cards (Nero 11:32): the only way to touch a flower. A God of Destruction drops by.
	"reaper": {"name": "Reaper's Visit", "cost": 1, "target": "foe_flower", "env": true,
		"text": "A God of Destruction stops by for a chat and, very politely, takes one rival flower or Seedling with them."},
	"black_hail": {"name": "Black Hail", "cost": 2, "target": "foe_flower", "env": true,
		"text": "A God of Destruction sneezes. Every rival flower and Seedling in that lane is gone."},
	"uproot": {"name": "Uproot", "cost": 3, "target": "foe_plant",
		"text": "Pull up a rival Seedling, or knock a Grown rival plant back to a Seedling. Final and bigger plants hold on."},
}

## B-SIDES, the first expansion set (Nero 16 Dec 13:57: "covers all bands, with different rarities and effects...
## reciprocal positioning, planting on the opponent's garden, mana management, card management, effects that go
## across turns, effects that only work on nth turn, long combos, searchers"). Six cards a band: 2 common, 2 silver,
## 1 gold, 1 Thorn. The MIRROR SQUARE of one of your squares is the same square in the rival garden (same column,
## same distance from the fence). Cards that sit in the rival garden (Crowd Surfer, Lullaby, Cuckoo Egg, Ivy Creep) are
## SQUATTERS: nothing can be sown on them while they stay (side.squat, mirrored in side.weeds).
static var EXPANSION := true
const XP_SPELLS := {
	# Overgrowth
	"xp_seed_vault": {"name": "Seed Vault", "cost": 0, "target": "none", "band": "doom",
		"text": "Search your deck for a plant card and put it in your hand: one that matches a plant in your garden if you can (so you can merge it)."},
	"xp_rain_barrel": {"name": "Rain Barrel", "cost": 0, "target": "none", "band": "doom",
		"text": "Next round you get 3 more water."},
	"xp_sun_gap": {"name": "Sun Gap", "cost": 2, "target": "plant", "band": "doom",
		"text": "A plant of yours climbs one stage, two if it is Grown or smaller and no rival plant stands across from it in its lane. Counts as a merge."},
	"xp_compost_heap": {"name": "Compost Heap", "cost": 0, "target": "none", "band": "doom",
		"text": "Throw away every flower card in your hand: +2 water and draw a card for each."},
	"xp_thousand_year_seed": {"name": "Thousand-Year Seed", "cost": 2, "target": "soil", "band": "doom",
		"text": "Thorn. Keep. Plant a sleeping seed: it doesn't fight. At the start of round 3 (or of the next round, if you plant it later) it wakes as an Elder Oak God. A rival can still pull up the seed."},
	# Mosh
	"xp_face_off": {"name": "Face-Off", "cost": 0, "target": "plant", "band": "pit",
		"text": "For the rest of the match, a plant of yours gets +3 attack and +3 health while a rival plant stands across from it in its lane."},
	"xp_crowd_surfer": {"name": "Crowd Surfer", "cost": 1, "target": "foe_soil", "band": "pit",
		"text": "Throw a surfer onto an empty rival square. As the fight starts it slams every rival plant touching it for 5, then surfs back: this card returns to your hand next round."},
	"xp_encore_riff": {"name": "Encore Riff", "cost": 0, "target": "plant", "band": "pit",
		"text": "A plant takes a scar (+2 attack for the match). Played after another card this round, it takes two."},
	"xp_merch_run": {"name": "Merch Run", "cost": 0, "target": "none", "band": "pit",
		"text": "Draw 2 cards. Next round you get 2 less water."},
	"xp_stage_invasion": {"name": "Stage Invasion", "cost": 2, "target": "plant", "band": "pit",
		"text": "Thorn. Keep. A plant of yours (Final or smaller) jumps the fence and swaps places with the rival's biggest fighter, wherever it stands and whatever its size: each fights for its new side."},
	# Choir
	"xp_setlist": {"name": "Setlist", "cost": 0, "target": "none", "band": "epic",
		"text": "Search your deck for a plant card of a kind you don't have in your garden yet and put it in your hand."},
	"xp_lullaby": {"name": "Lullaby", "cost": 1, "target": "foe_soil", "band": "epic",
		"text": "Plant a lullaby on an empty rival square for 3 fights: rival plants in its lane or touching it start those fights asleep (they wait 2 ticks)."},
	"xp_verse": {"name": "Verse", "cost": 0, "target": "plant", "band": "epic",
		"text": "A plant and every plant touching it get +3 health for the rest of the match and start this fight half charged. Song part 1 of The Bridge."},
	"xp_chorus": {"name": "Chorus", "cost": 1, "target": "none", "band": "epic",
		"text": "A daisy seedling sprouts on an empty square of yours. Song part 2 of The Bridge."},
	"xp_bridge": {"name": "The Bridge", "cost": 1, "target": "none", "band": "epic",
		"text": "Keep. Every plant of yours gets +1 attack and +1 health for the rest of the match: +3 and +3 if you played a Verse and a Chorus earlier this match (any rounds)."},
	"xp_match_point": {"name": "Match Point", "cost": 0, "target": "none", "band": "epic",
		"text": "Thorn. Keep. On match point (either side one round win from the match) or the last round: every plant of yours fights with double attack and double health. Any other round: +2 attack this round."},
	# Blight
	"xp_hex_mirror": {"name": "Hex Mirror", "cost": 0, "target": "foe_plant", "band": "grim",
		"text": "Hold up the mirror to a rival plant: it starts the next fight poisoned for twice its own attack, and 3 ticks late."},
	"xp_second_pressing": {"name": "Second Pressing", "cost": 0, "target": "none", "band": "grim",
		"text": "Take the last card you played this match, plant or spell (not a Thorn or a Second Pressing), back from your discard into your hand."},
	"xp_drought": {"name": "Drought", "cost": 1, "target": "none", "band": "grim",
		"text": "Next round the rival gets 4 less water."},
	"xp_cuckoo_egg": {"name": "Cuckoo Egg", "cost": 2, "target": "foe_soil", "band": "grim",
		"text": "Lay an egg on an empty rival square: rival plants touching it fight with 2 less health. Two rounds later it hatches: a Grown Nightshade of yours appears on its mirror square in your garden (or your nearest free square)."},
	"xp_plague_clock": {"name": "Plague Clock", "cost": 2, "target": "none", "band": "grim",
		"text": "Start the clock: from this fight on, every rival plant starts each fight poisoned for 3, then 6, then 9... (3 more every round). Once per match."},
	"xp_ivy_creep": {"name": "Ivy Creep", "cost": 2, "target": "foe_soil", "band": "grim",
		"text": "Thorn. Plant ivy on an empty rival square. At the start of every round, and once as you plant it, it creeps onto one more empty rival square beside it (up to 5). Rival plants touching the ivy fight with -2 attack and -3 health, and start every fight poisoned (3)."},
}
const EXPANSION_CARDS := {
	"doom": ["xp_seed_vault", "xp_rain_barrel", "xp_sun_gap", "xp_compost_heap", "sow_elder_oak", "xp_thousand_year_seed"],
	"pit": ["xp_face_off", "xp_crowd_surfer", "xp_encore_riff", "xp_merch_run", "sow_nettle", "xp_stage_invasion"],
	"epic": ["xp_setlist", "xp_lullaby", "xp_verse", "xp_chorus", "xp_bridge", "xp_match_point"],
	"grim": ["xp_hex_mirror", "xp_second_pressing", "xp_drought", "xp_cuckoo_egg", "xp_plague_clock", "xp_ivy_creep"],
}
const XP_NO_TARGET := ["xp_seed_vault", "xp_rain_barrel", "xp_compost_heap", "xp_merch_run", "xp_setlist", "xp_chorus",
	"xp_bridge", "xp_match_point", "xp_second_pressing", "xp_drought", "xp_plague_clock"]
const IVY_MAX := 5
## Keep: these stay in your hand from round to round until you play them (the hand is redrawn every round).
const XP_KEEP := ["xp_match_point", "xp_bridge", "xp_thousand_year_seed", "xp_stage_invasion"]
const SQUAT_NAME := {"surfer": "Crowd Surfer", "lullaby": "Lullaby", "cuckoo": "Cuckoo Egg", "ivy": "Ivy Creep"}

## Archetypes (Nero 10 Dec 11:29): band type synergy + a core mechanic.
const ARCHETYPES := {
	"doom": {"name": "Overgrowth", "type": "doom", "how": "Merge and tank your way to a Plant God and its Overgod.",
		"deck": ["sow_fern", "sow_fern", "sow_fern", "sow_pitcher", "sow_pitcher", "sow_pitcher", "sow_amp_lily", "sow_requiem_orchid",
			"overgrow", "overgrow", "overgrow", "overgrow", "sow_sunflower", "sow_sunflower", "ripen", "ripen"]},
	"pit": {"name": "Mosh", "type": "pit", "how": "Fuse plants into hybrids and hit hard.",
		"deck": ["sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_dandelion", "sow_dandelion", "sow_riot_poppy",
			"sow_riot_poppy", "sow_rose", "sow_cactus", "fuse", "mosh", "mosh", "sow_cactus", "overgrow"]},
	"epic": {"name": "Choir", "type": "epic", "how": "Swarm the plot with cheap small plants that lift each other.",
		"deck": ["sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_rose", "sow_rose", "sow_hush_tulip", "sow_ballad_iris",
			"seed_burst", "seed_burst", "seed_burst", "anthem", "sow_flytrap", "sow_flytrap", "baptise", "overgrow"]},
	"grim": {"name": "Blight", "type": "grim", "how": "Wreck the rival's garden before it can grow.",
		"deck": ["sow_moss", "sow_moss", "sow_moss", "sow_nightshade", "sow_nightshade", "sow_nightshade", "weeds", "weeds", "weeds",
			"frost", "reaper", "uproot", "sow_snowdrop", "black_hail", "sow_snowdrop", "sow_moss"]},
}

## DUEL DECKS + COMBOS (Nero 19:20 14 Dec: "two cards combos that happen randomly that are much stronger in
## the duels... Still few cards, maybe 20, cap at 2, but combos"). Each band: 20 themed cards, at most 2 copies,
## and two pairs. Draw both cards of a pair into the same hand and they glow; play both in one round and the
## second one sets off the combo. The pairs use starter species only, so every player can draw them.
static var DUEL20 := true
const DUEL_DECKS := {
	# Nero 19:31: "never" borrow cards from other bands. Only each band's own cards, at most 2 copies.
	"doom": ["sow_fern", "sow_fern", "sow_pitcher", "sow_pitcher", "sow_sunflower", "sow_sunflower", "sow_amp_lily", "sow_amp_lily",
		"sow_requiem_orchid", "sow_requiem_orchid", "overgrow", "overgrow", "ripen", "ripen", "graft", "graft", "iron_bark", "iron_bark",
		"sow_strangler_fig"],
	"pit": ["sow_thistle", "sow_thistle", "sow_dandelion", "sow_dandelion", "sow_cactus", "sow_cactus", "sow_rose", "sow_rose",
		"sow_riot_poppy", "sow_riot_poppy", "fuse", "fuse", "mosh", "mosh", "stage_dive", "last_call", "death_wall", "death_wall",
		"sow_burdock", "sow_burdock"],
	"epic": ["sow_daisy", "sow_daisy", "sow_rose", "sow_rose", "sow_flytrap", "sow_flytrap", "sow_hush_tulip", "sow_hush_tulip",
		"sow_ballad_iris", "standing_ovation", "anthem", "anthem", "baptise", "choir_harmony", "choir_harmony",
		"chorus_line", "chorus_line", "sow_clover", "sow_clover"],
	"grim": ["sow_moss", "sow_moss", "sow_nightshade", "sow_nightshade", "sow_snowdrop", "sow_snowdrop",
		"frost", "frost", "hollow_crown", "reaper", "black_hail", "rot_patch", "rot_patch", "blight_spores", "blight_spores",
		"sow_bindweed", "sow_bindweed"],
}
const COMBOS := [
	{"id": "deep_harvest", "band": "doom", "a": "overgrow", "b": "ripen", "name": "DEEP HARVEST",
		"text": "Overgrow + Long Ripening: that plant climbs another stage and gets +6 health this round."},
	{"id": "old_growth", "band": "doom", "a": "sow_fern", "b": "sow_requiem_orchid", "name": "OLD GROWTH",
		"text": "Fern + Requiem Orchid: every fern of yours climbs a stage."},
	{"id": "pit_fusion", "band": "pit", "a": "fuse", "b": "mosh", "name": "PIT FUSION",
		"text": "Fuse + Mosh: that plant takes two more scars (+4 attack for the match)."},
	{"id": "riot_wall", "band": "pit", "a": "sow_thistle", "b": "sow_riot_poppy", "name": "RIOT WALL",
		"text": "Thistle + Riot Poppy: every thistle of yours takes a scar (+2 attack for the match)."},
	{"id": "full_choir", "band": "epic", "a": "seed_burst", "b": "anthem", "name": "FULL CHOIR",
		"text": "Seed Burst + Anthem: every plant of yours starts the fight with its ultimate fully charged."},
	{"id": "duet", "band": "epic", "a": "sow_daisy", "b": "sow_rose", "name": "DUET",
		"text": "Daisy + Rose: every daisy and rose of yours gets +4 health and starts half charged."},
	{"id": "shatter", "band": "grim", "a": "frost", "b": "uproot", "name": "SHATTER",
		"text": "Frost + Uproot: every rival plant in that column freezes and drops a stage."},
	{"id": "black_moss", "band": "grim", "a": "sow_nightshade", "b": "sow_moss", "name": "BLACK MOSS",
		"text": "Nightshade + Moss: every rival plant starts the next fight poisoned."},
]
var combo_log: Array = []      # {s, id, name, p} for the screen

## The combo pairs a card belongs to (duels only).
static func combos_of(id: String) -> Array:
	var out: Array = []
	if not DUEL20 or LONG_GAME or SHOWDOWN:
		return out
	for cb in COMBOS:
		if cb.a == id or cb.b == id:
			out.append(cb)
	return out

## Is this card of side s lit: its partner is in the same hand, or was played this round?
func combo_lit(s: int, id: String) -> bool:
	for cb in combos_of(id):
		var other: String = cb.b if cb.a == id else cb.a
		if str(cb.id) in side[s].get("combos_done", []):
			continue
		var h: Array = side[s].hand.duplicate()
		h.erase(id)
		if other in h or other in side[s].get("rplayed", []):
			return true
	return false

func _check_combo(s: int, id: String, p: Vector2i) -> void:
	if not side[s].has("rplayed"):
		side[s]["rplayed"] = []
	if not side[s].has("combos_done"):
		side[s]["combos_done"] = []
	for cb in combos_of(id):
		var other: String = cb.b if cb.a == id else cb.a
		if other in side[s].rplayed and not (str(cb.id) in side[s].combos_done):
			side[s].combos_done.append(str(cb.id))
			_combo(s, str(cb.id), p)
			combo_log.append({"s": s, "id": cb.id, "name": cb.name, "p": p})
			rec.append("  COMBO %s %s" % [["you", "rival"][s], cb.name])
			break
	side[s].rplayed.append(id)

func _combo(s: int, cid: String, p: Vector2i) -> void:
	var c: Dictionary = at(s, p)
	match cid:
		"deep_harvest":
			if not c.is_empty() and not is_flower(c.sp):
				_climb(c, true)
				c.boost_hp = int(c.boost_hp) + 6
		"old_growth":
			for q in plants(s):
				if str(at(s, q).sp) == "fern":
					_climb(at(s, q), true)
		"pit_fusion":
			if not c.is_empty() and not is_flower(c.sp):
				c.scars = int(c.scars) + 2
		"riot_wall":
			for q in plants(s):
				if str(at(s, q).sp) == "thistle":
					at(s, q).scars = int(at(s, q).scars) + 1
		"full_choir":
			for q in plants(s):
				at(s, q).charge0 = CHARGE_MAX
		"duet":
			for q in plants(s):
				var o: Dictionary = at(s, q)
				if str(o.sp) in ["daisy", "rose"]:
					o.boost_hp = int(o.boost_hp) + 4
					o.charge0 = maxi(int(o.charge0), CHARGE_MAX / 2)
		"shatter":
			for y in ROWS:
				var f: Dictionary = at(1 - s, Vector2i(p.x, y))
				if not f.is_empty() and not is_flower(f.sp):
					f.frost = maxi(int(f.frost), 4)
					f.stage = maxi(0, int(f.stage) - 1)
		"black_moss":
			for q in plants(1 - s):
				var f: Dictionary = at(1 - s, q)
				if not is_flower(f.sp):
					f["blight"] = 3

## Band traits (Nero 12:21: merge and swarm decks should rarely face an empty garden).
const TRAITS := {
	"doom": "Deep Roots: a Grown or bigger plant that dies drops back to a Seedling instead. One Root: your single tallest Overgrowth plant (Final or bigger) gets +10% health and attack per stage while you field 3 fighters or fewer.",
	"epic": "Sprouting Choir: each round, while you have fewer than 3 plants, a daisy seedling sprouts.",
	"pit": "Mosh Pit: a plant that kills a rival gets +1 attack for the rest of the match.",
	"grim": "Rot: every hit from your plants poisons for 1 more.",
}

## Banner-only species a player has not unlocked are swapped for a base plant of the same type.
const SWAP := {"pitcher": "fern", "dandelion": "thistle", "flytrap": "rose", "snowdrop": "nightshade", "cactus": "thistle", "sunflower": "fern"}

static func archetype_deck(id: String, owned: Array = []) -> Array:
	var out: Array = []
	var base: Array = LONG_DECKS[id] if LONG_GAME and LONG_DECKS.has(id) else (DUEL_DECKS[id] if DUEL20 and DUEL_DECKS.has(id) else ARCHETYPES[id].deck)
	for c in base:
		var sp: String = c.substr(4) if c.begins_with("sow_") else ""
		var cid: String = "sow_" + SWAP[sp] if SWAP.has(sp) and not (sp in owned) else c
		if LONG_GAME and cid != c and out.count(cid) + _count_base_left(base, out, cid) >= 2:
			# the long game keeps at most 2 copies: an unowned species becomes another starter of its role
			var alts: Array = SWAP_ROLE.get(role(sp), []) + SWAP_ROLE.wrestler + SWAP_ROLE.shooter + SWAP_ROLE.supporter
			for alt in alts:
				if out.count("sow_" + alt) + _count_base_left(base, out, "sow_" + alt) < 2:
					cid = "sow_" + alt
					break
		out.append(cid)
	return out

## Starter species by role, for long-game swaps (every player owns these).
const SWAP_ROLE := {"wrestler": ["thistle", "rose", "moss", "fern"], "shooter": ["nightshade", "daisy"],
	"supporter": ["amp_lily", "hush_tulip", "requiem_orchid"]}

## Copies of id still to come in base after the cards already placed in out.
static func _count_base_left(base: Array, out: Array, id: String) -> int:
	return base.slice(out.size()).count(id)


## Bot rivals: name, archetype, smarts (0 random .. 2 greedy).
const RIVALS := {
	"grimgor": {"name": "Grimgor", "arch": "pit", "smarts": 1},
	"vex": {"name": "Sister Vex", "arch": "epic", "smarts": 2},
	"kettlebrand": {"name": "Kettlebrand", "arch": "doom", "smarts": 2},
	"mildew": {"name": "Mother Mildew", "arch": "grim", "smarts": 2},
}

## SHOWDOWN (plan "The fast close", 14 Dec): one match = 4 setup turns (water 3,4,5,6, unspent
## water carries over, open with 5 cards, draw 2 a turn, the hand is kept), then ONE lane clash:
## each column is a lane, plants only fight plants in their own column. Win 3+ lanes to win.
## Off = classic best of 5, exactly as before.
static var SHOWDOWN := false
const SETUP_TURNS := 4
## SHOWDOWN base stats and lane-clash abilities, from the grey-box (lane-clash-greybox.html, with the
## 14 Dec tuning: Daisy 5 health). Applied in _sd_stats() and _fight_lanes() only when SHOWDOWN.
## th = thorns (whoever hits it takes th per hit); fx: grow (+1 attack after every exchange), heal
## (heals 1 after every exchange), first (strikes first), twice (hits twice), rose (+1 attack per other
## plant of yours in its lane), sun / nsh / snow (when-sown effects, in _play).
const SHOWDOWN_UNIT := {
	"fern": {"atk": 2, "hp": 4, "fx": "grow"}, "pitcher": {"atk": 1, "hp": 7, "fx": "heal"},
	"sunflower": {"atk": 1, "hp": 5, "fx": "sun"}, "moss": {"atk": 2, "hp": 8},
	"cactus": {"atk": 1, "hp": 5, "th": 2}, "thistle": {"atk": 2, "hp": 4, "th": 1},
	"dandelion": {"atk": 2, "hp": 2, "fx": "twice"}, "rose": {"atk": 2, "hp": 3, "fx": "rose"},
	"flytrap": {"atk": 3, "hp": 2, "fx": "first"}, "daisy": {"atk": 1, "hp": 5},
	"nightshade": {"atk": 3, "hp": 3, "fx": "nsh"}, "snowdrop": {"atk": 1, "hp": 3, "fx": "snow"}}
## Lane flowers in the showdown: every flower lifts every fighter of yours in its lane (grey-box).
const SD_FLOWER := {"amp": [1, 0], "riot": [2, -1], "hush": [0, 2], "ballad": [1, 1]}
## Grey-box: at most 8 cards in hand (a draw past that is skipped).
const SD_HAND_MAX := 8
## Grey-box: a lane fight stops after this many exchanges (survivors then compare health).
const SD_EXCHANGES := 14
const SD_PATH := "res://scripts/battle/showdown_cards.gd"
## Targets of the showdown spells, as battle_rules understands them.
const SD_TARGET := {"crowning_night": "plant", "wall_of_death": "plant", "circle_pit": "none", "grand_chorus": "none",
	"harmony": "plant", "deep_graft": "plant", "spore_cloud": "foe_plant", "rot_bloom": "none"}
static var _sd_consts: Dictionary = {}

## Constants of showdown_cards.gd ({} while that file is missing or broken).
static func sd_consts() -> Dictionary:
	if _sd_consts.is_empty() and ResourceLoader.exists(SD_PATH):
		var scr = load(SD_PATH)
		if scr is Script:
			_sd_consts = (scr as Script).get_script_constant_map()
	return _sd_consts

static func sd_table(name: String) -> Dictionary:
	var v = sd_consts().get(name, {})
	return v if v is Dictionary else {}

## True when id is a piece or the payoff of any band's combo.
static func combo_card(id: String) -> bool:
	var cm := sd_table("COMBO")
	for b in cm:
		var e = cm[b]
		if e is Dictionary and (id in e.get("pieces", []) or str(e.get("payoff", "")) == id):
			return true
	return false

## HEADLINER (Nero 12:17 idea 11, "with limitations"): one plant from your Quiet Plot joins the match.
## Limits: one per match, a card in every hand until played, starts Grown and never grows past it,
## can't merge, fuse or be overgrown. It lifts the plants touching it: +1 health, and +1 attack too
## when its garden twin is Final or a giant (big).
static func card(id: String) -> Dictionary:
	if LEADERS.has(id):
		return LEADERS[id]
	if PATCH_CARDS.has(id):
		var pc: Dictionary = PATCH_CARDS[id].duplicate()
		pc["cost"] = 0
		pc["target"] = "patch"
		return pc
	if id.begins_with("hl_"):
		var hsp := id.substr(3)
		if not UNIT.has(hsp):
			return {}
		var hu: Dictionary = UNIT[hsp]
		return {"name": "Headliner " + str(D.SPECIES[hsp].common).capitalize(), "cost": 3, "target": "soil", "species": hsp, "headliner": true,
			"text": "Your own %s from the garden takes the stage, Grown (%d health, %d attack). It can't merge or grow, but the plants touching it get +1 health (+1 attack too if it's Final or bigger in your garden). Once per match." % [str(D.SPECIES[hsp].common), int(round(hu.hp * MULT[1])), int(round(hu.atk * MULT[1]))]}
	if id.begins_with("sow_"):
		var sp := id.substr(4)
		if not UNIT.has(sp):
			return {}
		var u: Dictionary = UNIT[sp]
		var nm: String = str(D.SPECIES[sp].common).capitalize()
		if SHOWDOWN:
			var sd_t: String = str(sd_table("SD_TEXT").get(id, u.help))
			if not is_flower(sp):
				var bs := base_stats(sp)
				sd_t = "%d health, %d attack. %s Sow it on a plant of its band to merge it up a stage." % [int(bs.hp), int(bs.atk), sd_t]
			return {"name": "Sow " + nm, "cost": u.cost, "target": "soil_or_twin", "species": sp, "text": sd_t}
		var txt := ("Support: %s" % u.help) if is_flower(sp) else ("%d health, %d attack. %s Ultimate %s: %s" % [u.hp, u.atk, u.help, u.ult, u.ult_help])
		return {"name": "Sow " + nm, "cost": u.cost, "target": "soil_or_twin", "species": sp,
			"text": txt + " Sow it on its twin to merge it up a stage."}
	if XP_SPELLS.has(id):
		return XP_SPELLS[id]
	if DC.SPELLS.has(id):
		return DC.SPELLS[id]
	if SPELLS.has(id):
		if SHOWDOWN:
			var sd_s: Dictionary = SPELLS[id].duplicate()
			sd_s["name"] = str(sd_table("SD_NAME").get(id, sd_s.name))
			sd_s["text"] = str(sd_table("SD_TEXT").get(id, sd_s.text))
			return sd_s
		return SPELLS[id]
	var ns := sd_table("NEW_SPELLS")
	if ns.has(id) and ns[id] is Dictionary:
		var d: Dictionary = ns[id].duplicate()
		d["target"] = SD_TARGET.get(id, str(d.get("target", "none")))
		return d
	return {}

## A seedling's base {"hp", "atk"} for species sp: the grey-box numbers in the showdown, UNIT otherwise.
## (Card faces and badges should read this, not UNIT, so they match the showdown.)
static func base_stats(sp: String) -> Dictionary:
	if SHOWDOWN and SHOWDOWN_UNIT.has(sp):
		return {"hp": int(SHOWDOWN_UNIT[sp].hp), "atk": int(SHOWDOWN_UNIT[sp].atk)}
	var u: Dictionary = UNIT.get(sp, {})
	return {"hp": int(u.get("hp", 0)), "atk": int(u.get("atk", 0))}

static func is_flower(sp: String) -> bool:
	return D.SPECIES.has(sp) and D.SPECIES[sp].kind == "flower"

## Sims only (tests/choir_card_sim.gd SET): water costs to try before they go into the card tables. Empty in the game.
static var COST_TUNE := {}
static func cost(id: String) -> int:
	if COST_TUNE.has(id):
		return int(COST_TUNE[id])
	return int(card(id).get("cost", 9))

# ------------------------------------------------------------------ state

var rng := RandomNumberGenerator.new()
var seed_code := 0
var rival := "grimgor"
## Two sides, 0 = you, 1 = the bot. grid: COLS*ROWS cells, each {} or a plant dict.
var side: Array = []
var round_i := 0
var score := [0, 0]
var phase := "plant"       # plant, fight, over
var winner := -1           # 0, 1, or 2 = draw
var overgod := -1          # side whose Overgod rose
var log: Array = []        # events of the last fight, for the screen
var last_round := {}       # {winner, survivors, grew}
var next_uid := 1
## Special tiles (Nero 12:17, ideas 1-7): the same squares on both sides, rolled per match.
## The Altar of the Gods is always there: a God raises its Overgod only while standing on it.
const TILES := {
	"altar": {"name": "Altar of the Gods", "plant": true, "help": "A God standing here when a fight ends raises its Overgod and wins."},
	"pond": {"name": "Pond", "plant": false, "help": "Plants touching it heal 1 every 3 ticks."},
	"spotlight": {"name": "Spotlight", "plant": true, "help": "The plant here charges its ultimate twice as fast."},
	"amp": {"name": "Amp Stack", "plant": false, "help": "+1 attack for every plant in this column."},
	"compost": {"name": "Compost Heap", "plant": true, "help": "A survivor standing here grows two stages, not one."},
	"hedge": {"name": "Thorn Hedge", "plant": false, "help": "Rival plants attacking down this column get scratched for 1."},
}
## Nero 06:32-06:34 15 Dec "Tombstones are useless ... Can we reskin them?": rules kept, the look becomes a gig leftover
static var GRAVES := true
## Nero 06:41: "Pot of Shame": a fallen plant leaves the cracked pot it was dragged back into ("a metal plant
## would never stay in a pot!"). Rules unchanged; code still calls it a grave.
const GRAVE_HELP := "A plant fell here and got stuck back in a pot, the shame of it. Moss sown on it starts a stage up; a daisy falling beside one heals double."
## Weather (idea 8), rolled each round, the same for both gardens.
const WEATHER := {
	"clear": {"name": "Clear night", "help": "Nothing in the air."},
	"rain": {"name": "Rain", "help": "Every plant heals 1 every 4 ticks."},
	"heat": {"name": "Heatwave", "help": "+1 attack and -2 health for every plant."},
	"eclipse": {"name": "Eclipse", "help": "Ultimates charge half again as fast."},
	"fog": {"name": "Fog", "help": "Everyone waits 2 ticks before the first swing."},
}
var player_arch := ""
var rival_arch := ""
## Comeback rule (Nero picked it 13:29): the loser of a round gets +3 water next round,
## and plant seedlings it sows that round start Grown. On.
static var COMEBACK := true
var underdog := -1         # balance hook: overrides the rival's band when set
var tiles := {}             # Vector2i -> tile id, mirrored on both sides
var weather := "clear"
var start_units: Array = []  # every fighter as the last fight began (the screen replays the log on these)
## Nero 14:57: "records my games, so that I can then post them here". One plain-text line per event.
var rec: PackedStringArray = []
## B-SIDES: things that happen off the fight (round start, squatters) for the screen to call out:
## {s, p (Vector2i, x -1 = no square), txt}. The screen takes them and clears the list.
var xp_notes: Array = []
## Rival difficulty (Nero 14:59, card A): 0 Easy (rival plays loosely, 1 less water), 1 Normal, 2 Hard (+1 water).
var level := 1
## SHOWDOWN: setup turn 1..SETUP_TURNS (0 outside the showdown).
var turn := 0

## Story duels (story/campaign.json "lane" keys, design/story-lane-clash.md): set these before setup().
## fixed_decks[s]: keep the deck given to setup (the story's rival_deck) instead of the band's 24-card deck.
var fixed_decks := [false, false]
var deck_extra := [[], []]      # you_extra / rival_extra: cards shuffled into that side's deck
var no_combo := false           # no_combo_cards (e1): no combo pieces or payoffs in either deck
var stack_combo := [0, 0]       # stack_combo_by: that side holds its whole combo by this setup turn
var altar_lane := -1            # altar_lane: the Altar is the back square of this lane

var skull := [70, 70]          # GARDEN WAR: each Skulled One's health
var skull_hit := [0, 0]        # damage each Skulled One took in the last fight
var gone: Array = []            # GARDEN WAR: plants that left after the last fight (second defeat)

func setup(seed_value: int, rival_id := "grimgor", deck: Array = [], rival_deck: Array = [], headliner: Dictionary = {}) -> void:
	skull = [SKULL_HP, SKULL_HP]
	skull_hit = [0, 0]
	var starter := archetype_deck("epic")
	seed_code = seed_value
	rng.seed = seed_value
	rival = rival_id
	var d0: Array = deck if not deck.is_empty() else starter
	var d1: Array = rival_deck if not rival_deck.is_empty() else archetype_deck(str(RIVALS[rival_id].arch), SWAP.keys())
	var bands := ["", ""]
	turn = 0
	if SHOWDOWN:
		var dk := sd_table("DECKS")
		bands = [player_arch if player_arch != "" else _deck_band(d0), rival_arch if rival_arch != "" else (_deck_band(rival_deck) if not rival_deck.is_empty() else str(RIVALS[rival_id].arch))]
		if dk.has(bands[0]) and dk[bands[0]] is Array and not bool(fixed_decks[0]):
			d0 = dk[bands[0]]
		if dk.has(bands[1]) and dk[bands[1]] is Array and not bool(fixed_decks[1]):
			d1 = dk[bands[1]]
		d0 = d0 + (deck_extra[0] as Array)
		d1 = d1 + (deck_extra[1] as Array)
		if no_combo:
			d0 = _no_combo(d0)
			d1 = _no_combo(d1)
	side = [_new_side(d0), _new_side(d1)]
	for s2 in 2:
		side[s2].band = bands[s2]
		if SHOWDOWN and int(stack_combo[s2]) > 0:
			_stack_combo(s2, int(stack_combo[s2]))
	round_i = 0
	underdog = -1
	score = [0, 0]
	phase = "plant"
	winner = -1
	overgod = -1
	if not SHOWDOWN and not headliner.is_empty() and UNIT.has(str(headliner.get("sp", ""))) and not is_flower(str(headliner.sp)):
		side[0].headliner = {"sp": str(headliner.sp), "big": bool(headliner.get("big", false)), "played": false}
	_roll_tiles()
	rec = PackedStringArray()
	var tl: Array = []
	for q in tiles:
		tl.append("%s@%d,%d" % [tiles[q], q.x, q.y])
	var sws: Array = []
	if FIRST_TO_5:
		sws.append("five")
	if KEEP_DRAW:
		sws.append("draw2")
	if PATCHES:
		sws.append("patches")
	# logs thread 23:22: the header carries what a replay needs (level, headliner, switches; the screen adds the story stage)
	rec.append("MATCH you %s vs %s (%s) seed %d | tiles %s | level %d | hl %s | sw %s" % [arch_of(0), rival, arch_of(1), seed_value, " ".join(tl),
		level, str(side[0].get("headliner", {}).get("sp", "none")), ",".join(sws) if not sws.is_empty() else "none"])
	for s in 2:
		_draw(s, _opening_hand(s))
	_start_round()

## A deck with every combo piece and payoff taken out (story e1 teaches the basics first).
func _no_combo(d: Array) -> Array:
	var bad: Array = []
	var co := sd_table("COMBO")
	for b in co:
		if co[b] is Dictionary:
			bad.append_array(co[b].get("pieces", []))
			bad.append(str(co[b].get("payoff", "")))
	return d.filter(func(id): return not (id in bad))

## Story: side s draws its combo pieces in its opening hand and the payoff on setup turn n exactly
## (the pile is drawn from the back).
func _stack_combo(s: int, n: int) -> void:
	var e = sd_table("COMBO").get(str(side[s].band), {})
	if not (e is Dictionary) or e.is_empty():
		return
	var pile: Array = side[s].pile
	var pieces: Array = (e.get("pieces", []) as Array).duplicate()
	var pay := str(e.get("payoff", ""))
	for id in pieces + [pay]:
		pile.erase(id)
	for id in pieces:
		pile.append(id)
	var k := _opening_hand(s) + 2 * (maxi(n, 1) - 1)
	pile.insert(clampi(pile.size() - (k - 1), 0, pile.size()), pay)

## SHOWDOWN rival difficulty (balance thread, 14 Dec): Easy rival opens with 4 cards, Hard with 7.
func _opening_hand(s: int) -> int:
	if SHOWDOWN and s == 1:
		return [4, HAND_START, 7][clampi(level, 0, 2)]
	return HAND_START

## SHOWDOWN water handicap: the Easy rival gets 1 less water every turn; Normal and Hard unchanged.
func _sd_water_adj(s: int) -> int:
	return -1 if s == 1 and level == 0 else 0

## The band a deck leans to: the type most of its plant cards share ("epic" when it has none).
static func _deck_band(dk: Array) -> String:
	var n := {}
	for id in dk:
		var sp: String = str(id).substr(4) if str(id).begins_with("sow_") else ""
		if UNIT.has(sp) and not is_flower(sp):
			var ty := str(D.SPECIES[sp].type)
			n[ty] = int(n.get(ty, 0)) + 1
	var best := "epic"
	var bn := 0
	for k in n:
		if int(n[k]) > bn:
			bn = int(n[k])
			best = str(k)
	return best

static var TILE_MODE := "altar_spot"

func _roll_tiles() -> void:
	tiles.clear()
	var free: Array = []
	for y in ROWS:
		for x in COLS:
			free.append(Vector2i(x, y))
	_shuffle(free)
	if SHOWDOWN:
		# grey-box: the Altar is the back square of one lane, and there are no other tiles
		if altar_lane >= 0 and altar_lane < COLS:
			tiles[Vector2i(altar_lane, ROWS - 1)] = "altar"
			return
		for i in free.size():
			if free[i].y == ROWS - 1:
				tiles[free[i]] = "altar"
				break
		return
	# Nero 22:52 "not sure i like random altar, spotlight and roots" (card A recommended, built while he picks):
	# "altar" = one Altar on the back-middle square, nothing random; "none" = no tiles; "random" = as before.
	if TILE_MODE == "none":
		return
	if TILE_MODE in ["altar", "altar_spot"]:
		tiles[Vector2i(COLS / 2, ROWS - 1)] = "altar"
		# Nero 23:40 "I like Spotlight as a tile", 23:42 "the spotlight can be random": one Spotlight
		# on a random square each match (never the Altar's)
		if TILE_MODE == "altar_spot":
			for q in free:
				if q != Vector2i(COLS / 2, ROWS - 1):
					tiles[q] = "spotlight"
					break
		return
	# the altar sits in the back two rows; two other tiles anywhere
	for i in free.size():
		if free[i].y >= 1:
			tiles[free[i]] = "altar"
			free.remove_at(i)
			break
	var kinds: Array = ["pond", "spotlight", "amp", "compost", "hedge"]
	_shuffle(kinds)
	for k2 in 2:
		tiles[free[k2]] = kinds[k2]

func tile(p: Vector2i) -> String:
	return str(tiles.get(p, ""))

## SHARED ROW (Nero 20 Dec 12:20 "Make the shared row"): with two rows a side, both front rows are ONE
## row of squares in the middle of a single garden. A shared square holds one plant, yours or the
## rival's: whoever plants there first has it until that plant leaves.
static var SHARED := false
func shared_taken(s: int, p: Vector2i) -> bool:
	if not SHARED or p.y != 0 or side.size() < 2:
		return false
	return not at(1 - s, p).is_empty() or cover_of(1 - s, p).x >= 0

## ACROSS (card quality pass 21 Dec): the rival fighter facing square p of side s = the rival plant nearest
## the fence in the same lane (a giant's covered square counts as the giant). Replaces the B-Sides "mirror
## square" (at(1 - s, p)), which on the shared-row board is the SAME square as yours, so it was always empty:
## Sun Gap always climbed 2, Face-Off was always +1, Hex Mirror / Stage Invasion could not pick front plants.
## Vector2i(-1, -1) = nobody across. Flowers never count (they don't fight).
func across(s: int, p: Vector2i) -> Vector2i:
	for y in ROWS:
		var q := Vector2i(p.x, y)
		var f: Dictionary = at(1 - s, q)
		if f.is_empty():
			var cv := cover_of(1 - s, q)
			if cv.x < 0:
				continue
			q = cv
			f = at(1 - s, q)
		if not f.is_empty() and not is_flower(str(f.sp)):
			return q
	return Vector2i(-1, -1)

func across_plant(s: int, p: Vector2i) -> Dictionary:
	var q := across(s, p)
	return {} if q.x < 0 else at(1 - s, q)

func plantable(s: int, p: Vector2i) -> bool:
	var t := tile(p)
	return (t == "" or bool(TILES[t].plant)) and cover_of(s, p).x < 0 and not shared_taken(s, p)

## GIANTS TAKE ROOM (Nero 22:52 "Titan, Colossus and God plants should scale in dimension. If there are
## plants around, they get kicked in the hand, and mana gets refunded"): a Colossus covers 2 squares side
## by side, a God 2x2 (the Titan stays on one square, drawn bigger). The giant fights from its own square
## (c.foot = offsets it covers, (0,0) first); plants on the other squares go back to the hand with their
## water refunded (to the bank when it happens after a fight). Covered squares can't be planted.
static var GIANT_FOOT := true
## Nero 23:13 picked C: plants under a growing giant are swallowed, their health added to the giant (c.fed).
## false = the old A (back to hand, water refunded).
static var GIANT_SWALLOW := true

func cover_of(s: int, q: Vector2i) -> Vector2i:
	if not GIANT_FOOT or SHOWDOWN or side.size() <= s:
		return Vector2i(-1, -1)
	for y in ROWS:
		for x in COLS:
			var p := Vector2i(x, y)
			if p == q:
				continue
			var c: Dictionary = at(s, p)
			if c.is_empty() or not c.has("foot"):
				continue
			for o in c.foot:
				if p + o == q:
					return p
	return Vector2i(-1, -1)

## A giant counts as on the Altar when any square it covers is the Altar.
func on_altar(s: int, p: Vector2i) -> bool:
	for q in foot(s, p):
		if tile(q) == "altar":
			return true
	return false

## The square a tap on q means: the giant's own square when q is under a giant.
func anchor(s: int, q: Vector2i) -> Vector2i:
	var a := cover_of(s, q)
	return a if a.x >= 0 else q

## Every square the plant at p covers (just p for normal plants).
func foot(s: int, p: Vector2i) -> Array:
	var c: Dictionary = at(s, p)
	if c.is_empty() or not c.has("foot"):
		return [p]
	var out: Array = []
	for o in c.foot:
		out.append(p + o)
	return out

func _foot_options(stage: int, p: Vector2i, prev: Array) -> Array:
	var opts: Array = []
	if stage == 4:
		opts = [[Vector2i(0, 0), Vector2i(1, 0)], [Vector2i(0, 0), Vector2i(-1, 0)]]
	else:
		for dy in [0, -1]:
			for dx in [0, -1]:
				var o := [Vector2i(0, 0)]
				for q in [Vector2i(dx, dy), Vector2i(dx + 1, dy), Vector2i(dx, dy + 1), Vector2i(dx + 1, dy + 1)]:
					if q != Vector2i(0, 0):
						o.append(q)
				opts.append(o)
	var out: Array = []
	for o in opts:
		var ok := true
		for q in o:
			if not inside(p + q):
				ok = false
		for q in prev:
			if not (q in o):
				ok = false
		if ok:
			out.append(o)
	return out

## Make room for every giant on side s that has grown past its squares (call after anything that grows).
func _giant_room(s: int) -> void:
	if not GIANT_FOOT or SHOWDOWN:
		return
	for p in plants(s):
		var c: Dictionary = at(s, p)
		if c.is_empty():
			continue
		var st := int(c.stage)
		var prev: Array = c.get("foot", [])
		if st < 4:
			if not prev.is_empty():
				c.erase("foot")
			continue
		var want := 2 if st == 4 else 4
		if prev.size() >= want:
			continue
		var best: Array = []
		var best_v := 99999.0
		var opts := _foot_options(st, p, prev)
		if st == 5 and prev.size() < 2:
			# 20 Dec: a God with no room for 2x2 takes two squares side by side (Colossus room) for now;
			# it takes the full 2x2 as soon as room frees up (this runs after every growth and fight)
			opts += _foot_options(4, p, prev)
		for o in opts:
			if not best.is_empty() and o.size() < best.size():
				break
			var v := 0.0
			var ok := true
			for q in o:
				var t: Vector2i = p + q
				if t == p:
					continue
				# the shared middle row (sideways battle): a giant never spreads onto the other side's square
				if shared_taken(s, t):
					ok = false
					break
				if cover_of(s, t).x >= 0 and cover_of(s, t) != p:
					ok = false
					break
				var k: Dictionary = at(s, t)
				if not k.is_empty():
					if k.has("foot"):
						ok = false
						break
					v += 10.0 + int(k.stage) * 3.0
				if (t.y < p.y) != (s == 1):
					v += 0.5   # your giant grows toward your back, the rival's toward the fence (stays on screen)
				if t.x < p.x:
					v += 0.2
			if ok and v < best_v:
				best_v = v
				best = o
		if best.is_empty():
			continue
		c["foot"] = best
		for q in best:
			if p + q != p:
				_kick(s, p + q, p)

## A plant under a growing giant goes back to the hand; its water comes back.
func _kick(s: int, q: Vector2i, by: Vector2i) -> void:
	var k: Dictionary = at(s, q)
	if k.is_empty():
		return
	var sd: Dictionary = side[s]
	var id := "sow_" + str(k.sp)
	if k.get("hl", false) and sd.has("headliner"):
		id = "hl_" + str(k.sp)
		sd.headliner.played = false
	var w := cost(id) if not card(id).is_empty() else 0
	if GIANT_SWALLOW:
		# Nero 23:13 card C: the giant swallows them and keeps their health for the match
		var hp := int(stats(s, q).get("hp", 0))
		var g: Dictionary = at(s, by)
		g["fed"] = int(g.get("fed", 0)) + hp
		put(s, q, {})
		sd.discard.append(id)
		if not sd.has("kicked"):
			sd["kicked"] = []
		sd.kicked.append({"sp": str(k.sp), "from": q, "by": by, "water": 0, "hp": hp, "swallow": true, "id": id})
		rec.append("  SWALLOW %s %s @%d,%d -> +%d hp" % [["you", "rival"][s], k.sp, q.x, q.y, hp])
		return
	put(s, q, {})
	if phase == "plant" and sd.hand.size() < hand_max() + 3:
		sd.hand.append(id)
		sd.water = int(sd.water) + w
	else:
		sd.discard.append(id)
		sd.bank = int(sd.bank) + w
	if not sd.has("kicked"):
		sd["kicked"] = []
	sd.kicked.append({"sp": str(k.sp), "from": q, "by": by, "water": w, "id": id})
	rec.append("  KICK %s %s @%d,%d -> hand (+%d water)" % [["you", "rival"][s], k.sp, q.x, q.y, w])

func _new_side(deck: Array) -> Dictionary:
	var g: Array = []
	g.resize(COLS * ROWS)
	for i in g.size():
		g[i] = {}
	var pile := deck.duplicate()
	_shuffle(pile)
	return {"grid": g, "deck": deck.duplicate(), "pile": pile, "discard": [], "hand": [], "water": 0, "weeds": {}, "graves": {}, "bank": 0,
		"squat": {}, "next_w": 0, "debt": 0, "ret": [], "rcount": 0, "plog": [], "song": [], "plague": -1}

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _draw(s: int, n: int) -> void:
	var sd: Dictionary = side[s]
	for k in n:
		if sd.hand.size() >= (SD_HAND_MAX if SHOWDOWN else hand_max()):
			return
		if sd.pile.is_empty():
			# Nero 20 Dec "I got a legendary twice in a game": a Thorn you played stays out when the
			# discard is shuffled back into a fresh pile (a Thorn is one copy, once a match)
			var back: Array = sd.discard.filter(func(d): return not (THORN_ONCE and d in sd.get("spent", [])))
			if back.is_empty():
				return
			sd.pile = back
			sd.discard = sd.discard.filter(func(d): return not (d in back))
			_shuffle(sd.pile)
		sd.hand.append(sd.pile.pop_back())

func sort_hand(s: int) -> void:
	side[s].hand.sort_custom(func(a, b):
		var ca := int(card(a).cost)
		var cb := int(card(b).cost)
		return ca < cb if ca != cb else str(a) < str(b))

func water_for(r: int) -> int:
	if LONG_GAME:
		return int(LONG_WATER[clampi(r, 0, LONG_WATER.size() - 1)])
	return mini(4 + r, 8)

## GARDEN WAR: column x of side s is a TRIO (wrestler front, shooter middle, supporter back).
func trio(s: int, x: int) -> bool:
	var f: Dictionary = at(s, Vector2i(x, 0))
	var m: Dictionary = at(s, Vector2i(x, 1))
	var b: Dictionary = at(s, Vector2i(x, 2))
	return not f.is_empty() and not m.is_empty() and not b.is_empty() and role(f.sp) == "wrestler" \
		and role(m.sp) == "shooter" and role(b.sp) == "supporter"

## COMBOS (Nero 18:27). What lights up on a plant of side s at p, for the rules and the screen:
## {"line": bool, "pair": bool, "lone_doom": bool, "choir": n, "blight": bool, "atk": n, "hp": n}
## (atk/hp are the flat combo bonuses; the Overgrowth pair is a multiplier, see PAIR_K).
func combo_bonus(s: int, p: Vector2i) -> Dictionary:
	var r := {"line": false, "pair": false, "lone_doom": false, "choir": 0, "blight": false, "atk": 0, "hp": 0}
	var c: Dictionary = at(s, p)
	if c.is_empty() or is_flower(c.sp) or not war():
		return r
	if trio(s, p.x) and p.y <= 1:
		r.line = true
		r.atk += TRIO_ATK
		r.hp += TRIO_HP
	match type_of(c):
		"doom":
			r.pair = paired(s, p)
			r.lone_doom = not r.pair
		"epic":
			var n := mini(kinds(s) - 1, CHOIR_CAP)
			if n > 0:
				r.choir = n
				r.hp += n * CHOIR_HP
				r.atk += n / CHOIR_ATK_EVERY if CHOIR_ATK_EVERY > 0 else 0
		"grim":
			if _alone(s, p):
				r.blight = true
				r.atk += BLIGHT_ATK
				r.hp += BLIGHT_HP
	return r

## Overgrowth pair: merged on a twin, or the same kind elsewhere in your garden.
func paired(s: int, p: Vector2i) -> bool:
	var c: Dictionary = at(s, p)
	if c.is_empty():
		return false
	if c.get("tw", false):
		return true
	for q in plants(s):
		if q != p and str(at(s, q).sp) == str(c.sp):
			return true
	return false

## Kinds of plant in side s's garden (fusions count both halves).
func kinds(s: int) -> int:
	var k := {}
	for q in plants(s):
		var o: Dictionary = at(s, q)
		k[o.sp] = true
		if str(o.sp2) != "":
			k[o.sp2] = true
	return k.size()

## MOSH combo: a plant card in your hand that Fuse could fuse with the plant at p ("" = none).
func fuse_from_hand(s: int, p: Vector2i) -> String:
	var c: Dictionary = at(s, p)
	if not war() or c.is_empty() or c.sp2 != "" or c.stage < FUSE_MIN or not fusible(c.sp) or c.get("hl", false):
		return ""
	for id in side[s].hand:
		if str(id).begins_with("sow_") and str(id).substr(4) != c.sp and fusible(str(id).substr(4)):
			return str(id).substr(4)
	return ""

## MOSH combo ready: Fuse and a plant card it can take are both in hand (the screen lights both).
func mosh_ready(s: int) -> bool:
	if not war() or not ("fuse" in side[s].hand):
		return false
	for p in plants(s):
		if fuse_from_hand(s, p) != "":
			return true
	return false

## The leader card of side s's band ("" when its band has none).
## Nero 19:15 14 Dec (via coordinator): the band leaders stay on top of the 16-card themed decks.
static var LEADERS_ON := true

## SWITCHES (Nero 19:24-19:35, Settings rows, all off by default; the screen sets them from the save).
## STICKY: knocked-out plants stay on the plot (no graves, no drop to Seedling). Only the round winner's
## standing plants grow; the loser's plants don't. God needs two merge cards on the plant in one round
## and GOD_WINS round wins (Overgrowth: every Overgrow, Ripen or Graft counts as a win). Overgod: a God
## on the Altar that is still standing after GOD_HOLD fights.
static var STICKY := false
const GOD_WINS := 2
## KEEP_DRAW: keep your hand and draw KEEP_N each round instead of a fresh hand; Choir draws 1 more
## (that replaces its daisy sprout).
static var KEEP_DRAW := false
const KEEP_N := 2
var _cs := 0   # the side whose card is being played (for _climb)
const MERGE_CARDS := ["overgrow", "ripen", "graft", "ld_doom"]

## PATCHES (Nero 19:26 "let the player set them: you choose patches from your archetype, and place them
## down"): with the switch on, the passive band traits are off. Instead each band gets three patch cards
## (free, in hand until placed). A placed patch stays on that square for the match and says so when it fires.
static var PATCHES := false
const PATCH_SETS := {"doom": ["pt_root_bed", "pt_twin_bed", "pt_deep_roots"],
	"pit": ["pt_mosh_floor", "pt_spike_pit", "pt_crowd_surf"],
	"epic": ["pt_encore", "pt_choir_loft", "pt_sprout_bed"],
	"grim": ["pt_creeping_rot", "pt_lone_shadow", "pt_venom_well"]}
const PATCH_CARDS := {
	"pt_root_bed": {"name": "Root Bed", "short": "ROOT", "text": "Patch. A plant of yours in this lane or the lanes beside it that is still standing when a fight ends climbs one more stage. It counts as a merge."},
	"pt_twin_bed": {"name": "Twin Bed", "short": "TWIN", "text": "Patch. A plant of yours in this lane or the lanes beside it gets +50% health and attack while you have another of its kind."},
	"pt_deep_roots": {"name": "Deep Roots", "short": "ROOTS", "text": "Patch. A plant of yours in this lane that falls drops back to a Seedling instead of leaving."},
	"pt_mosh_floor": {"name": "Mosh Floor", "short": "MOSH", "text": "Patch. A plant here gets +2 attack for the match every time it knocks out a rival."},
	"pt_spike_pit": {"name": "Spike Pit", "short": "SPIKES", "text": "Patch. Whoever hits the plant here takes 2 back."},
	"pt_crowd_surf": {"name": "Crowd Surf", "short": "SURF", "text": "Patch. When the plant here knocks out a rival, it slams another rival for half its attack."},
	"pt_encore": {"name": "Encore Stage", "short": "ENCORE", "text": "Patch. A plant here fights with +3 attack and starts every fight with its ultimate fully charged: it unleashes it on its first move."},
	"pt_choir_loft": {"name": "Choir Loft", "short": "LOFT", "text": "Patch. The plant here and the plants touching it get +1 health for each kind you have (up to +3)."},
	"pt_sprout_bed": {"name": "Sprout Bed", "short": "SPROUT", "text": "Patch. Every round, if this square is empty, a daisy seedling sprouts here."},
	"pt_creeping_rot": {"name": "Creeping Rot", "short": "ROT", "text": "Patch. Rival plants in this lane and the lanes beside it start every fight poisoned (3)."},
	"pt_lone_shadow": {"name": "Lone Shadow", "short": "LONE", "text": "Patch. A plant here gets +2 attack and +3 health; with nothing touching it, +4 attack and +6 health instead."},
	"pt_venom_well": {"name": "Venom Well", "short": "VENOM", "text": "Patch. The hits of the plant here and of the plants touching it poison for 2 more and slow their target by 1 tick."},
}

## Card rework 22 Dec: Overgrowth's patches reach past their own square: Deep Roots holds its lane, Root Bed and
## Twin Bed their lane and the lanes beside it (a one-square patch was worth +2 to +4; the band trait outweighed all three).
const PATCH_LANES := {"pt_deep_roots": 0, "pt_root_bed": 1, "pt_twin_bed": 1}
func patch_reach(s: int, p: Vector2i, id: String) -> bool:
	for q in side[s].get("patches", {}).keys():
		if str(side[s].patches[q]) == id and absi(int(q.x) - p.x) <= int(PATCH_LANES.get(id, 0)) and PATCHES and not SHOWDOWN:
			return true
	return false

## Venom Well (rework 22 Dec): the plant on it and the plants touching it poison for 2 more.
func _venom_well_near(s: int, p: Vector2i) -> bool:
	if not PATCHES:
		return false
	for q in [p] + around(p):
		if patch_at(s, q) == "pt_venom_well":
			return true
	return false

func patch_at(s: int, p: Vector2i) -> String:
	return str(side[s].get("patches", {}).get(p, "")) if PATCHES and not SHOWDOWN else ""

## Band traits (TRAITS) run only with the patches switch off.
func trait_on(s: int, band: String) -> bool:
	return not PATCHES and arch_of(s) == band

## God credit for side s under STICKY: round wins, plus Overgrowth's merge cards.
func god_credit(s: int) -> int:
	return int(side[s].get("gcred", 0))

func god_gate(s: int, c: Dictionary) -> String:
	if not STICKY or int(c.get("stage", 0)) != 4:
		return ""
	var need: Array = []
	if god_credit(s) < GOD_WINS:
		need.append("%d/%d WINS" % [god_credit(s), GOD_WINS])
	if int(c.get("rm", 0)) < 2:
		need.append("2 MERGES THIS ROUND")
	return " · ".join(need)
func leader_of(s: int) -> String:
	var lid := "ld_" + arch_of(s)
	return lid if (LONG_GAME or LEADERS_ON) and not SHOWDOWN and LEADERS.has(lid) else ""

func _start_round() -> void:
	if SHOWDOWN:
		_start_showdown()
		return
	if not puzzle.is_empty():
		_puzzle_round()
		return
	var w: Array = ["clear", "clear", "rain", "heat", "eclipse", "fog"]
	weather = "clear" if round_i == 0 else w[rng.randi_range(0, w.size() - 1)]
	for s in 2:
		side[s].water = water_for(round_i) + int(side[s].bank) + (3 if s == underdog else 0) + ((level - 1) if s == 1 else 0)
		side[s].bank = 0
		var dw := int(side[s].get("next_w", 0)) - int(side[s].get("debt", 0))
		if EXPANSION and dw != 0 and round_i > 0:
			xp_notes.append({"s": s, "p": Vector2i(-1, -1), "txt": "%+d WATER" % dw})
		side[s].water = maxi(0, int(side[s].water) + dw)
		side[s]["next_w"] = 0
		side[s]["debt"] = 0
		# Nero 12:21: each round you redraw a full hand (long game, Nero 18:10: keep your hand, draw 3)
		if round_i > 0:
			if LONG_GAME:
				_draw(s, HAND_DRAW)
			elif KEEP_DRAW:
				_draw(s, KEEP_N + (1 if arch_of(s) == "epic" else 0))
			else:
				# B-SIDES Keep cards (XP_KEEP) stay in your hand between rounds
				var kept: Array = side[s].hand.filter(func(h): return EXPANSION and str(h) in XP_KEEP)
				for h in side[s].hand:
					if not (h in kept):
						side[s].discard.append(h)
				side[s].hand = kept
				_draw(s, HAND_START)
		var lid := leader_of(s)
		if lid != "":
			while lid in side[s].discard:
				side[s].discard.erase(lid)
			if not (lid in side[s].hand):
				side[s].hand.push_front(lid)
		if PATCHES and not SHOWDOWN:
			for q in side[s].get("patches", {}).keys():
				if side[s].patches[q] == "pt_sprout_bed" and at(s, q).is_empty() and not side[s].weeds.has(q):
					put(s, q, _new_plant("daisy"))
		for rid in side[s].get("ret", []):
			side[s].discard.erase(rid)
			side[s].hand.append(rid)   # Crowd Surfer surfs back
		side[s]["ret"] = []
		side[s]["rcount"] = 0
		var hl: Dictionary = side[s].get("headliner", {})
		if not hl.is_empty():
			var hid: String = "hl_" + str(hl.sp)
			side[s].discard.erase(hid)
			if not hl.played and not (hid in side[s].hand):
				side[s].hand.push_front(hid)
		# Nero 11:42: the player's hand sorts itself by water cost (cheapest on the left)
		if s == 0:
			sort_hand(0)
		for p in plants(s):
			if at(s, p).get("guest", false):
				put(s, p, {})   # Standing Ovation: the crowd leaves after the round
				continue
			var c: Dictionary = at(s, p)
			c.boost_hp = 0
			c.charge0 = ANTHEM_KEEP if c.get("anthem", false) else 0   # Choir rework: Anthem lasts the match
			c.frost = 0
			c.erase("blight")
			c.erase("spored")
			c.erase("bark")
			c.erase("dive")
			c.erase("rm")
			c.erase("wall")
			c.erase("xatk")
			c.erase("finale")
		side[s]["rplayed"] = []
		side[s]["combos_done"] = []
		if trait_on(s, "epic") and round_i > 0 and not KEEP_DRAW:
			var n := plants(s).size()
			var free := free_soil(s)
			if n < 3 and not free.is_empty():
				free.sort_custom(func(a, b): return a.y < b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
				put(s, free[0], _new_plant("daisy"))
		var wd: Dictionary = side[s].weeds
		for k in wd.keys():
			if wd[k] <= 0:
				wd.erase(k)
				side[s].get("rot", {}).erase(k)
			else:
				wd[k] -= 1
	if EXPANSION and round_i > 0:
		_xp_round_start()
	if DEEP_CUTS and round_i > 0:
		DC.round_start(self)
	phase = "plant"
	rec.append("ROUND %d %s | water you %d rival %d%s | hand you: %s | rival: %s" % [round_i + 1, weather, side[0].water, side[1].water,
		(" (comeback +3 %s)" % ["you", "rival"][underdog]) if underdog >= 0 else "", ", ".join(side[0].hand), ", ".join(side[1].hand)])
	# Easy (Nero 15:02, "the CPU cheats"): the rival plants first, so you see its garden and can answer it
	# PATCHES (Nero 22:52 "placing tiles needs a phase of its own"): before the first round each side
	# places its band's three patches (free); the hand waits aside until end_patches().
	if PATCHES and not SHOWDOWN and round_i == 0:
		for s in 2:
			side[s]["stash"] = side[s].hand.duplicate()
			side[s].hand = PATCH_SETS.get(arch_of(s), []).duplicate()
		phase = "patches"
		rec.append("PATCHES | you: %s | rival: %s" % [", ".join(side[0].hand), ", ".join(side[1].hand)])
		bot_plan(1)
		return
	# Normal (Nero 19:54 card): the sides take turns planting first (rival first on odd rounds), so a band
	# that answers the board (Blight) has no seat edge. Hard keeps the rival planting last.
	if level == 0 or (level == 1 and round_i % 2 == 0):
		bot_plan(1)

## SHOWDOWN turn 1: water 3 (no comeback, no weather, no headliner), the opening hand stays.
func _start_showdown() -> void:
	weather = "clear"
	underdog = -1
	turn = 1
	for s in 2:
		side[s].water = maxi(0, 3 + int(side[s].bank) + _sd_water_adj(s))
		side[s].bank = 0
		for p in plants(s):
			var c: Dictionary = at(s, p)
			c.boost_hp = 0
			c.charge0 = ANTHEM_KEEP if c.get("anthem", false) else 0   # Choir rework: Anthem lasts the match
			c.frost = 0
	sort_hand(0)
	phase = "plant"
	rec.append("SHOWDOWN turn 1 | water you %d rival %d | hand you: %s | rival: %s" % [side[0].water, side[1].water, ", ".join(side[0].hand), ", ".join(side[1].hand)])
	# grey-box: the rival plants first on turns 1-3 and last on turn 4 (Easy: always first)
	if not rival_last():
		bot_plan(1)

## SHOWDOWN: the next setup turn (the screen calls it once the rival has planted on turns 1-3).
## Turn N adds 2+N water to what is left, and both sides draw 2.
func next_turn() -> void:
	if not SHOWDOWN or phase != "plant" or turn >= SETUP_TURNS:
		return
	turn += 1
	for s in 2:
		side[s].water = maxi(0, int(side[s].water) + 2 + turn + int(side[s].bank) + _sd_water_adj(s))
		side[s].bank = 0
		_draw(s, 2)
		# grey-box: Weeds last for the rest of the match
	sort_hand(0)
	rec.append("SHOWDOWN turn %d | water you %d rival %d | hand you: %s | rival: %s" % [turn, side[0].water, side[1].water, ", ".join(side[0].hand), ", ".join(side[1].hand)])
	if not rival_last():
		bot_plan(1)

## True when the rival plants AFTER you this turn: Normal and Hard on the classic rounds and on the
## lane clash's last turn. Easy always plants first; on lane clash turns 1-3 every rival plants first.
## Ends the patch phase: unplaced patches are dropped, the hands come back, round 1 planting starts.
func end_patches() -> void:
	if phase != "patches":
		return
	for s in 2:
		side[s].hand = side[s].get("stash", []).duplicate()
		side[s].erase("stash")
	phase = "plant"
	sort_hand(0)
	rec.append("  PLACED you: %s | rival: %s" % [str(side[0].get("patches", {}).values()), str(side[1].get("patches", {}).values())])
	if level == 0 or (level == 1 and round_i % 2 == 0):
		bot_plan(1)

func rival_last() -> bool:
	if not puzzle.is_empty():
		return true   # puzzles: the rival's scripted plays come after yours (the forecast shows them)
	return level != 0 and not (level == 1 and round_i % 2 == 0 and not SHOWDOWN) and (not SHOWDOWN or is_last_turn())

func is_last_turn() -> bool:
	return turn >= SETUP_TURNS

## The band whose combo side s plays (its showdown deck).
func band_of(s: int) -> String:
	var b := str(side[s].get("band", ""))
	return b if b != "" else arch_of(s)

## The hand holds its band's payoff, and both combo pieces were played this match or are in hand.
func combo_ready(s: int) -> bool:
	var e = sd_table("COMBO").get(band_of(s), {})
	if not (e is Dictionary) or e.is_empty():
		return false
	var hand: Array = side[s].hand
	var done: Array = side[s].get("played", [])
	for id in e.get("pieces", []):
		if not (id in hand) and not (id in done):
			return false
	return str(e.get("payoff", "")) in hand

## SHOWDOWN: a payoff stays locked until side s has played both of its pieces this match.
func payoff_locked(s: int, id: String) -> bool:
	if not SHOWDOWN:
		return false
	var cm := sd_table("COMBO")
	for b in cm:
		var e = cm[b]
		if e is Dictionary and str(e.get("payoff", "")) == id:
			var done: Array = side[s].get("played", [])
			for pc in e.get("pieces", []):
				if not (pc in done):
					return true
	return false

## Per lane (column), the summed attack and health of side s's fighters.
func lane_totals(s: int) -> Array:
	var out: Array = []
	for x in COLS:
		var a := 0
		var h := 0
		for y in ROWS:
			var p := Vector2i(x, y)
			var c: Dictionary = at(s, p)
			if c.is_empty() or is_flower(c.sp):
				continue
			var st := stats(s, p)
			a += int(st.atk)
			h += int(st.hp)
		out.append({"atk": a, "hp": h})
	return out

# ------------------------------------------------------------------ grid

func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < COLS and p.y < ROWS

func at(s: int, p: Vector2i) -> Dictionary:
	return side[s].grid[p.y * COLS + p.x]

func put(s: int, p: Vector2i, c: Dictionary) -> void:
	side[s].grid[p.y * COLS + p.x] = c

func plants(s: int) -> Array:
	var out: Array = []
	for y in ROWS:
		for x in COLS:
			if not at(s, Vector2i(x, y)).is_empty():
				out.append(Vector2i(x, y))
	return out

func around(p: Vector2i) -> Array:
	var out: Array = []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if inside(p + d):
			out.append(p + d)
	return out

func _new_plant(sp: String) -> Dictionary:
	next_uid += 1
	return {"uid": next_uid, "sp": sp, "sp2": "", "stage": 0, "pts": 0, "scars": 0, "boost_hp": 0, "charge0": 0, "god_fights": 0, "frost": 0}

static func display_name(c: Dictionary) -> String:
	if c.is_empty():
		return ""
	if c.sp2 != "":
		return D.cross_name(D.cross_key(c.sp, c.sp2))
	var nm: String = str(D.SPECIES[c.sp].common).capitalize()
	return nm if c.stage <= 2 else "%s %s" % [nm, STAGES[c.stage]]

## Stats a plant fights with, with everything around it counted.
func stats(s: int, p: Vector2i) -> Dictionary:
	if SHOWDOWN:
		return _sd_stats(s, p)
	var c: Dictionary = at(s, p)
	var u: Dictionary = UNIT[c.sp]
	var hp := float(u.hp) + (2.0 if war() and c.sp == "thistle" else 0.0)   # balance thread 18:42 (long game only)
	var atk := float(u.atk)
	var spd: int = u.spd
	var abs_: Array = [u.ab]
	if c.sp == "cactus":
		abs_.append("thorns")
	if c.sp2 != "":
		var u2: Dictionary = UNIT[c.sp2]
		var hk := 1.0 if c.get("fh", false) else 0.8   # MOSH combo: fused from the hand, full strength
		hp = (hp + u2.hp) * hk
		atk = (atk + u2.atk) * hk
		spd = mini(spd, u2.spd)
		abs_.append(u2.ab)
	var m: float = MULT[c.stage]
	var h := int(round(hp * m))
	var a := int(round(atk * m)) + 2 * int(c.scars)
	if level == 0 and s == 0 and int(c.stage) >= 3 and not is_flower(c.sp):
		h = int(round(h * [1.0, 1.0, 1.0, 1.5, 1.8, 2.0][c.stage]))
	var charge_k := 1
	var ward := false
	var ballad := false
	if not is_flower(c.sp):
		var near: Array = around(p)
		if war():
			# supporters lift their whole column
			for y in ROWS:
				var qy := Vector2i(p.x, y)
				if y != p.y and not (qy in near):
					near.append(qy)
			if trio(s, p.x) and int(p.y) <= 1:
				a += TRIO_ATK
				h += TRIO_HP
		# card rework 22 Dec (Nero "A: Rework them"): Amp Lily reaches its lane and the
		# lanes beside it (a 2-row board's flower touched 3 squares at most); other flowers still lift what they touch.
		# Requiem Orchid was tried with the same reach and left as it was: +5.6 already, and the band went over 55%
		for q in plants(s):
			if q != p and not (q in near) and absi(q.x - p.x) <= 1 and is_flower(at(s, q).sp) and str(UNIT[at(s, q).sp].ab) in LANE_FLOWERS:
				near.append(q)
		var vocals: bool = DEEP_CUTS and bool(c.get("vocals", false))   # Deep Cuts' Backing Vocals: flowers lift it twice
		for q in near:
			var o: Dictionary = at(s, q)
			if o.is_empty():
				continue
			if vocals and not is_flower(o.sp):
				h += 3
				a += 2
			for _rep in (2 if vocals else 1):
				match UNIT[o.sp].ab:
					"amp": a += 2 + mini(int(o.stage), 1)
					"riot":
						a += 1 + mini(int(o.stage), 1)
						h -= 1
					"ward": ward = true
					"hush": h += HUSH_HP + mini(int(o.stage), 1)   # Choir rework
					"ballad":
						charge_k = 2
						ballad = true
						a += BALLAD_ATK
			if o.get("hl", false):
				h += 1
				if side[s].get("headliner", {}).get("big", false):
					a += 1
		if war():
			var cb := combo_bonus(s, p)
			a += int(cb.atk)
			h += int(cb.hp)
		elif "poison" in abs_ and _alone(s, p):
			a += 2
		var mates := bandmates(s, p)
		var ptc := patch_at(s, p)
		if patch_reach(s, p, "pt_twin_bed"):
			for q in plants(s):
				if q != p and str(at(s, q).sp) == str(c.sp):
					h = int(round(h * 1.5))
					a = int(round(a * 1.5))
					break
		if ptc == "pt_encore":
			a += ENCORE_ATK   # Choir rework
		if ptc == "pt_lone_shadow":
			var lone := _alone(s, p)
			a += 4 if lone else 2
			h += 6 if lone else 3
		if PATCHES:
			for q in [p] + around(p):
				if patch_at(s, q) == "pt_choir_loft":
					var kd3 := {}
					for q2 in plants(s):
						kd3[str(at(s, q2).sp)] = true
					h += mini(kd3.size(), 3)
					break
		match type_of(c):
			"pit": a += mini(mates, 2)
			"doom": pass   # balance thread 16:44: the +2 health per doom mate paid for going wide; One Root instead
			"epic":
				if not war():
					h += mini(epic_count(s) - 1, EPIC_KIN_CAP)
	a = maxi(0, a + row_bonus(c.sp, p.y))
	# balance thread 16:00: back-row melee/pierce keep their attack and get health x1.25 instead
	if POSITIONS and not war() and p.y == ROWS - 1 and reach(c.sp) in ["melee", "pierce"] and not is_flower(c.sp):
		h = int(round(h * 1.25))
	# ONE ROOT (balance thread 16:44, Nero 16:22 "spreading the front row is still the meta"): an
	# Overgrowth plant that is strictly the tallest of yours, with 3 fighters or fewer, gets +10% per stage
	if not PATCHES and one_root(s, p):
		var k := 1.0 + ONE_ROOT_K * int(c.stage)
		h = int(round(h * k))
		a = int(round(a * k))
	if war() and not is_flower(c.sp) and type_of(c) == "doom":
		var pk := PAIR_K if paired(s, p) else LONE_K
		h = int(round(h * pk))
		a = int(round(a * pk))
	var venom := 0
	if not is_flower(c.sp) and type_of(c) == "grim":
		venom = bandmates(s, p)
	if tile(p) == "spotlight":
		charge_k *= 2
	for y in ROWS:
		if tile(Vector2i(p.x, y)) == "amp" and not is_flower(c.sp):
			a += 1
	if weather == "heat" and not is_flower(c.sp):
		a += 1
		h -= 2
	h += int(c.boost_hp) + int(c.get("fed", 0)) + int(c.get("perm_hp", 0))
	a += int(c.get("boost_atk", 0)) + int(c.get("wall", 0)) + int(c.get("xatk", 0)) + int(c.get("perm_atk", 0)) - int(c.get("sour", 0))
	if c.get("face", false) and side.size() > 1 and across(s, p).x >= 0:
		a += 3   # Face-Off (card rework 22 Dec): +3 attack for the match while a rival stands across
		h += 3
	if c.get("rootstock", false) and not is_flower(c.sp):
		h += DC.ROOTSTOCK_HP * (1 + int(c.stage))   # Deep Cuts' Rootstock grows with the plant
	if c.get("finale", false):
		a *= 2
		h = int(round(h * MP_HP_K))   # Choir rework: Match Point doubles health too
	if c.sp == "clover":
		for q in around(p):
			if not at(s, q).is_empty():
				a += 1
	# every-tick plants (dandelion) keep at most +3 flat attack on top of their base (balance thread, 14 Dec)
	if spd <= 1:
		var base_a := int(round(atk * m))
		a = base_a + mini(a - base_a, 3)
	return {"hp": maxi(h, 1), "atk": maxi(a, 0), "spd": spd, "abs": abs_, "charge_k": charge_k, "ward": ward,
		"ult": UNIT[c.sp].get("ult", ""), "venom": venom, "ballad": ballad}

## SHOWDOWN stats, as the grey-box counts them: the seedling's numbers times the stage multiplier,
## plus what cards added (boost_atk / boost_hp), plus every flower of yours in the same lane, plus the
## Rose's lane bonus. No rows, neighbours, tiles, weather or band traits.
func _sd_stats(s: int, p: Vector2i) -> Dictionary:
	var c: Dictionary = at(s, p)
	var sp: String = c.sp
	if is_flower(sp):
		return {"hp": int(UNIT[sp].hp), "atk": 0, "spd": 0, "abs": [UNIT[sp].ab], "charge_k": 1, "ward": false, "ult": "", "venom": 0, "th": 0, "fx": ""}
	var bu: Dictionary = SHOWDOWN_UNIT.get(sp, UNIT[sp])
	var m: float = MULT[clampi(int(c.stage), 0, 5)]
	var a := int(round(float(bu.atk) * m)) + int(c.get("boost_atk", 0))
	var h := int(round(float(bu.hp) * m)) + int(c.get("boost_hp", 0))
	var ward := false
	for y in ROWS:
		var o: Dictionary = at(s, Vector2i(p.x, y))
		if o.is_empty() or not is_flower(o.sp):
			continue
		var ab: String = UNIT[o.sp].ab
		if SD_FLOWER.has(ab):
			a += int(SD_FLOWER[ab][0])
			h += int(SD_FLOWER[ab][1])
		elif ab == "ward":
			ward = true
	var fx: String = str(bu.get("fx", ""))
	if fx == "rose":
		for y in ROWS:
			if y != p.y and not at(s, Vector2i(p.x, y)).is_empty():
				a += 1
	var th := int(bu.get("th", 0))
	var tags: Array = []
	if th > 0:
		tags.append("thorns")
	if fx in ["grow", "heal", "first", "twice"]:
		tags.append(fx)
	return {"hp": maxi(h, 1), "atk": maxi(a, 0), "spd": 2, "abs": tags, "charge_k": 1, "ward": ward, "ult": "", "venom": 0, "th": th, "fx": fx}

static func type_of(c: Dictionary) -> String:
	return str(D.SPECIES[c.sp].type)

## Plants of the same metal type touching this one (flowers count).
func bandmates(s: int, p: Vector2i) -> int:
	var c: Dictionary = at(s, p)
	var n := 0
	for q in around(p):
		var o: Dictionary = at(s, q)
		if not o.is_empty() and type_of(o) == type_of(c):
			n += 1
	return n

func epic_count(s: int) -> int:
	var n := 0
	for p in plants(s):
		if type_of(at(s, p)) == "epic":
			n += 1
	return n

func arch_of(s: int) -> String:
	if s == 1:
		return rival_arch if rival_arch != "" else str(RIVALS[rival].arch)
	return player_arch

func _alone(s: int, p: Vector2i) -> bool:
	for q in around(p):
		if not at(s, q).is_empty():
			return false
	return true

# ------------------------------------------------------------------ cards

## Nero 12:21: every card is always playable. With no target it BANKS +1 water for next round
## (drop it on an empty square of yours). Nero 20 Dec 14:57 removed burying / fertile squares.
func can_play(s: int, id: String, p: Vector2i) -> bool:
	if not inside(p) or not (phase == "plant" or (phase == "patches" and id.begins_with("pt_"))):
		return false
	var cd := card(id)
	if cd.is_empty() or cost(id) > int(side[s].water):
		return false
	if SHOWDOWN and payoff_locked(s, id):
		return false
	if direct(s, id, p):
		return true
	# grey-box: a card with no target can't be played (no burying or banking in the showdown); a leader is never buried
	if SHOWDOWN or LEADERS.has(id) or id.begins_with("pt_") or has_target(s, id):
		return false
	return _bury_ok(s, p)

func has_target(s: int, id: String) -> bool:
	for y in ROWS:
		for x in COLS:
			if direct(s, id, Vector2i(x, y)):
				return true
	return false

## Where a card with no target can go to bank: an empty square of yours, or anywhere when the garden
## is full (so a dud drop on one of your plants is refused, not silently banked).
func _bury_ok(s: int, p: Vector2i) -> bool:
	var free := free_soil(s)
	return (p in free) if not free.is_empty() else true

## True when the card has no target at all and will be banked (the screen highlights your own squares).
func fallback(s: int, id: String) -> bool:
	return not SHOWDOWN and not LEADERS.has(id) and not has_target(s, id)

func direct(s: int, id: String, p: Vector2i) -> bool:
	if not inside(p):
		return false
	var cd := card(id)
	var tg: String = str(cd.get("target", ""))
	if DEEP_CUTS and DC.SPELLS.has(id):
		return DC.direct(self, s, id, p)
	if tg == "none":
		if id in XP_NO_TARGET:
			return _xp_ok(s, id)
		return true if SD_TARGET.has(id) else not free_soil(s).is_empty()
	if id == "xp_thousand_year_seed":
		return at(s, p).is_empty() and not side[s].weeds.has(p) and plantable(s, p)
	if tg.begins_with("foe"):
		var f: Dictionary = at(1 - s, p)
		if tg == "foe_soil":
			if SHOWDOWN and tile(p) == "altar":
				return false
			return f.is_empty() and not side[1 - s].weeds.has(p) and plantable(1 - s, p)
		if tg == "foe_flower":
			# Blight rework 22 Dec: Reaper's Visit and Black Hail also take Seedlings (flowers only found a target in 12-20% of matches)
			return not f.is_empty() and (is_flower(f.sp) or (id in SMALL_TAKERS and _small_one(f)))
		if id == "uproot":
			return not f.is_empty() and not is_flower(f.sp) and f.stage <= (2 if SHOWDOWN else 1)
		if SHOWDOWN and id == "spore_cloud":
			return not f.is_empty() and not is_flower(f.sp)
		return not f.is_empty() and not is_flower(f.sp)
	if id.begins_with("pt_"):
		return PATCHES and not side[s].get("patches", {}).has(p)
	var c: Dictionary = at(s, p)
	if id.begins_with("hl_"):
		return c.is_empty() and not side[s].weeds.has(p) and plantable(s, p)
	if c.get("dormant", false):
		return false   # Thousand-Year Seed: nothing of yours can touch the sleeping seed
	if id.begins_with("sow_"):
		if c.is_empty():
			return not side[s].weeds.has(p) and plantable(s, p)
		if SHOWDOWN:
			# grey-box: a plant card merges onto any plant of its band (flowers never merge)
			return not is_flower(c.sp) and not is_flower(str(cd.species)) and c.stage < 4 and not c.get("hl", false) \
				and type_of(c) == str(D.SPECIES[cd.species].type)
		return c.sp == cd.species and c.sp2 == "" and c.stage < (4 if SHOWDOWN else 5) and not c.get("hl", false)
	if c.is_empty():
		return false
	if c.get("hl", false) and id in ["overgrow", "ripen", "fuse", "ld_doom"]:
		return false
	if id == "ld_doom":
		return not is_flower(c.sp) and c.stage < 5
	if id == "ld_pit":
		return not is_flower(c.sp)
	# grey-box: own-plant spells only target fighters, never flowers
	if SHOWDOWN and is_flower(c.sp):
		return false
	match id:
		"xp_sun_gap":
			return not is_flower(c.sp) and c.stage < 5 and not c.get("dormant", false)
		"xp_face_off":
			return not is_flower(c.sp) and not c.get("dormant", false) and not c.get("face", false)
		"xp_encore_riff", "xp_verse":
			return not is_flower(c.sp) and not c.get("dormant", false)
		"xp_stage_invasion":
			var iq := _invade_target(s)
			var fo: Dictionary = at(1 - s, iq) if iq.x >= 0 else {}
			return not is_flower(c.sp) and int(c.stage) <= 2 and not c.get("hl", false) and not c.get("dormant", false) \
				and not fo.is_empty() and not is_flower(fo.sp) and not fo.get("hl", false) and not fo.get("dormant", false)
		"overgrow":
			return c.stage < (4 if SHOWDOWN else 5)
		"ripen":
			return c.stage >= 2 and c.stage < (4 if SHOWDOWN else 5)
		"fuse":
			return _fuse_partner(s, p).x >= 0 or _fuse_pull(s, p) != ""
		"deep_graft":
			return not is_flower(c.sp) and c.stage < 4 and (not SHOWDOWN or tile(p) == "altar")
		"crowning_night":
			if SHOWDOWN:
				return not is_flower(c.sp) and int(c.stage) == 4 and tile(p) == "altar"
			return not is_flower(c.sp) and c.stage < 5
		"wall_of_death":
			return not is_flower(c.sp)
		"graft":
			return not is_flower(c.sp) and c.sp2 == "" and c.stage < 5 and ("sow_" + str(c.sp)) in (side[s].pile + side[s].discard)
		"iron_bark":
			return not is_flower(c.sp) and c.stage >= 2 and not c.get("bark", false)
		"stage_dive":
			return not is_flower(c.sp) and not c.get("dive", false)
		"death_wall", "choir_harmony":
			return not is_flower(c.sp)
		"chorus_line":
			if is_flower(c.sp):
				return false
			for q in around(p):
				if at(s, q).is_empty() and not side[s].weeds.has(q) and plantable(s, q):
					return true
			return false
	return true

## Reaper's Visit / Black Hail: they take flowers and rival Seedlings (a Headliner or a sleeping seed holds on).
const SMALL_TAKERS := ["reaper", "black_hail"]
static func _small_one(f: Dictionary) -> bool:
	return not f.is_empty() and (is_flower(str(f.sp)) or (int(f.stage) == 0 and not f.get("hl", false) and not f.get("dormant", false)))

## Lanes p.x-1 .. p.x+1 that are on the board (Spore Cloud).
static func _lanes3(x: int) -> Array:
	var out: Array = []
	for xx in range(x - 1, x + 2):
		if xx >= 0 and xx < COLS:
			out.append(xx)
	return out

func free_soil(s: int) -> Array:
	var out: Array = []
	for y in ROWS:
		for x in COLS:
			var p := Vector2i(x, y)
			if at(s, p).is_empty() and not side[s].weeds.has(p) and plantable(s, p):
				out.append(p)
	return out

## POSITIONS (Nero 13:48, picked C at 14:30): the row matters AND each plant has its own reach.
## Row 0 faces the rival (front), row 2 is the back. Front: melee and pierce plants hit +1, and the
## front is where enemies aim first. Back: ranged and lob plants hit +1, melee plants -1 (too far).
## Reach: melee = nearest column, front first; pierce = like melee, and the plant behind its target
## takes half; ranged = the weakest enemy anywhere; lob = the back-most enemy in the nearest column.
## Taunt (moss) still pulls everyone within one column.
static var POSITIONS := true
const REACH := {"thistle": "melee", "moss": "melee", "pitcher": "melee", "rose": "melee", "fern": "pierce",
	"nightshade": "ranged", "dandelion": "ranged", "daisy": "lob", "flytrap": "melee", "snowdrop": "ranged", "cactus": "melee", "sunflower": "lob",
	"strangler_fig": "melee", "burdock": "melee", "clover": "lob", "bindweed": "ranged",
	"elder_oak": "melee", "nettle": "melee", "bellflower": "lob", "mandrake": "ranged"}
const REACH_NAME := {"melee": "MELEE", "pierce": "PIERCE", "ranged": "RANGED", "lob": "LOB"}
const REACH_HELP := {"melee": "Hits the nearest enemy, front row first.", "pierce": "Hits the nearest enemy, and the one behind it for half.",
	"ranged": "Hits the weakest enemy, nearest columns first.", "lob": "Lobs over the front: hits the back-most enemy in the nearest column."}
const ROW_NAME := ["FRONT", "MIDDLE", "BACK"]

static func reach(sp: String) -> String:
	return str(REACH.get(sp, "melee"))

## The row bonus for a plant of this reach standing in row y.
const ONE_ROOT_MAX := 3
## One Root +10% per stage (Nero 23:28 "Don't nerf my favorite deck": kept at 0.10)
const ONE_ROOT_K := 0.10
## The One Root: doom, not a flower, stage >= 2, strictly the highest stage among your doom fighters,
## and no more than ONE_ROOT_MAX fighters on your side.
func one_root(s: int, p: Vector2i) -> bool:
	var c: Dictionary = at(s, p)
	if c.is_empty() or is_flower(c.sp) or type_of(c) != "doom" or int(c.stage) < 2:
		return false
	var n := 0
	for q in plants(s):
		var o: Dictionary = at(s, q)
		if is_flower(o.sp):
			continue
		n += 1
		if q != p and type_of(o) == "doom" and int(o.stage) >= int(c.stage):
			return false
	return n <= ONE_ROOT_MAX

static func row_bonus(sp: String, y: int) -> int:
	if not POSITIONS or is_flower(sp):
		return 0
	if WAR and LONG_GAME and not SHOWDOWN:
		# GARDEN WAR: wrestlers +1 on the fence (front), shooters +1 from the middle row
		var ro := role(sp)
		return 1 if (y == 0 and ro == "wrestler") or (y == 1 and ro == "shooter") else 0
	var r := reach(sp)
	if y == 0 and r in ["melee", "pierce"]:
		return 1
	if y == ROWS - 1:
		return 1 if r in ["ranged", "lob"] else 0
	return 0

## Lowest stage a plant needs to fuse (1 = Grown). A static so sims can try other rules.
static var FUSE_MIN := 0
## Banner species may fuse too (needs hybrid art for those pairs).
static var FUSE_BANNER := false

static func fusible(sp: String) -> bool:
	return sp in D.PLANTS or (FUSE_BANNER and sp in D.BANNER_SPECIES)

func _fuse_partner(s: int, p: Vector2i) -> Vector2i:
	var c: Dictionary = at(s, p)
	if SHOWDOWN:
		# grey-box: the first fighter behind it in its own lane
		if c.is_empty() or is_flower(c.sp):
			return Vector2i(-1, -1)
		for y in range(p.y + 1, ROWS):
			var o: Dictionary = at(s, Vector2i(p.x, y))
			if not o.is_empty() and not is_flower(o.sp):
				return Vector2i(p.x, y)
		return Vector2i(-1, -1)
	if c.is_empty() or c.sp2 != "" or c.stage < FUSE_MIN or not fusible(c.sp) or c.get("hl", false):
		return Vector2i(-1, -1)
	for q in around(p):
		var o: Dictionary = at(s, q)
		if not o.is_empty() and o.sp2 == "" and o.stage >= FUSE_MIN and o.sp != c.sp and fusible(o.sp) and not o.get("hl", false):
			return q
	return Vector2i(-1, -1)

## Fuse with nothing to fuse with touching it (Nero 13:48, "I can't play it"): the plant pulls
## the next plant card of another kind out of your draw pile (or discard) and fuses with that.
func _fuse_pull(s: int, p: Vector2i) -> String:
	var c: Dictionary = at(s, p)
	if SHOWDOWN:
		# grey-box: nothing behind it? A Thistle from nowhere (+2/+4); the deck is not touched
		return "thistle" if not c.is_empty() and not is_flower(c.sp) and _fuse_partner(s, p).x < 0 else ""
	if c.is_empty() or c.sp2 != "" or c.stage < FUSE_MIN or not fusible(c.sp) or c.get("hl", false):
		return ""
	for src in ["pile", "discard"]:
		var a: Array = side[s][src]
		for i in range(a.size() - 1, -1, -1):
			var id: String = a[i]
			if id.begins_with("sow_") and id.substr(4) != c.sp and fusible(id.substr(4)):
				return id.substr(4)
	return ""

func targets(s: int, id: String) -> Array:
	var out: Array = []
	for y in ROWS:
		for x in COLS:
			if can_play(s, id, Vector2i(x, y)):
				out.append(Vector2i(x, y))
	return out

## Play hand card i on square p. Returns what happened ("sow", "merge", "titan"... or "" if refused).
func play(s: int, i: int, p: Vector2i) -> String:
	var id0: String = side[s].hand[i] if i >= 0 and i < side[s].hand.size() else ""
	var what := _play(s, i, p)
	if what != "" and not (what in ["bury", "bank"]) and not LONG_GAME and not SHOWDOWN:
		_check_combo(s, id0, p)
	if what != "":
		_giant_room(0)
		_giant_room(1)
	if what != "" and not (what in ["bury", "bank"]) and card(id0).has("species"):
		# Nero 23:52 (showcase): a win dresses up the cards of every plant you sowed in it
		if not side[s].has("sown"):
			side[s]["sown"] = {}
		side[s].sown[str(card(id0).species)] = true
	if what != "" and not (what in ["bury", "bank"]):
		side[s]["rcount"] = int(side[s].get("rcount", 0)) + 1
		side[s].plog.append(id0)
	if what != "":
		rec.append("  %s %s @%d,%d -> %s (water left %d)" % [["you", "rival"][s], id0, p.x, p.y, what, side[s].water])
	return what

func _play(s: int, i: int, p: Vector2i) -> String:
	var sd: Dictionary = side[s]
	if i < 0 or i >= sd.hand.size():
		return ""
	var id: String = sd.hand[i]
	if not can_play(s, id, p):
		return ""
	sd.water -= cost(id)
	sd.hand.remove_at(i)
	sd.discard.append(id)
	if str(RARITY.get(id, "")) == "thorn":
		if not sd.has("spent"):
			sd["spent"] = []
		sd.spent.append(id)
	if SHOWDOWN:
		if not sd.has("played"):
			sd["played"] = []
		sd.played.append(id)
	var c: Dictionary = at(s, p)
	var what := ""
	if not direct(s, id, p):
		sd.bank = int(sd.bank) + 1
		return "bank"
	if SHOWDOWN:
		return _sd_play(s, id, p)
	_cs = s
	if id.begins_with("pt_"):
		if not sd.has("patches"):
			sd["patches"] = {}
		sd.patches[p] = id
		sd.discard.erase(id)
		rec.append("  PATCH %s %s @%d,%d" % [["you", "rival"][s], PATCH_CARDS[id].name, p.x, p.y])
		return "patch"
	if not c.is_empty() and (id in MERGE_CARDS or (id.begins_with("sow_") and str(c.get("sp", "")) == str(card(id).get("species", "")))):
		c["rm"] = int(c.get("rm", 0)) + 1
	if STICKY and arch_of(s) == "doom" and id in ["overgrow", "ripen", "graft"]:
		sd["gcred"] = int(sd.get("gcred", 0)) + 1
	if id.begins_with("hl_"):
		var hp_ := _new_plant(card(id).species)
		hp_.stage = 1
		hp_["hl"] = true
		put(s, p, hp_)
		side[s].headliner.played = true
		return "headliner"
	if id.begins_with("sow_"):
		if c.is_empty():
			var np := _new_plant(card(id).species)
			if side[s].graves.has(p):
				side[s].graves.erase(p)
				if np.sp == "moss":
					np.stage = mini(np.stage + 1, 2)
			if np.sp == "strangler_fig":
				np.stage = maxi(int(np.stage), maxi(4 - round_i, 1))   # First Light (Thorn)
			if np.sp == "nettle" and int(sd.get("rcount", 0)) >= 1:
				np.stage = 2   # Nettle (Gold): second card or later this round arrives Final
			if np.sp == "elder_oak":
				np.stage = maxi(int(np.stage), 1)   # Elder Oak (Gold) arrives Grown
			if np.sp == "fern" and round_i <= 1:
				np.stage = maxi(int(np.stage), 1)   # Silver: an early Fern arrives Grown
			if s == underdog and not is_flower(np.sp):
				np.stage = maxi(int(np.stage), 1)
			put(s, p, np)
			what = "sow"
			if SHOWDOWN and np.sp == "nightshade":
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(p.x, y))
					if not f.is_empty() and not is_flower(f.sp):
						f["spore"] = int(f.get("spore", 0)) + 3
		else:
			what = _climb(c)
			c["tw"] = true   # Overgrowth pair (war combo)
	elif id.begins_with("xp_"):
		what = _xp_play(s, id, p)
	elif id.begins_with("dc_"):
		what = DC.play(self, s, id, p)
	else:
		match id:
			"overgrow":
				what = _climb(c, true)
				c["boost_atk"] = int(c.get("boost_atk", 0)) + 2   # Gold
			"ripen":
				what = _climb(c, true)
				if c.stage < 5:
					var w2 := _climb(c, true)
					if w2 in ["titan", "colossus", "god"]:
						what = w2
			"baptise":
				# Choir rework: the health lasts the match
				c["perm_hp"] = int(c.get("perm_hp", 0)) + BAPTISE_HP
				for q in around(p):
					var bo: Dictionary = at(s, q)
					if not bo.is_empty() and not is_flower(bo.sp):
						bo["perm_hp"] = int(bo.get("perm_hp", 0)) + BAPTISE_NEAR
				what = "water"
			"mosh":
				c.scars = int(c.scars) + 1
				c.boost_hp = int(c.boost_hp) + 4
				what = "mosh"
			"ld_doom":
				what = _climb(c, true)
			"ld_pit":
				c.scars = int(c.scars) + 1
				c.boost_hp = int(c.boost_hp) + 3
				what = "mosh"
			"ld_epic":
				var free2 := free_soil(s)
				var q2 := p if p in free2 else Vector2i(-1, -1)
				if q2.x < 0 and not free2.is_empty():
					free2.sort_custom(func(a, b): return a.y > b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
					q2 = free2[0]
				if q2.x >= 0:
					put(s, q2, _new_plant("daisy"))
				for q in plants(s):
					var o: Dictionary = at(s, q)
					o.charge0 = maxi(int(o.charge0), CHARGE_MAX / 4)
				what = "burst"
			"ld_grim":
				for q in [p] + around(p):
					var f: Dictionary = at(1 - s, q)
					if not f.is_empty() and not is_flower(f.sp):
						f["blight"] = int(f.get("blight", 0)) + 6   # Blight rework 22 Dec: 6, stacks (was 3, set)
				what = "blight"
			"anthem":
				# Choir rework: fires on its first move, then half charged every later fight
				c.charge0 = CHARGE_MAX
				c["anthem"] = true
				c["boost_atk"] = int(c.get("boost_atk", 0)) + ANTHEM_ATK
				what = "anthem"
			"last_call":
				var vic: Array = []
				for q in plants(1 - s):
					if not is_flower(at(1 - s, q).sp):
						vic.append(q)
				vic.sort_custom(func(a, b): return stats(1 - s, a).hp < stats(1 - s, b).hp)
				for k in mini(round_i, vic.size()):
					put(1 - s, vic[k], {})
				what = "uproot"
			"standing_ovation":
				for q in free_soil(s):
					var gd := _new_plant("daisy")
					gd["guest"] = true
					put(s, q, gd)
				what = "burst"
			"hollow_crown":
				var hf: Dictionary = at(1 - s, p)
				put(1 - s, p, {})
				var dst := p if at(s, p).is_empty() and plantable(s, p) else Vector2i(-1, -1)
				if dst.x < 0:
					var fr := free_soil(s)
					if not fr.is_empty():
						dst = fr[0]
				if dst.x >= 0:
					put(s, dst, hf)
				what = "uproot"
			"seed_burst":
				var free := free_soil(s)
				free.sort_custom(func(a, b): return a.y > b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
				for k in mini(2, free.size()):
					put(s, free[k], _new_plant("daisy"))
				what = "burst"
			"weeds":
				side[1 - s].weeds[p] = 1
				what = "weeds"
			"rot_patch":
				side[1 - s].weeds[p] = ROT_ROUNDS - 1
				if not side[1 - s].has("rot"):
					side[1 - s]["rot"] = {}
				side[1 - s].rot[p] = true
				what = "rot_patch"
			"frost":
				var f: Dictionary = at(1 - s, p)
				f.frost = 4
				f.charge0 = 0
				what = "frost"
			"reaper":
				put(1 - s, p, {})
				what = "reaper"
			"black_hail":
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(p.x, y))
					if _small_one(f):
						put(1 - s, Vector2i(p.x, y), {})
				what = "hail"
			"uproot":
				var f: Dictionary = at(1 - s, p)
				if f.stage == 0:
					put(1 - s, p, {})
				else:
					f.stage -= 1
					f.pts = 0
				what = "uproot"
			"fuse":
				var q := _fuse_partner(s, p)
				var hsp := fuse_from_hand(s, p)
				if hsp != "":
					# MOSH combo (Nero 18:27): the second card was in your hand. Full strength, and it is scarred.
					c.sp2 = hsp
					c["fh"] = true
					side[s].hand.erase("sow_" + hsp)
					side[s].discard.append("sow_" + hsp)
					c.scars = int(c.scars) + 1
					what = "mosh_fuse"
				elif q.x >= 0:
					var o: Dictionary = at(s, q)
					c.sp2 = o.sp
					c.stage = maxi(int(c.stage), int(o.stage))
					c.scars = int(c.scars) + int(o.scars)
					# the partner leaves a seedling behind, so a fusion never costs a body (balance thread 14:10)
					put(s, q, _new_plant(o.sp))
				else:
					var sp2 := _fuse_pull(s, p)
					c.sp2 = sp2
					for src in ["pile", "discard"]:
						var at_i: int = side[s][src].rfind("sow_" + sp2)
						if at_i >= 0:
							side[s][src].remove_at(at_i)
							break
				if SHOWDOWN:
					c.scars = maxi(int(c.scars), 1)  # grey-box: a fused plant is scarred (Circle Pit doubles it)
				if what != "mosh_fuse":
					what = "fuse"
			"deep_graft":
				what = _climb(c, true)
			"crowning_night":
				if int(c.stage) >= 4 and on_altar(s, p):
					c.stage = 5
					c.pts = 0
					what = "god"
				elif not SHOWDOWN:
					what = _climb(c, true)
			"wall_of_death":
				var x2 := p.x + 1 if p.x + 1 < COLS else p.x - 1
				for y in ROWS:
					var a1: Dictionary = at(s, Vector2i(p.x, y))
					put(s, Vector2i(p.x, y), at(s, Vector2i(x2, y)))
					put(s, Vector2i(x2, y), a1)
				what = "swap"
			"circle_pit":
				sd["circle"] = true
				what = "circle"
			"harmony", "grand_chorus":
				var mine: Array = plants(s)
				var k := 1 if id == "harmony" else mine.size() / 2
				if id == "harmony":
					# Grey-box: Harmony lifts the fighters of one lane only (the fullest one).
					var cnt := {}
					for q in mine:
						if not is_flower(at(s, q).sp):
							cnt[q.x] = int(cnt.get(q.x, 0)) + 1
					var bx := -1
					for x in cnt:
						if bx < 0 or int(cnt[x]) > int(cnt[bx]):
							bx = x
					mine = mine.filter(func(q): return q.x == bx)
				for q in mine:
					var o: Dictionary = at(s, q)
					if is_flower(o.sp):
						continue
					o.boost_hp = int(o.boost_hp) + k
					o["boost_atk"] = int(o.get("boost_atk", 0)) + k
				what = "chorus"
			"spore_cloud":
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(p.x, y))
					if not f.is_empty() and not is_flower(f.sp):
						f["spore"] = int(f.get("spore", 0)) + 3
				what = "spores"
			"rot_bloom":
				sd["rot"] = true
				what = "rot"
			"graft":
				# card rework 22 Dec: the cutting no longer takes the copy out of the deck (it ate a future plant,
				# usually a Fern: worth +0.9 in the sims); now 1 water
				what = _climb(c, true)
			"iron_bark":
				c["bark"] = true
				what = "water"
			"stage_dive":
				c["dive"] = true
				what = "mosh"
			"death_wall":
				for q in plants(s):
					var o: Dictionary = at(s, q)
					if not is_flower(o.sp):
						o.scars = int(o.scars) + 1
				what = "mosh"
			"choir_harmony":
				var kd := {}
				for q in plants(s):
					kd[str(at(s, q).sp)] = true
				var add := mini(kd.size(), HARMONY_CAP)
				for q in plants(s):
					var o: Dictionary = at(s, q)
					if not is_flower(o.sp):
						o["perm_hp"] = int(o.get("perm_hp", 0)) + add * HARMONY_HP   # Choir rework: for the match
						o["boost_atk"] = int(o.get("boost_atk", 0)) + add * HARMONY_ATK
				what = "chorus"
			"chorus_line":
				var spots: Array = []
				for q in around(p):
					if at(s, q).is_empty() and not side[s].weeds.has(q) and plantable(s, q):
						spots.append(q)
				spots.sort_custom(func(a, b): return a.y > b.y if a.y != b.y else a.x < b.x)
				if not spots.is_empty():
					put(s, spots[0], _new_plant(str(c.sp)))
				what = "burst"
			"blight_spores":
				for x in _lanes3(p.x):
					for y in ROWS:
						var f: Dictionary = at(1 - s, Vector2i(x, y))
						if not f.is_empty() and not is_flower(f.sp):
							f["blight"] = int(f.get("blight", 0)) + 2
							f.frost = maxi(int(f.get("frost", 0)), 3)   # Blight rework 22 Dec: poison alone was worth nothing
							f["spored"] = true   # no ultimate charge next fight
				what = "blight"
	return what

# ------------------------------------------------------------------ B-SIDES expansion

## The squatters (Crowd Surfer, Lullaby, Cuckoo Egg, Ivy Creep) standing in side v's garden: {p: {k, o, age}}.
func squat(v: int) -> Dictionary:
	if not side[v].has("squat"):
		side[v]["squat"] = {}
	return side[v].squat

func _squat_put(v: int, p: Vector2i, k: String, owner: int) -> void:
	squat(v)[p] = {"k": k, "o": owner, "age": 0}
	side[v].weeds[p] = 99   # nothing can be sown here while it stays

func _squat_clear(v: int, p: Vector2i) -> void:
	squat(v).erase(p)
	side[v].weeds.erase(p)

## No-target expansion spells: can side s use it now? (false = it gets buried like any card with no target)
func _xp_ok(s: int, id: String) -> bool:
	match id:
		"xp_seed_vault": return _xp_search(s, "vault") != ""
		"xp_setlist": return _xp_search(s, "setlist") != ""
		"xp_compost_heap":
			for h in side[s].hand:
				if str(h).begins_with("sow_") and is_flower(str(h).substr(4)):
					return true
			return false
		"xp_chorus": return not free_soil(s).is_empty()
		"xp_second_pressing": return _xp_dig(s) != ""
		"xp_plague_clock": return int(side[s].get("plague", -1)) < 0
	return true

## Searchers: the plant card id they would fetch from side s's draw pile ("" when none).
func _xp_search(s: int, how: String) -> String:
	var have := {}
	for q in plants(s):
		have[str(at(s, q).sp)] = true
	var fits: Array = []
	var any: Array = []
	for id in side[s].pile:
		var sid := str(id)
		if not sid.begins_with("sow_") or not UNIT.has(sid.substr(4)) or is_flower(sid.substr(4)):
			continue
		any.append(sid)
		if (how == "vault" and have.has(sid.substr(4))) or (how == "setlist" and not have.has(sid.substr(4))):
			fits.append(sid)
	if how == "vault" and fits.is_empty():
		fits = any
	if fits.is_empty():
		return ""
	return str(fits[fits.size() - 1])   # the one nearest the top

func _xp_dig(s: int) -> String:
	var pl: Array = side[s].get("plog", [])
	for k in range(pl.size() - 1, -1, -1):
		var id := str(pl[k])
		if id != "xp_second_pressing" and not id.begins_with("ld_") and not id.begins_with("hl_") \
				and not id.begins_with("pt_") and str(RARITY.get(id, "")) != "thorn" and id in side[s].discard:
			return id
	return ""

func xp_match_point() -> bool:
	return round_i >= rounds() - 1 or int(score[0]) >= to_win() - 1 or int(score[1]) >= to_win() - 1

func _xp_play(s: int, id: String, p: Vector2i) -> String:
	var sd: Dictionary = side[s]
	var c: Dictionary = at(s, p)
	match id:
		"xp_seed_vault", "xp_setlist":
			var got := _xp_search(s, "vault" if id == "xp_seed_vault" else "setlist")
			if got != "":
				sd.pile.erase(got)
				sd.hand.append(got)
			return "search"
		"xp_rain_barrel":
			sd["next_w"] = int(sd.get("next_w", 0)) + 3
			return "water"
		"xp_sun_gap":
			var w1 := _climb(c, true)
			if across(s, p).x < 0 and int(c.stage) <= 2:   # (stage after the first climb) card rework 22 Dec: was +11 for a Silver
				var w2 := _climb(c, true)
				if w2 in ["titan", "colossus", "god"]:
					w1 = w2
			return w1 if w1 != "" else "grow"
		"xp_compost_heap":
			var fl: Array = []
			for h in sd.hand:
				if str(h).begins_with("sow_") and is_flower(str(h).substr(4)):
					fl.append(h)
			for h in fl:
				sd.hand.erase(h)
				sd.discard.append(h)
				sd.water = int(sd.water) + 2
			_draw(s, fl.size())
			return "water"
		"xp_thousand_year_seed":
			var seed := _new_plant("elder_oak")
			seed["dormant"] = true
			seed["wake"] = maxi(2, round_i + 1)
			put(s, p, seed)
			return "sow"
		"xp_face_off":
			var fo: Dictionary = across_plant(s, p)
			c["face"] = true
			return "mosh"
		"xp_crowd_surfer":
			_squat_put(1 - s, p, "surfer", s)
			sd.discard.erase(id)   # it is out on the crowd; it comes back after the fight
			return "squat"
		"xp_encore_riff":
			# rcount counts the cards played before this one
			c.scars = int(c.scars) + (2 if int(sd.get("rcount", 0)) >= 1 else 1)
			return "mosh"
		"xp_merch_run":
			_draw(s, 2)
			sd["debt"] = int(sd.get("debt", 0)) + 2   # card rework 22 Dec: was draw 3, debt 1 (+22 once the deck got cheaper)
			return "search"
		"xp_stage_invasion":
			var mine := c
			var tq := _invade_target(s)
			var theirs: Dictionary = at(1 - s, tq)
			mine.erase("face")   # Face-Off is for the side that played it
			theirs.erase("face")
			put(s, p, theirs)
			put(1 - s, tq, mine)
			return "uproot"
		"xp_lullaby":
			_squat_put(1 - s, p, "lullaby", s)
			return "squat"
		"xp_verse":
			for q in [p] + around(p):
				var o: Dictionary = at(s, q)
				if not o.is_empty() and not is_flower(o.sp):
					o.charge0 = maxi(int(o.charge0), CHARGE_MAX / 2)
					o["perm_hp"] = int(o.get("perm_hp", 0)) + VERSE_HP   # Choir rework: for the match
			if not ("verse" in sd.song):
				sd.song.append("verse")
			return "anthem"
		"xp_chorus":
			var fr := free_soil(s)
			fr.sort_custom(func(a, b): return a.y > b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
			if not fr.is_empty():
				put(s, fr[0], _new_plant("daisy"))
			if not ("chorus" in sd.song):
				sd.song.append("chorus")
			return "burst"
		"xp_bridge":
			var full: bool = "verse" in sd.song and "chorus" in sd.song
			for q in plants(s):
				var o: Dictionary = at(s, q)
				if is_flower(o.sp):
					continue
				# Choir rework: both halves last the match
				var bk := BRIDGE_FULL if full else BRIDGE_HALF
				o["boost_atk"] = int(o.get("boost_atk", 0)) + bk
				o["perm_hp"] = int(o.get("perm_hp", 0)) + bk
			if full:
				rec.append("  BRIDGE %s: the song is complete" % ["you", "rival"][s])
			return "chorus"
		"xp_match_point":
			var mp := xp_match_point()
			for q in plants(s):
				var o: Dictionary = at(s, q)
				if is_flower(o.sp):
					continue
				if mp:
					o["finale"] = true
				else:
					o["xatk"] = int(o.get("xatk", 0)) + MP_OTHER_ATK
			return "chorus"
		"xp_hex_mirror":
			var f: Dictionary = at(1 - s, p)
			f["blight"] = int(f.get("blight", 0)) + 2 * int(stats(1 - s, p).atk)
			f.frost = maxi(int(f.frost), 3)
			return "blight"
		"xp_second_pressing":
			var dg := _xp_dig(s)
			if dg != "":
				sd.discard.erase(dg)
				sd.hand.append(dg)
			return "search"
		"xp_drought":
			side[1 - s]["debt"] = int(side[1 - s].get("debt", 0)) + 4
			return "weeds"
		"xp_cuckoo_egg":
			_squat_put(1 - s, p, "cuckoo", s)
			return "squat"
		"xp_plague_clock":
			sd["plague"] = round_i
			return "blight"
		"xp_ivy_creep":
			_squat_put(1 - s, p, "ivy", s)
			_ivy_creep(1 - s)
			return "squat"
	return ""

## Round start (from round 2): Elder Oaks climb, Thousand-Year Seeds wake in round 4, squatters age, hatch or spread.
func _xp_round_start() -> void:
	for s in 2:
		for q in plants(s):
			var c: Dictionary = at(s, q)
			if str(c.sp) != "elder_oak":
				continue
			if c.get("dormant", false):
				if round_i >= int(c.get("wake", 2)):
					c.erase("dormant")
					c.stage = 5
					c.pts = 0
					rec.append("  SEED %s: the Thousand-Year Seed wakes as an Elder Oak God" % ["you", "rival"][s])
					xp_notes.append({"s": s, "p": q, "txt": "THE SEED WAKES: GOD!", "big": true})
				continue
			if int(c.stage) < 5:
				_cs = s
				_climb(c, true)
				xp_notes.append({"s": s, "p": q, "txt": "ELDER OAK GROWS"})
	for v in 2:
		var sq := squat(v)
		var ivy_n := 0
		for p in sq.keys():
			if str(sq[p].k) == "ivy":
				ivy_n += 1
		for p in sq.keys():
			var e: Dictionary = sq[p]
			e.age = int(e.age) + 1
			side[v].weeds[p] = 99
			match str(e.k):
				"lullaby":
					if int(e.age) >= LULLABY_ROUNDS:
						_squat_clear(v, p)
				"surfer":
					_squat_clear(v, p)
					xp_notes.append({"s": v, "p": p, "txt": "SURFER BACK TO HAND"})
				"cuckoo":
					if int(e.age) >= 2:
						_squat_clear(v, p)
						var o := int(e.o)
						var dst: Vector2i = p if at(o, p).is_empty() and not side[o].weeds.has(p) and plantable(o, p) else Vector2i(-1, -1)
						if dst.x < 0:
							var fr := free_soil(o)
							if not fr.is_empty():
								dst = fr[0]
						if dst.x >= 0:
							var hatch := _new_plant("nightshade")
							hatch.stage = 1
							put(o, dst, hatch)
							rec.append("  CUCKOO %s: an egg hatches into a Nightshade" % ["you", "rival"][o])
							xp_notes.append({"s": o, "p": dst, "txt": "CUCKOO HATCHED!", "big": true})
		if ivy_n > 0:
			_ivy_creep(v)

## Ivy Creep: the ivy in side v's garden takes one more empty square beside it (front rows first), up to IVY_MAX.
func _ivy_creep(v: int) -> void:
	var sq := squat(v)
	var n := 0
	for p in sq.keys():
		if str(sq[p].k) == "ivy":
			n += 1
	if n == 0 or n >= IVY_MAX:
		return
	var best := Vector2i(-1, -1)
	var owner := 0
	for p in sq.keys():
		if str(sq[p].k) != "ivy":
			continue
		owner = int(sq[p].o)
		for q in around(p):
			if at(v, q).is_empty() and not side[v].weeds.has(q) and plantable(v, q):
				if best.x < 0 or q.y < best.y or (q.y == best.y and absi(q.x - 2) < absi(best.x - 2)):
					best = q
	if best.x >= 0:
		_squat_put(v, best, "ivy", owner)
		xp_notes.append({"s": v, "p": best, "txt": "IVY CREEPS"})

## Fight start: squatters and the Plague Clock act on the units of the garden they sit in.
func _xp_fight_start(us: Array) -> void:
	for v in 2:
		var sq := squat(v)
		var o := 1 - v
		if int(side[o].get("plague", -1)) >= 0:
			var pn := 3 * (round_i - int(side[o].plague) + 1)
			for u in us:
				if u.side == v and not is_flower(u.sp):
					u.poison += pn
					log.append({"t": 0, "kind": "poison", "from": -1, "to": u.uid, "amt": pn})
					log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "PLAGUE %d" % pn, "col": "#b07ae0"})
		for p in sq.keys():
			var e: Dictionary = sq[p]
			for u in us:
				if u.side != v or is_flower(u.sp) or u.hp <= 0:
					continue
				# Choir rework: Lullaby also reaches its whole lane
				if not (u.pos in around(p)) and not (str(e.k) == "lullaby" and u.pos.x == p.x):
					continue
				match str(e.k):
					"lullaby":
						u.cd += LULLABY_WAIT
						log.append({"t": 0, "kind": "chill", "from": -1, "to": u.uid, "amt": LULLABY_WAIT})
						log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "LULLABY: SLOW START", "col": "#c8a8ff"})
					"cuckoo":
						u.max_hp = maxi(1, int(u.max_hp) - 2)
						u.hp = mini(int(u.hp), int(u.max_hp))
						log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "CUCKOO: -2 MAX HP", "col": "#e8d8a0", "hp": u.hp})
					"ivy":
						if not u.get("ivied", false):
							u["ivied"] = true
							u.poison += 3
							u.atk = maxi(0, int(u.atk) - 2)
							u.max_hp = maxi(1, int(u.max_hp) - 3)
							u.hp = mini(int(u.hp), int(u.max_hp))
							log.append({"t": 0, "kind": "poison", "from": -1, "to": u.uid, "amt": 3})
							log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "IVY: -2 ATK", "col": "#7fd08a", "hp": u.hp})
					"surfer":
						log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "CROWD SURFER!", "col": "#ff7a4a"})
						_hit(us, {"uid": -1, "side": o, "hp": 1, "pos": p, "sp": "", "abs": [], "atk": 5}, u, 5, 0, "dive")
			if str(e.k) == "surfer":
				side[int(e.o)].ret.append("xp_crowd_surfer")
				_squat_clear(v, p)

## Bot: how much the expansion card id is worth for side s on square p.
func _xp_value(s: int, id: String, p: Vector2i) -> float:
	var c: Dictionary = at(s, p)
	var sd: Dictionary = side[s]
	var foe_touch := func(v: int) -> int:
		var n := 0
		for q in around(p):
			var f: Dictionary = at(v, q)
			if not f.is_empty() and not is_flower(f.sp):
				n += 1 + int(f.stage)
		return n
	match id:
		"xp_seed_vault": return 4.0 + (1.5 if int(sd.water) >= 3 else 0.0)
		"xp_setlist": return 3.5 + (1.5 if int(sd.water) >= 3 else 0.0)
		"xp_rain_barrel": return -1.0 if round_i >= rounds() - 1 else 3.0 + (1.0 if round_i <= 1 else 0.0)
		"xp_sun_gap": return 6.0 + c.stage * 1.5 + (2.5 if across(s, p).x < 0 and int(c.stage) <= 1 else 0.0) + (3.0 if tile(p) == "altar" else 0.0)
		"xp_compost_heap":
			var n := 0
			for h in sd.hand:
				if str(h).begins_with("sow_") and is_flower(str(h).substr(4)):
					n += 1
			return 2.0 + n * 2.0
		"xp_thousand_year_seed":
			if round_i + 1 >= rounds():
				return -1.0
			return 9.0 + (2.0 if p.y == 2 else 0.0) + (3.0 if tile(p) == "altar" else 0.0)
		"xp_face_off":
			var fo: Dictionary = across_plant(s, p)
			return 2.0 + (3.0 if not fo.is_empty() and not is_flower(fo.sp) else 0.5) + (1.0 if p.y == 0 else 0.0)
		"xp_crowd_surfer": return 2.0 + foe_touch.call(1 - s) * 1.5
		"xp_encore_riff": return 3.5 + (2.5 if int(sd.get("rcount", 0)) >= 1 else 0.0) + (1.5 if p.y == 0 else 0.0)
		"xp_merch_run": return -1.0 if int(sd.hand.size()) >= hand_max() else 3.0 + (1.0 if int(sd.water) >= 3 else -1.0)
		"xp_stage_invasion":
			var them := stats(1 - s, _invade_target(s))
			var me := stats(s, p)
			var gain := (float(them.hp + them.atk * 3) - float(me.hp + me.atk * 3)) * 0.35
			return 3.0 + gain if gain >= 1.0 or round_i >= rounds() - 1 else -1.0   # Keep: play it once the swap gains something
		"xp_lullaby":
			var nl := 0
			for y in ROWS:
				var fl: Dictionary = at(1 - s, Vector2i(p.x, y))
				if not fl.is_empty() and not is_flower(fl.sp) and not (Vector2i(p.x, y) in around(p)):
					nl += 1 + int(fl.stage)
			return 1.5 + (foe_touch.call(1 - s) + nl) * 1.2
		"xp_verse":
			var n := 0
			for q in [p] + around(p):
				if not at(s, q).is_empty() and not is_flower(at(s, q).sp):
					n += 1
			return 1.0 + n * VERSE_HP * 0.4 + (1.0 if not ("verse" in sd.song) else 0.0)
		"xp_chorus": return 3.0 + (2.0 if not ("chorus" in sd.song) else 0.0)
		"xp_bridge":
			var nf := 0
			for q in plants(s):
				if not is_flower(at(s, q).sp):
					nf += 1
			return 1.0 + nf * (BRIDGE_FULL if "verse" in sd.song and "chorus" in sd.song else BRIDGE_HALF) * 1.0
		"xp_match_point":
			var nf2 := 0
			for q in plants(s):
				if not is_flower(at(s, q).sp):
					nf2 += 1
			return (2.0 + nf2 * 3.0) if xp_match_point() else -1.0   # Keep: hold it for match point
		"xp_hex_mirror":
			return 1.5 + float(stats(1 - s, p).atk) * 0.6
		"xp_second_pressing": return 4.0 if _xp_dig(s).begins_with("sow_") else 2.5
		"xp_drought": return -1.0 if round_i >= rounds() - 1 else 3.5
		"xp_cuckoo_egg": return (1.5 if round_i >= rounds() - 2 else 4.0) + foe_touch.call(1 - s) * 0.6
		"xp_plague_clock": return 2.0 + (rounds() - round_i) * 1.0 + plants(1 - s).size() * 0.5
		"xp_ivy_creep": return 2.5 + (rounds() - round_i) * 0.7 + foe_touch.call(1 - s) * 1.0
	return 1.0

## SHOWDOWN card effects, as the grey-box plays them. Returns the same words as _play.
func _sd_play(s: int, id: String, p: Vector2i) -> String:
	var c: Dictionary = at(s, p)
	if id.begins_with("sow_"):
		if not c.is_empty():
			return _climb(c)
		var np := _new_plant(card(id).species)
		put(s, p, np)
		match str(SHOWDOWN_UNIT.get(np.sp, {}).get("fx", "")):
			"sun":
				# your plants in this lane +2 health (the Sunflower too)
				for y in ROWS:
					var o: Dictionary = at(s, Vector2i(p.x, y))
					if not o.is_empty() and not is_flower(o.sp):
						o.boost_hp = int(o.boost_hp) + 2
			"nsh":
				_sd_poison_lane(1 - s, p.x)
			"snow":
				var fp := _sd_front(1 - s, p.x)
				if fp.x >= 0:
					var f: Dictionary = at(1 - s, fp)
					f["boost_atk"] = int(f.get("boost_atk", 0)) - 1
		return "sow"
	match id:
		"overgrow", "deep_graft":
			return _climb(c, true)
		"ripen":
			var what := _climb(c, true)
			var w2 := _climb(c, true)
			return w2 if w2 != "" else what
		"baptise":
			c.boost_hp = int(c.boost_hp) + 4
			return "water"
		"anthem":
			c["boost_atk"] = int(c.get("boost_atk", 0)) + 2
			return "anthem"
		"mosh":
			c["boost_atk"] = int(c.get("boost_atk", 0)) + 2
			c.scars = maxi(int(c.scars), 1)
			return "mosh"
		"fuse":
			var q := _fuse_partner(s, p)
			if q.x >= 0:
				var st := stats(s, q)
				c["boost_atk"] = int(c.get("boost_atk", 0)) + int(st.atk)
				c.boost_hp = int(c.boost_hp) + int(st.hp)
				put(s, q, {})
			else:
				c["boost_atk"] = int(c.get("boost_atk", 0)) + 2
				c.boost_hp = int(c.boost_hp) + 4
			c.scars = maxi(int(c.scars), 1)
			return "fuse"
		"seed_burst":
			# two Daisy seedlings in your emptiest lanes, front-most free square (ties: leftmost lane)
			var order: Array = range(COLS)
			var cnt := func(x: int) -> int:
				var n := 0
				for y in ROWS:
					if not at(s, Vector2i(x, y)).is_empty():
						n += 1
				return n
			order.sort_custom(func(a, b): return cnt.call(a) * 10 + a < cnt.call(b) * 10 + b)
			var n2 := 0
			for x in order:
				if n2 >= 2:
					break
				for y in ROWS:
					var q2 := Vector2i(x, y)
					if at(s, q2).is_empty() and not side[s].weeds.has(q2):
						put(s, q2, _new_plant("daisy"))
						n2 += 1
						break
			return "burst"
		"weeds":
			side[1 - s].weeds[p] = 1
			return "weeds"
		"frost":
			var f: Dictionary = at(1 - s, p)
			f["boost_atk"] = int(f.get("boost_atk", 0)) - 2
			return "frost"
		"reaper", "uproot":
			put(1 - s, p, {})
			return id
		"black_hail":
			for y in ROWS:
				var f: Dictionary = at(1 - s, Vector2i(p.x, y))
				if not f.is_empty() and is_flower(f.sp):
					put(1 - s, Vector2i(p.x, y), {})
			return "hail"
		"crowning_night":
			c.stage = 5
			c.pts = 0
			return "god"
		"wall_of_death":
			var x2 := p.x + 1 if p.x + 1 < COLS else p.x - 1
			for y in ROWS:
				var a1: Dictionary = at(s, Vector2i(p.x, y))
				put(s, Vector2i(p.x, y), at(s, Vector2i(x2, y)))
				put(s, Vector2i(x2, y), a1)
			return "swap"
		"circle_pit":
			side[s]["circle"] = true
			return "circle"
		"rot_bloom":
			side[s]["rot"] = true
			return "rot"
		"harmony":
			for y in ROWS:
				var o: Dictionary = at(s, Vector2i(p.x, y))
				if not o.is_empty() and not is_flower(o.sp):
					o.boost_hp = int(o.boost_hp) + 1
					o["boost_atk"] = int(o.get("boost_atk", 0)) + 1
			return "chorus"
		"grand_chorus":
			var k := plants(s).size() / 2
			for q in plants(s):
				var o: Dictionary = at(s, q)
				if not is_flower(o.sp):
					o.boost_hp = int(o.boost_hp) + k
					o["boost_atk"] = int(o.get("boost_atk", 0)) + k
			return "chorus"
		"spore_cloud":
			_sd_poison_lane(1 - s, p.x)
			return "spores"
	return ""

## SHOWDOWN: every plant of side s in lane x is poisoned (it only matters for Rot Bloom).
func _sd_poison_lane(s: int, x: int) -> void:
	for y in ROWS:
		var f: Dictionary = at(s, Vector2i(x, y))
		if not f.is_empty() and not is_flower(f.sp):
			f["spore"] = 1

## SHOWDOWN: the front-most fighter (not a flower) of side s in lane x, or (-1, -1).
func _sd_front(s: int, x: int) -> Vector2i:
	for y in ROWS:
		var f: Dictionary = at(s, Vector2i(x, y))
		if not f.is_empty() and not is_flower(f.sp):
			return Vector2i(x, y)
	return Vector2i(-1, -1)

## A merge (or Overgrow): below Final a stage at a time; Final and past need merge points.
func _climb(c: Dictionary, spell := false) -> String:
	if c.stage < 2:
		c.stage += 1
		return "grow" if spell else "merge"
	if c.stage >= 5 or (SHOWDOWN and c.stage >= 4):
		return ""
	c.pts = int(c.pts) + 1
	if c.pts >= giant_need(c) and STICKY and int(c.stage) == 4 and god_gate(_cs, c) != "":
		c.pts = giant_need(c)   # ready, waiting on the God rule
		return "merge"
	if c.pts >= giant_need(c):
		c.pts = 0
		c.stage += 1
		return ["", "", "", "titan", "colossus", "god"][c.stage]
	return "merge"

func end_planting() -> void:
	if phase != "plant":
		return
	if not puzzle.is_empty():
		pz_facts["water_left"] = int(side[0].water)
	if rival_last():
		bot_plan(1)
	if SHOWDOWN and not is_last_turn():
		next_turn()
		return
	fight()

# ------------------------------------------------------------------ bot

## SHOWDOWN rival personalities (scripts/battle/rival_ai.gd, 14 Dec): Grimgor stacks one lane,
## Vex goes wide, Kettlebrand builds a God on the Altar, Mildew poisons lanes at her last move.
## Off (or the file missing) = the plain greedy bot below.
static var RIVAL_AI := true
const RA_PATH := "res://scripts/battle/rival_ai.gd"
static var _ra = null

static func rival_ai():
	if _ra == null and ResourceLoader.exists(RA_PATH):
		_ra = load(RA_PATH)
	return _ra

func bot_plan(s: int) -> void:
	if not puzzle.is_empty() and s == 1:
		_puzzle_rival()
		return
	var smarts: int = (maxi(int(RIVALS[rival].smarts), 2 if war() else 0)) if s == 1 else 2   # balance thread 18:42: Grimgor 2 in the long game
	if s == 1 and level == 0:
		smarts = mini(smarts, 1)
	if SHOWDOWN and RIVAL_AI and s == 1 and rival_ai() != null:
		rival_ai().plan(self, s, smarts)
		return
	var guard := 0
	while guard < 30:
		guard += 1
		var bm := best_move(s, smarts)
		if bm.is_empty():
			return
		play(s, bm.i, bm.p)

## The move the bot would make next for side s (smarts 2 = the strongest CPU), or {} when it would stop.
## Nero 01:28 "auto best move": the player's AUTO button plays these one by one.
func best_move(s: int, smarts := 2) -> Dictionary:
	# Leader cards go last (21 Dec usefulness sims): a 2-water leader played first starved the band of plants
	# (Black Lantern was worth -3.2 played first, +0.5 played last). Plants and spells first, then the leader.
	if smarts > 0 and LEADERS_LAST:
		var bm := _best_move_of(s, smarts, false)
		return bm if not bm.is_empty() else _best_move_of(s, smarts, true)
	return _best_move_of(s, smarts, null)

static var LEADERS_LAST := true

## leaders: null = every card, false = every card but the leader, true = only the leader
func _best_move_of(s: int, smarts: int, leaders) -> Dictionary:
	if true:
		var best := {}
		var best_v := -1.0
		var sd: Dictionary = side[s]
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			if leaders != null and id.begins_with("ld_") != bool(leaders):
				continue
			for p in targets(s, id):
				var v := _value(s, id, p) if smarts > 0 else rng.randf() * 10.0
				if smarts > 0 and direct(s, id, p):
					# duel combos: finish a pair this round, or start one whose partner is in hand
					for cb in combos_of(id):
						var other: String = cb.b if cb.a == id else cb.a
						if other in side[s].get("rplayed", []) and not (str(cb.id) in side[s].get("combos_done", [])):
							v += 6.0
						elif other in side[s].hand and cost(id) + cost(other) <= int(side[s].water):
							v += 2.5
				# grey-box bot: a card it scores 0 or less is never played (the noise can't lift it)
				if SHOWDOWN and smarts > 0 and v <= 0.0:
					continue
				if smarts == 1:
					v += rng.randf() * 3.0
				if v > best_v:
					best_v = v
					best = {"i": i, "p": p}
		if best.is_empty() or best_v <= 0.0:
			return {}
		return best
	return {}

## SHOWDOWN: side s has no plant in lane (column) x.
func _lane_empty(s: int, x: int) -> bool:
	for y in ROWS:
		if not at(s, Vector2i(x, y)).is_empty():
			return false
	return true

func _value(s: int, id: String, p: Vector2i) -> float:
	if SHOWDOWN:
		return _sd_value(s, id, p)
	if not direct(s, id, p):
		return 0.6
	var c: Dictionary = at(s, p)
	var cd := card(id)
	if id.begins_with("hl_"):
		# the Headliner goes centre stage, where the most plants can touch it
		return 8.0 + (2.0 if p.y == 1 else 0.0) - absf(p.x - 2) * 0.5
	if id.begins_with("sow_"):
		var sp: String = cd.species
		if not c.is_empty():
			# SHOWDOWN doom: push the Altar plant to Final (stage 2), then stop over-feeding it
			if SHOWDOWN and tile(p) == "altar" and arch_of(s) == "doom":
				return 9.0 if int(c.stage) < 2 else 3.5
			return 3.5 + c.stage * 3.0
		var u: Dictionary = UNIT[sp]
		var v := 5.0
		if war():
			return _war_sow_value(s, sp, p)
		if is_flower(sp):
			var n := 0
			for q in flower_reach(s, p, sp):
				if not at(s, q).is_empty() and not is_flower(at(s, q).sp):
					n += 1
			return 1.0 + n * 2.5
		if tile(p) in ["spotlight", "compost"]:
			v += 2.0
		if tile(p) == "altar" and arch_of(s) == "doom":
			v += 2.5
		# SHOWDOWN: a fighter in a lane both sides have left empty, so side lanes don't stay dead
		if SHOWDOWN and _lane_empty(s, p.x) and _lane_empty(1 - s, p.x):
			v += 1.0
		if side[s].graves.has(p) and sp == "moss":
			v += 2.0
		# Blight rework 22 Dec: the bot sowed past its own plant patches (Lone Shadow, Venom Well), so they rarely held a plant
		if PATCHES and patch_at(s, p) in ["pt_lone_shadow", "pt_venom_well"]:
			v += 1.5
		if sp == "strangler_fig":
			v += maxf(4.0 - round_i, 0.0) * 3.0
		if sp == "elder_oak":
			v += maxf(3.0 - round_i, 0.0) * 1.5
		if sp == "nettle" and int(side[s].get("rcount", 0)) >= 1:
			v += 5.0
		if DEEP_CUTS:
			v += DC.sow_bonus(self, s, sp, p)
		var tank: bool = u.hp >= 8
		v += (3.0 if p.y == 0 else 0.0) if tank else (2.0 if p.y == 1 else 0.5)
		v += 1.5 * row_bonus(sp, p.y)
		if u.ab == "poison" and not _alone(s, p):
			v -= 2.0
		v -= absf(p.x - 2) * 0.3
		return v
	if id.begins_with("pt_"):
		return _patch_value(s, id, p)
	if id.begins_with("xp_"):
		return _xp_value(s, id, p)
	if id.begins_with("dc_"):
		return DC.value(self, s, id, p)
	if id == "sow_elder_oak" and c.is_empty():
		return 6.0 + maxf(3.0 - round_i, 0.0) * 1.5 + (3.0 if p.y == 0 else 0.0) - absf(p.x - 2) * 0.3
	match id:
		"ld_doom": return 5.5 + c.stage * 1.5 + (3.0 if tile(p) == "altar" else 0.0)
		"ld_pit": return 4.5 + (2.0 if p.y == 0 else 0.0) + c.stage * 0.5
		"ld_epic": return 5.0
		"ld_grim":
			var n := 0
			for q in [p] + around(p):
				var f: Dictionary = at(1 - s, q)
				if not f.is_empty() and not is_flower(f.sp):
					n += 1 + int(f.stage)
			return 2.0 + n * 1.5
		"overgrow": return 6.0 + c.stage * 1.5 + (3.0 if tile(p) == "altar" else 0.0)
		"ripen": return 7.0 + c.stage * 2.0 + (4.0 if tile(p) == "altar" else 0.0)
		"fuse": return 8.0
		"mosh": return 4.0 + (2.0 if p.y == 0 else 0.0)
		# Choir rework: scored by the health they add for the match, so they don't crowd out plants (21 Dec sims)
		"baptise": return 1.0 + 0.4 * _touch_hp(s, p, BAPTISE_HP, BAPTISE_NEAR) + (1.0 if p.y == 0 else 0.0)
		"anthem": return 2.0 + c.stage + (1.5 if not c.get("anthem", false) else -1.0)
		"seed_burst": return 5.5
		"standing_ovation": return 2.0 + free_soil(s).size() * 1.0
		"last_call": return -1.0 if round_i < 1 else 4.0 * mini(round_i, plants(1 - s).size())
		"hollow_crown":
			var hf2: Dictionary = at(1 - s, p)
			return 5.0 + int(hf2.stage) * 3.0
		"weeds":
			return 3.5 + (1.5 if p.y == 0 else 0.0) - absf(p.x - 2) * 0.3
		"rot_patch":
			var nf := 0
			for x in _lanes3(p.x):
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(x, y))
					if not f.is_empty() and not is_flower(f.sp):
						nf += 1
			return 3.0 + nf * 1.5 + (1.0 if p.y == 0 else 0.0)
		"frost":
			var f: Dictionary = at(1 - s, p)
			return 3.0 + f.stage * 1.5
		"reaper", "black_hail":
			var n := 0.0
			for y in ROWS:
				var f: Dictionary = at(1 - s, Vector2i(p.x, y))
				if _small_one(f) and (id == "black_hail" or y == p.y):
					n += (1.0 + int(f.stage)) if is_flower(f.sp) else 2.5
			return 2.0 + n * 2.0
		"uproot":
			var f: Dictionary = at(1 - s, p)
			return 4.0 + f.stage * 2.5 + (3.0 if f.stage == 0 else 0.0)
		"graft": return 6.5 + c.stage * 1.5 + (3.0 if tile(p) == "altar" else 0.0)
		"iron_bark": return 2.5 + c.stage * 1.5 + (1.5 if p.y == 0 else 0.0)
		"stage_dive":
			var st2 := stats(s, p)
			return 2.0 + float(st2.atk) * 0.8 + (1.0 if p.y == 0 else 0.0)
		"death_wall":
			var nf2 := 0
			for q in plants(s):
				if not is_flower(at(s, q).sp):
					nf2 += 1
			return 0.5 + nf2 * 1.2
		"choir_harmony":
			var kd2 := {}
			var nf3 := 0
			for q in plants(s):
				kd2[str(at(s, q).sp)] = true
				if not is_flower(at(s, q).sp):
					nf3 += 1
			return 0.5 + mini(kd2.size(), HARMONY_CAP) * nf3 * (0.4 * HARMONY_HP + 1.0 * HARMONY_ATK)
		"chorus_line": return 3.5 + c.stage * 0.5
		"blight_spores":
			var nb := 0
			for x in _lanes3(p.x):
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(x, y))
					if not f.is_empty() and not is_flower(f.sp):
						nb += 1 + int(f.stage)
			return 1.0 + nb * 0.9   # Blight rework 22 Dec: scored under a sow, so it doesn't take a plant's water
		"deep_graft": return 5.0 + c.stage * 1.5 + (3.0 if tile(p) == "altar" else 0.0)
		"crowning_night": return 12.0 if int(c.stage) >= 4 and tile(p) == "altar" else 2.0 + c.stage
		"wall_of_death": return 1.5
		"circle_pit":
			var n := 0
			for q in plants(s):
				if int(at(s, q).scars) > 0:
					n += 1
			return 1.0 + n * 3.0 if not side[s].get("circle", false) else 0.0
		"harmony": return 1.0 + min(plants(s).size(), ROWS) * 1.2
		"grand_chorus": return 1.0 + plants(s).size() * plants(s).size() * 0.6
		"spore_cloud":
			var n := 0
			for y in ROWS:
				var f: Dictionary = at(1 - s, Vector2i(p.x, y))
				if not f.is_empty() and not is_flower(f.sp):
					n += 1
			return 2.0 + n * 2.0
		"rot_bloom":
			var n := 0
			for q in plants(1 - s):
				if int(at(1 - s, q).get("spore", 0)) > 0:
					n += 1
			return 1.0 + n * 3.0 if not side[s].get("rot", false) else 0.0
	return 1.0

## Bot (Choir rework): health for the match that a card puts on p (here) and on each fighter touching it (near).
func _touch_hp(s: int, p: Vector2i, here: int, near: int) -> int:
	var n := here
	for q in around(p):
		var o: Dictionary = at(s, q)
		if not o.is_empty() and not is_flower(o.sp):
			n += near
	return n

## Bot: where a patch does most. Plant patches go under your biggest fighters; Sprout Bed on empty soil;
## Creeping Rot across from the rival's fullest column.
func _patch_value(s: int, id: String, p: Vector2i) -> float:
	var c: Dictionary = at(s, p)
	var fighter: bool = not c.is_empty() and not is_flower(c.sp)
	match id:
		"pt_sprout_bed":
			return 4.0 if c.is_empty() else 0.5
		"pt_creeping_rot":
			var n := 0
			for x in _lanes3(p.x):
				for y in ROWS:
					var f: Dictionary = at(1 - s, Vector2i(x, y))
					if not f.is_empty() and not is_flower(f.sp):
						n += 1
			return 1.0 + n * 1.5 - (0.5 if not c.is_empty() else 0.0) - absf(p.x - (COLS - 1) / 2.0) * 0.2
		"pt_choir_loft":
			var n2 := 0
			for q in [p] + around(p):
				if not at(s, q).is_empty() and not is_flower(at(s, q).sp):
					n2 += 1
			return 1.0 + n2 * 1.5
		"pt_spike_pit":
			return (4.0 + (2.0 if p.y == 0 else 0.0) + c.stage) if fighter else 0.5
		"pt_lone_shadow":
			return (3.0 + (3.0 if _alone(s, p) else 0.0) + c.stage) if fighter else (1.0 - absf(p.x - (COLS - 1) / 2.0) * 0.1)
		"pt_venom_well":
			return (4.0 + c.stage * 1.5) if fighter else (1.0 - absf(p.x - (COLS - 1) / 2.0) * 0.1)
	return (4.0 + c.stage * 1.5 + (1.0 if p.y == 0 else 0.0)) if fighter else 0.5

## GARDEN WAR bot: wrestlers to the fence (cover the columns the rival attacks, or open ones to breach),
## shooters to the middle, supporters to the back of a column that has fighters, and finish trios.
func _war_sow_value(s: int, sp: String, p: Vector2i) -> float:
	var ro := role(sp)
	var v := 4.0
	var mine := 0
	for y in ROWS:
		var o: Dictionary = at(s, Vector2i(p.x, y))
		if not o.is_empty() and role(o.sp) != "supporter":
			mine += 1
	var theirs := 0
	for y in ROWS:
		var o: Dictionary = at(1 - s, Vector2i(p.x, y))
		if not o.is_empty() and role(o.sp) != "supporter":
			theirs += 1
	match ro:
		"wrestler":
			if p.y == 0:
				v += 4.0 + (1.5 if theirs > 0 else 1.0)
			elif p.y == 1:
				v += 1.0 if not at(s, Vector2i(p.x, 0)).is_empty() else -1.0
			else:
				v -= 1.5
		"shooter":
			v += 3.0 if p.y == 1 else (0.5 if p.y == 2 else -0.5)
			if mine == 0:
				v -= 1.0
		"supporter":
			v = 1.0 + mine * 2.5 + (2.0 if p.y == 2 else -1.0)
	# finishing a trio in this column
	var cells: Array = []
	for y in ROWS:
		cells.append(at(s, Vector2i(p.x, y)))
	var want := ["wrestler", "shooter", "supporter"]
	if want[p.y] == ro:
		var ok := true
		for y in ROWS:
			if y != p.y and (cells[y].is_empty() or role(cells[y].sp) != want[y]):
				ok = false
		if ok:
			v += 3.0
	if tile(p) == "altar" and arch_of(s) == "doom" and ro != "supporter":
		v += 2.0
	# combos (Nero 18:27)
	if not is_flower(sp):
		match str(D.SPECIES[sp].type):
			"doom":
				for q in plants(s):
					if str(at(s, q).sp) == sp:
						v += 2.5
						break
			"grim":
				var lone := true
				for q in around(p):
					if not at(s, q).is_empty():
						lone = false
				if lone:
					v += 2.0
	var seen := false
	for q in plants(s):
		if str(at(s, q).sp) == sp:
			seen = true
	if not seen and arch_of(s) == "epic":
		v += 1.5
	return v - absf(p.x - 2) * 0.1

## SHOWDOWN bot: the grey-box's greedy scoring (value / value0 in lane-clash-greybox.html). A combo
## piece is worth 3 more while its payoff is in hand.
func _sd_value(s: int, id: String, p: Vector2i) -> float:
	if not direct(s, id, p):
		return 0.0
	var v := _sd_value0(s, id, p)
	var e = sd_table("COMBO").get(band_of(s), {})
	if v > 0.0 and e is Dictionary and id in e.get("pieces", []) and str(e.get("payoff", "")) in side[s].hand:
		v += 3.0
	return v

func _sd_fighters(s: int, x: int) -> int:
	var n := 0
	for y in ROWS:
		var o: Dictionary = at(s, Vector2i(x, y))
		if not o.is_empty() and not is_flower(o.sp):
			n += 1
	return n

func _sd_value0(s: int, id: String, p: Vector2i) -> float:
	var c: Dictionary = at(s, p)
	var is_alt := tile(p) == "altar"
	var doom := band_of(s) == "doom"
	match id:
		"crowning_night": return 20.0
		"circle_pit":
			if side[s].get("circle", false):
				return 0.0
			for q in plants(s):
				if int(at(s, q).scars) > 0:
					return 18.0
			return 0.0
		"grand_chorus": return 18.0 if plants(s).size() >= 5 else 0.0
		"rot_bloom":
			if side[s].get("rot", false):
				return 0.0
			for q in plants(1 - s):
				if int(at(1 - s, q).get("spore", 0)) > 0:
					return 16.0
			return 0.0
	if id.begins_with("sow_"):
		var sp: String = card(id).species
		if doom and is_alt:
			if not c.is_empty():
				return 9.0 if int(c.stage) < 2 else 3.5
			return 8.0
		if not c.is_empty():
			return 3.0 + (1.0 if p.y == 0 else 0.0)
		if is_flower(sp):
			return 3.5 if _sd_fighters(s, p.x) > 0 else 1.0
		return 4.0 + (1.5 if p.y == 0 else 0.0) - _sd_fighters(s, p.x) * 1.2 + _sd_fighters(1 - s, p.x) * 0.6 + rng.randf() * 0.4
	match id:
		"overgrow", "ripen", "deep_graft":
			if is_alt:
				return 10.0 if doom else 4.0
			return 2.5 if id == "overgrow" else 0.0
		"baptise", "anthem", "mosh":
			return (3.0 + (2.0 if is_alt else 0.0)) if (p.y == 0 or is_alt) else 1.5
		"frost", "uproot":
			var f: Dictionary = at(1 - s, p)
			return 2.0 + int(f.stage) + (3.0 if tile(p) == "altar" else 0.0)
		"weeds": return 1.0
		"spore_cloud": return 1.5 * _sd_fighters(1 - s, p.x)
		"reaper", "black_hail": return 2.5
		"fuse": return 3.5 if p.y == 0 else 2.0
		"harmony": return 2.0 + _sd_fighters(s, p.x) * 0.5
		"seed_burst": return 3.5
		"wall_of_death": return -1.0
	return 1.0

# ------------------------------------------------------------------ fight

## Easy only (balance thread 15:14): your Titans, Colossi and Gods shrug off chill and Frostbite, and
## poison on them stacks to 2 at most, so growing one big plant is a fair plan while you learn.
func _giant_guard(u: Dictionary) -> bool:
	return level == 0 and int(u.side) == 0 and int(u.stage) >= 3

func _target(us: Array, me: Dictionary) -> Dictionary:
	if war():
		# GARDEN WAR (Nero 18:19, no back-row hits): ultimates hit a column front; a wrestler with an open
		# column takes the weakest front instead
		var wt := _war_target(us, me)
		if wt.is_empty():
			var fr := _war_fronts(us, 1 - int(me.side))
			fr.sort_custom(func(a, b): return int(a.hp) < int(b.hp))
			wt = fr[0] if not fr.is_empty() else {}
		return wt
	var foes: Array = []
	for u in us:
		if u.side != me.side and u.hp > 0 and not is_flower(u.sp):
			foes.append(u)
	if foes.is_empty():
		return {}
	for f in foes:
		if "taunt" in f.abs and absi(f.pos.x - me.pos.x) <= 1:
			return f
	var rc := reach(str(me.sp)) if POSITIONS else "melee"
	var best: Dictionary = {}
	var bk := 999
	for f in foes:
		var k: int = absi(f.pos.x - me.pos.x) * 10 + f.pos.y
		if rc == "ranged":
			k = int(f.hp) * 10 + absi(f.pos.x - me.pos.x) * 40
		elif rc == "lob":
			k = absi(f.pos.x - me.pos.x) * 10 + (ROWS - 1 - int(f.pos.y))
		if k < bk:
			bk = k
			best = f
	return best if not best.is_empty() else foes[0]

## Placement preview (Nero 13:48: "range for attacks and damage areas before confirming"): who a
## plant of species sp standing at p on side s would hit first, and how hard. {"main": pos,
## "splash": pos or (-1,-1), "atk": int, "row": int bonus}. Uses the rival garden as it stands.
func preview(s: int, p: Vector2i, sp: String, stage := 0) -> Dictionary:
	if SHOWDOWN:
		# lane clash: it fights the rival's front fighter in its own lane; no rows, no reach
		var a0 := int(round(float(base_stats(sp).atk) * MULT[clampi(stage, 0, 5)]))
		return {"main": _sd_front(1 - s, p.x), "splash": Vector2i(-1, -1), "atk": a0, "row": 0}
	var us: Array = []
	for q in plants(1 - s):
		var c: Dictionary = at(1 - s, q)
		var st := stats(1 - s, q)
		us.append({"side": 1 - s, "pos": q, "sp": c.sp, "hp": st.hp, "abs": st.abs})
	var me := {"side": s, "pos": p, "sp": sp}
	var tg := _war_target(us, me) if war() else _target(us, me)
	var u: Dictionary = UNIT[sp]
	var a := int(round(float(u.atk) * MULT[stage])) + row_bonus(sp, p.y)
	var out := {"main": Vector2i(-1, -1), "splash": Vector2i(-1, -1), "atk": maxi(0, a), "row": row_bonus(sp, p.y), "skull": false}
	if war() and role(sp) == "supporter":
		return out
	if tg.is_empty():
		out.skull = war()   # GARDEN WAR: an open column, so it hits the rival Skulled One
		return out
	out.main = tg.pos
	if POSITIONS and reach(sp) == "pierce":
		for v in us:
			if v.pos == tg.pos + Vector2i(0, 1) and not is_flower(v.sp):
				out.splash = v.pos
	return out

func _has_fighter(foes: Array) -> bool:
	for f in foes:
		if not is_flower(f.sp):
			return true
	return false

func _hit(us: Array, src: Dictionary, dst: Dictionary, amt: int, t: int, kind := "hit") -> void:
	if dst.hp <= 0 or amt <= 0 or is_flower(dst.sp):
		return
	var a := amt
	if dst.shield > 0:
		var soak := mini(dst.shield, a)
		dst.shield -= soak
		a -= soak
	if dst.get("bark", false):
		a = (a + 1) / 2
	dst.hp -= a
	if not dst.get("bound", false):
		dst.charge += 10 * dst.charge_k
	if a > 0 and dst.hp > 0 and "grudge" in dst.abs and int(dst.get("grudge", 0)) < 4:
		dst.grudge = int(dst.get("grudge", 0)) + 1
		dst.atk += 1
	if a > 0 and dst.hp > 0 and "roots" in dst.abs:
		for o in us:
			if o.side == dst.side and o.hp > 0 and o != dst and not is_flower(o.sp) and absi(o.pos.x - dst.pos.x) + absi(o.pos.y - dst.pos.y) == 1 and o.hp < o.max_hp:
				o.hp += 1
				log.append({"t": t, "kind": "heal", "from": dst.uid, "to": o.uid, "amt": 1, "hp": o.hp})
	log.append({"t": t, "kind": kind, "from": src.uid, "to": dst.uid, "amt": amt, "hp": maxi(dst.hp, 0)})
	if dst.hp <= 0 and dst.ward and not dst.warded:
		dst.hp = 1
		dst.warded = true
		log.append({"t": t, "kind": "ward", "to": dst.uid, "hp": 1})
	if dst.hp <= 0:
		_die(us, dst, t)
		if not dst.dead:
			return   # Heartroot: back up
		if DEEP_CUTS:
			DC.on_ko(self, us, src, dst, t)
		if trait_on(src.side, "pit") and src.hp > 0:
			src.atk += 1
			log.append({"t": t, "kind": "pit", "to": src.uid})
		if str(src.get("pt", "")) == "pt_mosh_floor" and src.hp > 0:
			src.atk += 2
			log.append({"t": t, "kind": "pit", "to": src.uid})
			log.append({"t": t, "kind": "patch", "to": src.uid, "name": "Mosh Floor"})
		if str(src.get("pt", "")) == "pt_crowd_surf" and src.hp > 0 and kind != "surf":
			var others: Array = []
			for f in us:
				if f.side == dst.side and f.hp > 0 and not is_flower(f.sp):
					others.append(f)
			if not others.is_empty():
				log.append({"t": t, "kind": "patch", "to": src.uid, "name": "Crowd Surf"})
				_hit(us, src, others[rng.randi_range(0, others.size() - 1)], maxi(1, int(src.atk) / 2), t, "surf")
	if kind == "hit" and src.hp > 0:
		for y in ROWS:
			if tile(Vector2i(src.pos.x, y)) == "hedge":
				src.hp -= 1
				log.append({"t": t, "kind": "thorns", "from": dst.uid, "to": src.uid, "amt": 1, "hp": maxi(src.hp, 0)})
				if src.hp <= 0:
					_die(us, src, t)
					return
				break
	if kind == "hit" and str(dst.get("pt", "")) == "pt_spike_pit" and src.hp > 0 and dst.hp > 0:
		src.hp -= 2
		log.append({"t": t, "kind": "thorns", "from": dst.uid, "to": src.uid, "amt": 2, "hp": maxi(src.hp, 0)})
		if src.hp <= 0:
			_die(us, src, t)
			return
	if kind == "hit" and "thorns" in dst.abs and src.hp > 0:
		src.hp -= 1
		log.append({"t": t, "kind": "thorns", "from": dst.uid, "to": src.uid, "amt": 1, "hp": maxi(src.hp, 0)})
		if src.hp <= 0:
			_die(us, src, t)

func _die(us: Array, u: Dictionary, t: int) -> void:
	if u.dead:
		return
	if DEEP_CUTS and DC.on_fall(self, us, u, t):
		return   # Heartroot: it got back up
	u.dead = true
	log.append({"t": t, "kind": "die", "to": u.uid})
	for o in us:
		if o.side != u.side or o.hp <= 0:
			continue
		if "diva" in o.abs:
			o.atk += ROSE_DIVA
		if "martyr" in u.abs and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
			var by_grave := false
			for q in around(u.pos):
				if side[u.side].graves.has(q):
					by_grave = true
			var hl := 6 if by_grave else 3
			o.hp = mini(o.hp + hl, o.max_hp + hl)
			o.atk += 1
			log.append({"t": t, "kind": "heal", "from": u.uid, "to": o.uid, "amt": hl, "hp": o.hp})
	if DEEP_CUTS:
		DC.after_fall(self, us, u, t)

func _ult(us: Array, me: Dictionary, t: int) -> void:
	log.append({"t": t, "kind": "ult", "from": me.uid, "name": me.ult})
	var foes: Array = []
	for u in us:
		if u.side != me.side and u.hp > 0 and not is_flower(u.sp):
			foes.append(u)
	if war():
		foes = _war_fronts(us, 1 - int(me.side))
	match UNIT[me.sp].ab:
		"snap":
			var tg0 := _target(us, me)
			if not tg0.is_empty():
				_hit(us, me, tg0, me.atk * 3, t, "ult_hit")
		"chill":
			# balance thread 15:14 (Nero: "Snowdrop looks broken"): the 2 nearest foes wait 2 ticks, not all of them 3
			var near: Array = foes.duplicate()
			near.sort_custom(func(a, b): return absi(a.pos.x - me.pos.x) * 10 + a.pos.y < absi(b.pos.x - me.pos.x) * 10 + b.pos.y)
			for f in near.slice(0, 2):
				if _giant_guard(f):
					continue
				f.cd += 2
				log.append({"t": t, "kind": "chill", "from": me.uid, "to": f.uid, "amt": 2})
		"sun":
			for o in us:
				if o.side == me.side and o.hp > 0:
					o.hp = mini(o.hp + 3, o.max_hp)
		"martyr":
			for o in us:
				if o.side == me.side and o.hp > 0:
					o.hp = mini(o.hp + 3, o.max_hp)
					log.append({"t": t, "kind": "heal", "from": me.uid, "to": o.uid, "amt": 3, "hp": o.hp})
		"slow":
			var front := 99
			for f in foes:
				front = mini(front, f.pos.y)
			for f in foes:
				if f.pos.y == front:
					_hit(us, me, f, me.atk, t, "ult_hit")
		"thorns":
			var tg := _target(us, me)
			if not tg.is_empty():
				_hit(us, me, tg, me.atk * 3, t, "ult_hit")
		"diva":
			var n := 0
			for f in foes.duplicate():
				if n >= 2:
					break
				var tg := _target(us, me)
				if tg.is_empty():
					break
				_hit(us, me, tg, me.atk * 2, t, "ult_hit")
				n += 1
		"taunt":
			for o in us:
				if o.side == me.side and o.hp > 0 and absi(o.pos.x - me.pos.x) + absi(o.pos.y - me.pos.y) == 1:
					o.shield += 4 + me.stage * 2
					log.append({"t": t, "kind": "shield", "from": me.uid, "to": o.uid, "amt": 4})
		"poison":
			for f in foes:
				f.poison += 3
				log.append({"t": t, "kind": "poison", "from": me.uid, "to": f.uid, "amt": 3})
		"digest":
			var weak: Dictionary = {}
			for f in foes:
				if f.hp * 2 <= f.max_hp and (weak.is_empty() or f.hp < weak.hp):
					weak = f
			if not weak.is_empty():
				_hit(us, me, weak, weak.hp, t, "ult_hit")
			else:
				var tg := _target(us, me)
				if not tg.is_empty():
					_hit(us, me, tg, me.atk * 2, t, "ult_hit")
		"fast":
			for f in foes:
				_hit(us, me, f, maxi(1, me.atk / 2), t, "ult_hit")
		"roots":
			var tg1 := _target(us, me)
			if not tg1.is_empty():
				_hit(us, me, tg1, me.atk * 2, t, "ult_hit")
				if tg1.hp > 0 and not _giant_guard(tg1):
					tg1.cd += 2
		"grudge":
			var tg2 := _target(us, me)
			if not tg2.is_empty():
				for f in foes.duplicate():
					if f.pos.x == tg2.pos.x and f.hp > 0:
						_hit(us, me, f, me.atk, t, "ult_hit")
		"huddle":
			for o in us:
				if o.side == me.side and o.hp > 0 and not is_flower(o.sp) and absi(o.pos.x - me.pos.x) + absi(o.pos.y - me.pos.y) <= 1:
					o.hp = mini(o.hp + 3, o.max_hp)
					log.append({"t": t, "kind": "heal", "from": me.uid, "to": o.uid, "amt": 3, "hp": o.hp})
		"bind":
			for f in foes:
				if f.pos.x == me.pos.x:
					f.charge = 0
					f.bound = true
					log.append({"t": t, "kind": "bind", "from": me.uid, "to": f.uid})
	if DEEP_CUTS and str(me.sp) in ["bellflower", "mandrake"]:
		DC.ult(self, us, me, t)

## Rot Patch: poison for a plant of side s standing in a rotted column.
func _rot_poison(s: int, p: Vector2i) -> int:
	var rot: Dictionary = side[s].get("rot", {})
	if rot.is_empty() or is_flower(str(at(s, p).sp)):
		return 0
	for q in rot.keys():
		if absi(int(q.x) - p.x) <= 1 and side[s].weeds.has(q):
			return ROT_POISON
	return 0

## Run the fight to the end and settle the round. Fills `log`.
## Stage Invasion (card rework 22 Dec): the rival's biggest fighter (most health + 3 x attack); (-1, -1) if none.
func _invade_target(s: int) -> Vector2i:
	var best := Vector2i(-1, -1)
	var bv := -1.0
	for q in plants(1 - s):
		var f: Dictionary = at(1 - s, q)
		if is_flower(f.sp) or f.get("hl", false) or f.get("dormant", false):
			continue
		var st := stats(1 - s, q)
		var v := float(st.hp + st.atk * 3)
		if v > bv:
			bv = v
			best = q
	return best

func fight() -> void:
	if SHOWDOWN:
		_fight_lanes()
		return
	phase = "fight"
	log.clear()
	var us: Array = []
	for s in 2:
		for p in plants(s):
			var c: Dictionary = at(s, p)
			if c.get("dormant", false):
				continue   # Thousand-Year Seed sleeps
			var st := stats(s, p)
			us.append({"uid": c.uid, "side": s, "pos": p, "sp": c.sp, "sp2": c.sp2, "stage": c.stage, "hp": st.hp, "max_hp": st.hp,
				"atk": st.atk, "spd": st.spd, "cd": st.spd + (p.x % 2) + int(c.get("frost", 0)) + (3 if int(c.get("rotm", 0)) > 0 else 0) + (2 if weather == "fog" else 0), "venom": st.venom + (1 if trait_on(s, "grim") else 0) + (2 if _venom_well_near(s, p) else 0), "abs": st.abs, "charge": maxi(maxi(int(c.charge0), ENCORE_START if patch_at(s, p) == "pt_encore" else 0), BALLAD_START if st.get("ballad", false) else 0),
				"charge_k": st.charge_k, "ward": st.ward, "warded": false, "shield": 0, "poison": int(c.get("blight", 0)) + _rot_poison(s, p) + int(c.get("rotm", 0)), "dead": false,
				"ult": st.ult, "bonus": 0, "bark": c.get("bark", false), "dive": c.get("dive", false), "grudge": 0, "bound": bool(c.get("spored", false)), "pt": patch_at(s, p), "vwell": _venom_well_near(s, p)})
	if not puzzle.is_empty():
		_puzzle_fight_start(us)
	start_units = us.duplicate(true)
	for s in 2:
		var bl: Array = []
		for u in us:
			if u.side == s:
				bl.append("%s%s s%d @%d,%d hp%d atk%d" % [u.sp, ("+" + str(u.sp2)) if str(u.sp2) != "" else "", u.stage, u.pos.x, u.pos.y, u.hp, u.atk])
		rec.append("  board %s: %s" % [["you", "rival"][s], ", ".join(bl) if not bl.is_empty() else "(empty)"])
	# Nero 14:33: a frozen plant looked "targetless"; say so in the log, so the screen can show the ice
	for u in us:
		var fz: int = int(at(u.side, u.pos).get("frost", 0))
		if fz > 0:
			log.append({"t": 0, "kind": "chill", "from": -1, "to": u.uid, "amt": fz})
	# PATCHES: say which patches are working this fight, and Creeping Rot poisons the column across
	for u in us:
		if str(u.get("pt", "")) != "" and not is_flower(u.sp):
			log.append({"t": 0, "kind": "patch", "to": u.uid, "name": PATCH_CARDS[u.pt].name})
	if PATCHES:
		for s in 2:
			for q in side[s].get("patches", {}).keys():
				if side[s].patches[q] == "pt_creeping_rot":
					for f in us:
						if f.side != s and absi(int(f.pos.x) - q.x) <= 1 and not is_flower(f.sp):
							f.poison += 3
							log.append({"t": 0, "kind": "poison", "from": -1, "to": f.uid, "amt": 3})
	if EXPANSION:
		for u in us:
			var xc: Dictionary = at(u.side, u.pos)
			if xc.get("finale", false):
				log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "MATCH POINT x2", "col": "#ffd36b"})
			elif int(xc.get("xatk", 0)) >= 3:
				log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "FACE-OFF +%d" % int(xc.xatk), "col": "#ff7a4a"})
		_xp_fight_start(us)
	if DEEP_CUTS:
		DC.fight_start(self, us)
	# Stage Dive: the diver slams the rival plant across from it (front-most in its column) as the fight starts
	for u in us:
		if u.dive and u.hp > 0:
			var tgd: Dictionary = {}
			for f in us:
				if f.side != u.side and f.hp > 0 and not is_flower(f.sp) and f.pos.x == u.pos.x and (tgd.is_empty() or f.pos.y < tgd.pos.y):
					tgd = f
			if tgd.is_empty():
				tgd = _target(us, u)
			if not tgd.is_empty():
				_hit(us, u, tgd, int(u.atk), 0, "dive")
	var t := 0
	var wr := war()
	skull_hit = [0, 0]
	while t < MAX_TICKS:
		t += 1
		var alive := [0, 0]
		for u in us:
			if u.hp > 0 and not is_flower(u.sp) and (not wr or role(str(u.sp)) != "supporter"):
				alive[u.side] += 1
		if alive[0] == 0 or alive[1] == 0:
			break
		# fairness (balance thread): the sides take turns acting first in a tick
		var order: Array = us.duplicate()
		if t % 2 == 0:
			order.reverse()
		for u in order:
			if u.hp <= 0:
				continue
			if not is_flower(u.sp) and u.hp < u.max_hp:
				var heal := 0
				if weather == "rain" and t % 4 == 0:
					heal += 1
				if t % 3 == 0:
					for q in around(u.pos):
						if tile(q) == "pond":
							heal += 1
							break
				if heal > 0:
					u.hp = mini(u.hp + heal, u.max_hp)
					log.append({"t": t, "kind": "heal", "from": u.uid, "to": u.uid, "amt": heal, "hp": u.hp})
			if u.poison > 0 and u.get("king", false):
				u.poison = 0   # King of the Pit shrugs off poison
			if u.poison > 0 and not is_flower(u.sp):
				u.poison -= 1
				u.hp -= 1
				log.append({"t": t, "kind": "poisoned", "to": u.uid, "amt": 1, "hp": maxi(u.hp, 0)})
				if u.hp <= 0:
					_die(us, u, t)
					continue
			if u.spd <= 0:
				continue
			u.cd -= 1
			if u.cd > 0:
				continue
			u.cd = u.spd
			if wr:
				var ro := role(str(u.sp))
				if ro == "supporter":
					# Sunflower: heals the most hurt plant of its column by 2
					var low: Dictionary = {}
					for o in us:
						if o.side == u.side and o.hp > 0 and not is_flower(o.sp) and o.pos.x == u.pos.x and o.hp < o.max_hp \
								and (low.is_empty() or o.max_hp - o.hp > low.max_hp - low.hp):
							low = o
					if not low.is_empty():
						low.hp = mini(int(low.hp) + 2, int(low.max_hp))
						log.append({"t": t, "kind": "heal", "from": u.uid, "to": low.uid, "amt": 2, "hp": low.hp})
					continue
				if ro == "wrestler" and _war_front(us, u.side, int(u.pos.x)) != u:
					continue   # a reserve waits behind the plant in front of it
			if u.charge >= CHARGE_MAX:
				u.charge = 0
				_ult(us, u, t)
				continue
			var tg := _war_target(us, u) if wr else _target(us, u)
			if tg.is_empty():
				if wr:
					_breach(u, t)
				continue
			var dmg: int = u.atk + u.bonus
			_hit(us, u, tg, dmg, t)
			if POSITIONS and reach(str(u.sp)) == "pierce" and u.hp > 0:
				for v in us:
					if v.side == tg.side and v.hp > 0 and not is_flower(v.sp) and v.pos == tg.pos + Vector2i(0, 1):
						_hit(us, u, v, maxi(1, (dmg + 1) / 2), t, "pierce")
						break
			if not u.get("bound", false):
				u.charge += (37 if weather == "eclipse" else 25) * u.charge_k
			if "bind" in u.abs and tg.hp > 0 and not tg.bound:
				tg.bound = true
				log.append({"t": t, "kind": "bind", "from": u.uid, "to": tg.uid})
			if "slow" in u.abs:
				u.bonus = mini(u.bonus + 1, 5)
			if "poison" in u.abs and tg.hp > 0:
				tg.poison += 3 + u.venom
			elif u.venom > 0 and tg.hp > 0:
				tg.poison += u.venom
			if "snap" in u.abs and tg.hp > 0 and tg.hp * 2 <= tg.max_hp:
				_hit(us, u, tg, dmg, t, "snap")
			if _giant_guard(tg) and int(tg.poison) > 2:
				tg.poison = 2
			if ("chill" in u.abs or u.get("vwell", false)) and tg.hp > 0 and not _giant_guard(tg):
				tg.cd += 1
				log.append({"t": t, "kind": "chill", "from": u.uid, "to": tg.uid, "amt": 1})
			if "sun" in u.abs:
				var low: Dictionary = {}
				for o in us:
					if o.side == u.side and o.hp > 0 and not is_flower(o.sp) and o.hp < o.max_hp and (low.is_empty() or o.max_hp - o.hp > low.max_hp - low.hp):
						low = o
				if not low.is_empty():
					low.hp += 1
			if "digest" in u.abs and u.hp < u.max_hp:
				u.hp += 1
				log.append({"t": t, "kind": "heal", "from": u.uid, "to": u.uid, "amt": 1, "hp": u.hp})
	if wr:
		# OVERRUN: the side still standing hits the rival Skulled One once with every attacker
		var alive2 := [0, 0]
		for u in us:
			if u.hp > 0 and not is_flower(u.sp) and role(str(u.sp)) != "supporter":
				alive2[u.side] += 1
		for s in 2:
			if alive2[s] > 0 and alive2[1 - s] == 0:
				t += 1
				for u in us:
					if u.side == s and u.hp > 0 and not is_flower(u.sp) and role(str(u.sp)) != "supporter":
						_breach(u, t, "overrun")
	_settle(us, t)

## GARDEN WAR: the front-most standing wrestler or shooter of side s in column x ({} when none).
func _war_front(us: Array, s: int, x: int) -> Dictionary:
	var best: Dictionary = {}
	for f in us:
		if f.side == s and f.hp > 0 and not is_flower(f.sp) and int(f.pos.x) == x and role(str(f.sp)) != "supporter":
			if best.is_empty() or int(f.pos.y) < int(best.pos.y):
				best = f
	return best

## GARDEN WAR: the live column fronts of side s.
func _war_fronts(us: Array, s: int) -> Array:
	var fr: Array = []
	for x in COLS:
		var f := _war_front(us, s, x)
		if not f.is_empty():
			fr.append(f)
	return fr

## GARDEN WAR target: a wrestler hits the rival front of its own column (a taunt next door pulls it);
## a shooter hits the weakest rival column front, nearest columns first. {} = nothing there: breach.
func _war_target(us: Array, me: Dictionary) -> Dictionary:
	var fronts: Array = []
	for x in COLS:
		var f := _war_front(us, 1 - int(me.side), x)
		if not f.is_empty():
			fronts.append(f)
	if fronts.is_empty():
		return {}
	if role(str(me.sp)) == "wrestler":
		for f in fronts:
			if "taunt" in f.abs and absi(int(f.pos.x) - int(me.pos.x)) == 1:
				return f
		for f in fronts:
			if int(f.pos.x) == int(me.pos.x):
				return f
		return {}
	var best: Dictionary = {}
	var bk := 1 << 30
	for f in fronts:
		var k: int = int(f.hp) * 10 + absi(int(f.pos.x) - int(me.pos.x)) * 40
		if k < bk:
			bk = k
			best = f
	return best

## GARDEN WAR: u's attack lands on the rival Skulled One.
func _breach(u: Dictionary, t: int, kind := "breach") -> void:
	# one breach per plant per fight: it climbs the fence, lands one blow, and is thrown back
	if bool(u.get("breached", false)):
		return
	u["breached"] = true
	var dmg: int = maxi(0, int(u.atk) + int(u.get("bonus", 0)))
	if dmg <= 0:
		return
	var o: int = 1 - int(u.side)
	skull_hit[o] += dmg
	log.append({"t": t, "kind": kind, "from": u.uid, "side": o, "amt": dmg})

func _settle(us: Array, ticks: int) -> void:
	var hp := [0, 0]
	var fighters := [0, 0]
	for u in us:
		# logs thread 15:28: immortal flowers no longer count toward "health left" (the timeout tiebreak)
		if u.hp > 0 and not is_flower(u.sp):
			hp[u.side] += u.hp
			fighters[u.side] += 1
	var w := 2
	if fighters[0] > 0 and fighters[1] == 0:
		w = 0
	elif fighters[1] > 0 and fighters[0] == 0:
		w = 1
	elif fighters[0] > 0 and fighters[1] > 0:
		w = 0 if hp[0] > hp[1] else (1 if hp[1] > hp[0] else 2)
	var wr := war()
	if wr:
		for s in 2:
			skull[s] = maxi(0, int(skull[s]) - int(skull_hit[s]))
		# the round goes to whoever hurt the other Skulled One more (ties: as before)
		if skull_hit[1] > skull_hit[0]:
			w = 0
		elif skull_hit[0] > skull_hit[1]:
			w = 1
	# The dead leave the plot; survivors grow, Gods count their fights.
	var grew: Array = []
	gone = []
	var gods := [0, 0]
	for u in us:
		var c: Dictionary = at(u.side, u.pos)
		if wr and not is_flower(c.sp):
			if u.hp <= 0:
				# GARDEN WAR: a first defeat leaves a scar; the second one sends it away
				# Overgrowth's Deep Roots: its plants take two scars before they leave
				if int(c.get("downs", 0)) < (2 if arch_of(u.side) == "doom" else 1):
					c["downs"] = int(c.get("downs", 0)) + 1
					continue
				# Nero 18:36: no graves in the war (too Plants vs Zombies): it respawns and walks off, sulking
				gone.append({"side": u.side, "pos": u.pos, "sp": c.sp, "sp2": c.sp2, "uid": c.uid})
				put(u.side, u.pos, {})
				continue
			if SURVIVOR_CLIMB and not c.get("hl", false) and int(c.stage) < 5:
				var wc := _climb(c, true)
				if wc != "":
					grew.append(c.uid)
			if c.stage == 5 and on_altar(u.side, u.pos) and u.hp * 4 >= u.max_hp * 3:
				c.god_fights = int(c.god_fights) + 1
				gods[u.side] = maxi(gods[u.side], c.god_fights)
			continue
		if STICKY and not is_flower(c.sp):
			# knocked out: it stays, hurt pride and all, and doesn't grow this round
			if u.hp > 0 and patch_reach(u.side, u.pos, "pt_root_bed") and not c.get("hl", false):
				_cs = u.side
				_climb(c, true)
			if u.hp > 0 and u.side == w:
				var cap2 := 1 if c.get("hl", false) else 2
				if c.stage < cap2:
					c.stage = mini(c.stage + (2 if tile(u.pos) == "compost" else 1), cap2)
					grew.append(c.uid)
			if c.stage == 5 and on_altar(u.side, u.pos) and u.hp > 0:
				c.god_fights = int(c.god_fights) + 1
				gods[u.side] = maxi(gods[u.side], c.god_fights)
			continue
		if u.hp <= 0 and patch_reach(u.side, u.pos, "pt_deep_roots") and not is_flower(c.sp):
			c.stage = 0
			c.pts = 0
			c.god_fights = 0
			continue
		if u.hp <= 0:
			if c.stage >= 1 and trait_on(u.side, "doom") and not is_flower(c.sp):
				c.stage = 0
				c.pts = 0
				c.god_fights = 0
				continue
			put(u.side, u.pos, {})
			if GRAVES:
				side[u.side].graves[u.pos] = str(c.sp)   # Deep Cuts' Reunion Tour reads who fell here
			continue
		var cap := 1 if c.get("hl", false) else 2
		if c.stage < cap:
			c.stage = mini(c.stage + (2 if tile(u.pos) == "compost" else 1), cap)
			grew.append(c.uid)
		if patch_reach(u.side, u.pos, "pt_root_bed") and not c.get("hl", false):
			_cs = u.side
			if _climb(c, true) != "":
				grew.append(c.uid)
		# Nero 15:25 "flowers can Overgod easy": flowers never die, so only a fighting God counts
		# balance thread 16:44: a fight only counts if the God ends it at 75% health or more
		if c.stage == 5 and on_altar(u.side, u.pos) and not is_flower(c.sp) and u.hp * 4 >= u.max_hp * 3:
			c.god_fights = int(c.god_fights) + 1
			gods[u.side] = maxi(gods[u.side], c.god_fights)
	if w < 2:
		score[w] += 1
		if STICKY:
			side[w]["gcred"] = int(side[w].get("gcred", 0)) + 1
	underdog = (1 - w) if (w < 2 and COMEBACK) else -1
	last_round = {"winner": w, "ticks": ticks, "grew": grew, "hp": hp, "skull_hit": skull_hit.duplicate(), "skull": skull.duplicate(), "gone": gone.duplicate(true)}
	_giant_room(0)
	_giant_room(1)
	var dead := [0, 0]
	for u in us:
		if u.hp <= 0 and not is_flower(u.sp):
			dead[u.side] += 1
	rec.append("  FIGHT %s | fighters left you %d rival %d | health left you %d rival %d | lost you %d rival %d | %d ticks" % [
		["you won", "rival won", "draw"][w], fighters[0], fighters[1], hp[0], hp[1], dead[0], dead[1], ticks])
	if not puzzle.is_empty():
		_puzzle_fight_end(us, fighters)
	for s in 2:
		if gods[s] >= (3 if FIRST_TO_5 else GOD_HOLD) and overgod < 0:
			overgod = s
	if overgod >= 0:
		winner = overgod
		phase = "over"
		if not puzzle.is_empty() and overgod == 0:
			pz_facts["overgod_round"] = mini(int(pz_facts.get("overgod_round", 99)), round_i + 1)
		return
	round_i += 1
	if not puzzle.is_empty():
		# puzzles: separate fights over one board, no best-of; it ends after its rounds
		if round_i >= int(puzzle.get("rounds", 1)):
			winner = 0 if score[0] > score[1] else (1 if score[1] > score[0] else (0 if w == 0 else (1 if w == 1 else 2)))
			phase = "over"
			return
		_start_round()
		return
	if war():
		if int(skull[0]) <= 0 or int(skull[1]) <= 0 or round_i >= rounds():
			winner = 0 if skull[0] > skull[1] else (1 if skull[1] > skull[0] else (0 if score[0] > score[1] else (1 if score[1] > score[0] else 2)))
			phase = "over"
			return
		_start_round()
		return
	if score[0] >= to_win() or score[1] >= to_win() or round_i >= rounds():
		winner = 0 if score[0] > score[1] else (1 if score[1] > score[0] else 2)
		phase = "over"
		return
	_start_round()

## SHOWDOWN lane clash, as the grey-box fights it: each column is a lane. Each side's fighters line
## up front row first; the two front fighters trade blows in exchanges (both at once, or the one that
## strikes first, then the other if it still stands), thorns hurt whoever hits, a fighter at 0 health
## falls and the next steps up. After every exchange a surviving Fern gets +1 attack and a Pitcher heals 1.
## A Requiem Orchid keeps the first of its lane's fighters to fall up with 1 health. At most
## SD_EXCHANGES exchanges; a lane is won by the side with fighters left, or by more health left when
## both have. Circle Pit and Rot Bloom change attack and health as the fight starts.
## Same log events as the classic fight (hit, thorns, die, ward, heal, poisoned, plus "grow" for the
## Fern), every lane at once: exchange k at tick 2k (a first strike at 2k-1).
## last_round.lanes = 5 ints (0 you, 1 rival, 2 draw or empty). More lanes win the match; a God on
## the Altar that survives its lane raises its Overgod and wins outright.
func _fight_lanes() -> void:
	phase = "fight"
	log.clear()
	var us: Array = []
	for s in 2:
		for p in plants(s):
			var c: Dictionary = at(s, p)
			var st := stats(s, p)
			if bool(side[s].get("circle", false)) and not is_flower(c.sp):
				st.atk = int(st.atk) * 2 if int(c.scars) > 0 else int(st.atk) + 1
			us.append({"uid": c.uid, "side": s, "pos": p, "sp": c.sp, "sp2": c.sp2, "stage": c.stage, "hp": st.hp, "max_hp": st.hp,
				"atk": st.atk, "spd": st.spd, "cd": st.spd, "venom": 0, "abs": st.abs, "charge": 0, "charge_k": 1, "ward": st.ward,
				"warded": false, "shield": 0, "poison": int(c.get("spore", 0)), "dead": false, "ult": "", "bonus": 0,
				"twice": str(st.fx) == "twice", "th": int(st.th), "fx": str(st.fx), "scar": int(c.scars) > 0,
				"god": int(c.stage) == 5 and on_altar(s, p) and not is_flower(c.sp)})
	start_units = us.duplicate(true)
	for s in 2:
		var bl: Array = []
		for u in us:
			if u.side == s:
				bl.append("%s%s s%d @%d,%d hp%d atk%d" % [u.sp, ("+" + str(u.sp2)) if str(u.sp2) != "" else "", u.stage, u.pos.x, u.pos.y, u.hp, u.atk])
		rec.append("  board %s: %s" % [["you", "rival"][s], ", ".join(bl) if not bl.is_empty() else "(empty)"])
	# Rot Bloom: poisoned rival fighters lose half their health and half their attack; the others -1 attack
	for u in us:
		if not bool(side[1 - u.side].get("rot", false)) or is_flower(u.sp):
			continue
		if int(u.poison) > 0:
			var cut: int = int(u.hp) / 2
			u.atk = int(u.atk) / 2
			if cut > 0:
				u.hp -= cut
				log.append({"t": 0, "kind": "poisoned", "to": u.uid, "amt": cut, "hp": u.hp})
		else:
			u.atk = maxi(int(u.atk) - 1, 0)
	var ticks := 0
	var ex := 0
	var lines: Array = []
	var req: Array = []
	for x in COLS:
		var two: Array = []
		var rq: Array = []
		for s in 2:
			var l: Array = []
			var r := false
			for y in ROWS:
				for u in us:
					if u.side == s and u.pos == Vector2i(x, y):
						if not is_flower(u.sp):
							l.append(u)
						elif UNIT[u.sp].ab == "ward":
							r = true
			two.append(l)
			rq.append(r)
		lines.append(two)
		req.append(rq)
	while ex < SD_EXCHANGES:
		var any := false
		for x in COLS:
			if not lines[x][0].is_empty() and not lines[x][1].is_empty():
				any = true
		if not any:
			break
		ex += 1
		var t := 2 * ex
		ticks = t
		for x in COLS:
			var A: Array = lines[x][0]
			var Bq: Array = lines[x][1]
			if A.is_empty() or Bq.is_empty():
				continue
			var a: Dictionary = A[0]
			var b: Dictionary = Bq[0]
			if a.fx == "first" and b.fx != "first":
				_sd_strike(a, b, t - 1)
				if b.hp > 0:
					_sd_strike(b, a, t)
			elif b.fx == "first" and a.fx != "first":
				_sd_strike(b, a, t - 1)
				if a.hp > 0:
					_sd_strike(a, b, t)
			else:
				_sd_strike(a, b, t)
				_sd_strike(b, a, t)
			for k in 2:
				var X: Array = lines[x][k]
				var f: Dictionary = X[0]
				if f.hp <= 0:
					if req[x][k]:
						req[x][k] = false
						f.hp = 1
						f.warded = true
						log.append({"t": t, "kind": "ward", "to": f.uid, "hp": 1})
					else:
						f.dead = true
						X.pop_front()
						log.append({"t": t, "kind": "die", "to": f.uid})
				elif f.fx == "grow":
					f.atk += 1
					log.append({"t": t, "kind": "grow", "to": f.uid, "amt": 1})
				elif f.fx == "heal":
					f.hp += 1
					log.append({"t": t, "kind": "heal", "from": f.uid, "to": f.uid, "amt": 1, "hp": f.hp})
	_settle_lanes(us, ticks)

## SHOWDOWN: x strikes y once (twice for a Dandelion); y's thorns hurt x for every hit.
func _sd_strike(x: Dictionary, y: Dictionary, t: int) -> void:
	for k in (2 if x.twice else 1):
		y.hp -= int(x.atk)
		if int(x.atk) > 0:
			log.append({"t": t, "kind": "hit", "from": x.uid, "to": y.uid, "amt": int(x.atk), "hp": maxi(int(y.hp), 0)})
		if int(y.th) > 0:
			x.hp -= int(y.th)
			log.append({"t": t, "kind": "thorns", "from": y.uid, "to": x.uid, "amt": int(y.th), "hp": maxi(int(x.hp), 0)})

func _settle_lanes(us: Array, ticks: int) -> void:
	var lanes: Array = []
	var hp := [0, 0]
	var gods := [false, false]
	for x in COLS:
		var n := [0, 0]
		var h := [0, 0]
		for u in us:
			if u.pos.x != x or is_flower(u.sp):
				continue
			if u.hp > 0:
				n[u.side] += 1
				h[u.side] += int(u.hp)
				hp[u.side] += int(u.hp)
				if u.god:
					gods[u.side] = true
		var w := 2
		if n[0] > 0 and n[1] == 0:
			w = 0
		elif n[1] > 0 and n[0] == 0:
			w = 1
		elif n[0] > 0 and n[1] > 0:
			w = 0 if h[0] > h[1] else (1 if h[1] > h[0] else 2)
		lanes.append(w)
	var won := [lanes.count(0), lanes.count(1)]
	score = won.duplicate()
	for u in us:
		if u.hp <= 0:
			put(u.side, u.pos, {})
			if GRAVES:
				side[u.side].graves[u.pos] = true
	var mw := 2
	if gods[0] != gods[1]:
		overgod = 0 if gods[0] else 1
		mw = overgod
	elif won[0] >= to_win() or won[0] > won[1]:
		mw = 0
	elif won[1] >= to_win() or won[1] > won[0]:
		mw = 1
	else:
		mw = 0 if hp[0] > hp[1] else (1 if hp[1] > hp[0] else 2)
	last_round = {"winner": mw, "ticks": ticks, "grew": [], "hp": hp, "lanes": lanes}
	rec.append("  SHOWDOWN %s | lanes %s | you %d rival %d | health left you %d rival %d | %d ticks%s" % [
		["you won", "rival won", "draw"][mw], str(lanes), won[0], won[1], hp[0], hp[1], ticks, (" | OVERGOD " + ["you", "rival"][overgod]) if overgod >= 0 else ""])
	winner = mw
	phase = "over"

## The whole match as plain text, for Nero to paste into the thread (Nero 14:57).
## Nero 20 Dec "Also add a resign option": side s gives up; the other side takes the match.
func resign(s: int) -> void:
	if phase == "over":
		return
	winner = 1 - s
	phase = "over"
	rec.append("RESIGN %s at round %d (score you %d rival %d)" % [["you", "rival"][s], round_i + 1, score[0], score[1]])

func match_log(version := "") -> String:
	var out: PackedStringArray = ["Contrary Garden %s match log" % version]
	out.append_array(rec)
	if phase == "over":
		out.append("RESULT %s | score you %d rival %d%s" % [["you won", "rival won", "draw"][clampi(winner, 0, 2)], score[0], score[1],
			(" | Overgod: %s" % ["you", "rival"][overgod]) if overgod >= 0 else ""])
	return "\n".join(out)

## Forecast (Nero 14:59): what happens if the fight started now. A copy of the match lets the rival
## make its plays, then fights; nothing in the real match changes.
# ------------------------------------------------------------------ story puzzles
## Story thread 15 Dec (story/puzzle-hooks.md in project files): a fixed board for both sides, a fixed
## hand per round (plus the band leader), fixed water, a scripted rival, the Altar back-middle and an
## optional fixed Spotlight (tiles are shared by both gardens), clear weather, a fixed seed.
## puzzle_facts() gives the star checks their numbers.
var puzzle := {}
var pz_facts := {}

func setup_puzzle(pzd: Dictionary, rival_id := "grimgor") -> void:
	puzzle = pzd.duplicate(true)
	skull = [SKULL_HP, SKULL_HP]
	skull_hit = [0, 0]
	seed_code = int(pzd.get("seed", 1))
	rng.seed = seed_code
	rival = rival_id
	turn = 0
	side = [_new_side([]), _new_side([])]
	round_i = 0
	underdog = -1
	score = [0, 0]
	phase = "plant"
	winner = -1
	overgod = -1
	var ld := str(pzd.get("leader", ""))
	if ld.begins_with("ld_"):
		player_arch = ld.substr(3)
	tiles.clear()
	tiles[Vector2i(COLS / 2, ROWS - 1)] = "altar"
	var spq = pzd.get("spotlight", null)
	if spq is Array and spq.size() == 2:
		tiles[Vector2i(int(spq[0]), int(spq[1]))] = "spotlight"
	for s in 2:
		for u in pzd.get(["you", "foe"][s], []):
			var c := _new_plant(str(u.sp))
			c.stage = clampi(int(u.get("st", 0)), 0, 5)
			put(s, Vector2i(int(u.at[0]), int(u.at[1])), c)
		_giant_room(s)
	pz_facts = {"water_left": 0, "foe_left": 0, "kills_max": 0, "cleared_round": 99, "foe_giants_killed": 0, "giant_kill_round": 99,
		"fused_kill": false, "fighters": 0, "ults_first": 0, "spot_alive": false, "stage_max": 0, "god_round": 99, "altar_alive": false,
		"poison_kills": 0, "foe_overgod": 0, "foe_stage_max": 0, "rounds_won": 0, "overgod_round": 99,
		"_kills": {}, "_spot": "", "_spot_dead": false, "_altar": "", "_altar_dead": false}
	rec = PackedStringArray()
	rec.append("MATCH PUZZLE you %s vs %s seed %d | rounds %d" % [player_arch, rival, seed_code, int(pzd.get("rounds", 1))])
	_start_round()

func _puzzle_round() -> void:
	weather = "clear"
	var wl: Array = puzzle.get("water", [4])
	side[0].water = int(wl[clampi(round_i, 0, wl.size() - 1)]) if not wl.is_empty() else 4
	side[1].water = 99
	side[0].bank = 0
	side[1].bank = 0
	var hands: Array = puzzle.get("hand", [])
	if round_i == 0 or not bool(puzzle.get("keep_hand", false)):
		side[0].hand = (hands[clampi(round_i, 0, hands.size() - 1)] as Array).duplicate() if not hands.is_empty() else []
	var ld := str(puzzle.get("leader", ""))
	if ld != "" and not (ld in side[0].hand):
		side[0].hand.push_front(ld)
	sort_hand(0)
	side[1].hand = []
	for s in 2:
		for p in plants(s):
			var c: Dictionary = at(s, p)
			c.boost_hp = 0
			c.charge0 = ANTHEM_KEEP if c.get("anthem", false) else 0   # Choir rework: Anthem lasts the match
			c.frost = 0
			for k2 in ["blight", "bark", "dive", "rm", "wall"]:
				c.erase(k2)
		side[s]["rplayed"] = []
		side[s]["combos_done"] = []
	phase = "plant"
	rec.append("ROUND %d puzzle | water you %d | hand you: %s" % [round_i + 1, side[0].water, ", ".join(side[0].hand)])

## The rival's scripted plays this round: on = [x, y], "tallest" (your tallest plant) or "auto".
func _puzzle_rival() -> void:
	var sc: Array = puzzle.get("script", [])
	if round_i >= sc.size():
		return
	for mv in sc[round_i]:
		var id := str(mv.get("card", ""))
		if id == "" or card(id).is_empty():
			continue
		side[1].water = 99
		side[1].hand.append(id)
		var i: int = side[1].hand.size() - 1
		var tg := targets(1, id)
		if tg.is_empty():
			side[1].hand.remove_at(i)
			continue
		var on = mv.get("on", "auto")
		var pick := Vector2i(-1, -1)
		if on is Array and on.size() == 2 and Vector2i(int(on[0]), int(on[1])) in tg:
			pick = Vector2i(int(on[0]), int(on[1]))
		elif str(on) == "tallest":
			var foe_side := 0 if str(card(id).get("target", "")).begins_with("foe") else 1
			var best := -1
			for q in tg:
				var c: Dictionary = at(foe_side, q)
				var st := int(c.get("stage", -1)) * 100 + int(c.get("pts", 0))
				if not c.is_empty() and st > best:
					best = st
					pick = q
		if pick.x < 0:
			var bv := -99999.0
			for q in tg:
				var v := _value(1, id, q)
				if v > bv:
					bv = v
					pick = q
		play(1, i, pick)

func _puzzle_fight_start(us: Array) -> void:
	var fc := int(puzzle.get("foe_charge", 0))
	var mine := 0
	for u in us:
		if u.side == 1 and fc > 0:
			u.charge = maxi(int(u.charge), CHARGE_MAX * fc / 100)
		if u.side == 0 and not is_flower(u.sp):
			mine += 1
			if int(u.stage) >= 5:
				pz_facts.god_round = mini(int(pz_facts.god_round), round_i + 1)
			if tile(u.pos) == "spotlight" and str(pz_facts._spot) == "":
				pz_facts._spot = str(u.uid)
			if on_altar(0, u.pos) and str(pz_facts._altar) == "":
				pz_facts._altar = str(u.uid)
	pz_facts.fighters = maxi(int(pz_facts.fighters), mine)

func _puzzle_fight_end(us: Array, fighters: Array) -> void:
	var by_uid := {}
	for u in start_units:
		by_uid[u.uid] = u
	var last_from := {}    # victim uid -> the last unit that hurt it (-1 = poison)
	var my_ults := 0
	var foe_ult := false
	for e in log:
		var k: String = str(e.kind)
		if k == "ult":
			var src: Dictionary = by_uid.get(e.get("from", -1), {})
			if not src.is_empty():
				if int(src.side) == 1:
					foe_ult = true
				elif not foe_ult:
					my_ults += 1
		elif k == "poisoned":
			last_from[e.to] = -1
		elif k in ["hit", "pierce", "thorns", "snap", "dive", "ult_hit", "splash", "burst"] and e.has("from") and e.has("to"):
			last_from[e.to] = e.from
		elif k == "die":
			var v: Dictionary = by_uid.get(e.to, {})
			if v.is_empty():
				continue
			var kid = last_from.get(e.to, null)
			if int(v.side) == 0:
				if str(v.uid) == str(pz_facts._spot):
					pz_facts._spot_dead = true
				if str(v.uid) == str(pz_facts._altar):
					pz_facts._altar_dead = true
				continue
			if kid == -1:
				pz_facts.poison_kills = int(pz_facts.poison_kills) + 1
			var kil: Dictionary = by_uid.get(kid, {}) if kid != null else {}
			if not kil.is_empty() and int(kil.side) == 0:
				pz_facts._kills[kil.uid] = int(pz_facts._kills.get(kil.uid, 0)) + 1
			if int(v.stage) >= 3:
				pz_facts.foe_giants_killed = int(pz_facts.foe_giants_killed) + 1
				pz_facts.giant_kill_round = mini(int(pz_facts.giant_kill_round), round_i + 1)
				if not kil.is_empty() and int(kil.side) == 0 and str(kil.get("sp2", "")) != "":
					pz_facts.fused_kill = true
	pz_facts.ults_first = maxi(int(pz_facts.ults_first), my_ults)
	if int(fighters[1]) == 0 and int(pz_facts.cleared_round) == 99:
		pz_facts.cleared_round = round_i + 1
	pz_facts.foe_left = int(fighters[1])

## The star facts at the end of a puzzle (all ints/bools).
func puzzle_facts() -> Dictionary:
	var out := {}
	for k in pz_facts:
		if not str(k).begins_with("_"):
			out[k] = pz_facts[k]
	var km := 0
	for uid in pz_facts.get("_kills", {}):
		km = maxi(km, int(pz_facts._kills[uid]))
	out.kills_max = km
	out.spot_alive = str(pz_facts.get("_spot", "")) != "" and not bool(pz_facts.get("_spot_dead", false))
	out.altar_alive = str(pz_facts.get("_altar", "")) != "" and not bool(pz_facts.get("_altar_dead", false))
	var sm := [0, 0]
	for s in 2:
		for p in plants(s):
			if not is_flower(str(at(s, p).sp)):
				sm[s] = maxi(sm[s], int(at(s, p).stage))
	out.stage_max = sm[0]
	out.foe_stage_max = sm[1]
	out.rounds_won = int(score[0])
	out.foe_overgod = 1 if overgod == 1 else 0
	return out

func forecast() -> Dictionary:
	var c = get_script().new()
	c.puzzle = puzzle
	c.pz_facts = pz_facts.duplicate(true)
	c.rng.seed = seed_code + round_i * 7919
	c.seed_code = seed_code
	c.rival = rival
	c.side = side.duplicate(true)
	c.round_i = round_i
	c.score = score.duplicate()
	c.skull = skull.duplicate()
	c.phase = "plant"
	c.winner = -1
	c.overgod = overgod
	c.next_uid = next_uid
	c.player_arch = player_arch
	c.rival_arch = rival_arch
	c.underdog = underdog
	c.tiles = tiles.duplicate()
	c.weather = weather
	c.level = level
	if rival_last():
		c.bot_plan(1)
	c.fight()
	var lr: Dictionary = c.last_round
	var fighters := [0, 0]
	var lost := [0, 0]
	for u in c.start_units:
		if is_flower(u.sp):
			continue
		var dead := false
		for e in c.log:
			if e.kind == "die" and e.to == u.uid:
				dead = true
				break
		if dead:
			lost[u.side] += 1
		else:
			fighters[u.side] += 1
	return {"winner": int(lr.winner), "hp": lr.hp, "left": fighters, "lost": lost, "overgod": c.overgod}
