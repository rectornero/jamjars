extends SceneTree
## QA (play_): godot --headless --path . -s tests/qa/play_sim.gd -- mode=stages|endless|specials|gear|dps|jackpot ...
const D := preload("res://scripts/data.gd")
const Sortie := preload("res://scripts/sortie.gd")
var args := {}

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	match args.get("mode", "stages"):
		"stages": _stages()
		"endless": _endless()
		"specials": _specials()
		"gear": _gear()
		"dps": _dps()
		"jackpot": _jackpot()
	quit()

func _mk(ship: String, pilot: String, stage: int, gentle: bool, seed_v: int, gear := [], bot := true):
	var s = Sortie.new()
	s.setup({"ship": ship, "pilot": pilot, "gear": gear, "stage": stage, "gentle": gentle, "font": ThemeDB.fallback_font, "bot": bot, "seed": seed_v})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	return s

# Fly to the end; track bosses seen and boss damage.
func _fly(s, max_s := 240.0) -> Dictionary:
	var out := {}
	s.finished.connect(func(r): out.merge(r))
	var steps := 0
	var bosses := []
	var boss_dmg := {}
	var last_hp := {}
	while out.is_empty() and steps < int(60 * max_s):
		s._process(1.0 / 60.0)
		steps += 1
		for f in s.foes:
			if f.boss:
				if not f.has("qa"):
					f["qa"] = bosses.size()
					last_hp[f.qa] = f.hp
					bosses.append({"kind": f.kind, "hp": f.max, "t": s.t})
				boss_dmg[f.qa] = float(boss_dmg.get(f.qa, 0.0)) + (float(last_hp[f.qa]) - f.hp)
				last_hp[f.qa] = f.hp
	if out.is_empty():
		out = {"cleared": false, "timeout": true, "sparks": s.sparks, "time": s.t, "hits": s.hits_taken, "bosses": s.bosses_down}
	out["boss_list"] = bosses
	out["boss_dmg"] = boss_dmg
	s.queue_free()
	return out

func _stages() -> void:
	var ships: Array = D.SHIPS.keys() if args.get("ships", "all") == "all" else Array(args.ships.split(","))
	var pilots: Array = D.PILOT_ORDER if args.get("pilots", "nero") == "all" else Array(args.get("pilots", "nero").split(","))
	var stages: Array = [0, 1, 2, 3, 4] if args.get("stage", "story") == "story" else Array(args.stage.split(",")).map(func(x): return int(x))
	var runs := int(args.get("runs", "3"))
	var gentle: bool = args.get("gentle", "0") == "1"
	for st in stages:
		for sh in ships:
			for pl in pilots:
				var w := 0; var sp := 0; var tm := 0.0; var hits := 0; var bossseen := 0; var to := 0; var bad := []
				for r in runs:
					var s = _mk(sh, pl, st, gentle, 2000 + r * 7)
					var o: Dictionary = _fly(s)
					if o.cleared: w += 1
					if o.get("timeout", false): to += 1
					if not o.boss_list.is_empty(): bossseen += 1
					sp += int(o.sparks); tm += float(o.time); hits += int(o.hits)
					for k in ["cleared", "retreated", "sparks", "lost", "kills", "hits", "time", "stage", "ship", "pilot", "endless", "bosses"]:
						if not o.has(k): bad.append("missing " + k)
					if o.cleared and (o.boss_list.is_empty() or float(o.boss_dmg.values()[0]) < float(o.boss_list[0].hp) * 0.99): bad.append("cleared w/o boss kill")
					if o.cleared and int(o.kills) <= 0: bad.append("cleared 0 kills")
				print("ROW st=%d ship=%s pilot=%s gentle=%d clear=%d/%d sparks=%.1f time=%.0f hits=%.1f boss_seen=%d timeouts=%d %s" % [st, sh, pl, int(gentle), w, runs, sp / float(runs), tm / runs, hits / float(runs), bossseen, to, ",".join(bad)])

