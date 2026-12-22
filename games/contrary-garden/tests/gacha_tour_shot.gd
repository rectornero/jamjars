extends SceneTree
## Gacha tour (21 Dec, gacha thread): one still of every banner on the stand + the Merch Table,
## -> /tmp/gt/<tag>_<i>_<banner>.png. Env UNCHAIN=1 shows every featured week.
## Env ART=painted|drawn picks the stand's art style (featured.ART).
## Run: xvfb-run -a godot --path . --resolution 1920x1080 -s tests/gacha_tour_shot.gd
##      xvfb-run -a godot --path . --resolution 720x1280 -s tests/gacha_tour_shot.gd -- --portrait
var main
var f := 0
var tag := "wide"
var i := 0
var n := 0
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	DirAccess.make_dir_recursive_absolute("/tmp/gt")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(s: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/gt/%s_%s.png" % [tag, s])
func _scr():
	for c in main.find_children("*", "Control", true, false):
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("merch_poster.gd"):
			return c
	return null
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		if OS.get_environment("ART") != "":
			preload("res://scripts/featured.gd").ART = OS.get_environment("ART")
			main.sync_featured()
		if OS.get_environment("UNCHAIN") == "1":
			main.save["unchain_time"] = true
			main.sync_featured()
		main._show_title()
		main._show_merch()
	if f == 20:
		var s0 = _scr()
		s0.panel.gacha.add_resource("mulch", 60)
		s0.panel.gacha.add_resource("coins", 12)
		n = s0.panel.gacha.banner_order.size()
	if f >= 40 and (f - 40) % 30 == 0:
		var s = _scr()
		if i < n:
			_shot("%d_%s" % [i, s.panel.current])
			s._flip(1)
			i += 1
		elif i == n:
			s.table_open = true
			i += 1
		else:
			_shot("table")
			return true
	return false
