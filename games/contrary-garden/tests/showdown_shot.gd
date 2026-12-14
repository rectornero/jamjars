extends SceneTree
## 14 Dec: Showdown mode. Plant a few cards on turn 1, NEXT TURN, plant more, screenshot the plant
## phase with lane totals (/tmp/sd1.png), a combo spell's drawn face (/tmp/sd3.png), the payoff beat
## (/tmp/sd4.png); then fight on turn 4 and shoot the end screen (/tmp/sd2.png).
var main
var b
var f := 0
func _plant_some(n: int) -> void:
	for k in n:
		var hand: Array = b.R.side[0].hand
		var done := false
		for i in hand.size():
			var id: String = hand[i]
			var cd: Dictionary = b.B.card(id)
			if str(cd.get("target", "")).begins_with("foe"):
				continue
			for p in b.R.free_soil(0):
				if b.R.can_play(0, id, p):
					b._drop_card(i, b._cell(0, p).get_center())
					done = true
					break
			if done:
				break
		if not done:
			return
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.m.save["match_mode"] = "showdown"
		b.rival_id = "mildew"
		b.start("doom")
		print("showdown ", b.B.SHOWDOWN, " turn ", b.R.turn, " hand ", b.R.side[0].hand)
		_plant_some(2)
	if f == 6:
		b._tap(b.FIGHT_R.get_center())
		print("after NEXT TURN press phase ", b.phase)
	if f > 6 and f < 200 and b.phase == "plant" and b.R.turn == 2 and f % 5 == 0 and b.R.plants(0).size() < 4:
		_plant_some(2)
	if f == 110:
		# put the doom combo in hand so the COMBO! glow shows
		var cb: Dictionary = load("res://scripts/battle/showdown_cards.gd").COMBO["doom"]
		var h: Array = b.R.side[0].hand
		for id in cb.pieces + [cb.payoff]:
			if not (id in h):
				h.append(id)
		print("combo ready ", b._combo_ready())
	if f == 112:
		print("lane tap ", b._tap_lane(Vector2(b._cell(0, Vector2i(2, 0)).get_center().x, b.MID_Y - 6)), " ", b.info)
		# the code-drawn face of a new combo spell, big in the card view (/tmp/sd3.png)
		b.pmode = "cards"
		b.focus_i = b.R.side[0].hand.find("crowning_night")
		print("payoff locked ", b._payoff_locked("crowning_night"), " needs ", b._payoff_needs("crowning_night"))
	if f == 114:
		root.get_texture().get_image().save_png("/tmp/sd3.png")
		b.pmode = b._home()
		b._payoff_moment("crowning_night", 0)
	if f == 116:
		b.payoff_beat.t = 0.5
	if f == 117:
		root.get_texture().get_image().save_png("/tmp/sd4.png")
		b.payoff_beat = {}
	if f == 120:
		print("turn ", b.R.turn, " phase ", b.phase, " lanes you ", b._lane_tot(0), " rival ", b._lane_tot(1))
		root.get_texture().get_image().save_png("/tmp/sd1.png")
		# straight to the last turn
		while b.R.turn < 4 and b.R.has_method("next_turn"):
			b.R.next_turn()
		_plant_some(3)
		b.sel = -1
		b.pmode = b._home()
		b._tap(b.FIGHT_R.get_center())
		b._tap(b.FIGHT_R.get_center())
		print("last turn ", b._last_turn(), " turn ", b.R.turn, " phase ", b.phase)
	if f > 120 and b.phase == "fight":
		b.clock += 50.0
	if f == 600 or (f > 130 and b.phase == "over" and b.t_phase > 1.0):
		print("end phase ", b.phase, " winner ", b.R.winner, " lanes ", b.R.last_round.get("lanes", []))
		root.get_texture().get_image().save_png("/tmp/sd2.png")
		quit()
	return false
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
