extends SceneTree
## Story stills: the map, the stage card, a scene line, a choice, a slam, the results. /tmp/story_<n>.png
var main
var s
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/story_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["story"] = {"seen": {"prologue": true}, "cleared": {"prologue": true, "e1": true, "e2": true, "e3": true}, "stars": {"e1": [true, true, true], "e2": [true, true, false], "e3": [true, true, true]}}
		main.show_story()
		s = main.story_root
	if f == 12:
		_shot("map")
		s._show_card("e4")
	if f == 18:
		_shot("card")
		s.card.visible = false
		s._play_scene("e1_intro", {})
	if f > 18 and f < 400 and s.player.waiting == "card":
		s.player.wait_left = 0.0
	if f == 40:
		s.player.advance()
	if f == 60:
		s.player._finish_typing()
	if f == 64:
		_shot("line")
		for i in 6:
			s.player._next()
		s.player._finish_typing()
	if f == 70:
		_shot("line2")
		s._play_scene("e2_after", {})
	if f > 70 and f < 200 and s.player.waiting == "line" and s.player.choices.visible == false:
		s.player._finish_typing()
		s.player._next()
	if f > 70 and s.player.waiting == "choice" and not s.has_meta("c0"):
		s.set_meta("c0", f)
	if s != null and s.has_meta("c0") and f == int(s.get_meta("c0")) + 4 and not s.has_meta("c"):
		s.set_meta("c", true)
		_shot("choice")
		s._play_scene("e4_intro", {})
	if s != null and s.has_meta("c") and s.player.waiting == "slam" and not s.has_meta("sl"):
		s.set_meta("sl", f)
	if s != null and s.has_meta("sl") and f == int(s.get_meta("sl")) + 6:
		_shot("slam")
		s.player._skip()
		var r = s.P.record("e4", {"winner": 0, "score": [3, 1], "giants": 3, "lost": 2})
		s._show_results("e4", r, true, "")
	if s != null and s.has_meta("sl") and f == int(s.get_meta("sl")) + 12:
		_shot("results")
		return true
	return f > 900
