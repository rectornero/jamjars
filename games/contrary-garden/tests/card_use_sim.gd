extends SceneTree
## CARD USEFULNESS (21 Dec, Nero "do test runs to see if any card is useless to achieve victory"): how much does
## a card add to winning, measured against the SAME deck where that card is dead (drawn, but never played).
## The DROP method of tests/card_power_sim.gd takes the copies out, so the deck gets 2 cards thinner and the
## plants come round sooner; that thinning, not the card, is most of its "+6..9 for dropping any spell".
## Here the deck keeps its size: HOLD=<id> makes the player's bot never play (or bank) that card, so
## win(base) - win(HOLD id) = what the card is worth over a blank card in the same slot.
## The player's moves are the game's own best_move scores (smarts 2), with optional policies to test the bot:
##   POLICY=greedy (default: the game's bot) | plants_first (sow and merge before any spell) | no_spells
##   (plants, patches and the leader only) | spells_first (every spell before plants).
## Env: BAND (default pit), N (matches per rival, default 250), LAY=wide|tall (default wide: the sideways board
## with the shared row, as phones and PCs play it), COLS (wide lanes, default 8), HOLD (comma ids),
## ADD (comma ids: each takes the place of SLOT copies: 1 for a Thorn, 2 otherwise), SLOT (default death_wall),
## DROP (id: copies leave, the old method), PATCHES=1 (the patch switch: band trait off, 3 patch cards to place),
## WINS (wins to take the match, default 3), SEED0 (default 52000, the card_power_sim seeds),
## RULES (res:// path of a rules copy, to try a fix without touching the game),
## MINV (id:v,... the card is only played where best_move scores it v or more: a pickier, smarter use).
## Prints a summary line, a per-card line (matches played in, win rate when played) and RES: one char per match
## (W/L/D) in seed order, so two runs can be compared match by match (paired).
## Run: BAND=pit HOLD=mosh N=250 godot --headless --path . -s tests/card_use_sim.gd

var B
var hold: Array = []
var policy := "greedy"
var minv := {}   # MINV=id:v,... a card is only played where the game's own score for it is v or more (smarter use)

