extends SceneTree
## Single-card quality pass (21 Dec): every card in the game, tapped open in the wide battle (front + back),
## plus hand rows of 7 cards. Run at 1920x1080: godot --resolution 1920x1080 -s tests/card_gallery_shot.gd
## env OUT (folder, default /tmp/cq), ONLY (comma ids). Stills: OUT/insp_<id>.png, OUT/hand_<n>.png
var main
var b
var f := 0
var ids: Array = []
var i := 0
var out := "/tmp/cq"
var hand_i := 0
var stage := "insp"
func _initialize() -> void:
	if OS.get_environment("OUT") != "":
		out = OS.get_environment("OUT")
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _all_ids(B) -> Array:
	var a: Array = []
	for sp in B.UNIT:
		a.append("sow_" + sp)
	for k in B.SPELLS:
		a.append(k)
	for k in B.XP_SPELLS:
		a.append(k)
	for k in B.LEADERS:
		a.append(k)
	for k in B.PATCH_CARDS:
		a.append(k)
	return a
func _snap(nm: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, nm])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["wins_needed"] = 3
		main.save["greenhouse"] = true
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("epic")
		ids = _all_ids(b.B)
		if OS.get_environment("ONLY") != "":
			ids = OS.get_environment("ONLY").split(",")
		print("CARDS ", ids.size())
	if f < 40 or b == null:
		return false
	if b.phase != "plant":
		if f % 20 == 0:
			b._tap(Vector2(360, 640))
		return false
	var R = b.R
	R.side[0].water = 10
	if stage == "insp":
		var ph := (f - 40) % 30
		if ph == 0:
			if i >= ids.size():
				stage = "hand"
				b.show = {}
				return false
			R.side[0].hand = [ids[i]]
			b.info = ""
			b.show = {}
			b.sel = -1
		elif ph == 3:
			b._tap(b._land_rect(0, 1).get_center())
		elif ph == 28:
			if b.show.is_empty():
				print("NO SHOW ", ids[i])
			_snap("insp_" + str(ids[i]))
			b.show = {}
			b.sel = -1
			i += 1
	elif stage == "hand":
		var ph2 := (f - 40) % 20
		if ph2 == 0:
			var a := hand_i * 7
			if a >= ids.size():
				quit()
				return true
			R.side[0].hand = ids.slice(a, a + 7)
		elif ph2 == 18:
			_snap("hand_%02d" % hand_i)
			hand_i += 1
	return false
