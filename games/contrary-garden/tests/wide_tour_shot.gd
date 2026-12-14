extends SceneTree
## Stills of the main screens at the current window size (PC wide layout work, 14 Dec).
## Run: godot --resolution 1920x1080 -s tests/wide_tour_shot.gd [-- --portrait] ; writes /tmp/tour_<tag>_<screen>.png
var main
var f := 0
var tag := "wide"
var steps := []
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	steps = [
		["title", func(): pass],
		["quiet", func(): main.show_quiet()],
		["merch", func(): main._show_title(); main._show_merch()],
		["story", func(): main._show_title(); main.show_story()],
		["settings", func(): main._show_title(); main.open_settings()],
		["shed", func(): main._show_title(); main.show_shed()],
		["wardrobe", func(): main._show_title(); main.show_wardrobe()],
		["armoury", func(): main._show_title(); main._show_armoury()],
		["herbarium", func(): main._show_title(); main._show_herbarium()],
		["help", func(): main._show_title(); main._show_help()],
	]
func _process(_d: float) -> bool:
	f += 1
	var i := (f - 10) / 20
	var ph := (f - 10) % 20
	if f >= 10 and i < steps.size():
		if ph == 0:
			steps[i][1].call()
		elif ph == 18:
			root.get_viewport().get_texture().get_image().save_png("/tmp/tour_%s_%s.png" % [tag, steps[i][0]])
	if f > 10 + steps.size() * 20:
		quit()
	return false
