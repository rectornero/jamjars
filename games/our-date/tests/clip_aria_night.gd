extends SceneTree
## Records Aria's door night with her painted set (before picture, corridor door, morning after), two nights in a row
## so the cosy pictures rotate. Uses whatever is in assets/night/ (art desk files copied in for review).
## xvfb-run -a godot --path . --resolution 1280x720 --write-movie /tmp/clip/aria_night.avi --fixed-fps 30 -s tests/clip_aria_night.gd
const DN := preload("res://scripts/door_night.gd")
const NIGHTS := [0, 14]     # passer-by Wilhelm both times; the before/after pictures differ
var _i := -1
var _gap := 0
var _cur: Control = null


func _initialize() -> void:
	_next()


func _next() -> void:
	_i += 1
	if _i >= NIGHTS.size():
		return
	var d: Control = DN.new()
	d.place = "rest"
	d.who_id = "aria"
	d.who = "Aria"
	d.night_no = NIGHTS[_i]
	d.fullness = 0.85
	d.font_title = load("res://assets/fonts/Cinzel.ttf")
	d.font_body = load("res://assets/fonts/Nunito.ttf")
	d.font_hand = load("res://assets/fonts/Caveat.ttf")
	d.size = Vector2(1280, 720)
	d.finished.connect(func(): _gap = 20)
	root.add_child(d)
	_cur = d


func _process(_delta: float) -> bool:
	if _cur != null and is_instance_valid(_cur) and not _cur.is_queued_for_deletion():
		if _cur.t > _cur._morning + 3.2:     # hold the morning a moment, then end the night
			_cur._finish()
		return false
	if _gap > 0:
		_gap -= 1
		if _gap == 0:
			_next()
			return _i >= NIGHTS.size()
		return false
	return _i >= NIGHTS.size()
