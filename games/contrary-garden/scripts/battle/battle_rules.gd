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

const COLS := 5
const ROWS := 3
const ROUNDS := 5
const TO_WIN := 3
const HAND_START := 5
const HAND_DRAW := 3
const HAND_MAX := 7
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
	"daisy": {"hp": 5, "atk": 1, "spd": 3, "cost": 1, "ab": "martyr", "ult": "Dawn Burst",
		"help": "When it dies, plants touching it heal 3 and get +1 attack.", "ult_help": "Heals every ally 3."},
	"fern": {"hp": 7, "atk": 2, "spd": 3, "cost": 2, "ab": "slow", "ult": "Frond Lash",
		"help": "+1 attack every time it attacks (up to +5).", "ult_help": "Hits the whole enemy front row."},
	"thistle": {"hp": 7, "atk": 2, "spd": 3, "cost": 2, "ab": "thorns", "ult": "Burr Charge",
		"help": "Whoever hits it takes 1 back.", "ult_help": "Hits its target for triple damage."},
	"rose": {"hp": 5, "atk": 2, "spd": 2, "cost": 2, "ab": "diva", "ult": "Encore Slash",
		"help": "+2 attack whenever an ally dies.", "ult_help": "Hits two enemies for double damage."},
	"moss": {"hp": 10, "atk": 2, "spd": 4, "cost": 2, "ab": "taunt", "ult": "Overgrowth",
		"help": "Enemies in its column and the two beside it must hit the moss first.", "ult_help": "Shields every plant touching it for 4."},
	"nightshade": {"hp": 6, "atk": 3, "spd": 3, "cost": 2, "ab": "poison", "ult": "Nightfall",
		"help": "Its hits poison (1 a tick for 3 ticks). +2 attack with nobody touching it.", "ult_help": "Poisons every enemy for 3."},
	"pitcher": {"hp": 10, "atk": 2, "spd": 3, "cost": 2, "ab": "digest", "ult": "Swallow",
		"help": "Heals 1 every time it hits.", "ult_help": "Swallows the weakest enemy below half health."},
	"dandelion": {"hp": 3, "atk": 1, "spd": 1, "cost": 1, "ab": "fast", "ult": "Seed Storm",
		"help": "Acts every tick.", "ult_help": "Hits every enemy for 1."},
	"flytrap": {"hp": 4, "atk": 2, "spd": 3, "cost": 2, "ab": "snap", "ult": "Masked Feast",
		"help": "Bites a second time when its target is below half health.", "ult_help": "Bites its target for triple damage."},
	"snowdrop": {"hp": 3, "atk": 1, "spd": 2, "cost": 1, "ab": "chill", "ult": "Frostbite",
		"help": "Its hits slow the target by 1 tick.", "ult_help": "The 2 nearest enemies wait 2 ticks."},
	"cactus": {"hp": 8, "atk": 1, "spd": 4, "cost": 2, "ab": "taunt", "ult": "Needle Wall",
		"help": "Enemies in its column and the two beside it must hit it first; whoever hits it takes 1 back.", "ult_help": "Shields every plant touching it for 4."},
	"sunflower": {"hp": 9, "atk": 2, "spd": 3, "cost": 2, "ab": "sun", "ult": "Solar Flare",
		"help": "Each time it attacks, the most hurt ally heals 1.", "ult_help": "Heals every ally 3."},
	"amp_lily": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "amp", "help": "Never dies. Plants touching it get +1 attack."},
	"riot_poppy": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "riot", "help": "Never dies. Plants touching it get +2 attack and -2 health."},
	"hush_tulip": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "hush", "help": "Never dies. Plants touching it get +3 health."},
	"ballad_iris": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "ballad", "help": "Plants touching it charge their ultimate twice as fast."},
	"requiem_orchid": {"hp": 3, "atk": 0, "spd": 0, "cost": 1, "ab": "ward", "help": "Plants touching it survive their first deadly hit with 1 health."},
}

