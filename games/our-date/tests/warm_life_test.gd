extends SceneTree
## 1) All four life panels in a 2x2 grid at 0.6 scale on plum (the 520x360 layout, through setup_full);
##    one gate met; one panel animates a change; Matilda uses the {"open", "lines"} gate in the strip.
##    Saves /tmp/warm_life_before.png and /tmp/warm_life.png (after the change).
## 2) Two 590x590 panels instanced the way the game does it (wrapper scripts, 4-argument setup,
##    before add_child): Wilhelm with the gate open, Aria with it closed. Saves /tmp/warm_life_590.png.
const LP := preload("res://scripts/warm/life_panel.gd")
var f := 0
var panels := {}
var changed_at := -1
var big_at := -1

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var bg := ColorRect.new()
	bg.color = Color("#3a2450")
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var fonts := {"body": load("res://assets/fonts/Nunito.ttf"), "hand": "res://assets/fonts/Caveat.ttf",
		"title": load("res://assets/fonts/Cinzel.ttf")}
	var vals := {
		"wilhelm": {"useful_hands": 60, "small_things": 40, "rest": 75, "closeness": 80},   # gate met
		"martin": {"quiet": 35, "doubt": 70, "rest": 30, "closeness": 50},
		"matilda": {"orders": 80, "off_duty": 20, "rest": 45, "closeness": 40},
		"aria": {"time_off": 10, "seen": 55, "rest": 20, "closeness": 60},
	}
	var ids := ["wilhelm", "martin", "matilda", "aria"]
	for i in ids.size():
		var id: String = ids[i]
		var p: Control = LP.new()
		p.scale = Vector2(0.6, 0.6)
		p.position = Vector2(300 + (i % 2) * 360, 110 + floori(i / 2.0) * 260)
		root.add_child(p)
		var gate: Dictionary = LP.default_gate(id)
		if id == "matilda":
			gate = {"open": false, "lines": [["Her orders are done", true], ["She's let herself stop", false],
				["You feel close", false], ["She's rested", false]]}
		p.setup_full(id, LP.default_needs(id), vals[id], gate, fonts, false)
		panels[id] = p
		print("%s gate_met=%s" % [id, p.gate_met()])

func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		_shot("/tmp/warm_life_before.png")
		panels["aria"].set_values({"time_off": 75, "seen": 80, "closeness": 72})
		panels["matilda"].set_values({"off_duty": 70, "orders": 100})
		panels["martin"].set_values({"quiet": 65, "closeness": 78})
		changed_at = Time.get_ticks_msec()
		print("aria gate after: %s, martin gate after: %s" % [panels["aria"].gate_met(), panels["martin"].gate_met()])
	if changed_at > 0 and big_at < 0 and Time.get_ticks_msec() - changed_at > 700:
		_shot("/tmp/warm_life.png")
		for k in panels:
			panels[k].queue_free()
		panels.clear()
		_big()
		big_at = f
	if big_at > 0 and f - big_at >= 4:
		_shot("/tmp/warm_life_590.png")
		return true
	return false

## The game's own way of making a panel: wrapper script, setup before add_child, 590x590.
func _big() -> void:
	var shared := [{"key": "rest", "label": "Rest", "shared": true}, {"key": "closeness", "label": "Closeness", "shared": true}]
	var cases := [
		["wilhelm", 40.0, {"hands": 70, "pride": 55, "rest": 75, "closeness": 82},
			[{"key": "hands", "label": "Useful hands", "shared": false}, {"key": "pride", "label": "Pride in the work", "shared": false}],
			{"open": true, "lines": [["He's rested enough to stay up", true], ["You've been close all week", true],
				["The workshop is shut for the night", true]]}],
		["aria", 650.0, {"timeoff": 65, "letters": 30, "rest": 35, "closeness": 68},
			[{"key": "timeoff", "label": "Time off", "shared": false}, {"key": "letters", "label": "Letters answered", "shared": false}],
			{"open": false, "lines": [["She's taken the evening off", true], ["You feel close to each other", true],
				["She's had some real rest", false], ["Her letters are answered", false]]}],
	]
	for c in cases:
		var id: String = c[0]
		var needs: Dictionary = c[2]
		var defs: Array = c[3] + shared
		var gate: Dictionary = c[4]
		var P = load("res://scripts/warm/life_%s.gd" % id)
		var p = P.new()
		p.setup(id, needs, defs, gate)
		p.position = Vector2(c[1], 70)
		p.size = Vector2(590, 590)
		root.add_child(p)
		print("%s 590: gate_met=%s size=%s kinds=%s" % [id, p.gate_met(), p.size, p.kinds])

func _shot(path: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
