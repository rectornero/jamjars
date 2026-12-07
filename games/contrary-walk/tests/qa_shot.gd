extends SceneTree
## QA screens: xvfb-run godot --path . -s tests/qa_shot.gd -- out=/tmp/cwqa
## Plays the perfect walk and saves every card the QA pass reads (diary pages, full notebook, endings).

var main
var out := "/tmp/cwqa"
var queue: Array = []   # [name, callable] run one per few frames, shot after
var f := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://contrary_walk.json"))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _all(day_ids: Array) -> void:
	for id in day_ids:
		main.street.ned_x = main.street.x_of(id)
		main.street.update(0.016, 0.0)
		main._interact(id)
		while main.mode == "talk":
			main._talk.label.visible_ratio = 1.0
			main._talk_next()


func _tie_all() -> void:
	for t in main.S.TRUTHS:
		for p in t.pairs:
			if main.state.pieces.has(p[0]) and main.state.pieces.has(p[1]) and not main.state.knows(t.id):
				main._notebook(); main._pick(p[0]); main._pick(p[1]); main._tie()


func _day() -> void:
	_all(["pell", "rafi", "okafor", "board", "fairweather", "bea", "constance", "no9", "bench"])
	_tie_all()


func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var ids := ["pell", "rafi", "okafor", "board", "fairweather", "bea", "constance", "no9", "bench"]
		queue = [
			["01-notebook-empty", func(): main._new_run(); main._close_to_walk(); main._notebook()],
			["02-day1-evening", func(): main._close_to_walk(); _all(ids); main._evening()],
			["03-day2-evening", func(): main._morning(); main._close_to_walk(); _all(ids); main._evening()],
			["04-day3-truthcard", func(): main._morning(); main._close_to_walk(); _day()],
			["05-day3-evening", func(): main._evening()],
			["06-day4-notebook", func(): main._morning(); main._close_to_walk(); _day(); main._notebook()],
			["07-day4-evening", func(): main._evening()],
			["08-day5-morning", func(): main._morning()],
			["09-day5-notebook-full", func(): main._close_to_walk(); _day(); main._notebook()],
			["10-hedge-walk", func(): main._close_to_walk(); main.street.ned_x = 3000.0; main.street.update(0.016, 0.0)],
			["11-hedge-choice", func(): main._hedge_choice()],
			["12-end-tell", func(): main._end("tell")],
			["13-end-pin", func(): main._end("pin")],
			["14-end-walk", func(): main._end("walk")],
			["15-result", func(): main._end("pin"); main._result()],
			["16-pause", func(): main._new_run(); main._close_to_walk(); main._pause()],
			["17-home", func(): main._close_to_walk(); main._go_home()],
		]
	if f > 3 and f % 8 == 0:
		if queue.is_empty():
			return true
		var it: Array = queue.pop_front()
		_last = it[0]
		it[1].call()
	if f > 3 and f % 8 == 6 and _last != "":
		root.get_viewport().get_texture().get_image().save_png(out.path_join(_last + ".png"))
	return false


var _last := ""
