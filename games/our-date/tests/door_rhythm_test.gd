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


func _make(id: String, full: float, reduced := false) -> Control:
	var d: Control = DN.new()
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
	check(DN.RHYTHM.clem.lift > DN.RHYTHM.delia.lift, "Clem bounces higher than Delia")
	var r := _make("clem", 0.9, true)
	check(r.t == 2.0, "reduced motion still starts past the opening line")
	r.queue_free()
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
