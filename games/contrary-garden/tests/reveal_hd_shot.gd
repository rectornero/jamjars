extends SceneTree
## Full-screen reveals at phone size (Nero 22:59 "blurry are the full arts in the Quiet Plot")
## run: xvfb-run -a -s "-screen 0 1080x2400x24" godot --path . --resolution 1080x2400 -s tests/reveal_hd_shot.gd -- --portrait
## -> /tmp/rvhd_<name>.png
var main
var q
var f := 0
var shots := [
	["look", {"species": "thistle", "form": "BF", "lvl": 2, "new": false, "why": ""}],
	["titan", {"species": "rose", "form": "BF", "lvl": 3, "new": true, "why": "merge"}],
	["god_wide", {"species": "rose", "form": "BF", "lvl": 5, "new": true, "why": "merge"}],
	["god_tall", {"species": "cactus", "form": "BF", "lvl": 5, "new": true, "why": "merge"}],
]
var i := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _pick(n: int) -> void:
	var r: Dictionary = shots[n][1].duplicate()
	r["t"] = 0.0; r["at"] = Vector2i(0, 0); r["plus"] = 0
	q.reveal = r
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		q.reveal_q.clear()
		_pick(0)
	elif f > 3 and (f - 3) % 90 == 0:
		root.get_texture().get_image().save_png("/tmp/rvhd_%s.png" % shots[i][0])
		i += 1
		if i >= shots.size():
			quit()
		else:
			_pick(i)
	return false
