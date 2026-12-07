extends SceneTree
## The Rescue Call fence (Take buttons) at each text size, to PNG.
## xvfb-run godot --path . -s tests/fence_shot.gd   (PNGs in /tmp/ss-shots)
## Also reports any Take button whose text does not fit.

var main
var out := "/tmp/ss-shots/"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()

func _buttons(n: Node, acc: Array) -> Array:
	if n is Button and n.tooltip_text.begins_with("Take it directly"):
		acc.append(n)
	for c in n.get_children(): _buttons(c, acc)
	return acc

func _run() -> void:
	var scale0 = main.settings.get_value("text_scale")
	var bad := 0
	for sc in [1.0, 1.25, 1.5]:
		main.settings.set_value("text_scale", sc)
		main._rescue()
		for i in 6: await process_frame
		var img := root.get_viewport().get_texture().get_image()
		img.save_png(out + "fence_%d.png" % int(sc * 100))
		for b in _buttons(main.root, []):
			# Content is a label (+ icon) inside the button: it must fit inside the button's box.
			var need: float = b.get_child(0).get_combined_minimum_size().x if b.get_child_count() > 0 else 0.0
			var sb: StyleBox = b.get_theme_stylebox("normal")
			var room: float = b.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT)
			if b.text != "" or need > room + 0.5 or b.get_child(0).get_combined_minimum_size().y > b.size.y:
				bad += 1
				print("clipped at %d%%: '%s' needs %.0f px, has %.0f" % [int(sc * 100), b.tooltip_text, need, room])
		var fence = main.root.get_child(main.root.get_child_count() - 1)._fence
		for l in fence.find_children("*", "Label", true, false):
			if l.text == "Take it for" and l.get_combined_minimum_size().x > 100.0:
				bad += 1
				print("'Take it for' at %d%% needs %.0f px, card is 100" % [int(sc * 100), l.get_combined_minimum_size().x])
				break
		var scroll: Control = fence.get_parent().get_parent() if not fence.get_parent() is ScrollContainer else fence.get_parent()
		print("text %d%%: fence needs %.0f px, its scroll box is %.0f px" % [int(sc * 100), fence.get_combined_minimum_size().x, scroll.size.x])
		if fence.get_combined_minimum_size().x > scroll.size.x:
			bad += 1
	main.settings.set_value("text_scale", scale0)
	print("fence: %s" % ("all Take buttons fit" if bad == 0 else "%d clipped" % bad))
	quit()
