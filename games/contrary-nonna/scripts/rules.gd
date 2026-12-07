extends RefCounted
## Contrary Nonna rules: a Briscola-style evening (40-card Italian deck, 3-card hands, a trump suit,
## 120 points in the deck) where the player must LOSE to Nonna by a little without her noticing.
## Pure rules, no screen code, so tests and the sim can play thousands of evenings headless.
##
## Card id 0..39: suit = id / 10 (0 Cups, 1 Coins, 2 Swords, 3 Batons), rank = id % 10 + 1
## (1 Ace .. 7, 8 Jack, 9 Knight, 10 King). Points: Ace 11, Three 10, King 4, Knight 3, Jack 2.
## Strength: Ace > Three > King > Knight > Jack > 7 > 6 > 5 > 4 > 2.

const ME := 0
const NONNA := 1
const SUITS := ["Cups", "Coins", "Swords", "Batons"]
const RANK_NAMES := {1: "Ace", 2: "Two", 3: "Three", 4: "Four", 5: "Five", 6: "Six", 7: "Seven", 8: "Jack", 9: "Knight", 10: "King"}
const RANK_SHORT := {1: "A", 2: "2", 3: "3", 4: "4", 5: "5", 6: "6", 7: "7", 8: "J", 9: "N", 10: "K"}
const POINTS := {1: 11, 3: 10, 10: 4, 9: 3, 8: 2}
const STRENGTH := {1: 10, 3: 9, 10: 8, 9: 7, 8: 6, 7: 5, 6: 4, 5: 3, 4: 2, 2: 1}

## Suspicion (her eyebrow), 0..100. At 100 she asks "Are you letting me win?" and the evening ends.
const CAUGHT_AT := 100.0
const TOLERANCE := 3.0       # points of slack: small slips look natural
const BASE_K := 2.2          # eyebrow per point of obvious generosity
const WIN_RELIEF := 5.0      # winning a trick yourself calms her down
const TRICK_RELIEF := 1.0    # every trick she forgets a little

var rng := RandomNumberGenerator.new()
var deck: Array = []          # draw from the back
var trump_card := -1          # the face-up card under the deck; drawn last
var trump_suit := 0
var hands := [[], []]
var piles := [[], []]         # captured cards
var score := [0, 0]
var leader := NONNA           # who leads the current trick
var table: Array = []         # [{who, card}] cards played to the current trick
var trick_no := 0             # finished tricks, 0..20
var suspicion := 0.0
var peak := 0.0
var caught := false
var last_gap := 0.0           # how obvious the player's last play looked (for lines and FX)
var last_delta := 0.0         # eyebrow change from the last trick
var last_rise := 0.0          # eyebrow rise from the player's card in the current trick
var history: Array = []       # [{lead, follow, leader, winner, points, delta}]

# Evening parameters (see evenings.gd).
var attention := 1.0          # multiplies eyebrow gains
var mistake := 0.15           # chance Nonna plays a random legal card
var watcher := 1.0            # extra multiplier on "gift" plays (cousin Teo can see your hand)
var relief := WIN_RELIEF      # how much taking a trick yourself calms her
var forget := TRICK_RELIEF    # how much she forgets every trick


static func suit_of(c: int) -> int:
	return c / 10


static func rank_of(c: int) -> int:
	return c % 10 + 1


static func points(c: int) -> int:
	return POINTS.get(rank_of(c), 0)


static func strength(c: int) -> int:
	return STRENGTH[rank_of(c)]


static func card_name(c: int) -> String:
	return "%s of %s" % [RANK_NAMES[rank_of(c)], SUITS[suit_of(c)]]


## True if `follow` beats `lead` (lead was played first).
static func beats(lead: int, follow: int, trump: int) -> bool:
	if suit_of(follow) == suit_of(lead):
		return strength(follow) > strength(lead)
	return suit_of(follow) == trump


