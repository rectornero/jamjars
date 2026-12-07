extends SceneTree
## Plays a whole evening through the real screens (player clicks by bot) and checks the result screen,
## biscuits, save, and one Biscuit Tin pull. xvfb-run godot --path . -s tests/flow_test.gd

const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/bot.gd")
const E := preload("res://scripts/evenings.gd")


func _init() -> void:
	_run()


func _run() -> void:
	await process_frame
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.set_pref("speed", 0.02)
	var before: int = main.gacha.balance("biscuits")
	main.show_screen("table", E.EVENINGS[6])
	var tb = main._table
	var guard := 0
	while main.screen == "table" and guard < 2000:
		guard += 1
		if tb.g.to_play() == R.ME and not tb.busy and not tb.g.is_over():
			tb._click_play(B.choose(tb.g))
		await create_timer(0.03).timeout
	print("screen after evening: ", main.screen, " result: ", main._result.get("id"), " ", main._result.get("her"), "-", main._result.get("mine"))
	for i in 8:
		await process_frame
	root.get_texture().get_image().save_png("/tmp/nonna-shots/result-live.png")
	var after: int = main.gacha.balance("biscuits")
	print("biscuits ", before, " -> ", after)
	main.gacha.add_resource("biscuits", 10)
	var res: Array = main.gacha.pull("biscuit_tin", "biscuits", 1)
	print("pulled ", res)
	main.save.equipped["back"] = res[0].id if res[0].id.begins_with("back") else "back_plain"
	main.show_screen("ghost", E.EVENINGS[0])
	await create_timer(1.0).timeout
	print("ghost running: ", main._table.g.trick_no >= 0)
	main.set_pref("speed", 1.0)
	print("flow_test: ", "PASS" if main._result.get("id") != null and after > before else "FAIL")
	quit()
