extends SceneTree
## A Night Scene Maker scene (data/night_scenes.json shape) drives the door night: phases, white, waves, words, hearts.
## Run: godot --headless --path . -s tests/night_scene_test.gd
const DN := preload("res://scripts/door_night.gd")
const SCENE := {"id": "aria", "name": "Aria", "art": {"intro": "keep", "door": "keep", "outro": "keep", "door_box": [513, 87, 257, 503], "sign_hook": [750, 200]},
	"hearts": {"color1": "#e0485e", "color2": "#c9a0dc", "per_bounce": 1, "per_wave": 20},
	"spawn": [{"name": "Only here", "x": 100, "y": 650, "w": 0, "h": 0, "direction": -90, "spread": 0, "speed_min": 50, "speed_max": 50, "bounce_share": 1, "wave_share": 1}],
	"words": {"hers": ["...", "Mm..."], "yours": ["Aria..."]},
	"fade_to_white": {"words1": "One.", "words2": "Two.", "waves": 3, "seconds": 7},
	"movement": "sway",
	"phases": [{"seconds": 3, "speed_from": 1.2, "speed_to": 1.4, "strength": 1.5}, {"seconds": 4, "speed_from": 1.4, "speed_to": 1.4, "strength": 0.6},
		{"seconds": 3.5, "speed_from": 3.2, "speed_to": 4.2, "strength": 1, "last": true}],
	"good_night": {"hers": "Night.", "yours": "Night.", "last_word": "Mm."}, "opening": "Open.", "morning_log": "Log."}
var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	var d: Control = DN.new()
	d.who_id = "aria"
	d.who = "Aria"
	d.place = "rest"
	d.fullness = 0.85
	d.scene_override = SCENE
	d.size = Vector2(1280, 720)
	root.add_child(d)
	await process_frame
	check(d._plan.size() == 3 and absf(d._end_beat - 11.5) < 0.001, "the scene's three phases, ending at 11.5 s (%d, %.2f)" % [d._plan.size(), d._end_beat])
	check(bool(d._plan[2].get("final", false)), "the last row is the fast last phase")
	check(absf(d._morning - (11.5 + 7.0 + DN.BLACK + DN.LAST_HOLD)) < 0.001, "white 7 s, black, the last word's hold")
	check(d._morning_line() == "Log." and d._c1() == Color("#e0485e") and d._c2() == Color("#c9a0dc"), "log line and heart colours")
	for w in d._whispers:
		check(String(w.w) in ["...", "Mm...", "Aria..."], "words come from the scene (%s)" % w.w)
	d.t = 2.0
	check(absf(d._lift() - 1.5) < 0.001, "strength of the first row")
	d.t = 5.0
	check(absf(d._lift() - 0.6) < 0.001, "strength of the second row")
	var steps := 0
	while d._waves < 3 and steps < 2000:
		d._process(1.0 / 60.0)
		steps += 1
	var from_hook: bool = d._hearts.size() > 0
	for h in d._hearts:
		var back: Vector2 = h.p - h.v * h.age   # roughly where it started
		from_hook = from_hook and absf(back.x - 100.0) < 40.0
	check(from_hook, "hearts come from the scene's spawn point")
	check(d._waves == 3 and d.t < d._end_beat + 3.5, "three waves in the white (%d by %.2f)" % [d._waves, d.t - d._end_beat])
	print("night_scene_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(1 if fails > 0 else 0)
