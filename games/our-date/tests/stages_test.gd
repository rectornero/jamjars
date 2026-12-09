extends SceneTree
## Relationship stages: stage() follows the first kiss and the first night; every talk is well formed;
## talks play once, greets and goodnights cycle; unknown people say nothing.
## Run: godot --headless --path . -s tests/stages_test.gd
const St := preload("res://scripts/features/stages.gd")
const TD := preload("res://scripts/features/talks_data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
var bad := 0


func fail(msg: String) -> void:
	bad += 1
	printerr("FAIL: " + msg)


func shape(steps: Array, where: String) -> void:
	for s in steps:
		match s[0]:
			"n", "y":
				if s.size() != 2 or String(s[1]).strip_edges() == "": fail(where + " bad line")
			"s":
				if s.size() != 3 or not MOODS.has(s[1]): fail(where + " bad mood")
			"c":
				if (s[1] as Array).size() < 2: fail(where + " choice needs 2 options")
				for o in s[1]:
					shape(o[2], where + "/" + String(o[0]))
			_:
				fail(where + " unknown step " + str(s[0]))


func _initialize() -> void:
	var save := {"leaves": 1}
	if St.stage(save, "aria") != "strangers": fail("starts as strangers")
	save["ms_leave"] = 1
	save["ms_done"] = {"aria": {"kiss": 3}}
	save["ms_first"] = {}
	save["ms_live"] = {}
	if St.stage(save, "aria") != "dating": fail("kiss -> dating")
	save["nights"] = {"aria": 1}
	if St.stage(save, "aria") != "lovers": fail("first night -> lovers")
	var n := 0
	for id in TD.TALKS:
		for st in TD.TALKS[id]:
			for k in TD.TALKS[id][st]:
				for t in TD.TALKS[id][st][k]:
					shape(t.steps, t.id)
					n += 1
	# talks once, then nothing; greets cycle
	var s2 := {"nights": {"aria": 2}}
	var talks := St.preview("aria", "lovers", "talk").size()
	for i in talks:
		if St.steps(s2, "aria", "talk").is_empty(): fail("talk %d missing" % i)
	if not St.steps(s2, "aria", "talk").is_empty(): fail("talks must not repeat")
	var greets := St.preview("aria", "lovers", "greet").size()
	var first := St.steps(s2, "aria", "greet")
	for i in greets - 1:
		St.steps(s2, "aria", "greet")
	if St.steps(s2, "aria", "greet") != first: fail("greets cycle back to the first")
	if not St.steps({}, "nobody", "greet").is_empty(): fail("unknown id says nothing")
	# stage pictures: every person has one per stage, and playing that talk puts it in the album once
	var Album = load("res://scripts/features/album.gd")
	for id in ["aria", "delia", "clem", "mara"]:
		for st in TD.STAGES:
			var cgs := 0
			for t in TD.TALKS[id][st]["talk"]:
				if t.has("cg"):
					cgs += 1
			if cgs != 1: fail("%s %s: one stage picture (%d)" % [id, st, cgs])
	if not Album.has(s2, "aria", "stage_residents"): fail("the Residents talk adds its album picture")
	var before: int = Album.moments(s2).size()
	St.steps(s2, "aria", "talk")
	if Album.moments(s2).size() != before: fail("no picture twice")
	print("stages_test: %d talks checked, %s" % [n, "OK" if bad == 0 else "%d FAILED" % bad])
	quit(1 if bad else 0)