func _endless() -> void:
	var ship: String = args.get("ships", "contrary")
	var pl: String = args.get("pilots", "nero")
	var runs := int(args.get("runs", "3"))
	# Natural long runs.
	for r in runs:
		var s = _mk(ship, pl, 5, args.get("gentle", "0") == "1", 3000 + r)
		var o: Dictionary = _fly(s, float(args.get("max", "600")))
		print("ENDLESS natural seed=%d cleared=%s timeout=%s time=%.0f bosses=%d sparks=%d hits=%d kills=%s order=%s dmg=%s" % [3000 + r, o.cleared, o.get("timeout", false), o.time, int(o.bosses), int(o.sparks), int(o.hits), o.get("kills"), str(o.boss_list.map(func(b): return "%s@%.0f(hp%.0f)" % [b.kind, b.t, b.hp])), str(o.boss_dmg)])
	# Immortal run: 8 simulated minutes with hull pinned, to see rotation over laps, then let hull run out.
	var s2 = _mk(ship, pl, 5, false, 4242)
	var out := {}
	s2.finished.connect(func(r): out.merge(r))
	var seen := []
	var known := {}
	for i in 60 * 480:
		s2.hull = s2.max_hull
		s2._process(1.0 / 60.0)
		for f in s2.foes:
			if f.boss and not f.has("qa"):
				f["qa"] = 1
				seen.append("%s@%.0f hp%.0f" % [f.kind, s2.t, f.max])
		if not out.is_empty(): break
	print("ENDLESS immortal 480s: t=%.0f bosses_down=%d foes=%d bullets=%d seen=%s" % [s2.t, s2.bosses_down, s2.foes.size(), s2.bullets.size(), str(seen)])
	# Now let hull run out.
	var steps := 0
	while out.is_empty() and steps < 60 * 300:
		s2.invuln = 0.0
		s2._process(1.0 / 60.0)
		steps += 1
	print("ENDLESS hull-out after +%.0fs: %s" % [steps / 60.0, str(out)])
	# Retreat.
	var s3 = _mk(ship, pl, 5, false, 55)
	var o3 := {}
	s3.finished.connect(func(r): o3.merge(r))
	for i in 60 * 90: s3._process(1.0 / 60.0)
	s3._end(false, true)
	s3._end(false, false)  # second call must be ignored
	print("ENDLESS retreat: ", o3)
	# Forced rotation: 11 bosses via endless_test approach.
	var s4 = _mk(ship, pl, 5, false, 9)
	var rot := []
	for i in 11:
		s4.t = s4.next_boss_t
		s4._spawn(0.016)
		var b = null
		for f in s4.foes:
			if f.boss: b = f
		rot.append("%s(%.0f)" % [b.kind, b.max])
		s4._damage(b, 1e9)
		s4.foes = s4.foes.filter(func(x): return x.hp > 0.0)
	print("ENDLESS forced rotation: ", rot, " next_boss_t-t=", s4.next_boss_t - s4.t)

func _specials() -> void:
	for pl in D.PILOT_ORDER:
		var s = _mk("contrary", pl, 1, false, 77)
		for i in 60 * 20: # fly 20 s
			s.charge = 0.0
			s._process(1.0 / 60.0)
		# meter fill check
		var c0: float = s.charge
		for i in 60 * 5: s._process(1.0 / 60.0)
		var filled: float = s.charge - c0
		s.bot = false
		# Empty meter: nothing happens.
		s.charge = 99.0
		var snap := _snap(s)
		s._special()
		var empty_ok: bool = s.charge == 99.0 and s.audit_t == snap.audit and s.wall_t == snap.wall and s.charge_t == snap.dash
		# Set up a scene: two foes near, enemy bullets on screen, hull 2.
		s.foes = s.foes.filter(func(f): return f.boss)
		var f1 = s._foe("armadillo", s.pos + Vector2(200, 0))
		var f2 = s._foe("jelly", s.pos + Vector2(600, 100))
		f1.hp = 500; f1.max = 500; f2.hp = 500; f2.max = 500
		s.bullets.clear()
		for k in 5: s._enemy_bullet(s.pos + Vector2(250 + k * 40, -150), Vector2(-100, 0))
		s._enemy_bullet(s.pos + Vector2(700, 0), Vector2(-100, 0))
		var pos_then: Vector2 = s.pos
		s.hull = 2
		# Zephir: fake history.
		if pl == "zephir":
			s.history = [{"p": Vector2(300, 300), "h": 4}]
		s.charge = 100.0
		var before := _snap(s)
		var hp1: float = f1.hp; var hp2: float = f2.hp
		s._special()
		var after := _snap(s)
		var enemy_b: int = s.bullets.filter(func(b): return b.enemy).size()
		var own_b: int = s.bullets.filter(func(b): return not b.enemy).size()
		var desc := "charge %.0f->%.0f hull %d->%d shield %d audit %.1f wall %.1f dash %.1f invuln %.1f biscuit %.1f pos %s->%s ebul %d->%d own %d f1 %.0f->%.0f f2 %.0f->%.0f ally1=%s ally2=%s" % [before.charge, after.charge, before.hull, after.hull, s.shield, s.audit_t, s.wall_t, s.charge_t, s.invuln, s.biscuit_t, str(pos_then), str(s.pos), 6, enemy_b, own_b, hp1, f1.hp, hp2, f2.hp, f1.ally, f2.ally]
		# Follow-up: run 2 s, check effect over time.
		var hpA: float = f1.hp
		var hits0: int = s.hits_taken
		var follow := ""
		match pl:
			"laura":
				var h = f2.hp; s._damage(f2, 1.0); follow = "audit dmg of 1.0 -> %.1f" % (h - f2.hp)
			"matilda":
				var rev: Array = s.bullets.filter(func(b): return not b.enemy and b.dmg == 2.0)
				follow = "reversed %d, vx>0: %s" % [rev.size(), str(rev.all(func(b): return b.v.x > 0))]
			"wilhelm":
				s._hurt(); follow = "hurt during wall -> hits %d->%d" % [hits0, s.hits_taken]
			"aria":
				s.invuln = 0; s._hurt(); follow = "first hurt after shield -> hull %d shield %d" % [s.hull, s.shield]
			"nero":
				for i in 60 * 11: s._process(1.0 / 60.0)
				follow = "after 11s ally foe in list: %s" % str(s.foes.has(f1))
			"lucene":
				for i in 60 * 2: s._process(1.0 / 60.0)
				follow = "after 2s f2 hp %.0f, f1 hp %.0f" % [f2.hp, f1.hp]
			"mara":
				var x0: float = s.pos.x
				for i in 30: s._process(1.0 / 60.0)
				follow = "dash 0.5s moved x %+.0f" % (s.pos.x - x0)
		print("SPECIAL %-9s meter+5s=%.1f empty_blocked=%s | %s | %s" % [pl, filled, empty_ok, desc, follow])
		s.queue_free()

