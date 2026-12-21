extends SceneTree
## CARD VALUE (21 Dec, "is any card useless for winning?"). Drop-one (card_power_sim DROP) mixes two things:
## the card's own effect and the deck getting thinner (17 cards instead of 19 means every plant shows up more
## often). This sim pulls them apart. MODE:
##   base   the band's starter deck
##   drop   CARD's copies leave the deck (same as card_power_sim DROP)
##   blank  CARD's copies become BLANKS: dead draws that take a hand slot and do nothing (same deck size).
##          base - blank = what the card itself adds to winning. Negative = the deck wins more without it.
##   fern   CARD's copies become ferns (the plainest Overgrowth plant): is the card better than a plain plant?
##   add    expansion card: CARD's copies (1 for a Thorn, 2 otherwise) replace the band's filler (FILL)
##   addblank  the same filler copies become blanks (the reference for add: add - addblank = the card's worth)
## PBIAS: the player bot adds this to every plant it could sow (0 = the game's own bot). Tests whether the
## bot under-values plants against spells. PATCHES=1: Settings > Try "Patches" on; NOPATCH: that patch card
## is taken out of the player's patch hand.
## Board: BOARD=wide (default, as PC and sideways phones play it: 2 rows, shared middle row, 8 lanes, first
## to 3 wins) or tall. Seeds match card_power_sim (52000 + k*13 + rival).
## Run: BAND=doom MODE=blank CARD=iron_bark N=250 godot --headless --path . -s tests/card_value_sim.gd
const BLANK := "weeds"   # stand-in id for a blank: never in an Overgrowth deck; stripped from the hand on draw
const FILL := {"doom": ["sow_amp_lily", "sow_amp_lily"], "pit": ["death_wall", "death_wall"],
	"epic": ["chorus_line", "chorus_line"], "grim": ["blight_spores", "blight_spores"]}

var B
var R
var blank_on := false
var pbias := 0.0
var nopatch := ""

func _strip(s: int) -> void:
	var sd: Dictionary = R.side[s]
	if blank_on:
		while BLANK in sd.hand:
			sd.hand.erase(BLANK)
			sd.discard.append(BLANK)
	if nopatch != "" and R.phase == "patches":
		sd.hand.erase(nopatch)

