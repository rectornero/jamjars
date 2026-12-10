extends SceneTree
## Gardener stills: pick screen, wardrobe, board with both gardeners, round won face, the end screen.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/gd_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		main.save["quiet"] = {"cells": [{"t": "soil", "p": {"species": "thistle", "form": "F"}}, {"t": "soil", "p": {"species": "daisy", "form": "S"}}]}
		main.save["headliner_i"] = 1
		b.open()
		b.rival_id = "grimgor"
	if f == 10:
		_shot("pick")
		main.save["gardener"] = {"outfit": 4, "skull": 2, "hat": 2, "tool": 2}
		b.wardrobe = true
	if f == 16:
		_shot("wardrobe")
		b.wardrobe = false
		b.start("pit")
		b._played(b.R.play(0, 0, Vector2i(2, 0)), 0, Vector2i(2, 0), "hl_thistle")
		b.R.put(0, Vector2i(1, 0), b.R._new_plant("daisy"))
		b.R.put(1, Vector2i(2, 0), b.R._new_plant("daisy"))
	if f == 22:
		_shot("board")
		b._begin_fight()
	if f > 22 and b.phase == "round" and not b.has_meta("r"):
		b.set_meta("r", true)
		_shot("round")
		b.R.phase = "over"
		b.R.winner = 0
		b.R.score = [3, 1]
		b.phase = "over"
		b.reward = 8
	if b != null and b.has_meta("r") and not b.has_meta("o"):
		b.set_meta("o", f)
	if b != null and b.has_meta("o") and f == int(b.get_meta("o")) + 6:
		_shot("over")
		quit()
	if f > 3000:
		quit()
	return false