func _init() -> void:
	var rp := OS.get_environment("RULES")
	B = load(rp if rp != "" else "res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	var wide := OS.get_environment("LAY") != "tall"
	B.ROWS = 2 if wide else 3
	B.COLS = (int(OS.get_environment("COLS")) if OS.get_environment("COLS") != "" else 8) if wide else 5
	B.SHARED = wide
	B.PATCHES = OS.get_environment("PATCHES") == "1"
	B.WINS = int(OS.get_environment("WINS")) if OS.get_environment("WINS") != "" else 3
	var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "pit"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 250
	var seed0 := int(OS.get_environment("SEED0")) if OS.get_environment("SEED0") != "" else 52000
	policy = OS.get_environment("POLICY") if OS.get_environment("POLICY") != "" else "greedy"
	if OS.get_environment("HOLD") != "":
		hold = Array(OS.get_environment("HOLD").split(","))
	for kv in (OS.get_environment("MINV").split(",") if OS.get_environment("MINV") != "" else []):
		minv[kv.split(":")[0]] = float(kv.split(":")[1])
	var slot := OS.get_environment("SLOT") if OS.get_environment("SLOT") != "" else "death_wall"
	var deck: Array = B.archetype_deck(band, B.SWAP.keys())
	for id in (OS.get_environment("ADD").split(",") if OS.get_environment("ADD") != "" else []):
		var n := 1 if str(B.RARITY.get(id, "")) == "thorn" else 2
		for k in n:
			if slot in deck:
				deck[deck.find(slot)] = id
			else:
				deck.append(id)
	var drop := OS.get_environment("DROP")
	if drop != "":
		deck = deck.filter(func(c): return c != drop)
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var wins := 0.0
	var tot := 0
	var res := ""
	var per := {}
	var played := {}    # id -> [matches played in, wins in those, times played, times banked]
	var rounds_sum := 0
	for ri in 4:
		for k in N:
			var R = B.new()
			R.level = 1
			R.player_arch = band
			R.setup(seed0 + k * 13 + ri, rivals[ri], deck.duplicate())
			var g := 0
			while R.phase != "over" and g < 60:
				g += 1
				plan(R)
				if R.phase == "patches":
					R.end_patches()
					continue
				R.end_planting()
			var won: float = 1.0 if R.winner == 0 else (0.5 if R.winner == 2 else 0.0)
			res += "W" if won == 1.0 else ("D" if won == 0.5 else "L")
			wins += won
			tot += 1
			rounds_sum += R.round_i
			per[rivals[ri]] = float(per.get(rivals[ri], 0.0)) + won
			var used := {}
			for line in R.rec:
				var t := str(line)
				if t.begins_with("  you "):
					var id := t.substr(6).split(" ")[0]
					var e: Array = played.get(id, [0, 0.0, 0, 0])
					if t.find("-> bank") >= 0 or t.find("-> bury") >= 0:
						e[3] += 1
					else:
						e[2] += 1
						used[id] = true
					played[id] = e
			for id in used:
				played[id][0] += 1
				played[id][1] += won
	var ps := []
	for rv in rivals:
		ps.append("%s %.0f" % [rv, float(per.get(rv, 0.0)) * 100.0 / N])
	print("USE %s %s cols %d | policy %s | hold %s | add %s | drop %s | patches %s | win %.2f%% of %d | %s | rounds %.2f" % [band,
		"wide" if wide else "tall", B.COLS, policy, ",".join(hold) if not hold.is_empty() else "-",
		OS.get_environment("ADD") if OS.get_environment("ADD") != "" else "-", drop if drop != "" else "-",
		"on" if B.PATCHES else "off", wins * 100.0 / tot, tot, ", ".join(ps), float(rounds_sum) / tot])
	var ids := {}
	for c in deck:
		ids[c] = true
	for c in played.keys():
		ids[c] = true
	for c in ids.keys():
		var e: Array = played.get(c, [0, 0.0, 0, 0])
		print("CARD %-22s x%d | played in %5.1f%% of matches (wr %5.1f) | plays %d | banked %d" % [c, deck.count(c),
			e[0] * 100.0 / tot, e[1] * 100.0 / maxi(e[0], 1), e[2], e[3]])
	print("RES " + res)
	quit()

## The player's turn: the game's best_move scoring (smarts 2, combo bonuses), minus held cards, plus the policy.
func plan(R) -> void:
	var guard := 0
	while guard < 30:
		guard += 1
		# the game's bot plays leader cards last (B.LEADERS_LAST): everything else first, then the leader
		var bm := _pick(R, false) if bool(B.get("LEADERS_LAST")) else {}
		if bm.is_empty():
			bm = _pick(R, true if bool(B.get("LEADERS_LAST")) else null)
		if bm.is_empty():
			return
		R.play(0, bm.i, bm.p)

## leaders: null = every card, false = all but the leader, true = only the leader
func _pick(R, leaders) -> Dictionary:
	var best := {}
	var best_v := -1.0
	var sd: Dictionary = R.side[0]
	for i in sd.hand.size():
		var id: String = sd.hand[i]
		if id in hold:
			continue
		if leaders != null and id.begins_with("ld_") != bool(leaders):
			continue
		var spell: bool = not (id.begins_with("sow_") or id.begins_with("pt_") or id.begins_with("hl_") or id.begins_with("ld_"))
		if policy == "no_spells" and spell:
			continue
		for p in R.targets(0, id):
			var v: float = R._value(0, id, p)
			var dir: bool = R.direct(0, id, p)
			if dir:
				for cb in B.combos_of(id):
					var other: String = cb.b if cb.a == id else cb.a
					if other in R.side[0].get("rplayed", []) and not (str(cb.id) in R.side[0].get("combos_done", [])):
						v += 6.0
					elif other in R.side[0].hand and B.cost(id) + B.cost(other) <= int(R.side[0].water):
						v += 2.5
				if policy == "plants_first" and id.begins_with("sow_"):
					v += 20.0
				elif policy == "spells_first" and spell:
					v += 20.0
			if dir and minv.has(id) and v < float(minv[id]):
				continue
			if v > best_v:
				best_v = v
				best = {"i": i, "p": p}
	if best.is_empty() or best_v <= 0.0:
		return {}
	return best