const SPELLS := {
	"overgrow": {"name": "Overgrow", "cost": 2, "target": "plant",
		"text": "A plant grows one stage. On a Final or bigger plant it counts as a merge."},
	"ripen": {"name": "Long Ripening", "cost": 3, "target": "giant",
		"text": "A Final or bigger plant counts two merges at once. The road to a God."},
	"baptise": {"name": "Baptise", "cost": 1, "target": "plant",
		"text": "This round: +4 health here and +2 on each plant touching it."},
	"mosh": {"name": "Mosh", "cost": 1, "target": "plant",
		"text": "A plant takes a scar: +2 attack for the rest of the match."},
	"fuse": {"name": "Fuse", "cost": 2, "target": "plant",
		"text": "A plant fuses with a plant of another kind touching it. Nothing touching? It pulls one from your deck. Both skills, both bodies."},
	"anthem": {"name": "Anthem", "cost": 1, "target": "plant",
		"text": "A plant starts the fight with its ultimate half charged."},
	"seed_burst": {"name": "Seed Burst", "cost": 3, "target": "none",
		"text": "Two daisy seedlings pop up on empty squares of your garden."},
	"weeds": {"name": "Weeds", "cost": 1, "target": "foe_soil",
		"text": "Weeds choke an empty square in the rival's garden: nothing can be sown there for a round."},
	"frost": {"name": "Frost", "cost": 1, "target": "foe_plant",
		"text": "A rival plant starts the next fight frozen: it waits 4 ticks and loses its charge."},
	# Environment cards (Nero 11:32): the only way to touch a flower. A God of Destruction drops by.
	"reaper": {"name": "Reaper's Visit", "cost": 2, "target": "foe_flower", "env": true,
		"text": "A God of Destruction stops by for a chat and, very politely, takes one rival flower with them."},
	"black_hail": {"name": "Black Hail", "cost": 3, "target": "foe_flower", "env": true,
		"text": "A God of Destruction sneezes. Every rival flower in that column is gone."},
	"uproot": {"name": "Uproot", "cost": 3, "target": "foe_plant",
		"text": "Pull up a rival Seedling, or knock a Grown rival plant back to a Seedling. Final and bigger plants hold on."},
}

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
	for c in ARCHETYPES[id].deck:
		var sp: String = c.substr(4) if c.begins_with("sow_") else ""
		out.append("sow_" + SWAP[sp] if SWAP.has(sp) and not (sp in owned) else c)
	return out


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
## SHOWDOWN base stats (grey-box tuning, 14 Dec); applied in stats() only when SHOWDOWN.
const SHOWDOWN_UNIT := {"thistle": {"atk": 2, "hp": 4}, "dandelion": {"atk": 2, "hp": 2}, "moss": {"atk": 2, "hp": 8},
	"nightshade": {"atk": 3, "hp": 3}, "snowdrop": {"atk": 1, "hp": 3}, "daisy": {"atk": 1, "hp": 5}}
const SD_PATH := "res://scripts/battle/showdown_cards.gd"
## Targets of the showdown spells, as battle_rules understands them.
const SD_TARGET := {"crowning_night": "plant", "wall_of_death": "plant", "circle_pit": "none", "grand_chorus": "none",
	"harmony": "none", "deep_graft": "plant", "spore_cloud": "foe_plant", "rot_bloom": "none"}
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
		var txt := ("Support: %s" % u.help) if is_flower(sp) else ("%d health, %d attack. %s Ultimate %s: %s" % [u.hp, u.atk, u.help, u.ult, u.ult_help])
		return {"name": "Sow " + nm, "cost": u.cost, "target": "soil_or_twin", "species": sp,
			"text": txt + " Sow it on its twin to merge it up a stage."}
	if SPELLS.has(id):
		return SPELLS[id]
	var ns := sd_table("NEW_SPELLS")
	if ns.has(id) and ns[id] is Dictionary:
		var d: Dictionary = ns[id].duplicate()
		d["target"] = SD_TARGET.get(id, str(d.get("target", "none")))
		return d
	return {}

static func is_flower(sp: String) -> bool:
	return D.SPECIES.has(sp) and D.SPECIES[sp].kind == "flower"

static func cost(id: String) -> int:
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
const GRAVE_HELP := "A plant died here. Moss sown on a grave starts a stage up; a daisy dying beside a grave heals double."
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
## Rival difficulty (Nero 14:59, card A): 0 Easy (rival plays loosely, 1 less water), 1 Normal, 2 Hard (+1 water).
var level := 1
## SHOWDOWN: setup turn 1..SETUP_TURNS (0 outside the showdown).
var turn := 0

func setup(seed_value: int, rival_id := "grimgor", deck: Array = [], rival_deck: Array = [], headliner: Dictionary = {}) -> void:
	var starter := archetype_deck("epic")
	seed_code = seed_value
	rng.seed = seed_value
	rival = rival_id
	var d0: Array = deck if not deck.is_empty() else starter
	var d1: Array = rival_deck if not rival_deck.is_empty() else ARCHETYPES[RIVALS[rival_id].arch].deck
	var bands := ["", ""]
	turn = 0
	if SHOWDOWN:
		var dk := sd_table("DECKS")
		bands = [player_arch if player_arch != "" else _deck_band(d0), rival_arch if rival_arch != "" else (_deck_band(rival_deck) if not rival_deck.is_empty() else str(RIVALS[rival_id].arch))]
		if dk.has(bands[0]) and dk[bands[0]] is Array:
			d0 = dk[bands[0]]
		if dk.has(bands[1]) and dk[bands[1]] is Array:
			d1 = dk[bands[1]]
	side = [_new_side(d0), _new_side(d1)]
	for s2 in 2:
		side[s2].band = bands[s2]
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
	rec.append("MATCH you %s vs %s (%s) seed %d | tiles %s" % [arch_of(0), rival, arch_of(1), seed_value, " ".join(tl)])
	for s in 2:
		_draw(s, _opening_hand(s))
	_start_round()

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

func _roll_tiles() -> void:
	tiles.clear()
	var free: Array = []
	for y in ROWS:
		for x in COLS:
			free.append(Vector2i(x, y))
	_shuffle(free)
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

func plantable(s: int, p: Vector2i) -> bool:
	var t := tile(p)
	return t == "" or bool(TILES[t].plant)

