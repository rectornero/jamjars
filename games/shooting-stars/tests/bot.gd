extends SceneTree
## Sim harness: the bot flies sorties at fixed 60 fps steps, headless.
## godot --headless --path . -s tests/bot.gd -- runs=3 ships=contrary,cutter pilots=nero stage=all gentle=0

const D := preload("res://scripts/data.gd")
const Sortie := preload("res://scripts/sortie.gd")

func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var runs := int(args.get("runs", "2"))
	var ships: Array = Array(args.get("ships", "contrary").split(","))
	if args.get("ships", "") == "all": ships = D.SHIPS.keys()
	var pilots: Array = Array(args.get("pilots", "nero").split(","))
	if args.get("pilots", "") == "all": pilots = D.PILOT_ORDER
	var stages: Array = range(D.STAGES.size()) if args.get("stage", "all") == "all" else [int(args.stage)]
	var gentle: bool = args.get("gentle", "0") == "1"
	var t0 := Time.get_ticks_msec()
	for st in stages:
		for sh in ships:
			for pl in pilots:
				var wins := 0; var sp := 0; var tm := 0.0; var hits := 0
				for r in runs:
					var res := _fly(sh, pl, st, gentle, r)
					if res.cleared: wins += 1
					sp += int(res.sparks); tm += float(res.time); hits += int(res.hits)
				print("stage %d %-12s %-9s clear %d/%d  sparks/run %.1f  time %.0fs  hits %.1f" % [st, sh, pl, wins, runs, sp / float(runs), tm / runs, hits / float(runs)])
	print("done in %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()

func _fly(ship: String, pilot: String, stage: int, gentle: bool, seed_v: int) -> Dictionary:
	var s = Sortie.new()
	s.setup({"ship": ship, "pilot": pilot, "gear": [], "stage": stage, "gentle": gentle, "font": ThemeDB.fallback_font, "bot": true, "seed": 1000 + seed_v})
	var out := {}
	s.finished.connect(func(r): out.merge(r))
	root.add_child(s)
	if s.stage.is_empty():
		s._ready()
	s.set_process(false)
	var steps := 0
	while out.is_empty() and steps < 60 * 240:
		s._process(1.0 / 60.0)
		steps += 1
	if out.is_empty():
		out = {"cleared": false, "sparks": s.sparks, "time": s.t, "hits": s.hits_taken}
	s.queue_free()
	return out
