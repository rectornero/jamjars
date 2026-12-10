extends RefCounted
## Ported from Starchasers (rectornero/starchasers scripts/typewriter.gd, Nero 29 Nov VN staging pass): letters
## come at the reader's speed, and a sentence end holds a beat, a comma a short one, an ellipsis the longest.
const PAUSE := {".": 0.22, "!": 0.22, "?": 0.22, ",": 0.09, ";": 0.12, ":": 0.12, "—": 0.16, "–": 0.16, "…": 0.3}

## Append the typing of `label`'s text to `tw`: `cps` letters a second, pauses after punctuation followed by a space.
static func add(tw: Tween, label: Control, cps: float) -> void:
	var text: String = str(label.get("text"))
	var n := text.length()
	if n == 0:
		tw.tween_property(label, "visible_ratio", 1.0, 0.15)
		return
	var from := 0
	var i := 0
	while i < n:
		var c := text[i]
		var hold := 0.0
		if c == "." and i + 2 < n and text[i + 1] == "." and text[i + 2] == ".":   # "..." counts as an ellipsis
			i += 2
			hold = PAUSE["…"]
		elif PAUSE.has(c):
			hold = PAUSE[c]
		elif c == "-" and i > 0 and text[i - 1] == " ":   # a spaced hyphen reads as a dash
			hold = PAUSE["—"]
		var at_gap := i + 1 < n and text[i + 1] == " "
		if hold > 0.0 and at_gap:
			_run(tw, label, from, i + 1, n, cps)
			tw.tween_interval(hold * 55.0 / maxf(cps, 1.0))   # the beats scale with the reader's text speed
			from = i + 1
		i += 1
	_run(tw, label, from, n, n, cps)

static func _run(tw: Tween, label: Control, a: int, b: int, n: int, cps: float) -> void:
	if b <= a:
		return
	tw.tween_property(label, "visible_ratio", float(b) / n, maxf(0.05, (b - a) / cps)).from(float(a) / n)
