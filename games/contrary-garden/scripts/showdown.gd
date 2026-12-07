extends RefCounted
## The Shout-Off (showdown-spec.md v2, Nero 14:06-14:07): the dawn after the Long Frost,
## three of your plants out-shout three of a Neighbour's, one verse each, best of 3.
## Pure rules, no drawing, so the screen, the sim and the tests share one maths.
##
## Volume = power() without Fury + rarity + type matchup + timing grade.
## The garden decides most of it; timing (-1..+2) only flips close verses.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const SL := preload("res://scripts/shout_lines.gd")

## One song per type: tempo, count-in beats, phrase beats and notes [beat, hold beats].
## A hold of 0 is a tap. Your plant sings its own type's song.
const SONGS := {
	"pit": {"bpm": 180, "count": 4, "beats": 8, "style": "fast taps",
		"notes": [[0, 0], [1, 0], [2, 0], [2.5, 0], [3, 0], [4, 0], [5, 0], [6, 0], [6.5, 0], [7, 0]]},
	"epic": {"bpm": 160, "count": 4, "beats": 8, "style": "gallop triplets",
		"notes": [[0, 0], [0.333, 0], [0.667, 0], [2, 0], [2.333, 0], [2.667, 0], [4, 0], [4.333, 0], [4.667, 0], [6, 0], [6.333, 0], [6.667, 0]]},
	"grim": {"bpm": 200, "count": 4, "beats": 8, "style": "tremolo holds",
		"notes": [[0, 1.5], [2, 1.5], [4, 1.0], [5.5, 2.0]]},
	"doom": {"bpm": 60, "count": 2, "beats": 4, "style": "four huge hits",
		"notes": [[0, 0], [1, 0], [2, 0], [3, 0]]},
}
const GRADES := {-1: "CRACKED", 0: "SOLID", 1: "LOUD", 2: "PERFECT"}

## Each Neighbour brings three species (three of the four types) and a voice for the stage.
const RIVALS := {
	"grimgor": {"name": "Grimgor the Hoarder", "species": ["moss", "fern", "daisy"], "bonus": "hoard", "lift": [2, 1, 1], "lift_thin": [1, -1, 0]},
	"vex": {"name": "Sister Vex", "species": ["rose", "nightshade", "thistle"], "bonus": "pruning", "lift": [2, 1, 2], "lift_thin": [0, 0, 0]},
}

var g                       # the Garden, after the Frost
var rival_id := "grimgor"
var mine: Array = []        # 3 slots: plant dictionaries or {} (forfeit)
var bench: Array = []       # other surviving plants
var theirs: Array = []      # 3 rival plant dictionaries
var verses: Array = []      # results so far
var assist := false

## Build the stage from a finished garden. Grimgor on odd year codes, Vex on even.
func setup(garden, hard: int = 0) -> void:
	g = garden
	rival_id = "grimgor" if g.seed_code % 2 == 1 else "vex"
	var alive: Array = []
	for c in g.cells:
		if c.type == "plant" and not GardenT.is_flower(c):
			alive.append(c)
	alive.sort_custom(func(a, b): return volume(a) > volume(b))
	# the Neighbour brings as many as you can (up to 3): "He's fair like that."
	mine = alive.slice(0, 3)
	bench = alive.slice(3)
	_build_rival(alive, hard)
	verses = []

## The Neighbour's three, scaled to your three strongest so the matching and the types matter.
## Deterministic from the year code: no dice.
func _build_rival(alive: Array, hard: int) -> void:
	var vols: Array = []
	for i in mini(3, alive.size()):
		vols.append(volume(alive[i]))
	var offs: Array = [[0, -1, 0], [0, 0, -1], [1, -1, -1], [-1, 0, 0]][g.seed_code % 4]
	var sps: Array = RIVALS[rival_id].species.duplicate()
	# rotate which species faces which strength, from the year code
	for k in (g.seed_code / 7) % 3:
		sps.push_back(sps.pop_front())
	theirs = []
	for i in vols.size():
		# v0.9.3: the Neighbour only brings the heavier set against a full line-up of three; a
		# thin garden (one or two singers) faces lighter lifts, so a hard year is not hopeless
		var lifts: Array = RIVALS[rival_id].lift if vols.size() >= 3 else RIVALS[rival_id].lift_thin
		var target: int = vols[i] + offs[i] + lifts[i] + hard
		var c: Dictionary = g._new_plant(sps[i])
		c.water = 2
		# the grandest form that fits the target; the rest is the Neighbour's hoard or pruning
		for f in ["BF", "B", "S"]:
			c.form = f
			c.scars = 2 if f == "BF" else (1 if f == "B" else 0)
			if volume(c) <= target + 1:
				break
		c["rival"] = true
		c["calm"] = 10
		c["voice"] = 0
		c.voice = target - volume(c)
		theirs.append(c)