func _new_side(deck: Array) -> Dictionary:
	var g: Array = []
	g.resize(COLS * ROWS)
	for i in g.size():
		g[i] = {}
	var pile := deck.duplicate()
	_shuffle(pile)
	return {"grid": g, "deck": deck.duplicate(), "pile": pile, "discard": [], "hand": [], "water": 0, "weeds": {}, "graves": {}, "fertile": {}, "bank": 0}

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _draw(s: int, n: int) -> void:
	var sd: Dictionary = side[s]
	for k in n:
		if not SHOWDOWN and sd.hand.size() >= HAND_MAX:
			return
		if sd.pile.is_empty():
			if sd.discard.is_empty():
				return
			sd.pile = sd.discard.duplicate()
			sd.discard.clear()
			_shuffle(sd.pile)
		sd.hand.append(sd.pile.pop_back())

func sort_hand(s: int) -> void:
	side[s].hand.sort_custom(func(a, b):
		var ca := int(card(a).cost)
		var cb := int(card(b).cost)
		return ca < cb if ca != cb else str(a) < str(b))

func water_for(r: int) -> int:
	return mini(4 + r, 8)

func _start_round() -> void:
	if SHOWDOWN:
		_start_showdown()
		return
	var w: Array = ["clear", "clear", "rain", "heat", "eclipse", "fog"]
	weather = "clear" if round_i == 0 else w[rng.randi_range(0, w.size() - 1)]
	for s in 2:
		side[s].water = water_for(round_i) + int(side[s].bank) + (3 if s == underdog else 0) + ((level - 1) if s == 1 else 0)
		side[s].bank = 0
		# Nero 12:21: each round you redraw a full hand
		if round_i > 0:
			side[s].discard.append_array(side[s].hand)
			side[s].hand.clear()
			_draw(s, HAND_START)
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
			var c: Dictionary = at(s, p)
			c.boost_hp = 0
			c.charge0 = 0
			c.frost = 0
		if arch_of(s) == "epic" and round_i > 0:
			var n := plants(s).size()
			var free := free_soil(s)
			if n < 3 and not free.is_empty():
				free.sort_custom(func(a, b): return a.y < b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
				put(s, free[0], _new_plant("daisy"))
		var wd: Dictionary = side[s].weeds
		for k in wd.keys():
			if wd[k] <= 0:
				wd.erase(k)
			else:
				wd[k] -= 1
	phase = "plant"
	rec.append("ROUND %d %s | water you %d rival %d%s | hand you: %s | rival: %s" % [round_i + 1, weather, side[0].water, side[1].water,
		(" (comeback +3 %s)" % ["you", "rival"][underdog]) if underdog >= 0 else "", ", ".join(side[0].hand), ", ".join(side[1].hand)])
	# Easy (Nero 15:02, "the CPU cheats"): the rival plants first, so you see its garden and can answer it
	if level == 0:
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
			c.charge0 = 0
			c.frost = 0
	sort_hand(0)
	phase = "plant"
	rec.append("SHOWDOWN turn 1 | water you %d rival %d | hand you: %s | rival: %s" % [side[0].water, side[1].water, ", ".join(side[0].hand), ", ".join(side[1].hand)])
	if level == 0:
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
		var wd: Dictionary = side[s].weeds
		for k in wd.keys():
			if wd[k] <= 0:
				wd.erase(k)
			else:
				wd[k] -= 1
	sort_hand(0)
	rec.append("SHOWDOWN turn %d | water you %d rival %d | hand you: %s | rival: %s" % [turn, side[0].water, side[1].water, ", ".join(side[0].hand), ", ".join(side[1].hand)])
	if level == 0:
		bot_plan(1)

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
	var c: Dictionary = at(s, p)
	var u: Dictionary = UNIT[c.sp]
	var hp := float(u.hp)
	var atk := float(u.atk)
	if SHOWDOWN and SHOWDOWN_UNIT.has(c.sp):
		hp = float(SHOWDOWN_UNIT[c.sp].hp)
		atk = float(SHOWDOWN_UNIT[c.sp].atk)
	var spd: int = u.spd
	var abs_: Array = [u.ab]
	if c.sp == "cactus":
		abs_.append("thorns")
	if c.sp2 != "":
		var u2: Dictionary = UNIT[c.sp2]
		hp = (hp + u2.hp) * 0.8
		atk = (atk + u2.atk) * 0.8
		spd = mini(spd, u2.spd)
		abs_.append(u2.ab)
	var m: float = MULT[c.stage]
	var h := int(round(hp * m))
	var a := int(round(atk * m)) + 2 * int(c.scars)
	if level == 0 and s == 0 and int(c.stage) >= 3 and not is_flower(c.sp):
		h = int(round(h * [1.0, 1.0, 1.0, 1.5, 1.8, 2.0][c.stage]))
	var charge_k := 1
	var ward := false
	if not is_flower(c.sp):
		for q in around(p):
			var o: Dictionary = at(s, q)
			if o.is_empty():
				continue
			match UNIT[o.sp].ab:
				"amp": a += 1 + mini(int(o.stage), 1)
				"riot":
					a += 1 + mini(int(o.stage), 1)
					h -= 2
				"hush": h += 3 + mini(int(o.stage), 1)
				"ballad": charge_k = 2
				"ward": ward = true
			if o.get("hl", false):
				h += 1
				if side[s].get("headliner", {}).get("big", false):
					a += 1
		if "poison" in abs_ and _alone(s, p):
			a += 2
		var mates := bandmates(s, p)
		match type_of(c):
			"pit": a += mini(mates, 2)
			"doom": pass   # balance thread 16:44: the +2 health per doom mate paid for going wide; One Root instead
			"epic": h += mini(epic_count(s) - 1, 2)
	a = maxi(0, a + row_bonus(c.sp, p.y))
	# balance thread 16:00: back-row melee/pierce keep their attack and get health x1.25 instead
	if POSITIONS and p.y == ROWS - 1 and reach(c.sp) in ["melee", "pierce"] and not is_flower(c.sp):
		h = int(round(h * 1.25))
	# ONE ROOT (balance thread 16:44, Nero 16:22 "spreading the front row is still the meta"): an
	# Overgrowth plant that is strictly the tallest of yours, with 3 fighters or fewer, gets +10% per stage
	if one_root(s, p):
		var k := 1.0 + 0.10 * int(c.stage)
		h = int(round(h * k))
		a = int(round(a * k))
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
	h += int(c.boost_hp)
	a += int(c.get("boost_atk", 0))
	# SHOWDOWN Rose: +1 attack per other plant of yours in its lane (flowers included)
	if SHOWDOWN and c.sp == "rose":
		for y in ROWS:
			if y != p.y and not at(s, Vector2i(p.x, y)).is_empty():
				a += 1
	# every-tick plants (dandelion) keep at most +3 flat attack on top of their base (balance thread, 14 Dec)
	if spd <= 1:
		var base_a := int(round(atk * m))
		a = base_a + mini(a - base_a, 3)
	return {"hp": maxi(h, 1), "atk": maxi(a, 0), "spd": spd, "abs": abs_, "charge_k": charge_k, "ward": ward,
		"ult": UNIT[c.sp].get("ult", ""), "venom": venom}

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

## Nero 12:21: every card is always playable. With no target it is BURIED in one of your empty
## squares (the next seedling sown there starts a stage up); on a full garden it banks +1 water.
func can_play(s: int, id: String, p: Vector2i) -> bool:
	if phase != "plant" or not inside(p):
		return false
	var cd := card(id)
	if cd.is_empty() or cost(id) > int(side[s].water):
		return false
	if SHOWDOWN and payoff_locked(s, id):
		return false
	if direct(s, id, p):
		return true
	if has_target(s, id):
		return false
	return _bury_ok(s, p)

func has_target(s: int, id: String) -> bool:
	for y in ROWS:
		for x in COLS:
			if direct(s, id, Vector2i(x, y)):
				return true
	return false

## Where a card with no target can go: an empty square of yours, or anywhere when the garden is full.
func _bury_ok(s: int, p: Vector2i) -> bool:
	var free := free_soil(s)
	return (p in free) if not free.is_empty() else true

## True when the card has no target at all and will be buried (the screen highlights your own squares).
func fallback(s: int, id: String) -> bool:
	return not has_target(s, id)

func direct(s: int, id: String, p: Vector2i) -> bool:
	if not inside(p):
		return false
	var cd := card(id)
	var tg: String = str(cd.get("target", ""))
	if tg == "none":
		return true if SD_TARGET.has(id) else not free_soil(s).is_empty()
	if tg.begins_with("foe"):
		var f: Dictionary = at(1 - s, p)
		if tg == "foe_soil":
			if SHOWDOWN and tile(p) == "altar":
				return false
			return f.is_empty() and not side[1 - s].weeds.has(p) and plantable(1 - s, p)
		if tg == "foe_flower":
			return not f.is_empty() and is_flower(f.sp)
		if id == "uproot":
			return not f.is_empty() and not is_flower(f.sp) and f.stage <= (2 if SHOWDOWN else 1)
		return not f.is_empty() and not is_flower(f.sp)
	var c: Dictionary = at(s, p)
	if id.begins_with("hl_"):
		return c.is_empty() and not side[s].weeds.has(p) and plantable(s, p)
	if id.begins_with("sow_"):
		if c.is_empty():
			return not side[s].weeds.has(p) and plantable(s, p)
		if SHOWDOWN and not is_flower(c.sp) and not is_flower(str(cd.species)) and c.stage < 4 and not c.get("hl", false) \
				and type_of(c) == str(D.SPECIES[cd.species].type):
			return true
		return c.sp == cd.species and c.sp2 == "" and c.stage < (4 if SHOWDOWN else 5) and not c.get("hl", false)
	if c.is_empty():
		return false
	if c.get("hl", false) and id in ["overgrow", "ripen", "fuse"]:
		return false
	match id:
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
	return true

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
	"nightshade": "ranged", "dandelion": "ranged", "daisy": "lob", "flytrap": "melee", "snowdrop": "ranged", "cactus": "melee", "sunflower": "lob"}
