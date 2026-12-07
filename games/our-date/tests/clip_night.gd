extends SceneTree
## Records a night together for Aria (opportunity 1): lead-in, Closer, Warm Night, morning, result.
## godot --path . --write-movie /tmp/clip/night.avi --fixed-fps 30 -s tests/clip_night.gd -- --shot
var main
var f := 0
var next_at := 0
var gest := 0
var done_at := -1
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _closer():
	for c in main.root.get_children():
		if c.has_signal("declined") and not c.is_queued_for_deletion(): return c
	return null
func _night():
	for c in main.root.get_children():
		if c.has_method("_finish") and not c.has_signal("declined") and not c.is_queued_for_deletion() and c.get("who_id") != null: return c
	return null
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.name = "Robin"
		main.save.hearts = {"aria": 9}
		main.save.needs = {}
		main.save["nights"] = {}
		main.save["opps"] = {"aria": 1}
		var nd: Dictionary = main.N.get_needs(main.save, "aria")
		for k in nd: nd[k] = 80
		main._pick_place("aria")
		next_at = 75
	if done_at > 0:
		return f >= done_at
	if f < next_at or f < 4:
		return false
	if f > 2400:
		return true
	var cl = _closer()
	if cl != null:
		if gest < 3:
			cl._gesture(gest); gest += 1; next_at = f + 70
		else:
			cl._advance_click(); next_at = f + 60
		return false
	if _night() != null:
		next_at = f + 30
		return false
	if main._box == null:
		if main._kind == "" and f < 120:
			main._start_night("aria"); next_at = f + 60
			return false
		if f > 200:
			if done_at < 0:
				done_at = f + 150
			return f >= done_at
		return false
	if main._waiting_choice:
		for b in main._choices.get_children():
			if not b.is_queued_for_deletion(): b.emit_signal("pressed"); break
		next_at = f + 70
	else:
		main._advance(); next_at = f + 75
	return false
