extends RefCounted
## Story scripts for the Greenhorn Trials (story thread, 10 Dec). Plain text on purpose, in the Starchasers
## story format (rectornero/starchasers story/README.md) so anyone can edit a line and see it in the game, and the
## story editor page round-trips the same files. Format: story/README.md.
##
## parse(text) -> {scene_id: {"kicker", "title", "steps": [...]}}. Steps:
##   {"op": "line", "who", "mood", "text"}     Name (mood): text
##   {"op": "nar", "text"}                      -- text
##   {"op": "cmd", "cmd", "arg"}                [cmd arg]
##   {"op": "title", "kicker", "title"}         == Kicker | Title
##   {"op": "choice", "options": [{"text", "tags": [..], "steps": [..]}]}
##   {"op": "if", "cond", "then": [..], "else": [..]}

const FILES := ["res://story/east.txt", "res://story/north.txt", "res://story/kettle.txt", "res://story/damp.txt", "res://story/altar.txt", "res://story/puzzles.txt"]

static func load_all() -> Dictionary:
	var out := {}
	for f in FILES:
		var fa := FileAccess.open(f, FileAccess.READ)
		if fa == null:
			push_warning("story: missing " + f)
			continue
		out.merge(parse(fa.get_as_text()))
	return out

static func parse(text: String) -> Dictionary:
	var scenes := {}
	var cur := ""
	var buf: Array = []
	for raw in text.split("\n"):
		var ln := raw.strip_edges()
		if ln.begins_with("@ ") or ln == "@":
			if cur != "":
				scenes[cur] = _scene(buf)
			cur = ln.substr(1).strip_edges()
			buf = []
		elif cur != "":
			buf.append(ln)
	if cur != "":
		scenes[cur] = _scene(buf)
	return scenes

static func _scene(lines: Array) -> Dictionary:
	var st := {"i": 0}
	var steps := _block(lines, st, [])
	var sc := {"kicker": "", "title": "", "steps": steps}
	for s in steps:
		if s.op == "title":
			sc.kicker = s.kicker
			sc.title = s.title
			break
	return sc

## Reads steps until one of `stop` is met (the stop line is left for the caller).
static func _block(lines: Array, st: Dictionary, stop: Array) -> Array:
	var out: Array = []
	while st.i < lines.size():
		var ln: String = lines[st.i]
		if ln == "" or ln.begins_with("#"):
			st.i += 1
			continue
		var head := ln.split(" ")[0]
		if ln in stop or head in stop or (ln.begins_with(">") and ">" in stop):
			return out
		st.i += 1
		if ln.begins_with("=="):
			var body := ln.substr(2).strip_edges()
			var parts := body.split("|")
			out.append({"op": "title", "kicker": parts[0].strip_edges(), "title": parts[1].strip_edges() if parts.size() > 1 else ""})
		elif ln.begins_with("--"):
			out.append({"op": "nar", "text": ln.substr(2).strip_edges()})
		elif ln == "[choice]":
			var opts: Array = []
			while st.i < lines.size():
				var l2: String = lines[st.i]
				if l2 == "[/choice]":
					st.i += 1
					break
				if l2.begins_with(">"):
					st.i += 1
					var o := _option(l2)
					o["steps"] = _block(lines, st, [">", "[/choice]"])
					opts.append(o)
				else:
					st.i += 1
			out.append({"op": "choice", "options": opts})
		elif ln.begins_with("[if "):
			var cond := ln.substr(4, ln.length() - 5).strip_edges()
			var th := _block(lines, st, ["[else]", "[endif]"])
			var el: Array = []
			if st.i < lines.size() and lines[st.i] == "[else]":
				st.i += 1
				el = _block(lines, st, ["[endif]"])
			if st.i < lines.size() and lines[st.i] == "[endif]":
				st.i += 1
			out.append({"op": "if", "cond": cond, "then": th, "else": el})
		elif ln.begins_with("[") and ln.ends_with("]"):
			var inner := ln.substr(1, ln.length() - 2).strip_edges()
			var sp := inner.find(" ")
			out.append({"op": "cmd", "cmd": inner if sp < 0 else inner.substr(0, sp), "arg": "" if sp < 0 else inner.substr(sp + 1).strip_edges()})
		else:
			var c := ln.find(":")
			if c > 0 and c < 40:
				var who := ln.substr(0, c).strip_edges()
				var mood := ""
				var p := who.find("(")
				if p > 0 and who.ends_with(")"):
					mood = who.substr(p + 1, who.length() - p - 2).strip_edges()
					who = who.substr(0, p).strip_edges()
				out.append({"op": "line", "who": who, "mood": mood, "text": ln.substr(c + 1).strip_edges()})
			else:
				out.append({"op": "nar", "text": ln})
	return out

static func _option(ln: String) -> Dictionary:
	var t := ln.substr(1).strip_edges()
	var tags: Array = []
	var a := t.rfind("{")
	if a >= 0 and t.ends_with("}"):
		for tg in t.substr(a + 1, t.length() - a - 2).split(","):
			if tg.strip_edges() != "":
				tags.append(tg.strip_edges())
		t = t.substr(0, a).strip_edges()
	return {"text": t, "tags": tags}

## Every speaker and every art key a scene list uses (for tests and the art list).
static func inventory(scenes: Dictionary) -> Dictionary:
	var inv := {"who": {}, "bg": {}, "cg": {}, "music": {}, "sfx": {}}
	for id in scenes:
		_inv(scenes[id].steps, inv)
	return inv

static func _inv(steps: Array, inv: Dictionary) -> void:
	for s in steps:
		match s.op:
			"line":
				inv.who[s.who] = true
			"cmd":
				if s.cmd in ["bg", "cg", "music", "sfx"] and s.arg != "off":
					inv[s.cmd][s.arg] = true
				elif s.cmd == "show":
					inv.who[s.arg.split(" ")[0]] = true
			"choice":
				for o in s.options:
					_inv(o.steps, inv)
			"if":
				_inv(s.then, inv)
				_inv(s["else"], inv)
