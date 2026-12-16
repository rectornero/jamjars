extends SceneTree
## Nero 14:29 sizes: Titans 4x4, fusions 2x2, the rest scaled. Arg opt=a|b. Stills /tmp/qz_<opt>_*.png
const QR := preload("res://scripts/quiet/quiet_rules.gd")
var main
var q
var f := 0
var opt := "b"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("opt="):
			opt = a.substr(4)
	if opt == "a":
		QR.TIER_FOOT = {3: 4, 4: 6, 5: 8}
		QR.SIZES = [Vector2i(4, 4), Vector2i(6, 6), Vector2i(8, 8), Vector2i(12, 12), Vector2i(12, 16)]
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/qz_%s_%s%s.png" % [opt, n, "_god" if "god" in OS.get_cmdline_user_args() else ""])
func _put(R, c0: Vector2i, c: Dictionary) -> void:
	var k: int = QR.new_foot(c)
	R.at(c0).p = c
	if k > 1:
		c["fk"] = k
		for y in k:
			for x in k:
				if Vector2i(x, y) != Vector2i.ZERO:
					R.at(c0 + Vector2i(x, y))["under"] = c0
func _giant(R, at: Vector2i, sp: String, tier: int) -> void:
	var c: Dictionary = R.new_plant(sp)
	c.form = "AF"
	c.g = 60.0
	c["tier"] = tier
	_put(R, at, c)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
	if f == 8:
		q.panel = ""
		var R = q.R
		for i in 4:
			R.extend(9999)
		R.dev_seeds = true
		var god := "god" in OS.get_cmdline_user_args()
		if god:
			_giant(R, Vector2i(1, 1), "daisy", 5)
		else:
			_giant(R, Vector2i(0, 1), "thistle", 3)
			_giant(R, Vector2i(4, 1), "fern", 4)
			var d: Dictionary = R.new_plant("daisy+moss")
			d.g = 60.0
			d.form = "AF"
			_put(R, Vector2i(0, 7), d)
			var e: Dictionary = R.new_plant("thistle+rose")
			e.g = 60.0
			e.form = "BF"
			_put(R, Vector2i(2, 7), e)
		for p in [Vector2i(5, 9), Vector2i(6, 9), Vector2i(7, 10), Vector2i(1, 10), Vector2i(4, 10)]:
			R.sow(p, ["daisy", "rose", "moss"][p.x % 3])
		R.tick(2 * 3600.0, false)
		R.events.clear()
		q.zoom = 1.0
		q.pan = Vector2.ZERO
	if f == 18:
		_save("plot")
		quit()
	return false
