extends SceneTree
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	var s = Sortie.new()
	s.setup({"ship": "contrary", "pilot": "nero", "gear": [], "stage": 1, "font": ThemeDB.fallback_font, "bot": false, "seed": 3})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	s.wing_due = false
	var f1 = s._foe("armadillo", s.pos + Vector2(200, 0))
	s.charge = 100.0
	s._special()
	for i in 60 * 12:
		s._process(1.0 / 60.0)
		if i % 120 == 0: print("t=%.1f ally=%s ally_t=%.1f hp=%.1f gone=%s in_list=%s p=%s" % [s.t, f1.ally, f1.ally_t, f1.hp, f1.get("gone", false), s.foes.has(f1), str(f1.p)])
	print("final in_list=", s.foes.has(f1), " n_foes=", s.foes.size(), " kills=", s.kills)
	quit()
