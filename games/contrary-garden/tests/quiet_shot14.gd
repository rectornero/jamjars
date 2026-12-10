extends SceneTree
## v0.14 screens: plus buds, shouts, fusion reveal, Songbook, Fusion Tree, paths, stories, friends, settings, more.
var main
var q
var f := 0
var tag := "land"
const QR := preload("res://scripts/quiet/quiet_rules.gd")
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--skin="):
			load("res://scripts/quiet/quiet_screen.gd").UI_SKIN = a.substr(7)
			tag = "SKIN" + a.substr(7)
		if a.begins_with("--act="):
			load("res://scripts/quiet/quiet_screen.gd").ACT_STYLE = a.substr(6)
			tag = "SKIN" + a.substr(6)
		if a.begins_with("--tiles="):
			load("res://scripts/quiet/quiet_screen.gd").TILESET = a.substr(8)
			tag = "SKIN" + a.substr(8)
		if a.begins_with("--pal="):
			load("res://scripts/quiet/quiet_screen.gd").set_palette(a.substr(6))
			tag = "SKIN" + a.substr(6)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	if "--portrait" in OS.get_cmdline_user_args():
		tag = tag.replace("SKIN", "pt_") if tag.begins_with("SKIN") else "pt"
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/q14_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99)
		R.extend(99)
		for p in [[Vector2i(1, 0), "daisy"], [Vector2i(2, 0), "rose"], [Vector2i(1, 1), "fern"], [Vector2i(2, 1), "moss"], [Vector2i(3, 3), "thistle"], [Vector2i(4, 3), "thistle"], [Vector2i(0, 3), "amp_lily"], [Vector2i(4, 4), "nightshade"]]:
			R.sow(p[0], p[1])
		R.tick(70 * 60.0, false)
		R.events.clear()
		R.fuse_into(Vector2i(1, 0), Vector2i(2, 0))
		R.fuse_into(Vector2i(1, 1), Vector2i(2, 1))
		R.events.clear()
		R.merge_into(Vector2i(3, 3), Vector2i(4, 3))
		q._take_events()
		q.sel = Vector2i(3, 3)
	if f == 12:
		_save("plot_plus_shout")
		q.R.fuse_into(Vector2i(1, 0), Vector2i(1, 1))
		q._take_events()
	if f == 20:
		_save("fusion_reveal")
		q.reveal = {}
		q.reveal_q.clear()
		q.sel = Vector2i(1, 0)
		q.ring = Vector2i(1, 0)
	if f == 26:
		_save("ring_fusion_plant")
		q.ring = Vector2i(-1, -1)
		q.panel = "more"
	if f == 30:
		_save("more")
		q.panel = "songs"
	if f == 34:
		_save("songs")
		q.panel = "tree"
	if f == 38:
		_save("tree")
		q.panel = "paths"
	if f == 42:
		_save("paths")
		q.panel = "stories"
	if f == 46:
		_save("stories")
		q.story_id = "grimgor_tarp"
		q.panel = "story"
	if f == 50:
		_save("story")
		q.panel = "friends"
		q.gift_seed = "fern"
		q._act("make_gift", null)
	if f == 54:
		_save("friends")
		q.panel = "settings"
	if f == 58:
		_save("settings")
		q.panel = "help"
	if f == 62:
		_save("help")
		q.panel = "achievements"
	if f == 66:
		_save("ach")
		quit()
	return false
