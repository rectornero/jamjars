extends SceneTree
## Classic year on a portrait phone: run with
## xvfb-run -a godot --path . --resolution 720x1280 -s tests/play_shot_pt.gd -- --portrait
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		_save("/tmp/cg_pt_title.png")
		main.save["week_done"] = true
		main.save["tips"] = false
		main._start(false)
		if main.tut != null and main.tut.has_method("stop"):
			main.tut.stop()
	if f == 10:
		main.hover = Vector2i(2, 2)
		main._refresh()
	if f == 14:
		_save("/tmp/cg_pt_play.png")
		main._pick_gesture("sow")
	if f == 18:
		_save("/tmp/cg_pt_sow.png")
		main.anim_queue.append({"species": "thistle", "form": "B", "name": "Thistle Rampant", "first": true, "pos": Vector2i(1, 1)})
		main.anim_t = 1.9
	if f == 19:
		main.anim_t = 1.9
	if f == 20:
		_save("/tmp/cg_pt_evo.png")
		quit()
	return false