func _snap(s) -> Dictionary:
	return {"charge": s.charge, "hull": s.hull, "audit": s.audit_t, "wall": s.wall_t, "dash": s.charge_t}

func _gear() -> void:
	var gl: Array = D.GEAR.keys()
	for g in gl:
		var s = _mk("contrary", "nero", 1, false, 88, [g])
		var b = _mk("contrary", "nero", 1, false, 88, [])
		var info := "max_hull %d vs %d charge0 %.0f vs %.0f gold_shield %d nap_due %s" % [s.max_hull, b.max_hull, s.charge, b.charge, s.gold_shield, str(s.nap_due)]
		# fire rate: count shots over 10 s with bot off
		s.bot = false; b.bot = false
		var ns := 0; var nb := 0
		for i in 600:
			s.fire_cd = s.fire_cd; var c1: int = s.bullets.size(); s._fire(1.0 / 60.0); ns += s.bullets.size() - c1
			var c2: int = b.bullets.size(); b._fire(1.0 / 60.0); nb += b.bullets.size() - c2
		info += " shots10s %d vs %d" % [ns, nb]
		# pierce
		info += " pierce %d" % (s.bullets[-1].pierce if s.bullets.size() else -1)
		s.bullets.clear(); b.bullets.clear()
		# enemy bullet speed over 1 s
		s._enemy_bullet(Vector2(1000, 300), Vector2(-200, 0)); b._enemy_bullet(Vector2(1000, 300), Vector2(-200, 0))
		s.pos = Vector2(100, 600); b.pos = Vector2(100, 600)
		for i in 60: s._update_bullets(1.0 / 60.0); b._update_bullets(1.0 / 60.0)
		info += " ebullet moved %.0f vs %.0f" % [1000 - s.bullets[0].p.x, 1000 - b.bullets[0].p.x]
		# charge gain per 10 dmg
		var f = s._foe("armadillo", Vector2(900, 300)); f.hp = 999
		var fb = b._foe("armadillo", Vector2(900, 300)); fb.hp = 999
		s.charge = 0; b.charge = 0; s._damage(f, 10); b._damage(fb, 10)
		info += " charge/10dmg %.1f vs %.1f" % [s.charge, b.charge]
		# pickup reach: spark at 250 px
		s.pickups = [{"p": s.pos + Vector2(250, 0), "v": Vector2.ZERO, "t": 0.0}]
		b.pickups = [{"p": b.pos + Vector2(250, 0), "v": Vector2.ZERO, "t": 0.0}]
		s._update_pickups(0.1); b._update_pickups(0.1)
		info += " spark@250 vx %.0f vs %.0f" % [s.pickups[0].v.x if s.pickups.size() else 0.0, b.pickups[0].v.x if b.pickups.size() else 0.0]
		# hurt: shield
		s.invuln = 0; s.foes.clear(); s.bullets.clear(); var h0: int = s.hull; s._hurt()
		info += " first hurt hull %d->%d" % [h0, s.hull]
		# wrench: hull down then 12s no hit
		s.hull = s.max_hull - 1; s.no_hit_t = 0; s.bot = false
		for i in 60 * 13: s._timers(1.0 / 60.0)
		info += " wrench hull %d/%d" % [s.hull, s.max_hull]
		# sparks cut on end
		var out := {}
		s.finished.connect(func(r): out.merge(r))
		s.done = false; s.sparks = 100; s._end(false)
		info += " end sparks %d lost %d" % [out.sparks, out.lost]
		print("GEAR %-14s %s" % [g, info])
		s.queue_free(); b.queue_free()
	# Pocket star full flight: stars spawned
	for gs in [[], ["pocket_star"], ["spare_biscuit", "pocket_star"], ["heart_lantern", "gold_contract"], ["spare_match", "form_7b"], ["vault_keys", "big_wrench"], ["colour_tabs", "nap_cushion"]]:
		var w := 0; var sp := 0; var hits := 0; var stars := 0
		for r in 4:
			var s = _mk("contrary", "martin", 4, false, 600 + r, gs)
			var n0 := 0
			var cnt := [0]
			var o := {}
			s.finished.connect(func(x): o.merge(x))
			var seen := {}
			while o.is_empty() and s.t < 240:
				s._process(1.0 / 60.0)
				for n in s.napstars:
					if not seen.has(n): seen[n] = true
			stars += seen.size()
			if o.get("cleared", false): w += 1
			sp += int(o.get("sparks", 0)); hits += int(o.get("hits", 0))
			s.queue_free()
		print("GEARFLY stage4 martin %s clear %d/4 sparks %.1f hits %.1f napstars/run %.1f" % [str(gs), w, sp / 4.0, hits / 4.0, stars / 4.0])

