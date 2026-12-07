extends SceneTree
## QA: gacha panels at 100% (Our Date Keepsake Capsule; Evenings Little Contract). xvfb-run -a godot --path . -s tests/qa/gacha_shots_qa.gd -- --shot
var main
var f := 0
var pr
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/qa/shots/%s.png" % n)
	print("saved ", n)
func _process(_d: float) -> bool:
	f += 1
	match f:
		4:
			main.settings.values["text_scale"] = 1.0
			main._open_gacha()
		12: _shot("gacha_od_ts100")
		14:
			main._crew_evenings()
		24:
			for c in main.root.get_children():
				if c.has_method("show_gacha"): pr = c
			pr.settings.values["text_scale"] = 1.0
			pr.show_gacha(func(): pass)
		34: _shot("gacha_place_ts100")
		36:
			pr.gacha.banner_order.reverse()
			pr.settings.values["text_scale"] = 1.5
			pr.show_gacha(func(): pass)
		46: _shot("gacha_place_sonnet_ts150"); return true
	return false
