extends SceneTree
## BLIGHT card usefulness (21 Dec, Nero: "Do test runs to see if any card is useless to achieve victory").
## A card's VALUE = win rate with it minus win rate with it MUTED: the card is still drawn and still takes
## its hand slot, but is never played or banked (a dead card). That keeps the deck size the same, unlike
## card_power_sim's DROP (which thins the deck, so every remaining plant is drawn more often).
## The player side is planned here with the same greedy rule as battle_rules.best_move (smarts 2), so the
## stock bot and POLICY=greedy give the same matches; other policies test whether the bot's play is the issue.
## Env:
##   BAND (default grim), N (matches per rival, default 150), LAY wide (default: 8 lanes x 2 rows, shared middle
##   row, as phones and PCs play it) | tall (5 x 3), WINS (default 3 = best of 5, the Settings default),
##   ADD   comma list of cards added to the starter deck (id or id*2 for two copies),
##   DROP  comma list of cards whose copies all leave the deck,
##   MUTE  comma list of cards the player never plays (dead in hand); "spells" = every non-plant card but the leader,
##   POLICY greedy (default) | stock (R.bot_plan, ignores MUTE) | plants_first (sow every plant before any spell)
##          | spell_bar (a spell must score >= BAR, default 4, to be played; else it is banked at the end)
##          | leader_last (the band leader only with water left after every other play),
##   PATCHES=1 (Settings > Try > patches on; MUTE can name a patch), RIVALS (comma subset), LEVEL (0/1/2).
## Prints one JSON line: win rate, per rival, and per card: drawn / played / banked per match, win rate when played.
## Run: BAND=grim MUTE=rot_patch N=300 godot --headless --path . -s tests/blight_value_sim.gd
const PLANT_ONLY := ["sow_"]

var B
var mute := {}
var policy := "greedy"
var bar := 4.0
var plays := {}     # id -> times played on a target
var banks := {}     # id -> times banked
var spent := 0
var wasted := 0
var turns := 0

func _list(k: String) -> Array:
	var v := OS.get_environment(k)
	return [] if v == "" else Array(v.split(","))

func _is_spell(id: String) -> bool:
	return not id.begins_with("sow_") and not id.begins_with("ld_") and not id.begins_with("pt_") and not id.begins_with("hl_")

func _muted(id: String) -> bool:
	return mute.has(id) or (mute.has("spells") and _is_spell(id))

## battle_rules.best_move (smarts 2), with MUTE and the policy tweaks.
func _pick(R, s: int, spells_ok: bool) -> Dictionary:
	var best := {}
	var best_v := -1.0
	var sd: Dictionary = R.side[s]
	for i in sd.hand.size():
		var id: String = sd.hand[i]
		if _muted(id):
			continue
		for p in R.targets(s, id):
			var dir: bool = R.direct(s, id, p)
			var v: float = R._value(s, id, p)
			if dir:
				for cb in B.combos_of(id):
					var other: String = cb.b if cb.a == id else cb.a
					if other in sd.get("rplayed", []) and not (str(cb.id) in sd.get("combos_done", [])):
						v += 6.0
					elif other in sd.hand and B.cost(id) + B.cost(other) <= int(sd.water):
						v += 2.5
			if policy == "plants_first" and dir and id.begins_with("sow_"):
				v += 100.0
			if policy in ["plants_first", "spell_bar"] and dir and _is_spell(id) and not spells_ok:
				continue
			if policy == "leader_last" and dir and id.begins_with("ld_") and not spells_ok:
				continue
			if policy == "spell_bar" and dir and _is_spell(id) and v < bar:
				v = 0.6   # treat it like a bank: only after everything useful
			if v > best_v:
				best_v = v
				best = {"i": i, "p": p, "id": id}
	if best.is_empty() or best_v <= 0.0:
		return {}
	return best