func _dps() -> void:
	for sh in D.SHIPS.keys():
		var res := []
		for r in [40.0, 90.0]:
			var s = _mk(sh, "nero", 0, false, 5, [], false)
			s.wing_due = false; s.nap_due = []; s.boss_on = true  # no spawns
			var f = s._foe("armadillo", Vector2(700, 380)); f.r = r
			f.hp = 1e9; f.max = 1e9
			var dealt10 := 0.0
			var fps := int(args.get("fps", "60"))
			for i in fps * 40:
				s.charge = 0; s.invuln = 99.0; s.hull = s.max_hull
				s.bullets = s.bullets.filter(func(b): return not b.enemy)
				s._process(1.0 / fps)
				f.p = Vector2(700, 380); f.t = 0.0
				if i == fps * 10: dealt10 = 1e9 - f.hp
			res.append([dealt10 / 10.0, (1e9 - f.hp) / 40.0, (1e9 - f.hp - dealt10) / 30.0])
			s.queue_free()
		var w: Dictionary = D.SHIPS[sh].weapon
		var theo: float = float(w.n) * float(w.rate) * float(w.dmg)
		if w.kind == "bomb": theo = float(w.rate) * (float(w.dmg) * 0.5 + float(w.frag))
		if w.kind == "jackpot": theo *= 1.2
		if w.kind == "rampup": theo = float(w.max_rate) * float(w.dmg)
		print("DPS %-12s kind=%-8s theo=%.2f  r40: first10s=%.2f steady=%.2f  r90: first10s=%.2f steady=%.2f" % [sh, w.kind, theo, res[0][0], res[0][2], res[1][0], res[1][2]])

func _jackpot() -> void:
	var s = _mk("jackpot", "nero", 0, false, int(args.get("seed", "1")), [], false)
	var cnt := {}
	var n := 0
	var tot := 0.0
	for i in 100000:
		s.bullets.clear(); s.floaters.clear()
		s.fire_cd = 0.0
		s._fire(0.0)
		for b in s.bullets:
			var m: float = snappedf(b.dmg / 1.7, 0.01)
			cnt[m] = int(cnt.get(m, 0)) + 1; n += 1; tot += m
	var keys := cnt.keys(); keys.sort()
	for k in keys: print("JACKPOT x%.0f: %.2f%%" % [k, 100.0 * cnt[k] / n])
	print("JACKPOT mean mult %.4f over %d shots" % [tot / n, n])
