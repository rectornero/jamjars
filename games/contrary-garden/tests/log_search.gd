extends SceneTree
const B := preload("res://scripts/battle/battle_rules.gd")
# godot --headless -s tests/log_search.gd -- seed rival arch level movesfile round(1-based)
# replays moves for rounds before `round`, then tries every plan for that round.
var A: PackedStringArray
var pre: Array = []
var results: Array = []
var tried := 0

func fresh():
	var b = B.new()
	b.level = int(A[3])
	b.player_arch = A[2]
	b.setup(int(A[0]), A[1], B.archetype_deck(A[2], B.SWAP.keys()))
	for ln in pre:
		if ln == "END":
			b.end_planting()
		else:
			var f: PackedStringArray = ln.split(" ")
			b.play(0, b.side[0].hand.find(f[0]), Vector2i(int(f[1]), int(f[2])))
	return b

func _init() -> void:
	A = OS.get_cmdline_user_args()
	var want := int(A[5])
	var r := 1
	for ln in FileAccess.get_file_as_string(A[4]).split("\n"):
		ln = ln.strip_edges()
		if ln == "" or r >= want:
			continue
		pre.append(ln)
		if ln == "END":
			r += 1
	dfs([])
	results.sort_custom(func(x, y): return x[0] > y[0])
	var wins := 0
	for x in results:
		if x[1] == 0:
			wins += 1
	print("plans tried %d, round won %d" % [tried, wins])
	for k in mini(12, results.size()):
		print(results[k])
	quit()

func dfs(plan: Array) -> void:
	var b = fresh()
	for st in plan:
		b.play(0, b.side[0].hand.find(st[0]), st[1])
	# score this plan
	var b2 = fresh()
	for st in plan:
		b2.play(0, b2.side[0].hand.find(st[0]), st[1])
	b2.end_planting()
	tried += 1
	var lr: Dictionary = b2.last_round
	var hp: Array = lr.hp
	var sc: float = (1000.0 if lr.winner == 0 else (0.0 if lr.winner == 1 else 500.0)) + hp[0] - hp[1]
	var desc: Array = []
	for st in plan:
		desc.append("%s@%d,%d" % [st[0], st[1].x, st[1].y])
	results.append([sc, lr.winner, " ".join(desc), "hp %d-%d" % [hp[0], hp[1]]])
	if plan.size() >= 5 or tried > 40000:
		return
	# only cards after the last played hand slot (by id order) to avoid permutations, except allow repeats of merges
	var last: String = plan[-1][0] if not plan.is_empty() else ""
	var seen := {}
	for i in b.side[0].hand.size():
		var id: String = b.side[0].hand[i]
		if id < last or seen.has(id):
			continue
		seen[id] = true
		for p in b.targets(0, id):
			if not b.direct(0, id, p):
				continue
			var np := plan.duplicate()
			np.append([id, p])
			dfs(np)
