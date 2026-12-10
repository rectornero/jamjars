extends SceneTree
## One game (Nero 10 Dec): the crew lives in the dating save, an old crew save is copied in once and left in place,
## the afternoon has two visits, and its day follows the dating day.
const State := preload("res://scripts/place/state.gd")
const SaveIO := preload("res://scripts/save_io.gd")

func _initialize() -> void:
	var ok := true
	# an old crew save on disk
	var old := State.new()
	old.player_name = "Robin"
	old.warmth["nero"] = 7
	old.keepsakes = ["nero_watch"]
	SaveIO.write_json(State.SAVE_PATH, old.to_dict())
	var dating := {"name": "Robin", "evenings": 4}
	var st := State.new()
	st.attach(dating)
	if not dating.has("crew") or not dating.get("crew_imported", false):
		ok = false; print("FAIL old crew save not copied in")
	if int(st.warmth.nero) != 7 or st.keepsakes != ["nero_watch"]:
		ok = false; print("FAIL crew progress lost in the copy")
	if not FileAccess.file_exists(State.SAVE_PATH):
		ok = false; print("FAIL the old crew save was removed")
	if not st.start_afternoon(5) or st.sits_left != 2 or st.evening != 5:
		ok = false; print("FAIL afternoon: visits ", st.sits_left, " day ", st.evening)
	st.sit("nero")
	st.save()
	if st.start_afternoon(5) or st.sits_left != 1:
		ok = false; print("FAIL coming back to the same afternoon refilled the visits")
	var b := st.end_afternoon()
	if b <= 0 or st.evening != 5 or st.sits_left != 0:
		ok = false; print("FAIL end of afternoon: barley ", b, " day ", st.evening)
	st.save()
	# a second attach reads from the dating save, not the old file
	var st2 := State.new()
	st2.attach(dating)
	if int(st2.warmth.nero) != 7 or int(st2.evening) != 5:
		ok = false; print("FAIL reload from the dating save")
	if not st2.start_afternoon(6) or st2.sits_left != 2:
		ok = false; print("FAIL next day's afternoon")
	SaveIO.wipe(State.SAVE_PATH)
	print("one_game_test: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
