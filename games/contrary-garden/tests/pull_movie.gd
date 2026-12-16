extends SceneTree
## Records a real ten-pull for Nero (10 Dec): swipe across row 1, swipe half of row 2, Rip all,
## 4★ focuses, the 5★ full-screen moment, the haul. Run with --write-movie x.avi --fixed-fps 30.
var main
var f := 0
var step := 0
var t := 0.0
var sw := 0.0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _cer():
	var o = main.merch_root._overlay
	return o.get_child(0) if o != null and o.get_child_count() > 0 else null
func _ev_btn(c, p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = p
	c._gui_input(e)
func _ev_move(c, p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	c._gui_input(e)
func _process(dt: float) -> bool:
	f += 1
	t += dt
	if f == 3:
		main._show_merch()
	if f == 30:
		var r: Array = []
		for id in ["seed_daisy","seed_fern","pen_mulch","seed_moss","gala_pitcher","seed_rose","seed_thistle","seed_nightshade","gala_thistle","gala_diva"]:
			var it = main.merch_root.gacha.item(id)
			r.append({"id": id, "name": it.name, "rarity": it.rarity, "new": true})
		main.merch_root._ceremony(r)
		t = 0.0
	var c = _cer() if f > 30 else null
	if c == null or not c.has_method("_rip_all"):
		return false
	match step:
		0:
			if c.phase == "ready" and t > 1.6:
				step = 1; sw = 0.0
				var a: Rect2 = c._slot(0)
				_ev_btn(c, Vector2(a.position.x - 30, a.get_center().y + 20), true)
		1:
			sw += dt / 0.7
			var a: Rect2 = c._slot(0)
			var b: Rect2 = c._slot(4)
			var p := Vector2(lerpf(a.position.x - 30, b.end.x + 30, sw), a.get_center().y + 20 - sin(sw * PI) * 30)
			_ev_move(c, p)
			if sw >= 1.0:
				_ev_btn(c, p, false); step = 2; t = 0.0
		2:
			if c.focus < 0 and c.queue.is_empty() and t > 1.2:
				step = 3; sw = 0.0
				var a: Rect2 = c._slot(5)
				_ev_btn(c, Vector2(a.position.x - 30, a.get_center().y), true)
			elif c.focus >= 0 and c.ft > 1.8 and not c.f_back:
				c._leave_focus(); t = 0.0
		3:
			sw += dt / 0.5
			var a: Rect2 = c._slot(5)
			var b: Rect2 = c._slot(7)
			var p := Vector2(lerpf(a.position.x - 30, b.get_center().x, sw), a.get_center().y + sin(sw * PI) * 24)
			_ev_move(c, p)
			if sw >= 1.0:
				_ev_btn(c, p, false); step = 4; t = 0.0
		4:
			if c.focus >= 0 and c.moment < 0.0 and c.ft > 2.2 and not c.f_back:
				c._leave_focus(); t = 0.0
			elif c.focus < 0 and c.queue.is_empty() and t > 1.0 and c._sealed() > 0:
				c._rip_all(); step = 5; t = 0.0
		5:
			if c.focus >= 0 and c.moment < 0.0 and c.ft > (3.2 if c.cards[c.focus].rank >= 2 else 1.8) and not c.f_back:
				c._leave_focus(); t = 0.0
			elif c.phase == "show" and c.pt > 2.5:
				quit()
	if f > 30 * 90:
		quit()
	return false
