extends SceneTree
## Screens for the Card Run: title, help, the card picker, placing with hints, the garden, night,
## the offer picker, the gig, the end, the deck, and the picker on a portrait phone screen.
## Run: xvfb-run -a godot --path . -s tests/card_shot.gd   (PNGs in /tmp/cg_card_*.png)
const CardSim := preload("res://tests/card_sim.gd")
var main
var cs
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _grow_garden(r) -> void:
	var guard := 0
	while r.week < 1 and guard < 200 and not r.over:
		guard += 1
		if r.phase == "touch":
			CardSim.greedy_touch(r)
		elif r.phase == "offer":
			r.take(0)
		elif r.phase == "gig":
			r.next_week()
	while r.day < 3 and guard < 400 and not r.over:
		guard += 1
		if r.phase == "touch":
			CardSim.greedy_touch(r)
		elif r.phase == "offer":
			r.take(0)
	if r.phase == "offer":
		r.take(0)
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		_save("/tmp/cg_card_title.png")
		main.save["cards_seen_help"] = false
		main.save["cards_hints"] = true
		main.show_cards()
		cs = main.cards_root
	if f == 12:
		_save("/tmp/cg_card_help.png")
		cs.help_open = false
	if f == 14:
		cs.run.hand = ["baptise", "mosh", "shovel"]
		cs.view = 0
	if f == 16:
		_save("/tmp/cg_card_picker.png")
		cs._turn(1)
		cs.drag_dx = -70.0
	if f == 20:
		_save("/tmp/cg_card_swipe.png")
		cs.drag_dx = 0.0
		cs.view = 0
		cs.run.hand = ["baptise", "shovel", "sow_daisy"]
		cs._button("select")
	if f == 24:
		_save("/tmp/cg_card_placing.png")
		_grow_garden(cs.run)
		cs.run.hand = ["baptise", "downpour", "sow_thistle"]
		cs.sel = 0
		cs.peek = false
		cs.hover = Vector2i(2, 2)
	if f == 30:
		_save("/tmp/cg_card_garden.png")
		cs.peek = false
	if f == 33:
		_save("/tmp/cg_card_picker_late.png")
		var r = cs.run
		var guard := 0
		while r.phase == "touch" and guard < 10:
			guard += 1
			CardSim.greedy_touch(r)
		cs._night_show()
	if f == 36:
		_save("/tmp/cg_card_night.png")
		cs.night_t = 0.0
		# an evolution reveal (thistle grows up) caught mid-burst, then finished
		var tp := Vector2i(0, 0)
		var th = cs.run._new_plant("thistle"); th.form = "B"; th.growth = 3; th.water = 3
		cs.run.put(tp, th)
		cs.evo_q = [{"pos": tp, "sp": "thistle", "from": "S", "to": "B"}]
		cs.evo_t = 0.9
	if f == 37:
		_save("/tmp/cg_card_evo_burst.png")
		cs.evo_t = 3.0
	if f == 38:
		_save("/tmp/cg_card_evo.png")
		cs.evo_q.clear()
	if f == 40:
		_save("/tmp/cg_card_offer.png")
		var r = cs.run
		var guard := 0
		while r.phase != "gig" and not r.over and guard < 200:
			guard += 1
			if r.phase == "touch":
				CardSim.greedy_touch(r)
			elif r.phase == "offer":
				r.take(0)
		cs.night_t = 0.0
	if f == 44:
		_save("/tmp/cg_card_gig.png")
		cs._button("go")
	if f == 48:
		_save("/tmp/cg_card_passive.png")
		cs.run.over = true
		cs.run.phase = "done"
		cs._pay()
	if f == 52:
		_save("/tmp/cg_card_done.png")
		cs.deck_open = true
	if f == 56:
		_save("/tmp/cg_card_deck.png")
		cs.deck_open = false
		cs.new_run()
		cs.help_open = false
		cs.run.hand = ["downpour", "fertilise", "well"]
		root.get_window().size = Vector2i(720, 1280)
	if f == 64:
		_save("/tmp/cg_card_phone.png")
		quit()
	return false
