extends SceneTree
const D := preload("res://scripts/data.gd")
const C := preload("res://scripts/cards.gd")
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	var by_kind := {}; var by_fac := {}
	for sid in D.SHIPS:
		by_kind[D.SHIPS[sid].weapon.kind] = sid
		if not by_fac.has(D.SHIPS[sid].faction): by_fac[D.SHIPS[sid].faction] = sid
	var args := OS.get_cmdline_user_args()
	var stage := 5 if args.has("starfall") else 4
	var simsec := 90.0
	for id in C.CARDS:
		var tag: String = C.CARDS[id].tag
		var ship := "contrary"; var pilot := "nero"; var gear := []
		if tag.begins_with("wpn:"): ship = by_kind.get(tag.substr(4), "MISSING")
		elif tag.begins_with("fac:"): ship = by_fac.get(tag.substr(4), "MISSING")
		elif tag.begins_with("pilot:"): pilot = tag.substr(6)
		elif tag.begins_with("gear:"): gear = [tag.substr(5)]
		if ship == "MISSING": print("CARD %s: no ship has %s" % [id, tag]); continue
		var mx: int = C.CARDS[id].max
		var base = _mk(ship, pilot, gear, stage)
		var s = _mk(ship, pilot, gear, stage)
		if id == "knock_off": s._take("hot_barrels")
		for k in mx: s._take(id)
		var a = _probe(base); var b = _probe(s)
		var diff := []
		for k in a: if str(a[k]) != str(b[k]): diff.append("%s %s->%s" % [k, a[k], b[k]])
		# fly
		s.bot = true
		var out := {}
		s.finished.connect(func(r): out.merge(r))
		var st := 0
		while out.is_empty() and st < int(60 * simsec):
			s._process(1.0 / 60.0); st += 1
		var r = out if not out.is_empty() else {"cleared": "timeout", "kills": s.kills, "cards": s.pw.keys()}
		print("CARD %-15s x%d on %s/%s/%s  pw=%s  diff: %s | sortie: cleared=%s kills=%s picks=%d" % [id, mx, ship, pilot, gear, s.pw, ", ".join(diff), r.cleared, r.kills, s.picks])
		base.free(); s.free()
	print("EACHDONE")
	quit()

func _mk(ship, pilot, gear, stage):
	var s = Sortie.new()
	s.setup({"ship": ship, "pilot": pilot, "gear": gear, "stage": stage, "font": ThemeDB.fallback_font, "bot": false, "seed": 5})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	s.wing_due = false
	return s

func _probe(s) -> Dictionary:
	var o := {"hull": s.hull, "max_hull": s.max_hull, "shield": s.shield, "gold": s.gold_shield, "ratemult": snappedf(s._rate_mult(), 0.001), "nspd": snappedf(s._nspd(), 0.001)}
	s.fire_cd = 0.0
	var n0: int = s.bullets.size()
	s._fire(1.0 / 60.0)
	var nb = s.bullets.slice(n0)
	var dm := 0.0; var pr := 0
	for b in nb:
		dm += float(b.get("dmg", 0)); pr = maxi(pr, int(b.get("pierce", 0)))
	o["bullets"] = nb.size(); o["dmg"] = snappedf(dm, 0.01); o["pierce"] = pr
	o["frag"] = nb.map(func(x): return x.get("frag", 0)).max() if nb.size() > 0 else 0
	o["homing"] = nb.filter(func(x): return x.get("home", x.get("homing", false))).size()
	s.bullets.clear()
	return o