static func rarity(c: Dictionary) -> int:
	if c.is_empty():
		return 0
	var r: int = {"S": 0, "A": 1, "B": 1, "BL": 1, "AF": 2, "BF": 2, "W": 3}.get(c.form, 0)
	if c.get("graft", "") != "":
		r += 1
	return r

## Volume before type and timing: the plant's power without Fury, plus rarity.
func volume(c: Dictionary) -> int:
	if c.is_empty():
		return 0
	return g.power(c) - c.get("fury", 0) - c.get("riot", 0) + rarity(c) + c.get("voice", 0)  # v0.9.5: the Riot Poppy's lent Fury is Fury too

## Your side's Volume for a pairing, with the grade still open (the hover preview).
func preview(a: Dictionary, b: Dictionary) -> Dictionary:
	if a.is_empty():
		return {"me": 0, "them": volume(b) if not b.is_empty() else 0, "edge": 0, "forfeit": true}
	var ea: int = GardenT.matchup(a, b)
	var eb: int = GardenT.matchup(b, a)
	return {"me": volume(a) + ea, "them": volume(b) + eb, "edge": ea, "forfeit": false}

## Timing window in seconds from the plant's untouched nights: restraint sings easiest.
static func window(c: Dictionary) -> float:
	var calm: int = c.get("calm", 0)
	if calm >= 10:
		return 0.15
	if calm >= 5:
		return 0.10
	return 0.06

static func window_name(c: Dictionary) -> String:
	return {0.15: "wide", 0.10: "normal", 0.06: "tight"}[window(c)]

static func song_type(c: Dictionary) -> String:
	return D.SPECIES[c.species].type

static func beat_len(ty: String) -> float:
	return 60.0 / float(SONGS[ty].bpm)

## Seconds from the start of the response track (count-in first) to each note: [start, end].
static func note_times(ty: String) -> Array:
	var s: Dictionary = SONGS[ty]
	var b := beat_len(ty)
	var out: Array = []
	for n in s.notes:
		var t0: float = (s.count + n[0]) * b
		out.append([t0, t0 + n[1] * b])
	return out

static func phrase_len(ty: String) -> float:
	return (SONGS[ty].count + SONGS[ty].beats) * beat_len(ty)

## Grade presses [[down, up], ...] against a song. Each press matches the nearest open note
## in the window. Points per note: perfect 2, hit 1, miss 0; a hold also needs a release
## within 1.5 windows of its end. Stray presses cost a point (no mashing).
static func grade(ty: String, presses: Array, win: float) -> Dictionary:
	var notes := note_times(ty)
	var used := []
	used.resize(notes.size())
	used.fill(false)
	var pts := 0
	var perfect := 0
	var hits := 0
	var stray := 0
	var marks: Array = []       # per press: "perfect", "hit", "stray"
	for pr in presses:
		var best := -1
		var bd := 1e9
		for i in notes.size():
			if used[i]:
				continue
			var d: float = absf(pr[0] - notes[i][0])
			if d <= win and d < bd:
				bd = d
				best = i
		if best < 0:
			stray += 1
			marks.append("stray")
			continue
		used[best] = true
		var p := 2 if bd <= win * 0.4 else 1
		var is_hold: bool = notes[best][1] > notes[best][0]
		if is_hold and absf(pr[1] - notes[best][1]) > win * 1.5:
			p -= 1
		pts += p
		if p == 2:
			perfect += 1
		if p >= 1:
			hits += 1
		marks.append("perfect" if p == 2 else ("hit" if p == 1 else "stray"))
	var score := float(maxi(0, pts - stray)) / float(2 * notes.size())
	var gr := -1
	if score >= 0.85:
		gr = 2
	elif score >= 0.6:
		gr = 1
	elif score >= 0.3:
		gr = 0
	return {"grade": gr, "score": score, "hits": hits, "perfect": perfect, "notes": notes.size(), "stray": stray, "marks": marks}

