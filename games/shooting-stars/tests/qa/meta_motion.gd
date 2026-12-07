extends SceneTree
## QA (meta): reduce motion in a full bot sortie. timeout 200 godot --headless --path . -s tests/qa/meta_motion.gd
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	for rm in [true, false]:
		for st in [0, 2]:
			var s = Sortie.new()
			s.setup({"ship": "contrary", "pilot": "aria", "gear": [], "stage": st, "gentle": false, "font": ThemeDB.fallback_font, "bot": true, "seed": 7, "reduce_motion": rm})
			var out := {}
			s.finished.connect(func(r): out.merge(r))
			root.add_child(s)
			if s.stage.is_empty(): s._ready()
			s.set_process(false)
			var mx := {"flash": 0.0, "hurt_flash": 0.0, "cutin_t": 0.0, "shake": 0.0, "rings": 0}
			var steps := 0
			while out.is_empty() and steps < 60 * 200:
				if steps % 300 == 0: s.charge = 100.0; s._special()
				s._process(1.0 / 60.0)
				for k in ["flash", "hurt_flash", "cutin_t", "shake"]: mx[k] = maxf(mx[k], float(s.get(k)))
				mx.rings = max(mx.rings, s.rings.size())
				steps += 1
			print("reduce_motion=%s stage=%d cleared=%s hits=%s max=%s" % [rm, st, out.get("cleared"), out.get("hits"), str(mx)])
			s.queue_free()
	quit()
