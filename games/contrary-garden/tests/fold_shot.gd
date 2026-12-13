extends SceneTree
## Nero 18:50 (fold the Shed into the loop): one still of each of the six minigames, portrait.
var main
var mg
var f := 0
var k := 0
const GAMES := ["thorn_duel", "rehearsal", "headbang", "thorn_toss", "crowd_surf", "glass_scream"]
const SP := ["thistle", "daisy", "thistle", "nightshade", "daisy", "fern"]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _start_game() -> void:
	var c := {"type": "plant", "species": SP[k], "graft": "", "form": "B", "scars": 1, "still": 0, "water": 2, "wilt": 0, "fury": 0}
	mg = load("res://scripts/minigames/%s.gd" % GAMES[k]).new()
	main.add_child(mg)
	mg.setup(main, c)
func _process(_d: float) -> bool:
	f += 1
	if f == 10:
		main.save.greenhouse = true
		main._start(false)
		_start_game()
	var base := 10 + k * 160
	if f == base + 20 and mg.has_method("play_now"):
		mg.play_now()
	if f == base + 20 and not mg.has_method("play_now"):
		var ev := InputEventKey.new()
		ev.keycode = KEY_SPACE
		ev.pressed = true
		mg._unhandled_input(ev) if mg.has_method("_unhandled_input") else null
	if f == base + 110:
		root.get_texture().get_image().save_png("/tmp/fold_%d.png" % k)
	if f == base + 120:
		mg.queue_free()
		k += 1
		if k >= GAMES.size():
			quit()
			return true
	if f == base + 160 - 1 + 1 - 1 and false:
		pass
	if f == 10 + k * 160 and k > 0:
		_start_game()
	return false
