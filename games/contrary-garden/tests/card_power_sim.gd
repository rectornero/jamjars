extends SceneTree
## Card power in the duel meta (balance thread, Nero 15 Dec 10:41: rarity follows strength).
## One player band vs all four rivals on Normal, both bots greedy. Prints the band's win rate, and for every
## card in its deck: matches where it was drawn / played and the win rate in each.
## Env: BAND (doom|pit|epic|grim), N (matches per rival, default 150), DROP (card id: both copies leave the deck,
## for ablation: win-rate drop = how much the card is worth over an average card), RULES (res:// path).
## Run: BAND=doom N=200 godot --headless --path . -s tests/card_power_sim.gd
func _init() -> void:
	var rp := OS.get_environment("RULES")
	var B = load(rp if rp != "" else "res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	# BOARD=wide (default since 21 Dec): the board players get on PC and sideways phones (2 rows a side, shared
	# middle row, 8 lanes, first to 3 wins). BOARD=tall: the old upright 3x5 board the earlier sims used.
	var board := OS.get_environment("BOARD") if OS.get_environment("BOARD") != "" else "wide"
	B.ROWS = 2 if board == "wide" else 3
	B.COLS = 8 if board == "wide" else 5
	B.SHARED = board == "wide"
	B.WINS = 3 if board == "wide" else 0
	B.FIRST_TO_5 = false
	var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "doom"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 150
	var drop := OS.get_environment("DROP")
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var deck: Array = B.archetype_deck(band, B.SWAP.keys())
	var full: Array = deck.duplicate()
	if drop != "":
		deck = deck.filter(func(c): return c != drop)
	var wins := 0.0
	var tot := 0
	var drawn := {}
	var played := {}
	for ri in 4:
		for k in N:
			var R = B.new()
			R.level = 1
			R.player_arch = band
			R.setup(52000 + k * 13 + ri, rivals[ri], deck.duplicate())
			var g := 0
			while R.phase != "over" and g < 60:
				g += 1
				R.bot_plan(0)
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
						used[parts[0]] = true
			for c in seen.keys():
				var d: Array = drawn.get(c, [0, 0.0])
				drawn[c] = [d[0] + 1, d[1] + won]
			for c in used.keys():
				var d: Array = played.get(c, [0, 0.0])
				played[c] = [d[0] + 1, d[1] + won]
	print("BAND %s DROP %s | win %.1f%% of %d" % [band, drop if drop != "" else "-", wins * 100.0 / tot, tot])
	var ids := {}
	for c in full:
		ids[c] = true
	for c in ids.keys():
		var d: Array = drawn.get(c, [0, 0.0])
		var p: Array = played.get(c, [0, 0.0])
		var cost := int(B.card(c).get("cost", 0)) if B.has_method("card") else 0
		print("  %-22s x%d cost %d | drawn %3d%% wr %4.1f | played %3d%% wr %4.1f" % [c, full.count(c), cost,
			d[0] * 100 / tot, d[1] * 100.0 / maxi(d[0], 1), p[0] * 100 / tot, p[1] * 100.0 / maxi(p[0], 1)])
	quit()
