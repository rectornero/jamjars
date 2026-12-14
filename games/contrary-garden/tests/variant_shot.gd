extends SceneTree
## 14 Dec (Nero 11:39): single pulls get a trait + variant: common / alternate colour / shiny.
## Run: xvfb-run -a godot --path . --resolution 720x1280 -s tests/variant_shot.gd -- --portrait
var main
var f := 0
var vars := ["common", "alt", "shiny"]
var MR = load("res://scripts/merch_rip.gd")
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
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	for k in 3:
		var b := 10 + k * 120
		if f == b:
			MR.FORCE_VAR = vars[k]
			var it = main.merch_root.gacha.item("gala_pitcher")
			main.merch_root._ceremony([{"id": "gala_pitcher", "name": it.name, "rarity": it.rarity, "new": false}])
		if f == b + 30: _find(root)._rip(0)
		if f == b + 100: root.get_texture().get_image().save_png("/tmp/var_%s.png" % vars[k])
		if f == b + 104: _find(root)._end()
	if f == 380:
		quit()
	return false
