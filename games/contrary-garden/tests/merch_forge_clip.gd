extends SceneTree
## Clip of the Merch Stand forge look: run with --write-movie /tmp/mf.avi --fixed-fps 30 (15 Dec).
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _scr():
	for n in main.find_children("*", "Control", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("merch_poster.gd"):
			return n
	return null
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_title()
		main._show_merch()
	if f == 6:
		var s = _scr()
		if s != null:
			s.panel.gacha.add_resource("mulch", 60)
	if f == 150:
		var s = _scr()
		if s != null:
			s._flip(1)
	if f == 260:
		quit()
	return false
