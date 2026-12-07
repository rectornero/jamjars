extends SceneTree
## Breadth-first solver: proves every room can be solved and prints the shortest solution.
##   godot --headless --path . -s tests/solve.gd            all rooms
##   godot --headless --path . -s tests/solve.gd -- room=3  one room (1-based)
## Also reports "free walk" (the same room with no small things), so the detour fear costs is visible.

const R := preload("res://scripts/rules.gd")
const LV := preload("res://scripts/levels.gd")
const SV := preload("res://scripts/solver.gd")


func _init() -> void:
	var only := -1
	var brave := "brave" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("room="):
			only = int(a.substr(5)) - 1
	var bad := 0
	for i in LV.ROOMS.size():
		if only >= 0 and i != only:
			continue
		var room: Dictionary = LV.ROOMS[i]
		var b = R.from_rows(room.rows)
		b.brave = brave
		var t := Time.get_ticks_msec()
		var s: Dictionary = SV.solve(b)
		var free = R.from_rows(room.rows)
		free.smalls = []
		var f: Dictionary = SV.solve(free)
		if not s.ok:
			bad += 1
		print("%2d %-24s %s  moves=%d par=%d free=%d states=%d %dms  %s" % [i + 1, room.name,
			"OK " if s.ok else "BAD", s.path.length(), room.get("par", -1), f.path.length(), s.states,
			Time.get_ticks_msec() - t, s.path if s.ok else s.get("why", "")])
	print("UNSOLVABLE: %d" % bad if bad else "ALL SOLVABLE")
	quit(1 if bad else 0)
