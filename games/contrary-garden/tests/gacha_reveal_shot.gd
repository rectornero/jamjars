extends SceneTree
## Gacha reveal stills (21 Dec, gacha thread): a ten-pull with featured + B-Sides items, dug up, stills
## every 0.5 s -> /tmp/gr/<tag>_NNN.png. Env RES=ids (comma list, rarity looked up) overrides the haul.
## Run: xvfb-run -a godot --path . --resolution 1920x1080 -s tests/gacha_reveal_shot.gd
var main
var f := 0
var tag := "wide"
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	DirAccess.make_dir_recursive_absolute("/tmp/gr")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _find(n):
	if n.has_method("_rip_all"):
		return n
	for ch in n.get_children():
		var r = _find(ch)
		if r != null:
			return r
	return null
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	if f == 10:
		var ids := "masquerade_ball_coin1,masquerade_ball_coin2,bs_xp_bridge,masquerade_ball_coin3,masq_iris,bs_sow_nettle,masquerade_ball_coin2,masquerade_ball_coin1,masquerade_ball_coin3,masq_flytrap"
		if OS.get_environment("RES") != "":
			ids = OS.get_environment("RES")
		var res: Array = []
		for id in ids.split(","):
			var it: Dictionary = main.gacha.item(id)
			res.append({"id": id, "name": it.get("name", id), "rarity": it.get("rarity", "common"), "new": true})
		main.merch_root._ceremony(res)
	var c = _find(root) if f > 12 else null
	if c != null:
		if f == 60:
			c._tear_pack()
		if f == 90:
			c._rip_all()
		if c.focus >= 0 and c.ft > 2.4 and not c.f_back:
			c._leave_focus()
	if f > 10 and f % 20 == 0:
		root.get_viewport().get_texture().get_image().save_png("/tmp/gr/%s_%03d.png" % [tag, f / 20])
	return f > 900
