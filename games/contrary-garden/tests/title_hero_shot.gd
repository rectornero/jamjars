extends SceneTree
## Title screen styles: --style=hero|gallery|band, writes /tmp/title_<style>_<pt|land>.png
var main
var f := 0
var st := "hero"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--style="):
			st = a.substr(8)
	load("res://scripts/ui/title_hero.gd").STYLE = st
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 40:
		root.get_texture().get_image().save_png("/tmp/title_%s_%s.png" % [st, "pt" if "--portrait" in OS.get_cmdline_user_args() else "land"])
		quit()
	return false
