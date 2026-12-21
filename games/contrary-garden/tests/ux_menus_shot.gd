extends SceneTree
## UI/UX pass (21 Dec): the player-facing menus at the window size -> /tmp/ux/menu_<TAG>_<screen>.png ; env TAG
var main
var f := 0
var tag := "wide"
var steps := []
func _initialize() -> void:
	if OS.get_environment("TAG") != "":
		tag = OS.get_environment("TAG")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	steps = [
		["title", func(): pass],
		["settings", func(): main._show_title(); main.open_settings()],
		["showcase", func(): main._show_title(); main.show_showcase()],
		["story", func():
			main._show_title()
			main.save["story"] = {"seen": {"prologue": true}, "cleared": {"prologue": true, "e1": true}, "stars": {"e1": [true, true, false]}}
			main.show_story()],
		["storyline", func():
			main.story_root._play_scene("e1_intro", {})],
		["storyline2", func():
			main.story_root.player.advance()
			main.story_root.player._finish_typing()],
		["decks", func(): main._show_title(); main.show_cards(); main.show_decks("epic")],
	]
func _process(_d: float) -> bool:
	f += 1
	var i := (f - 10) / 30
	var ph := (f - 10) % 30
	if f >= 10 and i < steps.size():
		if ph == 0:
			steps[i][1].call()
		elif ph == 28:
			DirAccess.make_dir_recursive_absolute("/tmp/ux")
			root.get_viewport().get_texture().get_image().save_png("/tmp/ux/menu_%s_%s.png" % [tag, steps[i][0]])
	if f > 10 + steps.size() * 30:
		quit()
	return false
