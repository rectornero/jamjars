extends SceneTree
## Deck builder rules (Nero 15 Dec 00:02-00:03): 16-20 cards, 2 copies, up to 3 borrowed from other
## bands; Duels play the saved deck; a deck with 3 borrowed cards runs whole matches for every band.
const B := preload("res://scripts/battle/battle_rules.gd")
const DB := preload("res://scripts/ui/deck_builder.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1
func _init() -> void:
	var save := {}
	for b in DB.BANDS:
		var st: Array = DB.deck_for(save, b)
		ok(st == B.archetype_deck(b, B.SWAP.keys()), b + ": no saved deck = the starter")
		ok(DB.valid(save, b, st) == "", b + ": starter is valid (%d cards)" % st.size())
		ok(DB.borrowed(b, st) == 0, b + ": starter borrows nothing")
	var d: Array = B.archetype_deck("doom", B.SWAP.keys())
	ok(DB.valid(save, "doom", d.slice(0, 15)) != "", "15 cards is too few")
	var three := d.duplicate()
	three.append("sow_fern")
	ok(DB.valid(save, "doom", three) != "", "3 copies refused")
	var bor: Array = d.slice(0, 17)
	bor.append_array(["mosh", "frost", "anthem"])
	ok(DB.valid(save, "doom", bor) == "" and DB.borrowed("doom", bor) == 3, "3 borrowed cards are fine")
	var four: Array = d.slice(0, 16)
	four.append_array(["mosh", "frost", "anthem", "reaper"])
	ok(DB.valid(save, "doom", four) != "", "4 borrowed refused")
	ok(DB.valid(save, "doom", d.slice(0, 19) + ["no_such_card"]) != "", "unknown card refused")
	save["decks"] = {"doom": bor}
	ok(DB.deck_for(save, "doom") == bor, "a valid saved deck is played")
	save["decks"] = {"doom": four}
	ok(DB.deck_for(save, "doom") == B.archetype_deck("doom", B.SWAP.keys()), "an invalid saved deck falls back to the starter")
	# 17 Dec: a saved deck with B-Sides cards you don't own keeps your other picks (missing ones swapped for starter cards)
	if B.EXPANSION:
		var xs: Array = d.slice(0, 16) + ["xp_seed_vault", "xp_rain_barrel"]
		var sv := {"decks": {"doom": xs}, "bsides": []}
		var got: Array = DB.deck_for(sv, "doom")
		ok(DB.valid(sv, "doom", got) == "" and not "xp_seed_vault" in got and got.size() == xs.size(), "unowned B-Sides swapped out, deck kept valid")
		ok(got.slice(0, 16) == d.slice(0, 16), "the owned picks stay")
		sv["bsides"] = ["xp_seed_vault", "xp_rain_barrel"]
		ok(DB.deck_for(sv, "doom") == xs, "once pulled, the saved deck comes back whole")
	# 15 Dec rarity caps: Gold at most 2 copies, Thorn 1
	var dg: Array = B.archetype_deck("pit", B.SWAP.keys()).slice(0, 17) + ["overgrow"]
	ok(DB.valid({}, "pit", dg).contains("Gold"), "a third Gold copy refused")
	var dt: Array = B.archetype_deck("pit", B.SWAP.keys()).slice(0, 17) + ["standing_ovation"]
	ok(DB.valid({}, "pit", dt).contains("Thorn"), "a second Thorn refused")
	# whole matches with 3 borrowed cards, every band vs every rival
	var others := {"doom": ["mosh", "frost", "anthem"], "pit": ["ripen", "reaper", "seed_burst"],
		"epic": ["fuse", "ripen", "uproot"], "grim": ["graft", "stage_dive", "chorus_line"]}
	for b in DB.BANDS:
		var dk: Array = B.archetype_deck(b, B.SWAP.keys()).slice(0, 17) + others[b]
		ok(DB.valid({}, b, dk) == "", b + ": test deck valid")
		var w := 0
		var played := 0
		for k in 24:
			var r = B.new()
			r.player_arch = b
			r.setup(500 + k * 13, B.RIVALS.keys()[k % B.RIVALS.size()], dk.duplicate())
			var guard := 0
			while r.phase != "over" and guard < 12:
				guard += 1
				for id in r.side[0].hand:
					if id in others[b]:
						played += 1
				r.bot_plan(0)
				r.end_planting()
			if r.phase != "over":
				ok(false, "%s match %d ends" % [b, k])
			if r.winner == 0:
				w += 1
		print("%s with 3 borrowed: won %d/24, borrowed cards seen in hand %d" % [b, w, played])
		ok(played > 0, b + ": borrowed cards reach the hand")
	print("deck_builder_test: %d failures" % fails)
	quit(fails)
