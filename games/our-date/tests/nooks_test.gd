extends SceneTree
## The small things in each painted place (scripts/warm/nooks.gd):
## 1. data: every painted place has at least four; each sits on the painting, clear of her body, the options, need
##    spots, toy, doorways and the postcard board (a night that only opens sometimes may cover one); lines plain;
## 2. live, through main: a tap says the first line and draws the pen ring, the next tap the next line, the count
##    reaches the save, a fresh evening goes on from there; tapping what she just glanced at is shared; three quick
##    taps on her make her look away; N walks the small things; nothing changes hearts or needs; no lens.
## Run: xvfb-run -a godot --headless --path . -s tests/nooks_test.gd

const Nooks := preload("res://scripts/warm/nooks.gd")
const Scenes := preload("res://scripts/warm/scenes.gd")
const Hub := preload("res://scripts/warm/hub.gd")
const Sfx := preload("res://scripts/warm/warm_sfx.gd")
const FRAME := Rect2(0, 0, 1280, 720)
const BOARD := Rect2(628, 140, 432, 440)     # where the together board's postcards go (hub.gd _postcard_slots)
const BODY_W := 0.17                         # hub_figure.gd body(): feet.x +- 0.17 h

var main
var fails := 0
var checks := 0
var t := 0.0
var stage := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	_data()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _data() -> void:
	var sfx_ok: Array = Sfx.NAMES + (Sfx.VOL.keys() as Array)
	var total := 0
	for id in ["aria", "delia", "clem", "charlotte", "mara"]:
		check(Nooks.fuss(id).size() >= 3, "%s has fuss lines" % id)
		check(Nooks.seen(id).size() >= 2, "%s has shared-glance lines" % id)
		for sc in Scenes.ORDER:
			var key := "%s_%s" % [id, sc]
			check(ResourceLoader.exists(Scenes.painting(id, sc)), "%s is painted" % key)
			var list := Nooks.of(id, sc)
			check(list.size() >= 4, "%s has at least four small things (%d)" % [key, list.size()])
			total += list.size()
			var lay := Scenes.layout_of(id, sc, true)
			var feet: Vector2 = lay.person[0]
			var h: float = lay.person[1]
			var body := Rect2(feet + Vector2(-BODY_W * h, -h), Vector2(2.0 * BODY_W * h, h))
			var busy: Array = []
			for part in ["options", "needs"]:
				for k in lay.get(part, {}):
					busy.append([k, lay[part][k]])
			for k in ["item", "diary", "toy"]:
				if lay.has(k):
					busy.append([k, lay[k]])
			for e in Scenes.exits(sc):
				busy.append(["exit", e.rect])
			if lay.has("go"):
				busy.append(["postcards", BOARD])
			var keys := {}
			for n in list:
				var r: Rect2 = n.rect
				var what := "%s.%s" % [key, n.key]
				check(not keys.has(n.key), "%s key is unique" % what)
				keys[n.key] = true
				check(FRAME.encloses(r) and r.size.x >= 30.0 and r.size.y >= 30.0, "%s sits on the painting, big enough to tap" % what)
				check(not r.intersects(body), "%s is clear of her body %s" % [what, body])
				for b in busy:
					check(not (b[1] as Rect2).has_point(r.get_center()), "%s centre is not under %s" % [what, b[0]])
					check((b[1] as Rect2).intersection(r).get_area() < r.get_area() * 0.5, "%s is mostly clear of %s" % [what, b[0]])
				check(String(n.name) != "", "%s has a name" % what)
				check(sfx_ok.has(String(n.sfx)), "%s sound %s exists" % [what, n.sfx])
				check(String(n.mood) in ["neutral", "bright", "flustered", "dozing"], "%s mood" % what)
				var lines: Array = Nooks.lines_for(n, 99)
				check(not (n.lines as Array).is_empty(), "%s has a line" % what)
				for l in lines:
					var s := String(l)
					check(s.length() <= 110, "%s line fits the card: %s" % [what, s])
					check(not ("—" in s or "–" in s or "!!" in s), "%s line is plain: %s" % [what, s])
				check(Nooks.lines_for(n, 0).size() == (n.lines as Array).size(), "%s close line waits for the bond" % what)
	print("nooks: %d small things in 15 places" % total)


func _page() -> Control:
	var h = main.warm.hub_page
	return h if h != null and is_instance_valid(h) and not h.is_queued_for_deletion() and h.is_inside_tree() else null


