extends SceneTree
## Screens for the Card Run: title, help, the hand with hints, a grown garden, the offer, the gig, the end.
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
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		_save("/tmp/cg_card_title.png")
		main.save["cards_seen_help"] = false
		main.show_cards()
		cs = main.cards_root
	if f == 12:
		_save("/tmp/cg_card_help.png")
		cs.help_open = false
		cs._select(0)
	if f == 20:
		_save("/tmp/cg_card_hand.png")
		# let the bot play two weeks' worth of touches, picking offers, to grow a garden
		var r = cs.run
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
		cs.sel = -1
		cs.hover = Vector2i(2, 2)
		cs._select(0)
	if f == 30:
		_save("/tmp/cg_card_garden.png")
		var r = cs.run
		var guard := 0
		while r.phase == "touch" and guard < 10:
			guard += 1
			CardSim.greedy_touch(r)
		cs._night_show()
	if f == 34:
		_save("/tmp/cg_card_night.png")
		cs.night_t = 0.0
	if f == 38:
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
	if f == 42:
		_save("/tmp/cg_card_gig.png")
		cs.run.over = true
		cs.run.phase = "done"
		cs._pay()
	if f == 46:
		_save("/tmp/cg_card_done.png")
		cs._button("hints")
		cs.deck_open = true
	if f == 50:
		_save("/tmp/cg_card_deck.png")
		quit()
	return false
