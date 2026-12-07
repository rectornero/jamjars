extends SceneTree
## Rules checks: godot --headless --path . -s tests/rules_test.gd
const House := preload("res://scripts/house.gd")
const D := preload("res://scripts/data.gd")
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func _init() -> void:
	var h = House.new()
	# the map is rectangular
	for row in D.MAP:
		ok(row.length() == D.W, "row width " + row)
	ok(D.MAP.size() == D.H, "map height")
	# every stop is reachable floor for Ines
	for k in D.STOPS:
		ok(D.INES_WALK.contains(House.ch(D.STOPS[k].at)), "stop on floor: " + k)
	# the cat can't walk into walls
	h.s.cat = Vector2i(1, 2)
	ok(not h.act("move", Vector2i.LEFT), "wall blocks")
	# shadow hides, adjacency reveals
	h.s.ines = Vector2i(2, 2); h.s.cat = Vector2i(3, 5)
	ok(not h.sees(), "shadow under the table hides the cat")
	h.s.cat = Vector2i(5, 3)
	ok(h.sees(), "same lit room sees the cat")
	# forbidden + seen + adjacent = scooped
	h = House.new()
	h.s.ines = Vector2i(4, 2); h.s.cat = Vector2i(5, 2); h.s.mode = "routine"; h.s.stop = 1; h.s.arrived = true
	h.act("move", Vector2i.UP)  # onto the counter, right next to her
	ok(h.s.cat == D.CAT_BED and h.s.scoops == 1, "scooped from the counter")
	# swat the cup when it's there
	h = House.new()
	h.s.cup = true; h.s.cat = Vector2i(5, 2); h.s.ines = Vector2i(11, 8)
	h.act("swat")
	ok(h.s.done.get("cup", false), "cup want done by swat")
	ok(h.s.mode == "investigate", "crash makes her investigate")
	# a full week runs and never crashes; the house learns
	h = House.new()
	var Bot = load("res://scripts/bot.gd")
	var days := 0
	while true:
		var n := 0
		while not h.s.over and n < 400:
			n += 1
			var c: Array = Bot.choose(h)
			if not h.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO):
				h.act("loaf")
		ok(h.s.over, "day ends")
		days += 1
		if not h.next_day():
			break
	ok(days == D.DAYS, "seven days")
	ok(h.week.level.size() > 0, "the house learned something")
	# chase, then hop down: she lets it go
	h = House.new()
	h.s.ines = Vector2i(1, 2); h.s.cat = Vector2i(5, 2); h.s.stop = 1; h.s.arrived = true
	h.act("move", Vector2i.UP)
	ok(h.s.mode == "chase", "seen on the counter: chase")
	h.act("move", Vector2i.DOWN)
	ok(h.s.mode == "routine" and h.s.scoops == 0, "hop down: she lets it go")
	# meow brings her; then she ignores meows
	h = House.new()
	h.s.ines = Vector2i(14, 2); h.s.cat = Vector2i(14, 5); h.s.stop = 6; h.s.arrived = true
	h.act("meow")
	ok(h.s.mode == "answer" or h.s.mode == "routine", "meow answered")
	for i in 4:
		h.act("loaf")
	ok(h.s.meow_ignore_until > h.s.turn, "she ignores meows after answering")
	# door: meow by the front door, walk off, she opens for nobody
	h = House.new(); h.week.day = 2; h.start_day()
	h.s.cat = Vector2i(20, 9); h.s.ines = Vector2i(11, 8); h.s.stop = 2; h.s.arrived = true
	h.act("meow")
	ok(h.s.door_call, "door meow")
	h.act("move", Vector2i.LEFT); h.act("move", Vector2i.LEFT); h.act("move", Vector2i.UP)
	for i in 6:
		if not h.s.done.get("door", false):
			h.act("loaf")
	ok(h.s.done.get("door", false), "ask to go out, then don't")
	# no real clock: the rules never read the system time
	var src := FileAccess.get_file_as_string("res://scripts/house.gd")
	ok(not src.contains("Time.get"), "no real clock in the rules")
	print("rules_test: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails else 0)
