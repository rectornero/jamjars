extends SceneTree
## The evening page inside the real game, for every person who has a room: an ordinary evening with the
## pointer on their favourite place, then an evening when the night is open with the pointer on it.
## Then Clem's list view (with its "Room view" chip) and her page at text size 1.5 with high contrast.
##   xvfb-run -a godot --path . -s tests/warm_hub_live.gd -- --shot
## Writes /tmp/hub_live_<id>_a.png, /tmp/hub_live_<id>_b.png, /tmp/hub_live_list.png, /tmp/hub_live_large.png.
## Settings are changed in memory only (never saved).

const Hub := preload("res://scripts/warm/hub.gd")

var main
var f := 0
var ids: Array = []
var queue: Array = []      # [frame offset, Callable]
var at := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _shot(p: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(p)
	print("saved ", p)


func _evening(id: String, open: bool, scene := "together") -> void:
	main.save["hub_scene"] = {id: scene}
	main.save.name = "Robin"
	main.save.hearts[id] = 10 if open else 5
	main.save["nights"] = {id: 2} if open else {}
	main.save["opps"] = {id: 1} if open else {}
	main.save.mg = {}
	main.save.erase("hub_list")
	var nd: Dictionary = main.N.get_needs(main.save, id)
	var i := 0
	for k in nd:
		nd[k] = 82 if open else [70, 46, 30, 64, 20][i % 5]
		i += 1
	main._pick_place(id)


func _point(kind: String, fav := false) -> void:
	for o in main.warm.hub_page.options:
		if o.kind == kind and (not fav or o.note != ""):
			Input.warp_mouse(o.position + o.size * 0.5)
			return


func _add(wait: int, c: Callable) -> void:
	queue.append([wait, c])


func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.settings.values["text_scale"] = 1.0
		main.settings.values["high_contrast"] = false
		main.settings.values["reduce_motion"] = false
		for id in main.D.ORDER:
			if Hub.has_room(String(id)):
				ids.append(String(id))
		for id in ids:
			_add(2, func(): Input.warp_mouse(Vector2(640, 700)); _evening(id, false))
			_add(70, func(): _point("go", true))
			_add(50, func(): _shot("/tmp/hub_live_%s_a.png" % id))
			_add(2, func(): Input.warp_mouse(Vector2(640, 700)); _evening(id, false, "life"))
			_add(50, func(): _point("help"))
			_add(40, func(): _shot("/tmp/hub_live_%s_life.png" % id))
			_add(2, func(): Input.warp_mouse(Vector2(640, 700)); _evening(id, true, "rest"))
			_add(40, func(): _point("night"))
			_add(60, func(): _shot("/tmp/hub_live_%s_b.png" % id))
		_add(2, func(): Input.warp_mouse(Vector2(640, 700)); _evening("clem", false))
		_add(20, func(): main.warm.hub_page.list_view.emit())
		_add(30, func(): _shot("/tmp/hub_live_list.png"))
		_add(2, func():
			main.save["hub_list"] = false
			main.settings.values["text_scale"] = 1.5
			main.settings.values["high_contrast"] = true
			_evening("clem", false))
		_add(40, func():
			for o in main.warm.hub_page.options:
				if o.kind == "help":
					o.grab_focus())
		_add(40, func(): _shot("/tmp/hub_live_large.png"))
		at = f
	if f < 4:
		return false
	if queue.is_empty():
		return true
	if f - at >= int(queue[0][0]):
		var c: Callable = queue.pop_front()[1]
		c.call()
		at = f
	return false
