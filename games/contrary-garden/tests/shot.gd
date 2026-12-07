extends SceneTree
## Renders scripted screens to PNG for checking: godot --path . -s tests/shot.gd
var main
var step := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 10:
		_save("/tmp/cg_title.png")
		main._start(false)
	if step == 14:
		# play a few days: sow, water, stone
		var g = main.g
		for i in 8:
			var done := false
			for y in 6:
				for x in 6:
					if not done and g.can_do("sow", Vector2i(x, y), "thistle") == "" and (x + y) % 3 == 0:
						g.act("sow", Vector2i(x, y), "thistle")
						done = true
			if not done:
				g.abstain()
		for i in 6:
			g.abstain() if g.abstains > 0 else g.act("stone", Vector2i(5, 5)) if g.can_do("stone", Vector2i(5,5)) == "" else g._night()
		main.hover = Vector2i(2, 2)
		main.gesture = "sow"
		main._refresh()
	if step == 40:
		_save("/tmp/cg_play.png")
		main.anim_queue.append({"pos": Vector2i(1, 1), "species": "daisy", "form": "AF", "name": "Daisy of the Eternal Void", "before": "Daisy of the Cold Altar", "first": true})
		main.anim_t = 0.0
	if step == 110:
		_save("/tmp/cg_evolve.png")
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
