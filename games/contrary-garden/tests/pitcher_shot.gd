extends SceneTree
## v0.14.8: Pitcher Plant (banner species) stages on the plot + a rose wearing the Gala Diva model.
var main
var q
var f := 0
const QR := preload("res://scripts/quiet/quiet_rules.gd")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.gacha.grant_earned("gala_pitcher")
		main.gacha.grant_earned("gala_diva")
		main.save["skins"] = {"rose": "gala_diva"}
		main.save.erase("quiet")
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99); R.extend(99)
		q._sync_seeds()
		print("SEEDS ", q._seeds_plain().has("pitcher"), " ", R.seed_count("pitcher"))
		var forms := ["S", "A", "B", "BF"]
		for i in 4:
			var c: Dictionary = QR.new_plant("pitcher")
			c.form = forms[i]; c.g = [0.0, 20.0, 20.0, 99.0][i]
			R.at(Vector2i(i, 1)).p = c
		var r: Dictionary = QR.new_plant("rose"); r.form = "BF"; r.g = 99.0
		R.at(Vector2i(1, 3)).p = r
		var r2: Dictionary = QR.new_plant("rose"); r2.form = "B"; r2.g = 20.0
		R.at(Vector2i(2, 3)).p = r2
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/pitcher_plot.png")
		q._queue_reveal(Vector2i(3, 1), true, "grow")
	if f == 50:
		root.get_texture().get_image().save_png("/tmp/pitcher_reveal.png")
		quit()
	return false