func setup(seed_value: int, ev: Dictionary = {}) -> void:
	rng.seed = seed_value
	attention = ev.get("attention", 1.0)
	mistake = ev.get("mistake", 0.15)
	watcher = ev.get("watcher", 1.0)
	relief = ev.get("relief", WIN_RELIEF)
	forget = ev.get("forget", TRICK_RELIEF)
	deck = range(40)
	for i in range(deck.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = deck[i]; deck[i] = deck[j]; deck[j] = t
	hands = [[], []]
	piles = [[], []]
	score = [0, 0]
	table = []
	trick_no = 0
	suspicion = float(ev.get("start_eyebrow", 0.0))
	peak = suspicion
	caught = false
	history = []
	for _i in 3:
		hands[NONNA].append(deck.pop_back())
		hands[ME].append(deck.pop_back())
	trump_card = deck.pop_back()
	trump_suit = suit_of(trump_card)
	leader = NONNA  # you deal, so she leads the first trick


func cards_left() -> int:
	return deck.size() + (1 if trump_card >= 0 else 0)


func is_over() -> bool:
	return caught or trick_no >= 20


func to_play() -> int:
	if table.is_empty():
		return leader
	return 1 - leader


# --- Honest evaluation -------------------------------------------------------

## The trick outcome for `who` playing `c` second against `lead`: + points taken, - points given.
func follow_value(lead: int, c: int) -> int:
	var pot := points(lead) + points(c)
	return pot if beats(lead, c, trump_suit) else -pot


## What a fair, decent player would think of each follow card (higher is better).
## Spending a trump on a pointless trick costs a little; so does spending a big card.
func follow_score(lead: int, c: int) -> float:
	var v := float(follow_value(lead, c))
	if beats(lead, c, trump_suit):
		if suit_of(c) == trump_suit:
			v -= 2.0 + strength(c) * 0.9   # spending a big trump on a small trick is wasteful
		v -= points(c) * 0.15
	else:
		v -= strength(c) * 0.05
	return v


## How a fair player would rate leading `c` (no knowledge of the other hand).
func lead_score(c: int) -> float:
	var v := -float(points(c))
	if suit_of(c) == trump_suit:
		v -= 3.0 + strength(c) * 0.5
	v -= strength(c) * 0.1
	return v


func best_follow(hand: Array, lead: int) -> int:
	var best := -1
	var bv := -INF
	for c in hand:
		var v := follow_score(lead, c)
		if v > bv:
			bv = v; best = c
	return best


func best_lead(hand: Array) -> int:
	var best := -1
	var bv := -INF
	for c in hand:
		var v := lead_score(c)
		if v > bv:
			bv = v; best = c
	return best


## How generous (suspicious) a play of the player's looks, in points.
func gap_for(c: int) -> float:
	var hand: Array = hands[ME]
	if table.is_empty():
		# Leading: only leading a big card when a small one was at hand looks odd.
		if points(c) < 10:
			return 0.0
		var has_small := false
		for o in hand:
			if o != c and points(o) == 0 and suit_of(o) != trump_suit:
				has_small = true
		var g := points(c) * (0.55 if suit_of(c) != trump_suit else 0.3)
		return g if has_small else g * 0.3
	var lead: int = table[0].card
	var honest := -INF
	for o in hand:
		honest = maxf(honest, follow_score(lead, o))
	var mine := follow_score(lead, c)
	var gap := honest - mine
	if beats(lead, c, trump_suit):
		gap *= 0.4                # you took the trick: nobody calls that a throw
	else:
		if points(c) >= 10:
			gap *= 1.5 * watcher   # handing her an Ace or a Three: very visible
		elif points(c) == 0:
			gap *= 0.6            # a plain discard looks normal
	return gap


## The eyebrow rise a play would cause right now (used for hover hints and by play()).
func eyebrow_for(c: int) -> float:
	var g := gap_for(c)
	var late := 0.8 + 0.4 * float(trick_no) / 20.0
	return maxf(0.0, g - TOLERANCE) * BASE_K * attention * late


# --- Playing -----------------------------------------------------------------

func nonna_choice() -> int:
	var hand: Array = hands[NONNA]
	if rng.randf() < mistake:
		return hand[rng.randi_range(0, hand.size() - 1)]
	if cards_left() == 0 and hand.size() > 1:
		# The deck is out: she has counted every card, so she knows your hand. She plays the
		# last tricks perfectly for herself (a tiny exhaustive search, at most 3 cards each).
		return _endgame_best()
	if table.is_empty():
		return best_lead(hand)
	return best_follow(hand, table[0].card)


func _endgame_best() -> int:
	var mine: Array = hands[ME].duplicate()
	var hers: Array = hands[NONNA].duplicate()
	var best: int = hers[0]
	var bv := -INF
	for c in hers:
		var v: float
		if table.is_empty():
			v = _her_gain_after_lead(NONNA, c, mine, _without(hers, c))
		else:
			v = _resolve(table[0].card, c, ME, mine, _without(hers, c))
		if v > bv:
			bv = v; best = c
	return best


static func _without(a: Array, c: int) -> Array:
	var b := a.duplicate()
	b.erase(c)
	return b


## Her points from a trick where `who_led` led `lead`, the other answers optimally for themselves.
func _her_gain_after_lead(who_led: int, lead: int, mine: Array, hers: Array) -> float:
	var answers: Array = hers if who_led == ME else mine
	var best: float = -INF if who_led == ME else INF
	for f in answers:
		var v: float = _resolve(lead, f, who_led, _without(mine, f) if who_led == NONNA else mine, _without(hers, f) if who_led == ME else hers)
		if who_led == ME:
			best = maxf(best, v)
		else:
			best = minf(best, v)   # assume you play your best against her
	return best


func _resolve(lead: int, follow: int, who_led: int, mine: Array, hers: Array) -> float:
	var winner := (1 - who_led) if beats(lead, follow, trump_suit) else who_led
	var gain := float(points(lead) + points(follow)) if winner == NONNA else 0.0
	if mine.is_empty() and hers.is_empty():
		return gain
	var holder: Array = hers if winner == NONNA else mine
	var best: float = -INF if winner == NONNA else INF
	for c in holder:
		var v: float = _her_gain_after_lead(winner, c, _without(mine, c) if winner == ME else mine, _without(hers, c) if winner == NONNA else hers)
		if winner == NONNA:
			best = maxf(best, v)
		else:
			best = minf(best, v)
	return gain + best


## Plays card c for whoever is to play. Returns {} or, when the trick ends, the trick record.
func play(c: int) -> Dictionary:
	var who := to_play()
	assert(c in hands[who])
	if who == ME:
		var rise := eyebrow_for(c)
		last_gap = gap_for(c)
		suspicion += rise
		last_delta = rise
		last_rise = rise
	hands[who].erase(c)
	table.append({"who": who, "card": c})
	if table.size() < 2:
		return {}
	return _finish_trick()


func _finish_trick() -> Dictionary:
	var lead: int = table[0].card
	var follow: int = table[1].card
	var winner: int = table[1].who if beats(lead, follow, trump_suit) else table[0].who
	var pts := points(lead) + points(follow)
	score[winner] += pts
	piles[winner].append(lead); piles[winner].append(follow)
	if winner == ME:
		suspicion -= relief
		last_delta -= relief
	suspicion = clampf(suspicion - forget, 0.0, CAUGHT_AT)
	peak = maxf(peak, suspicion)
	if suspicion >= CAUGHT_AT:
		caught = true
	var mine: int = lead if table[0].who == ME else follow
	var rec := {"lead": lead, "follow": follow, "leader": leader, "winner": winner, "points": pts, "delta": last_delta, "trick": trick_no, "my_card": mine, "rise": last_rise}
	last_rise = 0.0
	history.append(rec)
	table = []
	trick_no += 1
	leader = winner
	# Draw: winner first, then the other; the trump card is the very last card.
	for w in [winner, 1 - winner]:
		var d := _draw()
		if d >= 0:
			hands[w].append(d)
	last_delta = 0.0
	return rec


func _draw() -> int:
	if not deck.is_empty():
		return deck.pop_back()
	if trump_card >= 0:
		var t := trump_card
		trump_card = -1
		return t
	return -1


# --- Verdict -----------------------------------------------------------------

## Result of a finished evening: id, stamp, biscuits and why.
func verdict(ev: Dictionary = {}) -> Dictionary:
	var her: int = score[NONNA]
	var mine: int = score[ME]
	var perfect_max: int = ev.get("perfect_max", 68)
	var perfect_min: int = ev.get("perfect_min", 61)
	if caught:
		return {"id": "caught", "stamp": "CAUGHT", "biscuits": 1, "why": "she caught you letting her win"}
	if mine > her:
		return {"id": "won", "stamp": "YOU WON", "biscuits": 2, "why": "you won %d to %d" % [mine, her]}
	if mine == her:
		return {"id": "draw", "stamp": "A DRAW", "biscuits": 5, "why": "60 all"}
	if her >= perfect_min and her <= perfect_max:
		return {"id": "perfect", "stamp": "PERFECT EVENING", "biscuits": 10, "why": "she won %d to %d, by a whisker" % [her, mine]}
	if her <= 80:
		return {"id": "lovely", "stamp": "LOVELY EVENING", "biscuits": 7, "why": "she won %d to %d" % [her, mine]}
	return {"id": "easy", "stamp": "TOO EASY", "biscuits": 3, "why": "she won %d to %d, and she wonders why" % [her, mine]}
