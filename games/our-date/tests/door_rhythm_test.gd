extends SceneTree
## The night behind the door (scripts/door_night.gd): each person's rhythm, more phases when more is met,
## talk balloons in the lulls, the shared fast last phase and the fade to white, skip, reduced motion.
## Run: godot --headless --path . -s tests/door_rhythm_test.gd
## Pictures: xvfb-run godot --path . -s tests/door_rhythm_test.gd -- --shot  (/tmp/door_<id>_<moment>.png)

const DN := preload("res://scripts/door_night.gd")

var fails := 0
var shots := false
var queue: Array = []
var f := 0
var at := 0
var cur: Control


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _make(id: String, full: float, reduced := false, place := "rest") -> Control:
	var d: Control = DN.new()
	d.place = place
	d.who_id = id
	d.who = id.capitalize()
	d.night_no = 1
	d.fullness = full
	d.reduced = reduced
	d.font_title = load("res://assets/fonts/Cinzel.ttf")
	d.font_body = load("res://assets/fonts/Nunito.ttf")
	d.font_hand = load("res://assets/fonts/Caveat.ttf")
	d.size = Vector2(1280, 720)
	root.add_child(d)
	if d._plan.is_empty():
		d._make_plan()
	if reduced and d.t < 2.0:
		d._ready()
	return d


func _run(d: Control) -> int:
	var finished := [false]
	d.finished.connect(func(): finished[0] = true)
	var steps := 0
	while not finished[0] and steps < 3000:
		d._process(1.0 / 30.0)
		steps += 1
	return steps


