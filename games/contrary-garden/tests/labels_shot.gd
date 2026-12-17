extends SceneTree
## UX audit P7: tap labels in round 1. Stills /tmp/lab_vial.png, /tmp/lab_fc.png, /tmp/lab_rvial.png.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/lab_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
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
		b.tip_t = 0.0
		b._tap(b._vial_rect(1).get_center())
	if f == 70:
		_shot("rvial")
		quit()
	return false