const REACH_NAME := {"melee": "MELEE", "pierce": "PIERCE", "ranged": "RANGED", "lob": "LOB"}
const REACH_HELP := {"melee": "Hits the nearest enemy, front row first.", "pierce": "Hits the nearest enemy, and the one behind it for half.",
	"ranged": "Hits the weakest enemy, nearest columns first.", "lob": "Lobs over the front: hits the back-most enemy in the nearest column."}
const ROW_NAME := ["FRONT", "MIDDLE", "BACK"]

static func reach(sp: String) -> String:
	return str(REACH.get(sp, "melee"))

## The row bonus for a plant of this reach standing in row y.
const ONE_ROOT_MAX := 3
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
	if SHOWDOWN:
		if not sd.has("played"):
			sd["played"] = []
		sd.played.append(id)
	var c: Dictionary = at(s, p)
	var what := ""
	if not direct(s, id, p):
		if p in free_soil(s):
			sd.fertile[p] = true
			return "bury"
		sd.bank = int(sd.bank) + 1
		return "bank"
	if id.begins_with("hl_"):
		var hp_ := _new_plant(card(id).species)
		hp_.stage = 1
		hp_["hl"] = true
		side[s].fertile.erase(p)
		put(s, p, hp_)
		side[s].headliner.played = true
		return "headliner"
	if id.begins_with("sow_"):
		if c.is_empty():
			var np := _new_plant(card(id).species)
			if side[s].fertile.has(p):
				side[s].fertile.erase(p)
				np.stage = 1
			if side[s].graves.has(p):
				side[s].graves.erase(p)
				if np.sp == "moss":
					np.stage = mini(np.stage + 1, 2)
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
	else:
		match id:
			"overgrow": what = _climb(c, true)
			"ripen":
				what = _climb(c, true)
				if c.stage < 5:
					var w2 := _climb(c, true)
					if w2 in ["titan", "colossus", "god"]:
						what = w2
			"baptise":
				c.boost_hp = int(c.boost_hp) + 4
				for q in around(p):
					if not at(s, q).is_empty():
						at(s, q).boost_hp = int(at(s, q).boost_hp) + 2
				what = "water"
			"mosh":
				c.scars = int(c.scars) + 1
				what = "mosh"
			"anthem":
				c.charge0 = CHARGE_MAX / 2
				what = "anthem"
			"seed_burst":
				var free := free_soil(s)
				free.sort_custom(func(a, b): return a.y > b.y if a.y != b.y else absi(a.x - 2) < absi(b.x - 2))
				for k in mini(2, free.size()):
					put(s, free[k], _new_plant("daisy"))
				what = "burst"
			"weeds":
				side[1 - s].weeds[p] = 1
				what = "weeds"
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
					if not f.is_empty() and is_flower(f.sp):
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
				if q.x >= 0:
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
				what = "fuse"
			"deep_graft":
				what = _climb(c, true)
			"crowning_night":
				if int(c.stage) >= 4 and tile(p) == "altar":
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
	return what

