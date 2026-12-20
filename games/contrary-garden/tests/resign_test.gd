extends SceneTree
## 20 Dec (Nero "Also add a resign option"): back during a match asks; PLAY ON keeps playing, RESIGN loses.
## SHOT=1 saves the plate to /tmp/resign.png.
var main
var b
var f := 0
var fails := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
		b._back()
		if not b.resign_ask:
			print("FAIL: back did not ask"); fails += 1
		b._tap(b.RS_NO.get_center())
		if b.resign_ask or b.phase != "plant" or not b.visible:
			print("FAIL: PLAY ON did not keep the match"); fails += 1
		b._back()
	if f == 8 and OS.get_environment("SHOT") == "1":
		root.get_texture().get_image().save_png("/tmp/resign.png")
	if f == 10:
		b._tap(b.RS_YES.get_center())
		if b.R.winner != 1 or b.R.phase != "over":
			print("FAIL: RESIGN did not hand the rival the match (winner %d, %s)" % [b.R.winner, b.R.phase]); fails += 1
		if not ("RESIGN" in b.R.match_log("t")):
			print("FAIL: the match log has no RESIGN line"); fails += 1
	if f == 40:
		if not (b.phase in ["over", "gig"]):
			print("FAIL: no end screen after resigning (", b.phase, ")"); fails += 1
		print("resign_test: %d failures" % fails)
		quit()
	return false