func _player_turn() -> void:
	_strip(0)
	if pbias == 0.0 or R.phase == "patches":
		R.bot_plan(0)
		return
	for guard in 30:
		var best := {}
		var best_v := 0.0
		var sd: Dictionary = R.side[0]
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			for p in R.targets(0, id):
				var v: float = R._value(0, id, p)
				if R.direct(0, id, p):
					if id.begins_with("sow_"):
						v += pbias
					for cb in R.combos_of(id):
						var other: String = cb.b if cb.a == id else cb.a
						if other in sd.get("rplayed", []) and not (str(cb.id) in sd.get("combos_done", [])):
							v += 6.0
						elif other in sd.hand and R.cost(id) + R.cost(other) <= int(sd.water):
							v += 2.5
				if v > best_v:
					best_v = v
					best = {"i": i, "p": p}
		if best.is_empty():
			return
		R.play(0, best.i, best.p)

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	var board := OS.get_environment("BOARD") if OS.get_environment("BOARD") != "" else "wide"
	B.ROWS = 2 if board == "wide" else 3
	B.COLS = 8 if board == "wide" else 5
	B.SHARED = board == "wide"
	B.WINS = 3 if board == "wide" else 0
	B.FIRST_TO_5 = false
	B.PATCHES = OS.get_environment("PATCHES") == "1"
	var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "doom"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 150
	var mode := OS.get_environment("MODE") if OS.get_environment("MODE") != "" else "base"
	var cards := OS.get_environment("CARD")
	pbias = float(OS.get_environment("PBIAS")) if OS.get_environment("PBIAS") != "" else 0.0
	nopatch = OS.get_environment("NOPATCH")
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var deck: Array = B.archetype_deck(band, B.SWAP.keys())
	for id in (cards.split(",") if cards != "" else []):
		match mode:
			"drop":
				deck = deck.filter(func(c): return c != id)
			"blank", "fern":
				for i in deck.size():
					if deck[i] == id:
						deck[i] = BLANK if mode == "blank" else "sow_fern"
			"add", "addblank":
				var n := 1 if str(B.RARITY.get(id, "")) == "thorn" else 2
				for k in n:
					var f: String = FILL[band][k]
					if f in deck:
						deck.erase(f)
					deck.append(id if mode == "add" else BLANK)
	blank_on = BLANK in deck
	var wins := 0.0
	var tot := 0
	var drawn := {}
	var played := {}
	var banked := {}
	var water_left := 0
	var plant_phases := 0
	var per := {}
	var rounds_sum := 0
	for ri in 4:
		for k in N:
			R = B.new()
			R.level = 1
			R.player_arch = band
			R.setup(52000 + k * 13 + ri, rivals[ri], deck.duplicate())
			var g := 0
			while R.phase != "over" and g < 60:
				g += 1
				_player_turn()
				if R.phase == "patches":
					R.end_patches()
					continue
				water_left += int(R.side[0].water)
				plant_phases += 1
				R.end_planting()
			var won: float = 1.0 if R.winner == 0 else (0.5 if R.winner == 2 else 0.0)
			wins += won
			tot += 1
			rounds_sum += R.round_i
			per[rivals[ri]] = float(per.get(rivals[ri], 0.0)) + won
			var seen := {}
			var used := {}
			var bk := {}
			for line in R.rec:
				var t := str(line)
				if t.begins_with("ROUND") and t.find("hand you: ") >= 0:
					var h := t.substr(t.find("hand you: ") + 10)
					h = h.substr(0, h.find(" | rival:"))
					for c in h.split(", "):
						seen[c] = true
				elif t.begins_with("  you "):
					var c2 := t.substr(6).split(" ")[0]
					if t.find("-> bury") >= 0 or t.find("-> bank") >= 0:
						bk[c2] = true
					else:
						used[c2] = true
			for c in seen.keys():
				var d: Array = drawn.get(c, [0, 0.0])
				drawn[c] = [d[0] + 1, d[1] + won]
			for c in used.keys():
				var d: Array = played.get(c, [0, 0.0])
				played[c] = [d[0] + 1, d[1] + won]
			for c in bk.keys():
				banked[c] = int(banked.get(c, 0)) + 1
	var ps := []
	for rv in rivals:
		ps.append("%s %.0f" % [rv, float(per.get(rv, 0.0)) * 100.0 / N])
	print("RESULT band=%s mode=%s card=%s pbias=%s patches=%s nopatch=%s | win %.2f%% of %d | %s | rounds %.2f | water left/round %.2f" % [
		band, mode, cards if cards != "" else "-", str(pbias), str(B.PATCHES), nopatch if nopatch != "" else "-",
		wins * 100.0 / tot, tot, ", ".join(ps), float(rounds_sum) / tot, float(water_left) / maxi(plant_phases, 1)])
	if OS.get_environment("CARDS") == "1":
		var ids := {}
		for c in deck:
			ids[c] = true
		for c in ids.keys():
			var d: Array = drawn.get(c, [0, 0.0])
			var p: Array = played.get(c, [0, 0.0])
			print("CARD %-24s x%d cost %d | drawn %5.1f%% wr %5.1f | played %5.1f%% wr %5.1f | banked %5.1f%%" % [c, deck.count(c),
				B.cost(c), d[0] * 100.0 / tot, d[1] * 100.0 / maxi(d[0], 1), p[0] * 100.0 / tot, p[1] * 100.0 / maxi(p[0], 1),
				int(banked.get(c, 0)) * 100.0 / tot])
	quit()