## A merge (or Overgrow): below Final a stage at a time; Final and past need merge points.
func _climb(c: Dictionary, spell := false) -> String:
	if c.stage < 2:
		c.stage += 1
		return "grow" if spell else "merge"
	if c.stage >= 5 or (SHOWDOWN and c.stage >= 4):
		return ""
	c.pts = int(c.pts) + 1
	if c.pts >= giant_need(c):
		c.pts = 0
		c.stage += 1
		return ["", "", "", "titan", "colossus", "god"][c.stage]
	return "merge"

func end_planting() -> void:
	if phase != "plant":
		return
	if level != 0:
		bot_plan(1)
	if SHOWDOWN and not is_last_turn():
		next_turn()
		return
	fight()

# ------------------------------------------------------------------ bot

func bot_plan(s: int) -> void:
	var smarts: int = RIVALS[rival].smarts if s == 1 else 2
	if s == 1 and level == 0:
		smarts = mini(smarts, 1)
	var guard := 0
	while guard < 30:
		guard += 1
		var best := {}
		var best_v := -1.0
		var sd: Dictionary = side[s]
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			for p in targets(s, id):
				var v := _value(s, id, p) if smarts > 0 else rng.randf() * 10.0
				if smarts == 1:
					v += rng.randf() * 3.0
				if v > best_v:
					best_v = v
					best = {"i": i, "p": p}
		if best.is_empty() or best_v <= 0.0:
			return
		play(s, best.i, best.p)

## SHOWDOWN: side s has no plant in lane (column) x.
func _lane_empty(s: int, x: int) -> bool:
	for y in ROWS:
		if not at(s, Vector2i(x, y)).is_empty():
			return false
	return true