## Resolve verse i with your timing grade (Assist and the sim pass 0).
func resolve(i: int, gr: int) -> Dictionary:
	var a: Dictionary = mine[i]
	var b: Dictionary = theirs[i]
	var pv := preview(a, b)
	var r := {"i": i, "grade": gr, "forfeit": pv.forfeit, "edge": pv.edge, "me": pv.me + (0 if pv.forfeit else gr), "them": pv.them}
	var win := false
	if not pv.forfeit:
		if r.me > r.them:
			win = true
		elif r.me == r.them:
			win = a.scars > b.scars   # ties: more scars, then the Neighbour
	r["win"] = win
	r["super_heavy"] = win and pv.edge > 0
	r["margin"] = r.me - r.them
	verses.append(r)
	return r

func wins() -> int:
	var w := 0
	for v in verses:
		if v.win:
			w += 1
	return w

func losses() -> int:
	return verses.size() - wins()

func slots() -> int:
	return theirs.size()

func margin() -> int:
	var m := 0
	for v in verses:
		m += v.margin
	return m

## Best of the slots: a majority of verses, or on an even split the bigger total margin.
func decided() -> bool:
	return verses.size() >= slots() or wins() * 2 > slots() or losses() * 2 > slots()

func won() -> bool:
	if slots() == 0:
		return false
	return wins() * 2 > slots() or (wins() * 2 == slots() and verses.size() >= slots() and margin() > 0)

## MASTER CARETAKER: commission and Shout-Off; CARETAKER: one; GREENHORN: neither.
func verdict() -> String:
	var n := (1 if g.won else 0) + (1 if won() else 0)
	return ["GREENHORN", "CARETAKER", "MASTER CARETAKER"][n]

func swap(i: int, j: int) -> void:
	var t = mine[i]
	mine[i] = mine[j]
	mine[j] = t

## Put a bench plant into slot i; the slot's plant goes to the bench.
func field(bench_i: int, slot: int) -> void:
	var t = mine[slot]
	mine[slot] = bench[bench_i]
	if t.is_empty():
		bench.remove_at(bench_i)
	else:
		bench[bench_i] = t

## The matching that wins most verses at a Solid grade (the sim bot and the "Best guess" hint).
func best_matching() -> void:
	var pool: Array = []
	for c in mine + bench:
		if not c.is_empty():
			pool.append(c)
	var k := slots()
	# score each (plant, slot) pairing once; the permutations below only add them up
	var pair: Array = []
	for j in pool.size():
		var row: Array = []
		for i in k:
			var pk: Dictionary = pool[j]
			var pv := preview(pk, theirs[i])
			var s: int = pv.me - pv.them
			if pv.me > pv.them or (pv.me == pv.them and pk.scars > theirs[i].scars):
				s += 100
			row.append(s)
		pair.append(row)
	var best_score := -999
	var best_idx: Array = []
	for idx in _perms(pool.size(), k):
		var sc := 0
		for i in k:
			sc += pair[idx[i]][i]
		if sc > best_score:
			best_score = sc
			best_idx = idx
	mine = []
	bench = []
	for i in best_idx:
		mine.append(pool[i])
	for j in pool.size():
		if not j in best_idx:
			bench.append(pool[j])

static func _perms(n: int, k: int) -> Array:
	if k == 0:
		return [[]]
	var out: Array = []
	for rest in _perms(n, k - 1):
		for j in n:
			if not j in rest:
				out.append(rest + [j])
	return out

## A shout line for a plant's type, one word per beat (doom's "..." holds are stripped on screen).
static func shout(ty: String, k: int) -> String:
	var a: Array = SL.SHOUTS[ty]
	return a[k % a.size()]

static func stage_line(key: String, k: int) -> String:
	var a: Array = SL.STAGE_LINES.get(key, [""])
	return a[k % a.size()]

## A judge's one-liner after a verse, by margin: strong, middling, weak.
static func judge_line(id: String, margin: int, k: int) -> String:
	var a: Array = SL.JUDGE_VERSE[id]
	var lvl := 0 if margin >= 2 else (1 if margin >= 0 else 2)
	var tier: Array = a[mini(lvl, a.size() - 1)]
	return tier[absi(k) % tier.size()]
