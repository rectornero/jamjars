extends SceneTree
## CHOIR card usefulness (21 Dec, Nero: "Do test runs to see if any card is useless to achieve victory").
## One Choir player (the greedy bot, smarts 2, as AUTO plays) vs the four rivals on Normal, on the board people
## play (LAY=wide: 8 lanes x 2 rows with the shared middle row; LAY=tall: the upright 5 x 3).
## Prints one line per match, so a script can sum them up:
##   M <won 1/0.5/0> <rival> <rounds> | deck id:n,... | drawn id,... | played id:n,...
## Modes (env MODE):
##   deck   (default) one deck, DECK = comma list (default: the Choir starter). Extra knobs:
##          NOPLAY=id[,id]  the player never plays these cards (they stay in hand as dead cards); compared with
##                          the same seeds without NOPLAY this is what PLAYING the card is worth, deck unchanged.
##          ADD=id[,id]     add these cards to the deck (power test, size and rarity caps ignored).
##          SPELL_K=x       the player bot scores its spells (not plants, not the leader) x times as high.
##          LEADER_K=x      same for the leader card.
##   random  every match a fresh deck: the starter with SWAPS (default 6) random card swaps from the Choir pool
##          (legal: 16-20 cards, max 2 copies, 2 Gold, 1 Thorn). Seeds by match, so runs split by SEED0.
## Env: N (matches per rival, default 100), SEED0 (default 70000), PATCHES=1 (the patch switch on), LEVEL (1),
##   SET="NAME=value;..." (tune a static var of battle_rules for the run), COST="id=n,..." (try water costs).
## Run: MODE=deck NOPLAY=sow_hush_tulip N=300 LAY=wide godot --headless --path . -s tests/choir_card_sim.gd
const POOL := ["sow_daisy", "sow_rose", "sow_flytrap", "sow_clover", "sow_bellflower", "sow_hush_tulip", "sow_ballad_iris",
	"anthem", "baptise", "choir_harmony", "chorus_line", "seed_burst", "standing_ovation",
	"xp_setlist", "xp_lullaby", "xp_verse", "xp_chorus", "xp_bridge", "xp_match_point",
	"dc_reprise", "dc_last_note", "dc_cover_version", "dc_backing_vocals", "dc_reunion_tour"]

func _rare(B, id: String) -> String:
	return str(B.RARITY.get(id, "common"))

func _legal_add(B, d: Array, id: String) -> bool:
	if d.count(id) >= 2:
		return false
	var r := _rare(B, id)
	if r == "gold":
		var n := 0
		for c in d:
			if _rare(B, c) == "gold":
				n += 1
		return n < 2
	if r == "thorn":
		for c in d:
			if _rare(B, c) == "thorn":
				return false
	return true

func _random_deck(B, base: Array, swaps: int, rng: RandomNumberGenerator) -> Array:
	var d := base.duplicate()
	# fill to 20 first, then swap
	var guard := 0
	while d.size() < 20 and guard < 200:
		guard += 1
		var id: String = POOL[rng.randi_range(0, POOL.size() - 1)]
		if _legal_add(B, d, id):
			d.append(id)
	for k in swaps:
		guard = 0
		while guard < 200:
			guard += 1
			var out_i := rng.randi_range(0, d.size() - 1)
			var t := d.duplicate()
			t.remove_at(out_i)
			var id: String = POOL[rng.randi_range(0, POOL.size() - 1)]
			if id != d[out_i] and _legal_add(B, t, id):
				t.append(id)
				d = t
				break
	return d

## The player's next move: Rules.best_move(0, 2) with the NOPLAY ban and the spell weight (leaders last,
## as the bot does when Rules.LEADERS_LAST is on).
func _move(R, ban: Array, spell_k: float, leader_k: float) -> Dictionary:
	if R.LEADERS_LAST:
		var bm := _move_of(R, ban, spell_k, leader_k, false)
		return bm if not bm.is_empty() else _move_of(R, ban, spell_k, leader_k, true)
	return _move_of(R, ban, spell_k, leader_k, null)

func _move_of(R, ban: Array, spell_k: float, leader_k: float, leaders) -> Dictionary:
	var best := {}
	var best_v := -1.0
	var sd: Dictionary = R.side[0]
	for i in sd.hand.size():
		var id: String = sd.hand[i]
		if id in ban:
			continue
		if leaders != null and id.begins_with("ld_") != bool(leaders):
			continue
		for p in R.targets(0, id):
			var v: float = R._value(0, id, p)
			var dir: bool = R.direct(0, id, p)
			if dir:
				for cb in R.combos_of(id):
					var other: String = cb.b if cb.a == id else cb.a
					if other in R.side[0].get("rplayed", []) and not (str(cb.id) in R.side[0].get("combos_done", [])):
						v += 6.0
					elif other in R.side[0].hand and R.cost(id) + R.cost(other) <= int(R.side[0].water):
						v += 2.5
				if id.begins_with("ld_"):
					v *= leader_k
				elif not id.begins_with("sow_") and not id.begins_with("pt_"):
					v *= spell_k
			if v > best_v:
				best_v = v
				best = {"i": i, "p": p}
	if best.is_empty() or best_v <= 0.0:
		return {}
	return best

