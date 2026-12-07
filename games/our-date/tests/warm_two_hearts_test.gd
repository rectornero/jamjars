extends SceneTree
## Smoke test + screenshots for scripts/warm/two_hearts.gd.
## Run: cd games/our-date && xvfb-run -a godot --path . -s tests/warm_two_hearts_test.gd
## Writes /tmp/warm_two_hearts_a.png (apart) and /tmp/warm_two_hearts_b.png (in step).

const VIEW := Vector2i(1280, 720)

var _beats := {"you": 0, "them": 0, "both": 0}
var _in_step_count := 0
var _reduced_in_step_at := -1.0
var _reduced_both := 0
var _clock := 0.0
var _fails := 0


func _initialize() -> void:
	_run()


func _process(delta: float) -> bool:
	_clock += delta
	return false


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = VIEW
	var bg := ColorRect.new()
	bg.color = Color("#3a2450")
	bg.size = Vector2(VIEW)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)

	var script: GDScript = load("res://scripts/warm/two_hearts.gd")
	_check(script != null, "two_hearts.gd loads")
	var w: Control = script.new()
	root.add_child(w)
	w.setup(Color("#6fb7d6"), false)
	w.scale = Vector2(2, 2)
	w.position = (Vector2(VIEW) - w.size * 2.0) * 0.5
	_check(w.size == Vector2(360, 200), "default size is 360x200")
	_check(w.mouse_filter == Control.MOUSE_FILTER_IGNORE, "mouse filter is IGNORE")
	_check(not w.is_in_step(), "not in step before start")
	w.beat.connect(func(which: String) -> void: _beats[which] = int(_beats.get(which, 0)) + 1)
	w.in_step.connect(func() -> void: _in_step_count += 1)

	# reduced-motion twin, hidden: only its signals are checked
	var rw: Control = script.new()
	rw.visible = false
	root.add_child(rw)
	rw.setup(Color("#6fb7d6"), true)
	rw.in_step.connect(func() -> void: _reduced_in_step_at = _clock)
	rw.beat.connect(func(which: String) -> void:
		if which == "both":
			_reduced_both += 1)

	_clock = 0.0
	w.start(2.0)
	rw.start(2.0)

	await create_timer(0.5).timeout
	_check(not w.is_in_step(), "still apart at 0.5 s")
	await _shot("/tmp/warm_two_hearts_a.png")

	await create_timer(2.7).timeout
	await _shot("/tmp/warm_two_hearts_b.png")

	print("beats: ", _beats, "  in_step fired: ", _in_step_count, "  reduced in_step at: ", snappedf(_reduced_in_step_at, 0.01), " s")
	_check(_in_step_count == 1, "in_step fired exactly once")
	_check(w.is_in_step(), "is_in_step() is true")
	_check(int(_beats["both"]) >= 1, "at least one \"both\" beat arrived")
	_check(int(_beats["you"]) >= 1 and int(_beats["them"]) >= 1, "each heart beat on its own first")
	_check(int(_beats["you"]) > int(_beats["them"]), "your heart was the quicker one")
	_check(rw.is_in_step() and _reduced_in_step_at > 0.8 and _reduced_in_step_at < 1.3, "reduced: in_step after about 1 s")
	_check(_reduced_both >= 1, "reduced: shared beats arrive")

	print("warm_two_hearts_test: ", "FAILED" if _fails > 0 else "PASSED")
	quit(1 if _fails > 0 else 0)


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	_check(err == OK, "saved " + path)


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok   ", what)
	else:
		_fails += 1
		printerr("  FAIL ", what)
