extends SceneTree
## Daisy tier ladder on the plot (Titan, Colossus, Plant God) and the Plant God reveal.
var main
var q
var f := 0
const QR := preload("res://scripts/quiet/quiet_rules.gd")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/tier_%s.png" % n)
func _giant(R, c0: Vector2i, lv: int) -> void:
	var c: Dictionary = QR.new_plant("thistle")
	c.form = "BF"; c.g = 99.0; c["tier"] = lv
	var n: int = QR.TIER_FOOT[lv]
	for y in n:
		for x in n:
			R.at(c0 + Vector2i(x, y)).p = {}
			if x > 0 or y > 0:
				R.at(c0 + Vector2i(x, y))["under"] = c0
	R.at(c0).p = c
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99); R.extend(99); R.extend(99)
		print("SIZE ", R.size())
		_giant(R, Vector2i(0, 0), 5)
		_giant(R, Vector2i(3, 0), 4)
		_giant(R, Vector2i(3, 2), 3)
		R.sow(Vector2i(4, 2), "thistle")
	if f == 14:
		_save("plot")
		q._queue_reveal(Vector2i(0, 0), true, "merge")
	if f == 60:
		_save("god_reveal")
		quit()
	return false
