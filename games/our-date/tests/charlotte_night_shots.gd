extends SceneTree
## Stills of a door night at set moments, one night per place, for review.
## xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 --fixed-fps 30 -s tests/charlotte_night_shots.gd -- [id] [night_no]
## -> /tmp/shots/night_<id>_<place>_<moment>.png
const DN := preload("res://scripts/door_night.gd")
const PLACES := ["rest", "life", "together", "seaside", "springs"]
var who := "charlotte"
var night_no := 1
var _i := -1
var _cur: Control = null
var _marks: Array = []


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		who = a[0]
	if a.size() > 1:
		night_no = int(a[1])
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	_next()


func _next() -> void:
	_i += 1
	if _i >= PLACES.size():
		quit()
		return
	var d: Control = DN.new()
	d.place = PLACES[_i]
	d.who_id = who
	d.who = who.capitalize()
	d.night_no = night_no
	d.fullness = 0.8
	d.font_title = load("res://assets/fonts/Cinzel.ttf")
	d.font_body = load("res://assets/fonts/Nunito.ttf")
	d.font_hand = load("res://assets/fonts/Caveat.ttf")
	d.size = Vector2(1280, 720)
	root.add_child(d)
	_cur = d
	_marks = []


func _plan_marks(d: Control) -> void:
	# the opening line, mid-night (whispers), the white (moment words), the black (good night + last word), morning
	_marks = [["a_open", 1.2], ["b_mid", d._plan[1].a + 0.8], ["c_white", d._end_beat + d._white_s() * 0.75],
		["d_black", d._end_beat + d._white_s() + 1.1 + 3.4], ["e_morning", d._morning + 2.0]]


func _process(_delta: float) -> bool:
	if _cur == null or not is_instance_valid(_cur):
		return false
	if _marks.is_empty() and _cur.t < 1.0:
		_plan_marks(_cur)
	if not _marks.is_empty() and _cur.t >= float(_marks[0][1]):
		var img := root.get_texture().get_image()
		img.save_png("/tmp/shots/night_%s_%s_%s.png" % [who, PLACES[_i], _marks[0][0]])
		_marks.pop_front()
	if _marks.is_empty():
		_cur.queue_free()
		_cur = null
		_next.call_deferred()
	return false
