extends SceneTree
## Reachability: for every day of many noisy weeks, tries each Want alone (focused bot, several seeds)
## from the day's start. Reports how often each (day, Want) was ever managed.
## godot --headless --path . -s tests/reach.gd -- weeks=10 tries=6 noise=0.25
const House := preload("res://scripts/house.gd")
const Bot := preload("res://scripts/bot.gd")

func _play(h) -> void:
	var guard := 0
	while not h.s.over and guard < 400:
		guard += 1
		var c: Array = Bot.choose(h)
		if not h.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO):
			h.act("loaf")

func _init() -> void:
	var weeks := 10
	var n := 6
	var noise := 0.25
	for a in OS.get_cmdline_user_args():
		if a.begins_with("weeks="): weeks = int(a.substr(6))
		if a.begins_with("tries="): n = int(a.substr(6))
		if a.begins_with("noise="): noise = float(a.substr(6))
	var got := {}
	var tries := {}
	for wk in weeks:
		var h = House.new()
		while true:
			var snap: Dictionary = h.snapshot()
			var day: int = h.week.day + 1
			for w in h.s.wants:
				var k := "d%02d %s" % [day, w]
				var ok := false
				for i in n:
					h.restore(snap)
					Bot.focus = w
					Bot.last_want = ""
					Bot.noise = 0.0 if i == 0 else noise
					Bot.rng.seed = 1000 * wk + 31 * i + day
					_play(h)
					if h.s.done.get(w, false):
						ok = true
						break
				tries[k] = tries.get(k, 0) + 1
				if ok:
					got[k] = got.get(k, 0) + 1
			h.restore(snap)
			Bot.focus = ""
			Bot.noise = noise
			Bot.rng.seed = 77 + wk
			_play(h)
			if not h.next_day():
				break
	var keys := tries.keys()
	keys.sort()
	for k in keys:
		var pc := int(100.0 * got.get(k, 0) / tries[k])
		print("%-16s %3d%%%s" % [k, pc, "   <-- never" if pc == 0 else ""])
	quit()
