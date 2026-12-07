extends SceneTree
## Runs the in-game Ghost Year until the end screen (time sped up 20x).
var main
var frames := 0
func _initialize() -> void:
	Engine.time_scale = 20.0
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	frames += 1
	if frames == 3:
		main._start_ghost()
		main.fast = true
	if frames > 3 and main.screen == "end":
		print("ghost year ended on day %d, touches %d, won %s, frames %d, shout %s" % [main.g.day, main.g.touches, main.g.won, frames, main.shout.verdict() if main.shout != null else "none"])
		return true
	if frames > 20000:
		print("FAIL ghost year stuck on day %d" % main.g.day)
		return true
	return false
