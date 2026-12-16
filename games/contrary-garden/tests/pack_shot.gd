extends SceneTree
## Ten-card pack (14 Dec, card A): pack, torn, stack mid-way, focus on a 4★, the haul.
var main
var f := 0
var tossing := false
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _find(n):
	if n.has_method("_tear_pack"):
		return n
	for ch in n.get_children():
		var r = _find(ch)
		if r != null:
			return r
	return null
func _cer_cls():
	return load("res://scripts/merch_rip.gd")
func _cer():
	return _find(root)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var md := ""
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--mode="):
				md = a.substr(7)
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--open="):
				_cer_cls().OPEN_STYLE = a.substr(7)
			if a.begins_with("--look="):
				_cer_cls().PULL_LOOK = a.substr(7)
		if md != "":
			main.save["pack_mode"] = md
		main._show_merch()
	if f == 10:
		var r: Array = []
		var ids := ["seed_daisy","seed_fern","pen_mulch","seed_moss","gala_pitcher","seed_rose","pen_quota","seed_nightshade","gala_thistle","gala_diva"]
		for id in ids:
			var it = main.merch_root.gacha.item(id)
			r.append({"id": id, "name": it.name, "rarity": it.rarity, "new": true})
		main.merch_root._ceremony(r)
	if f == 50: _save("/tmp/pk_1_pack.png")
	if f == 52: _cer()._tear_pack()
	if f == 56: _save("/tmp/pk_2_tear.png")
	if f == 60: _save("/tmp/pk_2b_tear.png")
	if f == 54: _save("/tmp/pk_2a_tear.png")
	if f >= 90 and f < 400 and f % 12 == 0:
		var c = _cer()
		if c.focus < 0 and c.stack_i < c.cards.size() and c.cards[c.stack_i].state == "open" and c.cards[c.stack_i].rank >= 1 and not FileAccess.file_exists("/tmp/pk_6_rare.png"):
			_save("/tmp/pk_6_rare.png")
		if c.focus >= 0 and c.ft > 0.6:
			if f > 250 and not FileAccess.file_exists("/tmp/pk_4_focus.png"):
				_save("/tmp/pk_4_focus.png")
			c._leave_focus()
		elif c.moment >= 0.0:
			c.moment = 99.0
		elif c.mode == "stack":
			c._toss()
		else:
			c._flip_next()
		if (c.stack_i == 4 or c.cards.filter(func(x): return x.state == "open").size() == 4) and not FileAccess.file_exists("/tmp/pk_3_stack.png"):
			_save("/tmp/pk_3_stack.png")
		if c.phase == "show" and c.pt > 0.6:
			_save("/tmp/pk_5_haul.png")
			quit()
	if f == 400:
		print("PACK phase ", _cer().phase, " i ", _cer().stack_i)
		_save("/tmp/pk_5_haul.png")
		quit()
	return false
