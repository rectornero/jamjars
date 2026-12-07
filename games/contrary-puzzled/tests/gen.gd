extends SceneTree
## Room finder: random rooms of a theme, solved by the real rules; keeps the ones where fear costs most.
##   godot --headless --path . -s tests/gen.gd -- theme=picnic tries=200 seed=1
const R := preload("res://scripts/rules.gd")
const SV := preload("res://scripts/solver.gd")
const THEMES := {
	"onecrate": {"w": 13, "h": 8, "walls": 3, "items": "cccCb"},
	"traffic": {"w": 13, "h": 8, "walls": 2, "items": ">^<vC"},
	"cellar": {"w": 13, "h": 8, "walls": 4, "items": "pppbCCJ"},
	"lamplighter": {"w": 13, "h": 8, "walls": 3, "items": "mUUc"},
	"pairs": {"w": 13, "h": 8, "walls": 3, "items": "ooJJ"},
	"picnic": {"w": 15, "h": 9, "walls": 3, "items": "cbb>oCJ"},
	"altar": {"w": 15, "h": 9, "walls": 3, "items": "tm<oUJJC"},
	"buttons": {"w": 13, "h": 9, "walls": 2, "items": "bbbCCJ"},
	"moths": {"w": 14, "h": 9, "walls": 3, "items": "mmUUUJ"},
	"chase": {"w": 13, "h": 8, "walls": 2, "items": "oCCJp"},
	"march": {"w": 14, "h": 9, "walls": 2, "items": ">>vvJC"},
	"thimbles": {"w": 13, "h": 8, "walls": 2, "items": "ttpCCm U"},
	"mixed": {"w": 14, "h": 9, "walls": 3, "items": "cb>oJC"},
	"lampjar": {"w": 13, "h": 8, "walls": 2, "items": "mULJo"},
	"night1": {"w": 12, "h": 7, "walls": 2, "items": "LmUUJ", "hero": "W"},
	"night2": {"w": 13, "h": 8, "walls": 3, "items": "LmmUUUJJ", "hero": "W"},
	"night3": {"w": 13, "h": 8, "walls": 2, "items": "LmUU>oUJ", "hero": "W"},
}

func _init() -> void:
	var theme := "onecrate"; var tries := 150; var sd := 1; var maxlen := 70
	for a in OS.get_cmdline_user_args():
		if a.begins_with("theme="): theme = a.substr(6)
		if a.begins_with("tries="): tries = int(a.substr(6))
		if a.begins_with("seed="): sd = int(a.substr(5))
		if a.begins_with("max="): maxlen = int(a.substr(4))
	var th: Dictionary = THEMES[theme]
	var rng := RandomNumberGenerator.new(); rng.seed = sd
	var best := []; var best_score := -1
	for t in tries:
		var rows := _room(rng, th)
		var b = R.from_rows(rows)
		var s: Dictionary = SV.solve(b, 60000)
		if not s.ok or s.path.length() > maxlen:
			continue
		var free = R.from_rows(rows); free.smalls = []
		var f: Dictionary = SV.solve(free, 60000)
		var acts := 0
		var c = R.from_rows(rows)
		for ch in s.path:
			var r: Dictionary = c.step(SV.ACTS[ch])
			for e in r.events:
				if e.type in ["cover", "jarred", "lamp", "panic"]: acts += 1
		var score: int = (s.path.length() - f.path.length()) * 2 + s.path.length() + acts * 6
		if score > best_score:
			best_score = score; best = rows
			print("try %d score %d moves %d free %d acts %d" % [t, score, s.path.length(), f.path.length(), acts])
			print("ROOM " + JSON.stringify(rows))
	for r in best: print('\t\t\t"%s",' % r)
	quit()

func _room(rng: RandomNumberGenerator, th: Dictionary) -> Array:
	var w: int = th.w; var h: int = th.h
	var g := []
	for y in h:
		var row := []
		for x in w:
			row.append("#" if x == 0 or y == 0 or x == w - 1 or y == h - 1 else ".")
		g.append(row)
	for i in th.walls:  # wall segments with a gap
		if rng.randf() < 0.6:
			var x := rng.randi_range(3, w - 4)
			var gap := rng.randi_range(1, h - 2)
			for y in range(1, h - 1):
				if absi(y - gap) > rng.randi_range(0, 1): g[y][x] = "#"
		else:
			var y := rng.randi_range(2, h - 3)
			var gap := rng.randi_range(1, w - 2)
			for x in range(1, w - 1):
				if absi(x - gap) > rng.randi_range(0, 1): g[y][x] = "#"
	var hy := rng.randi_range(1, h - 2)
	g[hy][1] = th.get("hero", "H")
	if th.has("hero"):
		g[clampi(hy + rng.randi_range(-1, 1), 1, h - 2)][2] = "L"  # a lamp to start in
	g[rng.randi_range(1, h - 2)][w - 2] = "E"
	for ch in th.items:
		for k in 40:
			var x := rng.randi_range(2, w - 3); var y := rng.randi_range(1, h - 2)
			if g[y][x] == ".":
				g[y][x] = ch; break
	var out := []
	for row in g: out.append("".join(row))
	return out
