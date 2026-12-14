extends SceneTree
## Balance harness for the Card Run battle (balance thread, 10 Dec).
## Every band plays every band from BOTH seats with the same greedy bot, so the numbers measure the
## decks and rules, not bot smarts or who plans second.
##
## Run: XDG_DATA_HOME=/tmp/x godot --headless --path . -s tests/balance_sim.gd -- [n=200] [rules=res://...] [owned=1] [csv=/tmp/out.csv]
##   n      games per seat per pairing (total per pairing = 2n)
##   rules  a rules script to test (a patched copy of battle_rules.gd), default the real one
##   owned  1 = both sides own pitcher + dandelion, 0 = swapped to fern/thistle
##
## Reports: band vs band matrix, seat edge (side 1 plans after seeing side 0), match length, draws,
## fight timeouts, Overgod rate, per card play rate and win rate when played, per species survival.

var B
## The garden plant each band brings as its Headliner when hl=1 (or hl=2 for a big one), side 0 only.
const HL_SP := {"doom": "pitcher", "pit": "thistle", "epic": "rose", "grim": "nightshade"}
var args := {"seat0": "0", "s0": "2", "only": "", "hl": "0", "tiles": "1", "weather": "1", "n": "200", "rules": "res://scripts/battle/battle_rules.gd", "owned": "1", "csv": ""}

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	B = _load_rules(args.rules)
	var n := int(args.n)
	var owned: Array = B.SWAP.keys() if args.owned == "1" else []
	var archs: Array = B.ARCHETYPES.keys()
	var win := {}        # "a|b" -> wins of a (a on either seat)
	var games := {}
	var seat_w := [0, 0]
	var draws := 0
	var tot := 0
	var rounds_sum := 0
	var fights := 0
	var timeouts := 0
	var round_draws := 0
	var hp_rounds := 0     # rounds decided on health with both sides standing
	var ticks_sum := 0
	var god := {}          # arch -> overgod wins
	var arch_games := {}
	var card_play := {}    # card -> [times played, games with it played, wins in those games]
	var card_avail := {}   # card -> games where the deck had it
	var sp_seen := {}      # species -> [fought, survived]
	var stage_max := {}    # arch -> max stage histogram
	var mlen := {}         # rounds -> count
	var sweeps := 0
	var god_reach := {}  # arch -> [God in wins, God in losses, wins, losses]
	for a0 in B.ARCHETYPES.keys():
		god_reach[a0] = [0, 0, 0, 0]
	var wxs := {}   # weather -> {rounds, ticks, arch -> [rounds, wins]}
	var tocc := {}  # tile -> [rounds with one occupant, occupant won]
	var comebacks := 0
	var emp := {}          # arch -> [plan rounds, empty at start of planting, empty going into fight, hand cards, dead cards]
	var dead_ids := {}
	for a in archs:
		god[a] = 0
		arch_games[a] = 0
		stage_max[a] = [0, 0, 0, 0, 0, 0]
		emp[a] = [0, 0, 0, 0, 0, 0]
	var seed := 1
	for a in archs:
		for b in archs:
			var key: String = "%s|%s" % [a, b]
			win[key] = 0
			games[key] = 0
			for seat in ([0] if args.seat0 == "1" else [0, 1]):
				for k in n:
					seed += 1
					var decks := [B.archetype_deck(a, owned), B.archetype_deck(b, owned)]
					if seat == 1:
						decks = [decks[1], decks[0]]
					var r := _match(seed * 7919, decks, [a, b] if seat == 0 else [b, a])
					var a_side: int = seat
					games[key] += 1
					tot += 1
					if r.winner == a_side:
						win[key] += 1
					if r.winner == 2:
						draws += 1
					elif a != b or true:
						if r.winner < 2:
							seat_w[r.winner] += 1
					rounds_sum += r.rounds
					var sc: Array = r.score
					if mini(sc[0], sc[1]) == 0 and r.overgod < 0:
						sweeps += 1
					if r.first_round_winner < 2 and r.winner < 2 and r.first_round_winner != r.winner:
						comebacks += 1
					mlen[r.rounds] = mlen.get(r.rounds, 0) + 1
					fights += r.fights
					timeouts += r.timeouts
					round_draws += r.round_draws
					hp_rounds += r.hp_rounds
					ticks_sum += r.ticks
					var names := [a, b] if seat == 0 else [b, a]
					for e in r.wx:
						if not wxs.has(e[0]):
							wxs[e[0]] = {"rounds": 0, "ticks": 0}
						var wd: Dictionary = wxs[e[0]]
						wd.rounds += 1
						wd.ticks += e[2]
						for s2 in 2:
							var an: String = names[s2]
							if not wd.has(an):
								wd[an] = [0, 0]
							wd[an][0] += 1
							if e[1] == s2:
								wd[an][1] += 1
					for e in r.tile_occ:
						if not tocc.has(e[0]):
							tocc[e[0]] = [0, 0]
						tocc[e[0]][0] += 1
						if e[1] == e[2]:
							tocc[e[0]][1] += 1
					for s in 2:
						var ar: String = names[s]
						arch_games[ar] += 1
						if r.overgod == s:
							god[ar] += 1
						stage_max[ar][r.max_stage[s]] += 1
						if r.max_stage[s] >= 5:
							god_reach[ar][0 if r.winner == s else 1] += 1
						god_reach[ar][2 if r.winner == s else 3] += 1
						emp[ar][0] += r.plan_rounds
						emp[ar][5] += 1
						emp[ar][1] += r.empty_start[s]
						emp[ar][2] += r.empty_fight[s]
						emp[ar][3] += r.hand_cards[s]
						emp[ar][4] += r.dead_cards[s]
						for c in r.dead_ids[s]:
							dead_ids[c] = dead_ids.get(c, 0) + r.dead_ids[s][c]
						var won: bool = r.winner == s
						var seen := {}
						for c in decks[s]:
							seen[c] = true
						for c in seen:
							card_avail[c] = card_avail.get(c, 0) + 1
						for c in r.played[s]:
							if not card_play.has(c):
								card_play[c] = [0, 0, 0]
							card_play[c][0] += r.played[s][c]
							card_play[c][1] += 1
							if won:
								card_play[c][2] += 1
						for sp in r.fought[s]:
							if not sp_seen.has(sp):
								sp_seen[sp] = [0, 0]
							sp_seen[sp][0] += r.fought[s][sp][0]
							sp_seen[sp][1] += r.fought[s][sp][1]
	# ---------------------------------------------------------------- report
	print("\n== Band vs band (row band's win %%, both seats, %d games per cell) ==" % (2 * n))
	var hdr := "%-6s" % ""
	for b in archs:
		hdr += "%7s" % b
	print(hdr + "    avg")
	for a in archs:
		var line := "%-6s" % a
		var s := 0.0
		var cnt := 0
		for b in archs:
			var p: float = 100.0 * win["%s|%s" % [a, b]] / games["%s|%s" % [a, b]]
			line += "%6.0f%%" % p
			if a != b:
				s += p
				cnt += 1
		print(line + "  %4.0f%%" % (s / cnt))
	print("\nSeat edge: side 0 (plans first) won %d, side 1 (plans second, sees side 0) won %d, draws %d of %d (%.1f%%)" % [seat_w[0], seat_w[1], draws, tot, 100.0 * draws / tot])
	print("Match length: avg %.2f fights; " % (float(rounds_sum) / tot) + str(mlen) + "; 3-0 sweeps %.1f%%, won after losing round 1 %.1f%%" % [100.0 * sweeps / tot, 100.0 * comebacks / tot])
	print("Fights: %d, avg %.1f ticks, timeouts at MAX_TICKS %.1f%%, rounds drawn %.1f%%, decided on health with both standing %.1f%%" % [
		fights, float(ticks_sum) / fights, 100.0 * timeouts / fights, 100.0 * round_draws / fights, 100.0 * hp_rounds / fights])
	var gl := "Overgod wins per band's games:"
	for a in archs:
		gl += "  %s %.1f%%" % [a, 100.0 * god[a] / arch_games[a]]
	print(gl)
	for a in archs:
		print("  max stage reached, %s: %s" % [a, str(stage_max[a])])
	var gr: Array = god_reach["doom"]
	print("Doom reached God in %.1f%% of its wins and %.1f%% of its losses (%.1f%% of all doom games)" % [100.0 * gr[0] / maxi(gr[2], 1), 100.0 * gr[1] / maxi(gr[3], 1), 100.0 * (gr[0] + gr[1]) / maxi(gr[2] + gr[3], 1)])
	print("\n== Weather (rounds, avg ticks, each band's round win %) ==")
	for wk in wxs:
		var wd: Dictionary = wxs[wk]
		var ln := "  %-8s rounds %6d  ticks %4.1f " % [wk, wd.rounds, float(wd.ticks) / wd.rounds]
		for a in archs:
			if wd.has(a):
				ln += "  %s %4.1f%%" % [a, 100.0 * wd[a][1] / wd[a][0]]
		print(ln)
	print("\n== Tiles: when only one side has a fighter on the tile, that side's round win % ==")
	for tk in tocc:
		print("  %-10s rounds %6d  occupant won %5.1f%%" % [tk, tocc[tk][0], 100.0 * tocc[tk][1] / tocc[tk][0]])
	print("\n== Empty gardens and dead cards (per planting phase) ==")
	for a in archs:
		var e: Array = emp[a]
		print("  %-5s empty garden at planting (round 2+) %5.1f%%  still empty at FIGHT %5.1f%%  hand cards with no legal target %5.1f%%" % [
			a, 100.0 * e[1] / e[0], 100.0 * e[2] / e[0], 100.0 * e[4] / maxi(e[3], 1)])
	var dl := "  dead-in-hand counts:"
	for c in dead_ids:
		dl += " %s %d," % [c, dead_ids[c]]
	print(dl)
	print("\n== Cards (played = avg plays per game that had it in the deck; win%% = win rate of games where it was played) ==")
	var ids: Array = card_avail.keys()
	ids.sort()
	for c in ids:
		var cp: Array = card_play.get(c, [0, 0, 0])
		print("  %-20s in %6d games  played %.2f/game  used in %5.1f%%  win%% when used %5.1f" % [c, card_avail[c],
			float(cp[0]) / card_avail[c], 100.0 * cp[1] / card_avail[c], 100.0 * cp[2] / maxi(cp[1], 1)])
	print("\n== Species survival per fight ==")
	for sp in sp_seen:
		print("  %-16s fights %7d  survived %5.1f%%" % [sp, sp_seen[sp][0], 100.0 * sp_seen[sp][1] / sp_seen[sp][0]])
	if args.csv != "":
		var f := FileAccess.open(args.csv, FileAccess.WRITE)
		f.store_line("a,b,win_pct")
		for a in archs:
			for b in archs:
				f.store_line("%s,%s,%.1f" % [a, b, 100.0 * win["%s|%s" % [a, b]] / games["%s|%s" % [a, b]]])
	quit()

