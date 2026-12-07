extends SceneTree
## Plays the real screens: a whole week with Laura's plans, three Free Shift nights, and a pull.
## xvfb-run godot --path . -s tests/flow_test.gd
const R := preload("res://scripts/rules.gd")
var m

func _init() -> void:
	m = load("res://main.tscn").instantiate()
	m.shot_mode = true
	root.add_child(m)
	_run()

func _run() -> void:
	await process_frame
	m.st = m._new_save()
	m.st.seen_help = true
	m.start_week(true)
	for i in 7:
		await process_frame
		if i % 2 == 0:
			m.st.order = R.orders_for(i)[0]
			m.night["order"] = m.st.order
		m._ask_laura()
		m.ring()
		await process_frame
		var res := R.resolve(m.placement, m.night)
		m._finish(res)
	await process_frame
	print("week done: stars ", m.st.stars, " best ", m.st.best_week, " chits ", m.gacha.balance("chits"), " notebook ", m._notebook_count())
	m.start_free(true)
	for i in 3:
		await process_frame
		m._ask_laura()
		m._finish(R.resolve(m.placement, m.night))
	print("free shift index ", m.st.index)
	var got: Array = m.gacha.pull("locker", "chits", 1)
	print("pulled ", got.size(), " chits left ", m.gacha.balance("chits"))
	m.show_gacha(m.show_title)
	await process_frame
	m.show_notebook()
	await process_frame
	m.show_title()
	await process_frame
	print("flow ok")
	quit()
