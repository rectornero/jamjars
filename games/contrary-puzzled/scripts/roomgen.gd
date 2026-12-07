extends RefCounted
## Bad Dreams: rooms made from a seed. The same seed always makes the same room, on any machine,
## so a seed is a shareable puzzle. Every room is solved by the real solver before it is offered.
const R := preload("res://scripts/rules.gd")
const SV := preload("res://scripts/solver.gd")

const THEMES := [
	{"name": "Crumb Dream", "w": 12, "h": 7, "walls": 2, "items": "cccCb"},
	{"name": "Ant Dream", "w": 12, "h": 7, "walls": 2, "items": ">^vC"},
	{"name": "Ladybug Dream", "w": 12, "h": 7, "walls": 2, "items": "ooJJ"},
	{"name": "Chase Dream", "w": 12, "h": 7, "walls": 2, "items": "oCCJp"},
	{"name": "Moth Dream", "w": 12, "h": 7, "walls": 2, "items": "mULJ"},
	{"name": "Picnic Dream", "w": 13, "h": 8, "walls": 2, "items": "cb>oJC"},
	{"name": "Lamp Dream", "w": 12, "h": 7, "walls": 3, "items": "mUUc"},
]

static func code_to_seed(code: String) -> int:
	var h := 7
	for ch in code.strip_edges().to_upper():
		h = (h * 131 + ch.unicode_at(0)) % 2147483647
	return h

static func random_code(rng: RandomNumberGenerator) -> String:
	var abc := "BCDFGHJKLMNPRSTVWXZ"
	var s := ""
	for i in 5:
		s += abc[rng.randi_range(0, abc.length() - 1)]
	return s

## One candidate from try number t of a seed. Returns {} if it is not a good room.
static func candidate(seed_val: int, t: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val * 1000 + t
	var th: Dictionary = THEMES[seed_val % THEMES.size()]
	var rows := _room(rng, th)
	var b = R.from_rows(rows)
	var s: Dictionary = SV.solve(b, 30000)
	if not s.ok or s.path.length() < 12 or s.path.length() > 60:
		return {}
	var acts := 0
	var c = R.from_rows(rows)
	for ch in s.path:
		var r: Dictionary = c.step(SV.ACTS[ch])
		for e in r.events:
			if e.type in ["cover", "jarred", "lamp", "panic"]:
				acts += 1
	return {"rows": rows, "par": s.path.length(), "name": th.name, "score": s.path.length() + acts * 6}

static func _room(rng: RandomNumberGenerator, th: Dictionary) -> Array:
	var w: int = th.w
	var h: int = th.h
	var g := []
	for y in h:
		var row := []
		for x in w:
			row.append("#" if x == 0 or y == 0 or x == w - 1 or y == h - 1 else ".")
		g.append(row)
	for i in th.walls:
		if rng.randf() < 0.6:
			var x := rng.randi_range(3, w - 4)
			var gap := rng.randi_range(1, h - 2)
			for y in range(1, h - 1):
				if absi(y - gap) > rng.randi_range(0, 1):
					g[y][x] = "#"
		else:
			var y := rng.randi_range(2, h - 3)
			var gap := rng.randi_range(1, w - 2)
			for x in range(1, w - 1):
				if absi(x - gap) > rng.randi_range(0, 1):
					g[y][x] = "#"
	g[rng.randi_range(1, h - 2)][1] = "H"
	g[rng.randi_range(1, h - 2)][w - 2] = "E"
	for ch in th.items:
		for k in 40:
			var x := rng.randi_range(2, w - 3)
			var y := rng.randi_range(1, h - 2)
			if g[y][x] == ".":
				g[y][x] = ch
				break
	var out := []
	for row in g:
		out.append("".join(row))
	return out
