extends SceneTree
## QA perf: inject N enemy bullets + foes + particles into a Starfall sortie and time _process (and frames when rendered).
## headless: godot --headless --path . -s tests/qa/perf_bench.gd
## rendered: xvfb-run -a godot --path . -s tests/qa/perf_bench.gd -- render=1
const Sortie := preload("res://scripts/sortie.gd")
var render := false
var s

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "render=1": render = true
	if render:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	_run()

func _mk():
	var x = Sortie.new()
	x.setup({"ship": "contrary", "pilot": "nero", "gear": [], "stage": 5, "gentle": false, "font": ThemeDB.fallback_font, "bot": true, "seed": 7})
	root.add_child(x)
	if x.stage.is_empty(): x._ready()
	x.set_process(false)
	return x

func _load(x, nb: int, nf: int, np: int) -> void:
	# keep counts topped up: slow rings in mid-screen, away from the player
	var need := nb - _enemy_count(x)
	var c := Vector2(900, 380)
	while need > 0:
		var k := mini(need, 40)
		x._ring(c + Vector2(x.rng.randf_range(-250, 250), x.rng.randf_range(-250, 250)), k, 8.0, x.rng.randf() * TAU)
		need -= k
	while x.foes.size() < nf:
		x._foe("moth", Vector2(x.rng.randf_range(500, 1200), x.rng.randf_range(100, 680)), {"ph": 0.0})
	while x.parts.size() < np:
		x._part(Vector2(x.rng.randf_range(0, 1280), x.rng.randf_range(60, 700)), Vector2(x.rng.randf_range(-30, 30), x.rng.randf_range(-30, 30)), Color.WHITE, 2.0, 3.0)

func _enemy_count(x) -> int:
	var n := 0
	for b in x.bullets:
		if b.enemy: n += 1
	return n

func _run() -> void:
	if render:
		await process_frame
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var cases := [[0, 0, 0], [500, 20, 200], [1000, 40, 500], [2000, 60, 1000], [5000, 100, 2000], [10000, 100, 2000]]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("cases="):
			cases = []
			for c in a.substr(6).split(","):
				var q := c.split(":")
				cases.append([int(q[0]), int(q[1]), int(q[2])])
	print("mode=", "render(xvfb, software GL)" if render else "headless", " renderer=", RenderingServer.get_video_adapter_name(), " / ", RenderingServer.get_video_adapter_vendor())
	for cs in cases:
		var x = _mk()
		for i in 60:
			x.invuln = 99.0; x.hull = 4
			x._process(1.0 / 60.0)
		var tot := 0.0; var mx := 0.0; var ft := 0.0; var fmx := 0.0; var rc := 0.0; var rg := 0.0
		var steps := 120 if not render else 60
		for i in steps:
			_load(x, cs[0], cs[1], cs[2])
			x.invuln = 99.0; x.hull = 4
			var t0 := Time.get_ticks_usec()
			x._process(1.0 / 60.0)
			var d := (Time.get_ticks_usec() - t0) / 1000.0
			tot += d; mx = maxf(mx, d)
			if render:
				var f0 := Time.get_ticks_usec()
				await process_frame
				var fd := (Time.get_ticks_usec() - f0) / 1000.0
				ft += fd; fmx = maxf(fmx, fd)
				rc += RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu()
				rg += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		var line := "bullets %5d (live %5d) foes %3d parts %4d | process avg %.2f ms max %.2f ms" % [cs[0], x.bullets.size(), x.foes.size(), x.parts.size(), tot / steps, mx]
		if render:
			line += " | frame(draw+render) avg %.2f ms max %.2f ms | RS cpu %.2f gpu %.2f ms" % [ft / steps, fmx, rc / steps, rg / steps]
		print(line)
		x.queue_free()
		if render: await process_frame
	quit()
