extends SceneTree
## Quiet Plot stills for the PC wide layout (14 Dec): a planted plot, then a square tapped (actions shown).
## /tmp/wq_<tag>_<n>.png ; tag "wide" or "phone" (-- --portrait)
var main
var q
var f := 0
var tag := "wide"
const QR := preload("res://scripts/quiet/quiet_rules.gd")
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/wq_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		if q.tut != null:
			q.tut.skip() if q.tut.has_method("skip") else null
		var R = q.R
		R.extend(99)
		R.extend(99)
		for p in [[Vector2i(1, 0), "daisy"], [Vector2i(2, 0), "rose"], [Vector2i(1, 1), "fern"], [Vector2i(2, 1), "moss"], [Vector2i(3, 3), "thistle"], [Vector2i(4, 3), "thistle"], [Vector2i(0, 3), "amp_lily"], [Vector2i(4, 4), "nightshade"]]:
			R.sow(p[0], p[1])
		# some plants close to their next stage, so the growth motes show
		for p in [Vector2i(1, 0), Vector2i(2, 1), Vector2i(3, 3)]:
			var c = R.plant(p)
			if not c.is_empty():
				c.g = QR.ADULT_G * 0.9
	if f == 20:
		q.panel = ""
		q.queue_redraw()
	if f == 24:
		_save("plot")
		q.toast_t = 0.0
		q.sel = Vector2i(3, 3) if "sel" in q else null
		q.queue_redraw()
	if f == 30:
		_save("sel")
		quit()
	return false