func _value(s: int, id: String, p: Vector2i) -> float:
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
		if is_flower(sp):
			var n := 0
			for q in around(p):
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
		var tank: bool = u.hp >= 8
		v += (3.0 if p.y == 0 else 0.0) if tank else (2.0 if p.y == 1 else 0.5)
		v += 1.5 * row_bonus(sp, p.y)
		if u.ab == "poison" and not _alone(s, p):
			v -= 2.0
		v -= absf(p.x - 2) * 0.3
		return v
	match id:
		"overgrow": return 6.0 + c.stage * 1.5 + (3.0 if tile(p) == "altar" else 0.0)
		"ripen": return 7.0 + c.stage * 2.0 + (4.0 if tile(p) == "altar" else 0.0)
		"fuse": return 8.0
		"mosh": return 4.0 + (2.0 if p.y == 0 else 0.0)
		"baptise": return 3.0 + (2.0 if p.y == 0 else 0.0)
		"anthem": return 2.5 + c.stage
		"seed_burst": return 5.5
		"weeds":
			return 3.5 + (1.5 if p.y == 0 else 0.0) - absf(p.x - 2) * 0.3
		"frost":
			var f: Dictionary = at(1 - s, p)
			return 3.0 + f.stage * 1.5
		"reaper", "black_hail":
			var n := 0
			for y in ROWS:
				var f: Dictionary = at(1 - s, Vector2i(p.x, y))
				if not f.is_empty() and is_flower(f.sp) and (id == "black_hail" or y == p.y):
					n += 1 + int(f.stage)
			return 2.0 + n * 2.0
		"uproot":
			var f: Dictionary = at(1 - s, p)
			return 4.0 + f.stage * 2.5 + (3.0 if f.stage == 0 else 0.0)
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

# ------------------------------------------------------------------ fight

## Easy only (balance thread 15:14): your Titans, Colossi and Gods shrug off chill and Frostbite, and
## poison on them stacks to 2 at most, so growing one big plant is a fair plan while you learn.
func _giant_guard(u: Dictionary) -> bool:
	return level == 0 and int(u.side) == 0 and int(u.stage) >= 3

func _target(us: Array, me: Dictionary) -> Dictionary:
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
	var us: Array = []
	for q in plants(1 - s):
		var c: Dictionary = at(1 - s, q)
		var st := stats(1 - s, q)
		us.append({"side": 1 - s, "pos": q, "sp": c.sp, "hp": st.hp, "abs": st.abs})
	var me := {"side": s, "pos": p, "sp": sp}
	var tg := _target(us, me)
	var u: Dictionary = UNIT[sp]
	var a := int(round(float(u.atk) * MULT[stage])) + row_bonus(sp, p.y)
	var out := {"main": Vector2i(-1, -1), "splash": Vector2i(-1, -1), "atk": maxi(0, a), "row": row_bonus(sp, p.y)}
	if tg.is_empty():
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
	dst.hp -= a
	dst.charge += 10 * dst.charge_k
	log.append({"t": t, "kind": kind, "from": src.uid, "to": dst.uid, "amt": amt, "hp": maxi(dst.hp, 0)})
	if dst.hp <= 0 and dst.ward and not dst.warded:
		dst.hp = 1
		dst.warded = true
		log.append({"t": t, "kind": "ward", "to": dst.uid, "hp": 1})
	if dst.hp <= 0:
		_die(us, dst, t)
		if arch_of(src.side) == "pit" and src.hp > 0:
			src.atk += 1
			log.append({"t": t, "kind": "pit", "to": src.uid})
	if kind == "hit" and src.hp > 0:
		for y in ROWS:
			if tile(Vector2i(src.pos.x, y)) == "hedge":
				src.hp -= 1
				log.append({"t": t, "kind": "thorns", "from": dst.uid, "to": src.uid, "amt": 1, "hp": maxi(src.hp, 0)})
				if src.hp <= 0:
					_die(us, src, t)
					return
				break
	if kind == "hit" and "thorns" in dst.abs and src.hp > 0:
		src.hp -= 1
		log.append({"t": t, "kind": "thorns", "from": dst.uid, "to": src.uid, "amt": 1, "hp": maxi(src.hp, 0)})
		if src.hp <= 0:
			_die(us, src, t)

func _die(us: Array, u: Dictionary, t: int) -> void:
	if u.dead:
		return
	u.dead = true
	log.append({"t": t, "kind": "die", "to": u.uid})
	for o in us:
		if o.side != u.side or o.hp <= 0:
			continue
		if "diva" in o.abs:
			o.atk += 2
		if "martyr" in u.abs and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
			var by_grave := false
			for q in around(u.pos):
				if side[u.side].graves.has(q):
					by_grave = true
			var hl := 6 if by_grave else 3
			o.hp = mini(o.hp + hl, o.max_hp + hl)
			o.atk += 1
			log.append({"t": t, "kind": "heal", "from": u.uid, "to": o.uid, "amt": hl, "hp": o.hp})

func _ult(us: Array, me: Dictionary, t: int) -> void:
	log.append({"t": t, "kind": "ult", "from": me.uid, "name": me.ult})
	var foes: Array = []
	for u in us:
		if u.side != me.side and u.hp > 0 and not is_flower(u.sp):
			foes.append(u)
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

