extends RefCounted
## Breadth-first solver shared by the hint button and tests/solve.gd.

const NAMES := {Vector2i(0, -1): "U", Vector2i(1, 0): "R", Vector2i(0, 1): "D", Vector2i(-1, 0): "L", Vector2i.ZERO: "."}
const ACTS := {"U": Vector2i(0, -1), "R": Vector2i(1, 0), "D": Vector2i(0, 1), "L": Vector2i(-1, 0), ".": Vector2i.ZERO}


static func solve(b, limit := 400000) -> Dictionary:
	var acts: Array = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i.ZERO]
	var start = b.clone()
	var seen := {start.key(): true}
	var frontier: Array = [[start, ""]]
	var n := 0
	while not frontier.is_empty():
		var next: Array = []
		for pair in frontier:
			for a in acts:
				var c = pair[0].clone()
				var r: Dictionary = c.step(a)
				if not r.ok:
					continue
				var path: String = pair[1] + NAMES[a]
				if c.state == "won":
					return {"ok": true, "path": path, "states": seen.size()}
				if c.state == "frozen":
					continue
				var k: String = c.key()
				if seen.has(k):
					continue
				seen[k] = true
				n += 1
				if n > limit:
					return {"ok": false, "path": "", "states": n, "why": "limit"}
				next.append([c, path])
		frontier = next
	return {"ok": false, "path": "", "states": seen.size(), "why": "exhausted"}
