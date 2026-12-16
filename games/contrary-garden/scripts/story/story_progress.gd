extends RefCounted
## Greenhorn Trials progress: which stages are open, the stars earned (1 to 3 per stage, kept at their best),
## and what each star pays. Pure rules: the screen passes in the facts (a duel's match_over info, or the facts
## read from the plot and the Merch Stand for a lesson) and pays out what `award` returns.
## Studio rules: no stamina, no timers, nothing on chance; replaying a stage can only add stars, never lose them,
## and every reward is paid once, the first time its star is earned.
## Save lives in main.save["story"] = {"stars": {stage: [bool, bool, bool]}, "cleared": {stage: true},
## "flags": {}, "name": "", "seen": {scene: true}, "paid": {"stage:key": true}, "pending_seeds": {sp: n}}

var campaign := {}
var stages: Array = []
var puzzles: Array = []         # optional side puzzles (Nero 15 Dec 00:04): {id, kind "puzzle", follows, ...}
var by_id := {}
var data := {}

func _init(camp: Dictionary = {}, save_data: Dictionary = {}) -> void:
	campaign = camp
	stages = camp.get("stages", [])
	for s in stages:
		by_id[s.id] = s
	puzzles = camp.get("puzzles", [])
	for s in puzzles:
		by_id[s.id] = s
	data = save_data
	for k in ["stars", "cleared", "flags", "seen", "paid", "pending_seeds"]:
		if not data.has(k):
			data[k] = {}
	if not data.has("name"):
		data["name"] = ""

static func load_campaign() -> Dictionary:
	var fa := FileAccess.open("res://story/campaign.json", FileAccess.READ)
	if fa == null:
		return {"stages": [], "acts": []}
	var j = JSON.parse_string(fa.get_as_text())
	return j if j is Dictionary else {"stages": [], "acts": []}

func index_of(id: String) -> int:
	for i in stages.size():
		if stages[i].id == id:
			return i
	return -1

## A stage is open when every stage before it is cleared (one lane up the hill).
func is_open(id: String) -> bool:
	var pz: Dictionary = by_id.get(id, {})
	if pz.get("kind", "") == "puzzle":
		return data.cleared.has(str(pz.get("follows", "")))
	var i := index_of(id)
	if i <= 0:
		return i == 0
	return data.cleared.has(stages[i - 1].id)

func is_cleared(id: String) -> bool:
	return data.cleared.has(id)

## The first open stage not yet cleared (where the lane's glow sits), or "" when all are cleared.
func current() -> String:
	for s in stages:
		if not data.cleared.has(s.id):
			return s.id
	return ""

func stars_of(id: String) -> Array:
	var a: Array = data.stars.get(id, [false, false, false])
	return a

func star_count(id: String) -> int:
	var n := 0
	for b in stars_of(id):
		if b:
			n += 1
	return n

func total_stars() -> int:
	var n := 0
	for s in stages:
		n += star_count(s.id)
	return n

func max_stars() -> int:
	var n := 0
	for s in stages:
		n += (s.get("stars", []) as Array).size()
	return n

## Optional puzzles: their stars are counted apart from the 51 story stars.
func puzzle_stars() -> int:
	var n := 0
	for s in puzzles:
		n += star_count(s.id)
	return n

func puzzle_max() -> int:
	var n := 0
	for s in puzzles:
		n += (s.get("stars", []) as Array).size()
	return n

## Puzzles hanging off a stage (shown beside its node on the map).
func puzzles_after(id: String) -> Array:
	return puzzles.filter(func(s): return str(s.get("follows", "")) == id)

func act_stages(act: String) -> Array:
	return stages.filter(func(s): return s.act == act)

## Checks one star goal against the facts. Goals are small strings: "win", "overgod", "garden_opened",
## or "<fact><op><n>" with op one of >= <= == (facts missing count as 0).
static func check(goal: String, facts: Dictionary) -> bool:
	if goal == "win":
		return int(facts.get("winner", -1)) == 0
	for op in [">=", "<=", "=="]:
		var i := goal.find(op)
		if i > 0:
			var k := goal.substr(0, i)
			var v := int(goal.substr(i + op.length()))
			var have := int(facts.get(k, 0))
			match op:
				">=": return have >= v
				"<=": return have <= v and (int(facts.get("winner", 0)) == 0 or k.begins_with("garden") or k == "pulls")
				"==": return have == v and (int(facts.get("winner", 0)) == 0 or k.begins_with("garden") or k == "pulls")
	if goal == "overgod":
		return int(facts.get("overgod", -1)) == 0
	return bool(facts.get(goal, false))

## Facts from a duel's match_over info (battle_screen.gd): adds rounds_lost.
static func duel_facts(info: Dictionary) -> Dictionary:
	var f := info.duplicate()
	var sc: Array = info.get("score", [0, 0])
	f["rounds_lost"] = int(sc[1]) if sc.size() > 1 else 0
	return f

## Records a run of a stage with these facts. Returns {"new_stars": [i..], "cleared_now": bool, "pay": [reward dicts]}.
## A stage clears when its first star is met (or, for scenes, simply when played; lessons when star 1 is met).
func record(id: String, facts: Dictionary) -> Dictionary:
	var st: Dictionary = by_id.get(id, {})
	if st.is_empty():
		return {"new_stars": [], "cleared_now": false, "pay": []}
	var goals: Array = st.get("stars", [])
	var have: Array = stars_of(id).duplicate()
	while have.size() < 3:
		have.append(false)
	var new_stars: Array = []
	for i in goals.size():
		if not have[i] and check(str(goals[i].check), facts):
			have[i] = true
			new_stars.append(i)
	var won: bool = goals.is_empty() or bool(have[0])
	data.stars[id] = have
	var cleared_now: bool = won and not data.cleared.has(id)
	var pay: Array = []
	if cleared_now:
		data.cleared[id] = true
		pay.append_array(_pay(id, "clear"))
	for i in new_stars:
		pay.append_array(_pay(id, str(i + 1)))
	return {"new_stars": new_stars, "cleared_now": cleared_now, "pay": pay}

func _pay(id: String, key: String) -> Array:
	var tag := id + ":" + key
	if data.paid.has(tag):
		return []
	var r: Dictionary = by_id[id].get("rewards", {}).get(key, {})
	if r.is_empty():
		return []
	data.paid[tag] = true
	return [r]

## Words for a reward (the map's stage card and the results screen).
static func reward_text(r: Dictionary, names: Dictionary = {}) -> String:
	var bits: Array = []
	if r.has("mulch"):
		bits.append("%d Mulch" % int(r.mulch))
	if r.has("seeds"):
		for sp in r.seeds:
			bits.append("%d %s seeds" % [int(r.seeds[sp]), str(names.get(sp, sp)).capitalize()])
	if r.has("plant"):
		bits.append("New plant: " + str(names.get(r.plant, r.plant)).capitalize())
	if r.has("skin"):
		bits.append("Outfit: " + str(names.get(r.skin, r.skin)))
	return ", ".join(bits)
