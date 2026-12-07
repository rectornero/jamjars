extends SceneTree
## Headless sim: godot --headless --path . -s tests/sim.gd -- n=300 skill=1.0
## Prints the verdict spread per evening, biscuits per evening and how often she catches the bot.

const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/bot.gd")
const E := preload("res://scripts/evenings.gd")


func _init() -> void:
	var args := {"n": "300", "skill": "1.0"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var n := int(args.n)
	var skill := float(args.skill)
	var t0 := Time.get_ticks_msec()
	var all_b := 0
	for ev in E.EVENINGS:
		var tally := {}
		var biscuits := 0
		var peak := 0.0
		for i in n:
			var g = R.new()
			g.setup(1000 + i * 7, ev)
			while not g.is_over():
				var c: int = B.choose(g, skill) if g.to_play() == R.ME else g.nonna_choice()
				g.play(c)
			var v: Dictionary = g.verdict(ev)
			tally[v.id] = tally.get(v.id, 0) + 1
			biscuits += v.biscuits
			peak += g.peak
		all_b += biscuits
		var line := "%-28s" % ev.name
		for k in ["perfect", "lovely", "easy", "draw", "won", "caught"]:
			line += " %s %3d%%" % [k, int(100.0 * tally.get(k, 0) / n)]
		line += "  biscuits/ev %.1f  peak %.0f" % [float(biscuits) / n, peak / n]
		print(line)
	print("avg biscuits per evening %.2f; %d evenings in %d ms" % [float(all_b) / (n * E.EVENINGS.size()), n * E.EVENINGS.size(), Time.get_ticks_msec() - t0])
	quit()
