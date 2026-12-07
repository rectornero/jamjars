extends SceneTree
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	var s = Sortie.new()
	s.setup({"ship": "contrary", "pilot": "nero", "gear": [], "stage": 5, "gentle": false, "font": ThemeDB.fallback_font, "bot": true, "seed": 7})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	for i in 6:
		s.t = s.next_boss_t
		s._spawn(0.016)
		var b = null
		for f in s.foes:
			if f.boss: b = f
		print("boss ", b.kind, " ", b.name, " hp ", b.hp)
		s._damage(b, 99999.0)
		print("  down=", s.bosses_down, " boss_on=", s.boss_on, " next=", s.next_boss_t, " ended=", s.done)
		s.foes = s.foes.filter(func(x): return x.hp > 0.0)
	quit()
