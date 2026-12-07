extends RefCounted
## The "good grandchild" bot: tries to lose by a little without raising her eyebrow.
## Used by the sim, the tests and "Watch a ghost evening". skill 0..1: 1 plays its best, 0 plays honestly.

const R := preload("res://scripts/rules.gd")


static func choose(g, skill := 1.0) -> int:
	var hand: Array = g.hands[R.ME]
	if g.rng.randf() > skill:
		# an honest move
		return g.best_lead(hand) if g.table.is_empty() else g.best_follow(hand, g.table[0].card)
	var best := -1
	var bv := INF
	var mine: int = g.score[R.ME]
	var her: int = g.score[R.NONNA]
	var rem := maxi(1, 120 - mine - her)
	var share := clampf((54.0 - mine) / rem, 0.0, 1.0)   # the part of what's left I should still take
	for c in hand:
		var e: float = g.eyebrow_for(c)
		var risk: float = e * (0.06 + pow(g.suspicion / 60.0, 3.0))
		var cost: float = risk
		if g.table.is_empty():
			var pot := R.points(c)
			cost += absf(pot * 0.5 - share * pot) * 0.4 + R.strength(c) * 0.05 * (1.0 if share > 0.5 else -1.0)
		else:
			var lead: int = g.table[0].card
			var pot := R.points(lead) + R.points(c)
			var take := float(pot) if R.beats(lead, c, g.trump_suit) else 0.0
			cost += absf(take - share * pot) * 0.7
			if R.suit_of(c) == g.trump_suit and take > 0.0:
				cost += 1.5
		if cost < bv:
			bv = cost; best = c
	return best
