extends SceneTree
## Renders screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/shots
## Plays the table a few tricks with the bot so the shot shows a live evening.

const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/bot.gd")
const E := preload("res://scripts/evenings.gd")

var out := "/tmp/nonna-shots"


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	_run()


func _snap(name: String) -> void:
	for i in 6:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot ", name)


func _run() -> void:
	await process_frame
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await _snap("title")
	main.show_screen("week")
	await _snap("week")
	main.set_pref("speed", 0.05)
	main.show_screen("table", E.EVENINGS[2])
	var tb = main._table
	# play some tricks fast
	for k in 40:
		if tb.g.trick_no >= 6 and tb.g.to_play() == R.ME and not tb.busy:
			break
		if tb.g.to_play() == R.ME and not tb.busy:
			tb._click_play(B.choose(tb.g))
		await create_timer(0.12).timeout
	tb.hover = 1
	await _snap("table")
	# guests: Teo gasps on Wednesday, Pia keeps her record on Saturday
	tb._guest_react("gasp")
	tb._say("Nonna, did you see what they just-", "teo")
	tb._say("I SAW.")
	await _snap("table-teo")
	main.show_screen("table", E.EVENINGS[5])
	tb = main._table
	for k in 30:
		if tb.g.trick_no >= 3 and tb.g.to_play() == R.ME and not tb.busy:
			break
		if tb.g.to_play() == R.ME and not tb.busy:
			tb._click_play(B.choose(tb.g))
		await create_timer(0.12).timeout
	tb._guest_react("")
	tb._say("In my day we let our grandparents win. Openly. It was polite.", "pia")
	await _snap("table-pia")
	main._result = {"id": "perfect", "stamp": "PERFECT EVENING", "biscuits": 10, "why": "she won 63 to 57, by a whisker", "her": 63, "mine": 57, "peak": 41}
	main._result_ev = E.EVENINGS[6]
	main._result_line = "Did you see that? By a whisker! I'm telling the whole street."
	main.show_screen("result")
	await _snap("result")
	main.gacha.add_resource("biscuits", 60)
	main.show_screen("tin")
	await _snap("tin")
	main.show_screen("setting")
	await _snap("setting")
	main.show_screen("howto")
	await _snap("howto")
	for idx in [0, 1, 4, 6]:
		main.show_screen("table", E.EVENINGS[idx])
		await create_timer(0.3).timeout
		await _snap("table-" + E.EVENINGS[idx].id)
	main._week_tab = 1
	main.show_screen("week")
	await _snap("week-two")
	main._week_tab = 0
	for idx in [0, 1, 2, 4, 6]:
		main.show_screen("table", E.WEEK_TWO[idx])
		var tb2 = main._table
		for k in 20:
			if tb2.g.trick_no >= 2 and tb2.g.to_play() == R.ME and not tb2.busy:
				break
			if tb2.g.to_play() == R.ME and not tb2.busy:
				tb2._click_play(B.choose(tb2.g))
			await create_timer(0.12).timeout
		if idx in [0, 4]:
			var gl: Array = tb2.L.GUESTS_2[E.WEEK_TWO[idx].id][0]
			tb2._say(gl[1], gl[0])
			tb2._guest_react("gasp" if idx == 4 else "")
		tb2.hover = 0
		await _snap("table-" + E.WEEK_TWO[idx].id)
	var keep: Dictionary = main.save.week.duplicate()
	for e0 in E.EVENINGS:
		main.save.week[e0.id] = "perfect"
	main.show_screen("title")
	await _snap("title-perfect-week")
	main.save.week = keep
	main.set_pref("speed", 1.0)
	quit()
