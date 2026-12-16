extends RefCounted
## SHOWDOWN rival personalities (14 Dec, thread "Write lane clash rival AI").
## Pure rules-side module: static functions only, no nodes, no screen, no global randomness.
## battle_rules.bot_plan(1) hands the rival's turn here when SHOWDOWN and RIVAL_AI are on, so the real
## match, the forecast copy and match-log replays all play the same way (everything draws on R.rng).
##
## Each rival scores every legal play with battle_rules._value (the shared greedy bot) PLUS its own
## bias, so the level knobs the balance thread set still decide how hard a match is:
## Easy = -1 water, 4-card opener, plays first every turn, choice noise; Normal = as is; Hard = 7-card opener.
##
##   Grimgor      stacks ONE lane and telegraphs it from turn 1 (telegraph() names the lane for the screen).
##   Sister Vex   goes wide: a body in every lane, and her last move sows into lanes you left empty.
##   Kettlebrand  builds a God on the Altar: sows it first, grafts and ripens it, saves for Crowning Night.
##   Mildew       poisons lanes so they flip at FIGHT: holds Spore Cloud and Rot Bloom for her last move,
##                then spends them on the lanes you are winning.
##
## Its own memory lives in side[s].ai (a Dictionary), so forecast()'s deep copy carries it.

const PERSONA := {
	"grimgor": {"style": "stack", "bark": "Grimgor slams his boot down on lane %d. Everything goes there."},
	"vex": {"style": "wide", "bark": "Sister Vex spreads her choir across every lane."},
	"kettlebrand": {"style": "god", "bark": "Kettlebrand kneels at the Altar. Something is going to grow there."},
	"mildew": {"style": "rot", "bark": "Mother Mildew smiles at your strongest lanes."},
}

## Personality weight per level (0 Easy, 1 Normal, 2 Hard), tuned with tests/rival_ai_sim.gd so the
## greedy-player win rates stay on the balance thread's targets (68 / 49 / 35 %).
const LEVEL_W := [1.0, 1.0, 1.0]

## The spells Mildew keeps for her hidden last move.
const ROT_HOLD := ["spore_cloud", "rot_bloom"]
## Kettlebrand saving 3 water for Crowning Night starved his board in the sim (Normal 60 % player); off.
const HOLD_CROWN := false

static func persona(R) -> String:
	var r := str(R.rival)
	return r if PERSONA.has(r) else ""

static func style(R) -> String:
	var who := persona(R)
	return str(PERSONA[who].style) if who != "" else ""

## The rival's memory for this match.
static func state(R, s: int) -> Dictionary:
	if not (R.side[s].get("ai", null) is Dictionary):
		R.side[s]["ai"] = {}
	return R.side[s].ai

## The last setup turn, or a forecast copy (turn 0 = "if you fight now": the rival makes its last move).
static func last_move(R) -> bool:
	return int(R.turn) == 0 or R.is_last_turn()

static func altar(R) -> Vector2i:
	for q in R.tiles:
		if str(R.tiles[q]) == "altar":
			return q
	return Vector2i(-1, -1)

## Grimgor's lane: chosen once, on his first look at the board, and never changed.
## The Altar's lane when it has one, else the spotlight or compost lane, else the centre.
static func stack_lane(R, s: int) -> int:
	var st := state(R, s)
	if st.has("lane"):
		return int(st.lane)
	var x := 2
	var pref := ["spotlight", "compost"]
	for k in pref:
		for q in R.tiles:
			if str(R.tiles[q]) == k:
				x = q.x
	st["lane"] = x
	return x

## For the screen: what this rival shows before it plays. {} when it has nothing to show.
## Grimgor: {"lane": x, "text": bark}. The others: {"text": bark} on turn 1.
static func telegraph(R, s := 1) -> Dictionary:
	var who := persona(R)
	if who == "":
		return {}
	if PERSONA[who].style == "stack":
		var x := stack_lane(R, s)
		return {"lane": x, "text": str(PERSONA[who].bark) % (x + 1)}
	return {"text": str(PERSONA[who].bark)}

