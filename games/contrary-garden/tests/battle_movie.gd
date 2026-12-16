extends SceneTree
## Grid auto-battle clip: pick a band, plant, fight with an ultimate, round end.
## Stills: run normally and it saves shots to /tmp/bshot_<frame>.png. Movie: --write-movie x.avi --fixed-fps 30 -- --portrait
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot() -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/bshot_%d.png" % f)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "grimgor"
	if f == 20:
		_shot()
		b.start("epic")
		var R = b.R
		R.side[0].hand = ["sow_daisy", "sow_rose", "sow_hush_tulip", "seed_burst", "anthem", "sow_daisy"]
		R.side[0].water = 9
	var steps := {35: ["sow_rose", Vector2i(2, 0)], 50: ["sow_daisy", Vector2i(1, 0)], 65: ["sow_hush_tulip", Vector2i(2, 1)],
		80: ["sow_daisy", Vector2i(1, 0)], 95: ["anthem", Vector2i(2, 0)]}
	if steps.has(f):
		var h: Array = b.R.side[0].hand
		var ci := h.find(steps[f][0])
		b._tap(b._card_rect(ci, h.size()).get_center())
		b._tap(b._cell(0, steps[f][1]).get_center())
	if f == 90:
		_shot()
	if f == 110:
		_shot()
		b._tap(b.FIGHT_R.get_center())
	if f in [125, 140, 160, 175, 200, 230, 260, 300, 340]:
		_shot()
	if f == 400:
		b.phase = "fight"
		b.cut = {"sp": "rose", "stage": 1, "name": "Encore Slash", "side": 0, "t": 0.0}
	if f == 430:
		_shot()
	if f == 445:
		quit()
	return false
