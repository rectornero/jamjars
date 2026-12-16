extends SceneTree
## Card frame comparison (10 Dec): the same 10-pull in one frame style (--style=thin|ornate|full):
## the first focus (4★), the 5★ focus, then the haul. Waits on state, not frame counts.
var main
var f := 0
var style := "ornate"
var step := 0
var focus_seen := 0
const Rip := preload("res://scripts/merch_rip.gd")
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--style="):
			style = a.substr(8)
	Rip.FRAME = style
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _cer():
	var o = main.merch_root._overlay
	return o.get_child(0) if o != null and o.get_child_count() > 0 else null
func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/frame_%s_%s.png" % [style, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	if f == 10:
		var r: Array = []
		for id in ["seed_daisy","seed_fern","pen_mulch","seed_moss","gala_pitcher","seed_rose","pen_quota","seed_nightshade","gala_thistle","gala_diva"]:
			var it = main.merch_root.gacha.item(id)
			r.append({"id": id, "name": it.name, "rarity": it.rarity, "new": true})
		main.merch_root._ceremony(r)
	var c = _cer() if f > 10 else null
	if c == null or not c.has_method("_rip_all"):
		return false
	match step:
		0:
			if c.phase == "ready":
				c._rip_all(); step = 1
		1:
			if c.focus >= 0 and c.ft > 1.4 and not c.f_back:
				focus_seen += 1
				if focus_seen == 1:
					_shot("4star")
				if c.cards[c.focus].rank >= 2:
					_shot("5star")
				c._leave_focus()
				step = 2 if c.cards[c.focus].rank >= 2 else 1
		2:
			if c.phase == "show" and c.pt > 0.6:
				_shot("haul"); quit()
	if f > 3000:
		quit()
	return false
