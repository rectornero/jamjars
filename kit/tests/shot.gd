extends SceneTree
## Renders the banner screen and the ceremony to PNG: xvfb-run godot --path kit -s tests/shot.gd
var demo
var panel
var step := 0
func _initialize() -> void:
	demo = load("res://demo/demo.tscn").instantiate()
	root.add_child(demo)
func _process(_d: float) -> bool:
	step += 1
	if step == 2:
		panel = demo.get_child(0)
	if step == 8:
		_save("/tmp/jj_banner.png")
		demo.gacha.add_resource("mulch", 600)
		demo.gacha.rng.seed = 41
		panel._do_pull("mulch", 10)
	if step == 40:
		_save("/tmp/jj_rummage.png")
	if step == 100:
		_save("/tmp/jj_stake.png")
	if step == 248:
		panel._skip()
	if step == 252:
		_save("/tmp/jj_results.png")
	if step == 260:
		_save("/tmp/jj_haul.png")
		panel._close_overlay()
		panel._ceremony([{"id": "horned_pot", "name": "The Horned Pot", "rarity": "legend", "new": true}])
		panel._skip()
	if step == 266:
		_save("/tmp/jj_legend.png")
		panel._close_overlay()
		panel._show_odds()
	if step == 276:
		_save("/tmp/jj_odds.png")
		panel._close_overlay()
		panel._show_gag()
	if step == 340:
		_save("/tmp/jj_gag.png")
		panel._close_overlay()
	if step == 350:
		_save("/tmp/jj_fence.png")
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
