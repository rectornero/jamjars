extends SceneTree
## DEEP CUTS on a real board (21 Dec): hand of new cards with their art, the two new plants on the field,
## round-start call-outs. Env HAND (comma ids), BAND (default epic), OUT (png path). Run with a display
## (xvfb) at --resolution 1920x1080 (sideways board, shared middle row) or 720x1280 (upright).
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "epic"
		b.start(band)
		var R = b.R
		for s in 2:
			for q in R.plants(s):
				R.put(s, q, {})
		R.put(0, Vector2i(1, 0), R._new_plant("bellflower"))
		R.put(0, Vector2i(2, 1), R._new_plant("mandrake"))
		R.put(1, Vector2i(3, 1), R._new_plant("moss"))
		R.side[0].graves[Vector2i(4, 1)] = "rose"
		var hand := OS.get_environment("HAND")
		R.side[0].hand = hand.split(",") if hand != "" else ["dc_reunion_tour", "dc_last_note", "dc_cover_version", "dc_backing_vocals", "dc_reprise", "sow_bellflower"]
		R.side[0].water = 9
		R.xp_notes = [{"s": 0, "p": Vector2i(1, 0), "txt": "LATE BLOOM"}, {"s": 1, "p": Vector2i(-1, -1), "txt": "BAD REVIEW: -2 CARDS"}]
		b.bark = {}
	if f == 6:
		b.info = ""
	if f == 24:
		root.get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") if OS.get_environment("OUT") != "" else "/tmp/dc_shot.png")
		quit()
	return false
