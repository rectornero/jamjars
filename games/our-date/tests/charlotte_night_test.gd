extends SceneTree
## Charlotte's door night (21 Dec, provisional): rest, life and together play over her own painted porch and nook
## (no new art), the cover already shut in the painting; the words gather beside a cover at the screen edge; her
## lines rotate with the night; seaside and springs stay as they were. Aria's painted night is untouched.
## Run: godot --headless --path . -s tests/charlotte_night_test.gd
const DN := preload("res://scripts/door_night.gd")
const NP := preload("res://scripts/warm/night_places.gd")
var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _make(id: String, place: String, night := 1) -> Control:
	var d: Control = DN.new()
	d.place = place
	d.who_id = id
	d.who = id.capitalize()
	d.night_no = night
	d.fullness = 0.7
	d.size = Vector2(1280, 720)
	d._make_plan()
	return d


func _initialize() -> void:
	for place in ["rest", "life", "together"]:
		var d := _make("charlotte", place)
		var fit: Dictionary = DN.NIGHT_FIT["charlotte_" + place]
		check(d._art.has("scene"), "charlotte %s borrows her painting" % place)
		check(ResourceLoader.exists(fit.scene), "charlotte %s painting exists" % place)
		var cr: Rect2 = d._cover_rect()
		check(cr == fit.cover, "charlotte %s cover is the painted door" % place)
		check(cr.position.x >= 0 and cr.end.x <= 1280.5 and cr.end.y <= 720, "charlotte %s door on screen" % place)
		check(String(NP.of("charlotte", place).cover) == "door", "charlotte %s hearts come from a door" % place)
		var shift := float(fit.get("shift", 0.0))
		check(-40.0 + shift + 1360.0 >= 1280.0 and -40.0 + shift <= 0.0, "charlotte %s painting covers the screen" % place)
		for w in d._whispers:
			check((w.p as Vector2).x > 700 and (w.p as Vector2).x < 1180, "charlotte %s word by the door: %s" % [place, w.p])
		d.free()
	for place in ["seaside", "springs"]:
		var d2 := _make("charlotte", place)
		check(not d2._art.has("scene"), "charlotte %s keeps its drawn set" % place)
		d2.free()
	var a := _make("aria", "rest")
	check(a._cover_rect() == DN.NIGHT_FIT.aria_rest.cover, "aria's painted night unchanged")
	a.free()
	# five moment and good-night pairs, one a night in turn; two new mornings
	check((DN.MOMENT_LINES.charlotte as Array).size() == 5 and (DN.WHITE_LINES.charlotte as Array).size() == 5, "five pairs each")
	check((DN.MORNING_LINES.charlotte as Array).size() == 8, "eight mornings")
	var seen := {}
	for n in 5:
		seen[String(DN.MOMENT_LINES.charlotte[n % 5][0])] = true
	check(seen.size() == 5, "every pair comes round")
	print("charlotte_night_test: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(1 if fails > 0 else 0)
