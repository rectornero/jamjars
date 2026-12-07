extends SceneTree
const G := preload("res://addons/jj_kit/jj_gacha.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var m: Node = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	m.call("_tin")
	for i in 5: await process_frame
	var panel: Node = null
	for n in m.find_children("*", "", true, false):
		if n.has_method("_confirm_take"): panel = n
	var g = m.gacha
	var it: String = g.banners[g.banner_order[0]].pool[0].id
	var before: int = g.balance("lumens")
	panel._do_take(it, "lumens")
	await process_frame
	var ok: bool = g.balance("lumens") == before and not g.owned.has(it) and panel._overlay != null
	var btns: Array = panel._overlay.find_children("*", "Button", true, false)
	await RenderingServer.frame_post_draw
	pass
	print("buttons: ", btns.map(func(b): return b.text), " focus: ", root.gui_get_focus_owner())
	for b in btns:
		if b.text == "No": b.pressed.emit()
	await process_frame
	ok = ok and g.balance("lumens") == before and not g.owned.has(it)
	panel._do_take(it, "lumens")
	await process_frame
	for b in panel._overlay.find_children("*", "Button", true, false):
		if b.text == "Yes": b.pressed.emit()
	for i in 5: await process_frame
	ok = ok and g.balance("lumens") == before - g.take_price(it, "lumens") and g.owned.has(it)
	# game currency take stays one click
	g.add_resource("biscuits", 500)
	var it2: String = g.banners[g.banner_order[0]].pool[1].id
	panel._do_take(it2, "biscuits")
	for i in 3: await process_frame
	ok = ok and g.owned.has(it2)
	print("CONFIRM TEST ", "PASS" if ok else "FAIL", " lumens ", before, " -> ", g.balance("lumens"))
	quit(0 if ok else 1)
