extends SceneTree
## Ticket cut-in on 4★ and 5★ pulls (15 Dec). Movie: --write-movie /tmp/pc.avi --fixed-fps 30 ; stills /tmp/pc_*.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _find(n):
	if n.has_method("_rip_all"):
		return n
	for ch in n.get_children():
		var r = _find(ch)
		if r != null:
			return r
	return null
func _one(id: String) -> void:
	var it = main.merch_root.gacha.item(id)
	main.merch_root._ceremony([{"id": id, "name": it.name, "rarity": it.rarity, "new": true}])
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/pc_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	if f == 10:
		_one("gala_pitcher")
	if f == 30:
		_find(root)._rip(0)
	if f == 58: _save("legend_slam")
	if f == 75: _save("legend_hold")
	if f == 200:
		_find(root)._end()
	if f == 210:
		_one("gala_diva")
	if f == 230:
		_find(root)._rip(0)
	if f == 258: _save("rare_slam")
	if f == 275: _save("rare_hold")
	if f == 340:
		quit()
	return false