func _init() -> void:
	var B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	var wide := OS.get_environment("LAY") != "tall"
	B.ROWS = 2 if wide else 3
	B.COLS = (int(OS.get_environment("COLS")) if OS.get_environment("COLS") != "" else 8) if wide else 5
	B.SHARED = wide
	B.PATCHES = OS.get_environment("PATCHES") == "1"
	B.WINS = 3
	B.FIRST_TO_5 = false
	# SET="NAME=value;NAME2=value": tune a static var of the rules for a test run
	for kv in OS.get_environment("SET").split(";", false):
		var parts := kv.split("=")
		var v: Variant = parts[1]
		if parts[1].is_valid_int():
			v = int(parts[1])
		elif parts[1].is_valid_float():
			v = float(parts[1])
		elif parts[1] in ["true", "false"]:
			v = parts[1] == "true"
		B.set(parts[0], v)
	# COST="id=n,id=n": try water costs (Rules.COST_TUNE)
	for kv in OS.get_environment("COST").split(",", false):
		var cp := kv.split("=")
		B.COST_TUNE[cp[0]] = int(cp[1])
	var mode := OS.get_environment("MODE") if OS.get_environment("MODE") != "" else "deck"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 100
	var seed0 := int(OS.get_environment("SEED0")) if OS.get_environment("SEED0") != "" else 70000
	var level := int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 1
	var swaps := int(OS.get_environment("SWAPS")) if OS.get_environment("SWAPS") != "" else 6
	var ban: Array = []
	if OS.get_environment("NOPLAY") != "":
		ban = Array(OS.get_environment("NOPLAY").split(","))
	var spell_k := float(OS.get_environment("SPELL_K")) if OS.get_environment("SPELL_K") != "" else 1.0
	var leader_k := float(OS.get_environment("LEADER_K")) if OS.get_environment("LEADER_K") != "" else 1.0
	var base: Array = B.archetype_deck("epic", B.SWAP.keys())
	if OS.get_environment("DECK") != "":
		base = Array(OS.get_environment("DECK").split(","))
	if OS.get_environment("ADD") != "":
		for id in OS.get_environment("ADD").split(","):
			base.append(id)
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var drng := RandomNumberGenerator.new()
	var wins := 0.0
	var tot := 0
	for k in N:
		for ri in 4:
			var sd_seed := seed0 + k * 13 + ri
			var deck: Array = base
			if mode == "random":
				drng.seed = sd_seed * 7 + 3
				deck = _random_deck(B, base, swaps, drng)
			var R = B.new()
			R.level = level
			R.player_arch = "epic"
			R.setup(sd_seed, rivals[ri], deck.duplicate())
			var g := 0
			while R.phase != "over" and g < 80:
				g += 1
				var guard := 0
				while guard < 30:
					guard += 1
					var bm := _move(R, ban, spell_k, leader_k)
					if bm.is_empty():
						break
					R.play(0, bm.i, bm.p)
				if R.phase == "patches":
					R.end_patches()
					continue
				R.end_planting()
			var won: float = 1.0 if R.winner == 0 else (0.5 if R.winner == 2 else 0.0)
			wins += won
			tot += 1
			var seen := {}
			var used := {}
			for line in R.rec:
				var t := str(line)
				if t.begins_with("ROUND") and t.find("hand you: ") >= 0:
					var h := t.substr(t.find("hand you: ") + 10)
					h = h.substr(0, h.find(" | rival:"))
					for c in h.split(", "):
						seen[c] = true
				elif t.begins_with("  you "):
					var parts := t.substr(6).split(" ")
					if t.find("-> bury") < 0 and t.find("-> bank") < 0:
						used[parts[0]] = int(used.get(parts[0], 0)) + 1
				elif t.begins_with("  PATCH you "):
					var pid := ""
					for pc in B.PATCH_CARDS:
						if t.find(str(B.PATCH_CARDS[pc].name)) >= 0:
							pid = pc
					if pid != "":
						used[pid] = 1
			var dc := {}
			for c in deck:
				dc[c] = int(dc.get(c, 0)) + 1
			var ds: Array = []
			for c in dc:
				ds.append("%s:%d" % [c, dc[c]])
			var us: Array = []
			for c in used:
				us.append("%s:%d" % [c, used[c]])
			print("M %s %s %d | %s | %s | %s" % [str(won), rivals[ri], R.round_i, ",".join(ds), ",".join(seen.keys()), ",".join(us)])
	print("TOTAL %s %s ban=%s k=%.2f lk=%.2f patches=%s | win %.2f%% of %d" % [mode, "wide" if wide else "tall", ",".join(ban), spell_k, leader_k,
		str(B.PATCHES), wins * 100.0 / tot, tot])
	quit()
