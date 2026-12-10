extends SceneTree
## Juice pass clip: sow, water, grow, merge, fuse, Titan, lift on the Quiet Plot.
## Run with --write-movie x.avi --fixed-fps 30 -- --portrait
var main
var q
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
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
		for p in [[Vector2i(1, 1), "daisy"], [Vector2i(2, 1), "daisy"], [Vector2i(1, 3), "fern"], [Vector2i(2, 3), "thistle"], [Vector2i(3, 0), "rose"], [Vector2i(4, 0), "rose"]]:
			R.sow(p[0], p[1])
		R.tick(70 * 60.0, false)
		R.events.clear()
		for c in [R.plant(Vector2i(3, 0)), R.plant(Vector2i(4, 0))]:
			c["plus"] = 24
		q.evo_q.clear()
		q.reveal = {}
		q.reveal_q.clear()
		q.shouts.clear()
		q.toast_t = 0.0
	if f == 30:
		q._tap(Vector2i(0, 4))
	if f == 45:
		q._ring_act("sow")
	if f == 85:
		q._tap(Vector2i(1, 3))
	if f == 100:
		q._ring_act("water")
	if f == 140:
		q._juice("grow", Vector2i(2, 3), {"final": true})
	if f == 190:
		q._do_merge(Vector2i(1, 1), Vector2i(2, 1))
	if f == 260:
		q._do_fuse(Vector2i(1, 3), Vector2i(2, 3))
	if f == 300 or f == 330 or f == 360:
		q.reveal = {}
		q.reveal_q.clear()
	if f == 340:
		q._do_merge(Vector2i(3, 0), Vector2i(4, 0))
	if f == 420:
		q.reveal = {}
		q.reveal_q.clear()
		q._tap(Vector2i(0, 4))
	if f == 435:
		q._ring_act("lift")
	if f == 445:
		q._ring_act("lift")
	if f == 450:
		q.reveal = {}
		q.reveal_q.clear()
	if f == 500:
		quit()
	return false