## Run the fight to the end and settle the round. Fills `log`.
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
			var st := stats(s, p)
			us.append({"uid": c.uid, "side": s, "pos": p, "sp": c.sp, "sp2": c.sp2, "stage": c.stage, "hp": st.hp, "max_hp": st.hp,
				"atk": st.atk, "spd": st.spd, "cd": st.spd + (p.x % 2) + int(c.get("frost", 0)) + (2 if weather == "fog" else 0), "venom": st.venom + (1 if arch_of(s) == "grim" else 0), "abs": st.abs, "charge": int(c.charge0),
				"charge_k": st.charge_k, "ward": st.ward, "warded": false, "shield": 0, "poison": 0, "dead": false,
				"ult": st.ult, "bonus": 0})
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
	var t := 0
	while t < MAX_TICKS:
		t += 1
		var alive := [0, 0]
		for u in us:
			if u.hp > 0 and not is_flower(u.sp):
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
			if u.charge >= CHARGE_MAX:
				u.charge = 0
				_ult(us, u, t)
				continue
			var tg := _target(us, u)
			if tg.is_empty():
				continue
			var dmg: int = u.atk + u.bonus
			_hit(us, u, tg, dmg, t)
			if POSITIONS and reach(str(u.sp)) == "pierce" and u.hp > 0:
				for v in us:
					if v.side == tg.side and v.hp > 0 and not is_flower(v.sp) and v.pos == tg.pos + Vector2i(0, 1):
						_hit(us, u, v, maxi(1, (dmg + 1) / 2), t, "pierce")
						break
			u.charge += (37 if weather == "eclipse" else 25) * u.charge_k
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
			if "chill" in u.abs and tg.hp > 0 and not _giant_guard(tg):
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
	_settle(us, t)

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
	# The dead leave the plot; survivors grow, Gods count their fights.
	var grew: Array = []
	var gods := [0, 0]
	for u in us:
		var c: Dictionary = at(u.side, u.pos)
		if u.hp <= 0:
			if c.stage >= 1 and arch_of(u.side) == "doom" and not is_flower(c.sp):
				c.stage = 0
				c.pts = 0
				c.god_fights = 0
				continue
			put(u.side, u.pos, {})
			side[u.side].graves[u.pos] = true
			continue
		var cap := 1 if c.get("hl", false) else 2
		if c.stage < cap:
			c.stage = mini(c.stage + (2 if tile(u.pos) == "compost" else 1), cap)
			grew.append(c.uid)
		# Nero 15:25 "flowers can Overgod easy": flowers never die, so only a fighting God counts
		# balance thread 16:44: a fight only counts if the God ends it at 75% health or more
		if c.stage == 5 and tile(u.pos) == "altar" and not is_flower(c.sp) and u.hp * 4 >= u.max_hp * 3:
			c.god_fights = int(c.god_fights) + 1
			gods[u.side] = maxi(gods[u.side], c.god_fights)
	if w < 2:
		score[w] += 1
	underdog = (1 - w) if (w < 2 and COMEBACK) else -1
	last_round = {"winner": w, "ticks": ticks, "grew": grew, "hp": hp}
	var dead := [0, 0]
	for u in us:
		if u.hp <= 0 and not is_flower(u.sp):
			dead[u.side] += 1
	rec.append("  FIGHT %s | fighters left you %d rival %d | health left you %d rival %d | lost you %d rival %d | %d ticks" % [
		["you won", "rival won", "draw"][w], fighters[0], fighters[1], hp[0], hp[1], dead[0], dead[1], ticks])
	for s in 2:
		if gods[s] >= GOD_HOLD and overgod < 0:
			overgod = s
	if overgod >= 0:
		winner = overgod
		phase = "over"
		return
	round_i += 1
	if score[0] >= TO_WIN or score[1] >= TO_WIN or round_i >= ROUNDS:
		winner = 0 if score[0] > score[1] else (1 if score[1] > score[0] else 2)
		phase = "over"
		return
	_start_round()