func _initialize() -> void:
	shots = "--shot" in OS.get_cmdline_user_args()
	for id in DN.RHYTHM:
		var lo := _make(id, 0.1)
		var hi := _make(id, 0.95)
		check(lo._plan.size() >= 3 and hi._plan.size() > lo._plan.size(), "%s: more phases when more is met (%d < %d)" % [id, lo._plan.size(), hi._plan.size()])
		check(hi._end_beat > lo._end_beat, "%s: a fuller night lasts longer" % id)
		check(bool(hi._plan.back().get("final", false)) and float(hi._plan.back().lo) == DN.FINAL_TEMPO[0], "%s: the shared fast last phase" % id)
		check(hi._morning - hi._end_beat >= DN.WHITE - 0.01, "%s: a slow fade to white before the morning" % id)
		var gap_t: float = (float(hi._plan[0].b) + float(hi._plan[1].a)) * 0.5
		hi.t = gap_t
		check(int(hi._lull()[0]) == 0 and hi._tempo() == 0.0, "%s: the first lull is quiet" % id)
		var p0: Dictionary = hi._plan[0]
		hi.t = float(p0.a) + 0.1
		var tp: float = hi._tempo()
		check(tp >= float(DN.RHYTHM[id].tempo[0]) - 0.01 and tp <= float(DN.RHYTHM[id].tempo[1]) * 1.3, "%s: the first phase keeps their tempo (%.2f)" % [id, tp])
		hi.t = 0.0
		var steps := _run(hi)
		check(steps < 3000, "%s: the night ends by itself" % id)
		lo.t = 2.0
		lo._skip()
		check(lo.t == lo._morning, "%s: skip goes straight to the morning" % id)
		lo._skip()
		lo._skip()
		check(lo._done, "%s: a second skip ends it, and a third does nothing" % id)
		lo.queue_free()
	check(DN.RHYTHM.aria.tempo[1] < DN.RHYTHM.mara.tempo[0], "Aria is slower than Mara")
	# Nero 22:56-22:57: no passer-by; a soft bounce; a sign that only sways a little; a beat to hang a sound on
	check(not DN.PASSER_BY, "nobody passes the door")
	var bd := _make("aria", 0.8)
	var beats := [0, 0.0, 0.0]
	bd.beat.connect(func(st: float, tp: float, _fin: bool): beats[0] += 1; beats[1] = maxf(beats[1], st); beats[2] = maxf(beats[2], tp))
	var most_sign := 0.0
	var jump := 0.0
	var last_w := 0.0
	bd.t = 0.0
	for i in 1200:
		bd._process(1.0 / 60.0)
		if bd._done:
			break
		most_sign = maxf(most_sign, absf(bd._sg))
		jump = maxf(jump, absf(bd._wave - last_w))
		last_w = bd._wave
	check(beats[0] > 5 and beats[1] > 0.5 and beats[2] > 0.0, "every bump sends a beat (%d, strength %.2f)" % [beats[0], beats[1]])
	check(most_sign > 0.005 and most_sign <= 0.09, "the sign sways a little and never flaps (%.3f rad)" % most_sign)
	check(jump < 0.25, "the up and down never jumps (%.3f per frame)" % jump)
	var ld := _make("aria", 0.8)
	ld.t = 0.0
	var lull_move := 0.0
	for i in 2400:
		ld._process(1.0 / 60.0)
		if ld._done or ld.t > ld._end_beat:
			break
		if ld._tempo() == 0.0 and ld.t > float(ld._plan[0].b) + 0.8 and ld.t < float(ld._plan[1].a):
			lull_move = maxf(lull_move, ld._wave)
	check(lull_move > 0.5, "the bounce keeps going, at pace, while the balloons talk (%.2f)" % lull_move)
	var wd := _make("aria", 0.8)
	wd.t = 0.0
	var over := 0
	for i in 3000:
		wd._process(1.0 / 60.0)
		if wd._done or wd.t > wd._morning:
			break
		var now := 0
		for h in wd._hearts:
			if bool(h.get("over", false)):
				now += 1
		over = maxi(over, now)
	check(wd._waves == 3 and over >= 14, "three waves of many hearts while it goes white (up to %d at once)" % over)
	# Nero 23:55: the thud, the hearts and the low point of the bounce land together
	var sd := _make("aria", 0.8)
	sd.t = 0.0
	var bumps := 0
	var off := 0
	var heartless := 0
	var waves_seen: Array = []
	for i in 4000:
		var before_n: int = sd._hearts.size()
		var wv: int = sd._waves
		sd._process(1.0 / 60.0)
		if sd._done or sd.t > sd._morning:
			break
		if sd._waves > wv:
			waves_seen.append(sd.t)
			if absf(sd._beat_at - sd.t) > 0.0001:
				off += 1
		if absf(sd._beat_at - sd.t) < 0.0001:
			bumps += 1
			if sd._wave > 0.06:
				off += 1
			var white: bool = sd.t >= sd._end_beat
			if not white and sd._hearts.size() <= before_n:
				heartless += 1
	check(bumps > 20 and off == 0, "every thud lands on the low point of the bounce (%d bumps, %d off)" % [bumps, off])
	check(heartless == 0, "every bump before the white puffs hearts with its thud")
	check(waves_seen.size() == 3 and waves_seen[1] - waves_seen[0] > 1.5 and waves_seen[2] - waves_seen[1] > 1.5, "the three waves come well apart (%s)" % str(waves_seen))
	check(DN.RHYTHM.clem.lift > DN.RHYTHM.delia.lift, "Clem bounces higher than Delia")
	var r := _make("clem", 0.9, true)
	check(r.t == 2.0, "reduced motion still starts past the opening line")
	r.queue_free()
	# the night in any of their places (Nero 22:38-22:39): a cover of its own, the place's particles AND the hearts
	var NP = load("res://scripts/warm/night_places.gd")
	for id in NP.NIGHT:
		for pl in NP.PLACES:
			var v: Dictionary = NP.of(id, pl)
			check(String(v.cover) in ["door", "cloth", "shutter", "steam", "water"], "%s/%s: a known cover" % [id, pl])
			check(String(v.open) != "", "%s/%s: an opening line" % [id, pl])
			var d := _make(id, 0.7, false, pl)
			check(d._v.get("cover") == v.cover, "%s/%s: the night uses its place" % [id, pl])
			d.t = float(d._plan[0].a) + 0.5
			d._puff(12)
			check(d._hearts.size() == 12, "%s/%s: hearts always come" % [id, pl])
			if String(v.bits) != "":
				check(d._bits.size() > 0, "%s/%s: its own particles come too, on top of the hearts" % [id, pl])
			var below := 0
			for h in d._hearts:
				if (h.p as Vector2).x > DN.DOOR.position.x - 10 and (h.p as Vector2).x < DN.DOOR.end.x + 10:
					below += 1
			check(below >= 6, "%s/%s: hearts come from where they are" % [id, pl])
			d.t = 0.0
			check(_run(d) < 3000, "%s/%s: ends by itself" % [id, pl])
	check(NP.of("aria", "rest").sign == ["DO NOT", "DISTURB"], "Aria's rest is the original door")
	check(NP.of("mara", "springs").cover == "water", "Mara's springs night is behind the waterfall")
	var rd := _make("delia", 0.8, true, "springs")
	rd._puff(10)
	check(rd._bits.is_empty() and rd._hearts.size() == 10, "reduced motion: hearts only, no extra particles")
	rd.queue_free()
	if not shots:
		print("door_rhythm_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
		quit(fails)
		return
	for id in ["aria", "clem", "mara", "delia"]:
		queue.append(func():
			cur = _make(id, 0.85)
			cur.set_process(false)
			cur.t = float(cur._plan[0].a) + 1.4
			cur._beat = 1.0
			cur._puff(14)
			cur.queue_redraw())
		queue.append(func(): root.get_viewport().get_texture().get_image().save_png("/tmp/door_%s_beat.png" % id); cur.t = float(cur._plan[0].b) + DN.LULL * 0.62; cur._beat = 0.0; cur.queue_redraw())
		queue.append(func(): root.get_viewport().get_texture().get_image().save_png("/tmp/door_%s_lull.png" % id); cur.t = cur._end_beat + DN.WHITE * 0.6; cur.queue_redraw())
		queue.append(func(): root.get_viewport().get_texture().get_image().save_png("/tmp/door_%s_white.png" % id); cur.queue_free())
	for pair in [["aria", "seaside"], ["mara", "springs"], ["delia", "springs"], ["clem", "life"], ["charlotte", "seaside"], ["matilda", "rest"]]:
		queue.append(func():
			cur = _make(pair[0], 0.85, false, pair[1])
			cur.set_process(false)
			cur.t = float(cur._plan[0].a) + 1.4
			cur._beat = 1.0
			cur._puff(16)
			for i in 6:
				for b in cur._bits:
					b.p += b.v * 0.08
					b.age += 0.08
				for h in cur._hearts:
					h.p += h.v * 0.08
					h.age += 0.08
			cur.queue_redraw())
		queue.append(func(): root.get_viewport().get_texture().get_image().save_png("/tmp/night_%s_%s.png" % pair); cur.queue_free())


func _process(_d: float) -> bool:
	if not shots:
		return false
	f += 1
	if f - at < 8:
		return false
	at = f
	if queue.is_empty():
		print("door_rhythm_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
		quit(fails)
		return true
	(queue.pop_front() as Callable).call()
	return false
