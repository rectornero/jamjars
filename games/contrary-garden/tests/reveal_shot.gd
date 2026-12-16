extends SceneTree
## Full-screen reveals: evolution, merge (Titan), fusion -> /tmp/rv_<kind>.png
var main
var q
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/rv_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		q.reveal_q.clear()
		q.reveal = {"species": "thistle", "form": "BF", "lvl": 2, "new": true, "t": 0.0, "at": Vector2i(0, 0), "why": "", "plus": 0}
	if f == 70:
		_shot("evolution")
		q.reveal = {"species": "rose", "form": "BF", "lvl": 3, "new": true, "t": 0.0, "at": Vector2i(0, 0), "why": "merge", "plus": 0}
	if f == 140:
		_shot("merge")
		q.reveal = {"species": "rose", "form": "BF", "lvl": 2, "new": true, "t": 0.0, "at": Vector2i(0, 0), "why": "fusion", "plus": 0, "fusion": "choir"}
	if f == 210:
		_shot("fusion")
		q.reveal = {"species": "daisy", "form": "BF", "lvl": 2, "new": true, "t": 0.0, "at": Vector2i(0, 0), "why": "fusion", "plus": 0, "graft": "rose"}
	if f == 280:
		_shot("hybrid")
		quit()
	return false
