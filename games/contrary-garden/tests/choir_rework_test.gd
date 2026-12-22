extends SceneTree
## Choir card rework (22 Dec, Nero "A: Rework them, then rebalance"): every reworked card does what its new text
## says, on the sideways board (8 lanes x 2 rows, shared middle row), and the texts quote the tunables.
## Worth numbers: tests/choir_card_sim.gd. Run: godot --headless --path . -s tests/choir_rework_test.gd
var B
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL %s" % what)

func fresh() -> Object:
	var R = B.new()
	R.level = 1
	R.player_arch = "epic"
	R.setup(777, "grimgor", B.archetype_deck("epic", B.SWAP.keys()))
	for s in 2:
		for q in R.plants(s):
			R.put(s, q, {})
		R.side[s].water = 20
		R.side[s].graves.clear()
		R.side[s].weeds.clear()
	R.side[0].hand = []
	R.side[1].hand.clear()
	R.tiles.clear()
	return R

func playc(R, id: String, p: Vector2i, s := 0) -> String:
	if not (id in R.side[s].hand):
		R.side[s].hand.append(id)
	return R.play(s, R.side[s].hand.find(id), p)

func plant(R, s: int, p: Vector2i, sp: String, stage := 0) -> Dictionary:
	var c: Dictionary = R._new_plant(sp)
	c.stage = stage
	R.put(s, p, c)
	return c

