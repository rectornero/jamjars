extends SceneTree
## 14 Dec: a clip of the painted spell actors (gnome, cauldron, choirboy, moshers, vines, amp, sack, weeds).
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/spell.avi --fixed-fps 30 -s tests/spell_clip.gd -- --portrait
var main
var b
var f := 0
var plays := [["grow", 0, Vector2i(1, 1), "overgrow"], ["merge", 0, Vector2i(2, 1), "ripen"], ["water", 0, Vector2i(3, 1), "baptise"],
	["mosh", 0, Vector2i(2, 0), "mosh"], ["fuse", 0, Vector2i(1, 0), "fuse"], ["anthem", 0, Vector2i(3, 0), "anthem"],
	["burst", 0, Vector2i(2, 1), "seed_burst"], ["weeds", 1, Vector2i(2, 1), "weeds"], ["frost", 1, Vector2i(2, 0), "frost"], ["uproot", 1, Vector2i(2, 0), "uproot"],
	["reaper", 1, Vector2i(2, 0), "reaper"], ["hail", 1, Vector2i(2, 0), "black_hail"], ["grow", 0, Vector2i(3, 1), "overgrow"]]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.side[0].water = 8
		for x in [1, 2, 3]:
			R.put(0, Vector2i(x, 0), R._new_plant(["moss", "thistle", "rose"][x - 1]))
			R.put(0, Vector2i(x, 1), R._new_plant(["rose", "daisy", "fern"][x - 1]))
		R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
	var i := (f - 30) / 66
	if f >= 30 and (f - 30) % 66 == 0 and i < plays.size():
		var pl = plays[i]
		b._played(pl[0], pl[1], pl[2], pl[3])
	if f > 30 + plays.size() * 66 + 40:
		quit()
	return false
