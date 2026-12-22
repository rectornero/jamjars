extends SceneTree
## Nero 01:28 "auto best move": AUTO plays the greedy (strongest) CPU's moves for you, then stops.
var main
var b
var f := 0
var fails := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
	if f == 8:
		if b.phase != "plant":
			print("not in plant phase: ", b.phase)
		b.auto_run = true
	if f > 8 and f < 900 and not b.auto_run:
		var n: int = b.undo_stack.size()
		if n == 0:
			fails += 1
			print("FAIL: auto played nothing")
		if not b.R.best_move(0, 2).is_empty():
			fails += 1
			print("FAIL: auto stopped with a move left")
		print("auto played %d moves, water left %d, info: %s" % [n, b.R.side[0].water, b.info])
		print("auto_test: %d failures" % fails)
		quit()
	if f == 900:   # card rework 22 Dec: 0-water flowers mean more AUTO moves at 0.65 s each
		print("FAIL: auto never stopped")
		print("auto_test: 1 failures")
		quit()
	return false