func txt(id: String) -> String:
	return str(B.card(id).get("text", B.card(id).get("help", "")))

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	B.ROWS = 2
	B.COLS = 8
	B.SHARED = true
	var back: int = B.ROWS - 1
	var R
	var st: Dictionary
	# costs
	for pair in [["anthem", 0], ["baptise", 0], ["sow_hush_tulip", 0], ["sow_ballad_iris", 0], ["xp_verse", 0], ["xp_match_point", 0],
			["xp_lullaby", 1], ["xp_bridge", 1], ["choir_harmony", 2], ["sow_rose", 3], ["sow_daisy", 2]]:
		ok(B.cost(pair[0]) == pair[1], "%s costs %d (got %d)" % [pair[0], pair[1], B.cost(pair[0])])
	ok(B.COST_TUNE.is_empty(), "no sim cost tuning in the game")
	# texts quote the numbers the code uses
	ok(("+%d health here and +%d" % [B.BAPTISE_HP, B.BAPTISE_NEAR]) in txt("baptise"), "baptise text")
	ok(("+%d attack for the rest of the match" % B.ANTHEM_ATK) in txt("anthem"), "anthem text")
	ok(("+%d attack and +%d health for each different kind" % [B.HARMONY_ATK, B.HARMONY_HP]) in txt("choir_harmony")
		and ("up to +%d" % (B.HARMONY_CAP * B.HARMONY_HP)) in txt("choir_harmony"), "harmony text")
	ok(("+%d health for the rest of the match" % B.VERSE_HP) in txt("xp_verse"), "verse text")
	ok(("for %d fights" % B.LULLABY_ROUNDS) in txt("xp_lullaby") and ("wait %d ticks" % B.LULLABY_WAIT) in txt("xp_lullaby"), "lullaby text")
	ok(("+%d attack and +%d health" % [B.BRIDGE_HALF, B.BRIDGE_HALF]) in txt("xp_bridge") and ("+%d and +%d if" % [B.BRIDGE_FULL, B.BRIDGE_FULL]) in txt("xp_bridge"), "bridge text")
	ok(("Any other round: +%d attack" % B.MP_OTHER_ATK) in txt("xp_match_point"), "match point text")
	ok(("+%d attack" % B.ENCORE_ATK) in str(B.PATCH_CARDS["pt_encore"].text), "encore text")
	ok(("+%d health (+%d once it is Grown)" % [B.HUSH_HP, B.HUSH_HP + 1]) in str(B.UNIT["hush_tulip"].help), "hush tulip text")
	ok(("+%d attack" % B.BALLAD_ATK) in str(B.UNIT["ballad_iris"].help), "ballad iris text")
	ok(("+%d attack whenever an ally dies" % B.ROSE_DIVA) in str(B.UNIT["rose"].help), "rose text")
	# Hush Tulip / Ballad Iris: their lane and the lanes beside it, both rows, not two lanes away
	ok("hush" in B.LANE_FLOWERS and "ballad" in B.LANE_FLOWERS, "hush and ballad are lane flowers")
	for f in [["hush_tulip", "hp", B.HUSH_HP], ["ballad_iris", "atk", B.BALLAD_ATK]]:
		R = fresh()
		plant(R, 0, Vector2i(4, 0), "rose")
		plant(R, 0, Vector2i(5, 0), "rose")
		var d0: int = int(R.stats(0, Vector2i(4, 0))[f[1]])
		var f0: int = int(R.stats(0, Vector2i(5, 0))[f[1]])
		plant(R, 0, Vector2i(3, back), f[0])
		st = R.stats(0, Vector2i(4, 0))
		ok(int(st[f[1]]) - d0 == f[2], "%s lifts the diagonal %s by %d (got %d)" % [f[0], f[1], f[2], int(st[f[1]]) - d0])
		ok(int(R.stats(0, Vector2i(5, 0))[f[1]]) == f0, "%s doesn't reach two lanes away" % f[0])
		if f[0] == "ballad_iris":
			ok(bool(st.get("ballad", false)), "ballad iris: full charge at fight start")
	# Baptise: lasts the match, here and on the plants touching it
	R = fresh()
	var b := plant(R, 0, Vector2i(2, 0), "rose")
	var nb := plant(R, 0, Vector2i(3, 0), "rose")
	playc(R, "baptise", Vector2i(2, 0))
	ok(int(b.get("perm_hp", 0)) == B.BAPTISE_HP and int(nb.get("perm_hp", 0)) == B.BAPTISE_NEAR, "baptise health for the match")
	# Anthem: attack for the match and its ultimate at once
	R = fresh()
	var an := plant(R, 0, Vector2i(2, 0), "rose")
	var a0: int = int(R.stats(0, Vector2i(2, 0)).atk)
	playc(R, "anthem", Vector2i(2, 0))
	ok(int(R.stats(0, Vector2i(2, 0)).atk) == a0 + B.ANTHEM_ATK and int(an.charge0) == B.CHARGE_MAX, "anthem attack + ult now")
	# Harmony: two kinds -> +2/+2 on every fighter
	R = fresh()
	plant(R, 0, Vector2i(2, 0), "rose")
	plant(R, 0, Vector2i(5, 0), "daisy")
	var h0: int = int(R.stats(0, Vector2i(5, 0)).hp)
	var at0: int = int(R.stats(0, Vector2i(5, 0)).atk)
	playc(R, "choir_harmony", Vector2i(2, 0))
	st = R.stats(0, Vector2i(5, 0))
	ok(int(st.hp) == h0 + 2 * B.HARMONY_HP and int(st.atk) == at0 + 2 * B.HARMONY_ATK, "harmony +2/+2 with two kinds")
	# Verse: health for the match on the plant and its neighbours
	R = fresh()
	var v := plant(R, 0, Vector2i(2, 0), "rose")
	var vn := plant(R, 0, Vector2i(2, back), "rose")
	playc(R, "xp_verse", Vector2i(2, 0))
	ok(int(v.get("perm_hp", 0)) == B.VERSE_HP and int(vn.get("perm_hp", 0)) == B.VERSE_HP, "verse health for the match")
	# Encore Stage patch: + attack there
	B.PATCHES = true
	R = fresh()
	plant(R, 0, Vector2i(2, 0), "rose")
	var e0: int = int(R.stats(0, Vector2i(2, 0)).atk)
	R.side[0]["patches"] = {Vector2i(2, 0): "pt_encore"}
	ok(int(R.stats(0, Vector2i(2, 0)).atk) == e0 + B.ENCORE_ATK, "encore stage attack")
	B.PATCHES = false
	print("choir_rework_test: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit()
