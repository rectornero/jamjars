extends SceneTree
const D := preload("res://scripts/data.gd")
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	_run.call_deferred()
func mk(ship := "contrary", pilot := "nero", gear := [], stage := 0):
	var s = Sortie.new()
	s.setup({"ship": ship, "pilot": pilot, "gear": gear, "stage": stage, "font": ThemeDB.fallback_font, "bot": false, "seed": 9})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	s.wing_due = false; s.nap_due = []
	return s
func _run() -> void:
	# fire rate actual vs nominal
	for hb in [0, 1, 2, 4]:
		for sh in ["contrary", "cutter"]:
			var s = mk(sh); s.pw = {"hot_barrels": hb} if hb > 0 else {}
			s.boss_on = true; s.spawn_cd = 999.0
			var v := 0
			for i in 600:
				var v0: int = s.volley
				s._fire(1.0 / 60.0)
				v += s.volley - v0
			print("FIRE %s hot_barrels=%d nominal %.2f/s actual %.2f/s" % [sh, hb, D.SHIPS[sh].weapon.rate * s._rate_mult(), v / 10.0])
			s.free()
	# specials with pilot cards
	for pr in [["laura", "compound", "audit_t"], ["wilhelm", "thicker_wall", "wall_t"], ["mara", "longer_charge", "charge_t"], ["aria", "second_cup", "shield"], ["martin", "second_biscuit", "hull"], ["zephir", "spare_seconds", "hull"]]:
		var vals := []
		for on in [0, 1]:
			var s = mk("contrary", pr[0])
			if pr[2] == "hull": s.max_hull = 8; s.hull = 2
			if on: s.pw[pr[1]] = 1
			s.charge = 100.0
			s._special()
			vals.append(s.get(pr[2]))
			s.free()
		print("SPECIAL %s %s: %s without -> %s with" % [pr[0], pr[1], vals[0], vals[1]])
	for pl in [["lucene", "encore"], ["nero", "more_friends"], ["charlotte", "bigger_fire"]]:
		var res := []
		for on in [0, 1]:
			var s = mk("contrary", pl[0]); s.boss_on = true; s.spawn_cd = 999
			for i in 6: s._foe("moth", s.pos + Vector2(150 + i * 50, 0)).hp = 999.0
			if on: s.pw[pl[1]] = 1
			s.charge = 100.0
			var b0: int = s.bullets.size()
			s._special()
			res.append("bullets+%d allies=%d hurtfoes=%d" % [s.bullets.size() - b0, s.foes.filter(func(f): return f.ally).size(), s.foes.filter(func(f): return f.hp < 999.0).size()])
			s.free()
		print("SPECIAL %s %s: %s" % [pl[0], pl[1], res])
	# passives
	var s = mk("rateup"); 
	for i in 60: s._fire(1.0/60.0)
	var r0 = s.ramp; s.free()
	s = mk("rateup"); s.pw["warm"] = 1
	for i in 60: s._fire(1.0/60.0)
	print("WARM ramp after 1 s: %.3f -> %.3f" % [r0, s.ramp]); s.free()
	for on in [0, 1]:
		s = mk("cutter"); if on: s.pw["triplicate"] = 1
		var n := 0
		for i in 3: s.fire_cd = 0; var b0: int = s.bullets.size(); s._fire(0.0); n += s.bullets.size() - b0
		print("TRIPLICATE=%d bullets over 3 volleys: %d" % [on, n]); s.free()
	for on in [0, 1]:
		s = mk(); if on: s.pw["good_bones"] = 1
		for i in 5: s.bullets.append({"p": s.pos + Vector2(100, 0), "v": Vector2.ZERO, "enemy": true, "life": 5.0, "dmg": 1.0, "r": 6.0, "col": Color.RED})
		s.invuln = 0; s.shield = 0; s._hurt()
		print("GOOD_BONES=%d enemy bullets alive after hit: %d invuln=%.2f" % [on, s.bullets.filter(func(b): return b.enemy and b.life > 0).size(), s.invuln]); s.free()
	for on in [0, 1]:
		s = mk("letter"); s.boss_on = true; s.spawn_cd = 999; if on: s.pw["lantern_glow"] = 1
		var f = s._foe("armadillo", s.pos + Vector2(80, 0)); f.hp = 100.0
		for i in 60: s._card_timers(1.0/60.0); f.p = s.pos + Vector2(80, 0)
		print("LANTERN_GLOW=%d foe hp after 1 s near: %.1f" % [on, f.hp]); s.free()
	for on in [0, 1]:
		s = mk("contrary", "nero", ["spare_biscuit"]); if on: s.pw["biscuit_tin"] = 1
		s.charge = 0; s._spawn_boss(); print("BISCUIT_TIN=%d charge at boss: %.0f" % [on, s.charge]); s.free()
	for on in [0, 1]:
		s = mk("contrary", "nero", ["gold_contract"]); if on: s.pw["fine_print"] = 1
		s.gold_shield = 0; s._spawn_boss(); print("FINE_PRINT=%d gold at boss: %d" % [on, s.gold_shield]); s.free()
	for on in [0, 2]:
		s = mk(); if on: s.pw["deflector"] = on
		s.shield = 0; s._spawn_boss(); print("DEFLECTOR=%d shield at boss: %d" % [on, s.shield]); s.free()
	for on in [0, 1]:
		s = mk("jackpot"); if on: s.pw["dice"] = 1
		var zero := 0; var tot := 0
		for i in 400:
			s.fire_cd = 0; var b0: int = s.bullets.size(); s._fire(0.0)
			for b in s.bullets.slice(b0): tot += 1; if float(b.dmg) == 0.0: zero += 1
			s.bullets.clear()
		print("DICE=%d jackpot zero-dmg shots %d/%d" % [on, zero, tot]); s.free()
	# new enemies
	print("== NEW ENEMIES")
	s = mk("contrary", "nero", [], 3); s.boss_on = true; s.spawn_cd = 999
	var sl = s._foe("slime", Vector2(700, 300)); s._damage(sl, 999.0)
	for i in 5: s._update_foes(1.0/60.0)
	print("slime killed -> slimelets: ", s.foes.filter(func(f): return f.kind == "slimelet").size())
	s.foes.clear()
	var ne = s._foe("nest", Vector2(900, 300))
	for i in 600: s._update_foes(1.0/60.0); ne.p.x = 900
	print("nest after 10 s: drips spawned ", s.foes.filter(func(f): return f.kind == "drip").size())
	s.foes.clear(); s.pickups.clear()
	for i in 5: s.pickups.append({"p": Vector2(600, 300 + i * 4), "v": Vector2.ZERO, "t": 0.0})
	var th = s._foe("thief", Vector2(800, 300), {"stolen": 0})
	s.pos = Vector2(100, 600)
	for i in 120: s._update_foes(1.0/60.0); s._update_pickups(1.0/60.0)
	print("thief stolen=%d pickups left=%d" % [th.stolen, s.pickups.size()])
	var sp0: int = s.sparks; var pk0: int = s.pickups.size()
	s._damage(th, 99.0); for i in 3: s._update_foes(1.0/60.0)
	print("thief killed: pickups dropped %d (stolen sparks returned? )" % [s.pickups.size() - pk0])
	s.free()
	s = mk("contrary", "nero", [], 5); s.pw = {}
	s._spawn_boss()
	var lv = s.foes.filter(func(f): return f.boss)[0]
	print("Starfall first boss: ", lv.kind, " name ", lv.name, " hp ", lv.hp)
	s.invuln = 999.0
	for i in 1200: s._process(1.0/60.0); s.invuln = 999.0
	print("leviathan after 20 s: enemy bullets ", s.bullets.filter(func(b): return b.enemy).size(), " foes ", s.foes.size())
	s._damage(lv, 99999.0)
	for i in 200: s._process(1.0/60.0)
	print("leviathan killed: bosses_down=", s.bosses_down, " done=", s.done)
	print("PROBEDONE")
	quit()
