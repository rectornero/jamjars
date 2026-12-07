extends SceneTree
## Checks for the post-v0.21 minor fixes: godot --headless --path . -s tests/fixes_test.gd
## Moves any real save aside first and puts it back after.

const SAVE := "user://shooting_stars_save.json"
var main
var fails := 0


func _check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok: fails += 1


func _initialize() -> void:
	var real := ProjectSettings.globalize_path(SAVE)
	if FileAccess.file_exists(SAVE):
		DirAccess.rename_absolute(real, real + ".bak-fixes-test")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	# Reduce motion: the title makes no tween at all.
	var rm = main.settings.get_value("reduce_motion")
	main.settings.set_value("reduce_motion", true)
	main._hangar()
	for i in 3: await process_frame  # the first title's logo (and its tween) is freed by now
	var before := get_processed_tweens().filter(func(t): return t.is_valid()).size()
	main._title()
	var made := get_processed_tweens().filter(func(t): return t.is_valid()).size() - before
	_check(made == 0, "reduce motion: the title makes no tween (%d made)" % made)
	main.settings.set_value("reduce_motion", rm)
	# Rescue Call twice: gacha.changed -> _write_save connected once.
	main._rescue(); await process_frame
	main._hangar(); await process_frame
	main._rescue(); await process_frame
	var n := 0
	for c in main.gacha.changed.get_connections():
		if c.callable == Callable(main, "_write_save"): n += 1
	_check(n == 1, "Rescue Call twice: save hooked to gacha.changed once (%d)" % n)
	# Take: never charges for a ship you already own.
	var g = main.gacha
	g.add_resource("terasparks", 1000)
	var id: String = g.banners["rescue"].pool[0].id
	var first: bool = g.take(id, "terasparks")
	var after_first: int = g.balance("terasparks")
	var second: bool = g.take(id, "terasparks")
	_check(first and not second and g.balance("terasparks") == after_first and g.owned[id].count == 1,
		"Take an owned ship: refused, nothing charged (balance %d, count %d)" % [g.balance("terasparks"), g.owned[id].count])
	g.unlock_all(true)
	var other: String = g.banners["rescue"].pool[1].id
	var b0: int = g.balance("terasparks")
	_check(not g.take(other, "terasparks") and g.balance("terasparks") == b0, "Take with the hangar open: refused, nothing charged")
	print("fixes_test: %s" % ("all pass" if fails == 0 else "%d FAILED" % fails))
	var real := ProjectSettings.globalize_path(SAVE)
	DirAccess.remove_absolute(real)
	DirAccess.remove_absolute(real + ".tmp")
	if FileAccess.file_exists(SAVE + ".bak-fixes-test"):
		DirAccess.rename_absolute(real + ".bak-fixes-test", real)
	quit()