## SHOWDOWN lane clash: each column is a lane; a plant only swings at the front-most rival fighter
## in its own column. Same log events as the classic fight; last_round.lanes = 5 ints (0 you, 1 rival,
## 2 draw or empty). 3+ lanes win the match; a God on the Altar wins its lane, and if it survives
## its Overgod wins the match outright.
func _fight_lanes() -> void:
	phase = "fight"
	log.clear()
	var us: Array = []
	for s in 2:
		for p in plants(s):
			var c: Dictionary = at(s, p)
			var st := stats(s, p)
			var twice := false
			if bool(side[s].get("circle", false)) and not is_flower(c.sp):
				st.atk = int(st.atk) * 2 if int(c.scars) > 0 else int(st.atk) + 1
			us.append({"uid": c.uid, "side": s, "pos": p, "sp": c.sp, "sp2": c.sp2, "stage": c.stage, "hp": st.hp, "max_hp": st.hp,
				"atk": st.atk, "spd": st.spd, "cd": st.spd + int(c.get("frost", 0)), "venom": st.venom + (1 if arch_of(s) == "grim" else 0),
				"abs": st.abs, "charge": int(c.charge0), "charge_k": st.charge_k, "ward": st.ward, "warded": false, "shield": 0,
				"poison": int(c.get("spore", 0)), "dead": false, "ult": st.ult, "bonus": 0, "twice": twice,
				"god": int(c.stage) == 5 and tile(p) == "altar" and not is_flower(c.sp)})
	start_units = us.duplicate(true)
	for s in 2:
		var bl: Array = []
		for u in us:
			if u.side == s:
				bl.append("%s%s s%d @%d,%d hp%d atk%d" % [u.sp, ("+" + str(u.sp2)) if str(u.sp2) != "" else "", u.stage, u.pos.x, u.pos.y, u.hp, u.atk])
		rec.append("  board %s: %s" % [["you", "rival"][s], ", ".join(bl) if not bl.is_empty() else "(empty)"])
	for u in us:
		var fz: int = int(at(u.side, u.pos).get("frost", 0))
		if fz > 0:
			log.append({"t": 0, "kind": "chill", "from": -1, "to": u.uid, "amt": fz})
	# Rot Bloom: poisoned rival plants lose half their health as the fight starts
	for u in us:
		if not bool(side[1 - u.side].get("rot", false)) or is_flower(u.sp):
			continue
		if int(u.poison) > 0:
			var cut: int = int(u.hp) / 2
			u.atk = int(u.atk) - int(u.atk) / 2
			if cut > 0:
				u.hp -= cut
				log.append({"t": 0, "kind": "poisoned", "to": u.uid, "amt": cut, "hp": u.hp})
		else:
			u.atk = maxi(int(u.atk) - 1, 0)
	var t := 0
	while t < MAX_TICKS:
		t += 1
		var live := false
		for x in COLS:
			var al := [0, 0]
			for u in us:
				if u.hp > 0 and not is_flower(u.sp) and u.pos.x == x:
					al[u.side] += 1
			if al[0] > 0 and al[1] > 0:
				live = true
				break
		if not live:
			break
		var order: Array = us.duplicate()
		if t % 2 == 0:
			order.reverse()
		for u in order:
			if u.hp <= 0 or is_flower(u.sp):
				continue
			if u.poison > 0:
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
			for swing in (2 if u.twice else 1):
				var tg := _lane_target(us, u)
				if tg.is_empty() or u.hp <= 0:
					break
				var dmg: int = u.atk + u.bonus
				_hit(us, u, tg, dmg, t)
				if "slow" in u.abs:
					u.bonus = mini(u.bonus + 1, 5)
				if "poison" in u.abs and tg.hp > 0:
					tg.poison += 3 + u.venom
				elif u.venom > 0 and tg.hp > 0:
					tg.poison += u.venom
				if "snap" in u.abs and tg.hp > 0 and tg.hp * 2 <= tg.max_hp:
					_hit(us, u, tg, dmg, t, "snap")
				if "digest" in u.abs and u.hp > 0 and u.hp < u.max_hp:
					u.hp += 1
					log.append({"t": t, "kind": "heal", "from": u.uid, "to": u.uid, "amt": 1, "hp": u.hp})
	_settle_lanes(us, t)

## The front-most living rival fighter in u's own column.
func _lane_target(us: Array, me: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	for f in us:
		if f.side != me.side and f.hp > 0 and not is_flower(f.sp) and f.pos.x == me.pos.x:
			if best.is_empty() or int(f.pos.y) < int(best.pos.y):
				best = f
	return best

func _settle_lanes(us: Array, ticks: int) -> void:
	var lanes: Array = []
	var hp := [0, 0]
	var gods := [false, false]
	for x in COLS:
		var n := [0, 0]
		var h := [0, 0]
		var god := [false, false]
		for u in us:
			if u.pos.x != x or is_flower(u.sp):
				continue
			if u.god:
				god[u.side] = true
			if u.hp > 0:
				n[u.side] += 1
				h[u.side] += int(u.hp)
				hp[u.side] += int(u.hp)
				if u.god:
					gods[u.side] = true
		var w := 2
		if god[0] != god[1]:
			w = 0 if god[0] else 1
		elif n[0] > 0 and n[1] == 0:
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
			side[u.side].graves[u.pos] = true
	var mw := 2
	if gods[0] != gods[1]:
		overgod = 0 if gods[0] else 1
		mw = overgod
	elif won[0] >= TO_WIN or won[0] > won[1]:
		mw = 0
	elif won[1] >= TO_WIN or won[1] > won[0]:
		mw = 1
	else:
		mw = 0 if hp[0] > hp[1] else (1 if hp[1] > hp[0] else 2)
	last_round = {"winner": mw, "ticks": ticks, "grew": [], "hp": hp, "lanes": lanes}
	rec.append("  SHOWDOWN %s | lanes %s | you %d rival %d | health left you %d rival %d | %d ticks%s" % [
		["you won", "rival won", "draw"][mw], str(lanes), won[0], won[1], hp[0], hp[1], ticks, (" | OVERGOD " + ["you", "rival"][overgod]) if overgod >= 0 else ""])
	winner = mw
	phase = "over"

## The whole match as plain text, for Nero to paste into the thread (Nero 14:57).
func match_log(version := "") -> String:
	var out: PackedStringArray = ["Contrary Garden %s match log" % version]
	out.append_array(rec)
	if phase == "over":
		out.append("RESULT %s | score you %d rival %d%s" % [["you won", "rival won", "draw"][clampi(winner, 0, 2)], score[0], score[1],
			(" | Overgod: %s" % ["you", "rival"][overgod]) if overgod >= 0 else ""])
	return "\n".join(out)

## Forecast (Nero 14:59): what happens if the fight started now. A copy of the match lets the rival
## make its plays, then fights; nothing in the real match changes.
func forecast() -> Dictionary:
	var c = get_script().new()
	c.rng.seed = seed_code + round_i * 7919
	c.seed_code = seed_code
	c.rival = rival
	c.side = side.duplicate(true)
	c.round_i = round_i
	c.score = score.duplicate()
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
	if level != 0:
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
