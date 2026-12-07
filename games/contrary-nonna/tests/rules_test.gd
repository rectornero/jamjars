extends SceneTree
## Headless rules test: godot --headless --path . -s tests/rules_test.gd

const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/bot.gd")
const BN := preload("res://scripts/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")

var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL: ", what)


func _init() -> void:
	var total := 0
	for c in 40:
		total += R.points(c)
	check(total == 120, "deck holds 120 points")
	# same suit: higher strength wins; trump beats off-suit; off-suit non-trump loses
	check(R.beats(2, 0, 3), "Ace of Cups beats Three of Cups")          # lead 3 of cups (id 2), follow Ace (id 0)
	check(not R.beats(0, 2, 3), "Three does not beat Ace")
	check(R.beats(0, 31, 3), "any trump (2 of Batons) beats a non-trump Ace")
	check(not R.beats(0, 10, 3), "off-suit non-trump never wins")
	# full evenings: every card played once, points add up, no crash
	for s in 200:
		var g = R.new()
		g.setup(s, {})
		var plays := 0
		while not g.is_over():
			var c: int = B.choose(g) if g.to_play() == R.ME else g.nonna_choice()
			g.play(c)
			plays += 1
		if not g.caught:
			check(plays == 40, "40 cards played (seed %d)" % s)
			check(g.score[0] + g.score[1] == 120, "scores add to 120 (seed %d)" % s)
	# a brazen giveaway gets noticed
	var g2 = R.new()
	g2.setup(5, {})
	g2.hands[R.ME] = [0, 13, 24]   # Ace of Cups, 4 of Coins, 5 of Swords
	g2.table = [{"who": R.NONNA, "card": 3}]  # she leads 4 of Cups
	g2.leader = R.NONNA
	g2.trump_suit = 3
	check(g2.eyebrow_for(0) == 0.0, "taking the trick with the Ace is not suspicious")
	g2.table = [{"who": R.NONNA, "card": 35}]  # she leads 6 of Batons (trump)
	check(g2.eyebrow_for(0) > g2.eyebrow_for(13), "dumping the Ace on her trick is louder than a plain discard")
	# verdict bands
	var g3 = R.new(); g3.setup(1, {})
	g3.score = [57, 63]; check(g3.verdict({}).id == "perfect", "63-57 is perfect")
	g3.score = [45, 75]; check(g3.verdict({}).id == "lovely", "75-45 is lovely")
	g3.score = [30, 90]; check(g3.verdict({}).id == "easy", "90-30 is too easy")
	g3.score = [61, 59]; check(g3.verdict({}).id == "won", "61-59 to you is a win")
	g3.score = [56, 64]; check(g3.verdict({"perfect_max": 64}).id == "perfect", "birthday 64 is perfect")
	g3.score = [55, 65]; check(g3.verdict({"perfect_max": 64}).id == "lovely", "birthday 65 is only lovely")
	# gacha: take always cheaper than pulling, all cosmetic kinds known
	var gacha = G.new(3)
	for b in BN.banners():
		gacha.add_banner(b)
	for it in BN.ITEMS:
		check(gacha.take_price(it.id, "biscuits") < gacha.expected_pulls_for(it.id) * 5, "take beats pulling for " + it.id)
		check(it.kind in ["back", "cloth", "cup"], "cosmetic kind for " + it.id)
	print("rules_test: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
