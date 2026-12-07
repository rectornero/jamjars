extends SceneTree
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	for dist in [80.0, 200.0, 400.0]:
		var s = Sortie.new()
		s.setup({"ship": "parcel", "pilot": "nero", "gear": [], "stage": 0, "font": ThemeDB.fallback_font, "bot": false, "seed": 3})
		root.add_child(s)
		if s.stage.is_empty(): s._ready()
		s.set_process(false)
		s.wing_due = false; s.nap_due = []; s.boss_on = true
		var f = s._foe("armadillo", s.pos + Vector2(46 + dist, 0)); f.hp = 1000.0; f.max = 1000.0
		s.fire_cd = 0.0
		s._fire(0.0)
		s.fire_cd = 99.0
		var maxb := 0
		for i in 90:
			f.p = s.pos + Vector2(46 + dist, 0)
			s._update_bullets(1.0 / 60.0)
			maxb = maxi(maxb, s.bullets.filter(func(b): return not b.enemy).size())
		print("PARCEL foe at %.0f px: damage from one parcel = %.1f (max own bullets alive %d)" % [dist, 1000.0 - f.hp, maxb])
		s.queue_free()
	quit()