## Rival's plays for this turn (replaces the plain greedy loop of bot_plan).
static func plan(R, s: int, smarts: int) -> void:
	var sty := style(R)
	var w: float = LEVEL_W[clampi(int(R.level), 0, 2)]
	if sty == "stack":
		stack_lane(R, s)
	var guard := 0
	while guard < 30:
		guard += 1
		var best := {}
		var best_v := -1.0
		var hand: Array = R.side[s].hand
		for i in hand.size():
			var id: String = hand[i]
			if smarts > 0 and hold(R, s, sty, id):
				continue
			for p in R.targets(s, id):
				var v: float
				if smarts > 0:
					v = R._value(s, id, p) + bias(R, s, sty, id, p) * w
					if v <= 0.0:
						continue   # grey-box bot: a card it scores 0 or less is never played
				else:
					v = R.rng.randf() * 10.0
				if smarts == 1:
					v += R.rng.randf() * 3.0
				if v > best_v:
					best_v = v
					best = {"i": i, "p": p}
		if best.is_empty() or best_v <= 0.0:
			return
		R.play(s, best.i, best.p)

## Cards the rival keeps in hand this turn.
static func hold(R, s: int, sty: String, id: String) -> bool:
	if sty == "rot" and id in ROT_HOLD and not last_move(R):
		return true
	if sty == "god" and HOLD_CROWN and not last_move(R):
		# Kettlebrand keeps 3 water back for Crowning Night once his Altar plant is a Titan
		var a := altar(R)
		if a.x >= 0 and "crowning_night" in R.side[s].hand:
			var c: Dictionary = R.at(s, a)
			if not c.is_empty() and int(c.stage) >= 3 and id != "crowning_night" and not (id in ["deep_graft", "overgrow", "ripen"]):
				return int(R.side[s].water) - int(R.cost(id)) < 3
	return false

## Lane x: how far side s is ahead of the other side (attack + health of fighters).
static func lane_edge(R, s: int, x: int) -> int:
	var me: Array = R.lane_totals(s)
	var fo: Array = R.lane_totals(1 - s)
	return int(me[x].atk) + int(me[x].hp) - int(fo[x].atk) - int(fo[x].hp)

static func _fighters_in(R, s: int, x: int) -> int:
	var n := 0
	for y in R.ROWS:
		var c: Dictionary = R.at(s, Vector2i(x, y))
		if not c.is_empty() and not R.is_flower(c.sp):
			n += 1
	return n

## The personality: added to the shared bot's value of playing id on p.
static func bias(R, s: int, sty: String, id: String, p: Vector2i) -> float:
	if not R.direct(s, id, p):
		return 0.0
	var cd: Dictionary = R.card(id)
	var tg := str(cd.get("target", ""))
	var mine := not tg.begins_with("foe") and tg != "none"
	match sty:
		"stack":
			var x := stack_lane(R, s)
			if tg == "none":
				return 0.0
			if not mine or p.x != x:
				return 0.0
			# his lane gets the merges, buffs and the biggest bodies; the other lanes still get bodies
			if id.begins_with("sow_") and R.at(s, p).is_empty():
				return 1.5
			return 3.0
		"wide":
			if id.begins_with("sow_"):
				var c: Dictionary = R.at(s, p)
				if not c.is_empty():
					return -2.0
				var v := 0.0
				if _fighters_in(R, s, p.x) == 0:
					v += 3.0
				if last_move(R) and _fighters_in(R, 1 - s, p.x) == 0:
					v += 4.0
				return v
			if id == "seed_burst":
				return 2.5
			return 0.0
		"god":
			var a := altar(R)
			if a.x < 0:
				return 0.0
			if mine and p == a:
				if id.begins_with("sow_"):
					return 3.0
				if id in ["deep_graft", "overgrow", "ripen", "baptise"]:
					return 4.0
				if id == "crowning_night":
					return 6.0
			if mine and p.x == a.x:
				return 1.0
			return 0.0
		"rot":
			if id in ROT_HOLD or id == "sow_nightshade":
				if id == "rot_bloom":
					return 2.0
				var e := lane_edge(R, s, p.x)
				var n := _fighters_in(R, 1 - s, p.x)
				if id == "sow_nightshade" and n == 0:
					return -2.0
				# the lanes the player is winning are the ones worth flipping
				return 1.0 + (3.0 if e < 0 else 0.0) + n * 0.5
			return 0.0
	return 0.0