func _plan(R, s: int) -> void:
	if policy == "stock":
		R.bot_plan(s)
		return
	var guard := 0
	# greedy follows best_move: with B.LEADERS_LAST (22 Dec) the leader waits until nothing else is left
	if policy == "greedy" and B.LEADERS_LAST:
		policy = "leader_last"
	var spells_ok := policy == "greedy" or policy == "spell_bar"   # leader_last: false until nothing else is left
	while guard < 40:
		guard += 1
		var bm := _pick(R, s, spells_ok)
		if bm.is_empty():
			if policy in ["plants_first", "leader_last"] and not spells_ok:
				spells_ok = true
				continue
			return
		var w0 := int(R.side[s].water)
		var what: String = R.play(s, bm.i, bm.p)
		if what == "":
			return
		spent += w0 - int(R.side[s].water)
		if what == "bank":
			banks[bm.id] = int(banks.get(bm.id, 0)) + 1
		else:
			plays[bm.id] = int(plays.get(bm.id, 0)) + 1

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	var wide := OS.get_environment("LAY") != "tall"
	B.ROWS = 2 if wide else 3
	B.COLS = 8 if wide else 5
	B.SHARED = wide
	B.WINS = int(OS.get_environment("WINS")) if OS.get_environment("WINS") != "" else 3
	B.PATCHES = OS.get_environment("PATCHES") == "1"
	var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "grim"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 150
	var level := int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 1
	policy = OS.get_environment("POLICY") if OS.get_environment("POLICY") != "" else "greedy"
	if OS.get_environment("BAR") != "":
		bar = float(OS.get_environment("BAR"))
	for m in _list("MUTE"):
		mute[m] = true
	var rivals: Array = _list("RIVALS") if OS.get_environment("RIVALS") != "" else ["kettlebrand", "grimgor", "vex", "mildew"]
	var deck: Array = B.archetype_deck(band, B.SWAP.keys())
	for a in _list("ADD"):
		var n := 1
		var id: String = a
		if a.find("*") > 0:
			id = a.substr(0, a.find("*"))
			n = int(a.substr(a.find("*") + 1))
		for k in n:
			deck.append(id)
	for d in _list("DROP"):
		deck = deck.filter(func(c): return c != d)
	var wins := 0.0
	var tot := 0
	var per := {}
	var drawn := {}
	var played_w := {}
	var rounds_sum := 0
	var sown := 0
	for ri in rivals.size():
		for k in N:
			var R = B.new()
			R.level = level
			R.player_arch = band
			R.setup(52000 + k * 13 + ri, rivals[ri], deck.duplicate())
			var g := 0
			var used := {}
			while R.phase != "over" and g < 60:
				g += 1
				var p0 := plays.duplicate()
				_plan(R, 0)
				if R.phase == "patches":
					R.end_patches()
					continue
				turns += 1
				wasted += int(R.side[0].water)
				for id in plays.keys():
					if int(plays[id]) > int(p0.get(id, 0)):
						used[id] = true
				R.end_planting()
			var won: float = 1.0 if R.winner == 0 else (0.5 if R.winner == 2 else 0.0)
			wins += won
			tot += 1
			rounds_sum += R.round_i
			per[rivals[ri]] = float(per.get(rivals[ri], 0.0)) + won
			var seen := {}
			for line in R.rec:
				var t := str(line)
				if t.begins_with("ROUND") and t.find("hand you: ") >= 0:
					var h := t.substr(t.find("hand you: ") + 10)
					h = h.substr(0, h.find(" | rival:"))
					for c in h.split(", "):
						seen[c] = true
				elif t.begins_with("  you ") and policy == "stock":
					var parts := t.substr(6).split(" ")
					if t.find("-> bank") < 0:
						used[parts[0]] = true
					else:
						banks[parts[0]] = int(banks.get(parts[0], 0)) + 1
				if t.begins_with("  you sow_") and t.find("-> bank") < 0:
					sown += 1
			for c in seen.keys():
				drawn[c] = int(drawn.get(c, 0)) + 1
			for c in used.keys():
				var pw: Array = played_w.get(c, [0, 0.0])
				played_w[c] = [pw[0] + 1, pw[1] + won]
	var cards := {}
	var ids := {}
	for c in deck:
		ids[c] = true
	for c in drawn.keys():
		ids[c] = true
	for c in ids.keys():
		var pw: Array = played_w.get(c, [0, 0.0])
		cards[c] = {"copies": deck.count(c), "drawn": float(drawn.get(c, 0)) / tot, "played_matches": float(pw[0]) / tot,
			"plays": float(plays.get(c, 0)) / tot, "banks": float(banks.get(c, 0)) / tot,
			"wr_played": (pw[1] * 100.0 / pw[0]) if pw[0] > 0 else -1.0}
	var pr := {}
	for rv in rivals:
		pr[rv] = float(per.get(rv, 0.0)) * 100.0 / N
	var out := {"band": band, "lay": "wide" if wide else "tall", "policy": policy, "mute": ",".join(mute.keys()),
		"add": OS.get_environment("ADD"), "drop": OS.get_environment("DROP"), "patches": B.PATCHES, "level": level,
		"n": tot, "win": wins * 100.0 / tot, "per": pr, "rounds": float(rounds_sum) / tot,
		"sown_per_match": float(sown) / tot, "water_wasted_per_turn": float(wasted) / maxi(turns, 1), "cards": cards}
	print("JSON " + JSON.stringify(out))
	quit()
