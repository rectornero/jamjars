extends SceneTree
## Label plate options (Nero 17 Dec 19:31): env TS = tag|note|enamel -> /tmp/tip_<TS>_{vial,fc}.png
var main
var b
var f := 0
var ts := "tag"
func _initialize() -> void:
	ts = OS.get_environment("TS") if OS.get_environment("TS") != "" else "tag"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/tip_%s_%s.png" % [ts, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.TIP_STYLE = ts
		b.rival_id = "kettlebrand"
		b.start("epic")
	if f == 40:
		b._tap(b._vial_rect(0).get_center())
	if f == 50:
		_shot("vial")
		b.tip_t = 0.0
		b._tap(Vector2(360, 170))
	if f == 60:
		_shot("fc")
		quit()
	return false
