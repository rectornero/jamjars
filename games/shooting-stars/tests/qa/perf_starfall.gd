extends SceneTree
## QA perf: bot flies Starfall (stage 5) for N simulated minutes, kept alive (hull refilled), logging peaks + memory.
## godot --headless --path . -s tests/qa/perf_starfall.gd -- minutes=8 ship=contrary keepalive=1
const Sortie := preload("res://scripts/sortie.gd")

func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var minutes := float(args.get("minutes", "8"))
	var keep: bool = args.get("keepalive", "1") == "1"
	var s = Sortie.new()
	s.setup({"ship": args.get("ship", "contrary"), "pilot": args.get("pilot", "nero"), "gear": [], "stage": 5, "gentle": false, "font": ThemeDB.fallback_font, "bot": true, "seed": 11})
	var out := {}
	s.finished.connect(func(r): out.merge(r))
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	var steps := int(minutes * 60 * 60)
	var mb := 0; var mf := 0; var mp := 0; var mx_ms := 0.0; var win_ms := 0.0; var win_max := 0.0; var win_b := 0; var win_f := 0; var win_p := 0
	var refills := 0
	var all_ms: Array = []
	for i in steps:
		if keep and s.hull <= 1:
			s.hull = s.max_hull; refills += 1
		var t0 := Time.get_ticks_usec()
		s._process(1.0 / 60.0)
		var d := (Time.get_ticks_usec() - t0) / 1000.0
		if args.get("hist", "1") == "1": all_ms.append(d)
		mx_ms = maxf(mx_ms, d); win_ms += d; win_max = maxf(win_max, d)
		mb = maxi(mb, s.bullets.size()); mf = maxi(mf, s.foes.size()); mp = maxi(mp, s.parts.size())
		win_b = maxi(win_b, s.bullets.size()); win_f = maxi(win_f, s.foes.size()); win_p = maxi(win_p, s.parts.size())
		if (i + 1) % 1800 == 0:
			print("t=%4.0fs bosses=%d bullets(max30s) %4d foes %3d parts %4d | step avg %.2f max %.2f ms | objs %d static %.1f MB | rings %d floaters %d pickups %d napstars %d hist %d booms %d" % [s.t, s.get("bosses_down") if s.get("bosses_down") != null else -1, win_b, win_f, win_p, win_ms / 1800.0, win_max, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, s.rings.size(), s.floaters.size(), s.pickups.size(), s.napstars.size(), s.history.size(), s.booms.size()])
			win_ms = 0.0; win_max = 0.0; win_b = 0; win_f = 0; win_p = 0
		if not out.is_empty():
			print("finished at t=%.1f: %s" % [s.t, str(out)])
			break
	if all_ms.is_empty(): all_ms = [0.0]
	all_ms.sort()
	print("PEAK bullets %d foes %d parts %d | step max %.2f ms p99 %.2f ms p50 %.2f | hull refills %d" % [mb, mf, mp, mx_ms, all_ms[int(all_ms.size() * 0.99)], all_ms[int(all_ms.size() * 0.5)], refills])
	quit()
