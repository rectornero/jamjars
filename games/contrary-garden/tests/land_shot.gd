extends SceneTree
## Horizontal battle layout test (Nero 20 Dec "test a horizontal layout with cards well spread out").
## Stills of one match at the window size: plant phase, a card chosen, round 2 plant, the fight.
## Run: godot --resolution 2400x1080 -s tests/land_shot.gd ; env TAG (file prefix), LAND (wing/off), WINS (1-5 round wins needed)
var main
var b
var f := 0
var tag := "land"
var shots := {}
var plant_f := -1
func _initialize() -> void:
	if OS.get_environment("TAG") != "":
		tag = OS.get_environment("TAG")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
## Ship gate (Nero 20 Dec 13:12 critical slip): how much of the screen width the board and the hand fill.
## A layout ships only when BOARD >= 90%, HAND ROW (AUTO..FIGHT) >= 90% and no empty side over 5%.
func _measure() -> void:
	var sw: float = root.get_viewport().get_visible_rect().size.x
	var x0 := INF
	var x1 := -INF
	for side in [0, 1]:
		for y in b.B.ROWS:
			for x in b.B.COLS:
				var c: Rect2 = b._cell(side, Vector2i(x, y))
				x0 = minf(x0, c.position.x)
				x1 = maxf(x1, c.end.x)
	var ws: float = float(DisplayServer.window_get_size().x) / sw   # canvas units -> real screen pixels
	var px := func(v: float) -> float: return (b.off.x + v * b.k) * ws
	var bl: float = px.call(x0)
	var br: float = px.call(x1)
	var hl: float = px.call(b._auto_c().x - 44.0)
	var hr: float = px.call(b.FIGHT_R.end.x)
	var n: int = b.R.side[0].hand.size()
	var cl: float = px.call(b._land_rect(0, n).position.x)
	var cr: float = px.call(b._land_rect(n - 1, n).end.x)
	sw *= ws
	var lm := minf(bl, hl)
	var rm := sw - maxf(br, hr)
	var ok := (br - bl) / sw >= 0.9 and (hr - hl) / sw >= 0.9 and lm / sw <= 0.05 and rm / sw <= 0.05
	print("MEASURE %dpx wide, %d lanes: board %d..%d = %.1f%%, hand row %d..%d = %.1f%%, cards %d..%d = %.1f%%, empty left %d px (%.1f%%), empty right %d px (%.1f%%) -> %s" % [
		sw, b.B.COLS, bl, br, (br - bl) / sw * 100.0, hl, hr, (hr - hl) / sw * 100.0, cl, cr, (cr - cl) / sw * 100.0,
		lm, lm / sw * 100.0, rm, rm / sw * 100.0, "PASS" if ok else "FAIL"])
	print("SCALE canvas unit = %.3f screen px, header top %d px, board %d..%d px tall, hand %d px tall (screen %d)" % [b.k * ws,
		0, (b._ry()) * b.k * ws, (b._yy() + b._grid_h()) * b.k * ws, b._land_rect(0, n).size.y * b.k * ws, DisplayServer.window_get_size().y])
func _snap(nm: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/land/%s_%s.png" % [tag, nm])
	print("shot ", nm)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		DirAccess.make_dir_recursive_absolute("/tmp/land")
		var lv := OS.get_environment("LAND")
		if lv != "":
			main.battle_root.get_script().set("LAND", "" if lv == "off" else lv)
		main.save["wins_needed"] = int(OS.get_environment("WINS")) if OS.get_environment("WINS") != "" else 3
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start(OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "epic")
	if f < 6 or b == null:
		return false
	if OS.get_environment("DBG") != "" and f % 150 == 0:
		print("f", f, " phase ", b.phase, " R.phase ", b.R.phase, " auto ", b.auto_run, " sel ", b.sel, " show ", not b.show.is_empty(), " water ", b.R.side[0].water)
	if b.phase == "plant" and plant_f < 0:
		plant_f = f
	if plant_f > 0 and b.phase == "plant":
		var d := f - plant_f
		var key := "r%d" % b.R.round_i
		if d == 40 and not shots.has(key + "a"):
			shots[key + "a"] = true
			_snap(key + "_hand")
			if key == "r0":
				_measure()
		elif d == 45 and not shots.has(key + "s"):
			shots[key + "s"] = true
			if b._wide_land():
				# tap a card: it opens big in the middle with its back beside it, then PLAY
				b._tap(b._land_rect(1, b.R.side[0].hand.size()).get_center())
			else:
				b.sel = 1
				b.hover_i = 1
		elif d == 62 and not shots.has(key + "i") and not b.show.is_empty():
			shots[key + "i"] = true
			_snap(key + "_inspect")
			b._tap(b._show_wide_rects()[2].get_center())
		elif d == 70 and not shots.has(key + "b"):
			shots[key + "b"] = true
			_snap(key + "_chosen")
			b.sel = -1
			b.hover_i = -1
			b.auto_run = true
		elif d > 90 and not b.auto_run and not shots.has(key + "z"):
			shots[key + "z"] = true
			_snap(key + "_spent")   # water spent: cards you can't afford show their veil
		elif d > 90 and not b.auto_run and f % 20 == 0:
			b._tap(b.FIGHT_R.get_center())
			b._tap(b.FIGHT_R.get_center())
	if b.phase != "plant":
		plant_f = -1
	if b.phase == "fight":
		var key2 := "fight%d" % b.R.round_i
		if not shots.has(key2):
			shots[key2] = f
		elif f - int(shots[key2]) == 90:
			_snap(key2)
	elif b.phase in ["round", "patch", "patches"] and f % 60 == 0:
		b._tap(Vector2(360, 640))
	if shots.has("fight2") and f - int(shots.fight2) > 100 or f > 5000 or b.phase == "over":
		quit()
	return false
