extends SceneTree
## Merch Stand "forge" look stills -> /tmp/mf_<tag>_{stand,next,table}.png (15 Dec UI redesign thread).
## Run: godot --resolution 720x1280 -s tests/merch_forge_shot.gd -- --portrait   (or 1600x900 without)
var main
var f := 0
var tag := "wide"
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/mf_%s_%s.png" % [tag, n])
func _scr():
	for n in main.find_children("*", "Control", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("merch_poster.gd"):
			return n
	return null
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		main._show_title()
		main._show_merch()
	if f == 20:
		var s0 = _scr()
		if s0 != null:
			s0.panel.gacha.add_resource("mulch", 60)
			s0.panel.gacha.add_resource("coins", 12)
	if f == 40:
		_shot("stand")
		var s = _scr()
		if s != null:
			s._flip(1)
	if f == 80:
		_shot("next")
		var s = _scr()
		if s != null:
			s.table_open = true
	if f == 90:
		_shot("table")
		quit()
	return false
