extends SceneTree
## v0.14.1: merge sparkle levels, growth and Titan clues, twin and fusion hints.
var main
var q
var f := 0
var tag := "land"
const QR := preload("res://scripts/quiet/quiet_rules.gd")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "pt"
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/qfx_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99)
		R.extend(99)
		var plus := [0, 2, 6, 14, 26, 36]
		for i in plus.size():
			var p := Vector2i(i % 3 * 2 + 1, i / 3 * 2)
			R.sow(p, "daisy")
			R.plant(p)["plus"] = plus[i]
		R.sow(Vector2i(1, 4), "thistle")
		R.sow(Vector2i(3, 4), "thistle")
		R.sow(Vector2i(5, 4), "fern")
		R.tick(16 * 60.0, false)
		R.plant(Vector2i(3, 4))["plus"] = 30
		R.events.clear()
		q.sel = Vector2i(1, 4)
	if f == 30:
		_save("sparkle_hints")
		q.sel = Vector2i(5, 2)
	if f == 40:
		_save("sparkle_hints2")
		quit()
	return false
