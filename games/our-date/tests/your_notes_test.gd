extends SceneTree
## Notes under her door (your_notes.gd): three per stage, her answer per person and note, delivered as a phone DM
## the next morning with two answers and her last word; one note waiting at a time; the result card offers it.
const YN := preload("res://scripts/features/your_notes.gd")
const P := preload("res://scripts/features/pocket.gd")
var fails := 0
var checks := 0
var main
var f := 0

func _ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", m)

func _initialize() -> void:
	for id in YN.FOUR:
		for st in ["strangers", "dating", "lovers"]:
			_ok((YN.OPTS[st] as Array).size() == 3 and (YN.REPLY[id][st] as Array).size() == 3, "%s %s: three notes, three answers" % [id, st])
			_ok(String(YN.BACK[id][st]) != "" and (YN.ANSWERS[st] as Array).size() == 2, "%s %s: answers and last word" % [id, st])
	var s := {"evenings": 4, "nights": {}}
	_ok(YN.can_write(s, "clem") and YN.can_write(s, "charlotte") and not YN.can_write(s, "matilda"), "the girls only (Charlotte joined)")
	YN.write(s, "clem", 1)
	_ok(not YN.can_write(s, "mara"), "one note waiting at a time")
	_ok(YN.deliver(s), "delivered next morning")
	_ok(not YN.deliver(s), "only once")
	var box: Array = P._inbox(s)
	_ok(box.size() == 1 and box[0].t == "dm" and box[0].id == "clem" and String(box[0].open[0]) == YN.REPLY.clem.strangers[1], "her answer is a DM")
	_ok(P.has_new(s), "the phone lights up")
	var back := P.reply(s, 0, 1)
	_ok(back == [YN.BACK.clem.strangers], "her last word after your answer")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main.save.evenings = 3
		main.save.erase("note_out")   # a save left by another test may hold a note
		main._date_id = "aria"
		main._kind = "quiet"
		main._place = "galley"
		main._result_card("aria", 3)
	if f == 6:
		var b: Button = main.root.find_child("LeaveNote", true, false)
		_ok(b != null, "the result card offers a note")
		if b:
			b.pressed.emit()
	if f == 8:
		var veil = main.root.find_child("NoteVeil", true, false)
		_ok(veil != null, "three notes to pick from")
		var btns: Array = veil.find_children("*", "Button", true, false) if veil else []
		_ok(btns.size() == 4, "three notes and Not tonight (%d)" % btns.size())
		if btns.size() > 0:
			btns[0].pressed.emit()
	if f == 10:
		_ok(main.save.get("note_out", {}).get("id", "") == "aria", "note left")
		main._pick_date()
		_ok(not main.save.has("note_out") and P.has_new(main.save), "next morning her answer is on the phone")
		print("your_notes_test: %d checks, %d failed" % [checks, fails])
		print("PASS" if fails == 0 else "FAIL")
		quit(1 if fails > 0 else 0)
	return false
