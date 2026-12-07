extends SceneTree
## Records the "Do Not Disturb" night for two couples back to back (different passers-by).
var f := 0
var cur
var runs := [["aria", 0], ["wilhelm", 1]]
var i := 0
func _start():
	var DN = load("res://scripts/door_night.gd")
	cur = DN.new()
	cur.who_id = runs[i][0]
	cur.who = runs[i][0].capitalize()
	cur.night_no = runs[i][1]
	cur.font_title = load("res://assets/fonts/Cinzel.ttf")
	cur.font_body = load("res://assets/fonts/Nunito.ttf")
	cur.font_hand = load("res://assets/fonts/Caveat.ttf")
	cur.set_anchors_preset(Control.PRESET_FULL_RECT)
	cur.size = Vector2(1280, 720)
	root.add_child(cur)
	cur.finished.connect(func():
		i += 1
		if i < runs.size():
			_start.call_deferred()
		else:
			quit())
func _initialize() -> void:
	_start()