func _tap(hub: Control, at: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = at
	hub._gui_input(e)


func _open(id: String, sc: String, hearts: int) -> void:
	var s: Dictionary = main.save
	s["name"] = "Robin"
	s["hub_list"] = false
	s["hub_scene"] = {id: sc}
	s.hearts[id] = hearts
	main._pick_place(id)


func _process(d: float) -> bool:
	t += d
	match stage:
		0:
			if t > 0.6:
				Hub.depth_mode = "A"
				main.save.erase("nooks")
				_open("clem", "life", 3)
				stage = 1
				t = 0.0
		1:
			if t > 0.4:
				var hub := _page()
				check(hub != null, "clem's evening page is up")
				if hub == null:
					return _end()
				check(hub.nooks.size() == Nooks.of("clem", "life").size(), "the page knows clem_life's small things")
				var n: Dictionary = hub.nook_at(Vector2(415, 200))
				check(String(n.get("key", "")) == "porthole", "a tap at the porthole finds it")
				var needs_before: String = JSON.stringify(main.save.get("needs", {}))
				var hearts_before := int(main.save.hearts.clem)
				_tap(hub, Vector2(415, 200))
				check(hub._ink_t > 0.9, "the pen ring is drawn")
				check(String(hub.card.a) == String(n.lines[0]), "first tap: first line (%s)" % hub.card.a)
				check(int(main.save.get("nooks", {}).get("clem", {}).get("life_porthole", 0)) == 1, "the save counts one")
				check(float(hub.overflow._want) == 0.0, "no lens for a small thing")
				_tap(hub, Vector2(415, 200))
				check(String(hub.card.a) == String(n.lines[1]), "second tap: second line")
				_tap(hub, Vector2(415, 200))
				check(String(hub.card.a) == String(n.lines[0]), "third tap: round again (no close line at 3 hearts)")
				check(int(main.save.hearts.clem) == hearts_before, "hearts unchanged")
				check(JSON.stringify(main.save.get("needs", {})) == needs_before, "needs unchanged")
				# shared glance: she glanced at the bottles, you tap them
				hub._glance_key = "bottles"
				hub._glance_until = hub._t + 3.0
				var b: Dictionary = hub.nook_at(Vector2(970, 190))
				_tap(hub, Vector2(970, 190))
				check(Nooks.seen("clem").has(String(hub.card.a)), "tapping what she looked at is a shared moment (%s)" % hub.card.a)
				check(int(main.save.nooks.clem.get("life_bottles", 0)) == 0, "the shared moment does not use up her line")
				_tap(hub, Vector2(970, 190))
				check(String(hub.card.a) == String(b.lines[0]), "then the thing's own line")
				# three quick taps on her
				var feet: Vector2 = hub.figure.feet
				var on_her := feet + Vector2(0, -400)
				_tap(hub, on_her)
				_tap(hub, on_her)
				_tap(hub, on_her)
				check(Nooks.fuss("clem").has(String(hub.card.a)), "three quick taps: she fusses (%s)" % hub.card.a)
				check(hub.figure._mood == "flustered", "and is flustered")
				check(absf(hub.figure._lean_to) > 0.3, "and looks away")
				check(float(hub.overflow._want) == 0.0, "no lens for a fuss either")
				# N walks the small things
				var k := InputEventKey.new()
				k.keycode = KEY_N
				k.pressed = true
				hub._unhandled_key_input(k)
				check(hub._ink_r == (hub.nooks[0].rect as Rect2), "N rings the first small thing")
				stage = 2
				t = 0.0
		2:
			if t > 0.3:
				_open("clem", "life", 14)      # a later evening, close now
				stage = 3
				t = 0.0
		3:
			if t > 0.4:
				var hub := _page()
				check(hub != null, "clem's page again")
				if hub == null:
					return _end()
				var n: Dictionary = hub.nook_at(Vector2(970, 190))
				_tap(hub, Vector2(970, 190))
				check(String(hub.card.a) == String(n.lines[1]), "a new evening goes on from the saved count")
				_tap(hub, Vector2(970, 190))
				check(String(hub.card.a) == String(n.close), "near enough: the close line joins (%s)" % hub.card.a)
				hub.go_to("rest")
				check(hub.nooks.size() == Nooks.of("clem", "rest").size(), "walking to her rest place brings its small things")
				var ship: Dictionary = hub.nook_at(Vector2(470, 110))
				_tap(hub, Vector2(470, 110))
				check(String(hub.card.a) == String(ship.lines[0]), "rest place counts on its own")
				# a place with no painting has no small things (old rooms keep their own toy)
				stage = 4
		4:
			return _end()
	return false


func _end() -> bool:
	print("nooks_test: %d checks, %s" % [checks, "OK" if fails == 0 else "%d FAILED" % fails])
	quit(0 if fails == 0 else 1)
	return true
