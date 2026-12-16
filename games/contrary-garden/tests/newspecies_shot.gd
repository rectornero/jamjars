extends SceneTree
## 14 Dec: the four week 2-5 banner species on the plot (S/A/B/BF each) + their outfits. /tmp/newsp_plot.png
var main
var q
var f := 0
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const SP := ["flytrap", "snowdrop", "cactus", "sunflower"]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		for id in ["masq_flytrap", "frost_snowdrop", "rodeo_cactus", "eclipse_sunflower", "masq_iris", "frost_prima", "rodeo_wrecker", "eclipse_warden"]:
			main.gacha.grant_earned(id)
		main.save["skins"] = {"nightshade": "frost_prima", "thistle": "rodeo_wrecker", "moss": "eclipse_warden"}
		main.save.erase("quiet")
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99); R.extend(99)
		q._sync_seeds()
		var ok := true
		for sp in SP:
			ok = ok and q._seeds_plain().has(sp)
		print("SEEDS ", ok)
		var forms := ["S", "A", "B", "BF"]
		for j in 4:
			for i in 4:
				var c: Dictionary = QR.new_plant(SP[j])
				c.form = forms[i]; c.g = [0.0, 20.0, 20.0, 99.0][i]
				R.at(Vector2i(i, j)).p = c
		var k := 0
		for sp in ["nightshade", "thistle", "moss"]:
			var r: Dictionary = QR.new_plant(sp); r.form = "B"; r.g = 20.0
			R.at(Vector2i(4, k)).p = r
			k += 1
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/newsp_plot.png")
		quit()
	return false