## Loads the rules with two harness hooks patched in at runtime (the real file is untouched):
## a band per side (arch_of) and greedy smarts for both bots.
func _load_rules(path: String):
	var src := FileAccess.get_file_as_string(path)
	src = src.replace("func arch_of(s: int) -> String:\n", "var side_arch := [\"\", \"\"]\nfunc arch_of(s: int) -> String:\n\tif side_arch[s] != \"\":\n\t\treturn side_arch[s]\n")
	src = src.replace("var smarts: int = RIVALS[rival].smarts if s == 1 else 2", "var smarts: int = 2 if s != 0 else HARNESS_S0")
	src = src.replace("const COLS := 5\n", "const COLS := 5\nconst HARNESS_S0 := %d\n" % int(args.s0))
	var gs := GDScript.new()
	gs.source_code = src
	var err := gs.reload()
	assert(err == OK, "rules did not compile")
	return gs

func _match(sd: int, decks: Array, archs2: Array = ["", ""]) -> Dictionary:
	var b = B.new()
	if "side_arch" in b:
		b.side_arch = archs2.duplicate()
		b.player_arch = archs2[0]
	var hl := {}
	if args.hl != "0":
		hl = {"sp": HL_SP[archs2[0]], "big": args.hl == "2"}
	if hl.is_empty():
		b.setup(sd, "vex", decks[0])
	else:
		b.setup(sd, "vex", decks[0], [], hl)   # both bots greedy (patched above)
	if args.tiles == "0" and "tiles" in b:
		for tp in b.tiles.keys():
			if b.tiles[tp] != "altar":
				b.tiles.erase(tp)
	b.side[1] = b._new_side(decks[1])
	b._draw(1, B.HAND_START)
	b.side[1].water = b.water_for(0)
	var r := {"fights": 0, "timeouts": 0, "round_draws": 0, "hp_rounds": 0, "ticks": 0,
		"played": [{}, {}], "fought": [{}, {}], "max_stage": [0, 0],
		"empty_start": [0, 0], "empty_fight": [0, 0], "dead_cards": [0, 0], "hand_cards": [0, 0], "dead_ids": [{}, {}], "plan_rounds": 0, "first_round_winner": 2, "wx": [], "tile_occ": []}
	var guard := 0
	while b.phase != "over" and guard < 12:
		guard += 1
		r.plan_rounds += 1
		for s in 2:
			if r.fights > 0 and _fighters(b, s) == 0:
				r.empty_start[s] += 1
			for c in b.side[s].hand:
				r.hand_cards[s] += 1
				if not _has_target(b, s, c):
					r.dead_cards[s] += 1
					r.dead_ids[s][c] = r.dead_ids[s].get(c, 0) + 1
		for s in 2:
			var before: Array = b.side[s].hand.duplicate()
			b.bot_plan(s)
			var after: Array = b.side[s].hand.duplicate()
			for c in after:
				before.erase(c)
			for c in before:
				r.played[s][c] = r.played[s].get(c, 0) + 1
		for s in 2:
			if _fighters(b, s) == 0:
				r.empty_fight[s] += 1
		var pre := [{}, {}]
		for s in 2:
			for p in b.plants(s):
				var c: Dictionary = b.at(s, p)
				pre[s][p] = c.sp if c.sp2 == "" else "%s+%s" % [c.sp, c.sp2]
				r.max_stage[s] = maxi(r.max_stage[s], int(c.stage))
		if args.weather == "0":
			b.weather = "clear"
		var wx: String = str(b.get("weather")) if "weather" in b else "clear"
		var occ := {}
		if "tiles" in b:
			for tp in b.tiles:
				var tk: String = b.tiles[tp]
				var o := [false, false]
				for s in 2:
					var c: Dictionary = b.at(s, tp)
					o[s] = not c.is_empty() and not B.is_flower(c.sp)
				occ[tk] = o
		b.fight()
		r.fights += 1
		var rw := int(b.last_round.winner)
		r.wx.append([wx, rw, int(b.last_round.ticks)])
		for tk in occ:
			if occ[tk][0] != occ[tk][1]:
				r.tile_occ.append([tk, 0 if occ[tk][0] else 1, rw])
		if r.fights == 1:
			r.first_round_winner = int(b.last_round.winner)
		var lr: Dictionary = b.last_round
		r.ticks += int(lr.ticks)
		if int(lr.ticks) >= B.MAX_TICKS:
			r.timeouts += 1
		if int(lr.winner) == 2:
			r.round_draws += 1
		for s in 2:
			for p in pre[s]:
				var sp: String = pre[s][p]
				if B.is_flower(sp.split("+")[0]):
					continue
				if not r.fought[s].has(sp):
					r.fought[s][sp] = [0, 0]
				r.fought[s][sp][0] += 1
				if not b.at(s, p).is_empty():
					r.fought[s][sp][1] += 1
		# both standing at the end = decided on health
		var standing := [false, false]
		for s in 2:
			for p in b.plants(s):
				if not B.is_flower(b.at(s, p).sp):
					standing[s] = true
		if standing[0] and standing[1]:
			r.hp_rounds += 1
		for s in 2:
			for p in b.plants(s):
				r.max_stage[s] = maxi(r.max_stage[s], int(b.at(s, p).stage))
	r.winner = b.winner
	r.overgod = b.overgod
	r.rounds = r.fights
	r.score = b.score.duplicate()
	return r

func _fighters(b, s: int) -> int:
	var n := 0
	for p in b.plants(s):
		if not B.is_flower(b.at(s, p).sp):
			n += 1
	return n

## Could this card be played anywhere if water were no object?
func _has_target(b, s: int, id: String) -> bool:
	var w: int = b.side[s].water
	b.side[s].water = 99
	var ok: bool = not b.targets(s, id).is_empty()
	b.side[s].water = w
	return ok
