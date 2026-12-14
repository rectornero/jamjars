extends RefCounted
## QA 1.0 (10 Dec): the first five minutes on the Quiet Plot, taught by doing (replaces the 13-line
## help wall). Sister Vex whispers over the fence; each step closes when the player does the thing.
## It only watches state (plants, stats, pulls, battles), never changes a rule. Two small gifts so
## nobody waits: two grown cuttings for the first fusion, and Mulch for the first seed packet.
## Saved as save.qtut (step index; DONE when finished or skipped). Off when tips are off.
## Replay from Settings.

const DONE := 99

## goal: what closes the step. mark: what pulses ("cell_empty", "plant", "pair", or a button action).
const STEPS := [
	{"goal": "sow", "mark": "cell_empty", "title": "Psst. Over the fence.",
		"text": "Gardening is still taboo round here, so keep your skull down. Tap an empty square next to the pond, then tap Sow. Plants beside water grow at full speed."},
	{"goal": "merge", "mark": "plant", "title": "Two of a kind? Squash them.",
		"text": "Sow another of the same kind right beside it, then DRAG one onto the other. That's a MERGE: one bud that keeps both plants' growth as a +bonus."},
	{"goal": "fuse", "mark": "pair", "gift": "cuttings", "title": "Now something forbidden.",
		"text": "I slipped you two grown cuttings, a daisy and a fern. Drag one onto the other: two different kinds FUSE into a hybrid with both their skills. It needs a 2 by 2 space."},
	{"goal": "pull", "mark": "panel:more", "gift": "mulch", "title": "Seeds cost Mulch.",
		"text": "Here's Mulch for one packet, on me. Open More, then the Merch Stand, and rip your first seed packet. Every plant can also be picked directly there, no luck needed."},
	{"goal": "battle", "mark": "battle", "title": "Plants love a fight.",
		"text": "Tap the cards up top for a Card Battle. Play cards to plant on your grid, press FIGHT and watch. Wrestlers on the fence, shooters behind them, flowers at the back. First to four rounds."},
	{"goal": "ok", "mark": "", "title": "That's the lot.",
		"text": "Plants keep growing while you're away, and nothing here can die. Settings has How it works if you forget anything. I was never here.", "ok": "Thanks, Vex"},
]

var m
var step := DONE
var base := {}   # counters when the step opened

func _init(main) -> void:
	m = main
	step = int(m.save.get("qtut", 0 if not m.save.has("quiet") else DONE))
	if not bool(m.save.get("tips", true)):
		step = DONE

func active() -> bool:
	return step >= 0 and step < STEPS.size()

func cur() -> Dictionary:
	return STEPS[step] if active() else {}

func restart() -> void:
	step = 0
	base.clear()
	_save()

func skip() -> void:
	step = DONE
	_save()

func _save() -> void:
	m.save["qtut"] = step
	m._write_save()

func _count(R, goal: String) -> int:
	match goal:
		"sow":
			var n := 0
			var sz: Vector2i = R.size()
			for y in sz.y:
				for x in sz.x:
					if not R.plant(Vector2i(x, y)).is_empty():
						n += 1
			return n
		"merge":
			return int(R.stats.get("merges", 0))
		"fuse":
			return int(R.stats.get("fusions", 0))
		"pull":
			return int(m.gacha.pulls_total) if m.gacha != null else 0
		"battle":
			return int(m.save.get("battles_opened", 0))
	return 0

## Called every frame by the plot. Returns true when the step changed (redraw, maybe a gift).
func poll(R) -> bool:
	if not active():
		return false
	var g: String = cur().goal
	if g == "ok":
		return false
	if not base.has(step):
		base[step] = _count(R, g)
		_gift(R)
		return true
	if _count(R, g) > int(base[step]):
		advance()
		return true
	return false

func advance() -> void:
	step += 1
	if step >= STEPS.size():
		step = DONE
	_save()

func _gift(R) -> void:
	match str(cur().get("gift", "")):
		"cuttings":
			var spot := find_pair(R)
			if spot.is_empty():
				return
			var QR = R.get_script()
			for i in 2:
				var c: Dictionary = QR.new_plant(["daisy", "fern"][i])
				c["form"] = "A"
				c["g"] = float(QR.ADULT_G)
				R.place(spot[i], c, [])
		"mulch":
			if m.gacha != null:
				m.gacha.add_resource("mulch", 5)

## Two side-by-side empty squares with room for a 2 by 2 hybrid; [] when the plot is full.
func find_pair(R) -> Array:
	var sz: Vector2i = R.size()
	for y in sz.y - 1:
		for x in sz.x - 1:
			var a := Vector2i(x, y)
			var b := Vector2i(x + 1, y)
			if R.can_sow(a) and R.can_sow(b) and R.can_sow(a + Vector2i(0, 1)) and R.can_sow(b + Vector2i(0, 1)):
				return [a, b]
	return []
