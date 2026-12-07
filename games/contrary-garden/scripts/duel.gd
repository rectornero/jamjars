extends RefCounted
## Thorn Duel rules (minigames-spec.md; Nero 14:51-14:52: action minigames, very simple, never
## change the run, pay Mulch). The rival telegraphs high or low attacks on its type's rhythm;
## block with Up or Down. A block dead on time is a counter. Pure rules, shared by screen and tests.

const D := preload("res://scripts/data.gd")

## Eight exchanges per type (spec v3): [beat, side, feint]. A feint telegraphs the other side until the last half-beat.
const RHYTHMS := {
	"pit": {"bpm": 180, "count": 4, "hits": [[0, "high", false], [2, "low", false], [4, "high", false], [5, "high", false], [7, "low", false], [8, "low", false], [10, "high", false], [11, "low", false]]},
	"epic": {"bpm": 160, "count": 4, "hits": [[0, "high", false], [0.667, "high", false], [2, "low", false], [2.667, "low", false], [4, "high", false], [4.667, "low", false], [6, "high", false], [6.667, "high", false]]},
	"grim": {"bpm": 200, "count": 4, "hits": [[0, "low", false], [2, "high", true], [4, "high", false], [6, "low", true], [8, "low", false], [10, "high", true], [12, "low", false], [14, "high", true]]},
	"doom": {"bpm": 60, "count": 2, "hits": [[0, "low", false], [1.5, "high", false], [3, "low", false], [4.5, "high", false], [6, "high", false], [7.5, "low", false], [9, "low", false], [10.5, "high", false]]},
}
## Your counter, by your plant's type (spec v3): flavour on the counter stamp.
const COUNTER := {"pit": "DOUBLE JAB", "epic": "CHARGED SWEEP", "grim": "DELAYED FEINT", "doom": "HUGE SLAM"}

## Mulch per grade (minigames-spec v2): no caps, streaks or daily bonuses. Never touches a run.
const REWARD := {-1: 1, 0: 2, 1: 4, 2: 6}

static func beat_len(ty: String) -> float:
	return 60.0 / float(RHYTHMS[ty].bpm)

## [{t, side, feint}] in seconds from the start of the count-in.
static func attacks(ty: String) -> Array:
	var r: Dictionary = RHYTHMS[ty]
	var b := beat_len(ty)
	var out: Array = []
	for h in r.hits:
		out.append({"t": (r.count + h[0]) * b, "side": h[1], "feint": h[2]})
	return out

static func length(ty: String) -> float:
	var a := attacks(ty)
	return a[-1].t + beat_len(ty) * 2.0

## The side the telegraph shows at time t for attack x (a feint flips on the last half-beat).
static func shown_side(x: Dictionary, t: float, ty: String) -> String:
	if x.feint and t < x.t - beat_len(ty) * 0.5:
		return "low" if x.side == "high" else "high"
	return x.side

## presses: [[t, side], ...]. Same scale as the Shout-Off: counter 2, block 1, hit 0; strays cost 1.
static func grade(ty: String, presses: Array, win: float) -> Dictionary:
	var at := attacks(ty)
	var used := []
	used.resize(at.size())
	used.fill(false)
	var pts := 0
	var counters := 0
	var blocks := 0
	var stray := 0
	var res: Array = []
	res.resize(at.size())
	res.fill("hit")
	for pr in presses:
		var best := -1
		var bd := 1e9
		for i in at.size():
			if used[i]:
				continue
			var d: float = absf(pr[0] - at[i].t)
			if d <= win and d < bd:
				bd = d
				best = i
		if best < 0:
			stray += 1
			continue
		used[best] = true
		if pr[1] != at[best].side:
			res[best] = "hit"
			continue
		if bd <= win * 0.4:
			pts += 2
			counters += 1
			res[best] = "counter"
		else:
			pts += 1
			blocks += 1
			res[best] = "block"
	var score := float(maxi(0, pts - stray)) / float(2 * at.size())
	var gr := -1
	if score >= 0.85:
		gr = 2
	elif score >= 0.6:
		gr = 1
	elif score >= 0.3:
		gr = 0
	return {"grade": gr, "score": score, "counters": counters, "blocks": blocks, "stray": stray, "results": res}

## Grade from live marks (the Shed version, with lives and the wild stagger): counter 2,
## block 1, stagger 2 (the wild form's free counter), hit 0; each whiff costs 1. Unplayed attacks (lives ran out) count as hits.
static func grade_marks(marks: Array, stray: int) -> Dictionary:
	var pts := 0
	for k in marks:
		pts += {"counter": 2, "block": 1, "stagger": 2}.get(k, 0)  # v0.9.3: a stagger is the wild form's free counter
	var score := float(maxi(0, pts - stray)) / float(2 * marks.size())
	var gr := -1
	if score >= 0.85:
		gr = 2
	elif score >= 0.6:
		gr = 1
	elif score >= 0.3:
		gr = 0
	return {"grade": gr, "score": score}
