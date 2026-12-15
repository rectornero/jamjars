extends SceneTree
## PC wide layout stills of the Card Run (14 Dec): plant phase with a line, the fight, the round recap.
## Run at a wide size (--resolution 1920x1080) or phone (-- --portrait); writes /tmp/wb_<n>.png
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/wb_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		for p in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 1)]:
			R.put(0, p, R._new_plant("thistle"))
		for p in [Vector2i(1, 0), Vector2i(3, 0)]:
			R.put(1, p, R._new_plant("moss"))
		b.bark = {"text": "Your thistles look thirsty. Mine are not.", "t": 9.0, "shown": 99}
	if f == 12 and OS.get_environment("SEL") != "":
		b.sel = 1
	if f == 14:
		_shot("plant")
		b._tap(b.FIGHT_R.get_center())
	if f == 40:
		_shot("fight")
	if f == 70:
		_shot("fight2")
	if f == 260:
		_shot("late")
		quit()
	return false
